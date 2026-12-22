#!/usr/bin/env python3
"""Extract sections of a USLM US Code release (zip) to plain text.
Usage: extract_usc.py ZIP OUTDIR TITLE SEC [SEC...]   -> OUTDIR/s<SEC>.txt
Text is the release's own text; only whitespace/newlines are added at structural boundaries.
Notes (amendment history, inflation-adjustment notes) follow the statutory text after a marker line."""
import sys, os, zipfile, xml.etree.ElementTree as ET
BLOCK = {"section","subsection","paragraph","subparagraph","clause","subclause","item","subitem","chapeau","continuation",
         "p","heading","tr","note","notes","sourceCredit","table","quotedContent","flush"}
def text(el, out):
    t = el.tag.split("}")[-1]
    if t in BLOCK and t != "heading": out.append("\n")
    if el.text: out.append(el.text)
    for c in el:
        text(c, out)
        if c.tail: out.append(c.tail)
    if t in ("td", "th"): out.append(" | ")
    if t == "heading": out.append(". " if False else " ")
def norm(s): return "\n".join(l for l in (" ".join(x.split()) for x in s.split("\n")) if l)
def main():
    z, outdir, title, secs = sys.argv[1], sys.argv[2], sys.argv[3], set(sys.argv[4:])
    os.makedirs(outdir, exist_ok=True)
    zf = zipfile.ZipFile(z); found = set()
    for n in zf.namelist():
        if not n.endswith(".xml"): continue
        for _, el in ET.iterparse(zf.open(n)):
            if el.tag.split("}")[-1] != "section": continue
            i = el.get("identifier", "")
            s = i.rsplit("/s", 1)[-1] if i.startswith(f"/us/usc/t{title}/s") else None
            if s not in secs: continue
            law, notes = [], []
            for c in el:
                k = c.tag.split("}")[-1]
                text(c, notes if k in ("notes", "sourceCredit", "note") else law)
            with open(os.path.join(outdir, f"s{s}.txt"), "w") as f:
                f.write(norm("".join(law)) + "\n\n===== SOURCE CREDIT AND NOTES =====\n" + norm("".join(notes)) + "\n")
            found.add(s)
    miss = secs - found
    print("extracted", len(found), "missing", sorted(miss))
if __name__ == "__main__": main()
