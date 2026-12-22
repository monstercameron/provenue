<!-- Written by tools/coverage.py. Do not edit. -->
# Which taxes are covered

One line per research record. A record is a tax, a fee, a penalty or a piece of information that decides whether a tax is due. "Covered" means that at least one proved rule computes it for the situations named in the rule's description; it does not mean that every exception in the law is modelled.

| Government | Records | With proved rules | Without |
|---|---:|---:|---:|
| United States | 116 | 109 | 7 |
| State of Florida | 104 | 82 | 22 |
| Miami-Dade County and its cities | 40 | 28 | 12 |

## United States

| Tax or topic | Law | Proved rules |
|---|---|---|
| Social Security tax, employer share (OASDI) | 26 U.S.C. § 3111(a) | `SocialSecurityEmployee`, `SocialSecurityEmployer`, `EmployerPayrollTaxes`, `QuarterSocialSecurityWages`, `SocialSecurityEmployerQuarter`, `SocialSecurityEmployerYear` and 1 more |
| Social Security tax, employee share (withheld) | 26 U.S.C. § 3101(a) | `SocialSecurityEmployee`, `SocialSecurityEmployer`, `PaycheckTaxesWithheld`, `NetPay`, `YearSocialSecurityWithheld` |
| Medicare tax, employer share (HI) | 26 U.S.C. § 3111(b) | `MedicareEmployee`, `MedicareEmployer`, `EmployerPayrollTaxes`, `QuarterWages`, `MedicareEmployerQuarter`, `MedicareEmployerYear` and 1 more |
| Medicare tax, employee share (withheld) | 26 U.S.C. § 3101(b)(1) | `MedicareEmployee`, `MedicareEmployer`, `PaycheckTaxesWithheld`, `NetPay`, `YearMedicareWithheld` |
| Additional Medicare Tax, employer withholding | 26 U.S.C. § 3101(b)(2) | `AdditionalMedicareWithheld`, `PaycheckTaxesWithheld`, `NetPay`, `YearAdditionalMedicareWithheld` |
| Additional Medicare Tax, liability | 26 U.S.C. § 3101(b)(2) | `AdditionalMedicareLiability`, `Form8959SelfEmployment` |
| Self-employment tax (SECA) | 26 U.S.C. § 1401(a) | `SelfEmploymentNetEarnings`, `SelfEmploymentSocialSecurity`, `SelfEmploymentMedicare`, `SelfEmploymentTax`, `OwnerTaxableIncome`, `QualifiedBusinessIncome` and 4 more |
| Federal unemployment tax (FUTA) | 26 U.S.C. § 3301 | `FutaTax`, `EmployerPayrollTaxes`, `FutaCreditAdjustment`, `FutaTaxForYear`, `YearFutaWages`, `FutaTaxYear` |
| FUTA credit reduction (states with unpaid federal loans) | 26 U.S.C. § 3302(c)(2)(A)(i) | `FutaTax`, `FutaTaxYear` |
| Federal income tax withholding: percentage method for automated payroll (Worksheet 1A) | IRS Pub. 15-T (2026), page 12, annual percentage method table, text line 762 | `FederalIncomeTaxWithheld`, `FederalIncomeTaxWithheldWholeDollars`, `FederalIncomeTaxWithheldOldForm`, `PaycheckTaxesWithheld`, `NetPay`, `YearIncomeTaxWithheld` |
| Wage add-on for nonresident alien employees | IRS Pub. 15-T (2026), Table 1 (weekly row) | `NonresidentAlienAddOn` |
| Withholding on supplemental wages (bonus, commission, severance) | IRS Pub. 15 (2026), section 7 | `SupplementalWageWithheld` |
| Backup withholding on reportable payments | 26 U.S.C. § 3406(a)(1) | `BackupWithholding` |
| Withholding on gambling winnings | 26 U.S.C. § 3402(q)(1) | `GamblingWinningsWithheld` |
| Withholding on pensions, annuities and plan distributions | 26 U.S.C. § 3405(b)(1) | `PensionDistributionWithheld` |
| Deposit schedule for payroll taxes | IRS Pub. 15 (2026), section 11 | `IsSemiweeklyDepositor`, `IsNextDayDepositDue`, `MayPayWithForm941`, `DepositShortfallAllowed` |
| Reduced employment tax rates for misclassified workers | 26 U.S.C. § 3509(a)(1) | `MisclassifiedWorkerTax` |
| Trust fund recovery penalty | 26 U.S.C. § 6672(a) | `TrustFundRecoveryPenalty` |
| Household employer taxes ('nanny tax') | IRS Pub. 15 (2026) | `HouseholdWagesTaxable`, `HouseholdOwesFuta` |
| Farm employer payroll taxes | 26 U.S.C. § 3121(a)(8)(B) | `FarmWagesTaxable` |
| Railroad Retirement Tax Act taxes | 26 U.S.C. § 3221(a) | `RailroadTier1Employee`, `RailroadTier1Employer`, `RailroadTier2` |
| Corporate income tax | 26 U.S.C. § 11(b) | `FederalCorporateIncomeTax`, `FederalCorporateTaxAfterFlorida`, `CorporateIncomeTaxesCombined` |
| Individual income tax on business income (sole proprietors, partners, S corporation owners) | Form 1040-ES (2026), 2026 Tax Rate Schedules, text line 581 | `IndividualIncomeTax`, `StandardDeduction`, `OwnerTaxableIncome`, `IndividualIncomeTaxWithGains`, `WholeDollars`, `EarnedIncomeCreditPossible` and 1 more |
| Individual net capital gain rates (0/15/20/25/28%) | Rev. Proc. 2025-32 (2026 amounts) section 4.03 | `IndividualIncomeTaxWithGains` |
| Alternative minimum tax for individuals | Rev. Proc. 2025-32 (2026 amounts) section 4.10 | `IndividualAlternativeMinimumTax` |
| Qualified business income deduction (section 199A) | 26 U.S.C. § 199A(a)(2) | `QbiDeductionBelowThreshold`, `QbiThreshold`, `QualifiedBusinessIncome`, `QbiDeduction`, `Form8995TwentyPercent`, `Form8995Minimum` and 1 more |
| Net investment income tax (NIIT) | 26 U.S.C. § 1411(a)(1) | `NetInvestmentIncomeTax` |
| S corporation built-in gains tax | 26 U.S.C. § 1374(b)(1) | `BuiltInGainTaxed`, `BuiltInGainCarriedForward`, `BuiltInGainsTax` |
| S corporation tax on excess net passive income | 26 U.S.C. § 1375(a) | `ExcessNetPassiveIncome`, `ExcessPassiveIncomeTax` |
| Accumulated earnings tax | 26 U.S.C. § 531 | `AccumulatedEarningsTax` |
| Personal holding company tax | 26 U.S.C. § 541 | `PersonalHoldingCompanyTax` |
| Corporate alternative minimum tax (CAMT) | 26 U.S.C. § 55(b)(2)(A)(i) | `MeetsCorporateAmtIncomeTest`, `CorporateAlternativeMinimumTax` |
| Base erosion and anti-abuse tax (BEAT) | 26 U.S.C. § 59A(b)(1)(A) | `OwesBaseErosionTax`, `BaseErosionTax` |
| Section 179 expensing limits | Rev. Proc. 2025-32 (2026 amounts) section 4.24 | `Section179Allowed` |
| Bonus depreciation (section 168(k)) and qualified production property (168(n)) | 26 U.S.C. § 168(k)(1)(A) | `BonusDepreciation` |
| Business interest limitation (section 163(j)) | 26 U.S.C. § 163(j)(1)(B) | `BusinessInterestAllowed` |
| Corporate charitable deduction: 1% floor and 10% ceiling | 26 U.S.C. § 170(b)(2)(A)(i) | `CorporateCharitableDeduction` |
| Individual charitable deduction floor (0.5%) | 26 U.S.C. § 170(b)(1)(I) | `CharitableDeductionAfterFloor` |
| Net operating loss deduction (80% limit) | 26 U.S.C. § 172(a)(2)(A) | `NetOperatingLossDeduction` |
| Excess business loss limit (section 461(l)) | Rev. Proc. 2025-32 (2026 amounts) section 4.31 | `ExcessBusinessLoss` |
| Corporate estimated tax and underpayment addition | 26 U.S.C. § 6655(d)(1)(A) | `CorporateEstimatedInstallment`, `EstimatedTaxAddition`, `FederalInstallmentFromLastYear` |
| Individual estimated tax and underpayment addition | 26 U.S.C. § 6654(d)(1)(B)(i) | `OwnerEstimatedTaxRequired`, `OwnerEstimatedInstallment`, `EstimatedTaxAddition` |
| Unrelated business income tax | 26 U.S.C. § 511(a)(1) | `UnrelatedBusinessIncomeTax` |
| Small and captive insurance company alternative tax | Rev. Proc. 2025-32 (2026 amounts) section 4.37 | `SmallInsuranceCompanyTax` |
| Partnership audit tax (imputed underpayment) | 26 U.S.C. § 6225(b)(1)(B) | `ImputedUnderpayment` |
| Required payment for partnerships and S corporations with a non-calendar year | 26 U.S.C. § 7519(b) | `NetBaseYearIncome`, `FiscalYearRequiredPayment` |
| Branch profits tax | 26 U.S.C. § 884(a) | `DividendEquivalentAmount`, `BranchProfitsTax` |
| Tax on US-source gross transportation income | 26 U.S.C. § 887(a) | `ForeignTransportationIncomeTax` |
| Excise taxes on undistributed income of REITs and mutual funds | 26 U.S.C. § 4981(a) | `ReitDistributionTax`, `FundDistributionTax` |
| ACA: applicable large employer test | 26 U.S.C. § 4980H(c)(2)(A) | `AcaAverageEmployees`, `AcaIsLargeEmployer`, `AcaPaymentNoCoverageYear` |
| ACA employer payment (a): no offer of coverage | Rev. Proc. 2025-26 | `AcaPaymentNoCoverage`, `AcaPaymentNoCoverageYear` |
| ACA employer payment (b): coverage unaffordable or too thin | Rev. Proc. 2025-26 | `AcaPaymentInadequateCoverage` |
| PCORI fee (health plan lives) | Notice 2025-61, IRB 2025-45 | `HealthPlanResearchFee` |
| Excise taxes on group health plan failures (COBRA 4980B, market rules 4980D, 5000) | 26 U.S.C. § 4980B(b)(1) | `CobraFailureTax`, `HealthPlanFailureTax`, `HealthPlanFailureYearLimit`, `NonconformingHealthPlanTax` |
| Employer credit for FICA on tips (section 45B) | Form 8846 (Rev. December 2026) line 4 | `TipCredit` |
| Business credits: catalog | 26 U.S.C. § 45R(b) | `SmallEmployerHealthCredit`, `PensionStartupCredit`, `PensionContributionCredit`, `PaidLeaveCredit`, `ChildCareCredit`, `MilitaryDifferentialPayCredit` and 2 more |
| Failure to file penalty | 26 U.S.C. § 6651(a)(1) | `LateReturnPenalty` |
| Failure to pay penalty | 26 U.S.C. § 6651(a)(2) | `LatePaymentPenalty` |
| Failure to deposit penalty | 26 U.S.C. § 6656(b)(1)(A)(i) | `LateDepositPenalty` |
| IRS interest rates, 2026 by quarter | IRS, Quarterly interest rates (2026 table) | `IrsInterestRate`, `EstimatedTaxAddition` |
| Late partnership or S corporation return | Rev. Proc. 2025-32 (2026 amounts) section 4.55 | `LatePassThroughReturn` |
| Information return penalties (W-2, 1099) | Rev. Proc. 2025-32 (2026 amounts) section 4.57 | `InformationReturnPenalty`, `IntentionalInformationReturnPenalty` |
| Accuracy-related, fraud, bad check and erroneous refund penalties | 26 U.S.C. § 6662(a) | `AccuracyOrFraudPenalty`, `IsSubstantialUnderstatement`, `BadCheckPenalty`, `ExcessiveRefundClaimPenalty` |
| Withholding on US income paid to foreign persons (sections 1441, 1442) | 26 U.S.C. § 1442(a) | `ForeignPersonWithholding` |
| Withholding on real estate bought from a foreign seller (FIRPTA) | 26 U.S.C. § 1445(a) | `ForeignSellerWithholding` |
| Partnership withholding on foreign partners (section 1446) | 26 U.S.C. § 1446(b)(2)(A) | `ForeignPartnerWithholding`, `PartnershipInterestSaleWithholding` |
| Excise taxes on retirement and benefit plans | 26 U.S.C. § 4975(a) | `ProhibitedTransactionTax`, `RetirementPlanExciseTax` |
| Excise tax on golden parachute payments | 26 U.S.C. § 4999(a) | `ExcessParachutePayment`, `GoldenParachuteTax` |
| Excise taxes on exempt organizations and foundations | 26 U.S.C. § 4940(a) | `FoundationInvestmentIncomeTax`, `SelfDealingTax`, `SelfDealingManagerTax`, `ExcessBenefitTax`, `ExcessBenefitManagerTax`, `ExemptOrganizationExecutivePayTax` and 2 more |
| Excise on insiders' stock compensation in an expatriated corporation | 26 U.S.C. § 4985(a) | `InsiderStockCompensationTax` |
| Excise on structured settlement factoring | 26 U.S.C. § 5891(a) | `StructuredSettlementFactoringTax` |
| Customs duties, merchandise processing fee | 19 U.S.C. § 58c(a)(9)(A) | `MerchandiseProcessingFee`, `InformalEntryFee` |
| Federal gasoline tax | Form 720 (Rev. June 2026), text line 60 | `HighwayFuelTax` |
| Federal diesel and kerosene tax | Form 720 (Rev. June 2026), text line 41 | `HighwayFuelTax` |
| Federal aviation fuel taxes | Form 720 (Rev. June 2026), text line 53 | `AviationFuelTax` |
| Alternative fuel taxes (LPG, CNG, LNG, hydrogen and others) | Form 720 (Rev. June 2026), text line 64 | `AlternativeFuelEquivalents`, `AlternativeFuelTax` |
| Inland waterways fuel tax | 26 U.S.C. § 4042(b)(2)(A) | `InlandWaterwayFuelTax` |
| Heavy highway vehicle use tax (Form 2290) | Form 2290 (Rev. July 2026), Tax Computation, text line 107 | `HeavyVehicleAnnualTax`, `HeavyVehicleUseTax` |
| Heavy truck, trailer and tractor retail tax | 26 U.S.C. § 4051(a)(1) | `HeavyTruckRetailTax`, `HeavyTruckPartsTax` |
| Highway tire tax | 26 U.S.C. § 4071(a) | `HighwayTireTax` |
| Gas guzzler tax | 26 U.S.C. § 4064(a) | `GasGuzzlerTax` |
| Air transportation of persons: ticket, segment and international taxes | 26 U.S.C. § 4261(a) | `AirTicketTax`, `InternationalAirTax` |
| Air transportation of property | 26 U.S.C. § 4271(a) | `AirCargoTax` |
| Local telephone and teletypewriter tax | 26 U.S.C. § 4251(b)(2) | `LocalTelephoneTax` |
| Indoor tanning services tax | 26 U.S.C. § 5000B(a) | `IndoorTanningTax`, `IndoorTanningTaxIncluded` |
| Coal excise tax | 26 U.S.C. § 4121(b)(1) | `CoalTax` |
| Vaccine tax | 26 U.S.C. § 4131(b)(1) | `VaccineTax` |
| Superfund tax on crude oil and petroleum products | Instructions for Form 6627 (Rev. January 2026) | `SuperfundPetroleumTax` |
| Superfund tax on chemicals | 26 U.S.C. § 4661(b) | `SuperfundChemicalTax` |
| Superfund tax on imported chemical substances | Instructions for Form 6627 (Rev. January 2026) | `ImportedSubstanceFallbackTax` |
| Tax on ozone-depleting chemicals | 26 U.S.C. § 4681(b)(1)(B) | `OzoneChemicalTax`, `OzoneImportedProductTax` |
| Sport fishing and archery equipment | 26 U.S.C. § 4161(a)(1)(A) | `SportFishingArcheryTax`, `FishingRodTax`, `ArrowShaftTax` |
| Firearms and ammunition excise | 26 U.S.C. § 4181 | `FirearmsAmmunitionTax` |
| National Firearms Act transfer and making tax | 26 U.S.C. § 5811(a)(1) | `NfaTransferMakingTax` |
| National Firearms Act occupational tax | 26 U.S.C. § 5801(a)(1) | `NfaOccupationalTax` |
| Ship passenger tax | 26 U.S.C. § 4471(a) | `ShipPassengerTax` |
| Harbor maintenance tax | 26 U.S.C. § 4461(b) | `HarborMaintenanceTax` |
| Tax on policies from foreign insurers | 26 U.S.C. § 4371(1) | `ForeignInsuranceTax` |
| Tax on obligations not in registered form | 26 U.S.C. § 4701(a)(1) | `UnregisteredObligationTax` |
| Remittance transfer tax (new in 2026) | 26 U.S.C. § 4475(a) | `RemittanceTransferTax` |
| Tax on wagers | 26 U.S.C. § 4401(a)(1) | `WageringTax` |
| Occupational tax on accepting wagers | 26 U.S.C. § 4411(b) | `WageringOccupationalTax` |
| Distilled spirits tax | 26 U.S.C. § 5001(a)(1) | `DistilledSpiritsTax` |
| Wine and hard cider tax | 26 U.S.C. § 5041(b)(1) | `WineTax`, `WineProducerCredit`, `WineTaxAfterCredit` |
| Beer tax | 26 U.S.C. § 5051(a)(2)(A) | `BeerTax` |
| Tobacco products tax | 26 U.S.C. § 5701(a)(1) | `SmallCigarCigaretteTax`, `LargeCigarTax`, `CigarettePaperTubeTax`, `TobaccoByWeightTax` |
| Tobacco occupational tax | 26 U.S.C. § 5731(a) | `TobaccoOccupationalTax` |
| Stock repurchase excise tax | 26 U.S.C. § 4501(a) | `StockRepurchaseExcise` |
| Tax on federal procurement payments to foreign persons | 26 U.S.C. § 5000C(a) | `ForeignProcurementTax` |

