#!/bin/bash

set -euo pipefail

if [[ -z "${CLAUDECODE:-}" ]]; then
    # Not an agent
    exit 0
fi

git_dir=$(git rev-parse --absolute-git-dir)
common_git_dir=$(git rev-parse --path-format=absolute --git-common-dir)
if [[ "$git_dir" == "$common_git_dir" ]]; then
    # Not a worktree
    exit 0
fi

readonly previous_commit=$1
if [[ ! "$previous_commit" =~ ^0+$ ]]; then
    # Checkout running in an existing worktree
    exit 0
fi

worktree_dir=$(git rev-parse --show-toplevel)
worktree_name=$(basename "$worktree_dir")
if [[ "$worktree_name" == agent-* ]]; then
    # New worktree named as the agent's
    exit 0
fi

echo "❌ New worktree $worktree_dir must be named agent-<topic>" >&2
if git --git-dir="$common_git_dir" worktree remove "$worktree_dir"; then
    echo "💬 Removed $worktree_dir" >&2
else
    echo "🚧 Could not remove $worktree_dir" >&2
fi
exit 1
