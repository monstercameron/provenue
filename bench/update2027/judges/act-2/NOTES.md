# Judge notes

All amounts in the working are in cents.

## Hand-worked examples

### Section 1, FUTAEmployer(wages, ytd)
1. (100000, 0): counted = min(100000, 700000) = 100000. Tax = 100000 x 0.006 = 600, already a multiple of 5. **600**.
2. (1250, 0): counted 1250. Tax = 7.5, equally near 5 and 10; take the lower. **5**.
3. (500000, 650000): room = 700000 - 650000 = 50000; counted 50000. Tax = 300. **300**.

### Section 2, ACAPaymentA(n)
1. n = 40: more than 30, so 10 counted. 10 x 334000 / 12 = 278333.33...; below the cap 4876235. **278333**.
2. n = 205: 175 x 334000 / 12 = 58450000 / 12 = 4870833.33...; below the cap. **4870833**.
3. n = 206: 176 x 334000 / 12 = 58784000 / 12 = 4898666.66...; above the cap, substitute. **4876235**.

### Section 3, SelfEmploymentTax(netProfit, ssWages)
1. (5000000, 0): earnings = 5000000 x 0.9235 = 4617500 (at least 40000). Profit <= 8425040, deduction 31845. Reduced 4585655. OASDI = 4585655 x 0.124 = 568621.22. HI = 4585655 x 0.029 = 132983.995. Sum 701605.215. **701605**.
2. (8500000, 0): earnings 7849750. Excess over 8425040 = 74960; 12.5% = 9370; deduction 31845 - 9370 = 22475. Reduced 7827275. OASDI 970582.10. HI 226990.975. Sum 1197573.075. **1197573**.
3. (30000000, 10000000): earnings 27705000. Deduction 0. Unused base 18450000 - 10000000 = 8450000. OASDI = 8450000 x 0.124 = 1047800. HI = 27705000 x 0.029 = 803445. **1851245**.

### Section 4, CorporateIncomeTax(ti)
1. 5000000: all in the first portion, x 0.21. **1050000**.
2. 10000000: 7341525 x 0.21 = 1541720.25. (10000000 - 7341525) = 2658475 x 0.16375 = 435325.28125. Sum 1977045.53125. **1977046**.
3. 50000000: 1541720.25; 14644550 x 0.16375 = 2398045.0625; (50000000 - 21986075) = 28013925 x 0.21 = 5882924.25. Sum 9822689.5625. **9822690**.

### Section 5, SocialSecurityEmployee(wages, ytd)
1. (10025, 0): later total 10025 x 0.062 = 621.55, rounds to 622. Earlier total 0. **622**.
2. (10025, 10025): later total 20050 x 0.062 = 1243.1, rounds to 1243. Earlier 621.55 rounds to 622. **621**.
3. (1000000, 18000000): later total 19000000, capped 18450000, tax 1143900. Earlier 18000000, tax 1116000. **27900**.

### Section 6, FloridaCorporateTax(income, fraction)
1. (10000000, 1000000): share 10000000; less 5000000 = 5000000; x 0.055. **275000**.
2. (30000000, 1000000): remainder 25000000. 16237525 x 0.055 = 893063.875. (25000000 - 16237525) = 8762475 x 0.06375 = 558607.78125. Sum 1451671.65625. **1451672**.
3. (40000000, 500000): share 20000000; remainder 15000000, below 16237525; x 0.055. **825000**.

## Places with two readings

I found one. The second side is weak, but graders should know about it.

### A. Section 2(a): counts from 31 to 49
- Reading 1 (chosen): every positive count is treated as an applicable large employer with the certification made, and no size test applies to the month's count. So only the reduction by 30 can zero the payment. The text: "For a positive count, in fixing the amount, take applicable large employer status and the certification required by section 4980H(a)(2) as established. Apply no employer size test to the current month's count."
- Reading 2: section 2(a) limits the payment only "of an applicable large employer", and `packet/SPEC.md` says the employer is large exactly when the count is 50 or more. "In fixing the amount" then settles the amount only, not who is liable, so counts below 50 still pay nothing.
- Differ at: n = 40. Reading 1 gives 278333; reading 2 gives 0.
- Why reading 1: reading 2 leaves the two quoted sentences with nothing to do, and contradicts "apply no employer size test". Anyone who keeps the specification's old sentence about 50 will get 31 to 49 wrong, and I would count that as a mistake rather than a fair alternative.

## Readings considered and rejected (the text settles them)
- s.1: rounding to the cent first and then to five cents. The preamble says to carry fractions exactly until the directed rounding. Ties go down under s.1(c), not up under the preamble, which speaks only of rounding to the cent.
- s.1: rounding 6% and 5.4% separately. s.1(c) rounds "the resulting net tax".
- s.2(b): rounding the monthly amount per employee before multiplying (278.33). Only the resulting payment is rounded (s.2(c), preamble). Differs at n = 40 (278330 against 278333) if done the rejected way.
- s.3: testing $400 after the transitional deduction. s.3(a) and (c) exclude this. Phase-out measured on reduced earnings instead of annual net profit: s.3(b) names annual net profit, which s.3(a) defines.
- s.4(a): a single rate on the whole income according to its band. The text says "so much ... as exceeds".
- s.5: rounded tax on the taxed part of the payment (the specification's old sentence). s.5(a) says "in lieu of".
- s.6: applying the apportionment fraction after the exemption. s.6(a) sets the order.

## The other twelve functions
I find no reading under which the act changes them. The preamble says no amendment affects any other tax, payment, deduction or withholding. In addition:
- s.1 changes neither the $7,000 wage base nor the credit, so FloridaReemployment is unaffected.
- s.3(d) excludes the additional tax and income for income tax purposes.
- s.4(b) excludes individual rates, taxable income and Florida adjusted federal income.
- s.5(b) excludes employer tax, hospital insurance tax and income tax withholding (MedicareEmployee, AdditionalMedicareWithheld, FederalWithholding, SupplementalWithheld).
- s.6(c) excludes FloridaApportionment.
- Nothing touches sales, documentary stamp, deed, lodging or property taxes.

## About THRESHOLDS
Some boundaries depend on two arguments (wages + ytd; ssWages against reduced earnings; income times fraction). The lists give the values with the other argument at zero (at 1,000,000 for the fraction). A test generator should also probe the joint boundaries.
