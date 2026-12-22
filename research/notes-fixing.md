# Where a rule and the words of the law differ

While writing `proofs/Agreement` (one restatement of the law for each rule, and a proof that the rule gives the same answer) these differences came up. Work on the rule stops
here: neither the rule nor the restatement was adapted. Each needs a decision by a person who reads the law. The restatements were written by an agent that had read the rules, so
this list is no substitute for a specification written from the law alone.

Three repairs of rules (A, B and D) were merged on 2026-12-22, together with eleven new rules for the lines of a return. The restatements of the changed rules were then read again from the passages and not
from the repaired rules. These five rules still differ. For them the restatement follows the law, has no theorem, and `proofs/Agreement/Open.lean` holds the input: the audit fails as soon as the rule gives the amount
of the law.

| Rule | Input | Our reading of the law | The rule |
|---|---|---:|---:|
| `PensionContributionCredit` | $2,000 contribution, third year, 50 employees | $1,000 | $750 |
| `FloridaIntangibleTax` | $100,000,000 of new debt, security of $1 billion in Florida and $2 billion elsewhere | $66,666.67 | $66,666.60 |
| `FishingRodTax` | 100 rods at $90.04 | $900.40 | $900.00 |
| `ScheduleSeSocialSecurity` | net earnings $399 | $0 | $49 |
| `ScheduleSeMedicare` | net earnings $399 | $0 | $12 |

## `PensionContributionCredit` (IRC 45E(f)), `proofs/TaxKernel/Federal/Special.lean`

- **The law.** 45E(f)(1): the credit is increased by "the applicable percentage of employer contributions". (f)(2)(A): "The amount determined under paragraph (1) (before the
  application of subparagraph (B)) with respect to any employee of the employer shall not exceed $1,000." So the percentage comes first and the $1,000 limit second. Then (B) takes
  off 2 percentage points for each employee above 50.
- **The rule** limits the contribution to $1,000 first and takes the percentage of that.
- **Counterexample.** Contribution $2,000 for one employee, third year of the plan (75 percent), 50 employees. The words of the law: 75 percent of $2,000 is $1,500, limited to
  $1,000: **$1,000**. The rule: 75 percent of $1,000: **$750**. The two agree in the first two years (100 percent) and whenever the contribution is at most $1,000.
- **Not looked up.** How Form 8881 and its instructions apply the limit. They are not in the archive.

## `FloridaIntangibleTax` (s. 199.133(2), Florida Statutes), `proofs/TaxKernel/Florida`

- **The law.** If the debt is also secured by property outside Florida, the tax is on the portion "which bears the same ratio" to the whole as the Florida property bears to all the property. It rounds neither
  the ratio nor the portion.
- **The rule** rounds the ratio to six decimals and the portion to the cent, and takes 2 mills of that.
- **Worked case.** $100,000,000 of new debt, $1 billion of security in Florida and $2 billion elsewhere. One third of the debt is $33,333,333.33 and the tax **$66,666.67**. The rule: ratio 0.333333, portion
  $33,333,300, tax **$66,666.60**. For ordinary mortgages the difference is below a cent.
- **Two ways out.** Compute the exact fraction as `ExcessParachutePayment` does, or say where the Department prescribes six decimals. We found no such place in the archive.

## `FishingRodTax` (IRC 4161(a)(1)(B)), `proofs/TaxKernel/Federal/Excise.lean`

- **The law.** 10 percent of the price, at most $10 for each rod. 26 CFR 301.6313-1: "Fractional parts of a cent shall not be disregarded in the computation of taxes."
- **The rule** rounds the tax of each rod to the cent and multiplies. So did our restatement, until [theorem check 3](theorem-checks/round-03.md) found it. The restatement is corrected, the rule is in the hands of a later repair.

## `ScheduleSeSocialSecurity` and `ScheduleSeMedicare` (IRC 1402(b)(2)), `proofs/TaxKernel/Federal/Return.lean`

- **The law.** Self-employment income does not include net earnings that "are less than $400".
- **The rules** take any net earnings. `ScheduleSeNetEarnings` never passes such an amount on, so the freelancer return is not affected. Somebody who calls one of the two rules alone with $399 gets a tax.
- **Two ways out.** Zero below $400, or a lower limit of the input.

# Where the law gives no answer, but the rule does

## `LocalBusinessTax` (Miami-Dade schedule of 2012), `proofs/TaxKernel/MiamiDade/BusinessTax.lean`

The schedule was typed again from the archived text, row by row, for all 91 categories. 87 are equal to the rule for every accepted input. The other four are the reason why the rule has no mark:

- **Categories 4 (apartments, hotels), 58 (mobile home parks) and 85 (time share).** The first row begins with 5 rooms or spaces. For 1 to 4 the schedule prints no amount. The rule charges the first row. It is possible that nobody with fewer than 5 needs this receipt; the schedule does not say.
- **Category 33 (dealers in intangible property).** The row prints an amount for "each additional employee" and no number of employees that the first amount includes. The rule assumes 10, as in most other categories.

Two ways out: ask the county, or let the rule refuse these inputs. `Agreement.MiamiDadeBusinessTax.receipt_printed` proves the rest. It is a theorem for part of the inputs and is not counted.

# Readings that the rule and our restatement share

Here the theorem holds, but only because both sides read the law the same way. A second author may read it differently.

