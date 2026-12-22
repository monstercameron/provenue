# Brief: an independent calculator with two more deductions

You are a participant with a directory of your own: this one. Work only from the documents in `law/` (IRS forms, instructions and statutes for tax year 2026; some are drafts) and from `calc.py` and `notes.md`, which another participant wrote. Do not open anything else on this machine, do not use the internet, start no sub-agents. Your value is that you have seen nobody else's solution.

## The taxpayer
One US freelancer, tax year 2026: single, under 65, not a dependent, no dependents, one sole proprietorship with a profit (Schedule C) and no employees, no other income, standard deduction, no credits, taxable income before the qualified business income deduction at or below the Form 8995 limit. New: the person may have paid premiums for their own medical, dental or vision insurance under the business (no month with access to an employer's plan, no Marketplace plan with a credit, no long-term care insurance), and may pay into their own SEP for 2026 in time (no other retirement plan, a plan that allows the most that the law allows).

## Part 1: notes.md
Before any code: which lines of the return change with the two deductions, which do not, and the order in which the lines have to be worked out, each with the passage. Then every place where the forms leave a choice (whole dollars, order of rounding, which worksheet), what you chose and what the other choice would give. `calc.py` may have mistakes: say so if you find one.

## Part 2: calc3.py
A calculator for five amounts in **cents**: receipts, expenses, payments, premiums, sep. Standard library only, integers only. You may take over what is right in `calc.py`. Say in `notes.md` how you turn cents into whole-dollar lines and why (instructions, "Rounding off to whole dollars"). Output in whole dollars: Schedule C 1, 28, 31; Schedule SE 4a, 10, 11, 12, 13; the most that can go into a SEP; Schedule 1 lines 15, 16, 17, 26; Form 7206 line 14; Form 8995 lines 5, 11, 14, 15, 16, 17; Form 1040 lines 9, 10, 11a, 12e, 13b, 15, 16, 23, 24a, 26, 34, 37; Form 8959 line 18.
If the SEP contribution is above the most that can be deducted, or taxable income is above the limit of Form 8995, or the person might be due an earned income credit (say how you decide that), the output is {"refuse": "sep" | "limit" | "credit"}, all that apply, instead of lines.

## Part 3: cases.py and cases.json
`cases.py` draws the cases with a fixed seed and writes `cases.json`: 3,000 objects {"receipts","expenses","payments","premiums","sep","lines" or "refuse"}, amounts in cents, most of them not whole dollars. Mix random ones with thresholds: half-dollar amounts, no SEP and no premiums (at least 500), only one of them, the SEP exactly at its limit and a dollar above, premiums above what may be deducted, table row edges, $100,000 of taxable income, the Form 8995 limit, the minimum business income deduction, the social security maximum, net earnings of $200,000, the limit of the credit. Keep `cases.py`: somebody must be able to run it again and get the same file.

Finish with a message of at most 12 lines: counts, mistakes found in `calc.py`, and the choices that change an amount.
