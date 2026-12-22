# Control team "teamb": notes

- Start: 2026-12-22T14:33:16Z
- End: 2026-12-22T14:37:24Z (both from `date -u`)
- Written by one AI coding agent. Not opened: `proofs/`, `kernel/`, `tax/`, `bench/external/`, `devlog/`, `bench/control/teama`.
- Run: `mise x -- go test ./bench/control/teamb`. All tests pass; statement coverage is 100%. This is a research project, not tax advice.

## Method

Read the record, compare its key numbers with the archived law, write the code, then write table-driven tests with expected values worked by hand.
Amounts stay exact and are rounded once, half up, except where the law or the specification asks for more roundings (apportionment, lodging,
property tax). Inputs are assumed valid, as the specification says.

## Records used

| Function | Records |
|---|---|
| all federal | `fed-rounding-rules` |
| `FederalWithholding` | `fed-income-tax-withholding-automated` |
| `SocialSecurityEmployee`, `MedicareEmployee`, `AdditionalMedicareWithheld` | `fed-social-security-employee`, `fed-medicare-employee`, `fed-additional-medicare-withholding` |
| `SupplementalWithheld`, `FUTAEmployer` | `fed-withholding-supplemental-wages`, `fed-futa` |
| `SelfEmploymentTax` | `fed-self-employment-tax` |
| `CorporateIncomeTax`, `IndividualIncomeTax`, `ACAPaymentA` | `fed-corporate-income-tax`, `fed-individual-income-tax`, `fed-aca-4980h-a` |
| `FloridaSalesTax` | `fl-sales-tax-general`, `fl-discretionary-surtax`, `mdc-discretionary-sales-surtax` |
| `FloridaCorporateTax`, `FloridaApportionment` | `fl-corporate-income-tax`, `fl-corporate-apportionment` |
| `FloridaReemployment` | `fl-reemployment-tax` |
| `DeedTaxMiamiDade`, `FloridaNoteStampTax` | `fl-doc-stamp-deeds`, `fl-doc-stamp-miami-dade-surtax`, `mdc-documentary-surtax`, `fl-doc-stamp-notes` |
| `MiamiDadeLodgingTaxes` | `mdc-tourist-development-tax`, `mdc-professional-sports-tax`, `mdc-convention-development-tax`, `mdc-lodging-combined-rates` |
| `PropertyTaxUnincorporated` | `mdc-property-tax-millage-2026`, `fl-property-tax-computation` |

Read directly in `law/`: the Pub. 15-T page 12 tables and Worksheet 1A, the Form 1040-ES rate schedules, 26 U.S.C. 1402, 26 CFR 31.3102-1,
31.3402(g)-1 and 301.6313-1, ss. 212.054, 212.12, 220.14, 220.15, 201.08 and 443.131, F.S., rules 12B-4.012, 12B-4.051, 12A-15.004 and 12C-1.015,
Form F-1120N, GT-300015, Form DR-15N, the 2026 millage chart, and the county budget footnotes on lodging taxes.

## Ambiguities and choices

1. **Self-employment $400 floor.** The record contradicts itself. Its formula compares the exact net earnings with $400; its edge case says a profit of
   $433.13 is the first one taxed, "0.9235 * 433.13 = 400.0". The exact product is 399.995555, which is below $400. I compare the exact amount
   (26 U.S.C. 1402(b)(2) says "less than $400", and 26 CFR 301.6313-1 says fractions of a cent count in the computation), so $433.13 gives 0 and $433.14 gives
   $61.20. Someone who first rounds Schedule SE line 4c to the cent gets $400.00, and a tax, at $433.13. Only that one input differs.
2. **Self-employment rounding.** The 12.4% and 2.9% parts are added before one rounding. Rounding each part can differ by a cent.
3. **Withholding rounding.** Pub. 15-T gives no rounding for lines inside the worksheet. I keep exact fractions and round once. Payroll software that
   rounds each line to the cent can differ by a cent.
4. **Withholding inputs.** `dependents`, `otherIncome` and `deductions` are read as yearly amounts and `extra` as an amount per pay period, as on Form W-4.
5. **Individual income tax below $100,000.** The law requires the printed Tax Table, which works in $50 bands and whole dollars. The 2026 table is not in the archive and
   the specification asks for cents, so the function gives the rate schedule amount.
6. **ACA.** The function is only told the number of full-time employees. It assumes the employer is a large employer and that an employee
   received a premium tax credit, so 31 to 49 employees also give a payment (part-time hours can make such an employer large).
7. **Sales tax.** State tax and surtax are added and rounded once, as GT-300015 and Form DR-15N add the rates. The statute does not say this about an item above $5,000.
   "Carried to the third decimal place" is read as cutting there, which equals half-up rounding of the exact amount; rounding twice would differ, for example at $0.21.
   `items5000Base` is ignored: the function covers one item, so the base is the smaller of the price and $5,000.
8. **Florida corporate tax.** Apportioned income is not rounded before the exemption and rate are applied. The form can be filled in whole dollars, which would differ by cents.
   A full-year exemption of $50,000 is used, not shared with a group.
9. **Apportionment.** Both six-decimal roundings are half up; the form does not give a direction. The weights 33 1/3% and 66 2/3% are exact fractions. If all three
   denominators are zero the law gives no answer and the function returns 0. "Insignificant" denominators are a Department decision and are not detected.
10. **Deed with no consideration.** Returns 0. The minimum tax for a nominal amount follows from the stated amount ($10 is one unit).
11. **Lodging base.** s. 125.0104(3)(c), F.S. taxes "each dollar and major fraction of each dollar", which could mean rounding the rent to whole dollars first. I follow the record
    and apply the rate to the exact rent. For $100.60 the 2% tax is $2.01 here and $2.02 on the other reading.
12. **Property tax "authority".** I round each of the 13 columns of the millage chart separately. Some belong to the same body (three for the school board, two for the county), so
    rounding by body could differ by a few cents. The law gives no rounding rule.

## Defects caught by my own tests

- **In the tax code: none.** No tax function gave a wrong value in any test run.
- **In a test: one.** The comparison with the official wage bracket tables first failed in 30 of 4,794 cells. The test rounded to the cent and then to the
  dollar (or ten cents), and rounding twice moves 62.496 to 62.50 and then to 63. The expected values were not touched. The exact yearly amount was moved to its own function
  (`annualWithholding`), the test now rounds once from it, and all cells agree.
- **While writing, before any test:** the Florida corporate product (income x millionths x 55) passes 64 bits at the largest input, so it uses `math/big`; the self-employment
  formula was ordered so that the 12.4% applies after the wage base limit, which keeps it inside 64 bits.

## Other checks

- A throw-away script compared the three sets of bracket tables in the code with `research/federal.json`: identical.
- A test checks that each bracket starts at the tax where the previous one ends. The only gaps are in the printed single Step 2 table, where the IRS rounded to whole dollars.
- The 13 levies add up to the printed 16.8983 mills.
- Published examples used as tests: Pub. 15 section 7 example 3, the first Form 940 example, rule 12C-1.015(4), and two Department of Revenue deed examples.

## Remaining doubts

- The wage bracket tables stop near $100,000 a year, so the 32% to 37% withholding rows are checked only by hand-worked values, continuity and the table comparison.
- Most expected values were worked by the same agent that wrote the code, so a misreading of the law could be in both.
- The choices most likely to differ from another careful reading are 1, 2, 7, 11 and 12.
- The 60-cent Miami-Dade deed rate rests on the rule and the Department's page; the archived s. 201.02 says 70 cents.
- The local machine runs Go 1.28rc1, a release candidate.
