/- 2026, one individual's ordinary business. All monetary inputs and the output
   are cents. The supplied facts must already establish the scope below and
   netProfit must reflect §1402(a)'s income classifications except (12).
   Two integers cannot establish an election, occupation or treaty status.
   FACTS.md details those input obligations. -/

namespace Business2026

/- §1402(b): "other than a nonresident alien individual, except as provided
   by an agreement under section 233 of the Social Security Act".
   A noncitizen resident of "the Commonwealth of Puerto Rico, the Virgin Islands,
   Guam, or American Samoa" shall not "be considered to be a nonresident alien
   individual". -/
def coveredPerson (nonresidentAlien territoryOverride agreementIncludes : Prop) : Prop :=
  (¬ nonresidentAlien) ∨ territoryOverride ∨ agreementIncludes

/- §1402(c)(1): "the performance of the functions of a public office"
   except qualifying State or local duties "compensated solely on a fee basis".
   §1402(c)(2): "the performance of service by an individual as an employee,
   other than" (A)–(G). §1402(c)(3): "employee or employee representative
   as defined in section 3231". The exceptions are legally classified inputs. -/
def businessService (tradeUnder162 publicOffice feeException employee
    employeeException railroadService : Prop) : Prop :=
  tradeUnder162 ∧ (¬ publicOffice ∨ feeException) ∧
    (¬ employee ∨ employeeException) ∧ ¬ railroadService

/- §1402(c): "The provisions of paragraph (4) or (5) shall not apply"
   except for "a member of a religious order who has taken a vow of poverty"
   or when "an exemption under subsection (e) is effective".
   (c)(6): "during the period for which an exemption under subsection (g)
   is effective". -/
def serviceExempt (ministryOrOrder practitioner orderVow exemptE exemptG : Prop) : Prop :=
  (ministryOrOrder ∧ orderVow) ∨
  ((ministryOrOrder ∨ practitioner) ∧ exemptE) ∨ exemptG

/- §1401(c): "to the extent that such self-employment income is subject
   under such agreement exclusively to the laws applicable to the social
   security system of such foreign country".
   §1402(a): "may, at his option, be deemed"; §1402(j)(2): "shall be
   applied separately" and "“$100” shall be substituted for “$400”".
   This is a precondition, not a zero-tax rule for other cases. -/
def ordinaryCase (personCovered serviceIncluded exemptService
    anyExclusivelyForeignIncome farmOption nonfarmOption churchEmployeeIncome : Prop) : Prop :=
  personCovered ∧ serviceIncluded ∧ ¬ exemptService ∧
  ¬ anyExclusivelyForeignIncome ∧ ¬ farmOption ∧ ¬ nonfarmOption ∧ ¬ churchEmployeeIncome

-- §1401(a): "12.4 percent of the amount of the self-employment income"
def ssPerThousand : Int := 124

-- §1401(b)(1): "2.9 percent of the amount of the self-employment income"
def medicarePerThousand : Int := 29

/- §1402(a)(12)(B): "one-half of the sum of the rates imposed by subsections
   (a) and (b) of section 1401 for such year (determined without regard to
   the rate imposed under paragraph (2) of section 1401(b))".
   Use twice the rate denominator to represent the half exactly. -/
def earningsScale : Int := 2 * 1000

/- §1402(a)(12)(A): "the taxpayer’s net earnings from self-employment for
   the taxable year (determined without regard to this paragraph)".
   The "product" with (B), in units of 1/2000 cent. -/
def deductionUnits (netProfit : Int) : Int :=
  netProfit * (ssPerThousand + medicarePerThousand)

/- §1402(a)(12): "in lieu of the deduction provided by section 164(f)"
   "there shall be allowed a deduction". No division or rounding yet. -/
def earningsUnits (netProfit : Int) : Int :=
  netProfit * earningsScale - deductionUnits netProfit

-- §1402(b)(2): "if such net earnings for the taxable year are less than $400."
def belowMinimum (earnings : Int) : Bool :=
  decide (earnings < 400 * 100 * earningsScale)

/- §1402(b): "except that such term shall not include" (2) "the net
   earnings from self-employment" if below the minimum. -/
def qualifyingUnits (netProfit : Int) : Int :=
  let earnings := earningsUnits netProfit
  if belowMinimum earnings then 0 else earnings

/- 2026 notice, lines 771–774: "The OASDI contribution and benefit
base is $184,500 for remuneration paid
in 2026 and self-employment income
earned in tax years beginning in 2026." -/
def baseCents : Int := 184500 * 100

/- §1402(b)(1): "the contribution and benefit base" "minus (ii) the
   amount of the wages paid to such individual during such taxable years".
   Wages include the additions in §1402(b) as explained in FACTS.md. -/
def remainingUnits (ssWages : Int) : Int :=
  if ssWages >= baseCents then 0 else (baseCents - ssWages) * earningsScale

/- §1402(b)(1): "in the case of the tax imposed by section 1401(a)" exclude
   "that part of the net earnings from self-employment which is in excess of"
   the remaining amount. No second minimum test. -/
def ssUnits (qualifying : Int) (ssWages : Int) : Int :=
  let remaining := remainingUnits ssWages
  if qualifying > remaining then remaining else qualifying

/- §6313: "In the payment of any tax imposed by this title, a fractional
   part of a cent shall be disregarded unless it amounts to one-half cent
   or more, in which case it shall be increased to 1 cent."
   Each rate product is in units of 1/(2000 * 1000) cent. -/
def paymentCents (product : Int) : Int :=
  let scale := earningsScale * 1000
  (product + scale / 2) / scale

-- §1401(a): "a tax equal to 12.4 percent of the amount of the self-employment income"
def ssTax (qualifying ssWages : Int) : Int :=
  paymentCents (ssUnits qualifying ssWages * ssPerThousand)

-- §1401(b)(1): "a tax equal to 2.9 percent of the amount of the self-employment income"
def medicareTax (qualifying : Int) : Int :=
  paymentCents (qualifying * medicarePerThousand)

end Business2026

open Business2026

/- §1401(b)(1): "In addition to the tax imposed by the preceding subsection".
   Under ordinaryCase, netProfit and ssWages are nonnegative cents.
   Treat each tax as a separate payment for §6313. -/
def selfEmploymentTax (netProfit ssWages : Int) : Int :=
  let qualifying := qualifyingUnits netProfit
  ssTax qualifying ssWages + medicareTax qualifying
