# Notes: moving the decisions of the business layer into Lean

Work on 2026-12-22, started at 11:24 (US Eastern time), finished at 12:12. One sub-agent, in its own checkout.

## The question

The rules were proved, but hand-written Go in `tax/` decided which rule to call, for which period, for which place and with which arguments, and it added up the rounded results. This work moves those decisions into
Lean (`proofs/TaxKernel/Business`), proves properties of them, and prints them as Go (`kernel/plan_gen.go`, `kernel/places_gen.go`).

## The suspected error was real

**The employer's share of Social Security and Medicare was computed on the wrong amount.** The Instructions for Form 941 (2026; archived under `law/federal/pubs/`) have the employer multiply the total taxable
wages of *all* employees for the quarter by 0.124 (line 5a) and by 0.029 (line 5c). Line 7 adjusts "fractions of cents" for the employees' share only. So the employer's share is rounded once for each
quarter, not once for each paycheck. Form 940 (line 8: the yearly FUTA wages of all employees, times 0.006) and Florida's Form RT-6 (line 5) work the same way.

`ComputePayrollYear` rounded the employer's share on every paycheck of one employee, added up the paychecks, and multiplied by the number of employees. Each rounding error was multiplied by the headcount. Both columns
below were computed: the old one by running the code of commit ad89d55, the new one by the new code. The Florida rate is 2.7%.

| Employees | Tax | Old amount | Settled amount | Error |
|---|---|---:|---:|---:|
| The café example: 8 at $39,000 and 1 at $72,000, every two weeks | Social Security, employer | $23,807.94 | $23,808.00 | -$0.06 |
| | Medicare, employer | $5,567.90 | $5,568.00 | -$0.10 |
| 9 at $50,000, every two weeks | Social Security, employer | $27,899.82 | $27,900.00 | -$0.18 |
| | Medicare, employer | $6,523.92 | $6,524.99 | -$1.07 |
| 9 at $1,000.90, every two weeks | Social Security, employer | $559.26 | $558.50 | +$0.76 |
| | Medicare, employer | $131.04 | $130.62 | +$0.42 |
| | FUTA | $54.09 | $54.05 | +$0.04 |
| | Florida reemployment tax | $243.36 | $243.22 | +$0.14 |
| 1,000 at $38,123.45, every week | Social Security, employer | $2,363,570.00 | $2,363,653.90 | -$83.90 |
| | Medicare, employer | $552,760.00 | $552,790.03 | -$30.03 |
| 1,000 at $5,000.90, every week | Social Security, employer | $309,920.00 | $310,055.80 | -$135.80 |
| | Medicare, employer | $72,280.00 | $72,513.07 | -$233.07 |
| | FUTA | $30,010.00 | $30,005.40 | +$4.60 |
| | Florida reemployment tax | $135,040.00 | $135,024.30 | +$15.70 |

The errors carried on into the profit and both corporate income taxes, because payroll taxes are deducted. The amounts *withheld* were right: they are the paychecks added up, and still are.

## Other errors found in the old layer

1. **A missing area meant the City of Miami.** `YearInput.Area` was a row number. A request without `area` was read as row 0, "0100 Miami", without a warning. The web form guarded against it; the service did not. The area
   is now a label, and property without a known label is an error.
2. **A missing place meant "elsewhere in the county".** A room sold in Miami Beach without a stated place got the county's taxes instead of the city's: 13% instead of 14%. It is now an error for rooms and food.
3. **Different Florida rates for groups of one employer were accepted.** An employer has one rate. Two different rates are now an error.
4. **Unemployment taxes were rounded for each employee** and then multiplied. This was left over after the earlier correction of the $378.01; see FUTA and Florida in the table.

Several labels name two rows of the county's chart ("Miami", "Miami Beach", "North Miami Beach"). The lookup gives an error for them. "0201 Miami Beach" is also ambiguous for the 2026 chart, whose row has the words
"(special district)".

## Where each decision lives now

| Decision, formerly in Go | Now |
|---|---|
| Which tax is settled over which period (`ComputePayrollYear`, a map with two exceptions) | `Business/Taxes.lean`: 58 entries, each with its period and a quoted passage |
| How a year's pay is divided over paydays and quarters | rules in `Business/Payroll.lean` |
| How paychecks, quarters, employees and groups are added up | rules and row totals in `Business/Payroll.lean`, `payrollPlan` |
| Which taxes apply to a sale, by kind, place, hotel, alcohol and revenue (`salesTax`, `roomTaxes`, `foodTaxes`) | `salePlan` |
| Which taxes apply to a property purchase | `closingPlan` |
| The four parts of the property tax bill, and the $25,000 for equipment | `propertyPlan`, `yearPlan` |
| Twelve monthly payments for missing health coverage, and from which headcount | rule AcaPaymentNoCoverageYear |
| Deductible taxes first, then Florida's income tax, then the federal one; the owner's return | `yearPlan` |
| Which lines a total adds up, by payer and by government | sums in the plans |
| Labels, forms, due notes, assumptions and which of them to show | data of the steps |
| Name of a place to its number, for room and food taxes and for the millage chart (three separate lists) | `Business/Places.lean`: one list of 35 places |

## Design

- **A plan is data in the language of the rules.** The value of a step is an expression that calls rules, so the interval check and `range_sound` carry over. The suggested design was kept. Three things were added:
  a *guard* on a step (a value outside the range is refused, not wrapped), *row totals* for a list of employee groups, and a *sum* in the expression language, because "add up the paychecks of the year" could not be
  written before. The sum is printed as a Go loop.
- **Estimates.** Every value has a mark: the period it covers, and whether it is an estimate. A step that uses an estimate must cover the same period and is an estimate too. A plan that adds paycheck estimates into a
  yearly amount fails the check; two such plans are kept as planted errors. In Go, lines carry `Estimate`, and `tax.AddPeriods`, the only function that adds lines of different answers, returns an error for them.
- **The plans are printed into `kernel/`, not into `tax/`.** They call the proved functions without their range checks, which only the package itself can do. `plan_args_in_range` is the theorem that allows it.
- **The Go text is read back.** `TestPlanRoundTrip` rebuilds every input, limit, condition, argument, total and label of the six plans from the Go source and compares them with a second text printed from Lean. Seven changes made by
  hand to the generated file (a wrong line, argument, condition, input, mark, result field and headcount) were all caught, one of them by the compiler. `TestPlanVectors` replays 2,400 inputs, of which 2,023 are accepted and 377
  refused, and compares every intermediate value with Lean's.

## Tests that asserted old amounts or old behaviour

All in `tax/year_test.go` and `web/ui/pages_test.go`:

- `TestUnemploymentTaxesByPeriod` was replaced by `TestEmployerTaxesFollowTheReturns`. Its expected amounts for FUTA and Florida's tax were right for its inputs and are kept, except the case of $1,000, which has been replaced
  by $1,000.90, where rounding matters. Its case of $200,000,000 a year is now refused for any pay schedule: the limit is $100 million for one employee and year.
- `TestSale` left out the place for rooms and food. It now states it. Amounts are unchanged.
- `restaurant` and the tests of the year form gave the area as a number and now give its label.
- One new expected amount was wrong at first: Medicare for nine people at $50,000 was written as $6,525.00 (1.45% of $450,000). The four quarters worked out by hand give $6,524.99, and the
  calculation is in the test.

