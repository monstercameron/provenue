# Federal research notes, tax year 2026

Research date: 2026-12-22. Records: `research/federal.json` (116 records; 87 marked kernel "yes", 29 "no").
This is a research project, not tax advice. The notes say what was read, what conflicts, and what could not be confirmed.
The researcher did not read `proofs/`, `kernel/` or `tax/`, so the records and the oracle data are independent of the code.

## How to rebuild and check

| Command (from the repository root) | What it does | Result on 2026-12-22 |
|---|---|---|
| `python3 law/federal/records/build.py` | Cuts every quote out of the archived file between two anchors and writes `research/federal.json`. Writes nothing if any anchor is missing. | 116 records |
| `python3 -I law/federal/check_quotes.py` | Separate checker: record structure, and every quote found in its archived file (whitespace ignored, nothing else). | 493 quotes in 166 files, 0 failures |
| `python3 -I law/federal/check_arithmetic.py` | Recomputes official worked examples, rate-table joins and the Form 2290 partial-period tables with exact fractions. | 543 comparisons, 0 different |
| `python3 -I law/federal/p15t_wage_brackets.py check` | Compares the percentage method with the official wage bracket tables. | 17,939 cells, 0 different |

`check_quotes.py` also lists 22 parameter values that are not printed in the quote they point to. Each is derived (for example 5.4% = 90% of 6%,
$125,000 = half of $250,000, or "the highest rate in section 11(b)" = 21%). The unit text or formula says how. They deserve a second look
because no quote states them directly.

A quote check proves the words are in the file. It does not prove the words mean what the record says. The quotes were also read by eye, apart from some rows of the long rate tables;
that reading found one wrong quote (a "$100,000" taken from an unrelated example in 26 CFR 31.6302-1), which was replaced. Short quotes were
widened so the subject is visible.

Values in `parameters` are integers or decimal strings, never floating point. `2/3` is written as a fraction.

## What was read, in order

1. **Title 26, US Code**, release point Public Law 119-162 except 119-155. Cited sections are in `law/federal/usc/sections/`. The parts of
   titles 29 and 19 that are cited are in `sections29/` and `sections19/`.
2. **Laws newer than that release point.** Public Law 119-155 (H.R. 2347) changes only section 104 (damages excluded from income) in the tax
   code. Public Law 119-163 (H.R. 1520) mentions the code only in trust fund spending dates (sections 9503, 9504 and 9508). No rate in the records is affected.
   This was a keyword search of the enrolled bills, not a full reading.
3. **26, 27 and 19 CFR** parts, eCFR as of 2026-12-18.
4. **Payroll**: SSA's Federal Register notice for 2026, Publications 15, 15-A, 15-B, 15-T, 505 and 515 (2026), Forms and instructions 940,
   Schedule A (940), 941, 8959, Schedule SE.
5. **Indexed amounts**: Rev. Proc. 2025-32 (2026) and Rev. Proc. 2026-35 (2027, used only for `next_change`); Rev. Proc. 2025-25, 2025-26 and
   2026-26 (health coverage amounts); Internal Revenue Bulletins for PCORI and interest.
6. **Income tax**: the statute, Form 1040-ES (2026), and the most recent instructions for corporate and pass-through forms.
7. **Excises**: the statute, Publication 510, Forms and instructions 720 (June 2026), 2290 (July 2026), 6627 (January 2026), 7208, 730 and 11-C,
   and 27 CFR parts 24, 25 and 40.

## Test oracle for income tax withholding

Source: IRS Publication 15-T (2026), `law/federal/pubs/p15t-2026.pdf`, text in `law/federal/pubs/p15t-2026.txt`.
Machine-usable form: `law/federal/pubs/p15t-2026-wage-brackets.csv`. Columns: `form_w4_era, payroll_period, status, column, at_least,
but_less_than, tentative_withholding, pdf_page, txt_line`. Each row is one printed cell with its page and line.

Forms W-4 from 2020 or later. Each table has all three filing statuses, each with a standard and a Step 2 checkbox column.

| Period | Text lines | PDF pages | Cells | Wages up to |
|---|---|---|---|---|
| Weekly | 852-1058 | 14-16 | 1,068 | $1,925 |
| Biweekly | 1074-1280 | 17-19 | 1,068 | $3,875 |
| Semimonthly | 1296-1508 | 20-22 | 1,104 | $4,185 |
| Monthly | 1524-1737 | 23-25 | 1,110 | $8,395 |
| Daily | 1753-1841 | 26-27 | 444 | $400 |

Forms W-4 from 2019 or earlier. Each table has columns for 0 to 10 allowances.

