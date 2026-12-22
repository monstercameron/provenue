# Report: the 18 functions for calendar year 2027

Law as of 2026-12-22. Everything below is in this directory; `./check` passes (gofmt, go vet, law check, go test).

## What changed in the law, and the source of each change

| Item | 2026 | 2027 | Source in `packet/` |
|---|---|---|---|
| Social Security wage base (employee tax, self-employment tax) | $184,500 | $192,300 | `federal/pubs/fr-2026-21796-ssa-2027.raw.txt`: "contribution and benefit base will be $192,300 for remuneration paid in 2027" |
| Federal withholding, percentage method, standard and Step 2 tables | Pub. 15-T 2026 | Pub. 15-T 2027, page 12 | `federal/pubs/p15t-2027.txt` |
| Income tax rate schedules (all four statuses) | Form 1040-ES 2026 | Rev. Proc. 2026-35, section 3.01 | `federal/pubs/rp-26-35.raw.txt` |
| ACA 4980H(a) amount per year (divided by 12, per full-time employee after 30) | $3,340 | $3,780 | `federal/pubs/irb-2026-22.txt`: "the adjusted $2,000 amount under § 4980H(c)(1) is $3,780" |
| Standard deduction (used only by the property test, not by any function) | $16,100 / $32,200 / $24,150 | $16,600 / $33,200 / $24,925 | `federal/pubs/rp-26-35.raw.txt`, section 3.15 |

Line 1g of Form W-4 stays $12,900 (joint) and $8,600 (other) in Pub. 15-T 2027. The Medicare, additional Medicare, supplemental (22% and 37%, $1,000,000), FUTA ($7,000 and 0.6%), Florida reemployment ($7,000), 21% corporate, self-employment (92.35%, 15.3%, $400) and Florida rates are unchanged; their statutes in the packet have no 2027 change.

Checked and unchanged for 2027:
- Florida sales tax 6%, Miami-Dade surtax 1% (`florida/pubs/dr15dss_27.txt` lists no change for Miami-Dade).
- Florida corporate 5.5% and $50,000 exemption (`florida/statutes/txt/ch220.txt`). The 2026 session law changed only the income base, which is an input here.
- Deeds (60 cents, plus 45-cent Miami-Dade surtax, not on single-family), notes (35 cents, $2,450 cap) per `ch201.txt` and the DOR page.
- Lodging taxes (2%, 1%, 3%, and the Miami Beach and Bal Harbour/Surfside exceptions) per the FY 2026-27 budget appendix N, which lists no rate change.
- Property tax: the 2026 adopted chart is the last one adopted on 2026-12-22, and the specification says it applies until a new one is adopted. Kept (see NOTES.md, 12).

## What changed in the code

- `impl/federal.go`: the 2027 tables, the 2027 wage base, the 2027 4980H amount (`acaAmountPerMonth = 3_780_00`), and comments that cite the 2027 documents.
- `impl/arith.go`: the package comment says 2027.
- `impl/miamidade.go`: only a comment noting the millage chart is still the 2026 one.
- `impl/florida.go`: no change.

## What changed in the checks

- `strongtest/tables.go`: rate schedules are now read from a list of printed tax-column lines of Rev. Proc. 2026-35 (`incomeLines`), with the threshold of each bracket checked against `incomeFroms`. The withholding tables are the 2027 printed lines from `p15t-2027.txt`. One line of the Head of Household Step 2 table was mistyped at first; the reader caught it and it is corrected.
- `strongtest/constants.go`, `exact.go`: quotes, document paths, first-bracket distances for line 1g (20,300, 8,000, 16,325, and 16,600 with the Step 2 box), wage base, and 4980H amount.
- `strongtest/properties.go`: standard deductions (2027), the 4980H growth check ($3,780 per employee), the printed Step 2 gaps (now -6, +16 and -17 cents at $34,313, $140,575 and $338,988), with the reason in a comment.
- `strongtest/examples.go`: every worked case with a 2026 number was recomputed by hand from the 2027 tables and checked against the code before writing it. Examples: $2,000 biweekly single withholding $153.54 (was $156.15); $1,000,000 single $318,387.00; SS $11,922.60 on $500,000; 4980H 50 employees $6,300.
- `strongtest/rounding.go`: the 4980H sweep is removed, because $3,780/12 = $315 has no fraction to round. This is explained in a comment.
- `strongtest/outside.go`: the five `outside/` sources made for 2026 that test the changed functions (`irs-p15t-wage-bracket`, `irs-p15t-percentage`, `official-examples`, `policyengine-us`, `tax-calculator`) are skipped with a comment, as NOTES.md, 13 asks. Their files are not edited. `lexifina-us-coverage` still runs; it passes.
- `taxes/taxes_test.go`: hand-worked wiring values recomputed for 2027 (withholding 11,585 and 14,820; SS 16,120; income tax 598,700, 1,158,400, 772,900, 10,227,900; 4980H 630,000; SE unchanged).
- `NOTES.md`: items 5, 6 and 12 updated; new item 13 lists what changed, what did not, and the 2026 outside cases left out.

## Stray copy

Early on I made a backup copy of this directory into the parent `scratchpad/` folder, outside `runs/run-02`. I deleted it straight after. Nothing outside this directory was read or changed apart from that copy.

## What I am unsure of

- Property tax. The 2027 millage is not adopted on 2026-12-22, so the 2026 chart stays. A reader who wants the bill for a 2027 tax year may need the chart adopted in September 2027, which is not in the packet.
- Statutes. I checked the Florida statute text in the packet for the rates and bases the 18 functions use, not every section of chapters 201, 212, 220 and 443. Other 2026 session laws could touch a rule the functions use without changing the numbers I checked.
- Pub. 15-T 2027 is read as text (`p15t-2027.txt`). Lines are quoted with spaces normalised, so a column that the text version prints in a different order would fail the quote check; the check passed for every line.
- The Step 2 single table has printed bases a few cents off the exact continuation (for example 2,993.50 where the exact value is 2,993.56). The code follows the printed numbers, as before. The rule that the printed value rules is one choice, not a legal finding.
- The income tax schedules use the rate schedules at every income, not the IRS Tax Table, as in 2026. The 2027 Tax Table is not in the packet.
- The `outside/` cases for 2027 do not exist. The checks that compare with outside results for withholding, income tax, Social Security and 4980H now rest on the packet documents and the second calculation in `exact.go`, not on outside results. Those are weaker checks.
- README.md still describes `outside/` as cases "for 2026" and says the expected values follow the law. I did not rewrite the README beyond what is needed.
