#!/usr/bin/env python3
"""Check research/federal.json without using the code that built it.

Usage: python3 -I law/federal/check_quotes.py   (from any directory)

1. Structure: the fields and allowed values of research/SCHEMA.md.
2. Quotes: each is at most 300 characters and appears, ignoring whitespace
   differences only, in the archived file it names.
3. Values: a number in `parameters` should be visible in the quote it points to.
   Values that are not are LISTED, not failed: some are sums, fractions or
   counts that the unit text explains.
4. Private strings: no home-directory paths and no email addresses.
Exit status is 1 if 1, 2 or 4 fails.
"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FIELDS = ("id name jurisdiction category imposed_on collected_by form due applies_when not_when effective "
          "parameters formula rounding sources edge_cases worked_examples kernel kernel_reason confidence "
          "confidence_reason").split()
CATEGORIES = set("payroll income sales property excise transfer fee information withholding".split())
norm = lambda s: re.sub(r"\s+", " ", s).strip()
bad, unseen, texts, quotes = [], [], {}, 0


def leaves(value):
    if isinstance(value, dict):
        for v in value.values():
            yield from leaves(v)
    elif isinstance(value, list):
        for v in value:
            yield from leaves(v)
    elif value is not None:
        yield str(value)


def visible(number, quote):
    """True if the number is printed in the quote as itself, a percentage or cents."""
    printed = {float(x.replace(",", "")) for x in re.findall(r"\d[\d,]*\.?\d*|\.\d+", quote) if x.strip(",.")}
    printed |= {float("0" + x) for x in re.findall(r"(?<!\d)\.\d+", quote)}
    n = float(number)
    return n == 0 or any(abs(p - f * n) < 1e-9 * max(1, p) for p in printed for f in (1, 100))


raw = (ROOT / "research/federal.json").read_text()
records = json.loads(raw)
ids = [r["id"] for r in records]
if len(ids) != len(set(ids)):
    bad.append("duplicate ids")
for pattern in (r"/home/", r"/Users/", r"[\w.]+@[\w]+\.\w+"):
    if re.search(pattern, raw):
        bad.append("private string: " + pattern)
for r in records:
    rid = r["id"]
    bad += [f"{rid}: missing {f}" for f in FIELDS if f not in r]
    if not re.fullmatch(r"fed-[a-z0-9-]+", rid): bad.append(f"{rid}: id")
    if r["category"] not in CATEGORIES: bad.append(f"{rid}: category {r['category']}")
    if r["kernel"] not in ("yes", "no") or not r["kernel_reason"]: bad.append(f"{rid}: kernel")
    if r["confidence"] not in ("high", "medium", "low") or not r["confidence_reason"]: bad.append(f"{rid}: confidence")
    if not r["sources"]: bad.append(f"{rid}: no sources")
    for i, s in enumerate(r["sources"]):
        quotes += 1
        q, path = norm(s["quote"]), ROOT / "law" / s["archived_path"]
        if not q or len(s["quote"]) > 300: bad.append(f"{rid}[{i}]: quote length {len(s['quote'])}")
        if not s["url"].startswith("https://") or not s["citation"]: bad.append(f"{rid}[{i}]: url or citation")
        if not path.is_file():
            bad.append(f"{rid}[{i}]: no file {s['archived_path']}")
            continue
        if path not in texts: texts[path] = norm(path.read_text(errors="replace"))
        if q not in texts[path]: bad.append(f"{rid}[{i}]: quote not in {s['archived_path']}: {q[:70]}")
    for name, p in r["parameters"].items():
        i = p["source_index"]
        if not (isinstance(i, int) and 0 <= i < len(r["sources"])):
            bad.append(f"{rid}.{name}: source_index {i}")
            continue
        many = isinstance(p["value"], (dict, list))
        quote = " ".join(s["quote"] for s in r["sources"]) if many or "table" in name else r["sources"][i]["quote"]
        for v in leaves(p["value"]):
            if isinstance(p["value"], float): bad.append(f"{rid}.{name}: float value")
            if re.fullmatch(r"\d+(\.\d+)?", v) and not visible(v, quote):
                unseen.append(f"{rid}.{name} = {v} | {p['unit'][:60]} | {r['sources'][i]['quote'][:80]}")

print(f"{len(records)} records, {quotes} quotes checked in {len(texts)} archived files")
print(f"{len(unseen)} parameter values not printed in their quote:")
print("\n".join("  " + u for u in unseen))
print(f"{len(bad)} failures")
print("\n".join("  " + b for b in bad))
sys.exit(bool(bad))
