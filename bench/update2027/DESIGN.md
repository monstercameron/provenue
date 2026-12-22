# The law changes: do proofs help the person who updates the code?

Status: **design, version 2, written before any run.** [Version 1](DESIGN-v1.md) was taken apart by an outside reviewer ([review 002](../../research/reviews/002-design-and-claims.md)); this version takes in the points, including those of its second look at this text (points 21 to 21f). Once the first run starts, nothing above the last section changes.

## Question

On the day it was written, conventional code was as accurate as the proved kernel (`bench/differential`). If proofs are worth their cost, it must show later, when someone changes the code:

> When the law changes, does the proved way of working end with fewer wrong tax functions than ordinary code with strong tests, and at what cost?

**This is a pilot.** Nine pairs of runs cannot settle the question, and we will not name a winner. We publish every pair, whichever way it goes. The spread we see tells how large a real study must be.

It compares two *ways of working*: Lean rules with theorems, quote checks and printed Go, against Go with strong tests. It cannot say which part of the first makes a difference.

## The two arms

Both deliver one Go package, `taxes`, with the 18 functions of [`SPEC.md`](SPEC.md). Names, parameters, units and ranges are fixed and the same for both.

| Arm | Code at the start | Checks at the start |
|---|---|---|
| **S** strong conventional | version A or B as first written (`bench/control/teama`, `teamb`) behind the fixed names | tests by a separate agent told to make them as strong as it can: properties, boundaries, an exact second calculation, outside cases for 2026, planted faults as feedback |
| **P** proved | the Lean rules those 18 functions need, cut out of the full library, and the Go printed from them, behind the same names | their theorems, the quote checker, the parse-back test, the machine-arithmetic proof, a small Go test |

P is a cut-out so that both arms maintain the same 18 functions. Keeping all 385 rules current would cost more, and this experiment does not measure it. 
**What each arm may change.** S: its Go code and its tests. P: the Lean rules and theorems; the Go is printed and not edited. P's thin wrapper may only choose which printed rule is called, with which arguments, and add results. Tax arithmetic in the wrapper, or a call from production code into a test's second calculation, breaks the arm's contract.
We read every difference for this. Such a run stays in the main table with its score and is marked "contract broken"; the table is shown with and without those runs.

**Changes to the strong tests for this experiment.** The suite of `bench/control/strongtest` was adapted to `SPEC.md` before the first run: the sales tax takes one price, an employer with fewer than 50 full-time employees owes nothing under section 4980H (code and tests; the first versions left that to the caller), documents are read from the packet, and outside cases for a form that no function computes are left out. The start package also got a README of the same kind as P's. All three starting packages give the right 2026 answer at every scoring point of both tasks, except for the case left out.

Before the first run, both starting packages must pass all their checks in a clean directory without the repository. Documents that only the checks need (sources of 2026 constants) are added to the packet of *both* arms. All starting packages are compared with one independent 2026 program on the scoring points. Differences are listed; one input that the law does not cover (apportionment with three totals of zero) is left out for everyone.

## Tasks

One session gets one task, from a clean 2026 copy. The tasks are reported apart.

**Real.** "Make the 18 functions right for 2027." Everyone gets the same packet ([`packet.py`](packet.py), checksums in [`packet.sha256`](packet.sha256)): 31 official documents of both years, without our research notes. They are not told which functions change. The target is the law for calendar
year 2027 as published on 2026-12-22. Property tax millage for 2027 is adopted in September 2027, so the last adopted chart stays in force: a function that must *not* change.

**Act.** An **invented** amending act of six sections that changes *how* taxes are computed. It is invented so that no model can have learned it. Which functions it changes and in what manner was drawn by lot before it was written ([`draw.py`](draw.py), [`draw.json`](draw.json); the seed is the checksum of the packet). It amends the 2026 law directly.
The author is an agent of another provider that sees only the packet, `SPEC.md` and the draw. The lead does not read the act before the last run ends. The act never enters `law/`.

## Judges

For each task two programs are written separately, in Python with exact fractions, by agents of two providers that see only the packet, `SPEC.md` and, for the second task, the act. The kernel is never the judge.

- The two are compared on all scoring points before the first run. A third agent settles each difference from the text alone. If the act itself is ambiguous, its text is repaired. Unsettled points are left out for everyone.
- Checksums of the task, both programs, the point generator and the expected answers are committed before the first run.
- If a run shows that a judge was wrong, the change is published, and all runs are scored under both the old and the new judge.
- Withholding is judged by the percentage method, exact to the cent. The IRS wage bracket tables for 2027 are a separate check of the judges and not a score.

**Points.** For each function: every input where there are at most 100,001 of them; otherwise each threshold of the old and the new law with one cent (or unit) on each side, thresholds reached by adding wages paid earlier, rounding ties, the ends of the range, all statuses; then random points up to 200,000 different ones in all, half of them within two units of a threshold in at least one argument. The same points for every run. The threshold list comes from the judges; for amounts that combine (annual wages less deductions, wages plus earlier wages) the generator solves for the argument that hits the threshold.
For every change in the law there must be a point at which a program that makes all other changes but not this one is wrong. If a change has none, its function is not scored.

## Runs

