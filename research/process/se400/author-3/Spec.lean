/-!
Self-employment tax of one individual, taxable year beginning in 2026:
26 U.S.C. 1401(a) and 1401(b)(1), without the Additional Medicare Tax of 1401(b)(2).
Money is whole cents. Exact amounts before the final rounding are held in "fine units"
of 1/2000 of a cent, so that no step before § 6313 rounds. See FACTS.md for the readings chosen.
-/

/-! ## Numbers -/

/-- § 1401(a): "a tax equal to 12.4 percent of the amount of the self-employment income". Per 1000. -/
def oasdiRate : Int := 124

/-- § 1401(b)(1): "a tax equal to 2.9 percent of the amount of the self-employment income". Per 1000. -/
def hiRate : Int := 29

/-- Notice, 2026: "contribution and benefit base will be $184,500 for remuneration paid in 2026 and
self-employment income earned in tax years beginning in 2026." In cents. -/
def contributionBase : Int := 18450000

/-- § 1402(b)(2): "if such net earnings for the taxable year are less than $400". In cents. -/
def minimumNetEarnings : Int := 40000

/-- § 1402(j)(2)(B): "“$100” shall be substituted for “$400”" (church employee income). In cents. -/
def churchMinimum : Int := 10000

/-- Fine units in one cent. 2000 = 2 × 1000: "one-half of the sum of the rates" is then whole. -/
def fine : Int := 2000

/-! ## Facts about the person and the income. Every default is the ordinary case. -/

structure Facts where
  /-- § 1402(b): "(other than a nonresident alien individual, ..." -/
  nonresidentAlien : Bool := false
  /-- § 1402(b): "... except as provided by an agreement under section 233 of the Social Security Act)" -/
  agreementCoversAlien : Bool := false
  /-- § 1402(b): a noncitizen "resident of the Commonwealth of Puerto Rico, the Virgin Islands, Guam, or
  American Samoa shall not ... be considered to be a nonresident alien individual." -/
  noncitizenResidentOfPossession : Bool := false
  /-- § 1402(g)(1): approved "exemption from the tax imposed by this chapter" (religious sect). -/
  religiousSectExemption : Bool := false
  /-- § 1402(c)(1): "the performance of the functions of a public office" (not the fee-basis exception). -/
  publicOffice : Bool := false
  /-- § 1402(c)(2): "the performance of service by an individual as an employee" (none of (A)-(G)). -/
  serviceAsEmployee : Bool := false
  /-- § 1402(c)(3): "service by an individual as an employee or employee representative as defined in section 3231". -/
  railroadService : Bool := false
  /-- § 1402(c)(4),(5) with (e): minister, religious order or Christian Science practitioner
  for whom "an exemption under subsection (e) is effective". -/
  clergyExemption : Bool := false
  /-- § 1402(c), last sentence: "member of a religious order who has taken a vow of poverty". -/
  vowOfPovertyService : Bool := false
  /- Amounts in cents that are inside `netProfit` but that the law takes out. -/
  /-- § 1402(a)(1): "there shall be excluded rentals from real estate ..." (net of their deductions). -/
  excludedRentals : Int := 0
  /-- § 1402(a)(2): "there shall be excluded dividends on any share of stock, and interest on any bond ..." -/
  excludedDividendsInterest : Int := 0
  /-- § 1402(a)(3): "there shall be excluded any gain or loss" from capital assets, timber, coal, ore, other property. -/
  excludedPropertyGain : Int := 0
  /-- § 1402(a)(10): retirement payments to a partner under a written plan, conditions (A)-(C). -/
  excludedPartnerRetirement : Int := 0
  /-- § 1402(a)(13): "distributive share of any item of income or loss of a limited partner, as such". -/
  excludedLimitedPartnerShare : Int := 0
  /-- § 1402(k): termination payments to a former insurance salesman, conditions (1)-(4). -/
  excludedInsuranceTermination : Int := 0
  /-- § 1402(a)(4): "the deduction for net operating losses provided in section 172 shall not be allowed"
  (amount already deducted in `netProfit`, added back). -/
  netOperatingLossDeducted : Int := 0
  /-- § 1402(j)(4): church employee income, not part of `netProfit`; "shall not be reduced by any deduction". -/
  churchEmployeeIncome : Int := 0
  /-- § 1401(c): part of the self-employment income "subject under such agreement exclusively to the laws"
  of a foreign social security system. In cents. -/
  foreignSystemIncome : Int := 0

/-! ## § 1402(c): trade or business -/

def isTradeOrBusiness (f : Facts) : Bool :=
  !f.publicOffice && !f.serviceAsEmployee && !f.railroadService &&
  !f.clergyExemption && !f.vowOfPovertyService

/-! ## § 1402(a): net earnings from self-employment -/

