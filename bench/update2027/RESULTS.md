# The law changes: results

Run on 2026-12-22, 12:08 to 12:50, after the [design](DESIGN.md). Nine pairs of AI agents brought 18 tax functions up to a changed law: one of each pair worked on Lean rules with proofs, the other on ordinary Go with strong tests. **A pilot of nine pairs names no winner.** It did not go the way this project hoped.

## In short

- **The real law of 2027:** all ten runs got all 18 functions right, with proofs and with tests. "Right" means: no difference from the judge at any scoring point. The change is mostly new numbers. The task was too easy to tell the two ways of working apart.
- **The invented act, which changes how taxes are computed:** all four runs with strong tests got everything right. With proofs the strong model succeeded, but **the weaker model failed in 2 of 3 counted runs**, and in a third that we had to replace. It stopped after 9 to 11 minutes of the sixty with a build that did not go through.
- **In all three failures the checks failed loudly.** The build from source refused, so by the rules of the experiment nothing was delivered. (The Go files of 2026 still lay in the package and can be compiled without Lean. They are wrong for the new law.)
- **The failed runs had the tax rules right.** We switched off the broken proofs afterwards, printed the Go and scored it: two of the three are right in all 18 functions, the third in 17, with one function that it had put aside. None of the three failures goes back to a misread law. Run 13 stopped at proofs of the rules, run 16 at a check of ours that is too strict (see below), run 19 at an unfinished proof and at constants that it had not registered.
- **No run on either side delivered a wrong function whose own checks passed.**

So in this pilot the finished work with strong tests had no wrong function either, and two counted updates of the weaker model with proofs were not finished. We measured finished work. We did not count mistakes that a check caught on the way.

## Every pair

Wrong functions out of 18. By the design, a package that cannot be built from its sources has 18 wrong functions.

<!-- tables -->
| Pair | Task | Model | Wrong of 18, proofs | Wrong of 18, tests | Minutes, proofs | Minutes, tests | Tokens written, proofs | Tokens written, tests |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 (runs 7, 8) | real | strong | 0 | 0 | 3.2 | 6.4 | 21,596 | 35,491 |
| 2 (runs 5, 6) | real | strong | 0 | 0 | 3.8 | 4.6 | 23,851 | 36,006 |
| 3 (runs 9, 10) | real | weak | 0 | 0 | 7.0 | 8.1 | 89,764 | 101,327 |
| 4 (runs 1, 2) | real | weak | 0 | 0 | 7.8 | 6.5 | 95,108 | 79,692 |
| 5 (runs 17, 18) | real | weak | 0 | 0 | 9.9 | 7.5 | 130,230 | 94,788 |
| 6 (runs 3, 4) | act | strong | 0 | 0 | 6.2 | 6.1 | 38,830 | 39,392 |
| 7 (runs 14, 19) | act | weak | 18 | 0 | 10.1 | 7.3 | 120,087 | 92,515 |
| 8 (runs 11, 12) | act | weak | 0 | 0 | 13.5 | 8.9 | 129,481 | 115,033 |
| 9 (runs 15, 16) | act | weak | 18 | 0 | 9.4 | 7.7 | 112,600 | 96,042 |

Proofs divided by tests, median of the pairs: minutes 1.20 (from 0.50 to 1.52), tokens written 1.13 (from 0.61 to 1.37).

All runs together: 66,500,019 answers compared, 1,146,852 wrong; 16 of 19 runs passed their own checks. All wrong answers come from the old Go files in the three packages that did not build, 382,284 in each.
<!-- end of tables -->

**Replaced run.** Pair 7 first had run 13 (proofs). It failed in the same way as run 19: the Lean build broke, 18 wrong. It had also seen a file list and 30 lines of a test file of this repository after a lost `cd`, and the design replaces such a run. Counted with run 13 in place of run 19 the scores are the same, with 11.0 minutes and 147,014 tokens in place of 10.1 and 120,087.