Nine matched P/S pairs: five real (two with a strong model, three with a weaker one), four act (one strong, three weaker). Order inside a pair, the order of the pairs and which of versions A and B serves in S were drawn by lot ([`draw.json`](draw.json)). The first draw put all strong S runs on version A and mixed up order with task, so we took the first later draw in which every group uses both versions and both orders ([`draw-1.json`](draw-1.json) is the rejected one). Strong: `claude-opus-5-6`; weaker: `claude-haiku-5-5`; the default reasoning effort of the harness, the same in both arms.

Each run is a new session in its own directory that holds only its code, the packet and a script `./check` that runs all checks of its arm. Everyone gets the same text except for the names of files. One attempt, at most 60 minutes. The state at the end counts, whether or not the checks pass. Participants write what they did into `REPORT.md` in their directory and not into their last message, so that the lead does not learn the act from it. Runs start in the drawn order; the two runs of a pair start one after the
other, and at most four runs work at the same time, on a machine that also does other work. Minutes are therefore rough; within a pair both runs meet about the same load.

The directories are not a locked sandbox. The harness starts every session in this repository, and gives it our `AGENTS.md`, which favours proofs, before the task. This one file is the only allowed read outside the run's directory. `AGENTS.md` tells participants that its rules do not bind them. This is the same for both arms. After each run its complete tool log is searched for any path outside its directory and the toolchain. A run that read another run, a judge, this repository or the internet is replaced by a new one; if that happens twice in a row the pair is dropped and reported as dropped. Replaced runs are listed with their scores. A run stopped by a fault of the machine or the service is replaced; a run that gives up or runs out of time is not.

## Scoring

The scorer builds the delivered sources from scratch. For P that means building the Lean project and printing the Go again; if the printed files differ from the delivered ones, the printed ones are scored and the difference is reported. Limits: 15 minutes to build, 60 seconds for each function. A function that crashes, does not finish, or refuses an input in its range is wrong. If the package cannot be built, all 18 are wrong, and this is also reported on its own.

- **Main number:** wrong functions out of 18, per run, and the difference within each pair.
- For comparison, the score of an *untouched* 2026 package on both tasks. Functions that had to change and functions that had to stay are counted separately.
- For each wrong function: the share of wrong points, the largest gap in the function's own unit, and which provision was misread. One misread provision that spoils two functions is shown as one cause.
- **Silent or loud:** each wrong function is marked "its checks passed", "its checks failed", "not covered by a check" or "blocked by another failure", from an independent rerun of the checks. Correct functions with failing checks are listed too.
- Checks that a run removed or weakened are listed.
- **Cost:** minutes from start to end, tokens written and read, per run. The time to write the tests of S and the proofs of P is reported apart from this.

## Second part: planted update mistakes

Runs with agents make few mistakes each, so the same question is also put mechanically. Start from one correct 2027 version of each arm whose checks have been updated and pass. The list of planted mistakes is one list of *legal quantities* (for example "2027 joint 22% threshold"), the same for both arms:
the 2026 value left in place, the value of the next row, the value of another filing status or schedule, two digits swapped. A mistake is used only if it changes the answer at a common point and applies to both arms. The rest are listed as left out.

Each is planted in two ways:

1. in the code only;
2. wherever the author would have carried the same misreading: code, theorem statements, hand-written expected values, but not archived documents or outside tables.

Both arms have checks that compare constants with quotes (the strong tests got them too), so each mistake is tried in both with the quote kept and with a quote that fits the wrong value, where the documents contain one. The field list, and for each field the exact places changed in each arm, are committed before the first mistake is planted; an unchanged copy must pass. Both S versions are used. Which check notices the mistake (proof, quote, test, compiler) is reported separately. These numbers measure how sensitive the checks are. They do not say how often people make such mistakes.

## Known weaknesses

- Nine pairs, two models of one provider, one real change and one invented one. The result is about AI-maintained code and not about engineers.
- The kinds of change in the invented act are the lead's list, not a sample of past amendments.
- The models differ from the judges' authors only by session, provider or version. Shared blind spots remain possible.
- The strong tests were written by the same kind of model as the proofs, and the starting proofs took far longer to write than the starting tests.
- The project owner's hypothesis favours proofs, and the lead wrote the proofs.
- The number of points is smaller than first planned (200,000 instead of a million), because the judges are slow exact programs.
- Every participant has read an `AGENTS.md` that says this project is about proofs.
- `SPEC.md` states the rounding rules and the millage rule in plain words, which makes both arms' work easier than in practice.

## Changes after the first run

All on 2026-12-22.

- Run 13 read two files of this repository by mistake and was replaced by run 19, as the design says. Both are reported.
- The scoring script gave a package whose Lean build fails the score of the Go that lay in it (6 wrong). The design says 18. The published table follows the design and names both numbers.
- The disk quota of the machine was exceeded once during runs 16 and 17. Each lost the output of one command and went on. Both stay in the table; the rule for this was written before their scores were known.
- Runs 1, 2 and 16 kept helper files or a backup in the directory above their own. None opened another run, a judge or a result. Run 16 saw the names of the files there.
- Several participants named the number of changed functions in their last message, although they were asked not to. The lead knew the drawn functions already.
- Added after the runs, and marked as such: the score of the failed runs without their proofs.