| Rule | The reading | The other reading |
|---|---|---|
| `FloridaCorporateIncomeTax` | For a short year the exemption is prorated and rounded to the cent before it is subtracted. | s. 220.14 names no rounding. |
| `FloridaCorporateUnderpayment` | An installment is due although 90 percent of the year's tax is $2,500 or less, as on Form F-2220, line 3. For a tax of $2,000 an installment of $450. | s. 220.34(2)(b)1. speaks of the installment "which would be required" if the estimated tax were 90 percent of the tax. A tax of $2,500 or less requires no estimate, so $0. |
| `FloridaIntangibleTax` | If a loan replaces an older one and the Florida property is worth less than the debt, the value limits the new part of the debt. | The value limits the whole note first. With $100,000 of debt, $60,000 of it old, and property of $50,000 the tax base is $40,000 or $0. |
| `FloridaEstimatedTaxInterest` | The rate is an input, as on the form. | s. 220.34(2)(a) prints 12 percent a year. |
| `ExcessParachutePayment` | The share of the base amount that belongs to one payment is rounded to the cent. | 26 CFR 1.280G-1, A-38, names no rounding. The result differs only when the share ends in exactly half a cent. |
| `SuperfundChemicalTax`, `AlternativeFuelTax` | The user says that a use "qualifies". The rule does not check that the exemption exists for this chemical or fuel. | IRC 4662(b) lists the chemicals for each exemption: cadmium cannot qualify as a fuel. |
| `HeavyVehicleUseTax` | The tax is suspended for an expected use of exactly 5,000 miles, as 26 CFR 41.4483-3(a) says ("5,000 or fewer miles"). | IRC 4483(d)(1)(A)(i) says "less than 5,000 miles". |
| `FloridaRentalCarSurcharge` | A member of a car-sharing service who keeps a car for more than 30 days still pays the surcharge. Rule 12A-16.002(4)(b) names no limit. | s. 212.0606(4) says "as provided in subsection (2)", and subsection (2) limits the surcharge to the first 30 days. |
| `MiamiDadeUtilityTaxFuelOil` | The tax is the place's percentage, at most 4 cents a gallon. | s. 166.231(2): the maximum on fuel oil bears "the same proportion to 4 cents" as the electricity rate bears to 10 percent. All listed places with a percentage tax electricity at 10 percent, so it makes no difference today. The rule would not notice a change. |
| Rules for a quarter or a year of payroll (`TaxKernel/Business/Payroll.lean`) | The year's pay is split evenly over the paydays and leftover cents go to the first ones. This is an assumption of the model. No law says it. | the real pay of each payday |
| Property levies | each authority's levy is rounded to the cent | the sum is rounded once (also in [AMBIGUITIES](../proofs/AMBIGUITIES.md)) |

# Mistakes that our restatement repeated

After the restatements were written, two comparisons that did not come from us were merged: the [blind fact lists](facts/compare) (40 rules that may give some taxpayer a wrong amount) and the [check of 25 theorems against the law](theorem-checks/round-01.md) (8 of 25 claim too much). **Every one of these rules had the mark "answer fixed".** They fall into two groups.

**The input is there, and rule and restatement were both wrong.** These 13 rules lost the mark. The repairs settled ten of them. Their restatements now follow the passage, the theorems hold again, and the audit required that the entries be removed.

| Rule | Input | The law | The rule was | Now |
|---|---|---:|---:|---|
| `FederalIncomeTaxWithheldWholeDollars` | no wages, $100.50 extra withholding | $101 | $100.50 | open (repair C) |
| `SelfEmploymentSocialSecurity` | net earnings $399.99 | $0 | $49.60 | open (repair C) |
| `SelfEmploymentMedicare` | net earnings $399.99 | $0 | $11.60 | open (repair C) |
| `PensionStartupCredit` | costs $1,000, 10 employees, no eligible lower-paid employee | $0 | $500 | settled |
| `PaidLeaveCredit` | $1,200 of leave pay at 120 percent of normal pay | $250 | $300 | settled |
| `AccuracyOrFraudPenalty` | $5,000 from a gross valuation misstatement | $0 | $2,000 | settled |
| `MiamiBeachResortTaxRooms`, `...Food`, `BalHarbourResortTaxRooms`, `...Food`, `SurfsideResortTaxRooms`, `...Food`, `LocalRoomTaxes` | a sale of $0.49 | no resort tax | 1 or 2 cents | settled |

`BalHarbourResortTaxFood` and `LocalRoomTaxes` are in neither comparison. The same passage applies to them.

**A fact is missing.** The other rules on the two lists do not ask for something that matters: an exemption certificate, a deadline that falls on a Sunday, a spouse who itemizes, wages paid by a predecessor. The restatement takes the same inputs as the rule, so the theorem cannot show it. These rules keep the mark, and [EVIDENCE.md](EVIDENCE.md) shows the open lead next to it. Three cases are matters of
definition: `BuiltInGainCarriedForward` follows the statute where a regulation adds a limit, `QualifiedBusinessIncome` returns zero where the law speaks of a loss for the next year, and `GoldenParachuteTax` and others treat several payments as one.

# What to conclude

- The restatements were written by an agent that had read the rules, and that shows. It found two rules that differ from the law and four categories of one schedule without a printed answer. It repeated at least 14 mistakes that readers of the law without our rules then found. Only an independent specification can earn trust in the reading.
- What the theorems do give: a wrong step in the arithmetic is excluded, and a change to a rule breaks the build until somebody writes down what the law says. That already happened once, when the health coverage payments got the year as an input.
- The 382 rules with the mark have not been shown to be right. Of 75 theorems drawn at random in [three rounds](theorem-checks), 22 were false as statements about the law, most often because the rule does not ask for a fact that matters. No restatement of a rule can show that.
- The third round drew after the repairs and found one more mistake that rule and restatement shared (`FishingRodTax`).