/-- § 1402(a): "gross income ... less the deductions ... except that" paragraphs (1)-(4), (10), (13), (k).
Cents, before paragraph (12). -/
def earningsBeforeHalf (netProfit : Int) (f : Facts) : Int :=
  if isTradeOrBusiness f then
    netProfit - f.excludedRentals - f.excludedDividendsInterest - f.excludedPropertyGain
      - f.excludedPartnerRetirement - f.excludedLimitedPartnerShare - f.excludedInsuranceTermination
      + f.netOperatingLossDeducted
  else 0

/-- § 1402(a)(12): "a deduction equal to the product of (A) the taxpayer’s net earnings from
self-employment for the taxable year (determined without regard to this paragraph), and (B) one-half of
the sum of the rates imposed by subsections (a) and (b) of section 1401 for such year (determined without
regard to the rate imposed under paragraph (2) of section 1401(b))". Result in fine units.
A loss gets no deduction. -/
def halfRateDeduction (cents : Int) : Int :=
  if cents ≤ 0 then 0 else cents * (oasdiRate + hiRate)

/-- Net earnings from self-employment, fine units. -/
def netEarnings (cents : Int) : Int := cents * fine - halfRateDeduction cents

/-! ## § 1402(b): self-employment income -/

/-- § 1402(b)(2): excluded are "the net earnings from self-employment, if such net earnings for the taxable
year are less than $400." Exactly $400 is not excluded. Fine units in and out. -/
def afterMinimum (floorCents earnings : Int) : Int :=
  if earnings < floorCents * fine then 0 else earnings

/-- § 1402(b), first sentence: not a nonresident alien, unless an agreement provides otherwise;
and the possession residents of the last-but-one sentence. -/
def mayHaveSelfEmploymentIncome (f : Facts) : Bool :=
  !f.nonresidentAlien || f.agreementCoversAlien || f.noncitizenResidentOfPossession

/-- § 1402(b) with (j)(2)(A): the $400 and $100 tests "shall be applied separately". Fine units. -/
def selfEmploymentIncomeUncapped (netProfit : Int) (f : Facts) : Int :=
  if mayHaveSelfEmploymentIncome f then
    afterMinimum minimumNetEarnings (netEarnings (earningsBeforeHalf netProfit f))
      + afterMinimum churchMinimum (netEarnings f.churchEmployeeIncome)
  else 0

/-- § 1402(b)(1): "(i) an amount equal to the contribution and benefit base ... minus (ii) the amount of the
wages paid to such individual". Not below zero. Cents. -/
def remainingBase (ssWages : Int) : Int := max 0 (contributionBase - ssWages)

/-- § 1402(b)(1), "in the case of the tax imposed by section 1401(a)": the part above the remaining base is excluded. -/
def oasdiIncome (netProfit ssWages : Int) (f : Facts) : Int :=
  min (selfEmploymentIncomeUncapped netProfit f) (remainingBase ssWages * fine)

/-- For § 1401(b) there is no ceiling. -/
def hiIncome (netProfit : Int) (f : Facts) : Int := selfEmploymentIncomeUncapped netProfit f

/-! ## § 1401(c) and § 1402(g): exemptions -/

/-- § 1401(c): "shall be exempt from the taxes imposed by this section to the extent that such
self-employment income is subject under such agreement exclusively to" foreign law. -/
def afterAgreement (income : Int) (f : Facts) : Int :=
  max 0 (income - f.foreignSystemIncome * fine)

/-! ## § 6313: rounding -/

/-- § 6313: "a fractional part of a cent shall be disregarded unless it amounts to one-half cent or more,
in which case it shall be increased to 1 cent." `num / den` cents, `num ≥ 0`, `den > 0`. -/
def roundCent (num den : Int) : Int := (2 * num + den) / (2 * den)

/-- A rate per 1000 applied to an income in fine units, rounded to whole cents. -/
def taxAt (rate income : Int) : Int := roundCent (rate * income) (1000 * fine)

/-! ## § 1401: the two taxes, each rounded by itself -/

def oasdiTax (netProfit ssWages : Int) (f : Facts) : Int :=
  taxAt oasdiRate (afterAgreement (oasdiIncome netProfit ssWages f) f)

def hiTax (netProfit : Int) (f : Facts) : Int :=
  taxAt hiRate (afterAgreement (hiIncome netProfit f) f)

def selfEmploymentTaxWith (netProfit ssWages : Int) (f : Facts) : Int :=
  if f.religiousSectExemption then 0
  else oasdiTax netProfit ssWages f + hiTax netProfit f

/-- The tax of the ordinary case: no exemption, no excluded item. All amounts in cents. -/
def selfEmploymentTax (netProfit ssWages : Int) : Int :=
  selfEmploymentTaxWith netProfit ssWages {}

/-! ## Checks of EXAMPLES.md -/

#guard selfEmploymentTax 0 0 = 0
#guard selfEmploymentTax 43313 0 = 0
#guard selfEmploymentTax 43314 0 = 6120
#guard selfEmploymentTax 5000000 0 = 706478
#guard selfEmploymentTax 25000000 0 = 2957338
#guard selfEmploymentTax 10000000 15000000 = 695615
#guard selfEmploymentTax 43314 20000000 = 1160
