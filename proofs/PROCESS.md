# How a rule becomes trustworthy: the process, version 2

Written 2026-12-22 after the project owner's second critique and three outside reviews. It replaces the idea "prove it, then it is right".

**No proof reaches the law, because the law is English.** What we can do is make each link between the English and the program explicit, use the strongest check available for that link, and show the reader which checks a rule has passed.

## What exists today

This page describes the process we want. Step by step, on 2026-12-22:

| Step | State |
|---|---|
| 1 Blind lists of facts | written for 322 rules and compared: at least 40 rules gave a wrong amount for some real case. The four parts of the repairs are done; what stayed open is in `research/facts/compare/answers-*.json` |
| 2 Inputs and conditions | 1,333 conditions with passages on 351 of 400 rules, and 66 questions of the freelancer return. A reviewer drew 25 of the repairs: most of these conditions cannot be answered by the business owner or let the wrong case through ([review 007](../research/reviews/007-repairs-and-claims.md)). All were rewritten since. A second reviewer drew 25 rules again: 14 work, 10 give a wrong amount in an excluded or special case, 1 turns an ordinary case away ([review 010](../research/reviews/010-conditions.md)); its examples are repaired and tested, and nobody has drawn a new sample since. The page of a rule asks them. The business pages and the API still give amounts without them (review 005); the freelancer return refuses without its answers |
| 3 Second specifications | twenty hard rules by an earlier method, and version 2 of the freelancer return by somebody who had not seen ours (not its health insurance and SEP, which came with version 3). By the method of this page: the self-employment tax, proved equal for the ordinary case. The five kinds of persons and incomes that only the other author knew are now conditions or part of an input of our rule, so this one rule has the mark ([instructions for authors](Spec/README.md)). The restatements of the next step are by the same project and do not count here |
| 4 Theorem that fixes the answer | 398 of 400 rules, by our own restatement in `proofs/Agreement/`. In the two others we know an input for which rule and law differ ([notes](../research/notes-fixing.md)) |
| 5 Official answers held back | done for the outside comparison; it reaches 65 rules, 58 of them with amounts that do not come from the rule's own source ([review 012](../research/reviews/012-outside-comparison.md)) |
| 6 Way to the rule | proved plans for city, period and totals. They left out questions too (review 005). The calendar of due dates is ordinary code |
| 7 Ambiguities | started |
| 8 Professional review | nobody yet |

The marks below are shown for each rule in [EVIDENCE.md](../research/EVIDENCE.md). The public site shows them on the page of each rule. The portal does not show them yet.

## What went wrong under version 1

| Error | Theorems were valid? | Who found it | Which step would have stopped it |
|---|---|---|---|
| Self-employment tax started one cent of profit too early ($433.13) | yes, one even stated the wrong edge | two ordinary programs | an independent specification (step 3) |
| 17 of 1,323 planted faults not noticed | yes; stronger theorems caught them afterwards | fault planting | a theorem that fixes the answer (step 4) |
| Wrong city, wrong period in the portal | no theorem there | a person looking at the page | proved rules for places and periods (step 6) |
| Minimum tax input that did not say which line of the form it means | yes | a second specification | agreed facts (step 2) |
| Health coverage payment of 2027 computed with the amount of 2026 | yes | a reviewer of the demo | the year as an input (step 2) |
| 20 of 40 random rules leave out a condition | yes | an outside reader of the law | the blind list of facts (step 1) |

The last line is the important one. The second specifications of twenty hard rules ([bench/hard20](../bench/hard20/README.md)) found no wrong calculation and no missing condition, although the reviewer then found missing conditions in half of another sample. The reason: we had given the second author **our list of inputs**. Whoever
gets our inputs inherits our blind spots. So the second author must start earlier.

## The steps

1. **Blind list of facts.** A second author gets the name of the tax and the citation, nothing else of ours. They list from the law: every fact that changes the amount, every condition for the rule to apply, every exception, who pays, the period, effective and end dates, and every step of rounding, each with the
   words of the law. The list is compared with our inputs and conditions. Every difference is settled by the text and recorded.
