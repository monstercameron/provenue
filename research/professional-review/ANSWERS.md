<!-- Written by `go run ./tools/reviewpack`. Do not edit. -->
# What the kernel answers, and what is proved about it

## 1. Homeless and domestic violence tax, new and older restaurants (`HomelessTaxOnSale`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $12.50 | $0.00 | $0.00 |

- Proved: The 1% tax on a new restaurant: always for 45 days, then by its own projection, and last year's revenue only once there is a last year. Limits: a new place may stop collecting, it need not; the rule takes it that it does. The notices to the tax collector are not checked.
- Proved: The two rules for the 1% tax agree, whichever way the age of a restaurant is asked. Limits: January has periods of its own in the other rule. Here the user enters the revenue of the year before last, which gives the status that is still in force.

## 2. Sales tax: penalty for tax not disclosed on the return (`FloridaUndisclosedSalesTaxPenalty`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $125.00 | $43,827.16 | $1,200,000.00 |

- Proved: Hiding tax costs up to five times as much as paying it late.
- Proved: Each table of divisors and rates belongs to its own kind of business, and dry-cleaning is taxed at 2%.
- Proved: Late penalties: so much per started period, up to the ceiling, to the nearest cent.

## 3. Communications dealer's collection allowance (`FloridaCommunicationsAllowance`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $9.38 | $657.41 | $6,000.00 |

- Proved: Communications dealers keep 0.75% of the tax, or a third of that without an approved address method. Limits: unlike the sales tax allowance it has no $30 ceiling; a late or incomplete return can lose it.
- Proved: Table-rate taxes: the chosen line's rate times the amount, to the nearest cent. Limits: that the business picked the right category is outside the kernel.
- Proved: Table-rate taxes are never negative and grow with the amount.

## 4. Tax on a foundation manager who approved self-dealing (`SelfDealingManagerTax`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $62.50 | $20,000.00 | $20,000.00 |

- Proved: Self-dealing and excess benefits: the insider's tax has no limit, the manager's stops at $20,000. Limits: knowledge is a condition of the rule. All managers together share one limit for an act (4941(c)(1), (2)).
- Proved: The later value counts only for the second tax: $1,000 that rose to $1,500.

## 5. Bar: effective rate, tax not included (`FloridaMixedDrinksTax`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $82.38 | $6,582.84 | $201,360.00 |

- Proved: All seven official examples of tax included in receipts and of effective rates.
- Proved: Each table of divisors and rates belongs to its own kind of business, and dry-cleaning is taxed at 2%.
- Proved: Table-rate taxes: the chosen line's rate times the amount, to the nearest cent. Limits: that the business picked the right category is outside the kernel.

## 6. Does a household employer owe FUTA tax? (`HouseholdOwesFuta`)

| Case a | Case b | Case c |
|---:|---:|---:|
| yes | yes | yes |

- Proved: Household workers: $2,999.99 costs nothing, $3,000 costs $459. Limits: pay to a spouse, a child under 21 and, in most cases, a parent or a worker under 18 is left out by law. The $3,000 is for each worker, the $1,000 for all workers together.

## 7. Utility tax on water service (`MiamiDadeUtilityTaxWater`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $125.00 | $8,765.43 | $240,000.00 |

- Proved: No utility tax rate in the state database is above the legal maximum. Limits: places whose entry is blank or unusable are not in the tables. A blank is not proof that no tax is due.
- Proved: Each utility tax reads its own table, for the county and for a city. Limits: the tables of electricity and natural gas report the same rates for the same places, so exchanging those two changes no amount.
- Proved: Table-rate taxes: the chosen line's rate times the amount, to the nearest cent. Limits: that the business picked the right category is outside the kernel.

## 8. Indoor tanning tax inside a price (`IndoorTanningTaxIncluded`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $113.64 | $7,968.57 | $218,181.82 |

- Proved: Tanning tax inside a price: price and tax always add up.

## 9. ACA payment for unaffordable or inadequate coverage (`AcaPaymentInadequateCoverage`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $0.00 | $0.00 | $9,450.00 |

- Proved: The ACA amounts of 2026 and 2027 follow from the statute's formula.
- Proved: ACA payments: the first 30 employees are free, each year has its own amount, and partial coverage never costs more than none.

## 10. One employee's FUTA wages for the year (`YearFutaWages`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $0.00 | $0.00 | $0.00 |

- Proved: The yearly federal unemployment tax does not depend on how pay is split into paychecks, and a predecessor's wages use up the limit.
- Proved: Adding up rounded paychecks misses the settled tax by at most half a cent per paycheck, and it does miss.
- Proved: A year of payroll for one group: withholding is per employee, the employer's taxes are per return.

## 11. Penalty for a late tax return (`LateReturnPenalty`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $56.25 | $19,722.22 | $540,000.00 |

