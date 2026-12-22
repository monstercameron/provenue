import Agreement.Florida.SalesMore
import Agreement.MiamiDade.Local
import TaxKernel.MiamiDade.Combined
/-! Sales taxes at the Miami-Dade rate: our own restatement in plain numbers. -/
namespace Agreement.MiamiDadeCombined
open TaxKernel TaxKernel.Florida TaxKernel.MiamiDade Spec

/-- What is collected and is not the state's 6 percent belongs to the county. -/
def Own.countyPart (price singleItem : Int) : Int := FloridaSales.Own.salesTax price 1000 singleItem - FloridaSales.Own.statePart price
/-- s. 212.05(5): state tax and the 1 percent surtax on the first $5,000, together at most $18,000. -/
def Own.boat (price : Int) : Int := upTo (FloridaSales.Own.salesTax price 1000 1) 1800000

theorem salesTaxCountyPart_fixed : Fixes salesTaxCountyPart Own.countyPart := by
  inputs p s keeping salesTaxHere salesTaxState; known MiamiDadeLocal.salesTaxHere_fixed FloridaSales.salesTaxState_fixed; rfl
theorem boatHere_fixed : Fixes boatHere Own.boat := by
  inputs p keeping boatTax; known FloridaSalesMore.boatTax_fixed; rfl

end Agreement.MiamiDadeCombined
