#!/usr/bin/env python3
"""Write cases.jsonl from PolicyEngine-US, tax year 2026, state FL. Run with the interpreter of ../cache/pe (see README.md).

Call made: Simulation(situation=...).calculate(variable, 2026), with the inputs listed in `situation()`; nothing is corrected afterwards."""
import json, os, sys
from importlib.metadata import version
HERE = os.path.dirname(os.path.abspath(__file__)); sys.dont_write_bytecode = True; sys.path.insert(0, os.path.join(HERE, ".."))
from software_grid import inputs, key, unique
from policyengine_us import Simulation
Y = 2026; FS = {"single": "SINGLE", "married_jointly": "JOINT", "married_separately": "SEPARATE", "head_of_household": "HEAD_OF_HOUSEHOLD"}
# family -> [(topic, quantity, PolicyEngine variable, entity)]; person variables are read for the primary earner
F = {"payroll": [("fica", "social_security_tax_employee", "employee_social_security_tax", "person"), ("fica", "social_security_tax_employer", "employer_social_security_tax", "person"),
                 ("fica", "medicare_tax_employee_without_additional", "employee_medicare_tax", "person"), ("fica", "medicare_tax_employer", "employer_medicare_tax", "person"),
                 ("fica", "additional_medicare_tax_on_return", "additional_medicare_tax", "tax_unit"), ("futa", "futa_tax_after_full_state_credit", "employer_federal_unemployment_tax", "person"),
                 ("fl-reemployment", "florida_reemployment_tax_at_initial_rate", "fl_employer_state_unemployment_tax", "person")],
     "self_employment": [("self-employment", "self_employment_tax", "self_employment_tax", "person"), ("self-employment", "additional_medicare_tax_on_return", "additional_medicare_tax", "tax_unit")],
     "income_tax": [("individual-income", "taxable_income", "taxable_income", "tax_unit"), ("individual-income", "income_tax_before_credits", "income_tax_before_credits", "tax_unit")],
     "qbi": [("individual-income", "qualified_business_income_deduction", "qualified_business_income_deduction", "tax_unit"), ("individual-income", "taxable_income", "taxable_income", "tax_unit"), ("individual-income", "income_tax_before_credits", "income_tax_before_credits", "tax_unit")]}
def situation(hs):
    s = {k: {} for k in ("people", "tax_units", "spm_units", "families", "marital_units", "households")}
    for i, h in enumerate(hs):
        p = {"age": {Y: 40}, "employment_income": {Y: h["wages"]}}
        if "se" in h: p["self_employment_income"] = {Y: h["se"]}
        if "business_w2_wages" in h: p["w2_wages_from_qualified_business"] = {Y: h["business_w2_wages"]}; p["business_is_sstb"] = {Y: h["sstb"]}
        s["people"][f"a{i}"] = p; m = [f"a{i}"]
        if h["status"] == "married_jointly": s["people"][f"b{i}"] = {"age": {Y: 40}, "employment_income": {Y: h.get("spouse_wages", 0)}}; m.append(f"b{i}")
        s["tax_units"][f"t{i}"] = {"members": m, "filing_status": {Y: FS[h["status"]]}}
        for k in ("spm_units", "families", "marital_units"): s[k][f"{k}{i}"] = {"members": m}
        s["households"][f"h{i}"] = {"members": m, "state_code": {Y: "FL"}}
    return s
out = []; SRC = f"PolicyEngine-US {version('policyengine-us')} (policyengine-core {version('policyengine-core')})"
for fam in F:
    hs = [h for f, h in unique() if f == fam]
    for k in range(0, len(hs), 300):
        part = hs[k:k + 300]; sim = Simulation(situation=situation(part)); heads = []; n = 0
        for h in part: heads.append(n); n += 2 if h["status"] == "married_jointly" else 1
        for topic, q, var, ent in F[fam]:
            v = sim.calculate(var, Y); v = getattr(v, "values", v); assert len(v) == (n if ent == "person" else len(part))
            for i, h in enumerate(part):
                x = float(v[heads[i] if ent == "person" else i]); size = h["wages"] + h.get("se", 0) + h.get("spouse_wages", 0)
                out.append(dict(id=f"pe26-{fam}-{key(h)}-{q}", topic=topic, inputs=inputs(h), quantity=q, expected_usd=f"{x:.2f}", tolerance_usd=f"{0.02 + size * 5e-7:.2f}", tolerance_why="No rounding to dollars in this package; it computes in 32-bit floating point, so 2 cents plus 5e-7 of gross income.", year=Y, source=SRC, locator=f"Simulation.calculate('{var}', {Y}), household {key(h)}, state FL"))
        print(fam, k + len(part), file=sys.stderr, flush=True)
with open(os.path.join(HERE, "cases.jsonl"), "w") as f:
    for c in out: f.write(json.dumps(c) + "\n")
print(len(out), "cases", SRC)
