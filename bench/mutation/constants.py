#!/usr/bin/env python3
"""Put wrong numbers into the table of legal constants and see whether tools/lawcheck.py objects.

usage: python3 bench/mutation/constants.py [-o results.json]

Three faults, tried on every constant:
  off by one     the stored number is one unit too high, the quoted text is right
  digits swapped two neighbouring digits are swapped, the same way in the stored number and in its printed form (a consistent typing error)
  wrong row      number and printed form come from another constant of the same unit, the quote stays (a value read from the wrong line)
"""
import argparse, collections, json, pathlib, random, re, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import lawcheck

ap = argparse.ArgumentParser()
ap.add_argument("-o", default=str(ROOT / "bench/mutation/constants.json"))
args = ap.parse_args()
params = json.loads((ROOT / "kernel/testdata/params.json").read_text())
rnd, texts, out = random.Random(1), {}, []


def swapped(shown):
    spots = [i for i in range(len(shown) - 1) if shown[i].isdigit() and shown[i + 1].isdigit() and shown[i] != shown[i + 1]]
    if not spots:
        return None
    i = rnd.choice(spots)
    return shown[:i] + shown[i + 1] + shown[i] + shown[i + 2:]


for p in params:
    tries = {"off by one": p | {"value": p["value"] + 1}}
    if t := swapped(p["shown"]):
        try:
            v = lawcheck.convert(t, p["unit"])
            if v.denominator == 1 and v != p["value"]:
                tries["digits swapped"] = p | {"value": int(v), "shown": t}
        except Exception:
            pass
    others = [q for q in params if q["unit"] == p["unit"] and q["value"] != p["value"]]
    if others:
        q = rnd.choice(others)
        tries["wrong row"] = p | {"value": q["value"], "shown": q["shown"]}
    for op, m in tries.items():
        out.append({"rule": p["name"], "op": op, "from": p["shown"], "to": m["shown"] if op != "off by one" else str(m["value"]), "caught": bool(lawcheck.check(m, texts)), "quote": p["quote"]})
for op in ("off by one", "digits swapped", "wrong row"):
    c = collections.Counter(m["caught"] for m in out if m["op"] == op)
    print(f"{op}: {c[True]} of {c.total()} caught")
for m in out:
    if not m["caught"]:
        print(f"MISSED {m['op']}: {m['rule']}: {m['from']} -> {m['to']}, quote: {m['quote'][:140]}")
pathlib.Path(args.o).write_text(json.dumps([{k: v for k, v in m.items() if k != "quote"} for m in out], indent=0) + "\n")
