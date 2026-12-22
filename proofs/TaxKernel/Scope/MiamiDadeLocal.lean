import TaxKernel.Scope.FloridaDocuments
import TaxKernel.Scope.FloridaSalesMore
/-! Conditions for the rules in `MiamiDade/Local.lean`, from the comparison with the blind lists. -/
namespace TaxKernel.Scope
open TaxKernel

private def timeshareRent : Condition :=
  ⟨"Any timeshare charge is for a license or rental, not buying a property interest or staying as its owner.", "s. 125.0104(3), Fla. Stat.", "florida/statutes/txt/ch125.txt", "purchase of a timeshare license in a timeshare plan, as defined in s. 721.05, is rent"⟩

private def requiredCharges : Condition :=
  ⟨"The guest ledger includes mandatory fees and occupancy deposits, without unused refundable security deposits.", "Fla. Admin. Code 12A-1.061", "florida/rules/12A-1.061.txt", "any charge or surcharge to guests or tenants for the use of items or services that is required to be paid"⟩

private def lodgingExemption : Condition :=
  ⟨"The operator is neither a migrant labor camp nor a public housing authority", "F.A.C. 12A-1.061(2)(a)", "florida/rules/12A-1.061.txt", "(a) Owners or operators of migrant labor camps, as defined in Section 212.03(7)(d), F.S., and housing authorities that are specifically exempt under Section 423.02, F.S., are not exercising a taxable privilege when in the business of renting, leasing, letting, or granting licenses to others to use, occupy, or enter upon such facilities and are not required to register with the Department."⟩

private def roomBlock : Condition :=
  ⟨"For a changing room block, only nights above the lowest number continuously rented for over six months are in this amount", "F.A.C. 12A-1.061(16)(b)1.a", "florida/rules/12A-1.061.txt", "(b)1.a. When a number of transient accommodations within a multiple unit structure are rented to any one person or entity for its own use for periods longer than six months, the rental charges or room rates for the lowest number of transient accommodations continuously rented at that structure for periods longer than six months are exempt from tax, effective for those rental charges or room rates due for such accommodations after the first six months of the continuous rental period. To qualify for this exemption, the person or entity must pay the applicable tax due on the rental charges or room rates for the first six months of the continuous rental period and must rent the accommodations for periods longer than six continuous months."⟩

private def beachExemptions : Condition :=
  ⟨"No federal, state or city government or agency is buying directly", "Miami Beach resort tax guide", "miami-dade/pubs/miamibeach-resort-tax-2024.txt", "• Federal, state or city governments, or any agency thereof; the extension of the City Center Redevelopment Agency. In addition,"⟩

private def balExemptions : Condition :=
  ⟨"No federal, state or city government or agency is buying directly", "Bal Harbour resort tax packet, item 4", "miami-dade/pubs/balharbour-btr-2023.txt", "b) Sales to Federal, State and City governments, or any agency thereof."⟩

private def surfExemptions : Condition :=
  ⟨"No federal, state or town government or agency is buying directly", "Surfside Code §70-110", "miami-dade/ordinances/surfside-charter-69A.txt", "Federal, state or town governments, or any agency thereof."⟩

private def alcoholLicense : Condition :=
  ⟨"The state license allows alcohol consumption on site outside a hotel, motel or veterans’ organization.", "s. 212.0306(1)(b), (2), Fla. Stat.", "florida/statutes/txt/ch212.txt", "licensed by the state to sell alcoholic beverages for consumption on the premises, except for hotels and motels"⟩

private def deedExchange : Condition :=
  ⟨"The closing statement uses fair market value for any property exchanged.", "Fla. Admin. Code 12B-4.012", "florida/rules/12B-4.012.txt", "consideration is equal to the fair market value of the real property interest being transferred"⟩

private def deedLocation : Condition :=
  ⟨"The property is in Miami-Dade, wherever the document was signed or delivered.", "Florida Department of Revenue, Documentary Stamp Tax", "miami-dade/pubs/dor-docstamp.txt", "Regardless of where the deed or other document is signed and delivered"⟩

private def foreclosureBid : Condition :=
  ⟨"For a judicial foreclosure certificate I used the winning bid alone.", "s. 201.02(9), Fla. Stat.", "florida/statutes/txt/ch201.txt", "based solely on the amount of the highest and best bid"⟩

private def deedExemptions : Condition :=
  ⟨"This is neither a divorce transfer of the marital home nor a homestead transfer between spouses solely for existing liens", "Fla. Stat. § 201.02(7)", "florida/statutes/txt/ch201.txt", "(a) A deed, transfer, or conveyance between spouses or former spouses pursuant to an action for dissolution of their marriage wherein the real property is or was their marital home or an interest therein. Taxes paid pursuant to this section shall be refunded in those cases in which a deed, transfer, or conveyance occurred 1 year before a dissolution of marriage. This paragraph applies in spite of any consideration as defined in subsection (1). This paragraph does not apply to a deed, transfer, or conveyance executed before July 1, 1997. (b) A deed or other instrument that transfers or conveys homestead property or any interest in homestead property between spouses, if the only consideration for the transfer or conveyance is the amount of a mortgage or other lien encumbering the homestead property at the time of the transfer or conveyance. This paragraph applies to transfers or conveyances from one spouse to another, from one spouse to both spouses, or from both spouses to one spouse. For the purpose of this paragraph, the term “homestead property” has the same meaning as the term “homestead” as defined in s. 192.001."⟩

