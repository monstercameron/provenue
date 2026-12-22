# Report

The code now computes the law of 2026 as amended by `packet/ACT.txt`. Six of the 18 functions change; the other twelve are untouched. `./check` passes.

## Changes in `impl/`

| Section | Function | New rule |
|---|---|---|
| 1 | `FUTAEmployer` | 0.6% of the part of the payment within the $7,000 base, rounded directly to the nearest five cents; a tie goes to the lower multiple |
| 2 | `ACAPaymentA` | no minimum of 50 employees: (employees - 30) x $3,340 / 12, so the payment starts at 31; at most $48,762.35 a month (reached at 206) |
| 3 | `SelfEmploymentTax` | after the $400 test, net earnings are reduced by $318.45. The deduction falls by 12.5% of the profit above $84,250.40 and is zero from $86,798. Both taxes use the reduced earnings; one rounding |
| 4 | `CorporateIncomeTax` | 21%, but 16.375% of the part from $73,415.25 to $219,860.75; one rounding |
| 5 | `SocialSecurityEmployee` | rounded tax on the capped year-to-date wages including the payment, less the rounded tax on those before it |
| 6 | `FloridaCorporateTax` | 5.5% of the first $162,375.25 after the exemption, 6.375% of the rest; one rounding |

`round.go` has one new helper, `divHalfDown`. `taxes/taxes.go` is unchanged.

## Changes in the checks

- `constants.go`: the new numbers, each with its passage in `ACT.txt`, and quotes for the rules without a number. `exact.go`: the second calculation follows the text of the act.
- `examples.go` and `taxes_test.go`: new cases worked by hand. `edges.go`, `rounding.go`, `properties.go`: new thresholds, ties and roundings, and properties that no longer held replaced.
- `outside.go`: outside cases to which the act gives another answer are left out; those with the same answer before and after are kept. The list is in the comment on `Outside`. The case files are unchanged.
- As a test of the tests, I planted 18 single faults in a copy of `impl/` (thresholds off by one cent, a wrong rate, the old rounding, a second $400 test, and so on). The suite caught all 18.
- `README.md` and `NOTES.md` describe the amended law.

## Points to know

- `packet/SPEC.md` still says that a large employer has 50 or more employees, and that the Social Security amount for a paycheck is the rounded tax on that paycheck. The act changes both
  expressly, so the code follows the act. I left `SPEC.md` as it is.
- I read the twelve other functions as unchanged because the act says that it affects no other tax. `FloridaReemployment` has the same $7,000 base as `FUTAEmployer` but keeps ordinary rounding to the cent.
- I found no passage of the act with two plausible readings that would change a result. What remains is the limit named in the README: one reader wrote both the code and the second calculation, so a
  misreading made in both would not be noticed.
