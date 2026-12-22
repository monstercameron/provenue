import TaxKernel.Common
/-! Conditions for the rules in `Florida/Industry.lean`, from the comparison with the blind lists. -/
namespace TaxKernel.Scope
open TaxKernel

private def pollutantOrigin : Condition :=
  ⟨"I produced or imported these goods in Florida or caused their import into Florida.", "s. 206.9935, Fla. Stat.", "florida/statutes/txt/ch206.txt", "producing in, importing into, or causing to be imported into this state"⟩

private def pollutantDefinition : Condition :=
  ⟨"I excluded liquefied petroleum gas, medicinal oils, waxes, personal care products and other items outside the pollutant definition.", "s. 206.9925(7), Fla. Stat.", "florida/statutes/txt/ch206.txt", "excludes liquefied petroleum gas, medicinal oils, and waxes"⟩

private def firstSale : Condition :=
  ⟨"This is the first taxable sale or removal. I excluded qualifying terminal transfers and gallon-for-gallon exchanges and loans.", "s. 206.9935(4), Fla. Stat.", "florida/statutes/txt/ch206.txt", "exchanges or loans, gallon-for-gallon"⟩

private def taxableSolvents : Condition :=
  ⟨"I excluded solvents consumed in making products that are not pollutants.", "s. 206.9941(4), Fla. Stat.", "florida/statutes/txt/ch206.txt", "Solvents consumed in the manufacture or production"⟩

private def exportRelief : Condition :=
  ⟨"I excluded qualifying first-storage exports and interstate or foreign vessel bunkering, and any other exports exempt from this component.", "s. 206.9941(2)–(3), (7), Fla. Stat.", "florida/statutes/txt/ch206.txt", "exported from the first storage facility"⟩

private def oilBarrel : Condition :=
  ⟨"Each barrel represents 42 US gallons at 60°F after subtracting water, sediment and other impurities.", "s. 211.01(1), Fla. Stat.", "florida/statutes/txt/ch211.txt", "42 U.S. gallons of 231 cubic inches per gallon, computed at a temperature of 60 degrees Fahrenheit, after deduction for the full percent of basic sediment, water, and other impurities"⟩

private def wellheadValue : Condition :=
  ⟨"I used the unrefined wellhead price or comparable market value for barter, missing wellhead sales or unrepresentative prices.", "s. 211.02(2), Fla. Stat.", "florida/statutes/txt/ch211.txt", "sale price or market price of a barrel of oil at the mouth of the well"⟩

private def floridaOil : Condition :=
  ⟨"This is commercial Florida production including royalties and excluding exempt onshore lease operations.", "s. 211.02, 211.027, Fla. Stat.", "florida/statutes/txt/ch211.txt", "severs oil in the state for sale, transport, storage, profit, or commercial use"⟩

private def citrusTrade : Condition :=
  ⟨"This Florida-grown fruit entered the primary channel of trade in Florida.", "s. 601.15, Fla. Stat.", "florida/statutes/txt/ch601.txt", "citrus fruit grown and placed into the primary channel of trade in this state"⟩

private def riskLocation : Condition :=
  ⟨"I verified each insured location against the taxing boundaries without relying on ZIP codes alone.", "Florida Form DR-908 instructions", "florida/pubs/dr908n.txt", "municipality. Do not use ZIP codes as a means of identifying"⟩

private def beerStrength : Condition :=
  ⟨"The malt beverage is at least 0.5% alcohol by volume and each container holds less than a gallon.", "s. 563.05, Fla. Stat.", "florida/statutes/txt/ch563.txt", "malt beverages containing 0.5 percent or more of alcohol by volume"⟩

private def militaryBeer : Condition :=
  ⟨"I excluded qualifying military exchange sales.", "s. 563.05, Fla. Stat.", "florida/statutes/txt/ch563.txt", "post exchanges, ship service stores, and base exchanges located in military"⟩