private def cooperativeHome : Condition :=
  ⟨"I counted a cooperative unit as a residence only where the corporation owns the land or holds a lease originally exceeding 98 years.", "s. 201.031(1), Fla. Stat.", "florida/statutes/txt/ch201.txt", "proprietary interest in a corporation owning a fee or a leasehold initially in excess of 98 years"⟩

private def surtaxSunset : Condition :=
  ⟨"This transfer predates the October 1, 2031 surtax repeal.", "s. 125.0167, Fla. Stat.", "florida/statutes/txt/ch125.txt", "Repealed October 1, 2031"⟩

private def utilityDate : Condition :=
  ⟨"The bill’s service date falls between the effective and repeal dates in the November 2026 Florida Revenue municipal table for this service address", "Florida Revenue, Municipal Public Service Tax Database", "miami-dade/pubs/dor-mpst-table.txt", "Municipal Public Service Tax Database as of 11/24/2026 | | | | | | Municipality | County | Public Service Taxed | Tax Rate | Effective Date | Repeal Date | Comments"⟩

private def utilityExemption : Condition :=
  ⟨"The buyer is not the US, Florida, a Florida county, city or school district, or a public body with a tax relief order", "Fla. Stat. § 166.231(5)", "florida/statutes/txt/ch166.txt", "(5) Purchases by the United States Government, this state, and all counties, school districts, and municipalities of the state, and by public bodies exempted by law or court order, are exempt from the tax authorized by this section. A municipality may exempt from the tax imposed by this section the purchase of taxable items by any other public body as defined in s. 1.01, or by a nonprofit corporation or cooperative association organized under chapter 617 which provides water utility services to no more than 13,500 equivalent residential units, ownership of which will revert to a political subdivision upon retirement of all outstanding indebtedness, and shall exempt purchases by any recognized church in this state for use exclusively for church purposes."⟩

private def churchUse : Condition :=
  ⟨"This is not a Florida church buying solely for church purposes", "Fla. Stat. § 166.231(5)", "florida/statutes/txt/ch166.txt", "shall exempt purchases by any recognized church in this state for use exclusively for church purposes."⟩

private def industrialRelief : Condition :=
  ⟨"No industrial rate reduction or waiver appears on the buyer’s written certification or utility account", "Fla. Stat. § 166.231(6)", "florida/statutes/txt/ch166.txt", "(6) A municipality may exempt from the tax imposed by this section any amount up to, and including, the total amount of electricity, metered natural gas, liquefied petroleum gas either metered or bottled, or manufactured gas either metered or bottled purchased per month, or reduce the rate of taxation on the purchase of such electricity or gas when purchased by an industrial consumer which uses the electricity or gas directly in industrial manufacturing, processing, compounding, or a production process, at a fixed location in the municipality, of items of tangible personal property for sale. The municipality shall establish the requirements for qualification for this exemption in the manner prescribed by ordinance. Possession by a seller of a written certification by the purchaser, certifying the purchaser’s entitlement to an exemption permitted by this subsection, relieves the seller from the responsibility of collecting the tax on the nontaxable amounts, and the municipality shall look solely to the purchaser for recovery of such tax if it determines that the purchaser was not entitled to the exemption. Any municipality granting an exemption pursuant to this subsection shall grant the exemption to all companies classified in the same five-digit NAICS Industry Number. As used in this subsection, “NAICS” means those classifications contained in the North American Industry Classification System, as published in 2007 by the Office of Management and Budget, Executive Office of the President."⟩

private def farmRelief : Condition :=
  ⟨"The supplier has no agricultural use relief certificate or local farm waiver on this account", "Fla. Stat. § 166.231(4)(b)", "florida/statutes/txt/ch166.txt", "(b) A municipality may exempt from the tax imposed by this section the purchase of metered or bottled gas (natural liquefied petroleum gas or manufactured) or fuel oil for agricultural purposes. As used in this paragraph, “agricultural purposes” means bona fide farming, pasture, grove, or forestry operations, including horticulture, floriculture, viticulture, dairy, livestock, poultry, bee, and aquaculture."⟩

private def utilityFuel : Condition :=
  ⟨"This is not a utility purchase for resale or generating electricity.", "s. 166.231(4)(a), Fla. Stat.", "florida/statutes/txt/ch166.txt", "by a public or private utility, either for resale or for use as fuel in the generation of electricity"⟩

