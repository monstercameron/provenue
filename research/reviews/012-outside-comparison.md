# Review 012: the comparison with work from outside

December 22, 2026, commit `af756d2`. Adversarial review by an AI model that wrote nothing in this repository. No tax professional. Experiments ran in copies of the repository (`git archive`); no tracked file was changed except this report.

`go run ./bench/compare` reproduces `bench/compare/REPORT.md`. The findings are about what that report is worth.

## Findings, most serious first

### 1. Most of the count compares a rule with the document it was copied from

Checked by listing, for every compared case, the constants of the rules it calls (`tools/periods.py`, `Rules.reach`) and their `source` in `kernel/testdata/params.json`, against the document of the case.

- **18,355 of the compared rows are IRS Pub. 15-T tables**, and every constant of the two withholding rules is quoted from Pub. 15-T. The wage bracket cells are the IRS's own computation from the annual table, so they test transcription and arithmetic. They cannot find a misread publication or a wrong choice of document. 164 of the 416 percentage rows expect an amount that is literally a kernel constant.
- **24 "worked examples" for `IndividualIncomeTax` are rows of the rate tables of Rev. Proc. 2025-32**, the table the rule was copied from. Each asks for the tax at a bracket's lower edge, which is the base constant itself (`inMfjBase2` and so on). In 23 the quote of the case contains or is contained in the quote of the constant; in all 24 the expected amount is a constant. They are the only reason that rule has "Checked against official results: yes, 24" in `research/EVIDENCE.md`, which excludes the percentage tables for exactly this reason (`bench/compare/main.go:171-172`, `tools/evidence.py:124-125`).
- 7 Pub. 15 examples are readings of the same 15-T tables. 5 more examples (Pub. 15 supplemental flat rate, four of Rule 12A-15.012) stand in the document that the constants are quoted from. These 5 are computed examples and are weak evidence, not none.
- 168 rows are the disputed calculator outputs.

| Step | Rows left | Rules reached |
|---|---:|---:|
| Compared | 26,772 | 59 |
| without Pub. 15-T tables | 8,417 | |
| without Rev. Proc. rows, Pub. 15 table readings, same-document examples, disputed rows | **8,213** | **55** |

Lost: `FederalIncomeTaxWithheld`, `FederalIncomeTaxWithheldOldForm`, `SupplementalWageWithheld`, `FloridaMixedDrinksTax`. Of the 8,213 rows, 8,056 come from the two calculators. The calculators are separate programs from the same law, so agreement there means something. 20 of the 55 rules have exactly one remaining row and 35 have three or fewer.

A third weakness, not subtracted above: 39 of the `PropertyLevy` rows recover the tax roll by dividing one printed levy by its rate and then predict the second levy (`bench/external/official-examples/README.md`). The rule has no constant.

Repair: leave the Rev. Proc. rows out of `official.json` as the percentage tables are left out. Report the number without the source documents beside the total.

### 2. Run alone, the comparison misses 27 of 75 planted errors, and notices 30 of the other 48 only through amounts that were exact

77 plants in a copy of the Go kernel, 36 rules, every one in the plant table below (a 78th, in a table row no case uses, is left out). Two of the 77 (plants 9 and 40) do not change the program's behaviour and are not counted, which leaves 75. "Noticed" means at least one undisputed case fails, so the program would exit with status 1.

| Kind of plant | Noticed / planted |
|---|---:|
| constant + 1 unit of its own scale (cent, 0.001 point, count) | 12 / 20 |
| constant + $1 (allowances, limits, thresholds) | 15 / 17 |
| rate + 0.01 point | 16 / 17 |
| bracket limit + $1 | 1 / 3 |
| rounding direction | 4 / 15 |
| threshold `<=` to `<` | 0 / 3 (+2 equivalent) |

- **30 of the 48** noticed plants fail only cases that had matched to the cent: without the exact group they would pass. 18 also fail at least one case that had only matched within its tolerance, 5 fail only such cases.
- Of the 27 missed, 15 changed amounts in compared cases and 12 turned exact matches into inexact ones. The program says nothing: exit status 0. Examples: rounding up instead of half up in `IndividualIncomeTax` (538 amounts change, 430 exact matches lost, plant 15); the same in `FederalIncomeTaxWithheld` (2,004 amounts change, plant 8); a bracket limit of the 37% bracket + $1 (plant 7).
- The loss of exact matches appears only in the regenerated `REPORT.md`. `.github/workflows/verify.yml` runs `make compare` and copies the report to the step summary. It does not compare it with the committed one, and `go test` runs before it.

