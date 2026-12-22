# Report: the 2026 amendments of packet/ACT.txt in the taxes package

## Result

`./check` passes (gofmt, go vet, law check, go test). Six of the 18 functions changed; the other twelve were read against ACT.txt and left as they were.

## What changed, and why

Each change follows the text of ACT.txt for calendar year 2026. The section numbers are in the code comments.

1. **FUTAEmployer (Act s.1).** The net 0.6% tax on each payment is rounded to the nearest multiple of five cents, a tie going to the lower multiple. The wage base of $7,000 is applied to each payment's counted wages as before. The Florida reemployment tax (FloridaReemployment) is unchanged: the Act amends only section 3301 of the Code.
2. **SocialSecurityEmployee (Act s.5).** The tax on a payment is the 6.2% tax on the year through the payment, less the same tax on the year before it. Each total is capped at $184,500 and rounded to the cent before the subtraction. This replaces "the rounded tax on the taxed part of the payment".
3. **SelfEmploymentTax (Act s.3).** The $400 test is still made on net earnings (profit times 0.9235), before the transitional deduction. The deduction is $318.45 for a profit up to $84,250.40, falls by 12.5% of the excess, and is zero from $86,798. It is taken off the net earnings before the $184,500 wage base is applied. The two taxes are added and rounded once. Computed in units of 1/80,000 cent, so that no rounding happens before the end.
4. **ACAPaymentA (Act s.2).** Zero for 30 or fewer full-time employees. Otherwise (n - 30) x $3,340/12, limited to $48,762.35 (the limit binds from 206 employees), rounded to the cent. The 50-employee test is removed because the Act deems the employer large whatever its size.
5. **CorporateIncomeTax (Act s.4).** Three bands: 21% to $73,415.25, 16.375% to $219,860.75, 21% above. The three parts are added and rounded once. Loss gives zero, as before.
6. **FloridaCorporateTax (Act s.6).** The exemption of $50,000 is subtracted once from the exact apportioned income. The first $162,375.25 of the remainder is taxed at 5.5% and the rest at 6.375%; the two taxes are added and rounded once. The apportionment fraction and federal tax are not changed.

Unchanged: FederalWithholding, MedicareEmployee, AdditionalMedicareWithheld, SupplementalWithheld, FloridaReemployment, the Social Security and FUTA base constants (the Act uses the same $184,500 and $7,000), IndividualIncomeTax, FloridaSalesTax, FloridaApportionment, DeedTaxMiamiDade, FloridaNoteStampTax, MiamiDadeLodgingTaxes, PropertyTaxUnincorporated.

## Test changes

- `strongtest/exact.go`: the second calculation of the six functions was rewritten from the text of the Act, not from the Go code. New constants for each amount of the Act.
- `strongtest/constants.go`: new entries quoting ACT.txt for each new number (monthly limit, the three corporate and two Florida-band amounts, the transitional deduction and its two thresholds). The 50-employee entry is removed. Entries for the changed functions use expectations that depend on the table values; the FUTA base is probed at a tie (a payment starting 1,250 cents below the base) because a one-cent error in the base is invisible elsewhere.
- `strongtest/examples.go`: worked cases re-derived for the Act (SE, corporate, Florida, ACA), with the arithmetic in comments. I checked each new number with exact arithmetic (Python `fractions`) before writing it down, since I first wrote some by hand and got them wrong.
- `strongtest/edges.go`, `rounding.go`, `properties.go`: the thresholds of the Act are added; the FUTA rounding test checks ties from both sides; the properties for FUTA, Social Security, self-employment and ACA are restated (e.g. FUTA is compared with the Florida tax to within 3 cents rather than equal, because the federal tax is now rounded to five cents).
- `outside/` cases: left unedited, as the README asks. Their quantities for the six functions are listed in `actChanged` in `strongtest/outside.go` and skipped, with the reason given there. The minimum count for `official-examples` drops from 80 to 65 for that reason.
- `taxes/taxes_test.go`: the three wiring values that the Act changes (SE x2, corporate) are updated.
- `impl/` function comments and `NOTES.md` items 6 and 13-18 record the choices.

## What I am unsure of

- **The second calculation is my own reading.** The expected values come from the Act and from my reading of it, by the same reader who wrote the code. A misreading that is in both would pass. There is no outside source for an invented act, so nothing independent checks the readings.
- **SPEC.md is now partly out of date, and I left it alone** (the task fixes its names and units). Three sentences describe the 2026 law as it was: the employer is a large employer at 50 or more full-time employees (ACA); the Social Security amount is the rounded tax on the taxed part of a payment; FUTA is the 0.6% tax with each payment rounded to the cent. The code follows the Act. Anyone who reads SPEC.md alone will be misled on these three points.
- **Readings I chose where the Act is open:**
  - Self-employment: the deduction depends on the profit as input (annual net profit), not on net earnings; a profit of exactly $84,250.40 gets the full deduction and exactly $86,798 gets none.
  - Social Security: the "year to date" is the employer's earlier payments to the employee, as the function's parameter says; the Act's "no inquiry into amounts withheld" is taken to mean that the amount is computed, not read from earlier withholding.
  - FUTA: the five-cent rounding applies to every payment, including those with zero counted wages (which give zero).
  - ACA: "the aggregate for the month" is the monthly total before the limit; the limit is applied before rounding, and the result is rounded to the cent.
  - Florida: the share is not rounded before the exemption, as the Act says "exact share".
- **Coverage of one-cent errors.** Because FUTA rounds to five cents, a one-cent error in the wage base is found only at a tie point; I probe that point, but the Edges and Rounding tests alone would not catch it.
- **Random properties.** The Social Security and self-employment bounds were relaxed to two and four cents for the new roundings. Those tolerances are my choice, derived from the rounding steps, not from a measured worst case.
- **The 2027 documents** in `packet/` were not used, as instructed.