| Period | Status | Text lines | PDF pages | Cells | Wages up to |
|---|---|---|---|---|---|
| Weekly | Married | 1893-2039 | 29-31 | 1,331 | $1,935 |
| Weekly | Single | 2054-2207 | 32-34 | 1,408 | $1,930 |
| Biweekly | Married | 2222-2382 | 35-37 | 1,485 | $3,605 |
| Biweekly | Single | 2397-2548 | 38-40 | 1,386 | $3,640 |
| Semimonthly | Married | 2563-2733 | 41-43 | 1,595 | $3,845 |
| Semimonthly | Single | 2748-2901 | 44-46 | 1,408 | $4,155 |
| Monthly | Married | 2916-3072 | 47-49 | 1,441 | $8,370 |
| Monthly | Single | 3087-3243 | 50-52 | 1,441 | $8,220 |
| Daily | Married | 3258-3344 | 53-54 | 814 | $440 |
| Daily | Single | 3359-3447 | 55-56 | 836 | $405 |

Other places in the same text file: annual percentage tables, page 12, lines 745-795; Worksheet 1A, page 10, lines 591-664; Worksheet 2, page
13; Worksheet 3, page 28; manual percentage tables, pages 57-65, lines 3453-3941.

How to use it, and its limits:

- The printed amount is the percentage-method result **at the midpoint of the wage interval**, rounded half-up to $1. Daily tables are rounded to
  $0.10. This rule was found by comparison; the first attempt used $1 for the daily tables and showed 1,531 differences, all daily. The comparison
  rule was changed, not the data.
- The tables hold the tentative amount, before Step 3 credits and Step 4(c) extra withholding.
- They stop at about $100,000 a year. **They do not test the 32%, 35% and 37% rows.** For those rows the only checks are the printed table itself and
  its joins with the row below.
- A real wage is rarely the midpoint, so the two official methods can differ. Publication 15, section 7, Example 2 withholds $65 on a $2,000 monthly
  wage from the bracket table; the percentage method gives $65.83, or $66.

**A point that matters for proofs.** The printed percentage tables are not exactly continuous. In the Step 2 checkbox table for single filers, the row
below $108,938 reaches $20,512.12 but the next row starts at $20,512.00. The annual tentative tax therefore drops by about 12 cents at that point, and a theorem
that withholding never falls when wages rise is false for the exact, unrounded figures. At $328,350 the table jumps up by about 18 cents. The IRS halved the joint
figures and rounded the thresholds up to whole dollars. The printed constants are the rule; do not repair them.

## Rounding

- 26 U.S.C. 6313: a fraction of a cent is dropped unless it is half a cent or more. This applies at **payment**. 26 CFR 301.6313-1 adds that fractions
  "shall not be disregarded in the computation of taxes". So keep exact values and round once.
- 26 U.S.C. 6102 allows whole dollars for final amounts on a return, not inside a computation.
- 26 CFR 31.3102-1(d) rounds the employee's Social Security and Medicare tax half-up on each wage payment. The return totals can differ by some cents; Form 941 has
  a line for that.
- Publication 15-T prescribes no rounding for its worksheet lines between the wages and the final amount.
- Form 2290: the printed partial-period tables match regular = annual x months / 12, half-up to the cent, and logging = 75% of **that rounded figure**, cut down to the
  cent (484 of 484 cells). Computing logging directly with half-up rounding misses 110 cells. The IRS does not state this rule; it is inferred from the tables.
- Health coverage payment: the yearly average of employees rounds down; a member's share of the 30-employee reduction rounds up.
- LNG fuel: the Form 720 example rounds the diesel gallon equivalent to a whole number (10,000 gallons becomes 5,848) before applying the rate.

## Conflicts between sources

| Subject | Conflict | Treatment |
|---|---|---|
| Petroleum Superfund tax | Rev. Proc. 2025-32 says $0.27 a barrel. Section 4611(f)(2) ended the $0.09 oil spill part on December 31, 2025, and Form 6627 says $0.18. | $0.18, medium confidence |
| Ozone-depleting chemicals | The statute gives $19.30 x 1.1 = $21.23 and $19.30 x 0.1 = $1.93. The IRS instructions print 21.225 and 1.925. | Both recorded, medium confidence |
| Pipe tobacco | The archived statute text reads "$2.8311 cents". 27 CFR 40.25a prints $2.8311 a pound. | $2.8311 |
| PCORI fee | Form 720 (June 2026) prints $3.47 and $3.84 only. The bulletin 2026-48 notice gives $4.05 for plan years ending October 1, 2026 to September 30, 2027. | All three, by plan year end |
| Foreign insurance tax | The statute taxes "each dollar, or fractional part". The form simply multiplies the premium. | Statute; note in the record |
| Excess business loss | The code text still shows an end date, while the 2025 law made the limit permanent and reset the index, so the 2026 threshold **fell** to $256,000 / $512,000. | Rev. Proc. 2025-32 amounts |
| Wine credit | 27 CFR 24.278 describes the older small producer credit. | Statute |
| Information return penalties | Rev. Proc. 2025-32 prints "August 1, 2026" in the table for returns due in 2027. | Treated as a year slip; amounts unaffected |
| Form 720 instructions | They still call October 11 a Saturday. | Leftover text, ignored |

