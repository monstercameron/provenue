<!-- Written by bench/mutation/outside.py. Do not edit. -->
# Planted faults in the outside comparison

Each plant changes one printed Go expression or constant in a copy. The check runs against the same stored expected amounts.
Plants 9 and 40 are equivalent. Plant 64 was in an unused divisor row. All three are replayed and left out of the totals.

| Comparison | Noticed |
|---|---:|
| Review 012, original tolerances | 48 of 75 |
| Current adapters and tolerances, before new edge cases | 50 of 75 |
| Current adapters and tolerances, with new edge cases | 52 of 75 |
| Current comparison with the committed exact-count check | 62 of 75 |

| Kind | Review 012 | Current comparison |
|---|---:|---:|
| Rounding direction | 4 of 15 | 12 of 15 |
| Inclusive threshold | 0 of 3 | 1 of 3 |

| Plant | Rule | Change | Reviewed | Before edge cases | With edge cases | Current check | Changed amounts | Lost exact matches by source |
|---:|---|---|---|---|---|---|---:|---:|
| 1 | FederalIncomeTaxWithheld | `line1gMfj 1290000 -> 1290001` | no | no | no | yes | 1 | 1 |
| 2 | FederalIncomeTaxWithheld | `line1gOther 860000 -> 860001` | no | no | no | no | 46 | 0 |
| 3 | FederalIncomeTaxWithheld | `stdMfjFrom3 12010000 -> 12010100` | no | no | no | no | 3 | 0 |
| 4 | FederalIncomeTaxWithheld | `stdSingleRate2 12000 -> 12010` | yes | yes | yes | yes | 2274 | 1 |
| 5 | FederalIncomeTaxWithheld | `stdSingleBase4 1796600 -> 1796601` | yes | yes | yes | yes | 3 | 3 |
| 6 | FederalIncomeTaxWithheld | `boxHohRate3 22000 -> 22010` | yes | yes | yes | yes | 144 | 1 |
| 7 | FederalIncomeTaxWithheld | `stdSingleFrom7 64810000 -> 64810100` | no | no | no | no | 4 | 0 |
| 8 | FederalIncomeTaxWithheld | `federalIncomeTaxWithheld: 'halfUp(' -> 'ceilDiv('` | no | no | no | yes | 2004 | 16 |
| 9 | FederalIncomeTaxWithheld | `withholdStdSingle: 'stdSingleFrom3 <= annual' -> 'stdSingleFrom3 < annual'` | no | no | no | no | 0 | 0 |
| 10 | FederalIncomeTaxWithheldOldForm | `withholdingAllowance 430000 -> 430001` | no | no | no | no | 0 | 0 |
| 11 | FederalIncomeTaxWithheldOldForm | `withholdingAllowance 430000 -> 430100` | yes | yes | yes | yes | 5723 | 110 |
| 12 | IndividualIncomeTax | `inSingleFrom4 10570000 -> 10570100` | yes | yes | yes | yes | 76 | 76 |
| 13 | IndividualIncomeTax | `inSingleRate4 24000 -> 24010` | yes | yes | yes | yes | 74 | 74 |
| 14 | IndividualIncomeTax | `inMfjBase5 8204800 -> 8204801` | yes | yes | yes | yes | 97 | 67 |
| 15 | IndividualIncomeTax | `individualIncomeTax: 'halfUp(' -> 'ceilDiv('` | no | no | no | yes | 509 | 369 |
| 16 | OwnerTaxableIncome | `standardDeductionSingle 1610000 -> 1610001` | no | no | no | yes | 454 | 361 |
| 17 | OwnerTaxableIncome | `standardDeductionSingle 1610000 -> 1610100` | yes | yes | yes | yes | 820 | 708 |
| 18 | OwnerTaxableIncome | `standardDeductionHoh 2415000 -> 2415100` | yes | yes | yes | yes | 810 | 687 |
| 19 | SocialSecurityEmployee | `ssWageBase 18450000 -> 18450001` | no | no | no | yes | 32 | 32 |
| 20 | SocialSecurityEmployee | `ssWageBase 18450000 -> 18450100` | yes | yes | yes | yes | 930 | 858 |
| 21 | SocialSecurityEmployee | `ssRateEmployee 6200 -> 6210` | yes | yes | yes | yes | 446 | 396 |
| 22 | SocialSecurityEmployee | `socialSecurityEmployee: 'halfUp(covered*ssRateEmployee, rateScale)' -> 'covered*ssRateEmployee/rateScale'` | yes | yes | yes | yes | 29 | 13 |
| 23 | SocialSecurityEmployer | `ssRateEmployer 6200 -> 6210` | yes | yes | yes | yes | 441 | 393 |
| 24 | MedicareEmployee | `medicareRateEmployee 1450 -> 1460` | yes | yes | yes | yes | 444 | 396 |
| 25 | MedicareEmployee | `medicareEmployee: 'halfUp(wages*medicareRateEmployee, rateScale)' -> 'wages*medicareRateEmployee/rateScale'` | no | no | no | yes | 44 | 20 |
| 26 | MedicareEmployee | `medicareEmployee: 'halfUp(' -> 'ceilDiv('` | yes | yes | yes | yes | 56 | 25 |
| 27 | FutaTax | `futaWageBase 700000 -> 700001` | no | no | no | no | 0 | 0 |
| 28 | FutaTax | `futaWageBase 700000 -> 700100` | yes | yes | yes | yes | 193 | 189 |
| 29 | FutaTax | `futaRate 6000 -> 6010` | yes | yes | yes | yes | 219 | 214 |
| 30 | FutaTax | `futaTax: 'halfUp(covered*(futaRate-(futaCreditRate-creditReduction)), rateScale)' -> 'covered*(futaRate-(futaCreditRate-creditReduction))/rateScale'` | no | no | no | yes | 4 | 4 |
| 31 | FloridaReemploymentTaxNewEmployer | `flReemploymentWageBase 700000 -> 700100` | yes | yes | yes | yes | 194 | 190 |
| 32 | FloridaReemploymentTaxNewEmployer | `flReemploymentInitialRate 2700 -> 2710` | yes | yes | yes | yes | 212 | 212 |
| 33 | FloridaReemploymentTax | `floridaReemploymentTax: 'halfUp(covered*rate, rateScale)' -> 'covered*rate/rateScale'` | no | no | no | yes | 4 | 4 |
| 34 | AdditionalMedicareLiability | `additionalMedicareFromOther 20000000 -> 20000100` | yes | yes | yes | yes | 345 | 317 |
| 35 | AdditionalMedicareLiability | `additionalMedicareRate 900 -> 910` | yes | yes | yes | yes | 552 | 528 |
| 36 | AdditionalMedicareLiability | `additionalMedicareLiability: 'selfEmploymentFloor <= seIncome' -> 'selfEmploymentFloor < seIncome'` | no | no | yes | yes | 1 | 1 |
| 37 | AdditionalMedicareWithheld | `additionalMedicareWithholdFrom 20000000 -> 20000100` | yes | yes | yes | yes | 1 | 0 |
| 38 | SelfEmploymentTax | `selfEmploymentFloor 40000 -> 40001` | no | no | yes | yes | 2 | 2 |
| 39 | SelfEmploymentTax | `selfEmploymentFloor 40000 -> 40100` | yes | yes | yes | yes | 18 | 18 |
| 40 | SelfEmploymentTax | `selfEmploymentTax: 'selfEmploymentFloor*(rateScale*2) <= scaled' -> 'selfEmploymentFloor*(rateScale*2) < scaled'` | no | no | no | no | 0 | 0 |
| 41 | SelfEmploymentTax | `selfEmploymentMedicareRate 2900 -> 2910` | yes | yes | yes | yes | 3590 | 3050 |
| 42 | SelfEmploymentNetEarnings | `selfEmploymentNetEarnings: 'halfUp(scaled, rateScale*2)' -> 'scaled/(rateScale*2)'` | no | no | no | no | 0 | 0 |
| 43 | QbiDeduction | `qbiThresholdOther 20175000 -> 20175100` | yes | yes | yes | yes | 176 | 119 |
| 44 | QbiDeduction | `qbiPhaseInWidth 7500000 -> 7500100` | yes | yes | yes | yes | 190 | 110 |
| 45 | QbiDeduction | `qbiRate 20000 -> 20010` | yes | yes | yes | yes | 148 | 112 |
| 46 | QbiDeduction | `qbiMinimumDeduction 40000 -> 40100` | yes | yes | yes | yes | 912 | 827 |
| 47 | QbiDeduction | `qbiDeduction: 'leastIncome <= income' -> 'leastIncome < income'` | no | no | no | no | 0 | 0 |
| 48 | QbiDeduction | `qbiDeduction: 'halfUp(max(0, taxableIncome-capitalGain)*qbiRate, rateScale)' -> 'max(0, taxableIncome-capitalGain)*qbiRate/rateScale'` | no | no | no | no | 96 | 0 |
| 49 | QualifiedBusinessIncome | `qualifiedBusinessIncome: 'halfUp(seTax, 2)' -> 'seTax/2'` | no | no | no | yes | 400 | 202 |
| 50 | PropertyLevy | `propertyLevy: 'halfUp(value*millage, rateScale*100)' -> 'value*millage/(rateScale*100)'` | yes | yes | yes | yes | 28 | 1 |
| 51 | PropertyLevy | `propertyLevy: 'halfUp(' -> 'ceilDiv('` | no | no | no | yes | 19 | 1 |
| 52 | PropertyLevy | `propertyLevy: 'value*millage' -> 'value*(millage+1)'` | yes | yes | yes | yes | 54 | 5 |
| 53 | FloridaDeedTax | `flDeedRate 70 -> 71` | yes | yes | yes | yes | 8 | 8 |
| 54 | FloridaDeedTax | `floridaDeedTax: 'ceilDiv(consideration, hundredDollars)' -> '(consideration / hundredDollars)'` | yes | yes | yes | yes | 2 | 2 |
| 55 | MiamiDadeDeedTax | `mdcDeedStateRate 60 -> 61` | yes | yes | yes | yes | 4 | 4 |
| 56 | MiamiDadeDeedSurtax | `mdcDeedSurtaxRate 45 -> 46` | yes | yes | yes | yes | 3 | 3 |
| 57 | FloridaNoteStampTax | `flNoteRate 35 -> 36` | yes | yes | yes | yes | 5 | 5 |
| 58 | FloridaNoteStampTax | `flNoteCap 245000 -> 245100` | yes | yes | yes | yes | 3 | 3 |
| 59 | FloridaNoteStampTax | `floridaNoteStampTax: 'ceilDiv(debt, hundredDollars)' -> 'halfUp(debt, hundredDollars)'` | no | no | no | no | 0 | 0 |
| 60 | FloridaSalesTax | `flSalesTaxRate 6000 -> 6010` | yes | yes | yes | yes | 7 | 7 |
| 61 | FloridaSalesTax | `flSurtaxItemLimit 500000 -> 500100` | yes | yes | yes | yes | 8 | 4 |
| 62 | FloridaSalesTaxStatePart | `floridaSalesTaxStatePart: 'halfUp(price*flSalesTaxRate, rateScale)' -> 'ceilDiv(price*flSalesTaxRate, rateScale)'` | no | yes | yes | yes | 1 | 1 |
| 63 | FloridaAmusementMachineTax | `flAmusementDivisor100 105000 -> 105001` | no | no | no | no | 0 | 0 |
| 64 | FloridaAmusementMachineTax | `flAmusementDivisor125 105250 -> 105251` | no | no | no | no | 0 | 0 |
| 65 | FloridaPackageStoreTaxIncluded | `flPackageStoreDivisor100 107300 -> 107301` | yes | yes | yes | yes | 2 | 2 |
| 66 | FloridaMixedDrinksTaxIncluded | `flMixedDrinksDivisor100 107510 -> 107511` | yes | yes | yes | yes | 3 | 3 |
| 67 | HeavyVehicleUseTax | `heavyVehicleBase 10000 -> 10100` | yes | yes | yes | yes | 4 | 4 |
| 68 | HeavyVehicleUseTax | `heavyVehicleStep 2200 -> 2201` | yes | yes | yes | yes | 4 | 4 |
| 69 | HeavyVehicleUseTax | `heavyVehicleUseTax: 'max(expectedMiles, actualMiles) <= limit' -> 'max(expectedMiles, actualMiles) < limit'` | no | no | no | no | 0 | 0 |
| 70 | FloridaTangiblePropertyTax | `flTangibleExemption 2500000 -> 2500100` | no | yes | yes | yes | 1 | 1 |
| 71 | FloridaCorporateIncomeTax | `flCorporateRate 5500 -> 5510` | yes | yes | yes | yes | 2 | 1 |
| 72 | BusinessInterestAllowed | `smallBusinessReceipts 3200000000 -> 3200000100` | no | no | no | no | 0 | 0 |
| 73 | OwnerEstimatedTaxRequired | `estimatedPriorYearShareHighIncome 110000 -> 110010` | yes | yes | yes | yes | 1 | 0 |
| 74 | AirTicketTax | `airTicketRate 7500 -> 7510` | yes | yes | yes | yes | 2 | 2 |
| 75 | GoldenParachuteTax | `goldenParachuteRate 20000 -> 20010` | yes | yes | yes | yes | 1 | 1 |
| 76 | CoalTax | `coalPriceCapRate 4400 -> 4410` | no | no | no | no | 0 | 0 |
| 77 | SupplementalWageWithheld | `supplementalRate 22000 -> 22010` | yes | yes | yes | yes | 1 | 1 |
| 78 | VaccineTax | `vaccineTaxPerDose 75 -> 76` | yes | yes | yes | yes | 1 | 1 |

## Faults still missed

- Plant 2. The changed amounts stay within tolerance and each source keeps its exact count.
- Plant 3. The changed amounts stay within tolerance and each source keeps its exact count.
- Plant 7. The changed amounts stay within tolerance and each source keeps its exact count.
- Plant 10. The table has no old-form allowance case sensitive to a one-cent change.
- Plant 27. With the compared FUTA rates, another cent of wage base rounds away.
- Plant 42. No compared Additional Medicare amount changes when net earnings are truncated at these inputs.
- Plant 47. No independent amount reaches the minimum QBI eligibility boundary.
- Plant 48. The changed amounts stay within tolerance and each source keeps its exact count.
- Plant 59. No compared note has a remainder below $50 in a $100 increment.
- Plant 63. No compared amusement-machine case uses the 1% surtax divisor.
- Plant 69. No collected result uses the exact mileage limit with suspension elected.
- Plant 72. The outside interest examples assume the receipts test has already been met.
- Plant 76. The compared coal sales reach the per-ton tax, leaving the percentage cap untested.