The kernel's own tests and theorems were not run on the plants. These figures are about the outside comparison only.

Tolerances, measured on compared rows:

| Source | Rows | Tolerance min / median / max | Largest difference of an agreeing row | What it is |
|---|---:|---|---:|---|
| 15-T wage bracket | 17,939 | $0.05 / $0.50 / $0.50 | $0.50 | rounding of the print |
| 15-T percentage | 416 | 0 / $0.23 / $0.23 | $0.13 | bound on rounded thresholds |
| PolicyEngine | 4,672 | $0.02 / $0.12 / $1.02 | $0.04 | float precision, chosen by the collector |
| Tax-Calculator | 3,552 | $0.02 | $0.01 | the same |
| official examples | 177 | 0 / 0 / $510 | $417.58 | print rounding; bracket width in Pub. 15 (up to $9.40); county totals |
| Lexifina | 16 | $1.00 / $7.50 / $106.95 | $7.69 | the authors' "$1 or 0.5%" |

Repair: make the run fail when the exact count of any source falls (commit the report and `git diff --exit-code bench/compare/REPORT.md` in CI); add cases at threshold edges.

### 3. One "agreement within rounding" is a real difference

`lx-C01006`: expected $21,390.00, kernel $21,382.31, tolerance $106.95. Nothing is rounded here. Four parts match ($600 + $1,390 + $1,200 + $18,000 = $21,190). On $5,000 of amusement machine receipts the authors take 4% on top ($200.00); the kernel takes the tax contained in the receipts ($192.31). Either the adapter passes tax-free receipts to a tax-included rule or the case is wrong about the law. It is counted as agreeing and listed nowhere.

Repair: give Lexifina cases a $0.01 tolerance in the report's own classification (the stored expected value and the authors' tolerance can stay), and list this one with its explanation.

### 4. README.md gives stale counts

`README.md:49` says 26,770 compared and 13,843 equal. `bench/compare/REPORT.md` says 26,772 and 13,845 (13,845 + 12,745 + 13 + 1 + 168 = 26,772). The site reads the report and therefore shows other numbers than the README. No test ties the two.

### 5. Several reasons for leaving a case out are not true

299 cases are left out (131 SARA, 141 official, 27 Lexifina). I ran these with the unchanged kernel:

| Case(s) | Printed reason (`bench/compare/adapt.go`) | What I ran | Result |
|---|---|---|---|
| `fl-doc-mortgage-700k` | renewal of a note; no rule (`:476`). It is not a renewal: a new $700,000 note and mortgage | `FloridaMortgageStampTax(70000000, 0)` | $2,450.00, equal |
| `fl-doc-renewal-4` | the same | `FloridaMortgageStampTax(120000000, 70000000)`; the rule has an input for debt already taxed | $1,750.00, equal |
| 4 `fl-*-65-exempt-*`, `fl-*-7-exempt-*` (sales and tax) | mix of taxable and exempt receipts; no rule (`:526`). The quoted example subtracts the exempt part first ("$75 ÷ 1.0751"), and the rule's input is "less receipts from exempt items" | `FloridaConcessionStandTax(7500, 4)`, `FloridaVendingFoodTax(9500, 2)` | $5.24, $69.76, $6.10, $88.90, equal |
| `fl-cit-short-tax` | short tax year; no rule (`:441`). `FloridaCorporateIncomeTax` has `shortYearDays` | `(8775000, 1000000, 0, 273, 0)` | $2,769.40 against $2,769.42, within the stored $0.03 |
| `fl-intangible-mixed` | what is taxable is an input (`:487`). The rule takes both property values | `FloridaIntangibleTax(100000000, 0, 25000000, 75000000)` | $500.00, equal |
| `cfr1-199a-d12` | the adapter has no use for the loss carryover | `QualifiedBusinessIncome(.., earlierLoss)` then `QbiDeduction` | $16,000.00, equal |

Also: several "intermediate line" cases (successor wage base, surtax base, FUTA wages) can be run by multiplying by the rate, as the adapter already does for Additional Medicare (`expectScale`). Renewals 1 to 3 (notes) match as a difference of two `FloridaNoteStampTax` calls, which is a construction, so their reason stands. The "1993 brackets" reason covers one SARA case (6% FUTA) to which it does not apply. **No left-out case that I could run disagrees.** The leaving out does not flatter the result.

The header `bench/compare/main.go:3-4` says an adapter "may only choose the rule and pass its inputs". It also types arguments by hand (`adapt.go:393`, `FutaTaxForYear(13_000_00, 4_000_00, 2700, 108_00, 0, 2)`), adds back $50,000, $12,900 or $8,600, and supplies receipts and interest amounts of its own.

