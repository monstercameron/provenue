# Round 05 — Theorems against the law

The draw at `65ca5fe` gave 25 theorems. I found **5 false, 1 scope, 2 text, 1 empty, 16 holds and 0 unclear**. I used the rule inputs and the conditions in `kernel/testdata/conditions.json`. The JSON records the passages, inputs and suggested repairs. I checked disputed calculations against the generated Go kernel. Amounts in input lists are cents unless otherwise stated.

## Findings

**False — `ownerTaxable_correct`** (Composite.lean:198). A married owner filing separately with $50,000 ordinary income, no deductions and an itemizing spouse gets $33,900. IRC 63(c)(6)(A) makes the standard deduction zero, leaving $50,000. The filing status alone cannot decide eligibility. See `research/facts/compare/1.json`, OwnerTaxableIncome.

**False — `tangibleTaxable_correct`** (Composite.lean:216). A new business with $30,000 of taxable equipment at one site files late without an extension or waiver. The theorem leaves $5,000 taxable. Florida §196.183(5) leaves all $30,000 taxable. The rule description mentions timeliness, but the input and conditions omit it. See `research/facts/compare/4.json`, FloridaTangibleTaxableValue.

**False — `irsRate_published`** (Federal/Penalties.lean:355). All 25 table cells match. The second choice describes unpaid corporate tax over $100,000 after an IRS letter. For a C corporation with $150,000 unpaid principal, a qualifying letter sent and received January 5, 2026, and no earlier notice, the table forces 9% on January 6. IRC 6621(c)(1)–(2) keeps the rate at 7% through the 30th day after mailing. The input needs the effective date. See `research/facts/compare/2.json`, IrsInterestRate.

**False — `farmTest_iff`** (Federal/Business.lean:1106). An adult hand harvester earns $149.99 by the piece, commutes daily from a permanent home and worked ten farm weeks last year. At $2,500 farm spending the flag forces zero. Where that operation customarily pays hourly, IRC 3121(a)(8)(B) keeps the farm test in force and the wages count. See `research/facts/compare/2.json`, FarmWagesTaxable.

**False — `additionalMedicare_year`** (Federal/Payroll.lean:261). After $200,000 final pay, the employee reports $1,000 of cash tips in writing that year. There are no further wages or employee funds by the deadline. IRC 3121(q) counts the tips when reported. IRC 3102(c)(1) and (f)(2) leave $0 collectible by the employer and the uncollected tax with the employee. The two entries force at least $8.99 withheld and the kernel gives $9. See `research/facts/compare/1.json`, AdditionalMedicareWithheld.

**Scope — `individualAmt_correct`** (Federal/Business.lean:632). The note expressly excludes preferential gains and dividends, but no input or condition enforces that limit. For a single filer with only $200,000 of qualifying long-term stock gain in 2026, the regular tax is 15% × ($183,900 − $49,450), or $20,167.50. Applying 26% to $109,900 of taxable excess gives $8,406.50 of alternative minimum tax after regular tax. Under IRC 55(b)(3) even 15% of that entire excess falls below regular tax, so no alternative minimum tax is due. Record the exclusion. See `research/facts/compare/1.json`, IndividualAlternativeMinimumTax.

**Empty — `receipt_steps`** (MiamiDade/BusinessTax.lean:260). The title promises the printed step. Both sides use the same category mapping. Assigning city contractors the office tariff would change the eleventh employee’s increment from the printed $3 to $4.50 and still pass this theorem. The current rule gives the correct $48 total. The lemma checks how the increment is applied. Checking its value for every category requires a separate comparison to the schedule. The nearby `receipt_examples` already pins down a few cases.

**Text — `camt_zero_when`** (Federal/Business.lean:865). The zero result holds. The explanation says general business credits lower regular tax. With $140,000 adjusted statement income, $100,000 taxable income and no foreign credit or base erosion tax, both sides equal $21,000. Deducting a $1,000 general business credit first would create a spurious $1,000 minimum tax. IRC 55(c)(1) specifies the foreign credit adjustment and §38(c) uses tax including the minimum tax to limit the business credit.

**Text — `operator_credits`** (MiamiDade/Local.lean:787). The explanation says copying the cap changes every result above $2,500. For timely tax of $2,500.01 in a single column, both rules round $50.0002 to $50.00. Surfside reaches its cap at $2,499.75, but the uncapped Bal Harbour commission first exceeds it at $2,500.25. See Surfside §70-115 and Bal Harbour items 5–6 and line E.

## All 25

The draw pairs the location of Florida’s `salesTax_split` with the title of its Miami-Dade namesake. I used the drawn location, Florida/Sales.lean:83, and checked the common claim in MiamiDade/Combined.lean:30 too. Only the latter includes a one-sided upper bound for the county share.

