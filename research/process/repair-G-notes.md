# Notes of repair G: the year of a source, official examples, five findings of round 05

2026-12-22. Branch of its own; the lead merges.

## 1. The year of a source

**What was missing.** `tools/lawcheck.py` asks whether a number stands in its quote and the quote in the archived file. Mistake 141 of `bench/update2027/planted` passed: the wage base of 2026 with a true quote of the notice for 2026, in a rule for 2027.

**What is checked now** (`tools/periods.py`, called by `tools/lawcheck.py`; the full rules stand at the top of the file). `law/PERIODS.tsv` says for each archived file from which a constant comes, other than statutes, regulations and codes, from which day to
which day its amounts hold, with the words that say so. The period of the rule is, in this order: the labels of its dated choice, the year in its name, a line of `law/RULE_PERIODS.tsv` with words of the rule, or the calendar year 2026. The period of the rule must lie
inside the period of the document.

**How the period of a rule is found.** The printed rule (`kernel/testdata/rules.sexp`) is followed once for every label of its dated choice, into the rules that it calls as well. A constant that is read only for the label "2027" is used for 2027; a constant that is read for all labels must hold
for all. So the check needs no claim by the author of the rule about the year of a constant. Rejected: the year in the name of the constant as the period of use, because the same author writes the name and the quote. It is only a second check (the name must touch the period of the document).

**Several periods in one document.** A revenue procedure sets amounts for tax years beginning in 2026, but its penalties are for returns due in 2027. A new notice repeats the old amount. So a line can speak for a section, for quotes with certain words, or for one printed amount.

### What it found in the present constants

2,016 uses of dated constants compared. 17 pairs of rule and document contradict each other. None was repaired here: each stands in `law/PERIOD_FINDINGS.tsv` and is printed by every run of `make lawcheck`. A new contradiction fails, and so does a line there that has become untrue.

| Rules | Contradiction | Effect |
|---|---|---|
| `LateReturnPenalty` | $535 is the least penalty for returns **due in 2027** (Rev. Proc. 2025-32, sec. 4.52). The rule does not ask when the return was due and says nothing about it | **$10.00 too much** for an income tax return that was due in 2026 and is over 60 days late: $525 (Instructions for Form 1120, "required to be filed in 2026") |
| `IntentionalInformationReturnPenalty` | the same: $690 is for returns due in 2027 | **$10.00 too much** for each form due in 2026: $680 (Instructions for Form 1120-S, for Schedule K-1) |
| `RailroadTier2` | for the year 2027 it uses the rates of the notice for 2026 | $0: the notice for 2027, which is in the archive and was not used, sets the same 4.9% and 13.1% |
| `PensionContributionCredit` | says "2026 or 2027", limit from the notice for 2026 | $0: the limit for 2027 "remains $110,000" (Notice in IRB 2026-48) |
| `SuperfundPetroleumTax` | says "2026 or 2027", rate from instructions for 2026 | $0: $0.18 for 2027 too (Rev. Proc. 2026-35, sec. 3.49) |
| `FloridaFirePremiumPart` | percentages from the return for 2025 | unknown: the Department may change them, the return for 2026 is not archived |
| `LocalBusinessTax` and three others | a fee table of 2012 | unknown; the rules say so themselves and ask the user to confirm |
| three Bal Harbour rules, `LocalRoomTaxes` and `AllRoomTaxes` | fee schedule of October 2026 to September 2027, used for all of 2026 | none known: an older packet prints the same rates, without a period |
| `HeavyVehicleUseTax` | mileage limits from instructions for July 2026 to June 2027 | $0: IRC 4483(d) sets them without a date |
| `EstimatedTaxAddition` | 365 days from the worksheet for 2025 | $0: no leap day in the period |

`LatePassThroughReturn` and `InformationReturnPenalty` use the same section of the revenue procedure and pass, because their descriptions say "due in 2027".

**What cannot be decided** (235 constants from 12 documents that name no period; `python3 tools/lawcheck.py --periods` lists them): Form 720 and its instructions (Rev. June 2026), Publication 510 (Rev. December 2025), Florida's sales tax booklet GT-300015, the Division of Corporations' fee page, the Department's
pages on employer organizations and on documentary stamps, its utility tax database ("as of 11/24/2026"), the county's dealer credit as printed in an ordinance of 2024, the Bal Harbour packet, and two pages of Miami Beach.

