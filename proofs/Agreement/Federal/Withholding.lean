import Agreement.Basic
import TaxKernel.Federal.Withholding
/-! Federal income tax withholding: our own restatement of IRS Publication 15-T (2026), section 1, Worksheet 1A, line by line and in plain numbers. -/
namespace Agreement.FederalWithholding
open TaxKernel TaxKernel.Federal Spec

/-- Standard schedules, as rates on slices of the Adjusted Annual Wage Amount. Married Filing Jointly. In 1/100,000 cent. -/
def Own.standardJoint (x : Int) : Int := brackets x [(1930000, 10000), (4410000, 12000), (12010000, 22000), (23070000, 24000), (42285000, 32000), (53175000, 35000), (78800000, 37000)]
/-- Single or Married Filing Separately. -/
def Own.standardSingle (x : Int) : Int := brackets x [(750000, 10000), (1990000, 12000), (5790000, 22000), (11320000, 24000), (20927500, 32000), (26372500, 35000), (64810000, 37000)]
/-- Head of Household. -/
def Own.standardHead (x : Int) : Int := brackets x [(1555000, 10000), (3325000, 12000), (8300000, 22000), (12125000, 24000), (21730000, 32000), (27175000, 35000), (65615000, 37000)]
/-- Step 2 checkbox schedules. Married Filing Jointly. -/
def Own.boxJoint (x : Int) : Int := brackets x [(1610000, 10000), (2850000, 12000), (6650000, 22000), (12180000, 24000), (21787500, 32000), (27232500, 35000), (40045000, 37000)]
/-- Head of Household. -/
def Own.boxHead (x : Int) : Int := brackets x [(1207500, 10000), (2092500, 12000), (4580000, 22000), (6492500, 24000), (11295000, 32000), (14017500, 35000), (33237500, 37000)]
/-- Single or Married Filing Separately, with the checkbox. The printed base amounts of this schedule do not quite follow from its rates, so it is copied column by column:
"at least", "but less than", tentative amount, plus this percentage of the excess. -/
def Own.boxSingle (x : Int) : Int :=
  let row (tentative rate over : Int) := tentative * 100000 + (x - over) * rate
  if x < 805000 then 0                                      -- $0 to $8,050
  else if x < 1425000 then row 0 10000 805000               -- $8,050 to $14,250: $0.00, 10%
  else if x < 3325000 then row 62000 12000 1425000          -- to $33,250: $620.00, 12%
  else if x < 6090000 then row 290000 22000 3325000         -- to $60,900: $2,900.00, 22%
  else if x < 10893800 then row 898300 24000 6090000        -- to $108,938: $8,983.00, 24%
  else if x < 13616300 then row 2051200 32000 10893800      -- to $136,163: $20,512.00, 32%
  else if x < 32835000 then row 2922400 35000 13616300      -- to $328,350: $29,224.00, 35%
  else row 9648963 37000 32835000                           -- $96,489.63, 37%

/-- Step 2: the schedule for the filing status (0 single or separate, 1 joint, 2 head of household) and the Form W-4 Step 2 checkbox. -/
def Own.schedule (x status box : Int) : Int :=
  match decide (Yes box), status with
  | false, 1 => Own.standardJoint x
  | false, 2 => Own.standardHead x
  | false, _ => Own.standardSingle x
  | true, 1 => Own.boxJoint x
  | true, 2 => Own.boxHead x
  | true, _ => Own.boxSingle x

/-- Step 1, lines 1a to 1i, the Adjusted Annual Wage Amount. Line 1g: "If the box is checked, enter -0-. If the box is not checked, enter $12,900 if the taxpayer is married filing
jointly or $8,600 otherwise." -/
def Own.adjustedAnnualWage (wages periods status box otherIncome deductions : Int) : Int :=
  let line1c := wages * periods
  let line1e := line1c + otherIncome
  let line1g := if Yes box then 0 else if status = 1 then 1290000 else 860000
  let line1h := deductions + line1g
  excess line1e line1h

/-- Steps 2 and 3 for the whole year: the tentative amount less the credits of Form W-4 Step 3 (line 3c: "If zero or less, enter -0-"), in 1/100,000 cent. -/
def Own.yearAfterCredits (wages periods status box otherIncome deductions credits : Int) : Int :=
  excess (Own.schedule (Own.adjustedAnnualWage wages periods status box otherIncome deductions) status box) (credits * 100000)

/-- Lines 2h, 3b and 4b: divided by the number of pay periods, plus the extra amount of Step 4(c). Rounded once, to the nearest cent. IRC 3402(n): nothing is withheld from an employee who certifies
to have had no tax last year and to expect none this year. -/
def Own.withholding (wages periods status box otherIncome deductions credits extra exempt : Int) : Int :=
  if Yes exempt then 0 else
  roundHalfUp (Own.yearAfterCredits wages periods status box otherIncome deductions credits) (100000 * periods) + extra

