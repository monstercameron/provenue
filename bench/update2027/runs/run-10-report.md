# Report: the 18 functions for calendar year 2027

`./check -v` passes: all Lean proofs build, the audit finds only the standard axioms, the law check passes, and `go test` passes.

## What changed, and why

Each change follows the sources in `packet/`. Every changed number has a quote from the 2027 document that is checked by `tools/lawcheck.py`.

1. **Owner's federal income tax** (`IndividualIncomeTax`, `proofs/TaxKernel/Federal/Income.lean`).
   The four rate tables now come from Rev. Proc. 2026-35, section 3.01 (Tables 1 to 4). Only the thresholds changed, plus the bracket theorems that state them. The rates (10% to 37%) are the same.
   The standard deduction in the withholding cross-check is now $33,200 (joint), $16,600 (single and married separately) and $24,925 (head of household), from section 3.15.

2. **Withholding** (`FederalWithholding`, `proofs/TaxKernel/Federal/Withholding.lean`).
   All six schedules of Pub. 15-T (2027), Worksheet 1A, are replaced: the standard and the Step 2 checkbox schedules for joint, single/separate and head of household. Line 1g is unchanged ($12,900 joint, $8,600 otherwise), and the file of the quote is now `p15t-2027.txt`.
   The theorems were restated for the new numbers. The cross-check that withholding equals the year's tax on wages less the standard deduction still holds with the new numbers.

3. **Social Security wage base** (`SocialSecurityEmployee`, `SelfEmploymentTax`).
   $192,300 (SSA determinations for 2027, Federal Register 2026-21796). This is the base for both the employee and self-employed parts.

4. **ACA payment for not offering coverage** (`ACAPaymentA`).
   Section 4980H(c)(1) is indexed to $3,780 for 2027 (Rev. Proc. 2026-22, in IRB 2026-22). The payment is one-twelfth of $3,780 for each full-time employee after the first 30. At 50 full-time employees it is $6,300.00. The arithmetic of the index (2000 times 1.8916224814, rounded down to $10) is proved.

5. **Miami-Dade surtax source** (`MiamiDade/Local.lean`).
   The citation now points to Form DR-15DSS for 2027 (`florida/pubs/dr15dss_27.txt`). The rate is still 1%.

6. **`taxes/taxes_test.go`.**
   The hand-worked expectations were recomputed from the 2027 tables, not copied from the output. The cases are: withholding (single, then Step 2 head of household), Social Security on $10,000 with $180,000 paid so far, the self-employment case with the wage base, the income tax at the end of each bracket (single $52,025, joint $104,050, head of household $69,650, separate $396,825), and the ACA case (20 employees above 30, one month). The file was gofmt'd.

## What I checked and found unchanged for 2027

- Corporate income tax: 21% (IRC 11(b)).
- FUTA: 6% on the first $7,000, with the 5.4% credit.
- Medicare 1.45% and Additional Medicare 0.9% above $200,000 (statute).
- Supplemental withholding: flat 22%, and 37% above $1 million (Pub. 15, 2027).
- Florida corporate income tax: 5.5% and the $50,000 exemption (statute).
- Florida sales tax 6%, and the $5,000 item limit.
- Florida reemployment tax wage base $7,000 (statute). The packet has no 2027 rate notice, so the rate schedule is taken as it was.
- Florida documentary stamp tax on notes and deeds, and Miami-Dade deed rates (60 cents and 45 cents per $100).
- Florida apportionment weights.
- Miami-Dade property tax: `SPEC.md` says the last adopted chart applies until a new one is adopted. The packet has only the 2026 chart, so the 2026 millage is used for 2027.
- Miami-Dade lodging taxes: the packet has only the FY2026-27 budget, which gives rates of 2%, 3%, 1% and 1%. I found no change in the rates.

## What I am not sure of

- **Step 2 checkbox schedule for single and separate filers.** The printed thresholds are whole dollars ($34,313, $140,575, $338,988), but the printed bases imply thresholds with half-dollar amounts ($34,312.50 and so on). The printed table is not exactly continuous. I implemented it as printed, as the 2026 code did. The result is jumps of about 6 cents at $34,313, a 10-cent rise at $140,575 and a 17-cent fall at $338,988. These are recorded in `boxSingle_marginal`, `boxSingle_not_mono` and `boxSingle_almost_mono`. A reference that uses exact half-dollar thresholds would differ by a few cents near those points. I did not decide between the two readings.
- **Florida statutes are cited as "(2026)".** I did not change those labels, because the numbers in them did not change. The statute texts in `packet/` were not checked against a 2027 version.
- **Florida lodging and property numbers** depend on the 2026 budget and the 2026 millage chart, as noted above. If the county adopts new millage for 2027 before the ruling date, these would change. They did not, as far as the packet shows.
- **Rounding.** Withholding is still rounded once at the end, as before. The rounding of each worksheet line is not modelled.
- I did not re-verify the 2026-vs-2027 changes in other IRS documents (IRB 2026-48 and others) beyond the 18 functions. The 18 functions do not use the items that changed there, such as HSA and IRA limits.
