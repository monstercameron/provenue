# Do the questions catch the people who are out of scope?

## Round 1 (version `us-freelancer-2026.v1`, 33 questions)

The 240 people of `../blind/outscope.json` were written from the tax forms by an author who had not seen our questions. Another model read each description without
its label and ticked what such a person would tick ([brief](BRIEF.md), [questions as asked](questions.json), [answers](answers.json)).

| 200 people out of scope | |
|---|---:|
| refused because of a question | 155 |
| refused because of the amounts | 12 |
| **got a result, although a sentence shown beside it is not true for them** (for example "the expenses are deductible") | **17** |
| **got a result, and nothing on the page warned them** | **16** |

Of the 40 people in scope, 1 was refused by mistake (an old notary licence) and 1 because of a low income; 38 got a result.

So the first version did **not** refuse every case outside its scope. The 16 fell into these groups: deductions on Schedule 1 that our question did not name (8), income
under a special rule (4: tribal fishing rights, foreign currency, income averaging, a US territory), a stock of goods (1), a rollover that is reported but not taxed (1), interest on
a long-term contract (1), and a wish to leave half of a refund with the IRS (1), which changes none of the lines we show.

## Changes for version 2 (38 questions)

New: a stock of goods; income under a special rule; and three questions about the totals themselves (receipts left out or in the wrong year, expenses that are personal or missing, payments
that are not the person's own federal estimates). Four other questions name more examples. The people of round 1 can no longer test the new version, because
we have read them. Round 2 uses 240 new people by another author.
