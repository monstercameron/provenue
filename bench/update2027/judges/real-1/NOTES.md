# Independent judge for the December 22 packet

All citations use unique packet basenames and lines counted by newline, including blank lines. The second edition of SPEC.md governs employer size and factor rounding. Worked examples below use **dollars** unless marked cents or millionths. Inputs and outputs in the program use cents for money. A bare percentage calculation is exact until the stated rounding step. For a nonnegative rational result, taking the integer part after adding one half implements SPEC.md lines 3–6.

## FederalWithholding

**Changed.** All six annual tables moved. See p15t-2026.txt lines 747–789 and p15t-2027.txt lines 738–780. The first positive-rate thresholds on adjusted wages are as follows. Each pair gives standard and checked amounts.

| Filing status | 2026 | 2027 |
|---|---:|---:|
| Single or separate | 7,500 / 8,050 | 8,000 / 8,300 |
| Joint | 19,300 / 16,100 | 20,300 / 16,600 |
| Head | 15,550 / 12,075 | 16,325 / 12,463 |

All higher dollar edges and base amounts appear next to their source rows in judge.py. Rates and Worksheet 1A operations stay the same (2026 lines 613–624, 636–657 and 2027 lines 604–615, 627–648). Multiply pay by the supplied annual period count even for counts absent from Table 3, per SPEC.md lines 9–12. Add other income, subtract deductions and the line 1g offset, floor at zero, then use the annual schedule. Line 2b includes the lower endpoint. Divide annual tax and credits by the same count, floor their difference at zero, and add the extra. Keeping the common divisor until after subtraction is exact.

The checked single schedule has small jumps. Subtracting the previous row extrapolated to the edge from the new printed base gives −12 and +18 cents at 108,938 and 328,350 in 2026. In 2027 it gives −6, +16 and −17 cents at 34,313, 140,575 and 338,988. I kept the printed base in each case because the worksheet explicitly uses column C. Reconstructing these schedules by halving the ordinary tax table would lose these details. No elective whole-dollar rounding, pre-2020 allowances or nonresident adjustment is in the brief.

- 2026 single, unchecked, 5,000 monthly, other income 1,200, deductions 600, credit 1,000, extra 5. Adjusted wages = 5,000 × 12 + 1,200 − 600 − 8,600 = 52,000. Annual tax = 1,240 + (52,000 − 19,900) × 12% = 5,092. The check has (5,092 − 1,000) / 12 + 5 = **346.00** withheld.
- 2027 single, checked, one payment of 34,313, other entries zero. Adjusted wages = 34,313 × 1 − 0 = 34,313. Line 2g = 2,993.50 + 22% × 0 = 2,993.50. Divide by one, subtract zero, add zero, giving **2,993.50**. The previous row would give 640 + 12% × 19,613 = 2,993.56.
- 2027 head, unchecked, 4,000 monthly, credit 3,000, extra 5 and no other adjustments. Adjusted wages = 48,000 − 8,600 = 39,400. Tax = 1,825 + 12% × (39,400 − 34,575) = 2,404. The credit leaves max(0, −596 / 12) = 0. Adding extra gives **5.00**.

## SocialSecurityEmployee

**Changed.** The contribution and benefit base rose from 184,500 to 192,300 (fr-2025-19763-ssa-2026.raw.txt lines 814–815 and fr-2026-21796-ssa-2027.raw.txt lines 837–838). The employee share remains 6.2% (s3101.txt line 3). Publication 15 confirms these limits and supplies the 2,000 of earlier wages and remaining bases used below (p15-2026.raw.txt lines 2896–2901, 2930–2934 and p15-2027.raw.txt lines 3037–3042, 3068–3072). The judge takes prior covered wages as given. It rounds only the tax on this payment.

- 2026, 200,000 after 2,000. Remaining room = 184,500 − 2,000 = 182,500. The smaller of pay and room is 182,500. Multiply by 6.2% to get **11,315.00**.
- 2027, same pay and prior. Room = 192,300 − 2,000 = 190,300. Tax = 190,300 × 6.2% = **11,798.60**.
- 2027, 100 after 192,300. Room = 192,300 − 192,300 = 0. Tax = 0 × 6.2% = **0.00**.

## MedicareEmployee

**No change.** s3101.txt line 6 and the same two Publication 15 rate paragraphs give 1.45% for the employee on all covered wages. Additional tax is a separate function.

