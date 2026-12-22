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
def buybackLeast : Param := ⟨"stockRepurchaseLeast", 100000000, "cents", "$1,000,000", "IRC 4501(e)(3)", usc "4501",
  "in any case in which the total value of the stock repurchased during the taxable year does not exceed $1,000,000"⟩
def accumRate : Param := ⟨"accumulatedEarningsRate", 20000, "rate", "20 percent", "IRC 531", usc "531",
  "an accumulated earnings tax equal to 20 percent of the accumulated taxable income"⟩
def phcRate : Param := ⟨"personalHoldingRate", 20000, "rate", "20 percent", "IRC 541", usc "541",
  "a personal holding company tax equal to 20 percent of the undistributed personal holding company income"⟩

def accumulated : Flat := { fn := "AccumulatedEarningsTax", title := "Accumulated earnings tax", jur := "federal", cat := "income", records := ["fed-accumulated-earnings-tax"], cite := "IRC 531, 535", doc := "the 20% tax on a C corporation's income retained beyond the reasonable needs of the business.", input := amt "accumulated" "Accumulated taxable income (IRC 535)", rate := accumRate }
def holding : Flat := { fn := "PersonalHoldingCompanyTax", title := "Personal holding company tax", jur := "federal", cat := "income", records := ["fed-personal-holding-company-tax"], cite := "IRC 541, 545", doc := "the 20% tax on undistributed income of a closely held corporation with mostly passive income.", input := amt "undistributed" "Undistributed personal holding company income (IRC 545)", rate := phcRate }
def buyback : Rule :=
  { fn := "StockRepurchaseExcise", title := "Stock buyback excise tax", jur := "federal", cat := "excise", records := ["fed-stock-buyback"], cite := "IRC 4501(a), (c)(3), (e)(3)"
    doc := "the 1% excise tax on the stock that a listed corporation bought back in the year, less the stock it issued. Nothing is owed when it bought back $1,000,000 or less."
    inputs := [amt "repurchased" "Value of the stock repurchased in the year", amt "issued" "Value of the stock issued in the year, including to employees"]
    body := .ifLe (v 0) buybackLeast 0 (atRate (.max 0 (v 0 - v 1)) buybackRate) }

/-- A yes/no question; 0 is no and 1 is yes. -/
def bizYesNo (name doc : String) : Input := ⟨name, "choice:No,Yes", 0, 1, doc⟩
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

def receiptsMax : Param := ⟨"smallBusinessReceipts", 3200000000, "cents", "$32,000,000", "Rev. Proc. 2025-32, sec. 4.30; IRC 448(c), 163(j)(3)", rp2532, "average annual gross receipts of such entity for the 3-taxable-year period ending with the taxable year which precedes such taxable year does not exceed $32,000,000"⟩
def s179Suv : Param := ⟨"section179SuvMax", 3200000, "cents", "$32,000", "Rev. Proc. 2025-32, sec. 4.24; IRC 179(b)(5)(A)", rp2532, "the cost of any sport utility vehicle that may be taken into account under § 179 cannot exceed $32,000."⟩

def nol : Rule :=
  { fn := "NetOperatingLossDeduction", title := "Net operating loss deduction", jur := "federal", cat := "income", records := ["fed-nol-deduction"], cite := "IRC 172(a)(2)(B)"
    doc := "the deduction for losses carried forward from years after 2017: the carryforward, limited to 80% of this year's income before the deduction."
    inputs := [signed "income" "Taxable income before this deduction and before the deductions of sections 199A (business income) and 250 (foreign income)", amt "carryforward" "Unused losses from years beginning after 2017"]
    body := .min (v 1) (atRate (.max 0 (v 0)) nolPercent) }
def interest : Rule :=
  { fn := "BusinessInterestAllowed", title := "Business interest deduction allowed", jur := "federal", cat := "income", records := ["fed-business-interest-limit"], cite := "IRC 163(j)(1), (3); Rev. Proc. 2025-32, sec. 4.30"
    doc := "business interest that may be deducted this year: interest income plus 30% of adjusted taxable income plus floor plan interest, at most the interest paid. A business with average receipts of at most $32 million a year deducts all of it, unless it is a tax shelter."
    inputs := [amt "interestPaid" "Business interest expense, including amounts carried from earlier years", amt "interestIncome" "Business interest income",
      signed "adjustedIncome" "Adjusted taxable income: taxable income of the business before interest expense and interest income, loss carryovers, the business income deduction, depreciation, amortization, depletion, and foreign income that section 163(j)(8) leaves out",
      amt "floorPlan" "Floor plan financing interest",
      amt "averageReceipts" "Average yearly gross receipts of the last three tax years, together with companies under common control",
      bizYesNo "taxShelter" "Is the business a tax shelter that may not use the cash method (for example, one that passes more than 35% of its losses to owners who do not manage it)?"]
    body := .letE "limit" (v 1 + atRate (.max 0 (v 2)) interestPercent + v 3) <| .ifEq (v 5) 1 (.min (v 0) (v 6)) (.ifLe (v 4) receiptsMax (v 0) (.min (v 0) (v 6))) }
def gifts : Rule :=
  { fn := "CorporateCharitableDeduction", title := "Corporate charitable deduction allowed", jur := "federal", cat := "income", records := ["fed-corporate-charitable-limit"], cite := "IRC 170(b)(2)(A)"
    doc := "charitable gifts a corporation may deduct this year: gifts up to 10% of taxable income, less a floor of 1% of taxable income."
    inputs := [amt "gifts" "Gifts made or carried forward", signed "income" "Taxable income before the charitable deduction, the dividends received deduction and similar deductions for corporations, and losses carried back from later years"]
    body := .max 0 (.min (v 0) (atRate (.max 0 (v 1)) giftCap) - atRate (.max 0 (v 1)) giftFloor) }
