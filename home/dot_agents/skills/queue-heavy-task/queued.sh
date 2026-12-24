#!/usr/bin/env bash
# Usage: queued.sh <command> [arguments]
set -euo pipefail
shopt -s nullglob

queue_dir="${HEAVY_QUEUE_DIR:-${TMPDIR:-/tmp}/heavy-tasks}"

if (( $# == 0 )); then
    echo "❌ Usage: queued.sh <command> [arguments]" >&2
    exit 2
fi
if ! command -v flock > /dev/null; then
    echo "❌ Could not find flock, which holds the queue" >&2
    exit 2
fi

mkdir --parents "$queue_dir"

# A task locks a ticket of its own and waits for each ticket it found on
# arrival, which is what puts tasks in the order they asked. The kernel drops
# the lock of a task that dies, so a ticket left behind holds no one up.
exec {queue_fd}< "$queue_dir"
flock "$queue_fd"
earlier_files=("$queue_dir"/*)
ticket_file="$(mktemp "$queue_dir/XXXXXXXX")"
exec {ticket_fd}> "$ticket_file"
flock "$ticket_fd"
exec {queue_fd}<&-

echo "💬 Waiting behind ${#earlier_files[@]} earlier tasks in $queue_dir" >&2
for earlier_file in "${earlier_files[@]}"; do
    flock "$earlier_file" rm --force "$earlier_file"
done
exec "$@"
