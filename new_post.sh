#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 1 || ! ${1:-} =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    echo "Usage: ./new_post.sh my-post (lowercase letters, numbers and hyphens)" >&2
    exit 1
fi

# Print commands exactly as you could type them in Bash.
run() {
    printf '$'
    printf ' %q' "$@"
    printf '\n'
    "$@"
}

unset CDPATH
cd "$(dirname "$0")"
slug=$1
branch="post/$slug"
worktree="../gooseworks-$slug"
post="content/posts/$slug"

if [[ -e $post || -L $post ]]; then
    echo "$post already exists in this checkout." >&2
    exit 1
fi
if [[ -e $worktree || -L $worktree ]] || git show-ref --verify --quiet "refs/heads/$branch"; then
    echo "$branch or $worktree already exists. Check git worktree list and git branch." >&2
    exit 1
fi

echo "Create a branch and a separate working directory from the current commit."
run git worktree add -b "$branch" "$worktree" HEAD
run cd "$worktree"

echo "Create the draft from archetypes/posts/index.md."
if ! run ./hugo new "posts/$slug"; then
    printf 'The worktree is still available. To retry after fixing the error, run\n  cd %q\n  ./hugo new posts/%s\n' "$PWD" "$slug" >&2
    exit 1
fi

printf '\nEnter the new worktree in your terminal and preview drafts.\n  cd %q\n' "$PWD"
cat <<GUIDE
  ./hugo server -D

Edit $post/index.md. To save a draft locally, run
  git status
  git add -- $post
  git diff --cached --stat
  git commit -m "Draft $slug"

To publish, set date and draft: false, then commit your final edits.
  ./publish.sh         # Review the date, URL and changes
  ./publish.sh --push  # Confirm and push to main

See WRITING.md for the Git commands and cleanup.
GUIDE
