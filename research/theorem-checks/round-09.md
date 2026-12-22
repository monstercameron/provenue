# Round 09 — Theorems against the law

The draw on `cd8e079` selected 25 theorems from 334 eligible entries. I found **3 false, 1 scope, 1 text, 1 empty, 19 holds and 0 unclear**. I read the rule declarations, their conditions and the archived sources. I ran the generated Go kernel for the amounts in the first three findings and for the aviation and base erosion cases, and recomputed the 242-cell logging table with my own script. I did not run Lean or the repository's test suites.

## Findings, most serious first

**False — `corporate_order`.** A corporation has $1,000,000 of business income before state tax and $500,000 of nonbusiness income allocated to Florida, apportionment 1. The first answer is Florida's "adjusted federal income", from which nonbusiness income has been subtracted (s. 220.13(1)(b)4.), and the fifth answer adds it back for Florida only. The theorem forces federal tax of $193,252.50, 21% of ($1,000,000 − $79,750). Federal income includes the $500,000, so the tax is $298,252.50: **$105,000.00 is missing**. Reading the first answer as federal taxable income instead makes Florida tax the $500,000 twice. The condition "Florida asks for no other adjustment" would rule this case out, but then the rule's own nonbusiness question can never be answered with anything but zero. Related known gap: [compare/7.json](../facts/compare/7.json), `FederalCorporateTaxAfterFlorida`, "A single fraction cannot allocate nonbusiness income separately"; the input added for it reaches only Florida's tax. [Statement](../../proofs/TaxKernel/Composite.lean#L184) · [Statute](../../law/florida/statutes/txt/ch220.txt).

**False — `asphalt_correct`.** A Miami-Dade contractor makes 500 tons for a project named in a written contract, with $20,000 of ingredients and $1,000 of transport. The theorem forces $2,065.00, with surtax on all $21,000. Rule 12A-15.008(1)(c)4.: "The $5,000 limitation is applicable to the fabricated cost when the written contract or agreement specifies the particular project for which the fabricated item of tangible personal property is to be used." The answer is **$1,905.00** ($1,260 state tax, $50 surtax, $595 per ton). The proof note says no limit applies because the Department's instruction taxes the whole cost; that instruction does not mention the limit and says it does not itself create requirements. No input asks whether a contract names the project. [Statement](../../proofs/TaxKernel/Florida/Industry.lean#L1013) · [Rule text](../../law/florida/rules/12A-15.008.txt).

