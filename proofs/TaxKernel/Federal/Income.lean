import TaxKernel.Families
import TaxKernel.Federal.Withholding
/-!
# Federal income taxes on a business and its owner, 2026

Law: IRC 11(b) (corporations), 1(j) with Rev. Proc. 2025-32 (owners of sole proprietorships, partnerships and S corporations), 172(a) (net operating losses), 163(j) (interest),
170(b)(2)(A) (corporate gifts), 179 (expensing), 199A (qualified business income), 531, 541, 4501, 4980H (health coverage), 6656 (late deposits).
-/
namespace TaxKernel.Federal
open TaxKernel

def usc (s : String) : String := s!"federal/usc/sections/s{s}.txt"
def rp2532 : String := "federal/pubs/rp-25-32.txt"

/-! ## Flat taxes -/

def corpRate : Param := ⟨"corporateRate", 21000, "rate", "21 percent", "IRC 11(b)", usc "11",
  "The amount of the tax imposed by subsection (a) shall be 21 percent of taxable income."⟩
def buybackRate : Param := ⟨"stockRepurchaseRate", 1000, "rate", "1 percent", "IRC 4501(a)", usc "4501",
  "a tax equal to 1 percent of the fair market value of any stock of the corporation which is repurchased"⟩
def accumRate : Param := ⟨"accumulatedEarningsRate", 20000, "rate", "20 percent", "IRC 531", usc "531",
  "an accumulated earnings tax equal to 20 percent of the accumulated taxable income"⟩
def phcRate : Param := ⟨"personalHoldingRate", 20000, "rate", "20 percent", "IRC 541", usc "541",
  "a personal holding company tax equal to 20 percent of the undistributed personal holding company income"⟩

def buyback : Flat := { fn := "StockRepurchaseExcise", title := "Stock buyback excise tax", jur := "federal", cat := "excise", records := ["fed-stock-buyback"], cite := "IRC 4501(a), (c)(3)", doc := "the 1% excise tax on a listed corporation's net stock repurchases for the year.", input := amt "repurchased" "Value of stock repurchased less value issued in the year (no tax if repurchases total $1 million or less)", rate := buybackRate }
def accumulated : Flat := { fn := "AccumulatedEarningsTax", title := "Accumulated earnings tax", jur := "federal", cat := "income", records := ["fed-accumulated-earnings-tax"], cite := "IRC 531, 535", doc := "the 20% tax on a C corporation's income retained beyond the reasonable needs of the business.", input := amt "accumulated" "Accumulated taxable income (IRC 535)", rate := accumRate }
def holding : Flat := { fn := "PersonalHoldingCompanyTax", title := "Personal holding company tax", jur := "federal", cat := "income", records := ["fed-personal-holding-company-tax"], cite := "IRC 541, 545", doc := "the 20% tax on undistributed income of a closely held corporation with mostly passive income.", input := amt "undistributed" "Undistributed personal holding company income (IRC 545)", rate := phcRate }

/-- An amount that may be a loss. -/
def signed (name doc : String) : Input := ⟨name, "cents", -maxAmt, maxAmt, doc⟩

def corporate : Rule :=
  { fn := "FederalCorporateIncomeTax", title := "Federal corporate income tax", jur := "federal", cat := "income"
    records := ["fed-corporate-income-tax"], cite := "IRC 11(b)"
    doc := "the 21% federal income tax on a C corporation's taxable income. Zero for a loss."
    inputs := [signed "taxableIncome" "Taxable income after all deductions, including state income tax"]
    body := atRate (.max 0 (v 0)) corpRate }

/-! ## Limits on deductions -/

def nolPercent : Param := ⟨"nolLimitRate", 80000, "rate", "80 percent", "IRC 172(a)(2)(B)(ii)", usc "172", "80 percent of the excess (if any) of— (I) taxable income computed without regard to the deductions under this section"⟩
def interestPercent : Param := ⟨"interestLimitRate", 30000, "rate", "30 percent", "IRC 163(j)(1)(B)", usc "163", "30 percent of the adjusted taxable income of such taxpayer for such taxable year"⟩
def giftFloor : Param := ⟨"corporateGiftFloorRate", 1000, "rate", "1 percent", "IRC 170(b)(2)(A)(i)", usc "170", "exceeds 1 percent of the taxpayer’s taxable income for the taxable year"⟩
def giftCap : Param := ⟨"corporateGiftCapRate", 10000, "rate", "10 percent", "IRC 170(b)(2)(A)(ii)", usc "170", "does not exceed 10 percent of the taxpayer’s taxable income for the taxable year"⟩
def s179Max : Param := ⟨"section179Max", 256000000, "cents", "$2,560,000", "Rev. Proc. 2025-32, sec. 4.24; IRC 179(b)(1)", rp2532, "that a taxpayer elects to treat as an expense cannot exceed $2,560,000"⟩
def s179From : Param := ⟨"section179PhaseOutFrom", 409000000, "cents", "$4,090,000", "Rev. Proc. 2025-32, sec. 4.24; IRC 179(b)(2)", rp2532, "exceeds $4,090,000"⟩

def nol : Rule :=
  { fn := "NetOperatingLossDeduction", title := "Net operating loss deduction", jur := "federal", cat := "income", records := ["fed-nol-deduction"], cite := "IRC 172(a)(2)(B)"
    doc := "the deduction for losses carried forward from years after 2017: the carryforward, limited to 80% of this year's income before the deduction."
    inputs := [signed "income" "Taxable income before the loss deduction", amt "carryforward" "Unused losses from years beginning after 2017"]
    body := .min (v 1) (atRate (.max 0 (v 0)) nolPercent) }
def interest : Rule :=
  { fn := "BusinessInterestAllowed", title := "Business interest deduction allowed", jur := "federal", cat := "income", records := ["fed-business-interest-limit"], cite := "IRC 163(j)(1)"
    doc := "business interest that may be deducted this year: interest income plus 30% of adjusted taxable income plus floor plan interest, at most the interest paid. Small businesses under the gross receipts test are exempt from this limit."
    inputs := [amt "interestPaid" "Business interest expense, including amounts carried from earlier years", amt "interestIncome" "Business interest income",
      signed "adjustedIncome" "Adjusted taxable income (before interest, losses, depreciation and amortization)", amt "floorPlan" "Floor plan financing interest"]
    body := .min (v 0) (v 1 + atRate (.max 0 (v 2)) interestPercent + v 3) }
