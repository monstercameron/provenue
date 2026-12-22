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

## Round 2 (version `us-freelancer-2026.v2`, 38 questions)

240 new people by another model that knew neither our questions nor round 1 ([its brief](round2/BRIEF-author.md), [people](round2/people.json), [cases it was least sure of](round2/check.md)).
Everybody has a profit between $25,000 and $200,000, so no amount alone decides. A fresh session of the reader's model answered without the labels ([answers](round2/answers.json)).
`go test -v -run People ./tax/freelancer` puts the answers through the engine.

| | Refused | Got a result |
|---|---:|---:|
| 180 people out of scope | 178 | **2** |
| 60 people in scope | 16 | 44 |

The two who got a result: somebody who wants to add a penalty for paying too little estimated tax (the page says beside the result that this penalty is not worked out, but the reader did not
connect the two), and somebody with a last Schedule K-1 from an estate. Our question names "costs from an estate or trust", in a long list, and the reader missed it.

The 16 refused by mistake are people whose fact turns out not to matter, such as a car loan from 2024 or money that stayed inside an IRA. A refusal costs them the result and
nothing else. We prefer that to asking a second question for each.

2 of 180 is 1.1%, and with 95% confidence the share is below 4% **for people like these**. Descriptions by a model and answers by a model are not real users. A real person can misunderstand a question,
or not know the fact at all.

## Round 3 (version `us-freelancer-2026.v3`, 56 questions)

240 new people with all five amounts, by an author that knew neither our questions nor the earlier rounds ([its brief](round3/BRIEF-author.md), [people](round3/people.json),
[cases it was least sure of](round3/check.md)). The list was finished before version 3 was delivered. A fresh session of another model answered without the labels ([its brief](round3/BRIEF-reader.md),
[answers](round3/answers.json)). `go test -v -run People ./tax/freelancer` puts the answers through the engine. The questions were not changed in between.

| | Refused | Got a result |
|---|---:|---:|
| 180 people out of scope | 174 | **6** |
| 60 people in scope | 9 | 51 |

In all six the amount that the person typed is wrong, and no question made them look at it again. Five are about the two new deductions: investment growth counted as a SEP contribution (66), shares that the broker sent back (79),
a check to the SEP that bounced (98), a savings account that is only called a SEP (132), and an insurance quote for a year of which two months were free (83). The sixth put a political advertisement and lobbying dues into the expenses (150).
None of the six would see a warning.

6 of 180 is 3.3% (95% interval 1.2% to 7.1%). Version 2 let 2 of 180 other people through, so version 3 is not better on this test, and it may be worse: two more amounts are two more things to get wrong.
The nine refused by mistake have a fact that turns out not to matter, such as a car loan from 2024 or a gift to a donor-advised fund.

These people are now known to us and cannot test the next version. Version 4 (`us-freelancer-2026.v4`, 66 questions) was written with these six people in view. It asks what an amount consists of and whether it was really paid.

## Round 4 (version `us-freelancer-2026.v4`, 66 questions)

240 new people by an author that knew neither our questions nor the earlier rounds ([its brief](round4/BRIEF-author.md), [people](round4/people.json), [cases it was least sure of](round4/check.md)). The digest of the list was
published before version 4 was delivered, and the digest of the questions before the reader started. A fresh session of the model of round 3 answered without the labels ([its brief](round4/BRIEF-reader.md), [answers](round4/answers.json)).

| | Refused | Got a result |
|---|---:|---:|
| 180 people out of scope | 177 | **3** |
| 60 people in scope | 1 | 59 |

- **1:** paid the insurance premium out of a health savings account. The withdrawal is taxed and bears an extra tax. "Any other income" names a retirement account and not a health account.
- **99:** a staffing agency pays the only worker, who has worked full time for this person for three years. Such a worker can count for the SEP. Our questions name employees, and the reader did not count this one.
- **34:** the premiums are higher than the law allows this person to deduct. The author expected a refusal. The engine applies the limit of Form 7206 and gives the right amount, so nobody gets a wrong tax here. We keep the label as it was written.

3 of 180 is 1.7% (95% interval 0.3% to 4.8%); 2 of 180 got a wrong result. Version 3 let 6 of 180 through. With numbers this small the difference can be chance (Fisher's exact test, p = 0.50).
Mistaken refusals of people in scope fell from 9 of 60 to 1 of 60. The people of the two rounds differ, so part of this can come from them.
**The goal, every person out of scope refused, is not met.** These people are now known to us; the next version needs new ones.
