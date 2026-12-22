# Theorem review, round 2

Reviewed 25 statements at `4cb0544` against the archived law. **6 false, 4 scope, 2 text, 0 empty, 10 holds, 3 unclear.** These verdicts concern the legal claims. Lean checks the stated mathematics.

I used the verdicts as round 1 did: `false` where the calculation fails for a taxpayer or transaction that the inputs accept, and `scope` where the ordinary formula is right but nothing says which cases to leave out. No rule with a `false` or `scope` verdict has a condition that excludes the case shown. I ran the forced amounts through the generated Go kernel. The two amounts for the property plan come from its kernel rule with the same value entered twice; I did not run the plan itself. I started no Lean process. The [records](round-02.json) give inputs in kernel units, verbatim quotations and proposed repairs. Source paths below start at `proofs/TaxKernel/`. Earlier findings are under `research/facts/compare/`.

All six `false` verdicts were already known there, in whole or in part. New are the single value in the property plan, the Form 944 case, the rounding before the $60 test and the two text findings.

## Findings

**false · `healthFailure_correct`** (`Federal/Special.lean:836`) — A church plan has one affected person and 30 days that are all excused, and the IRS finds the failure first. The theorem forces the minimum of $2,500. IRC §4980D(b)(3)(C) says that the minimum does not apply to a church plan, so the tax is $0. The COBRA half fails too: an employer with 10 employees all last year is charged $3,000 for one person and 30 days, but §4980B(d)(1) takes it out of the tax. The Limits sentence mentions exceptions; no input or condition asks. Known: `compare/2.json:1428,1381`.

**false · `gifts_correct`** (`Federal/Income.lean:320`) — A corporation that is a qualified rancher has $1,000,000 of income and makes a $500,000 qualified conservation gift of farm land. The theorem allows at most $90,000.01. IRC §170(b)(2)(B) allows all of it, because such gifts are outside the 1% floor and the 10% ceiling. For a $5,000 gift the rule gives $0 and the law $5,000. Ask for these gifts separately. The theorem also proves bounds only: a rule that always returns zero would satisfy it. Known in part: `compare/1.json:790`.

**false · `beer_edges`** (`Federal/Alcohol.lean:373`) — A small brewer in a controlled group has 30,000 barrels as its share of the 60,000-barrel quantity. On 60,000 barrels the theorem forces $210,000. IRC §5051(a)(5)(A) divides the quantity among the members, so the tax is $585,000. Ask for the brewer's share. The edges are right for a brewer that stands alone. Known: `compare/4.json:387`.

**false · `annualReport_printed`** (`Florida/Filing.lean:649`) — An LLC mails its check on April 30, with that postmark, and the state receives it on May 4. The input asks when the fee is received, and "After May 1" gives $538.75. Section 605.0213(3) treats the check as received on the postmark date, so $138.75 is due. Put the postmark rule in the question. The seven printed totals themselves are right. Known: `compare/5.json:1422`.

**false · `leaseholdTax_cliff`** (`Florida/SalesMore.lean:826`) — Rent is $200,000 a year and six months are left. The input counts a partial year as one, and the theorem forces $95.47. Rule 12C-2.010(1)(a)6. apportions the tax by months, which gives $47.74. That is under $60, so nothing is due. Known: `compare/5.json:284`. One point is new. At a lease value of $119,990.43 the exact tax is $59.9952, less than $60, but the rule rounds first and charges $60.00. The archive has no passage on rounding before this test, so the $119,990.00 in the text is an assumption.

**false · `seSs_correct`** (`Federal/Payroll.lean:311`) — Net earnings of $100 for the year give $12.40. Under IRC §1402(b)(2) net earnings below $400 are not self-employment income, so the tax is $0. Known: `compare/1.json:529`. The theorem also names no year: $184,500 is the base for 2026, and the archived notice gives $192,300 for 2027.