## What stays unproved, and why

- **Whether the conditions are the law.** Which taxes a room in Surfside owes is a reading of the statutes. For sales the plan is proved equal, in 160 cases, to a table written separately from the citations; the same author
  wrote both, so this finds slips and not a misreading.
- **The user's answers**, such as the city in which a property lies.
- **Paydays in a quarter.** Payday i of n is put into quarter 4i/n, rounded down. That is an assumption about evenly spread paydays. Real pay dates can move a paycheck into another quarter, which changes the quarterly
  amounts, and by some cents the yearly total.
- **One line for two shares.** Form 941 rounds the employer's and the employees' share together (0.124). The kernel gives the employer's half (0.062). `form941_shares` proves that the two differ by at most three
  cents a quarter.
- **Sales taxes of a year** are computed on the year's total, though the law settles them on each sale. The plan cannot do better without the receipts. These lines are now marked as estimates.
- **The calendar of due dates** (`tax/calendar.go`) was still Go at this point. The second step below moved it.
- **The mapping of names to numbers in `tax/`**: "goods" is kind 0, "c_corporation" is form 2, and which field of the request goes into which input. The tests cover it.
- **The hand-written `kernel/plan.go`**, which copies labels to lines and leaves out lines marked "only if due" that are zero.
- **The printer**, except for the read-back test and the replayed values.
- A caller of the service can still add up estimates on their own. The mark tells them not to.

## What went wrong on the way

- Lean's elaborator gives up on whole plans: `rfl` ran into its time limit. The kernel computes the same equation in milliseconds, so a small tactic, `kernel_rfl` (`Kernel.lean`), hands the proof straight to it.
  It adds nothing to what is trusted. A wrong equation is still refused, but the error comes late and says little.
- The first proofs about a corporation's year evaluated all 104 steps with unknown inputs and did not finish in two and a half minutes. A general theorem, `answer_explains_itself` (every value is its rule applied to other values of
  the same answer), made them short, and it is worth more than what it was needed for.
- The 160 sale cases were too slow as long as the goal contained the expanded plan. Hiding it behind a definition solved this.
- Income tax times headcount overflowed the interval check. The totals are now split into headcount times one person's amount, with a limit on that amount.
- A guard on a step that did not apply refused good inputs (rate 0 without employees). Guards now count only when the step applies.
- `calc`, a keyword, was used as a name, and two values had the name of a rule or of another value. The theorem that names are distinct (`plans_consistent`) caught the second kind.

## Hand-written code that is left

Lines with comments and without tests, before and after:

| File | Before | After | What it still does |
|---|---:|---:|---|
| `tax/payroll.go` | 216 | 137 | types; passes inputs on; one decision: all groups must state the same Florida rate (`employerRate`, 16 lines) |
| `tax/sale.go` | 167 | 71 | passes inputs on |
| `tax/year.go` | 253 | 52 | passes inputs on |
| `tax/tax.go` | 154 | 158 | formats lines and errors; `AddPeriods` refuses estimates |
| `tax/calendar.go` | 67 | 75 | decides which returns are due, and when |
| `tax/types.go` | 165 | 173 | types only |

So about 90 lines still decide something: the calendar and the check of the rate. None of them computes or adds up a tax. In `kernel/`, 118 hand-written lines (`plan.go`) turn the steps of a plan into lines and look up places.
On the other side stand about 2,650 lines of Lean for periods, payroll sums, places, plans and their theorems, 1,634 generated lines of Go for the plans, and 542 lines of tests that read them back.

# Second step, on the same day

Started at 12:22 (US Eastern time), by the same sub-agent. The order: answer points 20 to 23 of review 003 in the plans, repair a false theorem, and move the last two decisions (which year estimated payments are based on, and the due dates) out of Go.

## Errors that were found

| What | Before | Now |
|---|---|---|
| New restaurant with alcohol, $100 meal | $7: judged by last year's revenue, which it does not have | $8 in its first 45 days, then by its own projection |
| Two items of $3,000 on one invoice | $410: the $5,000 limit was used once | $420: once for each item |
| Paycheck with a 401(k) deferral | could not be entered; either the income tax or the Social Security tax came out wrong | income tax on pay less the deferral, all other taxes on the full pay |
| Separate note beside a mortgage | no tax | its own stamp tax, $350 on $100,000 |
| Very large corporate groups | a total without the corporate minimum tax that looked complete | a question, and no total unless the answer is "no" |
| Employees taken over with a business | the previous owner's wages were ignored, and the theorem `quarters_add_up` was false for them | an input; the theorem holds for every amount of it |
| Florida citation for the wage base | wrong paragraph | s. 443.1217(2)(a)2. |
| Ten due dates in Florida and the county | on a Saturday or Sunday, such as October 31, 2026 for Form RT-6 | on the next business day |
| Paying Florida online | nothing said | one business day earlier: for June 20, 2026 it is Thursday, June 18 |
| Property tax bill when all equipment is exempt | two dates for a bill that never comes | no such dates |

The old due dates were too early, not too late, so nobody would have paid a penalty because of them. The missing word about online payments is the worse gap, because a payment started on the due date is late.

`quarters_add_up` was marked false by the first check of theorems against the law (`research/theorem-checks/round-01.md`). It had a proof all along. What was wrong was that it spoke about every employer while its definitions left out one kind.

## Estimated payments

The demo decided in Go that its fourth estimated payment follows last year's tax. That was right, and nothing would have noticed the opposite. The plan `EstimatedTax` asks only for last year's figures. Its theorem, `estimates_safe`, says that the
payments are enough for *every* tax of this year, which holds for last year's figures and for no others. Two changes made by hand to the demo (this year's tax, this year's profit) now make its tests fail.

## Dates

`Days.lean` defines the calendar, the weekday, the holidays and the move. `Calendar.lean` lists the returns. The comparisons with outside sources, all theorems:

- the holidays of 2026 and 2027 as the IRS lists them, and those of 2026 as Florida lists them;
- the 10th and 15th of all months of 2026 and 2027 as Pub. 509 moves them, 48 dates;
- 28 deadlines for electronic payments from Florida's Form DR-659.

The three resort cities, Form DR-405 and the day the property tax bill comes have no passage that moves them. They stay where the law puts them, and the calendar says so.

One rule goes the other way. Florida's estimated payment due on June 30 is due on the Friday *before* if that day is a Saturday or Sunday (s. 220.33(7)). It first matters in 2029.

## What is still ordinary code

- `tax/calendar.go` (39 lines) picks the dates whose lines are in the answer. `every_line_has_a_date` proves that no tax line of the year is without one, given that the filter does what it says.
- The questions on the pages of the portal: which one is shown when. If a page forgets one, the plan refuses and the user sees an error.
- The mapping of names to numbers in `tax/`, and the check that all groups of employees state the same Florida rate.
- `kernel/plan.go`, the printer and the test data readers.

## Limits

- 401(k): no catch-up and no Roth contributions; the deferral of a year is spread evenly.
- The corporate minimum tax is never computed, and the base erosion tax is only named.
- A corporation that may not rely on last year gets no estimated payments, only the reason.
- Federal deposits through EFTPS must be started the evening before (Pub. 15, section 11). The calendar shows returns, not deposits, and does not say this.
- Disaster extensions are not known.

---

# Third step, on the same day

