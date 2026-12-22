# IRS Publication 15-T (2026), percentage method tables

**Source.** `law/federal/pubs/p15t-2026.pdf`, sections 1, 4 and 5; public domain. 416 cases: the "tentative withholding" (column C) at the lower
edge of each of the 8 brackets of the 52 tables. Unlike the wage bracket tables they reach the 37% bracket.

- Section 1 is the annual table. Its input is the *adjusted annual wage* (Worksheet 1A, line 1i), not the wage. Compare exactly, or within one
  cent where stated.
- Sections 4 and 5 are per-period tables. Their thresholds are the annual thresholds divided by the number of periods and rounded to $1 ($0.10 for
  daily), with no exception. Column C therefore differs from the exact annual method by up to $0.134. The tolerance is computed from that
  rounding (half a unit times 37%, plus 4 cents), not from any output of this project. An implementation of the per-period tables themselves should
  match to the cent.

**Checks.** 52 tables of 8 rows, contiguous brackets, column E equal to column A. The script stops otherwise.

**Regenerate.** `python3 bench/external/irs-p15t-percentage/generate.py` (uses the parser of `../irs-p15t-wage-bracket/p15t.py`).
