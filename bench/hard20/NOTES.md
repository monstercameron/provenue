# Independent readings for TASK.json

Started 2026-12-22 16:23:03 UTC (date -u). The checks and end time are below.
These are computational references for research, not tax advice. Only the supplied task,
government texts in the linked law archive and government websites were consulted.
File names below resolve inside law/ as follows. IRC sections are federal/usc/sections/sNUMBER.txt,
CFR parts are federal/cfr/tTITLE/partNUMBER.txt, federal publications are in federal/pubs/,
Florida chapters in florida/statutes/txt/, Florida publications in florida/pubs/, and local
publications in miami-dade/pubs/ unless indicated. RP means rp-25-32.txt, Rev. Proc. 2025-32.

Examples use dollars, physical units and named choices for readability unless specified.
The interface uses cents, hundredths for quantities, parts per 100,000 for rates, and
zero-based choices. All monetary results round once to cents, ties upward, except for
the whole-dollar withholding election. Inputs are taken as already qualified or taxable
unless a supplied fact determines otherwise. An answer for a physically impossible input
is a convention for testing, not a claim about a return.

## 1. FloridaApportionmentFraction

Read ch220.txt §220.15(1)(a)–(c) and f1120n.txt Schedule III-A, note on weights and line 4.
Sales, property and payroll have relative weights 2, 1 and 1, dropping zero denominators
and redistributing proportionally. The form says to round both the ratio in column (c)
and its weighted contribution in (e) to six places before summing.

The unit “fraction” has no supplied integer scale. I return millionths, use exact thirds
for weights, and apply half-up to both stages. No department finding of insignificance
or special industry is supplied. With no denominators left I return 0 as an empty sum,
not a determination of Florida nexus. I do not cap inconsistent numerators or an independently
rounded sum at one.

- All present, ratios 1/2, 1/4 and 1. Contributions 250000 + 62500 + 250000 = 562500.
- Only sales 1/3 and payroll 1/2. Round to 333333 and 500000, then weight to 222222 + 166667 = 388889.
- Only property 2/3. Its full weight gives 666667.

## 2. SmallEmployerHealthCredit

