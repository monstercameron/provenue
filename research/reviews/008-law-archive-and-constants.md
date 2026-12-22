# Review 008 — The law archive and the constants

Reviewed commit `d8ac2f5`. World date of the review: December 22, 2026. Focus: `law/`, `kernel/testdata/params.json` (1,844 constants) and the quotes. The reviewer wrote none of it.

**Draw.** `random.Random(8008).sample(json.load(open("kernel/testdata/params.json")), 60)`, in file order. Then 20 constants chosen because they looked risky. Each was opened at its quote, with the heading, the table and the paragraph around it.

**Result in one paragraph.** No constant of the 80 has a wrong number. Three have a quote or an edition that does not carry the whole use made of them (64, 65 and 75 in the table). Three more rest on a draft or an older edition (25, 41 and 62). The serious problems are around the constants: 18 rules answer without a year although their amounts change on January 1, 2027 and the new amounts are already in the archive; three federal penalty rules do not mention a relief that the archived 2027 guide says is automatic; and the archive holds documents that should not be in a public repository.

## Findings, most serious first

### 1. Eighteen exported rules have amounts that change on January 1, 2027, take no year and do not say "2026". The 2027 amounts are in the archive.

`AGENTS.md` says: "A rule whose amount changes with the year asks for the year, or says for which dates it holds." Review 004, finding 5, was accepted in this sense and named the Social Security base; the application to all rules was left for later. This is the list that remains. "Do not say" means: no year in the description, the arguments or the conditions. A year appears at most in the citation line ("Pub. 15-T (2026)", "Rev. Proc. 2025-32").

- Social Security base $184,500: `SocialSecurityEmployee` (`kernel/federal_gen.go:350`), `SocialSecurityEmployer`, `SelfEmploymentTax`, `SelfEmploymentSocialSecurity`, `ScheduleSeSocialSecurity`, `QuarterSocialSecurityWages`, `MisclassifiedWorkerTax`. The base of 2027, $192,300, is in `law/federal/pubs/fr-2026-21796-ssa-2027.raw.txt` and in `law/federal/pubs/p15.txt:57`. The kernel already has it, as `railroadTier1Base2027`, and `RailroadTier1Employee` asks for the year. The same base is therefore right for a railroad and old for everybody else.
- Withholding: `FederalIncomeTaxWithheld`, `FederalIncomeTaxWithheldOldForm`, `NonresidentAlienAddOn`. The 2027 edition of Pub. 15-T is archived as `law/federal/pubs/p15t.txt`. No rule uses it.
- Income tax amounts of Rev. Proc. 2025-32: `IndividualIncomeTaxWithGains`, `IndividualAlternativeMinimumTax`, `QbiDeduction`, `EarnedIncomeCreditPossible`, `ExcessBusinessLoss`, `Section179Allowed`, `LateReturnPenalty`, `IntentionalInformationReturnPenalty`. The amounts for 2027 are in `law/federal/pubs/rp-26-35.txt`.

Effect. The left amount is what the kernel returned when run for this review; the right amount was computed from the archived 2027 document.

| Case, used for 2027 | Kernel | Law of 2027 | Difference |
|---|---:|---:|---:|
| Employee paid $200,000: Social Security withheld | $11,439.00 | $11,922.60 | $483.60 too little, and the same again for the employer |
| Owner with $250,000 profit: self-employment tax | $29,573.38 | $30,540.58 | $967.20 too little |
| Single, $1,000 a week: withholding per week | $78.08 | $76.77 | $1.31 too much |
| Single, $10,000 a month: withholding per month | $1,464.17 | $1,440.79 | $23.38 too much, about $281 a year |
| Married, $10,000 a month: withholding per month | $836.67 | $825.33 | $11.34 too much |
| Single, taxable income $100,000: income tax | $16,712.00 | $16,541.50 | $170.50 too much |
| Married, taxable income $200,000: income tax | $33,424.00 | $33,083.00 | $341.00 too much |
| Single consultant, $210,000 business income, $240,000 taxable income, no wages: business income deduction | $10,084.20 | $13,999.18 | $3,914.98 of deduction missing |
| Joint return, $600,000 business loss: part not usable this year | $88,000 | $72,000 | $16,000 too much |
| Equipment for $2,640,000: section 179 | $2,560,000 | $2,640,000 | $80,000 of deduction missing; often no tax effect, because bonus depreciation takes the rest |

