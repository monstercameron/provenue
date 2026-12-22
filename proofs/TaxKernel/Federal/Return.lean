import TaxKernel.Federal.Business
/-!
# Lines of a 2026 individual return in whole dollars

The other rules answer to the cent. A filed return is different in two ways. Filers and tax software round every line to whole dollars (Instructions for Form 1040, "Rounding Off to Whole Dollars";
IRC 6102(a)(2)), so an amount that a later line uses is already rounded. And a person who does not itemize and has less than $100,000 of taxable income must take the tax from the official Tax Table (IRC 3(a)),
which taxes the middle of a row, not the exact income.

Every rule here is one such line. Amounts stay in cents, as everywhere in the kernel; the results are multiples of 100. The instructions quoted are the IRS draft of November 2026, the forms and the Tax Table are final.
-/
namespace TaxKernel.Federal
open TaxKernel

/-- $100 million, the largest profit for which every product stays inside 64 bits. -/
def maxProfit : Int := 10000000000
def i1040gi : String := "federal/pubs/i1040gi-2026-draft.txt"
def taxTable26 : String := "federal/pubs/i1040tt-2026.raw.txt"

def wholeDollar : Param := ⟨"wholeDollar", 100, "cents", "$1", "IRC 6102(a)(2)", "federal/usc/sections/s6102.txt",
  "in which case the amount (determined without regard to the fractional part of a dollar) shall be increased by $1."⟩
/-- `amount × rate` to the nearest whole dollar, 50 cents up. -/
def atRateWhole (amount rate : Expr) : Expr := halfUp.app [amount * rate, rateScale * wholeDollar] * wholeDollar

