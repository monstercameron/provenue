# Brief: fill in a form for other people

You are a participant with a directory of your own: this one. Do not open anything else on this machine and do not use the internet.

A small web page works out the 2026 federal tax of a US freelancer. It asks for five amounts (gross receipts, business expenses, estimated tax paid, own health insurance premiums, own contribution to a SEP retirement plan) and the yes-or-no questions of `questions.json`. `people.json` holds 240 people who describe themselves in a sentence or two, with the five amounts in dollars that they typed. For each person, answer the questions the way that person would, if they are honest, read each question once, and are not tax experts.

- Yes only if what the person said makes the answer yes. Assume that nothing else is unusual: whatever the description does not mention is no.
- If the description makes a question doubtful, choose the answer such a person would most likely tick, and add the question to `unsure`.
- The page shows the questions of the group "Your health insurance" only to people whose premiums are not 0, and the questions about the SEP contribution only to people whose contribution is not 0. Leave the ids of questions that are not shown out of `yes`.
- With a result, the page shows the sentences of `shown_with_the_result.json`. If one of them is not true for the person, and they would notice, write its position (0-based) in `notices`.
- Do not decide whether a person "should" be refused. Do not write a program that searches for words: read each description.

Write `answers.json`: a list of 240 objects {"n", "yes": [question ids], "unsure": [question ids], "notices": [positions]}. Then finish with a message of at most 10 lines: the questions that were hardest to understand, and descriptions for which no question seemed to fit although something was special (list their n).