After review 005 (`research/reviews/005-business-layer.md`) and the first mutation row of `research/theorem-checks/round-02.md`. The step repairs findings 1, 3 and 5, and finding 2 for the sale and the property purchase. Finding 4 (demo) and
finding 6 (questionnaire) belong to other people.

## Amounts that changed

| Case | Before | Now |
|---|---|---|
| Land in the City of Miami worth $300,000 for the schools and $200,000 for all other taxes, one year | could not be entered; $3,990.88 with the lower value, $5,986.32 with the higher | $4,653.18, the reviewer's amount |
| Corporation with 50 employees, no health coverage offered, nothing said about subsidized plans | $66,800.04 in the total | no amount, and a sentence that names the missing fact |
| The same, 12 months with a subsidized employee, average of 50 last year | $66,800.04 | $66,800.04 |
| The same, average of 49 last year | $66,800.04 | $0 |
| Meal for $100 in Bal Harbour, in a place without a state licence | $9.00 | a question first; with the answer "no", $7.00 |
| Room for $200 in Miami Beach that is not in a hotel, motel, apartment or rooming house | $28.00 | a question first; with "no", $20.00 |
| Room for $100 let to a full-time student | $13.00 | a question first; with "yes", no amount but the reason |
| Business year 2027 | the amounts and dates of 2026 | refused |
| `0201 Miami Beach` as the place of a property | refused, although the county's chart prints exactly this code | the bill of that row; `Miami Beach` alone is still refused, because two rows have that name |

## Questions

A rule has conditions: facts that it cannot see. They used to end at the page of the single rule. A plan that called the rule answered without them.

`Questions.lean` now has 16 questions for the sale and 7 for the purchase. Each has the passage behind it. An answer is no, yes or not stated. There are two kinds.

- **A yes puts the case outside the calculator** (a lease of more than six months, a token price in a deed). The plan then has no answer. The API and the portal show the reason.
- **The answer switches one line** (a state licence in Bal Harbour or Surfside; a restaurant, bar or nightclub in Miami Beach; a hotel, motel or apartment house). Both answers are fine. "Not stated" is refused.

A question is asked only when it matters. A jacket for $80 raises two, a machine for $7,000 four.

What is proved, and what each part guards against:

- `sale_asks_first`, `closing_asks_first`: whatever the inputs, an answer of the plan means that every question that mattered was answered in a way that allows it. When a question matters is written in a table of its own (`saleAsks`,
  `closingAsks`), not read from the plan.
- `sale_has_exactly_the_lawful_taxes`: now for every answer to the three switching questions too.
- `Asked.lean` compares the conditions of all called rules with the questions, by their quotes. `make generate` stops when a rule gets a new condition that nobody asks about. An entry must be a question, an input, or an item in the short list
  of conditions that are only shown, with a reason.

Several questions join conditions that a person can answer together ("Is the guest a student, a soldier or somebody who lives there?"). If the answer is yes, the reason does not say which of the parts was meant.

## Lines that must be there

The mutation test of round 2 removed a tax line from a plan and changed the totals with it. All theorems still held: they spoke about the lines that were there.

`Duties.lean` is a second list, written from the law and without looking at the plan: which rule, for which government, borne by whom, on which amount, and when. `duties_are_the_law` compares it with six plans in both directions: every duty
has its line under the same conditions, and no tax line is without a duty. The sale has had such a table since the first step (`lawful`, in `sale_has_exactly_the_lawful_taxes`). `missing_line_is_noticed` runs the check on a copy of the
business year without the convention development tax and shows that it fails. That is the reviewer's mutation, as a theorem.

The limit is the author. The same person wrote the plans and the list, on the same day. A tax that this person does not know is missing in both.

## Year, totals, unknown members

- `year` is part of `YearInput` and `PropertyBillInput` and of both answers. The plan refuses every year but 2026.
- The totals of money collected carry the mark of an estimate when a line in them is one.
- The four inputs of package `tax` refuse JSON with a member that they do not know. The framework of the server ignores such members, so the check is in `UnmarshalJSON`.
- Go and JSON are equally strict: nobody gets a silent year or a silent school value. The demo states both.

## Form 944

`employer_year` said that a year is four quarterly returns, for every employer. A small employer that the IRS has told to file Form 944 files one return for the year. Its tax is rounded once, not four times. On $1,000.25 a quarter the four
returns give $248.08 of Social Security and the one return $248.06. The theorem now says that it is about employers that file Form 941, the two federal rules have this as a condition, and the answers for a year name it as an assumption.
Nobody is asked, because the difference is at most two cents.

## Equal employees

`equal_employees` said that n equal employees owe exactly n times the tax of one when that tax is a whole number of cents. It was proved for Social Security only, and it cited a Florida form that is not in it (round 3 of the theorem checks).
It is true for Medicare and for FUTA at 0.6% too, so the statement was extended to these. The Florida citation is gone.

## A theorem that excluded nothing

`no_estimate_added_up` said that a step never reads an estimate of a shorter period. The defect that started this work was a total over rows, and the marks take totals over rows as settled. So the theorem was true of `addsPaychecks` too, the
plan with exactly that defect (round 4 of the theorem checks). The protection was in the check `periodsOk`, which had no statement of its own. `only_settled_amounts_add_up` now says what the check means for rows and for steps, for every plan,
and that the two planted plans fail it. The old theorem is its second part and no longer stands alone.

## Two theorems of round 7

`paycheck_adds_up` was false. The plan had no place for an employee who claims exemption on Form W-4 (IRC 3402(n)) and withheld $154.58 instead of $76.50 from $1,000 a week. The plan now asks, and the theorem has a case for it. A year of
payroll and a business year still take income tax from everybody's pay; the business year says so.

`sale_total_is_right` accepted a new mobile home and gave $6,050 instead of $3,050. The question `otherRate` refuses it now, and the note of the theorem says so.

## Review 010

Seven of its eight cases are refused by a question: undrawn loan money, a marital home in a divorce, a boat or goods delivered in another county, a boat that a nonresident takes away, prepaid minutes, and an exempt hotel guest. The eighth, an
employer that reimburses benefits, is an open condition in the answer for a paycheck and for a year of payroll. `TestExcludedCases` has all eight.

## Form W-4

A planted swap of "credits" and "other income" in `tax/payroll.go` had passed every test. `TestEachFieldOfFormW4` now sets each field alone, for one paycheck and for a year, against an amount worked out by hand from Pub. 15-T.

## Every condition is asked, decided or open

Review 007 (finding 4) showed that a rule can get a condition after a plan was written, and the plan does not notice. `Asked.lean` now sorts the conditions of all rules that the plans call, also through other rules and through steps that are not
shown:

- **asked**: a question of the sale or the purchase, listed above. A boat for $10,000 used to give $650.00 at once. Now the sale asks where the boat is delivered or, for a boat with a trailer, registered (`elsewhere`), whether it leaves Florida
  (`boatLeaves`) and about the trailer (`trailer`);
- **decided**: an input or a sentence of the answer settles it, table 1;
- **open**: everything else, table 2. An open condition is part of the answer (`openConditions` in Go and JSON, "What we did not check" in the portal), next to the taxes that rest on it. A new condition of a rule lands here by itself. For the
  sale and the purchase it stops `make generate` instead, until somebody writes a question or a reason.

