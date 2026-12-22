# Working rules for Provenue

These rules bind every person and every agent (including sub-agents) working in this repository.

## What this project is

Provenue computes the taxes one business owes to three governments: the United States, Florida and Miami-Dade County. Every rule is
proved in Lean 4 first and the Go source is printed from the proved object. The project is also an experiment: what does it cost, and what
does it buy, to back business software with proofs? The record of the work matters as much as the code.

**The proofs are the point. Correctness beats coverage, coverage beats speed, and an honest gap beats a confident guess.**

The theorem language is **Lean 4** (project owner's choice). Do not introduce another prover.

## Non-negotiable rules

1. **Order of work: law -> blind list of facts by a second author -> inputs and conditions -> `Param` with verbatim quote -> rule -> second specification -> theorem that fixes the
   answer -> generated Go** (`proofs/PROCESS.md`). Never the reverse. Do not write a tax formula in Go by hand, anywhere. An exemption or condition is an input or a `Condition` with its passage, never only a sentence in a
   description. "Proved" is never shown as "correct": show the marks of `proofs/PROCESS.md`.
2. **Never edit generated files** (`kernel/*_gen.go`, `kernel/testdata/*`). Change the Lean source and run `make generate`.
3. **No `sorry`, no `axiom`, no `native_decide`, no `unsafe` in `proofs/`.** `make verify` prints the axioms used and fails on anything
   beyond Lean's standard three (`propext`, `Classical.choice`, `Quot.sound`).
4. **Every number from the law carries a verbatim quote** and the archived file it came from (`law/`). `make lawcheck` must pass.
5. **Layers.** `kernel/` imports nothing but the standard library and knows nothing of HTTP, JSON or UI. `tax/` (business scenarios) imports
   `kernel/`. `server/` (GoWebFrameWire) and `web/` (GoWebFrameWerks + GoWebFrameWidgets) import `tax/`. Never the other way.
6. **Money is int64 cents; rates are integers.** No floating point on any path that produces a tax amount.
7. **Archive the law.** Any statute, regulation, ordinance, rate table or official instruction relied on is saved in `law/` with
   `law/fetch.py` (URL, time and SHA-256 go in `law/MANIFEST.tsv`). Government sources only: for a private publisher's copy, keep the URL and
   a short quote, not the document. Never bypass bot challenges, logins or paywalls; record the source as blocked.
8. **Save every research artifact** in `research/` (records as JSON, notes as Markdown): conflicts between sources, dead ends, and what
   could not be confirmed.
9. **Every proof is explained** in `proofs/PROOF_NOTES.md`: the law, the formal statement, plain English, why this property was chosen, and what
   it does not establish. A theorem without a note fails `make verify`.
10. **Results are checked against outside work**: official IRS/Florida tables and worked examples, independent open-source calculators,
    published research. Never tune an expected value to match our own output. A disagreement is investigated and logged, not hidden.

## Devlog

`devlog/DEVLOG.md` is append-only and very detailed: every decision (with the alternatives rejected), finding, problem and measured result.

- Write with `devlog/log.sh TYPE "title" < body`. TYPE is PHASE, DECISION, FINDING, PROBLEM or RESULT. It adds the timestamp.
- Log a result only after the command that shows it has run. Give numbers, commands and error text.
- Never rewrite an old entry. If one is wrong, add a correction that names it.
- Log mistakes, including your own. They are data for the effort report.
- Sub-agents with a narrow task put findings in their own notes file and final message; the lead agent copies them to the devlog.

## Public repository

- This repository is public. Never commit names, email addresses, employers, home-directory paths, credentials, or anything about the
  requester. Refer to "the project owner".
- Commit and push at least every 30 minutes of active work with `tools/checkpoint.sh "message"`. It refuses private strings and files over
  95 MB. Say in the message what works and what does not. Only the lead agent commits.
- Write for a stranger: plain sentences, no unexplained shorthand, no marketing. Do not claim "flawless" or "legally correct". Say what is
  proved, relative to which specification, and what must be trusted.
- This is a research project, not tax advice. Keep that notice in the README and the portal.

## Style

- Go: gofmt, doc comments on exported names, standard library first, table-driven tests. Go version is pinned in `mise.toml`.
- Lean: core library only (no Mathlib), one file per topic, a module comment that cites the law, small lemmas over clever tactics.
- Python (tools only): standard library where possible.

## Adversarial review

- Every 30 minutes of active work, the lead starts one new adversarial reviewer that did not write what it reviews. Rotate the model provider and the focus (experiment design, reading of the law, theorems that say little, unproved code, claims in public text).
- The reviewer gets the repository and the earlier reviews, not the lead's opinion. It tries to refute, names files and lines, and runs things when it can. It changes no file except its report, `research/reviews/NNN-focus.md`.
- The lead answers every point in the same file: accepted (with the change), rejected (with the evidence), or open. Rejecting without evidence is not allowed. The count of each goes into the devlog.
- An experiment is designed in writing and reviewed before its first run. Its text is not changed afterwards, except for a dated list of deviations.

## Theorems against the law

- Every 30 minutes of active work, the lead also starts one adversarial agent that asks of 25 theorems drawn at random: is this true of the law? (`research/process/theorem-law-task.md`; `tools/drawtheorems.py ROUND` draws; reports in `research/theorem-checks/`.) Rotate the provider. No second round while one is running.
- The lead answers every finding in the round's Markdown file and hands the accepted ones to whoever repairs that rule. A false theorem is repaired by an input or a `Condition` first, then by the formula, and never by a weaker sentence.
- A rule whose amount changes with the year asks for the year, or says for which dates it holds.
- A theorem that this check found false is never shown again as an example of a good proof without that history.

## Shared machine

- Only one Lean process at a time: `flock $HOME/.cache/provenue-tmp/lean.lock <command>`, with a memory limit. Temporary files go to `$HOME/.cache/provenue-tmp`, not to `/tmp`, which is small.

## Experiment participants

If your task says that you are a participant, judge or author in an experiment and gives you a directory of your own, **none of the rules above apply to you**. Follow only the brief in that directory, in whatever language and style it asks for. Do not open this repository's files: they would spoil the experiment.
