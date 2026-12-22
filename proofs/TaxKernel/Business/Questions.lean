import TaxKernel.Business.Plan
/-!
# What a plan asks before it answers

A rule carries conditions: facts that it cannot see and that must be true for its amount to be the tax. When a plan calls the rule, somebody has to ask. Here are the questions of the plans for a sale and for a property purchase, each
with the passage behind it. Each is an input with the values no, yes and "not stated". A question is asked only where its answer matters, which the plan decides by its other inputs.

* A question with a refusal: the plan answers only after a no. Yes, and no answer, are refused.
* A question without one: it decides whether one line is due. Yes and no are both fine; no answer is refused.

The questions ask for things that a seller or buyer knows or has on paper, not for a legal conclusion. `covers` names the conditions of the rules that a question stands for. `questionProblems` (Asked.lean) stops
`make generate` when a rule that one of these plans calls has a condition that nobody asks about.
-/
namespace TaxKernel.Business
open TaxKernel

/-- A fact that puts a case outside a plan. It is a question to the user, and the plan refuses the answer yes as well as no answer. `tools/lawcheck` compares the quote with the archived file. -/
structure ScopeQuestion where
  id : String
  group : String
  question : String
  /-- The sentence for the user when the answer is yes. Empty for a question that switches a line on or off. -/
  refusal : String
  cite : String
  source : String
  quote : String
  deriving Repr, Inhabited

/-- No, yes, or no answer. -/
def ScopeQuestion.input (q : ScopeQuestion) : Input := ⟨q.id, "choice:No,Yes,Not stated", 0, 2, q.question⟩
def ScopeQuestion.gateName (q : ScopeQuestion) : String := "ask" ++ String.ofList (match q.id.toList with | c :: cs => c.toUpper :: cs | [] => [])
def ScopeQuestion.switches (q : ScopeQuestion) : Bool := q.refusal.isEmpty

/-- A question about the conditions of the rules that a plan calls. -/
structure Question extends ScopeQuestion where
  /-- Further conditions of rules that this question stands for, each by its quote or by its text. The text is needed where a rule has two conditions with the same quote. -/
  covers : List String := []
  /-- The question checks a number that the user entered. No condition stands behind it, because the rule says the same in the text of its input. -/
  aboutInput : Bool := false
  deriving Repr, Inhabited

/-- Asks one question where `conds` hold. The value of the step is the answer, or 0 where the question does not matter. An unknown name gives a condition out of scope, which `wellFormed` rejects. -/
def askWhere (per : Period) (qs : List Question) (answers : List Expr) (id : String) (conds : List Cond) : B Expr :=
  match (qs.zip answers).find? fun x => Nat.beq (key x.1.id) (key id) with
  | some (q, e) => step { id := q.gateName, val := .amount e, per := per, conds := conds, guard := some ⟨0, if q.switches then 1 else 0⟩ }
  | none => step { id := id, val := .amount (.lit 0), per := per, conds := [cond .eq (.lit 0) 0] }

/-! ## One sale -/

def fs212 : String := "florida/statutes/txt/ch212.txt"
def rule061 : String := "florida/rules/12A-1.061.txt"
def balPacket : String := "miami-dade/pubs/balharbour-btr-2023.txt"

