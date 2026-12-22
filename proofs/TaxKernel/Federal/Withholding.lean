import TaxKernel.Common
/-!
# Federal income tax withholding, 2026

Law: IRC 3402(a) tells employers to withhold under tables or procedures prescribed by the Secretary; IRS Publication 15-T (2026),
section 1, is that procedure for automated payroll ("percentage method", Worksheet 1A).

The worksheet divides twice and multiplies by a percentage, and only allows (does not require) rounding. We compute the exact value of the
worksheet as one fraction and round once, at the end, to the nearest cent. Annual amounts inside the calculation are therefore carried in
units of 1/100,000 cent ("scaled").
-/
namespace TaxKernel.Federal
open TaxKernel

def p15t : String := "federal/pubs/p15t-2026.txt"

/-- One row of a percentage-method schedule: "At least" (column A), tentative amount (column C), percentage (column D). -/
structure Row where
  lo : Param
  base : Param
  rate : Param

def row (tbl : String) (i : Nat) (cite : String) (lo : Int) (loS : String) (base : Int) (baseS : String) (rate : Int)
    (rateS quote : String) : Row :=
  { lo := ⟨s!"{tbl}From{i}", lo, "cents", loS, cite, p15t, quote⟩
    base := ⟨s!"{tbl}Base{i}", base, "cents", baseS, cite, p15t, quote⟩
    rate := ⟨s!"{tbl}Rate{i}", rate, "rate", rateS, cite, p15t, quote⟩ }

/-- Rows from the highest bracket down; below the lowest listed row the schedule is 0%. -/
def schedule (x : Expr) : List Row → Expr
  | [] => 0
  | r :: rs => .ifLe r.lo x (r.base * rateScale + (x - r.lo) * r.rate) (schedule x rs)

def stdMfj : List Row :=
  let c := "IRS Pub. 15-T (2026), sec. 1, Standard, Married Filing Jointly"
  [ row "stdMfj" 7 c 78800000 "$788,000" 20658350 "$206,583.50" 37000 "37%" "$788,000 $206,583.50 37% $788,000",
    row "stdMfj" 6 c 53175000 "$531,750" 11689600 "$116,896.00" 35000 "35%" "$531,750 $788,000 $116,896.00 35% $531,750",
    row "stdMfj" 5 c 42285000 "$422,850" 8204800 "$82,048.00" 32000 "32%" "$422,850 $531,750 $82,048.00 32% $422,850",
    row "stdMfj" 4 c 23070000 "$230,700" 3593200 "$35,932.00" 24000 "24%" "$230,700 $422,850 $35,932.00 24% $230,700",
    row "stdMfj" 3 c 12010000 "$120,100" 1160000 "$11,600.00" 22000 "22%" "$120,100 $230,700 $11,600.00 22% $120,100",
    row "stdMfj" 2 c 4410000 "$44,100" 248000 "$2,480.00" 12000 "12%" "$44,100 $120,100 $2,480.00 12% $44,100",
    row "stdMfj" 1 c 1930000 "$19,300" 0 "$0.00" 10000 "10%" "$19,300 $44,100 $0.00 10% $19,300" ]

def stdSingle : List Row :=
  let c := "IRS Pub. 15-T (2026), sec. 1, Standard, Single or Married Filing Separately"
  [ row "stdSingle" 7 c 64810000 "$648,100" 19297925 "$192,979.25" 37000 "37%" "$648,100 $192,979.25 37% $648,100",
    row "stdSingle" 6 c 26372500 "$263,725" 5844800 "$58,448.00" 35000 "35%" "$263,725 $648,100 $58,448.00 35% $263,725",
    row "stdSingle" 5 c 20927500 "$209,275" 4102400 "$41,024.00" 32000 "32%" "$209,275 $263,725 $41,024.00 32% $209,275",
    row "stdSingle" 4 c 11320000 "$113,200" 1796600 "$17,966.00" 24000 "24%" "$113,200 $209,275 $17,966.00 24% $113,200",
    row "stdSingle" 3 c 5790000 "$57,900" 580000 "$5,800.00" 22000 "22%" "$57,900 $113,200 $5,800.00 22% $57,900",
    row "stdSingle" 2 c 1990000 "$19,900" 124000 "$1,240.00" 12000 "12%" "$19,900 $57,900 $1,240.00 12% $19,900",
    row "stdSingle" 1 c 750000 "$7,500" 0 "$0.00" 10000 "10%" "$7,500 $19,900 $0.00 10% $7,500" ]

def stdHoh : List Row :=
  let c := "IRS Pub. 15-T (2026), sec. 1, Standard, Head of Household"
  [ row "stdHoh" 7 c 65615000 "$656,150" 19117100 "$191,171.00" 37000 "37%" "$656,150 $191,171.00 37% $656,150",
    row "stdHoh" 6 c 27175000 "$271,750" 5663100 "$56,631.00" 35000 "35%" "$271,750 $656,150 $56,631.00 35% $271,750",
    row "stdHoh" 5 c 21730000 "$217,300" 3920700 "$39,207.00" 32000 "32%" "$217,300 $271,750 $39,207.00 32% $217,300",
    row "stdHoh" 4 c 12125000 "$121,250" 1615500 "$16,155.00" 24000 "24%" "$121,250 $217,300 $16,155.00 24% $121,250",
    row "stdHoh" 3 c 8300000 "$83,000" 774000 "$7,740.00" 22000 "22%" "$83,000 $121,250 $7,740.00 22% $83,000",
    row "stdHoh" 2 c 3325000 "$33,250" 177000 "$1,770.00" 12000 "12%" "$33,250 $83,000 $1,770.00 12% $33,250",
    row "stdHoh" 1 c 1555000 "$15,550" 0 "$0.00" 10000 "10%" "$15,550 $33,250 $0.00 10% $15,550" ]

