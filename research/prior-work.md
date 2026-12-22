# Prior work: checking tax rules and tax software, and the cost of proofs

Written 2026-12-22 by the external-test agent, which did not read this project's proofs or code. The comparisons below are therefore about what
*could* be compared, not claims about what this project achieves.

**How each source was read.** Each entry carries one label.

- **[text]**: the paper or report was downloaded, and the numbers quoted here were read in its text. Not every page was read.
- **[abstract]**: only the abstract, or the abstract and a few sentences found by word search.
- **[secondary]**: known only from a search result or from another paper that cites it. Check before relying on it.

## 1. Summary

1. Lean models of tax law already exist, some far larger in coverage than this project. "First tax law in Lean" would be false.
2. The published work found here falls into three groups: models checked by *tests* against other calculators (Lexifina, Law&Order), testing of *existing*
   software (TenForty, CUTECat), and proofs about the *language or compiler* and not about the tax rules (Catala, Mlang).
3. No work was found that takes payroll and business taxes of one employer from a quoted legal text, through proofs for every input, to generated code
   in a production language. That is a statement about this search (fewer than twenty queries), not proof that none exists.
4. Independent tax programs written by careful teams still disagree. The most common useful result in this field is a bug in *both* sides.

## 2. Formal models of tax law in Lean

### Lexifina: US tax code and 202 national tax systems [text]

- Report: "Formalizing the US tax code", 10 November 2026, https://lexifina.com/blog/formalizing-the-us-tax-code . Models:
  https://github.com/lexifina/lean-tax-models . Data (CC0): https://github.com/lexifina/tax-calculator-benchmarks . Calculator findings:
  https://github.com/lexifina/tax-calculator-search . Self-published by a company; no peer review was found.
- **What they did.** Translated Title 26 into Lean with AI, modelled the 2025 federal income tax of a household, and compared it with three other programs.
- **Measured.**
  - 5,000 households: all figures equal to PolicyEngine-US on 4,993; the other 7 differ by at most $11, all in the earned income credit.
  - The comparison found two mistakes in their own model, 14 bugs in UsTaxes (affecting "about one ordinary household in six"), and a missing eligibility check
    in Tax-Calculator.
  - 257 automatic findings in the text of Title 26, of which they judged 138 real drafting faults.
  - The later data set for 2026 has 1,642,112 US households for each of two packages. Adding up its `summary.parquet`: federal income tax agrees on 92.5%
    (PolicyEngine-US) and 94.2% (Tax-Calculator); employee and employer payroll tax agree on 99.95%. Their rule for agreement is $1 or 0.5%, whichever is larger.
  - Official calculators of tax authorities: 345 open mistake records, 296 of them confirmed by a second reviewer. 269 differences were put down to their own model.
- **Properties.** *Proved in Lean for every input:* the state and local tax cap and the car-loan and overtime deductions never grow when income rises; the IRS Tax
  Table is between $5 below and $6 above the rate formula for every income under $100,000; the Schedule 8812 form never gives less than the statute, and equals it when
  there are no other dependents. *Tested on 121.5 million generated cases, not proved:* take-home pay does not fall when income rises; swapping two spouses does
  not change the tax; tax is not negative; net income does not exceed gross income plus benefits; no large unexplained change from 2025 to 2026.
  Violations: 288,462 take-home drops, 50,146 spouse swaps, 6 negative taxes. The authors stress that a violation can be what the law says.
- **Comparison with this project.** The closest prior work. Compare: which properties are *proved* and which only tested; whether each number carries a
  quotation from the law; and whether the program that runs is the object that was proved. Their Florida cases are in `bench/external/lexifina-us-coverage/`.

### "Law And Order: Tax Law Autoformalization" [text]

- Han, Takashima, Wei, Li, Genesereth, arXiv:2610.02792 (October 2026), https://arxiv.org/abs/2610.02792 .
- **What they did.** Language models translate IRS forms and instructions, cell by cell, into more than 10,000 lines of Lean. Cells that disagree with
  OpenTaxSolver returns are regenerated. The result is tested on TaxCalcBench returns that were not used for repair.
- **Measured.** With GPT-6, 100% of held-out returns for 2024 and 2025. A model answering directly reached at most 66% (with web search). The gain
  depends on the model: ordinary self-debugging also reached 100% for GPT-6 on 2025, and it beat their method for the two Claude models and Kimi K3.
  The test returns cover 98.6% of cells but 73.1% of branches (2024).
