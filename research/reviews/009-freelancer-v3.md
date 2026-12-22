# Review 009 — Freelancer return v3

December 22, 2026, commit `e79b30b`, `us-freelancer-2026.v3`. Independent adversarial review after 001–008. This is a review of a research demonstration, not tax advice. I used the repository's archived law and no new reader data. Amounts below are dollars unless marked as cents. Unless specified, assume an active single US sole proprietor, age 40, one business, no other income, no dependents, no special facts, no payments or expenses, and all 56 answers false.

**Yes, an honest set of answers can give a wrong line.** A 10% SEP agreement can pass the questions and get the 25% plan's maximum. Following the page's health insurance instructions can also raise total tax by $2,112. I would fix the collection of facts before relying on the demonstration to explain the deductions.

Paths below use `Plans` and `Freelancer` for `proofs/TaxKernel/Business/Plans.lean` and `Freelancer.lean`, and `Return` for `proofs/TaxKernel/Federal/Return.lean`. Statutes are in `law/federal/usc/sections/sN.txt`. Publications are in `law/federal/pubs/`. “560” means `p560-2026-draft.raw.txt`, “instructions” means `i1040gi-2026-draft.txt`, and “table” means `i1040tt-2026.raw.txt`. The 2026 Form 8995 and its instructions are also drafts.

## Findings, most serious first

### 1. A lower-rate SEP gets a maximum that is $10,138 too high

`Plans:429,477–479`, `Return:86–93,217–227`, `Freelancer:155–160`, `freelancer/ui/form.go:91`, `research/notes-freelancer-deductions.md:56`.

Take $100,000 profit and a written agreement allowing at most 10% of compensation. The owner contributed $8,448 on time. The answer to the compound question is **no**. The rate is below 25% but the contribution is within it. I got $92,935 of worksheet earnings, $18,587 on “Most that can go into a SEP” (step 21), $8,448 on Schedule 1 and total tax of $20,881.

IRC 408(k)(5) at 236–239 requires the written allocation formula. The owner's reduced rate is 0.090909 in the very example for a 10% plan (560:1178–1195,4411–4419,4435–4461). Step 5 gives $8,448.63 to the nearest cent, step 6 gives $36,000 and step 8 gives $72,000. Step 21 is **$8,449** on the project's rounding. The deduction and total for $8,448 are fine. The reported maximum is wrong. Even the rule conditions admit this case, while the proof note assumes a full-rate plan. With $10,000 contributed, someone comparing against 10% of the unadjusted profit could also wrongly answer no and get a $10,000 deduction and $20,606 total. That case needs review for an excess.

**Repair.** Ask for the agreement's rate and compute the reduced rate and compensation cap, or refuse any lower or unknown rate before claiming a personal maximum. A statutory ceiling alone should be labelled as such. Explain that 25% applies after deducting the maximum contribution. At $5,000 actually contributed, 25% of the remaining $87,935 is $21,983.75, which is not the displayed $18,587.

### 2. The form tells some owners to remove deductible health insurance

`freelancer/ui/form.go:90`, `Plans:420,425–426`, `Return:95–104`, `proofs/AMBIGUITIES.md:35–36`.

A financially independent 24-year-old earns $100,000, has no job or dependents, and pays $12,000 for a qualifying individual policy under the business, off the exchange. Stipulate that the owner was eligible all year to join a subsidized plan through a parent's job, declined it and got no reimbursement. The parent is neither a dependent nor an employer of the owner. The help says to leave out months when **an employer** helps pay for a plan the person could join. Following that instruction gives zero premiums. There are now no months in the entered premiums to flag. Entering the full amount and answering yes instead gives a refusal telling the person to remove those months.

IRC 162(l)(2)(B) at 127–130 and `f7206-2026.txt:14–22` list whose employer counts. A nondependent parent's employer is outside that list. The individual's own policy qualifies under `i7206-2026.raw.txt:13–18,104–116`. This case does not depend on the treatment of former employers.

| Amount | Following the help | Keeping eligible premiums |
|---|---:|---:|
| Schedule 1, line 17 | $0 | $12,000 |
| Adjusted gross income and qualified business income | $92,935 | $80,935 |
| Business deduction | $15,367 | $12,967 |
| Taxable income | $61,468 | $51,868 |
| Income tax (table 696, 595) | $8,237 | $6,125 |
| Total with $14,129 self-employment tax | $22,366 | **$20,254** |