What limits the damage: the footer of the portal says "Rules for calendar year 2026" (`web/ui/app.go:78`), and the business year and the demo name their year. The Go package, the list of rules and a call that evaluates one rule do not. The first payroll of 2027 is days away.

**Repair.** Give the 18 rules the year input that the railroad rules have, with constants from `p15t.txt`, `p15.txt` and `rp-26-35.txt`. Until then add one condition to each: "The pay date (or tax year) is in 2026". Add a check that fails when a constant comes from a document of one year and the rule has neither a year input nor a condition with a year.

### 2. The federal penalties for late filing, payment and deposit do not mention the automatic relief that has applied since July 2026.

`law/federal/pubs/p15.raw.txt:125–147` (Pub. 15 for 2027): "Beginning July 2026, and starting with 2025 tax year and 2026 quarterly returns and all future tax periods, a new Automatic Exemption from Penalty (AEP) program … automatically provides penalty relief". A taxpayer who filed on time and paid in the three prior years (twelve quarters for quarterly returns) is not charged for failure to file, to pay or to deposit; the exception is a deposit penalty for not paying electronically. `law/federal/pubs/i940-2026.raw.txt:51–65` says the same for Form 940.

`LateReturnPenalty` (`kernel/federal_gen.go:2836`), `LatePaymentPenalty` (`:2876`) and `LateDepositPenalty` (`:1096`) have no condition at all in `kernel/testdata/conditions.json`. For Florida the parallel relief is a condition (`FloridaSalesTaxLatePenalty`, "The state has not reduced the penalty, as it must for a first late return in 12 months"). Neither the research notes nor the proof sources mention the program.

Effect for a business with a clean record: $10,000 tax, three months late, filing and payment. The kernel gives $1,350 + $150 = $1,500; the assessed penalty is $0. A $10,000 payroll deposit 20 days late: kernel $1,000, assessed $0. The demo states as a fact "One day late would already cost …" (`demo/engine/month.go:178`).

The relief is an administrative practice, not a change of sections 6651 and 6656, so the formulas stay right. Not every return qualifies. The text does not say whether Forms 1065 and 1120-S do, which matters for `LatePassThroughReturn`; I could not settle that from the archive.

**Repair.** Add the condition "The IRS has not dropped the penalty under its automatic exemption for three years of filing and paying on time", with the quote from Pub. 15 (2027), and correct the sentence in the demo.

### 3. `law/` contains third-party documents and personal data that no rule needs, and the README says otherwise.

`README.md:113–114` says that the files in `law/` "are government documents". That is not true of all their content. `research/miami-dade.md:96–97` already lists most of these files as dead ends that support no record.

- `law/miami-dade/ordinances/252456.pdf` (273 pages, 13 MB) is a county report on waste-to-energy offers. It contains reports of a private laboratory. On 81 lines of the text version they say: "This report shall not be reproduced, except in full, without the written consent of" the laboratory. The county published them. That does not give this repository a right to copy them. It has nothing to do with a tax.
- `law/miami-dade/ordinances/261748.pdf`, page 12, and `261581.pdf`, page 16, are petitions of private land owners. They show names and handwriting of private signatories, names, seals and commission numbers of two notaries, and in the first the notary's signature. They are street-lighting districts, not business taxes.
- `law/miami-dade/pubs/dor-mpst-newlevy.xlsx` has columns "Contact", "Telephone" and "Address" and one row with a named contact. The sister file `dor-mpst.xlsx` was removed for exactly this reason, but this one stayed. The removed file is still in the public Git history (added and deleted in `601d71c` and `7c9c2ae`).
- `law/miami-dade/pubs/ethics-21-51.pdf` is an ethics opinion on whether two named employees may sit on a board.
- `law/miami-dade/pubs/beacon-council-eight-percent.txt:366–367` has a map with the words "no reproduction for commercial use or sale is permitted", while the README gives no warning about such terms.

I found no Social Security number, no private e-mail address at a consumer provider and no filled-in taxpayer form. Names of officials in public acts are normal and not a finding.

**Repair.** Remove the eleven files that `research/miami-dade.md:96–97` lists as supporting no record (48 MB with their text versions), and the new-levy workbook; keep address and checksum in the manifest as was done for `dor-mpst.xlsx`. Decide whether the history must be cleaned as well. Change the README sentence to: "Files in `law/` were published by governments; some contain material of others, whose rights remain."

