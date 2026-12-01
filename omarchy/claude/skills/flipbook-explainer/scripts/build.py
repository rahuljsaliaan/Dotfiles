#!/usr/bin/env python3
"""Build a flipbook-explainer page from its content.

You write only the content: the hero, the part covers, the sections and the footer (what goes inside
<div class="wrap">). This script wraps it in the shared theme (assets/flipbook.css), the icon sprite
(assets/icons.svg) and the runtime (assets/flipbook.js), so every page looks the same and nothing
of the theme is re-typed. It also checks the content for the mistakes that break a page.

    python3 build.py content.html out.html --title "Payment Retries"
    python3 build.py content.html out.html --title "..." --artifact        # for the claude.ai Artifact tool
    python3 build.py content.html out.html --title "..." --extra-css my.css --extra-js my.js

--artifact writes the page the way the Artifact tool publishes it: no <!doctype>/<html>/<head>/<body>
(it adds its own skeleton). Without it the file is a full document, for opening locally or with Lavish.
Exit status 1 when a check fails (the page is still written, so you can look at it).
"""
import argparse
import html
import re
import sys
from html.parser import HTMLParser
from pathlib import Path

ASSETS = Path(__file__).resolve().parent.parent / "assets"
FONTS = ("https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700"
         "&family=JetBrains+Mono:wght@500;700&family=Space+Grotesk:wght@500;600;700&display=swap")
# Dark unless the viewer chose light before (the same key the user's Lavish pages use).
THEME_BOOT = ("<script>(function(){var t='dark';try{var s=localStorage.getItem('lavish-theme');"
              "if(s==='light'||s==='dark')t=s;}catch(e){}"
              "document.documentElement.setAttribute('data-theme',t);})();</script>")
# Hash ids a host page already uses for itself; a page id with one of these names never opens.
RESERVED_IDS = {"settings"}
VOID = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "source", "track", "wbr"}


