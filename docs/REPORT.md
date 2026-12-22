# Proofs without a human: does it suffice, and is it better?

*A case study of proof-backed business software written by AI agents. December 22, 2026.*

*This is a research report, not tax advice. No tax professional reviewed the work. The AI agent that led the project wrote the report and so judges its own work. An agent of another provider [reviewed the draft](../research/reviews/015-report.md); its objections changed most sections.*

## Abstract

**Thesis under test.** If coding backed by machine-checked proofs can suffice without a human touch, it is the better way to build business software.

**Method.** In one day, AI agents directed by one person stated 400 tax rules of three governments (United States, Florida, Miami-Dade County) in Lean 4, proved theorems about them, and printed a Go program from the proved rules. Then agents tried to refute the result: with planted faults, ordinary programs, strong conventional tests, an experiment in which nine pairs of agents updated the code to a changed law, blind readings of the law, nine random draws of 25 theorems to compare with the statutes, and four hidden tests of a tax return for freelancers.

**Results.** The proofs tied the program to its specification: they caught all 396 visible faults of a new sample. They did not tie the specification to the law. At nine points of the project, reviewers judged 54 of 225 drawn theorems false as statements about the law, 24% (19 to 30), although every proof is valid. A comparison with blind lists of facts recorded a wrong result for 40 of 322 rules. Wrong amounts still came up in the last reviews. Strong conventional tests also caught every visible fault of their own sample. In the update experiment, two of nine packages with proofs did not build, against none of nine with tests.

**Conclusion.** Here, proof-backed coding without expert human judgement did not suffice, and it was not shown to be better. Proofs had real but narrower benefits (section 8). We did not measure whether a human expert would have closed the gap. Section 11 outlines that experiment.

## 1. The thesis, taken apart

The thesis has the form "if A, then B". Three terms need a definition.