- **out of the question**: a condition can count for some choices of a rule only (`Branch`). `Asked.lean` follows each call down to the last rule and works out which arguments are the same for every input. Where the plan always passes another
  choice, the condition appears nowhere. Where the choice depends on an input, it stays.

An entry names a condition by its quote. Two rules have two conditions with the same quote: the boat tax (twice) and the food tax of Bal Harbour. There the entry must be the text, and a quote alone does not count.

The quarterly and yearly payroll rules and the tax on an invoice compute the tax of another rule, but do not call it. They had none of its conditions, so an employer that pays the state back for benefits was never mentioned in a year of payroll.
`Scope/Business.lean` now gives them the conditions of the rule whose tax they compute.

The return of a freelancer has its own list and is not part of this.

Table 1, decided:

| Plan | Passage | Decided by |
|---|---|---|
| Sale | "At the rate of 6 percent of the sales price of each item or article of tangible personal property when sold at…" | input exempt |
| Sale | "for any purpose other than for resale" | input exempt |
| Sale | "The buyer is the final customer and is not purchasing the boat for resale" | input exempt |
| Sale | "licensed by the state to sell alcoholic beverages for consumption on the premises, except for hotels and motel…" | inputs servesAlcohol, inHotel, veterans and place |
| Sale | "for 45 days commencing with its first day of business" | input opened |
| Sale | "less than 45 days as of the end of its first calendar year is exempt" | input opened |
| Sale | "the establishment must cease or begin collection of the tax effective the following February 1, in accordance …" | the text of input revenueLastYear |
| Sale | "restaurants, coffee shops, snack bars, wet bars, night clubs, banquet halls, catering or room services" | input inHotel |
| Closing | "The loan is a recorded lien for a Florida real estate purchase or transfer, or domestic financing without fore…" | the loan is secured by the property that changes hands |
| Closing | "This is not an interest-free alarm system obligation of $3,500 or less given to the contractor" | the text of input unsecuredNote: a note for part of the price of real property |
| Closing | "mortgage, deed of trust, or other lien upon real property situated in this state" | input mortgage and question elsewhere |
| Closing | "the transferor’s United States taxpayer identification number and that the transferor is not a foreign person" | input foreignSeller: a buyer who says yes knows that such a statement is false |
| PropertyBill | "against all appropriately located property" | input area |
| EstimatedTax | "Clause (ii) shall not apply if the preceding taxable year was not a taxable year of 12 months, or the corporat…" | input lastYearCounts and the refusal of a year without tax |
| EstimatedTax | "clause (ii) of paragraph (1)(B) shall not apply in the case of a large corporation" | the input about large corporations |
| EstimatedTax | "on the basis of the facts shown on the return for, and the law applicable to, the preceding taxable year" | input lastYearCounts |
| BusinessYear | "Federal Income Tax Withholding Methods For use in 2026" | input year |
| BusinessYear | "$184,500 for remuneration paid in 2026" | input year |
| BusinessYear | "self-employment income earned in tax years beginning in 2026" | input year |
| BusinessYear | "SECTION 4. 2026 ADJUSTED ITEMS .01 Tax Rate Tables. For taxable years beginning in 2026" | input year |
| BusinessYear | "employed an average of at least 50 full-time employees on business days during the preceding calendar year" | input averageLastYear |
| BusinessYear | "has been certified to the employer under section 1411 of the Patient Protection and Affordable Care Act" | input subsidyMonths |
| BusinessYear | "all but five percent (or, if greater, five) of its full-time employees" | input offersCoverage |
| BusinessYear | "not in existence on any business day in the prior calendar year" | the text of input averageLastYear |
| BusinessYear | "a proportionate share of the tax shall be paid with each installment" | the plan gives the tax of the whole year, and installments change only when it is paid |
| BusinessYear | "A mobile home that is not taxed as real property shall have a current license plate properly affixed" | the text of input equipment |
| BusinessYear | "privilege of conducting business, earning or receiving income in this state" | input entity; the plan is for a business in Miami-Dade County |
| BusinessYear | "shall be the greater of the tax determined under subsection (2)" | input minimumTaxGroup |
| BusinessYear | "In the case of a taxpayer other than a corporation" | input entity |
| BusinessYear | "individual who does not elect to itemize" | the sentence simpleReturn |
| BusinessYear | "The person is not a nonresident alien, an estate or a trust, and the return covers a full year" | the condition of OwnerTaxableIncome that says the same about the owner |
| BusinessYear | "(A) is not a capital gain dividend, as defined in section 857(b)(3)" | the plan has no such dividends: the owner's other income is ordinary income |
| BusinessYear | "normally sold in bulk or are items that, when assembled, comprise a working unit or part of a working unit" | the surtax is on the whole amount, and the sentence salesOnTotal says so |
| BusinessYear | "However, charges for prepaid calling arrangements, as defined in s. 212.05(1)(e)1.a., shall be subject to the …" | the surtax is on the whole amount |
| BusinessYear | "first $5,000 of the lease or rental payment when the lease or rental payment is due" | the surtax is on the whole amount, and the sentence salesOnTotal says so |
| BusinessYear | "against all appropriately located property" | input area |
| BusinessYear | "taxpayers doing business within and without this state" | input multiState and the sentence onlyFlorida |
| BusinessYear | "conducting business, earning or receiving income in this state, or being a resident or citizen of this state" | input entity; the plan is for a business in Miami-Dade County |
| BusinessYear | "the greater of the tax determined under subsection (2)" | input minimumTaxGroup |
| BusinessYear | "Employers notified of their qualification for the Employers' Annual Federal Tax Program (Form 944) are require…" | the sentence quarterlyForms |
| BusinessYear | "licensed by the state to sell alcoholic beverages for consumption on the premises, except for hotels and motel…" | inputs servesAlcohol, inHotel, veterans and place |
| BusinessYear | "for 45 days commencing with its first day of business" | input opened |
| BusinessYear | "less than 45 days as of the end of its first calendar year is exempt" | input opened |
| BusinessYear | "the establishment must cease or begin collection of the tax effective the following February 1, in accordance …" | the sentence oneStatus |
| BusinessYear | "restaurants, coffee shops, snack bars, wet bars, night clubs, banquet halls, catering or room services" | input inHotel |

Table 2, open:

| Plan | Condition | Passage | Lines |
|---|---|---|---|
| Paycheck | The wages are paid in 2026 | IRS Pub. 15-T (2026) | `FederalIncomeTaxWithheld` |
| Paycheck | The Form W-4 answers are the ones in force: those of the employee's last valid form, those the IRS ordered in a letter, or, for an employee hired since 2020 who gave no form, single and nothing else | IRS Pub. 15-T (2026) | `FederalIncomeTaxWithheld` |
| Paycheck | The employee is a U.S. citizen or resident, or a student or business apprentice from India; for any other nonresident alien, the wages entered already include the extra amount of Pub. 15-T | IRS Pub. 15-T (2026), Withholding Adjustment for Nonresident Alien Employees | `FederalIncomeTaxWithheld` |
| Paycheck | The employee is paid at regular intervals, such as every week or every month, and this payment is for one such period | IRC 3402(b)(1), (2) | `FederalIncomeTaxWithheld` |
| Paycheck | None of the wages entered are retirement contributions made before tax, health premiums under a cafeteria plan, or cash tips of less than $20 a month | IRC 3401(a) | `FederalIncomeTaxWithheld` |
| Paycheck | The wages are paid in 2026. The limit of $184,500 holds for that year only | Social Security Administration notice for 2026 | `SocialSecurityEmployee`, `SocialSecurityEmployer` |
| Paycheck | The worker is not the owner's child under 18, a student working for the school, a minister, someone who pays into another country's social security under an agreement, or in another group that section 3121(b) leaves out | IRC 3121(b) | `SocialSecurityEmployee`, `MedicareEmployee`, `AdditionalMedicareWithheld`, `SocialSecurityEmployer`, `MedicareEmployer` |
| Paycheck | None of the wages entered are health premiums under a cafeteria plan, cash tips of less than $20 a month, or other pay that section 3121(a) leaves out | IRC 3121(a)(5)(G), (a)(12) and the other exclusions of 3121(a) | `SocialSecurityEmployee`, `MedicareEmployee`, `AdditionalMedicareWithheld`, `SocialSecurityEmployer`, `MedicareEmployer` |
| Paycheck | If the wages include tips, the employee reported them in writing, and the employer holds enough of the employee's other pay to take the tax from it | IRC 3102(c)(1) | `SocialSecurityEmployee`, `MedicareEmployee`, `AdditionalMedicareWithheld` |
| Paycheck | The employer paid wages of $1,500 or more in some quarter of this or last year, or had an employee in 20 different weeks of one of these years (farms and households have other tests) | IRC 3306(a) | `FutaTax` |
| Paycheck | The worker is not the owner's spouse, parent or child under 21, and the employer is not a charity or a government | IRC 3306(c)(5), (8) | `FutaTax` |
| Paycheck | State unemployment tax is due on these same wages and will be paid in full by the due date of Form 940, so that the full credit is allowed | IRC 3302(a)(3) | `FutaTax` |
| Paycheck | If the employer is an individual, this worker is neither their spouse, parent or stepparent, nor their child or stepchild under 21 | Fla. Stat. § 443.1216(13)(d) | `FloridaReemploymentTax` |
| Paycheck | The pay record does not show commission-only work for a private business as an insurance agent or solicitor, real estate agent or salesperson, or barber | Fla. Stat. § 443.1216(13)(m)–(r) | `FloridaReemploymentTax` |
| Paycheck | The worker is not a nonresident alien doing the work specified by an F or J visa | Fla. Stat. § 443.1216(13)(v) | `FloridaReemploymentTax` |
| Paycheck | Florida Revenue opened a reemployment account for this employer, or its ordinary business payroll reached $1,500 in a quarter or employed someone in 20 weeks this year | Florida Revenue, Reemployment Tax | `FloridaReemploymentTax` |
| Paycheck | The employer did not elect to reimburse benefit payments directly | Florida Revenue, Reemployment Tax | `FloridaReemploymentTax` |
| Sale | My local return instructions or notice for this period still show 4% on rooms. The archive was checked through December 22, 2026, including the October budget change | City of Miami Beach, File/Pay Resort Tax (read December 2026) | `MiamiBeachResortTaxRooms` |
| Sale | The receipt is for the village’s fiscal 2027 fee schedule, October 1, 2026 through September 30, 2027 (checked December 22, 2026) | Bal Harbour FY 2027, section 18-29 | `BalHarbourResortTaxRooms` |
| Sale | My local return instructions or notice for this period still show 4% on rooms. The archive was checked through December 22, 2026, including the October budget change | Surfside Town Code s. 70-109(a) | `SurfsideResortTaxRooms` |
| Sale | I need the tax on the whole rental. Any installments will carry proportionate shares of that tax | Surfside Town Code s. 70-109(c) | `SurfsideResortTaxRooms` |
| Sale | My local return instructions or notice for this period still show 2% on food and drinks. The archive was checked through December 22, 2026, including the October budget change | City of Miami Beach, File/Pay Resort Tax (read December 2026) | `MiamiBeachResortTaxFood` |
| Sale | The receipt is for the village’s fiscal 2027 fee schedule, October 1, 2026 through September 30, 2027 (checked December 22, 2026) | Bal Harbour FY 2027, section 18-29 | `BalHarbourResortTaxFood` |
| Sale | My local return instructions or notice for this period still show 2% on food and drinks. The archive was checked through December 22, 2026, including the October budget change | Surfside Town Code s. 70-109(a) | `SurfsideResortTaxFood` |
| Sale | I included takeout alcohol under the wording of the tax levy | Surfside Town Code s. 70-109(b) | `SurfsideResortTaxFood` |
| Closing | This transfer predates the October 1, 2031 surtax repeal | s. 125.0167, Fla. Stat | `MiamiDadeDeedSurtax` |
| PayrollYear | The employee has not claimed to be exempt from income tax withholding for this year | IRC 3402(n) | `YearIncomeTaxWithheld` |
| PayrollYear | The wages are paid in 2026 | IRS Pub. 15-T (2026) | `YearIncomeTaxWithheld` |
| PayrollYear | The Form W-4 answers are the ones in force: those of the employee's last valid form, those the IRS ordered in a letter, or, for an employee hired since 2020 who gave no form, single and nothing else | IRS Pub. 15-T (2026) | `YearIncomeTaxWithheld` |
| PayrollYear | The employee is a U.S. citizen or resident, or a student or business apprentice from India; for any other nonresident alien, the wages entered already include the extra amount of Pub. 15-T | IRS Pub. 15-T (2026), Withholding Adjustment for Nonresident Alien Employees | `YearIncomeTaxWithheld` |
| PayrollYear | The employee is paid at regular intervals, such as every week or every month, and this payment is for one such period | IRC 3402(b)(1), (2) | `YearIncomeTaxWithheld` |
| PayrollYear | None of the wages entered are retirement contributions made before tax, health premiums under a cafeteria plan, or cash tips of less than $20 a month | IRC 3401(a) | `YearIncomeTaxWithheld` |
| PayrollYear | The wages are paid in 2026. The limit of $184,500 holds for that year only | Social Security Administration notice for 2026 | `YearSocialSecurityWithheld`, `SocialSecurityEmployerYear` |
| PayrollYear | The worker is not the owner's child under 18, a student working for the school, a minister, someone who pays into another country's social security under an agreement, or in another group that section 3121(b) leaves out | IRC 3121(b) | `YearSocialSecurityWithheld`, `YearMedicareWithheld`, `YearAdditionalMedicareWithheld`, `SocialSecurityEmployerYear`, `MedicareEmployerYear` |
| PayrollYear | None of the wages entered are health premiums under a cafeteria plan, cash tips of less than $20 a month, or other pay that section 3121(a) leaves out | IRC 3121(a)(5)(G), (a)(12) and the other exclusions of 3121(a) | `YearSocialSecurityWithheld`, `YearMedicareWithheld`, `YearAdditionalMedicareWithheld`, `SocialSecurityEmployerYear`, `MedicareEmployerYear` |
| PayrollYear | If the wages include tips, the employee reported them in writing, and the employer holds enough of the employee's other pay to take the tax from it | IRC 3102(c)(1) | `YearSocialSecurityWithheld`, `YearMedicareWithheld`, `YearAdditionalMedicareWithheld` |
| PayrollYear | You file Form 941 every quarter. The IRS has not told you in writing to file Form 944 once a year | 26 CFR 31.6011(a)-1(a)(5)(i) | `SocialSecurityEmployerYear`, `MedicareEmployerYear` |
| PayrollYear | The employer paid wages of $1,500 or more in some quarter of this or last year, or had an employee in 20 different weeks of one of these years (farms and households have other tests) | IRC 3306(a) | `FutaTaxYear` |
| PayrollYear | The worker is not the owner's spouse, parent or child under 21, and the employer is not a charity or a government | IRC 3306(c)(5), (8) | `FutaTaxYear` |
| PayrollYear | State unemployment tax is due on these same wages and will be paid in full by the due date of Form 940, so that the full credit is allowed | IRC 3302(a)(3) | `FutaTaxYear` |
| PayrollYear | If the employer is an individual, this worker is neither their spouse, parent or stepparent, nor their child or stepchild under 21 | Fla. Stat. § 443.1216(13)(d) | `FloridaReemploymentTaxYear` |
| PayrollYear | The pay record does not show commission-only work for a private business as an insurance agent or solicitor, real estate agent or salesperson, or barber | Fla. Stat. § 443.1216(13)(m)–(r) | `FloridaReemploymentTaxYear` |
| PayrollYear | The worker is not a nonresident alien doing the work specified by an F or J visa | Fla. Stat. § 443.1216(13)(v) | `FloridaReemploymentTaxYear` |
| PayrollYear | Florida Revenue opened a reemployment account for this employer, or its ordinary business payroll reached $1,500 in a quarter or employed someone in 20 weeks this year | Florida Revenue, Reemployment Tax | `FloridaReemploymentTaxYear` |
| PayrollYear | The employer did not elect to reimburse benefit payments directly | Florida Revenue, Reemployment Tax | `FloridaReemploymentTaxYear` |
| BusinessYear | The employee has not claimed to be exempt from income tax withholding for this year | IRC 3402(n) | `YearIncomeTaxWithheld` |
| BusinessYear | The Form W-4 answers are the ones in force: those of the employee's last valid form, those the IRS ordered in a letter, or, for an employee hired since 2020 who gave no form, single and nothing else | IRS Pub. 15-T (2026) | `YearIncomeTaxWithheld` |
| BusinessYear | The employee is a U.S. citizen or resident, or a student or business apprentice from India; for any other nonresident alien, the wages entered already include the extra amount of Pub. 15-T | IRS Pub. 15-T (2026), Withholding Adjustment for Nonresident Alien Employees | `YearIncomeTaxWithheld` |
| BusinessYear | The employee is paid at regular intervals, such as every week or every month, and this payment is for one such period | IRC 3402(b)(1), (2) | `YearIncomeTaxWithheld` |
| BusinessYear | None of the wages entered are retirement contributions made before tax, health premiums under a cafeteria plan, or cash tips of less than $20 a month | IRC 3401(a) | `YearIncomeTaxWithheld` |
| BusinessYear | The worker is not the owner's child under 18, a student working for the school, a minister, someone who pays into another country's social security under an agreement, or in another group that section 3121(b) leaves out | IRC 3121(b) | `YearSocialSecurityWithheld`, `YearMedicareWithheld`, `YearAdditionalMedicareWithheld`, `SocialSecurityEmployerYear`, `MedicareEmployerYear` |
| BusinessYear | None of the wages entered are health premiums under a cafeteria plan, cash tips of less than $20 a month, or other pay that section 3121(a) leaves out | IRC 3121(a)(5)(G), (a)(12) and the other exclusions of 3121(a) | `YearSocialSecurityWithheld`, `YearMedicareWithheld`, `YearAdditionalMedicareWithheld`, `SocialSecurityEmployerYear`, `MedicareEmployerYear` |
| BusinessYear | If the wages include tips, the employee reported them in writing, and the employer holds enough of the employee's other pay to take the tax from it | IRC 3102(c)(1) | `YearSocialSecurityWithheld`, `YearMedicareWithheld`, `YearAdditionalMedicareWithheld` |
| BusinessYear | The employer paid wages of $1,500 or more in some quarter of this or last year, or had an employee in 20 different weeks of one of these years (farms and households have other tests) | IRC 3306(a) | `FutaTaxYear` |
| BusinessYear | The worker is not the owner's spouse, parent or child under 21, and the employer is not a charity or a government | IRC 3306(c)(5), (8) | `FutaTaxYear` |
| BusinessYear | State unemployment tax is due on these same wages and will be paid in full by the due date of Form 940, so that the full credit is allowed | IRC 3302(a)(3) | `FutaTaxYear` |
| BusinessYear | If the employer is an individual, this worker is neither their spouse, parent or stepparent, nor their child or stepchild under 21 | Fla. Stat. § 443.1216(13)(d) | `FloridaReemploymentTaxYear` |
| BusinessYear | The pay record does not show commission-only work for a private business as an insurance agent or solicitor, real estate agent or salesperson, or barber | Fla. Stat. § 443.1216(13)(m)–(r) | `FloridaReemploymentTaxYear` |
| BusinessYear | The worker is not a nonresident alien doing the work specified by an F or J visa | Fla. Stat. § 443.1216(13)(v) | `FloridaReemploymentTaxYear` |
| BusinessYear | Florida Revenue opened a reemployment account for this employer, or its ordinary business payroll reached $1,500 in a quarter or employed someone in 20 weeks this year | Florida Revenue, Reemployment Tax | `FloridaReemploymentTaxYear` |
| BusinessYear | The employer did not elect to reimburse benefit payments directly | Florida Revenue, Reemployment Tax | `FloridaReemploymentTaxYear` |
| BusinessYear | The numbers include the employees of every company under common control and of a business taken over, if there are any | IRC 4980H(c)(2)(C) | `AcaPaymentNoCoverageYear` |
| BusinessYear | None of the people counted is a sole owner, a partner, an owner of more than 2% of an S corporation, a leased worker, or, in the months counted, covered by military or veterans health insurance | 26 CFR 54.4980H-1(a)(15); IRC 4980H(c)(2)(F) | `AcaPaymentNoCoverageYear` |
| BusinessYear | The hours include paid leave, include no work outside the United States, and full time was counted from 30 hours a week or 130 hours a month | 26 CFR 54.4980H-1(a)(24) | `AcaPaymentNoCoverageYear` |
| BusinessYear | The employer is not one of several companies under common control | 26 CFR 54.4980H-4(e) | `AcaPaymentNoCoverageYear` |
| BusinessYear | None of the employees counted is in a waiting period for coverage, such as the first three months after being hired | 26 CFR 54.4980H-4(a) | `AcaPaymentNoCoverageYear` |
| BusinessYear | The sales record is for a general-rate retail sale, outside electricity, new mobile homes and coin-operated amusement machines | Fla. Stat. § 212.05(1)(a)1.a | `MiamiDadeSalesTaxInvoiceCountyPart` |
| BusinessYear | The delivery receipt or service record shows Miami-Dade, or for a vehicle the buyer’s home address on title or registration is in Miami-Dade | s. 212.054(3), Fla. Stat | `MiamiDadeSalesTaxInvoiceCountyPart` |
| BusinessYear | The buyer is not claiming a mileage share for interstate vessel, rail or motor carrier purchases | s. 212.054(2)(b)4., Fla. Stat | `MiamiDadeSalesTaxInvoiceCountyPart` |
| BusinessYear | The guest is not a full-time college student or on active duty in the military | s. 212.03(7)(a), Fla. Stat. (2026) | `TouristDevelopmentTax`, `ProfessionalSportsTax`, `ConventionDevelopmentTax` |
| BusinessYear | The building mainly serves guests who stay for a short time, and is not meant as a permanent home for its tenants | s. 212.03(7)(a), (c), Fla. Stat. (2026) | `TouristDevelopmentTax`, `ProfessionalSportsTax`, `ConventionDevelopmentTax` |
| BusinessYear | The guest has no written lease for more than 6 months and has not already lived there, and paid the tax, for 6 months | s. 212.03(4), Fla. Stat. (2026) | `TouristDevelopmentTax`, `ProfessionalSportsTax`, `ConventionDevelopmentTax` |
| BusinessYear | Any timeshare charge is for a license or rental, not buying a property interest or staying as its owner | s. 125.0104(3), Fla. Stat | `TouristDevelopmentTax`, `ProfessionalSportsTax` |
| BusinessYear | The operator is neither a migrant labor camp nor a public housing authority | F.A.C. 12A-1.061(2)(a) | `TouristDevelopmentTax`, `ProfessionalSportsTax`, `ConventionDevelopmentTax` |
| BusinessYear | The guest file shows no documented official stay paid directly by government or billed directly to and paid by a charity or other organization with a Florida exemption certificate. This includes actual room costs reimbursed to federal employees, but excludes personal stays and personal payments later reimbursed by other employers | F.A.C. 12A-1.061(15) | `TouristDevelopmentTax`, `ProfessionalSportsTax`, `ConventionDevelopmentTax` |
| BusinessYear | For a changing room block, only nights above the lowest number continuously rented for over six months are in this amount | F.A.C. 12A-1.061(16)(b)1.a | `TouristDevelopmentTax`, `ProfessionalSportsTax`, `ConventionDevelopmentTax` |
| BusinessYear | Any timeshare charge is for a license or rental, not buying a property interest or staying as its owner | s. 212.0305(3), Fla. Stat | `ConventionDevelopmentTax` |
| BusinessYear | My local return instructions or notice for this period still show 4% on rooms. The archive was checked through December 22, 2026, including the October budget change | City of Miami Beach, File/Pay Resort Tax (read December 2026) | `MiamiBeachResortTaxRooms` |
| BusinessYear | The room is outside a hospital | Miami Beach resort tax guide | `MiamiBeachResortTaxRooms` |
| BusinessYear | The room is not a permanent home or under an unbroken lease longer than six months | Miami Beach resort tax guide | `MiamiBeachResortTaxRooms` |
| BusinessYear | No federal, state or city government or agency is buying directly | Miami Beach resort tax guide | `MiamiBeachResortTaxRooms`, `MiamiBeachResortTaxFood` |
| BusinessYear | No religious, educational or charitable nonprofit is buying for its customary nonprofit work | Miami Beach resort tax guide | `MiamiBeachResortTaxRooms`, `MiamiBeachResortTaxFood` |
| BusinessYear | This is a Miami Beach hotel, motel, rooming house or apartment house | Miami Beach, File/Pay Resort Tax | `MiamiBeachResortTaxRooms` |
| BusinessYear | The receipt is for the village’s fiscal 2027 fee schedule, October 1, 2026 through September 30, 2027 (checked December 22, 2026) | Bal Harbour FY 2027, section 18-29 | `BalHarbourResortTaxRooms` |
| BusinessYear | The written lease does not run longer than six consecutive months | Bal Harbour resort tax packet, item 4 | `BalHarbourResortTaxRooms` |
| BusinessYear | No federal, state or city government or agency is buying directly | Bal Harbour resort tax packet, item 4 | `BalHarbourResortTaxRooms`, `BalHarbourResortTaxFood` |
| BusinessYear | No religious, educational or charitable nonprofit is buying for its customary nonprofit work | Bal Harbour resort tax packet, item 4 | `BalHarbourResortTaxRooms`, `BalHarbourResortTaxFood` |
| BusinessYear | The accommodation is in a Bal Harbour hotel, motel or apartment house | Bal Harbour resort tax packet (2023) | `BalHarbourResortTaxRooms` |
| BusinessYear | My local return instructions or notice for this period still show 4% on rooms. The archive was checked through December 22, 2026, including the October budget change | Surfside Town Code s. 70-109(a) | `SurfsideResortTaxRooms` |
| BusinessYear | The written lease does not run longer than six consecutive months | Surfside Code §70-110 | `SurfsideResortTaxRooms` |
| BusinessYear | No federal, state or town government or agency is buying directly | Surfside Code §70-110 | `SurfsideResortTaxRooms`, `SurfsideResortTaxFood` |
| BusinessYear | No religious, educational or charitable nonprofit is buying for its customary nonprofit work | Surfside Code §70-110 | `SurfsideResortTaxRooms`, `SurfsideResortTaxFood` |
| BusinessYear | The room is in a Surfside hotel, motel or apartment house | Surfside Town Code s. 70-109(b) | `SurfsideResortTaxRooms` |
| BusinessYear | The food or drink is not alcohol sold by the package to be drunk elsewhere | s. 212.0306(1)(b), Fla. Stat. (2026) | `HomelessTaxOnSale` |
| BusinessYear | My local return instructions or notice for this period still show 2% on food and drinks. The archive was checked through December 22, 2026, including the October budget change | City of Miami Beach, File/Pay Resort Tax (read December 2026) | `MiamiBeachResortTaxFood` |
| BusinessYear | This is neither a hospital meal nor a school lunch for students or teachers | Miami Beach resort tax guide | `MiamiBeachResortTaxFood` |
| BusinessYear | The sale took place in a Miami Beach restaurant, bar or nightclub | Miami Beach, File/Pay Resort Tax | `MiamiBeachResortTaxFood` |
| BusinessYear | The law requires this place of business to have a license from the Florida Department of Business and Professional Regulation | Bal Harbour Village Code s. 18-29; Village schedule of fees, fiscal year 2027 | `BalHarbourResortTaxFood` |
| BusinessYear | The receipt is for the village’s fiscal 2027 fee schedule, October 1, 2026 through September 30, 2027 (checked December 22, 2026) | Bal Harbour FY 2027, section 18-29 | `BalHarbourResortTaxFood` |
| BusinessYear | The sale includes neither takeout alcohol nor home meals under $10 on a regular delivery contract | Bal Harbour resort tax packet, item 4 | `BalHarbourResortTaxFood` |
| BusinessYear | My local return instructions or notice for this period still show 2% on food and drinks. The archive was checked through December 22, 2026, including the October budget change | Surfside Town Code s. 70-109(a) | `SurfsideResortTaxFood` |
| BusinessYear | The Surfside outlet holds a state restaurant or beverage license | Surfside Town Code s. 70-109(b) | `SurfsideResortTaxFood` |
| BusinessYear | I included takeout alcohol under the wording of the tax levy | Surfside Town Code s. 70-109(b) | `SurfsideResortTaxFood` |
| BusinessYear | The return (Form DR-405) is filed on time, or the property appraiser needs no return this year because the last one stayed within the exemption | s. 196.183, Fla. Stat. (2026) | `PropertyTaxSchools2026`, `PropertyTaxCounty2026`, `PropertyTaxCity2026`, `PropertyTaxRegional2026` |
| BusinessYear | The value covers one site where the owner does business. Machines placed at many sites, and railroad property, get one exemption for the whole county | s. 196.183, Fla. Stat. (2026) | `PropertyTaxSchools2026`, `PropertyTaxCounty2026`, `PropertyTaxCity2026`, `PropertyTaxRegional2026` |
| BusinessYear | The corporation is not an insurer or transport company and has no approval for a sales-only fraction or another special method | ss. 220.15(1), 220.151 to 220.153, Fla. Stat. (2026) | `FloridaCorporateIncomeTax`, `FederalCorporateTaxAfterFlorida` |
| BusinessYear | The corporation itself owes the Florida tax, and every Florida tax deducted this year was paid this year, or accrued this year under its method of accounting | 26 CFR 1.461-4(g)(6); IRC 164(a) | `FederalCorporateTaxAfterFlorida` |
| BusinessYear | Income is federal taxable income before any deduction for state income tax, and Florida asks for no other adjustment, such as for depreciation | s. 220.13(1), Fla. Stat. (2026) | `FederalCorporateTaxAfterFlorida` |
| BusinessYear | The owner is a U.S. citizen or resident, or an agreement between the United States and another country puts the owner under U.S. Social Security | IRC 1402(b) | `SelfEmploymentTax`, `AdditionalMedicareLiability` |
| BusinessYear | The owner does not pay into the social security of another country instead of the U.S. one under an agreement between the two countries | IRC 1401(c) | `SelfEmploymentTax`, `AdditionalMedicareLiability` |
| BusinessYear | The owner has no approved exemption as a minister, member of a religious order, Christian Science practitioner or member of a religious group opposed to insurance | IRC 1402(e), (g) | `SelfEmploymentTax`, `AdditionalMedicareLiability` |
| BusinessYear | None of the income is an employee's pay from a church that chose not to pay Social Security tax; such pay is taxed from $100 on | IRC 1402(j) | `SelfEmploymentTax`, `AdditionalMedicareLiability` |
| BusinessYear | The profit is the owner's own share from all businesses together, and none of it is rent from real estate, interest, dividends or gain from selling property | IRC 1402(a) | `SelfEmploymentTax`, `AdditionalMedicareLiability` |
| BusinessYear | The owner does not use an optional method, which lets farmers and others with small profits report a share of gross income instead | IRC 1402(a), last sentences | `SelfEmploymentTax`, `AdditionalMedicareLiability` |
| BusinessYear | Taxable income is $100,000 or more, or an estimate is enough. Below $100,000 a return must use the IRS Tax Table, which can differ by a few dollars | IRC 3(a) | `IndividualIncomeTax` |
| BusinessYear | The owner is not a nonresident alien, and the return covers a full year | IRC 63(c)(6)(B), (C) | `IndividualIncomeTax` |
| BusinessYear | The losses entered are only those that the passive loss rules allow this year | IRC 461(l)(6) | `IndividualIncomeTax` |
| BusinessYear | The amounts entered include no pay as an employee, no losses of earlier years, no business income deduction and no losses on capital assets | IRC 461(l)(3)(A), (B) | `IndividualIncomeTax` |
| BusinessYear | The owner has one qualified business, or groups several as one, and carries no business loss over from earlier years | IRC 199A(b)(1), (c)(2) | `IndividualIncomeTax` |
| BusinessYear | The business did not sell through a farm cooperative that passes on payments to its members | IRC 199A(b)(7) | `IndividualIncomeTax` |
| BusinessYear | Any wages entered were reported on Forms W-2 no later than 60 days after their due date, and any property entered was still held and in use at the end of the year | IRC 199A(b)(4)(C), (b)(6)(A) | `IndividualIncomeTax` |
| BusinessYear | The profit comes from a business in the United States (Puerto Rico counts if all its income is taxed on this return) and is counted in this year's taxable income | IRC 199A(c)(3)(A), (f)(1)(C) | `IndividualIncomeTax` |
| EstimatedTax | The corporation does business, has income or is organized in Florida, and files a corporate income tax return | s. 220.11(1), Fla. Stat. (2026) | `FloridaInstallmentFromLastYear` |
| EstimatedTax | The federal corporate return shows no alternative minimum tax | s. 220.11(4), Fla. Stat. (2026) | `FloridaInstallmentFromLastYear` |

