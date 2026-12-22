# Notes: conditions of a rule, and the answers to review 003 (points 1 to 19 and 24)

Working notes, written December 22, 2026. Paths are relative to `law/`. The review is `research/reviews/003-reading-of-the-law.md`. Its points 20 to 23 are about the business scenarios in `tax/` and are not treated here.

## What a condition is

A rule can be right for the cases it is meant for and wrong for a case that its description does not exclude. Such a limit used to stand in a sentence of the description, or nowhere. It is now data: `Condition` in `proofs/TaxKernel/Rule.lean` has a text, a citation, an archived source and a verbatim quote.

- **Meaning:** the result is the tax only when every condition is true. The rule does not test them, and no theorem speaks about them.
- **Where they go:** the comment of the Go function, `kernel.Rule.Conditions`, `kernel/testdata/conditions.json`, the API and the portal.
- **What is checked:** `tools/lawcheck.py` looks for each quote in its source, as it does for constants. When the end of each of the 62 quotes was altered, it reported all 62. Nothing checks that the text says the same as the quote, or that the list of conditions is complete.
- **In the portal:** each condition is a yes/no question without a preset answer. The amount appears only when all answers are yes. After one no, the page says that this rule does not give the tax and shows the passage.

A fact became an **input**, with a theorem, if it changes the amount and a user can easily give it. It became a **condition** if it decides whether the rule applies at all.

## The points of the review

Each passage was read in the archive before a rule was changed. All 20 points are supported by the law, so none is rejected. "Partly" means that part of what the reviewer asked for was solved in another way or left open.

