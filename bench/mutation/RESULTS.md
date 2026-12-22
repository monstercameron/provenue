<!-- Written by bench/mutation/table.py. Do not edit. -->
# Planted faults

One small fault at a time is put into the code; then the checks run. A fault is **real** if it changes at least one answer on many probe inputs. A real fault that no check rejects is **missed**.

| Code | Faults planted | Not compiled | Change no answer seen | Real | Caught | Missed | Missed, share |
|---|---:|---:|---:|---:|---:|---:|---:|
| Proved rules: checked by their theorems | 1,472 | 82 | 67 | 1,323 | 1,306 | 17 | 1.3% |
| Conventional version A: checked by its tests | 435 | 4 | 21 | 410 | 383 | 27 | 6.6% |
| Conventional version B: checked by its tests | 481 | 5 | 20 | 456 | 420 | 36 | 7.9% |

Of the faults in the proved rules, 0 passed the theorems of their file but failed the overflow and range check. 62 harmless changes were rejected as well: a false alarm costs work but hides nothing. 0 checks gave no verdict (time or memory) and count as missed.

## By kind of fault (missed / real)

| Fault | Proved rules | Version A | Version B |
|---|---:|---:|---:|
| wrong constant | 16 / 190 | 0 / 5 | 0 / 21 |
| wrong variable | 0 / 479 | 0 / 40 | 0 / 56 |
| plus/minus | 0 / 109 | 0 / 22 | 0 / 22 |
| min/max | 0 / 110 | 0 / 8 | 0 / 13 |
| boundary by one | 0 / 67 | 0 / 5 | 0 / 1 |
| branches swapped | 0 / 84 | 0 / 2 | 0 / 6 |
| wrong rounding | 1 / 98 | 6 / 18 | 7 / 20 |
| number off by one | 0 / 186 | 4 / 69 | 2 / 67 |
| legal constant changed | – | 17 / 241 | 27 / 250 |

## Wrong legal constants in the proved kernel

Theorems speak about constants by name, so a wrong number is caught by `tools/lawcheck.py`, which compares each one with its quote in the archived law.

| Fault | Planted | Caught | Missed |
|---|---:|---:|---:|
| off by one | 1,513 | 1,513 | 0 |
| digits swapped | 1,139 | 1,139 | 0 |
| wrong row | 1,513 | 1,487 | 26 |

The missed ones quote a table line with several numbers, where the quote alone cannot say which column is meant.

## By file

| Lean file | Planted | Real | Missed |
|---|---:|---:|---:|
| Federal/Alcohol.lean | 120 | 107 | 0 |
| Federal/Business.lean | 120 | 102 | 0 |
| Federal/Excise.lean | 120 | 92 | 6 |
| Federal/Income.lean | 120 | 108 | 2 |
| Federal/Payroll.lean | 85 | 81 | 0 |
| Federal/Penalties.lean | 120 | 108 | 1 |
| Federal/Withholding.lean | 104 | 99 | 0 |
| Florida/Corporate.lean | 106 | 86 | 0 |
| Florida/Documents.lean | 4 | 4 | 1 |
| Florida/Employment.lean | 11 | 10 | 0 |
| Florida/Filing.lean | 120 | 106 | 1 |
| Florida/Sales.lean | 25 | 25 | 0 |
| Florida/SalesMore.lean | 120 | 105 | 1 |
| Florida/Utilities.lean | 28 | 28 | 1 |
| MiamiDade/BusinessTax.lean | 48 | 48 | 0 |
| MiamiDade/Combined.lean | 5 | 5 | 0 |
| MiamiDade/Local.lean | 120 | 116 | 4 |
| MiamiDade/Property.lean | 4 | 4 | 0 |
| Composite.lean | 92 | 89 | 0 |

## Missed faults in the proved rules

- TaxKernel/Federal/Excise.lean:711 `ozoneProduct`, wrong constant: `ozoneProductRate` → `phoneRate` (survived)
- TaxKernel/Federal/Excise.lean:767 `sport`, wrong constant: `fishingRate` → `phoneRate` (survived)
- TaxKernel/Federal/Excise.lean:797 `guns`, wrong constant: `gunRate` → `tackleRate` (survived)
- TaxKernel/Federal/Excise.lean:850 `ship`, wrong constant: `shipRate` → `emulsionRate` (survived)
- TaxKernel/Federal/Excise.lean:857 `insRest`, wrong constant: `insRe` → `truckPartsFrom` (survived)
- TaxKernel/Federal/Excise.lean:911 `wager`, wrong constant: `wagerOther` → `airTicketRate` (survived)
- TaxKernel/Federal/Income.lean:26 `buyback`, wrong constant: `buybackRate` → `phcRate` (survived)
- TaxKernel/Federal/Income.lean:28 `holding`, wrong constant: `phcRate` → `corpRate` (survived)
- TaxKernel/Federal/Penalties.lean:84 `ownerInstallment`, wrong rounding: `atRate (ownerAnnual.app [v 0, v 1, v 2, v 3, v 4, v 5]) estQuarter` → `ceilDiv.app [(ownerAnnual.app [v 0, v 1, v 2, v 3, v 4, v 5]) * estQuarter, rateScale]` (survived)
- TaxKernel/Florida/Documents.lean:25 `deedOther`, wrong constant: `deedRate` → `noteRate` (survived)
- TaxKernel/Florida/Filing.lean:447 `tppOmitted`, wrong constant: `tppOmittedRate` → `tppLateCeiling` (survived)
- TaxKernel/Florida/SalesMore.lean:619 `dryCleaning`, wrong constant: `dryCleanRate` → `servicesRate` (survived)
- TaxKernel/Florida/Utilities.lean:84 `grossReceipts`, wrong constant: `grossReceiptsRate` → `cstSatellite` (survived)
- TaxKernel/MiamiDade/Local.lean:397 `beachFood`, wrong constant: `beachFoodRate` → `surfInterest` (survived)
- TaxKernel/MiamiDade/Local.lean:401 `surfFood`, wrong constant: `surfFoodRate` → `conventionRate` (survived)
- TaxKernel/MiamiDade/Local.lean:481 `surfFraudRule`, wrong constant: `surfFraud` → `hotelFoodRate` (survived)
- TaxKernel/MiamiDade/Local.lean:484 `balFraudRule`, wrong constant: `balFraud` → `surfLateSecond` (survived)

Limits: the faults are small and of nine kinds; at most 120 per file were tried, chosen at random. The tests of the conventional versions are what an agent wrote in about four minutes when asked for the usual tests; a team that aims for a high mutation score would do better.