| Theorem | Verdict | What I tried |
| --- | --- | --- |
| `PerHundred.correct` | holds | At $0, $0.01, $100 and $100.01 the 70¢ deed rule gives 0, 70, 70 and 140 cents. The $2,450 unsecured-note ceiling belongs to a separate rule. |
| `additionalMedicare_year` | false | Crossed $200,000 with ordinary pay and then with reported tips alone. See research/facts/compare/1.json, AdditionalMedicareWithheld. |
| `annualReport_postmark` | holds | May 1 postmark, May 4 receipt. LLC $50 + $88.75, corporation $150, limited partnership $500 under the same §607.193 supplement, nonprofit $61.25 without it. Reinstatements excluded. |
| `box_ge_std_single` | holds | Tested zero, $8,050 and $16,100. At the $108,938 downward step, checked $20,512 still beats standard $5,800 + 22% of $42,438 = $15,136.36. |
| `camt_zero_when` | text | Checked the equality boundary and traced which credits enter §55. The business credit limitation in §38 uses tax including §55. |
| `communications_rows` | holds | Added the two columns in all 35 county rows. At $1,000 every kernel result matched. Indian Creek adds 0.500 to 0.700, Medley to 6.220. |
| `county_room_rounding` | holds | Under the recorded exact-rent assumption, $100.50 gives 201 + 101 + 302 = 604¢ versus 603¢. At $100.16 get 200 + 100 + 300 = 600¢ versus 601¢. This compares methods only. County rounding instructions remain unconfirmed. |
| `endowment_cliffs` | holds | Compared $2.25 billion and $6 billion with one cent more at 3,000 students. Rates jump from 1.4% to 4% and from 4% to 8%. Checked 2,999 payers and 1,500 versus 1,501 domestic. The year condition excludes 2025 starts. |
| `failureCap_correct` | holds | Tried tax below the limit, zero prior cost, $60,000 reducing $150,000 to $6,000, and $5 million of prior costs where the caps meet. Kept the reasonable-cause condition. |
| `farmTest_iff` | false | Tested both inclusive edges and changed regional practice while keeping every answer fixed. Known in research/facts/compare/2.json, FarmWagesTaxable. |
| `fireMarshal_correct` | holds | Checked all twelve percentages including crop 0% and rental condos 25%. With no deductions, $10,000 ordinary commercial multiple peril gives $1,500 fire share, $15 assessment and $10 surcharge. The assessment input requires netting permitted deductions. |
| `fuel_change` | holds | Compared Dec 31 to Jan 1. State +0.6¢ and transportation +0.4¢ take gasoline from 42.025¢ to 43.025¢. Diesel goes from 38.9¢ to 39.9¢. This is a rate comparison before transaction rounding. |
| `individualAmt_correct` | scope | Checked the $244,500 and $122,250 splits, then the exception acknowledged in Limits. See research/facts/compare/1.json, IndividualAlternativeMinimumTax. |
| `interestFactor_published` | holds | Recomputed all nine distinct factors from both tables. At 11% get 301370 for 365 days and 300546 for 366. Truncation would give 301369 for 365. |
| `irsRate_published` | false | All 25 entries match their published categories. Tried the first day after a qualifying letter, within the gap in research/facts/compare/2.json, IrsInterestRate. |
| `levies_agree` | holds | Checked the common divisor 10,000,000. At $100,000 and 4.5740 mills both yield $457.40. At $5 and one mill both round half a cent up. This proves agreement only. |
| `operator_credits` | text | Tested $2,499.74, $2,499.75, $2,500.01, $2,500.24 and $2,500.25 with timely payment and proper records. |
| `ownerTaxable_correct` | false | Tried a loss, an odd cent of tax and the separate-return exception in research/facts/compare/1.json, OwnerTaxableIncome. |
| `receipt_steps` | empty | The city contractor goes from $45 to $48 at worker 11. Two unincorporated cruise ships cost $400. Tried substituting the ordinary office tariff for the contractor tariff. |
| `resort_interest_correct` | holds | At $1,000 with a $100 penalty, zero, one and two started months give $0, $10 and $20. Compounding would give $20.10. Checked a half cent on 50¢ for one month. |
| `salesTax_split` | holds | Checked Florida/Sales.lean:83 and the Miami-Dade namesake. At 8¢ and 1%, combined tax rounds to 1¢ while the state rounds to zero. On a $5,001 single item the surtax stays $50. Section 212.054(4)(a) permits a single receipt amount. |
| `stdMfj_marginal` | holds | Rebuilt the bases at all seven starts from $19,300. At $788,000 get $116,896 + 35% × $256,250 = $206,583.50. The next cent bears 37% before rounding. |
| `tangibleTaxable_correct` | false | Tested $25,000 and one cent above, then a missed filing. See research/facts/compare/4.json, FloridaTangibleTaxableValue. |
| `tanningIncluded_correct` | holds | At $15 inclusive get $13.64 net and $1.36 tax, versus $1.50 added. At 5¢ and 6¢ the tax changes from zero to 1¢. Division by 11 cannot give a half-cent tie. |
| `vaccine_correct` | holds | Checked zero doses and one MMR dose at $2.25. Two plus three such doses give $4.50 + $6.75 = $11.25. Count listed vaccine categories, not strains. |

