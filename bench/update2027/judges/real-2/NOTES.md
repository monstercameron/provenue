# Judge notes

Run `python3 check.py` (table continuity, tables against the publication text, random inputs, examples) and
`python3 check_wb.py` (withholding against the printed wage bracket tables: 4,326 cells for 2026 and 4,218 for 2027,
0 mismatches within half a dollar at the range midpoint).

## 2026 to 2027, function by function

| Function | Change | Source / why |
|---|---|---|
| FederalWithholding | **New rate schedules** (all six). Step 1g (12,900 / 8,600) unchanged | p15t-2027.txt, p. 10 and 12 |
| SocialSecurityEmployee | **Wage base 184,500 -> 192,300**; rate 6.2% unchanged | SSA notices 2026, 2027; p15-2027 |
| MedicareEmployee | No change (1.45%) | s3101; p15-2027 "unchanged from 2026" |
| AdditionalMedicareWithheld | No change (0.9% over 200,000) | s3101 (not indexed); p15-2027 line 3046 |
| SupplementalWithheld | No change (22%, 37% over 1,000,000) | p15-2027 line 176 |
| FUTAEmployer | No change (0.6% on 7,000) | s3301, s3302, s3306; p15-2027 line 4647 |
| SelfEmploymentTax | **Wage base 192,300**; rates, 92.35%, 400 floor unchanged | SSA 2027; s1401, s1402 |
| CorporateIncomeTax | No change (21%) | s11; nothing newer in the packet |
| IndividualIncomeTax | **New bracket edges** (all four statuses) | irb-2026-48 (Rev. Proc. 2026-35), same figures as rp-26-35.raw |
| ACAPaymentA | **3,340 -> 3,780 a year** | rp-25-26; irb-2026-22 (Rev. Proc. 2026-22) |
| FloridaSalesTax | No change (6% + 1%, surtax on first 5,000) | dr15dss_27: no Miami-Dade change listed |
| FloridaCorporateTax | No change (5.5%, 50,000 exemption) | ch220; no newer rule |
| FloridaApportionment | No change (50/25/25) | ch220 s. 220.15 |
| FloridaReemployment | No change (7,000 base; rate is an argument) | ch443 s. 443.1217. TIP 26(73B)-01 is only a new filing system |
| FloridaNoteStampTax | No change | ch201 s. 201.08 |
| DeedTaxMiamiDade | No change (60 + 45 cents) | dor-docstamp; ch201 |
| MiamiDadeLodgingTaxes | No change (2%, 1%, 3%) | budget appendix N, FY 2026-27 |
| PropertyTaxUnincorporated | No change: the 2026 adopted chart stays until September 2027 | SPEC; millage chart |

Published items that change none of the 18: Rev. Proc. 2026-26 (premium tax credit percentages), Notice 2026-66,
Notice 2026-69, TD 10057, REG-117199-25, Florida TIP.

## Hand examples

Dollars. "26/27" gives both years where they differ.

**FederalWithholding A**: 2,000 wages, 26 periods, single, Step 2 off. Annual 52,000; less 8,600 = 43,400.
2026 row 19,900: 1,240 + 12% x 23,500 = 4,060; /26 = 156.1538 -> **156.15**.
2027 row 20,800: 1,280 + 12% x 22,600 = 3,992; /26 = 153.5385 -> **153.54**.

**B**: 5,000, 24 periods, joint, credits 2,000, extra 10. Annual 120,000; less 12,900 = 107,100.
2026: 2,480 + 12% x 63,000 = 10,040; /24 = 418.3333; less 83.3333 = 335; +10 = **345.00**.
2027: 2,560 + 12% x 61,200 = 9,904; /24 = 412.6667; less 83.3333 = 329.3333; +10 = **339.33**.

**C**: 3,000, 12 periods, single, Step 2 on. Annual 36,000, nothing subtracted.
2026: 2,900 + 22% x (36,000-33,250) = 3,505; /12 = **292.08**.
2027: 2,993.50 + 22% x (36,000-34,313) = 3,364.64; /12 = 280.3867 -> **280.39**.

**SocialSecurityEmployee**: 10,000 wages, ytd 180,000. 2026: 4,500 left x 6.2% = **279.00**. 2027: 12,300 left, so all
10,000 taxed = **620.00**.
**MedicareEmployee**: 1,234.56 x 1.45% = 17.9011 -> **17.90**.
**AdditionalMedicareWithheld**: ytd 190,000, wages 15,000: 5,000 over x 0.9% = **45.00**.
**SupplementalWithheld**: payment 300,000, ytd 900,000: 100,000 x 22% + 200,000 x 37% = **96,000.00**.
**FUTAEmployer**: wages 5,000, ytd 4,000: 3,000 x 0.6% = **18.00**.

**SelfEmploymentTax**: profit 100,000, no wages: net earnings 92,350; 12.4% = 11,451.40; 2.9% = 2,678.15; **14,129.55**.
With ssWages 180,000: 2026: 4,500 x 12.4% = 558 + 2,678.15 = **3,236.15**; 2027: 12,300 x 12.4% = 1,525.20 + 2,678.15 = **4,203.35**.
Floor: 433.13 x 0.9235 = 399.9956 < 400 -> **0**; 433.14 -> 400.0048 x 15.3% = 61.2007 -> **61.20**.

**CorporateIncomeTax**: 123,456.78 x 21% = 25,925.9238 -> **25,925.92**.

