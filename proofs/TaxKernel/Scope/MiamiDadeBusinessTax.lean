import TaxKernel.Common
/-! Conditions for the rules in `MiamiDade/BusinessTax.lean`, from the comparison with the blind lists. -/
namespace TaxKernel.Scope
open TaxKernel

private def receiptSchedule : Condition :=
  ⟨"I am pricing the published 2012 receipt schedule including the additional 50% levy.", "Miami-Dade, Beacon Council report on local business taxes", "miami-dade/pubs/beacon-council-eight-percent.txt", "All applicants for new or renewed LBT pay an additional amount of tax equal to 50 percent"⟩

private def receiptNonprofit : Condition :=
  ⟨"The applicant is not a nonprofit religious, charitable or educational institution.", "Miami-Dade, Beacon Council report on local business taxes", "miami-dade/pubs/beacon-council-eight-percent.txt", "do not include nonprofit religious, nonprofit charitable, or nonprofit educational institutions"⟩

private def receiptExemption : Condition :=
  ⟨"Neither I nor a majority owner with fewer than 100 employees filed veteran, spouse, public assistance or low-income relief papers for this receipt.", "s. 205.055, Fla. Stat.", "florida/statutes/txt/ch205.txt", "owns a majority interest in a business with fewer than 100 employees, the business is exempt"⟩

def smallOperator : Condition :=
  ⟨"There is no county application with proof of age 65 or older, widowhood with minor dependents or a physician’s certificate of inability to do manual labor, for a resident using at most $1,000 of own capital only and at most one helper.", "Fla. Stat. § 205.162", "florida/statutes/txt/ch205.txt", "(1) All disabled persons physically incapable of manual labor, widows with minor dependents, and persons 65 years of age or older, with not more than one employee or helper, and who use their own capital only, not in excess of $1,000, may engage in any business or occupation in counties in which they live without being required to pay a business tax. The exemption provided by this section shall be allowed only upon the certificate of the county physician, or other reputable physician, that the applicant claiming the exemption is disabled, the nature and extent of the disability being specified therein, and in case the exemption is claimed by a widow with minor dependents, or a person over 65 years of age, proof of the right to the exemption shall be made. Any person entitled to the exemption provided by this section shall, upon application and furnishing of the necessary proof as aforesaid, be issued a receipt which shall have plainly stamped or written across the face thereof the fact that it is issued under this section, and the reason for the exemption shall be written thereon. (2) Neither this nor any other law exempts any person from the payment of any amount required by law for the issuance of a license to sell intoxicating liquors or malt and vinous beverages."⟩

