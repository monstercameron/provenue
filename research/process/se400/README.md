# Would the new process have caught the $400 error?

Our first rule for the self-employment tax rounded the net earnings to the cent and then asked whether they reach $400. A profit of $433.13 gives $399.9955…, which became $400.00, so the rule charged $61.20 where the law charges nothing. The proofs were valid. One theorem even stated the wrong
starting point. Two ordinary programs written by other agents had it right, and the comparison with them showed the error.

The question from the project owner: would the process of [`proofs/PROCESS.md`](../../../proofs/PROCESS.md) have found it before them?

## The test

Five agents got the sections of the law and [one task](TASK.md): list the facts, write the tax in Lean clause by clause, work out examples. None saw our rule, our theorems or each other. Lean then compared each result with our rule as it was and as it is now ([Compare.lean](Compare.lean); output in [result.txt](result.txt), made by `run.sh`).

| Author | Model | Smallest taxed profit | Finds the old error | Rounds the two parts of the tax | Current rule |
|---|---|---|---|---|---|
| 1 | GPT-6.3 Astra | $433.14 | yes, at $433.13 | each part | differs by at most 1 cent in the sample |
| 2 | GPT-6.2 Sol | $433.14 | yes, at $433.13 | once | **equal for every input, proved** |
| 3 | Claude Sonnet 5.6 | $433.14 | yes, at $433.13 | each part | differs by at most 1 cent in the sample |
| 4 | Claude Opus 5.6 | $433.14 | yes, at $433.13 | once | **equal for every input, proved** |
| 5 | Claude Haiku 5.5 | $433.13 | **no, it makes the same error** | each part | differs at $433.13 |

## Answer

**Yes with four of five authors, no with the fifth.** Lean did not only say that two texts differ. It gave the input, $433.13, and that input leads straight to the words of the law: "if such net earnings for the taxable year are **less than $400**".

Author 5 is the more useful result. It read the same law and rounded in the same wrong place. With that author alone, Lean would have proved our wrong rule equal to a wrong specification at the threshold, and the page would have shown the mark "independently specified". What gives the error away is author 5's
list of doubtful points: it names the rounding of the deduction as a choice that the law does not state. The other four name the same point and choose differently.

The trial also found something we had not written down: the law does not say whether the Social Security part and the Medicare part are rounded separately or together. Three authors round each, two round the sum. It changes the tax by at most one cent (profit $433.25: $61.21 or $61.22). It is now in
[`AMBIGUITIES.md`](../../../proofs/AMBIGUITIES.md).

## What changed in the process

1. Compare the **lists of doubtful points**, not only the results. A choice that one author names and the other does not is a difference, even if the amounts agree.
2. Use at least two second authors for a rule with a threshold or a rounding step, from two providers, and no small model as the only one.
3. The mark "independently specified" names the author's model and the number of authors.

## Why this test is weaker than it looks

- We knew the error when we wrote the task. The task asks for "each step where rounding could matter" and for the smallest taxed profit "to the cent", and it puts the rounding statute in the directory. The process asks for these things for every rule, but it asks because of errors like this one.
- One rule, five authors, one run each. "Four of five" is not a rate.
- The authors are AI models and probably learned from the same public texts. The old and the new rule in `Compare.lean` were copied by hand from the project's rule for this test.
- The proof covers profits and wages of zero or more. "At most 1 cent" was checked on 20,000 profits, not proved.
