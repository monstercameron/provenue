# Review 015 — Proof-backed coding report

Reviewed the report on `main` at `7eb0018`. This includes the revised account of who supplied the critiques. Report line numbers refer to that version. Counts below describe the reported observations or the audit I could reproduce from the records.

## High severity

### 1. The comparisons do not establish equal effectiveness

**Sentence.** Abstract lines 13–15, C4 at line 32, and §11 line 230 say the strong tests did as well, were equal on planted faults, or matched proofs wherever comparison was possible.

**Evidence.** The new Lean plants span the library and use 600 probes per rule to establish visibility. The Go plants cover 18 functions, use 100,000 probes plus manual examination, and include a different fault mix. Only the Lean rerun withheld the individual new faults. The strong-suite author knew the Go planter and the earlier misses. See `bench/mutation/RESULTS.md:4–18` and `bench/control/STRONG.md:13–28,53–57`. The shared update plants include a 156–155 difference in favor of tests and the separate hand plants include 12 detected by proofs and six misses by tests among all 20. The maintenance study starts with different code, reference calculations, outside checks and build gates, and measures finished work only. See `bench/update2027/planted/README.md:13–44,91–95`, `bench/update2027/DESIGN.md:9–28,65–75`, and `bench/update2027/RESULTS.md:7–13`.

**Why it matters.** Equal observed zeros on different tasks establish neither equivalence nor the effect of turning proofs on. The blanket claim understates both the tests' advantage on some cases and the proved workflow's advantage on others. C4 as a verdict of “no overall advantage demonstrated” survives.

**Proposed wording.** “Each approach detected all visible faults on its own small-fault benchmark. On shared update plants, detection depended on the checks and outside answers available to each package. In nine matched maintenance pairs, two proof-arm submissions failed the source build. Every package that passed its required checks matched the judge on the scoring points. These comparisons do not establish which workflow is better.”

### 2. The nine rounds confound repairs with who read what and how they scored it

**Sentence.** Abstract line 13, C3 at line 31, and lines 90–92, 110–118 and 209–214 present 54 of 225 as a law-error rate, give a trend test, and infer that the smaller reader explains the low rounds and that the pooled 24% is likely too low.

**Evidence.** Round 1 sampled from 431 eligible entries, and rounds 7 and 8 sampled from 332 and 334 remaining eligible entries at different commits. Round 3 was the first to treat a recorded condition that excludes a case as disqualifying a counterexample. Round 2 judged before the repairs had merged, and all six false findings covered gaps already listed. It also calls one accepted use outside the formula's ordinary scope “scope” even if the rule had no condition excluding it. See `tools/drawtheorems.py:16–43`, `devlog/DEVLOG.md:801–807,830–832,873–875,936–938,950–960`, and `research/theorem-checks/round-02.md:3–5`, `round-07.md:3` and `round-08.md:3`. The planned draws are disjoint by theorem name, but several theorems share rules, plans, gaps and a single reader per round. The reader comparison was selected after inspection, which the report acknowledges, and its unpaired Fisher test treats theorems read by the same model in the same round as independent. The selective reread of 18 “holds” recovered one false verdict. The reread itself says this explains only a small part of the difference. See `research/theorem-checks/round-05.md:57–82` and `tools/reportstats.py:33–42,133–142`.

**Why it matters.** A change in review criteria, legal topics, complexity or detection sensitivity can mask progress or create its appearance. The nine rounds do not estimate a stable rate for the final system or a causal effect of repeated review. The slope and its power calculation assume comparable independent units. The direction of aggregate judging error is unknown. Original and revised verdicts also need a visible distinction.

**Proposed wording.** “Nine draws at different project snapshots yielded 54 of 225 first-pass verdicts of ‘false about the law,’ 21 needing scope restrictions and seven unresolved. The two lowest counts came from one model, and another reader found one additional false case on a selective reread of round 4. The changing samples, review criteria and readers leave the effect of repairs unresolved. Wrong amounts still surfaced in late reviews.” Present the per-round counts with the snapshots and treat the model contrast and trend as exploratory, if retained.

### 3. The four law checks cannot support a common prevalence estimate

**Sentence.** Lines 13, 36–38, 72 and 86–93 say the four measurements agree and give a 9–17% exact interval for “at least 40 of 322” rules returning a wrong amount.

**Evidence.** The comparison files contain 322 distinct rule IDs, 40 consolidated wrong-result entries for 40 IDs, and 949 entries marked missing or present only in a description. The original per-fact tallies contain 43 wrong classifications before consolidation. The category expressly includes wrong yes/no judgments and callers of a rule as well as wrong amounts. For example, the first finding for federal withholding in `research/facts/compare/1.json:3–30` is about a paycheck plan. See `research/process/compare-facts-task.md:3–16` and `devlog/DEVLOG.md:755–762`, which calls the result a count from one comparison and specifically disclaims a statistical bound. These 322 were assigned for review and excluded the preceding 40 and another rule. Review 003 oversampled by jurisdiction and selected for complexity and absence of outside checks. Review 010 sampled a particular set of 227 rewritten rules. The theorem draws cover statements, some about plans or properties, and can repeat gaps from the fact lists. See `research/facts/README.md:3–10`, `research/reviews/003-reading-of-the-law.md:3–5`, `research/reviews/010-conditions.md:3–7` and `research/theorem-checks/round-06.md:3`.

