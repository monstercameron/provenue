import Agreement.Basic
import TaxKernel.Florida.Sales
/-! Florida sales tax: our own restatement of ss. 212.05, 212.054 and 212.12, Fla. Stat. (2026), in plain numbers. -/
namespace Agreement.FloridaSales
open TaxKernel TaxKernel.Florida Spec

/-- s. 212.12(10)(a): "The computation of the tax must be carried to the third decimal place", and "rounds up to the next cent whenever the third decimal place is greater than
four". `n` is the tax in parts of 100,000 of a cent; the third decimal of a dollar is a tenth of a cent. -/
def Own.roundTax (n : Int) : Int :=
  let tenths := cutOff n 10000
  if tenths % 10 > 4 then cutOff tenths 10 + 1 else cutOff tenths 10

/-- s. 212.054(2)(b)1.: "The sales amount above $5,000 on any item of tangible personal property shall not be subject to the surtax." -/
def Own.surtaxBase (price singleItem : Int) : Int := if Yes singleItem then upTo price 500000 else price

/-- s. 212.05(1)(a)1.a.: "At the rate of 6 percent of the sales price", plus the county surtax; one rounding for the sale. -/
def Own.salesTax (price surtaxRate singleItem : Int) : Int := Own.roundTax (6000 * price + surtaxRate * Own.surtaxBase price singleItem)

def Own.statePart (price : Int) : Int := Own.roundTax (6000 * price)

/-- What is collected and is not the state's belongs to the county. -/
def Own.countyPart (price surtaxRate singleItem : Int) : Int := Own.salesTax price surtaxRate singleItem - Own.statePart price

/-- s. 212.12(1)(a): "2.5 percent of the amount of the tax due"; "an allowance is not allowed for all amounts in excess of $1,200". -/
def Own.allowance (taxDue : Int) : Int := if taxDue > 120000 then 3000 else percentOf taxDue 2500

/-- The rounding of the statute is ordinary half-up rounding. -/
theorem roundTax_eq (n : Int) : Own.roundTax n = halfUp.run [n, 100000] := by
  rw [halfUp_eq (by decide)]; unfold Own.roundTax cutOff roundHalfUp; dsimp only; omega

theorem salesTax_eq (p r s : Int) : salesTax.run [p, r, s] = Own.salesTax p r s := by
  rw [Own.salesTax, roundTax_eq, salesTax_eval, Int.mul_comm p, Int.mul_comm _ r]
  unfold Own.surtaxBase upTo
  rw [show (if s = 1 then min p 500000 else p) = if s = 1 then (if p ≤ 500000 then p else 500000) else p by split <;> omega]

theorem salesTax_fixed : Fixes salesTax Own.salesTax := fixes fun p _ _ r _ _ s _ _ => salesTax_eq p r s
theorem salesTaxState_fixed : Fixes salesTaxState Own.statePart := by
  inputs p; rw [Own.statePart, roundTax_eq, Int.mul_comm]
theorem salesTaxCounty_fixed : Fixes salesTaxCounty Own.countyPart := by
  inputs p r s keeping salesTax salesTaxState
  rw [Own.countyPart, salesTax_eq, Own.statePart, roundTax_eq, Int.mul_comm 6000]; rfl
theorem collectionAllowance_fixed : Fixes collectionAllowance Own.allowance := by
  inputs t; law [Own.allowance]

end Agreement.FloridaSales