**scope · `bill_is_for_one_place`** (`Business/Cases.lean:218`) — New. The property plan asks for one taxable value and uses it for all four lines. For business property the 10% yearly cap covers "all levies other than school district levies" (Fla. Stat. §193.1555), so the two values can differ. A Miami building worth $1,200,000 for schools and $1,000,000 for the rest owes $21,279.00. The plan gives $19,954.40 or $23,945.28, depending on which value is entered. The kernel rule `PropertyTaxBill2026` already accepts both values. The plan should ask for both, also for land in the business year.

**scope · `coal_correct`** (`Federal/Excise.lean:570`) — A producer sells 100 tons of underground coal for $2,000, in the stream of export. The theorem gives $88.00 and Publication 510 gives $0. Lignite is also exempt under IRC §4121(c). Only the rule description mentions lignite, and nothing mentions exports. Known: `compare/3.json:1461`.

**scope · `ownerInstallment_correct`** (`Federal/Penalties.lean:91`) — The theorem says that the installment is a quarter of the yearly amount "whatever the six answers are". A farmer with $40,000 of expected tax gets $9,000 for April 15. IRC §6654(i)(1) gives farmers and fishermen one installment, due the next January 15. An owner with late income may use a smaller annualized installment under §6654(d)(2). Known: `compare/2.json:648`.

**scope · `employer_year`** (`Business/Payroll.lean:305`) — No earlier entry found. The title says that a year is four quarterly returns. Employers in the Form 944 program file one yearly return (26 CFR §31.6011(a)-1(a)(5)). With wages of $1,000.25 a quarter the rule gives $248.08, where one return gives $248.06. The error is at most two cents. The text also promises the two-cent bound for "the yearly employer amounts", but the formula proves it for Social Security only.

**text · `ss_shares_equal`** (`Federal/Payroll.lean:155`) — The title says that the employer pays exactly what the employee pays, and the text gives Form 941 as the reason. The formula compares one paycheck. With 13 weekly paychecks of $10.10 the employee pays $8.19 and the employer's settled tax for the quarter is $8.14. The instructions for Form 941 have a line for this difference, and `estimates_listed` calls the employer amount on a paycheck an estimate. The title should say the same.

**text · `included_tables`** (`Florida/SalesMore.lean:371`) — The text says that every divisor is above 1. The formula proves at least 1. All 54 printed divisors are above 1 (the smallest is 1.04), so no amount is wrong.

**unclear · `room_tax_areas`** (`MiamiDade/Local.lean:593`) — The places are right. The amount of the 2% tax is not settled for a charge that is not in whole dollars. Section 125.0104(3)(c) taxes "each dollar and major fraction of each dollar", which gives $2.02 on a $100.60 room. The theorem forces $2.01, which follows the general rounding rule of §212.12(10). The theorem `major_fraction` admits the question; this one does not. The county code section or the return instructions are missing. Known: `compare/7.json:338`.

**unclear · `receipt_examples`** (`MiamiDade/BusinessTax.lean:274`) — The four examples match the 2012 schedule. The sentence says what a shop "pays", and there is no Limits line. The archive has neither the current schedule nor chapter 8A of the County Code, so the amounts in force cannot be confirmed. See also `compare/7.json:1335`.

**unclear · `transfer_county`** (`MiamiDade/BusinessTax.lean:385`) — The arithmetic is right: the smallest receipt in the 2012 schedule is $37.50, and 10% of it is $3.75. But Fla. Stat. §205.033 says "up to 10 percent". If the county charged 5%, a $45.00 receipt would give $2.25 and the $3 minimum would apply. The fee that the county adopted is not in the archive. Known: `compare/7.json:1583`.

## All 25 checks