**A misprint of the IRS.** The table of Rev. Proc. 2025-32, sec. 4.57 is for returns due in 2027 but says "on or before August 1, 2026". The rule says August 1 without a year, which is right.

### Rules that say no year (review 008, finding 1)

The first version of this check took 2026 for every rule that names no year, and was silent about it. Review 008 found by reading 18 rules whose amounts change on January 1, 2027 and that do not say so. The check now reports a rule that names no year (in its name, choices, description or conditions)
and uses an amount from a document whose period ends. The list of the review was its test: **all 18 are reported, and 29 more**. They stand in `law/RULES_WITHOUT_YEAR.tsv` with what changes in 2027; a new such rule fails the check, and so does a line that is no longer needed. As repair C gives a rule its year, its line must go.

Of the 29 that the review does not name:

- 9 have amounts that **do** change in 2027: `EmployerPayrollTaxes` (the only year in its text is about the credit reduction), `YearSocialSecurityWithheld`, `YearIncomeTaxWithheld`, `PaycheckTaxesWithheld`, `NetPay`, `FederalIncomeTaxWithheldWholeDollars`, `OwnerTaxableIncome` (standard deduction of a couple $32,200, in 2027 $33,200),
  `Form8995Allowed` and `NetInvestmentIncomeTax` (estates and trusts only, up to $19.00).
- 9 were compared with the documents for 2027 in the archive or with the statute and do not change: supplemental wages, backup withholding, two deposit rules, late payment, three rules with the county's 1% surtax, heavy vehicles.
- 5 rest on the Bal Harbour fee schedule, which ends on September 30, 2027.
- 6 cannot be settled from the archive, because the document for 2027 (or 2026) is not there: gambling, foreign partners, ozone, leasehold factors, inland protection, fire premiums.

The four `LocalBusinessTax` rules are not in this list: they say themselves that their schedule is from 2012 (`stated` in `law/RULE_PERIODS.tsv`).

**Editions that the file name hides** (review 008, finding 11). `law/PERIODS.tsv` now has a line for the texts of `p15.pdf`, `p15t.pdf`, `p15a.pdf` and `p926.pdf` (2027) and of `p15b.pdf`, `p515.pdf` and `i941.pdf` (2026), with the words of the document. `p15a.pdf` was not in the review's list.

### Planted mistakes

`python3 bench/mutation/periods.py` puts twelve mistakes into a disposable copy. The old check misses all twelve. The new one notices eleven: case 141; the same amount quoted from the new notice, which repeats it as "the current base"; a plan fee and a standard deduction of the year
before, quoted from the new document; a millage of 2025 in the tax of 2026; customs fees of two years exchanged inside a rule; a new rule for 2027 that calls the Social Security rule of 2026; case 141 with the table of periods changed to fit; an amount "in 2025" from the guide for 2026; a new rule that says no year; a line of the list that is no longer needed. It misses the twelfth, as expected:
the amount "in 2025" again, with a quote that ends before the words "in 2025".

**Limits.** Statutes are archived in one edition and are not dated here. Which year a plan or a Go caller hands to a rule is not checked. The tables were filled by one reader; the check compares only the years of each day with the words, not the day and month.


## 2. Official worked examples as theorems

Searched: all text files in `law/` for "example", "worksheet" and printed tables with a result; every hit for a tax with a rule was compared with the theorems and with the 318 cases of `bench/external/official-examples/cases.jsonl`. **21 theorems were added**, each titled "Official example: ...". The inputs and results are copied from the documents.
A script looked up all 77 quoted passages in the named files; none is missing. **In all 21 our rule gives the published amount.** Twelve stand next to their rule, nine in the new `proofs/TaxKernel/OfficialExamples.lean`, because the files of their rules were being changed by others.