def boxMfj : List Row :=
  let c := "IRS Pub. 15-T (2026), sec. 1, Step 2 Checkbox, Married Filing Jointly"
  [ row "boxMfj" 7 c 40045000 "$400,450" 10329175 "$103,291.75" 37000 "37%" "$400,450 $103,291.75 37% $400,450",
    row "boxMfj" 6 c 27232500 "$272,325" 5844800 "$58,448.00" 35000 "35%" "$272,325 $400,450 $58,448.00 35% $272,325",
    row "boxMfj" 5 c 21787500 "$217,875" 4102400 "$41,024.00" 32000 "32%" "$217,875 $272,325 $41,024.00 32% $217,875",
    row "boxMfj" 4 c 12180000 "$121,800" 1796600 "$17,966.00" 24000 "24%" "$121,800 $217,875 $17,966.00 24% $121,800",
    row "boxMfj" 3 c 6650000 "$66,500" 580000 "$5,800.00" 22000 "22%" "$66,500 $121,800 $5,800.00 22% $66,500",
    row "boxMfj" 2 c 2850000 "$28,500" 124000 "$1,240.00" 12000 "12%" "$28,500 $66,500 $1,240.00 12% $28,500",
    row "boxMfj" 1 c 1610000 "$16,100" 0 "$0.00" 10000 "10%" "$16,100 $28,500 $0.00 10% $16,100" ]

def boxSingle : List Row :=
  let c := "IRS Pub. 15-T (2026), sec. 1, Step 2 Checkbox, Single or Married Filing Separately"
  [ row "boxSingle" 7 c 32835000 "$328,350" 9648963 "$96,489.63" 37000 "37%" "$328,350 $96,489.63 37% $328,350",
    row "boxSingle" 6 c 13616300 "$136,163" 2922400 "$29,224.00" 35000 "35%" "$136,163 $328,350 $29,224.00 35% $136,163",
    row "boxSingle" 5 c 10893800 "$108,938" 2051200 "$20,512.00" 32000 "32%" "$108,938 $136,163 $20,512.00 32% $108,938",
    row "boxSingle" 4 c 6090000 "$60,900" 898300 "$8,983.00" 24000 "24%" "$60,900 $108,938 $8,983.00 24% $60,900",
    row "boxSingle" 3 c 3325000 "$33,250" 290000 "$2,900.00" 22000 "22%" "$33,250 $60,900 $2,900.00 22% $33,250",
    row "boxSingle" 2 c 1425000 "$14,250" 62000 "$620.00" 12000 "12%" "$14,250 $33,250 $620.00 12% $14,250",
    row "boxSingle" 1 c 805000 "$8,050" 0 "$0.00" 10000 "10%" "$8,050 $14,250 $0.00 10% $8,050" ]

def boxHoh : List Row :=
  let c := "IRS Pub. 15-T (2026), sec. 1, Step 2 Checkbox, Head of Household"
  [ row "boxHoh" 7 c 33237500 "$332,375" 9558550 "$95,585.50" 37000 "37%" "$332,375 $95,585.50 37% $332,375",
    row "boxHoh" 6 c 14017500 "$140,175" 2831550 "$28,315.50" 35000 "35%" "$140,175 $332,375 $28,315.50 35% $140,175",
    row "boxHoh" 5 c 11295000 "$112,950" 1960350 "$19,603.50" 32000 "32%" "$112,950 $140,175 $19,603.50 32% $112,950",
    row "boxHoh" 4 c 6492500 "$64,925" 807750 "$8,077.50" 24000 "24%" "$64,925 $112,950 $8,077.50 24% $64,925",
    row "boxHoh" 3 c 4580000 "$45,800" 387000 "$3,870.00" 22000 "22%" "$45,800 $64,925 $3,870.00 22% $45,800",
    row "boxHoh" 2 c 2092500 "$20,925" 88500 "$885.00" 12000 "12%" "$20,925 $45,800 $885.00 12% $20,925",
    row "boxHoh" 1 c 1207500 "$12,075" 0 "$0.00" 10000 "10%" "$12,075 $20,925 $0.00 10% $12,075" ]

/-- Largest annual wage handled: $37 billion. -/
def maxAnnual : Int := 3700000000000

def scheduleRule (fn who : String) (t : List Row) : Rule :=
  { fn := fn, title := fn, jur := "federal", cat := "helper", unit := "scaled"
    doc := s!"the annual tentative withholding for {who}, in units of 1/100,000 cent (Pub. 15-T, Worksheet 1A, lines 2a to 2g)."
    inputs := [⟨"annual", "cents", 0, maxAnnual, "Adjusted Annual Wage Amount"⟩]
    body := schedule (v 0) t }

def whStdMfj := scheduleRule "WithholdStdMfj" "married filing jointly, standard schedule" stdMfj
def whStdSingle := scheduleRule "WithholdStdSingle" "single or married filing separately, standard schedule" stdSingle
def whStdHoh := scheduleRule "WithholdStdHoh" "head of household, standard schedule" stdHoh
def whBoxMfj := scheduleRule "WithholdBoxMfj" "married filing jointly, Step 2 checkbox schedule" boxMfj
def whBoxSingle := scheduleRule "WithholdBoxSingle" "single or married filing separately, Step 2 checkbox schedule" boxSingle
def whBoxHoh := scheduleRule "WithholdBoxHoh" "head of household, Step 2 checkbox schedule" boxHoh

def line1gMfj : Param := ⟨"line1gMfj", 1290000, "cents", "$12,900", "IRS Pub. 15-T (2026), Worksheet 1A, line 1g", p15t,
  "enter -0-. If the box is not checked, enter $12,900 if the taxpayer"⟩
def line1gOther : Param := ⟨"line1gOther", 860000, "cents", "$8,600", "IRS Pub. 15-T (2026), Worksheet 1A, line 1g", p15t,
  "is married filing jointly or $8,600 otherwise"⟩

/-- Lines 1a to 1i: the Adjusted Annual Wage Amount. -/
def adjustedAnnual : Rule :=
  { fn := "AdjustedAnnualWage", title := "Adjusted Annual Wage Amount", jur := "federal", cat := "helper"
    doc := "the Adjusted Annual Wage Amount (Pub. 15-T, Worksheet 1A, lines 1a to 1i)."
    inputs := [⟨"wages", "cents", 0, 10000000000, ""⟩, ⟨"periods", "count", 1, 366, ""⟩, ⟨"status", "choice", 0, 2, ""⟩,
      ⟨"box", "flag", 0, 1, ""⟩, ⟨"otherIncome", "cents", 0, 10000000000, ""⟩, ⟨"deductions", "cents", 0, 10000000000, ""⟩]
    body :=
      .letE "line1g" (.ifEq (v 3) 1 0 (.ifEq (v 2) 1 line1gMfj line1gOther)) <|
      .max 0 (v 0 * v 1 + v 4 - (v 5 + v 6)) }