### 6. Two "official example" theorems check less than their words

- `fuel_official` (`proofs/TaxKernel/Florida/Utilities.lean:250-258`): the published amount is the state's part. The theorem asserts that the rule equals that amount **plus county parts that the author added** from other exhibits. The note says so; the title does not. A wrong county rate with a matching wrong addend passes.
- `rt89_example` (`proofs/TaxKernel/Business/Payroll.lean:342-353`): the $7,000 yearly limit is applied by a helper (`taxable`) written inside the theorem, not by any rule. `rtQuarter` only multiplies. The note's "covers the yearly limit, the quarterly period and the total over employees at once" is true of the statement, not of the code that ships.

Repair: say "state part plus our county parts" in the first title; in the second, say that the limit is not the rule's.

### 7. The year check does not see old amounts that come from a statute

Six plants in a copy, then `python3 tools/lawcheck.py`. Four noticed, two not (table below). The two misses are the ordinary cases: the 2025 standard deduction of $15,750 quoted from 26 U.S.C. 63 and used for 2026, and the unindexed $400 of section 199A(i) used in the 2027 branch in place of $415. `tools/periods.py` says statutes are not dated, so this is a stated limit, but indexed amounts have their base figures in statutes, which makes it a likely mistake and not a corner. Repair: list the statute constants that are indexed (the section says "shall be increased") and require a year line for them.

### 8. Sentences that a stranger would read too kindly

- `README.md:49`: "Of 26,770 outside results, 13,843 are equal to the cent, 12,745 lie within the rounding of their source ... They reach 59 of the rules."
  Better: "26,772 rows were compared. 18,355 are cells of the IRS withholding tables, from which the two rules concerned were written. Of the other rows, 8,213 are neither disputed nor taken from a rule's own source document; they reach 55 rules and follow about 600 different paths through them. 13,845 rows are equal to the cent; most others lie within half a dollar of a table printed in whole dollars."
- `site/ui/evidence.go:59-61`: "collected 27,071 cases with a known answer ... %s lie within the rounding of their source." 100 SARA cases are not turned into numbers, 168 rows are disputed, and one tolerance is not a rounding (finding 3).
  Better: "collected 27,071 cases with an expected amount ... %s lie within a stated tolerance, mostly the rounding of a whole-dollar table."
- `site/ui/evidence.go:63`: "an amount next to the right one can pass as well."
  Better: "In a test with 75 planted errors the comparison alone noticed 48. It noticed 4 of 15 changes of rounding direction and none of 3 changes of a threshold test."
- `site/ui/how.go:213`: "%s lie within the rounding of their source." Same repair as `evidence.go:59`.
- `site/ui/how.go:241`: "The outside cases for the new year are run." and "They catch a misreading only for rules that somebody else has published results for." Only 3 official cases are dated 2027, the calculator grid and the withholding tables are 2026, so for a new year there is at present almost nothing to run. And "published results" do not catch every misreading of the rules they reach (finding 2).
  Better: "Outside cases for the new year are run if somebody has collected them; today there are three for 2027. They can catch a misreading only where a case reaches the point misread."
- `research/EVIDENCE.md:30`: "cells of the printed IRS wage bracket tables and worked examples of the authorities ... The IRS percentage method tables ... do not count here, because the rule was written from the first". The 24 Rev. Proc. rows are not worked examples and are the rule's own table (finding 1). Better: drop them and say "Rows of a table that a rule was copied from do not count."
- `site/ui/proofs.go:214`: "Published tables or examples agree." For `IndividualIncomeTax` the table is the source of the rule. The same repair.
- `bench/compare/REPORT.md:18` (`main.go:274`): "each source states or implies how far its printed amount is rounded". Not so for the calculators, Lexifina or the county totals. Better: "The tolerance was stored with each case by its collector: the rounding of a printed table, the precision of a program, or the other authors' rule of $1 or 0.5%."
- `bench/external/README.md`, `official-examples`: "worked examples ... written by the agencies". 24 compared rows are rows of a rate table and 39 levy rows are derived. Better: say both counts.

## Question 4: how many different situations

| Measure | Count |
|---|---:|
| Rows compared | 26,772 |
| different (rule, inputs, quantity), the two calculators counted once on a shared household | 23,442 |
| different (path through the branches, pay period, filing status, form, box) | 1,077 |
| **different paths** (which branch each `if`, `min` and `max` of the kernel took) | **700** |
| of these, among the 17,939 wage bracket cells | 38 |
| different paths in the 8,213 rows of finding 1 | 591 |

