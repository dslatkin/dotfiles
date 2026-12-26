#!/usr/bin/env bash
# Usage: queued.sh [--priority] [--name <name>] <command> [arguments]
#        queued.sh --status
set -euo pipefail
shopt -s nullglob

queue_dir="${HEAVY_QUEUE_DIR:-${TMPDIR:-/tmp}/heavy-tasks}"

usage() {
    echo "❌ Usage: queued.sh [--priority] [--name <name>] <command> [arguments]" >&2
    echo "❌        queued.sh --status" >&2
    exit 2
}

queue=standard
name=""
wants_status=false
while (( $# > 0 )); do
    case "$1" in
        --priority)
            queue=priority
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

# A task locks a ticket of its own and waits for each ticket it found in its
# own queue on arrival, which is what puts tasks in the order they asked. The
# kernel drops the lock of a task that dies, so a ticket left behind holds no
# one up. A ticket's name starts with its time of arrival, so that a listing
# is in that order too.
own_dir="$queue_dir/$queue"
exec {queue_fd}< "$queue_dir"
flock "$queue_fd"
earlier_files=("$own_dir"/*)
ticket_file="$(mktemp "$own_dir/$(date +%s%N)-XXXXXXXX")"
exec {ticket_fd}> "$ticket_file"
flock "$ticket_fd"
printf '%s\n%s\n' "$(date +%s)" "$name" >&"$ticket_fd"
exec {queue_fd}<&-

echo "💬 Waiting behind ${#earlier_files[@]} earlier tasks in the $queue queue of $queue_dir" >&2
wait_for "${earlier_files[@]}"

# The two queues meet at one lock, held by whichever task runs. A standard task
# asks for it only once the priority queue is empty, and looks again with the
# lock in hand: a priority task that came in between goes first, and one that
# comes later waits for this task alone.
exec {running_fd}> "$running_file"
if [[ "$queue" == priority ]]; then
    flock "$running_fd"
else
    while true; do
        wait_for "$priority_dir"/*
        flock "$running_fd"
        priority_files=("$priority_dir"/*)
        if (( ${#priority_files[@]} == 0 )); then
            break
        fi
        echo "💬 Letting ${#priority_files[@]} priority tasks go first" >&2
        flock --unlock "$running_fd"
    done
fi
date +%s >&"$ticket_fd"
exec "$@"