| Point | Rule | Passage | Decision | Change |
|---|---|---|---|---|
| 1 | `UniversityEndowmentTax` | IRC 4968(c)(2): "more than 50 percent"; Pub. L. 119-21, sec. 70415(c) | accepted | New input: tuition-paying students in the United States. Of 3,000 students, 1,500 give no tax and 1,501 give the tax (proved). The first tax year is a condition. |
| 2 | `ForeignPartnerWithholding` | IRC 1446(f)(1) to (3); Pub. 515 | accepted | The sale of an interest is a rule of its own, `PartnershipInterestSaleWithholding`, with three conditions. A documented lower rate is a condition of the income rule. |
| 3 | `DistilledSpiritsTax` | IRC 5001(c)(2), (4), (5) | accepted | The choice is now what the business did: distilled or processed, only bottled, or imported. The share of each yearly limit is an input. |
| 4 | `ForeignPersonWithholding` | IRC 1441(a), (c) | accepted | Four conditions, among them portfolio interest and income of a U.S. business. |
| 5 | `TipCredit` | IRC 45B(b)(1) | accepted | The yes/no input became the amount of tips under the wage base ($3.93 in the reviewer's case, proved). The text no longer says "reported". |
| 6 | `DividendEquivalentAmount`, `BranchProfitsTax` | 26 CFR 1.884-1(b)(3)(ii), (b)(4) | accepted | Accumulated earnings may be negative. All six examples of the regulation are proved. The year in which a company ends its U.S. business is excluded by a condition. |
| 7 | `BonusDepreciation` | IRC 168(k)(1), (2), (7); Pub. L. 119-21, sec. 70301(c) | accepted | The input is the adjusted basis placed in service in this year. Five conditions. |
| 8 | `FloridaCorporateInstallment` | s. 220.33(1) to (4), s. 220.241(1) | accepted | New input: the month in which the company first expects to owe enough tax. Four, three, two or one installments, with every edge proved. |
| 9 | `FloridaCommunicationsTax` | s. 202.12(3), s. 202.125 | partly | A direct-pay permit and an exempt buyer are conditions. There is no separate rule for the $100,000 yearly limit. |
| 10 | `EstimatedTaxAddition` | IRC 6654(b)(2), 6655(b)(2), (g)(3), (g)(4)(E), 6621(b)(2)(B) | accepted | New inputs: kind of payer, days from April 1 and the rate from April. The rule itself stops an S corporation on March 15. |
| 11 | `WineProducerCredit`, `WineTaxAfterCredit` | IRC 5041(c)(1), (3) | accepted | New input: gallons of all classes and cider already counted this year. $5,100 in the reviewer's case (proved). |
| 12 | `ProhibitedTransactionTax` | IRC 4975(f)(4) | accepted | New input: the highest value in the period, used only for the second tax. $1,800 in the reviewer's case (proved). |
| 13 | `GamblingWinningsWithheld` | IRC 3402(q); 26 CFR 31.3402(q)-1(c)(1) | accepted | The text says which payments and bets belong together. $1,435.20 in the reviewer's case, and example 10 of the regulation, are proved. |
| 14 | `SelfDealingManagerTax` | IRC 4941(a)(2), (b)(2), (c)(2) | accepted | New input: not willful and due to reasonable cause. Knowledge is a condition. |
| 15 | `MiamiDadeSalesTax`, `MiamiDadeSalesTaxCountyPart` | s. 212.054(2)(b), s. 212.05(1)(e), (h), (n) | accepted | The input says that a bulk sale and parts of one working unit count as one item. The general 6% rate is a condition. |
| 16 | `AllRoomTaxes`, `TouristDevelopmentTax` | s. 212.03(4), (7) | accepted | Three conditions, also on `LocalRoomTaxes`, `ConventionDevelopmentTax` and `ProfessionalSportsTax`. |
| 17 | `FloridaVehicleWarrantyFee` | s. 681.102(14), s. 681.117(1) | accepted | The input counts eligible new vehicles, and its text lists the main exclusions. |
| 18 | `BalHarbourResortTaxFood` | village code s. 18-29 and fee schedule | accepted | The state license is a condition. |
| 19 | `SurfsideResortTaxCredit` | town code ss. 70-115, 70-116 | accepted | Payment on time, and records and reports, are conditions. |
| 24 | `FloridaCitrusAssessment`, `FloridaCitrusAssessmentByWeight` | s. 601.15(3)(e) | accepted, open | The reviewer found no error in the amounts. That the rates were adopted as proposed is now a condition. The order itself is not in the archive. |

## Found while checking, not in the review

- **`SelfDealingTax` and `SelfDealingManagerTax` had the fault of point 12.** IRC 4941(e)(2) also uses the value on the day of the act for the first tax and the highest value in the period for the second. Both rules now take both values (`dealing_values`).
- **`ForeignPersonWithholding` had no line for scholarships.** IRC 1441(a) and (b) set 14 percent for certain scholarship income of persons on F, J, M or Q visas. The line was added.
- **The text for one item was also too narrow in the state rules.** The rules for the county surtax in `Florida/Sales.lean` and `Florida/SalesMore.lean` have the same input and now the same words.

## Open

- **Tips and the wage base in one month.** If wages are short of the hourly rate in the month in which the employee crosses the wage base, IRC 45B does not say which tips fill the gap. The rule fills it first with tips above the base, which gives the larger credit. The theorem's note says so.
- **Florida installments.** The law names no date for a company that first meets the requirement in the 12th month. The input ends at month 11.
- **Interest rate from April 2027.** It was not published on the day of writing, so it is an input. The amounts proved at 7% are examples, not predictions.
- **Citrus order for 2026-27.** Neither the reviewer nor we found the signed order. If it differs from the budget, the rates must change.
- **Other rules.** Only the rules of the review and their close relatives have conditions. In the reviewer's sample half of the rules lacked one. An empty list therefore means "none recorded", not "none exists".

## Effect on the second specification

`bench/hard20/compare.py` compares `WineProducerCredit` with a second program that was written for the old inputs. The comparison now passes 0 as the gallons counted earlier, which is the old meaning. In a run of 50,000 points for each rule the kernel refused none for this rule, and the differences are the known ones in rounding.