| Theorem | Verdict | What I tried |
|---|---|---|
| `airTicket_examples` | holds | Recomputed both examples and checked their dates. Both are trips of early 2026, when the segment tax is $5.30. The 2027 rate, small aircraft and rural airports are outside the two examples (compare/3.json:1205). |
| `annualReport_printed` | false | Matched all seven totals to the printed fee schedule. Then tried payment by mail around May 1 and reinstatement. The Go kernel returns 53875 for the input in the records. |
| `beer_edges` | false | The edges at 60,000 and 6,000,000 barrels are right for a brewer that stands alone. Then tried a controlled group. The Go kernel returns 21000000 for the input in the records. |
| `bill_is_for_one_place` | scope | Compared the Miami row with the chart: the rates add up to 19.9544. Then tried a commercial building whose assessment increase is capped at 10% a year for all levies except the school levies. The kernel rule PropertyTaxBill2026 accepts two values, but the plan passes one value twice. |
| `cigars_correct` | holds | Recomputed 402.60 / 0.5275 = 763.222 and both sides of it ($763.22 and $763.23). Tried one cigar and a price of zero. Removals without payment of tax are a separate known gap (compare/4.json:467). |
| `coal_correct` | scope | The breaks at $25.00 and $12.50 a ton and the rounding are right. Then tried coal that bears no tax. The Go kernel returns 8800 for the input in the records. |
| `customs_edges` | holds | Recomputed the four values: 33.58497, 33.58500, 651.49499 and 651.49502. Matched the six informal fees with the two notices. Exempt goods are a known gap (compare/3.json:383, 419). The archive holds parts 24 and 122 only, so I could not check whether entered values must be whole dollars. If so, the cent-exact edges are never reached in practice. |
| `employer_year` | scope | Looked for employers without four returns. A Form 944 filer files one yearly return. Employers of household and farm workers also have yearly federal returns. The Go kernel returns 24808 for the four quarters and 24806 for one return. Also compared the text with the formula: "the yearly employer amounts ... lie within two cents" is proved for Social Security only, not for Medicare or the Florida tax. |
| `estimates_listed` | holds | Read the steps of each plan against the list, and the period of each tax against its quotation. Looked for an amount settled over another period that has no mark: withheld taxes, the monthly health coverage payment, FUTA, stamp taxes and the property bill. Found none, apart from the Form 944 case noted under employer_year. |
| `form2290_tables` | holds | Extracted the 528 cells again with a separate script and compared them with a separate formula and with the tables in the Lean source. No difference. Small point: category V is "over 75,000", so the 76,000 pounds tested is not its top weight, as the Limits sentence says. Suspended vehicles are a known gap (compare/3.json:1009). |
| `gifts_correct` | false | Tried gifts at 1% and 10% of income and a loss year; ordinary cash gifts are right. Then tried a conservation gift by a farm corporation, which has neither the 1% floor nor the 10% ceiling. The Go kernel returns 0 and 9000000 for the two inputs in the records. The theorem gives only bounds, so a rule that always returns zero would also satisfy it. |
| `healthFailure_correct` | false | The daily amounts, the family limit and the minimums are right for an ordinary plan. Then tried the two exceptions that only the Limits sentence mentions. The Go kernel returns 250000 and 300000. |
| `included_tables` | text | Read all 54 printed divisors: every one is above 1, and no county surtax for 2026 is above 2%, the ninth row. The formal statement proves 100000 ≤ value, which allows a divisor of exactly 1. The sentence says "above 1". |
| `lateReturn_mono` | holds | Tried months 4 to 7, where the 25% limit starts, the overlap with the late payment penalty, a payment penalty that runs longer than the filing delay, the step at 60 days, and a tax below the 60-day minimum. No drop found. |
| `leaseholdTax_cliff` | false | Tried a lease in its last months and values just below $120,000. The Go kernel returns 9547 for the input in the records and 6000 for rent of $125,683.91 with one year left. |
| `owner_zero_prior` | holds | Tried a very large tax this year, the 110% share for high incomes, and a person who was not resident last year. With a return filed for 12 months that shows no tax, 100% or 110% of it is zero even without (e)(2). The missing case without a filed return is outside this theorem (compare/2.json:617). |
| `ownerInstallment_correct` | scope | The rounding and the $4,321.01 example are right. Then tried persons with another schedule. The Go kernel returns 900000 for the input in the records. |
| `plan_total` | holds | Derived the two factors by hand from the four discounts and the two half adjustments. Tried equal taxes (96.625%) and this year's tax at half of last year's. Late or missed payments lose the discount and are a known gap (compare/5.json:1350). |
| `receipt_examples` | unclear | All amounts and the arithmetic match the 2012 schedule. The archive has neither the current schedule nor chapter 8A. Section 205.0535(4) lets a county that meets its conditions change rates by up to 5% every other year. |
| `room_tax_areas` | unclear | The places agree with the statute and with Appendix N. Then tried a charge that is not in whole dollars. The words of the statute round the charge to whole dollars first. The general rounding rule of §212.12(10) does not, and §125.0104(2)(a) applies chapter 212 to the administration of the tax. |
| `seSs_correct` | false | Wages that use up the base and earnings above it are right for 2026. Then tried small earnings and another year. The Go kernel returns 1240 for the input in the records. |
| `ss_shares_equal` | text | Both rates and wage bases are equal, and so is the rule for each paycheck. Then compared a quarter. The title says that the employer pays exactly what the employee pays, and the text gives Form 941 as the reason. The employer tax is settled once per quarter, so the two sums can differ. The project says this itself in estimates_listed. |
| `stdHoh_mono` | holds | Compared every row with the schedule and recomputed the base amount at each threshold from the row before. Each join is continuous, and $56,631.00 + 35% × $384,400 = $191,171.00. The theorem alone would accept a wrong table that never falls, but it claims no more than that. |
| `tipCredit_correct` | holds | Tried wages above, at and below $5.15 an hour for food and $7.25 for beauty, tips smaller than the shortfall, and tips on both sides of the wage base. All tips under the base give the 7.65% of Form 8846. The theorem names the one open question, which tips fill the gap in the month in which the base is crossed. |
| `transfer_county` | unclear | The arithmetic holds: the smallest receipt is $37.50 and 10% of it is $3.75. The statute gives a ceiling of 10% and not a rate. Looked in the archive for the fee that the county adopted and found none. |

