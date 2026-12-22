import TaxKernel.Common
/-! Conditions for the rules in `MiamiDade/Combined.lean`, from the comparison with the blind lists. -/
namespace TaxKernel.Scope
open TaxKernel

private def sharedMiamiDadeCombined0 : Condition :=
  ⟨"Any items counted together were sold simultaneously to one buyer, with records supporting normal bulk sale or use as a working unit or part thereof.", "s. 212.054(2)(b), Fla. Stat.", "florida/statutes/txt/ch212.txt", "normally sold in bulk or are items that, when assembled, comprise a working unit or part of a working unit"⟩

private def sharedMiamiDadeCombined1 : Condition :=
  ⟨"Miami-Dade is the surtax county under the applicable delivery, registration residence, event or use rule. For services without delivery evidence, the buyer accepted the bill here.", "s. 212.054(3), Fla. Stat.", "florida/statutes/txt/ch212.txt", "the service, or the tangible personal property representing the service is delivered within the county"⟩

private def sharedMiamiDadeCombined2 : Condition :=
  ⟨"For tangible property rentals I entered one payment when due and selected the single-item limit for each qualifying item.", "Fla. Admin. Code 12A-15.004", "florida/rules/12A-15.004.txt", "first $5,000 of the lease or rental payment when the lease or rental payment is due"⟩

private def sharedMiamiDadeCombined3 : Condition :=
  ⟨"These purchases do not require monthly common carrier proration.", "s. 212.054(2)(b)4., Fla. Stat.", "florida/statutes/txt/ch212.txt", "ratio shall be applied each month to total purchases"⟩

def miamiDadeCombined : List (String × List Condition) :=
  [("MiamiDadeSalesTaxCountyPart",
    [sharedMiamiDadeCombined0,
     sharedMiamiDadeCombined1,
     sharedMiamiDadeCombined2,
     sharedMiamiDadeCombined3]),
   ("MiamiDadeSalesTax",
    [sharedMiamiDadeCombined0,
     sharedMiamiDadeCombined1,
     sharedMiamiDadeCombined2,
     sharedMiamiDadeCombined3]),
   ("MiamiDadeBoatTax",
    [⟨"The boat was delivered in Miami-Dade or, for a qualifying boat and trailer combination, both registration or title documents show the buyer lives here.", "Fla. Admin. Code 12A-15.0035(3)(a)", "florida/rules/12A-15.0035.txt", "collect surtax at the rate imposed by the county where the delivery occurs"⟩,
     ⟨"Any included trailer corresponds to this boat, qualifies as a motor vehicle and was sold simultaneously to the same buyer on the same invoice.", "s. 212.054(2)(b)1., Fla. Stat.", "florida/statutes/txt/ch212.txt", "must be taxed as a single item when sold to the same purchaser, at the same time, and included in the same invoice"⟩,
     ⟨"This is a taxable retail sale or an occasional sale of a boat requiring registration, licensing, title or documentation.", "s. 212.05(1)(a)1.b., Fla. Stat.", "florida/statutes/txt/ch212.txt", "Each occasional or isolated sale of an aircraft, boat, mobile home, or motor vehicle"⟩,
     ⟨"No nonresident dealer-sale exemption applies after checking buyer and management residence, Florida business use, removal or decal deadlines and records.", "s. 212.05(1)(a)2., Fla. Stat.", "florida/statutes/txt/ch212.txt", "This paragraph does not apply to the sale of a boat or aircraft by or through a registered dealer under this chapter to a purchaser who, at the time of taking delivery, is a nonresident of this state"⟩])]

end TaxKernel.Scope