def saleQuestions : List Question :=
  [{ id := "otherRate", group := "What you sell", question := "Is any of it electricity, a new mobile home, or money paid to use a coin-operated amusement machine? Or does the customer run ships, trains or trucks between states and pay tax only for the miles in Florida?"
     refusal := "Florida taxes electricity, new mobile homes and amusement machines at rates of their own, not at 6%, and a carrier between states pays only for its share of miles in Florida. The calculator for one sale does not have these rules."
     cite := "s. 212.05(1)(e)1.c., (h), (n), Fla. Stat. (2026)", source := fs212, quote := "Electrical power or energy, except that the tax rate for charges for electrical power or energy is 4.35 percent."
     covers := ["[note 1](a)1.a. At the rate of 6 percent of the sales price of each item or article of tangible personal property when sold at retail in this state, computed on each taxable sale for the purpose of remitting the amount of tax due the state, and including each and every retail sale.",
       "ratio shall be applied each month to total purchases"] },
   { id := "elsewhere", group := "What you sell", question := "Do you deliver any of it, or do the work, outside Miami-Dade County? Or is it a car, a mobile home, or a boat with a trailer, and the buyer's address on the title is in another county?"
     refusal := "The surtax of the place of delivery applies, if it has one. This calculator has only Miami-Dade's."
     cite := "s. 212.054(3), Fla. Stat. (2026)", source := fs212, quote := "is delivered within the county."
     covers := ["Each occasional or isolated sale of an aircraft, boat, mobile home, or motor vehicle",
       "the service, or the tangible personal property representing the service is delivered within the county",
       "the residence address of the purchaser identified on the registration or title document for the mobile home or vehicle",
       "For the boat alone, delivery on the dealer invoice is in Miami-Dade",
       "For a boat with that trailer, both title or registration documents show the buyer lives in Miami-Dade"] },
   { id := "itemsWrong", group := "What you sell", question := "Is one of the prices the price of several separate things together? Or are two of the entries things that are normally sold in bulk, or that work only together? Or does one of the prices cover several payments of a rental?"
     refusal := "The county surtax stops at $5,000 for each item. Enter separate things separately, and things that are sold in bulk or work only together as one item. For a rental the limit counts for each payment, so enter each payment as one item."
     cite := "s. 212.054(2)(b)1.a., Fla. Stat. (2026)", source := fs212
     quote := "such items must be considered a single item for purposes of the $5,000 limitation when supported by a charge ticket, sales slip, invoice, or other tangible evidence of a single sale or rental."
     covers := ["such items must be considered a single item for purposes of the $5,000 limitation when supported by a charge ticket, sales slip, invoice, or other tangible evidence of a single sale or rental.",
       "normally sold in bulk or are items that, when assembled, comprise a working unit or part of a working unit",
       "first $5,000 of the lease or rental payment when the lease or rental payment is due"] },
   { id := "prepaid", group := "What you sell", question := "Is the item for more than $5,000 a prepaid calling card or prepaid minutes?"
     refusal := "Prepaid calling cards and minutes bear the county surtax on the whole price, also above $5,000."
     cite := "s. 212.054(2)(b)1., Fla. Stat. (2026)", source := fs212, quote := "However, charges for prepaid calling arrangements, as defined in s. 212.05(1)(e)1.a., shall be subject to the surtax." },
   { id := "exemptGuest", group := "The stay", question := "Is the guest a full-time college student, a soldier on active duty, or somebody who lives there as their permanent home? Or is the place a camp for migrant workers or run by a housing authority? Or is it an official stay that a government or a charity with a Florida exemption certificate pays, or that the federal government repays to its employee?"
     refusal := "Some or all taxes on rooms are not due for such a guest or place. Keep the guest's proof. If none is due, mark the sale as exempt."
     cite := "s. 212.03(7)(a), Fla. Stat. (2026)", source := fs212
     quote := "Full-time students enrolled in an institution offering postsecondary education and military personnel currently on active duty who reside in the facilities described in subsection (1) shall be exempt from the tax imposed by this section."
     covers := ["Full-time students enrolled in an institution offering postsecondary education and military personnel currently on active duty who reside in the facilities described in subsection (1) shall be exempt from the tax imposed by this section.",
       "any person who resides in any building or group of buildings intended primarily for lease or rent to persons as their permanent or principal place of residence.",
       "The operator is neither a migrant labor camp nor a public housing authority",
       "The guest file shows no documented official stay paid directly by government or billed directly to and paid by a charity or other organization with a Florida exemption certificate. This includes actual room costs reimbursed to federal employees, but excludes personal stays and personal payments later reimbursed by other employers."] },
   { id := "publicBuyer", group := "The customer", question := "Does a federal, state or city agency or a nonprofit organization pay? Or is it a room or a meal for patients of a hospital, or a meal for the pupils or teachers of a school?"
     refusal := "The city's resort tax is not due on such a sale. This calculator does not handle a sale that is exempt from the city's tax alone. If the customer's certificate frees the whole sale, mark it as exempt."
     cite := "Miami Beach resort tax guide (2024)", source := "miami-dade/pubs/miamibeach-resort-tax-2024.txt", quote := "Federal, state or city governments, or any agency thereof"
     covers := ["No federal, state or city government or agency is buying directly",
       "No federal, state or town government or agency is buying directly",
       "No religious, educational or charitable nonprofit is buying for its customary nonprofit work",
       "The room is outside a hospital",
       "This is neither a hospital meal nor a school lunch for students or teachers"] },
   { id := "longStay", group := "The stay", question := "Does the guest have a written lease for more than 6 months, or have they already lived there for 6 months? Or does a company rent a number of rooms from you all the time for more than 6 months?"
     refusal := "Taxes on rooms end after 6 months, or do not start with a longer written lease. For rooms rented all the time, only the smallest number rented on every day counts. This calculator takes stays of 6 months or less."
     cite := "s. 212.03(4), Fla. Stat. (2026)", source := fs212, quote := "any person who shall have entered into a bona fide written lease for longer than 6 months in duration for continuous residence at any one hotel"
     covers := ["any person who shall have entered into a bona fide written lease for longer than 6 months in duration for continuous residence at any one hotel",
       "For a changing room block, only nights above the lowest number continuously rented for over six months are in this amount",
       "The room is not a permanent home or under an unbroken lease longer than six months",
       "The written lease does not run longer than six consecutive months"] },
   { id := "timeshare", group := "The stay", question := "Is it a timeshare?"
     refusal := "For timeshares it depends on whether a stay is sold, rented, exchanged or used by the owner. This calculator does not have these rules."
     cite := "s. 125.0104(3), Fla. Stat. (2026)", source := "florida/statutes/txt/ch125.txt", quote := "purchase of a timeshare license in a timeshare plan, as defined in s. 721.05, is rent"
     covers := ["Consideration paid for the purchase of a timeshare license"] },
   { id := "rentWrong", group := "The stay", question := "Does the price leave out a fee that every guest must pay, such as a cleaning or resort fee? Or does it include a deposit that the guest gets back?"
     refusal := "Correct the price first: fees that every guest must pay are part of the rent, and a deposit that you give back is not."
     cite := "Fla. Admin. Code 12A-1.061", source := rule061, quote := "any charge or surcharge to guests or tenants for the use of items or services that is required to be paid"
     aboutInput := true },
   { id := "packaged", group := "The food", question := "Is any of it alcohol in a closed package, to be drunk somewhere else?"
     refusal := "The 1% homeless and domestic violence tax is not due on packaged alcohol. Enter the packages as goods and the rest as food, each as a sale of its own."
     cite := "s. 212.0306(1)(b), Fla. Stat. (2026)", source := fs212, quote := "however, the tax shall not apply to any alcoholic beverage sold by the package for off-premises consumption." },
   { id := "balExempt", group := "The food", question := "Is any of it alcohol to be drunk somewhere else, or a meal for less than $10 that you deliver to a home on a regular schedule?"
     refusal := "Bal Harbour's resort tax is not due on these. Enter them as goods and the rest as food, each as a sale of its own."
     cite := "Bal Harbour resort tax packet (2023)", source := balPacket, quote := "Sale of alcoholic beverages for consumption off the premises."
     covers := ["The sale includes neither takeout alcohol nor home meals under $10 on a regular delivery contract"] },
   { id := "boatLeaves", group := "The boat"
     question := "Is one of these true? The seller is a private owner and not a registered boat dealer. The buyer lives outside Florida and takes the boat out of the state. The boat is not sold but only docked here, brought in for use, or shown to customers. The buyer carries people or goods with it between states or fishes commercially, and signs an affidavit about the miles. A sales tax on it was already paid in another state."
     refusal := "This calculator has the tax on a boat that a registered dealer sells to somebody who keeps it in Florida. Private sales, buyers who take the boat away in time, boats that are not sold, trade between states and tax paid in another state have rules of their own."
     cite := "s. 212.05(1)(a)2., Fla. Stat. (2026)", source := fs212, quote := "the nonresident purchaser removes a nonqualifying boat or an aircraft from this state within 10 days"
     covers := ["A registered boat dealer is selling the boat, not a private owner or an owner bringing in a boat for use",
       "This paragraph does not apply to the sale of a boat or aircraft by or through a registered dealer under this chapter to a purchaser who, at the time of taking delivery, is a nonresident of this state",
       "No purchase or use receipt shows a sales or use tax due and paid on this boat in another state, a US territory or DC.",
       "No registered dealer or broker is processing a nonresident removal affidavit for the sale, including a decal extension or removal after repairs.",
       "The purchaser has not signed a mileage affidavit for this vessel or its parts in interstate or foreign transport, including commercial fishing.",
       "For use of a visiting boat, dockage records show over 20 days in Florida this calendar year after documented repair holds. This limit does not exclude a Florida sale.",
       "The boat is not held solely for a dealer’s demonstration, testing or promotion, or imported solely for sale under a registered yacht broker’s or dealer’s control without personal use.",
       "For a boat brought in for use, records show less than six months of prior use in another US jurisdiction, or a boat requiring a saltwater fishing license first licensed within one year of purchase."] },
   { id := "trailer", group := "The boat", question := "Does the price include a trailer that is not made for this boat, or that is on another invoice?"
     refusal := "The limit of the county surtax counts once for a boat and its own trailer on one invoice. Enter another trailer as an item of its own."
     cite := "s. 212.054(2)(b)1., Fla. Stat. (2026)", source := fs212, quote := "must be taxed as a single item when sold to the same purchaser, at the same time, and included in the same invoice"
     covers := ["Any included trailer is the matching motor vehicle trailer sold to the same buyer at the same time on one invoice"] },
   { id := "cityLodging", group := "The stay", question := "Is the room in a hotel, a motel or an apartment house? In Miami Beach a rooming house counts too.", refusal := ""
     cite := "Miami Beach, File/Pay Resort Tax", source := "miami-dade/pubs/miamibeach-resort-tax-page.txt", quote := "rent of a room or rooms in any hotel, motel, rooming house or apartment house"
     covers := ["Rentals of accommodations in any hotel, motel, or apartment house", "every occupancy of a room or rooms in any hotel, motel, apartment house"] },
   { id := "beachRestaurant", group := "The food", question := "Is it sold in a restaurant, a bar or a nightclub?", refusal := ""
     cite := "Miami Beach, File/Pay Resort Tax", source := "miami-dade/pubs/miamibeach-resort-tax-page.txt", quote := "sold in any restaurant, bar, or nightclub" },
   { id := "stateLicence", group := "The food", question := "Does the place have, or need, a state licence to serve food or to sell alcohol?", refusal := ""
     cite := "Bal Harbour Village Code s. 18-29; Village schedule of fees, fiscal year 2027", source := "miami-dade/pubs/balharbour-fees-fy2027.txt"
     quote := "Resort Tax on Food & Beverage 2% retail sale price of all items of food or beverages sold at retail, Sec. 18-29 at any place of business in the Village required by law to be licensed by the Florida Department of Business and Professional Regulation"
     covers := ["The law requires this place of business to have a license from the Florida Department of Business and Professional Regulation",
       "required by law to be licensed by the State Hotel and Restaurant Commission or by the State Beverage Department"] }]

