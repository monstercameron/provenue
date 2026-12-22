import Agreement.Federal.Income
import TaxKernel.Federal.Return
/-! Lines of a 2026 individual return in whole dollars: our own restatement in plain numbers. Amounts are in cents, so a line in whole dollars is a multiple of 100. -/
namespace Agreement.FederalReturn
open TaxKernel TaxKernel.Federal Spec

/-- IRC 6102(a)(2): "the fractional part of a dollar shall be disregarded unless it amounts to one-half dollar or more, in which case the amount ... shall be increased by $1". The amount is given as a
fraction of a cent, `n / d`, and is rounded once. -/
def wholeDollars (n d : Int) : Int := 100 * roundHalfUp n (100 * d)

def Own.whole (amount : Int) : Int := wholeDollars amount 1

/-- IRC 1402(a)(12): the profit less one half of the sum of the rates of 1401(a) and (b), 12.4 and 2.9 percent: 92.35 percent is left (Schedule SE, line 4a). 1402(b)(2): nothing if the net
earnings "are less than $400", here before any rounding. -/
def Own.netEarnings (profit : Int) : Int := if 9235 * profit < 40000 * 10000 then 0 else wholeDollars (9235 * profit) 10000
/-- IRC 1401(a): 12.4 percent; 1402(b)(1): of net earnings up to $184,500 for 2026 less "the amount of the wages paid"; (b)(2): not if net earnings "are less than $400". The rule leaves out (b)(2),
see `Open.lean`: this one has no theorem. -/
def Own.socialSecurity (netEarnings wages : Int) : Int := if netEarnings < 40000 then 0 else wholeDollars (124 * upTo netEarnings (excess 18450000 wages)) 1000
/-- IRC 1401(b)(1): 2.9 percent, with the same limit of $400. No theorem, for the same reason. -/
def Own.medicare (netEarnings : Int) : Int := if netEarnings < 40000 then 0 else wholeDollars (29 * netEarnings) 1000
example : Own.socialSecurity 39900 0 = 0 ∧ lineSeSs.run [39900, 0] = 4900 ∧ Own.medicare 39900 = 0 ∧ lineSeMed.run [39900] = 1200 := by decide
/-- IRC 164(f)(1): "one-half of the taxes imposed by section 1401". -/
def Own.halfOfTax (tax : Int) : Int := wholeDollars tax 2
/-- IRC 1401(b)(2)(A): 0.9 percent of what is above (iii) $200,000 "in any other case" than a joint or a separate return. (B) lowers that by the wages; the rule says that there are none. -/
def Own.additionalMedicare (netEarnings : Int) : Int := wholeDollars (9 * excess netEarnings 20000000) 1000

/-- IRC 199A(a)(1), (2) and (b)(2)(A): "20 percent". -/
def Own.twentyPercent (amount : Int) : Int := wholeDollars (20 * amount) 100
/-- IRC 199A(i): business income of "at least $1,000": not less than $400. -/
def Own.leastDeduction (businessIncome : Int) : Int := if businessIncome < 100000 then 0 else 40000
/-- IRC 199A(b)(3)(A): the limits by wages and property and the rule for listed services do not apply to a taxpayer "whose taxable income ... does not exceed the threshold amount". -/
def Own.shortForm (taxableIncome status : Int) : Int := if taxableIncome > FederalIncome.Own.qbiThreshold status 0 then 0 else 1
/-- IRC 32(a)(2)(B): the credit falls with "the adjusted gross income (or, if greater, the earned income)". Rev. Proc. 2025-32 sec. 4.06: without children and not on a joint return it is phased out
completely at $19,540. -/
def Own.creditPossible (adjustedIncome earnedIncome : Int) : Int := if (if earnedIncome > adjustedIncome then earnedIncome else adjustedIncome) < 1954000 then 1 else 0

/-- IRC 404(h)(1)(C): "25 percent of the compensation"; 404(a)(8)(D) and 401(c)(2)(A)(v): the compensation of an owner is what is left after the contribution. So 100 of contribution belong to 400 of
compensation and to 500 of earned income before it: a fifth, in whole dollars as in the example of Pub. 560. 415(c)(1)(A) and Notice 2025-67: at most $72,000 for 2026. The limit of $360,000 on compensation is left out here:
25 percent of it is $90,000, more than $72,000. -/
def Own.sepLimit (earnedIncome : Int) : Int := upTo (wholeDollars earnedIncome 5) 7200000
/-- IRC 404(h)(1)(C): "The excess of the amount contributed over the amount deductible". The same fifth and the same $72,000, but the money really paid, so nothing is rounded up: only whole cents are left. -/
def Own.sepExcess (contribution earnedIncome : Int) : Int := excess contribution (upTo (cutOff earnedIncome 5) 7200000)
/-- IRC 162(l)(1), (2)(A): the amount paid, but not more than earned income, which 401(c)(2)(A)(v) takes after the deduction for the plan. -/
def Own.healthInsurance (premiums earnedIncome plan : Int) : Int := upTo premiums (excess earnedIncome plan)
/-- 26 CFR 1.199A-3(b)(1)(vi): "the deductible portion of the tax on self-employment income", "the self-employed health insurance deduction" and "the deduction for contributions to qualified retirement
plans" belong to the business; Form 8995, line 4: "If zero or less, enter -0-". -/
def Own.businessIncome (profit halfOfTax plan health : Int) : Int := excess profit (halfOfTax + plan + health)