**Repair.** Name the relevant employers in both the help and question. Ask about eligibility for any part of a coverage month, including a qualified small employer health reimbursement arrangement, even if unused (instructions 44117–44133). Distinguish eligibility for long-term care alone from eligibility for ordinary coverage (`i7206-2026.raw.txt:211–223`). Separate a conservative refusal about a former job from a direction to discard the premium as legally ineligible.

### 3. “What you pay into your own SEP” can include a personal IRA deposit

`freelancer/ui/form.go:91`, `tax/freelancer/freelancer.go:27–30`, `Plans:427–432,436,478`. This is a dangerous reading of the input. It does not require an arithmetic error.

Take $120,000 profit and one traditional SEP IRA whose custodian accepts both kinds of payment. The owner makes a $5,000 employer contribution and a separately designated $7,000 regular personal IRA contribution to the same account. There is no **other** account, no salary deferral and no Roth payment. An owner reporting the $12,000 deposited and answering no about “another retirement plan” gets $12,000 on line 16, $99,522 adjusted income, $66,738 taxable and **$26,348 total**.

IRC 404(h)(1) at 141–149 covers employer contributions. See also IRC 408(j)–(k) at 210–216, 560:971–976,1231–1243 and `cfr/t26/part1.txt:147154,147371` under `law/federal/`. Only $5,000 goes on line 16. The owner is covered, and $106,522 exceeds the $91,000 Single cutoff for the separate line 20 IRA deduction (instructions 44301–44318,44346–44388). With no other adjustment, taxable income is $72,338 and total tax is **$27,580** (table 758,766 plus $16,956). The $1,232 difference survives all the amount tests. Reporting the nondeductible contribution is outside this demo.

**Repair.** Specify employer contributions under the business's written SEP agreement, and ask separately about personal deposits even to the same account. Ask whether the agreement exists or will be set up by the deadline (560:938–955,1059–1061). A timely transfer by itself does not establish the plan.

### 4. A refused request can become a calculation in a Go relay

`tax/freelancer/decode.go:11–28,53–69,76–81`, `tax/freelancer/freelancer.go:18–35,47–59`, `server/server.go:39–44`, `server/server_test.go:150–161`.

I used the real HTTP handler with $100,000 of receipts and $20,000 paid. The control gave $22,366 total and $2,366 due. I sent each variant directly, then decoded the same bytes with `json.Unmarshal` into a fresh `freelancer.Request`, checked the error (nil), and posted that value with the test's ordinary JSON encoder.

| Variant | Direct POST and local Run | POST of decoded value |
|---|---|---|
| `estimatedPaymentsCents: null` | Refused, invalid | Calculated, **$22,366 due** |
| `married` twice, false then true | Refused, invalid | Calculated, **$2,366 due** |
| `sepContributionCents: 0.0` | Refused, invalid | Calculated, $2,366 due |

The unexported `problems` disappear on encoding. There is no basis for filling in Form 1040 line 26 or selecting the single return in the first two cases. This affects a relay, storage round trip or retry. The direct endpoint correctly refuses them. Separately, decoding a calculated response and then a married refusal into the same Go response variable left the earlier result and 30 lines alongside status refused. A fresh decode of that refusal had neither. The test resets the variable explicitly.

**Repair.** Prevent marshaling a request containing decoding problems or return a distinct checked type. Reset on response decode or document that each decode needs a fresh destination. Test both transitions. Keep the instruction to read status first.

### 5. Rounding the deposit hides a real excess even at the fixed dollar cap

`Plans:477–479`, `Freelancer:344–353`, `Return:217–231`, `tax/freelancer/freelancer_test.go:257–259,294–302`, `proofs/AMBIGUITIES.md:33`, `tax/freelancer/run.go:165`.

Use $400,000 profit, $100,000 eligible premiums and a full-rate SEP. This deliberately extreme premium lets the high-profit case reach the end of the plan. I got $383,204 before both deductions, so the flat $72,000 limit controls. Both **$72,000 and $72,000.49** gave $72,000 on line 16, $211,204 adjusted income and $65,174 total, without warning. $72,000.50 was refused. This does not depend on how one rounds the percentage limit.

IRC 415(c) and (k)(4) at 119–128,258–259, `n-25-67.txt:28–29` and 560:1110–1121 measure actual contributions. The second deposit exceeds $72,000 by 49 cents. IRC 6102(c) at 8–9 and 26 CFR 301.6102-1(c) (`cfr/t26/part301.txt:882`) distinguish reported amounts from underlying items. The worksheet example rounds a computed amount (560:4652–4666). It does not authorize extra deposits. I am claiming an undetected excess, not a dollar of extra Form 1040 tax. The bound in `lineSep_correct` is on a contribution already within the rounded limit. The plan checks only the rounded line.