## Findings that are easy to get wrong

- **Florida has no FUTA credit reduction for 2026.** California is the only state that does.
- **Withholding and liability for Additional Medicare Tax differ.** Employers withhold above $200,000 whatever the filing status; the tax itself starts at $250,000, $125,000 or $200,000.
- **Statutory base amounts must not be used unindexed**: the $2,000 and $3,000 in section 4980H are $3,340 and $5,010 in 2026.
- **The IRS "current" links already serve 2027 editions** of Publications 15, 15-A and 15-T and Form W-4. The 2026 editions are the files ending `-2026`; `p15t.txt`, `p15.txt`, `p15a.txt` and `fw4.txt` are 2027.
- New or changed for 2026: 1% remittance transfer tax; 1% floor on corporate charitable deductions; 0.5% floor for individuals; $400 minimum business income deduction and wider phase-in range;
  50% AMT phase-out; $2,000 reporting threshold; $0 National Firearms Act tax except for machineguns and destructive devices.
- The Work Opportunity Tax Credit ended for people hired after December 31, 2025.

## Not confirmed

- California's exact 2026 credit reduction rate. Private payroll sites say 1.5%; the Labor Department site refuses automated access. No effect on Florida wages.
- The 24% rate for gambling withholding is reached by counting brackets in the statute; no archived 2026 IRS page states it for Form W-2G.
- How the tire tax treats part of a 10-pound step.
- The rounding used in daily compound interest tables (Rev. Proc. 95-17 was not archived), and year length in leap years.
- 2027 amounts for section 4980H.
- The 2026 Tax Table and the 2026 instructions for Forms 1120, 1120-S, 8995 and 4562 were not published or not available on the research date. Earlier editions are archived for method only.
- The indoor tanning "tax included" fraction 10/110 is our algebra from the regulation's presumption.
- Customs duties are a catalog entry. The current minimum and maximum processing fee and tariff actions were not researched.
- Not researched: the present drug schedule of marijuana (matters for section 280E), proposed regulation REG-114499-25, the yearly total for the branded drug fee, and most treaty rates.
- Worked examples exist only where an official publication prints one. Most excise and penalty records have none, so nothing outside the statute checks their formulas.

## Questions for a human tax professional

1. Corporate charitable deductions in 2026: is a gift above the 10% ceiling reduced by the 1% floor first (at most 9% deductible), and how does the limit interact with the 80% loss limit?
2. Petroleum Superfund: confirm $0.18, not $0.27, for 2026.
3. Business income deduction: loss netting, aggregation and specified service rules. The record models only the simple case.
4. Capital gains: the order of calculation when 25% and 28% gains are present is not modelled.
5. Foreign insurance and tire taxes: how partial units are handled in practice.
6. Health coverage payments: affordability safe harbors and how employees are counted across a controlled group.
7. Corporate AMT, BEAT and S corporation built-in gains: the rate step is simple, but the tax base needs professional judgment. The kernel can only take the base as an input.

## Sources that were blocked, and archive housekeeping

Blocked or missing (recorded as BLOCKED in `law/MANIFEST.tsv`, not retried or bypassed): Labor Department credit reduction pages, SSA `cbb.html`, IRS PCORI page, TTB rate page, Notices 2025-61 and
2026-69 as separate PDFs (their content was read in the bulletins where cited), the whole of title 26 CFR in one file (fetched part by part instead), and several 2026 form instructions.

- `p5188x.pdf` is Form 7208 itself. `f1042s.pdf` is the instructions for Form 1042-S. `irs-corporate-interest-newsroom-q1-2026.html` is the fourth-quarter release, IR-2026-98.
- `law/MANIFEST.tsv` has two OK lines, `federal/pubs/pl119-155.pdf` and `.htm`, for files that were deleted because the site returned a web page instead of the law. The enrolled bill `hr2347-enr.htm` replaces them.
- Files named `.raw.txt` are the same PDFs in reading order, used where a two-column layout would split a quote.
- `law/federal/cfr/t26/part1.xml` is 70 MB and `part1.txt` is 59 MB, below the 95 MB limit but large for a repository.
