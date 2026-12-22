<!-- Written by tools/evidence.py. Do not edit. -->
# What stands behind each rule

Not all proved rules are equally well supported. A theorem always gives three things: the printed code computes the rule for every accepted input, nothing overflows, and the rounding is exactly as stated. Whether it says more depends on the shape of the rule. For **rate** and **table** rules it says little more than the rule itself, and the evidence that the rule is the law is the quote, one worked amount and, where there are any, outside results. For **compound** rules a theorem can state something the formula does not show, such as an edge, a bound or an equality with another document.

| Shape | Rules | with a theorem about this rule or at most two others | reached by outside cases | second specification from the law | none of the last two |
|---|---:|---:|---:|---:|---:|
| compound | 231 | 205 | 35 | 18 | 178 |
| table | 83 | 54 | 13 | 2 | 68 |
| rate | 86 | 68 | 11 | 0 | 75 |
| **All** | 400 | 327 | 59 | 20 | 321 |

The shape is read from the printed rule by a script (`tools/evidence.py`). "Second specification" means a program written from the law by an agent of another provider that saw our list of inputs, but neither the rule nor our research (`bench/hard20/`). Because of the inputs these twenty do not count as "independently specified" below.

## The five marks

They are defined in [PROCESS.md](../proofs/PROCESS.md). They are separate facts and not a ladder, and none of them means that a rule is the law.

| Mark | compound | table | rate | All rules |
|---|---:|---:|---:|---:|
| Go matches the rule | 231 | 83 | 86 | 400 of 400 |
| Answer fixed | 226 | 83 | 85 | 394 of 400 |
| Independently specified | 0 | 0 | 0 | 0 of 400 |
| Checked against official results | 27 | 11 | 9 | 47 of 400 |
| Professionally reviewed | 0 | 0 | 0 | 0 of 400 |

- **Go matches the rule**: `make verify` checks it for every rule.
- **Answer fixed**: a theorem in `proofs/Agreement/` says that the rule equals a second definition for every accepted input, and Lean checks that this definition does not reach the rule or its constants. The definitions were written by the agent that had read the rules. So the mark finds a wrong step in a calculation; it does not find a fact that the rule forgot to ask for or a passage that was misread. A rule for which somebody else found such a misreading loses the mark (`proofs/Agreement/Open.lean`).
- **Independently specified**: the second definition comes from an author who saw only the law, and it leaves out none of the exceptions that this author found. 1 more: `SelfEmploymentTax`. The agreement is proved only with exceptions switched off; `explain/status.json` lists them.
- **Checked against official results**: cells of the printed IRS wage bracket tables and worked examples of the authorities (`bench/external/`), collected by an agent that had not seen the rules. The number is how many printed amounts agree; one amount can be enough for the mark. The IRS percentage method tables and the open-source calculators do not count here, because the rule was written from the first and the second are not official.
- **Professionally reviewed**: nobody yet.

**Known doubts.** Blind lists of facts exist for 322 rules. For 18 of them the comparison says that some taxpayer may get a wrong amount and no repair is recorded yet; 15 of these 18 have the mark "answer fixed". The column "open leads" counts them for each rule. They were written quickly and some may be mistaken.

**Not fixed:**

- `FederalIncomeTaxWithheldWholeDollars`: rule and restatement differ from the law as we read it: for [0, 52, 0, 0, 0, 0, 0, 10050] the law gives 10100, the rule 10050. Pub. 15-T rounds the withheld amount to whole dollars, the rule rounds before it adds the extra amount of Form W-4 line 4(c)
- `SelfEmploymentSocialSecurity`: rule and restatement differ from the law as we read it: for [39999, 0] the law gives 0, the rule 4960. IRC 1402(b)(2) leaves out net earnings of less than $400; only SelfEmploymentTax applies this limit
- `SelfEmploymentMedicare`: rule and restatement differ from the law as we read it: for [39999] the law gives 0, the rule 1160. IRC 1402(b)(2) leaves out net earnings of less than $400; only SelfEmploymentTax applies this limit
- `AdditionalMedicareLiability`: rule and restatement differ from the law as we read it: for [30000000, 39999, 0] the law gives 90000, the rule 90360. IRC 1402(b)(2) leaves out net earnings of less than $400, and 1401(b)(2) taxes only self-employment income
- `ScheduleSeSocialSecurity`: the rule differs from the law as we read it: for [39900, 0] the law gives 0, the rule 4900. IRC 1402(b)(2) leaves out net earnings of less than $400; ScheduleSeNetEarnings never passes such an amount on, but this rule accepts it
- `ScheduleSeMedicare`: the rule differs from the law as we read it: for [39900] the law gives 0, the rule 1200. IRC 1402(b)(2) leaves out net earnings of less than $400; ScheduleSeNetEarnings never passes such an amount on, but this rule accepts it

