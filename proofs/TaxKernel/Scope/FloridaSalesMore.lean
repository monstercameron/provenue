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
  [doc "rules/12C-2.005.txt" "A business or person leases Florida property from a government body, wherever the tenant is based" "Rule 12C-2.005(1), F.A.C." "regardless of domicile, who leases property from a governmental entity in this state",
   doc "pubs/TIP_26C02-01.txt" "Rent is due, and the property is undeveloped or used mainly as homes or for business" "TIP 26C02-01"
     "undeveloped or predominantly used for a residential or commercial purpose and rental payments are due",
   fla "196" "The tenant does not use the property for a public purpose, nor only for religious, charitable, scientific or literary work" "s. 196.199(2)(a)"
     "lessee serves or performs a governmental, municipal, or public purpose or function",
   fla "196" "The original lease was for less than 100 years without renewals, and the property was not financed with the bonds that make the tenant count as owner" "s. 196.199(7)"
     "originally leased for 100 years or more, exclusive of renewal options"]

def floridaSalesMore : List (String × List Condition) :=
  [("FloridaUseTax",
     [fla "212" "The item was bought to be used or stored in Florida and has come to rest here" "ss. 212.05(1)(b), 212.06(6)" "used, consumed, distributed, or stored for use or consumption in this state",
      fla "212" "The item was not used outside Florida for six months or longer before it was brought in" "s. 212.06(8)(a)" "for 6 months or longer before being imported into this state"]),
   ("FloridaServiceAndRentalTax",
     [fla "212" "For lodging: the guest is not a full-time student, on active military duty or a permanent resident, and has no written lease longer than six months" "s. 212.03(4) and (7)"
        "military personnel currently on active duty who reside in the facilities described in subsection (1)",
      fla "212" "For a service or parking: a protection service is used in Florida, and storage is not of a lawfully impounded vehicle" "ss. 212.05(1)(i), 212.03(6)(b)"
        "performed in this state but used outside this state are exempt from taxation.",
      fla "212" "For an admission: the event is not exempt, such as many events of schools, nonprofit groups or state parks" "s. 212.04(2)" "Fees for admission to state parks, including annual entrance passes.",
      fla "212" "For a warranty: it covers taxable goods, not real property or exempt goods" "s. 212.0506(3)"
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
     [fla "212" "The receipts are from playing games on machines worked by coins, tokens or the like, not from vending or washing machines" "s. 212.02(24)"
        "operated by coin, slug, token, coupon, or similar device for the purposes of entertainment or amusement.",
      doc "rules/12A-15.011.txt" "The receipts are what players pay, not rent for leasing a machine to somebody else" "Rule 12A-15.011(1), F.A.C." "the rate imposed in the county where the machine is located and operated by the lessee."]),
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
     [fla "212" "The power is not for a household or for exempt industrial or farm use; with an exemption neither part of the tax is due" "ss. 212.08(7)(j), 203.01(1)(a)3."
        "sales of utilities to residential households or owners of residential models",
      fla "212" "The surtax rate is that of the county where the power is used" "s. 212.054(3)(c)" "The consumer of utility services is located in the county."]),
   ("FloridaNewMobileHomeTax",
     [fla "212" "The home is a new mobile home as defined for motor vehicle titles, never before titled to a buyer" "s. 212.05(1)(n)" "has the same meaning as in s. 319.001.",
      fla "212" "The buyer does not resell the home" "s. 212.02(14)" "for any purpose other than for resale",
      fla "212" "The surtax rate is that of the county of the buyer's address on the registration" "s. 212.054(3)(a)2." "the purchaser resides, as identified on the registration or title documents for such property."]),
   ("FloridaBoatTax",
     [fla "212" "The boat is sold, used or repaired in Florida, also by a private seller; the surtax rate is that of the county of delivery" "ss. 212.05(1)(a), 212.054(3)" "Each occasional or isolated sale of an aircraft, boat, mobile home, or motor vehicle",
      fla "212" "The buyer is not a nonresident who takes the boat out of Florida within the time allowed, usually 10 days" "s. 212.05(1)(a)2."
        "the nonresident purchaser removes a nonqualifying boat or an aircraft from this state within 10 days",
      fla "212" "The boat is not merely docked in Florida for up to 20 days a year" "s. 212.08(7)(t)" "a boat upon which the state sales or use tax has not been paid is exempt from the use tax"]),
   ("FloridaCommercialRentTax",
     [doc "pubs/TIP_25A01-04.txt" "The rent is for commercial space such as an office, shop, warehouse or self-storage unit, not for lodging or parking" "TIP 25A01-04"
        "include rentals of commercial office or retail space, warehouses, and self-storage units."]),
   ("FloridaRemoteSellerMustRegister",
     [fla "212" "The sales are orders received outside Florida for goods that the seller has delivered into Florida" "s. 212.0596(1)(a)" "receives the order outside of this state",
      fla "212" "The seller does not exhibit at a Florida trade show or convention; an exhibitor registers for any remote sale" "s. 212.18(3)" "An exhibitor who makes a remote sale"]),
   ("FloridaRentalCarSurcharge",
     [fla "212" "From a rental company: the car is licensed for hire, made for fewer than nine passengers, rented for money without a change of owner, and not a free replacement" "s. 212.0606(2) and (7)"
        "licensed for hire and designed to carry fewer than nine passengers",
      fla "212" "Through a peer-to-peer program: the car is registered in Florida, made for fewer than nine passengers, and shared for money without a change of owner" "s. 212.0606(3)"
        "registered in this state and designed to carry fewer than nine passengers",
      fla "212" "By a car-sharing member: the service charges a membership or application fee and gives access by the hour, day and night, at places without staff" "s. 212.0606(1)"
        "requires the payment of an application fee or a membership fee",
      doc "rules/12A-16.002.txt" "The car is rented in Florida" "Rule 12A-16.002(5), F.A.C." "leased or rented outside Florida, the lease or rental is not subject"]),
   ("FloridaNewTireFee",
     [fla "403" "The tires are new tires for motor vehicles, not recapped, sold in Florida to the final user, alone or on a vehicle" "s. 403.718(1)" "retail sales of new motor vehicle tires within this state"]),
   ("FloridaPrepaidWirelessFee",
     [fla "365" "The service can call 911, is paid in advance, and is sold in units or dollars that expire or run down" "s. 365.172(3)(x)" "service must be paid for in advance and is sold in predetermined units or dollars",
      fla "365" "The sale is made in a Florida store, shipped to Florida, or made to a customer with a Florida address or number" "s. 365.172(9)(d)"
        "deemed to have occurred in the county of the consumer's shipping address when items are shipped to the consumer"]),
   ("FloridaLeaseholdValue", governmentLease), ("FloridaLeaseholdIntangibleTax", governmentLease)]
end TaxKernel.Scope
