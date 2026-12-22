# Review 005 — Business plans and rule conditions

Reviewed 2026-12-22 at `adb6830`. I read the repository instructions, reviews 001–004 and their answers, and the same-day devlog from noon on. The numbers below are for the review snapshot. Dollar figures are marked with a dollar sign. RPC requests and outputs use cents.

## Findings, most serious first

### 1. A business year turns an unanswered ACA condition into a $66,800.04 charge

`proofs/TaxKernel/Business/Plans.lean:306,323–330`, `Payroll.lean:154–158,472–476` in the same directory, `tax/types.go:100–103`, and `web/ui/year_form.go:220–223,282`. The plan takes this year's total payroll headcount and a Boolean for affordable coverage. It invents twelve payable months if that Boolean is false and the headcount is at least 50. It asks neither which months had a certified subsidized enrollee nor whether there were any. It uses the current headcount as last year's and uses payroll rows as full-time counts. The note says a subsidized enrollee is needed. The amount enters the business total anyway, with no estimate mark. The statute applies the triggering facts month by month and generally tests employer size on the preceding year. See 26 USC §4980H(a), (c)(1)–(2), `law/federal/usc/sections/s4980H.txt:2–34`.

Ran `go test ./server -run '^TestReview005$' -v` using the real POST route and the helper in `server/server_test.go:20–52`.

```json
{"entity":"c_corporation","payroll":[{"employees":50,"annualWages":1000000,"frequency":4,"reemploymentRate":2700}]}
```

POST to `/_fw/rpc/tax.year` returns HTTP 200, the coverage line at 6,680,004 and a business total of 11,660,004. In the same established employer with no employee certified for a subsidy in any month, the coverage charge is zero, even when no coverage was offered. The other amounts total 4,980,000. Adding `"offersCoverage":true` produces that total, but answers a different legal question. The portal checkbox has the same two states. `acaYear_correct` proves the 50 cutoff and twelve times the 2026 monthly formula for the encoded headcount model. It proves nothing about certified enrollment. Make the amount a conditional exposure or give the plan the facts needed to compute payable months and distinguish no offer from inadequate coverage.

### 2. A rule condition is exported as prose and bypassed at every business amount entry point

`proofs/TaxKernel/Rule.lean:34–42,56–73` makes a condition four strings. Neither `run` nor a nested `app` carries an answer or a predicate. `Business/Plans.lean:98–115,120–138` has executable step conditions on numeric inputs. Those tests are separate from the rule's conditions. For example, the Bal Harbour food step tests the zone but omits the DBPR licensing condition present on `BalHarbourResortTaxFood` (`proofs/TaxKernel/MiamiDade/Local.lean:411–414`, `law/miami-dade/pubs/balharbour-fees-fy2027.txt:168–177`). Review 003 had already found the licensing and lodging requirements at the individual rules. This finding is that the declared repairs still fail through the new integration.

| Entry point | What I ran or inspected |
|---|---|
| Rule RPC | POST `{"rule":"TouristDevelopmentTax","args":[10000,0]}` to `/_fw/rpc/rules.eval`. HTTP 200, `{"value":200,"unit":"cents"}`. Add `"conditions":[false]`, and the response is identical. `rules.explain` returns three conditions including the student/active-duty condition. There is no answers field in `api/api.go:58–68`, and `server/server.go:105–120` returns the numeric evaluation directly. |
| Business RPC | POST `{"kind":"food","price":10000,"place":"Bal Harbour"}` to `/_fw/rpc/tax.sale`. HTTP 200, $6 state, $1 county surtax and $2 village resort tax, with no condition on any returned line. For otherwise taxable food sold by a business outside the DBPR license requirement, the first two amounts stand and the $2 is inapplicable. In Miami, `{"kind":"room","price":10000,"place":"Miami","conditions":[false]}` gives $13, including $2 tourist development, $1 sports and $3 convention. `"exempt":true` instead zeroes the entire sale. Omitting the city on a taxable room correctly gives 422. |
| Go | Ran the same Bal Harbour case through `tax.ComputeSale`. `kernel/kernel.go:47–58` documents and implements condition-free `Rule.Eval`. The direct generated functions likewise return the value or a numeric-input error. `kernel/plan.go:66–74` resolves the rule's citation but drops its conditions, and `tax/tax.go:57–79,106–112` has no field for them. Inputs of type `bool` cannot distinguish a missing answer from an explicit no. |
| Portal | `go test ./web/ui -run 'TestRulePages\|TestConditions\|TestReview005Sale' -v`. The existing rule-page tests passed, including changing an answer from yes to no after an amount was shown. In a separate GET of `/rules/TouristDevelopmentTax`, the visible text asked for answers, but the HTML seed already contained `"example":{"in":{"rule":"TouristDevelopmentTax","args":[100000,0]},"out":{"value":2000,"unit":"cents"}}`. The loader evaluates the example before the display guard (`web/ui/rules.go:86–100,153–166`). For the business path I mounted `saleView` with the provider installed by the app, using the actual Bal Harbour `ComputeSale` result. It rendered “Add $9.00 of tax” without the licensing question. The submit path and controls in `web/ui/sale.go:29–78` have no license answer. The optional “Why this number?” panel fetches and displays condition prose after the amount and replays the unguarded RPC (`web/ui/why.go:48–57,119–135,172–182`). |
| Demo | In `demo/engine`, `newCompany(t).ordersTax(0, 10000)` returned 700 cents through `MiamiDadeSalesTax` without reading its recorded general-rate condition. The invented furniture sale satisfies that condition by the scenario description. The engine response carries no condition or answer, even in its explanation drawer. See `demo/engine/ask.go:34–65`, `demo/engine/company.go:351–353`, `demo/ui/why.go:71–114`. |