A path measure was made by rewriting the generated Go in a copy so that every `if`, `min` and `max` records its outcome. Fair public wording: "about 700 different paths through 59 rules; 26,000 rows mostly repeat them with other amounts." 5,757 wage bracket cells are zero.

## Question 6: the three published examples that differ

| Case | Text read | Verdict on the lead's judgment |
|---|---|---|
| Wine credit, 27 CFR 24.278(d)(2) ($0.81 for 160,500 gallons) | `law/federal/usc/sections/s5041.txt`, 5041(c)(1): $1, 90 cents, 53.5 cents on the first 30,000, next 100,000, next 620,000 gallons, no reduction by producer size | **Right.** $0.81 is 90 cents less 10%, the older phase-out. The statute now has a third tier that the note does not mention; it does not affect the comparison |
| One imported rifle, 27 CFR 53.159(k) ($2,200) | `s4182.txt` (c): no tax if the person makes, produces and imports less than 50 in the calendar year; added 2005 | **Right** |
| Conduit entity in Miami-Dade, Form DR-228 (70 cents) | `ch201.txt`: 201.02(1)(b)2 sets 70 cents; 201.0205 removes only the 10-cent increase of ch. 92-317; 201.031 levies surtax on documents under 201.02 | **Right.** The deed rules do not cover the sale. I found no condition of `MiamiDadeDeedTax` that says an interest in an entity is excluded; the theorem note does |

## Question 3: 30 left-out cases, `random.Random(1012).sample` of the 299 sorted by (source, id)

| # | Case | Could it have run? |
|---:|---|---|
| 1 | sara2-s1_a_1_v_pos | No. 1993 rate schedule; the rule has no rate input |
| 2 | fl-doc-multi-b | No. Asks for the taxable base of a mortgage; reason true |
| 3 | fl-concession-7-exempt-sales | **Yes**, equal ($69.76). Reason false |
| 4 | sara2-tax_case_15 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 5 | i940-26-worksheet-line5d | No. Worksheet line not exported |
| 6 | lx-C01097 | No. Homestead of an owner-occupied home |
| 7 | sara2-s1_a_2_iii_pos | No. 1993 rate schedule; the rule has no rate input |
| 8 | p334-25-two-businesses | No. A profit, not a tax |
| 9 | sara2-tax_case_29 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 10 | sara2-tax_case_75 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 11 | i940-26-line7 | Yes, derived: 0.6% of the base is $126.00, equal |
| 12 | fl-doc-mortgage-700k | **Yes**, equal. Reason false |
| 13 | sara2-tax_case_32 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 14 | sara2-tax_case_20 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 15 | lx-C01001 | No. Homestead of an owner-occupied home |
| 16 | sara2-tax_case_13 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 17 | sara2-tax_case_39 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 18 | cfr31-supp-ex3-agent-alt | No. 35% of 2007; would differ rightly |
| 19 | sara2-tax_case_5 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 20 | p15-26-successor-base | Yes, derived: 6.2% of $182,500, equal |
| 21 | sara2-tax_case_1 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 22 | sara2-tax_case_52 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 23 | sara2-s1_b_pos | No. 1993 rate schedule; the rule has no rate input |
| 24 | fl-doc-renewal-4 | **Yes**, equal. Reason false |
| 25 | sara2-tax_case_88 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 26 | fl-12a15004-vehicle | Yes, derived: surtax $50.00 = 1% of $5,000, equal |
| 27 | sara2-tax_case_51 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 28 | sara2-tax_case_8 | No. Facts in English, not turned into numbers; law of 2011 to 2019 |
| 29 | p541-basis-gain | No. A gain, not a tax |
| 30 | p15a-25-sickpay-taxable | No. A wage base, not a tax |

16 SARA, 2 Lexifina, 12 official. None of those that run disagrees.

## Question 5: 15 theorems, seed 1012

Population: the 37 theorems whose doc comment says "official example(s)" (case ignored, "no official example" excluded), sorted by (file, name). Quotes were searched in the archived text; the numbers were read against the source.