- **Proof-backed coding.** The business rule is written in a language with a mathematical meaning, a machine checks theorems about it, and the program is generated from the rule. Here the language is [Lean 4](https://lean-lang.org) and the program is Go.
- **Without a human touch.** No person writes or corrects a rule, a theorem, the code, or the reading of the law. **Direction** is something else: a person says what to build and what to doubt. This project had direction, and no other human contribution that we know of (section 7).
- **Suffice.** A user who enters true facts gets the right amount, and gets it in most ordinary cases. A refusal is acceptable for a rare case. A wrong amount without a warning is a failure, whatever has been proved.

This gives four claims that can be tested.

| | Claim | Verdict | Section |
|---|---|---|---|
| C1 | Proofs by agents make the program compute what the specification says | **Supported** for the arithmetic of the rules, given the trusted parts named in section 3 | 4 |
| C2 | Agents alone get the specification to match the law | **Refuted for this system** | 5 |
| C3 | If not at once, then by repetition: more agents, more rounds | **Not shown.** Wrong amounts still came up at the end; whether the rate fell is unresolved | 6 |
| C4 | On equal terms, proofs beat ordinary code with strong tests | **Not shown.** Neither way of working came out ahead overall | 8 |

"Suffices" needs C1 and C2 or C3. "Better" needs C4.

![Measured shares of errors. Between code and specification, and for numbers copied from the law, they are near zero. Between specification and law they lie between 12% and 50%.](fig-shares.svg)

*Figure 1. Errors found on the two sides of the specification. The rows count different things in different samples, so they must not be averaged or compared one by one. Lines are exact 95% intervals and assume independent random draws, which holds only roughly. The fact lists have no interval, because they are a count over a chosen set of rules.*

## 2. Background

**The old objection.** In 1979 De Millo, Lipton and Perlis doubted that program proofs could earn trust the way mathematics does, partly because real specifications are complex and keep changing [1]. Fetzer's 1988 essay asks what a proof about a program can say about the machine that runs it [2]. Engineers use two words for the same divide. *Verification* asks whether the program meets the specification. *Validation* asks whether the specification is what we need. A proof answers only the first question.

**What verified systems showed.** A test campaign of about six CPU-years found no wrong-code bug in the verified middle of the CompCert compiler, though it had found some in the unverified parts [3]. A study of three verified distributed systems found 16 bugs. They sat mostly at the border between verified and unverified parts, which is also where the authors looked [4].

**Agents and specifications.** Agents can now prove many things about a specification that somebody hands them: at least one of the models in a 2025 benchmark solved 27% of its Lean tasks and 82% of its different Dafny tasks [5]. Three papers of 2026 look at the step that concerns us. One finds that generated specifications can pass verification although the code is wrong [6]. The second states that a proof "says nothing about whether the specification captures what the author meant" [7]. The third argues that free proof checking moves the work to the few people who can judge what a statement means [8].

**Independent agents.** In 1986 Knight and Leveson had 27 programs written independently from one specification. Several failed on the same inputs far more often than independence would predict [9]. A repetition with 48 programs by coding agents finds the same, and also a clear benefit from voting [10]. Models of different providers share errors too: on one leaderboard, two models gave the same answer in 60% of the cases in which both were wrong [11].

**Tax law.** This is not the first tax law in Lean. Our [survey of prior work](../research/prior-work.md) names broader models, most of them checked mainly against other calculators.

## 3. What was built, and how

**The chain.** By the end of the day, the way from the law to an answer had five steps.

| Step | Guarded by | Kind of guard |
|---|---|---|
| Law → list of facts, exceptions, conditions | blind readers, reviews | judgement |
| Number in the law → constant | the quote, which a script finds in the archived text | text search |
| Facts → rule in Lean | theorems; second definitions of the rule | proof about what somebody wrote down |
| Rule → Go | a theorem that exact arithmetic and Go's 64-bit arithmetic agree on the declared inputs; the printed Go is parsed again and compared | proof and test |
| A user's situation → inputs of the rule | questions, and a refusal when an answer does not fit | judgement |

Proof covers the fourth step and the inside of the third. The first and the last step touch the world, and no theorem reaches them. The Lean kernel, our model of Go's arithmetic, the program that prints the Go, and the Go compiler are trusted and tested, not proved ([list](../proofs/STRATEGY.md)).

**Size.** 400 rules, 1,877 legal constants with a quote each, and 1,333 conditions under which a rule applies. 22,870 lines of Lean stand behind 8,646 generated lines of formulas and constants; the second definitions of section 5 add 4,167 more lines of Lean. On top are a layer that decides which taxes apply, an API, a portal and two demos.

**Process.** Most of the rules were written in the first two hours. The lists of facts, the conditions and the second definitions came later, as answers to criticism ([process](../proofs/PROCESS.md)). No `sorry`, no added axioms, no native evaluation. The [devlog](../devlog/DEVLOG.md) records decisions, results and mistakes as they happened, with corrections.

**Who judged.** Some outside data was collected at the start by an agent that could not see the rules: official tables and examples, and results of two open-source tax models. Two thirds of these amounts come from the very publication that a rule was written from, so they test copying and arithmetic, not the reading. The other judgements come from AI agents of two providers with the order to refute. The lead had to answer every point in writing, and the [reviews](../research/reviews/README.md) and [theorem rounds](../research/theorem-checks/README.md) are published with the answers.

**Statistics.** "24% (19 to 30)" is a share with its exact 95% interval. The intervals treat the units as independent random draws. Our units often share a rule, a gap or a reader, so real uncertainty is larger. Most analyses were chosen as the work went on. Only the update experiment had a design that was fixed and published before the first run, and only the later hidden tests had their data fixed before the program that they tested.

## 4. Code against specification

**Planted faults.** One small fault at a time was put into the proved rules. A fault is *visible* if it changes at least one of 600 sampled answers of the rule. In the first run the theorems missed 17 of 1,323 visible faults, 1.3% (0.8 to 2.0). Sixteen were wrong constants in rules that shared one general proof: "the tax is the amount times the rate, for any rate" is just as true of the wrong rate. After stronger theorems, none of 396 new visible faults was missed ([data](../bench/mutation/RESULTS.md)).

**Numbers.** In 60 randomly drawn constants, and in 20 chosen because they looked risky, a reviewer found no wrongly copied number. In a few cases the quote or the edition did not support the whole use made of the number ([review 008](../research/reviews/008-law-archive-and-constants.md)).

**Was there a problem to solve?** Two agents wrote 18 of the functions in ordinary Go, in about four minutes each. They used our research and a precise task, but did not see our rules. On a million points per function they agree with the kernel, except in one case on which the law is silent ([data](../bench/differential/RESULTS.md)). The later author of strong tests found no error in either version. So for these well-specified functions, ordinary code had none of the errors that proofs exclude. The proved kernel needed two corrections to reach agreement, and both were errors of its specification.

**The price of strictness.** The proofs rejected 68 of 74 edits that changed no sampled answer. At least one of these did change the law's result at a point that the sample missed. In a separate trial they also rejected five of five edits that were meant to change nothing. The overflow check refused several rules that could not overflow, among them three in one submission of the update experiment.

## 5. Specification against law

Four checks by different agents and methods all found wrong results. They used different samples and different standards, so they support each other in kind, not in number.

| Check | What was found |
|---|---|
| A reader worked 40 rules by hand, drawn by government from those without outside evidence | 20 of 40 wrong or misleading in some real case, 50% (34 to 66) ([review 003](../research/reviews/003-reading-of-the-law.md)) |
| Seven blind authors listed the facts of the law for the 322 other rules, and the lists were compared with the rules | a wrong result recorded for 40 of 322 rules or for the code that calls them; 949 further points missing or only mentioned in a description ([facts](../research/facts/README.md)) |
| Nine readers, one after the other, each drew 25 theorems and worked cases from the statute | 54 of 225 judged false, 24% (19 to 30); 21 more need a restriction that nobody stated; 7 could not be settled |
| A reader drew 25 of 227 rules whose conditions had been rewritten | 10 of 25 still wrong in an excluded or special case, 40% (21 to 61) ([review 010](../research/reviews/010-conditions.md)) |

All the theorems concerned have valid proofs. Four constructed cases show what goes wrong.

- **A threshold.** Self-employment tax starts at $400 of net earnings. At a profit of $433.13 the net earnings are $399.995555. Our rule rounded before it compared and gave $61.20 of tax instead of $0. A theorem even announced the wrong threshold as a result. Two ordinary programs exposed it.
- **An exemption.** In a foreclosure on a foreign owner where the lender takes the whole price and the notices are given, a theorem forced $75,000 of withholding. The regulation gives $0.
- **A label.** The minimum tax was right for the input that it meant. Its label also fitted another line of the form. A married person filing separately who copied that line would have paid up to $19,628 too much. A theorem cannot see a label.
- **A year.** A demo decided about hiring in 2027 with the health coverage payment of 2026. The rule was proved, and it did not ask for the year.

**The errors have a common shape.** The readers found few wrong rates and little wrong arithmetic. They found missing exceptions and conditions, inputs that a user would understand differently, and amounts of the wrong year. Nobody had written these things down, and a theorem can only be about something that was written down.

**Pinning down the answer does not help by itself.** For 398 of 400 rules a theorem says that the rule equals a second definition for every accepted input, so that only one answer is possible. Writing these definitions exposed at least three wrong rules. But their author had read the rules first, and repeated at least 15 mistakes that outside readers found. Only one rule has a second definition by an independent author who did not get our list of inputs.

## 6. Does it converge if agents keep going?

This is the strongest form of the thesis: one pass may not be enough, but agents are cheap and can repeat until nothing is left.

![Nine rounds with 25 theorems each: 8, 6, 8, 2, 5, 6, 9, 7 and 3 were judged false. The two lowest rounds were both read by Claude Sonnet 5.6.](fig-rounds.svg)

*Figure 2. Theorems judged false among 25 drawn in each round, with exact 95% intervals, and the model that read them.*

**Nine rounds.** The last round still found three false theorems, and the one before it seven. We cannot say whether the rate fell. The rounds were drawn from different states of the project, and from round 3 on a case that a stated condition excludes no longer counted against a theorem. The two lowest counts came from the same smaller model; a second reader found one more false theorem among 18 that this model had passed. A test for a trend shows none (p = 0.51), but even with equal readers our samples would show a halving of the rate only about half of the time. No theorem was drawn twice, so the rounds also say nothing about the repaired ones.

**Repairs.** Rules with at least one stated condition went from 29 of 380 to 351 of 400. The first version of these conditions mostly could not be answered by the person who was asked. The second version could, and still let 10 of 25 rules give a wrong amount in a special case.

**A line-by-line method.** Lists from memory may never end. So agents wrote *ledgers*, which are meant to say for every passage of a section what became of it. For Florida's sales and stamp taxes the ledgers name 160 gaps, for four federal payroll sections 63. One missing question can account for many entries: 28 of the 63 are the same one. A reviewer confirmed 21 of 30 Florida gaps as described and refuted none; another confirmed all 25 federal gaps drawn. But the federal ledgers contained only 12 of 19 gaps that we already knew, 63% (38 to 84), and the Florida reviewer found gaps behind lines that were marked as settled ([recall](../research/ledger/RECALL.md)). Most of the gaps are not repaired.

**A narrow product.** The best case for convergence has a small scope with clear limits: a federal return for a freelancer, with questions that lead to a refusal. Each version met a new group of invented people that its author had not seen.

| Version | Questions | People outside the scope who got a result | People inside the scope who were refused |
|---|---:|---:|---:|
| 1 | 33 | 33 of 200 | 2 of 40 |
| 2 | 38 | 2 of 180 | 16 of 60 |
| 3 | 56 | 6 of 180 | 9 of 60 |
| 4 | 66 | 3 of 180 | 1 of 60 |

The groups and the scope differed, so the rows do not isolate the effect of the revisions. The target was that every person outside the scope is refused, and no version met it. In version 4, two of the three got a wrong amount. A last review then found three more ways to a wrong tax, one of them $3,377 too low ([review 014](../research/reviews/014-freelancer-v4.md)). Meanwhile the calculation itself held up: on 2,463 returns that both programs worked out, 31 lines each agree with a calculator by another model, after we had corrected the number of one line.

**Are independent agents independent?** Five fresh agents specified the self-employment tax from the law. Four gave the right answer at the $400 threshold. The fifth, a small model, made our old error. With it as the only second author, a machine-checked proof of agreement would have confirmed a wrong threshold. In another test, an agent of the other provider rewrote twenty hard rules and reported no missing condition. We had given it our list of inputs, and our blind spots with it.

## 7. What the human did

The owner wrote about twenty messages. As far as our record shows, they contain no rule, no theorem, no code and no reading of a statute by the owner. They set the goal, the prover, the reviews and the end. Several long ones pass on critiques and test reports that, by their wording, another AI assistant wrote after reading the repository or trying a demo. Both critiques in the table are among them.

| Message | What the agents had then | What changed |
|---|---|---|
| Compare the results with outside work | a plan to prove rules | outside cases, collected by an agent that could not see the rules |
| First critique, passed on: "the proofs guard the part that was least likely to be wrong" | 385 rules, all checks green, and a draft of this report | the draft was withdrawn; strong tests, second authors, the update experiment, and a reviewer every 30 minutes |
| Second critique, passed on: no proof can reach the law | theorems that leave the answer open; conditions in descriptions only | blind lists of facts, which exposed 40 rules; visible marks of what each rule has and lacks |
| Check whether the theorems are wrong about the law | reviews without a random sample | the nine rounds of section 6 |
| Build one narrow product | broad demos | the freelancer return with refusals and hidden tests |

**The withdrawn draft shows what this direction added.** The agents had written it after about two hours, before the first critique. It already said that proofs do not make software flawless, that ordinary code had been as accurate, and that the risk moves to the specification. It named the weak point and misjudged its size. Its table of errors had two wrongly read rules. Seventy-three minutes after the first critique, the count was 40. The draft also recommended proofs because proved code is "much harder to break afterwards". Its author noted that the tests in that comparison were quick ones. With strong tests, the advantage was no longer visible.

So the agents did not lack the insight. They lacked a reason to measure it before they drew a conclusion. A person supplied that reason, probably with the words of a machine. A fixed rule might have done the same, for example "no report before an outsider has attacked it". We did not test that. Once they had the order to doubt, the agents found most of the errors in this report. What no agent could supply is the authority to say when a reading of the law is settled.

## 8. Is it better than ordinary code with good tests?

**Planted faults.** The first tests of the two ordinary programs took minutes to write and missed 28 of 410 and 39 of 459 real faults. Then one agent, which had seen those misses, wrote strong tests in 40 minutes, including trial runs. They missed none ([report](../bench/control/STRONG.md)). Both sides had improved after seeing misses, and each was measured on its own kind of sample, so the two zeros do not prove equality. In a separate trial with 20 unusual faults, 6 passed the strong tests: shared state, a clock, floating point, an ignored argument, odd pay periods. The 12 that can be written in our rule language all broke a proof.

**A change of the law.** Nine pairs of agents updated 18 functions, one of each pair with proofs, the other with strong tests ([design](../bench/update2027/DESIGN.md), [results](../bench/update2027/RESULTS.md)).

| | With proofs | With strong tests |
|---|---:|---:|
| Real law of 2027: passed its own checks and matched the judge on every scoring point | 5 of 5 | 5 of 5 |
| Invented act that changes how taxes are computed: the same | 2 of 4 | 4 of 4 |
| Package did not build from its sources | 2 of 9 | 0 of 9 |
| Passed its own checks with a wrong function | 0 of 9 | 0 of 9 |

Both failures came from the weaker model. In one, our overflow check had refused correct code. Seven pairs tied and two favored tests, which can be chance (p = 0.50 for the pairs). Work with proofs took 1.2 times as long in the median pair.

**The same misreading in code and check.** 166 typical update mistakes were planted. When the author repeats the mistake in the theorem or in the expected value and quotes a real passage for it, the strong tests noticed all 156 comparable cases and the proofs 155. The tests caught the last one through a worked example that an authority had published. Three more such mistakes passed the proofs in cases that could not be compared ([data](../bench/update2027/planted/README.md)). In that case the outside example made the difference, not the kind of check.

**What proofs did give us.**

1. A statement about every accepted input and not about a sample. In a small measurement of three functions, the generated code ran as fast as the ordinary code.
2. Whole classes of faults that the rule language cannot express, such as a hidden dependence on the clock.
3. Statements that cannot quietly become false. In the update experiment three packages with tests passed although one of their own test statements had become false. A theorem that no longer holds stops the build. It can still be deleted or weakened, and that happened too.
4. A precise way to compare two readings of the law. Two formal definitions can be proved equal for all inputs, and where they differ a search can look for the case to look up.
5. Precision that forces questions. When the choice of period and place moved into Lean, four errors in the calling code came to light, such as employer taxes rounded on every paycheck. No proof failed. Each choice needed a stated source.

The last point may not need Lean. A precise specification in another form, with the same care, might have exposed the same errors, and we have no control for that. Other useful parts of the method need no proof either: a quote beside every constant, conditions as data, and a refusal when they are not answered.

**What proofs can cost: false confidence.** A theorem announced the wrong threshold as a result. Our notes named another theorem as the protection from a fault that it did not cover. An error with a proof beside it looks more certain than the same error in a comment.

**The missing control.** Nobody checked a conventional program of this breadth against the law in the same way. Written by the same agents from the same documents, it would probably lack the same conditions. So the errors of section 5 are evidence against "proofs suffice". They are no evidence that proofs are worse than tests.

## 9. What it cost

| Model | Sessions | Hours | Tokens written |
|---|---:|---:|---:|
| Claude Opus 5.6 as lead, with its direct agents (Opus 5.6, Sonnet 5.6, Haiku 5.5) | 45 | 16.0 | 5,018,176 |
| Claude Opus 5.6 | 17 | 18.1 | 3,034,924 |
| GPT-6.3 Astra | 25 | 7.2 | 846,764 |
| GPT-6.2 Sol | 22 | 5.2 | 609,277 |
| Claude Sonnet 5.6 | 4 | 0.6 | 241,582 |
| **All** | 113 | 47.1 | 9,750,723 |

One day of about 7 hours, 113 sessions of agents, 9.8 million tokens written and 1.3 billion read again from earlier context ([details](../devlog/EFFORT.md)). Hours include waiting for the machine.

Six sessions wrote 316 rules with their theorems in 130 session-minutes and 832,000 tokens. That is about 25 seconds and 2,600 tokens for each rule, everything included. An ordinary function took 1,500 to 1,900 tokens without strong tests, and the strong tests for 18 functions took 41 minutes and 103,000 tokens. The tasks differ, so this gives an order of magnitude. It does not isolate the price of the proofs.

At 11:07, about two hours after the start, the project had 385 rules, a portal and its first benchmarks, for 2.0 million written tokens. That is about a fifth of the final total. The rest went into experiments, demos, the freelancer return, and into finding and repairing differences from the law. We did not split it further. Money and the owner's time were not recorded.

## 10. Threats to validity

**Who judged.**

- AI agents wrote the rules, judged them, and wrote this report. "False" means that one agent showed a case from the statute and the lead accepted it. No tax professional settled anything.
- The lead accepted nearly every finding. That can mean good reviewers, or a lead that gives way too easily.
- Two providers are not two independent minds (section 2). Errors that all models share can stay invisible. Wrong accusations can too. We do not know which way the balance goes.

**What was measured.**

- "Wrong in some real case" is a strict standard. We have no data on how often these cases occur. 24% is a share of theorems and not the chance that a user gets a wrong tax.
- Planted faults are small and artificial. They do not measure how often agents make mistakes.
- The invented people were written and answered by models. Real users will misunderstand other things.

**Comparisons.**

- The update experiment is a pilot: nine pairs, two tasks, one provider, one machine.
- The rules changed during the measurements, the readers changed, and most analyses were chosen afterwards.
- There was no arm with a human expert, and none without any human direction.
- The owner excluded one model, GPT-6.3 Astra, near the end of the day. What it had written and judged stays in the data, including two of the nine rounds and the twenty rewritten rules.

**Reach.** One domain, one day, one team of models, one proof assistant. Tax law is dense with exceptions, which makes the specification hard, and has exact official amounts, which makes checking easier. A domain with a small and stable formal specification, such as a protocol, a parser or an access policy, may come out differently.

## 11. Answer to the thesis

**Does proof-backed coding suffice without a human touch? Here, no.** It made the program compute what the agents had written down. It did not make what they had written down equal to the law, and reviews were still finding wrong amounts when the project ended.

**Is it better? Not shown.** The thesis makes "better" depend on "suffices", so its condition fails. Taken alone, the claim lacks support as well: neither proofs nor strong tests came out ahead overall. Proofs have specific advantages, and a team should choose them for those.

**Why more proving cannot close this gap.** An answer is right if the program matches the specification and the specification matches the law. A proof can settle the first. The second relates a formal text to an English one, and no theorem can state it. A better model may read the law better, but its proof will not be what tells us so. We need evidence from outside the pair of rule and proof: another reading, an official example, a professional.

**What we do not conclude.** That a human would have closed the gap. We had no expert to compare with, and experts also err and disagree. What we can say is what waits for one: [AMBIGUITIES.md](../proofs/AMBIGUITIES.md) lists 48 choices that the law leaves open or that we could not settle, each marked "nobody yet" under "approved by".

### A better thesis

The evidence suggests this replacement, which can be tested:

> When agents write the code, the value of business software depends less on how its code is checked against the specification than on who validates the specification, with which outside evidence, and on whether the program refuses when it does not know.

### Advice for a team that builds business software

1. **Spend on the specification first.** Let somebody who has not seen your inputs list the facts, conditions and exceptions.
2. **Collect outside answers before you write**, such as official examples and past filings, and keep them apart from the sources of the rule.
3. **Ask or refuse.** Turn a condition into a question that the user can answer. Measure wrong answers and needless refusals.
4. **Use strong tests by default.** Use proofs where the specification is small and stable, where a statement about all inputs matters, or to compare two independent definitions.
5. **Never show "proved" as "correct".** Show separately what is proved, what was checked against outside results, and what a professional approved.
6. **Bring in an outsider before you believe your own checks**, person or machine, with the order to refute. Put the domain expert at the reading of the law and at the questions to the user, not at the code.

### The experiment that would decide it

Two questions need an answer: does the proof arm without an expert meet a fixed standard, and does an expert help one way of working more than the other? This calls for four arms: proofs or strong tests, each with or without a domain expert who reviews facts and conditions, and all with the same direction and documents.

- **Fixed in advance:** the highest acceptable rate of wrong amounts without a warning, the highest acceptable rate of needless refusals, and a measure of cost that includes expert hours.
- **Judges:** licensed professionals who do not know the arm, with a procedure for disagreement.
- **Repetition:** several separate implementations in every arm. Many cases on one program show only how that program does.
- **Size:** to tell 5% from 1% with 80% power takes roughly 280 independent cases for each of two arms. Cases that share a rule, and the comparison of all four arms, need clearly more.

## 12. State at the end

The last rebuild of everything from the proofs, on the project's own machine, passed: 4,191 theorems checked for forbidden axioms, all quotes found in the archived law, generated Go equal to its source, all Go tests. The badge in the [README](../README.md) shows the result of the same checks on a clean machine at GitHub.

- 0 of 400 rules are professionally reviewed. A [package of 20 random rules](../research/professional-review/README.md) is ready. Even if all 20 were right, the share of wrong rules could still be 14%.
- For 315 of 400 rules there is neither an outside result nor a second reading by somebody else ([evidence for each rule](../research/EVIDENCE.md)).
- Known and not repaired: most of the gaps in the ledgers, the findings of theorem round 9, and the six points of review 014. They are listed where they were found.
- The kernel, the portal and both demos are research objects. Do not use them to file or pay a tax.

## 13. How to check this report

```sh
mise install
make verify                              # proofs, axioms, quotes, generated Go, tests, comparison with outside results
python3 tools/reportstats.py             # the intervals and tests of this report, from the published counts
python3 tools/reportstats.py -check      # the figures, and the shares that the text gives with an interval
```

The last command covers the figures and the intervals. All other numbers have to be read in the sources.

| Question | Source |
|---|---|
| How the work was done, as diagrams | [WORKFLOWS.md](WORKFLOWS.md) |
| What happened, in order, with the mistakes | [devlog](../devlog/DEVLOG.md) |
| Time and tokens | [EFFORT.md](../devlog/EFFORT.md) |
| Theorems against the law | [rounds 1 to 9](../research/theorem-checks/README.md) |
| Reviews with answers | [research/reviews](../research/reviews/README.md) |
| Update experiment | [design](../bench/update2027/DESIGN.md), [results](../bench/update2027/RESULTS.md), [audit](../bench/update2027/runs/AUDIT.md) |
| Freelancer return | [comparisons](../bench/return/README.md), [hidden people](../bench/return/reader/README.md) |

## References

Brackets say how much of each source was read.

1. R. De Millo, R. Lipton, A. Perlis, "Social Processes and Proofs of Theorems and Programs", *Communications of the ACM* 22(5), 1979. [abstract]
2. J. Fetzer, "Program Verification: The Very Idea", *Communications of the ACM* 31(9), 1988. [described in other sources]
3. X. Yang, Y. Chen, E. Eide, J. Regehr, "Finding and Understanding Bugs in C Compilers", PLDI 2011, [doi:10.1145/1993316.1993532](https://doi.org/10.1145/1993316.1993532). [section on CompCert, in the authors' preprint]
4. P. Fonseca, K. Zhang, X. Wang, A. Krishnamurthy, "An Empirical Study on the Correctness of Formally Verified Distributed Systems", EuroSys 2017. [paper](https://www.cs.purdue.edu/homes/pfonseca/papers/eurosys2017-dsbugs.pdf) [introduction and method]
5. S. Bursuc and others, "A benchmark for vericoding: formally verified program synthesis", [arXiv:2509.22908](https://arxiv.org/abs/2509.22908), 2025. [abstract]
6. W. Wang and others, "Are LLM-Generated Formal Specifications Faithful to Their Requirements?", [arXiv:2610.32053](https://arxiv.org/abs/2610.32053), 2026. [abstract]
7. M. Amster and others, "claimcheck: Measuring and Improving Specification Faithfulness", [arXiv:2610.17358](https://arxiv.org/abs/2610.17358), 2026. [abstract]
8. M. Kallel, M. El Louadi, "Verification abundance, adjudication scarcity", [arXiv:2608.28997](https://arxiv.org/abs/2608.28997), 2026. [abstract]
9. J. Knight, N. Leveson, "An Experimental Evaluation of the Assumption of Independence in Multiversion Programming", *IEEE Transactions on Software Engineering* 12(1), 1986. [a summary with the abstract]
10. J. Ron, B. Baudry, M. Monperrus, "N-Version Programming with Coding Agents", [arXiv:2606.20158](https://arxiv.org/abs/2606.20158), 2026. [abstract]
11. E. Kim, A. Garg, K. Peng, N. Garg, "Correlated Errors in Large Language Models", ICML 2025, [arXiv:2506.07962](https://arxiv.org/abs/2506.07962). [abstract]
