import Agreement.Basic
import TaxKernel.Federal.Payroll
/-! Federal payroll taxes: our own restatement of IRC 1401, 1402, 3101 to 3111, 3301, 3302, 3402(g) and 3406, in plain numbers for 2026. -/
namespace Agreement.FederalPayroll
open TaxKernel TaxKernel.Federal Spec

/-- The part of this payment that falls under a yearly limit: what it adds to the first `limit` of the year. -/
def Own.under (limit payment before : Int) : Int := upTo (before + payment) limit - upTo before limit
/-- The part of this payment that falls above a yearly limit. -/
def Own.over (limit payment before : Int) : Int := excess (before + payment) limit - excess before limit

/-- IRC 3101(a): "6.2 percent of the wages"; 3121(a)(1) with the 2026 base: "The OASDI contribution and benefit base is $184,500". -/
def Own.socialSecurity (wages ytdWages : Int) : Int := percentOf (Own.under 18450000 wages ytdWages) 6200
/-- IRC 3101(b)(1) and 3111(b): "1.45 percent of the wages", without limit. -/
def Own.medicare (wages : Int) : Int := percentOf wages 1450
/-- IRC 3101(b)(2), 3102(f)(1): "0.9 percent of wages", withheld "to the extent to which the taxpayer receives wages from the employer in excess of $200,000". -/
def Own.additionalMedicare (wages ytdWages : Int) : Int := percentOf (Own.over 20000000 wages ytdWages) 900
/-- IRC 3301: "6 percent of the total wages", counted up to $7,000 per employee and year (3306(b)(1)); less the credit of 5.4 percent (3302(b)), which is itself reduced for a
credit reduction state (3302(c)(2)). -/
def Own.futa (wages ytdWages creditReduction : Int) : Int :=
  let credit := 5400 - creditReduction
  percentOf (Own.under 700000 wages ytdWages) (6000 - credit)
/-- 26 CFR 31.3402(g)-1(a)(2), (7): "a flat 22%" on supplemental wages; when they exceed $1 million in the year, "the excess is subject to withholding at 37%", also for an employee who claims
to be exempt. An employer may treat the whole payment that passes $1 million as excess. The flat 22% is for employees from whose regular wages income tax is withheld, so not for an exempt one. -/
def Own.supplemental (payment ytdSupplemental exempt highRateOnAll : Int) : Int :=
  let excessPart := Own.over 100000000 payment ytdSupplemental
  let lowPercent := if Yes highRateOnAll ∧ excessPart > 0 then 37 else if Yes exempt then 0 else 22
  roundHalfUp (lowPercent * Own.under 100000000 payment ytdSupplemental + 37 * excessPart) 100
/-- IRC 3406(a)(1): "The backup withholding rate remains 24%". -/
def Own.backup (payment : Int) : Int := roundHalfUp (24 * payment) 100

/-- IRC 1402(a)(12): profit less profit times "one-half of the sum of the rates imposed by" 1401(a) and (b), 12.4 and 2.9 percent; so 92.35 percent. In 1/100 of a percent of a cent.
1402(b)(2): no self-employment income "if such net earnings for the taxable year are less than $400". The comparison is made before rounding. -/
def Own.netEarnings (profit : Int) : Int :=
  let exact := 9235 * profit
  if exact < 40000 * 10000 then 0 else roundHalfUp exact 10000
/-- IRC 1401(a): "12.4 percent"; 1402(b)(1): net earnings count only up to the base "minus the amount of the wages paid"; (b)(2): not at all if they "are less than $400". -/
def Own.seSocialSecurity (netEarnings ssWages : Int) : Int := if netEarnings < 400 * 100 then 0 else percentOf (Own.under 18450000 netEarnings ssWages) 12400
/-- IRC 1401(b)(1): "2.9 percent", with the same limit of $400. -/
def Own.seMedicare (netEarnings : Int) : Int := if netEarnings < 400 * 100 then 0 else percentOf netEarnings 2900

theorem ssEmployee_fixed : Fixes ssEmployee Own.socialSecurity := by inputs w y; law [Own.socialSecurity, Own.under]
theorem ssEmployer_fixed : Fixes ssEmployer Own.socialSecurity := by inputs w y; law [Own.socialSecurity, Own.under]
theorem medicareEmployee_fixed : Fixes medicareEmployee Own.medicare := by inputs w; law [Own.medicare]
theorem medicareEmployer_fixed : Fixes medicareEmployer Own.medicare := by inputs w; law [Own.medicare]
theorem additionalMedicare_fixed : Fixes additionalMedicare Own.additionalMedicare := by inputs w y; law [Own.additionalMedicare, Own.over]
theorem futa_fixed : Fixes futa Own.futa := fixes fun w hw _ y _ _ r _ _ => by
  rw [Own.futa, show Own.under 700000 w y = below 700000 (y + w) - below 700000 y by unfold Own.under upTo below; omega]
  exact near (futa_correct w y r hw)
theorem supplemental_fixed : Fixes supplemental Own.supplemental := by
  inputs p y e h; each_choice e <;> each_choice h <;> law [Own.supplemental, Own.under, Own.over]
theorem backup_fixed : Fixes backup Own.backup := by inputs p; law [Own.backup]
theorem seNet_fixed : Fixes seNet Own.netEarnings := by inputs p; law [Own.netEarnings]
theorem seSs_fixed : Fixes seSs Own.seSocialSecurity := by inputs n w; law [Own.seSocialSecurity, Own.under]
theorem seMed_fixed : Fixes seMed Own.seMedicare := by inputs n; law [Own.seMedicare]

end Agreement.FederalPayroll