| Rule | Shape | Go matches the rule | Answer fixed | Independently specified | Checked against official results | Professionally reviewed | Open leads | Own theorems | Outside cases | Second specification with our inputs |
|---|---|---|---|---|---|---|---|---:|---:|---|
| `FederalIncomeTaxWithheld` | compound | yes | yes, [`withholding_fixed`](../proofs/Agreement/Federal/Withholding.lean) | no | yes, 4,799 | no | **1 wrong**, 6 gaps | 5 | 5,087 |  |
| `FederalIncomeTaxWithheldWholeDollars` | compound | yes | **no** | no | no | no | **1 wrong**, 7 gaps | 1 | 0 | agrees |
| `FederalIncomeTaxWithheldOldForm` | compound | yes | yes, [`oldForm_fixed`](../proofs/Agreement/Federal/Withholding.lean) | no | yes, 13,147 | no | 5 gaps | 2 | 13,275 |  |
| `SocialSecurityEmployee` | compound | yes | yes, [`ssEmployee_fixed`](../proofs/Agreement/Federal/Payroll.lean) | no | yes, 4 | no | 3 gaps | 4 | 452 |  |
| `SocialSecurityEmployer` | compound | yes | yes, [`ssEmployer_fixed`](../proofs/Agreement/Federal/Payroll.lean) | no | yes, 1 (only in sums with other rules) | no | 2 gaps | 1 | 449 |  |
| `MedicareEmployee` | rate | yes | yes, [`medicareEmployee_fixed`](../proofs/Agreement/Federal/Payroll.lean) | no | yes, 4 | no | 2 gaps | 3 | 452 |  |
| `MedicareEmployer` | rate | yes | yes, [`medicareEmployer_fixed`](../proofs/Agreement/Federal/Payroll.lean) | no | yes, 1 (only in sums with other rules) | no | 1 gaps | 1 | 449 |  |
| `AdditionalMedicareWithheld` | compound | yes | yes, [`additionalMedicare_fixed`](../proofs/Agreement/Federal/Payroll.lean) | no | no | no | 3 gaps | 5 | 1 |  |
| `FutaTax` | compound | yes | yes, [`futa_fixed`](../proofs/Agreement/Federal/Payroll.lean) | no | yes, 1 | no | 4 gaps | 7 | 225 |  |
| `SupplementalWageWithheld` | compound | yes | yes, [`supplemental_fixed`](../proofs/Agreement/Federal/Payroll.lean) | no | yes, 1 | no | 4 gaps | 1 | 1 |  |
| `BackupWithholding` | rate | yes | yes, [`backup_fixed`](../proofs/Agreement/Federal/Payroll.lean) | no | no | no | 5 gaps | 1 | 0 |  |
| `SelfEmploymentNetEarnings` | compound | yes | yes, [`seNet_fixed`](../proofs/Agreement/Federal/Payroll.lean) | no | yes, 2 | no | 3 gaps | 2 | 1,158 |  |
| `SelfEmploymentSocialSecurity` | compound | yes | **no** | no | no | no | **1 wrong**, 2 gaps | 1 | 0 |  |
| `SelfEmploymentMedicare` | rate | yes | **no** | no | no | no | **1 wrong**, 1 gaps | 1 | 0 |  |
| `FederalCorporateIncomeTax` | rate | yes | yes, [`corporate_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | none | 7 | 0 |  |
| `StockRepurchaseExcise` | rate | yes | yes, [`buyback_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 3 gaps | 1 | 0 |  |
| `AccumulatedEarningsTax` | rate | yes | yes, [`accumulated_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 2 gaps | 1 | 0 |  |
| `PersonalHoldingCompanyTax` | rate | yes | yes, [`holding_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 2 gaps | 1 | 0 |  |
| `NetOperatingLossDeduction` | compound | yes | yes, [`nol_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 3 gaps | 1 | 0 |  |
| `BusinessInterestAllowed` | compound | yes | yes, [`interest_fixed`](../proofs/Agreement/Federal/Income.lean) | no | yes, 3 | no | 5 gaps | 1 | 3 |  |
| `CorporateCharitableDeduction` | compound | yes | yes, [`gifts_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 5 gaps | 1 | 0 |  |
| `Section179Allowed` | compound | yes | yes, [`s179_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | **1 wrong**, 4 gaps | 1 | 0 |  |
| `IndividualIncomeTax` | compound | yes | yes, [`individual_fixed`](../proofs/Agreement/Federal/Income.lean) | no | yes, 24 | no | 2 gaps | 3 | 1,784 |  |
| `StandardDeduction` | table | yes | yes, [`standardDeduction_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | **1 wrong**, 4 gaps | 2 | 0 |  |
| `QbiDeductionBelowThreshold` | compound | yes | yes, [`qbi_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 5 gaps | 3 | 0 |  |
| `QbiThreshold` | table | yes | yes, [`qbiThreshold_fixed`](../proofs/Agreement/Federal/Income.lean) | no | yes, 8 (only in sums with other rules) | no | none | 3 | 8 |  |
| `AcaAverageEmployees` | compound | yes | yes, [`aleSize_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 3 gaps | 1 | 0 |  |
| `AcaIsLargeEmployer` | compound | yes | yes, [`aleTest_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | **1 wrong**, 4 gaps | 1 | 0 |  |
| `AcaPaymentNoCoverage` | table | yes | yes, [`acaNoOffer_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 4 gaps | 3 | 0 |  |
| `AcaPaymentInadequateCoverage` | compound | yes | yes, [`acaOffer_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 4 gaps | 1 | 0 |  |
| `LateDepositPenalty` | compound | yes | yes, [`lateDeposit_fixed`](../proofs/Agreement/Federal/Income.lean) | no | no | no | 4 gaps | 1 | 0 |  |
| `FloridaSalesTax` | table | yes | yes, [`salesTax_fixed`](../proofs/Agreement/Florida/Sales.lean) | no | yes, 2 | no | none | 8 | 2 |  |
| `FloridaSalesTaxStatePart` | rate | yes | yes, [`salesTaxState_fixed`](../proofs/Agreement/Florida/Sales.lean) | no | yes, 1 | no | none | 0 | 3 |  |
| `FloridaSalesTaxCountyPart` | compound | yes | yes, [`salesTaxCounty_fixed`](../proofs/Agreement/Florida/Sales.lean) | no | yes, 2 | no | none | 1 | 4 |  |
| `FloridaCollectionAllowance` | rate | yes | yes, [`collectionAllowance_fixed`](../proofs/Agreement/Florida/Sales.lean) | no | no | no | no list | 2 | 0 |  |
| `FloridaApportionmentFraction` | compound | yes | yes, [`apportionment_fixed`](../proofs/Agreement/Florida/Corporate.lean) | no | no | no | none | 3 | 0 | agrees |
| `FloridaCorporateIncomeTax` | compound | yes | yes, [`corporateTax_fixed`](../proofs/Agreement/Florida/Corporate.lean) | no | yes, 1 | no | none | 6 | 1 |  |
| `FloridaReemploymentTax` | compound | yes | yes, [`reemployment_fixed`](../proofs/Agreement/Florida/Employment.lean) | no | yes, 4 | no | none | 5 | 4 |  |
| `FloridaReemploymentTaxNewEmployer` | compound | yes | yes, [`reemploymentNew_fixed`](../proofs/Agreement/Florida/Employment.lean) | no | no | no | none | 2 | 224 |  |
| `FloridaDeedTax` | rate | yes | yes, [`deed_fixed`](../proofs/Agreement/Florida/Documents.lean) | no | yes, 7 | no | none | 3 | 8 |  |
| `FloridaMortgageStampTax` | rate | yes | yes, [`mortgage_fixed`](../proofs/Agreement/Florida/Documents.lean) | no | no | no | none | 3 | 2 |  |
| `FloridaNoteStampTax` | rate | yes | yes, [`note_fixed`](../proofs/Agreement/Florida/Documents.lean) | no | yes, 2 | no | none | 2 | 4 |  |
| `FloridaIntangibleTax` | compound | yes | yes, [`intangible_fixed`](../proofs/Agreement/Florida/Documents.lean) | no | yes, 1 | no | none | 2 | 1 |  |
| `PaycheckTaxesWithheld` | compound | yes | yes, [`withheld_fixed`](../proofs/Agreement/Composite.lean) | no | no | no | **1 wrong**, 8 gaps | 4 | 0 |  |
| `NetPay` | compound | yes | yes, [`netPay_fixed`](../proofs/Agreement/Composite.lean) | no | no | no | **1 wrong**, 6 gaps | 1 | 0 |  |
| `EmployerPayrollTaxes` | compound | yes | yes, [`employerTaxes_fixed`](../proofs/Agreement/Composite.lean) | no | no | no | 7 gaps | 1 | 0 |  |
| `FederalCorporateTaxAfterFlorida` | compound | yes | yes, [`corporateFederal_fixed`](../proofs/Agreement/Composite.lean) | no | no | no | **1 wrong**, 6 gaps | 1 | 0 |  |
| `CorporateIncomeTaxesCombined` | compound | yes | yes, [`corporateBoth_fixed`](../proofs/Agreement/Composite.lean) | no | no | no | **1 wrong**, 7 gaps | 2 | 0 |  |
| `SelfEmploymentTax` | compound | yes | yes, [`seTax_fixed`](../proofs/Agreement/Composite.lean) | partly, [`seTax_agrees`](../proofs/Agreement/Independent/SelfEmployment.lean), 5 exceptions left out | no | no | 4 gaps | 1 | 4,524 |  |
| `OwnerTaxableIncome` | compound | yes | yes, [`ownerTaxable_fixed`](../proofs/Agreement/Composite.lean) | no | no | no | **1 wrong**, 6 gaps | 2 | 4,792 |  |
| `QualifiedBusinessIncome` | rate | yes | yes, [`qbiIncome_fixed`](../proofs/Agreement/Composite.lean) | no | no | no | **1 wrong**, 4 gaps | 1 | 3,816 |  |
| `FloridaTangibleTaxableValue` | rate | yes | yes, [`tangibleTaxable_fixed`](../proofs/Agreement/Composite.lean) | no | no | no | 3 gaps | 2 | 0 |  |
| `AdditionalMedicareLiability` | compound | yes | **no** | no | yes, 1 | no | 1 gaps | 2 | 1,169 |  |
| `NetInvestmentIncomeTax` | compound | yes | yes, [`netInvestment_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 2 gaps | 1 | 0 |  |
| `IndividualIncomeTaxWithGains` | compound | yes | yes, [`withGains_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 2 gaps | 5 | 0 | agrees |
| `IndividualAlternativeMinimumTax` | compound | yes | yes, [`individualAmt_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 2 gaps | 2 | 0 | agrees; our input label was ambiguous and is fixed |
| `QbiDeduction` | compound | yes | yes, [`qbiFull_fixed`](../proofs/Agreement/Federal/Business.lean) | no | yes, 8 (only in sums with other rules) | no | 6 gaps | 6 | 3,824 |  |
| `BuiltInGainTaxed` | compound | yes | yes, [`builtInRecognized_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 3 gaps | 2 | 0 |  |
| `BuiltInGainCarriedForward` | compound | yes | yes, [`builtInCarry_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | **1 wrong**, 3 gaps | 1 | 0 |  |
| `BuiltInGainsTax` | compound | yes | yes, [`builtInTax_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 4 gaps | 1 | 0 |  |
| `ExcessNetPassiveIncome` | compound | yes | yes, [`excessPassive_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 2 gaps | 2 | 0 |  |
| `ExcessPassiveIncomeTax` | compound | yes | yes, [`passiveTax_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 3 gaps | 1 | 0 |  |
| `MeetsCorporateAmtIncomeTest` | compound | yes | yes, [`camtTest_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 3 gaps | 1 | 0 |  |
| `CorporateAlternativeMinimumTax` | compound | yes | yes, [`camt_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 2 gaps | 2 | 0 |  |
| `OwesBaseErosionTax` | compound | yes | yes, [`beatTest_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 3 gaps | 1 | 0 |  |
| `BaseErosionTax` | compound | yes | yes, [`beat_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 2 gaps | 2 | 0 | agrees up to one cent of rounding |
| `BonusDepreciation` | rate | yes | yes, [`bonus_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | no list | 1 | 0 |  |
| `ExcessBusinessLoss` | table | yes | yes, [`excessLoss_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 2 gaps | 1 | 0 |  |
| `UnrelatedBusinessIncomeTax` | compound | yes | yes, [`ubit_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 2 gaps | 2 | 0 |  |
| `TipCredit` | compound | yes | yes, [`tipCredit_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | no list | 2 | 0 |  |
| `HealthPlanResearchFee` | table | yes | yes, [`planFee_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 4 gaps | 1 | 0 |  |
| `MisclassifiedWorkerTax` | compound | yes | yes, [`misclassified_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | **1 wrong**, 2 gaps | 1 | 0 | agrees |
| `NonresidentAlienAddOn` | compound | yes | yes, [`alienAddOn_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 4 gaps | 3 | 0 |  |
| `GamblingWinningsWithheld` | compound | yes | yes, [`gambling_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | no list | 3 | 0 |  |
| `FutaCreditAdjustment` | compound | yes | yes, [`futaAdjust_fixed`](../proofs/Agreement/Federal/Business.lean) | no | yes, 1 | no | 4 gaps | 2 | 1 |  |
| `FutaTaxForYear` | compound | yes | yes, [`futaYear_fixed`](../proofs/Agreement/Federal/Business.lean) | no | yes, 1 | no | 2 gaps | 1 | 1 |  |
| `FarmWagesTaxable` | compound | yes | yes, [`farmTest_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | **1 wrong**, 2 gaps | 1 | 0 |  |
| `IsSemiweeklyDepositor` | compound | yes | yes, [`semiweekly_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 3 gaps | 1 | 0 |  |
| `IsNextDayDepositDue` | compound | yes | yes, [`nextDay_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 1 gaps | 1 | 0 |  |
| `MayPayWithForm941` | compound | yes | yes, [`withReturn_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 1 gaps | 1 | 0 |  |
| `DepositShortfallAllowed` | rate | yes | yes, [`shortfall_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 2 gaps | 1 | 0 |  |
| `ForeignPersonWithholding` | table | yes | yes, [`fdap_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | no list | 1 | 0 |  |
| `ForeignSellerWithholding` | compound | yes | yes, [`firpta_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | 4 gaps | 1 | 0 |  |
| `ForeignPartnerWithholding` | table | yes | yes, [`partner_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | no list | 1 | 0 |  |
| `PartnershipInterestSaleWithholding` | rate | yes | yes, [`interestSale_fixed`](../proofs/Agreement/Federal/Business.lean) | no | no | no | no list | 1 | 0 |  |
| `WholeDollars` | rate | yes | yes, [`lineWhole_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `ScheduleSeNetEarnings` | compound | yes | yes, [`lineSeNet_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 0 | 0 |  |
| `ScheduleSeSocialSecurity` | compound | yes | **no** | no | no | no | no list | 0 | 0 |  |
| `ScheduleSeMedicare` | compound | yes | **no** | no | no | no | no list | 0 | 0 |  |
| `ScheduleSeDeduction` | rate | yes | yes, [`lineSeHalf_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 0 | 0 |  |
| `Form8959SelfEmployment` | compound | yes | yes, [`lineAddMed_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `SepDeductionLimit` | compound | yes | yes, [`lineSepLimit_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `Form7206Deduction` | compound | yes | yes, [`lineHealth_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `Form8995BusinessIncome` | compound | yes | yes, [`lineQbiIncome_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `Form8995TwentyPercent` | compound | yes | yes, [`lineTwenty_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `Form8995Minimum` | compound | yes | yes, [`lineQbiMin_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `Form8995Allowed` | compound | yes | yes, [`lineQbiSimple_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `EarnedIncomeCreditPossible` | compound | yes | yes, [`lineEic_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `Form1040Tax` | compound | yes | yes, [`lineTax_fixed`](../proofs/Agreement/Federal/Return.lean) | no | no | no | no list | 1 | 0 |  |
| `LateReturnPenalty` | compound | yes | yes, [`lateReturn_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | no | no | 3 gaps | 4 | 0 | agrees |
| `LatePaymentPenalty` | compound | yes | yes, [`latePayment_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | no | no | 3 gaps | 3 | 0 |  |
| `CorporateEstimatedInstallment` | compound | yes | yes, [`corpInstallment_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | yes, 1 | no | 3 gaps | 3 | 1 |  |
| `OwnerEstimatedTaxRequired` | compound | yes | yes, [`ownerAnnual_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | yes, 1 | no | **1 wrong**, 1 gaps | 4 | 1 |  |
| `OwnerEstimatedInstallment` | compound | yes | yes, [`ownerInstallment_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | no | no | 2 gaps | 2 | 0 |  |
| `IrsInterestRate` | compound | yes | yes, [`irsRate_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | no | no | 1 gaps | 1 | 0 |  |
| `EstimatedTaxAddition` | compound | yes | yes, [`estAddition_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | no | no | no list | 2 | 0 |  |
| `LatePassThroughReturn` | table | yes | yes, [`passThroughLate_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | no | no | 2 gaps | 1 | 0 |  |
| `InformationReturnPenalty` | compound | yes | yes, [`infoReturns_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | no | no | **1 wrong**, 3 gaps | 2 | 0 |  |
| `IntentionalInformationReturnPenalty` | rate | yes | yes, [`infoIntentional_fixed`](../proofs/Agreement/Federal/Penalties.lean) | no | no | no | 1 gaps | 1 | 0 |  |
| `TrustFundRecoveryPenalty` | table | yes | yes, [`trustFund_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 0 | 0 |  |
| `AccuracyOrFraudPenalty` | compound | yes | yes, [`accuracy_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 2 | 0 |  |
| `IsSubstantialUnderstatement` | compound | yes | yes, [`substantial_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 3 | 0 |  |
| `BadCheckPenalty` | compound | yes | yes, [`badCheck_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `ExcessiveRefundClaimPenalty` | rate | yes | yes, [`excessRefund_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 0 | 0 |  |
| `ProhibitedTransactionTax` | compound | yes | yes, [`prohibited_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | no list | 1 | 0 |  |
| `RetirementPlanExciseTax` | table | yes | yes, [`planExcise_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `ExcessParachutePayment` | compound | yes | yes, [`parachute_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 3 | 0 |  |
| `GoldenParachuteTax` | compound | yes | yes, [`golden_fixed`](../proofs/Agreement/Federal/Special.lean) | no | yes, 1 | no | none | 3 | 1 |  |
| `FoundationInvestmentIncomeTax` | rate | yes | yes, [`foundation_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 0 | 0 |  |
| `SelfDealingTax` | compound | yes | yes, [`selfDeal_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `SelfDealingManagerTax` | compound | yes | yes, [`selfDealManager_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | no list | 1 | 0 |  |
| `ExcessBenefitTax` | table | yes | yes, [`excessBenefit_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 0 | 0 |  |
| `ExcessBenefitManagerTax` | table | yes | yes, [`excessBenefitManager_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `ExemptOrganizationExecutivePayTax` | compound | yes | yes, [`execPay_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `UniversityEndowmentTax` | compound | yes | yes, [`endowment_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | no list | 2 | 0 |  |
| `ExemptOrganizationExciseTax` | table | yes | yes, [`exemptExcise_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `InsiderStockCompensationTax` | rate | yes | yes, [`insider_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 0 | 0 |  |
| `StructuredSettlementFactoringTax` | table | yes | yes, [`factoring_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `CobraFailureTax` | compound | yes | yes, [`cobra_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 2 | 0 |  |
| `HealthPlanFailureTax` | compound | yes | yes, [`planFailure_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 3 | 0 |  |
| `HealthPlanFailureYearLimit` | compound | yes | yes, [`failureCap_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 2 | 0 |  |
| `NonconformingHealthPlanTax` | rate | yes | yes, [`nonconform_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | no list | 0 | 0 |  |
| `PensionDistributionWithheld` | compound | yes | yes, [`pension_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 2 | 0 |  |
| `RailroadTier1Employee` | compound | yes | yes, [`rail1Employee_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `RailroadTier1Employer` | compound | yes | yes, [`rail1Employer_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `RailroadTier2` | compound | yes | yes, [`rail2_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `HouseholdWagesTaxable` | compound | yes | yes, [`houseWages_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 0 | 0 |  |
| `HouseholdOwesFuta` | compound | yes | yes, [`houseFuta_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 0 | 0 |  |
| `SmallInsuranceCompanyTax` | compound | yes | yes, [`smallInsurer_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `ImputedUnderpayment` | compound | yes | yes, [`imputed_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `NetBaseYearIncome` | compound | yes | yes, [`baseIncome_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `FiscalYearRequiredPayment` | compound | yes | yes, [`electPay_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | no list | 2 | 0 |  |
| `DividendEquivalentAmount` | compound | yes | yes, [`branchAmount_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | no list | 2 | 0 |  |
| `BranchProfitsTax` | compound | yes | yes, [`branch_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `ForeignTransportationIncomeTax` | rate | yes | yes, [`shipping_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 0 | 0 |  |
| `ReitDistributionTax` | compound | yes | yes, [`reit_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 2 | 0 |  |
| `FundDistributionTax` | compound | yes | yes, [`fund_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 2 | 0 |  |
| `ImportedSubstanceFallbackTax` | rate | yes | yes, [`importedSubstance_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | no list | 0 | 0 |  |
| `ForeignProcurementTax` | rate | yes | yes, [`procurement_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 0 | 0 |  |
| `MerchandiseProcessingFee` | compound | yes | yes, [`mpf_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 3 | 0 |  |
| `InformalEntryFee` | compound | yes | yes, [`informal_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 2 | 0 |  |
| `SmallEmployerHealthCredit` | compound | yes | yes, [`healthCredit_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 3 | 0 | agrees |
| `PensionStartupCredit` | compound | yes | yes, [`startupCredit_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `PensionContributionCredit` | compound | yes | yes, [`contributionCredit_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `PaidLeaveCredit` | compound | yes | yes, [`leaveCredit_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 2 | 0 |  |
| `ChildCareCredit` | compound | yes | yes, [`careCredit_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `MilitaryDifferentialPayCredit` | rate | yes | yes, [`dutyCredit_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `ResearchCredit` | compound | yes | yes, [`research_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `ResearchCreditSimplified` | compound | yes | yes, [`researchSimple_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 2 | 0 |  |
| `CharitableDeductionAfterFloor` | compound | yes | yes, [`giftAfterFloor_fixed`](../proofs/Agreement/Federal/Special.lean) | no | no | no | none | 1 | 0 |  |
| `HighwayFuelTax` | table | yes | yes, [`highwayFuel_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | no list | 0 | 0 |  |
| `AviationFuelTax` | table | yes | yes, [`aviationFuel_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `AlternativeFuelEquivalents` | table | yes | yes, [`equivalents_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | yes, 1 (only in sums with other rules) | no | none | 2 | 1 |  |
| `AlternativeFuelTax` | compound | yes | yes, [`alternativeFuel_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | yes, 1 (only in sums with other rules) | no | none | 1 | 1 |  |
| `InlandWaterwayFuelTax` | table | yes | yes, [`waterway_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 0 | 0 |  |
| `HeavyVehicleAnnualTax` | compound | yes | yes, [`heavyAnnual_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 3 | 0 |  |
| `HeavyVehicleUseTax` | compound | yes | yes, [`heavyUse_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | yes, 3 | no | none | 4 | 3 |  |
| `HeavyTruckRetailTax` | compound | yes | yes, [`truckSale_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 2 | 0 |  |
| `HeavyTruckPartsTax` | compound | yes | yes, [`truckParts_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | yes, 1 | no | none | 1 | 1 |  |
| `HighwayTireTax` | compound | yes | yes, [`tires_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `GasGuzzlerTax` | compound | yes | yes, [`guzzler_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 | agrees |
| `AirTicketTax` | compound | yes | yes, [`airTicket_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | yes, 2 | no | none | 3 | 2 |  |
| `InternationalAirTax` | compound | yes | yes, [`airInternational_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `AirCargoTax` | rate | yes | yes, [`airCargo_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 0 | 0 |  |
| `LocalTelephoneTax` | rate | yes | yes, [`phone_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 0 | 0 |  |
| `IndoorTanningTax` | rate | yes | yes, [`tanning_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `IndoorTanningTaxIncluded` | compound | yes | yes, [`tanningIncluded_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `CoalTax` | table | yes | yes, [`coal_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | yes, 1 | no | none | 2 | 1 |  |
| `VaccineTax` | rate | yes | yes, [`vaccine_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | yes, 1 | no | none | 1 | 1 |  |
| `SuperfundPetroleumTax` | compound | yes | yes, [`petroleum_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `SuperfundChemicalTax` | compound | yes | yes, [`chemicals_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 2 | 0 |  |
| `OzoneChemicalTax` | compound | yes | yes, [`ozone_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 2 | 0 |  |
| `OzoneImportedProductTax` | rate | yes | yes, [`ozoneProduct_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 0 | 0 |  |
| `SportFishingArcheryTax` | table | yes | yes, [`sport_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 0 | 0 |  |
| `FishingRodTax` | compound | yes | yes, [`rod_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `ArrowShaftTax` | table | yes | yes, [`arrowShaft_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `FirearmsAmmunitionTax` | compound | yes | yes, [`guns_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `NfaTransferMakingTax` | table | yes | yes, [`nfa_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 0 | 0 |  |
| `NfaOccupationalTax` | table | yes | yes, [`nfaYear_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 0 | 0 |  |
| `ShipPassengerTax` | rate | yes | yes, [`ship_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 3 | 0 |  |
| `HarborMaintenanceTax` | rate | yes | yes, [`harbor_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 0 | 0 |  |
| `ForeignInsuranceTax` | table | yes | yes, [`foreignInsurance_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `UnregisteredObligationTax` | rate | yes | yes, [`bearer_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `RemittanceTransferTax` | table | yes | yes, [`remittance_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `WageringTax` | table | yes | yes, [`wager_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 0 | 0 |  |
| `WageringOccupationalTax` | compound | yes | yes, [`betting_fixed`](../proofs/Agreement/Federal/Excise.lean) | no | no | no | none | 1 | 0 |  |
| `DistilledSpiritsTax` | compound | yes | yes, [`spirits_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | no list | 3 | 0 |  |
| `WineTax` | table | yes | yes, [`wine_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | none | 2 | 0 |  |
| `WineProducerCredit` | compound | yes | yes, [`wineCredit_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | no list | 2 | 0 | agrees once it rounds the gallons as the statute says |
| `WineTaxAfterCredit` | compound | yes | yes, [`wineAfter_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | no list | 2 | 0 |  |
| `BeerTax` | compound | yes | yes, [`beer_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | none | 3 | 0 | agrees |
| `SmallCigarCigaretteTax` | compound | yes | yes, [`sticks_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | none | 2 | 0 |  |
| `LargeCigarTax` | compound | yes | yes, [`cigars_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | none | 1 | 0 |  |
| `CigarettePaperTubeTax` | compound | yes | yes, [`papers_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | none | 2 | 0 |  |
| `TobaccoByWeightTax` | table | yes | yes, [`tobaccoWeight_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | none | 0 | 0 |  |
| `TobaccoOccupationalTax` | table | yes | yes, [`tobaccoYear_fixed`](../proofs/Agreement/Federal/Alcohol.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaUseTax` | compound | yes | yes, [`useTax_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | yes, 2 | no | none | 1 | 2 |  |
| `FloridaServiceAndRentalTax` | table | yes | yes, [`serviceTax_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 2 | 1 |  |
| `FloridaCashTotal` | rate | yes | yes, [`cashTotal_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 5 | 0 |  |
| `FloridaCashChange` | compound | yes | yes, [`cashChange_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | no list | 2 | 0 |  |
| `FloridaSalesTaxLatePenalty` | rate | yes | yes, [`salesLate_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaUndisclosedSalesTaxPenalty` | rate | yes | yes, [`salesHidden_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaAmusementMachineTax` | table | yes | yes, [`amusement_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | yes, 3 | no | none | 0 | 4 |  |
| `FloridaVendingFoodTax` | table | yes | yes, [`vendingFood_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | yes, 2 | no | none | 1 | 2 |  |
| `FloridaVendingOtherTax` | table | yes | yes, [`vendingOther_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | no list | 1 | 0 |  |
| `FloridaConcessionStandTax` | table | yes | yes, [`concession_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | yes, 2 | no | none | 0 | 2 |  |
| `FloridaPackageStoreTaxIncluded` | table | yes | yes, [`packageIncluded_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | yes, 3 | no | none | 0 | 3 |  |
| `FloridaMixedDrinksTaxIncluded` | table | yes | yes, [`mixedIncluded_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | yes, 3 | no | none | 0 | 3 |  |
| `FloridaPackageStoreTax` | table | yes | yes, [`packageTax_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | yes, 2 | no | none | 0 | 2 |  |
| `FloridaMixedDrinksTax` | table | yes | yes, [`mixedTax_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | yes, 1 | no | none | 0 | 1 |  |
| `FloridaCommercialElectricityTax` | table | yes | yes, [`electricity_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 2 | 1 |  |
| `FloridaNewMobileHomeTax` | compound | yes | yes, [`mobileHome_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 1 | 2 |  |
| `FloridaBoatTax` | compound | yes | yes, [`boatTax_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 2 | 2 |  |
| `FloridaCommercialRentTax` | table | yes | yes, [`commercialRent_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaRemoteSellerMustRegister` | compound | yes | yes, [`remoteSeller_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaRentalCarSurcharge` | compound | yes | yes, [`carSurcharge_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 4 | 0 |  |
| `FloridaNewTireFee` | rate | yes | yes, [`tires_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 3 | 0 |  |
| `FloridaBatteryFee` | rate | yes | yes, [`batteries_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaPrepaidWirelessFee` | rate | yes | yes, [`wireless_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 3 | 0 |  |
| `FloridaDryCleaningTax` | rate | yes | yes, [`dryCleaning_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | no list | 0 | 0 |  |
| `FloridaLeaseholdValue` | compound | yes | yes, [`leaseholdValue_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaLeaseholdIntangibleTax` | compound | yes | yes, [`leaseholdTax_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaLeaseholdTaxPayment` | table | yes | yes, [`leaseholdPayment_fixed`](../proofs/Agreement/Florida/SalesMore.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCommunicationsTax` | table | yes | yes, [`communications_fixed`](../proofs/Agreement/Florida/Utilities.lean) | no | no | no | no list | 4 | 0 |  |
| `FloridaLocalCommunicationsTax` | rate | yes | yes, [`localCommunications_fixed`](../proofs/Agreement/Florida/Utilities.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaGrossReceiptsTax` | rate | yes | yes, [`grossReceipts_fixed`](../proofs/Agreement/Florida/Utilities.lean) | no | no | no | no list | 2 | 0 |  |
| `FloridaGasIndexTax` | compound | yes | yes, [`gasIndex_fixed`](../proofs/Agreement/Florida/Utilities.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaFuelTax` | table | yes | yes, [`fuel_fixed`](../proofs/Agreement/Florida/Utilities.lean) | no | no | no | none | 2 | 0 | agrees |
| `FloridaSurplusLinesTax` | rate | yes | yes, [`surplusLines_fixed`](../proofs/Agreement/Florida/Utilities.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaSurplusLinesServiceFee` | rate | yes | yes, [`surplusFee_fixed`](../proofs/Agreement/Florida/Utilities.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaDailyInterestFactor` | rate | yes | yes, [`interestFactor_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaInterest` | compound | yes | yes, [`interest_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 4 | 0 |  |
| `FloridaCollectionFee` | rate | yes | yes, [`collectionFee_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCorporateInstallment` | compound | yes | yes, [`installment_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | no list | 2 | 0 |  |
| `FloridaCorporateUnderpayment` | table | yes | yes, [`underpayment_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaEstimatedTaxPenalty` | compound | yes | yes, [`estimatePenalty_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaEstimatedTaxInterest` | compound | yes | yes, [`estimateInterest_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCorporateLatePenaltyOnTax` | rate | yes | yes, [`corpLateTax_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCorporateLatePenalty` | compound | yes | yes, [`corpLate_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaReemploymentLatePenalty` | rate | yes | yes, [`rtLate_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaLeasedWorkerReemploymentTax` | compound | yes | yes, [`leased_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaStampTaxLatePenalty` | compound | yes | yes, [`stampLate_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaGrossReceiptsLatePenalty` | compound | yes | yes, [`grossLate_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaPropertyLevy` | rate | yes | yes, [`levy_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | no list | 4 | 0 |  |
| `FloridaNonHomesteadAssessedValue` | compound | yes | yes, [`nonHomestead_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 3 | 0 |  |
| `FloridaTangiblePropertyTax` | compound | yes | yes, [`tppTax_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 2 |  |
| `FloridaTangibleNoReturnPenalty` | rate | yes | yes, [`tppNoReturn_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaTangibleLatePenalty` | rate | yes | yes, [`tppLate_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaTangibleOmittedPenalty` | rate | yes | yes, [`tppOmitted_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | no list | 0 | 0 |  |
| `FloridaPropertyDiscountRate` | compound | yes | yes, [`discountRate_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 3 | 0 |  |
| `FloridaPropertyTaxPayment` | compound | yes | yes, [`discounted_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 3 | 0 |  |
| `FloridaPropertyInstallment` | compound | yes | yes, [`plan_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 2 | 0 | agrees |
| `FloridaPropertyDelinquencyInterest` | compound | yes | yes, [`delinquency_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 1 | 0 | agrees |
| `FloridaAnnualReportFee` | compound | yes | yes, [`annualReport_fixed`](../proofs/Agreement/Florida/Filing.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaPollutantsTax` | table | yes | yes, [`pollutants_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 3 | 0 |  |
| `FloridaWaterQualityTax` | compound | yes | yes, [`waterQuality_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 3 | 0 |  |
| `FloridaInlandProtectionTax` | compound | yes | yes, [`inland_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaPerchloroethyleneTax` | rate | yes | yes, [`perchloroethylene_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaOilTax` | table | yes | yes, [`oilValue_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaTieredOilTax` | compound | yes | yes, [`tieredOil_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | yes, 1 | no | none | 3 | 1 |  |
| `FloridaGasProductionTax` | table | yes | yes, [`gasProduction_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaSulfurProductionTax` | table | yes | yes, [`sulfurProduction_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaSolidMineralsTax` | rate | yes | yes, [`solidMinerals_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaMineralTonnageTax` | table | yes | yes, [`mineralTons_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `MiamiDadeLakeBeltFee` | rate | yes | yes, [`lakeBelt_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaEvergladesFarmTax` | table | yes | yes, [`evergladesFarm_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaBasinFarmTax` | rate | yes | yes, [`basinFarm_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCitrusAssessment` | compound | yes | yes, [`citrus_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | no list | 1 | 0 |  |
| `FloridaCitrusAssessmentByWeight` | compound | yes | yes, [`citrusWeight_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaInsurancePremiumTax` | table | yes | yes, [`premiumTax_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 2 | 0 |  |
| `FloridaInsurerSalaryCredit` | compound | yes | yes, [`salaryCredit_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaPremiumTaxAfterCredits` | compound | yes | yes, [`premiumNet_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaFirePremiumPart` | table | yes | yes, [`firePart_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | no list | 1 | 0 |  |
| `FloridaFireMarshalAssessment` | rate | yes | yes, [`fireMarshal_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCommercialFireSurcharge` | rate | yes | yes, [`fireCommercial_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaFirefighterPremiumTax` | compound | yes | yes, [`cityFireTax_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaPolicePremiumTax` | compound | yes | yes, [`cityPoliceTax_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCompAdministrationAssessment` | table | yes | yes, [`compAdministration_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaSpecialDisabilityAssessment` | table | yes | yes, [`compDisability_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCigaretteTax` | compound | yes | yes, [`cigarettes_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 3 | 0 |  |
| `FloridaCigaretteStampDiscount` | rate | yes | yes, [`stampDiscount_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaTobaccoProductsTax` | rate | yes | yes, [`tobaccoProducts_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | no list | 1 | 0 |  |
| `FloridaBeverageTax` | compound | yes | yes, [`beverages_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 2 | 0 | agrees |
| `FloridaBeerContainerTax` | rate | yes | yes, [`beerContainer_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | no list | 1 | 0 |  |
| `FloridaBeerMetricContainerTax` | compound | yes | yes, [`beerMetric_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaDistributorAllowance` | table | yes | yes, [`distributorAllowance_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaBreakageDeduction` | table | yes | yes, [`breakage_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaSlotMachineTax` | table | yes | yes, [`slotTax_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaSlotMachineYearlyFees` | table | yes | yes, [`slotFees_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaSlotShortfallShare` | rate | yes | yes, [`slotShare_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCardroomTax` | table | yes | yes, [`cardroomTax_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCardroomAdmissionTax` | compound | yes | yes, [`cardroomAdmission_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaCardroomTableFee` | rate | yes | yes, [`cardroomTables_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaVehicleWarrantyFee` | rate | yes | yes, [`vehicleWarranty_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | no list | 1 | 0 |  |
| `FloridaDealerPlateTax` | rate | yes | yes, [`dealerPlates_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaFractionalAircraftTax` | compound | yes | yes, [`fractionalAircraft_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaAsphaltTax` | compound | yes | yes, [`asphalt_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 | agrees |
| `FloridaCommunicationsAllowance` | table | yes | yes, [`dealerAllowance_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `FloridaStorageTankFee` | compound | yes | yes, [`storageTanks_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `MiamiParkingSurcharge` | rate | yes | yes, [`miamiParking_fixed`](../proofs/Agreement/Florida/Industry.lean) | no | no | no | none | 1 | 0 |  |
| `PropertyLevy` | rate | yes | yes, [`levy_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | yes, 51, **1 differs** | no | none | 3 | 53 |  |
| `CityMillage2026` | table | yes | yes, [`city26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `CityDebtMillage2026` | table | yes | yes, [`cityDebt26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | no list | 0 | 0 |  |
| `DistrictMillage2026` | table | yes | yes, [`district26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `FireRescueMillage2026` | table | yes | yes, [`fire26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `LibraryMillage2026` | table | yes | yes, [`library26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `PropertyTaxCity2026` | compound | yes | yes, [`cityTax26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `PropertyTaxSchools2026` | compound | yes | yes, [`schoolTax26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `PropertyTaxRegional2026` | compound | yes | yes, [`regionalTax26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `PropertyTaxCounty2026` | compound | yes | yes, [`countyTax26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `PropertyTaxBill2026` | compound | yes | yes, [`bill26_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `CityMillage2025` | table | yes | yes, [`city25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `CityDebtMillage2025` | table | yes | yes, [`cityDebt25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `DistrictMillage2025` | table | yes | yes, [`district25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `FireRescueMillage2025` | table | yes | yes, [`fire25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `LibraryMillage2025` | table | yes | yes, [`library25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `PropertyTaxCity2025` | compound | yes | yes, [`cityTax25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | no list | 0 | 0 |  |
| `PropertyTaxSchools2025` | compound | yes | yes, [`schoolTax25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `PropertyTaxRegional2025` | compound | yes | yes, [`regionalTax25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | no list | 0 | 0 |  |
| `PropertyTaxCounty2025` | compound | yes | yes, [`countyTax25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 | agrees for the same levies; the task text was ambiguous |
| `PropertyTaxBill2025` | compound | yes | yes, [`bill25_fixed`](../proofs/Agreement/MiamiDade/Property.lean) | no | no | no | none | 0 | 0 |  |
| `TouristDevelopmentTax` | table | yes | yes, [`touristTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | no list | 2 | 0 |  |
| `ProfessionalSportsTax` | table | yes | yes, [`sportsTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 2 | 0 |  |
| `ConventionDevelopmentTax` | compound | yes | yes, [`conventionTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `MiamiBeachResortTaxRooms` | compound | yes | yes, [`beachRooms_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `MiamiBeachResortTaxFood` | compound | yes | yes, [`beachFood_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `BalHarbourResortTaxRooms` | compound | yes | yes, [`balRooms_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `BalHarbourResortTaxFood` | compound | yes | yes, [`balFood_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | no list | 0 | 0 |  |
| `SurfsideResortTaxRooms` | compound | yes | yes, [`surfRooms_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `SurfsideResortTaxFood` | compound | yes | yes, [`surfFood_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `LocalRoomTaxes` | compound | yes | yes, [`roomTaxesLocal_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 1 |  |
| `MiamiDadeSalesTax` | compound | yes | yes, [`salesTaxHere_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | no list | 2 | 0 |  |
| `AllRoomTaxes` | compound | yes | yes, [`roomTaxesAll_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | no list | 2 | 0 |  |
| `HomelessDomesticViolenceTax` | compound | yes | yes, [`homelessTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 5 | 0 |  |
| `HomelessTaxNewBusinessMustContinue` | compound | yes | yes, [`homelessStart_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 2 | 0 |  |
| `HotelFoodBeverageTax` | table | yes | yes, [`hotelFoodTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `CountyTouristTaxDealerCredit` | compound | yes | yes, [`dealerCredit_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `SurfsideResortTaxCredit` | rate | yes | yes, [`surfCredit_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | no list | 1 | 0 |  |
| `BalHarbourResortTaxCommission` | rate | yes | yes, [`balCredit_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `SurfsideResortTaxLatePenalty` | compound | yes | yes, [`surfPenalty_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | no list | 1 | 0 |  |
| `BalHarbourResortTaxLatePenalty` | compound | yes | yes, [`balPenalty_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 2 | 0 | agrees up to one cent of rounding |
| `SurfsideResortTaxInterest` | rate | yes | yes, [`surfInterestRule_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `BalHarbourResortTaxInterest` | rate | yes | yes, [`balInterestRule_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `SurfsideResortTaxFraudPenalty` | rate | yes | yes, [`surfFraudRule_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `BalHarbourResortTaxFraudPenalty` | rate | yes | yes, [`balFraudRule_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `MiamiDadeDeedStateTax` | rate | yes | yes, [`deedState_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | yes, 1 | no | none | 3 | 1 |  |
| `MiamiDadeDeedSurtax` | rate | yes | yes, [`deedSurtax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | yes, 1 | no | none | 3 | 1 |  |
| `MiamiDadeDeedTax` | compound | yes | yes, [`deedTotal_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | yes, 2 | no | none | 3 | 3 |  |
| `MiamiDadeLocalFuelTax` | table | yes | yes, [`localFuel_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `MiamiDadeUtilityTaxElectricity` | table | yes | yes, [`electricTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `MiamiDadeUtilityTaxWater` | table | yes | yes, [`waterTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `MiamiDadeUtilityTaxNaturalGas` | table | yes | yes, [`naturalGasTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `MiamiDadeUtilityTaxPropane` | table | yes | yes, [`lpGasTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `MiamiDadeUtilityTaxManufacturedGas` | table | yes | yes, [`madeGasTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 0 | 0 |  |
| `MiamiDadeUtilityTaxFuelOil` | compound | yes | yes, [`fuelOilTax_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 4 | 0 | agrees |
| `MiamiDadeUtilityTaxFuelOilPerGallon` | table | yes | yes, [`fuelOilGallons_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | no list | 2 | 0 |  |
| `MiamiDadeLocalCommunicationsTax` | table | yes | yes, [`communications_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 | agrees |
| `MiamiDadeStormwaterFee` | rate | yes | yes, [`stormwater_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `MiamiDadeWaterSewerConnectionCharge` | table | yes | yes, [`connection_fixed`](../proofs/Agreement/MiamiDade/Local.lean) | no | no | no | none | 1 | 0 |  |
| `LocalBusinessTax` | compound | yes | yes, [`receipt_fixed`](../proofs/Agreement/MiamiDade/BusinessTax.lean) | no | no | no | none | 5 | 0 |  |
| `LocalBusinessTaxEatingPlace` | compound | yes | yes, [`eatingReceipt_fixed`](../proofs/Agreement/MiamiDade/BusinessTax.lean) | no | no | no | none | 1 | 0 |  |
| `LocalBusinessTaxParking` | compound | yes | yes, [`parkingReceipt_fixed`](../proofs/Agreement/MiamiDade/BusinessTax.lean) | no | no | no | none | 1 | 0 |  |
| `LocalBusinessTaxOfficeSpace` | compound | yes | yes, [`officeReceipt_fixed`](../proofs/Agreement/MiamiDade/BusinessTax.lean) | no | no | no | none | 1 | 0 |  |
| `LocalBusinessTaxLatePenalty` | compound | yes | yes, [`lbtLate_fixed`](../proofs/Agreement/MiamiDade/BusinessTax.lean) | no | no | no | none | 1 | 0 |  |
| `LocalBusinessTaxNoReceiptPenalty` | rate | yes | yes, [`lbtNoReceipt_fixed`](../proofs/Agreement/MiamiDade/BusinessTax.lean) | no | no | no | none | 2 | 0 |  |
| `LocalBusinessTaxTransferFee` | compound | yes | yes, [`lbtTransfer_fixed`](../proofs/Agreement/MiamiDade/BusinessTax.lean) | no | no | no | none | 3 | 0 |  |
| `MiamiDadeSalesTaxCountyPart` | compound | yes | yes, [`salesTaxCountyPart_fixed`](../proofs/Agreement/MiamiDade/Combined.lean) | no | no | no | none | 0 | 0 |  |
| `MiamiDadeBoatTax` | compound | yes | yes, [`boatHere_fixed`](../proofs/Agreement/MiamiDade/Combined.lean) | no | no | no | none | 1 | 0 |  |
| `QuarterWages` | compound | yes | yes, [`quarterWages_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 1 | 0 |  |
| `QuarterSocialSecurityWages` | compound | yes | yes, [`quarterSsWages_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 1 | 0 |  |
| `QuarterReemploymentWages` | compound | yes | yes, [`quarterRtWages_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 1 | 0 |  |
| `YearFutaWages` | compound | yes | yes, [`futaWages_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 1 | 0 |  |
| `SocialSecurityEmployerQuarter` | rate | yes | yes, [`ssQuarter_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 4 | 0 |  |
| `MedicareEmployerQuarter` | rate | yes | yes, [`medicareQuarter_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 2 | 0 |  |
| `SocialSecurityEmployerYear` | compound | yes | yes, [`ssYear_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 0 | 0 |  |
| `MedicareEmployerYear` | compound | yes | yes, [`medicareYear_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 0 | 0 |  |
| `FloridaReemploymentTaxQuarter` | rate | yes | yes, [`rtQuarter_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 2 | 0 |  |
| `FloridaReemploymentTaxYear` | compound | yes | yes, [`rtYear_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 0 | 0 |  |
| `FutaTaxYear` | compound | yes | yes, [`futaYear_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 4 | 0 |  |
| `YearSocialSecurityWithheld` | compound | yes | yes, [`yearSs_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 1 | 0 |  |
| `YearMedicareWithheld` | compound | yes | yes, [`yearMedicare_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 3 | 0 |  |
| `YearAdditionalMedicareWithheld` | compound | yes | yes, [`yearAdditional_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 1 | 0 |  |
| `YearIncomeTaxWithheld` | compound | yes | yes, [`yearIncomeTax_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 1 | 0 |  |
| `AcaPaymentNoCoverageYear` | compound | yes | yes, [`acaYear_fixed`](../proofs/Agreement/Business/Payroll.lean) | no | no | no | no list | 1 | 0 |  |
| `HomelessTaxOnSale` | compound | yes | yes, [`homelessSale_fixed`](../proofs/Agreement/Business/Sales.lean) | no | no | no | no list | 2 | 0 |  |
| `SurtaxedPartOfItem` | rate | yes | yes, [`surtaxedPart_fixed`](../proofs/Agreement/Business/Sales.lean) | no | no | no | no list | 0 | 0 |  |
| `MiamiDadeSalesTaxInvoice` | compound | yes | yes, [`invoiceTax_fixed`](../proofs/Agreement/Business/Sales.lean) | no | no | no | no list | 1 | 0 |  |
| `MiamiDadeSalesTaxInvoiceCountyPart` | compound | yes | yes, [`invoiceCountyPart_fixed`](../proofs/Agreement/Business/Sales.lean) | no | no | no | no list | 0 | 0 |  |
| `FederalInstallmentFromLastYear` | rate | yes | yes, [`safeInstallment_fixed`](../proofs/Agreement/Business/Estimates.lean) | no | no | no | no list | 2 | 0 |  |
| `FloridaInstallmentFromLastYear` | compound | yes | yes, [`floridaSafeInstallment_fixed`](../proofs/Agreement/Business/Estimates.lean) | no | no | no | no list | 1 | 0 |  |
