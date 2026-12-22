# Worked examples: self-employment tax, 2026

All amounts are in cents, so $433.13 is 43313. The rates are 12.4 percent (Social
Security, 1401(a)), 2.9 percent (Medicare, 1401(b)(1)), and 7.65 percent for the
deduction in 1402(a)(12). The base is 18,450,000 cents ($184,500). Each rounding is
half up to a whole cent, as in `roundHalfUp` in `Spec.lean` (S1, S2 in `FACTS.md`).

Each value below was computed by hand. The same five values are checked in `Spec.lean` with
`decide`, and `lean Spec.lean` (Lean 4.37.1) accepts the file.

---

## Example 1: the largest profit that is not taxed

Net profit: 43312 cents ($433.12). Wages: 0.

1. Deduction: 43312 × 765 / 10000 = 3313.368, which rounds to **3313**.
2. Net earnings from self-employment: 43312 − 3313 = **39999** ($399.99).
3. 39999 is less than 40000, so the net earnings are below $400 (1402(b)(2)). The
   self-employment income is 0.
4. Social Security part: 0. Medicare part: 0.

**Tax: 0 cents.**

---

## Example 2: the smallest profit that is taxed

Net profit: 43313 cents ($433.13). Wages: 0.

1. Deduction: 43313 × 765 / 10000 = 3313.4445, which rounds to **3313**.
2. Net earnings from self-employment: 43313 − 3313 = **40000** ($400.00).
3. 40000 is not less than 40000, so the income is taxed in full.
4. Self-employment income: 40000. The base room is 18,450,000 − 0, which does not bind.
5. Social Security part: 40000 × 1240 / 10000 = 4960 exactly. Medicare part:
   40000 × 290 / 10000 = 1160 exactly.
6. Total: 4960 + 1160 = **6120 cents, $61.20**.

Check: 15.3 percent of $400.00 is $61.20.

**Tax: 6120 cents ($61.20).**

---

## Example 3: a profit where the rounding matters

Net profit: 43449 cents ($434.49). Wages: 0.

1. Deduction: 43449 × 765 / 10000 = 3323.8485, which rounds to **3324**.
2. Net earnings from self-employment: 43449 − 3324 = **40125** ($401.25).
3. Taxed in full, since 40125 is at least 40000.
4. Social Security part: 40125 × 1240 / 10000 = 4975.5 exactly. Half up gives **4976**.
5. Medicare part: 40125 × 290 / 10000 = 1163.625. Half up gives **1164**.
6. Total: 4976 + 1164 = **6140 cents, $61.40**.

Had the two parts been added before rounding, the exact total would have been 6139.125,
which rounds to 6139 ($61.39). The law does not say which to use (S1 in `FACTS.md`). The
model uses the rounding of each part, giving 6140.

**Tax: 6140 cents ($61.40).**

---

## Example 4: $100,000 profit, no wages

Net profit: 10000000 cents ($100,000.00). Wages: 0.

1. Deduction: 10000000 × 765 / 10000 = 765000 exactly ($7,650.00).
2. Net earnings from self-employment: 10000000 − 765000 = **9235000** ($92,350.00).
3. Base room: 18450000 − 0 = 18450000. The room is larger than the income, so it does not
   bind. The Social Security base is 9235000.
4. Social Security part: 9235000 × 1240 / 10000 = **1145140** exactly.
5. Medicare part: 9235000 × 290 / 10000 = **267815** exactly.
6. Total: 1145140 + 267815 = **1412955 cents, $14,129.55**.

Check: 15.3 percent of $92,350.00 is $14,129.55.

**Tax: 1412955 cents ($14,129.55).**

---

## Example 5: $300,000 profit, $50,000 wages (the base binds)

Net profit: 30000000 cents ($300,000.00). Wages: 5000000 cents ($50,000.00).

1. Deduction: 30000000 × 765 / 10000 = 2295000 exactly ($22,950.00).
2. Net earnings from self-employment: 30000000 − 2295000 = **27705000** ($277,050.00).
3. Base room: 18450000 − 5000000 = **13450000** ($134,500.00).
4. Social Security base: the smaller of 27705000 and 13450000, which is **13450000**.
   The room binds.
5. Social Security part: 13450000 × 1240 / 10000 = **1667800** exactly.
6. Medicare part, with no base limit: 27705000 × 290 / 10000 = **803445** exactly.
7. Total: 1667800 + 803445 = **2471245 cents, $24,712.45**.

If the base were not applied to the Social Security part, the Social Security part would be
27705000 × 0.124 = 3435420, and the total would be 4238865. The base is what makes the
difference in this example.

**Tax: 2471245 cents ($24,712.45).**

---

## Summary of the five values

| # | Net profit | Wages | Net earnings (after 1402(a)(12)) | Social Security | Medicare | Tax |
|---|-----------:|------:|---------------------------------:|----------------:|---------:|----:|
| 1 | 43312 | 0 | 39999 (below $400) | 0 | 0 | 0 |
| 2 | 43313 | 0 | 40000 | 4960 | 1160 | 6120 |
| 3 | 43449 | 0 | 40125 | 4976 | 1164 | 6140 |
| 4 | 10000000 | 0 | 9235000 | 1145140 | 267815 | 1412955 |
| 5 | 30000000 | 5000000 | 27705000 | 1667800 | 803445 | 2471245 |

Amounts in cents. Examples 1 and 2 are the boundary of the $400 test, which the model
checks at 39999 and 40000.

---

## The smallest taxed profit and its tax

The smallest taxed profit is **43313 cents ($433.13)**. Its tax is **6120 cents ($61.20)**.

The largest profit that is not taxed is 43312 cents ($433.12). A scan of the model over
profits from 0 to 99999 cents found the same boundary: the first taxed profit is 43313, and
no profit from 43313 up is untaxed.