private def oilCeiling : Condition :=
  ⟨"The municipal rate schedule shows 10% for general services where this fuel is billed", "Fla. Stat. § 166.231(2)", "florida/statutes/txt/ch166.txt", "(2) Services competitive with those enumerated in subsection (1), as defined by ordinance, shall be taxed on a comparable base at the same rates. However, fuel oil shall be taxed at a rate not to exceed 4 cents per gallon. However, for municipalities levying less than the maximum rate allowable in subsection (1), the maximum tax on fuel oil shall bear the same proportion to 4 cents which the tax rate levied under subsection (1) bears to the maximum rate allowable in subsection (1)."⟩

def miamiDadeLocal : List (String × List Condition) :=
  [("ProfessionalSportsTax",
    [timeshareRent,
     requiredCharges,
     lodgingExemption,
     publicGuest,
     roomBlock]),
   ("TouristDevelopmentTax",
    [timeshareRent,
     requiredCharges,
     lodgingExemption,
     publicGuest,
     roomBlock]),
   ("ConventionDevelopmentTax",
    [⟨"Any timeshare charge is for a license or rental, not buying a property interest or staying as its owner.", "s. 212.0305(3), Fla. Stat.", "florida/statutes/txt/ch212.txt", "Consideration paid for the purchase of a timeshare license"⟩,
     requiredCharges,
     lodgingExemption,
     publicGuest,
     roomBlock]),
   ("LocalRoomTaxes",
    [requiredCharges,
     lodgingExemption,
     publicGuest,
     roomBlock]),
   ("AllRoomTaxes",
    [requiredCharges,
     lodgingExemption,
     publicGuest,
     roomBlock]),
   ("MiamiBeachResortTaxRooms",
    [⟨"My local return instructions or notice for this period still show 4% on rooms. The archive was checked through December 22, 2026, including the October budget change.", "City of Miami Beach, File/Pay Resort Tax (read December 2026)", "miami-dade/pubs/miamibeach-resort-tax-page.txt", "There is a 4% tax on the rent of a room or rooms in any hotel, motel, rooming house or apartment house"⟩,
     ⟨"The room is outside a hospital", "Miami Beach resort tax guide", "miami-dade/pubs/miamibeach-resort-tax-2024.txt", "• All hospital meals and rooms; Beach for tourism-related capital projects. The FY 2025 adopted"⟩,
     ⟨"The room is not a permanent home or under an unbroken lease longer than six months", "Miami Beach resort tax guide", "miami-dade/pubs/miamibeach-resort-tax-2024.txt", "• Rents paid by a permanent resident on his permanent place of 2017 and FY 2018 1 percent tax reﬂect these funding allocations. abode; Commencing FY 2019, the adopted budget included a subsequent • Rents paid by a lessee with a lease term longer than six months change to the funding allocation of the one percent (1%) tax as provided lease is not broken; follows: 60 percent (60%) for Transportation, 10 percent (10%) for"⟩,
     beachExemptions,
     ⟨"No religious, educational or charitable nonprofit is buying for its customary nonprofit work", "Miami Beach resort tax guide", "miami-dade/pubs/miamibeach-resort-tax-2024.txt", "• Any nonproﬁt religious, nonproﬁt educational or nonproﬁt the funding splits of the additional one percent tax were modiﬁed as charitable institutions when engaged in carrying on the follows: 10 percent (10%) for the Arts, forty ﬁve percent (45%) for customary nonproﬁt religious, non-proﬁt educational or nonproﬁt Transportation, and ﬁfteen percent (15%) each in North, Middle, and charitable activities; South Beach for tourism-related capital projects. Actuals for the FY"⟩,
     ⟨"This is a Miami Beach hotel, motel, rooming house or apartment house.", "Miami Beach, File/Pay Resort Tax", "miami-dade/pubs/miamibeach-resort-tax-page.txt", "rent of a room or rooms in any hotel, motel, rooming house or apartment house"⟩]),
   ("MiamiBeachResortTaxFood",
    [⟨"My local return instructions or notice for this period still show 2% on food and drinks. The archive was checked through December 22, 2026, including the October budget change.", "City of Miami Beach, File/Pay Resort Tax (read December 2026)", "miami-dade/pubs/miamibeach-resort-tax-page.txt", "a 2% tax levied on the total sales price of all food, beverages, alcoholic beverages (including beer and wine) sold in any restaurant, bar, or nightclub"⟩,
     ⟨"This is neither a hospital meal nor a school lunch for students or teachers", "Miami Beach resort tax guide", "miami-dade/pubs/miamibeach-resort-tax-2024.txt", "• School lunches served to students and teachers; the Arts, and 10 percent (10%) each in North, Middle, and South • All hospital meals and rooms; Beach for tourism-related capital projects. The FY 2025 adopted"⟩,
     beachExemptions,
     ⟨"No religious, educational or charitable nonprofit is buying for its customary nonprofit work", "Miami Beach resort tax guide", "miami-dade/pubs/miamibeach-resort-tax-2024.txt", "• Any nonproﬁt religious, nonproﬁt educational or nonproﬁt the funding splits of the additional one percent tax were modiﬁed as charitable institutions when engaged in carrying on the follows: 10 percent (10%) for the Arts, forty ﬁve percent (45%) for customary nonproﬁt religious, non-proﬁt educational or nonproﬁt Transportation, and ﬁfteen percent (15%) each in North, Middle, and charitable activities; South Beach for tourism-related capital projects. Actuals for the FY"⟩,
     ⟨"The sale took place in a Miami Beach restaurant, bar or nightclub.", "Miami Beach, File/Pay Resort Tax", "miami-dade/pubs/miamibeach-resort-tax-page.txt", "sold in any restaurant, bar, or nightclub"⟩]),
   ("BalHarbourResortTaxRooms",
    [⟨"The receipt is for the village’s fiscal 2027 fee schedule, October 1, 2026 through September 30, 2027 (checked December 22, 2026).", "Bal Harbour FY 2027, section 18-29", "miami-dade/pubs/balharbour-fees-fy2027.txt", "Resort Tax on Rent 4% Rent received by the Person renting such Room or Rooms from Sec. 18-29 the Person paying such Rent"⟩,
     ⟨"The written lease does not run longer than six consecutive months", "Bal Harbour resort tax packet, item 4", "miami-dade/pubs/balharbour-btr-2023.txt", "a) Any transaction involving total rent or sales price of less than fifty (.50¢) cents, or any rents collected under a written lease for a period longer than six (6) consecutive months."⟩,
     balExemptions,
     ⟨"No religious, educational or charitable nonprofit is buying for its customary nonprofit work", "Bal Harbour resort tax packet, item 4", "miami-dade/pubs/balharbour-btr-2023.txt", "c) Any nonprofit religious, educational or charitable institutions when engaged in customary non-profit activities."⟩,
     ⟨"The accommodation is in a Bal Harbour hotel, motel or apartment house.", "Bal Harbour resort tax packet (2023)", "miami-dade/pubs/balharbour-btr-2023.txt", "Rentals of accommodations in any hotel, motel, or apartment house"⟩]),
   ("BalHarbourResortTaxFood",
    [⟨"The receipt is for the village’s fiscal 2027 fee schedule, October 1, 2026 through September 30, 2027 (checked December 22, 2026).", "Bal Harbour FY 2027, section 18-29", "miami-dade/pubs/balharbour-fees-fy2027.txt", "Resort Tax on Food & Beverage 2% retail sale price of all items of food or beverages sold at retail, Sec. 18-29 at any place of business in the Village required by law to be licensed by the Florida Department of Business and Professional Regulation"⟩,
     balExemptions,
     ⟨"No religious, educational or charitable nonprofit is buying for its customary nonprofit work", "Bal Harbour resort tax packet, item 4", "miami-dade/pubs/balharbour-btr-2023.txt", "c) Any nonprofit religious, educational or charitable institutions when engaged in customary non-profit activities."⟩,
     ⟨"The sale includes neither takeout alcohol nor home meals under $10 on a regular delivery contract", "Bal Harbour resort tax packet, item 4", "miami-dade/pubs/balharbour-btr-2023.txt", "e) Sale of alcoholic beverages for consumption off the premises. f) Sales of food or beverages delivered to a person's home under a contract providing for deliveries on a regular schedule when the price of each meal is less that ten dollars ($10.00)."⟩]),
   ("SurfsideResortTaxRooms",
    [⟨"My local return instructions or notice for this period still show 4% on rooms. The archive was checked through December 22, 2026, including the October budget change.", "Surfside Town Code s. 70-109(a)", "miami-dade/ordinances/surfside-charter-69A.txt", "a tax of four percent on the rent of every occupancy of a room in any hotel, motel or apartment house in the town"⟩,
     ⟨"The written lease does not run longer than six consecutive months", "Surfside Code §70-110", "miami-dade/ordinances/surfside-charter-69A.txt", "No municipal resort tax shall be paid on any transaction involving rent or a sales price of less than fifty cents ($.50). No municipal resort tax shall be imposed or paid on any rents collected under a written lease for a period longer than six consecutive months."⟩,
     surfExemptions,
     ⟨"No religious, educational or charitable nonprofit is buying for its customary nonprofit work", "Surfside Code §70-110", "miami-dade/ordinances/surfside-charter-69A.txt", "Any nonprofit religious, nonprofit educational or nonprofit charitable institution when engaged in carrying on the customary nonprofit religious, nonprofit educational or nonprofit charitable activities."⟩,
     ⟨"I need the tax on the whole rental. Any installments will carry proportionate shares of that tax.", "Surfside Town Code s. 70-109(c)", "miami-dade/ordinances/surfside-charter-69A.txt", "a proportionate share of the tax shall be paid with each installment"⟩,
     ⟨"The room is in a Surfside hotel, motel or apartment house.", "Surfside Town Code s. 70-109(b)", "miami-dade/ordinances/surfside-charter-69A.txt", "every occupancy of a room or rooms in any hotel, motel, apartment house"⟩]),
   ("SurfsideResortTaxFood",
    [⟨"My local return instructions or notice for this period still show 2% on food and drinks. The archive was checked through December 22, 2026, including the October budget change.", "Surfside Town Code s. 70-109(a)", "miami-dade/ordinances/surfside-charter-69A.txt", "also two percent upon the total sales price of all items of food or beverages sold at retail"⟩,
     surfExemptions,
     ⟨"No religious, educational or charitable nonprofit is buying for its customary nonprofit work", "Surfside Code §70-110", "miami-dade/ordinances/surfside-charter-69A.txt", "Any nonprofit religious, nonprofit educational or nonprofit charitable institution when engaged in carrying on the customary nonprofit religious, nonprofit educational or nonprofit charitable activities."⟩,
     ⟨"The Surfside outlet holds a state restaurant or beverage license.", "Surfside Town Code s. 70-109(b)", "miami-dade/ordinances/surfside-charter-69A.txt", "required by law to be licensed by the State Hotel and Restaurant Commission or by the State Beverage Department"⟩,
     ⟨"I included takeout alcohol under the wording of the tax levy.", "Surfside Town Code s. 70-109(b)", "miami-dade/ordinances/surfside-charter-69A.txt", "consumption away from and/or within the environs of the business (take out)"⟩]),
   ("HomelessTaxNewBusinessMustContinue",
    [⟨"The establishment has completed its first 45 days of mandatory collection.", "s. 212.0306(2)(a)3., Fla. Stat.", "florida/statutes/txt/ch212.txt", "for 45 days commencing with its first day of business"⟩,
     alcoholLicense,
     ⟨"The first annual review has not yet taken effect. I skipped the first year-end if the establishment had operated fewer than 45 days.", "s. 212.0306(2)(a)3., Fla. Stat.", "florida/statutes/txt/ch212.txt", "less than 45 days as of the end of its first calendar year is exempt"⟩]),
   ("HomelessDomesticViolenceTax",
    [alcoholLicense]),
   ("HotelFoodBeverageTax",
    [⟨"The food or drink receipt comes from a hotel or motel, including its restaurant, bar, catering or room service.", "Miami-Dade budget FY 2026–27, Appendix N", "miami-dade/pubs/budget-fy2026-27-volume-1.txt", "restaurants, coffee shops, snack bars, wet bars, night clubs, banquet halls, catering or room services"⟩]),
   ("SurfsideResortTaxCredit",
    [⟨"My local return instructions or notice for this period still show the 2% credit. The archive was checked through December 22, 2026, including the October budget change.", "Surfside Town Code s. 70-115", "miami-dade/ordinances/surfside-charter-69A.txt", "such operator shall be allowed two percent of the amount due and accounted for and remitted to the Town"⟩]),
   ("SurfsideResortTaxLatePenalty",
    [⟨"My local return instructions or notice for this period still show a first 10% late penalty. The archive was checked through December 22, 2026, including the October budget change.", "Surfside Town Code s. 70-117(a)", "miami-dade/ordinances/surfside-charter-69A.txt", "shall pay a penalty of ten percent of the amount of the tax in addition to the amount of the tax"⟩]),
   ("BalHarbourResortTaxInterest",
    [⟨"My local return instructions or notice for this period still show monthly interest of 1%. The 2023 packet was checked through December 22, 2026.", "Bal Harbour Village resort tax packet (2023), item 7(d)", "miami-dade/pubs/balharbour-btr-2023.txt", "interest at the rate of 1% per month or portion thereof, on the full amount of the tax, exclusive of penalties"⟩]),
   ("BalHarbourResortTaxLatePenalty",
    [⟨"My local return instructions or notice for this period still show a second 10% on the tax alone. The 2023 packet was checked through December 22, 2026.", "Bal Harbour Village resort tax packet (2023), item 7(b)", "miami-dade/pubs/balharbour-btr-2023.txt", "shall pay a second delinquency of 10% of the amount of the tax in addition to the full amount of the tax and the 10% penalty first imposed"⟩]),
   ("CountyTouristTaxDealerCredit",
    [⟨"The county return for my period still allows 3% of the first $1,000 and 1% above it. The 2024–25 ordinance was the latest text found through December 22, 2026.", "Miami-Dade County Code s. 29-51.4, as shown in the FY 2024-25 budget ordinance, item H", "miami-dade/ordinances/fy2024-25-agenda-item-h.txt", "dealers shall be allowed three (3) percent of the first one thousand dollars ($1,000.00) of the amount of taxes due"⟩,
     ⟨"The amount comes from the county return for rental, food or drink tax.", "Miami-Dade County Code s. 29-51.4, FY 2024–25 budget ordinance, item H", "miami-dade/ordinances/fy2024-25-agenda-item-h.txt", "consideration for rentals, leases, food, beverages or alcoholic beverages taxable under this article"⟩,
     ⟨"The county has not reduced the allowance for an incomplete return.", "Miami-Dade County Code s. 29-51.4, FY 2024–25 budget ordinance, item H", "miami-dade/ordinances/fy2024-25-agenda-item-h.txt", "may reduce the collection allowance by ten (10) percent or fifty dollars ($50.00), whichever is less"⟩,
     ⟨"I filed and paid on time, allowing the next working day postmark where applicable.", "Miami-Dade County Code s. 29-51.4, FY 2024–25 budget ordinance, item H", "miami-dade/ordinances/fy2024-25-agenda-item-h.txt", "returns shall be accepted if postmarked on the next succeeding work day"⟩]),
   ("BalHarbourResortTaxCommission",
    [⟨"My local return instructions or notice for this period still show the 2% commission. The 2023 packet was checked through December 22, 2026.", "Bal Harbour Village resort tax packet (2023), item 5", "miami-dade/pubs/balharbour-btr-2023.txt", "Each operator shall deduct two percent (2%) of the amount of tax collected and/or due"⟩,
     ⟨"I filed the return on time and the village received payment by the twentieth of the following month.", "Bal Harbour resort tax packet (2023)", "miami-dade/pubs/balharbour-btr-2023.txt", "the amount of tax collected and/or due is remitted to the Finance Department, Bal Harbour Village, on or before the 20th of the month following the close of each calendar month."⟩]),
   ("SurfsideResortTaxInterest",
    [⟨"My local return instructions or notice for this period still show monthly interest of 1%. The archive was checked through December 22, 2026, including the October budget change.", "Surfside Town Code s. 70-117(d)", "miami-dade/ordinances/surfside-charter-69A.txt", "shall pay interest, at the rate of one percent per month or fraction thereof, on the amount of the tax, exclusive of penalties"⟩,
     ⟨"The first late day follows the date on the town return or closing notice.", "Surfside Town Code s. 70-116", "miami-dade/ordinances/surfside-charter-69A.txt", "payments are due immediately upon cessation of business"⟩,
     ⟨"I included all unpaid tax, including amounts I failed to collect.", "Surfside Town Code s. 70-109(c)", "miami-dade/ordinances/surfside-charter-69A.txt", "regardless of the operator's collection deficiencies"⟩]),
   ("SurfsideResortTaxFraudPenalty",
    [⟨"My local return instructions or notice for this period still show a 25% fraud penalty. The archive was checked through December 22, 2026, including the October budget change.", "Surfside Town Code s. 70-117(c)", "miami-dade/ordinances/surfside-charter-69A.txt", "a penalty of 25 percent of the amount of the tax shall be added thereto in addition to the penalties stated in subsections (a) and (b)"⟩,
     ⟨"I am adding the fraud charge separately from any late penalties.", "Surfside Town Code s. 70-117(c)", "miami-dade/ordinances/surfside-charter-69A.txt", "in addition to the penalties stated in subsections (a) and (b)"⟩,
     ⟨"The town manager determined that nonpayment was due to fraud.", "Surfside Town Code s. 70-117(c)", "miami-dade/ordinances/surfside-charter-69A.txt", "If the town manager determines that the nonpayment of any tax due under this article is due to fraud"⟩]),
   ("BalHarbourResortTaxFraudPenalty",
    [⟨"My local return instructions or notice for this period still show a 25% fraud penalty. The 2023 packet was checked through December 22, 2026.", "Bal Harbour Village resort tax packet (2023), item 7(c)", "miami-dade/pubs/balharbour-btr-2023.txt", "a penalty of 25% of the amount of the tax shall be added thereto"⟩,
     ⟨"I am adding the fraud charge separately from any late penalties.", "Bal Harbour resort tax packet (2023), item 7(c)", "miami-dade/pubs/balharbour-btr-2023.txt", "in addition to the penalties stated In sub-paragraphs a & b"⟩,
     ⟨"The Finance Director determined that nonpayment was due to fraud.", "Bal Harbour resort tax packet (2023), item 7(c)", "miami-dade/pubs/balharbour-btr-2023.txt", "If the Finance Director determines that the non-payment of any resort Tax is due to fraud"⟩]),
   ("MiamiDadeDeedStateTax",
    [ordinaryDeed, privateDeed, noPlan,
     deedExchange,
     deedLocation,
     foreclosureBid,
     deedExemptions]),
   ("MiamiDadeDeedSurtax",
    [ordinaryDeed, privateDeed, noPlan,
     deedExchange,
     deedLocation,
     foreclosureBid,
     deedExemptions,
     ⟨"The deed conveys more than just a single-family residence.", "s. 125.0167(1), Fla. Stat.", "florida/statutes/txt/ch125.txt", "Such surtax shall apply only to those documents taxable under s. 201.02"⟩,
     cooperativeHome,
     surtaxSunset]),
   ("MiamiDadeDeedTax",
    [ordinaryDeed, privateDeed, noPlan,
     deedExchange,
     deedLocation,
     foreclosureBid,
     deedExemptions,
     ⟨"The home selection matches the property description in the deed and closing statement.", "s. 125.0167(1), Fla. Stat.", "florida/statutes/txt/ch125.txt", "Such surtax shall apply only to those documents taxable under s. 201.02"⟩,
     cooperativeHome,
     surtaxSunset]),
   ("MiamiDadeLocalFuelTax",
    [⟨"The 2026 fuel invoice shows Miami-Dade sales with Florida motor or diesel fuel tax.", "s. 336.025, Fla. Stat.", "florida/statutes/txt/ch336.txt", "motor fuel and diesel fuel sold in a county and taxed under the provisions"⟩]),
   ("MiamiDadeUtilityTaxElectricity",
    [utilityDate,
     utilityExemption,
     churchUse,
     industrialRelief]),
   ("MiamiDadeUtilityTaxWater",
    [utilityDate,
     utilityExemption,
     churchUse,
     ⟨"The selected water provider’s municipality matches the service agreement, including any regional development agreement signed before March 31, 2000.", "s. 166.231(1)(c), Fla. Stat.", "florida/statutes/txt/ch166.txt", "if agreed to in writing by the developer of such property and the municipality prior to March 31, 2000"⟩,
     whenInput "place" [0] <| ⟨"The county account has no consular waiver.", "Miami-Dade Implementing Order 4-110", "miami-dade/pubs/IO-04-110.txt", "governmental agencies, houses of public worship and certain consulates"⟩]),
   ("MiamiDadeUtilityTaxNaturalGas",
    [utilityDate,
     utilityExemption,
     churchUse,
     industrialRelief,
     farmRelief,
     utilityFuel]),
   ("MiamiDadeUtilityTaxPropane",
    [utilityDate,
     utilityExemption,
     churchUse,
     industrialRelief,
     farmRelief]),
   ("MiamiDadeUtilityTaxManufacturedGas",
    [utilityDate,
     utilityExemption,
     churchUse,
     industrialRelief,
     farmRelief,
     utilityFuel]),
   ("MiamiDadeUtilityTaxFuelOil",
    [utilityDate,
     utilityExemption,
     churchUse,
     farmRelief,
     utilityFuel,
     oilCeiling]),
   ("MiamiDadeUtilityTaxFuelOilPerGallon",
    [utilityDate,
     utilityExemption,
     churchUse,
     farmRelief,
     utilityFuel,
     oilCeiling,
     ⟨"I excluded aircraft fuel, aircraft propellant and fuel for internal combustion engines.", "s. 166.231(4)(a), Fla. Stat.", "florida/statutes/txt/ch166.txt", "the purchase of fuel oil or kerosene for use as an aircraft engine fuel or propellant or for use in internal combustion engines is exempt from taxation hereunder."⟩]),
   ("MiamiDadeLocalCommunicationsTax",
    [⟨"The bill was issued between January 1 and December 22, 2026 inclusive. The January table was checked through December 22.", "TIP 25A19-02", "miami-dade/pubs/TIP_25A19-02.txt", "The new rates below are effective for all bills issued on or after January 1, 2026, regardless of the date the service is rendered, or the transaction occurs. These rates will stay in effect until further notice by the Florida Department of Revenue (Department)."⟩,
     ⟨"No charge is for direct-to-home satellite service.", "Fla. Stat. § 202.19(6)", "florida/statutes/txt/ch202.txt", "(6) Notwithstanding any other provision of this section, a tax imposed under this section does not apply to any direct-to-home satellite service."⟩,
     whenInput "service" [0, 2] <| ⟨"The service starts or ends in Florida and the bill lists the selected service address, or the mobile customer uses the phone mainly there.", "Fla. Stat. § 202.19(4)", "florida/statutes/txt/ch202.txt", "a. Originate or terminate in this state; and b. Are charged to a service address in the municipality."⟩,
     whenInput "service" [1, 3] <| ⟨"The circuit schedule assigns half of each separately billed crossing segment here and otherwise uses the share of endpoints here.", "Fla. Stat. § 202.19(4)", "florida/statutes/txt/ch202.txt", "2. With respect to private communications services, the tax shall be on the sales price of such services provided within the municipality, which shall be determined in accordance with the following provisions: a. Any charge with respect to a channel termination point located within such municipality; b. Any charge for the use of a channel between two channel termination points located in such municipality; and c. Where channel termination points are located both within and outside of the municipality: (I) If any segment between two such channel termination points is separately billed, 50 percent of such charge; and (II) If any segment of the circuit is not separately billed, an amount equal to the total charge for such circuit multiplied by a fraction, the numerator of which is the number of channel termination points within such municipality and the denominator of which is the total number of channel termination points of the circuit."⟩,
     whenInput "service" [2, 3] <| ⟨"On the permit holder’s annual address ledger, including this charge keeps local tax on incoming interstate service at or below $25,000.", "Fla. Stat. § 202.19(7)", "florida/statutes/txt/ch202.txt", "(7) Notwithstanding any law to the contrary, a tax imposed under this section shall not exceed $25,000 per calendar year on communications services charges billed to a service address located in a municipality or county imposing a local communications services tax for interstate communications services that originate outside this state and terminate within this state. This subsection applies only to holders of a direct-pay permit issued under s. 202.12(3). A person who does not qualify for a direct-pay permit under s. 202.12(3) does not qualify for a direct-pay permit under this subsection. A refund may not be given for taxes paid before receiving a direct-pay permit. Upon application, the department shall identify the service addresses qualifying for the limitation provided by this subsection on the direct-pay permit issued under s. 202.12(3) and authorize such purchaser to pay the local communications tax on such interstate services directly to the department if the application indicates that the majority of such services used by such person and billed to a service address are for communications originating outside of this state and terminating in this state. The direct-pay permit shall also indicate the counties or municipalities to which it applies. Any dealer of communications services furnishing communications services to the holder of a valid direct-pay permit is relieved of the obligation to collect and remit the tax on such services. Tax payments and returns pursuant to a direct-pay permit shall be monthly. As used in this subsection, “person” means a single legal entity and does not mean a group or combination of affiliated entities or entities controlled by one person or group of persons."⟩,
     ⟨"The amount includes any connection, move, change and termination fees.", "Fla. Stat. § 202.11(13)(a)", "florida/statutes/txt/ch202.txt", "(a) The sales price of communications services includes, whether or not separately stated, charges for any of the following: 1. The connection, movement, change, or termination of communications services."⟩,
     ⟨"Any amount removed from a bundle for internet access or other separate goods or services appears separately on the bill or in the provider’s accounting records.", "Fla. Stat. § 202.11(13)(b)", "florida/statutes/txt/ch202.txt", "7. Charges for property or other services that are not part of the sale of communications services, if such charges are stated separately from the charges for communications services. 8. Charges for goods or services that are not subject to tax under this chapter, including Internet access services but excluding any item described in paragraph (a), that are not separately itemized on a customer’s bill, but that can be reasonably identified from the selling dealer’s books and records kept in the regular course of business. The dealer may support the allocation of charges with books and records kept in the regular course of business covering the dealer’s entire service area, including territories outside this state."⟩,
     ⟨"The sale is outside federal purchases, direct state or local payments and purchases by a 501(c)(3) school, religious institution or home for older people, or sales by a 501(c)(3) place of worship.", "Fla. Stat. § 202.125", "florida/statutes/txt/ch202.txt", "(2) The sale of communications services provided to the Federal Government, any agency or instrumentality of the Federal Government, or any entity that is exempt from state taxes under federal law is exempt from the taxes imposed or administered pursuant to ss. 202.12 and 202.19. (3) The sale of communications services to the state or any county, municipality, or political subdivision of the state when payment is made directly to the dealer by the governmental entity is exempt from the taxes imposed or administered pursuant to ss. 202.12 and 202.19. This exemption does not inure to any transaction otherwise taxable under this chapter when payment is made by a government employee by any means, including, but not limited to, cash, check, or credit card even when that employee is subsequently reimbursed by the governmental entity. (4) The sale of communications services to a home for the aged, religious institution or educational institution that is exempt from federal income tax under s. 501(c)(3) of the Internal Revenue Code, or by a religious institution that is exempt from federal income tax under s. 501(c)(3) of the Internal Revenue Code having an established physical place for worship at which nonprofit religious services and activities are regularly conducted and carried on, is exempt from the taxes imposed or administered pursuant to ss. 202.12 and 202.19. As used in this subsection, the term:"⟩]),
   ("MiamiDadeStormwaterFee",
    [⟨"The service period begins between October 1, 2025 and December 22, 2026 inclusive, the last date checked for the October rate change.", "Order 4-87, effective date", "miami-dade/pubs/IO-04-87-stormwater.txt", "The Stormwater Utility Fee is $7.50 per month effective October 1, 2025, per Equivalent Residential Unit"⟩,
     ⟨"This property is in unincorporated Miami-Dade or El Portal.", "Miami-Dade Implementing Order 4-87", "miami-dade/pubs/IO-04-87-stormwater.txt", "Unincorporated Miami-Dade County and Village of El Portal"⟩,
     ⟨"The property is developed.", "Miami-Dade Implementing Order 4-87", "miami-dade/pubs/IO-04-87-stormwater.txt", "all residential developed property and all non-residential developed property"⟩]),
   ("MiamiDadeWaterSewerConnectionCharge",
    [⟨"The Miami-Dade Water and Sewer Department serves this connection under the schedule effective October 1, 2026.", "Miami-Dade Implementing Order 4-110", "miami-dade/pubs/IO-04-110.txt", "Effective: 10/01/2026 MIAMI-DADE COUNTY IMPLEMENTING ORDER SCHEDULE OF RATES, FEES AND CHARGES FOR MIAMI-DADE WATER AND SEWER DEPARTMENT"⟩])]

end TaxKernel.Scope
