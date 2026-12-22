# Notes of repair I: the findings of theorem round 08

2026-12-22. Branch of its own; the lead merges. Ten rows of `research/theorem-checks/round-08.md`. I read each passage in `law/` before the repair. The reader was right in all ten.

## 1. The ten rows

"Before" and "after" are what the rule returns for the reader's case. "Refused" means: one of the conditions is false for this case, so the result is not the tax. The rule still computes a number if somebody calls it without looking at the conditions.

| Theorem | Case | Before | After | What changed |
|---|---|---:|---:|---|
| `firpta_correct` | foreclosure sale for $500,000, the former owner gets nothing | $75,000 | $0 | three new inputs: how the property changes hands, what the former owner gets, the part of sellers who are not foreign (26 CFR 1.1445-2(d)(3), 1.1445-1(b)(3)). The notices to the court and the IRS are conditions, asked only for a foreclosure or a deed in lieu of it |
| `excessPassive_correct` | receipts $600,000, passive income $300,000, of which $100,000 is recognized built-in gain | base $150,000, tax $31,500 | base $50,000, tax $10,500 | new input for the built-in part (IRC 1375(b)(4)); net passive income is asked without it |
| `premiumNet_correct` | premium tax $10,000, income tax $3,000, of which $1,000 was used against the wet marine tax | $7,000 | $8,000 | new input for the part already used (Form DR-908, Schedule V, lines 1 to 3) |
| `ale_cliff` | 40 full-time employees, 14,400 other hours, months rounded to hundredths add up to 119.96 | 50, large | 49, not large | two new inputs: does the employer round each month, and the sum of the rounded months (26 CFR 54.4980H-2(c)(2)). A sum that twelve roundings cannot give is moved to the nearest possible one, so a forgotten entry does not make a large employer small |
| `lineTax_correct` | single, taxable income $25,300 after $100,000 excluded on Form 2555 | $2,791 | refused (the law gives $5,958) | six conditions, the rule had none |
| `qbiIncome_correct` | consultant with $400,000 of taxable income and a business loss of $1,000 | -$1,000, "carried to the next year" | refused (the law carries nothing) | three conditions; the description and the note say when a loss does not count. Formula and signature unchanged |
| `localCommunications_correct` | ten charges of $0.08 on one invoice at 5.72% | $0.00 as the sum of ten answers | $0.05 for the invoice; the sum of ten answers is refused | the input says one charge or the whole invoice; a condition has the minimum of s. 202.16(3)(d) |
| `apportionment_bounds` | | | | text: its note claims only the bounds; `apportionment_all_florida` has a note of its own |
| `nonHomestead_recapture` | | | | text: the note names the 5% limit of HJR 1-F and says that school levies use the market value ($900,000 in the example) |
| `carSurcharge_location` | a Florida car shared for three days from a place in Georgia | $0 | $0 | an entry in `proofs/AMBIGUITIES.md`; the other reading gives $3. Nobody has approved the choice |

New theorems, each with the reader's case and a neighbour that differs in one fact: `firpta_foreclosure`, `passive_without_builtIn`, `premiumNet_marine`, `ale_rounding_choice`, `lineTax_foreign_income`, `qbiIncome_service_loss`, `localCommunications_invoice`. The theorems that fix the answers
(`firpta_fixed`, `excessPassive_fixed`, `passiveTax_fixed`, `premiumNet_fixed`, `aleSize_fixed`, `aleTest_fixed`) use restatements that I wrote again from the passages.

The theorems for `lineTax` and `qbiIncome` show the amounts, but Lean does not prove that the conditions are asked. The conditions are text.

## 2. What else stood in the sections

**26 CFR 1.1445-1 and -2, IRC 1445(b).**
- Of several sellers only the foreign ones are taxed, by what each paid in; a married couple counts half each. Limits of $300,000 and $1,000,000 look at the whole price. Example: half the sellers are domestic, price $500,000: $75,000 before, $37,500 now. Repaired by an input.
- No withholding if the buyer is a government (1.1445-2(d)(5)); options, shares and distributions by companies follow other rules (1.1445-1(b)(4), IRC 1445(e)). Two conditions.
- A foreclosure that is meant to avoid the tax gets no relief (1.1445-2(d)(3)(v)). A condition.

