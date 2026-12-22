# Notes, control team "teama"

- Start: 2026-12-22T09:33:15-05:00
- End: 2026-12-22T09:36:23-05:00
- Run the tests: `mise x -- go test ./bench/control/teama`

Read: `research/*.json` (records below), files in `law/`, `research/SCHEMA.md`, `bench/control/SPEC.md`. None of the directories the
specification forbids was opened. This is a research exercise, not tax advice.

## Records used

- Federal: `fed-rounding-rules`, `fed-income-tax-withholding-automated`, `fed-social-security-employee`, `fed-medicare-employee`,
  `fed-additional-medicare-withholding`, `fed-withholding-supplemental-wages`, `fed-futa`, `fed-self-employment-tax`,
  `fed-corporate-income-tax`, `fed-individual-income-tax`, `fed-aca-4980h-a`
- Florida: `fl-sales-tax-general`, `fl-discretionary-surtax`, `fl-corporate-income-tax`, `fl-corporate-apportionment`,
  `fl-reemployment-tax`, `fl-doc-stamp-deeds`, `fl-doc-stamp-miami-dade-surtax`, `fl-doc-stamp-notes`, `fl-property-tax-computation`
- Miami-Dade: `mdc-discretionary-sales-surtax`, `mdc-tourist-development-tax`, `mdc-professional-sports-tax`,
  `mdc-convention-development-tax`, `mdc-lodging-combined-rates`, `mdc-documentary-surtax`, `mdc-property-tax-millage-2026`

Read directly in `law/`: Pub. 15-T (2026) Worksheet 1A and the page 12 tables, the Form 1040-ES (2026) rate schedules, s. 212.12(10),
s. 220.12, s. 220.14 and s. 220.15, F.S., rule 12C-1.015, the F-1120N Schedule III-A instructions, 26 U.S.C. 1402(b),
26 CFR 31.3402(g)-1(a)(2), and the code 3000 row of the 2026 millage chart. The rate tables were compared with these by eye and are also
checked by the tests.

## Ambiguities and choices

1. **Self-employment tax, $400 test.** The record says a profit of $433.13 is the first one taxed because 0.9235 x 433.13 = 400.0. The exact
   product is 399.9956. The statute exempts net earnings "less than $400" and 26 CFR 301.6313-1 says fractions of a cent are not
   disregarded in a computation, so the code tests the exact product: 433.13 owes nothing, 433.14 owes $61.20. A return that writes line 4c
   in cents (400.00) would owe $61.20 at 433.13. This is the only point where the code departs from a record.
2. **Withholding, rounding.** Lines 2h and 3b are not rounded separately; line 3c is computed exactly and rounded once. Rounding each line
   to cents can differ by one cent.
3. **Supplemental wages.** The optional choice to tax the whole crossing payment at 37% is not used. The 22% and 37% parts are added before
   rounding.
4. **Self-employment tax, rounding.** The two parts are added before rounding. Rounding lines of Schedule SE separately can differ by a cent.
5. **Individual income tax** uses the rate schedules at every income. Below $100,000 a real return must use the IRS Tax Table, which can
   differ by a few dollars; the 2026 table is not in the archive.
6. **ACA payment.** The caller is assumed to be a large employer. The code does not test for 50 employees, because a large employer can have
   fewer than 50 full-time employees. 3,340/12 is kept exact and the monthly total is rounded.
7. **Sales tax.** State tax and surtax are added and rounded once, as the state brochure does. "Carried to the third decimal place" is read
   as cutting off there, which is the same as half up on the exact amount. `items5000Base` is ignored: for a single item the surtax base is
   min(price, $5,000).
8. **Florida corporate tax.** Apportioned income is not rounded before the exemption and rate are applied. A full tax year, one whole
   exemption, no loss carryover, no credits and no nonbusiness income are assumed.
9. **Apportionment.** The rounding direction is not stated; half up is used at both six-decimal steps. The weights 33 1/3 and 66 2/3 are
   exact fractions. If all three everywhere amounts are zero, no rule gives a fraction. The code returns 1,000,000, because such a taxpayer is
   not doing business outside Florida and rule 12C-1.015(2) then taxes all of its income. Returning 0 is the other defensible answer.
10. **Deeds.** A consideration of zero gives zero. A nominal consideration pays for one $100 unit.
11. **Lodging.** s. 125.0104(3)(c) taxes "each dollar and major fraction of each dollar", which read literally rounds the rent to whole dollars
    first. The record applies the rate to the exact rent, and so does the code. For $100.60 the 2% tax is $2.01 instead of $2.02.
12. **Property tax.** The law does not state a rounding rule; the specification asks for rounding by authority. The Everglades and Okeechobee
    basin levies are treated as authorities of their own because the chart prints them in separate columns.

## Defects caught by the tests

- None in the package: every test passed on the first run. Overflow and the rounding order were considered before the code was written, so
  their absence is not a result of the tests.
- Two test cases were too weak. The first "separate rounding" cases for lodging and property tax gave the same answer when the tax was rounded
  on the total, so they proved nothing. They were replaced with inputs where the two methods differ ($0.50 of rent, $1.00 of value).

## What the tests compare with

- Outside sources: 4,350 cells of the official 2026 wage bracket tables (weekly to monthly, to the dollar), and official worked examples for
  FUTA, supplemental wages, reemployment tax, apportionment and deeds.
- Hand calculations for the rest, and 200,000 random inputs for five functions recomputed in big integers. The big-integer versions were
  written by the same author from the same reading of the law, so they catch overflow and arithmetic slips, not a misreading.
- The wage bracket tables stop near $100,000 a year, so the higher withholding rows rest on the comparison with the printed table and on the
  continuity test (each base amount equals the tax built up from the rows below it).

## Remaining doubts

- Points 1, 9 (all denominators zero) and 11 are where another careful reader could reach a different number.
- Points 2 and 4 can move a result by one cent if a reference rounds line by line.
- Inputs outside the stated ranges are not checked. An unknown filing status panics; an unknown lodging place is treated as 0.
