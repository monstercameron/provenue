import Agreement.Federal.Withholding
import Agreement.Federal.Payroll
import Agreement.Federal.Income
import Agreement.Florida.Corporate
import Agreement.Florida.Employment
import TaxKernel.Composite
/-! Results that combine several taxes: our own restatement, built from the restatements of the single taxes and never from the rules. -/
namespace Agreement.Composite
open TaxKernel TaxKernel.Federal TaxKernel.Composite Spec

/-- IRC 3102(a), 3402(a): the employer withholds income tax and the employee's share of Social Security, Medicare and Additional Medicare tax. Each is rounded on its own. Pay that is free of
income tax withholding only, such as contributions to a 401(k) plan (3402(a), 3401(a)(12); 3121(v)(1)(A)), still bears the other three. -/
def Own.withheld (wages periods status box otherIncome deductions credits extra ytdWages exempt beforeTax : Int) : Int :=
  FederalWithholding.Own.withholding (excess wages beforeTax) periods status box otherIncome deductions credits extra exempt
  + FederalPayroll.Own.socialSecurity wages ytdWages + FederalPayroll.Own.medicare wages + FederalPayroll.Own.additionalMedicare wages ytdWages
/-- What is left of the wages. An employer cannot withhold more than it pays. Pay in kind is taxed but does not reach the employee as money. -/
def Own.netPay (wages periods status box otherIncome deductions credits extra ytdWages exempt beforeTax notCash : Int) : Int :=
  excess (excess wages notCash) (Own.withheld wages periods status box otherIncome deductions credits extra ytdWages exempt beforeTax)
/-- IRC 3111(a), (b), 3301 and s. 443.131, Fla. Stat.: the four taxes that the employer pays itself. -/
def Own.employerTaxes (wages ytdWages futaCreditReduction reemploymentRate : Int) : Int :=
  FederalPayroll.Own.socialSecurity wages ytdWages + FederalPayroll.Own.medicare wages + FederalPayroll.Own.futa wages ytdWages futaCreditReduction
  + FloridaEmployment.Own.reemployment wages ytdWages reemploymentRate
/-- IRC 164(a)(3): the state tax is deductible, so the 21 percent of IRC 11(b) apply to what is left after it. s. 220.13(1)(a)1. adds it back for Florida: no circle.
The five facts for Florida are those of its own tax. A corporation that deducts taxes when it pays them may deduct the tax of this year later (choice 1), and deducts tax of other years now. -/
def Own.corporateFederal (income fraction exemptionOfOthers shortYearDays nonbusiness deductedLater otherYearsTax : Int) : Int :=
  let ofThisYear := if Yes deductedLater then 0 else FloridaCorporate.Own.corporateTax income fraction exemptionOfOthers shortYearDays nonbusiness
  FederalIncome.Own.corporate (income - ofThisYear - otherYearsTax)
def Own.corporateBoth (income fraction exemptionOfOthers shortYearDays nonbusiness deductedLater otherYearsTax : Int) : Int :=
  FloridaCorporate.Own.corporateTax income fraction exemptionOfOthers shortYearDays nonbusiness + Own.corporateFederal income fraction exemptionOfOthers shortYearDays nonbusiness deductedLater otherYearsTax
/-- IRC 1402(a)(12): net earnings are 92.35 percent of profit; (b)(2): nothing below $400. 1401(a): 12.4 percent, up to the base of $184,500 less wages; 1401(b)(1): 2.9 percent of
all. 26 CFR 301.6313-1: fractions of a cent are kept until the end. Amounts here are in 1/10,000 cent. -/
def Own.selfEmploymentTax (profit ssWages : Int) : Int :=
  let netEarnings := 9235 * profit
  if netEarnings < 400 * 100 * 10000 then 0
  else roundHalfUp (124 * upTo netEarnings (10000 * excess 18450000 ssWages) + 29 * netEarnings) (1000 * 10000)
/-- IRC 63(b), (c), 164(f)(1), 199A: income less "one-half of the taxes imposed by section 1401", less the standard deduction, less the business income deduction and the other deductions of 63(b). -/
def Own.ownerTaxable (income seTax qbiDeduction status spouseItemizes additions dependent earnedIncome otherDeductions : Int) : Int :=
  excess income (roundHalfUp seTax 2 + FederalIncome.Own.standardDeduction status spouseItemizes additions dependent earnedIncome + qbiDeduction + otherDeductions)
/-- 26 CFR 1.199A-3(b)(1)(vi): "the deductible portion of the tax on self-employment income under section 164(f)" reduces the business income; so do the owner's "self-employed health insurance"
and retirement deductions. 199A(c)(3)(B), (c)(4): capital gains, dividends and the like do not count, nor do tips deducted under 224. (c)(2): a loss of earlier years is taken off, and a negative result is
carried to the next year, so it is not cut at zero. -/
def Own.qbiIncome (profit seTax ownerDeductions notCounted earlierLoss : Int) : Int := profit - (roundHalfUp seTax 2 + ownerDeductions + notCounted + earlierLoss)
/-- s. 196.183(1), Fla. Stat.: "exemption from ad valorem taxation of up to $25,000 of assessed value". -/
def Own.tangibleTaxable (assessed : Int) : Int := excess assessed 2500000

theorem withheld_fixed : Fixes withheld Own.withheld := by
  inputs w p st bx o d c e y x b keeping federalWithholding ssEmployee medicareEmployee additionalMedicare
  known FederalWithholding.withholding_fixed FederalPayroll.ssEmployee_fixed FederalPayroll.medicareEmployee_fixed FederalPayroll.additionalMedicare_fixed; rw [← excess_eq]; rfl
theorem netPay_fixed : Fixes netPay Own.netPay := by
  inputs w p st bx o d c e y x b n keeping withheld
  known withheld_fixed
  unfold Own.netPay excess; omega
theorem employerTaxes_fixed : Fixes employerTaxes Own.employerTaxes := by
  inputs w y r q keeping ssEmployer medicareEmployer futa Florida.reemployment
  known FederalPayroll.ssEmployer_fixed FederalPayroll.medicareEmployer_fixed FederalPayroll.futa_fixed FloridaEmployment.reemployment_fixed; rfl
theorem corporateFederal_fixed : Fixes corporateFederal Own.corporateFederal := by
  inputs i a n d e l o keeping Florida.corporateTax
  known FloridaCorporate.corporateTax_fixed; each_choice l <;> law [Own.corporateFederal, FederalIncome.Own.corporate]
theorem corporateBoth_fixed : Fixes corporateBoth Own.corporateBoth := by
  inputs i a n d e l o keeping Florida.corporateTax corporateFederal
  known FloridaCorporate.corporateTax_fixed corporateFederal_fixed; rfl
theorem seTax_fixed : Fixes seTax Own.selfEmploymentTax := by inputs p w; law [Own.selfEmploymentTax]
theorem ownerTaxable_fixed : Fixes ownerTaxable Own.ownerTaxable := by
  inputs i s q st m a d e o keeping standardDeduction
  known FederalIncome.standardDeduction_fixed; law [Own.ownerTaxable]
theorem qbiIncome_fixed : Fixes qbiIncome Own.qbiIncome := by inputs p s o n l; law [Own.qbiIncome]
theorem tangibleTaxable_fixed : Fixes tangibleTaxable Own.tangibleTaxable := by inputs a; law [Own.tangibleTaxable]

end Agreement.Composite
