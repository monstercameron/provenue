#!/usr/bin/env python3
"""Collect 2026 threshold and fractional-cent cases with Tax-Calculator 6.8.5."""
import json
from pathlib import Path

import pandas as pd
import taxcalc as tc

YEAR = 2026
# Inputs are selected near a threshold or a fractional-cent amount. All output
# amounts come from Calculator.array, using the same format as generate.py.
GROUPS = [
    ("social-security-cap", "184500.00", ["-0.09", "-0.01", "0", "0.01", "0.09", "0.51"], "0",
     {"fica_employee_plus_employer_all_earners": ("fica", "ptax_was")}),
    ("medicare-threshold", "200000.00", ["-0.56", "-0.01", "0", "0.01", "0.55", "0.56", "1.56"], "0",
     {"additional_medicare_tax_on_return": ("fica", "ptax_amc")}),
    ("income-tax-bracket", "656700.00", ["-0.02", "-0.01", "0", "0.01", "0.02", "0.05", "0.13", "0.50", "0.99", "1.01"], "0",
     {"income_tax_before_credits": ("individual-income", "taxbc")}),
    ("payroll-rounding", "100.00", ["0.09", "0.25", "0.79", "1.00", "5.00", "10.00"], "0",
     {"fica_employee_plus_employer_all_earners": ("fica", "ptax_was")}),
    ("self-employment-floor", "200000.00", ["0"], "433.12 433.13 433.14 433.15",
     {"additional_medicare_tax_on_return": ("self-employment", "ptax_amc"),
      "self_employment_tax": ("self-employment", "setax")}),
]


def cases():
    if tc.__version__ != "6.8.5":
        raise SystemExit("Use Tax-Calculator 6.8.5")
    for group, base, offsets, profits, quantities in GROUPS:
        inputs = [(f"{float(base) + float(delta):.2f}", profit) for delta in offsets for profit in profits.split()]
        records = pd.DataFrame([
            dict(RECID=i, MARS=1, XTOT=1, age_head=40, e00200=float(wages), e00200p=float(wages),
                 e00900=float(profit), e00900p=float(profit))
            for i, (wages, profit) in enumerate(inputs, 1)
        ])
        policy = tc.Policy()
        policy.set_year(YEAR)
        calc = tc.Calculator(policy=policy, records=tc.Records(data=records, start_year=YEAR, gfactors=None, weights=None))
        calc.calc_all()
        for quantity, (topic, variable) in quantities.items():
            for (wages, profit), expected in zip(inputs, calc.array(variable)):
                yield dict(
                    id=f"tc26-edge-{group}-w{wages}-se{profit}-{quantity}", topic=topic,
                    inputs=dict(filing_status="single", wages_usd=wages, schedule_c_net_profit_usd=profit, age=40, itemizes=False),
                    quantity=quantity, expected_usd=f"{expected:.2f}", tolerance_usd="0.02",
                    tolerance_why="Tax-Calculator computes with floating point and does not round each component to cents.",
                    year=YEAR, source=f"PSL Tax-Calculator {tc.__version__}",
                    locator=f"Calculator.array('{variable}'), {group}, wages {wages}, Schedule C profit {profit}",
                )


if __name__ == "__main__":
    with Path(__file__).with_name("edges.jsonl").open("w") as out:
        for case in cases():
            print(json.dumps(case), file=out)