Most of the open ones are in the business year. It asks for the year's *taxable* sales, so the user has already left out exempt guests and customers, or has not thought of them. To ask all questions of a sale for a whole year of sales would not
help: some sales have the answer yes and some no. The city's own taxes are different. Whether the place is one that the city taxes has one answer for the year, and it should become an input of the year.

## After the merge with repair C

- The federal repair gave its rules many conditions, so the open conditions of the business year rose from 41 to 77, of a payroll year from 3 to 19 and of a paycheck from 2 to 17. The laws did not change; the list is longer because more is written down. Conditions that an input decides (the year, the wages of a former owner, the average number of employees last year, the legal form) are in `yearSettled` and are not shown.
- The page used to show one long list. Now every fact stands under the names of the taxes that it can change, with their amounts. `openGroups` in `web/ui/lines.go` does this from the rules that `kernel.OpenConditions` names for each fact.
- The yearly plans have no input for an employee who claims on Form W-4 to be exempt. `YearIncomeTaxWithheld` has this now as a condition of its own, so it stands in the answer of the API and on the page beside "Federal income tax withheld". The plan for one paycheck asks.
- The purchase has a new question about a foreign seller: a letter of the IRS that allows a smaller amount, or a notice that the gain is not taxed now (IRC 1445(b)(4); 26 CFR 1.1445-2(d)(2)).
- The question about health coverage named 95% only. The law allows the greater of 5% and five employees without an offer (26 CFR 54.4980H-4(a)), so an employer with 60 full-time employees and four without an offer was told that a payment is due. The wording is corrected.
- One gap of the ledger for IRC 3306 is closed by an input that this branch already had: the wages of a former owner count against the $7,000.
- The second order of repair F gave the taxes on a boat, a room, a deed, a mortgage and a note new conditions. The questions of the sale and the purchase cover them now; `specialLoan` is new.

### Left open at the end of the project

- No test reads the kernel and compares every condition of every rule behind a plan with the questions, the inputs and the list shown. For the sale and the purchase `questionProblems` stops `make generate`. For the other plans a condition without an
  entry is shown by construction, and nothing else checks this.
- The yearly plans have no input for a claim to be exempt on Form W-4, for contributions before tax other than a 401(k), for the old Form W-4, for nonresident employees, for the owner's children, for tips, or for an employer below the FUTA tests. These
  facts are only shown (review 013, list A). The plan for one paycheck asks for the claim and for the 401(k) and shows the others.
- The business year does not ask whether a spouse itemizes, whether the owner takes part in the business, how old the owner is or whether they are a dependent. It assumes the ordinary answers. The sentence `simpleReturn` in the answer says that the
  owner takes part and uses the standard deduction; it does not say that no spouse itemizes or that nobody is 65 or older.
- Theorem round 08: `sale_has_exactly_the_lawful_taxes` says too much. The plan does ask whether the seller is a veterans' organization, and then the 1% tax is not due, but the table of the theorem still lists the line. The $1 fee on a new tire
  (s. 403.718(1), Fla. Stat.) is neither asked nor named. Until it is repaired, the theorem must not be shown as an example.