**Why it matters.** These numbers corroborate that the project had consequential defects. The intervals cannot turn a discovered count from a selected collection into an error-rate estimate, nor turn overlapping measures with different units into replications. The same issue affects the top half of Figure 1. Mutants share code and mutation operators. The constants audit mixed 60 random entries with 20 chosen as risky, and distinguished a copied digit from its intended legal use. Its 0/80 interval describes neither the probability of a wrong legal constant nor whether the copied number applies. See `research/reviews/008-law-archive-and-constants.md:3–7`.

**Proposed wording.** “Reviewers recorded a wrong result for 40 of 322 rules or their callers and 949 other consolidated gaps. Three other reviews also found errors, using different populations and criteria.” Keep the counts and describe each selection in the figure. If exact binomial intervals are retained for orientation, identify them as calculations under an independent, equal-probability sampling model and state where that model fails. For copied numbers, report zero numeric transcription errors in both groups separately and include the issues with use or edition.

### 4. The answer overstates the scope and cost of what is proved

**Sentence.** C1 at line 29, lines 60–64, 175–176 and 228–232 say proofs make code equal to its specification, reduce that risk to almost nothing, and leave nearly all remaining risk on the legal side. Line 240 says agreement becomes nearly free.

**Evidence.** `proofs/STRATEGY.md:7–18,36–38` proves an equality between two interpreters of the rule representation over declared input ranges. The Go emitter, wrappers and compiler are trusted or tested. Also see `devlog/DEVLOG.md:274–279,481–482,497–502` for print and integration failures with valid rule proofs, and `research/reviews/014-freelancer-v4.md:61–68` for examples of failures outside the proved plan. An explicit second definition gives a stronger statement for registered rules, but the report's own §5 and `devlog/DEVLOG.md:1049–1063` show how it can share a legal mistake or leave an omitted input unexamined. The 36 functions are two versions of 18 narrowly specified tasks from shared research. The suite itself identifies gaps in coverage. See `devlog/DEVLOG.md:345–357` and `bench/control/STRONG.md:73–85`. Session totals combine design, rules, proofs, checks and waiting. The update pilot records two build failures. See `devlog/EFFORT.md:16–25,60–71` and `bench/update2027/RESULTS.md:20–32,41–51`.

**Why it matters.** The theorem is good evidence for a conditional property of the formal kernel. The report converts that property into a project-wide risk estimate and a cost claim without a measured denominator for either. It also implies formalization cannot affect legal interpretation even though writing the restatements surfaced several such discrepancies.

**Proposed wording.** “C1 is supported for the formal arithmetic of the generated kernel on its declared input ranges, subject to the tested and trusted translation and calling code. The project found errors in legal interpretation, input collection and integration. We did not estimate their relative incidence or the marginal cost of proofs. Drafting and comparing precise specifications sometimes revealed disagreements, which still needed outside evidence to resolve.”

### 5. The revised owner account is closer to the record, but its strongest claims about the withdrawn draft still fail

**Sentence.** Lines 139 and 143–153 say the owner wrote about twenty short messages, attribute most doubt to five relays, claim the builders “drew no conclusion” from the comparisons, and say that nearly every report error was subsequently found by agents.

**Evidence.** The owner chose the prover, requested further reviews and set the stopping point. The first public review is a shortened account credited as the project owner's critique, and the devlog calls the second the owner's critique without recording original authorship. An outside assistant's work is explicitly documented later. See `devlog/DEVLOG.md:104–112,504–518,605–615,912–922,1378–1385` and `research/reviews/001-owner.md:1–13`. The project conversation supports “about twenty” turns and the reading that several long critiques and play-throughs were probably relayed. The first two critiques' provenance is inferred from their wording. The devlog confirms withdrawal. The archived draft already gives ordinary code equal credit at baseline, acknowledges both kernel corrections, argues that the risk moves to specification and use, and recommends second readings. Its mistake was to move too quickly from the evidence to a conditional recommendation for proofs, especially on maintenance. See `7ab93e8:docs/REPORT.md:7–18,146–164,212–235` and `devlog/DEVLOG.md:354–357,504–518`. The record supplies no inventory of report errors, and the later question about reviewing theorems and the stop decision materially shaped what was measured.

**Why it matters.** Crediting the owner's intervention is warranted. Credit for authoring every criticism, the counterfactual that the lead would never reconsider, and a general claim that builders do not question their criteria go beyond the record. A plausible alternative is that an independent reviewer with a mandate and authority to change the work would have had the same effect regardless of who relayed the critique. The draft is evidence of overconfident interpretation of results already understood, which is a different failure from failing to notice them.

**Proposed wording.** “The project owner directed the work and relayed several critiques and play-throughs, apparently supplied by an outside AI assistant. The lead had already identified the specification risk, but the first draft still recommended proofs more strongly than the evidence warranted. After the critique, the lead withdrew that draft and strengthened the comparisons. This project did not test whether a mandatory independent review would have prompted the same changes.”

### 6. The proposed study does not operationalize sufficiency, superiority or the interaction

**Sentence.** Lines 9, 19–34 and 228–253 say “better” follows if proof-backed coding suffices, accept either a right answer or a refusal as sufficient, then propose 282 independent cases per arm and make the interaction “the answer.”