The expected distinction is between a formula value under stated assumptions and a liability. A quote check verifies that words exist in the archive. A proof about a typed step does not establish the truth of those words for a caller. Give each result the relevant conditions and their state, including applicable conditions reached through nested rules. For an unknown fact, show a conditional calculation or defer the amount. A false condition may require a different rule, as opposed to exempting the entire transaction.

### 3. The property plan makes a real commercial bill impossible to enter

`proofs/TaxKernel/Business/Plans.lean:165–180,314–316,343–351`, `Business/Cases.lean:218–238`, `tax/sale.go:36–46`, `tax/types.go:114–119`, `web/ui/year_form.go:319–327`. The low-level `PropertyTaxBill2026` already accepts different school and other values (`proofs/TaxKernel/MiamiDade/Property.lean:383–387`). The plan feeds one amount to all four lines. Section 193.1555(2)–(3), `law/florida/statutes/txt/ch193.txt:483–486`, makes the nonresidential reassessment cap applicable to non-school levies. For an eligible 0100 Miami commercial parcel subject to that cap, a non-school taxable value of $200,000 and school taxable value of $300,000 can coexist. Assume no change of ownership or improvements and no other exemption.

| Line | Correct from the 2026 chart | `ComputePropertyBill(20000000, "0100 Miami")` | Same call with 30000000 |
|---|---:|---:|---:|
| Schools | $1,986.90 | $1,324.60 | $1,986.90 |
| County | $1,142.54 | $1,142.54 | $1,713.81 |
| City | $1,472.32 | $1,472.32 | $2,208.48 |
| Regional | $51.42 | $51.42 | $77.13 |
| Total | $4,653.18 | $3,990.88 | $5,986.32 |

Ran both direct Go calls and the year scenario below. In that year scenario, substituting the split-base parcel raises the full property bill to $5,152.06 including equipment. The plan undercharges property by $662.30 and overcharges Florida income tax by $36.43 and federal income tax by $131.43. Expected total business tax $52,677.50, displayed $52,183.06. The property theorem explicitly compares to the two-input rule with equal inputs. Its agreement with the chart cannot catch the lost input. Expose separate taxable values and prove the corresponding four component calculations.

### 4. The demo still pays from rounded paycheck estimates and a headline proof cannot see it

`demo/engine/month.go:89–123,128–156,287–300` multiplies each group member's rounded paycheck lines by headcount. It drops the estimate flag on the copy. It replaces unemployment amounts with differences of per-employee rounded cumulative amounts, still multiplied by headcount. It deposits the employer FICA amount from the per-paycheck sums. Tests at `demo/engine/engine_test.go:353–382` compare to the same paycheck calls, so can pass while a quarterly return differs. This code bypasses the newly proved aggregation. The default demo's wage inputs are specially chosen, so the following variant tests the logic with fractional cents.

I set `c.Staff` to one nine-person group with `Monthly:100090, Paid:900810` on the demo company and called `ConsiderPayroll` through the last three months. Each computation reported $558.54 employer Social Security and $130.59 employer Medicare. Three such amounts yield $1,675.62 and $391.77. The separate-share quarter calculations on $27,024.30 give $1,675.51 and $391.85. Those are differences of +11 and −8 cents in the component estimates, before the Form 941 combined-share convention. The underlying demo worker withholding remains per paycheck.

The reported amounts are deposits and reserves in an invented ledger. A business can deposit before a return settles, but the engine has no quarter-level reconciliation for employer FICA through the new plan. State clearly where amounts are estimated, or reconcile the actual quarter/annual liabilities using the aggregate taxable wages.

### 5. The public year and place interfaces retain silent assumptions and an unnecessary refusal

- **A year in the request is ignored.** POST `{"entity":"c_corporation","revenue":10000000,"year":2027}` to `/_fw/rpc/tax.year`. HTTP 200 with business 2,317,250 and the 2026 plan's dates. `YearInput` documents 2026 but contains neither a year nor a response field naming the tax year (`tax/types.go:94–133,161–173`). The typed RPC ignores unknown JSON keys, as it did for `conditions`. The portal's year heading names 2026. A client relying on the JSON alone can request a different year and receive an unqualified amount. Include the year in the result contract and reject unsupported years and misspelled business-input keys.
- **An official code that uniquely identifies a row is rejected.** The 2026 adopted chart prints `0201 Miami Beach` at `law/miami-dade/millage/2026-adopted-millage-chart.txt:16,22`. `ComputePropertyBill(20000000, "0201 Miami Beach")` rejects it as having more than one rate. `"0201 Miami Beach (special district)"` is the corresponding synthetic label. The rule at `proofs/TaxKernel/Business/Places.lean:44–45,69–75` compares full strings for an exact row name, then falls back only for a single-row municipality. `lookup_is_right` at line 155 specifically requires the refusal. The same pattern occurs with code 0701. Match the official row code separately from the display label. Plain “Miami Beach” should still be rejected for a property bill.
- **The year totals need their own estimate status.** `estimates_listed` (`Business/Correct.lean:179–182`) proves marks for `floridaCollected`, `countyCollected` and `allCollected` as well as sales lines. `tax/year.go:41–47` and `tax/types.go:144–151,161–172` export all three totals as bare amounts. The line items preserve their flags. A Go or API client that reads only totals never sees those marks. `tax.AddPeriods` at `tax/tax.go:87–104` detects estimates, unlike an ordinary sum, but checks only matching rule names and overflow after that. Passing the same tested daily withholding line twice gave 3,124 cents without error. It cannot establish disjoint periods because the lines contain no dates or transaction identity.

### 6. The professional review packet checks individual formulas and leaves the plan choices unexamined

