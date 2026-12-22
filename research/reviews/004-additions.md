# Review 004: what was added since review 003, and what the public text says about it

Reviewed December 22, 2026, at `af0753b`, by an AI agent that wrote none of it. Experiments ran in a copy of the repository outside it (`git archive`). The running law-change experiment was not opened. No tax professional. "Ran" means a command was executed; "read" and "infer" mean what they say.

## Findings, most serious first

### 1. The demo prices 2027 health coverage with the 2026 amount. The 2027 amount is in the archive.

`law/federal/pubs/irb-2026-22.txt` (Rev. Proc. 2026-22, section 2): "For calendar year 2027, the adjusted $2,000 amount under § 4980H(c)(1) is $3,780". The demo asks `AcaPaymentNoCoverage`, which holds $3,340 (`demo/engine/decide.go:92`, `demo/engine/why.go:60`).

Ran `ConsiderHire` on the example company: "$5,845.00 for each month of 2027, or $70,140.00 for the year", and "Wait until December. Starting in October would cost $66,625.99 more." By hand, 12 × (51 − 30) × $3,780 / 12 = **$79,380**, $9,240 more. The difference in the headline becomes $75,865.99 (inferred from the printed gains).

The text is also wrong: "The one for 2027 will differ" (`decide.go:153`) and "because no other is in the rules. The page says so" (`demo/README.md:61`) present an already published, archived figure as not available. The proof of the rule is valid; the question was about the wrong year. `research/notes-demo.md:24` lists this as a mistake that was "avoided" by a note.