- **Proofs.** For 50 sampled cells they tried to prove the generated and the reference implementation equal: 43 proved; 7 had counterexamples, of which 6 were
  errors in the generated code and 1 was an error in the reference ($400,000 used where the instructions say $200,000).
- **Properties.** Cell-by-cell equality with reference returns; equivalence of two implementations on a sample. No general property of the tax was found in the text.
  The two example proofs in the appendix use `rfl` for an equality and `native_decide` for a counterexample. `native_decide` trusts the Lean compiler, and this project forbids it.
- **Points to note.** The Lean excerpt in the paper computes with floating-point numbers. The abstract speaks of 26 forms and the conclusion of 30.
- **Comparison.** Their 7 of 50 is a published rate at which test-passing generated tax cells were still wrong or differed: a direct measure of what a proof adds
  over tests. The comparable number here is how many rules passed all tests and then failed a proof.

### us-tax-code-lean [text of the README only]

- https://github.com/kavanaghpatrick/us-tax-code-lean . States 765 sections of Title 26, 537,400 lines of Lean, 607 theorems and 17 remaining `sorry`, dated December
  2025. It lists FICA as missing and FUTA as partial. The claims were not checked by building it. About 885 lines per theorem suggests that most of
  the text is definitions; a theorem count alone says little.

### lawlib [secondary]

- A search result describes a Lean library of US tax and benefit parameters and formulas, including payroll tax, as a "verified twin" of PolicyEngine-US.
  The address given, https://github.com/than4213/lawlib , returned 404 when tried. Unconfirmed.

## 3. Languages and compilers for law

### Catala [text]

- Merigoux, Chataing, Protzenko, ICFP 2021, arXiv:2103.03198, https://arxiv.org/abs/2103.03198 .
- **What they did.** A programming language that follows the default-and-exception structure of statutes, applied to section 121 of the US tax code and to
  French family benefits. (The brief for this survey also named section 132; in the sources read, section 132 is a CUTECat benchmark.)
- **Proved.** In F\*: type safety of the two core calculi, and correctness of the translation from default terms to an ordinary lambda calculus. About 3,500 lines
  and one person-month, for a translation of about 100 lines. The compiler that runs is separate OCaml code, compared with the proof "side by side".
- **Measured.** Their results matched the official simulator of French family benefits on the cases it could run. One case was missing there, so they read the source
  of the related OpenFisca program and found an error: an income cap wrongly applied to one-child families in overseas territories. It was fixed. The error was
  found by reading code after formalizing the law, not by a proof or a test.
- **Properties.** About the *translation*, not the law. A run-time error occurs when two exceptions conflict. Correct reading of the law rests on a lawyer and a
  programmer working in pairs.
- **Comparison.** They state openly that the proved translation and the shipped compiler are two texts compared by eye. Compare this with how Go is printed from
  the Lean object here, and state what part of the printer is trusted.

### Mlang, a compiler for the French income tax code [text]

- Merigoux, Monat, Protzenko, CC 2021, arXiv:2011.07966, https://arxiv.org/abs/2011.07966 .
- **What they did.** Recovered the meaning of the tax authority's own language and wrote a new compiler (about 9,000 lines of OCaml) for about 92,000 lines of rules.
- **Proved.** Type safety of the core language, in Coq.
- **Measured.** Full agreement with the authority on 476 usable official tests and on 1,267 tests made by mutation. Fuzzing found bugs in their own optimiser.
  Results were unchanged when 64-bit floats were replaced by 1,024-bit floats.
- **Comparison.** The best example of testing against a tax authority's own expected results, as `bench/external/irs-p15t-wage-bracket/` does with IRS tables.

### CUTECat [text]

- Goutagny, Fromherz, Monat, ESOP 2025, arXiv:2410.18212, https://arxiv.org/abs/2410.18212 .
- **What they did.** Automatic test generation by concolic execution for Catala programs.
- **Measured.** French housing benefits (19,655 lines including the legal text): 186,390 tests in 6 h 37 min. Section 132 (133 lines): 10 tests. Injected errors were
  reached in 0.55 s on average.
- **Properties.** No run-time error: no division by zero, no missing definition, no two conflicting exceptions. It does not say whether amounts are right.
- **Comparison.** "Every input has exactly one applicable rule" is the property to compare. In Lean a total function gives it by construction, which is worth saying
  because their tool exists to find violations of it.

## 4. Testing tax software without knowing the right answer

### TenForty: metamorphic testing of OpenTaxSolver [text]

