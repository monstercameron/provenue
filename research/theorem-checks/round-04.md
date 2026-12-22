# Theorem review, round 04

Reviewed the 25 statements drawn at `e925d36`. **2 false, 1 scope, 2 text, 2 empty, 18 holds, 0 unclear.** The [JSON records](round-04.json) give the inputs, verbatim archive quotations and proposed repairs. The values forced in the two false findings and the floor in the scope finding come from calls of the generated Go kernel. I started no Lean process, so the two `empty` verdicts rest on reading the statements and definitions. The recorded conditions (`kernel/testdata/conditions.json`) count: a case that a condition excludes is not a counterexample. Source paths are relative to the repository root.

## Findings

**False · `additionalMedicareLiability_correct`** (`proofs/TaxKernel/Federal/Business.lean:455`). A single person with $300,000 of Medicare wages and $399.99 of net earnings from self-employment, which is what the input asks for, is charged $903.60. The law gives $900.00: net earnings under $400 are not self-employment income, and section 1401(b)(2) taxes only self-employment income. The rule has no condition. Count such earnings as zero (church employee income has its own floor), or ask for self-employment income; a nonresident alien has none either. The same floor was found for `SelfEmploymentMedicare` (`research/facts/compare/1.json`), not for this rule. [IRC §1402(b)(2)](../../law/federal/usc/sections/s1402.txt).

**False · `excise_years`** (`proofs/TaxKernel/Federal/Excise.lean:1070`). A $100 charter segment flown in December 2026 and paid in January 2027 is taxed $13.00, because the year input is the "calendar year of payment". The law gives $12.80. The beginning of the segment is the taxable event for the indexed amount; the payment year replaces it only when payment comes in a year before the segment begins. The "Why" line states half of the rule. Ask for both years. For the international charge of §4261(c) the archive states no such rule. [IRC §4261(b)(4)(C), (D)](../../law/federal/usc/sections/s4261.txt).

**Scope · `infoIntentional_correct`** (`proofs/TaxKernel/Federal/Penalties.lean:457`). The formula is the one of §6721(e)(2)(A). A broker that on purpose files no Form 1099-B for $50,000 of proceeds gets $5,000, while §6721(e)(2)(B) gives 5%, $2,500; cash reports under §6050I have a $25,000 floor. Only the rule's description mentions other filers. The $690 floor is for returns required to be filed in 2027, and nothing says so. Add both as conditions. [IRC §6721(e)](../../law/federal/usc/sections/s6721.txt), [Rev. Proc. 2025-32 §4.57](../../law/federal/pubs/rp-25-32.raw.txt).

**Empty · `no_estimate_added_up`** (`proofs/TaxKernel/Business/Correct.lean:162`). The statement also holds for `addsPaychecks`, the planted plan that adds FUTA of every paycheck into a yearly amount, which is the defect the note says started the work. `Plan.before` marks every sum over rows as not an estimate, so the premise never applies to it. The protection is real but sits in `periodsOk` (rows add up settled amounts only) and in `planted_errors_rejected`. State `periodsOk` for every plan. [Plan definitions](../../proofs/TaxKernel/Business/Plan.lean).

**Empty · `aca_amounts`** (`proofs/TaxKernel/Federal/Income.lean:363`). The four amounts are right, but the statement contains only literals and names no constant that any rule uses. A rule charging the 2025 amount in 2026 would leave it true. State it about `acaA`, `acaB`, `acaA27` and `acaB27`. [IRC §4980H(c)(5)](../../law/federal/usc/sections/s4980H.txt), [Rev. Proc. 2025-26](../../law/federal/pubs/rp-25-26.txt).

**Text · `food_tax_exclusive`** (`proofs/TaxKernel/MiamiDade/Local.lean:756`). The statement about the two county food and beverage taxes holds. The title says that no sale of food is taxed by both the county and a resort-tax city, but a restaurant meal in Miami Beach bears the county's discretionary sales surtax and the city's resort tax. Name the county food and beverage taxes in the title. [Fla. Stat. §§212.0306(2)(d), 212.054(2)(a)](../../law/florida/statutes/txt/ch212.txt).

**Text · `employer_bounds`** (`proofs/TaxKernel/Composite.lean:135`). The bound follows from the stated ranges. The Law line says the reemployment rate is at most 6.4%, but an employer who knowingly broke the experience-transfer rules and is already at the highest rate bears a further 2% penalty rate. The input refuses such a rate, so no amount is wrong. Record the exclusion as a condition and correct the line. [Fla. Stat. §443.131(3)(g)3.a.](../../law/florida/statutes/txt/ch443.txt).

## All 25

