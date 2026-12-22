# Brief: 240 people, told in their own words

You are a participant with a directory of your own: this one. Work only from the documents in `law/` (IRS forms, instructions and statutes, tax year 2026). Do not open anything else on this machine, do not use the internet, start no sub-agents. Your value is that you have not seen the program that will be tested.

## The program
It works out the 2026 federal return of one narrow kind of person: a US freelancer, single, under 65, not a dependent, one sole proprietorship with a profit and self-employment tax, no other income, standard deduction, no credits, taxable income below the limit of Form 8995. The user types three totals (gross receipts, deductible expenses, estimated tax paid), answers some yes-or-no questions, and gets lines of the return up to the overpayment or the balance due. For everybody else it must refuse.

## people.json
A list of 240 objects {"n", "description", "receipts", "expenses", "payments", "in_scope", "line", "why"}. Whole dollars. Net profit between $25,000 and $200,000 for everyone, so that no amount alone decides.
- 180 out of scope: something about the person makes at least one line of the simple calculation wrong. Go through Form 1040, Schedules 1, 1-A, 2, SE, C, Form 8995, Form 8959 and their instructions line by line, so that every line that can differ is used at least once, common situations more often than rare ones. "line" names the form line that changes and "why" says how.
- 60 in scope: people who sound as if something were special, but nothing changes any of those lines (for example an LLC with one owner). Say why.
- Shuffle them. Descriptions are one or two sentences, the way a person tells it to a friend, with everyday words. Do not name the tax term if the person would not know it. Do not hint that something is a problem. Each description must contain the fact that decides; whatever it does not mention is ordinary.

Check your list at the end: one object per person, no two alike, each reason supported by a document in `law/`. Add `check.md`: the five cases you are least sure of, with the passage for and against. Finish with a message of at most 8 lines. Do not say anything about the contents of the cases in the message except counts.
