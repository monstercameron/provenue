#!/usr/bin/env python3
"""Work out returns with two open-source tax models and write one line per return.

    ../../external/cache/tc/bin/python run.py tax-calculator [deductions]
    ../../external/cache/pe/bin/python run.py policyengine-us [deductions]

The environments are the ones described in bench/external/*/README.md. The input of a person is the same everywhere: single, age 40, the profit of one
sole proprietorship, nothing else. The profits are those of ../blind/inscope.json. With "deductions" there are 3,000 other people, drawn below with a fixed
seed, who also pay health insurance premiums and into a SEP. Nothing is corrected afterwards. Amounts are printed with cents, because these models do not
round to dollars.

PolicyEngine works out both limits itself. Its limit for retirement contributions is that of the most generous plan, a solo 401(k) with elective deferrals. A
SEP has none, so the room for them is set to zero; the model says itself that the rest is then the limit of a SEP. Tax-Calculator takes the two deductions as they are given and knows no limit, so it gets only the people who are
clearly below both: a contribution of at most 18% of the profit (the limit is 20% of at least 92.35% of it), and both together at most 92% of the profit
(the deductible half of self-employment tax is at most 7.65% of it)."""
import json, random, sys
from importlib.metadata import version
from pathlib import Path

HERE = Path(__file__).resolve().parent
YEAR = 2026


def people(name):
    """Profit, premiums and SEP contribution of each person, in whole dollars."""
    if len(sys.argv) < 3:
        return [(p, 0, 0) for p in sorted({c["receipts"] - c["expenses"] for c in json.loads((HERE / "../blind/inscope.json").read_text())})]
    draw, out = random.Random(20261222), []
    for i in range(3000):
        profit = draw.randint(15_000, 60_000) if i % 2 else draw.randint(60_000, 420_000)
        premiums = draw.choice([0, draw.randint(1, 12_000), draw.randint(1, 60_000)])
        # Up to a fifth above the limit of the law, so that some contributions have to be refused.
        sep = draw.choice([0, int(profit * draw.uniform(0, 0.18)), int(profit * draw.uniform(0.17, 0.22)), draw.randint(65_000, 75_000)])
        out.append((profit, premiums, sep))
    if name == "tax-calculator":
        out = [(p, h, k) for p, h, k in out if 100 * k <= 18 * p and k <= 72_000 and 100 * (h + k) <= 92 * p]
    return sorted(set(out))


cases = people(sys.argv[1])


def tax_calculator():
    import pandas as pd, taxcalc as tc
    rows = [dict(RECID=i + 1, MARS=1, XTOT=1, age_head=40, e00900p=float(p), e00900=float(p), e03270=float(h), e03300=float(k)) for i, (p, h, k) in enumerate(cases)]
    policy = tc.Policy(); policy.set_year(YEAR)
    c = tc.Calculator(policy=policy, records=tc.Records(data=pd.DataFrame(rows), start_year=YEAR, gfactors=None, weights=None), verbose=False)
    c.calc_all()
    names = dict(agi="c00100", taxable="c04800", business_deduction="qbided", income_tax="taxbc", self_employment="setax", additional_medicare="ptax_amc", eic="eitc")
    out = {k: c.array(v) for k, v in names.items()}
    # Business income stays inside the model (qbinc in calcfunctions.py, function QBID). This repeats that line with the model's own amounts.
    out["business_income"] = (c.array("e00900") - c.array("c03260") - c.array("e03300") - c.array("e03270")).clip(min=0)
    return f"PSL Tax-Calculator {version('taxcalc')}", out


def policyengine():
    from policyengine_us import Simulation
    names = dict(agi="adjusted_gross_income", taxable="taxable_income", business_deduction="qualified_business_income_deduction", income_tax="income_tax_before_credits",
                 self_employment="self_employment_tax", additional_medicare="additional_medicare_tax", eic="eitc", business_income="qualified_business_income")
    if len(sys.argv) > 2:
        names |= dict(sep_limit="self_employed_pension_contribution_limit", sep="self_employed_pension_contribution_ald_person", health="self_employed_health_insurance_ald_person")
    out = {k: [] for k in names}
    for at in range(0, len(cases), 500):
        part = cases[at:at + 500]
        s = {k: {} for k in ("people", "tax_units", "spm_units", "families", "marital_units", "households")}
        for i, (p, h, r) in enumerate(part):
            s["people"][f"a{i}"] = {"age": {YEAR: 40}, "self_employment_income": {YEAR: p}}
            if len(sys.argv) > 2:
                s["people"][f"a{i}"] |= {"self_employed_health_insurance_premiums": {YEAR: h}, "self_employed_pension_contributions": {YEAR: r}, "elective_deferral_limit": {YEAR: 0}}
            s["tax_units"][f"t{i}"] = {"members": [f"a{i}"], "filing_status": {YEAR: "SINGLE"}}
            for k in ("spm_units", "families", "marital_units"): s[k][f"{k}{i}"] = {"members": [f"a{i}"]}
            s["households"][f"h{i}"] = {"members": [f"a{i}"], "state_code": {YEAR: "FL"}}
        sim = Simulation(situation=s)
        for k, v in names.items(): out[k] += list(sim.calculate(v, YEAR))
    return f"PolicyEngine-US {version('policyengine-us')}", out


name = sys.argv[1]
source, columns = {"tax-calculator": tax_calculator, "policyengine-us": policyengine}[name]()
with open(HERE / f"{name}{'-deductions' if len(sys.argv) > 2 else ''}.jsonl", "w") as f:
    f.write(json.dumps({"source": source, "year": YEAR}) + "\n")
    for i, (p, h, r) in enumerate(cases):
        given = {"profit": p} if len(sys.argv) < 3 else {"profit": p, "premiums": h, "contribution": r}
        f.write(json.dumps({**given, **{k: round(float(v[i]), 2) for k, v in columns.items()}}) + "\n")
print(len(cases), "returns", source)
