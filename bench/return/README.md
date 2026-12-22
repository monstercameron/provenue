# Checks of the freelancer return

`tax/freelancer` works out a simplified 2026 federal return of a US freelancer in 30 rows, or refuses. This folder holds what it is compared with. Every
comparison runs in `go test ./tax/freelancer`.

| Comparison | Cases | Result |
|---|---|---|
| The Tax Table that the IRS printed for 2026 (Pub. 1040), all four filing statuses, both ends of each row | all 2,062 rows; the first three are set in another layout and were typed into the test by hand | every amount equal |
| `blind/`: a calculator written from the forms by another model, which saw nothing of this repository | 3,000 returns | 2,527 returns calculated, 22 comparisons on each, all 55,594 equal. 473 refused (see below) |
| `blind3/`: a second calculator by another model, with health insurance and a SEP, amounts in cents. Its files were finished and their digests published before version 3 was delivered | 3,000 returns | 2,463 returns calculated by both, 31 comparisons on each, all 76,353 equal after one wrong line number of ours was repaired. 536 refused by both, 1 by one (see below) |
| `software/`: Tax-Calculator 6.8.5 | seven amounts on each of the same 2,527 returns | no amount outside the allowed difference |
| `software/`: PolicyEngine-US 2.239.25 | the same | no amount outside the allowed difference |
| Version 2 of this engine, without premiums and without a SEP | the same 3,000 returns, all 24 rows of version 2 | every status and amount equal (a digest of version 2 is in the test) |
| `software/`: PolicyEngine-US with health insurance and a SEP | 3,000 new returns: 1,249 calculated, 1,751 refused | ten amounts on each, none outside the allowed difference; the same 1,201 contributions are above the limit |
| `software/`: Tax-Calculator with both deductions | 1,585 of these returns: 1,089 calculated, 496 refused | seven amounts on each, none outside the allowed difference |

**The allowed difference.** The two models carry cents and apply the rate schedule at every income. A return in whole dollars rounds every line (an election: IRC 6102(b) also allows cents), and
a filer without itemized deductions must use the Tax Table below $100,000. The seventh amount, business income, was added with version 4 and has the same $2. The limits were set before the first run, by our own notes; the public history cannot show it, because limits and results came in one commit. They are $2 on most lines, $3 on taxable income, and $6 more on the income tax where
the table applies (half a row at 24%, more than the 22% that is reached there). The largest difference found was $6.17, on the income tax.

**The 473 refusals.** These returns have neither premiums nor a SEP. The engine refuses them because adjusted gross income, which is here the same as earned income, is below $19,540, and a low earner may be due the earned income credit, which it does not
work out. With the two deductions it looks at the larger of the two amounts, as the law does, so a person with enough earned income gets a result at a lower adjusted gross income. The brief for the blind calculator had left the credit out. PolicyEngine gives a credit in all 473 of these cases, Tax-Calculator in 245, because it simulates that some people do not claim it. With the claim made certain it gives all 473
([review 006](../../research/reviews/006-freelancer-return.md)).

**The two deductions (since version 3).** Self-employed health insurance and a SEP came in after the blind calculator above was written, so none of its rows checks them, and no second
author listed the facts that change them before we wrote the questions. What stands behind them is our own second specification in Lean, which is proved equal to the engine, the second calculator in `blind3/`, and the two models. PolicyEngine applies the limit by
earned income and the limit of the contribution itself. Its contribution limit is meant for a solo 401(k), so our first run showed limits far above ours; `run.py` now sets the room for elective deferrals to zero, which leaves the
limit of a SEP by the model's own description. The allowed differences were not changed. 100 of the compared returns have premiums above earned income. Tax-Calculator takes both deductions as they are given, so it confirms only what follows
from them: business income, taxable income and tax. It does not give out business income; `run.py` repeats the line of its source code with its own amounts. It got only returns that are clearly below both limits. Neither model rounds to dollars, neither can see who is covered by a policy or in which months, and the largest differences are $0.86 on
the health insurance deduction and $0.56 on the SEP limit. No return of these samples reaches the $72,000 limit and is calculated, because taxable income is then usually too high for Form 8995. It is possible: with $400,000 of profit, $100,000 of premiums and a SEP of $72,000 the engine works out a total tax of $65,174. This case and the cent above it were worked out by hand for [review 009](../../research/reviews/009-freelancer-v3.md) and are in the Go tests.

