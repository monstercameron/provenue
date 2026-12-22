#!/usr/bin/env python3
"""Write FILE.txt next to each archived FILE.html: tags dropped, entities decoded, one block per line. Usage: python3 -I html2txt.py FILE.html..."""
import sys, re, html
for p in sys.argv[1:]:
    s = open(p, encoding="utf-8", errors="replace").read()
    s = re.sub(r"(?is)<(script|style|noscript)\b.*?</\1>", " ", s)
    s = re.sub(r"(?i)</t[dh]>", " | ", s)
    s = re.sub(r"(?i)</(p|div|tr|li|h[1-6]|table|section)>|<br\s*/?>", "\n", s)
    s = html.unescape(re.sub(r"<[^>]+>", " ", s))
    lines = [re.sub(r"[ \t\u00a0\r]+", " ", l).strip() for l in s.split("\n")]
    open(re.sub(r"\.html?$", "", p) + ".txt", "w").write("\n".join(l for l in lines if l) + "\n")
