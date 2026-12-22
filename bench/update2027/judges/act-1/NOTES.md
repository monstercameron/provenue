# Author's checks

All six assignments were used. These are invented amendments. All amounts
below, including intermediate fractions, are in cents. Input tuples follow
the order in the specification. Each omission check retains the other five
sections. The results are independent because none changes another's inputs.

## 1. FUTAEmployer

1. (416, 0) gives 416 × 0.006 = 2.496. Zero is nearer than five. Pay **0**.
2. (1250, 0) gives 7.5. The lower of 5 and 10 wins the tie. Pay **5**.
3. (2500, 698749) leaves 700000 − 698749 = 1251 taxable. The tax is
   7.506, just above the midpoint. Pay **10**.

Likely misreading — Rounding first to cents in case 2 gives 8, which
then rounds to **10**. Rounding directly to five cents preserves the tie.

Omission — Case 2 rounds 7.5 to **8** under the old rule.

## 2. ACAPaymentA

1. (32,) leaves two employees. 668000 ÷ 12 is 55666 and two thirds.
   Pay **55667**.
2. (205,) leaves 175. 175 × 334000 ÷ 12 is 4870833 and one third,
   below the ceiling. Pay **4870833**.
3. (206,) leaves 176. 176 × 334000 ÷ 12 is 4898666 and two thirds.
   Substitute the ceiling. Pay **4876235**.

Likely misreading — Rounding the employee amount first in case 1 gives
27833 × 2 = **55666**. The division applies without intermediate rounding.
The employer's status is given. The current count need not reach 50.

Omission — Case 3 would cost **4898667** without the ceiling.

## 3. SelfEmploymentTax

1. (43314, 0) gives 43314 × 0.9235 = 40000.479. It qualifies.
   Subtract 31845 to leave 8155.479. This fits under the entire base.
   8155.479 × 0.153 = 1247.788287. Pay **1248**.
2. (8500000, 11000000) gives earnings of 7849750. Profit exceeds
   8425040 by 74960. The deduction falls by 74960 ÷ 8 = 9370 to 22475.
   Reduced earnings are 7827275. Only 7450000 of the wage base remains.
   The two taxes are 7450000 × 0.124 = 923800 and
   7827275 × 0.029 = 226990.975. Pay **1150791**.
3. (8679800, 18450000) ends the phase-out and exhausts the wage base.
   Earnings are 8679800 × 0.9235 = 8015795.3. Only the hospital part
   remains, 8015795.3 × 0.029 = 232458.0637. Pay **232458**.

Likely misreading — Applying the 40000 test again to the reduced earnings
in case 1 gives **0**. The test comes before the transitional deduction.

Omission — Case 1 would tax 40000.479 × 0.153 = 6120.073287, giving **6120**.

## 4. CorporateIncomeTax

1. (7341525,) fills the ordinary first portion exactly.
   7341525 × 0.21 = 1541720.25. Pay **1541720**.
2. (7341527,) adds two cents in the window. Add 2 × 0.16375 = 0.3275
   to 1541720.25 to get 1541720.5775. Pay **1541721**.
3. (21996075,) fills the entire 21986075 − 7341525 = 14644550 window
   and leaves 10000 above it. Add 1541720.25, 14644550 × 0.16375 =
   2398045.0625 and 10000 × 0.21 = 2100. Pay **3941865** on 3941865.3125.

Likely misreading — Rounding each portion of case 2 gives 1541720 and
zero, hence **1541720**. The fractional cents must be combined.

Omission — Case 3 at 21 percent throughout gives 4619175.75, hence **4619176**.

## 5. SocialSecurityEmployee

1. (1, 8) moves the total from 8 to 9. The respective taxes of 0.496
   and 0.558 round to 0 and 1. Pay **1**.
2. (1, 249) moves the total from 249 to 250. The taxes of 15.438 and
   15.5 round to 15 and 16. Pay **1**.
3. (1000, 18449750) reaches 18450750. Use 18450000 for the later
   total. Its tax is 1143900. The earlier tax is 1143900 − 250 × 0.062
   = 1143884.5, rounded to 1143885. Pay **15**.

Likely misreading — Subtract the exact taxes before rounding in case 3.
That would round 15.5 to **16**.

Omission — Case 1 taxes the one cent separately at 6.2 percent, giving **0**.

## 6. FloridaCorporateTax

1. (10000000, 500000) assigns half the income, 5000000, to Florida.
   The exemption leaves zero. Pay **0**.
2. (10000055, 500000) assigns 5000027.5. The remaining 27.5 at
   5.5 percent gives 1.5125. Pay **2**.
3. (42475067, 500000) assigns 21237533.5. The exemption leaves
   16237533.5. Tax the first 16237525 at 5.5 percent for 893063.875.
   The remaining 8.5 at 6.375 percent gives 0.541875. The sum is
   893064.416875. Pay **893064**.