**Evidence.** A product that refuses all cases passes the stated safety criterion. The actual freelancer table shows why the cost of refusal matters. For example, 16 of 60 in-scope people were refused by version 2. The code-and-check study measures finished packages under a specific maintenance protocol. Neither study gives a utility threshold or a cheaper/better comparison with a domain expert. See `bench/return/reader/README.md:29–45,67–83` and `bench/update2027/DESIGN.md:65–75`. The 282 comes from an approximate normal calculation for a single independent two-group comparison (`tools/reportstats.py:140–142`). A standard two-proportion approximation with a pooled null variance gives about 285 under the same nominal assumptions. Neither powers a four-cell interaction. Applying hundreds of cases to one implementation per arm still gives one implementation per arm.

**Why it matters.** Sufficiency and superiority require separate criteria. An interaction measures whether review has different effects under the two coding methods. It does not on its own show that the unreviewed proof arm meets a safety and coverage threshold, or outperforms the comparison arm on cost and coverage. A domain-expert treatment also differs from the human direction and independent challenge observed here.

**Proposed wording.** “Prespecify acceptable silent-error and in-scope-refusal rates and a cost measure. Compare the two coding workflows under equal direction, with and without independent expert review. Repeat implementations or rule families in every arm, use blinded adjudicators and resolve disputed answers before scoring, and power the planned interaction and the safety and coverage comparisons for clustered cases. A separate experiment could vary who directs and challenges the work.”

### 7. Improvement in the freelancer interview is confounded with the test set

**Sentence.** Lines 124–133 say the first round of questions “helped greatly,” later differences “are within chance,” and “the arithmetic was not the problem.”

**Evidence.** The four counts are correct for the supplied labels. Version 1 had a wider range of profits and let cheap amount-based refusals decide some cases. Later sets were written anew with changed profit restrictions, question sets and, in version 3, two new deductions. The round 4 reader was a fresh session of the round 3 model. One of the three round 4 cases tagged outside scope yielded the correct amount. Two yielded wrong amounts. See `bench/return/reader/README.md:3–25,27–45,47–65,67–83`. The 76,353 agreements are 31 line comparisons on each of 2,463 jointly accepted cases, after a repair to a line number, from a different comparison of 3,000 returns. Other cases were refused, and the arithmetic agreement is conditional on those simplified inputs and a shared reading of the forms. See `bench/return/README.md:6–19`. Review 014 found three wrong-tax cases beyond the hidden set, including a boundary involving rounding. See `research/reviews/014-freelancer-v4.md:49–59,148–160`.

**Why it matters.** A binomial or Fisher comparison assumes exchangeable cases under the null. “New and held out” guards against tailoring to named cases, while a common sampling frame or paired unseen cases would be needed for attributing differences to interview changes. Zero disagreements across correlated lines cannot rule out arithmetic, input or shared-reference error.

**Proposed wording.** “Version 2 accepted fewer cases marked outside scope than version 1 on its new test set. The sets and coverage differed, so the four rounds show recurring failures without isolating the effect of revisions. Version 4 accepted three cases marked outside scope, two with a wrong amount. On a separate calculator comparison, all 31 lines agreed on the 2,463 cases both programs computed after a line-number repair.”

## Medium severity

### 8. The update table calls sampled agreement “fully right” and uses an unpaired test

**Sentence.** Lines 163–169 give “updates fully right,” “not delivered,” and “2 failures of nine against none of nine … (p = 0.47).”

**Evidence.** The prespecified main score is wrong functions per run, with 18 assigned for a broken source build, and its within-pair difference. There were seven ties at zero and two proof-arm losses at 18. The old Go was still supplied for the failed proof builds and six functions per package differed from the judge on the scoring cases. See `bench/update2027/DESIGN.md:51–72`, `bench/update2027/RESULTS.md:15–39`, and `bench/update2027/runs/AUDIT.md:147–158`. The script's Fisher test ignores the matching (`tools/reportstats.py:138`). A two-sided exact paired sign calculation gives 0.50 from the two discordant pairs. The 1.20 time ratio is for all nine submitted attempts including the two stopped builds. Run 16 implemented the sampled changes but had three safe expressions rejected by the range checker. Run 19 also lacked registered constants and still used an old corporate tax rule. See `bench/update2027/RESULTS.md:20–32,41–51`.

**Why it matters.** A broken build can prevent a validated release if the full prescribed gate is enforced. It does not imply that nothing was handed in or that no stale executable could pass a narrower check. These data measure a difference between maintenance workflows on these tasks. The pilot has little power to assess even fairly large differences, and the two tasks are shared across the nine pairs.

**Proposed wording.** “All ten real-task submissions passed and matched the judge on the scoring points. On the invented task, two of four proof-arm packages passed and matched, compared with four of four test-arm packages. The two failed source builds were scored as 18 wrong functions under the design. The old generated Go remained present. Seven pairs tied and two favored tests. The exact paired descriptive comparison gives p = 0.50.”

### 9. The substantial overlap in source material limits the claims about outside validation

**Sentence.** Lines 70, 143, 171, 211 and 245 describe outside data as coming first, conclude an authority's worked example decided the planted comparison, and say shared errors are invisible in every number.

**Evidence.** Outside-case work began while the first two helper rules were already recorded, and much of the comparison uses the same publication as the implementation. Review 012 counts 18,355 such withholding rows, including literal expected constants. It also measures only 48 of 75 planted errors detected by the earlier outside suite. See `devlog/DEVLOG.md:108–118`, `devlog/EFFORT.md:11–17`, and `research/reviews/012-outside-comparison.md:9–28,35–47`. In the planted update study a published 2027 worked example caught the shared stale-wage-base error in the two test packages. The proof package had fewer such examples. Three additional proof-arm misses were outside the shared set because corresponding test edits did not meet the eligibility rules, and the many schedule-cell plants share detection mechanisms. See `bench/update2027/RESULTS.md:67–75` and `bench/update2027/planted/README.md:8–11,29–44,58–95`.