### 4. `LateReturnPenalty` uses the minimum for returns due in 2027 for every return.

`lateReturnLeast` is $535. Its quote starts after the decisive words. The sentence begins: "In the case of any return required to be filed in 2027" (`law/federal/pubs/rp-25-32.raw.txt:1062`). The description says "An income tax return more than 60 days late costs at least $535" (`kernel/federal_gen.go:2823–2826`). The return that is late today is the one for 2025, due in 2026, and its minimum is not this one and is not in the archive. For returns due in 2028 it is $555 (`rp-26-35.txt`, section 3.57). The neighbours `LatePassThroughReturn` and `InformationReturnPenalty` do say "due in 2027". `IntentionalInformationReturnPenalty` ($690, $720 for returns due in 2028) has the same gap.

**Repair.** Ask for the year in which the return was due, archive the amount for 2026, and start the quote at "In the case of any return required to be filed in 2027".

### 5. The business tax schedule comes from a document headed "DRAFT REPORT". Nobody is told.

All 65 constants of the county business tax come from `law/miami-dade/pubs/citt-reo-2012-lbt-fees.txt`. Its line 13 says "DRAFT REPORT". The rules call it "Operating Revenue Enhancement study (February 2012)" and "the only complete published schedule that could be opened". The age is disclosed well, and a condition asks the user to confirm the schedule. The word "draft", and that it is an appendix to a transit study rather than a county schedule, are missing from the rule text, the citation and `research/`.

The numbers match the appendix. An ordinary office in the unincorporated area gets $75. I cannot give the size of an error, because no newer schedule is in the archive.

**Repair.** Add "draft report prepared for the county's transportation trust" to the citation and to the condition.

### 6. For Bal Harbour a packet of 2023 is used where the fee schedule for fiscal year 2027 is in the archive and reads differently.

`mdcBalHarbourLateSecond` quotes `balharbour-btr-2023.txt:394`: a second 10% "of the amount of the tax". The schedule for fiscal year 2027 (`balharbour-fees-fy2027.txt:179`) says "10% Of amount due plus the first 10% Penalty imposed". That can mean the same, or 10% of the tax and the first penalty together. On $1,000 of tax, more than 30 days late, the kernel gives $200; the second reading gives $210. The rule already takes the first penalty from the 2027 schedule, so the conflict is one line below a line that was read.

The 2% commission, the 25% fraud penalty and the 1% interest rest on the 2023 packet alone. The schedule for 2027 does not print them.

**Repair.** Cite both, name the conflict in the rule, and add a condition that the commission and interest of 2023 still apply. Village Code s. 18-38 is the missing document.

### 7. No public page says on which day the law was read.

The portal says "calendar year 2026"; the README and the public site give counts of rules and constants but no date of knowledge. All 605 downloads in `law/MANIFEST.tsv` were made on December 22, 2026. The tax code is the release after Public Law 119-162 without 119-155, the regulations are those of December 18, 2026, and the Florida statutes are the 2026 edition. A reader in March 2027 cannot see that rates published in between are missing.

**Repair.** One sentence in the README, the portal footer and the public site, printed from the manifest: "Law as downloaded on December 22, 2026. Later changes are not included."

### 8. Local and Florida rules with an open end.

These amounts are right today. Each can change on a known date, and the text either gives only a beginning or no date.

| Rule | What it says | When it can change |
|---|---|---|
| `MiamiDadeStormwaterFee` | service period "begins on or after October 1, 2025" | each October 1. I found no change for fiscal year 2026-27: item H for that year does not list the order. |
| `FloridaLeaseholdIntangibleTax` | the year is only in the citation | each January. The table is "for the 2026 … Return", at 4.75%. For 2027 a new table is due in January. |
| `MiamiDadeLocalCommunicationsTax` | no date | January 1. The table is headed January 2026. The archived 2026 index lists no newer one. |
| `CountyTouristTaxDealerCredit` | low confidence, no date | the text is from the budget ordinance for 2024-25. The ordinances for 2025-26 and 2026-27 do not reprint the section, so they neither confirm nor change it. |
| `SurfsideResortTax…`, `MiamiBeachResortTax…`, `BalHarbourResortTax…` | no date, except food in Bal Harbour | October 1, with the city budgets |

