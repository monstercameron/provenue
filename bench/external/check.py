#!/usr/bin/env python3
"""Validate every case file under bench/external against research/ORACLE_FORMAT.md and print counts per source and topic."""
import collections, glob, json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
TOPICS = set("fed-withholding fica self-employment futa corporate-income individual-income aca-4980h fl-sales fl-corporate fl-reemployment fl-docstamp property other".split())
DEC = re.compile(r"-?\d+(\.\d+)?")
def no_float(x):
    if isinstance(x, float): return False
    if isinstance(x, dict): return all(map(no_float, x.values()))
    return all(map(no_float, x)) if isinstance(x, list) else True
bad = 0; total = collections.Counter(); ids = collections.defaultdict(set)
files = [p for name in ("cases.jsonl", "edges.jsonl") for p in glob.glob(os.path.join(HERE, "*", name))]
for p in sorted(files):
    src = os.path.basename(os.path.dirname(p)); n = collections.Counter()
    for i, line in enumerate(open(p), 1):
        c = json.loads(line); e = []
        if c["id"] in ids[src]: e.append("duplicate id")
        ids[src].add(c["id"])
        if c["topic"] not in TOPICS: e.append("topic")
        if not (isinstance(c["inputs"], dict) and c["inputs"] and no_float(c["inputs"])): e.append("inputs")
        for k in ("expected_usd", "tolerance_usd"):
            if not (isinstance(c[k], str) and DEC.fullmatch(c[k])): e.append(k)
        if not (isinstance(c["year"], int) and c["tolerance_why"] is not None and c["source"] and c["locator"]): e.append("year/source/locator")
        if e: bad += 1; print(f"{src}:{i}: {c['id']}: {e}")
        n[c["topic"]] += 1; total[c["topic"]] += 1
    if not os.path.exists(os.path.join(HERE, src, "README.md")): bad += 1; print(src, "has no README.md")
    print(f"{src:34s} {sum(n.values()):6d}  " + ", ".join(f"{k} {v}" for k, v in sorted(n.items())))
print(f"{'total':34s} {sum(total.values()):6d}  " + ", ".join(f"{k} {v}" for k, v in sorted(total.items())))
sys.exit(1 if bad else 0)
