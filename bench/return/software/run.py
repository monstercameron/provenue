#!/usr/bin/env python3
"""Work out the returns of ../blind/inscope.json with two open-source tax models and write one line per return.

    ../../external/cache/tc/bin/python run.py tax-calculator
    ../../external/cache/pe/bin/python run.py policyengine-us

The environments are the ones described in bench/external/*/README.md. The input of a person is the same everywhere: single, age 40, the profit of one
sole proprietorship, nothing else. Nothing is corrected afterwards. Amounts are printed with cents, because these models do not round to dollars."""
import json, sys
from importlib.metadata import version
from pathlib import Path

HERE = Path(__file__).resolve().parent
YEAR = 2026
profits = sorted({c["receipts"] - c["expenses"] for c in json.loads((HERE / "../blind/inscope.json").read_text())})


def tax_calculator():
    import pandas as pd, taxcalc as tc
    rows = [dict(RECID=i + 1, MARS=1, XTOT=1, age_head=40, e00900p=float(p), e00900=float(p)) for i, p in enumerate(profits)]
    policy = tc.Policy(); policy.set_year(YEAR)
    c = tc.Calculator(policy=policy, records=tc.Records(data=pd.DataFrame(rows), start_year=YEAR, gfactors=None, weights=None), verbose=False)
    c.calc_all()
    names = dict(agi="c00100", taxable="c04800", business_deduction="qbided", income_tax="taxbc", self_employment="setax", additional_medicare="ptax_amc", eic="eitc")
    return f"PSL Tax-Calculator {version('taxcalc')}", {k: c.array(v) for k, v in names.items()}


def policyengine():
    from policyengine_us import Simulation
    names = dict(agi="adjusted_gross_income", taxable="taxable_income", business_deduction="qualified_business_income_deduction", income_tax="income_tax_before_credits",
                 self_employment="self_employment_tax", additional_medicare="additional_medicare_tax", eic="eitc")
    out = {k: [] for k in names}
    for at in range(0, len(profits), 500):
        part = profits[at:at + 500]
        s = {k: {} for k in ("people", "tax_units", "spm_units", "families", "marital_units", "households")}
        for i, p in enumerate(part):
            s["people"][f"a{i}"] = {"age": {YEAR: 40}, "self_employment_income": {YEAR: p}}
            s["tax_units"][f"t{i}"] = {"members": [f"a{i}"], "filing_status": {YEAR: "SINGLE"}}
            for k in ("spm_units", "families", "marital_units"): s[k][f"{k}{i}"] = {"members": [f"a{i}"]}
            s["households"][f"h{i}"] = {"members": [f"a{i}"], "state_code": {YEAR: "FL"}}
        sim = Simulation(situation=s)
        for k, v in names.items(): out[k] += list(sim.calculate(v, YEAR))
    return f"PolicyEngine-US {version('policyengine-us')}", out


name = sys.argv[1]
source, columns = {"tax-calculator": tax_calculator, "policyengine-us": policyengine}[name]()
with open(HERE / f"{name}.jsonl", "w") as f:
    f.write(json.dumps({"source": source, "year": YEAR}) + "\n")
    for i, p in enumerate(profits):
        f.write(json.dumps({"profit": p, **{k: round(float(v[i]), 2) for k, v in columns.items()}}) + "\n")
print(len(profits), "returns", source)
