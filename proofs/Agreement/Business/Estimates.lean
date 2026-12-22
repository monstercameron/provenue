import Agreement.Basic
import TaxKernel.Business.Estimates
/-! Installments of estimated tax that rest on last year's return: our own restatement in plain numbers. -/
namespace Agreement.BusinessEstimates
open TaxKernel TaxKernel.Business Spec

/-- IRC 6655(c)(1), (d)(1)(A): each of the 4 installments is "25 percent of the required annual payment"; (B)(ii): "100 percent of the tax shown on the return of the corporation for the preceding taxable year". Rounded up, so that no
installment is short. -/
def Own.federalFromLastYear (priorTax : Int) : Int := roundUp (25 * priorTax) 100
/-- s. 220.33(1): four equal installments. s. 220.34(2)(d)1.: last year's income at this year's rate. "Equal" is met to the cent: the installments up to number `k` add up to `k` quarters, rounded up. -/
def Own.floridaFromLastYear (priorTax number : Int) : Int := roundUp (number * priorTax) 4 - roundUp ((number - 1) * priorTax) 4

theorem safeInstallment_fixed : Fixes safeInstallment Own.federalFromLastYear := by inputs p; law [Own.federalFromLastYear]
theorem floridaSafeInstallment_fixed : Fixes floridaSafeInstallment Own.floridaFromLastYear := by inputs p n; each_choice n <;> law [Own.floridaFromLastYear]

end Agreement.BusinessEstimates
