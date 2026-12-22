# Brief: 240 people, told in their own words

You are a participant with a directory of your own: this one. Work only from the documents in `law/` (IRS forms, instructions and statutes, tax year 2026; some are drafts). Do not open anything else on this machine, do not use the internet, start no sub-agents. Your value is that you have not seen the program that will be tested.

## The program
It works out the 2026 federal return of one narrow kind of person: a US freelancer, single for the whole year, under 65, not a dependent, no dependents, one sole proprietorship with a profit and self-employment tax and no employees, no other income, standard deduction, no credits, taxable income below the limit of Form 8995. Two deductions are supported in their plain form: premiums for the person's own medical, dental or vision insurance (Form 7206), and a contribution to the person's own SEP for 2026.
The user types five totals (gross receipts, deductible expenses, estimated tax paid, premiums, SEP contribution), answers some yes-or-no questions, and gets lines of the return up to the overpayment or the balance due. For everybody else it must refuse.

## people.json
A list of 240 objects {"n", "description", "receipts", "expenses", "payments", "premiums", "sep", "in_scope", "line", "why"}. Whole dollars. Net profit between $30,000 and $180,000 for everyone, the SEP contribution never above 15% of it, so that no amount alone decides. About half have premiums, about a third a SEP contribution.
- 180 out of scope: something about the person makes at least one line of the simple calculation wrong. Go through Form 1040, Schedules 1, 1-A, 2, SE, C, Forms 7206, 8995 and 8959, Pub. 560 and their instructions line by line, so that every line that can differ is used at least once. Common situations more often than rare ones. At least 40 turn on the health insurance or the SEP, at least 15 on something that happened or changed in the middle of the year. "line" names the form line that changes and "why" says how.
- 60 in scope: people who sound as if something were special, but nothing changes any of those lines (for example an LLC with one owner). At least 20 of them have premiums or a SEP. Say why.
- Shuffle them. Descriptions are one or two sentences, the way a person tells it to a friend, with everyday words. Do not name the tax term if the person would not know it. Do not hint that something is a problem. Each description must contain the fact that decides; whatever it does not mention is ordinary, and the amounts typed are what the person believes them to be.

Check your list at the end: one object per person, no two alike, each reason supported by a document in `law/`. Add `check.md`: the eight cases you are least sure of, with the passage for and against. Finish with a message of at most 8 lines. Do not say anything about the contents of the cases in the message except counts.
