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

### Planted mistakes

`python3 bench/mutation/periods.py` puts ten mistakes, each with a true quote, into a disposable copy. The old check misses all ten. The new one notices nine: case 141; the same amount quoted from the new notice, which repeats it as "the current base"; a plan fee and a standard deduction of the year
before, quoted from the new document; a millage of 2025 in the tax of 2026; customs fees of two years exchanged inside a rule; a new rule for 2027 that calls the Social Security rule of 2026; case 141 with the table of periods changed to fit; an amount "in 2025" from the guide for 2026. It misses the tenth, as expected:
the last amount again, with a quote that ends before the words "in 2025".

**Limits.** Statutes are archived in one edition and are not dated here. Which year a plan or a Go caller hands to a rule is not checked. The tables were filled by one reader; the check compares only the years of each day with the words, not the day and month.

