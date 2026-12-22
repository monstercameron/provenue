import TaxKernel.Common
/-! Conditions for the rules in `MiamiDade/BusinessTax.lean`, from the comparison with the blind lists. -/
namespace TaxKernel.Scope
open TaxKernel

private def sharedMiamiDadeBusinessTax0 : Condition :=
  ⟨"The county confirms that the 2012 schedule still applies and includes the additional 50% levy.", "Miami-Dade, Beacon Council report on local business taxes", "miami-dade/pubs/beacon-council-eight-percent.txt", "All applicants for new or renewed LBT pay an additional amount of tax equal to 50 percent"⟩

private def sharedMiamiDadeBusinessTax1 : Condition :=
  ⟨"This is not an exempt nonprofit religious, charitable or educational institution.", "Miami-Dade, Beacon Council report on local business taxes", "miami-dade/pubs/beacon-council-eight-percent.txt", "do not include nonprofit religious, nonprofit charitable, or nonprofit educational institutions"⟩

private def sharedMiamiDadeBusinessTax2 : Condition :=
  ⟨"No documented veteran, spouse, public assistance or low-income exemption applies to me or through a majority owner of a business with fewer than 100 employees.", "s. 205.055, Fla. Stat.", "florida/statutes/txt/ch205.txt", "owns a majority interest in a business with fewer than 100 employees, the business is exempt"⟩

def miamiDadeBusinessTax : List (String × List Condition) :=
  [("LocalBusinessTax",
    [sharedMiamiDadeBusinessTax0,
     sharedMiamiDadeBusinessTax1,
     sharedMiamiDadeBusinessTax2,
     ⟨"This receipt covers one business classification at one Miami-Dade location.", "Miami-Dade, Strive305 Business Guide (2024)", "miami-dade/pubs/strive305-business-guide-2024.txt", "each place of business, and each separate local business tax classification"⟩,
     ⟨"This is not exempt temporary work by a state-regulated business that has paid tax at its permanent location.", "s. 205.065, Fla. Stat.", "florida/statutes/txt/ch205.txt", "performing work or services on a temporary or transitory basis"⟩,
     ⟨"I have excluded vehicles delivering goods from a business that already paid the tax.", "s. 205.063, Fla. Stat.", "florida/statutes/txt/ch205.txt", "Vehicles used by any person receipted under this chapter for the sale and delivery of tangible personal property at wholesale or retail from his or her place of business on which a business tax is paid may not be construed to be separate places of business"⟩]),
   ("LocalBusinessTaxEatingPlace",
    [sharedMiamiDadeBusinessTax0,
     sharedMiamiDadeBusinessTax1,
     sharedMiamiDadeBusinessTax2,
     ⟨"The county classifies this location as an eating establishment.", "Miami-Dade, local business tax schedule (2012)", "miami-dade/pubs/citt-reo-2012-lbt-fees.txt", "Eating Establishment"⟩]),
   ("LocalBusinessTaxParking",
    [sharedMiamiDadeBusinessTax0,
     sharedMiamiDadeBusinessTax1,
     sharedMiamiDadeBusinessTax2,
     ⟨"The county classifies this location as a parking facility.", "Miami-Dade, local business tax schedule (2012)", "miami-dade/pubs/citt-reo-2012-lbt-fees.txt", "Parking Facility"⟩]),
   ("LocalBusinessTaxOfficeSpace",
    [sharedMiamiDadeBusinessTax0,
     sharedMiamiDadeBusinessTax1,
     sharedMiamiDadeBusinessTax2,
     ⟨"The county classifies this location as commercial, industrial or office space.", "Miami-Dade, local business tax schedule (2012)", "miami-dade/pubs/citt-reo-2012-lbt-fees.txt", "Commercial/ Indus/ Office Space"⟩]),
   ("LocalBusinessTaxLatePenalty",
    [⟨"This payment renews an existing receipt.", "s. 205.053(1), Fla. Stat.", "florida/statutes/txt/ch205.txt", "Receipts that are not renewed when due and payable are delinquent"⟩]),
   ("LocalBusinessTaxNoReceiptPenalty",
    [⟨"The business began operating without a required receipt.", "s. 205.053(2), Fla. Stat.", "florida/statutes/txt/ch205.txt", "without first obtaining a local business tax receipt, if required"⟩,
     ⟨"I am calculating only the initial penalty, excluding enforcement costs for remaining unpaid and without a receipt 150 days after notice.", "s. 205.053(3), Fla. Stat.", "florida/statutes/txt/ch205.txt", "within 150 days after the initial notice of tax due, and who does not obtain the required receipt"⟩]),
   ("LocalBusinessTaxTransferFee",
    [⟨"I want the statutory maximum transfer fee. The county may charge less.", "s. 205.033(2)–(3), Fla. Stat.", "florida/statutes/txt/ch205.txt", "up to 10 percent of the annual business tax, but not less than $3 nor more than $25"⟩,
     ⟨"I have the original receipt and evidence of a genuine sale or a written request for a move within the same county.", "s. 205.033(2)–(3), Fla. Stat.", "florida/statutes/txt/ch205.txt", "presentation of the original receipt and evidence of the sale. (3) Upon written request and presentation of the original receipt, any receipt may be transferred from one location to another location in the same county"⟩])]

end TaxKernel.Scope