| # | Theorem | Quote in the archive | Arguments are the example's | Amount is the published one |
|---:|---|---|---|---|
| 1 | `cash_official` | no quote; numbers in TIP 26A01-03 | yes | yes |
| 2 | `baseIncome_official` | yes | yes (Examples 3, 4 and (d)1) | yes |
| 3 | `late_examples` | no quote; 26 CFR 301.6651-1(f) | yes | yes; the print's "$50" is a misprint as the note says |
| 4 | `fuel_official` | yes | gallons yes | **no: published state amount plus added county parts** (finding 6) |
| 5 | `parachute_examples` | no quote; 1.280G-1 | yes | yes |
| 6 | `rt89_example` | no quote; form RT-89 | yes | tax yes; **the limit is applied by the theorem** (finding 6) |
| 7 | `branch_examples` | two phrases, found | yes; a seventh case is the author's and is marked | yes |
| 8 | `s179_official` | yes | yes | yes (1992 limits; the income limit decides) |
| 9 | `IncludedBy.correct` | yes (rule text) | general statement, no example | not an example theorem |
| 10 | `deed_form_official` | yes | yes | yes |
| 11 | `installments_official` | yes | yes; income is left free | yes |
| 12 | `reemployment_handbook` | yes | yes | the handbook prints wages; the theorem compares two runs, which fixes the base |
| 13 | `discount_official` | yes | yes (days counted from November 1) | yes |
| 14 | `lng_example` | yes | yes | yes |
| 15 | `bonus_official` | yes | yes ($3,000,000 + $1,600,000, Examples 4 and 5) | yes (property of 2019, rate of 100% both times, as the note says) |

I found no input adjusted until it fitted.

## Question 2: every plant

"Fail" is undisputed cases that no longer agree; in parentheses those that had been exact. "Drift" is cases that had been exact, still agree, and are no longer exact. A unit of a rate is 0.001 point.

