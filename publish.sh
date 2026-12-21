#!/usr/bin/env bash
set -euo pipefail

fail() { echo "$*" >&2; exit 1; }

[[ $# == 0 || ( $# == 1 && $1 == --push ) ]] || fail "Usage: ./publish.sh [--push]"
unset CDPATH
cd "$(dirname "$0")"

branch=$(git branch --show-current)
[[ $branch == post/* ]] || fail "Run ./publish.sh from the post/* worktree."
tip=$(git rev-parse HEAD)
status=$(git status --porcelain)
[[ -z $status ]] || fail "Commit your changes first. Run git status to review them."

git fetch --quiet origin main
base=$(git rev-parse origin/main)
[[ $tip != "$base" ]] || fail "This commit is already on origin/main."
git merge-base --is-ancestor "$base" "$tip" ||
    fail "Update this worktree with git merge origin/main, review the result and retry."

# Branch names can be abbreviated, e.g. post/rsa owns how-rsa-works.
post=$(git diff --find-renames --diff-filter=AM --name-only "$base" "$tip" -- content/posts |
    sed -n '\|^content/posts/[^/]*/index\.md$|p')
[[ -n $post && $post != *$'\n'* ]] ||
    fail "Expected one new or edited post. Review git diff --stat origin/main HEAD."
slug=$(basename "$(dirname "$post")")

# Read the explicit fields in the post template. Hugo can infer a missing date.
field() {
    awk -v key="$1:" 'NR == 1 { if ($0 != "---") exit; next }
        /^---$/ { exit }
        $1 == key && /^[a-z]/ { print $2; exit }' "$post"
}
[[ $(field draft) == false ]] || fail "Set draft: false in $post before publishing."
day=$(field date)
[[ $day =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] && date -d "$day" >/dev/null 2>&1 ||
    fail "Set date: YYYY-MM-DD in $post to a valid publication day."
today=$(date +%F)
[[ $day > $today ]] && fail "The publication date $day is in the future."

output=$(mktemp -d)
trap 'rm -rf -- "$output"' EXIT
if ! build=$(./hugo --minify --panicOnWarning --printPathWarnings -d "$output" 2>&1); then
    fail "$build"
fi
url="/posts/${day:0:4}/$slug/"
[[ -s "$output${url}index.html" ]] || fail "Hugo did not generate $url. Check $post."

printf '\n%s  %s  %s\n' "$branch" "$day" "$url"
if [[ $day != "$today" && $day == "$(field created)" ]]; then
    echo "The publication date still matches the original draft date. Check it before pushing."
fi
echo '$ git log --oneline origin/main..HEAD'
git --no-pager log --oneline "$base..$tip"
echo '$ git diff --stat origin/main HEAD'
git --no-pager diff --stat "$base" "$tip"
if [[ ${1:-} != --push ]]; then
    echo "Review only. Run ./publish.sh --push to publish."
    exit 0
fi

echo "This sends all commits above origin/main to the public repository."
if [[ $day == "$today" ]]; then
    read -r -p "Publish to main? [y/N] " answer && [[ $answer == [yY] ]] || fail "Cancelled."
else
    read -r -p "Type $day to publish with this date: " answer && [[ $answer == "$day" ]] || fail "Cancelled."
fi

[[ $(git rev-parse HEAD) == "$tip" ]] || fail "HEAD changed. Run ./publish.sh again."
echo '$ git push origin HEAD:main'
git push origin HEAD:main
echo "Pushed to GitHub. k8p checks main every ten minutes."

# Fast-forward an idle main without switching or editing another worktree.
if [[ -z $(git for-each-ref --format='%(worktreepath)' refs/heads/main) ]]; then
    echo '$ git fetch . origin/main:main'
    git fetch . origin/main:main || echo "Check your local main. The GitHub push succeeded."
else
    echo "In the main worktree, run git merge --ff-only origin/main to catch up."
fi