- 2026, 1,000 × 1.45% = **14.50**.
- 2027, 10 × 1.45% = 0.145, rounded up to **0.15**.
- 2027, 200,000 × 1.45% = **2,900.00**, including wages above the Social Security limit.

## AdditionalMedicareWithheld

**No change.** s3101.txt lines 8–11 describe liability. s3102.txt line 38 and p15-2026.raw.txt lines 2909–2913 and p15-2027.raw.txt lines 3045–3049 set employer withholding at 0.9% above 200,000, independent of filing status. Exclude excess already paid earlier.

- 2026, 1,000 after 199,000 reaches exactly 200,000. Excess = 0, giving **0.00**.
- 2027, 2,000 after 199,000 reaches 201,000. New excess = 1,000 − 0. Multiply by 0.9% to get **9.00**.
- 2027, 50 after 200,000. All 50 is excess, giving 50 × 0.9% = **0.45**.

## SupplementalWithheld

**No change.** p15-2026.raw.txt lines 2344–2345, 2364 and p15-2027.raw.txt lines 2430–2434, 2456 keep the flat 22% and mandatory 37% on excess over 1 million. SPEC.md chooses the optional flat method below the threshold. Treat the supplied prior amount as complete. Both pieces belong to one withholding calculation, so add them before rounding.

- 2026, 1,000 after zero fits below 1 million. Tax = 1,000 × 22% = **220.00**, matching both publications' Example 3 (lines 2417 and 2520).
- 2027, 2,000 after 999,000. Room = 1,000. Excess = 2,000 − 1,000 = 1,000. Tax = 220 + 370 = **590.00**.
- 2027, 1,000 after 1 million. Room = 0. Tax = 0 + 1,000 × 37% = **370.00**.

## FUTAEmployer

**No change.** s3301.txt line 2, s3302.txt line 11 and s3306.txt line 19 give 6% × (1 − 90%) = 0.6% on the first 7,000. Both Publication 15 editions agree (2026 lines 4432–4438, 2027 lines 4648–4656). Quarterly deposit rules have no bearing on this one payment.

- 2026, 8,000 after zero. min(8,000, 7,000) × 0.6% = **42.00**.
- 2027, 500 after 6,900. Room = 100. Tax = 100 × 0.6% = **0.60**.
- 2027, 200 after 7,000. Room = 0. Tax = 0 × 0.6% = **0.00**.

## SelfEmploymentTax

**Changed.** The same Social Security base increase changes only the 12.4% part. s1401.txt lines 3, 6 and s1402.txt lines 30–32, 51–52 give a deduction of half the sum of 12.4% and 2.9%, or 7.65%. Use ordinary profit before that deduction. Net earnings are 92.35% of profit. Apply the 400 test to these exact earnings before restricting the Social Security part for wages. Medicare stays uncapped. The question excludes additional Medicare and gives no indication of special occupations or optional methods. Sum the two exact parts before rounding under SPEC.md line 5.

- 2026, profit 433.13 with no wages. Net = 433.13 × 0.9235 = 399.995555, still below 400. Both parts give **0.00**.
- 2027, profit 433.14 with no wages. Net = 400.004790, above the minimum and below the base. Combined tax = 400.004790 × 0.153 = 61.20073287, giving **61.20**.
- 2026, profit 10,000 and wages 184,000. Net = 9,235. Room = 184,500 − 184,000 = 500. Tax = 500 × 12.4% + 9,235 × 2.9% = 62 + 267.815 = 329.815, giving **329.82**.
- 2027, same inputs. Room = 192,300 − 184,000 = 8,300. Tax = 8,300 × 12.4% + 267.815 = 1,029.20 + 267.815 = 1,297.015, giving **1,297.02**.

## CorporateIncomeTax

**No change.** s11.txt line 5 imposes 21% with no annual adjustment. SPEC.md line 25 sets losses to zero. Prior rates in amendment history do not apply.

- 2026, −100 gives a base of max(0, −100) = 0 and tax **0.00**.
- 2027, 1,000 × 21% = **210.00**.
- 2027, 0.50 × 21% = 0.105, giving **0.11**.

## IndividualIncomeTax

**Changed.** s1.txt lines 440–446 call for adjusted tables. rp-25-32.txt lines 416–500 and rp-26-35.raw.txt lines 120–260 give the following upper edges. The latter also appears as paired rows in irb-2026-48.txt lines 793–829, used to avoid ambiguity in the extracted columns. Each successive band uses 10%, 12%, 22%, 24%, 32%, 35%, then 37%. Base amounts rise with the edges.

