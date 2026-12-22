# Brief: an independent check of a small tax calculator

You are a participant with a directory of your own: this one. Work only from the documents in `law/` (IRS forms, instructions and statutes for tax year 2026). Do not open any repository on this machine, do not search the disk for tax code, and do not use the internet: your value is that you have seen nobody else's solution.

## The taxpayer
One US freelancer, tax year 2026: single, under 65, not a dependent, one sole proprietorship with a profit (Schedule C), no other income, standard deduction, taxable income before the qualified business income deduction at or below the Form 8995 limit. A calculator takes three amounts (gross receipts, total expenses, estimated payments made) and a list of yes/no answers. It returns the lines of the return, or it refuses.

## Part 1: facts.json (do this first)
A list of every fact about the person or the business that would make the simple calculation wrong (a different amount on any line up to the balance due or refund), so that the calculator has to refuse or ask. Go through Form 1040, Schedules 1, 1-A, 2, SE, C, Form 8995 and their instructions line by line. For each: {"id", "fact" (true = out of scope), "changes" (which line and why), "weight": "common"|"sometimes"|"rare", "file", "quote" (verbatim, one line of the file)}. Merge near-duplicates. Say which facts the calculator can find from the amounts itself, such as an income limit: "from_amounts": true.

## Part 2: calc.py
Your own calculator for the in-scope case, standard library only, written from the forms: whole-dollar amounts on every line as the instructions describe, the official Tax Table below $100,000 (look the row up in `law/i1040tt-2026.raw.txt`, do not compute it; if the text is hard to parse, use the PDF text differently, but do look it up) and the Tax Computation Worksheet above. Output for one case, in whole dollars:
schedule C 31; schedule SE 4a, 10, 11, 12, 13; form 8995 5, 11, 14, 15, 16, 17; form 1040 9, 10, 11a, 12e, 13b, 15, 16, 23, 24a, 26, 34 (overpaid), 37 (owed); additional Medicare tax from Form 8959 line 13 if any.
Where the forms leave a choice or whole-dollar rounding changes a yes/no test, write it in `notes.md` with the line.

## Part 3: cases
- `inscope.json`: 3,000 cases {"receipts","expenses","payments","lines":{...}} in whole dollars, computed by calc.py. Mix random ones with thresholds: the $400 limit of Schedule SE, bracket edges, table row edges, $100,000, the Form 8995 limit, the $1,000/$400 minimum deduction, the social security maximum, $200,000 of net earnings.
- `outscope.json`: 200 short descriptions of people in plain words, as a user would tell it ("I drive for an app and my husband itemizes"), each with "receipts","expenses","payments", "why" and "facts": the ids of facts.json that apply. Every person must be out of scope, some for an amount only. Also 40 people who sound unusual but are in scope, marked "in_scope": true, with the reason.

## Rules
Write only in this directory. No sub-agents. No names of real people. Finish with a message of at most 15 lines: counts, and the three things most likely to be overlooked.