| Theorem | Source | Published result |
|---|---|---|
| `useTax_official` | Rule 12A-15.0035(5)(d)2., F.A.C. | $225, together $475; $250 |
| `fuel_official` | Florida fuel tax charts for 2026 and 2027 | state amount for 50,000 gallons |
| `localCommunications_official` | Instructions for Form DR-700016, Ex. 1 and 2 | $1,113.09 of tax on $101,190.00 at 1.10% and on $53,004.29 at 2.10% |
| `documents_official` | Form DR-228 | $882.70, $350.00, $2,829.40, $3,750.60 |
| `reemployment_handbook` | RT-800002 | $2,000 taxable |
| `deed_form_official` | Form DR-228, Miami-Dade | $3,214.80 and $2,411.10 |
| `phone_official` | 26 CFR 49.4251-4(e), Ex. 3 | $0.27 |
| `guns_official` | 27 CFR 53.159(k), Ex. 2 to 4 | $3,750, $6,930, $2,805 |
| `substantial_official` | 26 CFR 1.6662-4(b)(6), Ex. 1, and (c)(5), Ex. 3 | an understatement of $8,163 is substantial |
| `procurement_official` | 26 CFR 1.5000C-6, Ex. 3 to 5 | $1,000,000, $30,000, $60,000 |
| `baseIncome_official` | 26 CFR 1.7519-1T(b)(5)(vi) and (d) | $40,000, $137,500, $150,000 |
| `s179_official` | 26 CFR 1.179-3(g)(4) | $6,000 deducted, $4,000 carried over |
| `builtIn_official` | 26 CFR 1.1374-2(e) | $9,600 taxed, $10,400 carried over |
| `passive_official` | 26 CFR 1.1375-1(f), Ex. 1 and 2 | excess net passive income $45,000 and $150 |
| `netInvestment_official` | 26 CFR 1.1411-2(b)(2) | $0 and $760 |
| `bonus_official` | 26 CFR 1.168(k)-2(b)(5)(viii)(E), Ex. 5 | $4,600,000 deducted |
| `gambling_official` | 26 CFR 31.3402(q)-1(f), Ex. 1, 11 to 13 | no tax withheld in three cases, tax withheld in the fourth |
| `deposits_official` | 26 CFR 31.6302-1(d), Ex. 1 to 4 | monthly, semiweekly and next-day depositors |
| `installments_official` | 26 CFR 1.6655-1(j), Ex. 2, and 1.6655-3(e) | four times $17,500; $163,200, $413,100, twice $288,150 |
| `partner_official` | 26 CFR 1.1446-3(e)(4)(i), Ex. 1 | $37, in four parts of $9.25 |
| `planExcise_official` | 26 CFR 54.4971(c)-1(g), Ex. 5(vi) | $8,592 |

### Where a published example and our rule differ

1. **Wine producer's credit.** 27 CFR 24.278(d)(2) (`law/federal/cfr/t27/part24.txt`): a producer of 160,500 gallons gets "a net credit against the tax of $0.81 per gallon for wine or $0.0504 for hard cider". Our rule gives $1.00 (cider 6.2 cents) on the first 30,000 gallons and 90 cents (5.6 cents) on the next 100,000, whatever the producer's size.
   On 100,000 gallons of wine that is $93,000 against $81,000. Judgment: **our rule is right**. IRC 5041(c)(1) as in force has these rates and no reduction above 150,000 gallons; the regulation still describes the credit as it was before.
2. **A single imported rifle.** 27 CFR 53.159(k), Example 1 (`law/federal/cfr/t27/part53.txt`): a rifle worth $20,000, tax $2,200. Our rule gives $0 below 50 firearms a year and $2,200 from 50 on. Judgment: **our rule is right**. IRC 4182(c) frees small makers and importers and is younger than the example. `guns_official` shows both amounts.
3. **Sale of an interest in a conduit entity in Miami-Dade: a gap in scope.** Form DR-228 (`law/florida/pubs/dr228.txt`) and s. 201.02(1)(b), Fla. Stat. tax it at 70 cents per $100 in this county too: $3,750.60 on $535,750, with the surtax of $2,411.10 together $6,161.70. Our county rules (60 cents, together $5,625.90) are for deeds and do not
   mention such a sale. Judgment: **the form is right, and our rules do not cover the case**. Whoever used them for it would pay $535.80 too little. The state rule at 70 cents gives the published amount. No rule was changed.

### Examples that cannot be compared

