<!-- Written by `go run ./bench/compare -write`. Do not edit. -->
# Kernel against outside results

| Source | Cases | Compared | Agree | of these, equal to the cent | Differ | Sources disagree with each other | Not applicable |
|---|---:|---:|---:|---:|---:|---:|---:|
| irs-p15t-percentage | 416 | 416 | 416 | 197 | 0 | 0 (kernel agrees with 0) | 0 |
| irs-p15t-wage-bracket | 17939 | 17939 | 17939 | 6123 | 0 | 0 (kernel agrees with 0) | 0 |
| lexifina-us-coverage | 43 | 16 | 16 | 15 | 0 | 0 (kernel agrees with 0) | 27 |
| official-examples | 318 | 171 | 170 | 113 | 1 | 0 (kernel agrees with 0) | 147 |
| policyengine-us | 4672 | 4672 | 4588 | 4174 | 0 | 84 (kernel agrees with 84) | 0 |
| sara | 131 | 0 | 0 | 0 | 0 | 0 (kernel agrees with 0) | 131 |
| tax-calculator | 3552 | 3552 | 3468 | 3230 | 0 | 84 (kernel agrees with 0) | 0 |
| **All** | 27071 | 26766 | 26597 | 13852 | 1 | 168 (kernel agrees with 84) | 305 |

The comparison used 57 kernel rules directly.

## Disagreements

| Case | Rule | Expected | Kernel | Tolerance | Explanation |
|---|---|---:|---:|---:|---|
| mdc-example-total | PropertyLevy | 2533.00 | 2534.75 | 1.60 | The county's example adds lines that were already rounded or cut to whole dollars; its own rates give $2,534.75. The page says totals may not sum. |

## Cases on which the outside programs disagree with each other

- 28: policyengine-us, income_tax_before_credits: the kernel agrees
- 28: policyengine-us, qualified_business_income_deduction: the kernel agrees
- 28: policyengine-us, taxable_income: the kernel agrees
- 28: tax-calculator, income_tax_before_credits: the kernel differs
- 28: tax-calculator, qualified_business_income_deduction: the kernel differs
- 28: tax-calculator, taxable_income: the kernel differs

## Not applicable, with the reason

- 4: lexifina-us-coverage | a tax or fee outside the scope of this project
- 1: lexifina-us-coverage | adds overlapping taxes into one total that no single taxpayer owes
- 3: lexifina-us-coverage | asks whether an authority may levy the given millage; the kernel takes adopted rates
- 10: lexifina-us-coverage | homestead rules for owner-occupied homes; this project covers businesses
- 2: lexifina-us-coverage | needs a school and a non-school levy on two values and the millage is not always given; the kernel has no rule for this
- 1: lexifina-us-coverage | no adapter
- 6: lexifina-us-coverage | the question is what counts as the taxable amount; the kernel takes that amount as an input
- 2: official-examples | REIT or publicly traded partnership income; the kernel has no rule for this
- 1: official-examples | a short tax year; the kernel has no rule for this
- 31: official-examples | asks for an intermediate line that the kernel does not export
- 42: official-examples | computes income, a deduction or a basis that is an input of the kernel, not a tax
- 3: official-examples | income tax of estates and trusts; the kernel has no rule for this
- 2: official-examples | inside a phase-in range that moved since the example was written; proved in Lean at the shifted position (Business.lean)
- 2: official-examples | instalments refigured during the year; the kernel has no rule for this
- 2: official-examples | railroad retirement pay; the kernel has no rule for this
- 6: official-examples | receipts that mix taxable and exempt sales; the kernel has no rule for this
- 5: official-examples | renewal of a note; the kernel has no rule for this
- 3: official-examples | several businesses; the rule takes one
- 1: official-examples | the adapter has no use for the input qbi_loss_carryover_usd
- 6: official-examples | the kernel has no rule for this
- 6: official-examples | the question is what counts as the taxable amount; the kernel takes that amount as an input
- 35: official-examples | uses tax amounts of another year
- 131: sara | simplified statutes with the 2017 rate tables, not current law
