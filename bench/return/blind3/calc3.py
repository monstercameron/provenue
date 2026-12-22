"""Compute the five-input 2026 comparison return from cents."""

import argparse
import json

from calc import LIMIT, regular_tax, rounded

STANDARD = 16_100
CREDIT_LIMIT = 19_540
SEP_DOLLAR_LIMIT = 72_000


def self_employment(profit):
    """Return Schedule SE 4a, 10–13, and Form 8959 line 18 in dollars."""
    earnings = rounded(profit * 9235, 10_000)
    taxable_earnings = earnings if earnings >= 400 else 0
    social_security = rounded(min(taxable_earnings, 184_500) * 124, 1000)
    medicare = rounded(taxable_earnings * 29, 1000)
    tax = social_security + medicare
    half_tax = rounded(tax, 2)
    additional_medicare = rounded(max(0, taxable_earnings - 200_000) * 9, 1000)
    return earnings, social_security, medicare, tax, half_tax, additional_medicare


def sep_max_cents(earnings_after_half_tax):
    """Apply Pub. 560 steps 5–8 to whole-dollar earnings after SE tax."""
    return min(earnings_after_half_tax * 20, SEP_DOLLAR_LIMIT * 100)


def calc(receipts, expenses, payments, premiums, sep):
    """Return the requested form lines or a refusal with the applicable reasons."""
    if any(type(value) is not int or value < 0
           for value in (receipts, expenses, payments, premiums, sep)):
        raise ValueError("expected five nonnegative integer cents amounts")
    if receipts <= expenses:
        raise ValueError("expected positive Schedule C profit before rounding")

    gross = rounded(receipts, 100)
    costs = rounded(expenses, 100)
    profit = gross - costs
    paid = rounded(payments, 100)
    earnings, social_security, medicare, se_tax, half_tax, extra = self_employment(profit)

    earned_income = profit - half_tax
    sep_cap = sep_max_cents(earned_income)
    sep_deduction = rounded(min(sep, sep_cap), 100)
    health_deduction = min(rounded(premiums, 100), earned_income - sep_deduction)
    adjustments = half_tax + sep_deduction + health_deduction
    agi = profit - adjustments
    before_qbi = agi - STANDARD

    reasons = []
    if sep > sep_cap:
        reasons.append("sep")
    if before_qbi > LIMIT:
        reasons.append("limit")
    if agi < CREDIT_LIMIT and 0 < earned_income < CREDIT_LIMIT:
        reasons.append("credit")
    if reasons:
        return {"refuse": reasons[0] if len(reasons) == 1 else reasons}

    component = rounded(agi, 5)
    income_limit = rounded(max(0, before_qbi), 5)
    ordinary = min(component, income_limit)
    minimum = 400 if agi >= 1000 else 0
    deduction = max(ordinary, minimum)
    taxable = max(0, before_qbi - deduction)
    income_tax = regular_tax(taxable)
    other_tax = se_tax + extra
    total_tax = income_tax + other_tax

    return {
        "C.1": gross,
        "C.28": costs,
        "C.31": profit,
        "SE.4a": earnings,
        "SE.10": social_security,
        "SE.11": medicare,
        "SE.12": se_tax,
        "SE.13": half_tax,
        "SEP.max": rounded(sep_cap, 100),
        "1.15": half_tax,
        "1.16": sep_deduction,
        "1.17": health_deduction,
        "1.26": adjustments,
        "7206.14": health_deduction,
        "8995.5": component,
        "8995.11": before_qbi,
        "8995.14": income_limit,
        "8995.15": ordinary,
        "8995.16": minimum,
        "8995.17": deduction,
        "1040.9": profit,
        "1040.10": adjustments,
        "1040.11a": agi,
        "1040.12e": STANDARD,
        "1040.13b": deduction,
        "1040.15": taxable,
        "1040.16": income_tax,
        "1040.23": other_tax,
        "1040.24a": total_tax,
        "1040.26": paid,
        "1040.34": max(0, paid - total_tax),
        "1040.37": max(0, total_tax - paid),
        "8959.18": extra,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("receipts", "expenses", "payments", "premiums", "sep"):
        parser.add_argument(name, type=int, help="amount in cents")
    args = parser.parse_args()
    try:
        print(json.dumps(calc(**vars(args)), indent=2))
    except ValueError as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
