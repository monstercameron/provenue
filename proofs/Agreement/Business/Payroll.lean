import Agreement.Federal.Withholding
import Agreement.Federal.Payroll
import Agreement.Federal.Income
import TaxKernel.Business.Payroll
/-! Payroll taxes of a quarter and a year: our own restatement in plain numbers. How a year's pay is divided into paydays is an assumption of the model and not law; it is restated here in the same
words as in the description of the rules: equal pay on every payday to the cent, the first paydays carry the cents left over, and payday `i` (from 0) falls in quarter `4 i / periods`, cut off. -/
namespace Agreement.BusinessPayroll
open TaxKernel TaxKernel.Federal TaxKernel.Business Spec

/-- What the first `paydays` paydays of the year paid. -/
def Own.paid (annual periods paydays : Int) : Int :=
  let each := cutOff annual periods
  let left := annual - periods * each
  paydays * each + upTo paydays left
/-- What one payday paid, counted from 0. -/
def Own.pay (annual periods payday : Int) : Int := Own.paid annual periods (payday + 1) - Own.paid annual periods payday
/-- Paid by the end of the first `quarters` quarters. Payday `i` lies before the end of quarter `q` when `4 i < periods q`: there are `periods q / 4` of them, rounded up. -/
def Own.paidByQuarter (annual periods quarters : Int) : Int := Own.paid annual periods (roundUp (periods * quarters) 4)

/-- Form 941, line 5c: wages of the quarter; no limit applies to Medicare tax (IRC 3121(a)(1)). -/
def Own.quarterWages (annual periods quarter : Int) : Int := Own.paidByQuarter annual periods (quarter + 1) - Own.paidByQuarter annual periods quarter
/-- IRC 3121(a)(1): wages above the base "paid ... during any calendar year" do not count; $184,500 for 2026. What a previous owner of the business paid earlier in the year comes first, because it counts
"for the purpose of determining whether the successor employer has paid" up to the base. -/
def Own.quarterSsWages (annual periods quarter earlier : Int) : Int :=
  upTo (earlier + Own.paidByQuarter annual periods (quarter + 1)) 18450000 - upTo (earlier + Own.paidByQuarter annual periods quarter) 18450000
/-- s. 443.1217(2)(b)2.: the first $7,000 of a calendar year. -/
def Own.quarterStateWages (annual periods quarter earlier : Int) : Int :=
  upTo (earlier + Own.paidByQuarter annual periods (quarter + 1)) 700000 - upTo (earlier + Own.paidByQuarter annual periods quarter) 700000
/-- IRC 3306(b)(1): the first $7,000 "during any calendar year", again with the previous owner's wages first. -/
def Own.futaWages (annual earlier : Int) : Int := upTo (earlier + annual) 700000 - upTo earlier 700000

/-- IRC 3111(a): 6.2 percent; one product for all employees and one rounding, as on Form 941. -/
def Own.ssQuarter (wages : Int) : Int := percentOf wages 6200
/-- IRC 3111(b): 1.45 percent. -/
def Own.medicareQuarter (wages : Int) : Int := percentOf wages 1450
/-- s. 443.131 and Form RT-6: the assigned rate on the taxable wages of the quarter. -/
def Own.stateQuarter (wages rate : Int) : Int := percentOf wages rate
def Own.ssYear (q1 q2 q3 q4 : Int) : Int := Own.ssQuarter q1 + Own.ssQuarter q2 + Own.ssQuarter q3 + Own.ssQuarter q4
def Own.medicareYear (q1 q2 q3 q4 : Int) : Int := Own.medicareQuarter q1 + Own.medicareQuarter q2 + Own.medicareQuarter q3 + Own.medicareQuarter q4
def Own.stateYear (q1 q2 q3 q4 rate : Int) : Int := Own.stateQuarter q1 rate + Own.stateQuarter q2 rate + Own.stateQuarter q3 rate + Own.stateQuarter q4 rate
/-- Form 940, line 8: "multiply line 7 by 0.006"; IRC 3302(c)(2): a credit reduction is added. -/
def Own.futaYear (wages creditReduction : Int) : Int := percentOf wages (600 + creditReduction)

/-- IRC 3102(a): the employer deducts the tax "from the wages as and when paid". The year is the sum of the paychecks, each rounded on its own. -/
def Own.ssWithheld (annual periods earlier : Int) : Int :=
  Spec.total (fun i => FederalPayroll.Own.socialSecurity (Own.pay annual periods i) (Own.paid annual periods i + earlier)) periods.toNat
def Own.medicareWithheld (annual periods : Int) : Int := Spec.total (fun i => FederalPayroll.Own.medicare (Own.pay annual periods i)) periods.toNat
def Own.additionalWithheld (annual periods earlier : Int) : Int :=
  Spec.total (fun i => FederalPayroll.Own.additionalMedicare (Own.pay annual periods i) (Own.paid annual periods i + earlier)) periods.toNat
