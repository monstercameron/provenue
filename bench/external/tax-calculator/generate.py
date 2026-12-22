#!/usr/bin/env python3
"""Write cases.jsonl from PSL Tax-Calculator, tax year 2026. Run with the interpreter of ../cache/tc (see README.md).

Call made: Calculator(policy=Policy(), records=Records(data, start_year=2026, gfactors=None, weights=None)); advance to 2026; calc_all();
array(variable). Nothing is corrected afterwards."""
import json, os, sys
from importlib.metadata import version
HERE = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, os.path.join(HERE, ".."))
from software_grid import inputs, key, unique
import pandas as pd, taxcalc as tc
Y = 2026; MARS = {"single": 1, "married_jointly": 2, "married_separately": 3, "head_of_household": 4}
F = {"payroll": [("fica", "fica_employee_plus_employer_all_earners", "ptax_was"), ("fica", "additional_medicare_tax_on_return", "ptax_amc")],
     "self_employment": [("self-employment", "self_employment_tax", "setax"), ("self-employment", "additional_medicare_tax_on_return", "ptax_amc")],
     "income_tax": [("individual-income", "taxable_income", "c04800"), ("individual-income", "income_tax_before_credits", "taxbc")],
     "qbi": [("individual-income", "qualified_business_income_deduction", "qbided"), ("individual-income", "taxable_income", "c04800"), ("individual-income", "income_tax_before_credits", "taxbc")]}
out = []; SRC = f"PSL Tax-Calculator {version('taxcalc')}"
for fam in F:
    hs = [h for f, h in unique() if f == fam]; rows = []
    for i, h in enumerate(hs):
        w, s, se = float(h["wages"]), float(h.get("spouse_wages", 0)), float(h.get("se", 0))
        rows.append(dict(RECID=i + 1, MARS=MARS[h["status"]], XTOT=2 if MARS[h["status"]] == 2 else 1, age_head=40, age_spouse=40 if MARS[h["status"]] == 2 else 0, e00200p=w, e00200s=s, e00200=w + s, e00900p=se, e00900=se,
            PT_binc_w2_wages=float(h.get("business_w2_wages", 0)), PT_SSTB_income=int(h.get("sstb", False))))
    pol = tc.Policy(); pol.set_year(Y); rec = tc.Records(data=pd.DataFrame(rows), start_year=Y, gfactors=None, weights=None)
    c = tc.Calculator(policy=pol, records=rec, verbose=False); assert c.current_year == Y; c.calc_all()
    for topic, q, var in F[fam]:
        for h, x in zip(hs, c.array(var)):
            out.append(dict(id=f"tc26-{fam}-{key(h)}-{q}", topic=topic, inputs=inputs(h), quantity=q, expected_usd=f"{x:.2f}", tolerance_usd="0.02", tolerance_why="No rounding to dollars in this package (64-bit floating point); 2 cents for rounding of the printed value.", year=Y, source=SRC, locator=f"Calculator.array('{var}'), household {key(h)}"))
with open(os.path.join(HERE, "cases.jsonl"), "w") as f:
    for c in out: f.write(json.dumps(c) + "\n")
print(len(out), "cases", SRC)