- Proved: Late return: 5% a month up to 25%, less the late payment penalty of the same months, with a floor after 60 days. Limits: no fraud (15% a month), no reasonable cause. The overlap assumes the normal 0.5% rate, since a levy notice within five months of the due date is not realistic. The statute writes the minimum against the tax on the return; the unpaid part is used here, as subsection (b)(1) provides for paragraph (1).
- Proved: The regulation's two examples come out to the cent. Limits: the archived text of example 1 prints $50 in its table, but its words say "$58" and $60 less $2 is $58, so the table has a misprint.
- Proved: Late filing costs ten times as much as late payment, and both together cost 5% a month at first.

## 12. Medicare, employer share (`MedicareEmployer`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $18.13 | $1,270.99 | $34,800.00 |

- Proved: Medicare: on one paycheck the employer's share is computed as the same amount as the employee's, before Additional Medicare Tax. Limits: sums over a quarter can differ by cents, which line 7 of Form 941 (fractions of cents) takes up.
- Proved: A self-employed person pays both halves of FICA. Limits: below $400 a self-employed person owes nothing, while an employee and an employer do.
- Proved: Personal penalty for unpaid payroll tax: everything withheld, nothing of the employer's own share. Limits: who was responsible and willful is a question of fact and an input. Several people can each be liable for the full amount, but the IRS collects it once.

## 13. Inland waterways fuel tax (`InlandWaterwayFuelTax`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $0.29 | $3.48 | $17.46 |

- Proved: Fuel rates built from the Code equal the rates printed on Form 720. Limits: buses (IRC 4041(a)(1)(C)(iii)) and alcohol fuel made from natural gas (IRC 4041(m)) have no separate printed rate lines. The bus rate rests on the statute. Methanol and ethanol are compared with the instructions for line 79, Other fuels.
- Proved: Table-rate taxes: the chosen line's rate times the amount, to the nearest cent. Limits: that the business picked the right category is outside the kernel.
- Proved: Table-rate taxes are never negative and grow with the amount.

## 14. Tax on a health plan that shifts costs to Medicare (`NonconformingHealthPlanTax`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $312.50 | $21,913.58 | $600,000.00 |

- Proved: Eight more percentage taxes: rate times amount, to the nearest cent. Limits: whether the tax applies at all (reasonable cause, a treaty or reciprocal exemption, a qualified order, a country with a procurement agreement) is for the caller.
- Proved: What each percentage in this file comes to on $1,000.
- Proved: Arithmetic of flat-rate taxes: the stored rate times the amount, to the nearest cent. Limits: it does not say that the stored rate is the legal one. A member that stores 10% where the law says 20% satisfies it too. Each member needs a statement with its own rate as a number; most are in `FlatRates.lean`.

## 15. Lake Belt mitigation fee (`MiamiDadeLakeBeltFee`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $5.00 | $117.28 | $4,500.00 |

- Proved: Mining: value or tons times the rate in force, to the nearest cent, and the heavy minerals rate follows from its index. Limits: whether sales tax was paid on the stone, which removes the 8% tax, is for the business to determine.

## 16. Tax on foreign insurance premiums (`ForeignInsuranceTax`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $50.00 | $876.55 | $24,000.00 |

- Proved: Foreign insurance: a started dollar of premium counts in full. Limits: the rounding applies to each premium payment; feed payments one by one, not as a quarterly total.
- Proved: Each single-rate excise uses the rate of its own law.

## 17. Florida cigarette tax and surcharge (`FloridaCigaretteTax`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $0.67 | $32.14 | $201.96 |

- Proved: Cigarettes: $1.339 for an ordinary pack of 20, and the statute's rates per cigarette agree with its rates per pack.
- Proved: A pack of 11 is taxed like a pack of 20, and "other" sizes are taxed less than ordinary ones.
- Proved: The stamp discount is 0.48 cents a pack, not 2% of the stamp.

## 18. Petroleum storage tank registration fees (`FloridaStorageTankFee`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $120.00 | $1,440.00 | $7,200.00 |

- Proved: Petroleum storage tanks: $50 new, $25 replaced, $25 a year and $20 more when late. Limits: petroleum only. The facility ceilings in ss. 376.303(1)(c) and 376.323 concern separate schedules.

## 19. National Firearms Act occupational tax (`NfaOccupationalTax`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $1,000.00 | $6,000.00 | $30,000.00 |

- Proved: Taxes per piece in whole cents are exact: air trips, arrow shafts, firearms.
- Proved: Table-rate taxes: the chosen line's rate times the amount, to the nearest cent. Limits: that the business picked the right category is outside the kernel.
- Proved: Table-rate taxes are never negative and grow with the amount.

## 20. Collection processing fee on old unpaid tax (`FloridaCollectionFee`)

| Case a | Case b | Case c |
|---:|---:|---:|
| $125.00 | $8,765.43 | $240,000.00 |

- Proved: The collection fee is $10 up to a debt of $100.04 and 10% above.
- Proved: Each Florida late penalty uses the percentage, ceiling and minimum of its own law.
- Proved: Percentage with a minimum.
