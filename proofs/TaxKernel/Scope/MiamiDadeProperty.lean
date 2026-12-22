import TaxKernel.Common
/-! Conditions for the rules in `MiamiDade/Property.lean`, from the comparison with the blind lists. -/
namespace TaxKernel.Scope
open TaxKernel

private def minimumBill : Condition :=
  ⟨"The bill meets any adopted minimum, or the parcel has an adverse possession claim.", "s. 197.212, Fla. Stat.", "florida/statutes/txt/ch197.txt", "any parcel for which the tax would amount to less than an amount up to $30. The minimum tax bill so established may not exceed an amount up to $30. This section does not apply to a parcel of property that is subject to an adverse possession claim pursuant to s. 95.18."⟩

def miamiDadeProperty : List (String × List Condition) :=
  [("PropertyLevy",
    [⟨"The property lies within this taxing authority’s boundaries.", "s. 192.001(9), Fla. Stat.", "florida/statutes/txt/ch192.txt", "against all appropriately located property"⟩]),
   ("PropertyTaxBill2025",
    [minimumBill]),
   ("PropertyTaxBill2026",
    [minimumBill])]

end TaxKernel.Scope