**Repair.** Compare raw cents with the dollar cap first. Separately check the unrounded rate constraint or refuse uncertain boundary cases. State and prove which quantity each check bounds. Do not direct a person who already contributed too much simply to enter a smaller amount. Flag the need to resolve the excess and possible carryover or excise tax (IRC 404(h)(1)(C), 4972(a)–(c), 560:1197–1210).

### 6. One expense total loses a Schedule C dollar and can cross the credit threshold

`freelancer/ui/form.go:87–88`, `Plans:412,466–468,487,512`, `Freelancer:146–149`.

A consultant with $110,001 receipts pays $5,000.49 in advertising and $5,000.49 for legal services. Both are fully deductible, with no missing, double or private costs. Entering $10,000.98 gives $10,001 expenses, $100,000 profit, $14,129 self-employment tax and **$22,366 total**. On a return that rounds each line, lines 8 and 17 are each $5,000. Line 28 adds those lines. Profit is $100,001, net earnings $92,351, self-employment tax $14,130 and total **$22,367**. I ran both totals. Two payments on the same expense line would instead round together. See `f1040sc-2026.raw.txt:35–36,58–71`, instructions 2595–2607 and `f1040sse-2026.txt:48–89`.

With $31,027 receipts and $5,000.51 on each of those lines I got $21,026 profit, $19,540 earned income, a calculated return and $3,247 total. With the separately rounded $10,002 expenses, profit is $21,025 and earned income $19,539. The engine now refuses. The childless credit table gives $2 to an otherwise eligible claimant (instructions 12642–12645). This is a missed screen even if the person declines the credit. It is not a claim that a credit must be taken.

**Repair.** Accept the sum of the already rounded Schedule C lines with explicit instructions, or collect the line totals separately. State that cents within one line are added before rounding. The current `c28` also includes line 30 and cost of goods when present. Name the combined input accordingly.

### 7. The questions and proofs leave gaps between an unanswered form and the plan

`Plans:447–464`, `Freelancer:65–76,355–372,406–426,431–439`, `kernel/plan_gen.go:1874–1882,1947–1955`, `freelancer/ui/form.go:171–188,292–317`.

* I ran `kernel.FreelancerReturnPlan{GrossReceipts:10000000}.Run()` with all question fields omitted. It gave $22,366. The typed plan interprets zero as an explicit no. The public package with an empty answer map refuses. The theorem really checks every listed position, but requires the caller to supply 2 for a missing answer. Use zero for unknown at the Go boundary or supply a checked constructor and direct users to the package.
* I filled the web designer example and changed the previously zero premiums and SEP to $7,200 and $10,000. All 56 answers remained present, and the summary immediately showed $14,995 total and $2,995 due on $12,000 paid. No new answers were required about those policies or deposits. A Roth contribution or a Marketplace credit should trigger refusal under the page's own rules. The example is explicitly hypothetical. This is a risk when editing it. Reopen affected groups on changing from zero to positive and flag answers inherited from an example.
* `freelancer_correct` fixes 30 values conditional on success. `freelancer_named` now checks the three named fields. Neither fixes the visible list of rows, their captions or the converse that a supported input succeeds. `forms_deductions` compares two copies of the arithmetic specification. One or both corresponding runs can refuse. For example, $400,000 alone fails the simple-form test, while the valid case in finding 5 succeeds. State the success assumptions and prove an acceptance direction against an independently enumerated set of exclusions. Check the exported row list too.

**Planted fault.** In a Go overlay I made `tax/freelancer/run.go:92` send yes for `ownWork` when premiums exceed $70,000. All requested Go tests passed. For $100,000 profit and $70,001 eligible premiums the original gives $22,934 adjusted income and $14,677 total (table 196 plus $14,129). The mutation returned refusal without a reason. The rendered summary was “No result yet. Not answered: .” The adapter silently discards a range error if it assumes the answer map already explains it (`run.go:20–30,177–193`). Fall back to an explicit internal inconsistency whenever no reason survives. Test that every refusal has a reason even when the layers disagree.

### 8. Two interface contracts break on small inputs

`tax/freelancer/decode.go:11–12,53–68`, `run.go:35–36,122–130,196–206`, `freelancer.go:102–103`, `server/server.go:39–44`.

* Adding `"extra":null` inside a complete answer object returned HTTP 200, calculated, $22,366 total and $2,366 due. The same extra ID with false was invalid. Unknown null keys vanish before the names are checked. This does not override a known yes. The contract promises refusal of unknown fields. Validate IDs before discarding nulls.
* I changed the first member of the returned `sepLimit.From` slice to `MUTATED`. The next fresh calculation now cited `MUTATED` instead of `earnedIncome` for the same $18,587 limit. `Questions()` likewise hands out the shared kernel slice. These are in-process aliases. Remote JSON recipients do not share the backing arrays. Clone both slices and test that editing a prior result or sorting a question list leaves future answers unchanged.

