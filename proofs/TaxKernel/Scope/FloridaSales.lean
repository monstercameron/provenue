import TaxKernel.Common
/-! Conditions of the rules in `Florida/Sales.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
private def taxableSale : List Condition :=
  [fla "212" "The buyer is the final customer and is not purchasing for resale" "s. 212.02(14)(a)" "for any purpose other than for resale",
   fla "212" "The sales ledger lists this transaction under Florida general-rate sales, outside the exempt sales column" "s. 212.05(1)(a)1.a."
     "At the rate of 6 percent of the sales price of each item or article of tangible personal property when sold at retail in this state",
   fla "212" "For ordinary goods, the county on the delivery receipt is the county used in the Florida DR-15DSS rate table for the sale date" "s. 212.054(3)" "is delivered within the county.",
   ⟨"For a vehicle or mobile home, the county used in DR-15DSS comes from the buyer’s home address on the title or registration", "F.A.C. 12A-15.0035(5)(a)", "florida/rules/12A-15.0035.txt",
     "the residence address of the purchaser identified on the registration or title document for the mobile home or vehicle"⟩,
   whenInput "singleItem" [1] <| fla "212" "The invoice contains no prepaid calling cards or minutes" "s. 212.054(2)(b)1."
     "However, charges for prepaid calling arrangements, as defined in s. 212.05(1)(e)1.a., shall be subject to the surtax.",
   whenInput "singleItem" [1] <| fla "212" "The invoice shows one physical item or goods normally sold together in bulk or as a working unit" "s. 212.054(2)(b)1."
     "normally sold in bulk or are items that, when assembled, comprise a working unit or part of a working unit"]
def floridaSales : List (String × List Condition) := [("FloridaSalesTax", taxableSale), ("FloridaSalesTaxCountyPart", taxableSale)]
end TaxKernel.Scope
