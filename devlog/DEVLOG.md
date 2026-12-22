# Devlog: proof-backed tax kernel (US federal · Florida · Miami-Dade)

Append-only. Every entry has a wall-clock timestamp taken from the machine at the moment of
writing, so elapsed effort can be computed from this file. Entry types: PHASE (work starts/ends),
DECISION (a choice and the alternatives rejected), FINDING (something learned), PROBLEM (something
that went wrong), RESULT (a measured outcome). Failures are logged as they happened, not tidied up.

Work was done by Claude Code (an AI agent); times are agent wall-clock, not human hours.

### 001 · 2026-12-22 09:04:28 · PHASE · Project start: brief as understood

Goal from the brief: show that software backed by proofs is a better way to build, using taxes that hit one
business from three governments (federal, Florida, Miami-Dade) as the test case. Order of work:
research taxes -> proofs -> source generated from what was proved -> functions ("tax kernel") -> API (GoWebFrameWire)
-> web portal (GoWebFrameWidgets / GoWebFrameWerks). Kernel must be separate from API routing. Devlog of everything.

Machine: Linux aarch64, 18 cores, 46 GB RAM. No proof tools installed at start. Go 1.27.5 and 1.28rc1 present via mise.
Frameworks found locally: GoWebFrameWire v0.4.0, GoWebFrameWidgets v0.17.0 (checkout is 85 commits
behind origin), GoWebFrameWerks v1.21.0 release branch. Read-only for this project: nothing there will be modified.

### 002 · 2026-12-22 09:04:41 · DECISION · Scope addition from the user: archive the law itself in the repo

User asked mid-research to (a) save all research artifacts for review in the final report and (b) pull all tax laws obtainable into the repo.
Decision: `law/` holds primary text as downloaded (statutes, regulations, ordinances, official tables/instructions) with a
manifest giving source URL, retrieval time, byte size and SHA-256. `research/` holds the reading notes that cite into it.

### 003 · 2026-12-22 09:05:22 · DECISION · Scope addition from the user: proof rationale

User asked for detailed notes on the proofs: what each says, why it was chosen, how it aligns with the law.
Decision: `proofs/PROOF_NOTES.md`, one section per theorem family: law (citation + quoted text) -> formal statement -> plain English ->
why this property and not another -> what it does NOT establish. It will be cross-checked mechanically so no theorem is undocumented.

### 004 · 2026-12-22 09:05:22 · DECISION · Proof tool: Lean 4 (4.37.1), installed per-project through mise

Alternatives considered:
- Gobra / Dafny-to-Go: verify or emit Go directly, but Gobra needs a JVM+Viper+Z3 stack and Dafny's Go output drags in a runtime with
  big-integer types; both trust an SMT solver and the translator.
- Property-based tests / fuzzing only: not proofs.
- Lean 4: small trusted kernel, native aarch64 build, can both prove and *run* (so the same file can print the Go code).
Chosen: Lean 4, no Mathlib (core `omega`/`decide` handle linear integer arithmetic; avoiding Mathlib keeps the build small and auditable).

### 005 · 2026-12-22 09:05:43 · PHASE · Research starts: three parallel researchers (federal, Florida, Miami-Dade)

Each returns JSON records + notes in the format of research/SCHEMA.md. Key design choice: every rate or threshold must carry a VERBATIM
quote and the archived file it came from, so a script can later check that the quote is really in the archived law. This attacks the
main weakness of "proved" software: a proof shows code matches the spec, not that the spec matches the law.
Official sources only (statute, regulation, agency publication). Blocked sources (bot challenges, e.g. Municode) are recorded, not bypassed.

### 006 · 2026-12-22 09:07:40 · DECISION · Scope addition from the user: verify results against outside work, and show the workflows