def s179 : Rule :=
  { fn := "Section179Allowed", title := "Section 179 expensing allowed", jur := "federal", cat := "income", records := ["fed-section-179"], cite := "IRC 179(b)(1)-(3), (5); Rev. Proc. 2025-32, sec. 4.24"
    doc := "the cost of equipment that may be deducted at once under section 179: at most $2,560,000, reduced dollar for dollar by purchases above $4,090,000, and at most the income of the business. Of a sport utility vehicle at most $32,000 counts. Amounts held back in earlier years by the income limit may use what is left."
    inputs := [amt "cost" "Cost of all section 179 property placed in service in the year", signed "businessIncome" "Taxable income from active businesses before this deduction",
      amt "notElected" "Part of that cost that you choose not to deduct at once (leave out the part of a sport utility vehicle above $32,000)",
      amt "suv1" "Cost of a sport utility vehicle included in the cost: one built for public roads, rated at 14,000 pounds or less, and too heavy for the yearly limits on cars",
      amt "suv2" "Cost of a second sport utility vehicle included in the cost", amt "suv3" "Cost of a third sport utility vehicle included in the cost",
      amt "carryover" "Section 179 cost that the income limit held back in earlier years and that is still unused"]
    body := .max 0 (.min (.max 0 (v 0 - v 2 - .max 0 (v 3 - s179Suv) - .max 0 (v 4 - s179Suv) - .max 0 (v 5 - s179Suv)) + v 6)
      (.min (v 1) (.max 0 (s179Max - .max 0 (v 0 - s179From))))) }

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
/-- A surviving spouse with a dependent child uses the tax schedules and the standard deduction of a joint return (IRC 1(a)(2), 63(c)(2)(A)). -/
def statusJointSurvivor : Input := { statusInput with unit := "choice:Single,Married filing jointly or surviving spouse,Head of household,Married filing separately" }
/-- Some thresholds give a surviving spouse the amount of "any other case". -/
def statusSingleSurvivor : Input := { statusInput with unit := "choice:Single or surviving spouse,Married filing jointly,Head of household,Married filing separately" }
/-- Choose by filing status. -/
def byStatus (s single mfj hoh mfs : Expr) : Expr := .ifEq s 1 mfj (.ifEq s 2 hoh (.ifEq s 3 mfs single))

def individual : Rule :=
  { fn := "IndividualIncomeTax", title := "Owner's federal income tax", jur := "federal", cat := "income", records := ["fed-individual-income-tax"], cite := "IRC 1(j)(2); Rev. Proc. 2025-32, sec. 4.01"
    doc := "regular income tax from the 2026 rate tables on ordinary taxable income, before credits. For sole proprietors, partners and S corporation shareholders. Rounded once, to the nearest cent."
    inputs := [amt "taxableIncome" "Ordinary taxable income after deductions", statusJointSurvivor]
    body := .letE "scaled" (byStatus (v 1) (incomeSingle.app [v 0]) (incomeMfj.app [v 0]) (incomeHoh.app [v 0]) (incomeMfs.app [v 0])) <|
      halfUp.app [.max 0 (v 2), rateScale] }

