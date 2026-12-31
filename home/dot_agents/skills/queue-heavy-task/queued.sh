#!/usr/bin/env bash
# Usage: queued.sh [--priority | --priority-interrupt] [--name <name>] <command> [arguments]
#        queued.sh --status
set -euo pipefail
shopt -s nullglob

queue_dir="${HEAVY_QUEUE_DIR:-${TMPDIR:-/tmp}/heavy-tasks}"
# A standard task holds off this long once the priority queue has emptied, so
# that the next step of the same work gets in first. A task told to stop has
# the grace to end by itself before it is killed.
settle_seconds="${HEAVY_QUEUE_SETTLE_SECONDS:-20}"
grace_seconds="${HEAVY_QUEUE_GRACE_SECONDS:-10}"

usage() {
    echo "❌ Usage: queued.sh [--priority | --priority-interrupt] [--name <name>] <command> [arguments]" >&2
    echo "❌        queued.sh --status" >&2
    exit 2
}

# The ticket of a priority task that stops a running standard task ends in
# this, which is how the standard task tells it from one that waits for it.
interrupt_suffix=-interrupt

queue=standard
ticket_suffix=""
name=""
wants_status=false
while (( $# > 0 )); do
    case "$1" in
        --priority)
            queue=priority
            ticket_suffix=""
            shift
            ;;
        --priority-interrupt)
            queue=priority
            ticket_suffix="$interrupt_suffix"
            shift
            ;;
        --name)
            (( $# >= 2 )) || usage
            name="$2"
            shift 2
            ;;
        --status)
            wants_status=true
            shift
            ;;
        *)
            break
            ;;
    esac
done
if ! command -v flock > /dev/null; then
    echo "❌ Could not find flock, which holds the queue" >&2
    exit 2
fi

priority_dir="$queue_dir/priority"
standard_dir="$queue_dir/standard"
running_file="$queue_dir/running"
mkdir --parents "$priority_dir" "$standard_dir"

lasted() {
    local seconds=$(( $(date +%s) - $1 ))
    if (( seconds < 60 )); then
        echo "$seconds s"
    else
        echo "$(( seconds / 60 )) min"
    fi
}

