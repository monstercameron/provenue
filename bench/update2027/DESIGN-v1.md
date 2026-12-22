# The law changes: do proofs help the person who updates the code?

Status: **superseded by [DESIGN.md](DESIGN.md) before any run**, after [review 002](../../research/reviews/002-design-and-claims.md). Kept unchanged below this line for the record.

## Question

On the day it was written, conventional code was as accurate as the proved kernel (`bench/differential`). If proofs are worth their cost, it must show later, when someone changes the code. So:

> When the law changes, does a proved code base end up with fewer wrong tax functions than a conventional code base with good tests, and at what cost in time and tokens?

We do not know the answer. A result against proofs is published in the same place and with the same prominence as a result for them.

## Arms

All three compute the same 18 functions (`bench/control/SPEC.md`) correctly for 2026 at the start.

| Arm | Code | Checks |
|---|---|---|
| **C** conventional | versions A and B as first written | their first tests (about four minutes of work) |
| **S** strong conventional | the same two versions, code unchanged | tests by a separate agent told to make them as strong as it can: properties, boundaries, the 2026 outside cases, planted faults used as feedback |
| **P** proved | the Lean rules and the printed Go kernel | theorems, quote checker, parse-back test, Go tests |

The comparison that decides is **P against S**. C shows what the extra test effort in S buys.

## Tasks

**Task 1, real law.** Make the 18 functions right for 2027. The participants get a list of official 2027 documents (Social Security notice, Rev. Proc. 2026-35, Publication 15-T for 2027, two Internal Revenue Bulletins, Florida and county papers) and are not told which
functions change or which numbers matter.

**Task 2, changed structure.** New rates are the easy half of a law change. Task 2 is an **invented** amending act of about six sections that changes how taxes are computed: a new tier, a phase-out, a different order, a different period, another rounding rule. It is invented so that
no model can have seen it, and marked as invented everywhere. It is written by an agent of another provider that has not seen the proofs, together with a reference program. A second agent writes a second reference program from the text alone. The act is used
only when both agree on every test point; an ambiguity is repaired in the text, before the first run. The lead does not read the act before the runs end.

## Runs

Three arms; two participants per arm with a strong model and four with a weak one (a strong model alone may make no mistakes in any arm, which would measure nothing). C and S alternate between versions A and B. 18 runs. Each participant works alone in a directory that holds only its own
code base, the archived law and the research records. All get the same text, except for the names of the files and the command that runs the checks. One attempt, at most 60 minutes, no help. The final state counts, whether or not its checks pass.

## Scoring

The kernel is not the judge. The judges are:

- Task 1: for withholding, the wage bracket tables printed by the IRS for 2027 and a reference program written from the documents by the other provider's agent; for the rest, that reference program. Every disagreement between a participant and the reference is settled by reading the law,
  and the reference is corrected if it is wrong. The settlement is recorded without naming the arm.
- Task 2: the two agreeing reference programs.

A function is **wrong** if it differs from the judge on any of 1,000,000 points (half of them near thresholds), beyond the rounding tolerance stated by the law.

- **Primary:** wrong functions at hand-in, out of 18 per run, tasks 1 and 2 together, P against S.
- **Secondary:** the same against C; the share of wrong functions whose own checks passed (a silent error) against those that ended with a failing check (a loud one); mistakes the checks caught on the way, from the session logs; minutes; tokens written.

**How we will read it.** P is better only if it has fewer wrong functions than S in total, and still does after its best and S's worst run are left out. Otherwise the result is "no benefit shown", and the cost difference is reported beside it. With six runs per arm only a
large difference can show; we report counts and no significance test.

## Second part: planted update mistakes

Runs with agents show few mistakes each. So the same question is also asked mechanically. Start from a correct 2027 version of each arm, with its checks updated. Then make one typical update mistake at a time:

| Mistake | In the code only | In the code and wherever the checks repeat the number |
|---|---|---|
| the 2026 value left in place | yes | yes |
| the value of the next row | yes | yes |
| the value of another filing status or schedule | yes | yes |
| two digits swapped | yes | yes |

The right column matters most: the person who misreads a table usually misreads it for the code and for the test. Count which mistakes the arm's own checks notice. For the proved arm, a stale value keeps its (genuine) 2026 quote, so the quote checker cannot notice it.

## Known weaknesses

- The participants are AI models and not engineers. The result is about AI-maintained code.
- The proved code base is larger: its participants must keep 385 rules consistent, not 18. This is a real cost of the approach and is left in.
- S is written by the same kind of model as P.
- The project owner's hypothesis favours proofs, and the lead wrote the proofs. That is why outsiders write the act, the references and the review of this design.

## Changes after version 1

None yet.