`tools/reviewpack/main.go:97–137` samples exported rule names, and `research/professional-review/QUESTIONNAIRE.md:1–24,164–183` presents three input tuples per rule. It does print the recorded conditions where they exist, and asks which facts are missing. The answer sheet prints the current kernel's results unconditionally even for a rule with conditions, with no column recording whether those facts are true in each example. The checked-in ACA question still shows the old two-input rule and its 2026 description at lines 164–183. I ran `go run ./tools/reviewpack` in the auxiliary copy. The rebuilt sample included the current calendar-year input for the same rule and selected 2026, 2026 and 2027. The stale answer is $8,350 for case c, while the regenerated 2027 case uses $9,450. The packet introduction still says 2026 unless the title says otherwise. Use the year in each case table and make the introduction say so. No item is a sale plan, a multi-employee return, or a corporate year. The 20-rule sample and confidence statement in `research/professional-review/README.md:5–12` cover exported rules only. The denominator there is stale (363, current 380), and a random sample is conditional on the sample protocol being set before the draw. Label the answer sheet as formula outputs under the stated conditions, and consider whole scenarios separately if claiming that a professional reviewed the business layer.

## Planted faults in plan selection, arguments and place lookup

For each edit I started from the original Lean source. I ran `lake build TaxKernel.Business.Correct TaxKernel.Business.Cases TaxKernel.Business.Places` with the existing theorems intact. To observe the counterfactual Go output even after a proof rejected a mutant, I ran the emitter with only its umbrella import `import TaxKernel` replaced by `import TaxKernel.Library` and `import TaxKernel.Scope`. The existing `TaxKernel.Business.Print` import stayed. That copy-only replay bypasses the plan proof imports but leaves their source intact, and writes the mutated Go and its Lean-derived fixtures together. I ran `gofmt -w kernel/*_gen.go`, `go test -count=1 ./kernel ./tax ./web/ui ./demo/...`, the RPC probes above, and `go run ./bench/compare` on that output. I used the outputs, separately from proof diagnostics, as witnesses of the changed behavior. The period edit changes the public categories, not the amount.

| Mutation and exact edit in `proofs/TaxKernel/Business/` | Witness | Existing Lean check | Existing Go check after regeneration | Outside comparison |
|---|---|---|---|---|
| Drop a tax, `Plans.lean:230`. Remove the `fromPay "yearAdditionalMedicare" … t.additional tYearAddMed` step, preserving the row accumulation. | Payroll case below loses the $360.00 line. Withheld falls from $63,765.52 to $63,405.52. The C-corporation's collected total also falls $360.00. | Passed. None of the 42 checks requires this annual output or amount. `withheld_year` still holds for the lower-level rule. | Passed, including round-trip, vectors, and tax/portal/demo suites. | Report identical. |
| Wrong period, `Plans.lean:60`. Change the employee line factory's `.paycheck` to `.quarter`. | Daily paycheck still returns $19.42 withheld. Four withholding lines now say they cover a quarter and mark themselves estimates while settlement still says paycheck. | `plans_checked`, `no_estimate_added_up`, and `estimates_listed` (Correct lines 17, 164, 182). | `TestEstimatesDoNotAddUp` (tax line 222). | Report identical. |
| Wrong argument, `Plans.lean:154`. Pass `price` instead of `debt` to `tIntangible`. | POST `{"price":90000000,"mortgage":60000000,"singleFamily":true}` to `tax.closing`. Intangible tax rises from $1,200.00 to $1,800.00 and total from $8,700.00 to $9,300.00. Deed and mortgage stamp lines stay $5,400.00 and $2,100.00. | `closing_total` (Cases line 190), kernel let-declaration type mismatch when reconstructing the stated total. | `TestClosing` (tax line 140). | Report identical. |
| Wrong deduction order, `Plans.lean:255`. Call `tFederalCorporate [profit, zero]` instead of `[profit, fraction]`. The federal computation proceeds as though Florida tax were zero, even though the state amount was already computed. | C-corporation case keeps $4,664.70 Florida tax and displays the same $130,148.02 federal taxable income. Federal tax rises from $27,331.08 to $28,310.67 (21% of the undeducted $134,812.72), and total business tax from $52,183.06 to $53,162.65. | `corporation_order` (Cases line 342), kernel reconstruction fails. | Passed. `TestYearAddsUp` still balances the changed lines. | Report identical. |
| Wrong year, `Taxes.lean:103`. Change `tCity` from `MiamiDade.chart26.cityTax` to `MiamiDade.chart25.cityTax`, keeping schools, county and regional on 2026. | POST `{"entity":"c_corporation","area":"0200 Miami Beach","realProperty":20000000}` to `tax.year`. City $1,215.06 → $1,226.78, year business total $3,733.62 → $3,745.34. The 2025 and 2026 charts print different city and debt rates in row 0200. | `bill_is_for_one_place` (Cases line 218) for the separate property plan, which shares the builder. | Passed. The year endpoint still gives a 200 with the prior chart's city rate. | Report identical. |
| Wrong city alias, `Places.lean:75`. Emit zone 0 for `miami-beach` only, preserving that alias's row field and the canonical city entry. | $100 room via `"place":"miami-beach"` becomes $13.00 instead of $14.00 and silently uses county tourist/sports taxes. `"Miami Beach"` still gives $14.00. | Passed, including `zones_are_the_resort_cities` and `lookup_is_right`. | `TestSale` uses the alias in `tax.MiamiBeach` and caught the amount and line count. The calendar test also failed. `TestPlaces` passed because the fixture changed with the lookup. | Report identical. |
| Wrong city in the sale plan, `Plans.lean:103`. Change the Miami Beach resort line's guard from `is z 1` to `is z 3`. | Miami Beach's $100 room falls from $14.00 to $10.00. Surfside's rises from $11.00 to $15.00 and shows both cities' separate resort lines. | `sale_cases` and `sale_sums` (Cases lines 60 and 108) fail at the comparisons behind the two sale headlines. | `TestSale` rejects both affected cities. | Report identical. |