### Without a rule

| Tax or topic | Why |
|---|---|
| General federal rounding rules | Used by every rule in the kernel. |
| Federal income tax withholding: wage bracket tables (manual payroll) | A lookup table that restates the percentage method. Its best use is as the external test oracle for fed-income-tax-withholding-automated. |
| No deductions for trafficking in controlled substances | A legal classification, not a computation; the DEA schedule of marijuana was not researched. |
| Deductions for tips and overtime (sections 224 and 225): employer effects | Employee's income tax; the employer only reports it. |
| Work Opportunity Tax Credit (ended) | Expired in the code text current through 2026-12-17; Congress has often renewed it after the fact. |
| Tax on designated drugs not under a Medicare price agreement | A handful of drug makers. |
| Branded prescription drug fee | The IRS computes and bills it from data the company does not have. |

## State of Florida

| Tax or topic | Law | Proved rules |
|---|---|---|
| Sales tax, general 6% rate | s. 212.05(1)(a)1.a., F.S. (2026) | `FloridaSalesTax`, `FloridaSalesTaxStatePart`, `FloridaSalesTaxCountyPart`, `MiamiDadeSalesTax`, `AllRoomTaxes`, `MiamiDadeSalesTaxCountyPart` and 2 more |
| Use tax on untaxed purchases, 6% | s. 212.05(1)(b), F.S. (2026) | `FloridaUseTax` |
| Discretionary sales surtax mechanics ($5,000 item limit and sourcing) | s. 212.054(2)(b)1., F.S. (2026) | `FloridaSalesTax`, `FloridaSalesTaxStatePart`, `FloridaSalesTaxCountyPart`, `MiamiDadeSalesTax`, `MiamiDadeSalesTaxCountyPart`, `SurtaxedPartOfItem` and 2 more |
| Rounding of cash totals to the nickel | s. 212.12(10)(c)2., F.S. (2026) | `FloridaCashTotal`, `FloridaCashChange` |
| Dealer collection allowance | Rule 12A-1.056(2), F.A.C. | `FloridaCollectionAllowance` |
| Sales tax penalty for late filing or payment | Form DR-15N, Line 12 | `FloridaSalesTaxLatePenalty`, `FloridaUndisclosedSalesTaxPenalty` |
| Sales tax on coin-operated amusement machines, 4% | s. 212.05(1)(h)1., F.S. (2026) | `FloridaAmusementMachineTax` |
| Sales tax on vending machine receipts (divisor method) | GT-300015, divisor table, 7.0% row | `FloridaVendingFoodTax`, `FloridaVendingOtherTax` |
| Sales tax for concession stands and alcohol sold with tax included (divisor or effective-rate method) | Rule 12A-15.010, F.A.C. (concession divisors) | `FloridaConcessionStandTax`, `FloridaPackageStoreTaxIncluded`, `FloridaMixedDrinksTaxIncluded`, `FloridaPackageStoreTax`, `FloridaMixedDrinksTax` |
| Sales tax and gross receipts tax on commercial electricity | s. 212.05(1)(e)1.c., F.S. (2026) | `FloridaCommercialElectricityTax` |
| Sales tax on new mobile homes, 3% | s. 212.05(1)(n), F.S. (2026) | `FloridaNewMobileHomeTax` |
| Sales tax limits on boats | s. 212.05(5), F.S. (2026) | `FloridaBoatTax`, `MiamiDadeBoatTax` |
| Sales tax on fractional aircraft ownership interests | s. 212.0597, F.S. (2026) | `FloridaFractionalAircraftTax` |
| Annual use tax on dealer licence plates | s. 212.0601, F.S. (2026) | `FloridaDealerPlateTax` |
| Sales tax on service warranties, 6% | s. 212.0506(2), F.S. (2026) | `FloridaServiceAndRentalTax` |
| Taxable services: security, private investigation, nonresidential cleaning and pest control | s. 212.05(1)(i), F.S. (2026) | `FloridaServiceAndRentalTax` |
| Sales tax on transient rentals, 6% | s. 212.03(1)(a), F.S. (2026) | `FloridaServiceAndRentalTax` |
| Sales tax on parking, boat docking and aircraft tie-down, 6% | s. 212.03(6)(a), F.S. (2026) | `FloridaServiceAndRentalTax` |
| Sales tax on commercial rent: repealed | TIP 25A01-04 | `FloridaCommercialRentTax` |
| Admissions tax, 6% | s. 212.04(1)(b), F.S. (2026) | `FloridaServiceAndRentalTax` |
| Remote seller and marketplace threshold | s. 212.0596(1)(b), F.S. (2026) | `FloridaRemoteSellerMustRegister` |
| Indexed use tax on contractor-made asphalt | TIP 26A01-02 | `FloridaAsphaltTax` |
| Rental car, peer-to-peer and car-sharing surcharges | s. 212.0606(2), F.S. (2026) | `FloridaRentalCarSurcharge` |
| New tire fee | s. 403.718(1), F.S. (2026) | `FloridaNewTireFee` |
| Lead-acid battery fee | s. 403.7185(1), F.S. (2026) | `FloridaBatteryFee` |
| Dry-cleaning gross receipts tax | s. 376.70(1), F.S. (2026) | `FloridaDryCleaningTax` |
| Tax on perchloroethylene sold to dry-cleaners | s. 376.75(1), F.S. (2026) | `FloridaPollutantsTax`, `FloridaPerchloroethyleneTax` |
| Prepaid wireless E911 fee | DOR tax and interest rates page | `FloridaPrepaidWirelessFee` |
| Motor vehicle warranty (lemon law) fee | s. 681.117(1), F.S. (2026) | `FloridaVehicleWarrantyFee` |
| Floating interest rate on late state taxes | DOR tax and interest rates page | `FloridaDailyInterestFactor`, `FloridaInterest` |
| Administrative collection processing fee | s. 213.24(3)(c), F.S. (2026) | `FloridaCollectionFee` |
| Corporate income/franchise tax, 5.5% | s. 220.11(2)(a), F.S. (2026) | `FloridaCorporateIncomeTax`, `FederalCorporateTaxAfterFlorida`, `CorporateIncomeTaxesCombined` |
| Corporate income tax apportionment fraction | s. 220.15(1), F.S. (2026) | `FloridaApportionmentFraction` |
| Corporate estimated tax | s. 220.24(1), F.S. (2026) | `FloridaCorporateInstallment`, `FloridaCorporateUnderpayment`, `FloridaEstimatedTaxPenalty`, `FloridaEstimatedTaxInterest`, `FloridaInstallmentFromLastYear` |
| Corporate income tax late penalties | Form F-1120N, Late-Filed Return | `FloridaCorporateLatePenaltyOnTax`, `FloridaCorporateLatePenalty` |
| Reemployment (state unemployment) tax | Form RT-89 | `FloridaReemploymentTax`, `FloridaReemploymentTaxNewEmployer`, `EmployerPayrollTaxes`, `QuarterReemploymentWages`, `FloridaReemploymentTaxQuarter`, `FloridaReemploymentTaxYear` |
| Reemployment tax late report penalty and interest | s. 443.141(1)(b), F.S. (2026) | `FloridaReemploymentLatePenalty` |
| Reemployment tax for employee leasing companies | DOR employee leasing page | `FloridaLeasedWorkerReemploymentTax` |
| Documentary stamp tax on deeds, Miami-Dade 60 cents per $100 | Rule 12B-4.012(1)(b), F.A.C. | `FloridaDeedTax` |
| Miami-Dade discretionary surtax on deeds | Rule 12B-4.012(3), F.A.C. | `MiamiDadeDeedSurtax`, `MiamiDadeDeedTax` |
| Documentary stamp tax on unsecured notes | s. 201.08(1)(a), F.S. (2026) | `FloridaNoteStampTax` |
| Documentary stamp tax on recorded mortgages and liens | s. 201.08(1)(b), F.S. (2026) | `FloridaMortgageStampTax` |
| Documentary stamp tax late penalty | s. 201.17(2)(b), F.S. (2026) | `FloridaStampTaxLatePenalty` |
| Nonrecurring intangible tax on mortgages, 2 mills | s. 199.133(1), F.S. (2026) | `FloridaIntangibleTax` |
| Annual intangible tax on leases of government property | 2026 Florida Tax Handbook, Intangibles Tax | `FloridaLeaseholdValue`, `FloridaLeaseholdIntangibleTax`, `FloridaLeaseholdTaxPayment` |
| Communications services tax, state part with gross receipts tax (7.44%) | s. 202.12(1)(a), F.S. (2026) | `FloridaCommunicationsTax` |
| Direct-to-home satellite service tax (11.44%) | s. 202.12(1)(b), F.S. (2026) | `FloridaCommunicationsTax` |
| Local communications services tax (state-law limits) | s. 202.19(2)(a), F.S. (2026) | `FloridaLocalCommunicationsTax` |
| Communications services tax collection allowance | s. 202.28(1), F.S. (2026) | `FloridaCommunicationsAllowance` |
| Gross receipts tax on electricity and gas | s. 203.01(1)(b)1., F.S. (2026) | `FloridaGrossReceiptsTax`, `FloridaGrossReceiptsLatePenalty` |
| Gross receipts tax on gas, index price method | TIP 26B06-01 | `FloridaGasIndexTax` |
| Motor fuel (gasoline) tax by component, Miami-Dade | 2026 Fuel Tax Rates, Exhibit B, Miami-Dade row | `FloridaFuelTax` |
| Diesel fuel tax by component | 2026 Fuel Tax Rates, Exhibit A | `FloridaFuelTax` |
| Pollutants taxes | DOR tax and interest rates page | `FloridaPollutantsTax`, `FloridaWaterQualityTax`, `FloridaInlandProtectionTax` |
| Oil production tax | s. 211.02(1)(a), F.S. (2026) | `FloridaOilTax`, `FloridaTieredOilTax` |
| Gas and sulfur production taxes | TIP 26B07-02 | `FloridaGasProductionTax`, `FloridaSulfurProductionTax` |
| Solid minerals severance taxes | s. 211.31(1), F.S. (2026) | `FloridaSolidMineralsTax`, `FloridaMineralTonnageTax` |
| Miami-Dade County Lake Belt mitigation fee | s. 373.41492(2), F.S. (2026) | `MiamiDadeLakeBeltFee` |
| Everglades agricultural privilege tax | s. 373.4592(6)(c)6., F.S. (2026) | `FloridaEvergladesFarmTax`, `FloridaBasinFarmTax` |
| Citrus box assessments | Department of Citrus 2026-27 budget, Schedule of Tax Rates (columns 2021-22 to 2026-27, then maximum) | `FloridaCitrusAssessment`, `FloridaCitrusAssessmentByWeight` |
| Insurance premium tax | s. 624.509(1)(a), F.S. (2026) | `FloridaInsurancePremiumTax`, `FloridaInsurerSalaryCredit`, `FloridaPremiumTaxAfterCredits` |
| State Fire Marshal assessment and surcharge | s. 624.515(1), F.S. (2026) | `FloridaFirePremiumPart`, `FloridaFireMarshalAssessment`, `FloridaCommercialFireSurcharge` |
| Surplus lines premium tax | s. 626.932(1), F.S. (2026) | `FloridaSurplusLinesTax`, `FloridaSurplusLinesServiceFee` |
| Municipal fire and police pension premium taxes | s. 175.101(1), F.S. (2026) | `FloridaFirefighterPremiumTax`, `FloridaPolicePremiumTax` |
| Workers' compensation trust fund assessments | Order DWC-02-2025 | `FloridaCompAdministrationAssessment`, `FloridaSpecialDisabilityAssessment` |
| Cigarette tax and surcharge | s. 210.02(1)(a), F.S. (2026) | `FloridaCigaretteTax`, `FloridaCigaretteStampDiscount` |
| Other tobacco products tax and surcharge | s. 210.30(1), F.S. (2026) | `FloridaTobaccoProductsTax`, `FloridaDistributorAllowance` |
| Beer, wine and liquor excise taxes | s. 563.05, F.S. (2026) | `FloridaBeverageTax`, `FloridaBeerContainerTax`, `FloridaBeerMetricContainerTax`, `FloridaDistributorAllowance`, `FloridaBreakageDeduction` |
| Slot machine revenue tax | s. 551.106(2)(a), F.S. (2026) | `FloridaSlotMachineTax`, `FloridaSlotMachineYearlyFees`, `FloridaSlotShortfallShare` |
| Cardroom gross receipts tax | s. 849.086(13)(a), F.S. (2026) | `FloridaCardroomTax`, `FloridaCardroomAdmissionTax`, `FloridaCardroomTableFee` |
| Petroleum storage tank registration fees | s. 376.303, F.S. (2026) | `FloridaStorageTankFee` |
| Property tax: how the bill is computed | s. 192.001(6), F.S. (2026) | `FloridaPropertyLevy`, `FloridaTangiblePropertyTax` |
| Assessment increase cap for non-homestead property | ss. 193.1554(3) and 193.1555(3), F.S. (2026) | `FloridaNonHomesteadAssessedValue` |
| Tangible personal property tax: return and $25,000 exemption | s. 196.183(1), F.S. (2026) | `FloridaTangibleTaxableValue`, `FloridaTangiblePropertyTax` |
| Penalties on tangible personal property returns | s. 193.072(1)(a), F.S. (2026) | `FloridaTangibleNoReturnPenalty`, `FloridaTangibleLatePenalty`, `FloridaTangibleOmittedPenalty` |
| Early payment discount on property tax | s. 197.162(1), F.S. (2026) | `FloridaPropertyDiscountRate`, `FloridaPropertyTaxPayment` |
| Property tax instalment plan | s. 197.222(1)(a), F.S. (2026) | `FloridaPropertyInstallment` |
| Interest on delinquent property tax | s. 197.172(1), F.S. (2026) | `FloridaPropertyDelinquencyInterest` |
| Annual report fee, limited liability company | s. 605.0213(5), F.S. (2026) | `FloridaAnnualReportFee` |
| Annual report fee, profit corporation | s. 607.0122(17), F.S. (2026) | `FloridaAnnualReportFee` |
| Annual report fee, limited partnership | s. 620.1109(7), F.S. (2026) | `FloridaAnnualReportFee` |
| Annual report fee, nonprofit corporation | s. 617.0122(17), F.S. (2026) | `FloridaAnnualReportFee` |

