# Checks of the freelancer return

`tax/freelancer` works out the 2026 federal return of a US freelancer line by line, or refuses. This folder holds what it is compared with. Every
comparison runs in `go test ./tax/freelancer`.

| Comparison | Cases | Result |
|---|---|---|
| The Tax Table that the IRS printed for 2026 (Pub. 1040), all four filing statuses, both ends of each row | 2,059 of 2,062 rows; the first three are set in another layout and are not read by the test | every amount equal |
| `blind/`: a calculator written from the forms by another model, which saw nothing of this repository | 3,000 returns, 20 lines each | 2,527 returns calculated, all 50,540 lines equal. 473 refused (see below) |
| `software/`: Tax-Calculator 6.8.5 | the same 3,000 profits, 6 amounts each | no amount outside the allowed difference |
| `software/`: PolicyEngine-US 2.239.25 | the same | no amount outside the allowed difference |

**The allowed difference.** The two models carry cents and apply the rate schedule at every income. A filed return has whole-dollar lines and must use the
Tax Table below $100,000. The limits were written down before the first run: $2 on most lines, $3 on taxable income, and $6 more on the income tax where
the table applies (half a row at 24%). The largest difference found was $6.17, on the income tax.

**The 473 refusals.** The engine refuses below $19,540 of adjusted gross income, because a low earner may be due the earned income credit, which it does not
work out. The brief for the blind calculator had left the credit out. PolicyEngine gives a credit in all 473 of these cases, Tax-Calculator in 245.

**What this does not show.** None of the three reads the law with the eyes of a professional. The authors of the models and the author of the blind
calculator could share a misreading with us. No tax professional has reviewed the engine.

## The questions

The engine asks 38 questions, and a yes to any of them is refused. Whether these are the right questions is the weak point: a missing one gives a wrong
amount without a warning. `blind/facts.json` is a list of 166 facts that would make the simple calculation wrong, written by the same second author before
seeing our questions. We compared our questions with it afterwards and changed the wording of several. The first test with plain descriptions then showed 33 of 200 people who should have been refused and were not; five questions were added. In a second test with 240 new people by another author, 2 of 180 still got a result, and 16 of 60 people in scope were refused by mistake ([reader](reader/README.md)). `blind/outscope.json` holds 240 people in plain words:
200 out of scope, 40 unusual but in scope. `reader/` tests whether the questions catch them.

## Run it again

```
mise x -- go test -v ./tax/freelancer
bench/external/cache/tc/bin/python -B bench/return/software/run.py tax-calculator     # environments: bench/external/*/README.md
bench/external/cache/pe/bin/python -B bench/return/software/run.py policyengine-us
```

`blind/calc.py` reads the forms from a folder `law/` beside it. In this repository the same files are in `law/federal/pubs/`.
