# Proofs without a human: does it suffice, and is it better?

*A case study of proof-backed business software written by AI agents. December 22, 2026.*

*This is a research report, not tax advice. No tax professional reviewed the work. The report was written by the AI agent that led the project, and it judges its own work; section 10 says what follows from that.*

## Abstract

**Thesis under test.** If coding backed by machine-checked proofs can suffice without a human touch, it is the better way to build business software.

**Method.** In one day, AI agents directed by one person stated 394 tax rules of three governments (United States, Florida, Miami-Dade County) in Lean 4, proved theorems about them, and printed the Go program from the proved rules. We then tried to refute the result: planted faults, two ordinary programs, strong conventional tests, a controlled law-change experiment with nine pairs of agents, blind readings of the law, nine rounds in which a fresh agent drew 25 theorems and compared them with the statute, and four hidden tests of a tax return for freelancers.

**Results.** Between code and specification, proofs did what they promise. After one repair they missed 0 of 396 new visible faults, 0.0% (0.0 to 0.9). Strong conventional tests did as well: 0 of 410 and 0 of 459. Between specification and law, valid proofs were no protection. Of the theorems drawn, 54 of 225 are false as statements about the law, 24% (19 to 30), and at least 40 of 322 rules gave a wrong amount in a real case, 12% (9 to 17), without a warning. Nine rounds of review and repair by agents show no clear decline. In the law-change experiment nobody delivered a wrong function whose own checks passed, but two of nine updates with proofs were not finished, against none of nine with tests.

**Conclusion.** The condition of the thesis is not met: here, proof-backed coding without human judgement did not suffice. The second half is not supported either: on the part of the problem that proofs do solve, good tests were as effective in every comparison that we could make. Proofs gave real but narrower benefits, which section 8 lists. We did not measure whether a human expert would have closed the gap. That is the experiment to do next, and section 11 gives its design.

## 1. The thesis, taken apart

The thesis has the form "if A, then B". It needs three definitions before it can be tested.

