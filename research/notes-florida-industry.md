# Notes: Florida taxes that only one industry pays

Rules: `proofs/TaxKernel/Florida/Industry.lean` (46 rules, 128 constants, 37 headline theorems). Written on 2026-12-22.

## What was checked, and how

- The module builds with Lean 4.37.1. Every theorem in it uses only Lean's three standard axioms, and `industry_safe` shows that no rule can overflow inside its input ranges.
- `check` from `tools/lawcheck.py` accepts all 128 constants. Every phrase quoted in a headline theorem's text was also searched for in the archived Florida files; all were found. That search does not show that a phrase comes from the section cited
  beside it.
- No function or constant name exists in the kernel already.
- The Go printer accepts all 46 rules. The printed Go compiles beside the present kernel in a scratch copy and gives the Lean result at 69,092 points.
- The same points were compared with a second version of each rule, written in Python with exact fractions from the text of the law: no differences. About half of the inputs were placed on a limit or one unit beside it. The same author wrote both versions, so
  this finds slips in coding but not a misreading of the law.
- Official worked examples were found only for oil (Rule 12B-7.004 and Form DR-145): $580.04 and $100.00, both reproduced. No outside calculator was found or tried for the other taxes.

## Records

| Record | Functions | Remarks |
|---|---|---|
| fl-pollutants-tax | FloridaPollutantsTax, FloridaWaterQualityTax, FloridaInlandProtectionTax | Fund balance, level in force and a pause of the tax are inputs. Coastal tax only at its present 2 cents |
| fl-perchloroethylene-tax | FloridaPerchloroethyleneTax, line 6 of FloridaPollutantsTax | |
| fl-oil-severance-tax | FloridaOilTax, FloridaTieredOilTax | |
| fl-gas-sulfur-severance-tax | FloridaGasProductionTax, FloridaSulfurProductionTax | Rates from July 2025 and July 2026 |
| fl-solid-minerals-severance-tax | FloridaSolidMineralsTax, FloridaMineralTonnageTax | Tonnage rates for 2026 only |
| fl-lake-belt-mitigation-fee | MiamiDadeLakeBeltFee | The water plant fee expired July 1, 2018 |
| fl-everglades-agricultural-privilege-tax | FloridaEvergladesFarmTax, FloridaBasinFarmTax | |
| fl-citrus-assessments | FloridaCitrusAssessment, FloridaCitrusAssessmentByWeight | Imports skipped, see below |
| fl-insurance-premium-tax | FloridaInsurancePremiumTax, FloridaInsurerSalaryCredit, FloridaPremiumTaxAfterCredits | Retaliatory tax and the smaller credits skipped |
| fl-insurance-fire-marshal | FloridaFirePremiumPart, FloridaFireMarshalAssessment, FloridaCommercialFireSurcharge | |
| fl-insurance-municipal-premium-taxes | FloridaFirefighterPremiumTax, FloridaPolicePremiumTax | |
| fl-workers-comp-assessments | FloridaCompAdministrationAssessment, FloridaSpecialDisabilityAssessment | 2026 and 2027 |
| fl-cigarette-tax | FloridaCigaretteTax, FloridaCigaretteStampDiscount | |
| fl-other-tobacco-tax | FloridaTobaccoProductsTax, line 4 of FloridaDistributorAllowance | |
| fl-alcohol-excise | FloridaBeverageTax, FloridaBeerContainerTax, FloridaBeerMetricContainerTax, FloridaDistributorAllowance, FloridaBreakageDeduction | |
| fl-slot-machine-tax | FloridaSlotMachineTax, FloridaSlotMachineYearlyFees, FloridaSlotShortfallShare | The 2008-2009 base amount is an input |
| fl-cardroom-tax | FloridaCardroomTax, FloridaCardroomAdmissionTax, FloridaCardroomTableFee | |
| fl-lemon-law-fee | FloridaVehicleWarrantyFee | |
| fl-sales-dealer-plates | FloridaDealerPlateTax | |
| fl-sales-fractional-aircraft | FloridaFractionalAircraftTax | |
| fl-sales-asphalt | FloridaAsphaltTax | |
| fl-communications-dealer-allowance | FloridaCommunicationsAllowance | |
| fl-storage-tank-fees | FloridaStorageTankFee | Bulk product facilities (up to $1,000 a tank) skipped: only a ceiling is given |
| mdc-miami-parking-surcharge | MiamiParkingSurcharge | The city's rate is an input. The archive has the state's 15% ceiling and no city ordinance |

