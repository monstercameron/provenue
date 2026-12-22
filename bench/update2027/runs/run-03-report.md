# Report: the 2026 functions under the Calendar Year 2026 Revenue Amendments Act

Six of the 18 functions change. The printed Go of the other rules is the same as before, comments aside.

| Function | Act | New rule |
|---|---|---|
| `FUTAEmployer` | sec. 1 | 0.6% of the part of the payment below $7,000, rounded once to the nearest five cents, ties to the lower |
| `ACAPaymentA` | sec. 2 | no size test: due from 31 employees on; exact aggregate limited to $48,762.35, then rounded |
| `SelfEmploymentTax` | sec. 3 | $400 test on 92.35% of profit; then a deduction of $318.45, phased out by profit from $84,250.40 to $86,798; then the wage limit; one rounding |
| `CorporateIncomeTax` | sec. 4 | 21%, but 16.375% on the part from $73,415.25 to $219,860.75; one rounding |
| `SocialSecurityEmployee` | sec. 5 | rounded tax on the capped yearly total after the payment, less the rounded tax on the capped total before it |
| `FloridaCorporateTax` | sec. 6 | 5.5% of the first $162,375.25 after the exemption, 6.375% of the rest; one rounding |

## What was changed

- `proofs/TaxKernel/Federal/Payroll.lean`, `Federal/Income.lean`, `Florida/Corporate.lean`: new constants that quote `packet/ACT.txt`, the six rules, and their theorems restated from the
  text of the Act. Theorems that no longer hold were replaced: the 50-employee cliff, the first self-employment tax of $61.20, and Social Security rounded per payment. `ss_year` is now
  stronger: the year's tax is exactly the rounded yearly tax, however pay is split. The constant for 50 employees was removed because nothing uses it.
- `Common.lean`, `Rule.lean`, `Library.lean`: a rounding helper `halfDown` with its specification `NearestLow`, needed for the five-cent rule; the end of the phase-out ($86,798) is a cross-check.
- `taxes/taxes.go`: comments only. `taxes/taxes_test.go`: expected amounts worked again by hand, and new cases at both sides of the new limits.
- `README.md`: names the Act, describes `halfDown`, and uses the Medicare rule as its example because the corporate rule is no longer that simple.
- `kernel/*_gen.go` and `kernel/testdata/` were printed by `./check`.

## How it was checked

`./check` passes. In addition, a second version of the six functions was written directly from the Act with exact fractions (Go `math/big`) and compared with the package on one million
random points with extra weight on the limits, plus every headcount from 0 to 100,000 and every cent of profit through the phase-out: no difference. That test was temporary and is not in the directory.
It was written by the same author as the rules, so it finds slips in the arithmetic, not a wrong reading of the Act.

## Readings and doubts

- `packet/SPEC.md` still says that an employer is large exactly from 50 employees on. Section 2(a) of the Act overrides this ("regardless of size", "including counts of 31 through 49"). `SPEC.md`
  was left as it is, because it is fixed.
- The $400 test uses net earnings before the transitional deduction and is not repeated (sec. 3(a) and (c)). The phase-out is measured on net profit, not on net earnings.
- Section 1 covers only employers without a credit reduction. The internal rule `FutaTax` also accepts a credit reduction; there it keeps the old rounding to the cent. `taxes` never uses that branch.
- The Social Security tax on a payment can differ by a cent from 6.2% of that payment. That is the effect of section 5.
- I have no open doubt about any amount.