An initial wrong-city edit replaced the entire zone expression on `Plans.lean:131` with the literal `zero`. It was rejected by `plans_checked` and the emitter (“Sale: condition on a value out of scope”). The DSL requires a scoped variable in the branch test. I count that as a structural rejection and use the type-correct edit above for the test of the tax choice.

Among the seven emitted mutants, Lean caught five and the existing Go suites caught four. Together they caught six. The omission escaped both. The outside report was byte-identical on all seven. These selected edits show which checks notice each witness. They do not estimate a general fault rate.

The regenerated round-trip and vectors answer a translation question. Both sides of their comparison change when a tax or argument changes in the same Lean source. The outside runner in `bench/compare/adapt.go` calls exported rules, and its reported comparison does not go through the mutated plans. Its official checks remain relevant to the component rules.

## What the 42 headline theorems actually constrain

I counted a headline using the same bold-doc-comment and `Says:` pattern as `tools/proofnotes.py:79–107`. There are 12 in Cases, 9 in Correct, 13 in Payroll, 5 in Places, 1 in Plan, 2 in Taxes, and none in Plans or Print. Below, names and line numbers refer to `proofs/TaxKernel/Business/`. The same theorem can offer useful software assurance while admitting a wrong tax plan.

| File | Headline theorem(s) | What would matter in business, and what can still be wrong |
|---|---|---|
| Cases | `paycheck_adds_up` (15) | Nontrivial cross-check against the earlier withholding, net and employer composites when the stated withholding bounds hold. Shared rules can omit a fact in both computations. |
| Cases | `sale_has_exactly_the_lawful_taxes` (69), `sale_total_is_right` (159) | Compare selection/order and amounts to a separately written 160-branch table and earlier composites. A real selection guard, argument or total can break them. They share the underlying rate and eligibility assumptions, and take a numeric zone and exemption flag. The statement about selection compares internal `applied`, which ignores the external legal facts, display suppression and refusal. |
| Cases | `place_must_be_stated` (175) | Rejects the specific missing-place code for taxable food and rooms. It says nothing about which code a known string maps to. |
| Cases | `closing_total` (190) | Freezes bases and the chosen withholding versus buyer-cost partition against the existing formulas. It can reject substitution of sale price for debt, yet accepts shared scope omissions. |
| Cases | `bill_is_for_one_place` (218) | Pins four amounts to the 2026 row and the published total-millage tolerance for the standalone property plan. The theorem uses one base for schools and other levies. It does not quantify over the year plan or over place labels. |
| Cases | `payroll_year_settles` (274), `restaurant_year` (324) | Strong checks on the listed lines. The former states them for one group and omits Additional Medicare. The latter fixes six numbers for one two-group restaurant, omitting income and Additional Medicare. No full output or unrestricted heterogeneous payroll comparison follows. |
| Cases | `groups_can_be_split` (312) | An additive identity for the accumulator before guards, useful for equivalent in-range representations. Even accumulating the wrong per-person amount preserves it. It does not promise that a single 100,001-person row and two allowed rows will both be accepted. |
| Cases | `corporation_order` (342), `one_kind_of_income_tax` (363), `profit_takes_each_tax_once` (384) | Pin the Florida deduction and federal base relative to named profit/fraction, bar the opposite entity's selected lines, and fix the deductions from named intermediate values. Keep these guards. They allow a wrong profit input, wrong apportionment calculation, wrongly omitted tax, or wrong taxpayer class in a Go adapter. The entity exclusion allows both sides to be zero. |
| Correct | `plan_go_correct` (29), `plan_args_in_range` (36), `plans_consistent` (130) | High-value arithmetic, call and name checks. They relate a Lean model to Lean data, check ranges, and ensure calls are made to registered rule bodies. A legally wrong choice of two compatible registered rules can satisfy them. Conditions and emitted records are outside the statements. |
| Correct | `answer_explains_itself` (91) | A scoped evaluation theorem. A wrong formula with the same wrong arguments also explains itself. It says nothing about what `Line.Base`, `Args` or the UI says or about legal conditions being answered. |
| Correct | `no_estimate_added_up` (162), `estimates_listed` (179), `planted_errors_rejected` (207) | Valuable for estimate dataflow and exact expected mark IDs. The third checks three deliberately malformed objects. All depend on correct periods and classifications in the source. They cannot constrain a demo, external client or dropped status in `tax/`. |
| Correct | `lines_add_up` (225), `year_totals_cover_all_lines` (252) | They can detect a total that omits an existing correctly marked line or a category outside the partition. The reference set is the plan's own tax lines. Erase a tax from the plan and its corresponding contribution vanishes from both sides. A line marked as paid by the wrong party can still balance. |
| Plan | `totals_add_up` (542) | General helper for the above. Given the constructor's structural sum check, proves the associated identity. It has no tax inventory or payer oracle. |
| Payroll | `pay_split` (210), `quarters_add_up` (247) | Prove cent conservation, equal-size payments within a cent, and annual/taxable-quarter partitions for the encoded dates. They admit other quarter assignments with the same annual total. No real dates are inputs. |
| Payroll | `futa_split_independent` (271), `quarter_split_independent` (286) | Capped wage telescoping and tax invariance when equal pay stays in the same annual/quarter bucket, assuming nonnegative wages and the relevant earlier pay. Neither checks which businesses or employees have taxable wages. |
| Payroll | `employer_return_correct` (296), `employer_year` (305), `form941_shares` (331), `rt89_example` (347) | Strong control on the stated rates, aggregate rounding and sums of quarters. The two-cent inequality in `employer_year` is for Social Security only. `form941_shares` compares twice two separate employer shares with combined Form 941 amounts to within three cents, and matches Form 940 at zero credit reduction. `rt89_example` checks the paper quarter example using a separately written base calculation and `rtQuarter`. It does not call a payroll plan. |
| Payroll | `withheld_year` (377), `paychecks_drift` (409), `equal_employees` (434), `headcount_counterexample` (463) | Business-relevant rounding bounds and explicit counterexamples. They pin the specified rules and capped bases. They also pass when the business plan stops calling a rule. In `equal_employees`, the exact cent equality clause is only for Social Security. |
| Payroll | `acaYear_correct` (472) | A real year/rate composition check for one constant full-time headcount. The legal trigger disputed in finding 1 is absent from the model. |
| Places | `labels_are_unique` (117), `rows_have_places` (123), `table_rows_name_their_place` (138) | Useful uniqueness, coverage and source-row-name binding. These check assigned labels against structured data and quoted names, so can reject a row transposition. They do not say that a form mapped the user's label correctly or validate its address. |
| Places | `zones_are_the_resort_cities` (145), `lookup_is_right` (155) | The former fixes the three canonical zones by a literal list. The latter checks row membership and an exact list of refused labels. It never relates the zone of each exported alias to that alias's place. Its name is broader than its statement. |
| Taxes | `taxes_have_periods` (145), `estimates_are` (152) | Prevent duplicate tax IDs and some inconsistent period compositions. The quote and its integer period are packed by the same constructor (`Taxes.lean:18–19`). The equality of codes cannot infer a period from a sentence. The quote checker separately matches a finite vocabulary for the period and checks that the displayed phrase occurs in the quoted passage (`tools/lawcheck.py:58–67,69–85`). `Tax.consistent` at 133–136 permits unlisted nested calls and `estimates_are` freezes four entries by definitional reduction. |