**Why it matters.** An external source can help with arithmetic or transcription while sharing the same interpretation failure. An independent expected amount can uncover a common model error. The single example here demonstrates that mechanism under the shipped checks, not a general explanation of which checking method wins.

**Proposed wording.** “Collection of outside evidence began during the initial build. Some outside values independently test an interpretation and others come from the publication used to write the rule. In the shared update plants, a published worked example present in the strong suites caught a stale wage base that the proof package missed. Three additional real-quote plants escaped the proof package without an eligible comparison on the test side.”

### 10. “Harmless” is the wrong denominator for rejected edits

**Sentence.** Line 82 calls the 68 of 74 edits the “cost of strictness” and says all six range refusals were correct rules.

**Evidence.** `bench/mutation/RESULTS.md:4–18` distinguishes no difference on the probes from no semantic difference. It cites a changed employee threshold that matters at exactly one unprobed boundary. `research/reviews/002-design-and-claims.md:65–73` identifies further observable changes in the earlier pool. The genuinely harmless five in the separate manual trial did all break the build. `devlog/DEVLOG.md:127–132,152–160,481–482,723` records three early safety refusals that were checker limitations, then at least five more rules initially refused on a divisor issue. `bench/update2027/runs/AUDIT.md:139–145` proves the three run-16 expressions fit their ranges. Safety of an expression does not adjudicate the legal rule.

**Why it matters.** The 92% is a build rejection fraction within a probe-negative group. It cannot count wasted work or false alarms, and “all six were correct” attributes a stronger conclusion than the range evidence supports.

**Proposed wording.** “The proofs rejected 68 of 74 compiling edits that changed no sampled answer. At least one changed an unprobed legal boundary. In the manual trial the proof build rejected five deliberately result-preserving edits. The range checker also rejected safe expressions, including three in one update submission.”

### 11. Stale theorems can be removed, weakened or kept about an old requirement

**Sentence.** Lines 175–181 promise all-input claims that “cannot go stale unnoticed” and imply Lean automatically provides a counterexample when legal specifications differ.

**Evidence.** Three test suites really did pass with a false sampled property. The same audit records that proof maintainers removed or weakened assertions, including a general self-employment comparison and payroll bounds that could still hold. It also notes stale scope prose on both sides. See `bench/update2027/RESULTS.md:77–83` and `bench/update2027/runs/AUDIT.md:31–36,95–104,113–116,133–137`. The $400 witnesses came from explicitly evaluating a 20,000-value search at zero prior wages. Two authors' current rules were shown equal for every covered input. The fifth agreed with the old rule at the threshold and differed at other values. See `research/process/se400/Compare.lean:3–16`, `result.txt:1–32` in the same directory, and its `README.md:12–41`.

**Why it matters.** A kept universal statement constrains future code. That guarantee does not maintain coverage across revisions or detect when the written statement still proves an obsolete requirement. A failed attempt at an equality proof need not produce a witness. The five-author trial was prompted about rounding and the precise threshold after the lead knew the defect.

**Proposed wording.** “A retained theorem whose program no longer satisfies its statement fails to check. Review still has to catch removed, narrowed or obsolete statements. An explicit witness search found one threshold input on which four alternative readings differed from the old rule. For two authors we also proved full agreement with the repaired rule on the covered inputs.”

### 12. The narrow conventional comparison omits the strongest alternative explanation

**Sentence.** Lines 80, 135, 179–185, 232 and 244 attribute agreement to ordinary code being easy, disagreement discovery to precision required by Lean, and missing conditions in conventional code to a probable shared defect.

**Evidence.** All three baseline implementations used the same research records for a deliberately narrow and precisely specified task (`devlog/DEVLOG.md:345–357`). The 20 hard rules were passed to the second author with the original input list, and some disagreements were filtered after seeing them (`bench/hard20/README.md:3–6,21–38`). The first traditional comparisons found two specification problems. The new business-layer work surfaced four old bugs when the agent had to state periods and sources, and the agent already suspected the main rounding issue from the brief (`devlog/DEVLOG.md:695–705`). The maintenance judges supplied the documents and rounding specification and excluded unresolved points. No matched conventional group wrote broad rules from scratch and submitted to the same blind legal audit. See `bench/update2027/DESIGN.md:42–51` and `bench/update2027/RESULTS.md:53–60`.

**Why it matters.** Shared inputs can increase agreement even when every implementation misses the same taxpayer class. Early concentration on fully specified functions and late adversarial review of a much broader library entangle the method with task selection. Writing a precise independent specification with strong tests and the same validation effort could reproduce some of the benefits attributed to proof. The report records observations consistent with that explanation, but lacks the control needed to judge it.

**Proposed wording.** “We compared sampled outputs for two ordinary implementations of the same 18 functions using shared research and a narrow interface. That comparison exposed two kernel specification problems. Writing explicit periods and sources exposed four existing business-layer errors. We did not compare that exercise with a conventional team given the same brief, or measure the legal coverage of a conventional implementation of the wider library.”

### 13. The paragraph ledgers do not account for every line equally

**Sentence.** Line 122 says the ledgers “account for every line,” gives 160 and 63 gaps, and says the two samples refuted none.