**False — `evergladesFarm_correct`.** The first choice reads "November 2026 or earlier" and charges $25 a started acre. s. 373.4592(6)(c)1.: "$35 per acre for the tax notices mailed in November 2006 through November 2013." For 100 acres on a November 2012 notice the theorem forces $2,500.00; the gross tax is **$3,500.00**. The $25 rate starts in November 2014. The C-139 rule in the same theorem asks for no year at all, although its $1.80 starts in November 2014. [Statement](../../proofs/TaxKernel/Florida/Industry.lean#L358) · [Statute](../../law/florida/statutes/txt/ch373.txt).

**Scope — `fuel_all`.** The rates are right today. Neither rule asks for a date or states one. After September 30, 2028, IRC 4081(d) cuts avgas and noncommercial jet fuel to 4.3 cents and ends the tank charge, and 4041(m)(1)(B) cuts the natural-gas alcohol rates. For 1,000 gallons of noncommercial jet kerosene in January 2029 the rule gives $219.00; the archived text gives $43.00. The tire and truck rules carry this kind of condition; these two do not.

**Empty — `beat_bounds`.** The title says 10.5%, larger for bank groups. The statement bounds every case by 11.5% and lets the bank and non-bank results be equal, so a rule charging every group 11.5% satisfies it: $1,150,000 instead of $1,050,000 on $10,000,000 of modified income with no regular tax. The rule itself is right.

**Text — `city_rates`.** The title says each city's credit uses its own rate. The statement checks Bal Harbour's commission only, so a 4% Surfside credit would satisfy it. A different theorem does fix Surfside's 2% and $50 cap.

## Noted on the way, not counted

The condition of `FloridaUndisclosedSalesTaxPenalty` reads "Tax was left off a return, or no return showed it". s. 212.12(2)(b) excludes the cases covered by (a), which include a late return, so the second half may send a late filer to the 50% schedule.

## All 25

| Theorem | Verdict | What I tried |
| --- | --- | --- |
| `asphalt_correct` | false | A contract naming the project; the surtax limit in Rules 12A-15.004 and .008. |
| `beat_bounds` | empty | A rule with the bank rate for everyone. |
| `builtIn_official` | holds | Read the example and paragraphs (a) to (c). The numbers match. The regulation still speaks of a ten-year recognition period, which does not change the arithmetic; the rule says five. |
| `city_rates` | text | Every city credit against the statement. |
| `corporate_correct` | holds | Tried a loss, zero and one cent. Looked for a graduated rate or floor; none. The minimum tax is a separate tax; the rule says it is for a C corporation. |
| `corporate_order` | false | Nonbusiness income through both formulas and the kernel. |
| `deed_examples` | holds | Recomputed both, including 2,252 units for 225,132.75 dollars and no surtax on the single-family home. The page has these two Miami-Dade examples. |
| `electPay_correct` | holds | Tried 500.00 and 500.01, a balance above the new amount with and without the earlier-year flag, and a zero base year. 38% is 37% under section 1(j) plus one point. |
| `evergladesFarm_correct` | false | Old notice years, started acres, C-139 by year. |
| `fuel_all` | scope | Every rate and use; a date after September 2028. |
| `gamingFees_correct` | holds | Checked the waiver sentences (they waive the licence fee only, not the programme fee), a year above the 2008-2009 base and one facility. The 3 million dollar sentence is disclosed under Limits. |
| `interest_split` | holds | The factor is linear in days, so three roundings differ by at most a cent. Tried July 2026 with both period choices (same rate) and zero days. A split at January 1, 2028 (leap-year factor) is not claimed. |
| `Late.correct` | holds | Read all three members against their statutes. Tried zero lateness, zero tax, the period that reaches the ceiling and 1,200 periods. None of the three percentages has a floor. |
| `lateDeposit_correct` | holds | Tried days 0, 5, 6, 15, 16; direct payment on time; payment after the notice. Reasonable cause, waiver and allocation of deposits are conditions. |
| `lng_example` | holds | Recomputed 10,000 / 1.71 and 5,848 x .243, and the one-step result 1,421.05. |
| `logging_rounding_evidence` | holds | Extracted the 242 cells from the archived text with my own script: all equal the Lean table. Recomputed the four roundings in Python and got the same four counts. |
| `parachute_examples` | holds | Read each example and matched all six calls, including the two allocations of the base amount and both reasonable-pay cases. |
| `planExcise_official` | holds | Checked that choice 2 is the unpaid minimum contribution at 10% (single-employer plan) and the whole-dollar step. |
| `qbi_at_threshold` | holds | Tried taxable income equal to the threshold, surviving spouse (single threshold), service business, business loss with REIT dividends, income of 999.99 and 1,000, and 2027. Several businesses and loss carryovers are excluded by a condition. |
| `s179_examples` | holds | Matched argument order and all three amounts. Tried the income limit with a carryover. The statutory exclusions from "sport utility vehicle" (cargo bed, more than nine seats) are not in the input description, but the examples do not depend on them. |
| `salesHidden_edge` | holds | Tried 499.99, 500.00 and periods 4, 5, 1,200. Note for the rule (not the theorem): its condition reads "Tax was left off a return, or no return showed it", while (b) excludes events covered by (a), which include a late return. |
| `standardDeduction_examples` | holds | Recomputed 16,100 + 2,050, 5,000 + 450, the 1,350 minimum and zero for separate returns with an itemizing spouse. |
| `ubit_correct` | holds | Tried a loss beside a gain and sums at 1,000. Pre-2018 operating losses reduce the total (Pub. L. 115-97, sec. 13702(b)(2)) and have no input, but the same amount results if the user deducts them from the positive businesses. Trusts and investment income are excluded by conditions. |
| `utility_flat_rates` | holds | Checked the other rates in 203.01: the 2.6% on electricity is a separate added tax, and gas is taxed by volume under (e); the rule says it covers electricity sold with delivery, although its input says "utility service". |
| `utility_tables` | holds | Listed every Miami-Dade row of the archived database, including superseded rows. The zero-rate and 8% places match. Indian Creek water reads "S/A", which the theorem calls no entry. |

## Answers of the lead

All 6 findings and the note accepted, none rejected. "Handed over" is not "repaired": this table is updated when the repair is merged.

| Theorem | Verdict | Answer | Handed over to |
|---|---|---|---|
| `corporate_order` | false | accepted: the federal tax needs the nonbusiness income too. The input for it was added by a repair and reached only half of the rule | repair I, second order |
| `asphalt_correct` | false | accepted: an input asks whether a written contract names the project; the note's reason was wrong | repair H |
| `evergladesFarm_correct` | false | accepted: the rates by the year of the notice, also for C-139 | repair H |
| `fuel_all` | scope | accepted: a condition with the last day, as for tires and trucks | repair I, second order |
| `beat_bounds` | empty | accepted: the theorem gets the exact rate of each group | repair I, second order |
| `city_rates` | text | accepted: the title names what is checked, or the statement covers each city | repair H |
| condition of `FloridaUndisclosedSalesTaxPenalty` (note) | | accepted: a late return belongs to the other rule | repair H |

**Nine rounds together:** 54 of 225 theorems drawn at random were false as statements about the law when they were first judged (24%; 95% interval 19% to 30%, exact binomial). By round: 8, 6, 8, 2, 5, 6, 9, 7, 3.

Three of 25 is the second lowest count, but one round says little: with a true share of 25%, a round has three or fewer false theorems about one time in ten. The reader was also another model than before.
An earlier round 9 by another model was stopped before it had a result; nothing of it was read or used.