### Without a rule

| Tax or topic | Why |
|---|---|
| Accelerated (estimated) sales tax payment | A payment-timing rule for large dealers, with a free choice of method. |
| Main sales tax exemptions that matter to ordinary businesses | Classification of goods and buyers is a matter of fact, not arithmetic. The kernel should take "exempt" as an input. |
| Back-to-school sales tax holiday | Depends on goods classification; the date and price test alone could be added later. |
| Interest on tax refunds | A claim against the State, not a tax due. |
| Time limits for assessment | Procedure, not a tax amount. |
| Florida net operating loss carryover | Needs a loss history by year and federal figures. |
| Florida differences from federal taxable income for 2026 | Needs a second federal computation and asset records. |
| Aviation fuel tax: repealed January 1, 2026 | No tax to compute. |
| Natural gas fuel tax: deferred to 2030 | No tax to compute in 2026. |
| Annual alcoholic beverage licence fees, large counties | Licence classification. |
| Pari-mutuel handle taxes and daily fees | A handful of licensees; rate depends on facts. |
| Homestead exemption change (context only) | Does not apply to business property. |
| Fees to form a company | One-time filing fee, not a yearly tax. |
| Fictitious name registration | One-time filing fee. |
| Reinstatement after administrative dissolution | Only after default. |
| Employee leasing company licence fee and assessment (statutory limits) | Actual amounts not confirmed. |
| Hotel and restaurant licence fees | Amounts are in a rule that was not archived. |
| Motor vehicle licence taxes | Long table by vehicle type and weight; not transcribed. |
| No personal income tax, and no state wage withholding | Nothing to compute. |
| No estate tax in practice | Nothing to compute. |
| No annual tax on stocks, bonds and accounts receivable | Nothing to compute. |
| No property tax on inventory | Nothing to compute. |