/-- Lines 2a to 2g with the schedule chosen by filing status and the Step 2 box. -/
def tentativeAnnual : Rule :=
  { fn := "TentativeAnnual", title := "Tentative annual withholding", jur := "federal", cat := "helper", unit := "scaled"
    doc := "the tentative annual withholding from the schedule for this filing status and Step 2 box, in units of 1/100,000 cent."
    inputs := [⟨"annual", "cents", 0, maxAnnual, ""⟩, ⟨"status", "choice", 0, 2, ""⟩, ⟨"box", "flag", 0, 1, ""⟩]
    body := .ifEq (v 2) 1
      (.ifEq (v 1) 1 (whBoxMfj.app [v 0]) (.ifEq (v 1) 2 (whBoxHoh.app [v 0]) (whBoxSingle.app [v 0])))
      (.ifEq (v 1) 1 (whStdMfj.app [v 0]) (.ifEq (v 1) 2 (whStdHoh.app [v 0]) (whStdSingle.app [v 0]))) }

def whInputs : List Input :=
  [ ⟨"wages", "cents", 0, 10000000000, "Taxable wages this pay period (line 1a)"⟩,
    ⟨"periods", "count", 1, 366, "Pay periods per year (line 1b): 52 weekly, 26 biweekly, 24 semimonthly, 12 monthly"⟩,
    ⟨"status", "choice:Single or married filing separately,Married filing jointly,Head of household", 0, 2, "Filing status, Form W-4 Step 1(c)"⟩,
    ⟨"box", "flag", 0, 1, "1 if the box in Form W-4 Step 2 is checked"⟩,
    ⟨"otherIncome", "cents", 0, 10000000000, "Form W-4 Step 4(a), other income, per year"⟩,
    ⟨"deductions", "cents", 0, 10000000000, "Form W-4 Step 4(b), deductions, per year"⟩,
    ⟨"credits", "cents", 0, 10000000000, "Form W-4 Step 3, dependents and credits, per year"⟩,
    ⟨"extra", "cents", 0, 10000000000, "Form W-4 Step 4(c), extra withholding each pay period"⟩ ]

/-- Lines 1a to 3c: what is left of the yearly amount after the Step 3 credits. -/
def dueForYear : Rule :=
  { fn := "WithholdingForYear", title := "Withholding for the year after credits", jur := "federal", cat := "helper", unit := "scaled"
    doc := "the tentative annual withholding less the credits of Form W-4 Step 3, never below zero, in units of 1/100,000 cent (Pub. 15-T, Worksheet 1A, lines 1a to 3c)."
    inputs := whInputs.take 7
    body :=
      .letE "annual" (adjustedAnnual.app [v 0, v 1, v 2, v 3, v 4, v 5]) <|
      .letE "tentative" (tentativeAnnual.app [v 7, v 2, v 3]) <|
      .max 0 (v 8 - v 6 * rateScale) }

/-- An exempt employee has nothing withheld, not even the extra amount of Step 4(c). -/
def exemptInput : Input := ⟨"exempt", "choice:No,Yes", 0, 1, "Did the employee claim on this year's Form W-4 to be exempt from income tax withholding?"⟩

/-- Worksheet 1A complete, for a 2020-or-later Form W-4. -/
def federalWithholding : Rule :=
  { fn := "FederalIncomeTaxWithheld", title := "Federal income tax withheld from a paycheck", jur := "federal", cat := "payroll"
    records := ["fed-income-tax-withholding-automated"], cite := "IRC 3402(a); IRS Pub. 15-T (2026), Worksheet 1A"
    doc := "federal income tax to withhold from one paycheck by the percentage method for automated payroll, for a 2020 or later Form W-4. The worksheet is evaluated exactly and rounded once, to the nearest cent."
    inputs := whInputs ++ [exemptInput]
    body := .ifEq (v 8) 1 0 (halfUp.app [dueForYear.app [v 0, v 1, v 2, v 3, v 4, v 5, v 6], v 1 * rateScale] + v 7) }

/-! ## What each schedule must satisfy -/

/-- A schedule as plain arithmetic: highest applicable row wins. -/
def pay (x : Int) : List (Int × Int × Int) → Int
  | [] => 0
  | (lo, base, rate) :: rs => if lo ≤ x then base * 100000 + (x - lo) * rate else pay x rs

def Row.nums (r : Row) : Int × Int × Int := (r.lo.value, r.base.value, r.rate.value)

theorem eval_schedule (ρ : Env) (e : Expr) (rs : List Row) :
    eval ρ (schedule e rs) = pay (eval ρ e) (rs.map Row.nums) := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
    show (if r.lo.value ≤ eval ρ e then r.base.value * 100000 + (eval ρ e - r.lo.value) * r.rate.value
      else eval ρ (schedule e rs)) = _
    rw [ih]; rfl

theorem run_schedule (fn who : String) (rs : List Row) (x : Int) :
    (scheduleRule fn who rs).run [x] = pay x (rs.map Row.nums) := eval_schedule [x] (v 0) rs

/-- Marginal reading of a schedule: each slice of income between thresholds is taxed at its own rate. -/
def slice (x lo hi rate : Int) : Int := (min x hi - min x lo) * rate

/-- **Married filing jointly, standard: the printed table is the marginal-rate tax.**
Law: Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
Says: for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages
falling in that bracket.
Why: column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof
cross-checks all 21 numbers of the schedule against each other.
Limits: a consistent misprint in the source (or the same slip in two places) would not be caught. -/
theorem stdMfj_marginal (x : Int) : whStdMfj.run [x] =
    slice x 1930000 4410000 10000 + slice x 4410000 12010000 12000 + slice x 12010000 23070000 22000 +
    slice x 23070000 42285000 24000 + slice x 42285000 53175000 32000 + slice x 53175000 78800000 35000 +
    (x - min x 78800000) * 37000 := by
  rw [whStdMfj, run_schedule]
  simp only [stdMfj, row, List.map, Row.nums, pay, slice]
  omega