/-- IRC 3(a) and the Tax Table of 2026: below $100,000 the tax of a row is the tax on its middle. The rows are $0 to $5, $5 to $15, $15 to $25, then $25 wide up to $3,000, then $50 wide. "At least" the
first amount, "but less than" the second. -/
def Own.middleOfRow (taxableIncome : Int) : Int :=
  if taxableIncome < 500 then 250 else if taxableIncome < 1500 then 1000 else if taxableIncome < 2500 then 2000
  else if taxableIncome < 300000 then 2500 * cutOff taxableIncome 2500 + 1250
  else if taxableIncome < 10000000 then 5000 * cutOff taxableIncome 5000 + 2500
  else taxableIncome
/-- IRC 1(j)(2) with the brackets of Rev. Proc. 2025-32: the tax on the middle of the row, or from $100,000 on the exact income, in whole dollars. -/
def Own.incomeTax (taxableIncome status : Int) : Int := wholeDollars (FederalIncome.Own.schedule (Own.middleOfRow taxableIncome) status) 100000

/-- The example printed in the Tax Table: a joint return with $25,300 pays $2,543; a single person $2,791. -/
example : Own.incomeTax 2530000 1 = 254300 ∧ Own.incomeTax 2530000 0 = 279100 := by decide

theorem lineWhole_fixed : Fixes lineWhole Own.whole := by inputs a; law [Own.whole, wholeDollars]
theorem lineSeNet_fixed : Fixes lineSeNet Own.netEarnings := by
  inputs p; unfold Own.netEarnings wholeDollars; rw [halfUp_eq (by decide), Int.mul_comm 100]
  rw [round_scale (n := p * (100000 * 2 - (12400 + 2900))) (d := 100000 * 2 * 100) (n' := 9235 * p) (d' := 100 * 10000) (by decide) (by decide) (by omega)]
  split <;> split <;> omega
theorem lineSeHalf_fixed : Fixes lineSeHalf Own.halfOfTax := by inputs t; law [Own.halfOfTax, wholeDollars]
theorem lineAddMed_fixed : Fixes lineAddMed Own.additionalMedicare := by inputs e; law [Own.additionalMedicare, wholeDollars]
theorem lineTwenty_fixed : Fixes lineTwenty Own.twentyPercent := by inputs a; law [Own.twentyPercent, wholeDollars]
theorem lineQbiMin_fixed : Fixes lineQbiMin Own.leastDeduction := by inputs b; law [Own.leastDeduction]
theorem lineQbiSimple_fixed : Fixes lineQbiSimple Own.shortForm := by
  inputs i s keeping qbiThreshold; known FederalIncome.qbiThreshold_fixed; law [Own.shortForm]
theorem lineEic_fixed : Fixes lineEic Own.creditPossible := by inputs a e; law [Own.creditPossible]
theorem lineSepLimit_fixed : Fixes lineSepLimit Own.sepLimit := by inputs e; law [Own.sepLimit, wholeDollars]
theorem lineSepExcess_fixed : Fixes lineSepExcess Own.sepExcess := by inputs c e; law [Own.sepExcess, cutOff]
theorem lineHealth_fixed : Fixes lineHealth Own.healthInsurance := by inputs p e s; law [Own.healthInsurance]
theorem lineQbiIncome_fixed : Fixes lineQbiIncome Own.businessIncome := by inputs p h s x; law [Own.businessIncome]

theorem middle_eq (x : Int) (h : 0 ≤ x) : tableMiddle.run [x] = Own.middleOfRow x := by
  change (if 10000000 ≤ x then x else if 300000 ≤ x then x / 5000 * 5000 + 5000 / 2 else if 2500 ≤ x then x / 2500 * 2500 + 2500 / 2
    else if 1500 ≤ x then (1500 + 2500) / 2 else if 500 ≤ x then (500 + 1500) / 2 else 500 / 2) = _
  unfold Own.middleOfRow cutOff; repeat' split
  all_goals omega
theorem middle_nonneg (x : Int) (h : 0 ≤ x) : 0 ≤ Own.middleOfRow x := by
  unfold Own.middleOfRow cutOff; repeat' split
  all_goals omega
theorem schedule_nonneg (x s : Int) (h : 0 ≤ x) : 0 ≤ FederalIncome.Own.schedule x s := by
  rw [← FederalIncome.schedule_eq x s h]; exact (table_bounds x x s h (Int.le_refl x)).1
theorem lineTax_fixed : Fixes lineTax Own.incomeTax := fixes fun x hx _ s _ _ => by
  have e : lineTax.run [x, s] = halfUp.run [max 0 (tableSpec (tableMiddle.run [x]) s), 100000 * 100] * 100 := rfl
  show lineTax.run [x, s] = _
  rw [e, middle_eq x hx, FederalIncome.schedule_eq _ s (middle_nonneg x hx), halfUp_eq (by decide), Int.max_eq_right (schedule_nonneg _ s (middle_nonneg x hx)), Int.mul_comm]
  rfl

end Agreement.FederalReturn
