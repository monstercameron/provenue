# Report: the 18 functions for calendar year 2027

`./check` passes. The code computes 2027 only.

## What changed in the calculations (`impl/`)

| Function | Change | Source in `packet/` |
|---|---|---|
| `FederalWithholding` | all six annual tables (standard and Step 2 checkbox). Line 1g stays $12,900 / $8,600, and the steps of Worksheet 1A are the same | Pub. 15-T (2027), Worksheet 1A and the table on page 12 |
| `SocialSecurityEmployee`, `SelfEmploymentTax` | wage base $184,500 -> $192,300 | SSA determinations for 2027; Pub. 15 (2027) says the same |
| `IndividualIncomeTax` | all four rate tables; the seven rates are the same | Rev. Proc. 2026-35, section 3.01 (also in I.R.B. 2026-48) |
| `ACAPaymentA` | yearly amount $3,340 -> $3,780, so $315 a month for each counted employee | Rev. Proc. 2026-22 in I.R.B. 2026-22 |

Only numbers changed. No calculation has a new shape.

## What did not change, and why

- `MedicareEmployee`, `AdditionalMedicareWithheld`, `SupplementalWithheld`, `FUTAEmployer`: Pub. 15 (2027) repeats 1.45%, 0.9% above $200,000, 22% and 37% around $1 million, and 6.0% less 5.4% on $7,000.
- `CorporateIncomeTax`: 26 U.S.C. 11 still says 21%.
- `FloridaSalesTax`: Form DR-15DSS for 2027 lists Miami-Dade at 1%, with no expiration date; 6% and the $5,000 limit stand in ch. 212.
- `FloridaCorporateTax`, `FloridaApportionment`, `FloridaReemployment`, `FloridaNoteStampTax`, `DeedTaxMiamiDade`: I searched chapters 201, 220 and 443 for dates from 2026 on. None touches these rates, the exemption, the weights or the wage base.
  Tax Information Publication 26(73B)-01 is only about a new filing website.
- `MiamiDadeLodgingTaxes`: the county budget for 2026-27 lists the same three taxes and areas.
- `PropertyTaxUnincorporated`: the chart adopted in September 2026 is the last one, and `SPEC.md` says that it applies until a new one is adopted.
- Rev. Proc. 2026-26 (premium tax credit percentages) affects none of the functions.

## What changed in the checks

- Constants, quotes, worked cases, thresholds and tables now come from the documents for 2027. The code's income tax tables were taken from the text of Rev. Proc. 2026-35, those of the tests from the Bulletin.
  The quote check now covers each income tax table as a whole with its heading.
- New group `PrintedTables` (`strongtest/printed.go`): it reads the wage bracket tables and the per-period percentage tables of Pub. 15-T (2027) and compares about 5,000 printed amounts with `FederalWithholding`. All agree within the rounding of the tables.
- Cases in `outside/` were made for 2026. Left out: all withholding with the 2026 tables, all income tax, and Social Security or self-employment cases that depend on the old wage base. The selection looks at the inputs only, not at results.
  The rest still runs. The files were not edited. The comment above `Outside` gives the list.
- The gaps that the IRS prints in the Step 2 tables are now three (at $34,313, $140,575 and $338,988, single) and the test states them.
- `ACAPaymentA` has no fractions of a cent in 2027, so its rounding test can no longer show a wrong way to round.
- `README.md` and `NOTES.md` were updated (new notes 13 to 16).

## What I am unsure of

- **Income tax has no outside check by a calculator for 2027.** It is checked against the two printings of the Rev. Proc., the second calculation, and the withholding tables plus the standard deduction.
- **Reemployment wage base.** s. 443.1217(2)(a)2., F.S., suspends the $7,000 base in a year in which principal of a federal advance is due. No document says that this is so for 2027, so I kept $7,000.
- **Sources for unchanged facts.** A few quotes still come from undated or 2026 documents in `more-2026/` (Florida rules on stamp tax, Form RT-89, Form F-1120N, ch. 125). I found nothing in `packet/` that contradicts them.
- The choices of `NOTES.md` where the law is open (the $400 test on unrounded earnings, one rounding of the self-employment tax, half up in the apportionment) are unchanged.