| # | Rule | Kind | Plant | Amounts changed | Cases that fail (of them exact before) | Exact cases that drift, silently |
|---:|---|---|---|---:|---:|---:|
| 1 | FederalIncomeTaxWithheld | const+1 | `line1gMfj 1290000 -> 1290001` | 1 | 0 (0) | 1 |
| 2 | FederalIncomeTaxWithheld | const+1 | `line1gOther 860000 -> 860001` | 46 | 0 (0) | 0 |
| 3 | FederalIncomeTaxWithheld | limit+$1 | `stdMfjFrom3 12010000 -> 12010100` | 3 | 0 (0) | 0 |
| 4 | FederalIncomeTaxWithheld | rate+0.01 | `stdSingleRate2 12000 -> 12010` | 2274 | 131 (0) | 29 |
| 5 | FederalIncomeTaxWithheld | const+1 | `stdSingleBase4 1796600 -> 1796601` | 3 | 2 (2) | 1 |
| 6 | FederalIncomeTaxWithheld | rate+0.01 | `boxHohRate3 22000 -> 22010` | 144 | 2 (0) | 1 |
| 7 | FederalIncomeTaxWithheld | limit+$1 | `stdSingleFrom7 64810000 -> 64810100` | 4 | 0 (0) | 0 |
| 8 | FederalIncomeTaxWithheld | rounding | `federalIncomeTaxWithheld: 'halfUp(' -> 'ceilDiv('` | 2004 | 0 (0) | 21 |
| 9 | FederalIncomeTaxWithheld | >= | `withholdStdSingle: 'stdSingleFrom3 <= annual' -> 'stdSingleFrom3 < annual'` | 0 | 0 (0) | 0 |
| 10 | FederalIncomeTaxWithheldOldForm | const+1 | `withholdingAllowance 430000 -> 430001` | 0 | 0 (0) | 0 |
| 11 | FederalIncomeTaxWithheldOldForm | const+$1 | `withholdingAllowance 430000 -> 430100` | 5723 | 255 (0) | 193 |
| 12 | IndividualIncomeTax | limit+$1 | `inSingleFrom4 10570000 -> 10570100` | 76 | 76 (76) | 0 |
| 13 | IndividualIncomeTax | rate+0.01 | `inSingleRate4 24000 -> 24010` | 74 | 72 (72) | 2 |
| 14 | IndividualIncomeTax | const+1 | `inMfjBase5 8204800 -> 8204801` | 101 | 1 (1) | 77 |
| 15 | IndividualIncomeTax | rounding | `individualIncomeTax: 'halfUp(' -> 'ceilDiv('` | 538 | 0 (0) | 430 |
| 16 | OwnerTaxableIncome | const+1 | `standardDeductionSingle 1610000 -> 1610001` | 464 | 0 (0) | 373 |
| 17 | OwnerTaxableIncome | const+$1 | `standardDeductionSingle 1610000 -> 1610100` | 842 | 790 (683) | 16 |
| 18 | OwnerTaxableIncome | const+$1 | `standardDeductionHoh 2415000 -> 2415100` | 842 | 790 (671) | 16 |
| 19 | SocialSecurityEmployee | const+1 | `ssWageBase 18450000 -> 18450001` | 32 | 0 (0) | 32 |
| 20 | SocialSecurityEmployee | const+$1 | `ssWageBase 18450000 -> 18450100` | 926 | 352 (328) | 529 |
| 21 | SocialSecurityEmployee | rate+0.01 | `ssRateEmployee 6200 -> 6210` | 432 | 424 (384) | 8 |
| 22 | SocialSecurityEmployee | rounding | `socialSecurityEmployee: 'halfUp(covered*ssRateEmployee, rateScale)' -> 'covered*ssRateEmployee/rateScale'` | 25 | 1 (1) | 12 |
| 23 | SocialSecurityEmployer | rate+0.01 | `ssRateEmployer 6200 -> 6210` | 429 | 421 (381) | 8 |
| 24 | MedicareEmployee | rate+0.01 | `medicareRateEmployee 1450 -> 1460` | 432 | 424 (384) | 8 |
| 25 | MedicareEmployee | rounding | `medicareEmployee: 'halfUp(wages*medicareRateEmployee, rateScale)' -> 'wages*medicareRateEmployee/rateScale'` | 40 | 0 (0) | 20 |
| 26 | MedicareEmployee | rounding up | `medicareEmployee: 'halfUp(' -> 'ceilDiv('` | 49 | 1 (1) | 24 |
| 27 | FutaTax | const+1 | `futaWageBase 700000 -> 700001` | 0 | 0 (0) | 0 |
| 28 | FutaTax | const+$1 | `futaWageBase 700000 -> 700100` | 189 | 1 (1) | 188 |
| 29 | FutaTax | rate+0.01 | `futaRate 6000 -> 6010` | 214 | 210 (210) | 4 |
| 30 | FutaTax | rounding | `futaTax: 'halfUp(covered*(futaRate-(futaCreditRate-creditReduction)), rateScale)' -> 'covered*(futaRate-(futaCreditRate-creditReduction))/rateScale'` | 4 | 0 (0) | 4 |
| 31 | FloridaReemploymentTaxNewEmployer | const+$1 | `flReemploymentWageBase 700000 -> 700100` | 190 | 14 (14) | 176 |
| 32 | FloridaReemploymentTaxNewEmployer | rate+0.01 | `flReemploymentInitialRate 2700 -> 2710` | 212 | 208 (208) | 4 |
| 33 | FloridaReemploymentTax | rounding | `floridaReemploymentTax: 'halfUp(covered*rate, rateScale)' -> 'covered*rate/rateScale'` | 4 | 0 (0) | 4 |
| 34 | AdditionalMedicareLiability | const+$1 | `additionalMedicareFromOther 20000000 -> 20000100` | 342 | 4 (4) | 326 |
| 35 | AdditionalMedicareLiability | rate+0.01 | `additionalMedicareRate 900 -> 910` | 549 | 528 (514) | 21 |
| 36 | AdditionalMedicareLiability | >= | `additionalMedicareLiability: 'selfEmploymentFloor <= seIncome' -> 'selfEmploymentFloor < seIncome'` | 0 | 0 (0) | 0 |
| 37 | AdditionalMedicareWithheld | const+$1 | `additionalMedicareWithholdFrom 20000000 -> 20000100` | 1 | 1 (1) | 0 |
| 38 | SelfEmploymentTax | const+1 | `selfEmploymentFloor 40000 -> 40001` | 0 | 0 (0) | 0 |
| 39 | SelfEmploymentTax | const+$1 | `selfEmploymentFloor 40000 -> 40100` | 14 | 14 (14) | 0 |
| 40 | SelfEmploymentTax | >= | `selfEmploymentTax: 'selfEmploymentFloor*(rateScale*2) <= scaled' -> 'selfEmploymentFloor*(rateScale*2) < scaled'` | 0 | 0 (0) | 0 |
| 41 | SelfEmploymentTax | rate+0.01 | `selfEmploymentMedicareRate 2900 -> 2910` | 3708 | 2113 (1786) | 1269 |
| 42 | SelfEmploymentNetEarnings | rounding | `selfEmploymentNetEarnings: 'halfUp(scaled, rateScale*2)' -> 'scaled/(rateScale*2)'` | 0 | 0 (0) | 0 |
| 43 | QbiDeduction | const+$1 | `qbiThresholdOther 20175000 -> 20175100` | 192 | 88 (68) | 61 |
| 44 | QbiDeduction | const+$1 | `qbiPhaseInWidth 7500000 -> 7500100` | 214 | 30 (24) | 109 |
| 45 | QbiDeduction | rate+0.01 | `qbiRate 20000 -> 20010` | 148 | 148 (112) | 0 |
| 46 | QbiDeduction | const+$1 | `qbiMinimumDeduction 40000 -> 40100` | 912 | 907 (827) | 0 |
| 47 | QbiDeduction | >= | `qbiDeduction: 'leastIncome <= income' -> 'leastIncome < income'` | 0 | 0 (0) | 0 |
| 48 | QbiDeduction | rounding | `qbiDeduction: 'halfUp(max(0, taxableIncome-capitalGain)*qbiRate, rateScale)' -> 'max(0, taxableIncome-capitalGain)*qbiRate/rateScale'` | 96 | 0 (0) | 48 |
| 49 | QualifiedBusinessIncome | rounding | `qualifiedBusinessIncome: 'halfUp(seTax, 2)' -> 'seTax/2'` | 400 | 0 (0) | 298 |
| 50 | PropertyLevy | rounding | `propertyLevy: 'halfUp(value*millage, rateScale*100)' -> 'value*millage/(rateScale*100)'` | 28 | 1 (0) | 1 |
| 51 | PropertyLevy | rounding up | `propertyLevy: 'halfUp(' -> 'ceilDiv('` | 19 | 0 (0) | 1 |
| 52 | PropertyLevy | const+1 | `propertyLevy: 'value*millage' -> 'value*(millage+1)'` | 53 | 45 (3) | 1 |
| 53 | FloridaDeedTax | const+1 | `flDeedRate 70 -> 71` | 8 | 8 (8) | 0 |
| 54 | FloridaDeedTax | rounding | `floridaDeedTax: 'ceilDiv(consideration, hundredDollars)' -> '(consideration / hundredDollars)'` | 2 | 2 (2) | 0 |
| 55 | MiamiDadeDeedTax | const+1 | `mdcDeedStateRate 60 -> 61` | 4 | 4 (4) | 0 |
| 56 | MiamiDadeDeedSurtax | const+1 | `mdcDeedSurtaxRate 45 -> 46` | 3 | 3 (3) | 0 |
| 57 | FloridaNoteStampTax | const+1 | `flNoteRate 35 -> 36` | 3 | 3 (3) | 0 |
| 58 | FloridaNoteStampTax | const+$1 | `flNoteCap 245000 -> 245100` | 3 | 1 (1) | 2 |
| 59 | FloridaNoteStampTax | rounding | `floridaNoteStampTax: 'ceilDiv(debt, hundredDollars)' -> 'halfUp(debt, hundredDollars)'` | 0 | 0 (0) | 0 |
| 60 | FloridaSalesTax | rate+0.01 | `flSalesTaxRate 6000 -> 6010` | 6 | 4 (4) | 2 |
| 61 | FloridaSalesTax | const+$1 | `flSurtaxItemLimit 500000 -> 500100` | 3 | 2 (2) | 1 |
| 62 | FloridaSalesTaxStatePart | rounding | `floridaSalesTaxStatePart: 'halfUp(price*flSalesTaxRate, rateScale)' -> 'ceilDiv(price*flSalesTaxRate, rateScale)'` | 0 | 0 (0) | 0 |
| 63 | FloridaAmusementMachineTax | const+1 | `flAmusementDivisor100 105000 -> 105001` | 0 | 0 (0) | 0 |
| 64 | FloridaAmusementMachineTax | const+1 (unused row) | `flAmusementDivisor125 105250 -> 105251` | 0 | 0 (0) | 0 |
| 65 | FloridaPackageStoreTaxIncluded | const+1 | `flPackageStoreDivisor100 107300 -> 107301` | 2 | 2 (2) | 0 |
| 66 | FloridaMixedDrinksTaxIncluded | const+1 | `flMixedDrinksDivisor100 107510 -> 107511` | 3 | 3 (3) | 0 |
| 67 | HeavyVehicleUseTax | const+$1 | `heavyVehicleBase 10000 -> 10100` | 2 | 2 (2) | 0 |
| 68 | HeavyVehicleUseTax | const+1 | `heavyVehicleStep 2200 -> 2201` | 2 | 2 (2) | 0 |
| 69 | HeavyVehicleUseTax | >= | `heavyVehicleUseTax: 'max(expectedMiles, actualMiles) <= limit' -> 'max(expectedMiles, actualMiles) < limit'` | 0 | 0 (0) | 0 |
| 70 | FloridaTangiblePropertyTax | const+$1 | `flTangibleExemption 2500000 -> 2500100` | 1 | 0 (0) | 1 |
| 71 | FloridaCorporateIncomeTax | rate+0.01 | `flCorporateRate 5500 -> 5510` | 1 | 1 (1) | 0 |
| 72 | BusinessInterestAllowed | const+$1 | `smallBusinessReceipts 3200000000 -> 3200000100` | 0 | 0 (0) | 0 |
| 73 | OwnerEstimatedTaxRequired | const+1 | `estimatedPriorYearShareHighIncome 110000 -> 110010` | 1 | 1 (0) | 0 |
| 74 | AirTicketTax | rate+0.01 | `airTicketRate 7500 -> 7510` | 2 | 2 (2) | 0 |
| 75 | GoldenParachuteTax | rate+0.01 | `goldenParachuteRate 20000 -> 20010` | 1 | 1 (1) | 0 |
| 76 | CoalTax | rate+0.01 | `coalPriceCapRate 4400 -> 4410` | 0 | 0 (0) | 0 |
| 77 | SupplementalWageWithheld | rate+0.01 | `supplementalRate 22000 -> 22010` | 1 | 1 (1) | 0 |
| 78 | VaccineTax | const+1 | `vaccineTaxPerDose 75 -> 76` | 1 | 1 (1) | 0 |

