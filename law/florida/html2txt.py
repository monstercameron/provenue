#!/usr/bin/env python3
"""Convert archived Florida HTML (statute chapters, web pages) to readable text.
Usage: html2txt.py IN.html OUT.txt      # one file
       html2txt.py                      # every statutes/chNNN.html -> statutes/txt/chNNN.txt
Block elements start a new line; table cells are joined by ' | '. No words or numbers are altered; footnote markers
become [note N] and a space separates a whole number from the fraction that follows it."""
import sys, os, re, glob
from html.parser import HTMLParser
BLOCK = {"div", "p", "tr", "table", "h1", "h2", "h3", "h4", "h5", "h6", "li", "ul", "ol", "br", "section", "article", "hr", "dt", "dd"}
SKIP = {"script", "style", "noscript", "head"}
class P(HTMLParser):
    def __init__(s): super().__init__(convert_charrefs=True); s.o = []; s.skip = 0
    def handle_starttag(s, t, a):
        if t in SKIP: s.skip += 1
        elif t in BLOCK: s.o.append("\n")
        elif t in ("td", "th"): s.o.append(" | ")
    def handle_startendtag(s, t, a):
        if t in BLOCK: s.o.append("\n")
    def handle_endtag(s, t):
        if t in SKIP: s.skip = max(0, s.skip - 1)
        elif t in BLOCK: s.o.append("\n")
    def handle_data(s, d):
        if not s.skip: s.o.append(re.sub(r"\s+", " ", d))
def convert(src, dst):
    h = open(src, encoding="utf-8", errors="replace").read()
    if "statutes" in src:                      # drop site navigation around the chapter text
        i = h.find('<div class="Chapter"'); h = h[i:] if i > 0 else h
    h = re.sub(r'<sup>\s*<a href="#(\d+)">\s*\d+\s*</a>\s*</sup>', r"[note \1]", h)   # editorial footnote markers, not law
    h = re.sub(r'(\d)(<span class="Fraction")', r"\1 \2", h)                      # "5" + fraction "1/2" -> "5 1/2", not "51/2"
    p = P(); p.feed(h); t = "".join(p.o)
    t = re.sub(r"\n((?:\[note \d+\])+)(\d{3}\.\d+)", r"\n\2 \1", t)
    t = re.sub(r"[ \u2003\u2002\u00a0]+", " ", t)
    t = "\n".join(l.strip() for l in t.split("\n") if l.strip(" |"))
    t = re.sub(r"\n(\d{3}\.\d+ )", r"\n\n\1", t)
    os.makedirs(os.path.dirname(os.path.abspath(dst)), exist_ok=True)
    open(dst, "w", encoding="utf-8").write(t + "\n"); return len(t)
if __name__ == "__main__":
    if len(sys.argv) == 3: print(convert(*sys.argv[1:]))
    else:
        root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "statutes")
        for f in sorted(glob.glob(root + "/ch*.html")):
            print(os.path.basename(f), convert(f, os.path.join(root, "txt", os.path.basename(f)[:-5] + ".txt")))