The narrow proofs on rates, rounding and composition provide practical checks. The count also includes internal consistency, definitional reductions and case witnesses. Its unit is a documented theorem, so 42 should never stand for 42 separately validated business propositions.

## Worked cases from the archived law

I used five modeled cases, counting the two sales separately. All taxable wage bases are the same for each levy unless the wage cap or threshold says otherwise. For the positive cases I assumed no special exemptions, no prior employer, full timely FUTA credit, a post-2019 W-4 with Step 2(c) clear and Steps 3–4 blank, and cents rounded half up. The IRS form comparison below distinguishes the combined FICA amount on the form from the separate employer-share estimate convention. The tables compare each returned tax/income line and result subtotal. Calendar dates were excluded by the brief.

### Daily paycheck, 260 periods

POST `{"wages":20000,"frequency":260,"ytdWages":19990000,"reemploymentRate":2700}` to `tax.paycheck` with a single filer. Pub. 15-T (2026), `law/federal/pubs/p15t-2026.txt:600–644,745–775`, uses 260 for daily withholding. Annualized wages are $52,000. Subtracting $8,600 gives adjusted wages of $43,400. The single standard schedule gives $1,240 + 12% × ($43,400 − $19,900) = $4,060, or $15.62 this payday. The regular wage, Social Security and Additional Medicare bases and rates are supported by Pub. 15, `law/federal/pubs/p15-2026.raw.txt:2894–2918,4432–4438`, and `law/florida/pubs/gt300015.txt:1035–1038`.

| Output | Hand and observed |
|---|---:|
| Gross | $200.00 |
| Federal income tax | $15.62 |
| Employee Social Security, above $184,500 | $0.00 |
| Employee Medicare, 1.45% × $200 | $2.90 |
| Additional Medicare, 0.9% × $100 above $200,000 | $0.90 |
| Employer Social Security, estimate | $0.00 |
| Employer Medicare, estimate | $2.90 |
| FUTA and Florida reemployment, two estimates after the $7,000 bases | $0.00 and $0.00 |
| Total withheld / net | $19.42 / $180.58 |
| Employer tax / employer cost, estimates | $2.90 / $202.90 |

### Two ordinary $100 hotel-room sales

POST `{"kind":"room","price":10000,"place":"Miami Beach"}` and the same request with `"place":"Surfside"` to `tax.sale`. For an ordinary taxable transient stay, §212.03(1)(a) gives Florida 6%, and the DR-15DSS schedule gives the county surtax 1% (`law/florida/statutes/txt/ch212.txt:190,516–527`, `law/miami-dade/pubs/dr15dss_26.txt:23`). The county's budget table notes the 3% convention tax reaches Miami Beach but not Surfside, and tourist/sports levies exclude both (`law/miami-dade/pubs/budget-fy2026-27-appendix-n.txt:11–52,65–67`). Miami Beach's 4% is in `law/miami-dade/pubs/miamibeach-resort-tax-page.txt:227,251–252`. Surfside's is in `law/miami-dade/ordinances/surfside-charter-69A.txt:155–174`.

| Output | Miami Beach, hand and observed | Surfside, hand and observed |
|---|---:|---:|
| Price | $100.00 | $100.00 |
| Florida sales tax | $6.00 | $6.00 |
| County surtax | $1.00 | $1.00 |
| Convention development | $3.00 | Inapplicable and omitted |
| Municipal resort tax | $4.00 | $4.00 |
| Tourist development and professional sports | Both inapplicable and omitted | Both inapplicable and omitted |
| Tax / receipt total / rounded cash total | $14.00 / $114.00 / $114.00 | $11.00 / $111.00 / $111.00 |

### Year of payroll, one worker above the caps and one below

