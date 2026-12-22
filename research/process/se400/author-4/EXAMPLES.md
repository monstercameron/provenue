# Five amounts by hand

Every example: a taxable year beginning in 2026, no personal exception, no optional method, no
Additional Medicare Tax. The readings R1 to R11 are in `FACTS.md`.

## 1. The largest profit that is not taxed: $433.13, no wages

- Deduction: 433.13 × 7.65 % = 33.134445
- Net earnings: 433.13 − 33.134445 = 399.995555
- 399.995555 is less than 400: no self-employment income.
- **Tax: $0.00**

## 2. The smallest profit that is taxed: $433.14, no wages

- Deduction: 433.14 × 7.65 % = 33.13521
- Net earnings: 433.14 − 33.13521 = 400.00479, not less than 400
- Social Security: 400.00479 × 12.4 % = 49.60059396
- Medicare: 400.00479 × 2.9 % = 11.60013891
- Sum: 61.20073287. The fraction of a cent is 0.073287, less than one-half: disregarded.
- **Tax: $61.20**

Check of the limit: 400 ÷ 0.9235 = 433.1348..., which lies between the two profits. The limit does not
depend on wages.

## 3. An ordinary profit that ends on exactly half a cent: $50,000.00, no wages

- Deduction: 50,000 × 7.65 % = 3,825.00
- Net earnings: 46,175.00, under the base of 184,500
- Social Security: 46,175 × 12.4 % = 5,725.70
- Medicare: 46,175 × 2.9 % = 1,339.075
- Sum: 7,064.775. The fraction is exactly one-half cent: increased to 1 cent.
- **Tax: $7,064.78**

## 4. Wages use up part of the base: $100,000.00, wages $150,000.00

- Deduction: 100,000 × 7.65 % = 7,650.00
- Net earnings: 92,350.00
- Base left: 184,500 − 150,000 = 34,500.00, less than net earnings
- Social Security: 34,500 × 12.4 % = 4,278.00
- Medicare, on all net earnings: 92,350 × 2.9 % = 2,678.15
- **Tax: $6,956.15**

## 5. Net earnings over the base: $250,000.00, no wages

- Deduction: 250,000 × 7.65 % = 19,125.00 (not reduced, although part of the net earnings is over the base)
- Net earnings: 230,875.00
- Social Security, on the base only: 184,500 × 12.4 % = 22,878.00
- Medicare, on all net earnings: 230,875 × 2.9 % = 6,695.375
- Sum: 29,573.375. Exactly one-half cent: increased to 1 cent.
- **Tax: $29,573.38**

## Check by machine

`cat Spec.lean Checks.lean | lean --stdin` proves these five amounts, and also that the $400
exception holds for a profit of 433.13 or less and for no larger profit, that there is then no tax,
and that from 433.14 on the tax is more than zero, whatever the wages. The list it prints shows
profits near the limit for which rounding each tax by itself (R4) would differ by a cent.