**What the untouched code of 2026 scores:** 5 wrong functions on the real task and 6 on the act. The Go files that lay in the three failed packages were still those of 2026 and score 6 wrong. We count 18, because nobody can build that Go from the rules that were handed in.

## A look at the failed runs, made afterwards

This part is not in the design. For each failed run we replaced the proofs that did not go through by `sorry` (Lean's "not proved"), printed the Go and scored it on the same points.

| Run | Why the build stopped | Wrong functions without the proofs |
|---|---|---|
| 13 (replaced) | five theorems about corporate tax, federal unemployment tax and payroll tax bounds do not go through | 0 of 18 |
| 16 | the check that no rule can overflow is not satisfied for three rules | 0 of 18 |
| 19 | new numbers in the rules are not in the list of constants with a quote. We added three of them by hand | 1 of 18: `FloridaCorporateTax`, still on the old law because its proof ran out of time |

**Correction after the audit.** We first wrote that the refusal of run 16 might be justified, because the three rules could overflow at the ends of their range. They cannot: the auditor worked out the bounds of every step, and all fit. Our overflow check estimates ranges too roughly (it forgets that a remainder is smaller than its divisor) and refused correct code. One of the two counted failures is therefore a fault of our tool as much as of the participant.

## What this does not show

- Nine pairs. Two of three against none of three can easily be chance.
- One provider of models, one machine, one invented act. Its changes were drawn from a list that the lead had written.
- The strong tests came with an exact second calculation that the participants could update in the same words as the code. We did not measure a usual test suite.
- The participants did not have to find the change in everyday business: they got all documents in one folder, and `SPEC.md` spelled out the rounding.
- Minutes depend on what else ran on the machine.
- Both starting packages agreed with the judge for 2026 on the checked inputs. What proofs do for the first reading of the law was not measured: the [checks of our theorems against the law](../../research/theorem-checks/README.md) have no counterpart for the versions with tests.

## Files

`results.json` (scores and costs), `runs/run-NN.patch` (what each run changed, without printed test data), `runs/run-NN-report.md` (its own report), `start/` (the starting packages), `ACT.txt`, `judges/` (two programs per task). Paths of the machine were shortened in patches and reports. The checksums in `frozen.sha256` were published before the first run.
The [second part](planted-task.md) is reported apart ([results](planted/README.md)).

## Second part: planted update mistakes

A separate agent listed 166 mistakes that somebody could make while bringing the numbers to 2027 (last year's amount, the next row, another filing status) before it saw what any check notices. Each was planted in three finished programs: one with proofs, two with strong tests.

- **The mistake is only in the code:** all 166 were noticed by all three.
- **The author has misread the document and writes the same mistake into the theorem or the expected value, and keeps the right quote:** all of the 158 cases that could be compared were noticed by all three.
- **The same, with a real quote that fits the wrong number:** of 156 comparable cases the two test suites noticed all, the proofs all but one: the Social Security wage base of 2026 with a true quote from the notice of 2026. The tests noticed it because they contain a worked example that the authorities had published for 2027. Among the cases that could only be run with proofs, 3 more got through.

What decides here is not proof or test but an example worked out by somebody else. The proof version had fewer of them. Most mistakes sit in tables whose rows check each other, so the counts say nothing about a mistake elsewhere, nor how often people make them.

## Audit

An agent of another provider that did not run the experiment read every difference ([audit](runs/AUDIT.md)). It found no broken contract, so no score changed. What it did find:

- **Three runs with tests passed with a false statement in their own test suite.** The invented act makes the self-employment tax rise faster in one range than the updated property test allows. The fixed samples of the test never touched that range. The code was right and its test was wrong, and nothing noticed.
- Several runs with tests removed or skipped outside cases that no longer fitted, sometimes whole groups that still applied. The runs with proofs could not keep a statement that had become false, because the build refuses it. Not every one was replaced: run 12 removed or weakened some, among them a general comparison for Schedule SE and bounds for the payroll taxes. The three false statements of the runs with tests are among those that they kept.
- Twelve wordings of this page went further than the data. They are changed above.
