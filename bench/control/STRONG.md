# Strong conventional tests

The two control packages were first tested by their authors in about four minutes. That is a weak baseline for a comparison with proofs. This is the strong
one: the best conventional test suite one agent could write for the same code, without proofs. `stronga` and `strongb` are copies of `teama` and `teamb`
without their tests. Their code was not changed.

- Start: 2026-12-22 11:23 EST. End: 2026-12-22 12:03 EST.
- Run: `go test ./bench/control/stronga ./bench/control/strongb` (about 4 seconds each under load, 2 without).
- Not opened: `proofs/`, `kernel/`, `tax/`, `devlog/`. This is a research project, not tax advice.

## Result

| | Version A | Version B |
|---|---:|---:|
| Faults planted by `gomut` | 435 | 481 |
| Not compiled | 4 | 5 |
| Change no answer (each one read by hand, see below) | 21 | 17 |
| Real | 410 | 459 |
| **Missed by the quick tests** | 28 (6.8%) | 39 (8.5%) |
| **Missed by this suite** | **0** | **0** |

`bench/mutation/RESULTS.md` prints 27 of 406 and 36 of 455 for the quick tests. The counts here differ slightly because this suite also shows a fault to be real where
the 100,000 random probes of `gomut` saw no change (4 faults in each version). One "caught" fault of version A turned out to be harmless (an array one element longer).

No error was found in the tax code of either package. Statement coverage is 100%.

**How to read the zero.** It holds for these nine kinds of small faults only. The author had read the code, the fault planter and the list of faults the quick tests missed
before writing the suite, so the suite was not written blind to the measure. The first complete version already caught everything, so there was no second round of improvement.

## What was built

One suite in `bench/control/strongtest/`, run by both packages: 181 tests (subtests that check something) with 3.18 million comparisons.

| Group | Tests | Comparisons | What it is | Real faults it catches alone, A / B |
|---|---:|---:|---|---:|
| LawText | 1 | 90 | every quoted line of the law is in the archived document | – |
| Constants | 40 | 35,392 | a table of legal constants with value, source and quote; each is checked by its effect from 200 cents below to 200 above the place where it matters | 330 / 364 |
| Examples | 18 | 123 | cases worked by hand from the law, and the apportionment example of rule 12C-1.015(4) | 196 / 239 |
| Outside | 6 | 9,424 | the cases of `bench/external` that fit one of the 18 functions | 251 / 268 |
| Edges | 22 | 88,332 | every threshold at, just below and just above; every pair of edge values; the largest amounts | 403 / 449 |
| Rounding | 53 | 109,621 | inputs that tell half-up from floor, ceiling, half-even, half-down and rounding twice; the test fails if its inputs do not contain all of these | 239 / 270 |
| Properties | 36 | 2,554,007 | monotone, zero at zero, below the base, no jumps, brackets add up, year-to-date adds up, shares add up, functions that must agree | 367 / 407 |
| SecondCalculation | 5 | 379,837 | random inputs against a second calculation in exact fractions (`exact.go`) | 393 / 439 |

- **The rate tables are not typed in.** `tables.go` holds the printed lines of Form 1040-ES, Pub. 15-T and the millage chart and reads the numbers from them.
- **Outside cases used:** 4,794 IRS wage bracket cells, 288 IRS percentage table rows, 83 official examples, 7 Lexifina cases, 2,686 PolicyEngine and 1,566 Tax-Calculator results.
  Cases for the older Form W-4 and the SARA cases (simplified, old statutes) do not fit. Some official examples use a rate of another year. They are used only where one rate applies, by
  scaling the printed amount to the rate of 2026; the code says so at each one.
- **The strongest cross-check:** a year of withholding equals the income tax on the wages less the standard deduction, to the cent. The two functions use different IRS tables.
- **The second calculation is a second program by one reader of the law.** It finds slips in arithmetic, limits, rounding and overflow. It does not find a misreading of the law that is
  also in the code. Edges and Rounding use it too, and one check in Constants (the property tax by the cent). Without the groups Edges, Rounding and SecondCalculation 18 of 410 and 19 of 459
  faults would be missed, nearly all of them thresholds of the Step 2 withholding tables moved by one cent.
- Examples and outside cases alone would miss 90 and 98.

