import TaxKernel.Common
/-! Conditions for the rules in `MiamiDade/Local.lean`, from the comparison with the blind lists. -/
namespace TaxKernel.Scope
open TaxKernel

private def timeshareRent : Condition :=
  ⟨"For timeshares I included taxable licenses and rentals and excluded estate purchases and exempt owner stays.", "s. 125.0104(3), Fla. Stat.", "florida/statutes/txt/ch125.txt", "purchase of a timeshare license in a timeshare plan, as defined in s. 721.05, is rent"⟩

private def requiredCharges : Condition :=
  ⟨"Rent includes mandatory fees and deposits guaranteeing or paying for occupancy. I excluded unused refundable security deposits.", "Fla. Admin. Code 12A-1.061", "florida/rules/12A-1.061.txt", "any charge or surcharge to guests or tenants for the use of items or services that is required to be paid"⟩

private def lodgingExemption : Condition :=
  ⟨"No migrant labor camp, housing authority or other lodging exemption applies.", "Fla. Admin. Code 12A-1.061", "florida/rules/12A-1.061.txt", "Owners or operators of migrant labor camps, as defined in Section 212.03(7)(d), F.S., and housing authorities"⟩

private def roomBlocks : Condition :=
  ⟨"For changing room blocks I applied the long-stay exemption only to the lowest continuously rented number of rooms.", "Fla. Admin. Code 12A-1.061", "florida/rules/12A-1.061.txt", "lowest number of transient accommodations continuously rented at that structure"⟩

private def exactRent : Condition :=
  ⟨"I am using exact rent for the tourist tax. Treating major fractions as whole dollars can change the result by a cent.", "s. 125.0104(3)(c), Fla. Stat.", "florida/statutes/txt/ch125.txt", "each dollar and major fraction of each dollar of the total consideration"⟩

private def beachExemptions : Condition :=
  ⟨"No government, nonprofit, permanent residence, long lease, hospital, school lunch or section 212.03 exemption applies.", "Miami Beach resort tax guide (2024)", "miami-dade/pubs/miamibeach-resort-tax-2024.txt", "Federal, state or city governments, or any agency thereof"⟩

private def balExemptions : Condition :=
  ⟨"No government, nonprofit, long lease or other item 4 exemption applies apart from the minimum tested here.", "Bal Harbour resort tax packet (2023)", "miami-dade/pubs/balharbour-btr-2023.txt", "Any transaction involving total rent or sales price of less than fifty (.50¢) cents, or any rents collected under a written lease for a period longer than six (6) consecutive months. b) Sales to Federal, State and City governments, or any agency thereof."⟩

private def surfExemptions : Condition :=
  ⟨"No government, nonprofit, long lease or other section 70-110 exemption applies apart from the minimum tested here.", "Surfside Town Code s. 70-110", "miami-dade/ordinances/surfside-charter-69A.txt", "Federal, state or town governments, or any agency thereof"⟩

private def alcoholLicense : Condition :=
  ⟨"This location is licensed to serve alcohol on site, outside a hotel, motel, veterans’ organization or exempt resort city.", "s. 212.0306(1)(b), (2), Fla. Stat.", "florida/statutes/txt/ch212.txt", "licensed by the state to sell alcoholic beverages for consumption on the premises, except for hotels and motels"⟩

private def deedExchange : Condition :=
  ⟨"I used fair market value for a taxable exchange and accounted for any nominal consideration recited in the deed.", "Fla. Admin. Code 12B-4.012", "florida/rules/12B-4.012.txt", "consideration is equal to the fair market value of the real property interest being transferred"⟩

private def deedLocation : Condition :=
  ⟨"The property is in Miami-Dade, wherever the document was signed or delivered.", "Florida Department of Revenue, Documentary Stamp Tax", "miami-dade/pubs/dor-docstamp.txt", "Regardless of where the deed or other document is signed and delivered"⟩

private def foreclosureBid : Condition :=
  ⟨"For a judicial foreclosure certificate I used the winning bid alone.", "s. 201.02(9), Fla. Stat.", "florida/statutes/txt/ch201.txt", "based solely on the amount of the highest and best bid"⟩