## Miami-Dade County and its cities

| Tax or topic | Law | Proved rules |
|---|---|---|
| Discretionary sales surtax (county sales surtax), 1% total | Fla. Dept. of Revenue, DR-15DSS, Discretionary Sales Surtax Information for Calendar Year 2026 | `FloridaSalesTax`, `FloridaSalesTaxStatePart`, `FloridaSalesTaxCountyPart`, `MiamiDadeSalesTax`, `AllRoomTaxes`, `MiamiDadeSalesTaxCountyPart` and 4 more |
| Tourist Development Tax (transient lodging), 2% | Fla. Stat. s. 125.0104(3)(c) (2026) | `TouristDevelopmentTax`, `LocalRoomTaxes`, `AllRoomTaxes` |
| Professional Sports Franchise Facility Tax (transient lodging), 1% | Fla. Stat. s. 125.0104(3)(l) (2026) | `ProfessionalSportsTax`, `LocalRoomTaxes`, `AllRoomTaxes` |
| Charter County Convention Development Tax (transient lodging), 3% | Fla. Stat. s. 212.0305(4)(b)1 (2026) | `ConventionDevelopmentTax`, `LocalRoomTaxes`, `AllRoomTaxes` |
| Dealer's credit on county lodging and food and beverage tax returns | Miami-Dade County Code s. 29-51.4, as shown in the FY 2024-25 budget ordinance package, item H | `CountyTouristTaxDealerCredit` |
| Homeless and Domestic Violence Tax on food and beverages, 1% | Fla. Stat. s. 212.0306(1)(b) (2026) | `HomelessDomesticViolenceTax`, `HomelessTaxNewBusinessMustContinue`, `HomelessTaxOnSale` |
| Tourist Development Surtax on food and beverages sold in hotels and motels, 2% | Fla. Stat. s. 212.0306(1)(a) (2026) | `HotelFoodBeverageTax` |
| City of Miami Beach Resort Tax: 4% rooms, 2% food and beverage | City of Miami Beach, File/Pay Resort Tax | `MiamiBeachResortTaxRooms`, `MiamiBeachResortTaxFood`, `LocalRoomTaxes`, `AllRoomTaxes` |
| Town of Surfside Resort Tax: 4% rooms, 2% food and beverage | Surfside Town Code s. 70-109(a) | `SurfsideResortTaxRooms`, `SurfsideResortTaxFood`, `LocalRoomTaxes`, `AllRoomTaxes`, `SurfsideResortTaxCredit`, `SurfsideResortTaxLatePenalty` and 2 more |
| Bal Harbour Village Resort Tax: 4% rooms, 2% food and beverage | Bal Harbour Village Fee Schedule FY 2027 (Code s. 18-29) | `BalHarbourResortTaxRooms`, `BalHarbourResortTaxFood`, `LocalRoomTaxes`, `AllRoomTaxes`, `BalHarbourResortTaxCommission`, `BalHarbourResortTaxLatePenalty` and 2 more |
| Ad valorem property tax (real and tangible personal property), 2026 adopted millage, all authorities and municipalities | Miami-Dade Property Appraiser, 2026 Adopted Millage Rates | `PropertyLevy`, `CityMillage2026`, `CityDebtMillage2026`, `DistrictMillage2026`, `FireRescueMillage2026`, `LibraryMillage2026` and 5 more |
| Ad valorem property tax (real and tangible personal property), 2025 adopted millage, all authorities and municipalities | Miami-Dade Property Appraiser, 2025 Adopted Millage Rates | `PropertyLevy`, `CityMillage2025`, `CityDebtMillage2025`, `DistrictMillage2025`, `FireRescueMillage2025`, `LibraryMillage2025` and 5 more |
| Business tangible personal property: return and $25,000 exemption | Fla. Stat. s. 196.183(1) (2026) | `FloridaTangiblePropertyTax` |
| Tangible personal property return: late, missing and omitted-property penalties | Fla. Stat. s. 193.072(1)(a) (2026) | `FloridaTangibleNoReturnPenalty`, `FloridaTangibleLatePenalty`, `FloridaTangibleOmittedPenalty` |
| Early payment discount on property tax bills | Fla. Stat. s. 197.162(1) (2026) | `FloridaPropertyDiscountRate`, `FloridaPropertyTaxPayment` |
| Cap on yearly assessment increases for business and other non-homestead real property (10% for 2026, 5% from 2027) | Fla. Stat. s. 193.1555(3) (2026) | `FloridaNonHomesteadAssessedValue` |
| Documentary stamp tax on deeds in Miami-Dade: 60 cents state plus 45 cents county surtax per $100 | Fla. Dept. of Revenue, Documentary Stamp Tax page | `MiamiDadeDeedStateTax`, `MiamiDadeDeedSurtax`, `MiamiDadeDeedTax` |
| Miami-Dade County Local Business Tax receipt | Miami-Dade County CITT, Operating Revenue Enhancement study (2012), Appendix E: Current Business Fees | `LocalBusinessTax`, `LocalBusinessTaxEatingPlace`, `LocalBusinessTaxParking`, `LocalBusinessTaxOfficeSpace` |
| Local business tax: late and no-receipt penalties | Fla. Stat. s. 205.053(1) (2026) | `LocalBusinessTaxLatePenalty`, `LocalBusinessTaxNoReceiptPenalty` |
| Local business tax: transfer fee (new owner or new address) | Fla. Stat. s. 205.033(2) (2026) | `LocalBusinessTaxTransferFee` |
| County local option taxes on gasoline (motor fuel), 10 cents a gallon | Fla. Dept. of Revenue, 2026 Fuel Tax Rates, Exhibit B | `MiamiDadeLocalFuelTax` |
| County local taxes on undyed diesel, 7 cents a gallon | Fla. Dept. of Revenue, 2026 Fuel Tax Rates, Exhibit A | `MiamiDadeLocalFuelTax` |
| Public service (utility) tax, unincorporated Miami-Dade: 10% | Miami-Dade County FY 2026-27 Adopted Budget, Appendix O | `MiamiDadeUtilityTaxElectricity`, `MiamiDadeUtilityTaxWater`, `MiamiDadeUtilityTaxNaturalGas`, `MiamiDadeUtilityTaxPropane`, `MiamiDadeUtilityTaxManufacturedGas`, `MiamiDadeUtilityTaxFuelOil` |
| Public service (utility) tax by municipality | Fla. Dept. of Revenue, Municipal Public Service Tax Database (November 24, 2026), text made from the spreadsheet | `MiamiDadeUtilityTaxElectricity`, `MiamiDadeUtilityTaxWater`, `MiamiDadeUtilityTaxNaturalGas`, `MiamiDadeUtilityTaxPropane`, `MiamiDadeUtilityTaxManufacturedGas`, `MiamiDadeUtilityTaxFuelOil` and 1 more |
| Local communications services tax, unincorporated county and each municipality | Fla. Dept. of Revenue, TIP 25A19-02, Local Communications Services Tax Rate Table January 2026 | `MiamiDadeLocalCommunicationsTax` |
| Stormwater Utility Fee, unincorporated county and El Portal: $7.50 per month per ERU | Miami-Dade County Implementing Order 4-87 | `MiamiDadeStormwaterFee` |
| Water and sewer connection charges (contribution to capacity) | Miami-Dade County Implementing Order 4-110 (effective October 1, 2026), water | `MiamiDadeWaterSewerConnectionCharge` |
| City of Miami parking facility surcharge, 15% | Fla. Stat. s. 166.271(1) (2026) | `MiamiParkingSurcharge` |