User asked for a way to verify results at the end against a benchmark or other research, and to see the workflows that produced them.
Planned verification layers, from inside to outside:
 1. Lean proofs (spec <-> program, business properties, no overflow).
 2. Printer check: parse the generated Go back and compare with the proved program.
 3. Execution check: values computed inside Lean vs values computed by the compiled Go.
 4. Official oracles: IRS Pub 15-T *wage bracket tables* (thousands of withholding amounts published by the IRS, produced by a
    different method than the percentage formula being proved), official worked examples in IRS/Florida DOR publications.
 5. Independent implementations: candidates PolicyEngine-US, PSL Tax-Calculator.
 6. Published research: candidates SARA (statutory reasoning cases incl. IRC 3301), the metamorphic-testing papers on tax software
    (their properties can be compared with the ones proved here), Catala.
 7. Mutation benchmark: inject faults; compare what proofs catch with what a conventional example-based test suite catches.
Final report gets workflow diagrams for each of these.

### 007 · 2026-12-22 09:08:07 · PROBLEM · Five Florida chapters in the range 192-221 do not exist

The legislature site answered HTTP 200 with an identical 15,702-byte page for chapters 204, 208, 209, 214 and 221. A status-code check
alone would have archived five empty "laws". Found by noticing equal sizes, confirmed by equal hashes; files removed, manifest marked
EMPTY-STUB-REMOVED. eCFR refused the title-wide XML (HTTP 406); the federal researcher is fetching it part by part.

### 008 · 2026-12-22 09:09:17 · PROBLEM · Correction to entry on missing Florida chapters

The earlier entry says the five pages had "equal hashes". False: I wrote that before checking. Sizes were equal but hashes differ, because each
page echoes its own URL. I had also already deleted the files. Re-fetched chapters 204, 208 and 221: each page says "The statute you have selected cannot
be found", so the removal was right and the stated evidence was wrong. fetch.py now rejects pages with that text.
Lesson applied to the rest of the project: log a result only after the command that shows it has run.

### 009 · 2026-12-22 09:10:20 · RESULT · Bridge theorem range_sound proved (Lean)

Statement: for every rule expression e, if the interval check succeeds on the declared input ranges, then for every input in range
(1) the exact mathematical value lies in the computed interval and (2) evaluating e with Go semantics (int64 wrap-around, truncating division, panic on
zero divisor) returns exactly that mathematical value. Proved once by structural induction, reused by every rule.
Effort: ~250 lines, two compile attempts (3 errors on the first: argument-order of mul_comm twice, one wrong library lemma name).
Why it matters: without it, proofs would be about idealised integers while the shipped code uses int64.

### 010 · 2026-12-22 09:10:20 · DECISION · Architecture: law quote -> Param -> Rule -> proof -> printed Go -> parsed back

Options for connecting proof to Go code:
 (a) prove a Lean model, hand-write Go, test them against each other. Rejected: the shipped code is then only tested, not proved.
 (b) verify Go source directly (Gobra). Rejected: heavy toolchain, SMT trust, slow iteration.
 (c) rules are data in a tiny language embedded in Lean; prove theorems about that data; print the same data as Go. CHOSEN.
What must still be trusted under (c): Lean's kernel, the printer (checked by parsing the Go back), the Go compiler, my model of Go int64.
Other choices: money is int64 cents, rates are integers per 100,000 (so 6.2% = 6200), never floating point. Every numeric constant is a `Param`
that stores the human text ("6.2 percent"), a verbatim quote and the archived file; a checker re-derives the integer from the text.
Each rule's error-returning public wrapper rejects input outside the range for which it was proved.

### 011 · 2026-12-22 09:11:18 · DECISION · Name, public repository, commit cadence, house rules

Owner asked for a good name, a public GitHub repo, a commit every 30 minutes, public-quality content, and all rules in AGENTS.md so sub-agents follow them.
Name: Provenue (proven + revenue). Rejected: TaxLemma (cute, says less), ProofOfTax (crypto connotation), taxproof (reads as "tax-exempt").
Safeguards for a public repo: tools/checkpoint.sh refuses private strings (list kept in an untracked file), credential patterns and files over 95 MB.
Commits use the GitHub no-reply address. One local directory path was removed from entry 001 before first publication; that is the only edit made to an
existing entry's body. License: MIT for code; government documents in law/ carry no claim.

### 012 · 2026-12-22 09:11:27 · DECISION · Lean 4 confirmed as the only theorem language

Owner stated a preference for Lean 4. It was already the working choice; now it is a rule in AGENTS.md, not a judgement call to revisit.
