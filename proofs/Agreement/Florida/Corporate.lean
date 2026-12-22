import Agreement.Basic
import TaxKernel.Florida.Corporate
/-! Florida corporate income tax: our own restatement of ss. 220.11 to 220.15, Fla. Stat. (2026), in plain numbers. Fractions are in millionths. -/
namespace Agreement.FloridaCorporate
open TaxKernel TaxKernel.Florida Spec

/-- s. 220.15(2), (4), (5): each factor is a fraction, Florida over everywhere, to six decimals. A part cannot be larger than the whole. -/
def Own.factor (florida everywhere : Int) : Int := if everywhere = 0 then 0 else roundHalfUp (upTo florida everywhere * 1000000) everywhere

/-- s. 220.15(1): "a sales factor representing 50 percent of the fraction, a property factor representing 25 percent ... and a payroll factor representing 25 percent".
(a) If only one factor exists it counts 100 percent; (b) without sales the other two count 50 percent each; (c) without property or payroll the remaining one counts 33 1/3 percent and
sales 66 2/3 percent. The same holds for a factor whose denominator "is determined by the department to be insignificant". A corporation with none of the three does no business elsewhere: all of its
income is taxed. Each weighted factor is rounded to six decimals (Form F-1120). -/
def Own.fraction (salesFl salesAll propertyFl propertyAll payrollFl payrollAll salesMinor propertyMinor payrollMinor : Int) : Int :=
  let sales := Own.factor salesFl salesAll
  let property := Own.factor propertyFl propertyAll
  let payroll := Own.factor payrollFl payrollAll
  match decide (salesAll = 0 ∨ Yes salesMinor), decide (propertyAll = 0 ∨ Yes propertyMinor), decide (payrollAll = 0 ∨ Yes payrollMinor) with
  | false, false, false => roundHalfUp (50 * sales) 100 + roundHalfUp (25 * property) 100 + roundHalfUp (25 * payroll) 100
  | false, true, false => roundHalfUp (2 * sales) 3 + roundHalfUp payroll 3
  | false, false, true => roundHalfUp (2 * sales) 3 + roundHalfUp property 3
  | true, false, false => roundHalfUp property 2 + roundHalfUp payroll 2
  | false, true, true => sales
  | true, false, true => property
  | true, true, false => payroll
  | true, true, true => 1000000

/-- s. 220.14(1): "$50,000 of net income"; (4): "not more than one exemption" for the Florida members of a controlled group, so what the other members use is gone; (2): for a year "of less than
12 months, the exemption ... shall be prorated on the basis of the number of days in such year to 365". The law does not say how to round the prorated amount: to the cent. 0 days means a full year. -/
def Own.exemption (exemptionOfOthers shortYearDays : Int) : Int :=
  if shortYearDays = 0 then 5000000 - exemptionOfOthers else roundHalfUp ((5000000 - exemptionOfOthers) * shortYearDays) 365

/-- s. 220.12: net income is the share of adjusted federal income apportioned to this state "plus nonbusiness income allocated to this state pursuant to s. 220.16, less the exemption allowed by
s. 220.14". s. 220.1105(5): "the tax rate ... is 5.5 percent". Exact until the end, then to the nearest cent. A loss is not taxed. -/
def Own.corporateTax (income fraction exemptionOfOthers shortYearDays nonbusiness : Int) : Int :=
  let florida := income * fraction + 1000000 * nonbusiness                    -- in millionths of a cent
  let netIncome := excess florida (1000000 * Own.exemption exemptionOfOthers shortYearDays)
  roundHalfUp (netIncome * 5500) (1000000 * 100000)

theorem factor_eq (a b : Int) (hb : 0 ≤ b) : factor.run [a, b] = Own.factor a b := by
  rw [factor_eval]; unfold Own.factor upTo
  split
  · rfl
  · rw [show max 1 b = b by omega, show min a b = if a ≤ b then a else b by omega]
    exact halfUp_eq (by omega)

theorem apportionment_fixed : Fixes apportionment Own.fraction := fixes fun a _ _ b hb _ c _ _ d hd _ e _ _ f hf _ i _ _ j _ _ k _ _ => by
  show apportionment.run [a, b, c, d, e, f, i, j, k] = _
  have hi : (0 : Int) ≤ i := by assumption
  have hi' : i ≤ (1 : Int) := by assumption
  have hj : (0 : Int) ≤ j := by assumption
  have hj' : j ≤ (1 : Int) := by assumption
  have hk : (0 : Int) ≤ k := by assumption
  have hk' : k ≤ (1 : Int) := by assumption
  rw [apportionment_correct, factor_eq a b hb, factor_eq c d hd, factor_eq e f hf]
  have minor (x m : Int) (h : 0 ≤ m) (h' : m ≤ 1) : ((if m = 0 then x else 0) = 0) = (x = 0 ∨ m = 1) := by
    apply propext; split <;> omega
  unfold Own.fraction fractionSpec roundHalfUp
  simp only [minor b i hi hi', minor d j hj hj', minor f k hk hk']
  by_cases x : b = 0 ∨ i = 1 <;> by_cases y : d = 0 ∨ j = 1 <;> by_cases z : f = 0 ∨ k = 1 <;> simp only [x, y, z, Yes, decide_true, decide_false, ite_true, ite_false] <;> omega

theorem corporateTax_fixed : Fixes corporateTax Own.corporateTax := fixes fun i _ _ a _ _ o _ _ d _ _ m _ _ => by
  show corporateTax.run [i, a, o, d, m] = _
  rw [corporateTax_eval]
  have e : ((5000000 - o) * (if d = 0 then 365 else d) + 365 / 2) / 365 = Own.exemption o d := by
    unfold Own.exemption roundHalfUp
    by_cases h : d = 0
    · rw [if_pos h, if_pos h]; omega
    · rw [if_neg h, if_neg h]; omega
  rw [e]; unfold Own.corporateTax excess roundHalfUp; dsimp only
  generalize i * a = x
  generalize Own.exemption o d = E
  omega

end Agreement.FloridaCorporate