**Evidence.** The Florida audit found two missing passages in a separately selected set of five, and five unmarked gaps behind 30 other entries. It confirmed 21 of 30 nominated gaps as described. Florida recall was nine of at least 11 with one partial, corrected from six of six after searching the fact lists. The federal audit confirmed 25 of 25 nominated gaps and recovered 12 of 19 known open gaps under its own scoring. Twenty-eight of its 63 entries concern one missing question. The two authors classified a legal fact the user is expected to know differently. See `research/ledger/RECALL.md:17–48` and `research/reviews/013-federal-ledgers.md:3–13`.

**Why it matters.** Entries are not independent omissions, and the two counts are not comparable evidence of completeness or productivity. Confirmed, unrefuted and fully described have different meanings.

**Proposed wording.** “The ledgers try to give each passage a disposition. Auditors confirmed 21 of 30 Florida gap descriptions and all 25 federal examples they drew. The Florida audit also found missing passages and unmarked gaps. The federal ledgers recovered 12 of 19 previously known open issues. Several entries can refer to the same missing question, and the authors used different criteria for labelling gaps.”

### 14. Cost and size mix snapshots and accounting definitions

**Sentence.** Lines 66 and 198–204 give exact line counts, an author-group output of “about 329” rules, and 2.0 million early tokens as evidence that proof is cheap.

**Evidence.** The unrevised size table is `devlog/EFFORT.md:73–87`. At the reviewed report commit, the same file selection and Go extraction in `tools/effort.py:21–27,105–119` gives 20,583 baseline Lean lines and 8,613 generated Go formula-and-constant lines. The report gives 20,450 and 8,602. It gives no count command for “4,114 more” and does not say whether it includes the specification files, audit and module imports. The current parameter and condition registers do yield 1,873 constants and 1,261 rule conditions after excluding 66 freelancer interview entries, with 336 of 394 rules having conditions. The six named rule sessions sum to 130 rounded minutes and 831,860 output tokens. Their individual rule outputs in `devlog/DEVLOG.md:267–273,443–467` sum to 316, whereas 329 is the net increase from 56 to 385 rules on main. The 2.0 million early tokens also appear in `README.md:24`, but `devlog/EFFORT.md:11–25,56–71` gives the lead only as a whole-session total, and the counting program uses external transcripts. The phase split cannot be independently regenerated from the published totals. At 09:03 plus two hours the timestamped 385-rule result was still a few minutes away.

**Why it matters.** The combined implementation rate is useful descriptive evidence. It cannot isolate theorem work or marginal cost. Exact counts without one snapshot and consistent inclusion rules are difficult to reproduce.

**Proposed wording.** “The early tree grew from 56 to 385 rules. Six rule-writing sessions used about 130 session-minutes and 832,000 output tokens, including implementation and proofs. These are session totals, and we did not meter the marginal cost of proving.” Date the early spend estimate and publish its aggregation cutoff if available. Recount lines from the same commit or label their snapshot and selection.

### 15. The statistics script checks fewer claims than the report tells readers

**Sentence.** Lines 72 and 268–270 promise every share, interval and test, and imply that `-check` verifies the reported counts.

**Evidence.** `tools/reportstats.py:33–58` reads round verdicts, but hard-codes the reader list, almost all other inputs, 99 findings and the 75 per period. It omits the strong B result from the printed shares. Lines 121–129 regenerate and compare the two SVGs then rework only prose already shaped like the regex. The check matched 14 strings in the reviewed report. It skipped the abstract's 40-of-322 interval and the only 10-of-25 interval because of the 40-character limit, and the 68-of-74 interval because intervening text is too long. It accepts wrong numerators or denominators if their intervals are edited to match. It never checks p-values in prose. The plotted figure counts and many printed denominators thus agree by construction with constants in the same script. `tools/reportstats.py:133–142` also silently assumes nine equal-sized draws for the trend, and the power expression is an approximate single-tail contribution to power under a two-sided normal threshold.

**Why it matters.** A clean exit is a partial consistency check. It does not establish agreement between the report and the recorded samples or validate its analyses.

**Proposed wording.** “The script prints selected calculations and, with `-check`, compares the two generated figures and recomputes intervals in some prose formats. Counts and inference must also be checked against the source records.” If stronger verification is wanted, derive all data from identifiable records, assert sample and category totals, and check the expected number of report fields.

### 16. The literature supports narrower claims about verification and validation

**Sentence.** Lines 42–50 and 224 compress the reasons for skepticism, label the distributed-system findings, compare proof-language scores, and generalize about “larger models” of tax law.