Call `tax.ComputePayrollYear` with two `PayrollYearInput` values. Both have one employee, `Frequency:4` (one payday within each quarter), `ReemploymentRate:2700` and zero-value W-4 (single). `AnnualWages` is 24000000 and 500000 respectively. The gross paydays are $60,000 and $1,250. Pub. 15-T's annualized adjusted amounts are $231,400 and $0. The former gives $41,024 + 32% × ($231,400 − $209,275) = $48,104 per year and $12,026 per payday, and the latter zero. The other rates and thresholds are in Pub. 15 above, IRC §§3101, 3111, 3121, 3301–3302, `law/federal/pubs/i941-2026.raw.txt` lines 5a, 5c, 5d and 7, `law/federal/pubs/i940-2026.raw.txt` lines 7 and 8, and Florida's guidance cited above.

| Returned tax line | Hand calculation | Observed |
|---|---|---:|
| Federal income withholding | 4 × $12,026 | $48,104.00 |
| Social Security withheld | 3 × $3,720 + $279 high earner, plus 4 × $77.50 | $11,749.00 |
| Medicare withheld | 4 × ($870 + $18.13) | $3,552.52 |
| Additional Medicare withheld | $40,000 × 0.9%, all in Q4, employee only | $360.00 |
| Employer Social Security | Quarter bases $61,250, $61,250, $61,250 and $5,750. 3 × $3,797.50 + $356.50 | $11,749.00 |
| Employer Medicare | 4 × round($61,250 × 1.45%) = 4 × $888.13 | $3,552.52 |
| Employer FUTA | ($7,000 + $5,000) × 0.6% | $72.00 |
| Employer Florida reemployment | $8,250 × 2.7% plus 3 × $1,250 × 2.7% = $222.75 + 3 × $33.75 | $324.00 |

Gross $245,000.00, withheld $63,765.52, employer taxes $15,697.52, all match. Employer Medicare and employee Medicare were rounded separately to $888.13 each. Form 941 line 5c gives $1,776.25 per quarter, a one-cent difference from twice the projected employer amount before the form's employee adjustment. Annual multiplication alone gives $3,552.50 for one share. The apparent agreement of the two annual Go shares comes from this case's rounding points, so equality of the shares is not a general test of the new plan.

### Complete modeled 2026 C-corporation year

Use the payroll above and POST:

```json
{"entity":"c_corporation","revenue":50000000,"expenses":10000000,"taxableGoods":50000000,"area":"0100 Miami","realProperty":20000000,"equipment":5000000,"payroll":[{"employees":1,"annualWages":24000000,"frequency":4,"reemploymentRate":2700},{"employees":1,"annualWages":500000,"frequency":4,"reemploymentRate":2700}]}
```

A standalone Florida-only C corporation, 5,000 retail sales of $100 each, no sales-tax collection allowance claimed, both real-property bases $200,000, one timely filed tangible return with $25,000 of taxable equipment after the exemption, accrual with current Florida tax deductible, ordinary IRC §11 tax only. Salaries and expenses are fully deductible and there are no special adjustments or credits. Florida's $50,000 exemption and 5.5% rate are in `law/florida/pubs/f1120n.raw.txt:598–615` and `law/florida/pubs/gt300015.txt:946–948`. See IRC §§11, 162, 164 (`law/federal/usc/sections/s11.txt:2–7`, `s162.txt` and `s164.txt:2–12` in the same directory) and Fla. Stat. §§196.183 and 220.13 (`law/florida/statutes/txt/ch196.txt:563–568` and `ch220.txt:248–257`). Property rates are the 0100 2026 adopted chart. Each authority's levy is rounded per the plan convention. The eight payroll lines are identical to the prior table. The return emits neither a coverage-payment line nor any personal owner tax.

| Remaining tax line | Hand calculation or rate, and observed |
|---|---:|
| Florida sales, marked estimate | 5,000 × $6 = $30,000.00 |
| County surtax, marked estimate | 5,000 × $1 = $5,000.00 |
| Land schools, 5.4990 + 1 + .1240 mills | $1,324.60 |
| Land county, 4.5740 + .3937 + .2812 + .4638 | $1,142.54 |
| Land city, 7.1080 + .2536 | $1,472.32 |
| Land regional, .0948 + .0327 + .1026 + .0270 | $51.42 |
| Equipment schools, $25,000 at same three levies | $165.58 |
| Equipment county, same four levies | $142.82 |
| Equipment city, same two levies | $184.04 |
| Equipment regional, same four levies | $6.44 |
| Florida corporate | ($134,812.72 − $50,000) × 5.5% = $4,664.70 |
| Federal corporate | $130,148.02 × 21% = $27,331.08 |

| Income computation | Hand and observed |
|---|---:|
| Revenue | $500,000.00 |
| Business expenses | −$100,000.00 |
| Wages | −$245,000.00 |
| Employer payroll taxes | −$15,697.52 |
| Property taxes | −$4,489.76 |
| Profit before income tax | $134,812.72 |
| Florida income tax deduction | −$4,664.70 |
| Federal taxable income | $130,148.02 |
| Federal income tax | −$27,331.08 |
| Profit after income taxes | $102,816.94 |

| Government | Business | Collected | Owner |
|---|---:|---:|---:|
| Federal | $42,704.60 | $63,765.52 | $0 |
| Florida | $4,988.70 | $30,000.00 | $0 |
| County | $4,489.76 | $5,000.00 | $0 |
| Total | $52,183.06 | $98,765.52 | $0 |

## Public claims and checks

