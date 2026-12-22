/-!
# Self-employment tax of one person for a taxable year beginning in 2026

The law: 26 U.S.C. 1401(a), 1401(b)(1), 1402(a), 1402(b), 6313, and the notice of the
contribution and benefit base for 2026 (Federal Register, 90 FR, November 3, 2025).
The Additional Medicare Tax, section 1401(b)(2), is left out on purpose.

Arithmetic is exact, in whole numbers. Money that comes in and the tax that goes out are in
cents. Between them a value is a whole number of a named small part of a cent, so nothing is
rounded before the one rounding of section 6313:

* net earnings and self-employment income are in 1/2000 of a cent (`earningsParts`);
* the tax before rounding is in 1/2000000 of a cent (`taxParts`).

The readings chosen where the law is silent or double are numbered R1, R2, ... in `FACTS.md`.
-/

namespace SelfEmployment

/-! ## Rates -/

/-- Rates are written in thousandths. -/
def rateParts : Int := 1000

/-- 1401(a): "there shall be imposed for each taxable year, on the self-employment income of
every individual, a tax equal to 12.4 percent of the amount of the self-employment income for
such taxable year." In thousandths. -/
def oasdiRate : Int := 124

/-- 1401(b)(1): "In addition to the tax imposed by the preceding subsection, there shall be
imposed for each taxable year, on the self-employment income of every individual, a tax equal
to 2.9 percent of the amount of the self-employment income for such taxable year."
In thousandths. -/
def hospitalRate : Int := 29

/-! ## Net earnings from self-employment, 1402(a) -/

/-- Parts of a cent in which net earnings are counted: half of a thousandth. -/
def earningsParts : Int := 2 * rateParts

/-- 1402(a)(12)(B): "one-half of the sum of the rates imposed by subsections (a) and (b) of
section 1401 for such year (determined without regard to the rate imposed under paragraph (2)
of section 1401(b))".
Half of (124 + 29) thousandths is 153 two-thousandths, 7.65 percent. The number is counted in
`1 / earningsParts`, so the "one-half" is in the unit and nothing is divided. -/
def halfSumOfRates : Int := oasdiRate + hospitalRate

/-- 1402(a)(12): "in lieu of the deduction provided by section 164(f) [...], there shall be
allowed a deduction equal to the product of— (A) the taxpayer’s net earnings from
self-employment for the taxable year (determined without regard to this paragraph), and (B)"
the rate above.
(A) is the net profit itself. Input in cents, result in 1/2000 cent. -/
def deductionForTax (netProfit : Int) : Int := netProfit * halfSumOfRates

/-- 1402(a): "The term “net earnings from self-employment” means the gross income derived by
an individual from any trade or business carried on by such individual, less the deductions
allowed by this subtitle which are attributable to such trade or business".
Gross income less the other deductions is `netProfit`; the deduction of paragraph (12) comes
off here. Input in cents, result in 1/2000 cent. Not rounded (R1). -/
def netEarnings (netProfit : Int) : Int :=
  netProfit * earningsParts - deductionForTax netProfit

/-! ## Exception: net earnings under $400, 1402(b)(2) -/

/-- 1402(b)(2): "$400", in cents. -/
def minimumNetEarnings : Int := 40000

/-- 1402(b)(2): self-employment income "shall not include [...] the net earnings from
self-employment, if such net earnings for the taxable year are less than $400."
The test is on net earnings after the deduction of 1402(a)(12) (R2), it is strict ("less than",
so exactly $400 is taxed), and it is not limited to one of the two taxes. -/
def underMinimum (netProfit : Int) : Bool :=
  decide (netEarnings netProfit < minimumNetEarnings * earningsParts)

/-! ## Exception for the Social Security part: the contribution base, 1402(b)(1) -/

/-- Notice: "The OASDI contribution and benefit base is $184,500 for remuneration paid in 2026
and self-employment income earned in tax years beginning in 2026." In cents. -/
def contributionBase : Int := 18450000

/-- 1402(b)(1): "(i) an amount equal to the contribution and benefit base (as determined under
section 230 of the Social Security Act) which is effective for the calendar year in which such
taxable year begins, minus (ii) the amount of the wages paid to such individual during such
taxable years".
Wages that use up the whole base leave nothing; the difference is never below zero (R3).
In cents. -/
def baseLeftAfterWages (ssWages : Int) : Int :=
  if ssWages ≥ contributionBase then 0 else contributionBase - ssWages

/-- 1402(b)(1): "in the case of the tax imposed by section 1401(a), that part of the net
earnings from self-employment which is in excess of" the base left after wages.
In 1/2000 cent. -/
def partOverBase (netProfit ssWages : Int) : Int :=
  if netEarnings netProfit > baseLeftAfterWages ssWages * earningsParts then
    netEarnings netProfit - baseLeftAfterWages ssWages * earningsParts
  else 0

