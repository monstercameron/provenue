#!/usr/bin/env python3
"""Write cases.jsonl from the IRS Publication 15-T (2026) percentage method tables: withholding at the lower edge of every bracket (column C)."""
import json, os, sys
from fractions import Fraction as F
HERE = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(HERE, "../irs-p15t-wage-bracket"))
from p15t import N, percentage_tables
CODE = {"Married Filing Jointly": "married_jointly", "Single or Married Filing Separately": "single_or_married_separately", "Head of Household": "head_of_household", "MARRIED": "married", "SINGLE": "single"}
d2 = lambda x: f"{int(x * 100) // 100}.{int(x * 100) % 100:02d}"
SEC = {"any": 1, "2020+": 4, "2019-": 5}; P = percentage_tables(); out = []
assert len(P) == 52 and all(len(t) == 8 for t in P.values())
for (form, per, st, cb), t in P.items():
    for (a, b, c, r, e), nxt in zip(t, t[1:] + [None]):
        assert a == e and (nxt is None or b == nxt[0]), "column E = column A and brackets contiguous"
        inp = {"pay_period": per.lower(), "pay_periods_per_year": N[per], "filing_status": CODE[st], "marginal_rate_percent": str(int(r * 100))}
        if form == "2019-": inp |= {"form_w4": "2019_or_earlier", "allowances": 0, "wages_usd": d2(a)}
        elif form == "2020+": inp |= {"form_w4": "2020_or_later", "step2_checkbox": cb, "wages_usd": d2(a)}
        else: inp |= {"form_w4": "any", "step2_checkbox": cb, "adjusted_annual_wage_usd": d2(a)}
        if form == "any": tol, why = "0.01" if (c * 200).denominator == 1 and st and cb and a > 300000 else "0", "Printed to the cent; the last bracket of a step 2 schedule is half of the standard one, so it may carry half a cent."
        elif per == "ANNUAL": tol, why = "0", "Annual table, whole-dollar thresholds, exact."
        else:
            u = F(1, 10) if per == "DAILY" else F(1); q = u / 2 * F(37, 100) + F(4, 100); tol = d2(q + F(99, 10000))
            why = f"This per-period table rounds each threshold to the nearest {d2(u)}: at most half a unit times the 37% top rate, plus up to 4 cents of accumulated cent rounding, away from the exact annualised method."
        out.append({"id": f"p15t26-pct-{SEC[form]}-{per.lower()}-{CODE[st]}{'-step2' if cb else ''}-{d2(a)}", "topic": "fed-withholding", "quantity": "tentative_withholding_at_bracket_edge", "inputs": inp, "expected_usd": d2(c),
            "tolerance_usd": tol, "tolerance_why": why, "year": 2026, "source": "IRS Publication 15-T (2026), Percentage Method Tables", "locator": f"section {SEC[form]}, {per.lower()}, {st}{', step 2 checkbox' if cb else ''}, row starting {d2(a)}, column C"})
with open(os.path.join(HERE, "cases.jsonl"), "w") as f:
    for c in out: f.write(json.dumps(c) + "\n")
print(len(out), "cases")
