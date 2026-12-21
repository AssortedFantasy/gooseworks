# Writing on Gooseworks

## Start a draft

Run these commands from the repository root. Replace `my-post` with a short
slug like `cerebras`. Use lowercase letters, numbers and hyphens.

```sh
./new_post.sh my-post
```

The script prints and runs `./hugo new posts/my-post`. Either command creates
`content/posts/my-post/index.md` from [the post template](archetypes/posts/index.md).
Run just one. Both work in your current checkout and leave Git alone.

To work on a post separately, create a worktree **before** running the script.
Start from the branch with the site changes you want in the draft.

```sh
git worktree add -b post/my-post ../gooseworks-my-post HEAD
cd ../gooseworks-my-post
```

## Write and preview

Edit `index.md`. Put images beside it and link them with
`![Diagram](diagram.svg)`. Hugo treats the folder as one article.
Files in this folder can become public with the post.

```sh
./hugo server -D
```

Open http://localhost:1313/. The `-D` flag includes drafts. Use
`--port 1314` if another worktree is already using port 1313.

## Publish by hand

1. Set `date` to the publication day in `YYYY-MM-DD` format. Both dates start
   as the day you created the draft. Leave `created` alone.
2. Set `draft: false`. Check the title, one-sentence description and tags.
3. Restart the preview with `./hugo server` and check the post on the homepage.
4. Commit the post. Review what will go to `main`, merge it and push `main`
   to GitHub. k8p checks for changes every ten minutes.

A post in `content/posts/my-post/` with `date: 2027-01-15` appears at
`/posts/2027/my-post/`. Keep the folder name and publication date stable.
You can change the title freely. For a substantial revision, add a line like
`lastmod: 2027-02-04` to show an updated date.

The GitHub repository is public. A draft stays off the website, but anyone
can read its source if you push its branch.