def gifts : Rule :=
  { fn := "CorporateCharitableDeduction", title := "Corporate charitable deduction allowed", jur := "federal", cat := "income", records := ["fed-corporate-charitable-limit"], cite := "IRC 170(b)(2)(A)"
    doc := "charitable gifts a corporation may deduct this year: gifts up to 10% of taxable income, less a floor of 1% of taxable income."
    inputs := [amt "gifts" "Gifts made or carried forward", signed "income" "Taxable income before the charitable deduction"]
    body := .max 0 (.min (v 0) (atRate (.max 0 (v 1)) giftCap) - atRate (.max 0 (v 1)) giftFloor) }
def s179 : Rule :=
  { fn := "Section179Allowed", title := "Section 179 expensing allowed", jur := "federal", cat := "income", records := ["fed-section-179"], cite := "IRC 179(b)(1)-(3); Rev. Proc. 2025-32, sec. 4.24"
    doc := "the cost of equipment that may be deducted at once under section 179: at most $2,560,000, reduced dollar for dollar by purchases above $4,090,000, and at most the income of the business."
    inputs := [amt "cost" "Cost of section 179 property placed in service in the year", signed "businessIncome" "Taxable income from active businesses before this deduction"]
    body := .max 0 (.min (.min (v 0) (v 1)) (.max 0 (s179Max - .max 0 (v 0 - s179From)))) }

/-! ## Owner's income tax -/

def zeroFrom : Param := { name := "zero", value := 0, unit := "scale", shown := "", cite := "", source := "", quote := "" }
def bracket (tbl : String) (i : Nat) (cite : String) (lo : Int) (loS : String) (base : Int) (baseS : String) (rate : Int) (rateS quote : String) : Row :=
  { lo := ⟨s!"{tbl}From{i}", lo, "cents", loS, cite, rp2532, quote⟩
    base := ⟨s!"{tbl}Base{i}", base, "cents", baseS, cite, rp2532, quote⟩
    rate := ⟨s!"{tbl}Rate{i}", rate, "rate", rateS, cite, rp2532, quote⟩ }

/-- Married filing jointly. -/
def inMfj : List Row :=
  let c := "Rev. Proc. 2025-32, sec. 4.01, Table 1 (IRC 1(j)(2))"
  [ bracket "inMfj" 7 c 76870000 "$768,700" 20658350 "$206,583.50" 37000 "37%" "Over $768,700 $206,583.50 plus 37% of",
    bracket "inMfj" 6 c 51245000 "$512,450" 11689600 "$116,896" 35000 "35%" "Over $512,450 but not over $116,896 plus 35% of",
    bracket "inMfj" 5 c 40355000 "$403,550" 8204800 "$82,048" 32000 "32%" "Over $403,550 but not over $82,048 plus 32% of",
    bracket "inMfj" 4 c 21140000 "$211,400" 3593200 "$35,932" 24000 "24%" "Over $211,400 but not over $35,932 plus 24% of",
    bracket "inMfj" 3 c 10080000 "$100,800" 1160000 "$11,600" 22000 "22%" "Over $100,800 but not over $11,600 plus 22% of",
    bracket "inMfj" 2 c 2480000 "$24,800" 248000 "$2,480" 12000 "12%" "Over $24,800 but not over $2,480 plus 12% of",
    { lo := zeroFrom, base := zeroFrom, rate := ⟨"inMfjRate1", 10000, "rate", "10%", c, rp2532, "Not over $24,800 10% of the taxable income"⟩ } ]

/-- Head of household. -/
def inHoh : List Row :=
  let c := "Rev. Proc. 2025-32, sec. 4.01, Table 2 (IRC 1(j)(2))"
  [ bracket "inHoh" 7 c 64060000 "$640,600" 19117100 "$191,171" 37000 "37%" "Over $640,600 $191,171 plus 37% of",
    bracket "inHoh" 6 c 25620000 "$256,200" 5663100 "$56,631" 35000 "35%" "Over $256,200 but $56,631 plus 35% of",
    bracket "inHoh" 5 c 20175000 "$201,750" 3920700 "$39,207" 32000 "32%" "Over $201,750 but $39,207 plus 32% of",
    bracket "inHoh" 4 c 10570000 "$105,700" 1615500 "$16,155" 24000 "24%" "Over $105,700 but $16,155 plus 24% of",
    bracket "inHoh" 3 c 6745000 "$67,450" 774000 "$7,740" 22000 "22%" "Over $67,450 but $7,740 plus 22% of",
    bracket "inHoh" 2 c 1770000 "$17,700" 177000 "$1,770" 12000 "12%" "Over $17,700 but $1,770 plus 12% of",
    { lo := zeroFrom, base := zeroFrom, rate := ⟨"inHohRate1", 10000, "rate", "10%", c, rp2532, "Not over $17,700 10% of the taxable income"⟩ } ]

/-- Single. -/
def inSingle : List Row :=
  let c := "Rev. Proc. 2025-32, sec. 4.01, Table 3 (IRC 1(j)(2))"
  [ bracket "inSingle" 7 c 64060000 "$640,600" 19297925 "$192,979.25" 37000 "37%" "Over $640,600 $192,979.25 plus 37% of",
    bracket "inSingle" 6 c 25622500 "$256,225" 5844800 "$58,448" 35000 "35%" "Over $256,225 but $58,448 plus 35% of",
    bracket "inSingle" 5 c 20177500 "$201,775" 4102400 "$41,024" 32000 "32%" "Over $201,775 but $41,024 plus 32% of",
    bracket "inSingle" 4 c 10570000 "$105,700" 1796600 "$17,966" 24000 "24%" "Over $105,700 but $17,966 plus 24% of",
    bracket "inSingle" 3 c 5040000 "$50,400" 580000 "$5,800" 22000 "22%" "Over $50,400 but $5,800 plus 22% of",
    bracket "inSingle" 2 c 1240000 "$12,400" 124000 "$1,240" 12000 "12%" "Over $12,400 but $1,240 plus 12% of",
    { lo := zeroFrom, base := zeroFrom, rate := ⟨"inSingleRate1", 10000, "rate", "10%", c, rp2532, "Not over $12,400 10% of the taxable income"⟩ } ]

