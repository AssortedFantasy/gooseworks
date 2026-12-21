#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 1 || ! ${1:-} =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    echo "Usage: ./new_post.sh my-post (lowercase letters, numbers and hyphens)" >&2
    exit 1
fi

cd "$(dirname "$0")"
slug=$1
echo "Create a draft from archetypes/posts/index.md"
cmd=(./hugo new "posts/$slug")
echo "$ ${cmd[*]}"
"${cmd[@]}"

cat <<GUIDE

Edit content/posts/$slug/index.md. Put images beside it.

Preview drafts with
  ./hugo server -D

When publishing, set date to the publication day and draft to false.
Leave created alone. See WRITING.md for the full checklist.
GUIDE