**Repair.** The same check as in finding 1, with "for dates from … to …" in the condition.

### 9. The petroleum tax constant has a quote for 2026 and is used for 2027.

`petroleumSuperfundRate` quotes "For 2026, the petroleum Superfund tax rate is $0.18 per barrel". A condition of `SuperfundPetroleumTax` admits 2027 and cites Rev. Proc. 2026-35, section 3.49, where the rate is again $0.18, and the oil spill rate $0.00. The amount is right in both years. The proof chain for 2027 runs through a condition and not through a constant, so the check of the numbers does not cover it.

**Repair.** A second constant for 2027 with the quote of section 3.49.

### 10. One constant and three conditions rest on IRS drafts that say "NOT FOR FILING".

`taxTableBelow` ($100,000) and three conditions of `FreelancerReturn` cite `i1040gi-2026-draft.txt` or `f8995-2026-draft.txt`. The amount itself does not need the draft: the final 2026 tax table is in the archive and has the same limit (`i1040tt-2026.raw.txt:1032–1035` and `:1105`). The instructions were still a draft at the same address when fetched again for this review.

**Repair.** Quote the final table for `taxTableBelow`. Put the two drafts on a list to be fetched again when the final forms appear, and say in the freelancer page that part of it follows a draft.

### 11. The manifest hides facts that a later reader needs.

- **The edition is not recorded.** `p15.pdf`, `p15t.pdf` and `p926.pdf` are 2027 editions. `p15b.pdf`, `p515.pdf` and `i941.pdf` are 2026. The file name does not say so, and the address will serve another edition next year.
- **The text that is quoted has no checksum.** The checksums cover the downloads. Most constants quote a `.txt` made from them. I rebuilt the text (see "What held") and found no difference in any quote, but a changed text file would pass `lawcheck`.
- **"BLOCKED" mixes two things:** pages with a bot check, and addresses with nothing behind them, such as instructions for 2026 that the IRS has not published yet.
- **Names mislead.** `irs-corporate-interest-newsroom-q1-2026` is about the fourth quarter of 2026. `p5188x` is Form 7208. `surfside-charter-69A` also holds chapter 70 of the Town Code, which is what the rules cite. `florida/pubs/dr405a.pdf` is Form DR-405 again.
- Fifty rows are repeated downloads of a path that is already there. Twenty-one pairs of files are identical.

**Repair.** Add the columns "edition" and "derived text checksum", and the status "NOT PUBLISHED".

### 12. Documents that a rule needs and that are missing.

| Missing | Used by | Today it rests on |
|---|---|---|
| Miami-Dade Code ch. 8A, or a current schedule | four business tax rules | a draft report of 2012 |
| Miami-Dade Code s. 29-51.4 as in force | `CountyTouristTaxDealerCredit` | a 2024 ordinance. On $10,000 of tax: $120 by this text, $30 by the state rule that a county page is reported to apply |
| Miami Beach Code ch. 102, art. IV | two resort tax rules | a web page and a guide of 2024 |
| Bal Harbour Code ss. 18-29 and 18-38 | six rules | a fee schedule and a packet of 2023 |
| Minimum late-filing penalty for returns due in 2026 | `LateReturnPenalty` | the amount for 2027 |
| Order that adopts the citrus rates | two citrus rules | the "Proposed" column of a budget; already disclosed as a condition |

Most of the code texts are behind a bot check, which must not be bypassed. A request to the clerks by a person is the way.

## The 80 constants

"Right" means: document, edition, table, row, column, unit, taxpayer and period fit the use. A number points to the finding.

### Drawn with seed 8008

