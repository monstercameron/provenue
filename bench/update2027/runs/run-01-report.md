# Report: the 18 functions for calendar year 2027

Status: `./check` passes (Lean build, printed Go, gofmt, axiom audit, law check with 0 problems over 254 constants, go vet, go test).

## What changed, and why

Every changed number was taken from a document in `packet/` and is quoted in its constant, so `tools/lawcheck.py` confirms each one.

1. **Owner's income tax (`IndividualIncomeTax`)**: the rate tables now come from Rev. Proc. 2026-35, section 3.01, Tables 1 to 4 (married filing jointly, head of household, single, married filing separately). Each table's brackets and base amounts were checked for internal consistency: each base equals the previous base plus the previous rate times the bracket width. The `income_*` theorems were rewritten to the new thresholds and still pass.
2. **Withholding (`FederalWithholding`)**: the annual percentage-method schedules (standard and Step 2 checkbox) now come from Pub. 15-T (2027), section 1. The standard deduction implied by the schedules is $33,200 (joint), $24,925 (head of household) and $16,600 (single or separate), which matches Rev. Proc. 2026-35, section 3.15. The line 1g amounts ($12,900 and $8,600) and the line 1k allowance ($4,300) did not change in the 2027 Pub. 15-T. The theorem `withholding_equals_tax` ties the standard schedules to the 2027 income tables and passes.
3. **Social Security wage base (`SocialSecurityEmployee`, `SelfEmploymentTax`)**: $192,300 for 2027, from the SSA notice in the Federal Register (`fr-2026-21796-ssa-2027`). It was $184,500 in 2026.
4. **ACA payment for no coverage (`ACAPaymentA`)**: $3,780 for 2027, from Rev. Proc. 2026-22 (`irb-2026-22.txt`), which uses the premium adjustment percentage 1.8916224814. The old source (Rev. Proc. 2025-26) covers the premium tax credit table, not this amount. The payment at 50 full-time employees is now $6,300.00 (it was $5,566.67).
5. **Miami-Dade sales surtax (inside `FloridaSalesTax`)**: the rate is still 1%. The citation now points to the 2027 DR-15DSS (`florida/pubs/dr15dss_27.txt`), which lists no change for Miami-Dade.
6. **Tests (`taxes/taxes_test.go`)**: the hand-worked expectations for the changed tables were recomputed and some inputs were moved to the new table boundaries, so each comment states the arithmetic. I checked the results by hand: `FederalWithholding` 11585 and 14820, `IndividualIncomeTax` 598700, 1197400, 799300 and 10664525, `ACAPaymentA(50)` 630000, `SelfEmploymentTax` 26782 and `SocialSecurityEmployee` 27900.

## Checked and unchanged for 2027

- Corporate income tax, 21% (IRC 11(b)).
- Supplemental withholding: 22%, and 37% above $1 million, still in Pub. 15 (2027), section 7.
- Medicare, Additional Medicare (threshold $200,000 by statute), FUTA ($7,000 base, 6.0% rate, 5.4% credit) and the self-employment factor and $400 floor.
- Florida: corporate tax rate 5.5% with a $50,000 exemption and the apportionment weights; sales tax 6% with the $5,000 single-item limit; note stamp tax (35 cents, capped at $2,450); reemployment wage base $7,000; the documentary stamp rates for Miami-Dade deeds (60 and 45 cents).
- The county lodging taxes (`MiamiDadeLodgingTaxes`).
- The property tax chart (`PropertyTaxUnincorporated`).

## What I am unsure of

- **Property tax.** The packet holds only the 2026 adopted millage chart. The 2027 chart is adopted in September 2027, after the date of the law here, so I kept the last adopted chart, as the SPEC says. If "2027" means the 2027 tax roll, this function will be wrong once that chart is adopted, and nothing in the packet can fix that now.
- **No 2027 statute or 2027 Florida rate source.** The packet has only 2026 versions of the Florida statutes (chapters 200, 201, 212, 220, 443), the 2026 documentary stamp page and the 2026-27 budget appendix N. I assumed these did not change for 2027 because no 2027 document in the packet says otherwise. The new DR-15DSS and the TIP (2026) do not touch the rates the code uses. This is an assumption, not a confirmed fact.
- **Step 2 checkbox, single or married filing separately.** The printed 2027 schedule is not exactly a marginal-rate tax. It differs by a few cents at some thresholds (−6 cents from $34,313, +10 cents from $140,575, −7 cents from $338,988). I implemented it as printed, which follows the SPEC's "the publication is the authority". The schedule is therefore not monotone: at $338,988.00 it withholds 17 cents less than at $338,987.99. The theorems `boxSingle_not_mono` and `boxSingle_almost_mono` state this. The 2026 version had a similar but different irregularity.
- **Rounding of the withholding.** I kept the rule of the code: exact worksheet, rounded once to the cent. The publication permits this but does not require it.
- **Scope.** Ordinary income only, as the SPEC says. The 2027 capital gains and other Rev. Proc. 2026-35 items are not part of any of the 18 functions.
- **Not done.** I did not compare the functions with independent calculators or with any output other than the proofs and my hand arithmetic, so the tests of many random inputs were not run against an outside answer.
- **Citations.** The text of some Florida citations still says "(2026)" because I found no 2027 statute text. The comments in the Lean sources were otherwise updated to 2027 where the figures changed.
