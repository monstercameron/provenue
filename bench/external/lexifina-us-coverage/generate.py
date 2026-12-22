#!/usr/bin/env python3
"""Write cases.jsonl: the Florida cases of Lexifina's "US tax coverage check" (CC0). Run with an interpreter that has pyarrow (../cache/tc)."""
import json, os, sys, urllib.request
import pyarrow.parquet as pq
HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(HERE, "../cache/lexifina/cases.parquet")
URL = "https://raw.githubusercontent.com/lexifina/tax-calculator-benchmarks/HEAD/us-coverage/cases.parquet"
if not os.path.exists(P): os.makedirs(os.path.dirname(P), exist_ok=True); urllib.request.urlretrieve(URL, P)
def topic(c):
    if "212.0" in c and "125.0104" not in c: return "fl-sales"
    if "§ 201." in c or "§§ 201." in c: return "fl-docstamp"
    if any(x in c for x in ("§ 19", "§§ 19", "chs. 192", "art. VII")): return "property"
    return "other"
SKIP = {"schema", "id", "country", "year", "adults", "married", "children"}
def text(v):
    if isinstance(v, bool) or v is None: return v
    if isinstance(v, (int, float)): return repr(v)
    if isinstance(v, dict): return {k: text(x) for k, x in v.items()}
    return [text(x) for x in v] if isinstance(v, list) else v
out = []
for r in pq.read_table(P).to_pylist():
    if "Fla." not in r["citation"]: continue
    j = json.loads(r["input_json"]); body = j.get(j.get("entity"), {}) or {}; facts = {k: text(v) for k, v in {**j, **body}.items() if k not in SKIP | {"kind", "entity", j.get("entity")} and v not in (0, None, [], {}, False, "")}
    e = float(r["expected"]); tol = max(1.0, 0.005 * e)
    out.append(dict(id=f"lx-{r['case_id']}", topic=topic(r["citation"]), inputs=facts, quantity=json.loads(r["output_check"])["name_contains"], expected_usd=f"{e:.2f}", tolerance_usd=f"{tol:.2f}", tolerance_why="The dataset's own rule: $1 or 0.5 %, whichever is larger.",
        year=int(r["year"]), source="Lexifina tax-calculator-benchmarks, us-coverage (frozen 4 December 2026)", locator=f"cases.parquet, {r['case_id']}, {r['citation']}", agrees_with_authors_model=r["match"]))
with open(os.path.join(HERE, "cases.jsonl"), "w") as f:
    for c in out: f.write(json.dumps(c, ensure_ascii=False) + "\n")
print(len(out), "cases")