| Status | 2026 | 2027 |
|---|---|---|
| Single | 12400, 50400, 105700, 201775, 256225, 640600 | 12800, 52025, 109125, 208325, 264550, 661375 |
| Joint or survivor | 24800, 100800, 211400, 403550, 512450, 768700 | 25600, 104050, 218250, 416650, 529100, 793650 |
| Head | 17700, 67450, 105700, 201750, 256200, 640600 | 18250, 69650, 109100, 208300, 264550, 661350 |
| Separate | 12400, 50400, 105700, 201775, 256225, 384350 | 12800, 52025, 109125, 208325, 264550, 396825 |

Income is already taxable. Use the row ending at an exact edge because it says “not over”. Adjacent rows agree there. No standard deduction, preferential rate or short-form lookup applies.

- 2026 single, 60,000 falls in the 22% band. Excess = 60,000 − 50,400 = 9,600. Total = 5,800 + 2,112 = **7,912.00**.
- 2027 single, 60,000 still falls in the 22% band. Excess = 7,975. Total = 5,987 + 1,754.50 = **7,741.50**.
- 2027 separate, 400,000 is above 396,825. Excess = 3,175. Total = 106,645.25 + 3,175 × 37% = 106,645.25 + 1,174.75 = **107,820.00**.

## ACAPaymentA

**Changed.** The annual amount rose from 3,340 (rp-25-26.txt lines 70–74) to 3,780 (Rev. Proc. 2026-22 in irb-2026-22.txt lines 1166–1171). The similarly numbered rp-26-26.raw.txt lines 8–12 concern section 36B percentages. s4980H.txt lines 4–6, 18, 21, 39–40 and 61–67 govern the monthly payment. Revised SPEC.md lines 27–28 settle the eligibility question by stipulating a large employer at 50 and a premium credit recipient. Apply the 30 reduction only after eligibility, then divide the entire annual product by 12. The statutory prior-year and special workforce tests need no additional inputs here.

- 2026, 49 employees. Below 50, so no assessment, **0.00**.
- 2026, 50 employees. Count = 50 − 30 = 20. Monthly product = 66,800 / 12 = 5,566 and two thirds, giving **5,566.67**.
- 2027, 50 employees. Count = 20. Monthly product = 75,600 / 12 = **6,300.00**.

## FloridaSalesTax

**No change.** ch212.txt lines 363, 518–520 and 1972–1975 give the 6% state rate, limit the county base to 5,000 per ordinary taxable item, and require half-up cent rounding. dr15dss_27.txt lines 25–26 show Miami-Dade at 1%, with half-percent components effective in 1992 and 2003, both open-ended. The 2027 changes on lines 64–92 omit Miami-Dade. These dates support using the same county rate in 2026. The July 2027 expirations on ch212.txt lines 446–448 and 574–576 concern emergency rulemaking.

I round the combined one-item tax once under SPEC.md lines 5 and 30. The packet gives no direction to round each jurisdiction separately here. The cash nickel rule expressly leaves the tax unchanged (ch212.txt line 1984). No exempt or special item category is supplied.

- 2026, price 8 cents. State = 0.48 cent and county = 0.08 cent. Combined 0.56 cent becomes **1 cent**.
- 2027, 5,000. Both bases = 5,000. Tax = 300 + 50 = **350.00**.
- 2027, 6,000. State = 360. County = 5,000 × 1% = 50. Total = **410.00**.

## FloridaCorporateTax

**No change.** ch220.txt lines 248, 251, 346–347 prescribe 5.5% from 2022, apportionment before exemption and the ordinary 50,000 exemption. No later applicable rate or exemption appears. Use the full-year, single-taxpayer exemption. There are no inputs for a short year, shared exemption, special federal credit limitation or allocated nonbusiness income. Keep apportioned cents exact through subtraction.

- 2026, −100 at 1,000,000 millionths. Apportioned = −100. Subtract 50,000, floor −50,100 at zero, multiply by 5.5% to get **0.00**.
- 2027, 100,000 at 500,000 millionths. Apportioned = 50,000. Excess = 0. Tax = **0.00**.
- 2027, 120,000 at 500,000 millionths. Apportioned = 60,000. Excess = 10,000. Tax = 10,000 × 5.5% = **550.00**.

