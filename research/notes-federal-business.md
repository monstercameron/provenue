# Notes: federal business taxes, second group, and penalties

Working notes for `proofs/TaxKernel/Federal/Business.lean` (34 rules, 90 constants) and `proofs/TaxKernel/Federal/Penalties.lean` (10 rules, 40 constants). Written December 22, 2026.
Paths are relative to `law/federal/` unless stated.

## Records that disagree with, or say less than, the archived law

| Record | What the record says | What the archived law says | What the rule does |
|---|---|---|---|
| `fed-gambling-winnings-withholding` | 24% was derived by counting brackets; no 2026 IRS page was found | IRC 1(j)(2)(F) (`usc/sections/s1.txt`) makes the "third lowest rate" of 3402(q)(1) the *fourth* lowest. Pub. 505 for 2026 (`pubs/p505-2026.raw.txt`) prints "a flat 24% rate" | cites both; a theorem shows that 24% is the fourth rate of the 2026 table |
| `fed-corporate-amt` | silent on when the income test must be met | 59(k)(1)(A): the test counts once met for any prior year ending after 2021, and then stays met | the test rule covers one test year; its description says the rest |
| `fed-beat` | formula: regular tax less adjusted credits | 59A(b)(1)(B): the regular tax is reduced "but not below zero" | includes the floor at zero |
| `fed-individual-amt` | the increase for married filing separately is in "55(d)(3) flush text" and has no rate | it is in 55(d)(2); the rate is 50%, because 55(d)(4)(A)(ii)(IV) replaces 25% in all of paragraph (2) | uses 50% |
| `fed-failure-to-file` | cites Rev. Proc. 2025-32, section 4.53, for the $535 minimum | the $535 is in section 4.52; 4.53 is about other returns | cites 4.52 |
| `fed-estimated-tax-individual`, `-corporate` | one interest rate rule for both | 6621(b)(2)(B): for individuals the first-quarter rate also covers April 1 to 15. Corporations use the second-quarter rate of 2027, which was not published on December 22, 2026 | first-quarter 2027 days run to April 15 for individuals and must stop at March 31 for corporations |
| `fed-information-return-penalties` | "per return amount x count, capped per year" | each correction period has its own cap, and the cap in 6721(a)(1) covers all failures of the year together | all three caps |

## Slips in the official sources

- 26 CFR 301.6651-1(f), example 1: the table prints $50, but the text says $58 and $60 - $2 = $58. The rule gives $58.
- Rev. Proc. 2025-32, sections 4.57 and 4.58, print "August 1, 2026" for returns due in 2027 (already noted in the record).
- IRC 3402(q)(1) still says "third lowest", which is wrong when read without 1(j)(2)(F).

## Results that are not obvious

1. **Long-term gain can cost more than ordinary income.** The 0% rate for joint filers stops at $98,900 but the 12% bracket runs to $100,800. With $200,000 of taxable income, raising the gain part from $99,200 to $101,100 raises the tax
   from $26,480 to $26,537 (`gain_can_cost_more`). The ceiling at the ordinary tax also really binds there (`gain_ceiling_binds`, $57).
2. **Correcting an information return sooner can cost more.** 17,000 returns corrected by August 1 cost $2,095,500, the cap; moving one of them to the 30-day period gives $2,095,560 (`infoReturns_sooner_costs_more`).
3. **A 42% marginal rate** inside the 2026 phase-out of the individual AMT exemption (`amt_marginal_42`).
4. **Two earners at exactly $200,000 each** have no Additional Medicare Tax withheld and owe $1,350 (`additionalMedicare_two_earners`).
5. **A year without tax protects an individual but not a corporation** from estimated tax (`owner_zero_prior`, `corpInstallment_edges`).
6. **A surviving spouse** has a $250,000 threshold for the net investment income tax but $200,000 for the Additional Medicare Tax.
7. **BEAT without credits** cannot arise while modified taxable income is at most twice taxable income (10.5% is half of 21%). Corporate AMT without a foreign credit cannot arise while 15 x book income is at most 21 x taxable income.
8. **Published numbers derived from other published numbers**: the 16 nonresident alien add-on amounts from the $16,100 standard deduction and the $4,300 allowance; the Pub. 15 rates for misclassified workers (7.44%, 1.74%, 0.18%, 8.68%, 2.03%, 0.36%)
   from IRC 3509; the ends of the AMT phase-out; all 25 quarterly interest rates from one short-term rate per quarter.

## Modelling choices and limits

- **Individual AMT** has no capital gains. With long-term gain or qualified dividends the result is an upper bound (IRC 55(b)(3)). Estates and trusts are not covered.
- **QBI deduction**: one business with positive income. Several businesses, losses, REIT dividends, publicly traded partnerships and cooperatives are not covered. For a service business inside the phase-in range the three reduced items are rounded to the
  cent before the wage limit is applied, because the exact three-way product does not fit in 64 bits. The effect is estimated at no more than one cent; this estimate is argued, not proved. Inputs are limited to $250 million of income and
  $5 billion of wages and of property.
- **Excess net passive income**: passive income up to $10 million (int64). The income amount and the tax are rounded separately, as in the Form 1120-S worksheet.
- **Corporate AMT and BEAT tests** compare three-year totals, so no average is rounded. Short years and predecessor rules are for the caller.
- **Bonus depreciation**: the 40% election is left out because it cannot apply to a calendar 2026 year. Section 280F limits for cars are not covered.
- **Unrelated business income**: corporations with up to three businesses; trusts are not covered.
- **Tip credit**: one employee and one month. The food service minimum wage is $5.15, by statute.
- **FUTA**: one state; Schedule A is not covered. Line 8 and line 10 are rounded separately, as on the form.
- **Late return**: no fraud rates. The minimum uses the unpaid tax (6651(b)(1)); the statute's words "required to be shown as tax" could be read as the tax before payments.
- **Late payment**: one unpaid amount for all months. Use the rule once for each part paid at a different time.
- **Estimated tax**: the annualized and seasonal methods are not covered. The two-thirds share for farmers and fishermen is left out: 66 2/3 percent is not a whole number per 100,000.
- **Interest on unpaid tax** is not computed. It is compounded daily (6622(a)), the language has no loops, and the official factor tables (Rev. Proc. 95-17) are not archived. The simple-interest addition for estimated tax is computed.
  `compound_ge_simple` proves that simple interest never overstates compound interest; one year at 7% is about 7.25%.

## Official examples reproduced

26 CFR 1.199A-1(c)(3) examples 1 to 3 and (d)(4) examples 1 to 6 (5 and 6 moved to the same place in the 2026 range); 26 CFR 301.6651-1(f) examples 1(a) and 2; the line 10 worksheet of the 2026 Form 940 instructions ($859.80); the Rose Co. deposit example of
Pub. 15 ($51,000 and $48,000). No independent tax calculator was run against these rules in this task.

## How the files were checked

- `lake build TaxKernel.Federal.Business TaxKernel.Federal.Penalties`: success.
- In a scratch copy of the repository with both files added to `Library.lean`: `tools/lawcheck.py` 0 problems, `tools/proofnotes.py` 0 problems, axiom audit clean, no duplicate names, all calls and constants consistent, `go vet` and
  `go test ./kernel/...` pass on the generated code. In that copy `Library.lean` ran the consistency checks with `#eval` instead of the kernel-checked theorem.
- Federal records marked `kernel: yes` that no rule names after this work: `fed-rounding-rules` and `fed-futa-credit-reduction`. Neither was part of this task.