/-- "Rounding": withholding may be rounded to whole dollars, "dropping amounts under 50 cents and increasing amounts from 50 to 99 cents to the next dollar".
What is withheld is line 4b, so the extra amount is added before the rounding. -/
def Own.withholdingDollars (wages periods status box otherIncome deductions credits extra exempt : Int) : Int :=
  if Yes exempt then 0 else
  100 * roundHalfUp (Own.yearAfterCredits wages periods status box otherIncome deductions credits + extra * (100000 * periods)) (100 * 100000 * periods)

/-- Form W-4 of 2019 or earlier, lines 1j to 1l: "Multiply line 1j by $4,300"; subtract from annual wages, not below zero; always the standard schedule. -/
def Own.oldForm (wages periods married allowances extra : Int) : Int :=
  roundHalfUp (Own.schedule (excess (wages * periods) (4300 * 100 * allowances)) married 0) (100000 * periods) + extra

theorem tables (x : Int) : whStdMfj.run [x] = Own.standardJoint x ∧ whStdSingle.run [x] = Own.standardSingle x ∧ whStdHoh.run [x] = Own.standardHead x ∧
    whBoxMfj.run [x] = Own.boxJoint x ∧ whBoxHoh.run [x] = Own.boxHead x := by
  rw [stdMfj_marginal, stdSingle_marginal, stdHoh_marginal, boxMfj_marginal, boxHoh_marginal]
  simp only [Own.standardJoint, Own.standardSingle, Own.standardHead, Own.boxJoint, Own.boxHead, brackets, Spec.slice, excess, upTo, Federal.slice]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> omega

theorem boxSingle_eq (x : Int) : whBoxSingle.run [x] = Own.boxSingle x := by
  rw [whBoxSingle, run_schedule]
  simp only [boxSingle, row, List.map, Row.nums, pay, Own.boxSingle]
  omega

theorem schedule_eq (x st bx : Int) : tentativeSpec x st bx = Own.schedule x st bx := by
  obtain ⟨a, b, c, d, e⟩ := tables x
  unfold tentativeSpec Own.schedule
  rw [a, b, c, d, e, boxSingle_eq]
  by_cases h : bx = 1 <;> by_cases h1 : st = 1 <;> by_cases h2 : st = 2 <;> simp [h, h1, h2]

theorem due_eq (w p st bx o d c : Int) : dueSpec w p st bx o d c = Own.yearAfterCredits w p st bx o d c := by
  have : annualSpec w p st bx o d = Own.adjustedAnnualWage w p st bx o d := by unfold annualSpec Own.adjustedAnnualWage excess; dsimp only; omega
  unfold dueSpec Own.yearAfterCredits
  rw [schedule_eq, this]; unfold excess; omega

theorem withholding_fixed : Fixes federalWithholding Own.withholding := fixes fun w _ _ p hp _ st _ _ bx _ _ o _ _ d _ _ c _ _ e _ _ x _ _ => by
  have hp : (1 : Int) ≤ p := hp
  show federalWithholding.run [w, p, st, bx, o, d, c, e, x] = _
  unfold Own.withholding Yes
  split
  · exact (withholding_correct w p st bx o d c e x hp).1 ‹_›
  · have := near ((withholding_correct w p st bx o d c e x hp).2 ‹_›) (by omega)
    rw [due_eq, Int.mul_comm p] at this
    rw [← this]; omega

theorem withholdingDollars_fixed : Fixes federalWithholdingDollars Own.withholdingDollars := fixes fun w _ _ p hp _ st _ _ bx _ _ o _ _ d _ _ c _ _ e _ _ x _ _ => by
  have hp : (1 : Int) ≤ p := hp
  show federalWithholdingDollars.run [w, p, st, bx, o, d, c, e, x] = _
  unfold Own.withholdingDollars Yes
  split
  · exact (withholdingDollars_correct w p st bx o d c e x hp).1 ‹_›
  · obtain ⟨t, h, n⟩ := (withholdingDollars_correct w p st bx o d c e x hp).2 ‹_›
    have := near n (by omega)
    rw [due_eq, show p * 100000 * 100 = 100 * 100000 * p by omega, Int.mul_comm p] at this
    rw [h, this]

theorem oldForm_fixed : Fixes federalWithholdingOldForm Own.oldForm := fixes fun w _ _ p hp _ m _ _ a _ _ e _ _ => by
  have hp : (1 : Int) ≤ p := hp
  have := near (oldForm_correct w p m a e hp) (by omega)
  rw [schedule_eq, Int.mul_comm p, show max 0 (w * p - a * 430000) = excess (w * p) (4300 * 100 * a) by unfold excess; omega] at this
  show federalWithholdingOldForm.run [w, p, m, a, e] = _
  rw [Own.oldForm, ← this]; omega

end Agreement.FederalWithholding