def miamiDadeBusinessTax : List (String × List Condition) :=
  [("LocalBusinessTax",
    [whenInput "category" [38, 62, 75, 76] <| ⟨"This is not a Florida grower or fish farmer selling only their own Florida products or goods made from them, apart from alcoholic beverages.", "Fla. Stat. § 205.064(1)", "florida/statutes/txt/ch205.txt", "(1) A local business tax receipt is not required of any person for the privilege of engaging in the selling of farm, aquacultural, grove, horticultural, floricultural, tropical piscicultural, or tropical fish farm products, or products manufactured therefrom, except intoxicating liquors, wine, or beer, when such products were grown or produced by such person in the state."⟩,
     ⟨"This is a business receipt, outside individual employee work and chapter 475 real estate broker associate or sales associate work.", "Fla. Stat. § 205.066–067", "florida/statutes/txt/ch205.txt", "(1) An individual who engages in or manages a business, profession, or occupation as an employee of another person is not required to apply for an exemption from a local business tax, pay a local business tax, or obtain a local business tax receipt. An individual acting in the capacity of an independent contractor is not an employee. (2) An employee may not be held liable by any local governing authority for the failure of a principal or employer to apply for an exemption from a local business tax, pay a local business tax, or obtain a local business tax receipt. An individual exempt under this section may not be required by any local governing authority to apply for an exemption from a local business tax, otherwise prove his or her exempt status, or pay any tax or fee related to a local business tax. (3) A principal or employer who is required to obtain a local business tax receipt may not be required by a local governing authority to provide personal or contact information for individuals exempt under this section in order to obtain a local business tax receipt. (4) The exemption provided in this section does not apply to a business tax imposed on individual employees by a municipality or county pursuant to a resolution or ordinance adopted before October 13, 2010. Municipalities or counties that, before October 13, 2010, had a classification system that was in compliance with the requirements of this chapter and that actually resulted in individual employees paying a business tax may continue to impose such a tax in that manner. History.—s. 2, ch. 2011-78; s. 2, ch. 2012-102. 205.067 Exemptions; broker associates and sales associates.— (1) An individual licensed and operating as a broker associate or sales associate under chapter 475 is not required to apply for an exemption from a local business tax, pay a local business tax, or obtain a local business tax receipt."⟩,
     ⟨"This is not a request for a separate receipt solely for mobile home setup by a licensed dealer, maker or their employee.", "Fla. Stat. § 205.193", "florida/statutes/txt/ch205.txt", "205.193 Mobile home setup operations; local business tax receipt prohibited; exception.—A county, municipality, or other unit of local government may not require a licensed mobile home dealer or a licensed mobile home manufacturer, or an employee of a dealer or manufacturer, who performs setup operations as defined in s. 320.822 to be a business tax receiptholder to engage in such operations. However, such dealer or manufacturer must obtain a local receipt for his or her permanent business location or branch office, which receipt shall not require for its issuance any conditions other than those required by chapter 320."⟩,
     receiptSchedule,
     receiptNonprofit,
     receiptExemption,
     smallOperator,
     ⟨"This receipt covers one business classification at one Miami-Dade location.", "Miami-Dade, Strive305 Business Guide (2024)", "miami-dade/pubs/strive305-business-guide-2024.txt", "each place of business, and each separate local business tax classification"⟩,
     ⟨"This is not temporary work by a state-licensed business holding a paid receipt at its permanent location.", "s. 205.065, Fla. Stat.", "florida/statutes/txt/ch205.txt", "performing work or services on a temporary or transitory basis"⟩,
     ⟨"This receipt is not for a delivery vehicle or its driver selling and delivering goods from a shop with a paid receipt.", "s. 205.063, Fla. Stat.", "florida/statutes/txt/ch205.txt", "Vehicles used by any person receipted under this chapter for the sale and delivery of tangible personal property at wholesale or retail from his or her place of business on which a business tax is paid may not be construed to be separate places of business"⟩]),
   ("LocalBusinessTaxEatingPlace",
    [receiptSchedule,
     receiptNonprofit,
     receiptExemption,
     smallOperator,
     ⟨"The county classifies this location as an eating establishment.", "Miami-Dade, local business tax schedule (2012)", "miami-dade/pubs/citt-reo-2012-lbt-fees.txt", "Eating Establishment"⟩]),
   ("LocalBusinessTaxParking",
    [receiptSchedule,
     receiptNonprofit,
     receiptExemption,
     smallOperator,
     ⟨"The county classifies this location as a parking facility.", "Miami-Dade, local business tax schedule (2012)", "miami-dade/pubs/citt-reo-2012-lbt-fees.txt", "Parking Facility"⟩]),
   ("LocalBusinessTaxOfficeSpace",
    [receiptSchedule,
     receiptNonprofit,
     receiptExemption,
     smallOperator,
     ⟨"The county classifies this location as commercial, industrial or office space.", "Miami-Dade, local business tax schedule (2012)", "miami-dade/pubs/citt-reo-2012-lbt-fees.txt", "Commercial/ Indus/ Office Space"⟩]),
   ("LocalBusinessTaxLatePenalty",
    [⟨"This payment renews an existing receipt.", "s. 205.053(1), Fla. Stat.", "florida/statutes/txt/ch205.txt", "Receipts that are not renewed when due and payable are delinquent"⟩]),
   ("LocalBusinessTaxNoReceiptPenalty",
    [⟨"The county notice says the business opened without its receipt.", "s. 205.053(2), Fla. Stat.", "florida/statutes/txt/ch205.txt", "without first obtaining a local business tax receipt, if required"⟩,
     ⟨"I am calculating only the initial penalty, excluding enforcement costs for remaining unpaid and without a receipt 150 days after notice.", "s. 205.053(3), Fla. Stat.", "florida/statutes/txt/ch205.txt", "within 150 days after the initial notice of tax due, and who does not obtain the required receipt"⟩]),
   ("LocalBusinessTaxTransferFee",
    [⟨"I have the original receipt and evidence of a genuine sale or a written request for a move within the same county.", "s. 205.033(2)–(3), Fla. Stat.", "florida/statutes/txt/ch205.txt", "presentation of the original receipt and evidence of the sale. (3) Upon written request and presentation of the original receipt, any receipt may be transferred from one location to another location in the same county"⟩])]

end TaxKernel.Scope
