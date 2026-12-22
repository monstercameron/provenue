#!/usr/bin/env python3
"""Check the text files in law/ that were made from a download (a PDF, a web page, a workbook) and that the constants quote.

law/MANIFEST.tsv holds the checksums of the downloads. It says nothing about the text made from them, so a changed text file would pass the check of the
quotes as long as the quote is still there. law/TEXTS.tsv holds a checksum for each of those files. It does not show that the text is a true copy of the
download: review 008 made the text of 74 PDF files again and found every quote in it.

Usage: textcheck.py         # fail on a changed, missing or unlisted text file
       textcheck.py --add   # list new files; never changes the checksum of a listed one
"""
import hashlib, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "law"
LIST = ROOT / "TEXTS.tsv"

def digest(p): return hashlib.sha256((ROOT / p).read_bytes()).hexdigest()

def main():
    downloads = {l.split("\t")[1] for l in (ROOT / "MANIFEST.tsv").read_text().splitlines()[1:] if l.startswith("OK\t")}
    here = {str(p.relative_to(ROOT)) for p in ROOT.rglob("*.txt")} - downloads
    listed = dict(l.split("\t") for l in LIST.read_text().splitlines()[1:]) if LIST.exists() else {}
    new = sorted(here - set(listed))
    if "--add" in sys.argv[1:]:
        listed.update((p, digest(p)) for p in new)
        LIST.write_text("path\tsha256\n" + "".join(f"{p}\t{s}\n" for p, s in sorted(listed.items())))
        print(f"textcheck: {len(new)} text files added"); new = []
    bad = [f"{p}: not in law/TEXTS.tsv; run tools/textcheck.py --add" for p in new]
    for p, s in sorted(listed.items()):
        if p not in here: bad.append(f"{p}: listed but missing")
        elif digest(p) != s: bad.append(f"{p}: changed since it was made")
    print("\n".join(bad + [f"textcheck: {len(listed)} text files made from downloads, {len(bad)} problems"]))
    return 1 if bad else 0

if __name__ == "__main__": sys.exit(main())