/-- **Married filing jointly, standard: earning more never lowers withholding.**
Law: Pub. 15-T (2026), section 1.
Says: the annual tentative amount is non-decreasing in the annual wage.
Why: employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
Limits: concerns the annual amount before credits; the paycheck version is `withholding_mono`. -/
theorem stdMfj_mono (x y : Int) (h : x ≤ y) : whStdMfj.run [x] ≤ whStdMfj.run [y] := by
  rw [whStdMfj, run_schedule, run_schedule]
  simp only [stdMfj, row, List.map, Row.nums, pay]
  omega

/-- **Single, standard: the printed table is the marginal-rate tax.**
Law: Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
Says: for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages
falling in that bracket.
Why: column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof
cross-checks all 21 numbers of the schedule against each other.
Limits: a consistent misprint in the source (or the same slip in two places) would not be caught. -/
theorem stdSingle_marginal (x : Int) : whStdSingle.run [x] =
    slice x 750000 1990000 10000 + slice x 1990000 5790000 12000 + slice x 5790000 11320000 22000 +
    slice x 11320000 20927500 24000 + slice x 20927500 26372500 32000 + slice x 26372500 64810000 35000 +
    (x - min x 64810000) * 37000 := by
  rw [whStdSingle, run_schedule]
  simp only [stdSingle, row, List.map, Row.nums, pay, slice]
  omega

/-- **Single, standard: earning more never lowers withholding.**
Law: Pub. 15-T (2026), section 1.
Says: the annual tentative amount is non-decreasing in the annual wage.
Why: employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
Limits: concerns the annual amount before credits; the paycheck version is `withholding_mono`. -/
theorem stdSingle_mono (x y : Int) (h : x ≤ y) : whStdSingle.run [x] ≤ whStdSingle.run [y] := by
  rw [whStdSingle, run_schedule, run_schedule]
  simp only [stdSingle, row, List.map, Row.nums, pay]
  omega

/-- **Head of household, standard: the printed table is the marginal-rate tax.**
Law: Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
Says: for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages
falling in that bracket.
Why: column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof
cross-checks all 21 numbers of the schedule against each other.
Limits: a consistent misprint in the source (or the same slip in two places) would not be caught. -/
theorem stdHoh_marginal (x : Int) : whStdHoh.run [x] =
    slice x 1555000 3325000 10000 + slice x 3325000 8300000 12000 + slice x 8300000 12125000 22000 +
    slice x 12125000 21730000 24000 + slice x 21730000 27175000 32000 + slice x 27175000 65615000 35000 +
    (x - min x 65615000) * 37000 := by
  rw [whStdHoh, run_schedule]
  simp only [stdHoh, row, List.map, Row.nums, pay, slice]
  omega

/-- **Head of household, standard: earning more never lowers withholding.**
Law: Pub. 15-T (2026), section 1.
Says: the annual tentative amount is non-decreasing in the annual wage.
Why: employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
Limits: concerns the annual amount before credits; the paycheck version is `withholding_mono`. -/
theorem stdHoh_mono (x y : Int) (h : x ≤ y) : whStdHoh.run [x] ≤ whStdHoh.run [y] := by
  rw [whStdHoh, run_schedule, run_schedule]
  simp only [stdHoh, row, List.map, Row.nums, pay]
  omega

/-- **Married filing jointly, Step 2 checkbox: the printed table is the marginal-rate tax.**
Law: Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
Says: for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages
falling in that bracket.
Why: column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof
cross-checks all 21 numbers of the schedule against each other.
Limits: a consistent misprint in the source (or the same slip in two places) would not be caught. -/
theorem boxMfj_marginal (x : Int) : whBoxMfj.run [x] =
    slice x 1610000 2850000 10000 + slice x 2850000 6650000 12000 + slice x 6650000 12180000 22000 +
    slice x 12180000 21787500 24000 + slice x 21787500 27232500 32000 + slice x 27232500 40045000 35000 +
    (x - min x 40045000) * 37000 := by
  rw [whBoxMfj, run_schedule]
  simp only [boxMfj, row, List.map, Row.nums, pay, slice]
  omega

/-- **Married filing jointly, Step 2 checkbox: earning more never lowers withholding.**
Law: Pub. 15-T (2026), section 1.
Says: the annual tentative amount is non-decreasing in the annual wage.
Why: employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
Limits: concerns the annual amount before credits; the paycheck version is `withholding_mono`. -/
theorem boxMfj_mono (x y : Int) (h : x ≤ y) : whBoxMfj.run [x] ≤ whBoxMfj.run [y] := by
  rw [whBoxMfj, run_schedule, run_schedule]
  simp only [boxMfj, row, List.map, Row.nums, pay]
  omega

/-- **Head of household, Step 2 checkbox: the printed table is the marginal-rate tax.**
Law: Pub. 15-T (2026), section 1, columns A, C and D of this schedule.
Says: for every annual wage, "column C plus column D percent of the excess over column A" equals the sum over brackets of rate times the wages
falling in that bracket.
Why: column C is redundant data. A mistyped base amount, threshold or rate would break this equality at some wage, so the proof
cross-checks all 21 numbers of the schedule against each other.
Limits: a consistent misprint in the source (or the same slip in two places) would not be caught. -/
theorem boxHoh_marginal (x : Int) : whBoxHoh.run [x] =
    slice x 1207500 2092500 10000 + slice x 2092500 4580000 12000 + slice x 4580000 6492500 22000 +
    slice x 6492500 11295000 24000 + slice x 11295000 14017500 32000 + slice x 14017500 33237500 35000 +
    (x - min x 33237500) * 37000 := by
  rw [whBoxHoh, run_schedule]
  simp only [boxHoh, row, List.map, Row.nums, pay, slice]
  omega

