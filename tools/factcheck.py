#!/usr/bin/env python3
"""Check the blind fact lists in research/facts/: every quote is in the file that it names. Usage: tools/factcheck.py"""
import html, json, pathlib, re, sys, zipfile
ROOT = pathlib.Path(__file__).resolve().parent.parent
flat = lambda s: re.sub(r"\s+", " ", s)


def text(p):
    if not p.is_file(): return ""
    if p.suffix != ".zip": return flat(p.read_text(errors="replace"))
    with zipfile.ZipFile(p) as z:  # the official XML of a whole title: compare without its tags
        return flat(" ".join(html.unescape(re.sub(r"<[^>]+>", "", z.read(n).decode(errors="replace"))) for n in z.namelist()))


cache, bad, quotes, rules = {}, 0, 0, set()
for f in sorted((ROOT / "research/facts").glob("[0-9]*.json")):
    for r in json.loads(f.read_text()):
        rules.add(r["id"])
        for part in ("amount", "conditions", "exceptions"):
            for x in r.get(part, []):
                if not x.get("quote"): continue
                quotes += 1
                src = ROOT / x["file"]
                if x["file"] not in cache: cache[x["file"]] = text(src)
                if flat(x["quote"]) not in cache[x["file"]]:
                    bad += 1; print(f"{f.name} {r['id']}: not in {x['file']}: {x['quote'][:90]}")
print(f"{len(rules)} rules, {quotes} quotes, {bad} not found")
sys.exit(bad > 0)
