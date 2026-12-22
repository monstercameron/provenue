# REPORT: the 18 functions for calendar year 2027

## Result

`./check -v` passes (Lean builds, audit clean, law check 254 constants with 0 problems, gofmt, vet, go test).
The 2026 numbers are gone from the proofs; the kernel and `taxes` now compute 2027.

## What changed, and why

Each change was taken from a document in `packet/`. Each constant still carries a quote that `tools/lawcheck.py` finds word for word.

1. **FederalWithholding** (`proofs/TaxKernel/Federal/Withholding.lean`). Publication 15-T (2027), Worksheet 1A, all six schedules (standard and Step 2 checkbox, for each of the three filing statuses) were replaced by the 2027 tables. Line 1g is unchanged ($12,900 joint, $8,600 otherwise). The 2027 tables imply the 2027 standard deduction: each standard schedule starts at the 2027 deduction less line 1g ($33,200 and $16,600 and $24,925).
2. **IndividualIncomeTax** (`Federal/Income.lean`). Rev. Proc. 2026-35, section 3.01, Tables 1 to 4 (2027 thresholds, bases and rates). The theorems that state the table as marginal rates were rewritten with the 2027 thresholds. `withholding_equals_tax` now uses the 2027 standard deductions.
3. **SocialSecurityEmployee and SelfEmploymentTax** (`Federal/Payroll.lean`). The wage base is $192,300 for 2027 (SSA notice in `packet/federal/pubs/fr-2026-21796-ssa-2027.raw.txt`). Every reference to the base changed, including the self-employment rule that uses it.
4. **ACAPaymentA** (`Federal/Income.lean`). The 2027 amount is $3,780 (Rev. Proc. 2026-22, in `irb-2026-22.txt`, factor 1.8916224814, rounded down to $10). One-twelfth of $3,780 for each full-time employee after 30; zero below 50. At 50 employees the payment is $6,300 (it was $5,566.67 in 2026).
5. **FloridaSalesTax and MiamiDadeSalesTax** (`Florida/Sales.lean` unchanged, `MiamiDade/Local.lean`). The Miami-Dade surtax is still 1% in the 2027 DR-15DSS, so the value is unchanged. Its source is now `packet/florida/pubs/dr15dss_27.txt`, not the 2026 file.
6. **Citations** were updated to 2027 where the 2027 document is the source: Publication 15 supplemental wages (22%, and 37% above $1 million; unchanged), the Form W-4 line 1g text.

Unchanged after checking the packet: corporate tax 21%; Medicare 1.45%; Additional Medicare 0.9% over $200,000 (statutory); FUTA $7,000 and 5.4% credit; self-employment rates and the $400 floor; Florida corporate tax (5.5%, $50,000 exemption, apportionment weights); reemployment tax ($7,000 base); note stamp tax; deed stamp and surtax rates; Miami-Dade room taxes (2%, 1%, 3%; Appendix N of the FY 2026-27 budget); the property rule.

## Tests

`taxes/taxes_test.go` expected values were recomputed for 2027: withholding cases 11585 and 14820 (both computed exactly, as in the test comments), Social Security 62000, self-employment at the wage base 26782, income-tax bracket ends 598700, 1197400, 799300 and 10664525, and ACA 630000.

## Checks beyond `./check`

I wrote a separate Python implementation of the seven functions that depend on 2027 rates (withholding for all statuses and both Step 2 settings, Social Security, Additional Medicare, FUTA, self-employment, income tax for all four statuses, ACA). The Go functions agreed on 900 random inputs with no mismatches. The Florida, lodging and property functions were not re-implemented outside Lean; their code is unchanged and their checks pass.

## What is unsure

- **Single, Step 2 checkbox table is not continuous in the printed 2027 table.** The printed values differ from the continuous marginal tax by -6 cents a year from $34,313, +10 cents from $140,575 and -7 cents from $338,988. As a result, the annual tentative withholding falls by 5.88 cents when the annual wage goes from $34,312.99 to $34,313.00, and by 16.65 cents at $338,988. I implemented the table as printed, as 2026 was. A reader who expects a continuous formula would get a different answer by up to a cent per paycheck.
- **Property tax uses the 2026 adopted millage chart.** No 2027 chart is in the packet, and by the rule in SPEC.md the last adopted chart stays in force until September 2027. The function will need the 2027 chart then.
- **Florida statutes in the packet are labelled 2026.** I assumed the statutes relied on (ss. 201, 212, 220, 443 and the room and deed taxes) did not change for 2027. The packet has no 2027 Florida statute or Department of Revenue rate page for these items, apart from the surtax table.
- **Miami-Dade room tax rates** come from the FY 2026-27 budget, which runs to September 2027. The FY 2027-28 budget may change them for part of 2027.
- **Not used**: Publication 15 2027 Step 2 wording beyond the tables; Rev. Proc. 2026-26 (premium tax credit percentages, not one of the 18 functions); IRB 2026-48 (proposed rules); TIP 26(73B)-01 (filing system, no rate change); the 2026 files in `more-2026/`.
- Rounding: every function rounds once, to the cent, half up, as SPEC.md requires. For withholding, the 2027 Publication 15-T worksheet can be rounded at each line; the difference can be one cent, as the 2026 notes say.