/-- Married filing separately. -/
def inMfs : List Row :=
  let c := "Rev. Proc. 2025-32, sec. 4.01, Table 4 (IRC 1(j)(2))"
  [ bracket "inMfs" 7 c 38435000 "$384,350" 10329175 "$103,291.75" 37000 "37%" "Over $384,350 $103,291.75 plus 37% of",
    bracket "inMfs" 6 c 25622500 "$256,225" 5844800 "$58,448" 35000 "35%" "Over $256,225 but $58,448 plus 35% of",
    bracket "inMfs" 5 c 20177500 "$201,775" 4102400 "$41,024" 32000 "32%" "Over $201,775 but $41,024 plus 32% of",
    bracket "inMfs" 4 c 10570000 "$105,700" 1796600 "$17,966" 24000 "24%" "Over $105,700 but $17,966 plus 24% of",
    bracket "inMfs" 3 c 5040000 "$50,400" 580000 "$5,800" 22000 "22%" "Over $50,400 but $5,800 plus 22% of",
    bracket "inMfs" 2 c 1240000 "$12,400" 124000 "$1,240" 12000 "12%" "Over $12,400 but $1,240 plus 12% of",
    { lo := zeroFrom, base := zeroFrom, rate := ⟨"inMfsRate1", 10000, "rate", "10%", c, rp2532, "Not over $12,400 10% of the taxable income"⟩ } ]



def incomeRule (fn who : String) (t : List Row) : Rule :=
  { fn := fn, title := fn, jur := "federal", cat := "helper", unit := "scaled"
    doc := s!"income tax from the 2026 rate table for {who}, in units of 1/100,000 cent."
    inputs := [⟨"taxable", "cents", 0, maxAnnual, "Taxable income"⟩], body := schedule (v 0) t }
def incomeMfj := incomeRule "IncomeTaxMfj" "married filing jointly" inMfj
def incomeHoh := incomeRule "IncomeTaxHoh" "head of household" inHoh
def incomeSingle := incomeRule "IncomeTaxSingle" "single" inSingle
def incomeMfs := incomeRule "IncomeTaxMfs" "married filing separately" inMfs

def statusInput : Input := ⟨"status", "choice:Single,Married filing jointly,Head of household,Married filing separately", 0, 3, "Filing status"⟩
/-- Choose by filing status. -/
def byStatus (s single mfj hoh mfs : Expr) : Expr := .ifEq s 1 mfj (.ifEq s 2 hoh (.ifEq s 3 mfs single))

def individual : Rule :=
  { fn := "IndividualIncomeTax", title := "Owner's federal income tax", jur := "federal", cat := "income", records := ["fed-individual-income-tax"], cite := "IRC 1(j)(2); Rev. Proc. 2025-32, sec. 4.01"
    doc := "regular income tax from the 2026 rate tables on ordinary taxable income, before credits. For sole proprietors, partners and S corporation shareholders. Rounded once, to the nearest cent."
    inputs := [amt "taxableIncome" "Ordinary taxable income after deductions", statusInput]
    body := .letE "scaled" (byStatus (v 1) (incomeSingle.app [v 0]) (incomeMfj.app [v 0]) (incomeHoh.app [v 0]) (incomeMfs.app [v 0])) <|
      halfUp.app [.max 0 (v 2), rateScale] }

