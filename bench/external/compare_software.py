#!/usr/bin/env python3
"""Compare the two independent packages with each other on the shared households. Prints counts and every kind of disagreement,
and marks each case on which the packages differ with a `disputed` field (the expected values are not changed). Run after both generators."""
import json, os
from collections import defaultdict
HERE = os.path.dirname(os.path.abspath(__file__))
def load(d): return {c["id"].split("26-", 1)[1]: c for c in map(json.loads, open(os.path.join(HERE, d, "cases.jsonl")))}
a, b = load("policyengine-us"), load("tax-calculator"); stats = defaultdict(lambda: [0, 0, 0.0]); worst = defaultdict(list)
def cmp(k, name, x, y, tol, inp):
    s = stats[name]; s[0] += 1; d = x - y
    if abs(d) > tol: s[1] += 1; s[2] = max(s[2], abs(d)); worst[name].append((abs(d), k, x, y))
for k in a.keys() & b.keys():
    cmp(k, k.split("-")[0] + " " + a[k]["quantity"], float(a[k]["expected_usd"]), float(b[k]["expected_usd"]), float(a[k]["tolerance_usd"]) + 0.02, a[k]["inputs"])
for k, c in b.items():
    if c["quantity"] == "fica_employee_plus_employer_all_earners" and "spouse_wages_usd" not in c["inputs"]:
        base = k[: -len(c["quantity"])]; x = sum(float(a[base + q]["expected_usd"]) for q in ("social_security_tax_employee", "social_security_tax_employer", "medicare_tax_employee_without_additional", "medicare_tax_employer"))
        cmp(k, "payroll sum of the four FICA parts", x, float(c["expected_usd"]), 0.1 + 2e-6 * float(c["inputs"]["wages_usd"]), c["inputs"])
for n, (t, m, w) in sorted(stats.items()): print(f"{n}: {t} compared, {m} differ, largest {w:.2f}")
for n, l in worst.items():
    print("--", n)
    for d, k, x, y in sorted(l, reverse=True)[:8]: print(f"   {k}: PolicyEngine {x:.2f}, Tax-Calculator {y:.2f}")
DIFF = {k for l in worst.values() for _, k, _, _ in l}
for d, mine, other, name in (("policyengine-us", a, b, "Tax-Calculator"), ("tax-calculator", b, a, "PolicyEngine-US")):
    for k, c in mine.items():
        c.pop("disputed", None)
        if k in DIFF and k in other: c["disputed"] = f"{name} gives {other[k]['expected_usd']}"
    with open(os.path.join(HERE, d, "cases.jsonl"), "w") as f:
        for c in mine.values(): f.write(json.dumps(c) + "\n")
    print(d, sum("disputed" in c for c in mine.values()), "cases marked disputed")