/-- **Head of household, Step 2 checkbox: earning more never lowers withholding.**
Law: Pub. 15-T (2026), section 1.
Says: the annual tentative amount is non-decreasing in the annual wage.
Why: employees and payroll staff rely on it; a wrong base amount typically shows up as a drop at a threshold.
Limits: concerns the annual amount before credits; the paycheck version is `withholding_mono`. -/
theorem boxHoh_mono (x y : Int) (h : x ≤ y) : whBoxHoh.run [x] ≤ whBoxHoh.run [y] := by
  rw [whBoxHoh, run_schedule, run_schedule]
  simp only [boxHoh, row, List.map, Row.nums, pay]
  omega

/-- **Single, Step 2 checkbox: the printed table is the marginal-rate tax except for two small steps.**
Law: Pub. 15-T (2026), section 1, Step 2 checkbox schedule, Single or Married Filing Separately.
Says: the printed schedule is 12 cents a year below the marginal-rate tax from $108,938 and 6 cents a year above it from $328,350.
Why: the other five schedules are exactly continuous. This one is not, because the IRS halves the standard thresholds and rounds them to whole dollars.
Proving the exact difference shows that the discrepancy is in the source and not a transcription error.
Limits: we implement the table as printed, since the publication is the authority. -/
theorem boxSingle_marginal (x : Int) : whBoxSingle.run [x] =
    slice x 805000 1425000 10000 + slice x 1425000 3325000 12000 + slice x 3325000 6090000 22000 +
    slice x 6090000 10893800 24000 + slice x 10893800 13616300 32000 + slice x 13616300 32835000 35000 +
    (x - min x 32835000) * 37000 +
    (if 32835000 ≤ x then 600000 else if 10893800 ≤ x then -1200000 else 0) := by
  rw [whBoxSingle, run_schedule]
  simp only [boxSingle, row, List.map, Row.nums, pay, slice]
  omega

/-- **Single, Step 2 checkbox: earning one cent more can lower annual withholding.**
Law: same schedule.
Says: at an annual wage of $108,937.99 the printed table withholds more than at $108,938.00.
Why: records that monotonicity is false for this official table. We state the counterexample instead of quietly weakening the claim. -/
theorem boxSingle_not_mono : whBoxSingle.run [10893800] < whBoxSingle.run [10893799] := by decide +kernel

/-- **Single, Step 2 checkbox: the drop is never more than 12 cents a year.**
Law: same schedule.
Says: if annual wages rise, annual tentative withholding falls by at most 12 cents. The second part shows a biweekly paycheck: with the box checked and $11 of other yearly income, pay of $4,189.49 has $788.93 withheld and pay of $4,189.50 has $788.92.
Why: bounds the practical effect of the irregularity. Before rounding, 12 cents a year are under half a cent on a biweekly paycheck. After rounding to the cent this can still show as one whole cent less, as in the example. -/
theorem boxSingle_almost_mono (x y : Int) (h : x ≤ y) : whBoxSingle.run [x] ≤ whBoxSingle.run [y] + 12 * 100000 ∧
    federalWithholding.run [418949, 26, 0, 1, 1100, 0, 0, 0] = 78893 ∧ federalWithholding.run [418950, 26, 0, 1, 1100, 0, 0, 0] = 78892 := by
  refine ⟨?_, by decide +kernel, by decide +kernel⟩
  rw [whBoxSingle, run_schedule, run_schedule]
  simp only [boxSingle, row, List.map, Row.nums, pay]
  omega

/-- **Checking the Step 2 box never lowers withholding (joint filers).**
Law: Form W-4 Step 2(c); Pub. 15-T (2026), Worksheet 1A line 1g and both schedules.
Says: for the same annual wage, the checkbox schedule on the full wage is at least the standard schedule on the wage less the line 1g amount.
Why: the box exists to withhold more for two-job households. If this failed, either a schedule or a line 1g amount would be wrong. It ties
together the two halves of the published page. -/
theorem box_ge_std_mfj (x : Int) (h : 0 ≤ x) : whStdMfj.run [max 0 (x - 1290000)] ≤ whBoxMfj.run [x] := by
  rw [whStdMfj, whBoxMfj, run_schedule, run_schedule]
  simp only [stdMfj, boxMfj, row, List.map, Row.nums, pay]
  omega

/-- **Checking the Step 2 box never lowers withholding (single filers).**
Law: Form W-4 Step 2(c); Pub. 15-T (2026), Worksheet 1A line 1g and both schedules.
Says: for the same annual wage, the checkbox schedule on the full wage is at least the standard schedule on the wage less the line 1g amount.
Why: the box exists to withhold more for two-job households. If this failed, either a schedule or a line 1g amount would be wrong. It ties
together the two halves of the published page. -/
theorem box_ge_std_single (x : Int) (h : 0 ≤ x) : whStdSingle.run [max 0 (x - 860000)] ≤ whBoxSingle.run [x] := by
  rw [whStdSingle, whBoxSingle, run_schedule, run_schedule]
  simp only [stdSingle, boxSingle, row, List.map, Row.nums, pay]
  omega

/-- **Checking the Step 2 box never lowers withholding (heads of household).**
Law: Form W-4 Step 2(c); Pub. 15-T (2026), Worksheet 1A line 1g and both schedules.
Says: for the same annual wage, the checkbox schedule on the full wage is at least the standard schedule on the wage less the line 1g amount.
Why: the box exists to withhold more for two-job households. If this failed, either a schedule or a line 1g amount would be wrong. It ties
together the two halves of the published page. -/
theorem box_ge_std_hoh (x : Int) (h : 0 ≤ x) : whStdHoh.run [max 0 (x - 860000)] ≤ whBoxHoh.run [x] := by
  rw [whStdHoh, whBoxHoh, run_schedule, run_schedule]
  simp only [stdHoh, boxHoh, row, List.map, Row.nums, pay]
  omega

/-! ## The whole worksheet -/

/-- Lines 1a to 1i as a formula. -/
def annualSpec (wages periods status box other ded : Int) : Int :=
  max 0 (wages * periods + other - (ded + if box = 1 then 0 else if status = 1 then 1290000 else 860000))

