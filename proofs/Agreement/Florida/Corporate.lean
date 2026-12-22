import Agreement.Basic
import TaxKernel.Florida.Corporate
/-! Florida corporate income tax: our own restatement of ss. 220.11 to 220.15, Fla. Stat. (2026), in plain numbers. Fractions are in millionths. -/
namespace Agreement.FloridaCorporate
open TaxKernel TaxKernel.Florida Spec

/-- s. 220.15(2), (4), (5): each factor is a fraction, Florida over everywhere, to six decimals. A part cannot be larger than the whole. -/
def Own.factor (florida everywhere : Int) : Int := if everywhere = 0 then 0 else roundHalfUp (upTo florida everywhere * 1000000) everywhere

/-- s. 220.15(1): "a sales factor representing 50 percent of the fraction, a property factor representing 25 percent ... and a payroll factor representing 25 percent".
(a) If only one factor exists it counts 100 percent; (b) without sales the other two count 50 percent each; (c) without property or payroll the remaining one counts 33 1/3 percent and
sales 66 2/3 percent. A corporation with none of the three does no business elsewhere: all of its income is taxed. Each weighted factor is rounded to six decimals (Form F-1120). -/
def Own.fraction (salesFl salesAll propertyFl propertyAll payrollFl payrollAll : Int) : Int :=
  let sales := Own.factor salesFl salesAll
  let property := Own.factor propertyFl propertyAll
  let payroll := Own.factor payrollFl payrollAll
  match decide (salesAll = 0), decide (propertyAll = 0), decide (payrollAll = 0) with
  | false, false, false => roundHalfUp (50 * sales) 100 + roundHalfUp (25 * property) 100 + roundHalfUp (25 * payroll) 100
  | false, true, false => roundHalfUp (2 * sales) 3 + roundHalfUp payroll 3
  | false, false, true => roundHalfUp (2 * sales) 3 + roundHalfUp property 3
  | true, false, false => roundHalfUp property 2 + roundHalfUp payroll 2
  | false, true, true => sales
  | true, false, true => property
  | true, true, false => payroll
  | true, true, true => 1000000

/-- s. 220.12: net income is the share of adjusted federal income apportioned to this state "less the exemption allowed by s. 220.14", which is "$50,000 of net income".
s. 220.1105(5): "the tax rate ... is 5.5 percent". Exact until the end, then to the nearest cent. A loss is not taxed. -/
def Own.corporateTax (income fraction : Int) : Int :=
  let apportioned := income * fraction                    -- in millionths of a cent
  let netIncome := excess apportioned (5000000 * 1000000)
  roundHalfUp (netIncome * 5500) (1000000 * 100000)

theorem factor_eq (a b : Int) (hb : 0 ≤ b) : factor.run [a, b] = Own.factor a b := by
  rw [factor_eval]; unfold Own.factor upTo
  split
  · rfl
  · rw [show max 1 b = b by omega, show min a b = if a ≤ b then a else b by omega]
    exact halfUp_eq (by omega)

theorem apportionment_fixed : Fixes apportionment Own.fraction := fixes fun a _ _ b hb _ c _ _ d hd _ e _ _ f hf _ => by
  show apportionment.run [a, b, c, d, e, f] = _
  rw [apportionment_correct, factor_eq a b hb, factor_eq c d hd, factor_eq e f hf]
  unfold Own.fraction fractionSpec roundHalfUp
  by_cases x : b = 0 <;> by_cases y : d = 0 <;> by_cases z : f = 0 <;> simp only [x, y, z, decide_true, decide_false, ite_true, ite_false] <;> omega

theorem corporateTax_fixed : Fixes corporateTax Own.corporateTax := fixes fun i _ _ a ha _ => by
  show corporateTax.run [i, a] = _
  rw [corporateTax_eval]
  have ha : (0 : Int) ≤ a := ha
  unfold Own.corporateTax excess roundHalfUp; dsimp only
  rcases Int.le_total 0 i with h | h
  · rw [show max 0 i = i by omega]; omega
  · have : i * a ≤ 0 := Int.mul_nonpos_of_nonpos_of_nonneg h ha
    rw [show max 0 i = 0 by omega, Int.zero_mul]; omega

end Agreement.FloridaCorporate