No record was skipped as a whole.

## Where sources disagree

1. **Sulfur.** s. 211.026(2) sets a base rate of $2.71 per long ton. The Department of Revenue starts from $2.43 (TIP 26B07-02) and publishes $6.31 "per ton". $2.71 with the same index gives $7.03 per long ton or $6.28 per 2,000 pounds
   (theorem `sulfur_base_conflict`). The Florida Tax Handbook calls the $6.31 "per long ton". The kernel uses the published rate. Not resolved.
2. **Liquor above 55.780%.** The handbook lists $9.53 for "55.780% or more"; s. 565.12(2) says "more than 55.780 percent". The kernel follows the statute.
3. **Slot machine and cardroom rates.** The plain text of ch. 2026-239 prints "34 35 percent" and "5 8 percent" with the marks for new and struck text lost. The new number comes first. Evidence: the act's title ("revising downward"), the codified text,
   and the handbook ("from 35 to 34 percent effective July 1, 2026"). The records have this right.
4. **Slot machine licence fee.** s. 551.106(1)(a) prints both "$3 million" and "$2 million" for a year. The handbook says $2.0 million, which the kernel uses.
5. **Imported citrus products.** The budget table says imports are assessed at one third. s. 601.155 imposes the full rate and lets the importer elect not to pay two thirds. No rule was written.

## Points the records leave out or state differently from the archived law

- Everglades farm tax: the record multiplies acres by the rate. s. 373.4592(6)(c)1. taxes "each acre of real property or portion thereof", so a started acre counts in full. That phrase stands with the first rate schedule; applying it to the later one is a
  reading, not a quoted rule. The steps to $15 (2030) and $10 (2036) are missing from the record.
- Oil: the additional 12.5% on escaped oil (s. 211.04) is missing.
- Insurance premium tax: the 1.6% rate for self-insurance funds and the 15% salary credit rate are missing.
- City premium taxes: the split of combined policies, 70% to fire and 30% to police, is missing.
- Workers' compensation: the record uses one base. The two assessments have different ones (premiums collected with deductible credits added back; premiums written).
- Alcohol: the allowances for wine (1.9%) and liquor (1.0%) and the breakage deduction of s. 561.1215 are missing. Tobacco: the 1% allowance is missing.
- Slot machines: the $250,000 yearly programme fee is missing. Cardrooms: the $1,000 table fee is missing.
- Storage tanks: the $25 replacement fee and the $20 late fee are missing.
- Perchloroethylene: the record names Form DR-15SW. The archived Form DR-904 carries this tax.

## Findings stated as theorems

- The usual 60 + 20 + 10 split of a $90 barrel gives $580.00, not the official $580.04: the second tier ends at $79.99 (`tieredOil_correct`).
- The tiered oil tax is below the ordinary 8% up to $519.98 a barrel, but above the small well 5% from $130.00 (`tieredOil_versus`). The text read does not say which rate applies to oil that meets both descriptions.
- The inland protection tax is not determined by the fund balance alone: between $100 and $150 million it is 30 cents, or nothing after a pause (`inland_correct`).
- A pack of 11 cigarettes bears the same tax as a pack of 20 (`cigarettes_packs`).
- A case of 24 twelve-ounce beers bears $1.44, a third more than the same beer in a keg (`beerContainer_correct`).
- The city property premium tax (1.85%) is higher than the state tax (1.75%) it is credited against (`cityPremium_correct`).
- Whether the $5,000 surtax limit applies to a share in an aircraft makes no difference (`fractionalAircraft_correct`).
- The 0.48 cent stamp discount is less than a fifth of 2% of today's stamp (`stampDiscount_correct`).

## Not confirmed

- The 2026-27 citrus rates are headed "Proposed". The order that sets them was not found. The 2025-26 rates are the same.
- The fire percentages come from the form for calendar year 2025.
- Whether a distributor's allowance is computed before or after the breakage deduction.
- Rounding: apart from oil prices to the cent, the texts read do not say how to round. The kernel rounds the exact total once, halves up.
- Skipped inside covered records: six-month minimum for a new inland rate, coastal rates other than 2 cents, old Everglades credits, the election that reduces the salary credit, group effects in the premium tax.
