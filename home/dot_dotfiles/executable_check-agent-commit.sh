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

worktree_dir=$(git rev-parse --show-toplevel)
worktree_name=$(basename "$worktree_dir")
if [[ "$worktree_name" != agent-* ]]; then
    # Not the agent's worktree
    exit 0
fi

author=$(git var GIT_AUTHOR_IDENT)
committer=$(git var GIT_COMMITTER_IDENT)
if [[ "$author" == *+agent@* && "$committer" == *+agent@* ]]; then
    # Already using an agentic email
    exit 0
fi

echo "❌ Cannot commit in $worktree_dir without an agentic email" >&2
exit 1
