# Write a specification from the law

Write the self-employment tax of one person for 2026 as a specification in plain Lean 4: the Social Security and Medicare parts of 26 U.S.C. 1401 on the income of a business, without the Additional Medicare Tax. The law is in this directory: `s1401.txt`, `s1402.txt`, `s6313.txt`
(rounding of internal revenue payments) and `fr-2025-19763-ssa-2026.raw.txt` (the yearly notice with the contribution base). Use nothing else.

1. `FACTS.md`: every fact that changes the amount, every condition for the tax to apply, every exception, each step where rounding could matter, each with the words of the law. Name every place where the law is silent or allows two readings, and the reading you choose.
2. `Spec.lean`: core Lean only, no imports, whole-number arithmetic (`Int`), one small definition per clause of the law with the clause quoted in its comment, and at the end

   `def selfEmploymentTax (netProfit ssWages : Int) : Int`

   Both amounts and the result are in cents. `netProfit` is the net profit of the business before any deduction for this tax, 0 or more; `ssWages` are wages of the same year that are already subject to Social Security, 0 or more. Exceptions in the law must be visible as separate conditions.
3. `EXAMPLES.md`: five amounts worked out by hand, including the smallest profit that is taxed and the largest profit that is not, to the cent.

You may check with `lean Spec.lean` (Lean is at `(path of Lean 4.37.1)`). Work only in this directory. Finish with the smallest taxed profit and the tax on it.
