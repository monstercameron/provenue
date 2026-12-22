# IRS Publication 15-T (2026), wage bracket method tables

**Source.** `law/federal/pubs/p15t-2026.pdf`, sections 2 and 3: weekly, biweekly, semimonthly, monthly and daily tables, for Forms W-4 from 2020
or later (three filing statuses, step 2 box checked or not) and from 2019 or earlier (married or single, 0 to 10 allowances). A United States
government work, in the public domain. 17,939 cases, one per cell; 12,159 are not zero.

**How the case is stated.** `wages_usd` is the middle of the wage bracket. Compute the withholding for that wage exactly, round it half up to
`round_result_half_up_to_usd` ($1, or $0.10 for the daily tables), and the result should equal `expected_usd` with no tolerance. The recorded
tolerance (half of that unit) is for comparing an unrounded result.

## How the IRS computed the tables

The publication does not say which point of a bracket was used or how the result was rounded. Both were found by recomputing every cell from
the IRS's own **annual** percentage table (section 1) and counting the cells that differ from the printed table:

| Hypothesis | Cells that differ, of 17,939 |
|---|---|
| **annual table, middle of the bracket, no intermediate rounding, half up** | **0** |
| the same, a half goes to the even dollar | 142 |
| the same, a half goes down | 231 |
| the same, cut off instead of rounded | 6,261 |
| the same, rounded to cents first and then to dollars | 101 |
| the same, daily tables rounded to whole dollars instead of dimes | 1,531 |
| the per-period percentage tables of sections 4 and 5, middle of the bracket | 385 |
| annual table, at 0 / 0.49 / 0.499 of the bracket | 11,331 / 634 / 231 |
| annual table, at 0.501 / 0.51 / 1 of the bracket | 10 / 498 / 10,857 |

231 cells are exact halves, which is what separates "half up" from the other rules. So the rule is:

1. take the middle of the bracket and multiply by the number of pay periods in a year (260 for daily);
2. subtract $4,300 for each allowance (2019 or earlier forms), or $12,900 (married filing jointly) or $8,600 (others) for a 2020 or later form
   without the step 2 box, or nothing with the box;
3. apply the annual percentage table, divide by the number of periods, and round once, half up.

**The same test on the 2027 publication** (`law/federal/pubs/p15t.pdf`, 17,809 cells) gives 1 cell that differs, not 0: monthly, head of household,
step 2 box checked, wages $5,385 to $5,455 (PDF page 25), printed $659, computed $658.495. No explanation was found. The rule is therefore an
empirical fit that is complete for 2026, not a documented IRS method. No 2027 case is in this set.

## Checks on the parse

`generate.py` stops unless: there are 15 tables (1,994 rows); each table starts at $0 and every bracket starts where the previous one ends; no
column ever decreases; and an extra allowance never raises the tax. A second parse of the same PDF made separately by the lead agent
(`law/federal/pubs/p15t-2026-wage-brackets.csv`) has the same 17,939 pay period, bracket and amount combinations.

## Regenerate

`python3 bench/external/irs-p15t-wage-bracket/generate.py` (needs `pdftotext` from poppler). It also prints the table above. For 2027:
`P15T_PDF=law/federal/pubs/p15t.pdf python3 bench/external/irs-p15t-wage-bracket/generate.py` (checks only, writes nothing).

**Limits.** The tables stop near $100,000 a year, so they never reach the 32%, 35% and 37% brackets of the standard schedules.