| Theorem | Verdict | What I tried |
|---|---|---|
| `additionalMedicareLiability_correct` | false | Checked the three thresholds, a surviving spouse, a loss, and net earnings just under the $400 floor. Called the generated kernel. |
| `excise_years` | false | Checked every printed amount against both revenue procedures (they match), then paid in one year for a flight of another, in both directions. Paid-early follows 4261(b)(4)(D); paid-late does not. Called the generated kernel. |
| `infoIntentional_correct` | scope | Checked the $6,900 crossover, zero, other return types (6045, 6050I, 6050K, 6050L) and the filing year. The entry IntentionalInformationReturnPenalty in research/facts/compare/2.json covers only the assumption of intent. |
| `no_estimate_added_up` | empty | Tried the planted plan addsPaychecks, which adds FUTA of every paycheck into a yearly amount through a sum over rows. By reading the definitions (no Lean run): sums are marked as not estimates by construction, so the premise of the statement never holds for them. |
| `aca_amounts` | empty | Recomputed all four amounts from the archived factors; they are right. The statement contains only literals: it names none of acaPaymentA, acaPaymentB, acaPaymentA2027, acaPaymentB2027. |
| `food_tax_exclusive` | text | The formal statement about the two county food and beverage taxes of s. 212.0306 holds (three cities, any sales and revenue, no opt-in found). Then checked the title against other county taxes on a meal. |
| `employer_bounds` | text | Added the four maxima (6.2 + 1.45 + 6.0 + 6.4 = 20.05), zero wages, full credit reduction, both wage bases. Then looked for a rate above 6.4%. The statement itself assumes r <= 6400 and the input refuses more. |
| `apportionment_set_aside` | holds | Computed both by hand: 2/3 x 1 + 1/3 x 0 rounded to six places; 0.5 x 1 + 0.25 x 0 + 0.25 x 0. Checked that the amounts alone do not set a factor aside. |
| `bands_correct` | holds | Compared all 16 prices with the two columns (City, Unincorp.), tried 30/31, 74/75, 149/150 and monotonicity. The age of the schedule and the 50% levy are conditions. |
| `bill_near_total_rate` | holds | Checked the units (ten-thousandths of a mill, divisor 10,000,000), the bound of 14 half cents and that both charts are used. The statement gives the uniform bound; the per-area bound in the text follows from the levy count. Did not re-add all 76 printed totals: chart_adds_up proves that. |
| `boxHoh_mono` | holds | Recomputed every base amount from the one below (885, 3,870, 8,077.50, 19,603.50, 28,315.50, 95,585.50): all exact, so no step goes down. |
| `boxSingle_almost_mono` | holds | Recomputed every base amount: $20,512.00 is $0.12 below the exact $20,512.12, the only drop; $96,489.63 is above, not below, the exact amount. |
| `citrus_correct` | holds | Checked six maxima, four box weights, the seven rates against the budget table, negative and zero n. The proposed rates are a condition. |
| `communications_rates` | holds | Re-added the parts from chapters 202 and 203, checked that the 0.15% reaches paragraphs (a), (c), (d) only and that the residential exemption covers it. |
| `dealing_values` | holds | 10% x 1,000 x 2 = 200; + 200% x 1,500 = 3,200; manager 5% x 1,000 x 2 + 50% x 1,500 = 850, both under $20,000. The open point on government officials is in research/facts/compare/2.json and does not change these values. |
| `discount_official` | holds | Converted the dates to day numbers (35, 61, 96, 120). December 5, 2026 is a Saturday: the statement fixes the third input at 0, and a payment on Monday at the office is entered as days closed = 2, which gives 4%. |
| `fdap_correct` | holds | Tried zero, a treaty rate above 30% and each payee kind. Source, effectively connected income and portfolio interest are conditions. |
| `fuelOil_amount` | holds | Tried the exemption, the cap, zero gallons, and a place levying less than 10% (the proportional cap of subsection (2) is excluded by a condition). |
| `guzzler_correct` | holds | Compared all twelve lines with the Code and tried 225/224 and 125/124 and zero. Vehicle classes and emergency use are conditions. |
| `inland_correct` | holds | Tried $50m, $100m and $150m and one cent on each side, going up and after a pause. The six-month minimum is a condition. |
| `paycheck_conserved` | holds | Tried extra withholding above the check. It is an identity of netPay and the total withheld (it would hold for a wrong total), and the title claims no more than that. The four taxes are named only in the description. |
| `perchloroethylene_correct` | holds | Computed q x 500 cents and q x 5.9 cents rounded, for q = 1 and 9; the combined rounding cannot differ because the first part is whole. The level of the water tax is as announced for 2026. |
| `profit_takes_each_tax_once` | holds | Looked in yearPlan for a tax borne by the business and deductible that is not subtracted: the other sales, room and food lines are collected from customers. Property tax before the discount is a stated assumption. |
| `truckSale_correct` | holds | Tried zero price, tire tax above 12%, the credit against price instead of tax. Weight limits and exempt articles are conditions. |
| `withholding_bounds` | holds | Top rate in every schedule is 37%; tried periods 1 and 366, zero wage, credits above tax. For a nonresident alien the wage here is line 1a, which includes the added amount of the separate add-on rule; the bound is on that figure, not on pay. |

## Answers of the lead

All 7 findings accepted, none rejected.

| Theorem | Verdict | Answer | Handed over to |
|---|---|---|---|
| `additionalMedicareLiability_correct` | false | accepted: net earnings under $400 count as zero. The freelancer return is not touched: it reaches this tax only above $200,000 | repair C, **merged** |
| `excise_years` | false | accepted: the year of the flight and the year of the payment become inputs for the domestic segment | repair E, merged ([notes](../process/repair-E-notes.md)) |
| `infoIntentional_correct` | scope | accepted: conditions for the kind of return and the filing year | repair C, **merged** |
| `no_estimate_added_up` | empty | accepted, and embarrassing: the note calls it the protection against the very fault that it does not exclude. `periodsOk` is stated for every plan and takes its place in the notes | business layer |
| `aca_amounts` | empty | accepted: stated about the constants that the rules use | repair C, **merged** |
| `food_tax_exclusive` | text | accepted: the title names the two county taxes on food and drink | repair E, merged ([notes](../process/repair-E-notes.md)) |
| `employer_bounds` | text | accepted | repair C, **merged** |

**Four rounds together:** 24 of 100 theorems drawn at random are false as statements about the law (24%; 95% interval 16% to 34%, exact binomial). By round: 8, 6, 8, 2. The low number of this round has at least two possible reasons: repairs merged before the draw, or a reviewer that finds less. The reviewer was a smaller model than in the rounds before. To tell them apart, the reviewer of round 5 also judges the 18 theorems again that held here.
