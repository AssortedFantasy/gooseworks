# Writing on Gooseworks

## Start a post

Start in the site checkout. Replace `my-post` with a short slug like
`cerebras`. Use lowercase letters, numbers and hyphens.

```sh
./new_post.sh my-post
```

The script prints and runs these commands. To do it by hand, run them
instead of the script.

```sh
git worktree add -b post/my-post ../gooseworks-my-post HEAD
cd ../gooseworks-my-post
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
cd ../gooseworks-my-post
./hugo server -D
```

Open http://localhost:1313/. The `-D` flag includes drafts. Add
`--port 1314` if another preview is using port 1313.

Edit `content/posts/my-post/index.md`. Put images beside it and link them
with `![Diagram](diagram.svg)`. Files in this folder can become public
with the post.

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

## Publish by hand

1. Set `date` to the publication day in `YYYY-MM-DD` format. Both dates
   start as the day you created the draft. Leave `created` alone.
2. Set `draft: false`. Check the title, description and tags.
3. Restart the preview with `./hugo server` and check the homepage.
4. Commit the final edits using the commands above.

Review everything the branch would bring into `main`, including site changes.

```sh
git log --oneline main..HEAD
git diff --stat main...HEAD
```

When everything is ready, go back to the site checkout. Start with a clean
working tree. The push sends the changes to GitHub. k8p checks `main` every
ten minutes.

```sh
cd ../gooseworks
git status
git switch main
git pull --ff-only
git merge --ff-only post/my-post
git push origin main
```

If the merge cannot fast-forward, stop before pushing. In the post worktree,
run `git merge main`, resolve any conflicts, then preview and review again.

## Clean up after publishing

From the site checkout on `main`, remove the finished worktree and its
merged branch. The article remains in `main`.

```sh
git worktree remove ../gooseworks-my-post
git branch -d post/my-post
```

Keep the folder name and publication date stable. For example, `my-post`
dated `2027-01-15` lives at `/posts/2027/my-post/`. You can change the title
freely. For a substantial revision, add a line like `lastmod: 2027-02-04`
to show an updated date.