- Tizpaz-Niari, Monjezi, Wagner, Darian, Reed, Trivedi, arXiv:2205.04998, https://arxiv.org/abs/2205.04998 .
- **What they did.** Wrote 16 relations between the returns of similar taxpayers and searched for violations for 15 minutes each, on tax years 2018 to 2021.
- **The 16 relations**, in short form:
  1. being over 65 or blind never makes the outcome worse; 2. nor does having such a spouse on a joint return;
  3. married filing separately gets no earned income credit (2020); 4. nor does a joint return above the income limit ($56,844 in 2020);
  5. qualifying for that credit gives a better outcome than not; 6. a higher credit claim never gives a worse outcome;
  7. more child tax credit never gives a worse outcome; 8. more qualifying children never do, after adjusting for income (four returns compared);
  9. married filing separately gets no education credit; 10. nor does a joint return above $180,000;
  11. below $160,000, claiming the education credit never hurts; 12. it is worth at least as much below $160,000 as between $160,000 and $180,000 (four returns);
  13. medical expenses under 7.5% of income change nothing; 14. itemized amounts change nothing when the standard deduction is used;
  15. itemizing less than the standard deduction never helps; 16. itemizing more than it never hurts.
- **Measured.** No violation for 2018 and 2019. For 2020, relations 3, 4, 9, 10, 11, 13 and 16 failed; for 2021, relations 4, 9, 10, 11, 13 and 16. Some failed on nearly
  every test (4), others on 10 of 36,235 (16 in 2020). First failures took up to about 70 seconds. They see the pattern as rules not updated when the law changed.
- **Comparison.** These are monotonicity, eligibility cut-off and "irrelevant input" properties. A proof covers all inputs where they had 15 minutes of search. Rare
  failures (10 in 36,235) are the case where that difference matters. The relations concern household credits and carry over to a business only in form.

### Synedrion: agents that write tax code, with higher-order relations [text]

- Gogani-Khiabani, Trivedi, Saha, Tizpaz-Niari, ICSE 2026, arXiv:2509.13471, https://arxiv.org/abs/2509.13471 .
- **Properties.** They point out that "more income, more tax" also holds for a wrong flat tax. So they compare *rates of change* over three or more inputs:
  proportional increase inside a bracket, a jump in the rate at a threshold, and saturation once a cap is reached.
- **Measured.** Six benchmarks from brackets to retirement distributions. On the hardest, the lowest pass rate over ten runs rose from 45% to 69% for GPT-4o-mini when the
  higher-order tests were added.
- **Comparison.** Strong guidance for choosing theorems: a monotonicity theorem alone is weak. Exact slope inside each bracket, continuity at each threshold and
  constancy above a cap are the proved forms of their three relations.

### LLMs for maintaining tax software [abstract]

- Gogani-Khiabani and others, arXiv:2504.18693, https://arxiv.org/abs/2504.18693 . Updating last year's code for new IRS text. Reported accuracy of the top-ranked
  candidate runs from 0% to 100% depending on model, prompt and task.

## 5. Benchmarks for reasoning about tax

### SARA [text, and the dataset itself]

- Holzenberger, Blair-Stanek, Van Durme, 2020, arXiv:2005.05257; version 2, ACL 2021. https://nlp.jhu.edu/law/sara_v2/ . MIT licence.
- 376 cases (276 yes-or-no, 100 amounts) on simplified sections 1, 2, 63, 68, 151, 152, 3301, 3306 and 7703. A hand-written Prolog program solves all of them;
  the 2020 language models did no better than a constant guess.
- 131 numeric cases are in `bench/external/sara/`. The employer-tax part is nearly all yes-or-no: one case has a correct FUTA amount.

### "Language Models and Logic Programs for Trustworthy Tax Reasoning" [text]

- Jurayj, Holzenberger, Van Durme, AAAI 2026, arXiv:2508.21051, https://arxiv.org/abs/2508.21051 .
- **What they did.** A model translates the facts, and in some set-ups the statute, into Prolog; a solver computes; the system may refuse to answer. Tested on the
  100 SARA amounts, correct to the dollar.
- **Measured.** They price errors with the 20% penalty of section 6662 and a refusal at $270 (the IRS estimate of what an average filer spends). Without the
  hand-made statutes, the best configuration costs $47.43 a return (their interval: 22.16 either way): OpenAI o3 writes Prolog once and the solver runs it; 75 correct, 15 wrong, 10 refused.
  With hand-made statutes and retrieved examples, GPT-5 reaches $15.78 (10.34 either way): 86 correct, 9 wrong, 5 refused. The prices leave out the cost of running the models.
  The paper's text says the $15.78 system accepts an answer only when two samples agree; its Table 3 gives $15.78 for a single sample and $29.28 for two that agree.