# A ticket holds when its task arrived, its name, and, once its turn has come,
# when it began. One that is not locked is left over from a task that ended.
show_status() {
    local group heading ticket_file ticket shown=false
    exec {queue_fd}< "$queue_dir"
    flock "$queue_fd"
    for group in running priority standard; do
        heading="$group:"
        for ticket_file in "$priority_dir"/* "$standard_dir"/*; do
            if flock --nonblock 9 9< "$ticket_file"; then
                continue
            fi
            mapfile -t ticket < "$ticket_file" || continue
            if [[ "$group" == running ]]; then
                (( ${#ticket[@]} >= 3 )) || continue
                printf '%-10s %s (%s)\n' "$heading" "${ticket[1]}" "$(lasted "${ticket[2]}")"
            else
                (( ${#ticket[@]} == 2 )) || continue
                [[ "$ticket_file" == "$queue_dir/$group"/* ]] || continue
                printf '%-10s %s (waiting %s)\n' "$heading" "${ticket[1]}" "$(lasted "${ticket[0]}")"
            fi
            heading=""
            shown=true
        done
    done
    if [[ "$shown" == false ]]; then
        echo "💬 Nothing is running or waiting in $queue_dir"
    fi
}

if [[ "$wants_status" == true ]]; then
    (( $# == 0 )) || usage
    show_status
    exit 0
fi
(( $# > 0 )) || usage
if [[ -z "$name" ]]; then
    name="$*"
fi
name="${name//$'\n'/ }"
name="${name:0:72}"

wait_for() {
    local earlier_file
    for earlier_file in "$@"; do
        flock "$earlier_file" rm --force "$earlier_file"
    done
}

# Whether a priority task waits: a ticket of that queue that is locked. One that
# is not is left over from a task that ended, and one that is gone was cleared
# by another task meanwhile. Given a ticket suffix, only the tasks whose tickets
# end in it count.
priority_waits() {
    local suffix="${1:-}" ticket_file held
    exec {queue_fd}< "$queue_dir"
    flock "$queue_fd"
    for ticket_file in "$priority_dir"/*"$suffix"; do
        held=0
        flock --nonblock --conflict-exit-code 75 9 2> /dev/null 9< "$ticket_file" || held=$?
        if (( held == 75 )); then
            exec {queue_fd}<&-
            return 0
        fi
    done
    exec {queue_fd}<&-
    return 1
}

# A task locks a ticket of its own and waits for each ticket it found in its
# own queue on arrival, which is what puts tasks in the order they asked. A
# task that ends takes its ticket with it, however it ends. One that is killed
# cannot, but the kernel drops its lock, so its ticket holds no one up: with
# the queue locked every waiting task holds its ticket, and one that is not
# held is cleared and not counted. A ticket's name starts with its time of
# arrival, so that a listing is in that order too.
own_dir="$queue_dir/$queue"
arrived="$(date +%s)"
exec {queue_fd}< "$queue_dir"
flock "$queue_fd"
earlier_files=()
for earlier_file in "$own_dir"/*; do
    held=0
    flock --nonblock --conflict-exit-code 75 9 2> /dev/null 9< "$earlier_file" || held=$?
    if (( held == 75 )); then
        earlier_files+=("$earlier_file")
    else
        rm --force "$earlier_file"
    fi
done
ticket_file="$(mktemp --suffix="$ticket_suffix" "$own_dir/$(date +%s%N)-XXXXXXXX")"
trap 'rm --force "$ticket_file"' EXIT
exec {ticket_fd}>> "$ticket_file"
flock "$ticket_fd"
printf '%s\n%s\n' "$arrived" "$name" >&"$ticket_fd"
exec {queue_fd}<&-

echo "💬 Waiting behind ${#earlier_files[@]} earlier tasks in the $queue queue of $queue_dir" >&2
wait_for "${earlier_files[@]}"

# The two queues meet at one lock, held by whichever task runs. A standard task
# asks for it only once the priority queue is empty, and looks again with the
# lock in hand: a priority task that came in between goes first.
exec {running_fd}> "$running_file"
take_turn() {
    local priority_files yielded
    if [[ "$queue" == priority ]]; then
        flock "$running_fd"
        return
    fi
    while true; do
        yielded=false
        if priority_waits; then
            yielded=true
        fi
        wait_for "$priority_dir"/*
        if [[ "$yielded" == true ]]; then
            sleep "$settle_seconds"
        fi
        flock "$running_fd"
        priority_files=("$priority_dir"/*)
        if (( ${#priority_files[@]} == 0 )); then
            break
        fi
        echo "💬 Letting ${#priority_files[@]} priority tasks go first" >&2
        flock --unlock "$running_fd"
    done
}

# Stopped as a group, so that nothing the task started outlives it to hold
# memory beside the next one. What is left once it has been killed is defunct,
# where nothing reaps it, and is not waited for.
task_pid=""
stop_task() {
    local tenths=0
    if [[ -z "$task_pid" ]]; then
        return
    fi
    kill -TERM -- "-$task_pid" 2> /dev/null || true
    while kill -0 -- "-$task_pid" 2> /dev/null; do
        if (( tenths == grace_seconds * 10 )); then
            echo "🚧 Killing the task, which did not stop within $grace_seconds s" >&2
            kill -KILL -- "-$task_pid" 2> /dev/null || true
        elif (( tenths >= (grace_seconds + 5) * 10 )); then
            break
        fi
        sleep 0.1
        tenths=$(( tenths + 1 ))
    done
    wait "$task_pid" 2> /dev/null || true
    task_pid=""
}

# The task runs in a process group of its own and with no standard input, which
# a second run could not read again. A standard one is stopped as soon as an
# interrupting priority task waits. Fails if it was stopped; otherwise
# `task_status` is how the task ended. `HEAVY_TASK_QUEUE` tells the task that a
# queue holds it, for tooling that refuses to run a heavy task outside one.
task_status=0
run_task() {
    set -m
    HEAVY_TASK_QUEUE=1 "$@" < /dev/null &
    task_pid=$!
    set +m
    trap 'stop_task; exit 143' TERM
    trap 'stop_task; exit 130' INT
    trap 'stop_task; exit 129' HUP
    while kill -0 "$task_pid" 2> /dev/null; do
        if [[ "$queue" == standard ]] && priority_waits "$interrupt_suffix"; then
            echo "🚧 Stopping for an interrupting priority task: the run above is void, and the task runs again from the start" >&2
            stop_task
            trap - TERM INT HUP
            return 1
        fi
        sleep 1
    done
    task_status=0
    wait "$task_pid" || task_status=$?
    if kill -0 -- "-$task_pid" 2> /dev/null; then
        echo "🚧 Stopping what the task left running" >&2
        stop_task
    fi
    task_pid=""
    trap - TERM INT HUP
}

# A stopped task keeps its ticket, and so its place at the head of its queue.
while true; do
    take_turn
    date +%s >&"$ticket_fd"
    if run_task "$@"; then
        break
    fi
    : > "$ticket_file"
    printf '%s\n%s\n' "$arrived" "$name" >&"$ticket_fd"
    flock --unlock "$running_fd"
done
exit "$task_status"