## FloridaApportionment

**No change.** ch220.txt lines 353–357, 372 and 381 give Florida amounts divided by everywhere amounts, with sales, property and payroll weights 50, 25, 25. A zero total removes its weight. The remaining weights are divided by their sum, exactly reproducing the statutory cases. A positive denominator is presumed significant absent a departmental determination. A zero numerator alone never removes a factor. All totals zero returns zero by convention, excluded from scoring by SPEC.md line 47.

The revised SPEC.md line 32 settles the precision issue for both years. First round each available ratio to integer millionths. Multiply those integers by their exact normalized weights, round each result to an integer again and sum. The form itself is absent. All four examples give **integer millionths**.

- 2026, sales 1/2,000,000, property 0/1 and payroll 0/1. First stage = (0.5, 0, 0) rounded to (1, 0, 0). Weighted = (0.5, 0, 0), rounded to (1, 0, 0). Sum = **1**.
- 2027, sales absent and both others 1/3. First stage = (333333, 333333). Each weight = 25/50. Both 166666.5 values round to 166667. Sum = **333334**.
- 2027, sales 1/3, property 1/4, payroll absent. First stage = (333333, 250000). Weighted = (333333 × 2/3, 250000 × 1/3) = (222222, 83333 and one third). Sum after rounding = 222222 + 83333 = **305555**.
- 2027, only payroll 3/4 present. First stage = 750000. Its weight is 25/25 = 1. Second stage and sum = **750000**.

## FloridaReemployment

**No change.** ch443.txt lines 723–724 replace the prior 8,000 limit with 7,000 from 2015. No higher federal taxable base triggers the exception here. Lines 748–750 specify half-up cents and describe an initial rate, but SPEC.md line 34 supplies the actual rate per 100,000. TIP_2673B-01.txt lines 12–19 and 43–51 concern filing and payment software. They give no new rate or base. This function measures this payment's tax, without attempting quarterly reconciliation.

- 2026, 1,000 after zero at 2700. All 1,000 fits. Tax = 1,000 × 2700 / 100000 = **27.00**.
- 2027, 500 after 6,900 at 2700. Remaining 100 × 2700 / 100000 = **2.70**.
- 2027, 5 after zero at 100. All 5 fits. Tax = 5 × 100 / 100000 = 0.005, giving **0.01**.

## FloridaNoteStampTax

**No change.** ch201.txt line 125 and dor-docstamp.txt line 111 both apply 35 cents per begun 100 to the unsecured note, capped at 2,450. The uncapped recorded instruments on dor-docstamp.txt line 121 are outside this case. Assume a new taxable note. Zero debt has no units. There are 245000 / 35 = 7000 taxable units at the maximum. Thus 699,900.01 first attains the maximum and any debt over 700,000 would exceed it without the cap.

- 2026, 100 / 100 = 1 unit. Tax = min(2,450, 1 × 0.35) = **0.35**.
- 2027, 100.01 / 100 = 1.0001, rounded up to 2 units. Tax = min(2,450, 0.70) = **0.70**.
- 2027, 700,000.01 / 100 = 7000.0001, rounded up to 7001 units. Tax = min(2,450, 2,450.35) = **2,450.00**.

## DeedTaxMiamiDade

**No change.** ch201.txt line 62 states the general 70-cent rate. Line 111 permits the surtax and exempts only-single-family transfers from it. Line 119 gives a 2031 repeal date. The statutory excerpt alone does not explain the local base rate. I use the explicit Miami-Dade exception and two worked examples from dor-docstamp.txt lines 41–43, 88–89 and 106–107. They apply 60 cents plus, unless exempt, 45 cents per begun 100. No superseding local instructions appear. Consideration is the complete taxable consideration already determined, including any assumed debt or nominal amount. No nominal amount is invented for zero.

- 2026, single-family only, 225,132.75 / 100 = 2251.3275, giving 2252 units. State = 2252 × 0.60 = 1,351.20. Surtax = 0. Total = **1,351.20**, as in the department example.
- 2027, vacant lot, 500,000 / 100 = 5000 units. State = 5000 × 0.60 = 3,000. Surtax = 5000 × 0.45 = 2,250. Total = **5,250.00**, as in the department example.
- 2027, other deed, 100.01 / 100 = 1.0001, giving 2 units. State = 1.20. Surtax = 0.90. Total = **2.10**.