/-- IRC 3402(a)(1): withheld by "every employer making payment of wages", on each payment. The employee has not claimed to be exempt. -/
def Own.incomeTaxWithheld (annual periods status box otherIncome deductions credits extra : Int) : Int :=
  Spec.total (fun i => FederalWithholding.Own.withholding (Own.pay annual periods i) periods status box otherIncome deductions credits extra 0) periods.toNat

/-- IRC 4980H(a): a payment for each month in which a full-time employee "has been certified to the employer"; (c)(2)(A): only for an employer with "an average of at least 50 full-time employees" in "the preceding calendar year". -/
def Own.noCoverageYear (fullTime averageLastYear months : Int) : Int := if averageLastYear ≥ 50 then months * FederalIncome.Own.noCoverage fullTime 0 else 0

theorem paid_same {a n i : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) (h0 : 0 ≤ i) (hi : i ≤ n) : paidBefore.run [a, n, i] = Own.paid a n i := by
  rw [paid_eq ha hn h0 hi, Own.paid]; dsimp only; rw [upTo_eq]; rfl
theorem pay_same {a n i : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) (h0 : 0 ≤ i) (hi : i < n) : payOf.run [a, n, i] = Own.pay a n i := by
  rw [pay_eq ha hn h0 hi, paid_same ha hn (by omega) (by omega), paid_same ha hn h0 (by omega)]; rfl
theorem paidBy_same {a n q : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) (h0 : 0 ≤ q) (hq : q ≤ 4) : paidBy a n q = Own.paidByQuarter a n q := by
  have e : roundUp (n * q) 4 = (n * q + 3) / 4 := by unfold roundUp; omega
  have l := Int.mul_le_mul_of_nonneg_left hq (show 0 ≤ n by omega)
  have p := Int.mul_nonneg (show 0 ≤ n by omega) h0
  rw [paidBy, Own.paidByQuarter, e]; exact paid_same ha hn (by omega) (by omega)
theorem quarter_grows {a n q : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) (h0 : 0 ≤ q) (hq : q ≤ 3) : paidBy a n q ≤ paidBy a n (q + 1) := by
  obtain ⟨_, h1, h2, h3, h4, _⟩ := paidBy_facts ha hn
  have : q = 0 ∨ q = 1 ∨ q = 2 ∨ q = 3 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> assumption

theorem quarterWages_fixed : Fixes quarterWages Own.quarterWages := fixes fun a ha _ n hn _ q h0 h1 => by
  have g := quarter_grows ha hn h0 h1
  show quarterWages.run [a, n, q] = _
  rw [quarter_eval, Own.quarterWages, ← paidBy_same ha hn h0 (Int.le_trans h1 (by decide)), ← paidBy_same ha hn (Int.le_add_one h0) (Int.add_le_add_right h1 1)]; omega
theorem quarterSsWages_fixed : Fixes quarterSsWages Own.quarterSsWages := fixes fun a ha _ n hn _ q h0 h1 b _ _ => by
  have g := quarter_grows ha hn h0 h1
  show quarterSsWages.run [a, n, q, b] = _
  rw [quarterSs_eval, Own.quarterSsWages, ← paidBy_same ha hn h0 (Int.le_trans h1 (by decide)), ← paidBy_same ha hn (Int.le_add_one h0) (Int.add_le_add_right h1 1), upTo_eq, upTo_eq]; omega
theorem quarterRtWages_fixed : Fixes quarterRtWages Own.quarterStateWages := fixes fun a ha _ n hn _ q h0 h1 b _ _ => by
  have g := quarter_grows ha hn h0 h1
  show quarterRtWages.run [a, n, q, b] = _
  rw [quarterRt_eval, Own.quarterStateWages, ← paidBy_same ha hn h0 (Int.le_trans h1 (by decide)), ← paidBy_same ha hn (Int.le_add_one h0) (Int.add_le_add_right h1 1), upTo_eq, upTo_eq]; omega
theorem futaWages_fixed : Fixes futaWages Own.futaWages := by inputs a b; law [Own.futaWages]

theorem ssQuarter_fixed : Fixes ssQuarter Own.ssQuarter := by inputs w; law [Own.ssQuarter]
theorem medicareQuarter_fixed : Fixes medicareQuarter Own.medicareQuarter := by inputs w; law [Own.medicareQuarter]
theorem rtQuarter_fixed : Fixes rtQuarter Own.stateQuarter := by inputs w r; plain [Own.stateQuarter]
theorem ssYear_fixed : Fixes ssYear Own.ssYear := by inputs a b c d keeping ssQuarter; known ssQuarter_fixed; rfl
theorem medicareYear_fixed : Fixes medicareYear Own.medicareYear := by inputs a b c d keeping medicareQuarter; known medicareQuarter_fixed; rfl
theorem rtYear_fixed : Fixes rtYear Own.stateYear := by inputs a b c d r keeping rtQuarter; known rtQuarter_fixed; rfl
theorem futaYear_fixed : Fixes futaYear Own.futaYear := by
  inputs w r; plain [Own.futaYear]; rw [show (6000 : Int) - (5400 - r) = 600 + r by omega]