class Checker(HTMLParser):
    """Collects what the checks need: ids, icon and marker references, and each scene's keys."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.ids = []
        self.uses = []
        self.markers = []
        self.depth = 0
        self.scenes = []          # [{"start": depth, "k": set(), "on": [(line, keys)], "line": n}]
        self.open_scenes = []
        self.h1 = 0
        self.hero = False
        self.sections = 0

    def _attrs(self, tag, attrs):
        a = dict(attrs)
        line = self.getpos()[0]
        if a.get("id"):
            self.ids.append((a["id"], line))
        if tag == "use" and a.get("href", "").startswith("#"):
            self.uses.append((a["href"][1:], line))
        for v in a.values():
            if v and "url(#" in v:
                self.markers += [(m, line) for m in re.findall(r"url\(#([\w-]+)\)", v)]
        cls = (a.get("class") or "").split()
        if tag == "h1":
            self.h1 += 1
        if "hero" in cls:
            self.hero = True
        if tag == "section":
            self.sections += 1
        if self.open_scenes:
            sc = self.open_scenes[-1]
            if a.get("data-k"):
                sc["k"].update(a["data-k"].split())
            if a.get("data-on") is not None:
                sc["on"].append((line, a["data-on"].split()))
        return cls

    def handle_starttag(self, tag, attrs):
        cls = self._attrs(tag, attrs)
        if tag in VOID:
            return
        self.depth += 1
        if "scene" in cls:
            sc = {"start": self.depth, "k": set(), "on": [], "line": self.getpos()[0]}
            self.scenes.append(sc)
            self.open_scenes.append(sc)

    def handle_startendtag(self, tag, attrs):
        self._attrs(tag, attrs)

    def handle_endtag(self, tag):
        if tag in VOID:
            return
        if self.open_scenes and self.open_scenes[-1]["start"] == self.depth:
            self.open_scenes.pop()
        self.depth -= 1


def check(content, sprite):
    problems, warnings = [], []
    c = Checker()
    c.feed(content)
    defined = set(re.findall(r'id="([\w-]+)"', sprite))
    seen = {}
    for i, line in c.ids:
        if i in seen:
            problems.append(f"line {line}: id '{i}' is used twice (first on line {seen[i]})")
        seen.setdefault(i, line)
        if i in RESERVED_IDS:
            problems.append(f"line {line}: id '{i}' is reserved by the host page's own links; rename it")
    local = {i for i, _ in c.ids}
    for ref, line in c.uses:
        if ref not in defined and ref not in local:
            problems.append(f"line {line}: <use href=\"#{ref}\"> names no icon (see references/components.md for the icon list)")
    for ref, line in c.markers:
        if ref not in defined and ref not in local:
            problems.append(f"line {line}: url(#{ref}) names no marker or gradient")
    for sc in c.scenes:
        if not sc["on"]:
            warnings.append(f"line {sc['line']}: a .scene with no beats (<li data-on=...>): it will not step")
        for line, keys in sc["on"]:
            missing = [k for k in keys if k not in sc["k"]]
            if missing:
                problems.append(f"line {line}: beat lights {missing}, which no data-k in its scene has")
    if not c.hero:
        problems.append("no <header class=\"hero\">: the book needs a start page")
    if c.h1 != 1:
        warnings.append(f"{c.h1} <h1> elements: the hero's <h1> is the book's title; use exactly one")
    if c.sections == 0:
        problems.append("no <section>: every page after the start is a section")
    if re.search(r"font-size\s*:\s*(?:[0-9]|1[01])(?:\.\d+)?px", content):
        warnings.append("an inline font-size under 12px: text is kept readable; give the diagram room instead")
    return problems, warnings


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("content", help="the page's content: hero, part covers, sections, footer")
    ap.add_argument("out", help="where to write the finished page (.html)")
    ap.add_argument("--title", required=True, help="the page <title>: a name of two to four words")
    ap.add_argument("--book-title", help="the title in the book's top bar (default: the hero's <h1>)")
    ap.add_argument("--artifact", action="store_true", help="write it for the claude.ai Artifact tool (no doctype/html/head/body)")
    ap.add_argument("--extra-css", action="append", default=[], help="a page's own CSS, after the theme")
    ap.add_argument("--extra-js", action="append", default=[], help="a page's own script, before the runtime")
    a = ap.parse_args()

    content = Path(a.content).read_text(encoding="utf-8")
    css = (ASSETS / "flipbook.css").read_text(encoding="utf-8")
    sprite = (ASSETS / "icons.svg").read_text(encoding="utf-8")
    js = (ASSETS / "flipbook.js").read_text(encoding="utf-8")
    extra_css = "\n".join(Path(p).read_text(encoding="utf-8") for p in a.extra_css)
    extra_js = "\n".join(f"<script>\n{Path(p).read_text(encoding='utf-8')}\n</script>" for p in a.extra_js)

    problems, warnings = check(content, sprite)

    title = html.escape(a.title)
    wrap_attr = f' data-book-title="{html.escape(a.book_title, quote=True)}"' if a.book_title else ""
    head = (
        f"<title>{title}</title>\n"
        '<meta name="claude:viewport-fit-sides" content="cover">\n'
        '<meta name="viewport" content="width=device-width, initial-scale=1">\n'
        f"{THEME_BOOT}\n"
        '<link rel="preconnect" href="https://fonts.googleapis.com">\n'
        '<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n'
        f'<link rel="stylesheet" href="{FONTS}">\n'
        f"<style>\n{css}\n{extra_css}\n</style>\n"
    )
    body = (
        f"{sprite}\n<div class=\"wrap\"{wrap_attr}>\n{content.strip()}\n</div>\n"
        f"{extra_js}\n<script>\n{js}\n</script>\n"
    )
    if a.artifact:
        page = head + "\n" + body
    else:
        page = ('<!doctype html>\n<html lang="en" data-theme="dark">\n<head>\n<meta charset="utf-8">\n'
                + head + "</head>\n<body>\n" + body + "</body>\n</html>\n")
    Path(a.out).write_text(page, encoding="utf-8")

    for w in warnings:
        print(f"warning: {w}", file=sys.stderr)
    for p in problems:
        print(f"problem: {p}", file=sys.stderr)
    kb = len(page.encode("utf-8")) / 1024
    print(f"wrote {a.out} ({kb:.0f} KB){' — fix the problems above' if problems else ''}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