Plants 9 and 40 are equivalent programs (continuous brackets; a floor that no whole cent hits). Plant 64 changes a surtax row that no case uses.

## Question 7: the year check

`python3 tools/lawcheck.py` in a copy; it passes unchanged (0 problems, 12 open findings).

| Plant | Noticed |
|---|---|
| P1 `standardDeductionSingle` = $15,750 (2025) quoted from 26 U.S.C. 63, used for 2026 | **no** |
| P2 2027 branch of `QbiDeduction` uses the statute's $400 for $415 | **no** |
| P3 2027 branch of `AirTicketTax` uses the 2026 segment tax | yes |
| P4 2027 branch of `QbiThreshold` uses the 2026 threshold | yes |
| P5 gasoline 2027 of `FloridaFuelTax` uses the 2026 excise | yes |
| P6 2026 branch of `QbiThreshold` uses the 2027 threshold | yes |

## The freelancer return

`go test ./tax/freelancer` passes. Ten plants in a copy: standard deduction +$1 and +$10, the two self-employment rates, the business deduction rate, a 12% rate, a bracket limit +$1, the business deduction threshold +$1, the Additional Medicare rate: **9 noticed**. Missed: Social Security wage base +$1. The $2 tolerance of `TestSoftware` alone lets a $1 change of the standard deduction through; the blind calculators catch it.