### 9. The page and benchmark imply evidence that the two new deductions do not have

`freelancer/ui/app.go:73–76`, `freelancer/ui/result.go:205–230`, `freelancer/gen/main.go:40–55`, `freelancer/README.md:11–14,24–26`, `bench/return/README.md:16–29`, `tax/freelancer/software_test.go:137–155`, `Return:245–252`.

* I rendered the photographer example with only the health deduction and qualified business income explanations open. There were two “The law” headings and zero quotation blocks or source links. Both rules have zero constants in `freelancer/reasons/reasons.json:1`. The citations and theorem links are present. The renderer draws passages only from constants and returns early on arithmetic. Show the operative passages, including Form 7206 lines 9–14 and the attribution regulation, and distinguish generated kernel code from the handwritten Go page. Promise citations and proofs where present.
* Neither comparison with both deductions checks `businessIncome`. In an overlay I copied the pre-deduction `earnedIncome` into that response row alone. For $100,000 profit, $12,000 health and $10,000 SEP this would report $92,935 instead of $70,935. Both `TestSoftwareDeductions` suites still passed all 17,775 amount comparisons. `TestLinesExplainThemselves` caught it. Here qualified business income equals adjusted income, and the taxable-income fifth is always at most the business fifth. Omitting a deduction **only from business income** generally leaves the final deduction unchanged. The minimum can still change near $1,000. Narrow the explanation at `Return:249` and the benchmark's wording, and compare qualified business income directly or add an explicit equality check under these assumptions.
* The benchmark's 473 refusals describe cases without the two deductions. At $21,026 profit and $10,000 premiums the engine correctly calculates with $9,540 adjusted income because earned income reaches $19,540. Qualify that sentence and say whole-dollar filing is an election. At $400,000 profit the $72,000 case in finding 5 disproves the general explanation that such a profit must be refused. Say the sample never reached it and add a successful cap case.

### 10. An income screen alone cannot establish credit eligibility or the need for every refusal

`Return:126–132,207–213`, `Plans:396,402,487`, `tax/freelancer/run.go:169`.

I got 1 from `EarnedIncomeCreditPossible(0,0)`. Worksheet B stops at nonpositive earned income (instructions 5893–5904). A 22-year-old single person without a qualifying child at $21,025 profit also receives a credit refusal even though IRC 32(c)(1)(A)(ii) at 57–60 and instructions 5203–5206 rule out that credit by age. The plan has no age-25 question. Its conservative refusal is understandable. The “exactly when” headline overstates a theorem about two upper bounds. Call it a completed-phaseout test and optionally ask age below the threshold.

Likewise a healthy 45-year-old self-supporting brother living with a 40-year-old all year is enough for `relative`, even at $100,000 profit where there is no credit either way. And “mainly” in `ownWork` is stronger than “material” (IRC 401(c)(2)(A)(i) at 464). A sole operator of an equipment-intensive business whose work is material can be refused even with zero premiums and zero contribution. Narrow the questions where feasible, and explain that some yes answers are conservative exclusions. Avoid saying every question changes a line (`Plans:388`).

## What I tried and what held