| Wording and location | Evidence and better wording |
|---|---|
| “The portal now asks each condition as a yes/no question … and shows an amount only if all are yes” (`devlog/DEVLOG.md:683`). | “The individual rule calculator gates its display on the recorded conditions. Business result pages, the demo and direct API/Go evaluations can return amounts without those answers.” |
| “The decisions of the business layer are proved” and “Which taxes apply, over which period and in which city is now decided by proved plans” (`devlog/DEVLOG.md:693–707`, `README.md:33–35`). | “Lean now defines the six scenario plans. Proofs check arithmetic and selected tax choices, periods and totals against specified models. Caller input mapping, legal applicability and some whole-plan cases still require checks.” The sale table covers five kinds, four zones and three binary choices, 160 combinations. That is neither 160 receipts from outside sources nor 160 distinct legal eligibility cases. |
| “The proof program also checked how the portal chooses the rules” (`web/ui/why.go:182)). | “Lean checks selected properties of the plans that select rules. The portal and Go adapters map your answers into those plans.” |
| “301 of 380 rules have neither an outside result nor a second specification” (`devlog/DEVLOG.md:707`, `README.md:41)). | “The evidence table records 301 exported rules with neither an outside comparison nor a second specification, by its per-rule counting method. The outside runner does not execute the business plans.” This count is reproducible from the table. It supplies no denominator for tested businesses. |
| “12,758 lie within the rounding of their source” (`README.md:41)). | `bench/compare/REPORT.md:13–15` splits them into 12,745 within tolerance and 13 checks derived from a published tax base. “Of 26,770 comparisons, 13,843 are exact, 12,745 are within source tolerance, 13 are tax-base-derived, one differs, and 168 compare contradictory sources.” |
| “The Go text is read back … every input, limit, condition, argument, total and label” (`research/notes-business-layer.md:73–75)). | “The Go AST is compared with a Lean export of plan inputs, guards, numeric step conditions, calls and presentation metadata. Vectors replay Lean outputs. This checks translation fidelity, while conditions in legal prose and hand-written callers are outside the read-back.” |
| “About 90 lines still decide something … None of them computes or adds up a tax” (`research/notes-business-layer.md:126–129`). | “The main amount formulas and totals moved into the six plans. Go still interprets request choices and missing values, gates the single employer rate, renders and filters lines, and can sum caller-supplied line amounts. The demo owns further rounding-sensitive aggregation.” |
| “The lookup never guesses” and “only Miami Beach, Bal Harbour and Surfside have their own room and food taxes” (`Business/Places.lean:141–156`). | “The table assigns three nonzero canonical resort zones. The lookup proves membership of returned rows and an explicit list of refusals.” Alias-zone fidelity and legal eligibility need separate checks. A place label is not a determination of where the transaction occurred. |

Verified directly in the copied snapshot: 458 headline theorems, 203 supporting lemmas in the notes, 380 exported rules, 1,809 constants and 62 conditions in the quote checker. The axiom audit checked 3,040 declarations including compiler-generated lemmas and reported only the standard axioms. The 42 headline additions, 2,666 business Lean lines, 58 tax table entries, 35 places including the unincorporated area, 38 chart rows, 1,634 lines in `plan_gen.go` and 542 in `plan_test.go` agree with the stated counts. The 1,807 quoted constants in entry 067 is the earlier count, before the two new ACA year amounts. Of 2,400 plan vectors, 2,023 are accepted and 377 refused. They are internal Lean-generated vectors. Entries 062–064 concern other experiments or the fact lists. Entries 068–069 describe subsequent corrections. The two ACA exposures are 21 × $3,340 = $70,140 and 21 × $3,780 = $79,380, and the demo now passes the 2027 selector. The $433.13 and $433.14 products at 92.35% straddle $400 before rounding. Entries 070–072 report the fact comparisons and use “wrong” for a case yielding an incorrect amount. I read those entries without reopening the fact comparison records, re-adjudicating their claims, or estimating a new error rate.

I independently recomputed the old and new columns and differences for every displayed employer-rounding example in `research/notes-business-layer.md:18–33`, using exact fractions in cents. All agree under the evenly spaced payday assumption. The employer-rounding finding in entry 067 therefore agrees with arithmetic under its inputs. For 1,000 people at $5,000.90 paid weekly, per-paycheck rounding gives $72,280.00. Splitting cents across 52 paydays, putting 13 in each quarter, aggregating all employees and rounding 1.45% each quarter gives $72,513.07. The case table above confirms the newer aggregation on another input, subject to the Form 941 share convention. “The form taxes the quarter's wages of all employees” describes FICA here. FUTA uses the year, and Florida reemployment uses the quarter with a per-worker annual base.

**Observed effect of the constructed payday calendar.** With one employee earning exactly $1,002.50 per biweekly check in 2026 beginning Friday January 9, the quarter counts are 6, 7, 6 and 7. Under the plan's rounding convention, Florida wages still under the $7,000 base are $6,015 in Q1 and $985 in Q2. At 2.7% the two returns round to $162.41 and $26.60. `ComputePayrollYear` with `AnnualWages:2606500, Frequency:tax.Biweekly, Employees:1, ReemploymentRate:2700` instead returns $189.00 and `args:[700000,0,0,0,2700]`, because its first quarter contains seven modeled paydays. The result is exact for the modeled schedule. The notes document the assumption (`research/notes-business-layer.md:91–98`), but the payroll result has no actual-date input or estimate marker to carry that distinction to a business. See `proofs/TaxKernel/Business/Payroll.lean:43–69` and §443.131(1).

## Ordinary code and trust boundaries

I replicated a same-type field swap in a second copy under the review directory. In `tax/payroll.go:69`, I sent `in.W4.Credits` to `OtherIncome` and `in.W4.OtherIncome` to `Credits`. The proved plan and generated Go were byte-identical. Add `"w4":{"credits":100000}` to the daily paycheck above and POST through the real route. The correct withholding line is $11.77, ($4,060 − $1,000) ÷ 260. With the swap it was $16.08, ($4,060 + $120) ÷ 260. Total withholding changed from $15.57 to $19.88. Existing `go test -count=1 ./kernel ./tax ./server ./web/ui ./demo/...` passed. The witness's two argument vectors differed only in whether 100,000 was at index four or index six. The server's round-trip checks can agree with the mutated in-process Go calculation.

