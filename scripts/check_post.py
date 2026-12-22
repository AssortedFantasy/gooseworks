"""Check the rendered article body and its local links without making requests."""

import sys
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urljoin, urlsplit


class Article(HTMLParser):
    def __init__(self):
        super().__init__()
        self.in_body = False
        self.has_content = False
        self.canonical = ""
        self.links = set()

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "link" and attrs.get("rel") == "canonical":
            self.canonical = attrs["href"]
        if tag == "div" and "prose" in attrs.get("class", "").split():
            self.in_body = True
        if self.in_body:
            if tag == "img" and not attrs.get("src"):
                sys.exit("An image in the article has no source.")
            if tag in ("img", "math", "svg", "video", "audio"):
                self.has_content = True
            for key in ("src", "href"):
                if key in attrs:
                    self.links.add(attrs[key])

    def handle_data(self, text):
        if self.in_body and text.strip():
            self.has_content = True

    def handle_endtag(self, tag):
        if tag == "article":
            self.in_body = False


root = Path(sys.argv[1])
url = sys.argv[2]
article = Article()
article.feed((root / url.lstrip("/") / "index.html").read_text(encoding="utf-8"))
if not article.has_content:
    sys.exit(f"Empty article at {url}. Add content below the front matter.")

origin = urlsplit(article.canonical)
if origin.path != url:
    sys.exit(f"Expected the canonical URL to point to {url}.")
for link in sorted(article.links):
    target = urlsplit(urljoin(article.canonical, link))
    if target.scheme not in ("http", "https") or target.netloc != origin.netloc:
        continue
    path = root / unquote(target.path).lstrip("/")
    if path.is_dir():
        path /= "index.html"
    if not path.is_file():
        sys.exit(f"Missing local link or image in {url}: {link}")