def stdDed (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "Rev. Proc. 2025-32, sec. 4.14; IRC 63(c)(2)", rp2532, quote⟩
def sdMfj := stdDed "standardDeductionMfj" 3220000 "$32,200" "Married Individuals Filing Joint Returns and Surviving Spouses $32,200"
def sdHoh := stdDed "standardDeductionHoh" 2415000 "$24,150" "Heads of Households (§ 1(j)(2)(B)) $24,150"
def sdSingle := stdDed "standardDeductionSingle" 1610000 "$16,100" "Unmarried Individuals (other than Surviving Spouses and Heads of $16,100"
def sdMfs := stdDed "standardDeductionMfs" 1610000 "$16,100" "Married Individuals Filing Separate Returns (§ 1(j)(2)(D)) $16,100"
def standardDeduction : Rule :=
  { fn := "StandardDeduction", title := "Standard deduction", jur := "federal", cat := "income", records := ["fed-individual-income-tax"], cite := "IRC 63(c)(2); Rev. Proc. 2025-32, sec. 4.14"
    doc := "the basic 2026 standard deduction by filing status, without the additional amounts for age or blindness."
    inputs := [statusInput], body := byStatus (v 0) sdSingle sdMfj sdHoh sdMfs }

def qbiRate : Param := ⟨"qbiRate", 20000, "rate", "20 percent", "IRC 199A(a), (b)(2)(A)", usc "199A", "20 percent of the taxpayer’s qualified business income with respect to the qualified trade or business"⟩
def qbiMin : Param := ⟨"qbiMinimumDeduction", 40000, "cents", "$400", "IRC 199A(i)(1)(B)", usc "199A", "(A) the amount of such deduction determined without regard to this subsection, or (B) $400."⟩
def qbiMinFrom : Param := ⟨"qbiMinimumFrom", 100000, "cents", "$1,000", "IRC 199A(i)(2)(A)", usc "199A", "all active qualified trades or businesses of the taxpayer for such taxable year is at least $1,000"⟩
def qbi : Rule :=
  { fn := "QbiDeductionBelowThreshold", title := "Qualified business income deduction (simple case)", jur := "federal", cat := "income", records := ["fed-qbi-deduction"], cite := "IRC 199A(a), (b)(3)(A), (i)"
    doc := "the owner's 20% deduction for qualified business income when taxable income is at or below the yearly threshold, so that the wage and property limits do not apply: the lesser of 20% of business income and 20% of taxable income less net capital gain, but at least $400 when active business income is $1,000 or more."
    inputs := [amt "businessIncome" "Qualified business income from businesses in which the owner takes part", amt "taxableIncome" "Taxable income before this deduction", amt "capitalGain" "Net capital gain and qualified dividends"]
    body := .letE "deduction" (.min (atRate (v 0) qbiRate) (atRate (.max 0 (v 1 - v 2)) qbiRate)) <|
      .ifLe qbiMinFrom (v 0) (.max (v 3) qbiMin) (v 3) }
def qbiThr (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "Rev. Proc. 2025-32, sec. 4.26; IRC 199A(e)(2)", rp2532, quote⟩
def qtMfj := qbiThr "qbiThresholdMfj" 40350000 "$403,500" "Married Individuals Filing Joint Returns $403,500"
def qtMfs := qbiThr "qbiThresholdMfs" 20177500 "$201,775" "Married Individuals Filing Separate $201,775"
def qtOther := qbiThr "qbiThresholdOther" 20175000 "$201,750" "All Other Returns $201,750"
def qbiThreshold : Rule :=
  { fn := "QbiThreshold", title := "Qualified business income threshold", jur := "federal", cat := "income", records := ["fed-qbi-deduction"], cite := "IRC 199A(e)(2); Rev. Proc. 2025-32, sec. 4.26"
    doc := "the 2026 taxable income up to which the simple qualified business income deduction applies."
    inputs := [statusInput], body := byStatus (v 0) qtOther qtMfj qtOther qtMfs }

/-! ## Health coverage payments by larger employers (4980H) -/

def rp2526 : String := "federal/pubs/rp-25-26.txt"
def acaA : Param := ⟨"acaPaymentA", 334000, "cents", "$3,340", "Rev. Proc. 2025-26, sec. 2; IRC 4980H(c)(1)", rp2526, "the adjusted $2,000 amount under § 4980H(c)(1) is $3,340"⟩
def acaB : Param := ⟨"acaPaymentB", 501000, "cents", "$5,010", "Rev. Proc. 2025-26, sec. 2; IRC 4980H(b)(1)", rp2526, "the adjusted $3,000 amount under § 4980H(b)(1) is $5,010"⟩
/-- Bulletin 2026-22 with Rev. Proc. 2026-22: the amounts for 2027. -/
def bulletin2622 : String := "federal/pubs/irb-2026-22.txt"
def acaA27 : Param := ⟨"acaPaymentA2027", 378000, "cents", "$3,780", "Rev. Proc. 2026-22, sec. 2; IRC 4980H(c)(1)", bulletin2622, "For calendar year 2027, the adjusted $2,000 amount under § 4980H(c)(1) is $3,780"⟩
def acaB27 : Param := ⟨"acaPaymentB2027", 567000, "cents", "$5,670", "Rev. Proc. 2026-22, sec. 2; IRC 4980H(b)(1)", bulletin2622, "the adjusted $3,000 amount under § 4980H(b)(1) is $5,670"⟩
/-- The amounts change every year, so the year is a question and not a silent assumption (review 004, point 1). -/
def acaYearInput : Input := ⟨"year", "choice:2026,2027", 0, 1, "Calendar year of the month without coverage"⟩
def acaFree : Param := ⟨"acaFreeEmployees", 30, "count", "30", "IRC 4980H(c)(2)(D)(i)", usc "4980H", "full-time employees during any month shall be reduced by 30 solely for purposes of calculating"⟩
def acaSize : Param := ⟨"acaLargeEmployerSize", 50, "count", "50", "IRC 4980H(c)(2)(A)", usc "4980H", "employed an average of at least 50 full-time employees on business days during the preceding calendar year"⟩
def acaHours : Param := ⟨"acaHoursPerFte", 120, "count", "120", "IRC 4980H(c)(2)(E)", usc "4980H", "the aggregate number of hours of service of employees who are not full-time employees for the month by 120"⟩
def headcount (name doc : String) (hi : Int := 5000000) : Input := ⟨name, "count", 0, hi, doc⟩

def aleSize : Rule :=
  { fn := "AcaAverageEmployees", title := "Average employees for the ACA size test", jur := "federal", cat := "payroll", unit := "count", records := ["fed-aca-ale-status"], cite := "IRC 4980H(c)(2)(A), (E); 26 CFR 54.4980H-2(b)(1)"
    doc := "the average number of full-time employees and full-time equivalents over last year, rounded down as the regulation says. At 50 or more the employer must offer health coverage or may owe a payment."
    inputs := [headcount "fullTimeMonths" "Full-time employees (30+ hours a week) added up over the 12 months of last year" 60000000,
      headcount "partTimeHours" "Hours worked by all other employees over the 12 months, counting at most 120 hours per person per month" 10000000000]
    body := (v 0 * acaHours + v 1) / (acaHours * 12) }
def aleTest : Rule :=
  { fn := "AcaIsLargeEmployer", title := "Must the employer offer health coverage?", jur := "federal", cat := "payroll", unit := "flag", records := ["fed-aca-ale-status"], cite := aleSize.cite
    doc := "1 if last year's average was at least 50 full-time employees and equivalents, so that the employer must offer health coverage or may owe a payment; otherwise 0."
    inputs := aleSize.inputs
    body := .ifLe acaSize (aleSize.app [v 0, v 1]) 1 0 }
def acaNoOffer : Rule :=
  { fn := "AcaPaymentNoCoverage", title := "ACA payment for not offering coverage", jur := "federal", cat := "payroll", records := ["fed-aca-4980h-a"], cite := "IRC 4980H(a), (c)(1), (c)(2)(D); Rev. Proc. 2025-26; Rev. Proc. 2026-22"
    doc := "the payment for one month in which a large employer did not offer coverage to at least 95% of full-time employees and at least one of them got a premium tax credit: one-twelfth of $3,340 (2026) or $3,780 (2027) for each full-time employee after the first 30."
    inputs := [headcount "fullTime" "Full-time employees in the month", acaYearInput]
    body := .letE "yearAmount" (.ifEq (v 1) 1 acaA27 acaA) (halfUp.app [.max 0 (v 0 - acaFree) * v 2, 12]) }
def acaOffer : Rule :=
  { fn := "AcaPaymentInadequateCoverage", title := "ACA payment for unaffordable or inadequate coverage", jur := "federal", cat := "payroll", records := ["fed-aca-4980h-b"], cite := "IRC 4980H(b); Rev. Proc. 2025-26; Rev. Proc. 2026-22"
    doc := "the payment for one month in which a large employer offered coverage but some full-time employees got a premium tax credit instead: one-twelfth of $5,010 (2026) or $5,670 (2027) for each of them, never more than the payment for offering no coverage at all."
    inputs := [headcount "fullTime" "Full-time employees in the month", headcount "credited" "Full-time employees who received a premium tax credit that month", acaYearInput]
    body := .letE "yearAmount" (.ifEq (v 2) 1 acaB27 acaB) (.min (halfUp.app [v 1 * v 3, 12]) (acaNoOffer.app [v 0, v 2])) }

/-! ## Late payroll tax deposits -/

def lateRate (i : Nat) (val : Int) (shown quote : String) : Param := ⟨s!"lateDepositRate{i}", val, "rate", shown, "IRC 6656(b)(1)(A)", usc "6656", quote⟩
def late1 := lateRate 1 2000 "2 percent" "2 percent if the failure is for not more than 5 days"
def late2 := lateRate 2 5000 "5 percent" "5 percent if the failure is for more than 5 days but not more than 15 days"
def late3 := lateRate 3 10000 "10 percent" "10 percent if the failure is for more than 15 days"
def lateDeposit : Rule :=
  { fn := "LateDepositPenalty", title := "Penalty for a late payroll tax deposit", jur := "federal", cat := "penalty", records := ["fed-failure-to-deposit"], cite := "IRC 6656(a), (b)(1)(A)"
    doc := "the penalty for depositing payroll taxes late: 2% up to 5 days, 5% up to 15 days, 10% after that. The 15% rate after an IRS demand is not included."
    inputs := [amt "deposit" "Amount deposited late", ⟨"daysLate", "count", 0, 36500, "Calendar days late"⟩]
    body := .letE "rate" (.ifLe (v 1) 0 0 (.ifLe (v 1) 5 late1 (.ifLe (v 1) 15 late2 late3))) (atRate (v 0) (v 2)) }

/-! ## Theorems -/

/-- **Corporate income tax: 21% of taxable income, nothing on a loss.**
Law: IRC 11(b).
Says: the tax is 21% of taxable income when positive and zero otherwise, to the nearest cent.
Why: correctness statement. A negative tax on a loss would be a refund the law does not give. -/
theorem corporate_correct (i : Int) : Nearest (corporate.run [i]) (max 0 i * 21000) 100000 ∧ (i ≤ 0 → corporate.run [i] = 0) := by
  show Nearest ((max 0 i * 21000 + 100000 / 2) / 100000) _ _ ∧ (i ≤ 0 → (max 0 i * 21000 + 100000 / 2) / 100000 = 0)
  unfold Nearest; omega

/-- **The published rate tables are exactly marginal-rate taxes, for all four filing statuses.**
Law: IRC 1(j)(2) as adjusted by Rev. Proc. 2025-32, section 4.01, Tables 1 to 4.
Says: each table's "base plus percent of the excess" form is non-decreasing and has no gap: a dollar above any threshold is taxed at the new rate and nothing else changes.
Why: these tables carry redundant base amounts, so the proof cross-checks every number in them. -/
theorem income_mfj (x : Int) (h : 0 ≤ x) : incomeMfj.run [x] = x * 10000 + max 0 (x - 2480000) * 2000 + max 0 (x - 10080000) * 10000 +
    max 0 (x - 21140000) * 2000 + max 0 (x - 40355000) * 8000 + max 0 (x - 51245000) * 3000 + max 0 (x - 76870000) * 2000 := by
  show eval [x] (schedule (v 0) inMfj) = _
  rw [eval_schedule]; simp only [eval, List.getD_cons_zero, inMfj, bracket, zeroFrom, List.map, Row.nums, pay]; omega
theorem income_hoh (x : Int) (h : 0 ≤ x) : incomeHoh.run [x] = x * 10000 + max 0 (x - 1770000) * 2000 + max 0 (x - 6745000) * 10000 +
    max 0 (x - 10570000) * 2000 + max 0 (x - 20175000) * 8000 + max 0 (x - 25620000) * 3000 + max 0 (x - 64060000) * 2000 := by
  show eval [x] (schedule (v 0) inHoh) = _
  rw [eval_schedule]; simp only [eval, List.getD_cons_zero, inHoh, bracket, zeroFrom, List.map, Row.nums, pay]; omega
theorem income_single (x : Int) (h : 0 ≤ x) : incomeSingle.run [x] = x * 10000 + max 0 (x - 1240000) * 2000 + max 0 (x - 5040000) * 10000 +
    max 0 (x - 10570000) * 2000 + max 0 (x - 20177500) * 8000 + max 0 (x - 25622500) * 3000 + max 0 (x - 64060000) * 2000 := by
  show eval [x] (schedule (v 0) inSingle) = _
  rw [eval_schedule]; simp only [eval, List.getD_cons_zero, inSingle, bracket, zeroFrom, List.map, Row.nums, pay]; omega
theorem income_mfs (x : Int) (h : 0 ≤ x) : incomeMfs.run [x] = x * 10000 + max 0 (x - 1240000) * 2000 + max 0 (x - 5040000) * 10000 +
    max 0 (x - 10570000) * 2000 + max 0 (x - 20177500) * 8000 + max 0 (x - 25622500) * 3000 + max 0 (x - 38435000) * 2000 := by
  show eval [x] (schedule (v 0) inMfs) = _
  rw [eval_schedule]; simp only [eval, List.getD_cons_zero, inMfs, bracket, zeroFrom, List.map, Row.nums, pay]; omega

/-- **A year of withholding equals the year's income tax, for an employee with one job and the standard deduction.**
Law: Pub. 15-T (2026) schedules and line 1g, against Rev. Proc. 2025-32 tables and standard deduction.
Says: for joint filers, single filers and heads of household, the annual tentative withholding on wages W (Step 2 box not checked) is exactly the income tax on W minus the standard deduction.
Why: this is the purpose of the withholding system, and it links two independently published IRS documents. Any wrong number in either (about 50 of them) would break it.
Limits: one job all year, no other income, credits or itemized deductions; before per-paycheck rounding. -/
theorem withholding_equals_tax (w : Int) (h : 0 ≤ w) :
    whStdMfj.run [max 0 (w - 1290000)] = incomeMfj.run [max 0 (w - 3220000)] ∧
    whStdSingle.run [max 0 (w - 860000)] = incomeSingle.run [max 0 (w - 1610000)] ∧
    whStdHoh.run [max 0 (w - 860000)] = incomeHoh.run [max 0 (w - 2415000)] := by
  rw [income_mfj _ (by omega), income_single _ (by omega), income_hoh _ (by omega), stdMfj_marginal, stdSingle_marginal, stdHoh_marginal]
  unfold slice
  refine ⟨?_, ?_, ?_⟩ <;> omega

def tableSpec (x st : Int) : Int :=
  if st = 1 then incomeMfj.run [x] else if st = 2 then incomeHoh.run [x] else if st = 3 then incomeMfs.run [x] else incomeSingle.run [x]

theorem table_bounds (x y st : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    0 ≤ tableSpec x st ∧ tableSpec x st ≤ 37000 * x ∧ tableSpec x st ≤ tableSpec y st := by
  unfold tableSpec
  rw [income_mfj x hx, income_mfj y (by omega), income_hoh x hx, income_hoh y (by omega), income_mfs x hx, income_mfs y (by omega),
    income_single x hx, income_single y (by omega)]
  split
  · omega
  · split
    · omega
    · split <;> omega

/-- **Owner's income tax: the table amount to the nearest cent, never negative, never above 37%, never falling as income rises.**
Law: IRC 1(j)(2); Rev. Proc. 2025-32.
Says: all four statements, for every income and filing status.
Why: correctness plus the sanity properties used in published tests of tax software.
Limits: ordinary income only. Capital gains rates, credits, the alternative minimum tax and the net investment income tax are separate. -/
theorem individual_correct (x st : Int) (hx : 0 ≤ x) : Nearest (individual.run [x, st]) (tableSpec x st) 100000 := by
  have h := halfUp_nearest (max 0 (tableSpec x st)) 100000 (by decide)
  have e : max 0 (tableSpec x st) = tableSpec x st := by have := (table_bounds x x st hx (Int.le_refl _)).1; omega
  have r : individual.run [x, st] = halfUp.run [max 0 (tableSpec x st), 100000] := rfl
  rw [r]; rw [e] at h ⊢; exact h
theorem individual_bounds (x y st : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    0 ≤ individual.run [x, st] ∧ 100000 * individual.run [x, st] ≤ 37000 * x + 50000 ∧ individual.run [x, st] ≤ individual.run [y, st] := by
  have key := table_bounds x y st hx h
  have e : ∀ z, individual.run [z, st] = (max 0 (tableSpec z st) + 100000 / 2) / 100000 := fun _ => rfl
  rw [e, e]; omega

/-- **Loss deduction: the smaller of the carryforward and 80% of income.**
Law: IRC 172(a)(2)(B).
Says: the deduction never exceeds the carryforward, never exceeds 80% of positive income (to the nearest cent), and is zero in a loss year. So at least 20% of income stays taxable.
Why: treating old losses as a full offset is the classic error after the 2017 change.
Limits: losses from years before 2018 follow the older 100% rule and are not covered. -/
theorem nol_correct (i c : Int) (hc : 0 ≤ c) :
    ∃ cap, Nearest cap (max 0 i * 80000) 100000 ∧ nol.run [i, c] = min c cap ∧ 0 ≤ nol.run [i, c] ∧ (i ≤ 0 → nol.run [i, c] = 0) := by
  refine ⟨(max 0 i * 80000 + 100000 / 2) / 100000, by unfold Nearest; omega, rfl, ?_, ?_⟩
  · show 0 ≤ min c ((max 0 i * 80000 + 100000 / 2) / 100000); omega
  · show i ≤ 0 → min c ((max 0 i * 80000 + 100000 / 2) / 100000) = 0; omega

/-- **Interest limit: interest income, plus 30% of positive adjusted income, plus floor plan interest.**
Law: IRC 163(j)(1), last sentence: "The amount determined under subparagraph (B) shall not be less than zero."
Says: the deduction is the lesser of interest paid and that sum; a loss does not reduce it below interest income.
Why: the last sentence of the statute is easy to miss, and it only matters for loss years. -/
theorem interest_correct (p inc a f : Int) :
    ∃ cap, Nearest cap (max 0 a * 30000) 100000 ∧ interest.run [p, inc, a, f] = min p (inc + cap + f) :=
  ⟨(max 0 a * 30000 + 100000 / 2) / 100000, by unfold Nearest; omega, rfl⟩

/-- **Corporate gifts: only the part between 1% and 10% of income counts.**
Law: IRC 170(b)(2)(A) as amended for 2026: deductible "only to the extent that the aggregate ... exceeds 1 percent ... and does not exceed 10 percent".
Says: the deduction is never negative, never more than the gifts, and never more than 9% of income (plus a cent of rounding); gifts at or below 1% of income give nothing.
Why: the 1% floor is new in 2026, so older software does not have it. -/
theorem gifts_correct (g i : Int) (hg : 0 ≤ g) :
    0 ≤ gifts.run [g, i] ∧ gifts.run [g, i] ≤ g ∧ 100000 * gifts.run [g, i] ≤ 9000 * max 0 i + 100000 ∧ (100 * g ≤ i → gifts.run [g, i] = 0) := by
  show 0 ≤ max 0 (min g ((max 0 i * 10000 + 100000/2) / 100000) - (max 0 i * 1000 + 100000/2) / 100000) ∧
    max 0 (min g ((max 0 i * 10000 + 100000/2) / 100000) - (max 0 i * 1000 + 100000/2) / 100000) ≤ g ∧
    100000 * max 0 (min g ((max 0 i * 10000 + 100000/2) / 100000) - (max 0 i * 1000 + 100000/2) / 100000) ≤ 9000 * max 0 i + 100000 ∧
    (100 * g ≤ i → max 0 (min g ((max 0 i * 10000 + 100000/2) / 100000) - (max 0 i * 1000 + 100000/2) / 100000) = 0)
  omega

/-- **Section 179: capped at $2,560,000, reduced dollar for dollar above $4,090,000, gone at $6,650,000.**
Law: IRC 179(b)(1) to (3); Rev. Proc. 2025-32, section 4.24.
Says: the allowance never exceeds the cost, the income or the reduced limit, and is zero once purchases reach $6,650,000.
Why: $6,650,000 is not in the source; deriving the end of the phase-out checks both amounts together. -/
theorem s179_correct (c b : Int) (hc : 0 ≤ c) :
    0 ≤ s179.run [c, b] ∧ s179.run [c, b] ≤ c ∧ (0 ≤ b → s179.run [c, b] ≤ b) ∧ s179.run [c, b] ≤ 256000000 ∧
    (c ≤ 256000000 → c ≤ b → s179.run [c, b] = c) ∧ (665000000 ≤ c → s179.run [c, b] = 0) := by
  show 0 ≤ max 0 (min (min c b) (max 0 (256000000 - max 0 (c - 409000000)))) ∧ max 0 (min (min c b) (max 0 (256000000 - max 0 (c - 409000000)))) ≤ c ∧
    (0 ≤ b → max 0 (min (min c b) (max 0 (256000000 - max 0 (c - 409000000)))) ≤ b) ∧ max 0 (min (min c b) (max 0 (256000000 - max 0 (c - 409000000)))) ≤ 256000000 ∧
    (c ≤ 256000000 → c ≤ b → max 0 (min (min c b) (max 0 (256000000 - max 0 (c - 409000000)))) = c) ∧
    (665000000 ≤ c → max 0 (min (min c b) (max 0 (256000000 - max 0 (c - 409000000)))) = 0)
  omega

/-- **The business income threshold for each filing status, and the joint threshold is twice the single one.**
Law: IRC 199A(e)(2); Rev. Proc. 2025-32, section 4.26.
Says: status 0 (single) and 2 (head of household) use $201,750, 1 (joint) $403,500, 3 (married separately) $201,775.
Why: the odd $25 for separate filers is easily lost by "halving the joint amount" ($201,750). -/
theorem qbiThreshold_values : qbiThreshold.run [0] = 20175000 ∧ qbiThreshold.run [2] = 20175000 ∧ qbiThreshold.run [3] = 20177500 ∧
    qbiThreshold.run [1] = 2 * qbiThreshold.run [0] := by decide +kernel

/-- **Business income deduction, simple case: 20%, limited by 20% of other taxable income, at least $400 for an active business.**
Law: IRC 199A(a), (b)(2)(A), (i).
Says: the deduction is at least $400 when business income is at least $1,000; otherwise it is the smaller of the two 20% amounts.
Why: the $400 minimum is new for 2026.
Limits: valid only up to the income threshold (`QbiThreshold`); above it, wage and property limits apply and this rule must not be used. The statute's minimum can exceed taxable income; the
caller must not let the deduction create a loss. -/
theorem qbi_correct (q t g : Int) :
    ∃ a b, Nearest a (q * 20000) 100000 ∧ Nearest b (max 0 (t - g) * 20000) 100000 ∧
      qbi.run [q, t, g] = if 100000 ≤ q then max (min a b) 40000 else min a b :=
  ⟨(q * 20000 + 100000/2) / 100000, (max 0 (t - g) * 20000 + 100000/2) / 100000, by unfold Nearest; omega, by unfold Nearest; omega, rfl⟩

/-- **The ACA amounts of 2026 and 2027 follow from the statute's formula.**
Law: IRC 4980H(c)(5): amounts grow by the premium adjustment percentage and are rounded down to a multiple of $10; Rev. Proc. 2025-26: factor 1.6726771319; Rev. Proc. 2026-22: factor 1.8916224814.
Says: $2,000 and $3,000 times the factor of the year, rounded down to a multiple of $10, are $3,340 and $5,010 for 2026, $3,780 and $5,670 for 2027.
Why: checks the four published amounts against their legal derivation. -/
theorem aca_amounts : 2000 * 16726771319 / 10000000000 / 10 * 10 = (3340 : Int) ∧ 3000 * 16726771319 / 10000000000 / 10 * 10 = (5010 : Int) ∧
    2000 * 18916224814 / 10000000000 / 10 * 10 = (3780 : Int) ∧ 3000 * 18916224814 / 10000000000 / 10 * 10 = (5670 : Int) := by decide

/-- **An employer is "large" exactly when the 12-month average reaches 50.**
Law: IRC 4980H(c)(2)(A) and (E); 26 CFR 54.4980H-2(b)(1): "rounded to the next lowest whole number".
Says: the rule returns 50 or more if and only if full-time months times 120 plus part-time hours is at least 72,000 (50 x 12 x 120).
Why: this is a cliff: one hour can decide whether the whole regime applies. The proof shows that rounding down never moves the line.
Limits: the seasonal worker exception and the grouping of related companies are for the caller. -/
theorem ale_cliff (ft h : Int) : 50 ≤ aleSize.run [ft, h] ↔ 72000 ≤ ft * 120 + h := by
  show 50 ≤ (ft * 120 + h) / (120 * 12) ↔ _
  omega

/-- **ACA payments: the first 30 employees are free, each year has its own amount, and partial coverage never costs more than none.**
Law: IRC 4980H(a), (b)(1), (b)(2), (c)(2)(D); Rev. Proc. 2025-26 (2026) and 2026-22 (2027).
Says: the no-coverage payment is one-twelfth of $3,340 (2026) or $3,780 (2027) for each full-time employee above 30, to the nearest cent, and zero at 30 or fewer. The other payment is one-twelfth of $5,010 or $5,670 per
credited employee and is never larger.
Why: the overall limit in (b)(2) is what makes offering some coverage never worse than offering none; the proof confirms the rule respects it for every headcount. The year is an input because a caller once asked
this rule, then fixed to 2026, about 2027 and got an answer that was $9,240 too low. -/
theorem aca_correct (n c y : Int) :
    Nearest (acaNoOffer.run [n, y]) (max 0 (n - 30) * (if y = 1 then 378000 else 334000)) 12 ∧ (n ≤ 30 → acaNoOffer.run [n, y] = 0) ∧
    acaOffer.run [n, c, y] ≤ acaNoOffer.run [n, y] ∧
    ∃ b, Nearest b (c * (if y = 1 then 567000 else 501000)) 12 ∧ acaOffer.run [n, c, y] = min b (acaNoOffer.run [n, y]) := by
  refine ⟨halfUp_nearest (max 0 (n - 30) * (if y = 1 then 378000 else 334000)) 12 (by decide), ?_, ?_,
    ⟨halfUp.run [c * (if y = 1 then 567000 else 501000), 12], halfUp_nearest (c * (if y = 1 then 567000 else 501000)) 12 (by decide), rfl⟩⟩
  · intro h
    show (max 0 (n - 30) * (if y = 1 then 378000 else 334000) + 12 / 2) / 12 = 0
    rw [show max 0 (n - 30) = 0 by omega]; simp
  · exact Int.min_le_right _ _

/-- **Late deposit penalty: 2%, 5% or 10%, by days late.**
Law: IRC 6656(b)(1)(A)(i) to (iii).
Says: nothing when on time; 2% for 1 to 5 days, 5% for 6 to 15 days, 10% from day 16; to the nearest cent. The tiers replace each other and do not add up.
Why: the boundary days (5/6 and 15/16) are where such code is usually off by one. -/
theorem lateDeposit_correct (d n : Int) :
    Nearest (lateDeposit.run [d, n]) (d * (if n ≤ 0 then 0 else if n ≤ 5 then 2000 else if n ≤ 15 then 5000 else 10000)) 100000 :=
  halfUp_nearest (d * (if n ≤ 0 then 0 else if n ≤ 5 then 2000 else if n ≤ 15 then 5000 else 10000)) 100000 (by decide)

/-- **An employer is "large" exactly when full-time months plus part-time hours over 120 reach 600 for the year.**
Law: IRC 4980H(c)(2)(A) ("at least 50 full-time employees"), (E) (hours divided by 120); 26 CFR 54.4980H-2(b)(1) (average over twelve months, fractions dropped).
Says: the flag is 1 if and only if 120 x full-time months + part-time hours is at least 72,000 hours, which is 50 x 12 x 120.
Why: the test decides whether a payment of six figures is possible. Because fractions are dropped at the end, 49.99 is not large; the theorem gives the cut-off without any rounding.
Limits: seasonal workers and companies under common control follow further rules that are not modelled. -/
theorem aleTest_iff (f h : Int) : aleTest.run [f, h] = 1 ↔ 72000 ≤ f * 120 + h := by
  have r : aleTest.run [f, h] = if 50 ≤ (f * 120 + h) / (120 * 12) then 1 else 0 := rfl
  rw [r]; split <;> omega

/-- **Each of the three flat corporate penalty and excise taxes uses the rate of its own law.**
Law: IRC 4501(a) ("1 percent"), 531 ("20 percent"), 541 ("20 percent"), quoted at the constants.
Says: worked amounts, written from the words of the law and not from the constants: on $1,000.00 the tax is $10.00 for a stock buyback, $200.00 on accumulated earnings and $200.00 on undistributed personal holding company income.
Why: these rules share a proof that holds for any rate. It would accept a buyback tax of 20%. These amounts tie each tax to its own rate. The need was found by planting such faults (bench/mutation). -/
theorem flat_income_rates : buyback.rule.run [100000] = 1000 ∧ accumulated.rule.run [100000] = 20000 ∧ holding.rule.run [100000] = 20000 := by decide +kernel

/-- **Official example: $10,000 of equipment, but only $6,000 of income, so $6,000 is deducted.**
Law: 26 CFR 1.179-3(g)(4) (federal/cfr/t26/part1.txt): "a cash register costing $4,000 and office furniture costing $6,000", "ABC has $6,000 of taxable income derived from the active conduct of its restaurant business. Therefore, ABC may deduct only $6,000 of section 179 expenses and must carry forward the remaining $4,000".
Says: with $10,000 of property and $6,000 of income the rule allows $6,000, and $4,000 is left to carry forward.
Why: the inputs and results are copied from the regulation. The example is from 1992, when the dollar limits were far lower. It can be compared because the income limit decides, and that limit has not changed. -/
theorem s179_official : s179.run [400000 + 600000, 600000] = 600000 ∧ (400000 + 600000) - s179.run [400000 + 600000, 600000] = 400000 := by decide +kernel

def incomeRules : List Rule :=
  [corporate, buyback.rule, accumulated.rule, holding.rule, nol, interest, gifts, s179, incomeMfj, incomeHoh, incomeSingle, incomeMfs, individual,
   standardDeduction, qbi, qbiThreshold, aleSize, aleTest, acaNoOffer, acaOffer, lateDeposit]
def incomeParams : List Param :=
  [zeroFrom, corpRate, buybackRate, accumRate, phcRate, nolPercent, interestPercent, giftFloor, giftCap, s179Max, s179From, sdMfj, sdHoh, sdSingle, sdMfs,
   qbiRate, qbiMin, qbiMinFrom, qtMfj, qtMfs, qtOther, acaA, acaB, acaA27, acaB27, acaFree, acaSize, acaHours, late1, late2, late3] ++
  ((inMfj ++ inHoh ++ inSingle ++ inMfs).flatMap fun r => [r.lo, r.base, r.rate]).filter (·.shown ≠ "")

end TaxKernel.Federal