- Older rates or amounts: 26 CFR 31.3402(q)-1 (20% and 25% on gambling winnings), 1.7519-1T (rates of 1987; its short base year of $77,500 is also outside our rule for twelve months), 1.170A-11 (5% limit), 301.6721-1 (amounts before indexing), 301.6225-1 (40%), 1.1374-4, -6 and -8 (35%), the section 179 examples in Publication 946 (limits of 2025), 1.1.41 and 1.1402(a)-15.
- The result is not printed as text: 27 CFR 19.246 and 26.79a (formula as an image).
- No tax or penalty amount is stated: 26 CFR 44.4401-1, 49.4261-10, 1.6664-3, the remaining examples of 54.4971.
- The gas tax index in Form DR-133: marked "Index price not actual".
- Already used by the comparison or by older theorems: Publications 15, 15-A, 505, 510 and 542, the instructions of Forms 8959 and 940, DR-15N, DR-145, the GT-8000 series.

**Limits.** The search was done by one reader with text searches; an example that uses neither the word nor a table heading can have been missed. An example checks one point of a rule, not the rule.

## 3. The five small findings of theorem round 5

No rule changed; the theorems and their texts did.

| Theorem | Finding | Repair |
|---|---|---|
| `receipt_steps` | said nothing: the step came from the rule's own table, so a wrong tariff would have passed | the size column of the schedule of 2012 is copied into `printedSteps`, by the name of the category, and all 91 categories are compared with it. A contractor's eleventh employee costs $3.00 in a city, not the $4.50 of an office |
| `operator_credits` | the text gave the wrong edge | the two credits differ exactly from $2,500.25 of monthly tax on; this is now proved, not only said |
| `citrus_correct` | said "any other fruit" but covered some combinations | all eight combinations of fruit and use, by box and by weight |
| `truckSale_correct` | the 4% markup was not covered | both cases are proved; $100,000 with the markup costs $12,480 |
| `boxSingle_almost_mono` | "under one cent" is true only before rounding | the text says so, and an example is proved: pay of $4,189.49 has $788.93 withheld, pay of $4,189.50 has $788.92 |

`printedSteps` was copied by the same reader who wrote the theorem. The amounts were read from the archived text with a script; names that the print breaks over two lines were completed by hand. No second person has checked it.

## 4. After the last merge of main

The numbers in section 1 are from before the merges of repairs C, E and F. **Now: 12 open findings, 17 rules that say no year, 0 problems.** What changed:

- **Both findings with an effect are closed.** Repair C added the condition "The return had to be filed in 2027" to `LateReturnPenalty` and `IntentionalInformationReturnPenalty`. The $535 and $690 are right for these returns, and a return due in 2026 is refused.
- **All 18 rules of review 008 now say their year.** Before repair C the check reported each of the 18 (and after repair F the 16 that were left). 30 lines left `law/RULES_WITHOUT_YEAR.tsv` in all; for none of the 17 that remain is a change on January 1, 2027 known. For ozone and fire premiums the document is missing.
- `SuperfundPetroleumTax` uses the rate of each year, and the two rules for Bal Harbour's rooms and food say that they hold for the village's fiscal year 2027. Their three findings are closed.
- Of the 12 open findings, 3 have no effect ($0: pension credit, railroad tax, estimated tax), 1 is a limit that the statute sets without a date ($0: heavy vehicles), 3 have none known (Bal Harbour), and 5 have an unknown effect (fire premiums, four rules with the fee table of 2012).
- The rewritten conditions contain the words "checked through December 22, 2026". The first run took this for the year of the rule. The day on which somebody looked into the archive is no period of a rule, so the check now leaves such words out. Without this, `BalHarbourResortTaxLatePenalty` would have left the list by mistake.
- The check asked for the periods of three files that were new to the constants: `i720.txt` (it says only "Rev. June 2026"), the draft of Publication 560 (2026) and the raw text of Rev. Proc. 2026-35.
- `receipt_steps` was changed on both sides. The merged theorem keeps the comparison with the print and the new inputs: rooms or spaces, and additional employees of dealers in intangible property, which now count from the first.
- `substantial_official` now also uses the reduction for substantial authority in the regulation's first example, because the rule has this input since the merge.
- Plant 11 now uses `BackupWithholding`, because the rule that it used has its year. The result is the same as before: 11 of 12 plants are noticed, and the old check notices none.
