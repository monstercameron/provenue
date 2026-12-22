<!-- Written by `go run ./bench/compare -write`. Do not edit. -->
# Kernel against outside results

| Source | Cases | Compared | Equal to the cent | Within tolerance | Source prints the tax base only | Differ | Sources disagree with each other | Not comparable | From a rule’s own source |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| irs-p15t-percentage | 416 | 416 | 197 | 219 | 0 | 0 | 0 (kernel agrees with 0) | 0 | 416 |
| irs-p15t-wage-bracket | 17939 | 17939 | 6123 | 11816 | 0 | 0 | 0 (kernel agrees with 0) | 0 | 17939 |
| lexifina-us-coverage | 43 | 19 | 18 | 0 | 0 | 1 | 0 (kernel agrees with 0) | 24 | 0 |
| official-examples | 318 | 209 | 118 | 58 | 32 | 1 | 0 (kernel agrees with 0) | 109 | 39 |
| policyengine-us | 4672 | 4672 | 4174 | 414 | 0 | 0 | 84 (kernel agrees with 84) | 0 | 0 |
| sara | 131 | 1 | 0 | 1 | 0 | 0 | 0 (kernel agrees with 0) | 130 | 0 |
| tax-calculator | 3589 | 3589 | 3260 | 245 | 0 | 0 | 84 (kernel agrees with 0) | 0 | 0 |
| **All** | 27108 | 26845 | 13890 | 12753 | 32 | 2 | 168 (kernel agrees with 84) | 263 | 18394 |

| Coverage | Rows | Rules | Rules with three rows or fewer |
|---|---:|---:|---:|
| All comparisons | 26845 | 65 | 37 |
| Without a rule’s own source | 8451 | 58 | 32 |
| Without a rule’s own source or disputed results | 8283 | 58 | 32 |

Comparable cases dated 2027: 3.

The official examples include 24 rows from the federal income tax schedule and 39 Miami-Dade levy rows whose tax rolls were recovered from another published levy.

A row is from a rule’s own source when its document also supplies a constant to any rule the adapter calls, including through other rules. Some rows check a sum of several rules.

Collectors record each tolerance. The IRS wage-bracket tables use up to half a dollar for whole-dollar printing. Other tolerances cover calculator precision or other documented differences. This comparison uses one cent for Lexifina; the dataset's original tolerance is preserved with each case.

## Disagreements

| Case | Rule | Expected | Kernel | Difference (absolute) | Tolerance | Explanation |
|---|---|---:|---:|---:|---:|---|
| lx-C01006 | FloridaServiceAndRentalTax + FloridaCommercialElectricityTax + FloridaAmusementMachineTax + FloridaNewMobileHomeTax + FloridaBoatTax | 21390.00 | 21382.31 | 7.69 | 0.01 | Lexifina adds $200 to $5,000 of machine receipts. Fla. Stat. § 212.05(1)(h)1 takes the tax out of gross receipts: with no surtax, divide by 1.04 and subtract the result from receipts ($192.31). The four other parts total $21,190. |
| mdc-example-total | PropertyLevy | 2533.00 | 2534.75 | 1.75 | 1.60 | The county's own rates, multiplied out, give $2,534.75; it prints $2,533. Possible reason: its lines are whole dollars, and the page says totals may not sum. How it rounded is not stated. |

## Cases on which the outside programs disagree with each other

The same households in both programs. Which program is right was not settled by us; we only note which one the kernel matches.

- 28: policyengine-us, income_tax_before_credits: the kernel agrees
- 28: policyengine-us, qualified_business_income_deduction: the kernel agrees
- 28: policyengine-us, taxable_income: the kernel agrees
- 28: tax-calculator, income_tax_before_credits: the kernel differs
- 28: tax-calculator, qualified_business_income_deduction: the kernel differs
- 28: tax-calculator, taxable_income: the kernel differs

## Not comparable, with the reason

- 2: lexifina-us-coverage | a tax or fee outside the scope of this project
- 3: lexifina-us-coverage | asks whether an authority may levy the given millage; the kernel takes adopted rates
- 1: lexifina-us-coverage | gives counts of heavy cigarettes but no pack sizes for the Florida stamp and surcharge calculation
- 10: lexifina-us-coverage | homestead rules for owner-occupied homes; this project covers businesses
- 1: lexifina-us-coverage | the case combines communications and gross receipts taxes without identifying how their bases overlap
- 1: lexifina-us-coverage | the case does not give a millage for the requested levy
- 6: lexifina-us-coverage | the question is what counts as the taxable amount; the kernel takes that amount as an input
- 1: official-examples | a refund claim; the kernel has the tax on this fuel and not the claim
- 2: official-examples | asks for an affordability safe-harbor input; the ACA payment rules take outcomes of those tests as inputs
- 42: official-examples | asks for an input amount or an allowance without a corresponding rule for that example
- 5: official-examples | asks for an intermediate line that the kernel does not export
- 7: official-examples | asks for the surtax component of tax-included receipts; the divisor rule returns the combined tax
- 2: official-examples | how the agency derives a yearly amount; the kernel takes the published amount
- 3: official-examples | income tax of estates and trusts; the kernel has no rule for this
- 2: official-examples | inside a phase-in range that moved since the example was written; proved in Lean at the shifted position (Business.lean)
- 2: official-examples | instalments refigured during the year; the kernel has no rule for this
- 1: official-examples | published example rounds a fraction of a cent without a sale amount accepted by the state tax rule
- 3: official-examples | several businesses; the rule takes one
- 5: official-examples | the question is what counts as the taxable amount; the kernel takes that amount as an input
- 3: official-examples | unsecured renewal; would require subtracting two note-tax calculations
- 31: official-examples | uses tax amounts of another year
- 100: sara | facts in English under SARA’s historical tax model, without a mapping to kernel inputs
- 30: sara | uses SARA’s simplified historical income tax schedule and amounts
