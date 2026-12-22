import TaxKernel.Common
/-! Conditions of the rules in `Florida/Sales.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
private def taxableSale : List Condition :=
  [fla "212" "The item or service is taxable in Florida and is not bought for resale or otherwise exempt" "s. 212.05(1)" "when sold at retail in this state",
   fla "212" "The surtax rate is that of the county of delivery; for a car or mobile home, of the buyer's county of registration" "s. 212.054(3)" "is delivered within the county.",
   fla "212" "The $5,000 limit is not used for prepaid calling cards or minutes, which bear surtax on the whole price" "s. 212.054(2)(b)1."
     "charges for prepaid calling arrangements, as defined in s. 212.05(1)(e)1.a., shall be subject to the surtax."]
def floridaSales : List (String × List Condition) := [("FloridaSalesTax", taxableSale), ("FloridaSalesTaxCountyPart", taxableSale)]
end TaxKernel.Scope
