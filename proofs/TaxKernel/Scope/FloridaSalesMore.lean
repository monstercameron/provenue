import TaxKernel.Common
/-! Conditions of the rules in `Florida/SalesMore.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
/-- A condition quoted from another archived Florida document. -/
private def doc (file text cite quote : String) : Condition := ⟨text, cite, "florida/" ++ file, quote⟩

private def posted (yes : Bool) : Condition :=
  if yes then doc "rules/12A-15.012.txt" "A posted notice tells customers that prices include the tax, and the tax is not shown separately on receipts" "Rule 12A-15.012(2)(b) and (3)(b), F.A.C."
    "puts the public on notice through the posting of price lists or signs prominently throughout the business establishment that tax is included in the total charge"
  else doc "rules/12A-15.012.txt" "Customers are not told that prices include the tax, and the tax is not shown separately on receipts" "Rule 12A-15.012(2)(a) and (3)(a), F.A.C."
    "does not put the public on notice that tax is included in the total charge"
private def noMixed : Condition := doc "rules/12A-15.012.txt" "The store sells packaged alcohol and no mixed drinks" "Rule 12A-15.012(2), F.A.C." "who sells package goods but does not sell mixed drinks"
private def mixed : Condition := doc "rules/12A-15.012.txt" "The dealer sells mixed drinks, with or without packaged alcohol" "Rule 12A-15.012(3), F.A.C." "sells mixed drinks or both mixed drinks and package goods"
private def governmentLease : List Condition :=
  [doc "pubs/TIP_26C02-01.txt" "This is the 2026 Form DR-601G return, for January 1 through December 31, 2026." "TIP 26C02-01"
     "The valuation factor table for the 2026 Governmental Leasehold Intangible Personal Property Tax Return (Form DR-601G) is provided below.",
   doc "rules/12C-2.005.txt" "A business or person leases Florida property from a government body, wherever the tenant is based" "Rule 12C-2.005(1), F.A.C." "regardless of domicile, who leases property from a governmental entity in this state",
   doc "pubs/TIP_26C02-01.txt" "Rent is due, and the property is undeveloped or used mainly as homes or for business" "TIP 26C02-01"
     "undeveloped or predominantly used for a residential or commercial purpose and rental payments are due",
   fla "196" "The tenant does not use the property for a public purpose, nor only for religious, charitable, scientific or literary work" "s. 196.199(2)(a)"
     "lessee serves or performs a governmental, municipal, or public purpose or function",
   ⟨"The original lease term before renewals is under 100 years.", "Fla. Stat. § 196.199(7)", "florida/statutes/txt/ch196.txt", "(7) Property which is originally leased for 100 years or more, exclusive of renewal options, or property which is financed, acquired, or maintained utilizing in whole or in part funds acquired through the issuance of bonds pursuant to parts II, III, and V of chapter 159, shall be deemed to be owned for purposes of this section."⟩,
   ⟨"The lease financing documents list no chapter 159 part II, III or V bonds for this property.", "Fla. Stat. § 196.199(7)", "florida/statutes/txt/ch196.txt", "(7) Property which is originally leased for 100 years or more, exclusive of renewal options, or property which is financed, acquired, or maintained utilizing in whole or in part funds acquired through the issuance of bonds pursuant to parts II, III, and V of chapter 159, shall be deemed to be owned for purposes of this section."⟩]

def floridaSalesMore : List (String × List Condition) :=
  [("FloridaUseTax",
     [fla "212" "The item was bought to be used or stored in Florida and has come to rest here" "ss. 212.05(1)(b), 212.06(6)" "used, consumed, distributed, or stored for use or consumption in this state",
      fla "212" "The item was not used outside Florida for six months or longer before it was brought in" "s. 212.06(8)(a)" "for 6 months or longer before being imported into this state"]),
   ("FloridaServiceAndRentalTax",
     [whenInput "kind" [2] <| ⟨"The guest is neither a full-time postsecondary student nor on active military duty.", "Fla. Stat. § 212.03(7)(a)", "florida/statutes/txt/ch212.txt", "(7)(a) Full-time students enrolled in an institution offering postsecondary education and military personnel currently on active duty who reside in the facilities described in subsection (1) shall be exempt from the tax imposed by this section. The department shall be empowered to determine what shall be deemed acceptable proof of full-time enrollment. The exemption contained in this subsection shall apply irrespective of any other provisions of this section. The tax levied by this section shall not apply to or be imposed upon or collected on the basis of rentals to any person who resides in any building or group of buildings intended primarily for lease or rent to persons as their permanent or principal place of residence."⟩,
      whenInput "kind" [2] <| ⟨"The property primarily serves transient guests.", "Fla. Stat. § 212.03(7)(c)", "florida/statutes/txt/ch212.txt", "(c) The rental of facilities, as defined in s. 212.02(10)(f), which are intended primarily for rental as a principal or permanent place of residence is exempt from the tax imposed by this chapter. The rental of such facilities that primarily serve transient guests is not exempt by this subsection. In the application of this law, or in making any determination against the exemption, the department shall consider the facility as primarily serving transient guests unless the facility owner makes a verified declaration on a form prescribed by the department that more than half of the total rental units available are occupied by tenants who have a continuous residence in excess of 3 months. The owner of a facility declared to be exempt by this paragraph must make a determination of the taxable status of the facility at the end of the owner’s accounting year using any consecutive 3-month period at least one month of which is in the accounting year. The owner must use a selected consecutive 3-month period during each annual redetermination. In the event that an exempt facility no longer qualifies for exemption by this paragraph, the owner must notify the department on a form prescribed by the department by the 20th day of the first month of the owner’s next succeeding accounting year that the facility no longer qualifies for such exemption. The tax levied by this section shall apply to the rental of facilities that no longer qualify for exemption under this paragraph beginning the first day of the owner’s next succeeding accounting year. The provisions of this paragraph do not apply to mobile home lots regulated under chapter 723."⟩,
      whenInput "kind" [2] <| ⟨"There is no continuous written lease longer than six months and this stay has not already passed six months of continuous residence.", "Fla. Stat. § 212.03(4)", "florida/statutes/txt/ch212.txt", "(4) The tax levied by this section shall not apply to, be imposed upon, or collected from any person who shall have entered into a bona fide written lease for longer than 6 months in duration for continuous residence at any one hotel, apartment house, roominghouse, tourist or trailer camp, or condominium, or to any person who shall reside continuously longer than 6 months at any one hotel, apartment house, roominghouse, tourist or trailer camp, or condominium and shall have paid the tax levied by this section for 6 months of residence in any one hotel, roominghouse, apartment house, tourist or trailer camp, or condominium. Notwithstanding other provisions of this chapter, no tax shall be imposed upon rooms provided guests when there is no consideration involved between the guest and the public lodging establishment. Further, any person who, on the effective date of this act, has resided continuously for 6 months at any one hotel, apartment house, roominghouse, tourist or trailer camp, or condominium, or, if less than 6 months, has paid the tax imposed herein until he or she shall have resided continuously for 6 months, shall thereafter be exempt, so long as such person shall continuously reside at such location. The Department of Revenue shall have the power to reform the rental contract for the purposes of this chapter if the rental payments are collected in other than equal daily, weekly, or monthly amounts so as to reflect the actual consideration to be paid in the future for the right of occupancy during the first 6 months."⟩,
      whenInput "kind" [1] <| fla "212" "The customer uses the service in Florida" "ss. 212.05(1)(i), 212.03(6)(b)"
        "performed in this state but used outside this state are exempt from taxation.",
      whenInput "kind" [3] <| fla "212" "This parking or storage charge did not arise from an impoundment ordered by public officials" "s. 212.03(6)(b)" "Charges for parking, docking, tie-down, or storage arising from a lawful impoundment are not subject to taxation under this subsection.",
      whenInput "kind" [4] <| fla "212" "The admission is for a commercial event outside a state park, with no school or nonprofit sponsor" "s. 212.04(2)" "Fees for admission to state parks, including annual entrance passes.",
      whenInput "kind" [0] <| fla "212" "The warranty covers movable goods sold with Florida sales tax, not a building or built-in fixture" "s. 212.0506(3)"
        "nor does it include such contracts or agreements covering tangible personal property which becomes a part of real property.",
      fla "212" "The surtax rate is that of the county of the event, or where the service, lodging or parking is provided" "s. 212.054(3)" "The event for which an admission is charged is located in the county."]),
   ("FloridaCashTotal", [fla "212" "The whole sale is paid in cash in person, and the penny is no longer made" "s. 212.12(10)(c)" "If the 1-cent piece is no longer in production"]),
   ("FloridaSalesTaxLatePenalty",
     [fla "213" "The state has not reduced the penalty, as it must for a first late return in 12 months with nothing else unpaid" "s. 213.21(10)"
        "has no noncompliant filing event in the immediately preceding 12-month period and no unresolved liability"]),
   ("FloridaUndisclosedSalesTaxPenalty",
     [fla "212" "Tax was left off a return, or no return showed it, by the due date" "s. 212.12(2)(b)" "fails to disclose the tax or fee on the return within the time required",
      fla "212" "The tax was not left off by fraud, and the state has not reduced the penalty" "s. 212.12(2)(d)" "a specific penalty of 100 percent of any unreported tax or fee."]),
   ("FloridaAmusementMachineTax",
     [fla "212" "Customers pay by coin, token or similar device for amusement or entertainment, including games, jukeboxes and movie viewers" "s. 212.02(24)"
        "operated by coin, slug, token, coupon, or similar device for the purposes of entertainment or amusement.",
      doc "rules/12A-15.011.txt" "The receipts are what customers pay, not rent for leasing a machine to somebody else" "Rule 12A-15.011(1), F.A.C." "the rate imposed in the county where the machine is located and operated by the lessee."]),
   ("FloridaVendingFoodTax",
     [fla "212" "The food or drinks are sold by a machine worked by coins, cards or the like" "s. 212.0515(1)(a)" "operated by coin, currency, credit card, slug, token, coupon, or similar device",
      doc "rules/12A-15.011.txt" "The records show food and drink sales separately from other goods in the same machine" "Rule 12A-15.011(2)(c), F.A.C." "the highest divisor rate must be used",
      fla "212" "The machine is not sponsored by a nonprofit organization with items at 25 cents or less" "s. 212.08(7)(z)" "food or drinks for human consumption sold for 25 cents or less"]),
   ("FloridaConcessionStandTax",
     [doc "rules/12A-15.010.txt" "The stand is at an arena, theater, fair, stadium or similar place where tax cannot practically be stated on each sale" "Rule 12A-15.010(1), F.A.C."
        "Concessionaires at arenas, auditoriums, carnivals, fairs, stadiums, theaters, and similar places of business",
      fla "212" "The receipts are not from games whose operator pays tax on 25% of receipts because of the prizes" "s. 212.05(1)(m)" "in lieu of paying tax on the cost price of such property, pay tax on 25 percent of the gross receipts"]),
   ("FloridaPackageStoreTaxIncluded", [noMixed, posted true]),
   ("FloridaMixedDrinksTaxIncluded", [mixed, posted true]),
   ("FloridaPackageStoreTax", [noMixed, posted false]),
   ("FloridaMixedDrinksTax", [mixed, posted false]),
   ("FloridaCommercialElectricityTax",
     [fla "212" "The meter serves business premises, not a household or residential model" "ss. 212.08(7)(j), 203.01(1)(a)3."
        "sales of utilities to residential households or owners of residential models",
      fla "212" "The surtax rate is that of the county where the power is used" "s. 212.054(3)(c)" "The consumer of utility services is located in the county."]),
   ("FloridaNewMobileHomeTax",
     [fla "212" "The title application identifies a new mobile home never titled to a buyer" "s. 212.05(1)(n)" "has the same meaning as in s. 319.001.",
      fla "212" "The buyer did not purchase the home for resale" "s. 212.02(14)" "for any purpose other than for resale",
      fla "212" "The surtax rate is that of the county of the buyer's address on the registration" "s. 212.054(3)(a)2." "the purchaser resides, as identified on the registration or title documents for such property."]),
   ("FloridaBoatTax",
     [whenInput "kind" [0] <| ⟨"No purchase or use receipt shows a sales or use tax due and paid on this boat in another state, a US territory or DC.", "Fla. Stat. § 212.06(7)", "florida/statutes/txt/ch212.txt", "(7) The provisions of this chapter do not apply in respect to the use or consumption of tangible personal property or services, or distribution or storage of tangible personal property for use or consumption in this state, upon which a like tax equal to or greater than the amount imposed by this chapter has been lawfully imposed and paid in another state, territory of the United States, or the District of Columbia. The proof of payment of such tax shall be made according to rules and regulations of the department. If the amount of tax paid in another state, territory of the United States, or the District of Columbia is not equal to or greater than the amount of tax imposed by this chapter, then the dealer shall pay to the department an amount sufficient to make the tax paid in the other state, territory of the United States, or the District of Columbia and in this state equal to the amount imposed by this chapter."⟩,
      fla "212" "The boat is sold, used or repaired in Florida, also by a private seller; the surtax rate is that of the county of delivery" "ss. 212.05(1)(a), 212.054(3)" "Each occasional or isolated sale of an aircraft, boat, mobile home, or motor vehicle",
      whenInput "kind" [0] <| fla "212" "The buyer is not a nonresident who takes the boat out of Florida within the time allowed, usually 10 days" "s. 212.05(1)(a)2."
        "the nonresident purchaser removes a nonqualifying boat or an aircraft from this state within 10 days",
      whenInput "kind" [0] <| fla "212" "The boat is not merely docked in Florida for up to 20 days a year" "s. 212.08(7)(t)" "a boat upon which the state sales or use tax has not been paid is exempt from the use tax"]),
   ("FloridaCommercialRentTax",
     [doc "pubs/TIP_25A01-04.txt" "The rent is for commercial space such as an office, shop, warehouse or self-storage unit, not for lodging or parking" "TIP 25A01-04"
        "include rentals of commercial office or retail space, warehouses, and self-storage units."]),
   ("FloridaRemoteSellerMustRegister",
     [fla "212" "The sales are orders received outside Florida for goods that the seller has delivered into Florida" "s. 212.0596(1)(a)" "receives the order outside of this state",
      fla "212" "The seller does not exhibit at a Florida trade show or convention; an exhibitor registers for any remote sale" "s. 212.18(3)" "An exhibitor who makes a remote sale"]),
   ("FloridaRentalCarSurcharge",
     [fla "212" "The car is designed for fewer than nine passengers" "s. 212.0606(2)-(4)" "designed to carry fewer than nine passengers",
      fla "212" "The customer pays for use without taking ownership" "s. 212.0606(2)-(4)" "for financial consideration and without transfer of the title",
      whenInput "kind" [0, 2] <| fla "212" "The car is licensed for hire" "s. 212.0606(2),(4)" "a motor vehicle that is licensed for hire",
      whenInput "kind" [0, 2] <| doc "rules/12A-16.002.txt" "This is not a motorcycle, moped, truck, trailer, camper, RV with living facilities or converted van" "Rule 12A-16.002(1)(c)"
        "does not include any motorcycle, moped, truck, truck trailer, travel trailer, camping trailer, recreational vehicle with living facilities, or van conversion",
      whenInput "kind" [1] <| doc "rules/12A-16.002.txt" "The shared car is registered in Florida" "Rule 12A-16.002(1)(f)" "and is registered in Florida",
      whenInput "kind" [1] <| doc "rules/12A-16.002.txt" "The shared car is neither a rental fleet car nor used for ridesharing or carpools" "Rule 12A-16.002(1)(f)" "does not include for-hire motor vehicles, as defined in paragraph (c), or motor vehicles used for ridesharing or carpools",
      whenInput "kind" [2] <| fla "212" "The membership agreement charges an application or membership fee" "s. 212.0606(1)(a)" "requires the payment of an application fee or a membership fee",
      whenInput "kind" [2] <| fla "212" "Members get automated access around the clock by the hour or less, without dedicated attendants or separate fuel or basic insurance fees" "s. 212.0606(1)(a)"
        "Only at locations that are not staffed by car-sharing service personnel employed solely for the purpose of interacting with car-sharing service members; 2. Twenty-four hours per day, 7 days per week; 3. Only through automated means, including, but not limited to, a smartphone application or an electronic membership card; 4. On an hourly basis or for a shorter increment of time; 5. Without a separate fee for refueling the motor vehicle; 6. Without a separate fee for minimum financial responsibility liability insurance"] ),
   ("FloridaNewTireFee",
     [fla "403" "The tires are new tires for motor vehicles, not recapped, sold in Florida to the final user, alone or on a vehicle" "s. 403.718(1)" "retail sales of new motor vehicle tires within this state"]),
   ("FloridaPrepaidWirelessFee",
     [fla "365" "The service can call 911, is paid in advance, and is sold in units or dollars that expire or run down" "s. 365.172(3)(x)" "service must be paid for in advance and is sold in predetermined units or dollars",
      fla "365" "The sale is made in a Florida store, shipped to Florida, or made to a customer with a Florida address or number" "s. 365.172(9)(d)"
        "deemed to have occurred in the county of the consumer's shipping address when items are shipped to the consumer"]),
   ("FloridaLeaseholdValue", governmentLease), ("FloridaLeaseholdIntangibleTax", governmentLease)]
end TaxKernel.Scope
