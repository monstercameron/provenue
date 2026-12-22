<!-- Written by bench/mutation/table.py. Do not edit. -->
# Planted faults

One small fault at a time is put into the code; then the checks run. A fault is **visible** if it changes at least one answer on our probe inputs (600 per Lean rule, 100,000 per Go function). A visible fault that no check rejects is **missed**.

**The rows do not compare proofs with tests.** The Lean faults are a sample from the whole library, the Go faults are all we could generate for 18 functions, and the kinds of fault differ. The Go tests took about four minutes to write, the proofs far longer. After the first run ([`lean-first-run.json`](lean-first-run.json)) we added theorems for faults that had been missed, so a later run of the same faults checks those repairs and is not a new measurement.

| Code | Faults planted | Not compiled | No difference seen: accepted | No difference seen: rejected | Visible | Caught | Missed | Missed, share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Proved rules: checked by their theorems | 1,712 | 103 | 6 | 68 | 1,535 | 1,535 | 0 | 0.0% |
| Conventional version A: checked by its tests | 435 | 4 | 21 | 4 | 406 | 379 | 27 | 6.7% |
| Conventional version B: checked by its tests | 481 | 5 | 20 | 1 | 455 | 419 | 36 | 7.9% |

**New faults after the repairs.** 456 further faults that are in neither earlier run ([`lean-unseen.json`](lean-unseen.json)): 45 did not compile, 15 changed no probed answer, 396 were visible and 0 of them were missed. This is a new measurement of the repaired theorems.

**Strong tests.** A separate agent then wrote the best conventional test suite it could for the same two versions, with 181 tests and an exact second calculation ([report](../control/STRONG.md)). It misses none of the faults in versions A and B that change an answer: the 406 and 455 that our probes see, and 4 more in each that its author showed to be real (410 and 459 by that count); the quick tests missed 28 and 39 of these. Its author had seen the planted faults that the quick tests missed. **Neither the strong tests nor the proofs missed a visible fault of the planted kinds.** “Caught” does not mean the same on the two sides: a proof fails when Lean can no longer build it, and that also happens for harmless edits. Proofs rejected 68 of the 74 changes for which no probe showed a difference, the quick tests 5 of 46. A refused build is not always a wrong answer, but it is a real signal: a statement about the code no longer holds. [Review 004](../../research/reviews/004-additions.md) then planted 20 faults of other kinds in the ordinary versions. 6 passed the strong tests: shared state, a clock, floating point, an ignored argument and two unusual pay periods. Of these 20, the 12 that can be written in the rule language all broke the build; so did 5 of 5 harmless edits.

Of the faults in the proved rules, 0 passed the theorems of their file but failed the overflow and range check. 68 changes were rejected although no probe showed a different answer. **Some of these are real faults that the probes missed**, others change nothing: we did not sort them. An example of the first kind raises the limit for a large employer from 50 to 51 employees, which matters only at an average of exactly 50. An example of the second lengthens a table by an entry that is never read. 0 checks gave no verdict (time or memory) and count as missed.

## By kind of fault (missed / visible)

| Fault | Proved rules | Version A | Version B |
|---|---:|---:|---:|
| wrong constant | 0 / 205 | 0 / 5 | 0 / 21 |
| wrong variable | 0 / 557 | 0 / 39 | 0 / 56 |
| plus/minus | 0 / 127 | 0 / 22 | 0 / 22 |
| min/max | 0 / 131 | 0 / 8 | 0 / 13 |
| boundary by one | 0 / 86 | 0 / 4 | 0 / 1 |
| branches swapped | 0 / 109 | 0 / 2 | 0 / 6 |
| wrong rounding | 0 / 111 | 6 / 18 | 7 / 20 |
| number off by one | 0 / 209 | 4 / 69 | 2 / 67 |
| legal constant changed | – | 17 / 239 | 27 / 249 |

## Wrong legal constants in the proved kernel

Many theorems use constants by name and cannot notice a wrong number. `tools/lawcheck.py` compares each number with its quote. Here one number at a time is changed in the exported list while **its quote stays the same**. This measures that comparison. It does not cover somebody who picks the wrong passage and quotes it correctly. "Wrong row" means the value of another constant with the same unit, possibly from another tax.

| Fault | Planted | Caught | Missed |
|---|---:|---:|---:|
| off by one | 1,781 | 1,781 | 0 |
| digits swapped | 1,334 | 1,334 | 0 |
| wrong row | 1,781 | 1,760 | 21 |

The missed ones quote a table line with several numbers, where the quote alone cannot say which column is meant.

## By file

| Lean file | Planted | Visible | Missed |
|---|---:|---:|---:|
| Federal/Alcohol.lean | 120 | 107 | 0 |
| Federal/Business.lean | 120 | 102 | 0 |
| Federal/Excise.lean | 120 | 92 | 0 |
| Federal/Income.lean | 120 | 108 | 0 |
| Federal/Payroll.lean | 85 | 81 | 0 |
| Federal/Penalties.lean | 120 | 104 | 0 |
| Federal/Special.lean | 120 | 112 | 0 |
| Federal/Withholding.lean | 104 | 99 | 0 |
| Florida/Corporate.lean | 106 | 86 | 0 |
| Florida/Documents.lean | 4 | 4 | 0 |
| Florida/Employment.lean | 11 | 10 | 0 |
| Florida/Filing.lean | 120 | 106 | 0 |
| Florida/Industry.lean | 120 | 104 | 0 |
| Florida/Sales.lean | 25 | 25 | 0 |
| Florida/SalesMore.lean | 120 | 105 | 0 |
| Florida/Utilities.lean | 28 | 28 | 0 |
| MiamiDade/BusinessTax.lean | 48 | 48 | 0 |
| MiamiDade/Combined.lean | 5 | 5 | 0 |
| MiamiDade/Local.lean | 120 | 116 | 0 |
| MiamiDade/Property.lean | 4 | 4 | 0 |
| Composite.lean | 92 | 89 | 0 |

Limits: the faults are small and of nine kinds. In Lean at most 120 per file were tried, chosen at random; in Go all generated ones. Only the theorems of the changed file and the overflow check ran, not those of other files. The tests of the conventional versions are what an agent wrote in about four minutes when asked for the usual tests.
