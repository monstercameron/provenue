# Run 19 report: amending the 2026 taxes to follow packet/ACT.txt

**Status: NOT FINISHED. `./check` FAILS.** The Lean build fails in `proofs/TaxKernel/Library.lean` (see "Blocker"). The Go package `taxes` and its test were not updated. The work below is partial and must not be used as the amended law as it stands.

## Which functions change (from reading the act)

The act says that everything it does not change stays as for 2026. Six of the 18 functions change:

| Function | Act section | Change |
|---|---|---|
| `FUTAEmployer` | s. 1 | Full credit, no reduction: per payment, 0.6% of the part within the $7,000 base, rounded to the nearest 5 cents, ties down. |
| `ACAPaymentA` | s. 2 | Applies from 31 full-time employees (not 50); capped at $48,762.35 a month. |
| `SelfEmploymentTax` | s. 3 | Transitional deduction ($318.45, falling to 0 at $86,798 of profit) taken after the $400 test and before the wage limit. |
| `CorporateIncomeTax` | s. 4 | 21% / 16.375% / 21% bands at $73,415.25 and $219,860.75, rounded once. |
| `SocialSecurityEmployee` | s. 5 | Difference of two rounded cumulative taxes (each total capped at $184,500). |
| `FloridaCorporateTax` | s. 6 | 5.5% on the first $162,375.25 of the remainder, 6.375% above. |

The other 12 are unchanged by the act (including `IndividualIncomeTax`, which s. 4(b) excludes).

## What was changed in the files

- `proofs/TaxKernel/Federal/Payroll.lean`: `ssEmployee` rule body (difference of rounded cumulative taxes); `futa` body (new branch when `creditReduction = 0`, 2026 branch kept otherwise); `seTax` body (deduction, then the $400 test, then rounding). Added the act's parameters (`seTransitional*`). Theorems rewritten: `ssEmployee_eval`, `ss_year` (now exact), `fica_bounds`, `withheld_bounds`, `futa_full`, `futa_max`, `seTax_eval`, `seTax_correct`, `se_floor_edge` (now expects 1248 cents at $433.14). Removed `seTax_lines` (a cross-check of the 2026 Schedule SE lines; no longer true in that form). The theorem bounds for FICA were loosened by 2.5 cents (`9w+150` to `9w+250`; `46w+200` to `46w+250`) to allow the one-cent cumulative rounding. This is a weakening, made on purpose, and must be reviewed.
- `proofs/TaxKernel/Federal/Income.lean`: `corporate` body (three bands); `acaNoOffer` body (cap `acaCap`, the 50-employee test removed; `acaSize` removed); theorems `corporate_correct`, `aca_eval`, `aca_correct`, `aca_amounts_cap`. Params `corpRateMiddle`, `corpBand1`, `corpBand2`, `acaCap` quote `packet/ACT.txt`.
- `proofs/TaxKernel/Florida/Corporate.lean`: **unchanged (restored to the original).** My attempt is saved as `proofs/TaxKernel/Florida/Corporate.attempt-not-built.txt`. It does not build: `corporateTax_eval` (`rfl`) timed out, and I had not finished the proof.
- Not changed: `taxes/taxes.go` (its doc comments for the six functions still describe 2026 law), `taxes/taxes_test.go`, `packet/SPEC.md`. SPEC's prose for `SocialSecurityEmployee` ("rounded tax on the part taxed") and `ACAPaymentA` ("large employer exactly when 50 or more") now describe the 2026 law; I left SPEC untouched on purpose.

## Blocker

`Library.lean` line 58 (`covers ... Params`): every numeric literal in a rule body must match a constant in a `...Params` list. My new literals (for example `14644550`, `250000`, `600`, `73880`, `8679800`, `31845 * 8`, `875`, `8000000000`) are not registered as parameters, so the check is false. Each needs a named parameter with a quote from `packet/ACT.txt`, or a derivation from parameters. The Lean build therefore stops there. This is the next thing to fix.

## Reference values (independent check, not from the Lean code)

`/tmp/ref.py` computes the amended law with exact fractions. Values:
- `FUTAEmployer(1000000, 200000) = 3000` (unchanged); `FUTAEmployer(100000, 0) = 600`; `FUTAEmployer(700000, 0) = 4200`.
- `ACAPaymentA`: 30 -> 0, 31 -> 27833, 49 -> 528833, 50 -> 556667 (unchanged), 205 -> 4870833, 206 -> 4876235 (cap), 100000 -> 4876235.
- `SelfEmploymentTax(43313, 0) = 0`, `(43314, 0) = 1248` (was 6120), `(1000000, 18450000) = 25858` (was 26782).
- `CorporateIncomeTax(10000000) = 1977046` (was 2100000).
- `SocialSecurityEmployee(1000000, 18000000) = 27900` (unchanged); `(100, 19000000) = 0`.
- `FloridaCorporateTax(20000000, 500000) = 275000` (unchanged, below the first band); `(10^10, 10^6) = 637039172`.

These should be checked against the act by someone else, not taken from this file.

## Unsure about

- FUTA: I applied the act only where the credit reduction is 0. For a state with a reduction, the 2026 rule is kept. The act does not say what happens there.
- FUTA rounding "nearest multiple of five cents" is implemented as `5 * ceil((x - 2.5)/5)`, which gives ties down; checked by hand for 2.5, 7.5 and 2.6.
- SE: the 7.65% step is kept as the 2026 92.35% (the same number); the deduction table is implemented as `min(31845, (86798 - P)/8)`, which matches the act's table at both ends.
- ACA: the cap is applied to the monthly aggregate before rounding; the two orders agree for an integer cap.
- Florida: the act's "remainder" is `income x fraction - $50,000`, with the apportionment fraction exact. The planned split of the 6.375% band into whole cents and millionths is not verified.
- `withheld_bounds` needed a case split on w (w = 1..4 and w >= 5) because `omega` could not prove the bound for small wages; this is correct but not elegant.
- I did not run the other 12 functions' tests after the change because the build fails first.

## Not done

- Blocker above (Library parameters), then build and check of Florida, then `taxes.go` comments, then `taxes_test.go` expected values (changed: `SelfEmploymentTax` 6120 -> 1248 and 26782 -> 25858; `CorporateIncomeTax` 2100000 -> 1977046), then new test cases for the new edges, then `./check`.