## What held up

- The report reproduces from the cases and the kernel.
- A rate moved by 0.01 point is almost always noticed (16 of 17), and so is a $1 change of an allowance or limit (15 of 17).
- No left-out case that could be run disagrees.
- No theorem example had inputs fitted to the result.
- The three judgments on differing examples follow from the statutes.
- The freelancer comparison with blind calculators and the Tax Table is much stronger than the large count of the main comparison.

## Not checked

- Whether the cases not collected at all (the "Not covered" list of the official examples) would disagree.
- The kernel tests, vectors and theorems against the plants; `bench/differential`.
- The 2027 branches against any outside amount.
- Whether the collectors' statement that they did not read the code is true.
- The Lexifina and SARA cases against their originals. No Lean was run; theorems were read, not rechecked.
- Rule conditions, except those of the Miami-Dade deed rules.

## Answers of the lead

| Point | Answer | Who |
|---|---|---|
| 1. 18,355 rows come from the rule's own source | Accepted. The README leads with 8,213 rows and 55 rules now. The report gets a column for it, and rows of a table that a rule was copied from no longer give the mark "checked against official results" | README done, rest repair J |
| 2. 27 of 75 planted errors are missed | Accepted. The committed report becomes a test: a lost exact match fails the build. Cases at the edges of thresholds and at half cents are added where an outside source has them | repair J |
| 3. $7.69 counted as rounding | Accepted: listed as a difference, with both readings and the law. If the law supports the other reading, the rule changes | repair J |
| 4. Old counts in the README | Accepted. The count was typed by hand. The site build compares it with the report | repair J |
| 5. False reasons for leaving cases out | Accepted: the cases run, and the other reasons are read again | repair J |
| 6. `fuel_official`, `rt89_example` say more than they check | Accepted: titles and notes | repair J |
| 7. Old amounts that stand in a statute | Accepted: indexed amounts in statutes need a line with a year | repair J |
| 8. Sentences on the site and in EVIDENCE.md | Accepted: the reviewer's sentences, with numbers taken from the report | repair J |
| Freelancer return: wage base + $1 not noticed | Accepted: a case at the wage base | freelancer agent |

Accepted 9 of 9. The most important one, that two thirds of the rows test a rule against its own source, was in the lead's own data from the start.
