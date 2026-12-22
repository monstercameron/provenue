# Where a rule and the words of the law differ

While writing `proofs/Agreement` (one restatement of the law for each rule, and a proof that the rule gives the same answer) these differences came up. Work on the rule stops
here: neither the rule nor the restatement was adapted. Each needs a decision by a person who reads the law. The restatements were written by an agent that had read the rules, so
this list is no substitute for a specification written from the law alone.

## `PensionContributionCredit` (IRC 45E(f)), `proofs/TaxKernel/Federal/Special.lean`

- **The law.** 45E(f)(1): the credit is increased by "the applicable percentage of employer contributions". (f)(2)(A): "The amount determined under paragraph (1) (before the
  application of subparagraph (B)) with respect to any employee of the employer shall not exceed $1,000." So the percentage comes first and the $1,000 limit second. Then (B) takes
  off 2 percentage points for each employee above 50.
- **The rule** limits the contribution to $1,000 first and takes the percentage of that.
- **Counterexample.** Contribution $2,000 for one employee, third year of the plan (75 percent), 50 employees. The words of the law: 75 percent of $2,000 is $1,500, limited to
  $1,000: **$1,000**. The rule: 75 percent of $1,000: **$750**. The two agree in the first two years (100 percent) and whenever the contribution is at most $1,000.
- **Not looked up.** How Form 8881 and its instructions apply the limit. They are not in the archive.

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
| `FloridaRentalCarSurcharge` | A member of a car-sharing service who keeps a car for more than 30 days still pays the surcharge. Rule 12A-16.002(4)(b) names no limit. | s. 212.0606(4) says "as provided in subsection (2)", and subsection (2) limits the surcharge to the first 30 days. |
| `MiamiDadeUtilityTaxFuelOil` | The tax is the place's percentage, at most 4 cents a gallon. | s. 166.231(2): the maximum on fuel oil bears "the same proportion to 4 cents" as the electricity rate bears to 10 percent. All listed places with a percentage tax electricity at 10 percent, so it makes no difference today. The rule would not notice a change. |
| Rules for a quarter or a year of payroll (`TaxKernel/Business/Payroll.lean`) | The year's pay is split evenly over the paydays and leftover cents go to the first ones. This is an assumption of the model. No law says it. | the real pay of each payday |
| Property levies | each authority's levy is rounded to the cent | the sum is rounded once (also in [AMBIGUITIES](../proofs/AMBIGUITIES.md)) |

# Mistakes that our restatement repeated

After the restatements were written, two comparisons that did not come from us were merged: the [blind fact lists](facts/compare) (40 rules that may give some taxpayer a wrong amount) and the [check of 25 theorems against the law](theorem-checks/round-01.md) (8 of 25 claim too much). **Every one of these rules had the mark "answer fixed".** They fall into two groups.

**The input is there, and rule and restatement are both wrong.** These 13 rules lost the mark. `proofs/Agreement/Open.lean` holds the input for each, and the audit evaluates the rule there: the build fails as soon as the rule gives the amount of the law, until the entry is removed.

| Rule | Input | The law | The rule |
|---|---|---:|---:|
| `FederalIncomeTaxWithheldWholeDollars` | no wages, $100.50 extra withholding | $101 | $100.50 |
| `SelfEmploymentSocialSecurity` | net earnings $399.99 | $0 | $49.60 |
| `SelfEmploymentMedicare` | net earnings $399.99 | $0 | $11.60 |
| `PensionStartupCredit` | costs $1,000, 10 employees, no eligible lower-paid employee | $0 | $500 |
| `PaidLeaveCredit` | $1,200 of leave pay at 120 percent of normal pay | $250 | $300 |
| `AccuracyOrFraudPenalty` | $5,000 from a gross valuation misstatement | $0 | $2,000 |
| `MiamiBeachResortTaxRooms`, `...Food`, `BalHarbourResortTaxRooms`, `...Food`, `SurfsideResortTaxRooms`, `...Food`, `LocalRoomTaxes` | a sale of $0.49 | no resort tax | 1 or 2 cents |

`BalHarbourResortTaxFood` and `LocalRoomTaxes` are in neither comparison. The same passage applies to them. The passages were read again for this table.

**A fact is missing.** The other rules on the two lists do not ask for something that matters: an exemption certificate, a deadline that falls on a Sunday, a spouse who itemizes, wages paid by a predecessor. The restatement takes the same inputs as the rule, so the theorem cannot show it. These rules keep the mark, and [EVIDENCE.md](EVIDENCE.md) shows the open lead next to it. Three cases are matters of
definition: `BuiltInGainCarriedForward` follows the statute where a regulation adds a limit, `QualifiedBusinessIncome` returns zero where the law speaks of a loss for the next year, and `GoldenParachuteTax` and others treat several payments as one.

# What to conclude

- The restatements were written by an agent that had read the rules, and that shows. It found one rule that differs from the law and four categories of one schedule without a printed answer. It repeated at least 13 mistakes that readers of the law without our rules then found. Only an independent specification can earn trust in the reading.
- What the theorems do give: a wrong step in the arithmetic is excluded, and a change to a rule breaks the build until somebody writes down what the law says. That already happened once, when the health coverage payments got the year as an input.
- The 365 rules with the mark have not been shown to be right. Of 25 theorems drawn at random, 8 claimed too much.
