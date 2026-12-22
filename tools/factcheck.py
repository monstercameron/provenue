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


cache, bad, quotes, rules, seen = {}, 0, 0, set(), {}
for f in sorted((ROOT / "research/facts").glob("[0-9]*.json")):
    before, records = quotes, json.loads(f.read_text())
    for r in records:
        rules.add(r["id"])
        for part in ("amount", "conditions", "exceptions"):
            for x in r.get(part, []):
                if not x.get("quote"):
                    bad += 1; print(f"{f.name} {r['id']}: a fact without a quote"); continue
                quotes += 1
                src = ROOT / x["file"]
                if x["file"] not in cache: cache[x["file"]] = text(src)
                if flat(x["quote"]) not in cache[x["file"]]:
                    bad += 1; print(f"{f.name} {r['id']}: not in {x['file']}: {x['quote'][:90]}")
    seen[f.name] = [len(records), quotes - before]
# The lists are finished. A missing file or a shorter list is an error, not a smaller number.
for name, want in json.loads((ROOT / "research/facts/inventory.json").read_text()).items():
    if seen.get(name) != want:
        bad += 1; print(f"{name}: {seen.get(name)} records and quotes, the inventory has {want}")
print(f"{len(rules)} rules, {quotes} quotes, {bad} problems")
sys.exit(bad > 0)