private def deedExemptions : Condition :=
  ⟨"No qualifying spousal homestead, partnership or other section 201.02 exemption applies.", "s. 201.02, Fla. Stat.", "florida/statutes/txt/ch201.txt", "only consideration for the transfer or conveyance is the amount of a mortgage or other lien"⟩

private def cooperativeHome : Condition :=
  ⟨"I counted a cooperative unit as a residence only where the corporation owns the land or holds a lease originally exceeding 98 years.", "s. 201.031(1), Fla. Stat.", "florida/statutes/txt/ch201.txt", "proprietary interest in a corporation owning a fee or a leasehold initially in excess of 98 years"⟩

private def surtaxSunset : Condition :=
  ⟨"This transfer predates the October 1, 2031 surtax repeal.", "s. 125.0167, Fla. Stat.", "florida/statutes/txt/ch125.txt", "Repealed October 1, 2031"⟩

private def utilityDate : Condition :=
  ⟨"I confirmed that the November 24, 2026 state table rate was in force locally on the purchase date.", "Florida Department of Revenue, Municipal Public Service Tax Database", "miami-dade/pubs/dor-mpst-table.txt", "Public Service Taxed | Tax Rate | Effective Date | Repeal Date"⟩

private def utilityExemption : Condition :=
  ⟨"No government, exclusive church use or other public body exemption applies.", "s. 166.231(5), Fla. Stat.", "florida/statutes/txt/ch166.txt", "this state, and all counties, school districts, and municipalities of the state"⟩

private def industrialRelief : Condition :=
  ⟨"No local industrial production exemption or reduced rate applies.", "s. 166.231(6), Fla. Stat.", "florida/statutes/txt/ch166.txt", "uses the electricity or gas directly in industrial manufacturing, processing, compounding, or a production process"⟩

private def farmRelief : Condition :=
  ⟨"No local agricultural exemption applies.", "s. 166.231(4)(b), Fla. Stat.", "florida/statutes/txt/ch166.txt", "or fuel oil for agricultural purposes"⟩

private def utilityFuel : Condition :=
  ⟨"This is not a utility purchase for resale or generating electricity.", "s. 166.231(4)(a), Fla. Stat.", "florida/statutes/txt/ch166.txt", "by a public or private utility, either for resale or for use as fuel in the generation of electricity"⟩

private def oilCeiling : Condition :=
  ⟨"Where oil is taxed, the underlying general service rate is 10%, so the full four-cent ceiling applies.", "s. 166.231(2), Fla. Stat.", "florida/statutes/txt/ch166.txt", "maximum tax on fuel oil shall bear the same proportion to 4 cents"⟩

