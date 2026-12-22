# Report: the 18 functions for calendar year 2027

Status: `./check -v` passes (gofmt, go vet, law check, go test).

## What changed in the law, and what did not

Changed for 2027 (all from the packet):

| Item | 2026 | 2027 | Source in packet |
|---|---|---|---|
| Social Security wage base (employee tax, self-employment) | $184,500 | $192,300 | `federal/pubs/fr-2026-21796-ssa-2027.raw.txt` ("the OASDI contribution and benefit base is $192,300 for 2027") |
| Section 4980H(a) amount per FTE after 30 (yearly) | $3,340 | $3,780 (so $315 a month) | `federal/pubs/irb-2026-22.txt`, Rev. Proc. for 2027 ("the adjusted $2,000 amount under § 4980H(c)(1) is $3,780") |
| Federal income tax rate schedules (single, joint, head of household, married filing separately) | Form 1040-ES 2026 | Rev. Proc. 2026-35, section 3.01 | `federal/pubs/rp-26-35.raw.txt` |
| Pub. 15-T annual percentage method tables, standard and Step 2 checkbox | 2026 | 2027, page 12 | `federal/pubs/p15t-2027.txt` |

Standard deductions (used only by the property test that adds up withholding and income tax) go from $16,100 / $32,200 / $24,150 to $16,600 / $33,200 / $24,925 (Rev. Proc. 2026-35, section 3.15).

Checked and unchanged for 2027: Social Security rate 6.2%, Medicare 1.45%, Additional Medicare 0.9% over $200,000 (statutory, not indexed), the $1,000,000 supplemental threshold, the 22% and 37% supplemental rates (Pub. 15, 2027), the Form W-4 line 1g amounts $12,900 / $8,600 (Pub. 15-T 2027, Worksheet 1A, unchanged structure), FUTA $7,000 and 6.0% gross (Pub. 15 2027), corporate income tax 21%, the self-employment formula (92.35%, 12.4%, 2.9%, $400 floor), Florida sales tax 6% and the Miami-Dade 1% surtax with its $5,000 item cap (DR-15DSS for 2027, Miami-Dade 1%, no expiry), the Florida corporate rate of 5.5% and $50,000 exemption, apportionment weights, reemployment wage base $7,000, note stamp tax, deed tax, and the Miami-Dade lodging rates.

The Miami-Dade property millage is unchanged in the code. The only chart in the packet is the 2026 adopted chart, and `SPEC.md` says the last adopted chart applies until a new one is adopted. The 2027 chart is adopted in September 2027 and is not in the packet, so the function keeps the 2026 levies. This is the largest open point for 2027 bills.

## Code changes

- `impl/federal.go`: new Social Security wage base; new 4980H amount; the three Pub. 15-T 2027 annual tables (standard and Step 2); the four 2027 income tax schedules. Comments now cite the 2027 sources.
- `strongtest/tables.go`: the income schedules are read from the printed Rev. Proc. 2026-35 tax lines (`taxLines`, new `readBrackets`), and the withholding tables from the 2027 Pub. 15-T lines. Each line is a verbatim quote, checked by the law check.
- `strongtest/constants.go`: quotes and document paths moved to 2027 documents for the wage base, the 4980H amount, the Step 2 line 1g rule, and the supplemental rates. Each first-taxed amount after line 1g moved to the 2027 bracket start ($20,300 joint, $8,000 single, $16,325 head of household, $16,600 Step 2 joint). The standard deduction quotes now come from Rev. Proc. 2026-35.
- `strongtest/exact.go`: wage base $192,300, 4980H amount $3,780.
- `strongtest/examples.go`, `taxes/taxes_test.go`: hand-worked numbers recomputed from the 2027 tables and wage base. Each was worked out again from the documents, not copied from the code.
- `strongtest/properties.go`: standard deductions for 2027; the ACA property uses $3,780 and $315 per employee; the Step 2 jump test lists the three printed lines of the single Step 2 table that do not continue exactly (see below); the two-jobs test has a tolerance of 38 cents, explained in the comment.
- `strongtest/rounding.go`: the ACA sweep is removed. $3,780 / 12 = $315 exactly, so nothing rounds and the sweep could never meet its own "every kind of fraction" rule.
- `strongtest/outside.go`: see below.

## Outside cases

- `irs-p15t-wage-bracket` and `irs-p15t-percentage` (all 2026 tables) are no longer run.
- Cases in `official-examples`, `policyengine-us` and `tax-calculator` whose quantity depends on the changed law are left out (`outdated2027` in `outside.go`). These are the income tax and withholding, Social Security, self-employment tax, and the 4980H payments. The files are not edited.
- The `official-examples` threshold drops from 80 to 34 comparisons, the number that remains. The `income_tax_before_credits` and `self_employment_tax` counts are no longer required in the calculator test, since those cases are left out.
- All other outside cases (Florida, FUTA, Medicare, Additional Medicare, lodging, deed, reemployment) still run, because their law did not change.

## Things I am not sure of

1. **Printed Step 2 table gaps.** The single Step 2 table, as printed for 2027, does not continue exactly from the row before at three lines: 6 cents below at $34,313, 16 cents above at $140,575, 17 cents below at $338,988. Each was checked by hand from the printed numbers. The code uses the printed bases, as it did for 2026 (where there were two such lines). The jump test now expects these three values.
2. **Two-jobs tolerance of 38 cents.** The top Step 2 line is a whole dollar off the doubled schedule plus the standard deduction, for single and head of household alike (for example $343,138 against $343,137.50 for head of household). Two equal jobs therefore differ from the full-year tax by up to 37 cents at the 37% rate. This is a property of the printed tables, not a rounding error in the code.
3. **FUTA.** The 0.6% net rate still quotes the 2026 Form I-940 (the only I-940 in the packet). The 2027 Pub. 15 gives the gross 6.0% rate but not the 5.4% credit, so the 2027 source for the credit is the 2026 form. I assume it did not change.
4. **Florida and county items.** No 2027 documents exist for the Florida corporate statute, the reemployment statute (ch. 443 in the packet is the current text with the 2026 amendments), the documentary stamp rules, or the Miami-Dade lodging rates (the budget appendix is FY2026-27). They are kept as they were, because nothing in the packet changes them. The quotes for these still come from the 2026 files in `more-2026/`.
5. **Outside cases for changed quantities.** Removing them reduces the independent check on the income tax and withholding functions. Those functions are now checked by the printed 2027 tables, the second calculation and the hand-worked cases only. No new outside results were made, as the README requires.
6. **Withholding worked examples.** Each was recomputed by hand from the 2027 tables; I did not check them against an outside calculator, because none is in the packet for 2027.
