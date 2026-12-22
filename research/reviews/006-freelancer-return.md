# Review 006 — The freelancer's 2026 federal return

Reviewed December 22, 2026 at `5abb815`, after reviews 001–005. An AI reviewer, no tax professional. I used the archived 2026 forms and tables, including the drafts marked below. References to the instructions mean `law/federal/pubs/i1040gi-2026-draft.txt`, to the table mean `i1040tt-2026.raw.txt` in that directory, and to Plans mean `proofs/TaxKernel/Business/Plans.lean`. Amounts below are dollars except JSON and Go inputs in cents.

**Yes, an honest person can answer all 38 questions no and get a wrong line.** The strongest example is a single filer whose business earnings must be divided for income tax. The largest change I got by dropping a single field from an otherwise valid HTTP request was $20,000. I found no wrong total in the ordinary, fully specified case on the tested boundaries.

## Findings, most serious first

### 1. The December 31 question misses community income and a death during the year

Plans 392–396, 446–468. Take a 40-year-old sole operator with $100,000 of receipts, no expenses or payments, no dependents and no other income. Assume no penalty entered, no other special facts and a full 2026 return. I ran this with all 38 answers false. The result has $14,129 of self-employment tax, $7,065 deductible, $92,935 adjusted gross income, $16,100 standard deduction, $61,468 taxable, $8,237 income tax and $22,366 total.