def tableRow (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "Tax Table (Pub. 1040, 2026); IRC 3(a)", taxTable26, quote⟩
def row5 := tableRow "taxTableRow5" 500 "5" "0 5 5 15 0 1 0 1 0 1 0 1"
def row15 := tableRow "taxTableRow15" 1500 "15" "15 25 2 2 2 2"
def row25 := tableRow "taxTableRow25" 2500 "25" "25 50 4 4 4 4"
def row50 := tableRow "taxTableRow50" 5000 "50" "25 50 4 4 4 4"
def rowWide := tableRow "taxTableWideRowsFrom" 300000 "3,000" "3,000 3,050 303 303 303 303"
def tableTop : Param := ⟨"taxTableBelow", 10000000, "cents", "$100,000", "Instructions for Form 1040 (2026), line 16; IRC 3(a)(2)", i1040gi,
  "If the amount on line 5 is less than $100,000, use the Tax Table"⟩
def eicLimit : Param := ⟨"earnedIncomeCreditNoChildLimit", 1954000, "cents", "$19,540", "Rev. Proc. 2025-32, sec. 4.06; IRC 32(b)", rp2532, "Completed Phaseout $51,593 $58,629 $62,974 $19,540"⟩

def returnRule (fn title cite doc : String) (inputs : List Input) (body : Expr) (records : List String) (unit : String := "cents") : Rule :=
  { fn := fn, title := title, jur := "federal", cat := "income", records := records, cite := cite, doc := doc, unit := unit, inputs := inputs, body := body }

def lineWhole : Rule := returnRule "WholeDollars" "An amount as a whole-dollar line of a return" "IRC 6102(a)(2); Instructions for Form 1040 (2026), Rounding Off to Whole Dollars"
  "an amount rounded to whole dollars: cents under 50 are dropped, 50 cents or more go up to the next dollar."
  [amt "amount" "Amount with cents, added up before rounding"] (halfUp.app [v 0, wholeDollar] * wholeDollar) ["fed-individual-income-tax"]

def seRecords := ["fed-self-employment-tax"]
/-- The $400 test is made on the exact amount, as section 1402(b)(2) says, and not on the rounded line. -/
def lineSeNet : Rule := returnRule "ScheduleSeNetEarnings" "Net earnings from self-employment, in whole dollars" "IRC 1402(a)(12), (b)(2); Schedule SE (2026), lines 4a to 6"
  "92.35% of the profit in whole dollars, or zero if the exact amount is under $400. A profit of $433 gives $399.88 before rounding, so no tax is due, although the rounded line shows $400."
  [amt "profit" "Net profit from Schedule C, line 31" maxProfit]
  (.letE "scaled" (v 0 * (rateScale * 2 - (seSsRate + seMedRate))) <| .ifLe (seFloor * (rateScale * 2)) (v 1) (halfUp.app [v 1, rateScale * 2 * wholeDollar] * wholeDollar) 0) seRecords
def lineSeSs : Rule := returnRule "ScheduleSeSocialSecurity" "Social Security part of self-employment tax, in whole dollars" "IRC 1401(a), 1402(b)(1); Schedule SE (2026), lines 7 to 10"
  "12.4% of net earnings up to $184,500 less wages that already bore Social Security tax, in whole dollars."
  [amt "netEarnings" "Net earnings, Schedule SE, line 6; 0 if line 4c is under $400" maxProfit, amt "ssWages" "Social Security wages received as an employee this year"]
  (atRateWhole (.min (v 0) (.max 0 (ssWageBase - v 1))) seSsRate) seRecords
def lineSeMed : Rule := returnRule "ScheduleSeMedicare" "Medicare part of self-employment tax, in whole dollars" "IRC 1401(b)(1); Schedule SE (2026), line 11"
  "2.9% of all net earnings, in whole dollars." [amt "netEarnings" "Net earnings, Schedule SE, line 6; 0 if line 4c is under $400" maxProfit] (atRateWhole (v 0) seMedRate) seRecords
def lineSeHalf : Rule := returnRule "ScheduleSeDeduction" "Deductible half of self-employment tax, in whole dollars" "IRC 164(f)(1); Schedule SE (2026), line 13"
  "one-half of the self-employment tax, in whole dollars; half a dollar goes up." [amt "seTax" "Self-employment tax, Schedule SE, line 12"]
  (halfUp.app [v 0, 2 * wholeDollar] * wholeDollar) seRecords
def lineAddMed : Rule := returnRule "Form8959SelfEmployment" "Additional Medicare Tax on self-employment income, in whole dollars" "IRC 1401(b)(2)(A)(iii); Form 8959 (2026), Part II"
  "0.9% of net earnings above $200,000, in whole dollars, for a person who is not married and has no wages." [amt "netEarnings" "Net earnings, Schedule SE, line 6" maxProfit]
  (atRateWhole (.max 0 (v 0 - addMedOther)) addMedRate) ["fed-additional-medicare-liability"]

def lineTwenty : Rule := returnRule "Form8995TwentyPercent" "Twenty percent of a line of Form 8995, in whole dollars" "IRC 199A(a); Form 8995 (2026), lines 5 and 14"
  "20% of an amount, in whole dollars. Form 8995 takes it once of business income and once of taxable income." [amt "amount" "Business income (line 4) or taxable income less net capital gain (line 13)"]
  (atRateWhole (v 0) qbiRate) ["fed-qbi-deduction"]
def lineQbiMin : Rule := returnRule "Form8995Minimum" "Minimum deduction for an active business" "IRC 199A(i); Form 8995 (2026), line 16"
  "$400 when the business income of a person who takes part in the business is at least $1,000, otherwise nothing." [amt "businessIncome" "Qualified business income, Form 8995, line 4"]
  (.ifLe qbiMinFrom (v 0) qbiMin 0) ["fed-qbi-deduction"]
def lineQbiSimple : Rule := returnRule "Form8995Allowed" "May Form 8995 be used?" "IRC 199A(b)(3)(A), (e)(2); Form 8995 (2026); Rev. Proc. 2025-32, sec. 4.26"
  "1 if taxable income before the business income deduction is at or below the limit up to which wages and property do not matter, otherwise 0."
  [amt "taxableIncome" "Taxable income before this deduction, Form 8995, line 11", statusSingleSurvivor] (.ifLe (v 0) (qbiThreshold.app [v 1, 0]) 1 0) ["fed-qbi-deduction"] "flag"
def lineEic : Rule := returnRule "EarnedIncomeCreditPossible" "Could an earned income credit without children be due?" "IRC 32(a), (b); Rev. Proc. 2025-32, sec. 4.06"
  "1 if adjusted gross income is below the amount at which the credit for a person without children ends (not a joint return), otherwise 0. It does not look at age or residence: 1 means that somebody has to check."
  [amt "adjustedIncome" "Adjusted gross income; for a business owner without other income also the earned income"] (.ifLe eicLimit (v 0) 0 1) ["fed-individual-income-tax"] "flag"

/-- The income on which the Tax Table bases the tax: the middle of the row. From $100,000 on, the exact income. -/
def tableMiddle : Rule :=
  { fn := "TaxTableMiddle", title := "Middle of a Tax Table row", jur := "federal", cat := "helper", cite := "IRC 3(a); Tax Table (Pub. 1040, 2026)"
    doc := "the middle of the row of the 2026 Tax Table that contains a taxable income below $100,000; from $100,000 on, the income itself."
    inputs := [amt "taxableIncome" "Taxable income"]
    body := .ifLe tableTop (v 0) (v 0) <| .ifLe rowWide (v 0) (v 0 / row50 * row50 + row50 / 2) <| .ifLe row25 (v 0) (v 0 / row25 * row25 + row25 / 2) <|
      .ifLe row15 (v 0) ((row15 + row25) / 2) <| .ifLe row5 (v 0) ((row5 + row15) / 2) (row5 / 2) }
def lineTax : Rule := returnRule "Form1040Tax" "Income tax on Form 1040, line 16, in whole dollars" "IRC 1(j)(2), 3(a); Tax Table and Tax Computation Worksheet (Pub. 1040, 2026)"
  "the regular income tax of a person who takes the standard deduction, as the 2026 Tax Table shows it below $100,000 and as the Tax Computation Worksheet gives it from there on, in whole dollars. Ordinary income only."
  [amt "taxableIncome" "Taxable income, Form 1040, line 15", statusInput]
  (.letE "income" (tableMiddle.app [v 0]) <| .letE "scaled" (byStatus (v 1) (incomeSingle.app [v 2]) (incomeMfj.app [v 2]) (incomeHoh.app [v 2]) (incomeMfs.app [v 2])) <|
    halfUp.app [.max 0 (v 3), rateScale * wholeDollar] * wholeDollar) ["fed-individual-income-tax"]

/-! ## Theorems -/

/-- `r` is the whole-dollar amount nearest to `n / d` cents, half a dollar going up. -/
def WholeOf (r n d : Int) : Prop := ∃ k, r = 100 * k ∧ Nearest k n (d * 100)

/-- **A line in whole dollars is the nearest whole dollar, and 50 cents go up.**
Law: IRC 6102(a)(2): the fraction "shall be disregarded unless it amounts to one-half dollar or more"; Instructions for Form 1040: "$1.39 becomes $1 and $2.50 becomes $3."
Says: the result is a multiple of a dollar, at most half a dollar away, with halves going up; the two examples of the instructions come out; and an amount already in whole dollars does not change.
Why: every line of the return passes through this rounding, and a rule that dropped cents would lose up to a dollar on every line. -/
theorem lineWhole_correct (a : Int) : WholeOf (lineWhole.run [a]) a 1 ∧ lineWhole.run [139] = 100 ∧ lineWhole.run [250] = 300 ∧ lineWhole.run [100 * a] = 100 * a := by
  have r : ∀ x, lineWhole.run [x] = (x + 100 / 2) / 100 * 100 := fun _ => rfl
  refine ⟨⟨(a + 100 / 2) / 100, by rw [r]; omega, by unfold Nearest; omega⟩, rfl, rfl, by rw [r]; omega⟩

/-- **Schedule SE in whole dollars: each line is the nearest dollar to what the law says of the line before.**
Law: IRC 1402(a)(12), (b)(1), (b)(2); 1401(a), (b)(1); 164(f)(1); Schedule SE (2026), lines 4a to 13.
Says: net earnings are the nearest dollar to 92.35% of the profit, and zero exactly when 92.35% is less than $400 before rounding; the Social Security part is 12.4% of the smaller of net earnings and $184,500
less wages; the Medicare part is 2.9% of net earnings; the deduction is half of the tax. Each to the nearest dollar, halves up.
Why: this is how a return is filed. It fixes all four results for every input.
Limits: the farm and nonfarm optional methods and church employee income are not here. At a profit of $433 the printed form, rounded line by line, would call $400 of net earnings taxable; the statute does not. -/
theorem lineSe_correct (p n w t : Int) :
    (40000 * 10000 ≤ p * 9235 → WholeOf (lineSeNet.run [p]) (p * 9235) 10000) ∧ (p * 9235 < 40000 * 10000 → lineSeNet.run [p] = 0) ∧
    WholeOf (lineSeSs.run [n, w]) (min n (max 0 (18450000 - w)) * 124) 1000 ∧ WholeOf (lineSeMed.run [n]) (n * 29) 1000 ∧ WholeOf (lineSeHalf.run [t]) t 2 := by
  have a : lineSeNet.run [p] = if 40000 * 200000 ≤ p * 184700 then (p * 184700 + 20000000 / 2) / 20000000 * 100 else 0 := rfl
  have b : lineSeSs.run [n, w] = (min n (max 0 (18450000 - w)) * 12400 + 10000000 / 2) / 10000000 * 100 := rfl
  have c : lineSeMed.run [n] = (n * 2900 + 10000000 / 2) / 10000000 * 100 := rfl
  have d : lineSeHalf.run [t] = (t + 200 / 2) / 200 * 100 := rfl
  refine ⟨fun h => ⟨(p * 184700 + 20000000 / 2) / 20000000, ?_, by unfold Nearest; omega⟩, fun h => ?_,
    ⟨(min n (max 0 (18450000 - w)) * 12400 + 10000000 / 2) / 10000000, by rw [b]; omega, by unfold Nearest; omega⟩,
    ⟨(n * 2900 + 10000000 / 2) / 10000000, by rw [c]; omega, by unfold Nearest; omega⟩, ⟨(t + 200 / 2) / 200, by rw [d]; omega, by unfold Nearest; omega⟩⟩
  · rw [a, ite_eq_left (by omega)]; omega
  · rw [a, ite_eq_right (by omega)]

/-- **Additional Medicare Tax of a single business owner: 0.9% of net earnings above $200,000, to the nearest dollar.**
Law: IRC 1401(b)(2)(A)(iii); Form 8959 (2026), lines 8 to 13.
Says: exactly that, for every amount; so nothing is due up to $200,000.
Why: an owner whose taxable income is still low enough for the simple business deduction can be above this limit, so the return needs the line.
Limits: not married and no wages. Wages use up part of the $200,000. -/
theorem lineAddMed_correct (n : Int) : WholeOf (lineAddMed.run [n]) (max 0 (n - 20000000) * 9) 1000 ∧ (n ≤ 20000000 → lineAddMed.run [n] = 0) := by
  have a : lineAddMed.run [n] = (max 0 (n - 20000000) * 900 + 10000000 / 2) / 10000000 * 100 := rfl
  exact ⟨⟨(max 0 (n - 20000000) * 900 + 10000000 / 2) / 10000000, by rw [a]; omega, by unfold Nearest; omega⟩, fun h => by rw [a]; omega⟩

/-- **The lines of Form 8995: 20% to the nearest dollar, $400 at least from $1,000 of business income, and only up to the income limit.**
Law: IRC 199A(a), (b)(3)(A), (i); Form 8995 (2026): "at or below $201,750 ($201,775 if married filing separately; $403,500 if married filing jointly)".
Says: lines 5 and 14 are the nearest dollar to a fifth; line 16 is $400 exactly when business income is at least $1,000 and zero otherwise; the form may be used exactly when taxable income does not exceed the
limit of the filing status.
Why: one dollar over the limit starts another computation, with wages and property. The answer must change there and nowhere else. -/
theorem line8995_correct (a s : Int) :
    WholeOf (lineTwenty.run [a]) a 5 ∧ lineQbiMin.run [a] = (if 100000 ≤ a then 40000 else 0) ∧
    (lineQbiSimple.run [a, s] = 1 ↔ a ≤ if s = 1 then 40350000 else if s = 3 then 20177500 else 20175000) ∧ (lineQbiSimple.run [a, s] = 1 ∨ lineQbiSimple.run [a, s] = 0) := by
  have r : lineTwenty.run [a] = (a * 20000 + 10000000 / 2) / 10000000 * 100 := rfl
  have q : lineQbiSimple.run [a, s] = if a ≤ (if s = 1 then 40350000 else if s = 2 then 20175000 else if s = 3 then 20177500 else 20175000) then 1 else 0 := rfl
  refine ⟨⟨(a * 20000 + 10000000 / 2) / 10000000, by rw [r]; omega, by unfold Nearest; omega⟩, rfl, ?_, ?_⟩
  · rw [q]; repeat' split
    all_goals omega
  · rw [q]; by_cases k : a ≤ (if s = 1 then 40350000 else if s = 2 then 20175000 else if s = 3 then 20177500 else 20175000)
    · exact Or.inl (ite_eq_left k)
    · exact Or.inr (ite_eq_right k)

/-- **An earned income credit is ruled out exactly from $19,540 of income on.**
Law: IRC 32(a)(2), (b); Rev. Proc. 2025-32, sec. 4.06: completed phaseout amount without children, not a joint return, $19,540.
Says: the answer is 1 below $19,540 and 0 from there on.
Why: a calculator that does not compute this credit must notice when it could be due. Below the limit it refuses. -/
theorem lineEic_correct (a : Int) : lineEic.run [a] = if a < 1954000 then 1 else 0 := by
  have r : lineEic.run [a] = if 1954000 ≤ a then 0 else 1 := rfl
  rw [r]; split <;> split <;> omega

/-- The rows of the official Tax Table, written out from the table itself: lower end and upper end in cents. -/
def tableRowOf (t : Int) : Int × Int :=
  if t < 500 then (0, 500) else if t < 1500 then (500, 1500) else if t < 2500 then (1500, 2500)
  else if t < 300000 then (2500 * (t / 2500), 2500 * (t / 2500) + 2500) else (5000 * (t / 5000), 5000 * (t / 5000) + 5000)

/-- **Income tax on Form 1040, line 16: below $100,000 the tax on the middle of the table row, from there on the exact tax, to the nearest dollar.**
Law: IRC 3(a)(1) ("In lieu of the tax imposed by section 1 ... a tax determined under tables"); Tax Table and Tax Computation Worksheet (Pub. 1040, 2026).
Says: a taxable income below $100,000 lies in its row, and the tax is the rate schedule applied to the middle of that row, to the nearest dollar with halves up; from $100,000 on it is the schedule applied to the
income itself. The example printed in the table comes out: $2,543 for a couple with $25,300, and $2,791 for a single person.
Why: a filer without itemized deductions must use the table, so an exact computation gives a wrong line 16, by up to $6 at 24%.
Limits: that the official table is computed this way is confirmed by comparing all of its cells (bench/return), not by the statute, which leaves the form of the table to the Secretary. -/
theorem lineTax_correct (t s : Int) (h : 0 ≤ t) :
    (t < 10000000 → (tableRowOf t).1 ≤ t ∧ t < (tableRowOf t).2 ∧ WholeOf (lineTax.run [t, s]) (tableSpec (((tableRowOf t).1 + (tableRowOf t).2) / 2) s) 100000) ∧
    (10000000 ≤ t → WholeOf (lineTax.run [t, s]) (tableSpec t s) 100000) ∧ lineTax.run [2530000, 1] = 254300 ∧ lineTax.run [2530000, 0] = 279100 := by
  have m : tableMiddle.run [t] = if 10000000 ≤ t then t else if 300000 ≤ t then t / 5000 * 5000 + 5000 / 2 else if 2500 ≤ t then t / 2500 * 2500 + 2500 / 2 else
      if 1500 ≤ t then (1500 + 2500) / 2 else if 500 ≤ t then (500 + 1500) / 2 else 500 / 2 := rfl
  have r : lineTax.run [t, s] = (max 0 (tableSpec (tableMiddle.run [t]) s) + 10000000 / 2) / 10000000 * 100 := rfl
  have w : ∀ x, 0 ≤ x → tableMiddle.run [t] = x → WholeOf (lineTax.run [t, s]) (tableSpec x s) 100000 := by
    intro x hx e
    have := (table_bounds x x s hx (Int.le_refl _)).1
    rw [e] at r
    exact ⟨(max 0 (tableSpec x s) + 10000000 / 2) / 10000000, by rw [r]; omega, by unfold Nearest; omega⟩
  refine ⟨fun k => ?_, fun k => w t h (by rw [m, ite_eq_left k]), by decide +kernel, by decide +kernel⟩
  rw [ite_eq_right (by omega)] at m
  unfold tableRowOf
  by_cases a : t < 500
  · rw [ite_eq_left a]; exact ⟨h, a, w _ (by decide) (by rw [m, ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_right (by omega)]; rfl)⟩
  by_cases b : t < 1500
  · rw [ite_eq_right a, ite_eq_left b]
    exact ⟨by simp only; omega, b, w _ (by decide) (by rw [m, ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_left (by omega)])⟩
  by_cases c : t < 2500
  · rw [ite_eq_right a, ite_eq_right b, ite_eq_left c]
    exact ⟨by simp only; omega, c, w _ (by decide) (by rw [m, ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_left (by omega)])⟩
  by_cases d : t < 300000
  · rw [ite_eq_right a, ite_eq_right b, ite_eq_right c, ite_eq_left d]
    exact ⟨by simp only; omega, by simp only; omega, w _ (by simp only; omega) (by rw [m, ite_eq_right (by omega), ite_eq_left (by omega)]; show _ = (2500 * (t / 2500) + (2500 * (t / 2500) + 2500)) / 2; omega)⟩
  · rw [ite_eq_right a, ite_eq_right b, ite_eq_right c, ite_eq_right d]
    exact ⟨by simp only; omega, by simp only; omega, w _ (by simp only; omega) (by rw [m, ite_eq_left (by omega)]; show _ = (5000 * (t / 5000) + (5000 * (t / 5000) + 5000)) / 2; omega)⟩

def returnRules : List Rule := [lineWhole, lineSeNet, lineSeSs, lineSeMed, lineSeHalf, lineAddMed, lineTwenty, lineQbiMin, lineQbiSimple, lineEic, tableMiddle, lineTax]
def returnParams : List Param := [wholeDollar, row5, row15, row25, row50, rowWide, tableTop, eicLimit]

end TaxKernel.Federal