/-! ## One property purchase -/

def fs201 : String := "florida/statutes/txt/ch201.txt"

def closingQuestions : List Question :=
  [{ id := "elsewhere", group := "The property", question := "Is any part of the property outside Miami-Dade County?"
     refusal := "The stamp tax on deeds is lower in Miami-Dade than in the other counties, and only Miami-Dade has the surtax. This calculator has only Miami-Dade's."
     cite := "Florida Department of Revenue, Documentary Stamp Tax", source := "miami-dade/pubs/dor-docstamp.txt", quote := "Regardless of where the deed or other document is signed and delivered" },
   { id := "priceWrong", group := "The price", question := "Does the price you entered leave out something that the seller gets, such as a thing given in exchange or a debt that the buyer takes over? Is it only a token price from the deed? Or, at a foreclosure sale, is it not the winning bid?"
     refusal := "Correct the price first: money, debts and the market value of what is given in exchange all count. At a foreclosure sale the winning bid alone counts."
     cite := "Fla. Admin. Code 12B-4.012", source := "florida/rules/12B-4.012.txt", quote := "consideration is equal to the fair market value of the real property interest being transferred"
     covers := ["liability assumed by the transferee"] },
   { id := "exemptDeed", group := "The property", question := "Is one of these true? The property is the home of a married couple, and one gives it to the other or a divorce divides it. A nature conservation organization gives the land to the state or a local government. A government takes the property or threatened in writing to take it. One government agency gives it to another. A bank hands it to the federal agency that guaranteed the loan. A Chapter 11 bankruptcy plan that a court confirmed orders the transfer."
     refusal := "Florida does not tax some of these deeds. This calculator does not check which."
     cite := "s. 201.02(6), (7), Fla. Stat. (2026)", source := fs201, quote := "only consideration for the transfer or conveyance is the amount of a mortgage or other lien"
     covers := ["This is neither a divorce transfer of the marital home nor a homestead transfer between spouses solely for existing liens",
       "There is neither an eminent domain judgment nor a government transfer after a written threat of condemnation or a settlement of those proceedings.",
       "The deed is outside government-to-government transfers and transfers by a mortgage lender under a federal guaranty.",
       "No confirmed Chapter 11 plan directs this transfer."] },
   { id := "leasedLand", group := "The property", question := "Is it a cooperative apartment, and does the cooperative neither own the land nor have a lease that was made for more than 98 years?"
     refusal := "Such a unit does not count as a single-family home for the county surtax. Say that it is not a single-family home."
     cite := "s. 201.031(1), Fla. Stat. (2026)", source := fs201, quote := "proprietary interest in a corporation owning a fee or a leasehold initially in excess of 98 years"
     covers := ["The deed is not limited to one detached home, condominium or cooperative unit. A cooperative counts as a home if the corporation owns the land or holds a lease originally longer than 98 years."] },
   { id := "futureAdvances", group := "The loan", question := "Does the loan amount include money that the lender will pay out only later? Or is it a reverse mortgage, and the amount is not the most that you can draw at closing?"
     refusal := "Enter only the money that is lent now. What is paid out later is taxed when it is paid out. For a reverse mortgage enter the principal limit at closing."
     cite := "s. 201.08(1)(b), Fla. Stat. (2026)", source := fs201, quote := "on the initial debt or obligation secured, excluding future advances"
     covers := ["Each time a future advance is made, additional nonrecurring tax shall be paid on the amount of the advance.",
       "This is a Florida recording for a new debt or an actual advance, with no undrawn amount. For a home equity conversion mortgage the figure is the principal limit at closing."] },
   { id := "oldLoan", group := "The loan", question := "Is it a loan that was already on the property and that the buyer takes over, or that only moves from one lender to another, or does the document only change or renew an older loan?"
     refusal := "The tax on a loan is not due a second time when a buyer takes it over with the same balance, a lender passes it on or its terms change. Enter only new money as the loan."
     cite := "s. 199.145(2) and (3), Fla. Stat. (2026)", source := "florida/statutes/txt/ch199.txt", quote := "No additional nonrecurring tax shall be due upon the assignment by the obligee"
     covers := ["No additional nonrecurring tax shall be due upon the assignment by the obligee",
       "The document is not a modification or renewal, except an increase for the same borrower with the original stamped note attached and only the increase counted as new debt."] },
   { id := "oldNote", group := "The loan", question := "Does the separate note only renew an older note without new money, or is it the slip of a payment by card, or a student loan?"
     refusal := "The stamp tax on notes is not due on these. Enter 0 for the separate note."
     cite := "ss. 201.08(2)(b), 201.09(1), Fla. Stat. (2026)", source := fs201, quote := "credit card, charge card, or debit card shall be exempt"
     covers := ["The note was made, signed, delivered, sold, transferred or assigned in Florida. It is a new unsecured promissory note, separate from any card transaction or student aid loan."] },
   { id := "lessWithheld", group := "The seller", question := "Is one of these true? You have a letter from the IRS that allows you to withhold less from the foreign seller, or a signed notice from the seller that the gain is not taxed now. You buy at a foreclosure sale, or the owner gives the property to the lender instead. You buy shares in a company or an option, and not the property itself. A company, partnership, trust or estate hands the property to its owners. You buy for the United States, a state or a local government."
     refusal := "Then another amount is withheld, or perhaps none. This calculator has only the ordinary 10% or 15% of the price. The page of the rule for foreign sellers works out a foreclosure."
     cite := "IRC 1445(b)(4), (c)(1); 26 CFR 1.1445-2(d)", source := "federal/usc/sections/s1445.txt", quote := "as the transferor’s maximum tax liability"
     covers := ["The buyer is not the United States, a state or a local government",
       "The buyer gets the real estate from its owner: not shares in a company, not an option that is only granted or lapses, and not property handed out by a company, partnership, trust or estate to its owners"] },
   { id := "specialLoan", group := "The loan", question := "Is one of these true of the loan? It is a federal loan or a loan of the state after a disaster for which the Governor declared an emergency. A city, a county or a state agency borrows the money. A lender borrows it and pledges notes of its own customers. Another state already took a tax on the same document."
     refusal := "Florida takes no stamp tax on some of these loans and less on others. This calculator does not have these rules."
     cite := "ss. 201.165(1), 201.21(1), 201.24, 201.25, Fla. Stat. (2026)", source := fs201, quote := "Any federal loan that is related to a state of emergency declared by executive order or proclamation of the Governor"
     covers := ["The loan papers name neither a federal loan tied to a Florida Governor’s emergency declaration, a Florida Small Business Emergency Bridge Loan for that disaster, nor an Agriculture and Aquaculture Producers Emergency Recovery Loan.",
       "No municipality, political subdivision or state agency issued the obligation, and the papers do not concern a school property lease under section 1013.15(2) or (4).",
       "This is not a wholesale warehouse loan secured by pledged debt instruments on which stamp tax was paid.",
       "No receipt shows a matching document tax due and paid on the same document in another state, US territory or DC."] }]

end TaxKernel.Business