/-- Lines 2a to 2g: which schedule applies. -/
def tentativeSpec (annual status box : Int) : Int :=
  if box = 1 then
    if status = 1 then whBoxMfj.run [annual] else if status = 2 then whBoxHoh.run [annual] else whBoxSingle.run [annual]
  else
    if status = 1 then whStdMfj.run [annual] else if status = 2 then whStdHoh.run [annual] else whStdSingle.run [annual]

/-- Annual withholding after line 3 credits, in 1/100,000 cent. -/
def dueSpec (w p st bx o d c : Int) : Int := max 0 (tentativeSpec (annualSpec w p st bx o d) st bx - c * 100000)

theorem withholding_eval (w p st bx o d c e x : Int) : federalWithholding.run [w, p, st, bx, o, d, c, e, x] =
    if x = 1 then 0 else halfUp.run [dueSpec w p st bx o d c, p * 100000] + e := rfl

/-- **Withholding is the exact worksheet result to the nearest cent, and zero for an exempt employee.**
Law: IRC 3402(a), (n); Pub. 15-T (2026), Worksheet 1A, lines 1a to 4b; the same, Form W-4 and exemption: employees who check the box "shall have no federal income tax withheld from their paychecks except in the case of certain supplemental wages".
Says: without a claim to be exempt, the amount withheld, less any extra the employee asked for, is the exact annual amount after credits divided by the number of pay periods, rounded to the nearest
cent with halves up. With the claim it is zero, whatever the other answers are.
Why: this is the correctness statement. `Nearest.unique` shows only one number satisfies it.
Limits: the publication permits, but does not define, rounding to cents. Rounding at every worksheet line instead of once can differ by a cent. Whether the employee may claim to be exempt is not tested. -/
theorem withholding_correct (w p st bx o d c e x : Int) (hp : 1 ≤ p) :
    (x = 1 → federalWithholding.run [w, p, st, bx, o, d, c, e, x] = 0) ∧
    (x ≠ 1 → Nearest (federalWithholding.run [w, p, st, bx, o, d, c, e, x] - e) (dueSpec w p st bx o d c) (p * 100000)) := by
  rw [withholding_eval]
  refine ⟨fun h => ite_eq_left h, fun h => ?_⟩
  rw [ite_eq_right h]
  have := halfUp_nearest (dueSpec w p st bx o d c) (p * 100000) (by omega)
  rwa [Int.add_sub_cancel]

/-- **An exempt employee: $1,000 a week, single, nothing withheld instead of $78.08.**
Law: IRC 3402(n); Pub. 15-T (2026): an employee who checks the box for exemption "shall have no federal income tax withheld".
Says: the same weekly paycheck of $1,000 gives $78.08 without the claim and nothing with it, even if extra withholding is entered.
Why: the first version of this rule did not ask; the comparison with a list of facts made from the law alone found it. -/
theorem withholding_exempt_example : federalWithholding.run [100000, 52, 0, 0, 0, 0, 0, 0, 0] = 7808 ∧ federalWithholding.run [100000, 52, 0, 0, 0, 0, 0, 0, 1] = 0 ∧
    federalWithholding.run [100000, 52, 0, 0, 0, 0, 0, 500, 1] = 0 := by decide +kernel

theorem tentative_mono (x y st bx : Int) (hx : ¬(st ≠ 1 ∧ st ≠ 2 ∧ bx = 1)) (h : x ≤ y) :
    tentativeSpec x st bx ≤ tentativeSpec y st bx := by
  unfold tentativeSpec
  have h1 := stdMfj_mono x y h; have h2 := stdSingle_mono x y h; have h3 := stdHoh_mono x y h
  have h4 := boxMfj_mono x y h; have h5 := boxHoh_mono x y h
  split <;> split <;> first | assumption | (split <;> first | assumption | (exfalso; omega))