def stdDed (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "Rev. Proc. 2025-32, sec. 4.14; IRC 63(c)(2)", rp2532, quote⟩
def sdMfj := stdDed "standardDeductionMfj" 3220000 "$32,200" "Married Individuals Filing Joint Returns and Surviving Spouses $32,200"
def sdHoh := stdDed "standardDeductionHoh" 2415000 "$24,150" "Heads of Households (§ 1(j)(2)(B)) $24,150"
def sdSingle := stdDed "standardDeductionSingle" 1610000 "$16,100" "Unmarried Individuals (other than Surviving Spouses and Heads of $16,100"
def sdMfs := stdDed "standardDeductionMfs" 1610000 "$16,100" "Married Individuals Filing Separate Returns (§ 1(j)(2)(D)) $16,100"
def sdAge : Param := ⟨"standardDeductionAddition", 165000, "cents", "$1,650", "Rev. Proc. 2025-32, sec. 4.14(3); IRC 63(f)(1), (2)", rp2532, "the additional standard deduction amount under § 63(f) for the aged or the blind is $1,650."⟩
def sdAgeSingle : Param := ⟨"standardDeductionAdditionUnmarried", 205000, "cents", "$2,050", "Rev. Proc. 2025-32, sec. 4.14(3); IRC 63(f)(3)", rp2532, "The additional standard deduction amount is increased to $2,050 if the individual is also unmarried and not a surviving spouse."⟩
def sdDependent : Param := ⟨"standardDeductionDependentMin", 135000, "cents", "$1,350", "Rev. Proc. 2025-32, sec. 4.14(2); IRC 63(c)(5)", rp2532, "cannot exceed the greater of (1) $1,350"⟩
def sdDependentPlus : Param := ⟨"standardDeductionDependentPlus", 45000, "cents", "$450", "Rev. Proc. 2025-32, sec. 4.14(2); IRC 63(c)(5)", rp2532, "the sum of $450 and the individual's earned income."⟩
def basicDeduction : Rule :=
  { fn := "BasicStandardDeduction", title := "Basic standard deduction", jur := "federal", cat := "helper"
    doc := "the basic 2026 standard deduction by filing status (Rev. Proc. 2025-32, sec. 4.14(1))."
    inputs := [statusJointSurvivor], body := byStatus (v 0) sdSingle sdMfj sdHoh sdMfs }
/-- What the standard deduction depends on besides the filing status. -/
def deductionInputs : List Input :=
  [bizYesNo "spouseItemizes" "Married filing separately: does either spouse itemize deductions?",
   ⟨"additions", "count", 0, 4, "How many of these are true: you are 65 or older, you are blind, and the same two for your spouse on a joint return"⟩,
   bizYesNo "dependent" "Can another taxpayer claim you as a dependent?", amt "earnedIncome" "Earned income of the year (it matters only for a dependent)"]
def standardDeduction : Rule :=
  { fn := "StandardDeduction", title := "Standard deduction", jur := "federal", cat := "income", records := ["fed-individual-income-tax"], cite := "IRC 63(c)(2), (3), (5), (6)(A), (f); Rev. Proc. 2025-32, sec. 4.14"
    doc := "the 2026 standard deduction: the basic amount for the filing status, which is lower for a dependent, plus $1,650 or $2,050 for each addition for age or blindness. Zero on separate returns when either spouse itemizes."
    inputs := statusJointSurvivor :: deductionInputs
    body :=
      .letE "basic" (basicDeduction.app [v 0]) <|
      .letE "limited" (.ifEq (v 3) 1 (.min (v 5) (.max sdDependent (sdDependentPlus + v 4))) (v 5)) <|
      .letE "forEach" (byStatus (v 0) sdAgeSingle sdAge sdAgeSingle sdAge) <|
      .letE "excluded" (.ifEq (v 0) 3 (v 1) 0) <|
      .ifEq (v 8) 1 0 (v 6 + v 2 * v 7) }

def qbiRate : Param := ⟨"qbiRate", 20000, "rate", "20 percent", "IRC 199A(a), (b)(2)(A)", usc "199A", "20 percent of the taxpayer’s qualified business income with respect to the qualified trade or business"⟩
def qbiMin : Param := ⟨"qbiMinimumDeduction", 40000, "cents", "$400", "IRC 199A(i)(1)(B)", usc "199A", "(A) the amount of such deduction determined without regard to this subsection, or (B) $400."⟩
def qbiMinFrom : Param := ⟨"qbiMinimumFrom", 100000, "cents", "$1,000", "IRC 199A(i)(2)(A)", usc "199A", "all active qualified trades or businesses of the taxpayer for such taxable year is at least $1,000"⟩
def qbiThr (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "Rev. Proc. 2025-32, sec. 4.26; IRC 199A(e)(2)", rp2532, quote⟩
def qtMfj := qbiThr "qbiThresholdMfj" 40350000 "$403,500" "Married Individuals Filing Joint Returns $403,500"
def qtMfs := qbiThr "qbiThresholdMfs" 20177500 "$201,775" "Married Individuals Filing Separate $201,775"
def qtOther := qbiThr "qbiThresholdOther" 20175000 "$201,750" "All Other Returns $201,750"
def rp2635 : String := "federal/pubs/rp-26-35.raw.txt"
def qbi27 (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "Rev. Proc. 2026-35, sec. 3.28; IRC 199A(e)(2), (i)(3)", rp2635, quote⟩
def qtMfj27 := qbi27 "qbiThresholdMfj2027" 41660000 "$416,600" "Married Individuals Filing Joint Returns $416,600"
def qtMfs27 := qbi27 "qbiThresholdMfs2027" 20832500 "$208,325" "Married Individuals Filing Separate Returns $208,325"
def qtOther27 := qbi27 "qbiThresholdOther2027" 20830000 "$208,300" "All Other Returns $208,300"
def qbiMin27 := qbi27 "qbiMinimumDeduction2027" 41500 "$415" "amount provided in § 199A(i)(1)(B) for active qualified business income is $415."
def qbiMinFrom27 := qbi27 "qbiMinimumFrom2027" 103000 "$1,030" "necessary for a taxpayer to be an \"applicable taxpayer\" under § 199A(i)(2)(A) is $1,030."
/-- The first day of the tax year decides which yearly amounts apply. -/
def startYear : Input := { name := "year", unit := "choice:2026,2027", lo := 0, hi := 1, doc := "Year in which the tax year begins" }
def qbiThreshold : Rule :=
  { fn := "QbiThreshold", title := "Qualified business income threshold", jur := "federal", cat := "income", records := ["fed-qbi-deduction"], cite := "IRC 199A(e)(2); Rev. Proc. 2025-32, sec. 4.26; Rev. Proc. 2026-35, sec. 3.28"
    doc := "the taxable income up to which the wage and property limits and the exclusion of service businesses do not touch the qualified business income deduction."
    inputs := [statusSingleSurvivor, startYear], body := .ifEq (v 1) 1 (byStatus (v 0) qtOther27 qtMfj27 qtOther27 qtMfs27) (byStatus (v 0) qtOther qtMfj qtOther qtMfs) }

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
    doc := "the average number of full-time employees and full-time equivalents over last year, rounded down as the regulation says. At 50 or more the employer must offer health coverage or may owe a payment. An employer may round the equivalents of each month to hundredths first; near 50 that can decide."
    inputs := [headcount "fullTimeMonths" "Full-time employees (30+ hours a week) added up over the 12 months of last year" 60000000,
      headcount "partTimeHours" "Hours worked by all other employees over the 12 months, counting at most 120 hours per person per month" 10000000000,
      bizYesNo "rounds" "Does the employer round each month's equivalents (the month's hours of these other employees divided by 120) to hundredths? Usually No. It matters only for an average within a hundredth of 50",
      headcount "roundedEquivalents" "Only if Yes: the sum of the 12 rounded months, in hundredths, so 119.96 is entered as 11996. Otherwise 0" 10000000000]
    body := .ifEq (v 2) 1 ((v 0 * (acaHours * 100) + .max (v 1 * 100 - acaHours * 6) (.min (v 1 * 100 + acaHours * 6) (v 3 * acaHours))) / (acaHours * 1200)) ((v 0 * acaHours + v 1) / (acaHours * 12)) }
def aleTest : Rule :=
  { fn := "AcaIsLargeEmployer", title := "Must the employer offer health coverage?", jur := "federal", cat := "payroll", unit := "flag", records := ["fed-aca-ale-status"], cite := "IRC 4980H(c)(2)(A), (B), (E); 26 CFR 54.4980H-2(b)(1), (2)"
    doc := "1 if last year's average was at least 50 full-time employees and equivalents, so that the employer must offer health coverage or may owe a payment; otherwise 0. Also 0 if only seasonal workers brought the number above 50, for 120 days or less."
    inputs := aleSize.inputs ++ [bizYesNo "seasonal" "Were there more than 50 full-time employees and equivalents on 120 days or fewer last year, and were those above 50 seasonal workers?"]
    body := .ifEq (v 4) 1 0 (.ifLe acaSize (aleSize.app [v 0, v 1, v 2, v 3]) 1 0) }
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
def lateNotice : Param := ⟨"lateDepositRateNotice", 15000, "rate", "15 percent", "IRC 6656(b)(1)(B)", usc "6656", "the applicable percentage shall be 15 percent"⟩
def lateDirect : Param := ⟨"lateDepositRateDirect", 10000, "rate", "10%", "IRS Pub. 15 (2026), section 11, Deposit Penalties", "federal/pubs/p15-2026.raw.txt", "10% Amounts that should have been deposited, but instead were paid directly to the IRS, or paid with your tax return."⟩
def lateDeposit : Rule :=
  { fn := "LateDepositPenalty", title := "Penalty for a late payroll tax deposit", jur := "federal", cat := "penalty", records := ["fed-failure-to-deposit"], cite := "IRC 6656(a), (b)(1); IRS Pub. 15 (2026), section 11"
    doc := "the penalty for depositing payroll taxes late: 2% up to 5 days, 5% up to 15 days, 10% after that or when the tax was paid to the IRS without a deposit, and 15% once the IRS has asked for it."
    inputs := [amt "deposit" "Amount deposited late", ⟨"daysLate", "count", 0, 36500, "Calendar days late"⟩,
      bizYesNo "afterNotice" "Was it still unpaid more than 10 days after the first IRS notice asking for it, or on the day the IRS demanded immediate payment?",
      bizYesNo "paidDirectly" "Was it paid directly to the IRS or with the return, although it had to be deposited?"]
    body := .letE "rate" (.ifEq (v 2) 1 lateNotice (.ifEq (v 3) 1 lateDirect (.ifLe (v 1) 0 0 (.ifLe (v 1) 5 late1 (.ifLe (v 1) 15 late2 late3))))) (atRate (v 0) (v 4)) }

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

/-- **A year of withholding equals the tax of the rate schedules on wages less the basic standard deduction.**
Law: Pub. 15-T (2026) schedules and line 1g, against the Rev. Proc. 2025-32 rate tables (section 4.01) and basic standard deduction (section 4.14(1)).
Says: for joint filers, single filers and heads of household, the annual tentative withholding on wages W (Step 2 box not checked) is exactly the tax of the rate schedule on W minus the basic standard deduction.
Why: this is the purpose of the withholding system, and it links two independently published IRS documents. Any wrong number in either (about 50 of them) would break it.
Limits: it compares two sets of tables and does not say what an employee owes. An employee who is 65 or older or blind has a larger deduction (a blind single employee $2,050 more), a dependent may have a smaller one, some
people itemize, and at lower incomes the return uses the IRS Tax Table. One job all year, no other income and no credits; before per-paycheck rounding. -/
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

/-- **Interest limit: interest income, plus 30% of positive adjusted income, plus floor plan interest; no limit for a small business.**
Law: IRC 163(j)(1), last sentence: "The amount determined under subparagraph (B) shall not be less than zero."; 163(j)(3): the limit "shall not apply" to a taxpayer that meets the gross receipts test of 448(c), "other than a tax shelter"; Rev. Proc. 2025-32, section 4.30.
Says: with average receipts of at most $32,000,000 and no tax shelter, all the interest is deductible. Otherwise the deduction is the lesser of interest paid and the three-part sum; a loss does not reduce it below interest income.
Why: the last sentence of the statute is easy to miss, and it only matters for loss years. Most small firms are outside the limit altogether. -/
theorem interest_correct (p inc a f r s : Int) :
    ∃ cap, Nearest cap (max 0 a * 30000) 100000 ∧ interest.run [p, inc, a, f, r, s] = if s ≠ 1 ∧ r ≤ 3200000000 then p else min p (inc + cap + f) := by
  refine ⟨(max 0 a * 30000 + 100000 / 2) / 100000, by unfold Nearest; omega, ?_⟩
  show (if s = 1 then min p (inc + (max 0 a * 30000 + 100000 / 2) / 100000 + f) else if r ≤ 3200000000 then p else min p (inc + (max 0 a * 30000 + 100000 / 2) / 100000 + f)) = _
  repeat' split
  all_goals omega

/-- **Corporate gifts: exactly the part between 1% and 10% of income counts.**
Law: IRC 170(b)(2)(A) as amended for 2026: deductible "only to the extent that the aggregate of such contributions exceeds 1 percent of the taxpayer's taxable income for the taxable year and does not exceed 10 percent".
Says: the deduction is the gifts, but not more than 10% of income, less 1% of income, and never below zero; a loss counts as an income of zero, and each percentage is taken to the nearest cent. On an income of $1,000,000,
gifts of $5,000 give nothing, $50,000 give $40,000 and $500,000 give $90,000.
Why: the 1% floor is new in 2026, so older software does not have it. An earlier version of this theorem gave only bounds, which a rule that always answers zero would also satisfy; the second check of theorems against the law found that.
Limits: gifts of land for conservation by a farm or Native Corporation, and gifts of food from inventory, have limits of their own; that they are absent is a condition of the rule. What is carried to later years is not computed. -/
theorem gifts_correct (g i : Int) :
    gifts.run [g, i] = max 0 (min g ((max 0 i * 10 + 50) / 100) - (max 0 i + 50) / 100) ∧
    gifts.run [500000, 100000000] = 0 ∧ gifts.run [5000000, 100000000] = 4000000 ∧ gifts.run [50000000, 100000000] = 9000000 := by
  refine ⟨?_, by decide +kernel⟩
  show max 0 (min g ((max 0 i * 10000 + 100000/2) / 100000) - (max 0 i * 1000 + 100000/2) / 100000) = _
  omega

/-- **Corporate gifts: the deduction never exceeds the gifts or 9% of income.**
Law: IRC 170(b)(2)(A), the difference between the ceiling of 10 percent and the floor of 1 percent.
Says: the deduction is between zero and the gifts, at most 9% of income plus a cent of rounding, and zero when the gifts are 1% of income or less.
Why: quick checks that need no computation. The theorem before this one fixes the amount. -/
theorem gifts_bounds (g i : Int) (hg : 0 ≤ g) :
    0 ≤ gifts.run [g, i] ∧ gifts.run [g, i] ≤ g ∧ 100000 * gifts.run [g, i] ≤ 9000 * max 0 i + 100000 ∧ (100 * g ≤ i → gifts.run [g, i] = 0) := by
  rw [(gifts_correct g i).1]; omega

/-- **Section 179: capped at $2,560,000, reduced dollar for dollar above $4,090,000, gone at $6,650,000.**
Law: IRC 179(b)(1) to (3); Rev. Proc. 2025-32, section 4.24.
Says: the allowance never exceeds the income or the reduced limit; without a carryover it never exceeds the cost; it is the whole cost when that is within every limit and there is no sport utility vehicle; and it is zero once purchases reach $6,650,000.
Why: $6,650,000 is not in the source; deriving the end of the phase-out checks both amounts together. -/
theorem s179_bounds (c b n s1 s2 s3 k : Int) (hc : 0 ≤ c) (hn : 0 ≤ n) (hk : 0 ≤ k) :
    0 ≤ s179.run [c, b, n, s1, s2, s3, k] ∧ s179.run [c, b, n, s1, s2, s3, k] ≤ c + k ∧ (0 ≤ b → s179.run [c, b, n, s1, s2, s3, k] ≤ b) ∧ s179.run [c, b, n, s1, s2, s3, k] ≤ 256000000 ∧
    (c ≤ 256000000 → c ≤ b → s179.run [c, b, 0, 0, 0, 0, 0] = c) ∧ (665000000 ≤ c → s179.run [c, b, n, s1, s2, s3, k] = 0) := by
  have e : ∀ n s1 s2 s3 k, s179.run [c, b, n, s1, s2, s3, k] = max 0 (min (max 0 (c - n - max 0 (s1 - 3200000) - max 0 (s2 - 3200000) - max 0 (s3 - 3200000)) + k)
    (min b (max 0 (256000000 - max 0 (c - 409000000))))) := fun _ _ _ _ _ => rfl
  rw [e, e]; omega

/-- The part of a sport utility vehicle's cost that section 179 does not count: what lies above $32,000. -/
def suvLost (x : Int) : Int := if x ≤ 3200000 then 0 else x - 3200000
/-- The elected cost of the year, IRC 179(b)(5)(A) and (c). -/
def s179Elected (c n s1 s2 s3 : Int) : Int := max 0 (c - n - suvLost s1 - suvLost s2 - suvLost s3)
/-- The smaller of the yearly limit, IRC 179(b)(1) and (2), and business income, (b)(3)(A). -/
def s179Free (c b : Int) : Int := min (max 0 (256000000 - max 0 (c - 409000000))) (max 0 b)

/-- **Section 179 in the order of the statute: elect, cap, limit to income, then add old amounts.**
Law: IRC 179(b)(1), (2), (3)(A), (3)(B) and (5)(A); Rev. Proc. 2025-32, section 4.24.
Says: take the elected cost, with at most $32,000 of each sport utility vehicle. The amount allowed on it is the least of that, the yearly limit after the reduction for purchases above $4,090,000, and business income (nothing in
a loss year). An amount held back in earlier years is added up to what the smaller of yearly limit and income leaves free.
Why: the rule uses one short formula; this is the text of the law step by step, and the proof shows that both always agree.
Limits: at most three sport utility vehicles. The full cost of such a vehicle counts towards the $4,090,000; the law does not say so in so many words. -/
theorem s179_correct (c b n s1 s2 s3 k : Int) (hk : 0 ≤ k) :
    s179.run [c, b, n, s1, s2, s3, k] = min (s179Elected c n s1 s2 s3) (s179Free c b) + min k (s179Free c b - min (s179Elected c n s1 s2 s3) (s179Free c b)) := by
  have e : s179.run [c, b, n, s1, s2, s3, k] = max 0 (min (max 0 (c - n - max 0 (s1 - 3200000) - max 0 (s2 - 3200000) - max 0 (s3 - 3200000)) + k)
    (min b (max 0 (256000000 - max 0 (c - 409000000))))) := rfl
  have h : ∀ x, suvLost x = max 0 (x - 3200000) := by intro x; unfold suvLost; split <;> omega
  rw [e]; unfold s179Elected s179Free; rw [h, h, h]
  clear e h
  have h1 : 0 ≤ max 0 (c - n - max 0 (s1 - 3200000) - max 0 (s2 - 3200000) - max 0 (s3 - 3200000)) := by omega
  have h2 : 0 ≤ max 0 (256000000 - max 0 (c - 409000000)) := by omega
  generalize max 0 (c - n - max 0 (s1 - 3200000) - max 0 (s2 - 3200000) - max 0 (s3 - 3200000)) = el at *
  generalize max 0 (256000000 - max 0 (c - 409000000)) = l at *
  omega

/-- **One sport utility vehicle for $50,000 gives $32,000 at once.**
Law: IRC 179(b)(5)(A); Rev. Proc. 2025-32, section 4.24: "the cost of any sport utility vehicle that may be taken into account under § 179 cannot exceed $32,000."
Says: with $100,000 of business income the deduction is $32,000 for the vehicle and $50,000 for a machine of the same price. A machine for $10,000 with $30,000 held back in earlier years and $25,000 of income gives $25,000.
Why: this rule once allowed the full $50,000 for the vehicle. -/
theorem s179_examples : s179.run [5000000, 10000000, 0, 5000000, 0, 0, 0] = 3200000 ∧ s179.run [5000000, 10000000, 0, 0, 0, 0, 0] = 5000000 ∧
    s179.run [1000000, 2500000, 0, 0, 0, 0, 3000000] = 2500000 := by decide +kernel

/-- **Standard deduction: basic amount, a lower one for a dependent, additions for age and blindness, nothing if a separate spouse itemizes.**
Law: IRC 63(c)(2), (3), (5), (6)(A) and (f); Rev. Proc. 2025-32, section 4.14.
Says: on separate returns with itemizing by either spouse the deduction is zero. Otherwise it is $32,200 (joint), $24,150 (head of household) or $16,100; for a dependent at most the greater of $1,350 and earned income plus $450; plus, for
each addition, $1,650 for a married person or surviving spouse and $2,050 for anyone else.
Why: the amounts are written out here a second time, straight from the revenue procedure.
Limits: the rule does not check how many additions a person can have. -/
theorem standardDeduction_correct (st sp n dep e : Int) :
    standardDeduction.run [st, sp, n, dep, e] =
      if st = 3 ∧ sp = 1 then 0 else
        (let basic := if st = 1 then 3220000 else if st = 2 then 2415000 else 1610000
         if dep = 1 then min basic (max 135000 (e + 45000)) else basic) + n * (if st = 1 ∨ st = 3 then 165000 else 205000) := by
  have r : standardDeduction.run [st, sp, n, dep, e] = if (if st = 3 then sp else 0) = 1 then 0 else
      (if dep = 1 then min (if st = 1 then 3220000 else if st = 2 then 2415000 else if st = 3 then 1610000 else 1610000) (max 135000 (45000 + e))
        else (if st = 1 then 3220000 else if st = 2 then 2415000 else if st = 3 then 1610000 else 1610000)) +
      n * (if st = 1 then 165000 else if st = 2 then 205000 else if st = 3 then 165000 else 205000) := rfl
  rw [r]
  by_cases h1 : st = 1 <;> by_cases h2 : st = 2 <;> by_cases h3 : st = 3 <;> by_cases h4 : sp = 1 <;> by_cases h5 : dep = 1 <;> simp [h1, h2, h3, h4, h5] <;> omega

/-- **Worked standard deductions.**
Law: IRC 63(c)(5), (6)(A), (f); Rev. Proc. 2025-32, section 4.14.
Says: married filing separately with a spouse who itemizes: $0. A blind single person: $18,150. A dependent with $5,000 of wages: $5,450; without wages: $1,350.
Why: this rule once gave $16,100 in the first case. -/
theorem standardDeduction_examples : standardDeduction.run [3, 1, 0, 0, 0] = 0 ∧ standardDeduction.run [0, 0, 1, 0, 0] = 1815000 ∧
    standardDeduction.run [0, 0, 0, 1, 500000] = 545000 ∧ standardDeduction.run [0, 0, 0, 1, 0] = 135000 := by decide +kernel

/-- **The income up to which the business income deduction has no wage limit, for 2026 and 2027.**
Law: IRC 199A(e)(2); Rev. Proc. 2025-32, sec. 4.26 (2026); Rev. Proc. 2026-35, sec. 3.28 (2027).
Says: 2026: $201,750 for single persons and heads of household, $403,500 for a joint return, $201,775 for a married person filing separately. 2027: $208,300, $416,600 and $208,325.
Why: the odd $25 for separate filers is easily lost by "halving the joint amount". -/
theorem qbiThreshold_values : ([0, 1, 2, 3].map fun s => qbiThreshold.run [s, 0]) = [20175000, 40350000, 20175000, 20177500] ∧
    ([0, 1, 2, 3].map fun s => qbiThreshold.run [s, 1]) = [20830000, 41660000, 20830000, 20832500] := by decide +kernel

/-- **The ACA amounts of 2026 and 2027 follow from the statute's formula.**
Law: IRC 4980H(c)(5): amounts grow by the premium adjustment percentage and are rounded down to a multiple of $10; Rev. Proc. 2025-26: factor 1.6726771319; Rev. Proc. 2026-22: factor 1.8916224814.
Says: the four constants that the payment rules use equal $2,000 and $3,000 times the factor of the year, rounded down to a multiple of $10: $3,340 and $5,010 for 2026, $3,780 and $5,670 for 2027. One month without coverage costs the first amount for 42
full-time employees (twelve above the first 30, one-twelfth each); one month with twelve employees who got a tax credit costs the second.
Why: checks the four published amounts against their legal derivation, and that the rules charge them in the right year. An earlier version compared only written numbers with each other. -/
theorem aca_amounts : acaA.value = 2000 * 16726771319 / 10000000000 / 10 * 10 * 100 ∧ acaB.value = 3000 * 16726771319 / 10000000000 / 10 * 10 * 100 ∧
    acaA27.value = 2000 * 18916224814 / 10000000000 / 10 * 10 * 100 ∧ acaB27.value = 3000 * 18916224814 / 10000000000 / 10 * 10 * 100 ∧
    acaNoOffer.run [42, 0] = 334000 ∧ acaNoOffer.run [42, 1] = 378000 ∧ acaOffer.run [1000, 12, 0] = 501000 ∧ acaOffer.run [1000, 12, 1] = 567000 := by decide +kernel

/-- **An employer is "large" exactly when the 12-month average reaches 50.**
Law: IRC 4980H(c)(2)(A) and (E); 26 CFR 54.4980H-2(b)(1): "rounded to the next lowest whole number"; (c)(2): "an employer may round the number of FTEs for each calendar month to the nearest one hundredth".
Says: without rounding by month, the rule returns 50 or more if and only if full-time months times 120 plus part-time hours is at least 72,000 (50 x 12 x 120). With rounding, it does so if and only if full-time months plus the sum of the rounded months is at least 600.00. That sum
is taken as entered when it is within 0.06 of the unrounded one, and twelve roundings cannot differ by more.
Why: this is a cliff: one hour can decide whether the whole regime applies. Dropping the fraction at the end never moves the line, but the employer's rounding of each month can.
Limits: this is the average alone; `aleTest_iff` has the exception for seasonal workers. -/
theorem ale_cliff (ft h r : Int) : (50 ≤ aleSize.run [ft, h, 0, r] ↔ 72000 ≤ ft * 120 + h) ∧
    (h * 100 - 720 ≤ r * 120 → r * 120 ≤ h * 100 + 720 → (50 ≤ aleSize.run [ft, h, 1, r] ↔ 60000 ≤ ft * 100 + r)) := by
  have e : aleSize.run [ft, h, 1, r] = (ft * (120 * 100) + max (h * 100 - 120 * 6) (min (h * 100 + 120 * 6) (r * 120))) / (120 * 1200) := rfl
  refine ⟨?_, fun h1 h2 => ?_⟩
  · show 50 ≤ (ft * 120 + h) / (120 * 12) ↔ _
    omega
  · rw [e]; omega

/-- **Rounding each month to hundredths can keep an employer below 50.**
Law: 26 CFR 54.4980H-2(c)(2): "fractions are taken into account; an employer may round the number of FTEs for each calendar month to the nearest one hundredth".
Says: 40 full-time employees all year, and other employees with 1,174 hours in each of eight months and 1,252 hours in each of four, together 14,400 hours. Without rounding the average is exactly 50 and the employer is large. Rounded, the months are 9.78 and 10.43, together
119.96; the average is 49.9967, which counts as 49, and the employer is not large.
Why: the rule gave 50 in both cases, and its theorem said that rounding never moves the line.
Covers: AcaAverageEmployees, AcaIsLargeEmployer -/
theorem ale_rounding_choice : 8 * halfUp.run [1174 * 100, 120] + 4 * halfUp.run [1252 * 100, 120] = 11996 ∧ 8 * 1174 + 4 * 1252 = 14400 ∧
    aleSize.run [480, 14400, 1, 11996] = 49 ∧ aleTest.run [480, 14400, 1, 11996, 0] = 0 ∧ aleSize.run [480, 14400, 0, 0] = 50 ∧ aleTest.run [480, 14400, 0, 0, 0] = 1 := by decide +kernel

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

/-- **Late deposit penalty: 2%, 5% or 10%, by days late; 10% for paying without a deposit; 15% after an IRS notice.**
Law: IRC 6656(b)(1)(A)(i) to (iii), (b)(1)(B); IRS Pub. 15 (2026), section 11, "Deposit Penalties".
Says: 15% if the tax was still unpaid more than 10 days after the first notice or at a demand for immediate payment. Otherwise 10% if it was paid to the IRS directly instead of deposited. Otherwise nothing when on time; 2% for 1 to 5 days,
5% for 6 to 15 days, 10% from day 16; to the nearest cent. The tiers replace each other and do not add up.
Why: the boundary days (5/6 and 15/16) are where such code is usually off by one. -/
theorem lateDeposit_correct (d n a p : Int) :
    Nearest (lateDeposit.run [d, n, a, p]) (d * (if a = 1 then 15000 else if p = 1 then 10000 else if n ≤ 0 then 0 else if n ≤ 5 then 2000 else if n ≤ 15 then 5000 else 10000)) 100000 :=
  halfUp_nearest (d * (if a = 1 then 15000 else if p = 1 then 10000 else if n ≤ 0 then 0 else if n ≤ 5 then 2000 else if n ≤ 15 then 5000 else 10000)) 100000 (by decide)

/-- **An employer is "large" exactly when full-time months plus part-time hours over 120 reach 600 for the year, unless seasonal workers explain it.**
Law: IRC 4980H(c)(2)(A) ("at least 50 full-time employees"), (B) (seasonal workers), (E) (hours divided by 120); 26 CFR 54.4980H-2(b)(1) (average over twelve months, fractions dropped) and (b)(2).
Says: for an employer that does not round each month to hundredths, the flag is 1 if and only if 120 x full-time months + part-time hours is at least 72,000 hours, which is 50 x 12 x 120, and the workforce did not exceed 50 only through seasonal workers for 120 days or less.
Why: the test decides whether a payment of six figures is possible. Because fractions are dropped at the end, 49.99 is not large; the theorem gives the cut-off without any rounding.
Limits: whether a worker is seasonal is for the caller. An employer may round each month; `ale_cliff` has the cut-off for that. -/
theorem aleTest_iff (f h r s : Int) : aleTest.run [f, h, 0, r, s] = 1 ↔ 72000 ≤ f * 120 + h ∧ s ≠ 1 := by
  have r : aleTest.run [f, h, 0, r, s] = if s = 1 then 0 else if 50 ≤ (f * 120 + h) / (120 * 12) then 1 else 0 := rfl
  rw [r]; repeat' split
  all_goals omega

/-- **Employer V of the regulation is not large.**
Law: 26 CFR 54.4980H-2(d), Example 3: 40 full-time employees all year and 80 seasonal workers from September through December.
Says: 40 x 12 + 80 x 4 = 800 full-time months, an average of 66. With the seasonal exception the answer is 0, without it 1.
Why: this rule once gave 1, because it did not ask about seasonal workers. -/
theorem aleTest_seasonal_example : aleTest.run [800, 0, 0, 0, 1] = 0 ∧ aleTest.run [800, 0, 0, 0, 0] = 1 ∧ aleSize.run [800, 0, 0, 0] = 66 := by decide +kernel

/-- **Stock buybacks: 1% of what was bought back less what was issued, and nothing up to $1,000,000.**
Law: IRC 4501(a) "1 percent of the fair market value of any stock of the corporation which is repurchased"; (c)(3) reduced by the value of any stock issued in the year; (e)(3) no tax "in any case in which the total value of the stock repurchased
during the taxable year does not exceed $1,000,000".
Says: with more than $1,000,000 bought back the tax is the nearest cent to 1% of the excess of repurchases over issues; otherwise it is zero. The limit looks at repurchases before issues are subtracted: $1,500,000 bought back and $900,000 issued
cost $6,000, and $1,000,000 bought back costs nothing.
Why: the limit was only a sentence beside the rule, which charged $10,000 on $1,000,000. The rule now tests it. -/
theorem buyback_correct (x i : Int) :
    (100000000 < x → Nearest (buyback.run [x, i]) (max 0 (x - i) * 1000) 100000) ∧ (x ≤ 100000000 → buyback.run [x, i] = 0) ∧
    buyback.run [150000000, 90000000] = 600000 ∧ buyback.run [100000000, 0] = 0 ∧ buyback.run [100000001, 0] = 1000000 := by
  have e : buyback.run [x, i] = if x ≤ 100000000 then 0 else (max 0 (x - i) * 1000 + 100000 / 2) / 100000 := rfl
  refine ⟨fun h => ?_, fun h => ?_, by decide +kernel⟩
  · rw [e, ite_eq_right (by omega)]; unfold Nearest; omega
  · rw [e, ite_eq_left h]

/-- **Both flat corporate penalty taxes use the rate of their own law.**
Law: IRC 531 ("20 percent"), 541 ("20 percent"), quoted at the constants.
Says: worked amounts, written from the words of the law and not from the constants: on $1,000.00 the tax is $200.00 on accumulated earnings and $200.00 on undistributed personal holding company income.
Why: these rules share a proof that holds for any rate. These amounts tie each tax to its own rate. The need was found by planting such faults (bench/mutation). -/
theorem flat_income_rates : accumulated.rule.run [100000] = 20000 ∧ holding.rule.run [100000] = 20000 := by decide +kernel

/-- **Official example: $10,000 of equipment, but only $6,000 of income, so $6,000 is deducted.**
Law: 26 CFR 1.179-3(g)(4) (federal/cfr/t26/part1.txt): "a cash register costing $4,000 and office furniture costing $6,000", "ABC has $6,000 of taxable income derived from the active conduct of its restaurant business. Therefore, ABC may deduct only $6,000 of section 179 expenses and must carry forward the remaining $4,000".
Says: with $10,000 of property and $6,000 of income the rule allows $6,000, and $4,000 is left to carry forward.
Why: the inputs and results are copied from the regulation. The example is from 1992, when the dollar limits were far lower. It can be compared because the income limit decides, and that limit has not changed. -/
theorem s179_official : s179.run [400000 + 600000, 600000] = 600000 ∧ (400000 + 600000) - s179.run [400000 + 600000, 600000] = 400000 := by decide +kernel

def incomeRules : List Rule :=
  [corporate, buyback, accumulated.rule, holding.rule, nol, interest, gifts, s179, incomeMfj, incomeHoh, incomeSingle, incomeMfs, individual,
   basicDeduction, standardDeduction, qbiThreshold, aleSize, aleTest, acaNoOffer, acaOffer, lateDeposit]
def incomeParams : List Param :=
  [zeroFrom, corpRate, buybackRate, buybackLeast, accumRate, phcRate, nolPercent, interestPercent, giftFloor, giftCap, receiptsMax, s179Max, s179From, s179Suv, sdMfj, sdHoh, sdSingle, sdMfs, sdAge, sdAgeSingle, sdDependent, sdDependentPlus,
   qbiRate, qbiMin, qbiMinFrom, qtMfj, qtMfs, qtOther, qtMfj27, qtMfs27, qtOther27, qbiMin27, qbiMinFrom27, acaA, acaB, acaA27, acaB27, acaFree, acaSize, acaHours, late1, late2, late3, lateNotice, lateDirect] ++
  ((inMfj ++ inHoh ++ inSingle ++ inMfs).flatMap fun r => [r.lo, r.base, r.rate]).filter (·.shown ≠ "")

end TaxKernel.Federal