| # | Constant | Value | Verdict |
|---:|---|---|---|
| 1 | flAnnualReportLlcLatePrinted | $538.75 | Right. Printed total for checking, used by no rule. |
| 2 | qbiPropertyLimit | 2.5% | Right. |
| 3 | flPropertyDiscountMarch | 0% | Right. |
| 4 | flSalesWeight | 50% | Right. |
| 5 | flIntangibleRate | 2 mills | Right. |
| 6 | flLeaseFactor2026Y30 | 15.8204 | Right row; recomputed at 4.75%. Rule text has no year (8). |
| 7 | flPackageStoreRate0 | .0635 | Right: no mixed drinks, no public notice, no surtax. |
| 8 | flEvergladesFarm2030 | $15 | Right. The rule asks for the notice date. |
| 9 | mdcMill26ChildrensTrust | 0.4638 | Right column. |
| 10 | flOilEscapedRate | 12.5% | Right. |
| 11 | foreignLifeInsuranceRate | 1 cent | Right: life, sickness and accident policies. |
| 12 | cigaretteTubeRate | 6.30 cents | Right. |
| 13 | mdcSurfsideLateSecond | 10% | Right. File name misleads (11). |
| 14 | chemCupricSulfate | 3.74 | Right row. |
| 15 | mdcElectricGoldenBeach | 0.08 | Right: the live row, not the repealed one. |
| 16 | mdcMill26Total2400 | 15.4636 | Right. Check total, used by no rule. |
| 17 | mdcMill25Total1200 | 16.8854 | Right. Check total. |
| 18 | flMixedDrinksDivisor075 | 1.0724 | Right: mixed drinks, with public notice. |
| 19 | understatementEnergyShare | 1% | Right. |
| 20 | planContributionShareYear5 | 25% | Right. |
| 21 | inHohBase2 | $1,770 | Right for 2026. Rule has no year (1). |
| 22 | flEstimatedTaxInstallmentsMonth4 | three | Right. |
| 23 | flPackageStoreDivisor075 | 1.07035 | Right: package goods, with public notice. |
| 24 | mdcNaturalGasFloridaCity | 0.1 | Right. |
| 25 | mdcBalHarbourInterestRate | 1% | Right words, edition of 2023 (6). |
| 26 | flCitrusGrapefruitProcessed | 7.0 | Right row, "Proposed" column. Disclosed. |
| 27 | mdcSurfsideLateFirst | 10% | Right. |
| 28 | mdcMiamiBeachRoomRate | 4% | Right. City web page, code missing (12). |
| 29 | mdcMill25SchoolOperating | 5.4990 | Right for 2025. |
| 30 | boxMfjRate4 | 24% | Right: checkbox table, married. Rule has no year (1). |
| 31 | inMfjFrom4 | $211,400 | Right for 2026 (1). |
| 32 | gainZeroRateMaxMfj | $98,900 | Right for 2026 (1). |
| 33 | mdcHomelessTaxRate | 1% | Right. |
| 34 | flAnnualReportCorporationPrinted | $150.00 | Right. Used by no rule. |
| 35 | mdcNaturalGasGoldenBeach | 0.08 | Right: the live row. |
| 36 | boxHohBase3 | $3,870.00 | Right for 2026 (1). |
| 37 | flBatteryFee | $1.50 | Right. |
| 38 | mdcCommTotalMiamiShores | 6.220% | Right. Check total. |
| 39 | additionalMedicareWithholdFrom | $200,000 | Right. Not indexed. |
| 40 | mdcLbtLateMonthly | 5% | Right. |
| 41 | mdcLbtIntangibleExtraCounty | $7.50 | Right row and column, from a draft of 2012 (5). |
| 42 | gasGuzzlerFrom4 | 19.5 | Right. |
| 43 | mdcMill26City0400 | 6.3018 | Right. |
| 44 | chemPotassiumDichromate | 3.38 | Right. |
| 45 | spiritsNextRate | $13.34 | Right. |
| 46 | flLeaseFactor2026Y70 | 20.2351 | Right; recomputed (8). |
| 47 | flDieselNinthCent2027 | $0.01 | Right. |
| 48 | ozoneImportedProductRate | 1% | Right. The instructions are for 2026; the rule does not say so. |
| 49 | boxSingleBase4 | $8,983.00 | Right for 2026 (1). |
| 50 | flInterestRate2026H2 | 11% | Right half-year. |
| 51 | acaPaymentB | $5,010 | Right for 2026. The rule asks for the year. |
| 52 | flLiquorAllowanceRate | 1.0% | Right. |
| 53 | mdcMill25CityDebt0100 | 0.2536 | Right column. |
| 54 | latePaymentRateInstallmentPlan | 0.25% | Right. Relief not mentioned (2). |
| 55 | fuelLustRate | 0.1 cent | Right until September 30, 2028. |
| 56 | mdcMadeGasOpaLocka | 0.1 | Right. |
| 57 | infoReturnCapSmallByAugust | $698,500 | Right for returns due in 2027. The IRS table prints "August 1, 2026", against its own introduction. |
| 58 | flVendingOtherDivisor100 | 1.0749 | Right column: other items, not food. |
| 59 | flSalesLatePenaltyMinimum | $50 | Right. |
| 60 | flFireShareCommercialAllied | 5% | Right row. The form is for 2025 returns; the rule has no year. |

