/-!
# Self-employment tax of one individual, 2026

Source of every clause: the files in this directory.
* `s1401.txt`: 26 U.S.C. 1401 (rate of tax).
* `s1402.txt`: 26 U.S.C. 1402 (definitions).
* `s6313.txt`: 26 U.S.C. 6313 (fractional parts of a cent).
* `fr-2025-19763-ssa-2026.raw.txt`: SSA notice, 90 FR 49047 (November 3, 2025),
  which gives the 2026 contribution and benefit base.

Units: every amount is in cents (`Int`). Every rate is an integer over 10000,
so 12.4 percent is `1240`. Every division is the one named in its comment.

Scope: the Social Security part (1401(a)) and the Medicare part (1401(b)(1))
for one individual. The Additional Medicare Tax of 1401(b)(2) is not part of
this file. See `FACTS.md` for every reading chosen where the law is silent.
-/

/-! ## Rates and amounts fixed by the law -/

/-- 26 U.S.C. 1401(a): "a tax equal to 12.4 percent of the amount of the
self-employment income for such taxable year." 12.4 percent = 1240 / 10000. -/
def oasdiRate : Int := 1240

/-- 26 U.S.C. 1401(b)(1): "a tax equal to 2.9 percent of the amount of the
self-employment income for such taxable year." 2.9 percent = 290 / 10000. -/
def medicareRate : Int := 290

/-- 26 U.S.C. 1402(a)(12)(B): "one-half of the sum of the rates imposed by
subsections (a) and (b) of section 1401", that is one-half of 15.3 percent
= 7.65 percent = 765 / 10000. -/
def halfSeRate : Int := 765

/-- Contribution and benefit base for 2026, in cents: $184,500.
SSA notice, 90 FR 49050: "The OASDI contribution and benefit base is $184,500
for remuneration paid in 2026 and self-employment income earned in tax years
beginning in 2026." -/
def contributionBase : Int := 18450000

/-- 26 U.S.C. 1402(b)(2): "less than $400". In cents, net earnings below 40000
are not self-employment income. Net earnings of 40000 or more are taxed in full. -/
def minimumNetEarnings : Int := 40000

/-! ## Rounding -/

/-- The rounding rule of 26 U.S.C. 6313: "a fractional part of a cent shall be
disregarded unless it amounts to one-half cent or more, in which case it shall
be increased to 1 cent." Applied to `num / den` with `num ≥ 0` and `den > 0`,
this rounds half up to a whole number of cents.
`(2 * num + den) / (2 * den)` equals `floor (num / den + 1/2)`.
The law's rule is written for payments of tax. Applying it to the
deduction in 1402(a)(12) is a reading (see `FACTS.md`, S2). -/
def roundHalfUp (num den : Int) : Int :=
  (2 * num + den) / (2 * den)

/-! ## Definitions of 26 U.S.C. 1402 -/

/- 26 U.S.C. 1402(a), first sentence: "gross income derived by an individual
from any trade or business ... less the deductions allowed by this subtitle
which are attributable to such trade or business." The input `netProfit` is
this amount, supplied by the caller, in cents. The caller is responsible for the
exclusions in 1402(a)(1) to (a)(11) and (a)(13) to (a)(17), which are not
modeled (see `FACTS.md`, F12). -/

/-- 26 U.S.C. 1402(a)(12): "in lieu of the deduction provided by section 164(f)
..., there shall be allowed a deduction equal to the product of (A) the
taxpayer's net earnings from self-employment for the taxable year (determined
without regard to this paragraph), and (B) one-half of the sum of the rates
imposed by subsections (a) and (b) of section 1401 for such year (determined
without regard to the rate imposed under paragraph (2) of section 1401(b))."
Because the base in (A) is determined without this paragraph, the deduction is
computed directly from `netProfit`, and no circular calculation is needed. -/
def halfSeDeduction (netProfit : Int) : Int :=
  roundHalfUp (netProfit * halfSeRate) 10000

/-- 26 U.S.C. 1402(a): net earnings from self-employment, which is the net
profit less the deduction of 1402(a)(12). -/
def netEarningsFromSe (netProfit : Int) : Int :=
  netProfit - halfSeDeduction netProfit

/-- 26 U.S.C. 1402(b)(2): "the net earnings from self-employment, if such net
earnings for the taxable year are less than $400." The result is zero when net
earnings are below `minimumNetEarnings`, and it is the full net earnings
otherwise. A loss is below the minimum, so it gives zero as well. -/
def selfEmploymentIncome (netProfit : Int) : Int :=
  if netEarningsFromSe netProfit < minimumNetEarnings then 0
  else netEarningsFromSe netProfit