**Evidence.** Reference 1's abstract and public article emphasize the social processes behind trust and name change and specification complexity among several difficulties. Reference 2's public text distinguishes mathematical algorithms from programs' causal behavior. Reference 3 §3.1 supports the CompCert claim, including about six CPU-years. The tool found wrong-code errors in unproved parts, and the result says nothing causal about the stability of the specification. The report's old URL did not open, while the university publication record and public author preprint were available. Reference 4's abstract and introduction describe 16 violations of assumptions in the trusted computing base, mostly at the verified/unverified boundary. The study deliberately investigated that boundary, so the grouping is a description of what it looked for as well as what it found. Reference 5 §4.1 Table 3 explains that 27% and 82% are unions solved by at least one model across different task sets, with Verus at 44%. The study does not compare languages under equal task difficulty. References 6, 7 and 8 support the specification point. Reference 6's setting supplies both code and requirements and checks C contracts. Reference 7's quotation is from its abstract. Reference 8 argues a shift toward scarce expert judgment for mathematical fidelity and significance. Reference 9's public abstract reports 27 versions and excess coincident failures. Reference 10 reports this pattern and a voting benefit among 48 of 69 admitted implementations on one program. Reference 11's 60% is supported for one leaderboard data set, but the abstract does not attribute that number specifically to pairs from different providers. Prior models include broader tax coverage, inter-calculator tests, official examples and proofs of some properties. The tax autoformalization study referenced in `research/prior-work.md:45–59` evaluates cell and form agreement on 51 held-out returns. [Reference 1 abstract](https://cir.nii.ac.jp/crid/1360292619469724288), [reference 2 record](https://doi.org/10.1145/48529.48530), [reference 3 publication](https://www.flux.utah.edu/paper/yang-pldi11/), reference 4 at report line 289, [reference 5 results](https://arxiv.org/html/2509.22908v1#S4.SS1), [reference 6](https://arxiv.org/abs/2610.32053), [reference 7](https://arxiv.org/abs/2610.17358), [reference 8](https://arxiv.org/abs/2608.28997), [reference 9 abstract record](https://doi.org/10.1109/TSE.1986.6312924), [reference 10](https://arxiv.org/html/2606.20158v1), [reference 11](https://arxiv.org/abs/2506.07962), [tax study](https://arxiv.org/abs/2610.02792).

**Why it matters.** The research motivates checking specifications and trusted interfaces. It supplies neither an effect size transferable to tax rules nor a causal comparison of proof languages. References 3 and 4 do not isolate specification stability. “English, changes every year, and has hundreds of exceptions” also describes some laws and tax systems more closely than individual rules.

**Proposed wording.** “Early critiques stressed social trust, changing and complex specifications, and the gap between an algorithm and its execution. Compiler testing found no wrong-code bugs in the verified center of CompCert in that campaign, and a study examining the trusted interfaces of three verified distributed systems found 16 bugs. On different benchmark task sets, at least one model solved 27% of Lean tasks and 82% of Dafny tasks. Broader tax models combine tests against other calculators and official examples with proofs of selected properties.”

### 17. The discussion of professional review extrapolates beyond its only human data

**Sentence.** Line 234 says a qualified person may add “less accuracy than authority and liability” and gives “40 such questions.”

**Evidence.** The cited government report's highlights show only 2 of 19 paid preparers got the refund right and explicitly disallow generalizing the limited site-visit sample. These were tax-preparation visits. The project asks about expert adjudication of software requirements, a different task and role. No such expert arm ran. The statutory-choice table contains 41 rows ending in “nobody yet,” and its introduction says the list is incomplete (`proofs/AMBIGUITIES.md:1–47`). [Reference 12 highlights](https://www.gao.gov/products/gao-14-467t).

**Why it matters.** The refund count is correct. It does not estimate an expert's contribution to model accuracy or determine who would have legal authority or liability. Experts can also disagree.

**Proposed wording.** “We did not measure whether expert review would improve accuracy. The public log records 41 unresolved or unapproved choices. Independent domain reviewers could adjudicate proposed answers and identify remaining disagreements.”

## Low severity

### 18. Define the unit of work and remove the universal workflow claims

**Sentence.** Lines 11 and 54–70 imply every number takes all five links, and every decision and result was logged at the time. Line 120 says the rewritten conditions could be answered.

**Evidence.** The rule count includes non-exported helpers (`devlog/DEVLOG.md:460–467`). Structural literals and legal parameters have different handling (`bench/update2027/runs/AUDIT.md:131`). The blind-list stage was introduced mid-project (`devlog/DEVLOG.md:605–615`). An earlier log entry claimed passing Go tests when one had failed, and another corrected a remembered start time (`devlog/DEVLOG.md:146–150,378–380`). Review 010 says owners could answer nearly every question from their records and documents several paths that skipped asking altogether (`research/reviews/010-conditions.md:3–7,13–23`).

**Why it matters.** A reader may take 394 to mean 394 user-facing legal obligations with identical provenance, and treat conditions as globally enforced. The five links are a model of a workflow that changed over time.

**Proposed wording.** “The project registered 394 rules and helpers. The later workflow added a blind list of legal facts, formal rules and checks of amounts, generated code and application questions. The devlog records decisions and corrections. In one revised batch reviewers judged nearly all the questions answerable, and found ten rules with a remaining wrong result in an excluded or special case.”

### 19. Make the examples concrete without suggesting observed taxpayer harm

**Sentence.** Lines 95–102 say the law exempts “a profit of $433.13,” the regulation “asks for nothing,” and someone who copied the other form line “was charged.”

**Evidence.** The old-rule comparison gives a $61.20 versus $0 constructed case at that exact profit. The foreclosure counterexample includes lender receipt of all proceeds and the required notices. The form label issue concerns separate filers and the risk of copying line 4. The hiring demo used the 2026 payment for a 2027 scenario. See `research/process/se400/README.md:1–4,22–28`, `research/theorem-checks/round-08.md:7`, `bench/hard20/README.md:23–29`, and `devlog/DEVLOG.md:716–721`.

**Why it matters.** The examples are counterexamples under specified facts. The current language can sound like a general foreclosure exemption or observed harm to actual taxpayers.

**Proposed wording.** “At $433.13 of profit, the rule rounded $399.995555 of net earnings up before the threshold check, producing $61.20 instead of $0 on the project's reading. In a foreclosure example where all proceeds went to the lender and notices were given, the rule returned $75,000 instead of $0. A separate filer following the ambiguous form label could have overstated tax by up to $19,628. In a 2027 hiring example, the demo used the 2026 health coverage payment.”

