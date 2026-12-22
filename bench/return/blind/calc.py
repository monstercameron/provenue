"""2026 single-filer comparison, under the assumptions in notes.md. Dollars only."""
from bisect import bisect_right
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent
LIMIT = 201_750


def tax_table():
    source = (ROOT/'law'/'i1040tt-2026.raw.txt').read_text().split('\n')
    # First two rows are extracted column first. The next panels' headings
    # share the last physical line with the second Head of Household value.
    top = [int(line.split()[0]) for line in source[58:70]]
    rows = [tuple(top[i:6:2]) for i in range(2)]
    for line in source[70:1084]:
        # Up to three panels of six columns. Ignore incomplete headings and
        # the worksheet reminder next to the final two panels.
        fields = line.replace(',', '').split()
        for i in range(0, len(fields)-5, 6):
            block = fields[i:i+6]
            if all(field.isdecimal() for field in block):
                rows.append(tuple(map(int, block[:3])))
    rows.sort()
    expected = 0
    for low, high, tax in rows:
        if low != expected or high <= low:
            raise ValueError(f'broken tax table at {expected}')
        expected = high
    if expected != 100_000:
        raise ValueError('incomplete tax table')
    return tuple(rows)


ROWS = tax_table()
STARTS = tuple(row[0] for row in ROWS)


def rounded(n, d):
    """Nearest whole dollar, with exact halves up for these nonnegative lines."""
    return (2*n + d) // (2*d)


def regular_tax(taxable):
    if 0 <= taxable < 100_000:
        return ROWS[bisect_right(STARTS, taxable)-1][2]
    # Publication 1040 Tax Computation Worksheet, Section A, rows 1 and 2.
    if 100_000 <= taxable <= 105_700:
        return rounded(22*taxable, 100) - 5_288
    if 105_700 < taxable <= 201_775:
        return rounded(24*taxable, 100) - 7_402
    raise ValueError('unreachable single-filer tax bracket')


def calc(receipts, expenses, payments, facts=()):
    """Return form.line values. facts is a sequence of true exclusion IDs."""
    if facts:
        raise ValueError('excluded facts: ' + ', '.join(facts))
    if any(type(x) is not int or x < 0 for x in (receipts, expenses, payments)):
        raise ValueError('expected three nonnegative whole-dollar amounts')
    profit = receipts - expenses
    if profit <= 0:
        raise ValueError('no_profit')

    # Schedule SE Part I. Keep 4a even when 4c stops the schedule.
    se4a = rounded(profit*9235, 10_000)
    se6 = se4a if se4a >= 400 else 0
    ss = rounded(min(se6, 184_500)*124, 1000)
    medicare = rounded(se6*29, 1000)
    se12 = ss + medicare
    half = rounded(se12, 2)
    extra = rounded(max(0, se6-200_000)*9, 1000)  # 8959 Part IV, line 18

    # Schedule 1 lines 3 and 15 are the only income and adjustment.
    agi = profit - half
    standard = 16_100
    before = agi - standard
    if before > LIMIT:
        raise ValueError('over_limit')
    qbi = profit - half
    component = rounded(qbi, 5)
    cap = rounded(max(0, before), 5)
    ordinary = min(component, cap)
    minimum = 400 if qbi >= 1000 else 0
    deduction = max(ordinary, minimum)
    taxable = max(0, before - deduction)
    regular = regular_tax(taxable)
    other = se12 + extra
    total = regular + other
    return {
        'C.31': profit, 'SE.4a': se4a, 'SE.10': ss, 'SE.11': medicare,
        'SE.12': se12, 'SE.13': half, '8995.5': component, '8995.11': before,
        '8995.14': cap, '8995.15': ordinary, '8995.16': minimum,
        '8995.17': deduction, '1040.9': profit, '1040.10': half, '1040.11a': agi,
        '1040.12e': standard, '1040.13b': deduction, '1040.15': taxable,
        '1040.16': regular, '1040.23': other, '1040.24a': total,
        '1040.26': payments, '1040.34': max(0, payments-total),
        '1040.37': max(0, total-payments), '8959.13': se6, '8959.18': extra,
    }


if __name__ == '__main__':
    if len(sys.argv) < 4:
        raise SystemExit('Usage: python3 calc.py receipts expenses payments [excluded_fact ...]')
    try:
        print(json.dumps(calc(*map(int, sys.argv[1:4]), facts=sys.argv[4:]), indent=2))
    except ValueError as error:
        raise SystemExit(str(error))