- **Property.** In some configurations an answer is accepted only when two derivations agree. For GPT-5 with the hand-made statutes that lowered wrong answers
  from 9 to 6 and raised refusals from 5 to 10.
- **Comparison.** Their cost per return is a good common scale: a wrong amount and a refusal both have a price. It fits a project that prefers an honest gap.

### TaxCalcBench [text for 2024, README for 2025]

- Column Tax, arXiv:2507.16126, https://arxiv.org/abs/2507.16126 ; https://github.com/column-tax/tax-calc-bench . MIT licence.
- 51 federal returns for 2024. Best model in the paper (July 2025): 32.35% of returns fully right, 51.96% within $5 a line. One main cause: using the rate formula where the
  IRS requires the Tax Table. The paper's example is $2,789 by formula and $2,792 by table.
- The README's leaderboard for 2025 returns (realistic PDFs, state returns) shows up to 89.80% strict in the version read on 2026-12-22.
- Not imported here: the returns are personal, not business. **Lesson for this project:** say for each amount whether the formula or the table is the legal rule.

### LegalBench [abstract] and later work on SARA

- Guha and others, arXiv:2308.11462. Repackages SARA as `sara_entailment` and `sara_numeric`. Another paper that uses it, "On Verifiable Legal Reasoning" (arXiv:2509.00710)
  [abstract], reports 76.4% against a baseline of 18.8%, but counts an answer as right **within 10%**, following LegalBench. Such figures cannot be compared
  with exact-dollar results.
- "Can GPT-3 Perform Statutory Reasoning?", arXiv:2302.06100 [abstract]: better than earlier results on SARA, but poor on made-up statutes the model cannot have seen.

## 6. AI agents and Lean proofs about real software, 2025 and 2026

| Work | What was measured | Read |
|---|---|---|
| Xu and Odersky, "Agentic Proof Automation", https://arxiv.org/abs/2601.03768 | Type soundness of a research language in over 14,000 lines of Lean 4. 189 tasks, 87% succeeded, 16% needed a person. Proof repair: 43 of 48. People wrote definitions and chose strategy. | [text] |
| "Agentic Verified Optimization of Real-World Software", https://arxiv.org/abs/2610.30188 | Agents wrote faster programs with a proof of equality for 156 of 189 reference functions. 17 applications in C, C++, Go or Rust moved to Lean; the ports are checked by differential tests, not proved. | [abstract] |
| "Scaling Lean Theorem Proving for Real-World Code Verification", https://arxiv.org/abs/2610.38174 | On statements about real Rust code: 1,054 of 2,000 proved (52.7%) in 30 minutes each. Nearly all of the older benchmarks solved. | [abstract] |
| "Lean-Blockchain Agentic Coding", https://arxiv.org/abs/2612.07467 | 24,232 lines of Lean for the meaning of a part of Python; interpreters proved equal to it, 29 times faster after 41 rounds. The rounds took about 129 hours; a step took 1 to 14 build attempts (median 2). Tokens were not metered; the operator estimates about $50 a round. | [abstract, and the section on effort] |
| Rust-to-Lean pipeline with AI provers, https://arxiv.org/abs/2605.30106 | Cryptographic code; which proof goals AI closed and which needed people; trouble with changing tool versions. | [abstract] |
| lean-zip (a zlib in Lean) | Reported: later fuzzing found no memory fault in the proved code, but a buffer overflow in the Lean run-time library. | [secondary] |

The last row matters here: a proof covers the model, not the run-time system, the printer or the Go compiler. Cost data are thin: arXiv:2612.07467 gives
hours, build attempts and an estimate in dollars, and arXiv:2610.38174 plots time and cost for each solved task of one benchmark (its Figure 5; the values were not read).
No source gave metered tokens or money per line of proof in the parts read, so a measured record from this project would add to them.

## 7. Proof effort in earlier verified systems

| System | Code | Proof | Ratio (computed here) | Effort | Read |
|---|---|---|---|---|---|
| seL4 kernel (2009), https://trustworthy.systems/projects/OLD/l4.verified/numbers and Klein and others, SOSP 2009 | 8,700 lines of C | 200,000 lines of Isabelle | about 23 to 1 | proof about 20 person-years, 9 of them for reusable tools; kernel itself 2.2. The authors estimate 6 for the proof if repeated. | [text] |
| CompCert (2009), Leroy, https://xavierleroy.org/publi/compcert-CACM.pdf | about 5,900 lines (14% of 42,000) | about 31,900 lines (76%) | about 5.4 to 1 | about 3 person-years | [text] |
| Cedar (2024), https://arxiv.org/abs/2407.01688 | Lean model 1,673 lines; Rust 15,693 | 5,714 lines of Lean | 3.4 to 1 over the model | validator soundness, 4,686 lines, in 18 person-days [secondary: AWS blog] | [text] |
| Catala core (2021) | about 100 lines of translation | 3,500 lines of F\* | about 35 to 1 | 1 person-month | [text] |