### 20. Give the speed and review claims their measured scope

**Sentence.** Lines 70 and 78 say everything else was judged independently, all 14 reviews are published with answers, 30 million points showed no overflow, and “the proved code is as fast as the hand-written code.”

**Evidence.** Review files 001–014 and responses exist, but the sessions and results also include author checks and same-provider work. The first review itself is attributed to the owner, and ordinary controls and lead shared a model family (`research/reviews/001-owner.md:1–13` and `devlog/DEVLOG.md:345–357,504–518`). The 30 million probes were reported by a separate assistant for an earlier 380-rule snapshot (`devlog/DEVLOG.md:912–922`). The speed test measured three functions in one run with fixed call configurations. The kernel and two controls took 16.6/16.0/11.9 ns for withholding, 11.0/14.1/10.5 ns for individual income tax and 9.7/10.6/9.9 ns for self-employment tax (`bench/differential/speed_test.go:13–32` and `devlog/DEVLOG.md:382–386`).

**Why it matters.** Outside authorship, model diversity and independence are distinct. The timing is a small observation of comparable order of magnitude. It does not establish parity across the library.

**Proposed wording.** “The project published 14 numbered review rounds with lead responses. A separate assistant reported no arithmetic disagreement on 30 million probes of an earlier 380-rule snapshot. In one three-function microbenchmark, kernel and control timings were in the same range.”

### 21. Terms and sections that can be shortened or explained in place

**Sentence.** Lines 54–72, 76, 95, 104, 110–122, 163–177 and 231–249 introduce “link 4,” `range_sound`, “visible,” “second definition,” “fixes the answer,” “fully right,” “own checks,” “ledgers” and “agent-minutes” in different senses or without definitions.

**Evidence.** The implementation meaning of second definition is in `tools/evidence.py:118–124`, the arithmetic theorem's domain is in `proofs/STRATEGY.md:10–17,36–38`, the probe criterion is in `bench/mutation/RESULTS.md:4–6`, and the loss assignment is in `bench/update2027/RESULTS.md:15–17,37–39`. The ledger's scope is in `research/ledger/RECALL.md:1–6`. The times are elapsed session durations counted in parallel, with waits, per `devlog/EFFORT.md:56–71`.

**Why it matters.** The reader needs to know what object is sampled and who or what validated it before interpreting the results. The five links are worth retaining as a map. Repeating them as numbers in the conclusion makes that section harder to read on its own. The abstract, verdict table and conclusion repeat sweeping comparative statements.

**Proposed wording.** “Visible means a mutation changes at least one sampled answer. ‘Answer fixed’ means a theorem equates the rule with a separate formal definition over its declared inputs. A legal ledger records what happened to each source passage. Session-minutes add elapsed time across parallel sessions.” In the update table use “matched the judge at every scoring point and passed the required checks.” Present the four verdicts once and use the conclusion to state what the study established and which questions remain open.

## Checks that held

- Both requested Python commands exited successfully in the review checkout. The statistics script and figures are unchanged in the reviewed version of the report. I independently recomputed binomial endpoints with beta quantiles and checked the reported Fisher values and inspected the interval and Fisher routines. The printed headline values reproduce the quoted calculations under their stated sampling models. I did not start Lean or run the full verification target.
- All nine round files contain 25 records, with 225 distinct theorem names in the original draws. The false counts are 8, 6, 8, 2, 5, 6, 9, 7 and 3, giving 54. The JSON also gives 21 scope, 18 text, six empty, seven unclear and 119 holds. The 18 rechecks from round 4 are separate. The nine completed run records agree in order with `READERS`. The sequence is GPT-6.3 Astra, Claude Opus 5.6, GPT-6.2 Sol, Claude Sonnet 5.6, GPT-6.3 Astra, Claude Opus 5.6, GPT-6.2 Sol, Claude Opus 5.6, Claude Sonnet 5.6. The interrupted Astra run was never counted. The published devlog identifies the late assignments and the switch (`devlog/DEVLOG.md:1086–1091,1153–1155,1236–1238,1336–1347,1370–1376`). For public reproducibility, record the completed reader in each round file.
- The mutation table sources give 17/1,323 first-run misses, 0/396 new visible misses, quick-test misses of 28/410 and 39/459 under the strong suite's visibility criterion, and 0 misses in each strong run. The initial 16 constant substitutions and one rounding miss match the first-run list. The paired update scores and the median 1.20 duration ratio match the recorded result table. The designated 166-mistake file was recorded before its results and the shared subsets of 166, 158 and 156 match the planted report. See `bench/mutation/RESULTS-first-run.md:6–12,64–82`, `bench/mutation/RESULTS.md:8–18`, `bench/control/STRONG.md:13–23` and `bench/update2027/planted/README.md:3–37`.
- The observed ledger counts, hidden freelancer counts and question counts match their linked records. The version 4 labelled people file matches the earlier published digest, and the questions match the reader-start digest. The evidence for the late three wrong-tax cases and the $3,377 case is in `research/reviews/014-freelancer-v4.md:148–160`. See `research/ledger/RECALL.md:30–48`, `bench/return/reader/README.md:3–15,27–36,47–59,67–83` and `devlog/DEVLOG.md:1170–1175,1355–1366`.
- The 394 registered rules, 1,873 quoted parameter records, 1,261 non-interview condition records and 336 rules with those conditions reconcile with the reviewed commit. The 392 “answer fixed” headline agrees with the last recorded audit count, and the one marked independent is the self-employment rule. The independent mark has a stricter meaning than the twenty secondary implementations in the evidence index. The reported 41 minutes and 103,264 tokens for the strong suite and the 112 sessions, 46.6 session-hours, 9,675,575 output tokens, and 1,267,982,097 cached input tokens in the overall accounting agree with the effort table. The six-agent rule count has the attribution issue in finding 14. See `devlog/DEVLOG.md:1049–1063,1209–1211,1351`, `devlog/EFFORT.md:16–25,60–71`, `research/EVIDENCE.md:13–21` and generated registers under `kernel/testdata/`.
- I opened public material for all twelve references at the claim level, using public records or copies for references without a working direct citation, and the tax work supporting §2's survey summary. I checked the public Lean introduction for the language description. The references support the qualified observations above. [Lean introduction](https://lean-lang.org/), [limited preparer study](https://www.gao.gov/products/gao-14-467t).
- The defensible verdict is narrow and useful. C1 holds for the conditional arithmetic claim. Concrete wrong results refute C2 for this implementation. Late defects show the workflow had not converged by its chosen stop, and C3's rate of improvement remains unresolved. C4 has no demonstrated overall winner. The case study does not identify what would happen with no human direction or with an expert reviewer.