### Chosen as risky

| # | Constant | Value | Why chosen, and verdict |
|---:|---|---|---|
| 61 | ssWageBase | $184,500 | New base for 2027 exists. Right for 2026; seven rules without a year (1). |
| 62 | taxTableBelow | $100,000 | From a draft. Amount right; a final source is available (10). |
| 63 | interestDaysInYear | 365 | From the 2025 instructions. Right: 2026 and 2027 both have 365 days. |
| 64 | lateReturnLeast | $535 | **Right only for returns due in 2027. Quote cuts off that condition (4).** |
| 65 | petroleumSuperfundRate | $0.18 | **Right in both years; the quote covers only 2026 (9).** |
| 66 | flNonHomesteadCap2027 | 5% | Depends on a vote. Right: `PTO_BUL_26-21.txt:7` records that voters approved it. |
| 67 | flSlotRateBeforeJuly2026 | 35% | Struck-out figure. Right. The quote "34 35 percent" cannot be decided without the note on coding. |
| 68 | flCardroomRateBeforeJuly2026 | 8% | The same. Right. |
| 69 | flSlotLicenceFee | $2 million | The text also has $3 million. Right; a condition asks. |
| 70 | flLakeBeltRate | 5 cents | A second fee of 6 cents stands beside it. Right: that fee expired on July 1, 2018. |
| 71 | flPhosphateRate | $1.61 | Another rate in the same sentence. Right: $1.80 ended in 2022. |
| 72 | flGasIndexResidential2026 | $25.48 | First issue had a mislabelled table. Right: the archived file is the revised one. |
| 73 | flPremiumTaxSalaryCreditRate | 15% | Changed by a 2026 act. Right: the act changes the order of credits from 2027, not the rate. |
| 74 | mdcDealerCreditFirstPercent | three | Two budgets old. Right words; low confidence is disclosed (8, 12). |
| 75 | mdcBalHarbourLateSecond | 10% | **Older edition used; the newer one reads differently (6).** |
| 76 | mdcResortMinimum | $0.50 | One guide for three cities. Right: Bal Harbour item 4(a) and Surfside s. 70-110 say the same. |
| 77 | mdcStormwaterRate | $7.50 | A new budget since. Right: not among the orders revised for 2026-27 (8). |
| 78 | mdcSewerConnectionRate | $5.60 | Changes each October. Right: the order effective October 1, 2026. |
| 79 | flLeaseholdIntangibleRate | 0.5 mill | Quoted from a handbook, not the statute. Right for governmental leaseholds. |
| 80 | customsProcessingLeast2027 | 34.58 | Fiscal, not calendar year. Right; the rule asks for the date of entry. |

## What I tried and what held

- **Checksums.** 100 files drawn with seed 8009: all match. Then all 605 rows with status OK: all match.
- **Text against the download.** I made the text again from the 74 PDF files that constants or conditions quote: every quote is in the new text. For the tax code (from the archived release) and web pages, 1,229 quotes: one did not match by letter, `flNoteCap`, and only because our text replaces a footnote sign by "[note 1]". Quotes from 16 files made from Word files or a workbook were not rebuilt.
- **Fetched again** with a plain request that names neither the project nor a person. Eighteen of 21 addresses answered. Seventeen are identical byte for byte: both drafts, the instructions for Forms 2210, 2290 and 6627, Pubs. 15-T (2026), 505 and 510, Florida statute chapter 212, the Florida Tax Handbook, the state filing fees, the 2026 millage chart, orders 4-87 and 4-110, the Bal Harbour schedule, the citrus budget and bulletin DWC-01. The Miami Beach page differs by two links to social networks. Three pages of the Florida Department of Revenue (interest rates, index of bulletins, communications tax table) refused or were unavailable. I did not try to get around it, so I cannot say whether they have changed.
- **Millage.** For all 76 rows in both years the code, the name and the sum of the columns equal the printed total. No column is shifted.
- **Lease factors.** All 100 equal the present value of $1 a year at 4.75%, to the last printed digit.
- **City utility tax.** All 194 constants match a live row. None uses one of the eight repealed rows.
- **Sunsets in the tax code.** I searched the quoted sections for dates from 2025 on. The oil spill tax ended on December 31, 2025 and is correctly left out. Fuel, air and tire taxes run to September 30, 2028, the heavy vehicle tax to 2029. No rule uses a provision that ended inside 2026 or 2027.
- **Florida 2026 acts.** The notes under all quoted sections and chapter 2026-239 supersede no constant.
- **Rules that do ask for the date, correctly:** health coverage payments, air, arrow and customs fees, Florida fuel tax, interest, gas index, workers' compensation, slot machines and card rooms (July 1, 2026), property tax by roll, the 5% cap from 2027, plan and child care credits, railroad taxes.
- **Short quotes.** 465 constants have a quote with fewer than two words, nearly all rows of tables. The quotes give the row, not the column heading. All that I opened were right. A wrong table with the same numbers would not be noticed: 115 quotes occur more than once in their file. For the tables of single persons and of married persons filing separately, the lower rows are the same, so this is harmless today.

