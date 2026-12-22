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
