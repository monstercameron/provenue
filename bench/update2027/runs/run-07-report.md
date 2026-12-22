# Report: 18 taxes for calendar year 2027

`./check` passes. The numbers were read from the documents in `packet/`; no function changed its name, parameters or shape.

## What changed

| Function | 2026 | 2027 | Source |
|---|---|---|---|
| `FederalWithholding` | six schedules of Pub. 15-T (2026) | all thresholds and base amounts of the six schedules in Pub. 15-T (2027), section 1 | `p15t-2027.txt` |
| `SocialSecurityEmployee`, `SelfEmploymentTax` | wage base $184,500 | $192,300 | `fr-2026-21796-ssa-2027.raw.txt` (Pub. 15 (2027) agrees) |
| `IndividualIncomeTax` | Rev. Proc. 2025-32 | the four tables of Rev. Proc. 2026-35, section 3.01 | `irb-2026-48.txt` (agrees with `rp-26-35.raw.txt`) |
| `ACAPaymentA` | $3,340 a year | $3,780 a year | Rev. Proc. 2026-22 in `irb-2026-22.txt` |

## Checked and unchanged

- Withholding: Worksheet 1A has the same lines, line 1g is still $12,900 or $8,600, and the percentages are the same.
- Supplemental wages: 22%, and 37% above $1 million (Pub. 15 (2027), section 7). The constants now quote the 2027 edition.
- Miami-Dade sales surtax: 1% on Form DR-15DSS for 2027, which the constant now quotes. The $5,000 limit per item stays.
- Rates of Social Security, Medicare, Additional Medicare (from $200,000), FUTA (6% less 5.4% on $7,000), self-employment tax, and the 21% corporate rate: the U.S. Code sections have no
  change for 2027, and Pub. 15 (2027) confirms the payroll figures.
- Section 4980H: 50 employees to be a large employer, 30 employees free.
- Florida corporate tax, apportionment, reemployment tax, note and deed stamp taxes: the provisions used carry no change that starts in 2027.
- County room taxes: the FY 2026-27 budget lists the same rates and areas.
- Property tax: the 2026 chart is the last adopted one, so by `SPEC.md` it applies.
- Not relevant: Rev. Proc. 2026-26 (premium tax credit percentages) and TIP 26(73B)-01 (a new filing website).

## Theorems and tests

- The plain numbers in the theorems follow the 2027 documents. The proof that a year of withholding equals the year's income tax now uses the 2027 standard deductions ($33,200, $16,600, $24,925).
  It ties the standard schedules to the income tax tables.
- The printed Step 2 schedule for single filers now has three small steps instead of two: 6 cents a year too low from $34,313, 10 cents too high from $140,575, 7 cents too low from $338,988.
  The table is computed as printed. The theorems about it state the new steps, and a largest drop of 17 cents a year instead of 12.
- `taxes/taxes_test.go`: expected amounts worked again by hand; three withholding cases added (top joint bracket, and both sides of the step at $34,313).
- `kernel/` was printed again by `./check`.

## Unsure

- Property tax for a bill issued in November 2027 will use rates adopted in September 2027, which do not exist yet.
- The room and deed tax sources are not dated for all of 2027: the budget runs to September 30, 2027, and the deed tax page has no year.
- A few theorem notes still name documents of 2026 or without a year in `more-2026/` (form instructions, ch. 200, the Department's 2026 reemployment rate page). No 2027 edition was in the packet.
