import Agreement.Federal.Withholding
import Agreement.Federal.Payroll
import Agreement.Federal.Income
import Agreement.Florida.Corporate
import Agreement.Florida.Employment
import TaxKernel.Composite
/-! Results that combine several taxes: our own restatement, built from the restatements of the single taxes and never from the rules. -/
namespace Agreement.Composite
open TaxKernel TaxKernel.Federal TaxKernel.Composite Spec

/-- IRC 3102(a), 3402(a): the employer withholds income tax and the employee's share of Social Security, Medicare and Additional Medicare tax. Each is rounded on its own. -/
def Own.withheld (wages periods status box otherIncome deductions credits extra ytdWages : Int) : Int :=
  FederalWithholding.Own.withholding wages periods status box otherIncome deductions credits extra
  + FederalPayroll.Own.socialSecurity wages ytdWages + FederalPayroll.Own.medicare wages + FederalPayroll.Own.additionalMedicare wages ytdWages
/-- What is left of the wages. An employer cannot withhold more than it pays. -/
def Own.netPay (wages periods status box otherIncome deductions credits extra ytdWages : Int) : Int :=
  excess wages (Own.withheld wages periods status box otherIncome deductions credits extra ytdWages)
/-- IRC 3111(a), (b), 3301 and s. 443.131, Fla. Stat.: the four taxes that the employer pays itself. -/
def Own.employerTaxes (wages ytdWages futaCreditReduction reemploymentRate : Int) : Int :=
  FederalPayroll.Own.socialSecurity wages ytdWages + FederalPayroll.Own.medicare wages + FederalPayroll.Own.futa wages ytdWages futaCreditReduction
  + FloridaEmployment.Own.reemployment wages ytdWages reemploymentRate
/-- IRC 164(a)(3): the state tax is deductible, so the 21 percent of IRC 11(b) apply to what is left after it. s. 220.13(1)(a)1. adds it back for Florida: no circle.
A full year, no group, no nonbusiness income. -/
def Own.corporateFederal (income fraction : Int) : Int := FederalIncome.Own.corporate (income - FloridaCorporate.Own.corporateTax income fraction 0 0 0)
def Own.corporateBoth (income fraction : Int) : Int := FloridaCorporate.Own.corporateTax income fraction 0 0 0 + Own.corporateFederal income fraction
/-- IRC 1402(a)(12): net earnings are 92.35 percent of profit; (b)(2): nothing below $400. 1401(a): 12.4 percent, up to the base of $184,500 less wages; 1401(b)(1): 2.9 percent of
all. 26 CFR 301.6313-1: fractions of a cent are kept until the end. Amounts here are in 1/10,000 cent. -/
def Own.selfEmploymentTax (profit ssWages : Int) : Int :=
  let netEarnings := 9235 * profit
  if netEarnings < 400 * 100 * 10000 then 0
  else roundHalfUp (124 * upTo netEarnings (10000 * excess 18450000 ssWages) + 29 * netEarnings) (1000 * 10000)
/-- IRC 63(b), (c), 164(f)(1), 199A: income less "one-half of the taxes imposed by section 1401", less the standard deduction, less the business income deduction. -/
def Own.ownerTaxable (income seTax qbiDeduction status : Int) : Int :=
  excess income (roundHalfUp seTax 2 + FederalIncome.Own.standardDeduction status + qbiDeduction)
/-- 26 CFR 1.199A-3(b)(1)(vi): "the deductible portion of the tax on self-employment income under section 164(f)" reduces the business income. Not below zero. -/
def Own.qbiIncome (profit seTax : Int) : Int := excess profit (roundHalfUp seTax 2)
/-- s. 196.183(1), Fla. Stat.: "exemption from ad valorem taxation of up to $25,000 of assessed value". -/
def Own.tangibleTaxable (assessed : Int) : Int := excess assessed 2500000

theorem withheld_fixed : Fixes withheld Own.withheld := by
  inputs w p st bx o d c e y keeping federalWithholding ssEmployee medicareEmployee additionalMedicare
  known FederalWithholding.withholding_fixed FederalPayroll.ssEmployee_fixed FederalPayroll.medicareEmployee_fixed FederalPayroll.additionalMedicare_fixed; rfl
theorem netPay_fixed : Fixes netPay Own.netPay := by
  inputs w p st bx o d c e y keeping withheld
  known withheld_fixed
  unfold Own.netPay excess; omega
theorem employerTaxes_fixed : Fixes employerTaxes Own.employerTaxes := by
  inputs w y r q keeping ssEmployer medicareEmployer futa Florida.reemployment
  known FederalPayroll.ssEmployer_fixed FederalPayroll.medicareEmployer_fixed FederalPayroll.futa_fixed FloridaEmployment.reemployment_fixed; rfl
theorem corporateFederal_fixed : Fixes corporateFederal Own.corporateFederal := by
  inputs i a keeping Florida.corporateTax
  known FloridaCorporate.corporateTax_fixed; law [Own.corporateFederal, FederalIncome.Own.corporate]
theorem corporateBoth_fixed : Fixes corporateBoth Own.corporateBoth := by
  inputs i a keeping Florida.corporateTax corporateFederal
  known FloridaCorporate.corporateTax_fixed corporateFederal_fixed; rfl
theorem seTax_fixed : Fixes seTax Own.selfEmploymentTax := by inputs p w; law [Own.selfEmploymentTax]
theorem ownerTaxable_fixed : Fixes ownerTaxable Own.ownerTaxable := by inputs i s q st; law [Own.ownerTaxable, FederalIncome.Own.standardDeduction]
theorem qbiIncome_fixed : Fixes qbiIncome Own.qbiIncome := by inputs p s; law [Own.qbiIncome]
theorem tangibleTaxable_fixed : Fixes tangibleTaxable Own.tangibleTaxable := by inputs a; law [Own.tangibleTaxable]

end Agreement.Composite
