# Writing on Gooseworks

## Start a post

Start in the site checkout. Replace `my-post` with a short slug like
`cerebras`. Use lowercase letters, numbers and hyphens. Choose a name
that isn't already a directory under `~/gooseworks/`.

```sh
cd ~/gooseworks/site
./new_post.sh my-post
```

The script prints and runs these commands. To do it by hand, run them
instead of the script.

```sh
git worktree add -b post/my-post ../my-post HEAD
cd ../my-post
./hugo new posts/my-post
```

- `-b post/my-post` creates the branch. `HEAD` starts it at your current
  commit, including any unpublished site commits. Uncommitted edits stay
  in the original checkout. Starting from another post would include its history.
- `git worktree add` checks out that branch in a sibling directory. Both
  directories share Git history. Each has its own files and staging area.
- `./hugo new` creates `content/posts/my-post/index.md` from the
  [post template](archetypes/posts/index.md). You can run this command alone
  if you already have a worktree.

## Enter the worktree and preview

The script can only change its own directory. After it finishes, run the
`cd` it printed in your terminal. To find an existing post, use
`git worktree list`.

```sh
cd ~/gooseworks/my-post
./hugo server -D
```

Open http://localhost:1313/. The `-D` flag includes drafts. Add
`--port 1314` if another preview is using port 1313.

Edit `content/posts/my-post/index.md`. Put images beside it and link them
with `![Diagram](diagram.svg)`. Put two images on consecutive lines with
no blank line between them to display them side by side when space allows.
Hugo publishes referenced images and leaves unused bundle files out of the
site. Check direct download links in the build before publishing.

Write a short `description` for the post list, search engines and link
previews. If you leave it blank, Gooseworks uses the opening line.
Shared links use the Gooseworks card by default. For a custom preview,
put a 1200 × 630 `cover.jpg` or `cover.png` beside `index.md`. Hugo publishes
the cover even if you don't embed it in the post.

## Save a draft locally

Run these in the post worktree. Review the staged files before committing.

```sh
git status
git add -- content/posts/my-post
git diff --cached --stat
git commit -m "Draft my-post"
```

Repeat as you write. The public GitHub repository exposes any branch you
push, even when Hugo hides the draft from the website.

## Publish from the post worktree

1. For a new post, set `date` to the publication day. For a revision, keep
   the original `date` and use `lastmod` for a substantial update. Leave
   `created` alone. Use `YYYY-MM-DD` for all three fields.
2. Set `draft: false`. Check the title, description and tags.
3. Restart the preview with `./hugo server` and check the homepage.
4. Commit your final edits. Run `./publish.sh` in the post worktree to review.
5. When ready, run `./publish.sh --push`. It repeats the checks and asks
   for confirmation before pushing to GitHub's `main`.

`./publish.sh` fetches GitHub's `main`, checks the branch and builds into a
temporary directory. It shows the publication date, URL, commits and file
changes, then stops without pushing.

The script checks that changes under `content/posts/` stay in one post folder.
It rejects an empty article and checks local links and images in the rendered
body. It doesn't contact external sites or check section anchors.

Review **all** the commits. Any site work or earlier drafts in the branch
history will also be public. For a new post dated before today, type that
date to confirm it's intentional. Revisions get a yes/no confirmation.

### What the Git commands do

```sh
git fetch origin main
git log --oneline origin/main..HEAD
git diff --stat origin/main HEAD
```

`origin/main` tracks GitHub's last fetched commit. `HEAD` is your current
post commit. If GitHub has moved ahead, run `git merge origin/main` in the
post worktree, resolve any conflicts, preview again and rerun the script.

After confirmation the script publishes with one command.

```sh
git push origin HEAD:main
```

This advances GitHub's `main` to the reviewed commit without switching
worktrees. k8p checks for changes every ten minutes.

If local `main` is idle, the script runs `git fetch . origin/main:main`.
Here `.` means this repository. Git fast-forwards the local branch without
checking it out. If `main` is open in another worktree, go there and run
`git merge --ff-only origin/main` yourself.

## Clean up after publishing

Once you have verified the live post, return to the site checkout and
remove the finished worktree and its merged branch. The article remains
in `main`.

```sh
cd ~/gooseworks/site
git switch main
git worktree remove ../my-post
git branch -d post/my-post
```

Keep the folder name and publication date stable. For example, `my-post`
dated `2027-01-15` lives at `/posts/2027/my-post/`. You can change the title
freely. For a substantial revision, add a line like `lastmod: 2027-02-04`
to show an updated date.