/-- **A bigger paycheck never has less withheld.**
Law: Pub. 15-T (2026), Worksheet 1A.
Says: with the same Form W-4 and pay frequency, raising taxable wages cannot reduce federal withholding, for every schedule except Single with the Step 2 box.
Why: the first thing an employee notices. The exception is real and comes from the printed table (`boxSingle_not_mono`). -/
theorem withholding_mono (w w' p st bx o d c e x : Int) (hp : 1 ≤ p) (h : w ≤ w') (hx : ¬(st ≠ 1 ∧ st ≠ 2 ∧ bx = 1)) :
    federalWithholding.run [w, p, st, bx, o, d, c, e, x] ≤ federalWithholding.run [w', p, st, bx, o, d, c, e, x] := by
  rw [withholding_eval, withholding_eval]
  split
  · exact Int.le_refl _
  apply Int.add_le_add_right
  apply halfUp_mono (by omega)
  have hm : w * p ≤ w' * p := Int.mul_le_mul_of_nonneg_right h (by omega)
  have ha : annualSpec w p st bx o d ≤ annualSpec w' p st bx o d := by unfold annualSpec; omega
  have := tentative_mono _ _ st bx hx ha
  unfold dueSpec; omega

/-- **Claiming more credits never raises withholding.**
Law: Form W-4 Step 3; Pub. 15-T (2026), Worksheet 1A, lines 3a to 3c.
Says: withholding is non-increasing in the Step 3 amount.
Why: guards the sign and position of the credit in the calculation, a classic transcription error. -/
theorem withholding_credit_antitone (w p st bx o d c c' e x : Int) (hp : 1 ≤ p) (h : c ≤ c') :
    federalWithholding.run [w, p, st, bx, o, d, c', e, x] ≤ federalWithholding.run [w, p, st, bx, o, d, c, e, x] := by
  rw [withholding_eval, withholding_eval]
  split
  · exact Int.le_refl _
  apply Int.add_le_add_right
  apply halfUp_mono (by omega)
  unfold dueSpec; omega

theorem tentative_bounds (x st bx : Int) (h : 0 ≤ x) :
    0 ≤ tentativeSpec x st bx ∧ tentativeSpec x st bx ≤ x * 37000 := by
  have h1 : 0 ≤ whStdMfj.run [x] ∧ whStdMfj.run [x] ≤ x * 37000 := by rw [stdMfj_marginal]; unfold slice; omega
  have h2 : 0 ≤ whStdSingle.run [x] ∧ whStdSingle.run [x] ≤ x * 37000 := by rw [stdSingle_marginal]; unfold slice; omega
  have h3 : 0 ≤ whStdHoh.run [x] ∧ whStdHoh.run [x] ≤ x * 37000 := by rw [stdHoh_marginal]; unfold slice; omega
  have h4 : 0 ≤ whBoxMfj.run [x] ∧ whBoxMfj.run [x] ≤ x * 37000 := by rw [boxMfj_marginal]; unfold slice; omega
  have h5 : 0 ≤ whBoxSingle.run [x] ∧ whBoxSingle.run [x] ≤ x * 37000 := by rw [boxSingle_marginal]; unfold slice; omega
  have h6 : 0 ≤ whBoxHoh.run [x] ∧ whBoxHoh.run [x] ≤ x * 37000 := by rw [boxHoh_marginal]; unfold slice; omega
  unfold tentativeSpec
  split <;> split <;> first | assumption | (split <;> assumption)

/-- **Withholding is never negative and never more than 37% of the wage.**
Law: Pub. 15-T (2026): 37% is the highest rate in every schedule.
Says: with no Step 4(a) other income and no Step 4(c) extra amount, withholding is between zero and 37% of taxable wages (plus half a cent of rounding).
Why: withholding that could exceed pay would be a payroll incident. It also shows no rounding or bracket path leaks above the top rate.
Limits: other income or an extra amount can push withholding above this bound, and can even exceed the paycheck; that is what the employee asked for. -/
theorem withholding_bounds (w p st bx d c x : Int) (hw : 0 ≤ w) (hp : 1 ≤ p) (hd : 0 ≤ d) (hc : 0 ≤ c) :
    0 ≤ federalWithholding.run [w, p, st, bx, 0, d, c, 0, x] ∧
    100000 * federalWithholding.run [w, p, st, bx, 0, d, c, 0, x] ≤ 37000 * w + 50000 := by
  rw [withholding_eval, Int.add_zero]
  split
  · omega
  have hwp : 0 ≤ w * p := Int.mul_nonneg hw (by omega)
  have ha0 : 0 ≤ annualSpec w p st bx 0 d := by unfold annualSpec; omega
  have ha1 : annualSpec w p st bx 0 d ≤ w * p := by unfold annualSpec; omega
  obtain ⟨t0, t1⟩ := tentative_bounds (annualSpec w p st bx 0 d) st bx ha0
  have n0 : 0 ≤ dueSpec w p st bx 0 d c := by unfold dueSpec; omega
  have n1 : dueSpec w p st bx 0 d c ≤ w * p * 37000 := by unfold dueSpec; omega
  generalize dueSpec w p st bx 0 d c = n at n0 n1
  constructor
  · show 0 ≤ (n + p * 100000 / 2) / (p * 100000)
    exact Int.ediv_nonneg (by omega) (by omega)
  · obtain ⟨h1, -⟩ := halfUp_nearest n (p * 100000) (by omega)
    generalize halfUp.run [n, p * 100000] = t at h1
    have e1 : 2 * (p * 100000) * t = p * (200000 * t) := by grind
    have e2 : 2 * (w * p * 37000) + p * 100000 = p * (74000 * w + 100000) := by grind
    have : p * (200000 * t) ≤ p * (74000 * w + 100000) := by omega
    have := Int.le_of_mul_le_mul_left this (by omega)
    omega

/-- The same worksheet with the result rounded to whole dollars, which the publication allows if done consistently. -/
def federalWithholdingDollars : Rule :=
  { fn := "FederalIncomeTaxWithheldWholeDollars", title := "Federal income tax withheld, whole-dollar option", jur := "federal", cat := "payroll"
    records := ["fed-income-tax-withholding-automated"], cite := "IRC 3402(a); IRS Pub. 15-T (2026), Introduction (Rounding) and Worksheet 1A"
    doc := "federal income tax to withhold from one paycheck, rounded to the nearest whole dollar as Pub. 15-T permits when an employer does so consistently."
    inputs := whInputs ++ [exemptInput]
    body := .ifEq (v 8) 1 0
      (halfUp.app [dueForYear.app [v 0, v 1, v 2, v 3, v 4, v 5, v 6] + v 7 * (v 1 * rateScale), v 1 * rateScale * 100] * 100) }

/-- **The whole-dollar option is the exact worksheet result, extra amount included, to the nearest dollar.**
Law: Pub. 15-T (2026), Rounding: "You may also round the tax for the pay period to the nearest dollar", by "dropping amounts under 50 cents and increasing amounts from 50 to 99 cents to the next dollar"; exempt employees: IRC 3402(n).
Says: without a claim to be exempt, the result is 100 cents times the exact amount for the pay period plus the extra amount, rounded to the nearest dollar, halves up. With the claim it is zero.
Why: the IRS wage-bracket tables use whole dollars, so this version is the one compared with thousands of official table entries. The first version rounded before it added the extra amount of Step 4(c),
so the money withheld was not always a whole dollar.
Limits: rounds the exact amount once. Rounding to cents first and then to dollars could differ when the exact amount is just under 50 cents. -/
theorem withholdingDollars_correct (w p st bx o d c e x : Int) (hp : 1 ≤ p) :
    (x = 1 → federalWithholdingDollars.run [w, p, st, bx, o, d, c, e, x] = 0) ∧
    (x ≠ 1 → ∃ t, federalWithholdingDollars.run [w, p, st, bx, o, d, c, e, x] = 100 * t ∧
      Nearest t (dueSpec w p st bx o d c + e * (p * 100000)) (p * 100000 * 100)) := by
  have r : federalWithholdingDollars.run [w, p, st, bx, o, d, c, e, x] =
    if x = 1 then 0 else halfUp.run [dueSpec w p st bx o d c + e * (p * 100000), p * 100000 * 100] * 100 := rfl
  rw [r]
  refine ⟨fun h => ite_eq_left h, fun h => ⟨halfUp.run [dueSpec w p st bx o d c + e * (p * 100000), p * 100000 * 100], ?_, halfUp_nearest _ _ (by omega)⟩⟩
  rw [ite_eq_right h, Int.mul_comm]

/-- **Whole dollars: 75 cents of extra withholding on a paycheck too small for tax becomes one dollar.**
Law: as above.
Says: $100 a week, single, with $0.75 extra gives $1.00; a weekly paycheck of $1,000 gives $78 and, with a claim to be exempt, nothing.
Why: the case in which the first version answered $0.75, which is not a whole dollar. -/
theorem withholdingDollars_example : federalWithholdingDollars.run [10000, 52, 0, 0, 0, 0, 0, 75, 0] = 100 ∧
    federalWithholdingDollars.run [100000, 52, 0, 0, 0, 0, 0, 0, 0] = 7800 ∧ federalWithholdingDollars.run [100000, 52, 0, 0, 0, 0, 0, 0, 1] = 0 := by decide +kernel

def allowanceValue : Param := ⟨"withholdingAllowance", 430000, "cents", "$4,300", "IRS Pub. 15-T (2026), Worksheet 1A, line 1k", p15t,
  "Multiply line 1j by $4,300"⟩

/-- Worksheet 1A for a 2019-or-earlier Form W-4: allowances instead of the line 1g amount, always the standard schedule. -/
def federalWithholdingOldForm : Rule :=
  { fn := "FederalIncomeTaxWithheldOldForm", title := "Federal income tax withheld, 2019 or earlier Form W-4", jur := "federal", cat := "payroll"
    records := ["fed-income-tax-withholding-automated"], cite := "IRC 3402(a); IRS Pub. 15-T (2026), Worksheet 1A, lines 1j to 1l"
    doc := "federal income tax to withhold from one paycheck for an employee whose Form W-4 is from 2019 or earlier and still counts allowances. Evaluated exactly and rounded once, to the nearest cent."
    inputs := [ ⟨"wages", "cents", 0, 10000000000, "Taxable wages this pay period (line 1a)"⟩,
      ⟨"periods", "count", 1, 366, "Pay periods per year (line 1b): 52 weekly, 26 biweekly, 24 semimonthly, 12 monthly"⟩,
      ⟨"married", "choice:Single or married withholding at the single rate,Married", 0, 1, "Marital status, Form W-4 line 3"⟩,
      ⟨"allowances", "count", 0, 100, "Allowances claimed, Form W-4 line 5"⟩,
      ⟨"extra", "cents", 0, 10000000000, "Extra withholding each pay period, Form W-4 line 6"⟩ ]
    body :=
      .letE "annual" (.max 0 (v 0 * v 1 - v 3 * allowanceValue)) <|
      .letE "tentative" (tentativeAnnual.app [v 5, v 2, 0]) <|
      halfUp.app [.max 0 (v 6), v 1 * rateScale] + v 4 }

/-- **Old Form W-4: the exact worksheet result to the nearest cent.**
Law: Pub. 15-T (2026), Worksheet 1A, lines 1j to 1l ("Multiply line 1j by $4,300") and Step 2, which sends these employees to the standard schedule.
Says: the result less the extra amount is the nearest cent to the standard-schedule tax on annual wages less $4,300 per allowance, divided by the number of pay periods.
Why: employees who never filed a new Form W-4 are still paid this way. It also opens 13,145 official table entries to comparison. -/
theorem oldForm_correct (w p m a e : Int) (hp : 1 ≤ p) :
    Nearest (federalWithholdingOldForm.run [w, p, m, a, e] - e) (tentativeSpec (max 0 (w * p - a * 430000)) m 0) (p * 100000) := by
  have h := halfUp_nearest (max 0 (tentativeSpec (max 0 (w * p - a * 430000)) m 0)) (p * 100000) (by omega)
  have b := (tentative_bounds (max 0 (w * p - a * 430000)) m 0 (by omega)).1
  have r : federalWithholdingOldForm.run [w, p, m, a, e] = halfUp.run [max 0 (tentativeSpec (max 0 (w * p - a * 430000)) m 0), p * 100000] + e := rfl
  have c : max 0 (tentativeSpec (max 0 (w * p - a * 430000)) m 0) = tentativeSpec (max 0 (w * p - a * 430000)) m 0 := by omega
  rw [r, Int.add_sub_cancel]; rw [c] at h ⊢; exact h

/-- **An old form with two allowances withholds the same as a new blank form, for single employees; three allowances match a joint filer's new form.**
Law: Pub. 15-T (2026): line 1g subtracts $8,600 or $12,900, and each allowance is worth $4,300.
Says: for the same pay, the two worksheets give the same cent.
Why: 2 x $4,300 = $8,600 and 3 x $4,300 = $12,900. The equality explains the IRS "computational bridge" between the two forms and cross-checks three constants. -/
theorem oldForm_bridge (w p e : Int) :
    federalWithholdingOldForm.run [w, p, 0, 2, e] = federalWithholding.run [w, p, 0, 0, 0, 0, 0, e, 0] ∧
    federalWithholdingOldForm.run [w, p, 1, 3, e] = federalWithholding.run [w, p, 1, 0, 0, 0, 0, e, 0] := by
  have r : ∀ m a, federalWithholdingOldForm.run [w, p, m, a, e] = halfUp.run [max 0 (tentativeSpec (max 0 (w * p - a * 430000)) m 0), p * 100000] + e := fun _ _ => rfl
  rw [r, r, withholding_eval, withholding_eval]; unfold dueSpec annualSpec
  constructor <;> simp <;> congr 5 <;> omega

/-- Everything in this file that is shipped. -/
def withholdingRules : List Rule :=
  [whStdMfj, whStdSingle, whStdHoh, whBoxMfj, whBoxSingle, whBoxHoh, adjustedAnnual, tentativeAnnual, dueForYear,
   federalWithholding, federalWithholdingDollars, federalWithholdingOldForm]
def withholdingParams : List Param :=
  [line1gMfj, line1gOther, allowanceValue] ++
    (stdMfj ++ stdSingle ++ stdHoh ++ boxMfj ++ boxSingle ++ boxHoh).flatMap fun r => [r.lo, r.base, r.rate]

end TaxKernel.Federal