### Without a rule

| Tax or topic | Why |
|---|---|
| Effective lodging tax by location (derived table) | Derived from other records; useful as a cross-check of them, not as a separate rule. |
| Non-ad valorem assessments: special taxing districts, community development districts, PACE, business improvement districts | Amounts are set district by district, by lot, front foot or unit; there is no countywide rate. |
| Municipal business tax receipts | Thirty-four separate city schedules with different categories; only Bal Harbour's was archived, as an example. |
| Certificate of Use (zoning permit) and yearly renewals | One-time or yearly permit fee by use type; belongs in a checklist, not a tax formula. |
| Electric, gas and solid waste franchise fees | Owed by the utility under a contract and passed on as a line on the bill; not a tax the business computes. |
| Utility Service Fee on water and sewer bills, 6% | Computed by the water utility on its bill. The fee section of the code (s. 24-34) could not be read, so the exact base is unknown. |
| Disposal Facility Fee paid by private waste haulers, 15% | Concerns licensed waste haulers only, and the text does not say whether the 2.5% credit is taken from the 15% or from the fee. |
| County solid waste collection and disposal fees | Charges for a service; most businesses contract with a private hauler instead. |
| County impact fees: mobility, fire, police, school, parks | Due once at building permit; depends on context zone, land use, credits and possible independent studies. |
| Miami-Dade airport opportunity and concession fees | Contract charges for firms doing business at county airports. |
| County environmental (DERM) and regulatory permit fees | Hundreds of permit-specific fees. |
| County surtax on commercial rent (ended September 30, 2025) | No tax is due for 2026 occupancy; recorded so nobody adds it back. |