/-- Equal terms give equal sums. -/
theorem total_same {f : Nat → Int} {g : Int → Int} : ∀ n : Nat, (∀ i : Nat, i < n → f i = g i) → sumTo f n = Spec.total g n
  | 0, _ => rfl
  | n + 1, h => by rw [sumTo, Spec.total, total_same n (fun i hi => h i (by omega)), h n (by omega)]

/-- Pay and earlier pay lie in the range of the paycheck rules. -/
theorem in_range {a n i : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) (h0 : 0 ≤ i) (hi : i < n) :
    0 ≤ payOf.run [a, n, i] ∧ payOf.run [a, n, i] ≤ a ∧ 0 ≤ paidBefore.run [a, n, i] ∧ paidBefore.run [a, n, i] ≤ a := by
  obtain ⟨q0, _, _⟩ := split_facts ha hn
  rw [pay_eval, paid_eval]; omega

theorem yearSs_fixed : Fixes yearSs Own.ssWithheld := fixes fun a ha hA n hn _ b hb hB => by
  show yearSs.run [a, n, b] = _
  rw [yearSs_eval]; refine total_same _ fun i hi => ?_
  have h0 : (0 : Int) ≤ i := by omega
  have h1 : (i : Int) < n := by omega
  obtain ⟨p1, p2, p3, p4⟩ := in_range ha hn h0 h1
  rw [show ssEmployee.run [payOf.run [a, n, i], paidBefore.run [a, n, i] + b] = _ from
    FederalPayroll.ssEmployee_fixed.at _ p1 (Int.le_trans p2 hA) _ (Int.add_nonneg p3 hb) (Int.le_trans (Int.add_le_add (Int.le_trans p4 hA) hB) (by decide)), pay_same ha hn h0 h1, paid_same ha hn h0 (Int.le_of_lt h1)]
theorem yearMedicare_fixed : Fixes yearMedicare Own.medicareWithheld := fixes fun a ha hA n hn _ => by
  show yearMedicare.run [a, n] = _
  rw [yearMedicare_eval]; refine total_same _ fun i hi => ?_
  have h0 : (0 : Int) ≤ i := by omega
  have h1 : (i : Int) < n := by omega
  obtain ⟨p1, p2, _, _⟩ := in_range ha hn h0 h1
  rw [show medicareEmployee.run [payOf.run [a, n, i]] = _ from FederalPayroll.medicareEmployee_fixed.at _ p1 (Int.le_trans p2 hA), pay_same ha hn h0 h1]
theorem yearAdditional_fixed : Fixes yearAdditional Own.additionalWithheld := fixes fun a ha hA n hn _ b hb hB => by
  show yearAdditional.run [a, n, b] = _
  rw [yearAdditional_eval]; refine total_same _ fun i hi => ?_
  have h0 : (0 : Int) ≤ i := by omega
  have h1 : (i : Int) < n := by omega
  obtain ⟨p1, p2, p3, p4⟩ := in_range ha hn h0 h1
  rw [show additionalMedicare.run [payOf.run [a, n, i], paidBefore.run [a, n, i] + b] = _ from
    FederalPayroll.additionalMedicare_fixed.at _ p1 (Int.le_trans p2 hA) _ (Int.add_nonneg p3 hb) (Int.le_trans (Int.add_le_add (Int.le_trans p4 hA) hB) (by decide)), pay_same ha hn h0 h1, paid_same ha hn h0 (Int.le_of_lt h1)]
theorem yearIncomeTax_fixed : Fixes yearIncomeTax Own.incomeTaxWithheld := fixes fun a ha hA n hn hN s s0 s1 b b0 b1 o o0 o1 d d0 d1 c c0 c1 e e0 e1 => by
  show sumTo (fun i => federalWithholding.run [payOf.run [a, n, i], n, s, b, o, d, c, e, 0]) n.toNat = _
  refine total_same _ fun i hi => ?_
  have h0 : (0 : Int) ≤ i := by omega
  have h1 : (i : Int) < n := by omega
  obtain ⟨p1, p2, _, _⟩ := in_range ha hn h0 h1
  rw [show federalWithholding.run [payOf.run [a, n, i], n, s, b, o, d, c, e, 0] = _ from
    FederalWithholding.withholding_fixed.at _ p1 (Int.le_trans p2 hA) n hn hN s s0 s1 b b0 b1 o o0 o1 d d0 d1 c c0 c1 e e0 e1 0 (by decide) (by decide), pay_same ha hn h0 h1]

theorem acaYear_fixed : Fixes acaYear Own.noCoverageYear := by
  inputs n average months keeping aleTest acaNoOffer
  known FederalIncome.aleTest_fixed FederalIncome.acaNoOffer_fixed
  unfold Own.noCoverageYear FederalIncome.Own.isLarge FederalIncome.Own.employeeHours
  rw [Int.mul_comm (FederalIncome.Own.noCoverage n 0) months]
  generalize months * FederalIncome.Own.noCoverage n 0 = p
  law []

end Agreement.BusinessPayroll