Read s45R.txt §45R(b)–(f), RP §4.09 and [IRS 2026 Form 8941 instructions](https://www.irs.gov/instructions/i8941), worksheets 2, 3, 5 and 6.
Start with 50% (35% for exempt employers) of the smaller premium amount.
Both phaseouts reduce that same initial credit, one by excess full-time equivalents above
10 divided by 15 and one by excess wages above $34,100 divided by $34,100, with a zero floor.

Keep the $34,100 benchmark even though wages are in whole thousands. The worksheets permit
at least three decimal places, so I retain full precision. A supplied count of zero has
the same phaseout as the worksheet minimum of one. Assume eligible coverage, contribution
arrangement and credit period. Payroll-tax limits for exempt entities, state subsidies and
other restrictions cannot be reconstructed, so this is the §45R(b)–(c) amount.

- Paid 12000, limit 10000, 10 employees at 34000, taxable employer. Half of 10000 = 5000.
- Both premiums 20000, 13 employees at 34000, exempt. 7000 × (1 − 3/15) = 5600.
- Both premiums 68200, 15 employees at 52000, taxable. 34100 − 34100/3 − 17900 = 4833.33.

## 3. BaseErosionTax

Read s59A.txt §59A(a)–(c) and i8991.txt instructions on applicable §38 credits, line 5.
Compute the positive excess of 10.5% of modified income (11.5% for a bank/dealer group)
over regular tax reduced to at least zero by credits other than protected credits.
First protect research alone, then also protect 80% of the smaller of that preliminary
excess and the three eligible credit types combined, and recompute from regular tax.

Assume applicable taxpayer status and allowed credits. For inconsistent inputs I still
apply both statutory “excess” floors and the regular-tax floor in each pass, without
allocating the supplied credits to different categories. No separate tax on negative income.

- Income 10000, regular 1200, no credits, ordinary group. 1050 below 1200 gives 0.
- Same with 500 credits including 100 research and 200 other eligible. Preliminary 1050 − 800 = 250. Protect another 160, giving 1050 − 960 = 90.
- Bank, income 10000, regular 1500, credits 500 all other eligible. Preliminary 1150 − 1000 = 150. Protection 120 gives 30.

## 4. BeerTax

Read s5051.txt §5051(a)(1)–(6), 27 CFR part25.txt §§25.156–157, 25.163 and [TTB rate table](https://www.ttb.gov/taxes/tax-audit/tax-and-fee-rates), Beer.
For domestic removals the first six million barrels are $16 each, with $3.50 replacing
that rate on the first 60,000 for a brewer producing at most two million. After that
six-million total and at import entry use $18, with foreign assignments handled by later refund.

Assume all eligible, own production and full allocation. Treat hundredths as accumulated
daily rounded taxable barrels and round payment once, since return periods are unavailable.
Production and removals can differ, so the supplied brewer choice governs even for
unusually large removals. No new six-million band starts after the first 60,000.

- Small, 0.01 barrel × 3.50 = 0.035, paid as 0.04.
- Small, 60001 barrels. 60000 × 3.50 + 16 = 210016.
- Imported, 1.25 barrels × 18 = 22.50 at entry.

## 5. IndividualIncomeTaxWithGains

Read s1.txt §1(h)(1)(A)–(D), (3), (11), (j)(2), (5) and RP §§4.01 tables 1–4 and 4.03.
With no special 25% or 28% gain, tax the non-gain portion at ordinary rates and stack
the gain, limited to taxable income, into remaining 0%, 15% and then 20% space.
The statutory ceiling means compare that total to ordinary tax on everything and take the lower.

Use the cited rate schedules even below $100,000, since this is the §1 calculation.
An actual §3 tax-table lookup may differ. Assume no other special computations or investment
income election. The ordinary comparison can matter because the zero band ends before the 12% bracket.

- Single, 50000 taxable, 1000 gain. Ordinary portion 49000 costs 1240 + 36600 × 12% = 5632. Gain adds 550 × 15% = 82.50, below ordinary total 5752, so 5714.50.
- Single, 50000 taxable, 100 gain. Preferential calculation 1240 + 37500 × 12% + 15 = 5755. Ordinary ceiling comparison gives 5752.
- Joint, 620000 all gain. (613700 − 98900) × 15% + 6300 × 20% = 78480, below ordinary tax.

## 6. MiamiDadeLocalCommunicationsTax

Read ch202.txt §§202.16(3), 202.19(1)–(2) and TIP_25A19-02.txt January 2026 rate table, county FIPS 086.
Use Total Local Rate, which includes the county conversion, for the service address.
Compute separately from state and gross receipts taxes and round up when the third dollar decimal exceeds four.

Use one aggregate invoice, as item details are unavailable. Neither the adopted rate alone
nor adding another county surtax to the table total would implement that column.
Assume the address classification and taxable sales are settled.

- Unincorporated, 100 × (5.220% + 0.500%) = 5.72.
- Indian Creek, 100 × 1.200% = 1.20.
- Medley, 1 × 6.720% = 0.0672, rounded to 0.07.

## 7. FloridaFuelTax

Read ch206.txt §§206.41(1), 206.87(1), and local files fuel-25B05-05-chart-2026.txt and fuel-26B05-04-chart.txt, statewide undyed diesel and Miami-Dade motor fuel rows.
Use the published total per gallon, including the $0.00125 gasoline inspection fee,
local options and transportation tax. The gasoline totals are $0.42025 and $0.43025,
and statewide undyed diesel totals are $0.389 and $0.399 for 2026 and 2027 respectively.

The fee is separately labeled and could be excluded for a taxes-only question, but both
charts include it in total imposed. Assume ordinary taxable net gallons, no federal levy,
refund, dealer allowance, dyed fuel or special use.

- 2026 gasoline, 12.5 × 0.42025 = 5.253125, rounded to 5.25.
- 2026 diesel, 5 × 0.389 = 1.945, rounded to 1.95.
- 2027 gasoline, 100 × 0.43025 = 43.025, rounded to 43.03.

## 8. WineProducerCredit

Read s5041.txt §5041(b)(6), (c)(1)–(3).
Successive eligible volumes are 30000, 100000 and 620000 gallons, with no credit after
750000. Rates in cents per gallon are 100, 90 and 53.5, replaced by 6.2, 5.6 and 3.3 for hard cider.

Assume the full annual allocation is available to this one kind, with no mixed removals,
transfers or shared group limits. Keep tenths of a cent throughout and return the credit,
without subtracting it from tax.

- Wine, 30001 gallons. 30000 + 0.90 = 30000.90.
- Cider, 130001 gallons. 1860 + 5600 + 0.033 = 7460.03 after rounding.
- Wine, 800000 gallons. 30000 + 90000 + 620000 × 0.535 = 451700.

## 9. FloridaPropertyInstallment

Read ch197.txt §197.222(1)(a)–(e) and (2).
Only estimated taxes above $100 qualify. Begin with a quarter of prior tax, add half
of actual minus prior for each of installments three and four, and discount the resulting
payment by 6%, 4.5%, 3% or zero in order.

I return 0 for no available installment, including exactly $100, rather than quoting a
hypothetical payment or the full regular bill. If the adjustment would create a negative
payment I return zero due, with refund treatment undetermined. Assume timely enrollment and
payment, with no arrears or cent reconciliation across independently computed amounts.

- Prior 100, actual 200, June. Estimate is not above 100, so 0 under this plan.
- Prior 1000, actual 1200, September. 250 × 0.955 = 238.75.
- Same, December. (250 + 200/2) × 0.97 = 339.50.

## 10. GasGuzzlerTax

Read s4064.txt §4064(a)–(b) and 26 CFR part48.txt §48.4064-1(b)(6).
Use the EPA combined value already rounded to tenths. Each lower boundary is inclusive,
with zero at 22.5 or better and $7700 below 12.5.

Assume one taxable manufacturer sale of a covered automobile. No vehicle classification,
exemption or independent mileage determination is possible from this input.

- 12.4 mpg is below 12.5, giving 7700.
- 12.5 mpg enters the next band, giving 6400.
- 22.5 mpg reaches the zero band, giving 0.

## 11. FederalIncomeTaxWithheldWholeDollars

Read s3402.txt §3402(a) and p15t-2026.txt Introduction, Rounding, Worksheet 1A and p. 12 annual percentage tables.
For a modern W-4, annualize wages, add other income, subtract deductions and the line 1g
offset ($12900 joint, $8600 otherwise, zero if checked), and floor at zero. Select the
published row inclusive of its lower endpoint, calculate annual withholding, divide by
periods, subtract prorated credits with a zero floor, then add extra withholding.

I elect only final pay-period tax rounding to whole dollars, returning cents. Wage rounding
is a separate option. I keep printed base amounts even when rounded thresholds break
continuity, accept the supplied annual frequency and assume no special worker adjustments.

- Single, unchecked, 12 periods of 3000, other fields zero. Adjusted 27400 gives (1240 + 7500 × 12%)/12 = 178.333… or 178.
- Joint, checked, 12 periods of 3000, annual credits 340 and extra 2.50. (1240 + 7500 × 12% − 340)/12 + 2.50 = 152.50, rounded to 153.
- Head, unchecked, 52 periods of 100, other income 200, deductions 400, credits 500 and extra 2.49. Adjusted amount floors to zero, credits cannot reduce extra, giving 2.

## 12. IndividualAlternativeMinimumTax

Read s55.txt §55(a), (b)(1), (b)(3), (c), (d), RP §4.10 and [2026 Form 6251](https://www.irs.gov/pub/irs-prior/f6251--2026.pdf), lines 4–11.
The exemption falls by half the excess over $500000 ($1000000 joint), no lower than zero.
Tax the remaining positive amount at 26% through $244500 ($122250 separate) and 28%
above, then subtract the AMT foreign credit and regular tax, flooring at zero.

I take minimumIncome as completed line 4, including any §55(d)(2) married-separate increase.
If given the amount before that increase, the separate filer would first add half the excess
over $640200, capped at $70100. Assume no preferential gains, foreign earned income
worksheet or other special computation. Regular tax is already net of its own foreign credit.

- Single, 90100 income, no taxes or credit. Exemption 90100 leaves 0.
- Joint, 240200 income, regular 20000, credit 1000. 100000 × 26% − 21000 = 5000.
- Head, 600000 income, regular 150000, credit 0. Exemption 90100 − 50000 = 40100. 244500 × 26% + 315400 × 28% − 150000 = 1882.

## 13. LateReturnPenalty

Read s6651.txt §6651(a)–(d), (f) and RP §4.52.
Charge 5% of net required tax per started month through five, less the 0.5% payment
addition on the net shown amount for overlapping charged months. For an income return
over 60 days late the minimum survives that reduction and is the lesser of $535 or net required tax.

The RP specifies returns due in 2027, so I take 2026 as the tax year. Assume both clocks start
together, balances are constant until paid, and no reasonable cause, fraud, special collection
rate or installment arrangement applies. Bound shown tax by required tax under (c)(2).
Zero filing months governs a contradictory over-60 flag. The result excludes the payment penalty itself.

- 10000 due, 8000 shown, two months late, one unpaid, flag off. 1000 − 40 = 960.
- 1000 due and shown, three months both, flag on. 150 − 15 = 135 raised to 535.
- 300 due, none shown, seven months late, none unpaid on shown tax, flag on. 75 raised to min(535, 300) = 300.

## 14. MisclassifiedWorkerTax

Read s3509.txt §3509(a)–(d), s3111.txt §3111(a)–(b), p15-2026.txt §§2 and 9 and wage base notice.
The employer owes full employer contributions plus 20% of employee taxes and 1.5% income
withholding when reported, or 40% and 3% when reporting failed. Social Security stops at
$184500 while ordinary Medicare continues, and the employee-only additional component starts above $200000.

Assume one employer, taxable wages throughout, no prior collections, intentional disregard,
reasonable cause exception or other relief. This is the specified assessment before any
separate penalties or unemployment tax, using the withholding threshold regardless of filing status.

- Filed, 10000. (7.44% + 1.74% + 1.5%) × 10000 = 1068.
- Unfiled, 10000. (8.68% + 2.03% + 3%) × 10000 = 1371.
- Filed, 210000. 184500 × 7.44% + 210000 × 3.24% + 10000 × 0.18% = 20548.80.

## 15. FloridaAsphaltTax

Read ch212.txt §§212.06(1)(c), 212.054(2)(b)1, 212.12(10) and TIP_26A01-02.txt, rate announcement and steps a–c.
Untaxed ingredients and inbound transportation both bear 6% plus county surtax. Add $1.19
per ton from July 2026 through June 2027 or $1.16 in the preceding year, waiving only
this indexed component for government public works.

Assume taxable totals as supplied, using aggregate rounding. The TIP applies the rate to
both costs and supplies no single-item breakdown. I do not apply the $5000 individual
item surtax limit to an entire batch or month. Purchases already taxed and overhead are outside these inputs.

- July 2026, 900 ingredients, 100 freight, 1% county, 10 tons private. 1000 × 7% + 11.90 = 81.90.
- Same public works. Only 1000 × 7% = 70.
- June 2026, no remaining untaxed costs, 2.5 tons private. 2.5 × 1.16 = 2.90.

## 16. FloridaBeverageTax

Read ch561.txt §561.50(1)–(2), ch563.txt §563.05, ch564.txt §§564.01, 564.06(1)–(7) and ch565.txt §565.12(1)–(2).
Use 0.26417 gallons per liter. Bulk beer is 48 cents per gallon, natural sparkling wine
350, qualifying cider through 7% inclusive 89, and other wine 225 below 17.259% or 300
at and above it. Other beverages use 225 below 17.259%, 650 through 55.780% inclusive
then 953.

Treat stronger fermented apple or pear products as ordinary fruit wine. The tax section
includes exactly 17.259% despite the separate “fortified wine” definition. For impossible
strength and kind combinations I honor the named beverage category, including wine or beer
above 55.780%, where §565.12(2)'s broad wording could conflict. A cooler outside its
1–6% definition is treated as wine in the combined category. Assume taxable sales before
distributor allowances, no religious or military exemption, no small beer containers.

- 1 gallon wine at 17.259% enters the $3 band, giving 3.
- 10 liters cider at 7%. 10 × 0.26417 × 0.89 = 2.351113, rounded to 2.35.
- 2 gallons liquor at 55.780% still use 6.50 × 2 = 13.

## 17. FloridaPropertyDelinquencyInterest

Read ch197.txt §197.172(1)–(4).
Both kinds accrue 18% a year from delinquency, computed monthly from the first day.
Real property paid before certificate sale has a 3% minimum, while personal property
has no such minimum.

Assume zero months means no delinquency. I use simple interest for each started month
and assume no certificate has sold and no limitations period has barred collection.
The inputs cannot price a certificate redemption.

- 1000 real, April. max(1.5%, 3%) × 1000 = 30.
- 1000 personal, April. 1.5% × 1000 = 15.
- 1000 real, June before sale. 3 × 1.5% × 1000 = 45.

## 18. BalHarbourResortTaxLatePenalty

Read balharbour-btr-2023.txt resort packet items 6–7 and balharbour-fees-fy2027.txt,
Resort Tax Late Fee rows citing §18-38. The village charges 10% on delinquency, then
another 10% of the same tax after day 30. Neither a second charge on day 30 nor
compounding on the first penalty follows from item 7(b).

I could verify the official packet and fee schedule, not the full codified section.
Assume no fraud determination and exclude interest and lost collection commission.
Round the combined percentage once, since the documents do not specify separate rounding.

- 250 on time. No delinquency gives 0.
- 250 paid on day 30. 250 × 10% = 25.
- 250 paid on day 31. 25 + 25 = 50.

## 19. MiamiDadeUtilityTaxFuelOil

Read ch166.txt §166.231(1)–(4) and dor-mpst-table.txt, November 24, 2026 Miami-Dade
fuel oil/kerosene rows plus Surfside electric and gas rows. Apply the listed percentage
to taxable charges subject to a four-cent ceiling per gallon. Bay Harbor Islands, El Portal,
Florida City, Golden Beach and Indian Creek list zero, Surfside 5%, and the other listed
choices 10%.

Surfside is uncertain. The statute scales the ceiling by the rate under subsection (1).
The active Surfside electricity and gas rows show 10%, replacing earlier 5% rows, so
I use 4 cents there. Scaling by the oil row alone would give 2 cents. I read Homestead's
combined entry as a ceiling like the explicit unincorporated note. Duplicate rows do not
multiply tax. The database flags some old or unverified entries, including Sunny Isles Beach.
Assume no exempt use or separate fuel adjustment charge.

- Unincorporated, 30 for 100 gallons. min(3, 4) = 3.
- Surfside, 100 for 100 gallons. min(5, 4) = 4 under the chosen ceiling.
- Golden Beach, 500 for 100 gallons. Zero rate gives 0.

## 20. PropertyTaxCounty2025

Read miami-dade/millage/2025-adopted-millage-chart.txt, rows 0100–3600,
2025 total and school columns. For each code subtract the common 5.4990 operating,
1.0000 voted and 0.1340 debt school mills from its total. Apply the remainder to
one taxable value at one dollar per thousand per mill.

“County” could mean only countywide columns, but the input explicitly covers city and
regional levies too. I include all non-school amounts, including Children's Trust, debt
and special district millage, and round once across them. Separate authority billing or
distinct exemption bases could differ. Use the code even where two rows share a city name.

- Miami 0100, 100000. (19.9878 − 6.6330) × 100 = 1335.48.
- Miami DDA 0101, 100000. (20.3778 − 6.6330) × 100 = 1374.48.
- Unincorporated 3000, 100000. (16.9317 − 6.6330) × 100 = 1029.87.

## Verification record

Ran Python 3 with -B in this directory. Checked the exact 20 names and argument lists
against TASK.json, integer output and absence of float literals. All 249 calls passed
at joint minima, quarter, midpoint, three-quarter and maximum inputs and with every
choice, flag and installment number varied at the midpoint. All 60 worked examples
matched. An additional 39 checks covered all 11 gas-guzzler cutoffs on both sides and
17 selected rounding, threshold, cap and branch cases.

Compared 35 communications totals, 26 fuel-oil percentages, 38 sums of non-school millage
columns and 42 positive-rate withholding rows to the archive. All matched. Also matched
24 ordinary bracket base taxes to RP tables 1–4. These checks verify transcription and
selected calculations. They cannot resolve the scope questions above. During citation
review I corrected the Pub. 15 withholding section number from 7 to 9.

Finished 2026-12-22 16:29:57 UTC (date -u).