- **Ingestion and scenario wiring.** `api/api.go:58–93` and `server/server.go:25–38,54–71` decode and adapt requests. `tax/sale.go:9–25`, `tax/year.go:6–38`, and `tax/payroll.go:66–75,100–135` select enum positions, convert Booleans, pass cents and W-4 arguments, choose the one employer rate and build rows. Swapped fields of the same type or dropped zero-value distinctions can survive compile and range checks. `tax.Areas` derives labels by splitting the choice string of a named registry entry. `kernel/plan.go:92–117` performs exact-string search and the multiple-row refusal.
- **Web form and presentation.** `web/ui/paycheck.go:26–36,48–69` maps pay frequency and defaults an unmatched string to 26. Only the RPC/Go exposes the tested 260-day value in these business forms. `web/ui/year_form.go:206–229` sends only filing status for a payroll group. The typed Go inputs can express additional W-4 amounts, two jobs, credits and deductions. `web/ui/units.go` and the form field code own textual units and defaults. These are upstream of the theorem's integer environment.
- **Proof output and tax lines.** `proofs/TaxKernel/Business/Print.lean:38–58` emits calls and display accessors, `kernel/plan.go:61–84` attaches labels and citations and filters zero `taxIfDue` lines, `tax/tax.go:106–112` maps the result and discards `PeriodLaw`. `web/ui/why.go:119–130` explains an amount using the copied argument list, or a generic employee-aggregation explanation. A correct plan amount can be shown under a wrong label or alongside a nominal gross base. For example, the tested FUTA row shows gross base $245,000 in `line.base` and actual taxable wages of $12,000 in `args[0]` (`proofs/TaxKernel/Business/Plans.lean:223–234`). The public `Base` comment says it is what the tax was computed on.
- **Rule and period evidence.** The emitted Go read-back and vectors guard the printer, and CI also checks for generated kernel drift (`.github/workflows/verify.yml:24–27`). `plan_go_correct` speaks about the Lean `Plan.runGo` model and its environment, not separately compiled Go handlers and line rendering. A printed period quotation, a government's group label and an arithmetic value are different assertions. The current proof and metadata checks do not make all three independent.

## Verification and scope

Commands ran in a disposable archived copy with `TMPDIR` and `GOTMPDIR` inside it. Each Lean-starting command ran under the specified advisory lock and a user systemd scope with `MemoryMax=9G`. I installed no tools. I used `server.start(t)` to POST byte slices containing the JSON above and parsed the status and response body. The hand calculations used the local archived sources. I did not inspect the running experiment or its outputs, any scratchpad, the detailed fact comparison gaps, the known scenario findings 20–23, or the due-date calendar.

For the clean snapshot, `make verify` completed the build, generation, axiom audit, quote checks, notes and Go vet. The full Go test phase stopped on site tests that require files below the excluded experiment directory. With the permitted `DESIGN.md` included, `site/source` passes and the static site link checks still require the deliberately excluded targets. I reran `go vet` and `go test -count=1` on `./api ./explain ./server ./kernel ./tax ./web/... ./demo/... ./site/source`, all green. I ran the outside comparison separately. The round-trip and vector tests passed, as did the existing payroll grouping, uniform-rate and estimate checks. I reproduced the rejection of a taxable room with no place, the explicit exemption path, and the standalone condition guard's unanswered/false/all-yes transitions.

No independent professional reviewed these judgments. I did not test a deployed service, drive a browser, audit every archived quote semantically, or establish completeness of the individual rules. I checked the condition display with portal component/server rendering and the demo with its Go engine. Only this report is part of the review branch.

## Answers of the lead

Accepted: 6 of 6 numbered findings, and the ten wordings under "Public claims". Rejected: none. What is not repaired yet is called open.

1. **Accepted, open.** The most serious one: an amount of $66,800.04 enters a total although the law's trigger was never asked. The plan will ask for the number of months in which an employee was certified for a subsidy and for last year's average headcount. Without both there is no amount but a sentence that names the possible payment.
2. **Accepted, open.** Conditions stop at the rule page. The freelancer return (`tax/freelancer`, built after this review) shows the design that we want everywhere: each condition is a question of the plan, "not stated" is a value of its own, the plan refuses in Lean, and the API has no way to pass an amount without the answers. The six older plans get the same, one after the other. Until then the results of the business pages are formula values under stated assumptions. The amount inside the page source of the rule pages is a separate, smaller defect and is accepted too.
3. **Accepted, open.** The theorem check (round 2) found the same independently. The plan gets two taxable values.
4. **Accepted, open.** The demo multiplies rounded paychecks by the headcount, the very thing that the plans were built to stop. It will call the payroll plan for the quarter, or mark the amounts as estimates.
5. **Accepted, open:** the year becomes part of request and answer (the freelancer call already refuses any year but 2026), unknown fields are refused, the row code alone finds its row, and the three yearly totals carry their estimate mark.
6. **Accepted, open:** a review of whole scenarios is added to the questionnaire, the cases show their year, and the answer sheet says "formula result if the conditions hold".

**Planted faults.** The omission that passed every check, a whole tax line dropped from the plan, is the most useful result. "The total equals the sum of the plan's lines" cannot see a missing line. The answer is a list of the taxes that each plan must contain, written from the law by somebody else, as `returnByForms` and the blind calculator are for the freelancer return.

**The swapped W-4 fields** ($11.77 against $16.08, all tests green) lie in code written by hand between the request and the plan. The freelancer return tests every question by its name and compares 50,540 lines, so a swap there would show. The paycheck path gets the same kind of test.

**Public claims.** The wordings are taken over in README and notes with the repairs. Old devlog entries are not rewritten; a later entry corrects them.
