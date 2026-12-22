# Report: taxes amended for the Calendar Year 2026 Revenue Amendments Act

## Result

`./check` passes (`./check -v` shows every step ok). Lean proves every rule, the audit finds only the standard axioms, the law check passes for all 265 constants, `go vet` and `go test` pass.

A cross-check against an independent exact-fraction model (Python `Fraction`, not the Lean formulas) over 9,000 random and boundary inputs for the six changed functions found no mismatch. That check program was a scratch file and is not in the directory.

## Which functions change

The act changes six of the 18 functions. The other twelve are unchanged for 2026, as the act's opening paragraph requires ("No amendment shall affect the computation of any other tax, payment, deduction or withholding").

| Function | Act section | Change |
|---|---|---|
| `FUTAEmployer` | 1 | Net rate 0.6% on the part of the paycheck inside the $7,000 base, rounded to the nearest five cents, ties going down. Was: 0.6% rounded to the cent. |
| `SocialSecurityEmployee` | 5 | Cumulative method: round 6.2% of the year to date through the paycheck, round the same for the year before, subtract. Was: 6.2% of the part below the base, rounded once. |
| `SelfEmploymentTax` | 3 | 7.65% reduction of profit, then a transitional deduction ($318.45, reduced by 12.5% of profit above $84,250.40, zero from $86,798), the $400 test applied after the 92.35% step, one rounding of the sum. |
| `CorporateIncomeTax` | 4 | Three bands: 21% to $73,415.25, 16.375% to $219,860.75, 21% above. Unrounded sum, rounded once. |
| `ACAPaymentA` | 2 | No size test of 50: any month with more than 30 full-time employees pays $3,340/12 for each one above 30, capped at $48,762.35 for the month. |
| `FloridaCorporateTax` | 6 | After apportionment and the $50,000 exemption: 5.5% on the first $162,375.25 of the remainder, 6.375% on the rest. Rounded once. |

## Files changed

- `proofs/TaxKernel/Federal/Payroll.lean`: `ssEmployee`, `futa`, `seTax` rules and their theorems; new parameters with quotes from `packet/ACT.txt`.
- `proofs/TaxKernel/Federal/Income.lean`: `corporate` and `acaNoOffer` rules and theorems, with example values.
- `proofs/TaxKernel/Florida/Corporate.lean`: `corporateTax` rule (with a split of the product so it fits in 64 bits) and theorems.
- `kernel/*_gen.go`, `kernel/testdata/*`: printed by `./check`, not edited by hand.
- `taxes/taxes.go`: wrapper calls and doc comments; `FUTAEmployer` no longer passes a credit-reduction argument.
- `taxes/taxes_test.go`: hand-worked values updated (SE, corporate, the two Social Security and FUTA cases), and new cases added at the band edges, the five-cent tie, the ACA threshold and cap, and the Florida band.
- `tools/documents.sha256`: `packet/ACT.txt` added to the archived documents.

`packet/SPEC.md` and the law files are unchanged.

## Judgement calls

1. **FUTA credit reduction.** The act governs an employer with the full credit and no credit reduction. I removed the `creditReduction` input from the rule rather than invent a rule for other employers. `FUTAEmployer` always passed 0 there anyway. The kernel function `FutaTax` now takes two arguments.
2. **Self-employment, the $400 test.** I applied it to 92.35% of profit (the act's "net earnings" after section 3(a)), as the act says, before the transitional deduction, and did not repeat it. A profit of $433.13 owes nothing; $433.14 owes $12.48. The Medicare part is on all net earnings; the Social Security part is on the lesser of net earnings and $184,500 minus wages already subject to Social Security, floored at zero.
3. **Social Security, cumulative method.** I read "total wages ... through and including the payment" as the year to date from this employer, with the $184,500 limit applied to each running total as section 5(a)(3) says. Over a year the sum is exactly the rounded 6.2% of the year's capped wages.
4. **ACA.** The cap is applied to the exact monthly aggregate before rounding; because $48,762.35 is a whole cent amount the result is the same either way. At exactly 30 full-time employees the formula gives zero, so the lemma is stated for fewer than 30 and for 30 and above.
5. **Florida.** The 5.5% rate is kept from section 220.1105(5) for the first band; the act's rates are used for the split. The apportionment fraction, the exemption and the no-AMT rule are unchanged, as the act says.
6. **FUTA rounding ties.** "Nearest multiple of five cents, a tie going to the lower": implemented as the nearest multiple of five cents, with exact halves going down (e.g. 0.6% of $12.50 = 7.5 cents gives 5 cents).

## Changes to the proofs I had to make

- The Social Security theorems now state the exact cumulative formula; `ss_year` is exact (no drift), so the old `overYear_drift` bound is no longer used for it.
- `withheld_bounds` now says "plus three cents" (was "plus two"), because one Social Security paycheck can differ from its exact share by up to one cent. `fica_bounds` now says "plus a few cents" (9w + 250 in cents, was 9w + 150).
- `seTax_lines` (Schedule SE line-by-line agreement with the 2026 method) was removed: it compares with the old method, which the act replaces.
- Rules are kept inside the interval checks (`Rule.safe`) with `max 0`/`min` clips whose values are provably unchanged (e.g. a remainder under 10^6 in the Florida rule). A rounding denominator of 10^11 exceeds the 10^9 limit on `halfUp`, so that rounding is done in two steps (divide by 1,000, then by 10^8), which gives the same integer.

## What I am unsure of

- The act is invented; my reading of each section is the only check on it. Every number in the rules is quoted from `packet/ACT.txt` and `lawcheck` confirms the quotes, but whether a quote means what I took it to mean is a reading question.
- Ambiguities in the act that I resolved one way: the $400 test (point 2), whether the Social Security cap uses running totals of this employer's wages only (point 3), and whether the Florida 5.5% rate needs its own quote from the act rather than the statute (point 5).
- Only the six changed functions were cross-checked independently; the unchanged twelve were not re-derived.
- The cross-check compares rounding models I wrote in Python. It does not check the act's intent beyond my reading of it.
