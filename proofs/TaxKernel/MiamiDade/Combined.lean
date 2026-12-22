import TaxKernel.MiamiDade.Local
import TaxKernel.MiamiDade.Property
import TaxKernel.Florida.SalesMore
import TaxKernel.Florida.Filing
/-!
# Miami-Dade results that need both state and county rules

The state collects the county's sales surtax on its own return, but the money is the county's. These rules split the tax without losing a cent.
-/
namespace TaxKernel.MiamiDade
open TaxKernel

/-- What the customer paid less the state's part. -/
def salesTaxCountyPart : Rule :=
  { salesTaxHere with
    fn := "MiamiDadeSalesTaxCountyPart", title := "County part of the sales tax in Miami-Dade"
    doc := "the county's 1% surtax in the tax on one sale: tax collected less the state's 6% part. On a single item of tangible property, or items sold in bulk or as one working unit, it stops at $5,000 of the price."
    body := salesTaxHere.app [v 0, v 1] - Florida.salesTaxState.app [v 0] }

def boatHere : Rule :=
  { fn := "MiamiDadeBoatTax", title := "Sales tax on a boat in Miami-Dade", jur := "miami-dade", cat := "sales", records := ["fl-sales-boats", "mdc-discretionary-sales-surtax"]
    cite := Florida.boatTax.cite
    doc := "state sales tax and the county's 1% surtax on one boat sold in Miami-Dade. The surtax stops at $5,000 of the price and the whole tax at $18,000."
    inputs := [amt "price" "Price of the boat, with a trailer on the same invoice"], body := Florida.boatTax.app [v 0, salesSurtax, 0] }

/-- **The state's part and the county's part add up to the tax on the receipt, and the county's part is never negative.**
Law: ss. 212.05(1)(a), 212.054, 212.12(10), Fla. Stat.: one rounding for the whole tax.
Says: for every price, state part + county part = tax collected; the county part is within half a cent of 1% of the price (at most $50 for a single item), plus the half cent of the state part.
Why: rounding the two parts separately can differ from the tax on the receipt by a cent, and the difference would sit in the books unexplained. -/
theorem salesTax_split (p s : Int) (hp : 0 ≤ p) :
    Florida.salesTaxState.run [p] + salesTaxCountyPart.run [p, s] = salesTaxHere.run [p, s] ∧ 0 ≤ salesTaxCountyPart.run [p, s] ∧
    100 * salesTaxCountyPart.run [p, s] ≤ (if s = 1 then min p 500000 else p) + 100 := by
  have a : salesTaxCountyPart.run [p, s] = salesTaxHere.run [p, s] - Florida.salesTaxState.run [p] := rfl
  have b : salesTaxHere.run [p, s] = (p * 6000 + (if s = 1 then min p 500000 else p) * 1000 + 100000 / 2) / 100000 := rfl
  have c : Florida.salesTaxState.run [p] = (p * 6000 + 100000 / 2) / 100000 := rfl
  rw [a, b, c]; split <;> omega

/-- **A boat in Miami-Dade reaches the $18,000 limit at $299,166.59.**
Law: ss. 212.05(5), 212.054(2)(b)1., Fla. Stat.
Says: the tax is the smaller of $18,000 and the ordinary tax on one item, and it is $18,000 exactly from a price of $299,166.59.
Why: sellers often quote $300,000, which is the point for the state's 6% alone. -/
theorem boatHere_limit (p : Int) (hp : 0 ≤ p) :
    boatHere.run [p] = min (salesTaxHere.run [p, 1]) 1800000 ∧ (boatHere.run [p] = 1800000 ↔ 29916659 ≤ p) := by
  have b : salesTaxHere.run [p, 1] = (p * 6000 + min p 500000 * 1000 + 100000 / 2) / 100000 := rfl
  have a : boatHere.run [p] = min (salesTaxHere.run [p, 1]) 1800000 := rfl
  rw [a, b]; omega

/-- **The state's and the county's description of a property levy are the same function.**
Law: s. 192.001(6), (10), Fla. Stat.
Says: `FloridaPropertyLevy` and `PropertyLevy` give the same tax for every value and millage.
Why: two authors wrote this rule separately, one from the state statutes and one from the county's chart. The theorem shows that they read the law alike. -/
theorem levies_agree (x m : Int) : Florida.levy.run [x, m] = levy.run [x, m] := rfl

def combinedRules : List Rule := [salesTaxCountyPart, boatHere]
end TaxKernel.MiamiDade