def miamiDadeLocal : List (String × List Condition) :=
  [("ProfessionalSportsTax",
    [timeshareRent,
     requiredCharges,
     lodgingExemption,
     roomBlocks]),
   ("TouristDevelopmentTax",
    [timeshareRent,
     requiredCharges,
     lodgingExemption,
     roomBlocks,
     exactRent]),
   ("ConventionDevelopmentTax",
    [⟨"For timeshares I included taxable licenses and rentals and excluded estate purchases and exempt owner stays.", "s. 212.0305(3), Fla. Stat.", "florida/statutes/txt/ch212.txt", "Consideration paid for the purchase of a timeshare license"⟩,
     requiredCharges,
     lodgingExemption,
     roomBlocks]),
   ("LocalRoomTaxes",
    [requiredCharges,
     lodgingExemption,
     roomBlocks,
     exactRent]),
   ("AllRoomTaxes",
    [requiredCharges,
     lodgingExemption,
     roomBlocks,
     exactRent]),
   ("MiamiBeachResortTaxRooms",
    [beachExemptions,
     ⟨"This is a Miami Beach hotel, motel, rooming house or apartment house.", "Miami Beach, File/Pay Resort Tax", "miami-dade/pubs/miamibeach-resort-tax-page.txt", "rent of a room or rooms in any hotel, motel, rooming house or apartment house"⟩]),
   ("MiamiBeachResortTaxFood",
    [beachExemptions,
     ⟨"The sale took place in a Miami Beach restaurant, bar or nightclub.", "Miami Beach, File/Pay Resort Tax", "miami-dade/pubs/miamibeach-resort-tax-page.txt", "sold in any restaurant, bar, or nightclub"⟩]),
   ("BalHarbourResortTaxRooms",
    [balExemptions,
     ⟨"The accommodation is in a Bal Harbour hotel, motel or apartment house.", "Bal Harbour resort tax packet (2023)", "miami-dade/pubs/balharbour-btr-2023.txt", "Rentals of accommodations in any hotel, motel, or apartment house"⟩]),
   ("BalHarbourResortTaxFood",
    [balExemptions,
     ⟨"I excluded off-premises alcohol and qualifying scheduled home meal deliveries under $10.", "Bal Harbour resort tax packet (2023)", "miami-dade/pubs/balharbour-btr-2023.txt", "Sale of alcoholic beverages for consumption off the premises."⟩]),
   ("SurfsideResortTaxRooms",
    [surfExemptions,
     ⟨"I need the tax on the whole rental. Any installments will carry proportionate shares of that tax.", "Surfside Town Code s. 70-109(c)", "miami-dade/ordinances/surfside-charter-69A.txt", "a proportionate share of the tax shall be paid with each installment"⟩,
     ⟨"The room is in a Surfside hotel, motel or apartment house.", "Surfside Town Code s. 70-109(b)", "miami-dade/ordinances/surfside-charter-69A.txt", "every occupancy of a room or rooms in any hotel, motel, apartment house"⟩]),
   ("SurfsideResortTaxFood",
    [surfExemptions,
     ⟨"This Surfside restaurant or retail outlet must have a state restaurant or beverage license.", "Surfside Town Code s. 70-109(b)", "miami-dade/ordinances/surfside-charter-69A.txt", "required by law to be licensed by the State Hotel and Restaurant Commission or by the State Beverage Department"⟩,
     ⟨"I included takeout alcohol under the wording of the tax levy.", "Surfside Town Code s. 70-109(b)", "miami-dade/ordinances/surfside-charter-69A.txt", "consumption away from and/or within the environs of the business (take out)"⟩]),
   ("HomelessTaxNewBusinessMustContinue",
    [⟨"The establishment has completed its first 45 days of mandatory collection.", "s. 212.0306(2)(a)3., Fla. Stat.", "florida/statutes/txt/ch212.txt", "for 45 days commencing with its first day of business"⟩,
     alcoholLicense,
     ⟨"The first annual review has not yet taken effect. I skipped the first year-end if the establishment had operated fewer than 45 days.", "s. 212.0306(2)(a)3., Fla. Stat.", "florida/statutes/txt/ch212.txt", "less than 45 days as of the end of its first calendar year is exempt"⟩]),
   ("HomelessDomesticViolenceTax",
    [alcoholLicense]),
   ("HotelFoodBeverageTax",
    [⟨"These are taxable sales in a hotel or motel, including its restaurants, bars, catering and room service.", "Miami-Dade budget FY 2026–27, Appendix N", "miami-dade/pubs/budget-fy2026-27-volume-1.txt", "restaurants, coffee shops, snack bars, wet bars, night clubs, banquet halls, catering or room services"⟩]),
   ("CountyTouristTaxDealerCredit",
    [⟨"I am claiming the county allowance for taxable rentals, food or drinks under this article.", "Miami-Dade County Code s. 29-51.4, FY 2024–25 budget ordinance, item H", "miami-dade/ordinances/fy2024-25-agenda-item-h.txt", "consideration for rentals, leases, food, beverages or alcoholic beverages taxable under this article"⟩,
     ⟨"The county has not reduced the allowance for an incomplete return.", "Miami-Dade County Code s. 29-51.4, FY 2024–25 budget ordinance, item H", "miami-dade/ordinances/fy2024-25-agenda-item-h.txt", "may reduce the collection allowance by ten (10) percent or fifty dollars ($50.00), whichever is less"⟩,
     ⟨"I filed and paid on time, allowing the next working day postmark where applicable.", "Miami-Dade County Code s. 29-51.4, FY 2024–25 budget ordinance, item H", "miami-dade/ordinances/fy2024-25-agenda-item-h.txt", "returns shall be accepted if postmarked on the next succeeding work day"⟩]),
   ("BalHarbourResortTaxCommission",
    [⟨"I filed the return on time and the village received payment by the twentieth of the following month.", "Bal Harbour resort tax packet (2023)", "miami-dade/pubs/balharbour-btr-2023.txt", "the amount of tax collected and/or due is remitted to the Finance Department, Bal Harbour Village, on or before the 20th of the month following the close of each calendar month."⟩]),
   ("SurfsideResortTaxInterest",
    [⟨"I counted delinquency from the applicable due date, including shortened periods and immediate payment when business ends.", "Surfside Town Code s. 70-116", "miami-dade/ordinances/surfside-charter-69A.txt", "payments are due immediately upon cessation of business"⟩,
     ⟨"I included all unpaid tax, including amounts I failed to collect.", "Surfside Town Code s. 70-109(c)", "miami-dade/ordinances/surfside-charter-69A.txt", "regardless of the operator's collection deficiencies"⟩]),
   ("SurfsideResortTaxFraudPenalty",
    [⟨"I am adding the fraud charge separately from any late penalties.", "Surfside Town Code s. 70-117(c)", "miami-dade/ordinances/surfside-charter-69A.txt", "in addition to the penalties stated in subsections (a) and (b)"⟩,
     ⟨"The town manager determined that nonpayment was due to fraud.", "Surfside Town Code s. 70-117(c)", "miami-dade/ordinances/surfside-charter-69A.txt", "If the town manager determines that the nonpayment of any tax due under this article is due to fraud"⟩]),
   ("BalHarbourResortTaxFraudPenalty",
    [⟨"I am adding the fraud charge separately from any late penalties.", "Bal Harbour resort tax packet (2023), item 7(c)", "miami-dade/pubs/balharbour-btr-2023.txt", "in addition to the penalties stated In sub-paragraphs a & b"⟩,
     ⟨"The Finance Director determined that nonpayment was due to fraud.", "Bal Harbour resort tax packet (2023), item 7(c)", "miami-dade/pubs/balharbour-btr-2023.txt", "If the Finance Director determines that the non-payment of any resort Tax is due to fraud"⟩]),
   ("MiamiDadeDeedStateTax",
    [deedExchange,
     deedLocation,
     foreclosureBid,
     deedExemptions]),
   ("MiamiDadeDeedSurtax",
    [deedExchange,
     deedLocation,
     foreclosureBid,
     deedExemptions,
     ⟨"This document is taxable under section 201.02 and does not transfer only a single-family residence.", "s. 125.0167(1), Fla. Stat.", "florida/statutes/txt/ch125.txt", "Such surtax shall apply only to those documents taxable under s. 201.02"⟩,
     cooperativeHome,
     surtaxSunset]),
   ("MiamiDadeDeedTax",
    [deedExchange,
     deedLocation,
     foreclosureBid,
     deedExemptions,
     ⟨"This document is taxable under section 201.02 and I have checked whether only a single-family residence transfers.", "s. 125.0167(1), Fla. Stat.", "florida/statutes/txt/ch125.txt", "Such surtax shall apply only to those documents taxable under s. 201.02"⟩,
     cooperativeHome,
     surtaxSunset]),
   ("MiamiDadeLocalFuelTax",
    [⟨"These are 2026 Miami-Dade sales subject to the applicable Florida motor or diesel fuel tax.", "s. 336.025, Fla. Stat.", "florida/statutes/txt/ch336.txt", "motor fuel and diesel fuel sold in a county and taxed under the provisions"⟩]),
   ("MiamiDadeUtilityTaxElectricity",
    [utilityDate,
     utilityExemption,
     industrialRelief]),
   ("MiamiDadeUtilityTaxWater",
    [utilityDate,
     utilityExemption,
     ⟨"I selected the taxing jurisdiction after checking any pre-March 31, 2000 written agreement covering a regional development outside city limits.", "s. 166.231(1)(c), Fla. Stat.", "florida/statutes/txt/ch166.txt", "if agreed to in writing by the developer of such property and the municipality prior to March 31, 2000"⟩,
     ⟨"No consular exemption applies to this county water purchase.", "Miami-Dade Implementing Order 4-110", "miami-dade/pubs/IO-04-110.txt", "governmental agencies, houses of public worship and certain consulates"⟩]),
   ("MiamiDadeUtilityTaxNaturalGas",
    [utilityDate,
     utilityExemption,
     industrialRelief,
     farmRelief,
     utilityFuel]),
   ("MiamiDadeUtilityTaxPropane",
    [utilityDate,
     utilityExemption,
     industrialRelief,
     farmRelief]),
   ("MiamiDadeUtilityTaxManufacturedGas",
    [utilityDate,
     utilityExemption,
     industrialRelief,
     farmRelief,
     utilityFuel]),
   ("MiamiDadeUtilityTaxFuelOil",
    [utilityDate,
     utilityExemption,
     farmRelief,
     utilityFuel,
     oilCeiling]),
   ("MiamiDadeUtilityTaxFuelOilPerGallon",
    [utilityDate,
     utilityExemption,
     farmRelief,
     utilityFuel,
     oilCeiling,
     ⟨"I excluded aircraft fuel, aircraft propellant and fuel for internal combustion engines.", "s. 166.231(4)(a), Fla. Stat.", "florida/statutes/txt/ch166.txt", "the purchase of fuel oil or kerosene for use as an aircraft engine fuel or propellant or for use in internal combustion engines is exempt from taxation hereunder."⟩]),
   ("MiamiDadeLocalCommunicationsTax",
    [⟨"I allocated cross-boundary private lines under section 202.19, splitting separately billed segments between their two endpoints.", "s. 202.19, Fla. Stat.", "florida/statutes/txt/ch202.txt", "If any segment between two such channel termination points is separately billed, 50 percent of such charge"⟩,
     ⟨"This address is outside the direct-pay permit limit for inbound interstate service.", "s. 202.19(7), Fla. Stat.", "florida/statutes/txt/ch202.txt", "shall not exceed $25,000 per calendar year on communications services charges billed to a service address"⟩,
     ⟨"I included taxable connection and change charges and applied the bundled service rules to the taxable price.", "s. 202.11, Fla. Stat.", "florida/statutes/txt/ch202.txt", "The connection, movement, change, or termination of communications services"⟩,
     ⟨"The service originates or ends in Florida and is taxable at the selected Miami-Dade service address.", "s. 202.19, Fla. Stat.", "florida/statutes/txt/ch202.txt", "Originate or terminate in this state; and b. Are charged to a service address"⟩,
     ⟨"No direct government payment or other communications service exemption applies.", "s. 202.125, Fla. Stat.", "florida/statutes/txt/ch202.txt", "when payment is made directly to the dealer by the governmental entity"⟩]),
   ("MiamiDadeStormwaterFee",
    [⟨"This property is in unincorporated Miami-Dade or El Portal and the service period begins on or after October 1, 2025.", "Miami-Dade Implementing Order 4-87", "miami-dade/pubs/IO-04-87-stormwater.txt", "Unincorporated Miami-Dade County and Village of El Portal"⟩,
     ⟨"The property is developed.", "Miami-Dade Implementing Order 4-87", "miami-dade/pubs/IO-04-87-stormwater.txt", "all residential developed property and all non-residential developed property"⟩]),
   ("MiamiDadeWaterSewerConnectionCharge",
    [⟨"The Miami-Dade Water and Sewer Department serves this connection under the schedule effective October 1, 2026.", "Miami-Dade Implementing Order 4-110", "miami-dade/pubs/IO-04-110.txt", "Effective: 10/01/2026 MIAMI-DADE COUNTY IMPLEMENTING ORDER SCHEDULE OF RATES, FEES AND CHARGES FOR MIAMI-DADE WATER AND SEWER DEPARTMENT"⟩])]

end TaxKernel.Scope
