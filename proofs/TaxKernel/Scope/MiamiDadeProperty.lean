import TaxKernel.Common
/-! Conditions for the rules in `MiamiDade/Property.lean`, from the comparison with the blind lists. -/
namespace TaxKernel.Scope
open TaxKernel

private def sharedMiamiDadeProperty0 : Condition :=
  ⟨"No county minimum suppresses this bill, including where an adverse possession claim prevents suppression.", "s. 197.212, Fla. Stat.", "florida/statutes/txt/ch197.txt", "any parcel for which the tax would amount to less than an amount up to $30"⟩

def miamiDadeProperty : List (String × List Condition) :=
  [("PropertyLevy",
    [⟨"The property lies within this taxing authority’s boundaries.", "s. 192.001(9), Fla. Stat.", "florida/statutes/txt/ch192.txt", "against all appropriately located property"⟩]),
   ("PropertyTaxBill2025",
    [sharedMiamiDadeProperty0]),
   ("PropertyTaxBill2026",
    [sharedMiamiDadeProperty0])]

end TaxKernel.Scope