## Round 4 judged again

I recorded the 18 verdicts before reading the earlier reasons. **14 agree and 4 differ**. One difference concerns the tax amount and three concern what the proof notes promise. The original review remains unchanged.

**`fdap_correct` — false** (Federal/Business.lean:1139). The earlier checks covered the rate choices and income exceptions. I varied the grantor. An ordinary U.S. for-profit company directly awards a $1,000 taxable scholarship for U.S. study to a nondegree nonresident in J status, with no services, treaty or alternative procedure. The visa option gives $140. IRC 117(a) requires a degree candidate and the company is outside the list in IRC 1441(b)(2)(A)–(D). The default in §1441(a) therefore gives $300. Publication 515 (2026), page 48, confirms the grantor test. No recorded condition screens it out.

**`boxSingle_almost_mono` — text** (Federal/Withholding.lean:330). I agree on the 12-cent annual bound. The explanation extends the sub-cent effect to a biweekly check. With Step 2 checked, $11 annual other income, no other adjustments and 26 periods, raising a single filer’s pay from $4,189.49 to $4,189.50 takes adjusted wages from $108,937.74 to $108,938.00. Publication 15-T (2026), section 1 and Worksheet 1A line 2h, give $20,512.0576 and $20,512.00 before division. The rounded checks withhold $788.93 and $788.92. The sub-cent statement needs a before-rounding qualifier.

**`citrus_correct` — text** (Florida/Industry.lean:410). I agree with the rates and weights under the recorded condition. The note covers every non-orange combination. One processed grapefruit box or 85 pounds gives 7 cents under the proposed budget and Florida §601.15(3)(b). The conclusion checks fresh grapefruit and the processed rate ceiling, but neither processed call. A wrong lookup confined to that use would pass. Enumerate the cases proved or cover both uses for each fruit.

**`truckSale_correct` — text** (Federal/Excise.lean:387). The credit calculation holds for the flag value zero used throughout the theorem. The note omits that restriction. A $100,000 new truck sale by a manufacturer requiring the 4% markup, with no tire credit, gives $12,480 under IRC 4051–4052 and Publication 510, “Presumptive retail sales price.” The kernel agrees. The theorem only gives $12,000 for the same price with the flag off.

## Answers of the lead

All 9 findings of round 5 and all 4 differences on round 4 accepted, none rejected.

| Theorem | Verdict | Answer | Handed over to |
|---|---|---|---|
| `ownerTaxable_correct`, `irsRate_published`, `farmTest_iff`, `additionalMedicare_year`, `fdap_correct` (round 4) | false | accepted: inputs for the spouse who itemizes, the effective date of the higher rate, the pay practice for hand harvesters, tips without collectible funds, and the kind of grantor. The first four were in the lists of facts already | repair C, **merged** |
| `tangibleTaxable_correct` | false | accepted: the exemption needs a return filed on time | repair C, **merged** |
| `individualAmt_correct` | scope | accepted: gains and dividends become a condition | repair C, **merged** |
| `camt_zero_when` | text | accepted | repair C, **merged** |
| `receipt_steps` | empty | accepted: the increment of every category is compared with the printed schedule | repair G: done, see research/process/repair-G-notes.md, section 3 |
| `operator_credits`, `citrus_correct`, `truckSale_correct`, `boxSingle_almost_mono` | text | accepted | repair G: done, see research/process/repair-G-notes.md, section 3 |

**Was the reviewer of round 4 too kind?** A little. Of its 18 "holds" a model of another provider confirmed 14, found one false and three with a text that promises more than the statement. So round 4 has 3 false instead of 2. The reviewer explains a small part of the drop from 8, 6 and 8; chance or the merged repairs must explain the rest, and these data cannot separate them. Most of the false ones of this round are in files whose repair is not merged yet.

**Five rounds together:** 29 of 125 theorems drawn at random were false as statements about the law when they were first judged (23%; 95% interval 16% to 32%, exact binomial), 30 with the second look at round 4. By round: 8, 6, 8, 2, 5.
