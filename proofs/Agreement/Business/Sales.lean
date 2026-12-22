import Agreement.MiamiDade.Local
import Agreement.MiamiDade.Combined
import TaxKernel.Business.Sales
/-! A whole sale, with several items and restaurants of any age: our own restatement in plain numbers. -/
namespace Agreement.BusinessSales
open TaxKernel TaxKernel.Florida TaxKernel.MiamiDade TaxKernel.Business Spec

/-- s. 212.0306(1)(b): 1 percent. (2)(b): not from "any veterans' organization". (2)(d): not in a city with a resort tax (places 1 to 3). (2)(a)1.: a place that was open last year (0) is exempt with "gross annual
revenues of $400,000 or less in the previous calendar year". 3.: a new one collects "for 45 days commencing with its first day of business" (1); after that (2) it "may cease" if the revenue of these days, divided by 45 and
multiplied by 365, is $400,000 or less. Both sides are multiplied by 45, so nothing is rounded. -/
def Own.homelessOnSale (sales opened lastYearRevenue first45Days veterans place : Int) : Int :=
  if Yes veterans ∨ place ≠ 0 then 0
  else if opened = 0 ∧ lastYearRevenue ≤ 40000000 then 0
  else if opened = 2 ∧ 365 * first45Days ≤ 45 * 40000000 then 0
  else MiamiDadeLocal.percent sales 1

/-- s. 212.054(2)(b)1.: "The sales amount above $5,000 on any item of tangible personal property shall not be subject to the surtax." -/
def Own.surtaxedPart (price : Int) : Int := upTo price 500000
/-- s. 212.05(1)(a)1.a.: 6 percent of everything on the invoice; ss. 212.054, 212.055: 1 percent of the part that the surtax reaches, which is never more than everything. One rounding, that of s. 212.12(10)(a). -/
def Own.invoice (price surtaxed : Int) : Int := FloridaSales.Own.roundTax (6000 * price + 1000 * upTo surtaxed price)
/-- What is collected and is not the state's 6 percent belongs to the county. -/
def Own.invoiceCountyPart (price surtaxed : Int) : Int := Own.invoice price surtaxed - FloridaSales.Own.statePart price

theorem homelessSale_fixed : Fixes homelessSale Own.homelessOnSale := by
  inputs s o l f k p
  rw [MiamiDadeLocal.percent_of s 1000 1 rfl]
  unfold Own.homelessOnSale
  each_choice k <;> each_choice o <;> each_choice p <;> settle <;> (repeat' split) <;> omega
theorem surtaxedPart_fixed : Fixes surtaxedPart Own.surtaxedPart := by inputs p; law [Own.surtaxedPart]
theorem invoiceTax_fixed : Fixes invoiceTax Own.invoice := by
  inputs p t; rw [Own.invoice, FloridaSales.roundTax_eq, upTo_eq, Int.mul_comm 6000, Int.mul_comm 1000]
theorem invoiceCountyPart_fixed : Fixes invoiceCountyPart Own.invoiceCountyPart := by
  inputs p t keeping invoiceTax salesTaxState; known invoiceTax_fixed FloridaSales.salesTaxState_fixed; rfl

end Agreement.BusinessSales