/-- 26 U.S.C. 1402(b)(1), the amount that remains under the base for the
1401(a) tax: "the contribution and benefit base ... minus ... the amount of the
wages paid to such individual during such taxable years". The reading chosen is
that the room is never below zero when wages are above the base (see
`FACTS.md`, S4). -/
def ssBaseRoom (ssWages : Int) : Int :=
  max 0 (contributionBase - ssWages)

/-- 26 U.S.C. 1402(b)(1): the part of self-employment income that the 1401(a) tax
applies to. The law excludes the part "in excess of" the room, so the taxed part
is the smaller of the self-employment income and the room. -/
def oasdiBase (netProfit ssWages : Int) : Int :=
  min (selfEmploymentIncome netProfit) (ssBaseRoom ssWages)

/-! ## The two taxes of 26 U.S.C. 1401 -/

/-- 26 U.S.C. 1401(a), in cents, rounded to the cent under 6313
(see `roundHalfUp`). -/
def oasdiTax (netProfit ssWages : Int) : Int :=
  roundHalfUp (oasdiBase netProfit ssWages * oasdiRate) 10000

/-- 26 U.S.C. 1401(b)(1), in cents, rounded to the cent under 6313.
No base limit applies to this tax. -/
def medicareTax (netProfit : Int) : Int :=
  roundHalfUp (selfEmploymentIncome netProfit * medicareRate) 10000

/-! ## Exceptions

Each exception of the law is a separate Boolean condition. The conditions depend on
facts that the two inputs do not carry, so each one is an explicit argument.
`selfEmploymentTax` below sets all four to `false`, which means the individual
is in none of these exceptions.

* `nonresidentAlien`: 26 U.S.C. 1402(b). Self-employment income is "derived by an
  individual (other than a nonresident alien individual, except as provided by an
  agreement under section 233 of the Social Security Act)".
* `foreignAgreement`: 26 U.S.C. 1401(c). "the self-employment income of an individual
  shall be exempt from the taxes imposed by this section to the extent that such
  self-employment income is subject under such agreement exclusively to the laws
  applicable to the social security system of such foreign country." This flag
  models only a full exemption, and not the partial case the law also describes.
* `minister`: 26 U.S.C. 1402(e). An exemption for a minister or religious-order
  member, which is "irrevocable" once it takes effect.
* `religiousSect`: 26 U.S.C. 1402(g). An exemption for members of a recognized
  religious sect that meets the conditions of that subsection.

The church-employee rules of 1402(j) are not modeled (see `FACTS.md`, F13). -/

/-- The tax with the four exceptions given as arguments. If any of them applies,
the tax is zero. Otherwise the tax is the sum of the two parts. -/
def selfEmploymentTaxWith (nonresidentAlien foreignAgreement minister religiousSect : Bool)
    (netProfit ssWages : Int) : Int :=
  if nonresidentAlien || foreignAgreement || minister || religiousSect then 0
  else oasdiTax netProfit ssWages + medicareTax netProfit

/-- Self-employment tax for 2026 of one individual who is in none of the listed
exceptions. Both amounts and the result are in cents.
`netProfit` is the net profit before any deduction for this tax, 0 or more.
`ssWages` are wages of the same year that are subject to Social Security, 0 or
more. -/
def selfEmploymentTax (netProfit ssWages : Int) : Int :=
  selfEmploymentTaxWith false false false false netProfit ssWages

/-! ## Worked values (checked by the kernel; see `EXAMPLES.md`) -/

/-- Largest profit that is not taxed: 43312 cents ($433.12). -/
example : selfEmploymentTax 43312 0 = 0 := by decide

/-- Smallest profit that is taxed: 43313 cents ($433.13). Tax 6120 cents. -/
example : selfEmploymentTax 43313 0 = 6120 := by decide

/-- A profit where the rounding of the 1401(a) and 1401(b) parts matters:
the parts are 4976 and 1164 cents, which total 6140. -/
example : selfEmploymentTax 43449 0 = 6140 := by decide

/-- $100,000 profit, no wages: 1412955 cents. -/
example : selfEmploymentTax 10000000 0 = 1412955 := by decide

/-- $300,000 profit, $50,000 wages: the base room binds. 2471245 cents. -/
example : selfEmploymentTax 30000000 5000000 = 2471245 := by decide
