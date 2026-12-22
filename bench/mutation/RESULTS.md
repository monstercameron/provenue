<!-- Written by bench/mutation/table.py. Do not edit. -->
# Planted faults

One small fault at a time is put into the code; then the checks run. A fault is **visible** if it changes at least one answer on our probe inputs (600 per Lean rule, 100,000 per Go function). A visible fault that no check rejects is **missed**.

**The rows do not compare proofs with tests.** The Lean faults are a sample from the whole library, the Go faults are all we could generate for 18 functions, and the kinds of fault differ. The Go tests took about four minutes to write, the proofs far longer. After the first run ([`lean-first-run.json`](lean-first-run.json)) we added theorems for faults that had been missed, so a later run of the same faults checks those repairs and is not a new measurement.

| Code | Faults planted | Not compiled | No difference seen: accepted | No difference seen: rejected | Visible | Caught | Missed | Missed, share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Proved rules: checked by their theorems | 1,472 | 82 | 5 | 62 | 1,323 | 1,306 | 17 | 1.3% |
| Conventional version A: checked by its tests | 435 | 4 | 21 | 4 | 406 | 379 | 27 | 6.7% |
| Conventional version B: checked by its tests | 481 | 5 | 20 | 1 | 455 | 419 | 36 | 7.9% |

Of the faults in the proved rules, 0 passed the theorems of their file but failed the overflow and range check. 62 changes were rejected although no probe showed a different answer. **Some of these are real faults that the probes missed**, others change nothing: we did not sort them. An example of the first kind raises the limit for a large employer from 50 to 51 employees, which matters only at an average of exactly 50. An example of the second lengthens a table by an entry that is never read. 0 checks gave no verdict (time or memory) and count as missed.

## By kind of fault (missed / visible)

| Fault | Proved rules | Version A | Version B |
|---|---:|---:|---:|
| wrong constant | 16 / 190 | 0 / 5 | 0 / 21 |
| wrong variable | 0 / 479 | 0 / 39 | 0 / 56 |
| plus/minus | 0 / 109 | 0 / 22 | 0 / 22 |
| min/max | 0 / 110 | 0 / 8 | 0 / 13 |
| boundary by one | 0 / 67 | 0 / 4 | 0 / 1 |
| branches swapped | 0 / 84 | 0 / 2 | 0 / 6 |
| wrong rounding | 1 / 98 | 6 / 18 | 7 / 20 |
| number off by one | 0 / 186 | 4 / 69 | 2 / 67 |
| legal constant changed | – | 17 / 239 | 27 / 249 |

## Wrong legal constants in the proved kernel

Many theorems use constants by name and cannot notice a wrong number. `tools/lawcheck.py` compares each number with its quote. Here one number at a time is changed in the exported list while **its quote stays the same**. This measures that comparison. It does not cover somebody who picks the wrong passage and quotes it correctly. "Wrong row" means the value of another constant with the same unit, possibly from another tax.

| Fault | Planted | Caught | Missed |
|---|---:|---:|---:|
| off by one | 1,781 | 1,781 | 0 |
| digits swapped | 1,334 | 1,334 | 0 |
| wrong row | 1,781 | 1,760 | 21 |

The missed ones quote a table line with several numbers, where the quote alone cannot say which column is meant.

## By file

| Lean file | Planted | Visible | Missed |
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

Limits: the faults are small and of nine kinds. In Lean at most 120 per file were tried, chosen at random; in Go all generated ones. Only the theorems of the changed file and the overflow check ran, not those of other files. The tests of the conventional versions are what an agent wrote in about four minutes when asked for the usual tests.
