"""Write 3,000 reproducible comparison cases to cases.json."""

import json
from pathlib import Path
from random import Random

from calc import ROWS, rounded
from calc3 import calc, self_employment, sep_max_cents

SEED = 20261222
COUNT = 3_000


def earned_income(profit):
    return profit - self_employment(profit)[4]


def agi_for_taxable(taxable):
    """Invert the ordinary QBI deduction at positive taxable targets."""
    if taxable <= 0:
        raise ValueError("expected a positive taxable target")
    before = taxable + max(400, rounded(taxable, 4))
    assert before - max(400, rounded(before, 5)) == taxable
    return 16_100 + before


def generate():
    rng = Random(SEED)
    cases = []
    seen = set()

    def add(receipts, expenses, payments, premiums, sep):
        amounts = (receipts, expenses, payments, premiums, sep)
        if amounts in seen:
            return
        seen.add(amounts)
        result = calc(*amounts)
        case = dict(zip(("receipts", "expenses", "payments", "premiums", "sep"), amounts))
        case.update(result if "refuse" in result else {"lines": result})
        cases.append(case)

    def at_profit(profit, premiums=0, sep=0):
        # A shared cents offset leaves the difference between reported lines fixed.
        expenses = rng.randrange(10_000, 10_000_000)
        add(expenses + profit * 100, expenses, rng.randrange(6_000_000), premiums, sep)

    for cents in (0, 1, 49, 50, 51, 99):
        for expense_cents in (49, 50, 51):
            add(5_000_000 + cents, 2_000_000 + expense_cents,
                500_000 + cents, 120_000 + cents, 200_000 + expense_cents)
    add(1_000_001, 1_000_000, 50, 50, 0)

    # Span the SE filing stop, SS cap, and the Additional Medicare Tax trigger
    # and first dollar. Also span the earned-income credit cutoff and 8995 limit.
    for center in (433, 21_026, 199_783, 216_568, 216_628, 232_401):
        for profit in range(center - 6, center + 7):
            at_profit(profit)
            at_profit(profit, 120_049)

    for agi in (0, 1, 998, 999, 1000, 1001, 1002, 16_099, 16_100, 16_101,
                16_499, 16_500, 16_501, 19_539, 19_540, 19_541,
                201_748 + 16_100, 201_749 + 16_100, 201_750 + 16_100,
                201_751 + 16_100, 201_752 + 16_100):
        profit = 270_000 if agi > 200_000 else 50_000
        sep = 720_050
        premium_limit = earned_income(profit) - rounded(sep, 100)
        for cents in (49, 50, 51):
            at_profit(profit, (premium_limit - agi) * 100 + cents, sep)

    for profit in (300, 432, 433, 1_076, 21_025, 21_026, 50_000, 100_000,
                   199_783, 232_401, 300_000, 360_000, 376_000, 377_000, 450_000):
        earned = earned_income(profit)
        cap = sep_max_cents(earned)
        for offset in (-100, -1, 0, 1, 100):
            at_profit(profit, max(0, earned - rounded(cap, 100) - 80_000) * 100 + 49,
                      cap + offset)
        at_profit(profit, (earned + 1) * 100 + 50)
        at_profit(profit, (earned + 1) * 100 + 50, cap)

    # Exercise two simultaneous refusal conditions.
    at_profit(300, sep=6_001)
    at_profit(450_000, sep=7_200_001)

    table_edges = {row[0] for row in rng.sample(ROWS[1:], 40)}
    table_edges.update((5, 15, 25, 50, 100, 1_000, 2_000, 3_000, 12_400,
                        50_400, 99_950, 100_000, 105_700))
    for edge in sorted(table_edges):
        for taxable in (edge - 1, edge, edge + 1):
            profit = 220_000
            sep = 450_049
            health = earned_income(profit) - rounded(sep, 100) - agi_for_taxable(taxable)
            at_profit(profit, health * 100 + 49, sep)

    for _ in range(650):
        at_profit(rng.randrange(15_000, 260_000))

    for _ in range(450):
        at_profit(rng.randrange(15_000, 275_000), rng.randrange(1, 2_400_000))

    for _ in range(450):
        profit = rng.randrange(15_000, 290_000)
        sep = rng.randrange(1, sep_max_cents(earned_income(profit)) + 1)
        at_profit(profit, sep=sep)

    while len(cases) < COUNT:
        profit = rng.randrange(15_000, 350_000)
        sep = rng.randrange(1, sep_max_cents(earned_income(profit)) + 1_001)
        at_profit(profit, rng.randrange(1, 3_200_000), sep)

    assert len(cases) == COUNT
    rng.shuffle(cases)
    return cases


def main():
    destination = Path(__file__).with_name("cases.json")
    with destination.open("w", encoding="utf-8") as output:
        output.write("[\n")
        for index, case in enumerate(generate()):
            if index:
                output.write(",\n")
            output.write("  " + json.dumps(case))
        output.write("\n]\n")


if __name__ == "__main__":
    main()