## Answers of the lead

All 15 findings accepted, none rejected. "Handed over" means that the agent who repairs that file has the finding in its order; the round is closed when the repair is merged.

| Theorem | Verdict | Answer | Handed over to |
|---|---|---|---|
| `bill_is_for_one_place` | scope | accepted, and first in line: this is a wrong bill in the portal, not only a loose sentence. The plan gets one value for schools and one for the other levies | business layer |
| `employer_year` | scope | accepted: Form 944 becomes a condition; the promise of two cents is limited to Social Security | business layer |
| `ss_shares_equal` | text | accepted: the title says "on one paycheck" and the text names the line of Form 941 for the difference | repair C, **merged** |
| `healthFailure_correct` | false | accepted: church plans and small employers become inputs | repair C, **merged** |
| `gifts_correct` | false | accepted: conservation gifts become a condition, and the bounds are replaced by an equation | repair C, **merged** |
| `seSs_correct` | false | accepted: the $400 floor and the year | repair C, **merged** |
| `ownerInstallment_correct` | scope | accepted: condition (not a farmer or fisherman, no annualized income) | repair C, **merged** |
| `beer_edges` | false | accepted: the brewer's share of the quantity becomes an input | repair D |
| `coal_correct` | scope | accepted: conditions for lignite and exports | repair D |
| `annualReport_printed` | false | accepted: the question names the postmark | repair A |
| `leaseholdTax_cliff` | false | accepted: months of a partial year; the order of rounding before the $60 test goes into the list of open readings | repair A |
| `included_tables` | text | accepted: "at least 1" | repair A |
| `room_tax_areas` | unclear | stays open: two readings of "major fraction of each dollar" | list of open readings |
| `receipt_examples`, `transfer_county` | unclear | stay open: the schedule of 2012 is the newest one that we could archive. The rules say so as a condition | list of open readings |

**Both rounds together:** 14 of 50 theorems drawn at random are false as statements about the law (28%; 95% interval 16% to 42%, exact binomial). All six of this round were already in our list of repairs, so the comparison with the blind lists of facts had found them. The two new wrong amounts are in the business layer, which had no such lists.