- Later papers give other figures for CompCert (six person-years and 100,000 lines in arXiv:2601.03768) because it grew. Always name the version.
- **Bugs found while verifying.** seL4: 144 during the C proof, 16 earlier by testing. Cedar: 4 during proofs, 21 by differential and property testing. The two methods find
  different bugs, which supports keeping `bench/external/` beside the proofs.
- **Cost of change.** One seL4 change that touched less than 5% of the code cost about 1 person-year, 17% of the original proof effort. For tax rules, which change every year, the number
  to record is the effort of moving the proofs from one year to the next.

## 8. Error rates of real tax and payroll work

| Finding | Source | Read |
|---|---|---|
| 17 of 19 undercover visits to paid preparers gave a wrong refund. A small sample that cannot be generalised. | GAO-14-467T (2014), https://www.gao.gov/products/GAO-14-467T | [text] |
| 28 returns by unlicensed preparers, 11 correct (39%). | TIGTA 2008-40-171 | [secondary]; the archived PDF did not download |
| About 80% payroll accuracy and 15 corrections per pay period; $291 for an average error (2022). The survey was published by a payroll software vendor. | EY for Paycom, December 2022 | [secondary] |
| 6.8 million employment tax penalties, $4.5 billion, in one year. Not split by cause; many are for late payment, not miscalculation. | Bloomberg, 2014, citing IRS data | [secondary] |
| A tax agency published a wrong wage-bracket table and corrected it in May 2023. | Idaho State Tax Commission, https://tax.idaho.gov/pressrelease/withholding-table-correction-for-2023/ | [text] |
| OpenTaxSolver: 7 of 16 relations violated for 2020. UsTaxes: 14 bugs. | sections 4 and 2 above | [text] |

No published error rate for commercial payroll software was found. The preparer and survey figures mostly measure wrong *facts* (unreported income, wrong hours),
which no proof about formulas can prevent.

## 9. Properties checked in the literature

| Property | Who | How |
|---|---|---|
| Equal to an authority's expected results | Mlang, Law&Order, Lexifina | tests |
| Equal to another program | Lexifina, Cedar; Law&Order on sampled cells | tests; proof for 43 of 50 cells |
| Monotone in income, or in a deduction or credit | TenForty (6 to 8), Lexifina | search; proof for three deductions |
| Take-home pay does not fall when pay rises | Lexifina | tests; often false in law, at cliffs |
| Correct slope in a bracket, jump at a threshold, constant above a cap | Synedrion | tests |
| Eligibility stops at the legal limit | TenForty (3, 4, 9, 10) | search |
| Irrelevant input changes nothing | TenForty (13, 14) | search |
| The better option is never worse | TenForty (15, 16) | search |
| Symmetry between spouses; tax not negative | Lexifina | tests |
| Bound on the difference between table and formula | Lexifina | proof |
| Exactly one rule applies, no run-time error | Catala, CUTECat | run-time check, concolic tests |
| Compiler or translation keeps the meaning | Catala, CompCert, seL4 | proof |

Not seen for tax in the sources read, and so worth reporting if this project has them: exact conservation of cents when an annual amount is split over pay
periods; rounding error bounds over a year of payrolls; freedom from integer overflow in the shipped code; and a machine-checked link from each constant to a legal quotation.

## 10. Suggestions for comparing results

1. Report cases passed for each source and topic from `bench/external/`, with disputed cases listed separately.
2. State three relations of TenForty and the three of Synedrion as theorems where they make sense for a business, and say which were already proved.
3. Report proof lines per model line, bugs found by proof and by tests separately, and effort for a change of tax year.
4. Report exact-cent agreement. If a tolerance is used, give it: published figures range from exact to 10%.

## 11. A new finding from building the test set

PolicyEngine-US 2.239.25 and Tax-Calculator 6.8.5 disagree for 2026 on the new $400 minimum deduction of section 199A(i) when the business is a specified service
business above the income range. See `bench/external/tax-calculator/README.md`. It was not reported to either project.
