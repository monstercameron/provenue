# Report: the 2026 Revenue Amendments Act in package taxes

## What changed in the code

Six of the 18 functions change. The other twelve are as they were for 2026 (checked by the existing tests, which still pass for them).

| Function | Act section | Change |
|---|---|---|
| `FUTAEmployer` | 1 | Each payment is taxed on its own: 0.6% of the part under the $7,000 base, rounded to the nearest 5 cents, ties down. Payments are added. |
| `ACAPaymentA` | 2 | Employers are large whatever their size, so 31 to 49 full-time employees pay too. One twelfth of $3,340 for each employee after 30, total capped at $48,762.35 for the month. |
| `SelfEmploymentTax` | 3 | Net earnings are 92.35% of profit. The $400 test is on those earnings. A transitional deduction (318.45, less 12.5% of profit above 84,250.40, zero from 86,798) comes off the earnings before the 12.4% and 2.9% parts, and the 12.4% part is limited by the unused base. One rounding. |
| `SocialSecurityEmployee` | 5 | The tax on a paycheck is the rounded 6.2% of the cumulative wages to the end of the paycheck (capped at the base), less the same for the wages before it. |
| `CorporateIncomeTax` | 4 | 21% of the first 73,415.25, 16.375% of the next band to 219,860.75, 21% above. Nothing for a loss. One rounding. |
| `FloridaCorporateTax` | 6 | The apportioned share is exact, less the $50,000 exemption; 5.5% of the remainder up to 162,375.25 and 6.375% above. One rounding. Still uses big integers. |

Files: `impl/federal.go` (the constants block at the top with the act's amounts, and the six functions), `impl/florida.go` (`FloridaCorporateTax`). `taxes/taxes.go` is unchanged; the signatures are the same as in `packet/SPEC.md`.

Not changed, on purpose: `MedicareEmployee`, `AdditionalMedicareWithheld` (section 5 and 3 say so), `SupplementalWithheld`, `FederalWithholding`, `IndividualIncomeTax` (section 4(b) and 3 say so), the Florida sales, reemployment, stamp, apportionment, lodging and property functions.

## What changed in the checks

- `strongtest/exact.go` (second calculation): rewritten for the six functions from the text of the act. `exactFUTA`, `exactSocialSecurity` return whole cents, since the rounding is inside them.
- `strongtest/constants.go`: the FUTA rate and the self-employment, 4980H and corporate/Florida entries now check the amended law; new entries quote `packet/ACT.txt` for the corporate bands, the Florida band, the transitional deduction, the 4980H amount and monthly limit, and the FUTA rounding. The "smallest large employer" entry (50 employees) was removed because the act replaces it.
- `strongtest/examples.go`: worked cases recomputed by hand for the new law (the self-employment, corporate, 4980H and Florida cases), plus new ones at the band edges, the monthly limit and the five-cent rule. Values were checked with a separate calculation in Python using exact fractions.
- `strongtest/properties.go`: the curves allow the extra rounding (two roundings for Social Security, five cents for FUTA), the Florida slope is 6.375%, the FUTA split tolerance is per payment, and the self-employment versus FICA check includes the deduction. The 4980H properties are restated for the cap.
- `strongtest/rounding.go`: the FUTA sweep was replaced by a check of the five-cent rule with ties (the tie count must be above zero). The one-rounding check for self-employment includes the deduction.
- `strongtest/edges.go` is unchanged; its amounts still hit the thresholds of the functions that changed (the edge lists were not extended, see below).
- `strongtest/outside.go`: outside cases for the changed functions are left out (the employee Social Security, FUTA, self-employment, 4980H, Florida corporate cases, and the Social Security and FICA lines of the policy-engine and tax-calculator files). The minimum counts were lowered for the official examples and the self-employment count was removed. The case files were not edited.
- `taxes/taxes_test.go`: the hand-worked wiring values for self-employment and corporate tax were updated.
- `NOTES.md`: the ACA choice now says the act overrides `SPEC.md`; new notes for the FUTA, Social Security, self-employment and Florida rules.

`./check -v` passes: gofmt, vet, the quote check against `packet/ACT.txt` and the other documents, and `go test`.

## What I am unsure of

1. **`packet/SPEC.md` still states the 50-employee rule** for `ACAPaymentA`. I left the spec alone because the task says the names, parameters and ranges stay; the code follows the act. A reader of the spec alone would be misled on this point.
2. **Weak constant checks.** The FUTA wage base at 1-cent resolution, and the Social Security wage base for shifts below about 9 cents, cannot be seen through the five-cent or cent rounding in the constant framework. The edges and the rounding checks catch larger errors. The Florida band check depends on the 0.00875-cent difference of the rates, which shows only some of the time; the exact second calculation and the worked examples are the main protection for that band.
3. **Thresholds in `edges.go`** were not extended with the new ones (84,250.40, 86,798, 73,415.25, 219,860.75, 162,375.25, the 175/176-employee cap point). The examples and the second calculation cover them at specific points, but the edge lists are the stronger test and I did not get to add them.
4. **Reading of section 1(b).** I took "earlier wages" to mean all earlier wages of the year, including wages above the base, as the preamble asks for "wages otherwise subject ... before any annual wage limitation". The function takes the year-to-date amount as given, so a caller must pass the full earlier wages.
5. **Reading of section 3.** The $400 test is applied to net earnings after the 7.65% reduction and before the transitional deduction, as written. The deduction is tested against annual net profit. Net profit is the input; no other reading seemed open.
6. **Section 6 band.** I read "the positive remainder" as the amount after the $50,000 exemption, as the act's section 6(a) describes it.
7. **Monthly ACA limit** is applied to the exact total before rounding, as written in section 2(c).
8. **`outside/` cases** for the changed functions were not re-derived for 2026; they are simply left out, as the README asks.