**IRC 1375 and 1374(d).**
- What is not passive income: interest on customers' notes for goods, interest of lenders and banks, dividends from the active business of an 80% subsidiary (IRC 1362(d)(3)(C)), and rents with significant services (26 CFR 1.1362-2(c)(5)). Two conditions.
- Income earned and costs owed on the day of the change count as built-in items (IRC 1374(d)(5)). The words of two inputs of the three built-in gain rules now say so.
- Gross receipts are not reduced by built-in gain; 1375(b)(4) speaks of passive income only.

**Sections 624.509 and 624.510.**
- City taxes used against the wet marine tax must be left out as well (instructions DR-908N, Schedule XI). In the words of the input.
- In a consolidated return only the insurer's share of the income tax counts. In the words of the input and a condition.
- No tax on annuities if the holders get the saving (s. 624.509(8)(b)). It was only a sentence in a note, now a condition of `FloridaInsurancePremiumTax`, asked for annuities.
- Salaries: no commissions, no licensed agents (s. 624.509(5)(b)). In the words of the input.

**26 CFR 54.4980H-1 and -2.**
- First year as a large employer: no payment for January to March for employees who get an offer by April 1 (54.4980H-2(b)(5)). A condition of both payment rules. Example: 42 full-time employees without an offer in January of that year, offer on April 1: the rule gives $3,340 for the month, the law $0.

**26 CFR 1.199A-3 and -5.**
- Work as an employee is no business, and neither is the same work for the former employer in the three years after (-5(a)(3), (d)(3)). A condition.
- Losses held back by the limits for passive owners, money at risk and large losses count in the year in which they are allowed, as a separate business, and never if they are from before 2018 (-3(b)(1)(iv)). A condition.
- `QbiDeduction` asked "Is this a specified service business?". It now names the fields and the 10% and 5% limits for a small share of such work (-5(b), (c)(1)). A business that supplies a service business of the same owners is a condition (-5(c)(2)).

**Instructions for Form 1040, line 16** (not ordered, but the same rule): Form 8615, qualified dividends and long-term gains, other taxes on the line, and income averaging for farmers. Conditions.

**s. 202.16(3)(d)** holds for the state part and for the Miami-Dade rule too. Both have the words and the condition now.

## 3. What stays open

- The wet marine tax itself (0.75% of gross underwriting profit, s. 624.510) has no rule. Neither has the transfer of salary credits between insurers of a group (s. 624.509(6)(b)).
- The worksheet for excluded foreign income is refused, not computed. It is small (two calls of the same rule), but the foreign tax questions of the return would have to come with it.
- `lineQbiIncome` in `Federal/Return.lean` takes the business income of the freelancer return as given; whether that return asks about losses of a service business is for its owner. I did not change it.
- `qbiIncome` in the phase-in range: part of a service business's loss is carried (26 CFR 1.199A-1(d)(2)(iii)). Refused, not computed.
- IRC 911 is not in the archive. The condition quotes the instructions, which are a draft of 2026.
- `closing_total` and the plan for buying property treat every purchase as an ordinary sale with foreign sellers only. The plan does not ask about a foreclosure; its line for the seller's tax is too high there.
- The choice about shared cars needs a professional.
- Theorem round 09 is not part of this repair; nothing of it was started here.

## 4. Checks

`make verify` failed once after the merge with main. The new condition of `MiamiDadeLocalCommunicationsTax` had shifted the numbers of the questions in `server/scope_test.go`, and README.md and proofs/PROCESS.md still had the old counts of conditions. The condition now stands last, its number is added to the four cases of that test
(the expected amounts are the same), and the counts are those of this branch: 1,261 conditions, 58 rules without one. The second run passed as a whole. A later merge changes these counts again, and the tests of the site will say so.
