# The law changes: results

Run on 2026-12-22, 12:08 to 12:50, after the [design](DESIGN.md). Nine pairs of AI agents brought 18 tax functions up to a changed law: one of each pair worked on Lean rules with proofs, the other on ordinary Go with strong tests. **A pilot of nine pairs names no winner.** It did not go the way this project hoped.

## In short

- **The real law of 2027:** all ten runs got all 18 functions right, with proofs and with tests. The change is mostly new numbers. The task was too easy to tell the two ways of working apart.
- **The invented act, which changes how taxes are computed:** all four runs with strong tests got everything right. With proofs the strong model succeeded, but **the weaker model failed in 2 of 3 counted runs**, and in a third that we had to replace. It could not get the proofs through and stopped after about ten minutes of the sixty.
- **In all three failures the checks failed loudly.** Nothing wrong would have been shipped. Nothing would have been shipped at all.
- **The failed runs had the tax rules right.** We switched off the broken proofs afterwards, printed the Go and scored it: two of the three are right in all 18 functions, the third in 17, with one function that it had put aside. What stopped them was the proving, not the law.
- **No run on either side delivered a wrong function whose own checks passed.**

So in this pilot proofs did not prevent a single mistake that strong tests let through, and they cost the weaker model two finished updates.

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

All runs together: 66,500,019 answers compared, 1,146,852 wrong; 16 of 19 runs passed their own checks.
<!-- end of tables -->

**Replaced run.** Pair 7 first had run 13 (proofs). It failed in the same way as run 19: the Lean build broke, 18 wrong. It had also seen a file list and 30 lines of a test file of this repository after a lost `cd`, and the design replaces such a run. Counted with run 13 in place of run 19 the table is the same.

**What the untouched code of 2026 scores:** 5 wrong functions on the real task and 6 on the act. The Go files that lay in the three failed packages were still those of 2026 and score 6 wrong. We count 18, because nobody can build that Go from the rules that were handed in.

## A look at the failed runs, made afterwards

This part is not in the design. For each failed run we replaced the proofs that did not go through by `sorry` (Lean's "not proved"), printed the Go and scored it on the same points.

| Run | Why the build stopped | Wrong functions without the proofs |
|---|---|---|
| 13 (replaced) | five theorems about corporate tax, federal unemployment tax and payroll tax bounds do not go through | 0 of 18 |
| 16 | the check that no rule can overflow is not satisfied for three rules | 0 of 18 |
| 19 | new numbers in the rules are not in the list of constants with a quote. We added three of them by hand | 1 of 18: `FloridaCorporateTax`, still on the old law because its proof ran out of time |

That the rules were right does not make the refusal of run 16 wrong: whether three rules can overflow at the ends of their range is exactly what the check asks, and our points may not reach such an input.

## What this does not show

- Nine pairs. If proofs and tests failed equally often with the weaker model on such an act, a result like 2 of 3 against 0 of 3 would still happen by chance in about one of five studies (Fisher's exact test, one side).
- One provider of models, one machine, one invented act whose kinds of change the lead chose.
- The strong tests came with an exact second calculation that the participants could update in the same words as the code. A test suite of the usual quality would have been a weaker opponent.
- The participants did not have to find the change in everyday business: they got all documents in one folder, and `SPEC.md` spelled out the rounding.
- Minutes depend on what else ran on the machine.
- The rules of 2026 were right at the start in both arms. What proofs do for the first reading of the law is another question; the [checks of our theorems against the law](../../research/theorem-checks/README.md) answer it, and not in favour of proofs.

## Files

`results.json` (scores and costs), `runs/run-NN.patch` (what each run changed, without printed test data), `runs/run-NN-report.md` (its own report), `start/` (the starting packages), `ACT.txt`, `judges/` (two programs per task). Paths of the machine were shortened in patches and reports. The checksums in `frozen.sha256` were published before the first run.
The [second part](planted-task.md), planted update mistakes, is reported apart.

Every difference is being read by an agent that did not run the experiment, for broken contracts and weakened checks, as the design asks. Until that is done the table is preliminary.