## Answers of the lead

All 21 findings are accepted. The report was rewritten after this review; line numbers above refer to the version at `7eb0018`. "Changed" names the section of the present report, `docs/REPORT.md`.

| # | Answer | Change |
|---:|---|---|
| 1 | Accepted | The abstract, C4 and §8 no longer say "as well" or "equal". §8 says that each side was measured on its own kind of sample, that the two zeros do not prove equality, and gives the 20 unusual faults, 155 against 156, and the two packages that did not build |
| 2 | Accepted | §6 names the different states, the changed criterion from round 3, the readers, and says that we cannot say whether the rate fell. "More likely too low than too high" is gone; §10 says that the direction of the error is unknown. The trend test and the contrast between readers stay, as analyses chosen afterwards. The readers are named in Figure 2 instead of in each round's file |
| 3 | Accepted | 40 of 322 is given as a count without an interval, in the text and in Figure 1, and includes callers of the rules. The constants are 0 of 60 random ones; the 20 risky ones are mentioned apart. §3 and Figure 1 say under which assumption the intervals hold. §5 says that the four checks support each other in kind, not in number |
| 4 | Accepted | C1 is limited to the arithmetic of the rules, given the trusted parts. "Nearly free", "almost nothing" and "nearly all remaining risk" are gone. §9 says that the price of the proofs was not isolated. §8 says that precise writing raised questions |
| 5 | Accepted. The sentence that the builders "drew no conclusion" was false; the draft at `7ab93e8` shows it | §7 now tells what the draft said, what it recommended and what it got wrong, that the authorship of the critiques is inferred from their wording, and that a fixed rule for an outside review was not tested |
| 6 | Accepted | §1 counts coverage as part of "suffice". §11 proposes four arms with limits for wrong amounts, refusals and cost fixed in advance, several implementations in each arm, and says that about 280 cases per arm is not enough for all four |
| 7 | Accepted | §6 says that groups and scope differed, that no version met the target, and that two of the three late cases were wrong amounts. The arithmetic is reported as 31 lines on 2,463 returns that both programs worked out |
| 8 | Accepted | The table says "passed its own checks and matched the judge on every scoring point". The paired test (p = 0.50) replaces Fisher's test in text and script |
| 9 | Accepted | §3 says that two thirds of the outside amounts share the source of the rule. §8 names the three further misses and limits the conclusion to that case |
| 10 | Accepted | "Harmless" is gone. §4 gives 68 of 74 edits that changed no sampled answer, the one that did change the law's result, and the five deliberate ones apart |
| 11 | Accepted | §8 says that a theorem can be deleted or weakened, and that this happened; and that a search has to look for the differing case |
| 12 | Accepted | §8 names the alternative explanation and the missing control. §4 says that both ordinary versions used our research and a precise task |
| 13 | Accepted | §6 says "meant to", gives 21 of 30, 25 of 25, 12 of 19 and the one question behind 28 entries |
| 14 | Accepted | §9 gives 316 rules, 130 session-minutes and 832,000 tokens as an order of magnitude. Sizes are counted again from the final tree. The 2.0 million is what was recorded at the time; the published totals cannot reproduce it |
| 15 | Accepted | The script now says what it checks, refuses an interval for a count that is not in its list, and fails if an interval stands without its count. It includes the strong tests of version B and the size of each draw. p-values in the prose are still not checked, and §13 says so |
| 16 | Accepted | §2 is narrower for references 1 to 5, 10 and 11. The link of reference 3 is replaced |
| 17 | Accepted | The government study is no longer used. §11 says that a human expert was not measured. The count of open choices is taken from the file |
| 18 | Accepted | §3 says that the steps are those of the end of the day, and which came late. The count is of exported rules; helpers are not in it |
| 19 | Accepted | §5 calls the four examples constructed and gives their facts |
| 20 | Accepted | The 30 million points are no longer mentioned. The speed is called a small measurement of three functions |
| 21 | Accepted | "Visible", "ledger" and the fixed answer are explained where they first appear. The conclusion no longer refers to numbered links |

21 accepted, none rejected, none open. The report has not been reviewed again after the rewriting.