* I ran `mise x -- go test ./tax/... ./freelancer/... ./server/...` successfully. Extra probes used disposable Go overlays, the real POST helper at `server/server_test.go:20–52` and Go HTML rendering at `freelancer/ui/ui_test.go:39–68`. I did not drive a browser or rerun the external models. No reader study material was used.
* **Order and earned income.** IRC 404(a)(8)(B),(D) and (h) at 73–78,141–149, IRC 401(c)(2) at 463–469 and 560:810–826,1178–1195 support profit less the deductible half, then the owner's SEP. Solving the full-rate inequality gives one fifth before the contribution. A quarter of $360,000 is $90,000, so the $72,000 cap wins first. Form 7206 subtracts the SEP before limiting the premium (`f7206-2026.txt:39–60`). At $28,000 profit and $5,000 SEP, $26,000 premiums gave $21,022 deductible and zero adjusted and qualified business income. Premiums of $20,022 and $20,023 gave respectively $1,000 and $999 of qualified income, $400 and zero business deduction, and $3,956 total in both cases. See IRC 199A(i) at 249–261 and `i8995-2026-draft.raw.txt:616–624,697–701`.
* **Self-employment and qualified income.** IRC 1402(a)(12) at 29–32, IRC 162(l)(4) at 135–136, 560:1231–1243 and `f8959-2026.txt:38–49` support leaving both taxes alone. At $100,000 profit with $12,000 premiums and $10,000 SEP, self-employment tax stayed $14,129. I agree with including the SEP under IRC 404(h)(1) for 26 CFR 1.199A-3(b)(1)(vi) (`cfr/t26/part1.txt:94825`, `i8995-2026-draft.raw.txt:310–315,710–718`). The three deductions left $70,935, the income limit gave $10,967, and tax on $43,868 was $5,017 (table 530). Total $19,146.
* **Credit.** IRC 32(a)(2) and (c)(2) at 5–8,71–75 and Worksheet B (instructions 5816–5828,5858,5881,5911,12642–12645) support using Schedule SE line 3 less line 13 for this case. With $10,000 premiums the engine refused $21,025 and accepted $21,026. The latter has only $19,418 on Schedule SE line 6. Using that line as the starting point would screen out the wrong person.
* **Refusals and presentation.** Duplicate escaped IDs, a known null answer, duplicate answer objects, null tax year, decimal cents and a premium of the maximum signed 64-bit integer all failed closed. Trailing JSON and broken syntax returned 400. Zero receipts gave a refusal without a tax amount. Paying exactly $22,366 on $100,000 profit gave a $0 balance and an unambiguous summary. Reopening a group withdrew the result. A yes elsewhere showed a refusal and the missing group. The original photographer example correctly gives $14,995 total and $6,995 due. In a separate overlay I changed only `freelancer/ui/form.go:181` to fill the example's SEP with zero. All requested tests passed while the example gave **$15,955 total and $7,955 due**. `ui_test.go:304–330` overwrites the example's five inputs. Assert the original examples as loaded, including all five amounts.
* **Lean mutation limit.** In a disposable copy I added `(some ⟨0, 7000000⟩)` to the premiums line at `Plans:481`. The shared lock remained busy through three bounded waits (100, 150 and 110 seconds). No Lean compiler ran for this experiment. By inspection, `Business/Plan.lean:139–144,228–231` rejects $70,001 with that guard and leaves all accepted values unchanged. The conditional correctness statements therefore cannot distinguish this restriction. Whether the edited proofs compile remains unverified. The executed Go fault in finding 7 was a separate experiment.

## Answers of the lead

Ten findings: 10 accepted (the tenth in part), 0 rejected. All go into one new version, `us-freelancer-2026.v4`, together with the six people who got a wrong result in [round 3 of the reader test](../../bench/return/reader/README.md). "Ordered" is not "repaired": this table is updated when version 4 is merged. Until then the page is version 3 with these faults.

| # | Answer | Order for version 4 |
|---:|---|---|
| 1 | Accepted | Any agreement with a fixed rate below 25%, or a rate that the owner does not know, is refused by its own simple question. The row is named as the most that the law allows, not the most for this person. |
| 2 | Accepted | Help and question name whose employer counts: the owner's, the spouse's (not in scope), and that of a dependent or of a child under 27. The page never tells anybody to take a premium out for another reason. |
| 3 | Accepted | The amount is described as the contribution of the business under a written SEP agreement. A new question asks about personal IRA deposits, also into the same account. |
| 4 | Accepted | A request with decoding problems cannot be encoded again (`MarshalJSON` returns an error). Decoding a response clears the old one first. |
| 5 | Accepted | The contribution is compared in cents with the unrounded limit, and with $72,000 in cents. The second calculator (`bench/return/blind3`) refuses 11 such cases that we answer; I had called that a difference without consequence. The review is right that the excess is real even if no line changes. The refusal no longer tells the person to enter less. |
| 6 | Accepted | The page asks for the sum of the Schedule C lines as they stand on the form, each rounded, and says that cents inside one line are added first. |
| 7 | Accepted | In the plan, zero means "not stated", so an empty request is refused below the Go package too. Changing a new amount from zero opens its questions again. A refusal without a reason becomes an explicit internal error, with a test. A theorem says when the plan does answer. |
| 8 | Accepted | Names are checked before empty values are dropped; both slices are copied. |
| 9 | Accepted | The page shows the passages for the two rules without constants; `businessIncome` is compared in both software tests; the texts in the benchmark are narrowed, and a case at the $72,000 limit is added. |
| 10 | Accepted in part | The texts change: "completed phaseout" instead of "exactly when", and some refusals are called cautious. `relative` and `ownWork` are narrowed. No question about age 25 is added: it would let through a person below 25 who is refused today, for one more question to everybody. |