`gomut` needed two small changes. `bench/differential` knows only `teama` and `teamb`, so without a change every missed fault in a copy would have been called harmless. A fault in a
copy is now probed in its original, and `gomut` stops if the two are not the same text. It also records which group of the suite failed. The fault kinds are unchanged and the planted faults are
the same ones as for the quick tests, checked one by one. Raw results: `strongtest/mutation-stronga.json` and `mutation-strongb.json`.

**43 more faults by hand** (`strongtest/handfaults.py`): six wrong ways to round in each package, and misreadings such as a missing $5,000 limit, an apportioned exemption, line 1g
with the Step 2 box or one rounding for all property levies. All 43 were caught.

## What is left uncaught

No real fault of the planted kinds. The 38 that no test rejects change no answer for valid inputs:

- an array with one unused element more (A: 4, B: 3);
- the start of a bracket with a rate of 0% moved from $0.00 to $0.01 (A: 6, B: 6);
- a lower limit of one cent, or one hundredth of a cent, instead of zero, which still rounds to zero (A: 5, B: 4);
- `<` for `<=` where both branches give the same or the case cannot occur, such as net earnings of exactly $400.00, which no profit in cents gives (A: 3, B: 2);
- the $5,000 surtax limit moved by one cent: this adds a hundredth of a cent to a tax that is an even number of hundredths, which never crosses the half cent (A: 1, B: 1);
- a different variable in a test for zero that leads to zero either way, and a constant that nothing reads (A: 2, B: 1).

What the suite cannot see, whatever the fault count says:

- **A misreading of the law shared by the code, the research records and this author.** Only the outside cases speak to that, and they do not cover everything: there is none for the
  federal corporate tax or the whole property tax bill, one for the Florida corporate tax, one for lodging, and for the 32% to 37% withholding rows only the start of each row.
- **Inputs outside the specification**, such as negative wages or an unknown status.
- **A fault at a single input far from every edge.** Properties and random tests sample; they do not cover all amounts. A proof does.

## Points for the lead

1. **$433.13 of self-employment profit.** Both packages and this suite give no tax: 0.9235 x 433.13 = 399.995555, "less than $400". The research record `fed-self-employment-tax` says
   $433.13 is the first taxed profit. That is true only if line 4c is first rounded to cents. The record should be corrected or the reading argued.
2. **The packages disagree with each other** on apportionment with no sales, property or payroll anywhere: A returns 1,000,000 and B returns 0. The law is silent, and the specification too. Each is
   held to its own notes.
3. **One outside case was left out on purpose:** `mdc-example-total`. The county prints $2,533 (tolerance $1.60); its own rates give $2,534.75, because it adds lines already cut to whole dollars.
   It is the disagreement already listed in `bench/compare/REPORT.md`.
4. **The printed Step 2 table for single filers has two small jumps**, from the IRS's rounding of thresholds: the yearly tax falls by 12 cents at $108,938 and rises by 18 cents at $328,350. The property
   "more wages, never less tax" is therefore false there by up to 12 cents a year.
5. `bench/mutation/table.py` does not know the strong packages yet, so `RESULTS.md` still shows only the quick tests.

## Defects of the tests, found while writing

- The no-jump property for withholding failed at once on both packages. The test was wrong: it allowed for a fall in the printed Step 2 table but not for the rise of 18 cents.
- The first correction claimed a third gap of 16 cents at $136,163. Recomputed from the printed numbers there is none (20,512 + 32% x 27,225 = 29,224.00).
- Three of the hand faults did not compile at first (unused variables) and were rewritten.

No expected value was taken from the output of the code.

## Time

| Part | Clock (EST) | Minutes |
|---|---|---:|
| Reading the specification, code, outside cases, records and law | 11:23 – 11:25 | 2 |
| Writing the suite, about 2,130 lines of Go | 11:25 – 11:33 | 8 |
| First fault runs, A and B, with checks of the harmless ones | 11:33 – 11:47 | 14 |
| Hand faults, two runs | 11:47 – 11:52 | 5 |
| Final fault runs with groups, A and B | 11:52 – 12:02 | 10 |
| Counting and this report | 12:02 – 12:03 | 1 |

The work was done by one AI agent; most of the clock time is the machine running planted faults with 6 workers next to another heavy job.