- **Proof-backed coding**: the business rule is written in a language with a mathematical meaning, theorems about it are checked by machine, and the program that runs is generated from the rule. Here: [Lean 4](https://lean-lang.org) and generated Go.
- **Without a human touch**: no person writes or corrects a rule, a theorem, the code, or the reading of the law. We separate this from **direction**, where a person says what to build and what to doubt. This project had direction and no other human contribution that we know of (section 7).
- **Suffice**: a user who enters true facts gets the right amount, or a refusal. A wrong amount without a warning is a failure, whatever has been proved.

This gives four claims that data can speak to.

| | Claim | Result | Section |
|---|---|---|---|
| C1 | Proofs by agents make the code equal to its specification | **Supported**, within the trusted parts named in section 3 | 4 |
| C2 | Agents alone make the specification equal to the law | **Refuted in this case** | 5 |
| C3 | If not at once, then by repetition: more agents, more rounds | **Not supported.** No clear decline in nine rounds; each new method found more gaps | 6 |
| C4 | On equal terms, proofs beat ordinary code with strong tests | **Not supported.** Equal on planted faults, no wrong delivery on either side, more unfinished work with proofs | 8 |

"Suffices" needs C1 and C2 together. "Better" needs C4.

![Measured shares of errors with exact 95% intervals. Between code and specification, and for numbers copied from the law, they are near zero. Between specification and law they lie between 12% and 50%.](fig-shares.svg)

*Figure 1. Shares of errors that we found on the two sides of the specification. The rows measure different things and must not be averaged. Lines are exact 95% intervals.*

## 2. Background

**The old objection.** De Millo, Lipton and Perlis argued in 1979 that specifications of real programs are too complex for verification to be trusted the way mathematics is [1]. Fetzer's 1988 essay on program verification is part of the same dispute [2]. In engineering terms: verification asks whether the program meets the specification, validation asks whether the specification is what we need. A proof answers only the first.

**What verified systems showed.** The idea works where the specification is stable. A tool that found wrong-code bugs in every other C compiler its authors tested found none in the verified middle of CompCert after about six CPU-years, while the unverified parts did have bugs [3]. A study of three verified distributed systems found 16 bugs, all in the specification, the tools, or the layer between verified and unverified code [4]. A business rule differs from a compiler in one respect: its specification is English, changes every year, and has hundreds of exceptions.

**Agents writing proofs.** With Lean specifications given, off-the-shelf models solved 27% of the tasks in a 2025 benchmark, and 82% with Dafny [5]. Two studies of October 2026 look at the step that we care about. One finds that models can pass verification with weak or misled specifications when the code is wrong [6]. The other starts from the sentence that a proof "says nothing about whether the specification captures what the author meant" [7]. A paper on mathematics argues that free proof checking does not remove the work of judging but moves it to the few people who can say what a statement means [8].

**Independent agents.** Knight and Leveson showed in 1986 that 27 programs written independently from one specification failed together far more often than independence predicts [9]. A repetition with 48 programs by coding agents finds the same, often where the specification is hard or ambiguous, and still a large benefit from voting [10]. Models of different providers also share errors: on one leaderboard two models gave the same answer in 60% of the cases in which both were wrong [11].

**Tax law.** This is not the first tax law in Lean. Larger models exist, checked mostly by comparison with other calculators. Our [survey of prior work](../research/prior-work.md) names them and says how thoroughly each source was read.

## 3. What was built, and how

**The chain.** Every number in the program passes five links.

| Link | Guarded by | Kind of guard |
|---|---|---|
| 1. The law to a list of facts, exceptions and conditions | blind readers, reviews | judgement |
| 2. A number in the law to a constant | the quote, searched in the archived text by a script | text search |
| 3. The list of facts to a rule in Lean | theorems that fix the answer; second specifications | proof, of what somebody wrote down |
| 4. The rule to Go | theorem `range_sound`: exact arithmetic and 64-bit arithmetic agree; the printed Go is parsed again and compared | proof and test |
| 5. The user's situation to the inputs | questions; a refusal when an answer does not fit | judgement |

Proof covers link 4 and the inside of link 3. Links 1 and 5 touch the world, and no theorem reaches them. The Lean kernel, the model of Go, the printer and the Go compiler are trusted ([list](../proofs/STRATEGY.md)).

**Size.** 394 rules, 1,873 legal constants with a quote each, and 1,261 conditions under which a rule applies. 20,450 lines of Lean stand behind 8,602 generated lines of formulas and constants; the second definitions of section 5 add 4,114 more. On top are a layer that decides which taxes apply, an API, a portal and two demos.

**Process.** The order of work was law, facts, inputs, constant with quote, rule, theorems, generated Go ([process](../proofs/PROCESS.md)). No `sorry`, no new axioms, no native evaluation. Every decision, error and result was logged at the time ([devlog](../devlog/DEVLOG.md)).

**Who judged.** Outside data came first: official tables and examples, and two open-source tax models. Everything else was judged by agents that had not written the work, from two providers, with the instruction to refute. The lead had to answer every point in writing. All 14 [reviews](../research/reviews/README.md) and all [theorem rounds](../research/theorem-checks/README.md) are published with the answers.

**Statistics.** Shares have exact (Clopper-Pearson) 95% intervals, comparisons use Fisher's exact test. `python3 tools/reportstats.py` prints every one from the published counts. Nearly all analyses were chosen as the work went on. Only the law-change experiment and the hidden tests had a design, or a digest of the data, fixed before the results.

## 4. Code against specification: proofs work

**Planted faults.** One small fault at a time was put into the proved rules. In the first run the theorems missed 17 of 1,323 visible faults, 1.3% (0.8 to 2.0). All but one were wrong constants in rules that shared one general proof: "the tax is the amount times the rate, for any rate" is true of the wrong rate too. After stronger theorems, none of 396 new faults was missed ([data](../bench/mutation/RESULTS.md)).

**Other evidence.** An audit of 80 constants, 60 of them drawn at random, found no wrong number: 0 of 80, 0.0% (0.0 to 4.5) ([review 008](../research/reviews/008-law-archive-and-constants.md)). An outside assistant ran 30 million points through the rules and found no overflow and no deviation from exact integers. The proved code is as fast as the hand-written code.

**But was there a problem to solve?** Two agents wrote 18 of the functions in ordinary Go in about four minutes each, without seeing ours. Across a million points per function they agree with the kernel, except in one case on which the law is silent ([data](../bench/differential/RESULTS.md)). The later author of the strong tests found no error in either version. So in 36 hand-written functions we know of no error of the kind that proofs exclude. The kernel, on the other hand, needed two corrections to reach agreement. Both were errors in its specification.

**The cost of strictness.** Proofs rejected 68 of 74 edits that changed no answer we could see, 92% (83 to 97). The overflow check refused three rules in the first hour and three more in the experiment. All six were correct; the check estimates too roughly.

## 5. Specification against law: proofs do not reach it

Four measurements by different agents and methods agree.

| Method | Result |
|---|---|
| A reader of another provider drew 40 rules without outside evidence and worked them by hand | 20 of 40 wrong or misleading in some real case, 50% (34 to 66) ([review 003](../research/reviews/003-reading-of-the-law.md)) |
| Seven blind authors listed the facts of the law for 322 rules; the lists were compared with the rules | at least 40 of 322 give a wrong amount without a warning, 12% (9 to 17); 949 further things unsaid ([facts](../research/facts/README.md)) |
| Nine agents each drew 25 theorems at random and worked cases from the statute | 54 of 225 false, 24% (19 to 30); 21 more need a restriction that nobody stated |
| A reader drew 25 rules after their conditions had been rewritten | 10 of 25 still wrong in an excluded or special case, 40% (21 to 61) ([review 010](../research/reviews/010-conditions.md)) |

All the theorems concerned are valid. Four examples show what "false" means here.

- **The $400 rule.** Self-employment tax starts at $400 of net earnings. Our rule rounded before it compared, so it taxed a profit of $433.13, which the law exempts. A theorem even announced the wrong threshold as a result. Two ordinary programs exposed it.
- **A missing exemption.** For a foreclosure on a foreign owner, a theorem forces $75,000 of withholding. In the case described, the regulation asks for nothing.
- **A label.** The minimum tax was right for the input it meant. The label fitted two lines of the form, and whoever copied the other one was charged up to $19,628 too much. A theorem cannot see a label.
- **A year.** A demo decided when to hire with the health coverage payment of the wrong year. The rule was proved and had no input for the year.

**The errors are of one kind.** The readers found very few wrong rates and little wrong arithmetic. They found missing exceptions, missing conditions, inputs that mean something else to the person who types, and amounts that had expired. These are things nobody wrote down, and a theorem can only be about something that was written down.

**Fixing the answer does not help by itself.** For 392 of 394 rules a theorem says that the rule equals a second definition for every accepted input. Writing these definitions exposed at least three errors. But their author had read the rules and repeated at least 15 mistakes that outside readers found. Only one rule has a second specification by an independent author without our list of inputs.

## 6. Does it converge if agents keep going?

This is the strongest form of the thesis: perhaps one pass is not enough, but agents are cheap and can repeat until nothing is left.

![Nine rounds with 25 theorems each: 8, 6, 8, 2, 5, 6, 9, 7 and 3 were false. The two lowest rounds were both read by Claude Sonnet 5.6.](fig-rounds.svg)

*Figure 2. False theorems among 25 drawn in each round, with exact 95% intervals, and the model that read them.*

**Rounds.** There is no significant trend (p = 0.51). Three qualifications matter.

- *We could have missed an improvement.* With 75 theorems against 75, the chance of seeing a halving of the rate is only about one half.
- *The reader matters.* The two lowest rounds were read by the same smaller model: 5 of 50 false, 10% (3 to 22), against 49 of 175 for the three others, 28% (21 to 35), p = 0.008, a comparison that we made after seeing the data. A second reader found another false theorem among 18 that this model had passed in round 4. The low rounds probably say more about the reader than about the theorems, and 24% is more likely too low than too high.
- *Theorems were not drawn twice.* The rounds measure whether repairs reach theorems that nobody had pointed at. They do not test the repaired ones.

**Repairs.** Rules with a condition went from 29 of 380 to 336 of 394, and conditions from 62 to more than 1,200. The first version of these conditions mostly could not be answered by the person who was asked. The second version could, and still let 10 of 25 rules give a wrong amount.

**A systematic method.** Lists from memory may never end, so agents then wrote ledgers that account for every line of a section. For Florida's sales and stamp taxes the ledger names 160 gaps, for four federal payroll sections 63. Reviewers drew 30 and 25 of these and refuted none, though they could fully confirm only 21 of the 30. The ledgers were incomplete too: the federal ones contained 12 of 19 gaps already known, 63% (38 to 84) ([recall](../research/ledger/RECALL.md)). Most of the gaps are not repaired.

**A narrow product.** The best case for convergence is small and has clear limits: a federal return for a freelancer, with questions that lead to a refusal. Four versions met four new hidden groups of invented people.

| Version | Questions | People out of scope who got a result | Of people in scope, refused |
|---|---:|---|---:|
| 1 | 33 | 33 of 200, 16% (12 to 22) | 2 of 40 |
| 2 | 38 | 2 of 180, 1.1% (0.1 to 4.0) | 16 of 60 |
| 3 | 56 | 6 of 180, 3.3% (1.2 to 7.1) | 9 of 60 |
| 4 | 66 | 3 of 180, 1.7% (0.3 to 4.8) | 1 of 60 |

The arithmetic was not the problem: 76,353 amounts equal those of a calculator by another model. The first round of questions helped greatly. After that the differences are within chance, and version 3 also asked about two new deductions. The target was that every person out of scope is refused, and no version met it. A last review of version 4 then found three more ways to a wrong tax, one of them $3,377 too low ([review 014](../research/reviews/014-freelancer-v4.md)).

**Are independent agents independent?** We gave the $400 rule to five fresh agents. Four exposed our old error. The fifth, a small model, made the same error, and with it as the only second author a wrong rule would have been confirmed by a machine-checked proof of agreement. In another test an agent of the other provider rewrote twenty hard rules and found no missing condition. We had given it our list of inputs, and with it our blind spots.

## 7. What the human did

The project was not free of human influence, and this matters for the thesis. The owner wrote about twenty short messages. As far as our record shows, they contain no rule, no theorem, no code and no reading of a statute by the owner. They do contain doubt, and that doubt was mostly not the owner's own text: by their wording, five of the messages pass on what another AI assistant had written after it read the repository or played with the demo. Both critiques in the table are among them. The owner chose to ask an outsider, chose what to pass on, and ordered the agents to act on it.

| Message | What the agents had then | What changed |
|---|---|---|
| Compare the results with outside work | a plan to prove rules | outside cases collected before the kernel existed |
| First critique, passed on: "the proofs guard the part that was least likely to be wrong" (11:15) | 385 rules, all checks green, and a draft report that called the approach "worth doing" | the draft was withdrawn; strong tests, second authors, the law-change experiment, reviews every 30 minutes |
| Second critique, passed on: a proof cannot reach the law | theorems that fix little; conditions in descriptions | blind lists of facts, which exposed 40 wrong rules; five visible marks for each rule |
| Check whether the theorems are wrong about the law | reviews without a random sample | the nine rounds of section 6 |
| Build one narrow product; reports of play-throughs, passed on | broad demos | the freelancer return with refusals and hidden tests |

**The draft is the most telling event of the project.** After about two hours the agents had a complete and consistent system and were ready to call it a success. They had themselves published that ordinary code was as accurate and that the kernel had needed two corrections, and drew no conclusion from it. Nothing in the proofs pointed to a deeper problem, and nothing could. Most of the evidence in sections 5 and 6 exists because somebody outside asked whether the green checks measured the right thing.

**The outsider was probably a machine.** So this is no evidence that only a human can doubt. It fits a narrower reading: the agents that build a system do not question its measure of success, and an AI model can do so if it stands outside and somebody lets it. In this project a person made that happen. Whether a fixed rule could do the same, such as "no report before an outsider has attacked it", we did not test.

This is an observation about one project and not a controlled result. Once they were told to doubt, the agents were good at it: they found nearly every error in this report. What they could not supply is an authority that says when a reading of the law is settled.

## 8. Is it better than ordinary code with good tests?

**Planted faults.** The usual tests, written in minutes, missed 28 of 410 and 39 of 459 real faults. Then one agent, which had seen those misses, spent 40 minutes on strong tests. They missed none in either version ([report](../bench/control/STRONG.md)). We had improved the theorems after seeing misses as well. Of 20 faults of other kinds, 6 passed the strong tests: shared state, a clock, floating point, an ignored argument, odd pay periods. Twelve of the 20 can be written in our rule language, and each of these broke a proof; a clock, shared state and floating point cannot be expressed in it.

**A change of the law.** Nine pairs of agents updated 18 functions, one of each pair with proofs, the other with strong tests ([design](../bench/update2027/DESIGN.md), fixed before the runs; [results](../bench/update2027/RESULTS.md)).

| | With proofs | With strong tests |
|---|---:|---:|
| Real law of 2027: updates fully right | 5 of 5 | 5 of 5 |
| Invented act that changes the method: updates fully right | 2 of 4 | 4 of 4 |
| Updates that could not be built, and so were not delivered | 2 | 0 |
| Wrong functions delivered with all own checks passing | 0 | 0 |
| Time, median of the pairs, proofs divided by tests | 1.20 | |

Both failures came from the weaker model. One of them was caused in part by our overflow check, which refused correct code. Two failures of nine against none of nine can be chance (p = 0.47).

**The same misreading in code and check.** 166 typical update mistakes were planted. When the author repeats the mistake in the theorem or in the expected value and quotes a real passage for it, the strong tests noticed all of 156 comparable cases and the proofs 155. The tests caught the last one because they contained an example that an authority had worked out ([data](../bench/update2027/planted/README.md)). **What decided was the outside example, not whether the check was a proof or a test.**

**What proofs did give us.**

1. A statement for every input and not for a sample, without cost at run time.
2. Whole classes of faults that cannot be written down.
3. Claims that cannot go stale unnoticed. In the experiment three packages with tests passed although one of their own test statements had become false. A false theorem stops the build.
4. A mechanical way to compare two readings of the law. Two specifications either agree for all inputs, or there is an input to look up. That is how four of five authors exposed the $400 error.
5. Precision that forces questions. Moving the choice of period and place into Lean exposed four errors in the business layer, such as employer taxes rounded per paycheck. No proof failed; the errors came out because each choice needed a stated source.

Points 4 and 5 are the most interesting for practice, and both help with *finding out what the law says*. Neither needs a person, and neither replaces an authority. Several other useful parts of the method, such as quotes with every constant, conditions as data and refusal without answers, need no proof at all.

**What proofs cost beyond effort: false confidence.** A theorem announced the wrong threshold of the $400 rule as a result. Our notes named a theorem as the protection against a fault that it did not protect from. An error with a proof beside it looks more certain than the same error in a comment.

**A limit of this section.** The theorem rounds have no counterpart for ordinary code. Code with tests, written by the same agents from the same documents, would probably lack the same conditions. We did not measure it. So the 24% is evidence against "proofs suffice". It is not evidence that proofs are worse than tests.

## 9. What it cost

| Model | Sessions | Hours | Tokens written |
|---|---:|---:|---:|
| Claude Opus 5.6 as lead, with its direct agents (Opus 5.6, Sonnet 5.6, Haiku 5.5) | 45 | 15.8 | 4,974,559 |
| Claude Opus 5.6 | 17 | 17.9 | 3,027,182 |
| GPT-6.3 Astra | 25 | 7.2 | 846,764 |
| GPT-6.2 Sol | 21 | 5.1 | 585,488 |
| Claude Sonnet 5.6 | 4 | 0.6 | 241,582 |
| **All** | 112 | 46.6 | 9,675,575 |

One day of about 7 hours, 112 sessions of agents, 9.7 million tokens written and 1.3 billion read again from earlier context ([details](../devlog/EFFORT.md)). Hours include waiting for the machine.

Writing rules with proofs was cheap: six agents wrote about 329 rules with their theorems in 130 agent-minutes, about 2,500 tokens and 24 seconds for each rule. Ordinary functions took 1,500 to 1,900 tokens each without strong tests; the strong suite for 18 functions took 41 minutes and 103,264 tokens. The tasks differ in difficulty, so this shows an order of magnitude and no ranking.

The larger cost came after the system looked finished. The first two hours, which produced the research, the first 385 rules, the portal and the first benchmarks, used 2.0 million tokens, about a fifth of the total. The rest went into the experiments, the demos, the freelancer return, and into finding and repairing differences from the law. We did not split it further. **Proof has become cheap. Knowing what to prove has not.**

We did not measure money, and the owner's time was not recorded.

## 10. Threats to validity

**Who judged.**
- AI agents wrote the rules, judged them, and wrote this report. No tax professional settled a single case. A theorem that we call false is false in the reading of one agent, accepted by the lead after checking the passage. In the Florida ledger, 9 of 30 drawn gaps were not fully confirmed.
- The lead accepted almost every finding. That can mean good reviewers or a lead that gives way too easily.
- Two providers are not two independent minds (section 2). Errors that all models share are invisible in every number here, so the true shares may be higher.

**What was measured.**
- "Wrong in some real case" is a strict standard. A rule can be right for nearly all taxpayers and count as wrong. We have no data on how often the missing cases occur, so 24% is not the chance that a user gets a wrong tax.
- Planted faults are small and artificial. They do not measure how often agents make mistakes.
- The invented people were written and answered by models. Real users will misunderstand other things.

**Comparisons.**
- The law-change experiment is a pilot with nine pairs, one machine and one provider.
- Rules were repaired during the measurements, the readers changed, and most analyses were chosen afterwards.
- There was no arm with a human expert and none without any human direction.
- The owner excluded one of the models, GPT-6.3 Astra, near the end of the day. What it had written and judged before stays in the data, including two of the nine rounds and the twenty rewritten rules.

**Reach.** One domain, one day, one team of models, one proof assistant. Tax law is dense with exceptions, which is hard for link 1, and has exact official amounts, which is easy for checking. Domains with a small, stable, formal specification, such as protocols, parsers, ledgers or access control, may well come out differently. The evidence on compilers in section 2 suggests that they do.

## 11. Answer to the thesis

**Does proof-backed coding suffice without a human touch? Here, no.** It made the program equal to what the agents had written down, and that is a real achievement at a low price. It did not make what they had written down equal to the law, and more agents, more rounds and stricter methods had not closed that gap when the project ended.

**Is it better? Not shown.** The thesis makes "better" depend on "suffices", so its condition fails. Taken alone, the claim also lacks support: strong tests matched proofs wherever we could compare them, and were finished more often. Proofs have specific advantages, and a team should choose them for those.

**Why more proving cannot fix this.** An answer is right if the program equals the specification and the specification equals the law. Proof lowers the first risk to almost nothing. It leaves the second untouched, because the law is not a mathematical object that a theorem could mention. When agents can already write 36 functions without a known arithmetic error, nearly all the remaining risk sits in the second part. This does not depend on the model or on Lean. A better model may read the law better, but the proof will not be what tells us so.

**What we do not conclude.** That a human would have closed the gap. Undercover visits to 19 paid tax preparers found 17 wrong refunds [12]. What a qualified person adds may be less accuracy than authority and liability: somebody who may settle an open question and who answers for it. 40 such questions are listed in [AMBIGUITIES.md](../proofs/AMBIGUITIES.md), each with the note "nobody yet" under "approved by".

### A better thesis

The evidence fits this replacement, which can be tested:

> When agents write the code, proof makes agreement with the specification nearly free. The value of business software then depends on who validates the specification, with which outside evidence, and on whether the program refuses when it does not know.

### Advice for a team that builds business software

1. **Spend on the specification first.** Have somebody who has not seen your inputs list the facts, conditions and exceptions. This was the most productive step of the project.
2. **Collect outside answers before you write**: official examples, tables, last year's filings. They decided the cases that proofs and tests by the same author could not.
3. **Ask or refuse.** Turn every condition into a question. Treat a wrong amount without a warning as worse than no amount.
4. **Use strong tests by default.** Use proofs where the specification is small and stable, where a statement about all inputs matters, or to compare two independent specifications.
5. **Never show "proved" as "correct".** Show separately what is proved, what was checked against outside results, and what a professional has approved.
6. **Bring in an outsider before you believe your own checks**, person or machine, with the order to refute. Put the domain expert at links 1 and 5, not at the code.

### The experiment that would decide it

A two-by-two design: proofs or strong tests, with or without a domain expert who reviews facts and conditions. The same rules and documents in all four arms. The answers come from licensed professionals who do not know the arm. The outcome, fixed in advance, is a wrong amount without a warning on cases drawn from real situations, with refusals and expert hours counted beside it. To see a fall from 5% to 1% with 80% power takes about 282 independent cases for each arm, and more when several cases share a rule. The interaction is the answer to the thesis: does proof make the expert less necessary, or more effective?

## 12. State at the end

(To be filled after the last merge.)

- 0 of 394 rules are professionally reviewed. A [package of 20 random rules](../research/professional-review/README.md) is ready. If all 20 were right, the share of wrong rules could still be 14%.
- For 315 of 394 rules there is neither an outside result nor a second reading by somebody else ([evidence for each rule](../research/EVIDENCE.md)).
- Known and not repaired: most of the 223 gaps in the ledgers, the findings of theorem round 9, and the six points of review 014. They are listed where they were found.
- The kernel, the portal and both demos are research objects. They must not be used to file or pay a tax.

## 13. How to check this report

```sh
mise install
make verify                              # proofs, axioms, quotes, generated Go, tests, comparison with outside results
python3 tools/reportstats.py             # every share, interval and test in this report
python3 tools/reportstats.py -check      # the shares written here are the ones worked out from the counts
```

| Question | Source |
|---|---|
| What happened, in order, with the mistakes | [devlog](../devlog/DEVLOG.md) |
| Time and tokens | [EFFORT.md](../devlog/EFFORT.md) |
| Theorems against the law | [rounds 1 to 9](../research/theorem-checks/README.md) |
| Reviews with answers | [research/reviews](../research/reviews/README.md) |
| Law-change experiment | [design](../bench/update2027/DESIGN.md), [results](../bench/update2027/RESULTS.md), [audit](../bench/update2027/runs/AUDIT.md) |
| Freelancer return | [comparisons](../bench/return/README.md), [hidden people](../bench/return/reader/README.md) |

## References

How thoroughly each source was read is given in brackets.

1. R. De Millo, R. Lipton, A. Perlis, "Social Processes and Proofs of Theorems and Programs", *Communications of the ACM* 22(5), 1979. [abstract]
2. J. Fetzer, "Program Verification: The Very Idea", *Communications of the ACM* 31(9), 1988. [described in other sources]
3. X. Yang, Y. Chen, E. Eide, J. Regehr, "Finding and Understanding Bugs in C Compilers", PLDI 2011. [preprint](https://www-old.cs.utah.edu/~regehr/papers/pldi11-preprint.pdf) [section on CompCert]
4. P. Fonseca, K. Zhang, X. Wang, A. Krishnamurthy, "An Empirical Study on the Correctness of Formally Verified Distributed Systems", EuroSys 2017. [paper](https://www.cs.purdue.edu/homes/pfonseca/papers/eurosys2017-dsbugs.pdf) [parts]
5. S. Bursuc and others, "A benchmark for vericoding: formally verified program synthesis", [arXiv:2509.22908](https://arxiv.org/abs/2509.22908), 2025. [abstract]
6. W. Wang and others, "Are LLM-Generated Formal Specifications Faithful to Their Requirements?", [arXiv:2610.32053](https://arxiv.org/abs/2610.32053), 2026. [abstract]
7. M. Amster and others, "claimcheck: Measuring and Improving Specification Faithfulness", [arXiv:2610.17358](https://arxiv.org/abs/2610.17358), 2026. [abstract]
8. M. Kallel, M. El Louadi, "Verification abundance, adjudication scarcity", [arXiv:2608.28997](https://arxiv.org/abs/2608.28997), 2026. [abstract]
9. J. Knight, N. Leveson, "An Experimental Evaluation of the Assumption of Independence in Multiversion Programming", *IEEE Transactions on Software Engineering* 12(1), 1986. [a summary with the abstract]
10. J. Ron, B. Baudry, M. Monperrus, "N-Version Programming with Coding Agents", [arXiv:2606.20158](https://arxiv.org/abs/2606.20158), 2026. [abstract]
11. E. Kim, A. Garg, K. Peng, N. Garg, "Correlated Errors in Large Language Models", ICML 2025, [arXiv:2506.07962](https://arxiv.org/abs/2506.07962). [abstract]
12. U.S. Government Accountability Office, [GAO-14-467T](https://www.gao.gov/products/GAO-14-467T), 2014. A small sample that cannot be generalised. [text]