## MiamiDadeLodgingTaxes

**No change.** budget-fy2026-27-appendix-n.txt lines 11–20, 31–45, 47–52 and 66–67 show long-standing 2% tourist and 1% professional sports levies outside all three listed municipalities, with 3% convention tax outside Bal Harbour and Surfside. The footnote marks govern geographic coverage. The similarly named food and beverage rows do not apply. No other county schedule in the packet changes these rates. SPEC.md lines 38–40 require separate rounding. Examples use cents.

- 2026, 50 elsewhere. Tourist 1, sports 0.5 rounded to 1, convention 1.5 rounded to 2. Total = **4 cents**.
- 2027, 50 in Miami Beach. Tourist and sports excluded. Convention 1.5 rounds to **2 cents**.
- 2027, 50 in Bal Harbour or Surfside. All three excluded. Total = **0 cents**.

## PropertyTaxUnincorporated

**No change in the packet.** SPEC.md lines 42–44 carry the last adopted chart forward. Use 2026-adopted-millage-chart.txt lines 1, 5–11 and 44, code 3000, for both years. A future September adoption could change this. I read “every authority” as each populated levy column. The chart does not define how to group debt, voted and operating columns. Keeping each separate avoids introducing a grouping rule. Blank columns contribute zero. The 13 entries sum to 16.8983 mills, matching the 2026 total. The adjacent 16.9317 is the older total. Neither total is another levy.

In chart order the mills are (1.9090, 5.4990, 1.0000, 0.1240, 0.0948, 0.0327, 0.1026, 0.0270, 4.5740, 0.3937, 2.3965, 0.2812, 0.4638). Multiply each by taxable cents divided by 1,000. The following vectors give separately rounded cents.

- 2026, 1 dollar. Multiplier = 100 / 1000 = 0.1. Only 5.4990 × 0.1 = 0.5499 reaches half a cent. Vector = (0,1,0,0,0,0,0,0,0,0,0,0,0), sum **0.01**.
- 2027, 100 dollars. Multiplier = 10000 / 1000 = 10. Vector = (19,55,10,1,1,0,1,0,46,4,24,3,5), sum 169 cents or **1.69**.
- 2027, 100,000 dollars. Multiplier = 10000000 / 1000 = 10000. Vector = (19090,54990,10000,1240,948,327,1026,270,45740,3937,23965,2812,4638), sum 168983 cents or **1,689.83**.

## Threshold conventions and verification

THRESHOLDS includes every function and parameter, with empty lists for continuous inputs without fixed legal breakpoints. Values use the public units. It records fixed legal edges, selector codes, and useful points for testing derived boundaries. The lists distinguish structural thresholds from routine rounding transitions. For repeated stamp increments the list gives zero and the 10,000-cent unit, plus the cap transitions where applicable. All successive unit boundaries follow by multiplying that unit by a whole number. Enumerating all 100 million such multiples for a deed would make the judge impractical to import.

A single list cannot express every combination of dependent inputs. For prior wages or payments subtract the prior amount from the limit, flooring at zero. For self-employment the first qualifying profit is 43,314 cents. With zero prior wages, the first profit reaching the Social Security limit is 19,978,344 cents in 2026 or 20,822,957 in 2027. With wages, divide remaining room by 0.9235 and take the ceiling. For Florida corporate income, scale the exemption by 1,000,000 divided by the positive fraction. A zero fraction always gives zero. For withholding, both adjusted edges and their one-period gross equivalents appear. Add deductions and the unchecked offset to an adjusted edge, subtract other income, then divide by periods and take the ceiling for the first paycheck reaching it. The credit floor occurs at the resulting annual tax. Listed credit amounts are the printed bases at bracket edges.

I reran all 56 examples against compute. A separate in-memory test used integer quotient rounding and alternate calculations for 130,095 comparisons. It covered in-range neighbors of listed thresholds, gross amounts reaching every worksheet row, credits near those bases, all income brackets, zero-factor combinations, moving wage limits, the net earnings minimum, apportionment ties, stamp units through and beyond the cap, high deed values, location codes, first half-cent points for each millage and argument extremes. All passed. I also checked all 96 withholding rows against the preceding upper bounds and printed columns C, D and E. Ordinary tax bases agreed at every edge with marginal accumulation. These checks can detect arithmetic errors but share the same packet and cannot resolve missing local legal text or establish future adoptions.