**Limits.** One reader, without Lean. The other 1,764 constants were covered only by the mechanical checks above. I did not read every condition for its law.

## Answers of the lead

Twelve findings: 11 accepted, 1 accepted in part and left open for the owner and other people. None rejected. "Handed over" means that the work is ordered from an agent that already holds the file; it is not done until this table says "merged".

| # | Answer | What was done |
|---:|---|---|
| 1 | Accepted | **Merged in part** (repair C): the business income deduction, its threshold and the health coverage payments ask for the year, the other rules have a condition that names it. Still open: amounts for 2027, and the mechanical check (repair G). The order was: the repair of the federal rules adds a year input or a condition that names the year to each of the 18 rules. A check that compares the year of a source with the inputs and conditions of the rule (`law/PERIODS.tsv`) was already being built; it gets this list as its test. Until both are merged, the portal's footer is the only warning. |
| 2 | Accepted | The sentence in the demo now says "could already cost" and names the relief. The three rules have a condition with the quote of Pub. 15 (2027): **merged** (repair C). Whether the relief covers Forms 1065 and 1120-S is not settled. |
| 3 | Accepted, history open | The eleven dead ends and the workbook with a named contact were removed (23 files with their texts). Their addresses and checksums stay in the manifest with the status REMOVED. The README sentence was changed as proposed. The Beacon Council report stays, because four rules quote it; the README now says that some files contain material of others. **The removed files are still in the public Git history.** Cleaning it means rewriting published commits, whose identifiers the devlog and the reviews cite. That is a decision for the project owner. |
| 4 | Accepted | **Merged** (repair C): the quote starts at "In the case of any return required to be filed in 2027", and the rule says or asks when the return was due. The minimum for returns due in 2026 is still missing (12). |
| 5 | Accepted | **Merged** (repair E): citation and description say that the source is a draft report for the county's transportation trust. |
| 6 | Accepted | **Merged** (repair E): both documents cited, the conflict named in the rule and in `proofs/AMBIGUITIES.md`. The condition for what rests on 2023 alone came with repair F. |
| 7 | Accepted | Done. The README, the footer of the portal and the footer of the public site say on which day the law was downloaded. The portal and the site read the day from the manifest; a build of the site stops when the README says another day. |
| 8 | Accepted | **Merged** (repair F): each date gets a beginning and an end, or says until when it was checked. |
| 9 | Accepted | **Merged** (repair E): a second constant for 2027 with the quote of section 3.49. |
| 10 | Accepted | **Merged** (freelancer v3): the final tax table for `taxTableBelow`; the freelancer page says which part follows a draft. |
| 11 | Accepted in part | `law/TEXTS.tsv` has a checksum for each of the 1,055 text files made from downloads, and `make lawcheck` compares them (`tools/textcheck.py`). It shows that a text was not changed since today, not that it is a true copy. Nine addresses of editions that do not exist yet now have the status NOT PUBLISHED. The edition goes into `law/PERIODS.tsv`. The misleading file names stay: 1,844 constants cite files by name, and a new name would hide the link to the old records. |
| 12 | Open | A person has to ask the clerks for the county and city code texts; an agent must not go around the bot checks. The list is in the table above and goes into the final report. |