/-! ## Self-employment income, 1402(b) -/

/-- 1402(b), for the tax of 1401(a): "the net earnings from self-employment derived by an
individual [...] except that such term shall not include" (1) the part over the base "or" (2)
net earnings under $400. In 1/2000 cent. -/
def oasdiIncome (netProfit ssWages : Int) : Int :=
  if underMinimum netProfit then 0
  else netEarnings netProfit - partOverBase netProfit ssWages

/-- 1402(b), for the tax of 1401(b)(1). Paragraph (1) speaks only "in the case of the tax
imposed by section 1401(a)", so here there is no ceiling and wages do not matter; only
paragraph (2) applies. In 1/2000 cent. -/
def hospitalIncome (netProfit : Int) : Int :=
  if underMinimum netProfit then 0 else netEarnings netProfit

/-! ## The two taxes before rounding, 1401 -/

/-- Parts of a cent in which the tax is counted before rounding. -/
def taxParts : Int := earningsParts * rateParts

/-- 1401(a): "12.4 percent of the amount of the self-employment income". In 1/2000000 cent. -/
def oasdiTax (netProfit ssWages : Int) : Int := oasdiIncome netProfit ssWages * oasdiRate

/-- 1401(b)(1): "2.9 percent of the amount of the self-employment income". In 1/2000000 cent. -/
def hospitalTax (netProfit : Int) : Int := hospitalIncome netProfit * hospitalRate

/-! ## Rounding, 6313 -/

/-- 6313: "In the payment of any tax imposed by this title, a fractional part of a cent shall
be disregarded unless it amounts to one-half cent or more, in which case it shall be increased
to 1 cent." From 1/2000000 cent to whole cents. -/
def payableCents (tax : Int) : Int :=
  let wholeCents := tax / taxParts
  let fraction := tax % taxParts
  if 2 * fraction ≥ taxParts then wholeCents + 1 else wholeCents

/-! ## Exceptions that depend on the person, not on the amounts -/

/-- Facts that take the whole business income out of the tax. `false` everywhere is the ordinary
case. Each one is assumed to cover all of the income of the business. -/
structure Circumstances where
  /-- 1402(b): "derived by an individual (other than a nonresident alien individual, except as
  provided by an agreement under section 233 of the Social Security Act)". True when the person
  is a nonresident alien and no such agreement provides otherwise. A noncitizen resident of
  Puerto Rico, the Virgin Islands, Guam or American Samoa does not count as one. -/
  nonresidentAlien : Bool := false
  /-- 1401(c): "the self-employment income of an individual shall be exempt from the taxes
  imposed by this section to the extent that such self-employment income is subject under such
  agreement exclusively to the laws applicable to the social security system of such foreign
  country." -/
  onlyForeignSocialSecurity : Bool := false
  /-- 1402(e)(1): a minister, member of a religious order or Christian Science practitioner who
  is opposed to public insurance and has filed the application "shall receive an exemption from
  the tax imposed by this chapter with respect to services performed by him as such minister,
  member, or practitioner." -/
  clergyExemption : Bool := false
  /-- 1402(g)(1): "Any individual may file an application [...] for an exemption from the tax
  imposed by this chapter if he is a member of a recognized religious sect or division thereof";
  1402(c)(6): trade or business does not include "the performance of service by an individual
  during the period for which an exemption under subsection (g) is effective". -/
  religiousFaithExemption : Bool := false
  /-- 1402(c): "The term “trade or business” [...] shall not include—" for example (1) "the
  performance of the functions of a public office" and (2) "the performance of service by an
  individual as an employee", each with its own exceptions. -/
  notTradeOrBusiness : Bool := false

/-- The person is outside the tax because of any one of the exceptions above. -/
def outsideTheTax (c : Circumstances) : Bool :=
  c.nonresidentAlien || c.onlyForeignSocialSecurity || c.clergyExemption
    || c.religiousFaithExemption || c.notTradeOrBusiness

/-- 1401: the tax of (a) and, "in addition", the tax of (b)(1), rounded once in the payment of
their sum (R4). In cents. -/
def selfEmploymentTaxOf (c : Circumstances) (netProfit ssWages : Int) : Int :=
  if outsideTheTax c then 0
  else payableCents (oasdiTax netProfit ssWages + hospitalTax netProfit)

end SelfEmployment

/-- Self-employment tax for 2026 without the Additional Medicare Tax, in cents, for a person to
whom no personal exception applies. `netProfit` is the net profit of the business before any
deduction for this tax and `ssWages` the wages of the same year already subject to Social
Security, both in cents and 0 or more. -/
def selfEmploymentTax (netProfit ssWages : Int) : Int :=
  SelfEmployment.selfEmploymentTaxOf {} netProfit ssWages