def floridaIndustry : List (String × List Condition) :=
  [("FloridaPollutantsTax",
    [pollutantOrigin,
     pollutantDefinition,
     firstSale,
     taxableSolvents,
     ⟨"The ordinary 2026 rates are in force, with no suspension or extraordinary coastal levy.", "s. 206.9935(1)(b), Fla. Stat.", "florida/statutes/txt/ch206.txt", "balance in the Coastal Protection Trust Fund equals or exceeds $50 million"⟩]),
   ("FloridaWaterQualityTax",
    [pollutantOrigin,
     pollutantDefinition,
     firstSale,
     exportRelief,
     taxableSolvents]),
   ("FloridaInlandProtectionTax",
    [pollutantOrigin,
     pollutantDefinition,
     firstSale,
     exportRelief,
     ⟨"I excluded residual oils 5 and 6, eligible marine fuel, asphalt oil, petrochemical feedstocks, pesticides, ammonia, chlorine, solvents, lubricants and other exempt products.", "s. 206.9941, Fla. Stat.", "florida/statutes/txt/ch206.txt", "grades No. 5 and No. 6 residual oils"⟩,
     ⟨"The balance excludes required reserves and reflects an effective rate change after notice, observing the six-month minimum unless a higher rate applies.", "s. 206.9935(3)(b), Fla. Stat.", "florida/statutes/txt/ch206.txt", "Any change in the tax rate shall be effective for a minimum of 6 months, unless the unobligated balance of the fund requires that a higher rate be levied."⟩]),
   ("FloridaPerchloroethyleneTax",
    [⟨"This sale or import is for a Florida drycleaning facility.", "s. 376.75, Fla. Stat.", "florida/statutes/txt/ch376.txt", "to a drycleaning facility located in this state or the import of perchloroethylene into this state by a drycleaning facility"⟩,
     ⟨"The facility uses drycleaning solvents, including in laundry operations, and has never operated as a uniform rental or linen supply company.", "s. 376.301(15), Fla. Stat.", "florida/statutes/txt/ch376.txt", "includes laundry facilities that use drycleaning solvents"⟩]),
   ("FloridaOilTax",
    [oilBarrel,
     wellheadValue,
     floridaOil]),
   ("FloridaTieredOilTax",
    [oilBarrel,
     wellheadValue,
     floridaOil,
     ⟨"I counted only incremental qualified tertiary production or new wells starting after July 1, 2012 in fields discovered before 1981.", "s. 211.02(3)–(4), Fla. Stat.", "florida/statutes/txt/ch211.txt", "excess barrels of oil produced, or estimated to be produced"⟩]),
   ("FloridaGasProductionTax",
    [⟨"I counted Florida gas sold or used by the producer during the month.", "s. 211.025, Fla. Stat.", "florida/statutes/txt/ch211.txt", "gas produced and sold or used by a producer during the month"⟩,
     ⟨"I excluded exempt onshore gas used on the producing lease, returned underground in the field, or vented or flared without sale.", "s. 211.027, Fla. Stat.", "florida/statutes/txt/ch211.txt", "lease operations on the lease or unit where produced"⟩]),
   ("FloridaSulfurProductionTax",
    [⟨"I am using the Department of Revenue’s published sulfur rate despite the difference between its base rate and the statutory $2.71 per long ton.", "s. 211.026(2), Fla. Stat.", "florida/statutes/txt/ch211.txt", "The sulfur base rate shall be $2.71 per long ton."⟩,
     ⟨"I recovered sulfur from hydrogen sulfide in Florida oil or gas well production.", "s. 211.026, Fla. Stat.", "florida/statutes/txt/ch211.txt", "from the hydrogen sulfide gas contained in oil or gas production from a well"⟩,
     ⟨"I measured marketable molten elemental sulfur and used the tax period when the source gas was severed.", "s. 211.026, Fla. Stat.", "florida/statutes/txt/ch211.txt", "in its molten, elemental state"⟩]),
   ("FloridaSolidMineralsTax",
    [⟨"I extracted the minerals commercially from Florida soil or water.", "s. 211.30, Fla. Stat.", "florida/statutes/txt/ch211.txt", "extraction or withdrawal from the soil or water of this state"⟩,
     ⟨"I excluded eligible government sales, sales-taxed material, reclamation and direct farm use under section 211.3108.", "s. 211.3108, Fla. Stat.", "florida/statutes/txt/ch211.txt", "sold to governmental agencies in this state"⟩,
     ⟨"The mineral is neither phosphate rock nor a heavy mineral.", "s. 211.31, Fla. Stat.", "florida/statutes/txt/ch211.txt", "except phosphate rock and heavy minerals"⟩]),
   ("FloridaMineralTonnageTax",
    [⟨"This is Florida phosphate rock or a heavy mineral from sand deposits with specific gravity of at least 2.8, severed in 2026.", "s. 211.30(9)–(10), Fla. Stat.", "florida/statutes/txt/ch211.txt", "“Heavy minerals” means those minerals found in conjunction with sand deposits which have a specific gravity of not less than 2.8."⟩,
     ⟨"I excluded any exempt output, including heavy minerals severed solely for direct agricultural application.", "s. 211.3108, Fla. Stat.", "florida/statutes/txt/ch211.txt", "Solid minerals, except phosphate rock, which are severed solely for direct application in agricultural uses."⟩]),
   ("MiamiDadeLakeBeltFee",
    [⟨"My business extracts this limerock or sand within the statutory Miami-Dade Lake Belt boundaries.", "s. 373.41492, Fla. Stat.", "florida/statutes/txt/ch373.txt", "east one-half of sections 24 and 25 and all of sections 35 and 36, Township 53 South, Range 39 East"⟩,
     ⟨"I excluded material used within the mine where it was extracted.", "s. 373.41492, Fla. Stat.", "florida/statutes/txt/ch373.txt", "used within the mine from which the limerock or sand is extracted"⟩]),
   ("FloridaEvergladesFarmTax",
    [⟨"The property lies within the statutory Everglades Agricultural Area.", "s. 373.4592, Fla. Stat.", "florida/statutes/txt/ch373.txt", "DEFINITION OF EVERGLADES AGRICULTURAL AREA"⟩,
     ⟨"I hold a taxable interest in property classified as agricultural under chapter 193.", "s. 373.4592(6), Fla. Stat.", "florida/statutes/txt/ch373.txt", "classified as agricultural under the provisions of chapter 193"⟩,
     ⟨"This payment is unaffected by a current or prior one-year deferral for a declared vegetable crop disaster.", "s. 373.4592, Fla. Stat.", "florida/statutes/txt/ch373.txt", "deferred for a period of 1 year"⟩]),
   ("FloridaBasinFarmTax",
    [⟨"This payment is unaffected by a current or prior one-year deferral for a declared vegetable crop disaster.", "s. 373.4592, Fla. Stat.", "florida/statutes/txt/ch373.txt", "shall be deferred for a period of 1 year"⟩,
     ⟨"I hold a taxable interest in C-139 Basin land classified as agricultural for a November 2014 or later notice.", "s. 373.4592(7), Fla. Stat.", "florida/statutes/txt/ch373.txt", "All real property located within the C-139 Basin that is classified as agricultural"⟩]),
   ("FloridaCitrusAssessmentByWeight",
    [citrusTrade]),
   ("FloridaCitrusAssessment",
    [citrusTrade]),
   ("FloridaInsurancePremiumTax",
    [⟨"The insurance covers Florida property, persons, risks or performance.", "s. 624.509(1), Fla. Stat.", "florida/statutes/txt/ch624.txt", "covering property, subjects, or risks located, resident, or to be performed in this state"⟩,
     ⟨"I excluded exempt receipts and separately taxed wet marine and transportation premiums.", "s. 624.509(1), Fla. Stat.", "florida/statutes/txt/ch624.txt", "except as to wet marine and transportation insurance taxed under s. 624.510"⟩]),
   ("FloridaInsurerSalaryCredit",
    [⟨"I counted eligible salaries for Florida-based employees covered by chapter 443, with insurance activities documented where required.", "s. 624.509(5), Fla. Stat.", "florida/statutes/txt/ch624.txt", "employees located or based within this state and who are covered by the provisions of chapter 443"⟩,
     ⟨"Any affiliated group election was made by August 1, 2005 and any service company allocation meets the special eligibility and record requirements.", "s. 624.509(5), Fla. Stat.", "florida/statutes/txt/ch624.txt", "must make such election on or before August 1, 2005"⟩]),
   ("FloridaFireMarshalAssessment",
    [⟨"The fire policies cover property in Florida.", "s. 624.515(1), Fla. Stat.", "florida/statutes/txt/ch624.txt", "on policies of fire insurance issued by it and insuring property in this state"⟩]),
   ("FloridaCommercialFireSurcharge",
    [⟨"These are fire, allied lines or multiperil policies on Florida commercial property.", "s. 624.515(2), Fla. Stat.", "florida/statutes/txt/ch624.txt", "a policy of fire, allied lines, or multiperil insurance insuring commercial property located in this state"⟩,
     ⟨"I included qualifying tornado, windstorm, hail, sprinkler and water damage coverage even without a separate fire charge.", "s. 624.515(2), Fla. Stat.", "florida/statutes/txt/ch624.txt", "the risks of tornado, windstorm, hail, sprinkler or water damage"⟩]),
   ("FloridaFirefighterPremiumTax",
    [⟨"The locality adopted the pension premium tax by ordinance.", "s. 175.101, Fla. Stat.", "florida/statutes/txt/ch175.txt", "after the passage of an ordinance"⟩,
     riskLocation,
     ⟨"I assigned overlapping or consolidated coverage to the qualifying fire service provider.", "s. 175.101, Fla. Stat.", "florida/statutes/txt/ch175.txt", "shall be given to the fire service provider"⟩]),
   ("FloridaPolicePremiumTax",
    [⟨"The locality adopted the pension premium tax by ordinance.", "s. 185.08, Fla. Stat.", "florida/statutes/txt/ch185.txt", "after the passing of an ordinance assessing and imposing the tax"⟩,
     riskLocation,
     ⟨"For a consolidated government I included only property receiving its police protection.", "s. 185.08, Fla. Stat.", "florida/statutes/txt/ch185.txt", "provided the properties are being provided with police protection services by the consolidated government"⟩]),
   ("FloridaCompAdministrationAssessment",
    [⟨"I am a carrier writing Florida workers’ compensation coverage or a covered self-insurer.", "s. 440.51, Fla. Stat.", "florida/statutes/txt/ch440.txt", "among the carriers writing compensation insurance in the state and self-insurers"⟩]),
   ("FloridaSpecialDisabilityAssessment",
    [⟨"I am a covered workers’ compensation insurer, assessable mutual or self-insurer.", "s. 440.49, Fla. Stat.", "florida/statutes/txt/ch440.txt", "the assessable mutuals as defined in s. 628.6011, and the self-insurers under this chapter"⟩]),
   ("FloridaCigaretteTax",
    [⟨"This is a taxable Florida cigarette transaction.", "s. 210.02, Fla. Stat.", "florida/statutes/txt/ch210.txt", "sale, receipt, purchase, possession, consumption, handling, distribution, and use of cigarettes in this state"⟩,
     ⟨"I excluded authorized manufacturer sample packages taxed by the unit.", "s. 210.04(9), Fla. Stat.", "florida/statutes/txt/ch210.txt", "The surcharge and tax on cigarettes in sample packages shall be based on a unit"⟩,
     ⟨"I excluded exempt military distributions, qualifying charity distributions to veterans’ hospital patients and other exempt cigarettes.", "s. 210.04, Fla. Stat.", "florida/statutes/txt/ch210.txt", "to bona fide patients in regularly established government veterans’ hospitals in Florida"⟩]),
   ("FloridaCigaretteStampDiscount",
    [⟨"I am an agent or wholesaler buying stamps from the division.", "s. 210.05, Fla. Stat.", "florida/statutes/txt/ch210.txt", "Whenever the division shall sell and deliver to any such agent or wholesaler any such stamps"⟩,
     ⟨"I do not sell or deal in candy resembling drug paraphernalia.", "s. 210.05(3), Fla. Stat.", "florida/statutes/txt/ch210.txt", "who sells or deals in any form of candy which resembles drug paraphernalia"⟩]),
   ("FloridaTobaccoProductsTax",
    [⟨"I am a distributor counting only taxable products first brought in, made for sale here or shipped to Florida retailers.", "s. 210.30(1), Fla. Stat.", "florida/statutes/txt/ch210.txt", "Such tax shall be imposed at the time the distributor: (a) Brings or causes to be brought into this state from without the state tobacco products for sale;"⟩,
     ⟨"Florida has not previously imposed the tax on these products.", "s. 210.30(3), Fla. Stat.", "florida/statutes/txt/ch210.txt", "Any tobacco product with respect to which a tax has once been imposed under this part shall not again be subject to tax under this part."⟩,
     ⟨"Florida has not previously imposed the surcharge on these products.", "s. 210.276(3), Fla. Stat.", "florida/statutes/txt/ch210.txt", "Any tobacco product with respect to which a surcharge has once been imposed under this section is not again subject to surcharge under this section."⟩,
     ⟨"I excluded out-of-state shipments for use or sale elsewhere and exempt military and charitable distributions.", "s. 210.276(1), (5), 210.30(5), Fla. Stat.", "florida/statutes/txt/ch210.txt", "The exemptions provided for cigarettes under s. 210.04(4) shall also apply to tobacco products under this part."⟩]),
   ("FloridaVehicleWarrantyFee",
    [⟨"I collect at the sale or lease signing as a motor vehicle dealer or leasing business.", "s. 681.117(1), Fla. Stat.", "florida/statutes/txt/ch681.txt", "from the consumer at the consummation of the sale of a motor vehicle or at the time of entry into a lease agreement for a motor vehicle"⟩,
     ⟨"I counted only covered consumers, including qualifying personal or family buyers and lessees, eligible transferees and those independently entitled to enforce the warranty.", "s. 681.102(4), Fla. Stat.", "florida/statutes/txt/ch681.txt", "any other person entitled by the terms of the warranty to enforce the obligations of the warranty."⟩,
     ⟨"Anyone qualifying solely as a lessee has a lease-purchase agreement or a written lease of at least one year making the lessee responsible for repairs.", "s. 681.102(10), Fla. Stat.", "florida/statutes/txt/ch681.txt", "any consumer who leases a motor vehicle for 1 year or more pursuant to a written lease agreement which provides that the lessee is responsible for repairs to such motor vehicle or any consumer who leases a motor vehicle pursuant to a lease-purchase agreement."⟩,
     ⟨"These are covered new Florida vehicles. Demonstrators and leased vehicles have the required warranty or lessee repair responsibility. I excluded motorcycles, off-road vehicles and other statutory exclusions.", "s. 681.102(14), Fla. Stat.", "florida/statutes/txt/ch681.txt", "includes a recreational vehicle or a vehicle used as a demonstrator or leased vehicle if a manufacturer’s warranty was issued as a condition of sale, or the lessee is responsible for repairs"⟩]),
   ("FloridaDealerPlateTax",
    [⟨"I am a motor vehicle dealer required to purchase plates under section 320.08(12). Each plate counts once for the year purchased.", "s. 212.0601(1), Fla. Stat.", "florida/statutes/txt/ch212.txt", "Each motor vehicle dealer who is required by s. 320.08(12) to purchase one or more dealer license plates shall pay an annual use tax of $27 for each dealer license plate purchased under that subsection"⟩]),
   ("FloridaBeverageTax",
    [⟨"I excluded liquor sold to post exchanges, ship service stores and base exchanges on Florida military, naval or air force reservations.", "s. 565.12(3), Fla. Stat.", "florida/statutes/txt/ch565.txt", "The excise taxes required to be paid by this section are not required to be paid upon any alcoholic beverage sold to a post exchange, ship service store, or base exchange located in a military, naval, or air force reservation within this state."⟩,
     militaryBeer,
     ⟨"Any wine coolers meet the statutory wine, carbonated water, flavoring and preservative requirements and contain 1% through 6% alcohol by volume.", "s. 564.06(5), Fla. Stat.", "florida/statutes/txt/ch564.txt", "1 to 6 percent alcohol content by volume"⟩,
     ⟨"I excluded exempt wine sales to military exchanges and other exempt wine sales.", "s. 564.06, Fla. Stat.", "florida/statutes/txt/ch564.txt", "sold to a post exchange, ship service store, or base exchange"⟩]),
   ("FloridaBeerMetricContainerTax",
    [beerStrength,
     militaryBeer]),
   ("FloridaBeerContainerTax",
    [beerStrength,
     militaryBeer]),
   ("FloridaDistributorAllowance",
    [⟨"I am a distributor keeping the required records and paying on time.", "s. 210.55, Fla. Stat.", "florida/statutes/txt/ch210.txt", "if the tax is delinquent at the time of payment"⟩,
     ⟨"No incomplete tobacco return reduction applies to this allowance.", "s. 210.55, Fla. Stat.", "florida/statutes/txt/ch210.txt", "10 percent or $50, whichever is less"⟩]),
   ("FloridaBreakageDeduction",
    [⟨"I am a distributor claiming ordinary warehouse breakage, spoilage, evaporation or expiration losses.", "s. 561.1215, Fla. Stat.", "florida/statutes/txt/ch561.txt", "unsellable through warehouse breakage, spoliation, evaporation, or expiration"⟩,
     ⟨"For beer I elected the percentage method this calendar year and confirmed it remains valid after any license transfer or complete ownership change.", "s. 561.1215(1)(b), Fla. Stat.", "florida/statutes/txt/ch561.txt", "unless the license is transferred or 100 percent of the stock is sold to a new owner"⟩]),
   ("FloridaSlotMachineTax",
    [⟨"I am a licensed Florida pari-mutuel slot machine operator.", "s. 551.102, Fla. Stat.", "florida/statutes/txt/ch551.txt", "a pari-mutuel permitholder who holds a license issued by the commission pursuant to this chapter"⟩]),
   ("FloridaSlotMachineYearlyFees",
    [⟨"I confirmed the $2 million license fee schedule applies despite the preceding $3 million provision.", "s. 551.106(1)(a), Fla. Stat.", "florida/statutes/txt/ch551.txt", "a nonrefundable license fee of $3 million for the succeeding 12 months of licensure. The licensee must pay the commission a nonrefundable license fee of $2 million for the succeeding 12 months of licensure."⟩,
     ⟨"This is an annual renewal, not the initial application.", "s. 551.106(1)(a), Fla. Stat.", "florida/statutes/txt/ch551.txt", "Upon submission of the initial application for a slot machine license"⟩,
     ⟨"Any thoroughbred exemption is for a compliant permitholder renewing from July 1, 2025.", "s. 551.106(1)(a), Fla. Stat.", "florida/statutes/txt/ch551.txt", "each thoroughbred permitholder in compliance with this chapter is not required to pay an annual license fee"⟩,
     ⟨"Any other exemption starts July 2026 and requires a valid January 1, 2026 license, constitutional live racing prohibition and at least two Seminole casinos in the county.", "s. 551.106(1)(a), Fla. Stat.", "florida/statutes/txt/ch551.txt", "where the Seminole Tribe of Florida operates at least two casinos, is exempt from paying the annual license fee pursuant to this subsection"⟩]),
   ("FloridaCardroomAdmissionTax",
    [⟨"The cardroom charges separate admission.", "s. 849.086, Fla. Stat.", "florida/statutes/txt/ch849.txt", "shall apply only if a separate admission fee is charged for entry to the cardroom facility"⟩]),
   ("FloridaCardroomTableFee",
    [⟨"The applicant holds a qualifying pari-mutuel permit and license.", "s. 849.086(5), Fla. Stat.", "florida/statutes/txt/ch849.txt", "A cardroom license may only be issued to a licensed pari-mutuel permitholder"⟩]),
   ("FloridaFractionalAircraftTax",
    [⟨"This Florida sale or use is under a fractional aircraft ownership program.", "s. 212.0597, Fla. Stat.", "florida/statutes/txt/ch212.txt", "sale or use in this state of a fractional ownership interest in aircraft pursuant to a fractional aircraft ownership program"⟩,
     ⟨"The program manager bought, sold or approved the transfer of this share.", "s. 212.0597, Fla. Stat.", "florida/statutes/txt/ch212.txt", "if the fractional ownership interest is transferred upon the approval of the program manager"⟩]),
   ("FloridaAsphaltTax",
    [⟨"I manufactured the asphalt for my own use.", "s. 212.06, Fla. Stat.", "florida/statutes/txt/ch212.txt", "asphalt manufactured for one’s own use"⟩]),
   ("FloridaCommunicationsAllowance",
    [⟨"I chose the full allowance only for a department database, a certified dealer or vendor database, or compliant enhanced ZIP code assignment.", "s. 202.22(1), (6), Fla. Stat.", "florida/statutes/txt/ch202.txt", "as set forth in paragraph (1)(a), paragraph (1)(b), or paragraph (1)(c)"⟩,
     ⟨"I filed on time and paid the tax included here on time.", "s. 202.28(1), Fla. Stat.", "florida/statutes/txt/ch202.txt", "if the required tax return or tax is delinquent at the time of payment"⟩,
     ⟨"I excluded the delinquent share and the department has not denied the allowance for an incomplete return.", "s. 202.28, Fla. Stat.", "florida/statutes/txt/ch202.txt", "limited to the percentage of the total tax due which was delinquent"⟩]),
   ("FloridaStorageTankFee",
    [⟨"This is not a bulk product facility.", "s. 376.303, Fla. Stat.", "florida/statutes/txt/ch376.txt", "not to exceed $1,000 per tank"⟩,
     ⟨"I counted regulated tanks only, using 30 days from department notice for initial and replacement fees and July 1 for renewals.", "s. 376.303, Fla. Stat.", "florida/statutes/txt/ch376.txt", "for all storage systems regulated under this act"⟩,
     ⟨"I excluded from renewals nonresidential stationary tanks up to 110 gallons and agricultural tanks up to 550 gallons.", "s. 376.303, Fla. Stat.", "florida/statutes/txt/ch376.txt", "stationary tanks of 110 gallons or less at nonresidential locations and agricultural tanks of 550 gallons or less"⟩]),
   ("MiamiParkingSurcharge",
    [⟨"Miami voters approved the surcharge and the ordinance is in force.", "s. 166.271(1), Fla. Stat.", "florida/statutes/txt/ch166.txt", "subject to referendum approval by voters in the municipality"⟩,
     ⟨"This parking facility is within the city and open to the public.", "s. 166.271(1), Fla. Stat.", "florida/statutes/txt/ch166.txt", "parking facilities within the municipality which are open for use to the general public"⟩,
     ⟨"The facility is outside airports, seaports, county administration buildings and other excluded projects.", "s. 166.271(1), Fla. Stat.", "florida/statutes/txt/ch166.txt", "not airports, seaports, county administration buildings, or other projects"⟩,
     ⟨"The local collection brackets give the same result as rounding the percentage to the nearest cent for this charge.", "s. 166.271, Fla. Stat.", "florida/statutes/txt/ch166.txt", "should provide for brackets applicable to transactions subject to the surcharge"⟩])]

end TaxKernel.Scope
