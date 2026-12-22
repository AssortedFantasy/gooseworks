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

# Count whole bundles, including deleted files and both sides of a rename.
slug=$(git -c core.quotePath=false diff --no-renames --name-only "$base" "$tip" -- content/posts/ |
    cut -d/ -f3 | sort -u)
[[ $slug =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] ||
    fail "Expected changes in one post folder. Review git diff --stat origin/main HEAD."
post="content/posts/$slug/index.md"
[[ -f $post ]] || fail "Missing $post. Use a separate site change to remove a post."

# Read the explicit fields in the post template. Hugo can infer a missing date.
field() {
    awk -v key="$1:" '{ sub(/\r$/, "") }
        NR == 1 { if ($0 != "---") exit; next }
        /^---$/ { exit }
        $1 == key && /^[a-z]/ {
            sub(/^[a-z]+:[[:space:]]*/, "")
            sub(/[[:space:]]*(#.*)?$/, "")
            print
            exit
        }'
}
[[ $(field draft < "$post") == false ]] || fail "Set draft: false in $post before publishing."
day=$(field date < "$post")
[[ -n $day ]] || fail "Set date: YYYY-MM-DD in $post."
for key in date created lastmod; do
    value=$(field "$key" < "$post")
    [[ -n $value ]] || continue
    [[ $value =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] && date -d "$value" >/dev/null 2>&1 ||
        fail "Use a valid YYYY-MM-DD for $key in $post."
done
today=$(date +%F)
[[ $day > $today ]] && fail "The publication date $day is in the future."

action=Publish
if previous=$(git show "$base:$post" 2>/dev/null) && [[ $(field draft <<< "$previous") != true ]]; then
    action=Update
    original=$(field date <<< "$previous")
    [[ $day == "${original%%T*}" ]] ||
        fail "Keep the original publication date (${original%%T*}). Use lastmod for revisions."
fi

output=$(mktemp -d)
trap 'rm -rf -- "$output"' EXIT
if ! build=$(./hugo --minify --panicOnWarning --printPathWarnings -d "$output" 2>&1); then
    fail "$build"
fi
url="/posts/${day:0:4}/$slug/"
[[ -s "$output${url}index.html" ]] || fail "Hugo did not generate $url. Check $post."
python3 scripts/check_post.py "$output" "$url"

printf '\n%s  %s  %s  %s\n' "$action" "$branch" "$day" "$url"
if [[ $action == Publish && $day != "$today" && $day == "$(field created < "$post")" ]]; then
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
if [[ $action == Update || $day == "$today" ]]; then
    read -r -p "$action on main? [y/N] " answer && [[ $answer == [yY] ]] || fail "Cancelled."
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