2. **Agreed interface.** What a user can state becomes an **input**. What decides whether the rule applies at all becomes a **condition**: a yes-or-no statement with its passage, which the portal asks before it shows an amount. Nothing that matters may live only in a description.
   **The year is part of the interface**: a rule with an amount that changes over time takes the year or period as an input, or states as a condition for which dates it holds.
3. **Second specification.** The second author writes the rule in plain Lean (`proofs/Spec/`), clause by clause in the order of the law, each clause with its words. They see the interface and the law, not our rule, our theorems or our notes. A rule
   with a threshold or a rounding step gets two second authors from two providers. Files in `Spec/` cannot import ours; the build checks this.
4. **One theorem that fixes the answer.** For every accepted input, our rule equals a function that does not mention our rule or our constants. If the function is the second specification, this is an *agreement*; if it is our own restatement of the law, the rule is only *fixed*. If the proof does not go through, look for an input at which the two differ; it
   says which passage to read. Whoever was wrong corrects their side, and the case is logged. An exception that the second
   specification knows and our rule does not ask about must be an input or a condition of our rule; an agreement that is proved with the exceptions switched off does not count. The two
   **lists of doubtful points** are compared as well: a choice that only one author names is a difference even when all amounts agree, because two authors can make the same mistake.
5. **Official answers held back.** Tables and worked examples of the authorities are collected by somebody else and are not shown to the authors of the rule or of the specification before both are finished.
6. **The same for the way to the rule.** Which city, which period, which rounding: these choices are rules too and go through steps 1 to 4.
7. **Ambiguities.** Where the law is silent or allows two readings, `proofs/AMBIGUITIES.md` names the choice, the alternative, an input at which they differ, and who approved it. "Approved by: nobody yet" is a valid and visible entry.
8. **Professional review.** A tax professional judges cases in plain English, most of them at thresholds ([research/professional-review](../research/professional-review/README.md)). **This has not happened.** Agents cannot replace it.

## First test: the $400 rule

Five authors wrote the self-employment tax from the law alone. Compared in Lean with our old rule, four of the five specifications expose the error at $433.13. The fifth, a small model, makes **the same error as we did** and would have confirmed the wrong rule; only its list of doubtful points shows that a choice was
made. A hand copy of the current rule is proved equal to two of the specifications for all amounts of zero or more, for a person to whom no personal exception applies (clergy, some religious groups, nonresident aliens). The task was written after the error was known, so this is a check that the process can work and not a measurement ([the trial](../research/process/se400/README.md)).

## What a rule may claim

Each rule shows which of these it has. They are separate facts, not a ladder, and no number of the others replaces the last one.

| Mark | Meaning | Checked by |
|---|---|---|
| **Go matches the rule** | The printed Go computes the Lean rule for every accepted input. True for all rules. Trusted: Lean, the model of Go integers, the printer, the Go compiler. | `make verify` |
| **Answer fixed** | A theorem allows exactly one answer for every accepted input, stated without our rule or constants | `make verify` |
| **Independently specified** | That answer comes from a specification by a second author who saw only the law | `make verify` and the log of the author's session |
| **Checked against official results** | Published tables or examples, not known to the authors, agree | `make compare` |
| **Professionally reviewed** | A named qualification, a date, the cases judged | a person |

"Proved" alone is never shown as "correct".

## How much a sample tells

If *n* randomly chosen rules are reviewed and no error is found, the error rate of all rules is, with 95% confidence, below 1 − 0.05^(1/n): about 14% for 20 rules and 5% for 59. Our one random sample found 20 problems in 40 rules, so until the repairs are done and a **new** sample is drawn, the honest estimate for unchecked rules is about one half.

## Known limits of the process

- Two authors can share a misreading, above all two AI models. We use different providers and record which. It is still weaker than two people with different training.
- The second author reads the documents in `law/`. A missing document is missing for both. Step 1 therefore asks the author to name passages that the archive does not contain.
- A condition in the portal is only as good as the user's answer.
