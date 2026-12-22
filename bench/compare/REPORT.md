<!-- Written by `go run ./bench/compare -write`. Do not edit. -->
# Kernel against outside results

| Source | Cases | Compared | Equal to the cent | Within the tolerance of the source | Source prints the tax base only | Differ | Sources disagree with each other | Not comparable |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| irs-p15t-percentage | 416 | 416 | 197 | 219 | 0 | 0 | 0 (kernel agrees with 0) | 0 |
| irs-p15t-wage-bracket | 17939 | 17939 | 6123 | 11816 | 0 | 0 | 0 (kernel agrees with 0) | 0 |
| lexifina-us-coverage | 43 | 16 | 15 | 1 | 0 | 0 | 0 (kernel agrees with 0) | 27 |
| official-examples | 318 | 175 | 104 | 57 | 13 | 1 | 0 (kernel agrees with 0) | 143 |
| policyengine-us | 4672 | 4672 | 4174 | 414 | 0 | 0 | 84 (kernel agrees with 84) | 0 |
| sara | 131 | 0 | 0 | 0 | 0 | 0 | 0 (kernel agrees with 0) | 131 |
| tax-calculator | 3552 | 3552 | 3230 | 238 | 0 | 0 | 84 (kernel agrees with 0) | 0 |
| **All** | 27071 | 26770 | 13843 | 12745 | 13 | 1 | 168 (kernel agrees with 84) | 301 |

The adapters called 59 kernel rules. Some of them only gave a step on the way to the compared amount, and a right total does not prove every step right.

Tolerance: each source states or implies how far its printed amount is rounded (a table in whole dollars: half a dollar). The kernel answers in cents. An amount within half a dollar of a whole-dollar table is counted as agreeing, so for an amount near fifty cents either neighbouring dollar would pass. Two thirds of all comparisons come from one such table, the IRS wage brackets.

## Disagreements

| Case | Rule | Expected | Kernel | Tolerance | Explanation |
|---|---|---:|---:|---:|---|
| mdc-example-total | PropertyLevy | 2533.00 | 2534.75 | 1.60 | The county's own rates, multiplied out, give $2,534.75; it prints $2,533. Possible reason: its lines are whole dollars, and the page says totals may not sum. How it rounded is not stated. |

## Cases on which the outside programs disagree with each other

The same 28 households in both programs, three amounts each. Which program is right was not settled by us; we only note which one the kernel matches.

- 28: policyengine-us, income_tax_before_credits: the kernel agrees
- 28: policyengine-us, qualified_business_income_deduction: the kernel agrees
- 28: policyengine-us, taxable_income: the kernel agrees
- 28: tax-calculator, income_tax_before_credits: the kernel differs
- 28: tax-calculator, qualified_business_income_deduction: the kernel differs
- 28: tax-calculator, taxable_income: the kernel differs

## Not comparable, with the reason

- 4: lexifina-us-coverage | a tax or fee outside the scope of this project
- 1: lexifina-us-coverage | adds overlapping taxes into one total that no single taxpayer owes
- 3: lexifina-us-coverage | asks whether an authority may levy the given millage; the kernel takes adopted rates
- 10: lexifina-us-coverage | homestead rules for owner-occupied homes; this project covers businesses
- 2: lexifina-us-coverage | needs a school and a non-school levy on two values and the millage is not always given; the kernel has no rule for this
- 1: lexifina-us-coverage | no adapter
- 6: lexifina-us-coverage | the question is what counts as the taxable amount; the kernel takes that amount as an input
- 2: official-examples | REIT or publicly traded partnership income; the kernel has no rule for this
- 1: official-examples | a refund claim; the kernel has the tax on this fuel and not the claim
- 1: official-examples | a short tax year; the kernel has no rule for this
- 1: official-examples | a tax shown on the bill is itself part of the receipts; the rule takes the full receipts, which the example does not state
- 31: official-examples | asks for an intermediate line that the kernel does not export
- 42: official-examples | computes income, a deduction or a basis that is an input of the kernel, not a tax
- 2: official-examples | how the agency derives a yearly amount; the kernel takes the published amount
- 3: official-examples | income tax of estates and trusts; the kernel has no rule for this
- 2: official-examples | inside a phase-in range that moved since the example was written; proved in Lean at the shifted position (Business.lean)
- 2: official-examples | instalments refigured during the year; the kernel has no rule for this
- 6: official-examples | receipts that mix taxable and exempt sales; the kernel has no rule for this
- 5: official-examples | renewal of a note; the kernel has no rule for this
- 3: official-examples | several businesses; the rule takes one
- 1: official-examples | the adapter has no use for the input qbi_loss_carryover_usd
- 6: official-examples | the question is what counts as the taxable amount; the kernel takes that amount as an input
- 35: official-examples | uses tax amounts of another year
- 131: sara | simplified statutes with the unindexed 1993 brackets, not current law; 100 of the 131 are facts in plain English that nobody has turned into numbers