The headline also states a conditional exposure as a cost. It applies only if the company offers no coverage (the company's facts do not say) and an employee gets a premium credit. Better: "Starting in October could expose the company to $79,380 in 2027 if it offers no health coverage."

### 2. `proofs/PROCESS.md` describes machinery that does not exist

Ran `ls` and `grep`:

- Step 3 says second specifications are in `proofs/Spec/` and "Files in `Spec/` cannot import ours; the build checks this." There is no `proofs/Spec/`, and `Makefile` has no such check.
- "Each rule shows which of these it has" (marks). Nothing in `tools/`, `explain/`, `web/`, `server/` or `tax/` produces or shows "Answer fixed" or "Independently specified".
- Step 2 says conditions are asked by the portal before it shows an amount. There is no condition field on a rule.
- `README.md:29` and the site say of review 003: "Repairs are under way". `git log 5964b30..HEAD -- proofs/TaxKernel` is empty: no rule has been repaired. The devlog only plans it (`devlog/DEVLOG.md:613`).

Better: "This is the process we intend to use. So far only the fact lists (step 1) exist for most rules; steps 2 to 4 have been tried on one rule." and "Repairs have not started."

### 3. "The proofs caught it" means "the build broke", and the build also breaks on harmless edits

Ran five edits that change no answer on valid input, one at a time, `lake build TaxKernel` after each:

| Edit | Result |
|---|---|
| `min (v 0) (v 1)` → `min (v 1) (v 0)` in the apportionment factor | build fails (`factor_eval`) |
| swap the factors in the 4980H(a) product | fails (`aca_correct`) |
| swap the factors in `PropertyLevy` | fails (`levy_eval`) |
| `halfUp ... + extra` → `extra + halfUp ...` in withholding | fails (`withholding_eval`) |
| `max 0 covered` in the reemployment rule (never negative) | fails (`reemployment_correct`) |

5 of 5. The project's own table says the same: of changes with no visible difference, proofs rejected 68 of 74 (92%), the quick tests 5 of 46 (11%) (`bench/mutation/RESULTS.md`). A theorem that fails to elaborate has not shown that its statement is false. So "noticed" for proofs and "caught" for tests are different measures. `README.md:31`, `bench/mutation/RESULTS.md` ("strong tests and proofs are equal") and `site/ui/home.go:128` compare them without saying this.

Better: "Every visible fault made a proof or a test fail. Proofs also failed on 68 of 74 edits with no visible effect, tests on 5 of 46."

### 4. The strong tests do miss faults. "Misses none" holds for the fault kinds its author had read.

Ran: 22 faults of my own kinds in `stronga`/`strongb`, then `go test`. Two changed no answer (a $1 billion cap on annual wages that no valid input reaches; Medicare in `float64`, no difference for wages of 0 to $20,000). Of the 20 others **6 survive the whole suite**:

| Surviving fault | Witness (right → faulty, cents) |
|---|---|
| Property tax keeps its running total in a package variable | run: 8 goroutines, 201,920 wrong answers of 1,600,000; suite passes |
| Social Security wage base changes when the clock says 2027 | by reading, not run: passes today, wrong from January 1 |
| Self-employment net earnings computed in `float64` | `SelfEmploymentTax(1695330, 0)`: 239543 → 239542 (checked by calculation) |
| Sales tax uses the "ignored" second argument as surtax base when smaller | `FloridaSalesTax(100000, 10000)`: 7000 → 6100 |
| 53 pay periods treated as 52 | `FederalWithholding(200000, 53, …)`: 27340 → 27019 |
| Any count above 52 treated as 260 | `FederalWithholding(100000, 365, …)`: 24900 → 20963 |

The last two use period counts outside Pub. 15-T's table; `bench/control/SPEC.md` does not forbid them and the kernel accepts 1 to 366. Without them it is 4 of 18. The sales tax one survives although a property is named "the second argument is ignored" (`strongtest/properties.go`): it tries only two values of that argument. All 14 other real faults were caught: truncated W-4 amounts, scaled-down apportionment factors, a divide-first property levy, clamps on rates, headcounts and year-to-date, a rounded income tax.

**The same content in the Lean rules.** Ran 12 of these in a copy (W-4 truncation twice, both period faults, supplemental reset, rate clamp, headcount wrap, deed, income tax rounding, property cut, apportionment twice). **All 12 break the build.** The clock, shared-state and `float64` faults cannot be written in the rule language at all, and the ignored sales-tax argument has no counterpart (the Lean signature differs).

**Which side does better.** The proved rules, on this set: both period faults fail a theorem and are missed by tests, and three kinds of fault cannot be expressed. That advantage comes from a small pure language and from theorems that pin the whole expression, at the price in finding 3. It says nothing about misread law, nor about hand edits to the printed Go or the Go around it (not tested here). The strong baseline is good, but it has no `-race` or concurrent test, no static ban on clock or float, and samples only eight period counts.

`STRONG.md` states its limits honestly ("How to read the zero"). `README.md:31` drops them: it does not say the author had seen the missed faults, and "about ten minutes of writing" leaves out that the work took 40 minutes including the fault runs.

Better: "A suite written in 40 minutes by an agent that had seen the earlier misses catches every planted fault of nine kinds. Faults of other kinds (shared state, clock, floating point, unusual pay periods) got through it."

### 5. What the process would still let through: a real case

**The ACA payment (finding 1).** The year is not in the interface of `AcaPaymentNoCoverage`. A blind author asked for the rule of 2026 writes $3,340, agreement is proved, official 2026 examples agree, and the demo still charges it to 2027. Step 6 ("which period") has nothing that would force the caller's year to match the rule's.

**Self-employment tax.** The interface is two amounts. Author 4 modelled the exceptions (nonresident alien, clergy, religious faith) in a `Circumstances` record, but `selfEmploymentTax` calls it with the default `{}`, "a person to whom no personal exception applies" (`research/process/se400/author-4/Spec.lean:165-182`), and `Agree-4.lean` proves equality with that. The kernel rule asks none of them. So the mark would read "independently specified" while every exception the author found is dropped without a condition. This is the step 2 failure the process is meant to stop, inside its own trial.

### 6. The trial supports less than the sentences made from it

Ran `research/process/se400/run.sh`: exit 0, output identical to `result.txt`.

- `PROCESS.md`: "The current rule is proved equal to two of the specifications for every input." The theorems are about `newRule`, a copy typed into `Compare.lean`, not `TaxKernel`'s `seTax`, and for profit and wages of zero or more. By reading, the two formulas match; nothing checks it, and `run.sh` is not in `make verify`, so it can drift. Better: "A hand copy of the current rule is proved equal to two of them for all amounts of zero or more."
- "Differs by at most 1 cent in the sample": the sample has wages 0 only. I added wages of 0 to $300,000 for authors 1, 3 and 5: the largest gap is still 1 cent. Holds.
- The trial's own limits (task written after the error was known, one rule) are stated. Good.

### 7. The demo gives the wrong closing date for the instalment plan

`demo/ui/decisions.go:280` "(closed since June)" and `decide.go` "The instalment plan starts in June, so it is closed for this bill." `law/florida/statutes/txt/ch197.txt:271` (s. 197.222(1)): the application must be filed "on or before April 30". It closed after April 30. The finding "For next year … the plan first wins when the tax falls to 74%" does not say that next year's choice must be made by April 30, before that bill is known. Better: "Applications closed April 30. To use the plan next year, apply by April 30, 2027."

### 8. Other claims in the demo and public text

| Where | Sentence | Problem | Better |
|---|---|---|---|
| `demo/ui/app.go:79` | "Every tax amount and every yes or no about the law on this page comes from such a rule." | The yearly ACA figure is `12 * payment` in Go; "closed" for the plan is a yes/no from the engine (and wrong, finding 7); totals and balances are Go arithmetic | "Each single tax comes from such a rule. Totals, yearly multiples and which choices are still open are worked out by ordinary code." |
| `demo/engine/month.go:182` | "the owner would owe $32,120.16 in person" | 26 U.S.C. 6672 needs a responsible person who acts willfully; the engine passes `willful = 1` | "a person responsible for paying it over who willfully did not could owe $32,120.16" |
| `README.md:29` | "An outside reviewer drew 40 rules … and worked them by hand" | Reads as a person. It was an AI model running scripts | "Another AI agent drew 40 rules … and worked them from the statutes" |
| `README.md:32` | "The errors that reached a page were in the code that calls the rules …, where there was no proof." | False: the $433.13 error was in a proved rule shown by the portal; review 003 found errors in proved rules now online; finding 1 reaches a page through a proved rule | "Some errors that reached a page were in calling code; others were in proved rules." |
| `README.md:31` | "the proofs 1.3%" then a link to `bench/mutation/RESULTS.md` | The linked file shows 0.0% and no 1.3%; that figure is in `RESULTS-first-run.md` | Link both |
| `bench/mutation/RESULTS.md` | "On this measure strong tests and proofs are equal." | Different samples, different meaning of "caught" (findings 3, 4) | "Neither missed a visible fault of the planted kinds." |

### 9. Fact lists: 12 random quotes

Population: every object with a `quote` in `research/facts/1.json` to `7.json` (3,761, matching the README). `random.Random(20261222).sample(rows, 12)`. I read the text around each quote's first occurrence.

Drawn: apportionment exceptions; recurring item exception; FIRPTA maximum liability; large-employer averaging; protection services; §4972 rate; cigarette definition; Florida sales tax late penalty; "sales price" for remote sellers; §1375 rate; certificate interest; 2027 international air tax. All 12 quotes were found once.

**Unsupported at passage level: 0 of 12.** Judged by the quote alone, 1 of 12: entry 1 names insurance, transportation and single-sales-factor methods, and the quote only says "Except as provided in ss. 220.151, 220.152, and 220.153". The statement is right per the headings of those sections. One entry (the recurring item exception under `CorporateIncomeTaxesCombined`) is well supported and of doubtful use to that rule. A sample of 12 cannot bound the error rate below about 22%.

### 10. Checked and found right

- Late Florida return: $50 a month up to $300 with no tax due, 10% a month up to 50% otherwise, matches s. 220.801(1)-(3) (`ch220.txt:1283`). The demo's $0.50 and $300 are right. It leaves out interest on tax paid late.
- The 50-employee count: 448 past months + 150 = 598; 600 makes the company large for 2027 (26 CFR 54.4980H-2(b)(1)). December start gives 599. Right.
- November discount: $38,982.01 × 96% = $37,422.73. The 3% minimum after delinquency ($1,169.46) matches s. 197.172(1).
- Sales tax per piece: s. 212.12(10)(b) allows rounding per item.
- Not verified by hand: the instalment total of $37,703.09.

## Not done

Go wrapper code and hand edits to printed Go were not fault tested. The demo's payroll amounts and price search were run but not recomputed.

## Answers of the lead

Answered the same day. 8 points accepted, 0 rejected; points 9 and 10 ask for nothing.

1. **Accepted.** `AcaPaymentNoCoverage` and `AcaPaymentInadequateCoverage` now ask for the year. The amounts for 2027 ($3,780 and $5,670) carry quotes from Rev. Proc. 2026-22, and `aca_amounts` derives all four amounts from the formula of the statute. The demo asks about 2027 and gives $79,380. Its headline says that the
   cost arises only without health coverage. The words that no 2027 amount exists are gone. The theorem `aca_correct` was valid for the wrong question all along: the lead had read this rule, its notes and the text of the demo, and noticed nothing.
2. **Accepted.** `PROCESS.md` now opens with a table of what exists and what does not. Since the reviewed commit, conditions with passages exist (62, asked by the portal) and the 20 rules of review 003 have been repaired. The separate directory for second specifications and the marks are still being written on a branch.
3. **Accepted.** README, `bench/mutation/RESULTS.md` and the site now say that "caught" has a different meaning on the two sides, with the numbers for harmless edits (68 of 74 against 5 of 46, and 5 of 5 here).
4. **Accepted.** The six survivors are reported in README, RESULTS and on the site, together with the sentence that the author of the strong tests had seen the earlier misses. The strong tests themselves stay as they are, because they are frozen as the starting point of the running experiment. The finding is in favour of proofs for these kinds of fault;
   it is a set of 20 chosen by one reviewer and not a sample.
5. **Accepted.** Two sentences were added to the process: the year is an input or a condition of every rule with an amount that changes, and an agreement proved with the exceptions switched off does not count. Applying the first to all rules is part of the repair that follows the comparison of the fact lists. **Still open** until then.
6. **Accepted.** The sentence in `PROCESS.md` now says "a hand copy of the current rule", "zero or more" and "no personal exception". The proof about the rule itself is on the branch with the second specifications.
7. **Accepted.** April 30, in the engine and on the page, with the remark about next year.
8. **Accepted**, all six sentences changed.
