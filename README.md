# Provenue

**Business taxes where the Go code is printed from rules that Lean proofs are about.**

[![verify](https://github.com/monstercameron/provenue/actions/workflows/verify.yml/badge.svg)](https://github.com/monstercameron/provenue/actions/workflows/verify.yml)

Provenue is an experiment. It takes the taxes that three governments (the United States, Florida and Miami-Dade County) put on one business,
states each rule in [Lean 4](https://lean-lang.org), proves properties about it, and prints Go source from the same rule.
An [HTTP API](api/README.md) and a small tax portal sit on top.

The question behind it: if AI agents can now write proofs, should ordinary business software be backed by them?

**[The final report](docs/REPORT.md): do proofs suffice without a human, and are they better?** In short: no, and not shown. Proofs made the program equal to what the agents had written down. They did not make what was written down equal to the law, and neither proofs nor strong tests came out ahead overall.

**[Project site](https://monstercameron.github.io/provenue/)** · **[Demo in the browser](https://monstercameron.github.io/provenue/demo/)**: run an invented company whose software asks the proved rules before it hires, buys or pays ([how it works](demo/README.md))
**[A freelancer's federal return for 2026](https://monstercameron.github.io/provenue/freelancer/)**: five amounts and 66 questions in, the calculation row by row with its reasons out, or a refusal for the exclusions it asks about ([how it was checked](bench/return/README.md))

> **Not tax advice, and not for filing.** A proof shows that code matches a written specification. It cannot show that the specification reads the
> law the way a court or tax agency would. No tax professional has reviewed this work.
> The law is the law as downloaded on December 22, 2026. Later changes are not included.

![The portal showing why a number is what it is: the inputs, the result, the words of the law and what is proved](web/screenshots/why-this-number.png)

## What came out so far

**Cost.** The first two hours, AI agents directed by one person: 2.0 million tokens written, 397 agent-minutes, for everything including research, portal and benchmarks ([table](devlog/EFFORT.md)).

**Benefit: not shown yet for the main question.**

- Two ordinary Go versions of 18 functions, about four minutes each, gave the same answers as the proved kernel, apart from one case on which the law is silent. The kernel needed two corrections to get there. One was a rule that was
  wrong despite a valid proof: Lean shows that the code matches our reading of the law, not that the reading is right.
- Twenty of the hardest rules were written again by an agent of another provider, from the law and our list of inputs. The comparison found no wrong calculation of ours. One of our input labels was, in a way that could have cost a user thousands of dollars, and no theorem could notice it ([details](bench/hard20/README.md)).
- **The weak side is the reading of the law. For 40 of 322 proved rules, or the code that calls them, a wrong result was recorded for some real case** ([comparison with blind lists of facts](research/facts/README.md)). Of 225 theorems drawn at random, 54 are false as statements about the law, though every proof is valid ([round 1](research/theorem-checks/round-01.md), [round 2](research/theorem-checks/round-02.md), [round 3](research/theorem-checks/round-03.md), [round 4](research/theorem-checks/round-04.md), [round 5](research/theorem-checks/round-05.md), [round 6](research/theorem-checks/round-06.md), [round 7](research/theorem-checks/round-07.md), [round 8](research/theorem-checks/round-08.md), [round 9](research/theorem-checks/round-09.md)). The rounds drew from different states of the project and had different readers, so they do not show whether the repairs lowered the share. A more systematic method was tried: an account for every line of a section ([order](research/process/paragraph-ledger-task.md)). For the Florida sales and stamp taxes it lists 160 cases that our rules get wrong or may get wrong without asking. A reviewer confirmed 21 of 30, refuted none, and found further gaps behind 5 of 30 lines that were marked as settled ([review 011](research/reviews/011-florida-ledger.md)). For four federal payroll sections it lists 63; 25 of 25 were confirmed, but six gaps that we knew were marked as covered ([review 013](research/reviews/013-federal-ledgers.md)). Most of these gaps are not repaired yet.
- An earlier look had said the same. Another AI agent, which had not written them, drew 40 rules at random from those without other evidence and worked them by hand from the statutes. For 20 of them the result is wrong in some real case, almost always because our rule or its
  description leaves out a condition ("only if more than half the students are in the United States"). All of these rules have valid proofs. The other 19 were right, one could not be settled ([review 003](research/reviews/003-reading-of-the-law.md)). The 20 rules were changed afterwards; what is still open is listed there.
- When small faults were planted, the quick tests of the ordinary versions missed 6.7% and 7.9% of the visible ones, the proofs 1.3% ([first run](bench/mutation/RESULTS-first-run.md)), and none of 396 new faults after the theorems were repaired. **Then an agent that had seen the earlier misses wrote strong tests for the ordinary versions, in 40 minutes with all trial runs. They miss none either** ([details](bench/mutation/RESULTS.md)). On this measure proofs show no advantage over good tests.
  Faults of other kinds (shared state, clock, floating point, odd pay periods) did pass the strong tests, 6 of 20; the rule language cannot express some of them. The price: proofs also break on most edits that change no sampled answer.
- Some errors that reached a page were in proved rules, others in the code that calls them (wrong city, wrong period, wrong year), where there was no proof. **When those decisions were moved into Lean, more errors came out**: the employer's payroll taxes were rounded on each paycheck
  and multiplied by the headcount, but the form taxes the quarter's wages of all employees. For 1,000 people at $5,000.90 a week, Medicare was $233.07 too low for the year. A request without a city silently got Miami's rates ([notes](research/notes-business-layer.md)). The writing down of each decision with its source found them, not a failed proof.
  Which taxes apply, over which period and in which city is now decided by plans in Lean for a paycheck, a payroll year, a sale, a closing, a property and a business year. They still leave out questions ([review 005](research/reviews/005-business-layer.md)); reading the request, the pages and the calendar of due dates are ordinary code.
- Proofs document some cliffs in the law and small breaks in official tables ([notes](proofs/PROOF_NOTES.md)). We noticed most of them while reading and calculating, and proved them afterwards.

**The test on changing law: no benefit seen.** Nine pairs of AI agents brought 18 functions up to a changed law, with proofs or with strong tests ([results](bench/update2027/RESULTS.md), [audited](bench/update2027/runs/AUDIT.md) by an outside agent; [design](bench/update2027/DESIGN.md), published before the first run).

- The real law of 2027, mostly new numbers: all ten runs got everything right.
- An invented act that changes how taxes are computed: all four runs with strong tests got everything right. With proofs the stronger model did too, but **the weaker one failed to finish in two of three runs**. Its rules were almost all right: one run did not finish its proofs, the other was refused by an overflow check of ours that is too strict.
- No run on either side delivered a wrong function whose own checks passed. We compared finished work and did not count mistakes that a check caught on the way. Nine pairs are too few to name a winner.
- Then 166 typical update mistakes were planted in finished programs. When the author repeats the mistake in the theorem or the expected value and quotes a real passage for it, the strong tests noticed all 156 comparable cases and the proofs all but one, last year's Social Security wage base ([planted mistakes](bench/update2027/planted/README.md)). The tests had an official worked example for it; the proofs did not.

**Scope.** 400 tax rules, 1,877 legal constants and 1,333 conditions under which a rule applies, each constant and condition with a quote that a script finds in the archived law. 49 rules have no condition yet. A review found that many conditions could not be answered by an owner ([review 007](research/reviews/007-repairs-and-claims.md)). Those of 227 rules were read again and mostly rewritten ([notes](research/process/repair-F-notes.md)); those of the federal payroll, income, business and penalty rules were written later ([notes](research/facts/compare/notes-C.md)). A second review drew 25 of the rewritten rules: 14 hold up, 10 still give a wrong amount in an excluded or special case, and 1 turns an ordinary case away ([review 010](research/reviews/010-conditions.md)); the examples in findings 6 through 20 now have regression cases. The API gives no amount of a single rule until its conditions are answered. The pages for a sale and for a purchase ask as well; the pages for a paycheck, a payroll year and a business year give the amount and list beside it what they did not ask ([what is open](research/notes-business-layer.md#left-open-at-the-end-of-the-project)). 219 of 260 researched topics (taxes, fees, penalties, due dates) have at least one rule ([list](research/COVERAGE.md)); many rules share a few simple
shapes. We compared 26,845 rows across 65 rules ([report](bench/compare/REPORT.md)). The 18,355 IRS withholding table rows check transcription and arithmetic against the publication used to write the withholding rules. Excluding rows from a rule’s own source and 168 disputed calculator rows leaves 8,283 rows across 58 rules, 32 with three rows or fewer. In all, 13,890 rows are equal to the cent. Most of the other agreements come from tables printed in whole dollars. Among undisputed rows, 2 rows differ. The county’s printed total differs by $1.75 and Lexifina’s total for special-rate sales differs by $7.69 because it assesses the amusement-machine tax on top of gross receipts. It is a weak alarm: a reviewer planted errors in the code, and the version of that time noticed 48 of 75 ([review 012](research/reviews/012-outside-comparison.md)). The current comparison noticed 62 of 75 planted errors ([mutation report](bench/mutation/OUTSIDE.md)), but it was repaired with exactly these errors in view. For 315 rules there is neither an outside result nor a second reading of the law by somebody else ([evidence for each rule](research/EVIDENCE.md)). This is not the first tax law in Lean ([prior work](research/prior-work.md)).

## Try it

Tool versions are pinned in `mise.toml` (Lean 4.37.1, Go 1.28rc1).

```sh
mise install
make portal && bin/provenue -addr 127.0.0.1:8080    # then open http://127.0.0.1:8080
```

In the portal you can work through a business year, one paycheck, one sale or one property purchase, and use a calculator for every single rule. Beside each tax, "Why this number?"
shows the inputs, the law and summaries of the main theorems.

From Go, the kernel is an ordinary package without dependencies. Amounts are whole cents:

```go
tax, err := kernel.FederalCorporateIncomeTax(10_000_000) // $100,000.00 of taxable income: 2100000, which is $21,000.00
```

## Check it

```sh
make verify    # prints the kernel again from the proofs, then: axiom audit, all quotes, notes, Go tests, outside comparison, portal
git diff --exit-code -- kernel    # the committed kernel is exactly what the proofs print
```

The quote check finds the words in the saved law. It cannot see whether a condition says the same as its quote: a reviewer turned one around and everything passed ([review 007](research/reviews/007-repairs-and-claims.md)).

GitHub runs both, except for the portal build, on every push to `main`.

## How a number gets from the law into the program

```
law/            statute, regulation or official table, saved with address and SHA-256
  │  quotes, checked by a script
research/       records of the taxes: rate, trigger, rounding, exceptions
  │
proofs/         Lean: constant (with its quote) → rule → theorems
  │  printed, then parsed back and compared
kernel/         generated Go, standard library only
  │
tax/            business scenarios: a paycheck, an invoice, a corporate year
  │
server/  web/   API (GoWebFrameWire) and portal (GoWebFrameWerks, GoWebFrameWidgets)
```

`proofs/TaxKernel/Sound.lean` gives each rule two meanings: exact integer mathematics, and Go's 64-bit arithmetic with wrap-around and
truncating division. The theorem `range_sound` shows that the two agree for every input in the rule's declared range. A theorem about the
mathematics therefore also holds for the Go code, *if* the model of Go, the printer and the compiler are right. These parts are trusted and tested, not proved ([list](proofs/STRATEGY.md#what-is-trusted)).

## Where to look

| | |
|---|---|
| [docs/REPORT.md](docs/REPORT.md), [docs/WORKFLOWS.md](docs/WORKFLOWS.md) | The final report, and the workflows as pictures |
| [bench/update2027/RESULTS.md](bench/update2027/RESULTS.md) | The law-change experiment: results, every run, and the design written before it |
| [proofs/STRATEGY.md](proofs/STRATEGY.md) | Which properties were proved, and why these |
| [proofs/PROOF_NOTES.md](proofs/PROOF_NOTES.md) | The main theorems: the law, the meaning, the reason, the limits; and a list of the lemmas behind them |
| [devlog/DEVLOG.md](devlog/DEVLOG.md) | Decisions, mistakes and results, with times |
| [devlog/EFFORT.md](devlog/EFFORT.md) | Time and tokens for each agent |
| [research/](research/) | The tax records, notes on conflicts between sources, prior work |
| [bench/](bench/) | Outside comparison, differential test, planted faults, twenty rules written twice |
| [research/reviews/](research/reviews/) | Reviews by adversaries, with our answer to each point |

## License

Code is under the [MIT License](LICENSE). Files in `law/` were published by governments and collected from the addresses listed in
[`law/MANIFEST.tsv`](law/MANIFEST.tsv). Some contain material of others, whose rights remain. No rights are claimed in any of them.