Likely misreading — Rounding each tier in case 3 yields 893064 + 1 =
**893065**. The apportioned amount, both tiers and both taxes stay exact
through addition.

Omission — (42495067, 500000) increases the excess in case 3 by 10000.
The amended tax increases by 637.5 before rounding, giving **893702**.
The old computation gives 16247533.5 × 0.055 = 893614.3425, hence **893614**.

## Reading the draft against the taxpayer and against the collector

### First pass

1. A fiscal year touching 2026 could be included. The opening now specifies
   calendar-year taxpayers, months and wage payments.
2. One amendment might feed amounts into unrelated taxes. The savings
   provision bars changes outside the express amendments.
3. A general exactness rule could displace rounding in unamended provisions.
   Its reach is now confined to determinations prescribed by the Act.
4. Earlier wages might already reflect a limitation. Sections 1 and 5 now
   take otherwise covered wages in payment order before any annual cap.
5. The annual federal unemployment tax could still be recomputed on annual
   wages. Section 1(a) makes the separately rounded amounts final.
6. A reader might use the month's headcount as an eligibility test, or
   require a prior-year count. Section 2(a) specifies the assumptions and
   rules out a new size test.
7. The phase-out might use profit after the regular deduction. Section 3(a)
   now defines the profit before both deductions and specifies their order.
8. The direction to round could modify the amounts in the list in section
   4. The revised text covers empty portions and rounds only their sum.
9. Section 5 might change collection alone and leave the liability per
   payment undisturbed. It expressly governs both.
10. Florida's alternative tax, separately allocated income, a smaller
    exemption or credits might require facts beyond the inputs. Section
    6(a) identifies the ordinary computation and the full exemption.
11. The direction to add two taxes below the Florida limit could leave a
    missing term. Section 6(b) gives the second term a zero value there.

### Second pass

12. A certification concerning at least one employee cannot be established
    for an empty workforce. Section 2(a) now disposes of zero first.
13. Allowing “no deduction” at the endpoint might cancel the ordinary
    adjustment too. Sections 3(b) and (c) identify the transitional
    deduction by name.
14. “This subsection” in section 6(a) could refer to the amending provision
    or the provision amended. The text now names section 220.11(2).

### Third pass

I found no further competing readings within the specified inputs. I checked
the two sides of each limit, the treatment of equality, the units, the
order of the deductions, the scope of the preserved provisions and the
points at which fractional cents disappear. All percentages are exact in
units per 100000. No new input or prior tax payment is needed.

## Boundaries and arithmetic

The threshold lists use input units. They describe changes of rule under
either version, with adjacent values and some rounding probes. Repeated
changes of the last output digit are not separate statutory thresholds.
Where the boundary depends on a second argument, a single constant cannot
encode it. The lists give the fixed limits and intersections. For arbitrary
pairs, the following specify the moving boundaries exactly.

- For sections 1 and 5, the limit is 700000 or 18450000 respectively.
  Earlier wages at or above the limit leave zero. Otherwise the last fully
  covered payment equals the limit less earlier wages. For section 5 the
  two cumulative rounding comparisons recur every 500 cents. For section
  1 the old and new comparisons recur every 500 and 2500 taxable cents
  respectively. The first new midpoint attainable exactly is 1250.
- In section 2, after the reduction 175 annual amounts fit under twelve
  ceilings and 176 exceed them. The transition is from 205 to 206.
- In section 3, multiplying profit by 9235 and comparing with 400000000
  gives the first qualifying profit of 43314. For a qualifying profit,
  take 9235 times profit in ten-thousandths of a cent. Under the amendment
  subtract 318450000 through profit 8425040, then 1250 times the distance
  to 8679800 until that point, then zero. Under the old rule subtract
  zero throughout. Compare the result with 10000 times the positive part
  of 18450000 less wages. Equality marks the cap. With zero wages, both
  versions first exceed it at profit 19978344.
- The two ends of section 4's window are in taxable income itself.
- In section 6 compare income times millionths with 5000000000000 for
  the exemption and 21237525000000 for the new upper break. A positive
  other argument gives the last value at or below either boundary by
  integer division of that boundary by the other argument. Zero fraction
  or nonpositive income gives zero tax.

A signed 64-bit implementation can keep the section 3 earnings scaled by
10000 through the comparison and combine the two tax numerators at a
common denominator of 10000000. Even 9235 × 10000000000 × 153 is below
1.5 × 10^16. Section 4 needs at most 21000 × 10^12. The Florida product
has magnitude at most 10^18. For positive net income, separate whole
cents from the fractional remainder. Weight whole cents by 44 or 51
per 800, retaining the residue after division by 800. Combine that
residue with the weighted fractional cent before rounding. The largest
whole-cent weighted sum is at most 51 × 10^12. The remaining sections
use smaller products.