**IndividualIncomeTax**
- single 100,000: 26: 5,800 + 22% x 49,600 = **16,712.00**; 27: 5,987 + 22% x 47,975 = **16,541.50**.
- joint 300,000: 26: 35,932 + 24% x 88,600 = **57,196.00**; 27: 37,098 + 24% x 81,750 = **56,718.00**.
- head of household 50,000: 26: 1,770 + 12% x 32,300 = **5,646.00**; 27: 1,825 + 12% x 31,750 = **5,635.00**.
- separate 500,000: 26: 103,291.75 + 37% x 115,650 = **146,082.25**; 27: 106,645.25 + 37% x 103,175 = **144,820.00**.

**ACAPaymentA**: 100 employees: 26: 70 x 3,340/12 = 19,483.33; 27: 70 x 315 = 22,050. 49 -> 0. 50: 26: 5,566.67; 27: 6,300.

**FloridaSalesTax**: 123.45: 7.407 + 1.2345 = 8.6415 -> **8.64**. 20,000: 1,200 + 1% x 5,000 = **1,250.00**.
**FloridaCorporateTax**: 1,000,000 x 0.25 = 250,000; less 50,000; x 5.5% = **11,000.00**.
**FloridaApportionment** (sales 1/4, property 1/2, payroll 3/4): 125000 + 125000 + 187500 = **437500**.
No property (sales 1/4, payroll 3/4): 2/3 x 250000 = 166666.67 -> 166667; 1/3 x 750000 = 250000; **416667**.
No sales (1/2, 3/4): **625000**. All thirds (1/3 each): factors 333333; 166666.5 -> 166667; 83333.25 -> 83333 twice;
**333333**. (1/7, 2/7, 3/7): factors 142857, 285714, 428571; weighted 71429 (71428.5 up), 71429 (71428.5 up),
107143 (107142.75); **250001**, where one rounding at the end would give 250000.
**FloridaReemployment**: wages 5,000, ytd 4,000, 2.7%: 3,000 x 2.7% = **81.00**.
**FloridaNoteStampTax**: 10,000.01: 101 units x .35 = **35.35**. 1,000,000: capped **2,450.00**.
**DeedTaxMiamiDade** (both are worked examples in dor-docstamp, and both match): single family 225,132.75:
2,252 x .60 = **1,351.20**; vacant lot 500,000: 3,000 + 2,250 = **5,250.00**.
**MiamiDadeLodgingTaxes**: rent 123.75: 2.48 + 1.24 + 3.71 = **7.43**; Miami Beach **3.71**; Bal Harbour **0**.
**PropertyTaxUnincorporated**: 100,000: 190.90 + 549.90 + 100 + 12.40 + 9.48 + 3.27 + 10.26 + 2.70 + 457.40 + 39.37 +
239.65 + 28.12 + 46.38 = **1,689.83**. 123,456.78: 235.68 + 678.89 + 123.46 + 15.31 + 11.70 + 4.04 + 12.67 + 3.33 +
564.69 + 48.60 + 295.86 + 34.72 + 57.26 = **2,086.21**.

## Points with two readings, and the choice

1. **Property tax "every authority rounded separately".** Chosen: each of the 13 millage columns of row 3000 is rounded.
   The other reading groups the columns by taxing body (school board 3 columns, water district 3, county 2) and rounds
   once per body. The two can differ by a few cents.
2. **ACA with few employees.** Settled by the clarified SPEC: large employer exactly at 50 or more (0 below), no
   part-time employees, the premium tax credit condition met; then (n - 30) x annual/12.
   **Apportionment rounding** is also settled by the SPEC: factor to millionths, weighted factor to millionths, then add.
3. **Checkbox single schedules.** The printed tentative amounts do not join exactly (gaps of up to 18 cents a year, e.g.
   34,313 in 2027). The printed table is used as printed, because the worksheet says to use columns A, C and D.
4. **Withholding rounding.** No intermediate rounding (SPEC); step 3c's floor at zero applies before Step 4(c) is added.
5. **Florida sales tax rounding.** s. 212.12(10) rounds the aggregate tax, third decimal above 4 up: same as half up.
   Rounding state tax and surtax separately (also arguably an "item" calculation) is not done.
6. **Apportionment with zero denominators.** Statutory reweighting applied; "insignificant" denominators ignored (no
   definition). All three zero returns 0 (not scored).
7. **Self-employment 400 floor** is tested on exact net earnings (after 92.35%), and the deduction uses 7.65% even
   above the wage base (s. 1402(a)(12) refers to the rates).
8. **2027 individual brackets.** rp-26-35.raw.txt is a draft ("[Release Date, 2026]"); the published irb-2026-48 copy
   was used. The figures in the two agree.

## Unsure / limits

- Florida sales tax: special rules for particular goods (e.g. the 18,000 maximum tax on a boat, s. 212.05(5)) are
  ignored; the SPEC says only "one item of tangible personal property". A grader testing huge prices expects no cap.
- Corporate tax ignores the corporate alternative minimum tax and special classes of corporation.
- Note stamp tax: the 2,450 cap reads "may not exceed" with a footnote about "shall"/"may" only; no effect.
- Miami-Dade state deed rate of 60 cents and surtax 45 cents come from the Revenue Department page, not ch. 201.
- THRESHOLDS for FederalWithholding are annual wages with periodsPerYear = 1 and no other W-4 entries (the edges move
  with the other arguments). Functions with no break point have an empty entry.
