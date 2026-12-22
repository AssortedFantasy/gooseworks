# Working on Gooseworks

## Local checkouts

On Linux x86-64 (including Ubuntu on WSL), install Git, curl, tar and
coreutils. The publishing checks also use Python 3 (standard library only).
Keep the site and post worktrees together under `~/gooseworks/`.
For a fresh checkout, run

```sh
git clone https://github.com/AssortedFantasy/gooseworks.git ~/gooseworks/site
```

Run Git and Hugo commands inside a checkout. From `~/gooseworks/site`,
`./new_post.sh my-post` creates `~/gooseworks/my-post` on branch
`post/my-post`. Run `git worktree list` in either checkout to see them all.

## Preview a checkout

```sh
cd ~/gooseworks/site
./hugo version
./hugo server -D
```

Open http://localhost:1313/. Use `--port 1314` for a second worktree.
Omit `-D` to hide drafts. See [WRITING.md](WRITING.md) for the post workflow.

Use `./hugo` for this project. It reads [.hugo-version](.hugo-version) and
downloads the official Linux amd64 archive on first use. It verifies the
release SHA-256 checksum before installing the binary under
`~/.local/share/gooseworks/hugo/<version>/hugo`. Worktrees share that cache.
Bare `hugo` still runs the system package. The site uses plain CSS.

## Design and search

Hugo bundles three files from `assets/css/` into one stylesheet. Edit
`main.css` for the layout, colours and post list, `prose.css` for article
content, and `fonts.css` for the local fonts in `static/fonts/`. The fonts
are Latin WOFF2 subsets from Google Fonts with their licenses alongside.

`layouts/home.json` builds the post index at `/index.json`. It uses the
same `post-entry.html` partial as the homepage. The browser loads the index
on the first search and filters it locally. Previewing with `-D` includes
drafts in both the listing and search.

## Metadata and feeds

`layouts/_partials/metadata.html` generates the page description, canonical
URL, link preview and article data. The default card is `assets/share.png`.
The homepage lists every post, so `/posts/` points to `/` as its canonical
URL and stays out of `/sitemap.xml`. Both pages still work.

The posts feed lives at `/posts/index.xml`. Existing subscriptions to
`/index.xml` get the same feed. Each individual tag links to its own feed.

## Check a change

Build both modes in fresh directories so stale drafts cannot affect the result.

```sh
./hugo --minify --panicOnWarning --destination "$(mktemp -d)"
./hugo -D --panicOnWarning --destination "$(mktemp -d)"
```

## Publishing and Hugo upgrades

Every ten minutes, cron on k8p checks GitHub's `main`. For a new commit,
`gooseworks_conf/scripts/gooseworks_update_build.sh` builds in a staging
directory and syncs to nginx's web root after a successful build.
Cloudflare Tunnel connects the public site to nginx. Local `public/` is
never uploaded.

To upgrade, change `.hugo-version` to an exact release (without a leading
`v`), run the checks above and preview the site. Before pushing to `main`,
copy the verified binary to the same versioned directory on k8p from WSL.

```sh
version=$(cat .hugo-version)
dir=".local/share/gooseworks/hugo/$version"
rsync -a --mkpath "$HOME/$dir/hugo" "k8p:$dir/"
```

The deployment script uses the version in the checked-out commit. A missing
or mismatched binary stops the build before the live files change. Cron
retries on the next run. Keep older versions available for rollbacks.
