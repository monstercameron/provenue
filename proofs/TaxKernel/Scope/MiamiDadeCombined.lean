import TaxKernel.Scope.FloridaSalesMore
/-! Conditions for the rules in `MiamiDade/Combined.lean`, from the comparison with the blind lists. -/
namespace TaxKernel.Scope
open TaxKernel

private def bulkSale : Condition :=
  ⟨"Any items counted together were sold simultaneously to one buyer, with records supporting normal bulk sale or use as a working unit or part thereof.", "s. 212.054(2)(b), Fla. Stat.", "florida/statutes/txt/ch212.txt", "normally sold in bulk or are items that, when assembled, comprise a working unit or part of a working unit"⟩

private def surtaxCounty : Condition :=
  ⟨"The delivery receipt or service record shows Miami-Dade, or for a vehicle the buyer’s home address on title or registration is in Miami-Dade.", "s. 212.054(3), Fla. Stat.", "florida/statutes/txt/ch212.txt", "the service, or the tangible personal property representing the service is delivered within the county"⟩

private def leasePayment : Condition :=
  ⟨"For tangible property rentals I entered one payment when due for one item of property.", "Fla. Admin. Code 12A-15.004", "florida/rules/12A-15.004.txt", "first $5,000 of the lease or rental payment when the lease or rental payment is due"⟩

private def carrierProration : Condition :=
  ⟨"The buyer is not claiming a mileage share for interstate vessel, rail or motor carrier purchases.", "s. 212.054(2)(b)4., Fla. Stat.", "florida/statutes/txt/ch212.txt", "ratio shall be applied each month to total purchases"⟩

def miamiDadeCombined : List (String × List Condition) :=
  [("MiamiDadeSalesTaxCountyPart",
    [whenInput "singleItem" [1] bulkSale,
     whenInput "singleItem" [1] <| ⟨"The invoice includes no prepaid calling cards or minutes", "Fla. Stat. § 212.054(2)(b)1.", "florida/statutes/txt/ch212.txt", "However, charges for prepaid calling arrangements, as defined in s. 212.05(1)(e)1.a., shall be subject to the surtax."⟩,
     surtaxCounty,
     leasePayment,
     carrierProration]),
   ("MiamiDadeSalesTax",
    [whenInput "singleItem" [1] bulkSale,
     whenInput "singleItem" [1] <| ⟨"The invoice includes no prepaid calling cards or minutes", "Fla. Stat. § 212.054(2)(b)1.", "florida/statutes/txt/ch212.txt", "However, charges for prepaid calling arrangements, as defined in s. 212.05(1)(e)1.a., shall be subject to the surtax."⟩,
     surtaxCounty,
     leasePayment,
     carrierProration]),
   ("MiamiDadeBoatTax",
    [fullVesselPrice,
     ⟨"A registered boat dealer is selling the boat, not a private owner or an owner bringing in a boat for use", "F.A.C. 12A-15.0035(4)", "florida/rules/12A-15.0035.txt", "(a)1. A registered aircraft or boat dealer who makes a sale of an aircraft or boat is required to collect surtax when the aircraft or boat is delivered to a location within a surtax county. The dealer is required to collect surtax at the rate imposed by the county where the delivery occurs. When the aircraft or boat is delivered within a county not imposing a surtax, the selling dealer is not required to collect surtax."⟩,
     ⟨"For the boat alone, delivery on the dealer invoice is in Miami-Dade", "F.A.C. 12A-15.0035(4)(a)1", "florida/rules/12A-15.0035.txt", "(a)1. A registered aircraft or boat dealer who makes a sale of an aircraft or boat is required to collect surtax when the aircraft or boat is delivered to a location within a surtax county. The dealer is required to collect surtax at the rate imposed by the county where the delivery occurs. When the aircraft or boat is delivered within a county not imposing a surtax, the selling dealer is not required to collect surtax."⟩,
     ⟨"Any included trailer is the matching motor vehicle trailer sold to the same buyer at the same time on one invoice", "F.A.C. 12A-15.0035(4)(a)2", "florida/rules/12A-15.0035.txt", "2. The sale of a boat and the corresponding boat trailer identified as a motor vehicle, as defined in Section 320.01(1), F.S., to the same purchaser, at the same time, and included in the same invoice, is deemed to occur in the county where the purchaser resides, as identified on the registration or title documents for the boat and the boat trailer. The dealer is required to collect surtax at the rate imposed by the county where the residence address of the purchaser is located."⟩,
     ⟨"For a boat with that trailer, both title or registration documents show the buyer lives in Miami-Dade", "F.A.C. 12A-15.0035(4)(a)2", "florida/rules/12A-15.0035.txt", "2. The sale of a boat and the corresponding boat trailer identified as a motor vehicle, as defined in Section 320.01(1), F.S., to the same purchaser, at the same time, and included in the same invoice, is deemed to occur in the county where the purchaser resides, as identified on the registration or title documents for the boat and the boat trailer. The dealer is required to collect surtax at the rate imposed by the county where the residence address of the purchaser is located."⟩,
     ⟨"The buyer lives in Florida or is keeping the boat in Florida without claiming nonresident removal on the dealer affidavit", "Fla. Stat. § 212.05(1)(a)2.", "florida/statutes/txt/ch212.txt", "This paragraph does not apply to the sale of a boat or aircraft by or through a registered dealer under this chapter to a purchaser who, at the time of taking delivery, is a nonresident of this state"⟩,
     ⟨"The buyer is not buying for resale", "Fla. Stat. § 212.02(14)", "florida/statutes/txt/ch212.txt", "for any purpose other than for resale"⟩])]

end TaxKernel.Scope
