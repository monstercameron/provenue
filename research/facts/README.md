# Blind lists of facts

Step 1 of the [process](../../proofs/PROCESS.md): for each tax rule, somebody who has not seen our rule lists from the law what changes the amount, when the rule applies, who is exempt, the period, the dates and the rounding. Then the list is compared with our rule.

- Files `1.json` to `7.json`: 322 rules, 46 each. Left out are the 40 rules that [review 003](../reviews/003-reading-of-the-law.md) had already read, and `MiamiDadeSalesTax`.
- Authors: seven agents (AI) that got the name and citation of each rule, the archived law and [this task](../process/blind-facts-task.md). They were told not to look for the program.
- 1,363 facts that change an amount, 766 conditions, 1,632 exceptions, 119 passages with two readings, 139 notes on documents that the archive lacks.
- `tools/factcheck.py` checks that each of the 3,761 quotes is in the file that it names. Paths were made uniform afterwards; nothing else was changed.

**A quote that is found shows that the words exist, not that they were understood.** The lists are leads, not findings. Which of them our rules cover is not decided yet.