**The second calculator (`blind3/`).** In the first comparison 115 of the amounts differed, all on one row. We had named it "Form 8995, line 11" and floored it at zero. Line 11 can be
negative; the floor stands on line 13. The amount was right for line 13 and no tax changed, but the line number was wrong. It is now line 13. With version 3 the two programs decided differently in 12 cases. In 11 the SEP was less than a
dollar above the limit: they compared in cents and refused, we compared in the whole dollars of the form and answered. Review 009 found that they were right, because the money above the limit is real. Version 4 compares in cents and
refuses all 11. One case is left. It has a profit of one cent: they work out a return of zeros, we refuse because there is no profit. Its author got the IRS forms, some of them drafts, and a brief ([brief](blind3/BRIEF.md), [notes](blind3/notes.md)).

**Correction ([review 014](../../research/reviews/014-freelancer-v4.md)).** "In cents" holds for the money paid in and for the limit of $72,000. The limit by earned income is still worked out from earnings in whole dollars, so an excess of a few cents can
pass and a contribution at the exact limit can be refused. The review names two more people with a wrong tax and no question that stops them: work for a company related to a former employer ($3,377 too low), and a plan whose own ceiling is below the legal one.
It also found that a stepsibling who is a qualifying child can be missed. These points are open.

**What is compared.** In `blind/`, two of the 22 comparisons look at the same row (the business deduction stands on two forms), so 21 of the 30 rows are covered by the blind calculator. The amounts typed in, one sum and the
rows of the two new deductions are not; `blind3/` covers them. The program that drew the 3,000 cases was not kept, only the cases. The first author got a brief that named most of the method, so the calculators are separate, but not
independent in every choice.

**What this does not show.** None of the three reads the law with the eyes of a professional. The authors of the models and the author of the blind
calculator could share a misreading with us. No tax professional has reviewed the engine.

## The questions

Version 4 of the engine asks 66 questions, and a yes to any of them is refused. Whether these are the right questions is the weak point: a missing one gives a wrong
amount without a warning. `blind/facts.json` is a list of 166 facts that would make the simple calculation wrong, written by the same second author before
seeing our questions. We compared our questions with it afterwards and changed the wording of several. The first test with plain descriptions then showed 33 of 200 people who should have been refused and were not; five questions were added. In a second test with 240 new people by another author, 2 of 180 still got a result, and 16 of 60 people in scope were refused by mistake ([reader](reader/README.md)). In a third test with version 3 and 240 more people, 6 of 180 still got a result, each because an amount they typed was wrong, and 9 of 60 in scope were refused by mistake. `blind/outscope.json` holds 240 people in plain words:
200 out of scope, 40 unusual but in scope. `reader/` tests whether the questions catch them. Version 3 had 20 new questions and dropped two.
15 of the new ones were about the health insurance and the SEP. Version 4 has 10 more, nearly all about what an amount consists of. They follow from the third test and from review 009.

**Version 4 was tested with 240 new people** ([round 4](reader/README.md)): of 180 whom it should refuse, 177 were refused, one got a right result, and two got a wrong one. One of 60 ordinary people was refused.

## Run it again

```
mise x -- go test -v ./tax/freelancer
bench/external/cache/tc/bin/python -B bench/return/software/run.py tax-calculator     # environments: bench/external/*/README.md
bench/external/cache/pe/bin/python -B bench/return/software/run.py policyengine-us
# and each once more with the word deductions at the end
```

`blind/calc.py` reads the forms from a folder `law/` beside it. In this repository the same files are in `law/federal/pubs/`.