* **Divorce final before December 31.** All the profit was earned before separation. Stipulate an equal community split under applicable state law, no exception, no income of the former spouse and no joint payments. The operator files Single, has no second business and entered the full receipts as asked. Only $50,000 belongs on this person's side for income tax. The full $100,000 still enters the operator's self-employment computation. Entering $50,000 instead also fails, giving $7,065 of self-employment tax. There is no way to supply both bases. See instructions 1294–1307, 2584–2593, 2633–2636, `i1040sse.txt:145–176,196–201` and `law/federal/usc/sections/s1402.txt:15–18`. The [IRS community property guide](https://www.irs.gov/publications/p555) also separates the income and self-employment rules. The blind list already identifies this fact (`bench/return/blind/facts.json:57–63`). Ask about allocation during **any part** of 2026 independently of filing status.
* **Spouse died in June, no remarriage.** A person filing jointly with a deceased spouse who had no income can answer no about being married on December 31 in ordinary English. Neither spouse itemizes. “Qualifying surviving spouse” is expressly unavailable that year. The joint standard deduction is $32,200. With the same $92,935 adjusted income, the deduction on Form 8995 is $12,147, taxable income $48,588 and joint tax $5,333. Total $19,462, **$2,904 less**. Instructions 1312–1326, 1593–1595, 4330–4333 and table 589, 696. Ask for the actual filing status, including joint and separate, and about death during the year. This is a wording failure even if a tax expert would interpret “married” differently.

### 2. The public procedure turns an unanswered question into no and missing money into zero

`tax/freelancer/freelancer.go:19–27`, `run.go:20–37,119–136`, `server/server.go:39–44`. I used the real POST helper in `server/server_test.go:20–52` with all answers false, taxYear 2026, grossReceiptsCents 12000000, expensesCents 2000000 and estimatedPaymentsCents 2000000. I changed one thing at a time in the JSON bytes. All six calls to `freelancer.return.v2` returned HTTP 200, calculated, 24 lines.

| Change | Total | Due |
|---|---:|---:|
| None | $22,366 | $2,366 |
| Replace false for married with null | $22,366 | $2,366 |
| Supply married twice, true then false | $22,366 | $2,366 |
| Omit expensesCents | $28,460 | $8,460 |
| Set estimatedPaymentsCents to null | $22,366 | $22,366 |
| Omit estimatedPaymentsCents | $22,366 | $22,366 |

The map contains a present false after decoding null. The proof about missing answers only sees code 2 if the adapter sends it. Require explicit presence and type for the three amounts and every answer before conversion, reject duplicate keys, and test raw bytes. Preserve the difference between explicit zero and absent. The page itself waits for all three amounts.

### 3. Even with one ordinary business, net receipts are labelled as gross and line 37 can be wrong

* **Returns and allowances.** A freelancer sells custom digital work, keeps no stock, receives $101,000, refunds $1,000 for a returned product and enters $100,000. That total excludes the refund as requested by `receiptsWrong` and the assumption at Plans 477. Line 1 shown is $100,000. Schedule C requires $101,000 there, $1,000 on line 2 and $100,000 on line 3 (`f1040sc-2026.raw.txt:26–34`). The [IRS Schedule C instructions](https://www.irs.gov/instructions/i1040sc) confirm the separate entry on line 2. The page instead says everything customers paid (`freelancer/ui/form.go:87`). Ask separately or refuse refunds. Under the project's rounding of each entered line, $101,001.49 less $1,000.51 would produce $100,000 from the two rounded entries. I ran their net $100,000.98 and got $100,001 profit and $22,367 total instead of $22,366. The line 1 error holds independently of rounding.
* **Reporting a penalty.** Stipulate $300 already computed on Form 2210, $100,000 profit and $22,466 of estimates paid late. The engine shows $100 overpaid and zero owed. Line 34 stays $100, but line 37 must be $200 when line 38 is $300. Instructions 25562–25586 allow IRS calculation in many cases and distinguish exceptions. A penalty is outside Schedule 2. Plans 425, 475–480 disclose its omission after the figures, yet call the result line 37. Ask whether a penalty will be entered or required, or label this a balance before penalty. See also blind fact `penalty`.
* **Blindness at year end.** A person totally blind on December 31 whose sight was restored before answering “Are you blind?” can truthfully say no. At $100,000 profit the single deduction is $18,150, taxable income $59,828, income tax $7,874 and total $22,003, $363 below the result. See `usc/sections/s63.txt:81–89`, instructions 4126–4132, 4345–4373 and table 725. Use the date and the statutory vision tests.

### 4. The childless credit threshold does not screen every person without dependents

Plans 396, 424, 457. A 40-year-old with $30,000 profit, no children or dependents, lives all year in the US with an unmarried 18-year-old sister who provides over half her own support. Assume valid SSNs, no competing claimant, no other complication and no Schedule 3-A reduction. She fails the dependency support test but can qualify her sibling for the earned income credit. Instructions 1873, 5078–5144, 5816–5828, 5858, 5910–5911 and table 1569. I got $27,881 adjusted income and $5,181 due. The one-child column gives $3,790, leaving $1,391 if claimed.

This is a risk of missing a benefit. Someone who already wants that credit should say yes to “another credit”, and line 27c permits declining it. I do not count a deliberate decline as a wrong result. Name the credit and ask about qualifying relatives independently of dependency. Also exempt the two modeled taxes explicitly from “anything else on Schedule 2” (`f1040s2-2026.raw.txt:34,43`).

### 5. Two public Form 8995 rules omit the facts that make their answers true

`proofs/TaxKernel/Federal/Return.lean:63–68,128–140`. Ran `Form8995Allowed(5000000,0) → 1` and `Form8995Minimum(5000000) → 40000`. Both have zero registered conditions. A patron of a specified agricultural cooperative cannot use the simple form even at $50,000 of taxable income. A passive owner with $50,000 of qualified income and no active business gets no active minimum. See `f8995-2026-draft.txt:57–61,107–112`, instructions 4241–4256 and `usc/sections/s199A.txt:250–261`. The theorem fixes a threshold and a dollar test. Its explanation claims full permission. Add conditions or inputs. Plans 401 and 404 already refuse these cases.

### 6. A repeated mistake survives the proof. A wrong result field survives without even changing the specification

In `proofs/TaxKernel/Business/Freelancer.lean:65–96,267–314`, `freelancer_refuses` really binds the listed input positions to zero on success. Deleting a question from the list changes the proposition too. `freelancer_amounts_in_scope` gives three necessary bounds. Neither proves that a valid case succeeds. `answered_in_range` at 33–38 requires an empty condition list, narrower than the prose about every applicable guard.

`freelancer_correct` fixes 19 named values in a successful Lean environment. It uses 24 step equalities in the proof. The conclusion omits receiptsLine, expensesLine, standardAmount, businessIncome and otherTaxesLine as individual outputs. It says nothing about the English questions, form references or which exported field receives which number. The second computation has its own rates and rounding arithmetic, but shares `tableRowOf` with the specification of `lineTax_correct`. The executable midpoint is separately defined. The formulas in `forms_lines` follow by substitution and reflexivity. They do not supply another reading of the law.

I planted the following faults separately unless described as paired. Go tests were `mise x -- go test -count=1 ./tax/freelancer ./server ./freelancer/...`, also `./kernel` on the field swap. The page tests render HTML in Go. I did not drive a live browser.

| Fault | What noticed |
|---|---|
| Plans 472, replace `se + more` with `se + zero` | Unused variable warning and kernel type mismatch for otherTaxesLine at `freelancer_correct`, line 275. |
| Keep that edit and also use zero for the addend in `returnByForms`, `forms_lines`, and premise v20 of `forms_follow`, removing rewrite e19 from the total proof | Lean passed. After emission `TestBlindCases` found 416 differences and `TestLinesExplainThemselves` failed. `TestSoftware` passed because the additional tax itself was still computed and the total is never compared. At $228,269 profit, total fell from $59,639 to $59,542 and $1 due became $96 overpaid. See `f8959-2026.txt:39–49` and `f1040s2-2026.raw.txt:43,97`. |
| Plans 475–476, swap only the field strings Overpaid and BalanceDue | Lean, kernel, server and page passed. Only `ExampleRun` failed. $2,366 due became $2,366 overpaid, with correct individual lines. See positional construction in `Business/Print.lean:74–89`. |
| `tax/freelancer/run.go:33`, copy BalanceDue into Overpaid | Only `ExampleRun` failed. |
| Same line, always return zero for Overpaid | All passed. At $120,000 receipts, $20,000 expenses and $23,000 paid, the correct $634 on line 34 disappears from the summary. |
| `run.go:70`, take wages from tips | `TestQuestions` failed. This is a useful check of the input mapping. |
| `freelancer/ui/form.go:298`, force only wages false | All passed. An explicitly checked wage box can yield a calculation. |
| `form.go:305`, take payments from expenses | All passed. The first example sends $10,000 in place of $12,000 and implies $6,645 due instead of $4,645. |
| `freelancer/ui/result.go:114`, display total tax as balance due | All passed. The example would show $16,645 due. |
| `result.go:120`, delete the warning under the figures | All passed. |

Compare all three result fields to the corresponding line IDs on every accepted case, including overpayments. Assert independently supplied inputs and outputs in the rendered example and test every tick through to refusal. `ui_test.go:122–168` uses the response of the page itself and searches the remainder of the document for amounts. A correct amount elsewhere can hide the wrong one in the headline.

### 7. The comparisons reproduce. Their coverage and independence need narrower descriptions

* **Blind calculator.** I pointed its local law directory at the archived publications and called `calc` again on every saved input. All 3,000 dictionaries matched, with 3,000 distinct profits. I located all 166 fact quotes, mapping `usc-N.txt` to `usc/sections/sN.txt`. The brief requires isolation, gives the three totals and much of the method, and even specifies which table to parse. A separate table lookup, the correction of the brief's Form 8959 line 13 to line 18, and the $433 disagreement support a separate implementation. The files cannot establish what the author saw, its model identity or the order of writing. The blind author's notes assume age 22 for low earners, omit separate Schedule C lines 2, 4, 6 and 30, and identify the 2025 Form 8995 instructions. The external programs assume age 40. The case generators named in the notes are absent. Replaying saved answers is possible. Rebuilding the sample from scratch using those commands is not.
* **How many lines?** `tax/freelancer/freelancer_test.go:44–88` really made 50,540 equal comparisons. Form 8995 line 17 and 1040 line 13b both check businessDeduction. That is **19 distinct IDs per accepted case, 48,013 distinct case/ID pairs**. Of 24 displayed rows, receiptsLine, expensesLine, netEarnings, taxableBefore and businessIncome are absent. I additionally checked the last three against 8959.13, 8995.11 and, under these assumptions, 1040.11a, with no differences. The stored Go test does not call Python. It also has no independent cent inputs because the blind cases start in whole dollars.
* **Tax programs.** Reran `bench/return/software/run.py` with the two documented environments. Both files matched byte for byte. Each supplied 3,000 profits. Each comparison skipped the six amounts for 473 refusals and checked **15,162 amounts**, all within tolerance. `software_test.go:32–70` allows $2 for adjusted income, self-employment tax, business deduction and additional Medicare, $3 for taxable income, and $8 for income tax below $100,000 of engine taxable income, $2 otherwise. At $99,302 profit the programs give $60,949.23 taxable and $8,120.83 income tax, against $60,950 and $8,127. That reproduces the $6.17 maximum. The highest single rate below $100,000 is 22%, so 24% is a conservative allowance. The first commit I found, `0b82c70`, already contains tests and results. I could not verify when tolerances were fixed.
* **Reason for 245 versus 473.** Tax-Calculator 6.8.5 simulates whether the person claims the credit (`taxcalc/calcfunctions.py:3308–3315`). In a separate diagnostic run I changed only `eitc_claim_prob_scale` to `9e99` for 2026 with `policy.implement_reform`. **All 473** then had positive credit, 228 changed, and none of the six other columns changed. PolicyEngine-US 2.239.25 already gave 473. These counts measure model outputs, not eligibility findings. As a control I zeroed both saved credit columns in a disposable copy. `TestSoftware` still passed. It checks only that a positive credit implies refusal. Both suites accept as few as 2,000 comparisons. Assert the input set, counts, source versions and scanner errors.
* **Table.** `TestTaxTable` reproduced 2,059 distinct rows, four statuses, first and last whole dollar. The first two rows are vertical in the extraction. The third, $15–24, is horizontal but excluded by the width filter. I checked $0/$4, $5/$14 and $15/$24 separately in every status. All 24 calls matched $0, $1 and $2 respectively (table 59–71). Add those to the test before claiming every cell in `Return.lean:162` and `Freelancer.lean:273`.
* **Reader.** I replayed the 240 saved sets of answers, filling new flags with false to use the current amount checks. I reproduced 155 question refusals, 12 amount refusals, 17 accepted with a noticed assumption and 16 accepted without one among 200 labelled out. Among 40 labelled in, 38 calculated and two were refused. This checks the tally of a model's choices for 33 questions. It gives no measured sensitivity for 38. A notice means the reader model predicted someone would notice an assumption.

### 8. The page shows a real warning, but a second set of amounts has none

The desktop screenshot is informative. The header warning at `freelancer/ui/app.go:50–54` is out of sight. Directly below $16,645 and $4,645 there is a legible “For an invented or simplified case. Do not file this.” The sticky summary at `form.go:332–335` and `theme.go:116–118` repeats both amounts without qualification, also as a live status. Put “Demo only. Do not use for filing.” at both sets of figures. Move the penalty exclusion there. The assumptions come after 24 rows. The screenshot also shows the old territory question. Refresh it after the questions settle.

* `README.md:14–17`, `site/ui/record.go:45–51`, `freelancer/README.md:3–13`, `ui/app.go:47–54,71–78`. Replace “every line” and guaranteed refusal with “24 calculation rows for one simplified case. The engine refuses the exclusions it asks about and checks several amount limits.” For example, 1040 lines 9, 10, 24c and 33 are absent even when nonzero. Eleven rows have no Rule or Law and stop at arithmetic (`result.go:205–206`). Only the kernel rules and plans are printed from Lean. The linked screenshot and repository warning are useful. `site/ui/home.go:60–75` recounts earlier errors. It makes no separate freelancer accuracy claim.
* `bench/return/README.md:3–18,25–28` and `site/ui/record.go:49`. Say “20 comparisons on each of 2,527 returns, all equal. Six amounts per accepted case within stated tolerances against each program.” The site extracts its numbers from prose, so update the patterns too. Whole-dollar reporting is optional (instructions 2595–2607, `usc/sections/s6102.txt:6–9`). The engine chose it. The notes in `Return.lean:5–9` should also distinguish the draft Form 8995 from final forms.
* `freelancer/ui/dev.go:23–25` says refused totals are zero. The JSON I marshalled omitted result and lines entirely. `form.go:89` and the request comment mention only 1040-ES. Include applied 2025 overpayments per `f1040-2026.raw.txt:126`. Ask separately about extension payments even if someone already included them in the total.

### 9. A wrong city can still get through when the helper supplies the label

`server/server.go:112–149` correctly rejects bare choices and conflicting labels. `api/api.go:67–79` derives the label from the destination list. I carried Miami Beach's electricity index 17 into `api.Eval` for water on $100. It supplied Miami Lakes, the real route accepted the pair and returned 1,000 cents. Looking up Miami Beach in water gives 15 and zero cents. Electricity's Miami 16 becomes Miami Gardens in water, but both happen to return $10. This is a caller error the helper blesses. I did not find a bypass with an intact conflicting label or show that the live selector makes this mistake. Take the user's original label as input and derive the index in the destination list.

`tools/choicecheck.py:7–9,22–39` reported 30 handovers and zero mismatches. It reads only `rules.sexp` and registry entries, never `plans.sexp`. I supplied one extra electricity-to-water call in memory by intercepting the text read. Passing place directly gave 31 and one mismatch, exit 1. Passing a let alias, `(+ place 0)` or `(min place 28)` gave 30 and zero, exit 0. The last stays within the water range while preserving the wrong 17. This tests the checker, not compilation of an altered rule. Track choice origins through expressions, helpers and plan inputs, or fail on unverified transfers. Narrow the docstring until then.

## Further attempts that held

I ran these with all answers no. Unless stated, profit equals receipts with no expenses or payments. References are to `f1040sse-2026.txt:48–92`, `f8959-2026.txt:39–49`, `f8995-2026-draft.txt:60–61,102–112`, instructions 4241–4256 and 12642–12645, and table 108, 1032, 1105–1106.

| Profit or case | Attempt and observed result |
|---|---|
| $433 | Exact 92.35% is $399.8755. The blind calculator rounds to $400 and charges $62. The plan uses the exact cutoff, then refuses for low income. No accepted comparison resolves this disagreement. |
| $21,025 | $2,971 self-employment tax, $1,486 deductible, $19,539 adjusted income. Refused. The last childless table band gives an eligible person $2. |
| $21,026 | $19,540 adjusted income, $2,752 taxable, $276 income tax, $3,247 total. Accepted. The saved blind cases jump from $19,351 to $19,849 of adjusted income across this boundary. |
| $151,825 and $151,826 | Taxable income $99,999 and $100,000. Income tax $16,707 and $16,712. The switch to the worksheet includes equality. |
| $199,783 | Net earnings round to $184,500. Social Security is $22,878 and Medicare $5,351. |
| $216,567 and $216,568 | Net earnings $200,000 and $200,001. Additional Medicare rounds to zero in both. |
| $216,627 and $216,628 | Excess $55 and $56. The 0.9% amounts round to zero and $1. |
| $232,401 and $232,402 | Before the business deduction, $201,750 is accepted and the next dollar refused. At the limit, $161,400 taxable, $31,334 income tax, $132 additional Medicare, $60,568 total. |
| $120,000 receipts, $20,000 expenses, $23,000 paid | $22,366 tax, $634 overpaid, zero due before any penalty. Line 34 does not determine how much is refunded. |

## Verification and limits

I worked in a disposable archive excluding the law-change experiment. I used the pinned Go through mise, the documented Python environments and the shared Lean lock with `-j1 -M8000`. I reused compiled dependencies, checked `Federal/Return.lean`, rebuilt Plans and Correct and checked Freelancer. I used the project's Lean plan printer for the changed plans. After restoring the sources in the copy, the resulting Go plan and plan descriptions matched the repository byte for byte. Kernel, server, freelancer engine, page and reasons tests passed on the original. I did not run the entire repository build, inspect the excluded experiment or independently establish the historical isolation of any author.

## Answers of the lead

Accepted: all 9 findings. Rejected: none. Findings 2 and 9 are repaired; 6, 7 and 8 are repaired except for the parts named; 1, 3, 4 and 5 are open and in the order for version 3 of the engine.

1. **Accepted, open (version 3).** Community income after a divorce and a death during the year become questions. This is the most serious point: 38 honest answers, and a wrong amount without a warning. It also shows what a hidden set of invented people cannot show, because its author did not think of these cases either.
2. **Accepted, repaired.** `tax/freelancer/decode.go` reads the JSON itself. An amount that is missing, null, a fraction, a text, given twice or misspelled is refused with code `invalid`. A null answer counts as not answered. `TestFreelancerJSON` in `server/server_test.go` sends 13 such requests as raw bytes. A zero must now be written.
3. **Accepted, open (version 3):** receipts before refunds on line 1, the penalty on line 37, blindness on the last day of the year. The words beside the figures now say that the penalty is not included, and the help texts name refunds to customers and overpayments applied from 2025.
4. **Accepted, open (version 3).**
5. **Accepted, open (version 3).**
6. **Accepted, tests repaired, theorem open (version 3).** The three result fields are compared with the blind calculator on all 2,527 accepted cases; the swap and the constant zero now fail there. `TestHeadline` types two cases and looks for the figures where a reader looks, with amounts from the blind calculator written by hand. `TestEveryTick` ticks each box alone and checks the whole request. The four planted faults of the page were planted again: all four are caught. A mistake repeated in plan and specification can still pass Lean; the outside comparisons are the defense, and we say so.
7. **Accepted.** Repaired: 22 comparisons per return (net earnings and the amount before the business deduction are new), 55,594 in all; the first three rows of the Tax Table; exact counts, including the number of returns with a credit, for both tax programs; the reason for 245 against 473; the text of `bench/return/README.md`. Not repairable: the program that drew the cases is lost, and git cannot show that the tolerances came before the run. Both are now said there. Open: independent cases with cents (version 3).
8. **Accepted, repaired** except for the screenshots, which are taken again with version 3. Both places with amounts carry the warning. "Every line" and the promise of a refusal are gone from README, site and page.
9. **Accepted, repaired.** `api.Rule.Choose` finds the number for a label, `Eval` says where its numbers must come from, and a test carries Miami Beach from electricity to water. `tools/choicecheck.py` now reads the plans too, follows aliases and conditions, and fails on arithmetic with a choice. It checks itself with six planted faults, among them the reviewer's. Result: 58 handovers, no problem. It does not see the callers in Go.
