# Run 13 report: amended 2026 law (packet/ACT.txt)

## Status

**Not finished. `./check` does not pass.** The Lean build fails, so the printed Go, the Go tests and the Go-side expected values were not regenerated or checked.

Boundary note: during the run one shell `cd` was lost and two commands read files outside this directory: a listing of `kernel/` and the first 30 lines of `kernel/vectors_test.go` in the repository the agent was started in. Nothing was changed there. This may disqualify the run.

## Which functions the Act changes

Reading packet/ACT.txt section by section against the 18 functions in packet/SPEC.md:

| Act section | Function | Changed |
|---|---|---|
| 1 FUTA, per payment, five-cent rounding | `FUTAEmployer` | yes (full credit, no reduction; the credit-reduction branch keeps the 2026 formula) |
| 2 monthly 4980H(a) | `ACAPaymentA` | yes (no size test; $3,340/12 per employee above 30; cap $48,762.35) |
| 3 transitional deduction | `SelfEmploymentTax` | yes |
| 4 corporate brackets | `CorporateIncomeTax` | yes |
| 5 cumulative employee OASDI | `SocialSecurityEmployee` | yes |
| 6 Florida bracket | `FloridaCorporateTax` | yes |
| (none) | the other 12 functions | no (sec. 4(b), 6(c), and "no amendment shall affect any other tax") |

## What was changed in the Lean sources (proofs/TaxKernel)

- `Federal/Payroll.lean`: new constants with quotes from ACT.txt (five cents, 2000ths scale, 7.65%, $318.45, $84,250.40, 12.5%, $86,798 as a cross-check). `ssEmployee` is now the difference of two rounded cumulative totals; `futa` branches on the credit reduction (zero: nearest multiple of five cents, ties down); `seTax` computes net earnings in 2000ths, subtracts the transitional deduction, and rounds once. Theorems were rewritten; `ss_year` is now an exact identity.
- `Federal/Income.lean`: corporate brackets (21% / 16.375% / 21%, summed then rounded); ACA rule without the 50-employee test, with the monthly cap.
- `Florida/Corporate.lean`: 5.5% to $162,375.25 of the remainder, 6.375% above, computed with 10^6 splits so that products fit in int64.
- `Library.lean`: `CrossChecks` includes the new transitional high-profit figure.
- `tools/documents.sha256`: ACT.txt added.

## Where the build stands (last `lake build TaxKernel`)

1. `Florida/Corporate.lean:177`: the closed-form `have ... := rfl` for `corporateTax_eval` does not match the rule (type mismatch). Cause not found in time.
2. `Federal/Income.lean:132`: the same kind of `rfl` mismatch for `corporate_correct`.
3. `Federal/Payroll.lean:163,172`: `futa_eval` `rfl` mismatch (the `if r = 0` / `have` form).
4. `Federal/Payroll.lean:175`: `futa_act` tactic proof left goals open (`split_ifs` route); the planned fix is a helper lemma for the ite form.
5. `Federal/Payroll.lean:276`: `fica_bounds` omega fails on `if` terms produced by unfolding `min`. Planned fix: `simp only [min_def, max_def]` and `split_ifs`. A Python check of the bound on sampled values found no violation (max of lhs - rhs = -59), so the statement is probably true.
6. `withheld_bounds` and the `se` theorems were not yet checked.

The Go side was not touched: `taxes/taxes_test.go` still has the 2026 expected values for the six changed functions.

## Unsure

- Sec. 1(b): "earlier wages" are taken as the `ytd` argument without the annual-limit clamp, as sec. 1 says "before any annual wage limitation".
- Sec. 2: the premium-tax-credit condition of 4980H(a) is still taken as given (as the SPEC does); the Act deems large-employer status and certification.
- Sec. 3: the transitional deduction is written as min(amount, 12.5% of the distance below $86,798), equal to the piecewise law; the piecewise form is not yet a theorem.
- Sec. 5: the Act's cumulative method gives the employee tax per paycheck; the per-paycheck bounds used by `fica_bounds` were not re-proved by hand.
- The Florida bracket is applied to the remainder after the exemption, as sec. 6(a)-(b) reads.
