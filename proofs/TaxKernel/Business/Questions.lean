import TaxKernel.Business.Plan
/-!
# What a plan asks before it answers

A rule carries conditions: facts that it cannot see and that must be true for its amount to be the tax. When a plan calls the rule, somebody has to ask. Here are the questions of the plans for a sale and for a property purchase, each
with the passage behind it. Each is an input with the values no, yes and "not stated". A question is asked only where its answer matters, which the plan decides by its other inputs.

* A question with a refusal: the plan answers only after a no. Yes, and no answer, are refused.
* A question without one: it decides whether one line is due. Yes and no are both fine; no answer is refused.

The questions ask for things that a seller or buyer knows or has on paper, not for a legal conclusion. `covers` names the conditions of the rules, by their quotes, that a question stands for. `questionProblems` (Asked.lean) stops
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
  /-- further conditions of rules that this question stands for, by their quotes -/
  covers : List String := []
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
  [{ id := "otherRate", group := "What you sell", question := "Is any of it electricity, a new mobile home, or money paid to use a coin-operated amusement machine?"
     refusal := "Florida taxes electricity, new mobile homes and amusement machines at rates of their own, not at 6%. The calculator for one sale does not have them."
     cite := "s. 212.05(1)(e)1.c., (h), (n), Fla. Stat. (2026)", source := fs212, quote := "Electrical power or energy, except that the tax rate for charges for electrical power or energy is 4.35 percent." },
   { id := "elsewhere", group := "What you sell", question := "Do you deliver any of it, or do the work, outside Miami-Dade County? Or is it a car, a mobile home, or a boat with a trailer, and the buyer's address on the title is in another county?"
     refusal := "The surtax of the place of delivery applies, if it has one. This calculator has only Miami-Dade's."
     cite := "s. 212.054(3), Fla. Stat. (2026)", source := fs212, quote := "is delivered within the county."
     covers := ["Each occasional or isolated sale of an aircraft, boat, mobile home, or motor vehicle", "collect surtax at the rate imposed by the county where the delivery occurs"] },
   { id := "itemsWrong", group := "What you sell", question := "Is one of the prices the price of several separate things together? Or are two of the entries things that are normally sold in bulk, or that work only together?"
     refusal := "The county surtax stops at $5,000 for each item. Enter separate things separately, and things that are sold in bulk or work only together as one item."
     cite := "s. 212.054(2)(b)1.a., Fla. Stat. (2026)", source := fs212
     quote := "such items must be considered a single item for purposes of the $5,000 limitation when supported by a charge ticket, sales slip, invoice, or other tangible evidence of a single sale or rental." },
   { id := "prepaid", group := "What you sell", question := "Is the item for more than $5,000 a prepaid calling card or prepaid minutes?"
     refusal := "Prepaid calling cards and minutes bear the county surtax on the whole price, also above $5,000."
     cite := "s. 212.054(2)(b)1., Fla. Stat. (2026)", source := fs212, quote := "charges for prepaid calling arrangements, as defined in s. 212.05(1)(e)1.a., shall be subject to the surtax." },
   { id := "exemptGuest", group := "The stay", question := "Is the guest a full-time college student, a soldier on active duty, or somebody who lives there as their permanent home? Or is the place a camp for migrant workers or run by a housing authority?"
     refusal := "Some or all taxes on rooms are not due for such a guest or place. Keep the guest's proof. If none is due, mark the sale as exempt."
     cite := "s. 212.03(7)(a), Fla. Stat. (2026)", source := fs212
     quote := "Full-time students enrolled in an institution offering postsecondary education and military personnel currently on active duty who reside in the facilities described in subsection (1) shall be exempt from the tax imposed by this section."
     covers := ["any person who resides in any building or group of buildings intended primarily for lease or rent to persons as their permanent or principal place of residence."] },
   { id := "publicBuyer", group := "The customer", question := "Does a federal, state or city agency or a nonprofit organization pay? Or is it a meal for patients of a hospital or pupils of a school?"
     refusal := "The city's resort tax is not due on such a sale. This calculator does not handle a sale that is exempt from the city's tax alone. If the customer's certificate frees the whole sale, mark it as exempt."
     cite := "Miami Beach resort tax guide (2024)", source := "miami-dade/pubs/miamibeach-resort-tax-2024.txt", quote := "Federal, state or city governments, or any agency thereof"
     covers := ["Any transaction involving total rent or sales price of less than fifty (.50¢) cents, or any rents collected under a written lease for a period longer than six (6) consecutive months. b) Sales to Federal, State and City governments, or any agency thereof.",
       "Federal, state or town governments, or any agency thereof"] },
   { id := "longStay", group := "The stay", question := "Does the guest have a written lease for more than 6 months, or have they already lived there for 6 months? Or does a company rent a number of rooms from you all the time for more than 6 months?"
     refusal := "Taxes on rooms end after 6 months, or do not start with a longer written lease. For rooms rented all the time, only the smallest number rented on every day counts. This calculator takes stays of 6 months or less."
     cite := "s. 212.03(4), Fla. Stat. (2026)", source := fs212, quote := "any person who shall have entered into a bona fide written lease for longer than 6 months in duration for continuous residence at any one hotel"
     covers := ["lowest number of transient accommodations continuously rented at that structure"] },
   { id := "timeshare", group := "The stay", question := "Is it a timeshare?"
     refusal := "For timeshares it depends on whether a stay is sold, rented, exchanged or used by the owner. This calculator does not have these rules."
     cite := "s. 125.0104(3), Fla. Stat. (2026)", source := "florida/statutes/txt/ch125.txt", quote := "purchase of a timeshare license in a timeshare plan, as defined in s. 721.05, is rent"
     covers := ["Consideration paid for the purchase of a timeshare license"] },
   { id := "rentWrong", group := "The stay", question := "Does the price leave out a fee that every guest must pay, such as a cleaning or resort fee? Or does it include a deposit that the guest gets back?"
     refusal := "Correct the price first: fees that every guest must pay are part of the rent, and a deposit that you give back is not."
     cite := "Fla. Admin. Code 12A-1.061", source := rule061, quote := "any charge or surcharge to guests or tenants for the use of items or services that is required to be paid" },
   { id := "packaged", group := "The food", question := "Is any of it alcohol in a closed package, to be drunk somewhere else?"
     refusal := "The 1% homeless and domestic violence tax is not due on packaged alcohol. Enter the packages as goods and the rest as food, each as a sale of its own."
     cite := "s. 212.0306(1)(b), Fla. Stat. (2026)", source := fs212, quote := "however, the tax shall not apply to any alcoholic beverage sold by the package for off-premises consumption." },
   { id := "balExempt", group := "The food", question := "Is any of it alcohol to be drunk somewhere else, or a meal for less than $10 that you deliver to a home on a regular schedule?"
     refusal := "Bal Harbour's resort tax is not due on these. Enter them as goods and the rest as food, each as a sale of its own."
     cite := "Bal Harbour resort tax packet (2023)", source := balPacket, quote := "Sale of alcoholic beverages for consumption off the premises." },
   { id := "boatLeaves", group := "The boat", question := "Does the buyer live outside Florida and take the boat out of Florida? Or is the boat not sold but only docked here for a short time?"
     refusal := "Florida does not tax some boats that a dealer sells to a buyer from another state who takes them away in time, nor a short stay at a dock. This calculator does not check the time limits and papers."
     cite := "s. 212.05(1)(a)2., Fla. Stat. (2026)", source := fs212, quote := "the nonresident purchaser removes a nonqualifying boat or an aircraft from this state within 10 days"
     covers := ["a boat upon which the state sales or use tax has not been paid is exempt from the use tax",
       "This paragraph does not apply to the sale of a boat or aircraft by or through a registered dealer under this chapter to a purchaser who, at the time of taking delivery, is a nonresident of this state"] },
   { id := "trailer", group := "The boat", question := "Does the price include a trailer that is not made for this boat, or that is on another invoice?"
     refusal := "The limit of the county surtax counts once for a boat and its own trailer on one invoice. Enter another trailer as an item of its own."
     cite := "s. 212.054(2)(b)1., Fla. Stat. (2026)", source := fs212, quote := "must be taxed as a single item when sold to the same purchaser, at the same time, and included in the same invoice" },
   { id := "cityLodging", group := "The stay", question := "Is the room in a hotel, a motel or an apartment house? In Miami Beach a rooming house counts too.", refusal := ""
     cite := "Miami Beach, File/Pay Resort Tax", source := "miami-dade/pubs/miamibeach-resort-tax-page.txt", quote := "rent of a room or rooms in any hotel, motel, rooming house or apartment house"
     covers := ["Rentals of accommodations in any hotel, motel, or apartment house", "every occupancy of a room or rooms in any hotel, motel, apartment house"] },
   { id := "beachRestaurant", group := "The food", question := "Is it sold in a restaurant, a bar or a nightclub?", refusal := ""
     cite := "Miami Beach, File/Pay Resort Tax", source := "miami-dade/pubs/miamibeach-resort-tax-page.txt", quote := "sold in any restaurant, bar, or nightclub" },
   { id := "stateLicence", group := "The food", question := "Does the place have, or need, a state licence to serve food or to sell alcohol?", refusal := ""
     cite := "Bal Harbour Village Code s. 18-29; Village schedule of fees, fiscal year 2027", source := "miami-dade/pubs/balharbour-fees-fy2027.txt"
     quote := "Resort Tax on Food & Beverage 2% retail sale price of all items of food or beverages sold at retail, Sec. 18-29 at any place of business in the Village required by law to be licensed by the Florida Department of Business and Professional Regulation"
     covers := ["required by law to be licensed by the State Hotel and Restaurant Commission or by the State Beverage Department"] }]

/-! ## One property purchase -/

def fs201 : String := "florida/statutes/txt/ch201.txt"

def closingQuestions : List Question :=
  [{ id := "elsewhere", group := "The property", question := "Is any part of the property outside Miami-Dade County?"
     refusal := "The stamp tax on deeds is lower in Miami-Dade than in the other counties, and only Miami-Dade has the surtax. This calculator has only Miami-Dade's."
     cite := "Florida Department of Revenue, Documentary Stamp Tax", source := "miami-dade/pubs/dor-docstamp.txt", quote := "Regardless of where the deed or other document is signed and delivered" },
   { id := "priceWrong", group := "The price", question := "Does the price you entered leave out something that the seller gets, such as a thing given in exchange or a debt that the buyer takes over? Is it only a token price from the deed? Or, at a foreclosure sale, is it not the winning bid?"
     refusal := "Correct the price first: money, debts and the market value of what is given in exchange all count. At a foreclosure sale the winning bid alone counts."
     cite := "Fla. Admin. Code 12B-4.012", source := "florida/rules/12B-4.012.txt", quote := "consideration is equal to the fair market value of the real property interest being transferred"
     covers := ["based solely on the amount of the highest and best bid"] },
   { id := "exemptDeed", group := "The property", question := "Is it the home of a married couple that one gives to the other, or that a divorce divides? Or does a nature conservation organization give the land to the state or a local government?"
     refusal := "Florida does not tax some of these deeds. This calculator does not check which."
     cite := "s. 201.02(6), (7), Fla. Stat. (2026)", source := fs201, quote := "only consideration for the transfer or conveyance is the amount of a mortgage or other lien"
     covers := ["Such surtax shall apply only to those documents taxable under s. 201.02"] },
   { id := "leasedLand", group := "The property", question := "Is it a cooperative apartment, and does the cooperative neither own the land nor have a lease that was made for more than 98 years?"
     refusal := "Such a unit does not count as a single-family home for the county surtax. Say that it is not a single-family home."
     cite := "s. 201.031(1), Fla. Stat. (2026)", source := fs201, quote := "proprietary interest in a corporation owning a fee or a leasehold initially in excess of 98 years" },
   { id := "futureAdvances", group := "The loan", question := "Does the loan amount include money that the lender will pay out only later?"
     refusal := "Enter only the money that is lent now. What is paid out later is taxed when it is paid out."
     cite := "s. 201.08(1)(b), Fla. Stat. (2026)", source := fs201, quote := "on the initial debt or obligation secured, excluding future advances"
     covers := ["Each time a future advance is made, additional nonrecurring tax shall be paid on the amount of the advance."] },
   { id := "oldLoan", group := "The loan", question := "Is it a loan that was already on the property and that the buyer takes over, or that only moves from one lender to another?"
     refusal := "The tax on a loan is not due a second time when a buyer takes it over with the same balance or a lender passes it on. Enter only new money as the loan."
     cite := "s. 199.145(2) and (3), Fla. Stat. (2026)", source := "florida/statutes/txt/ch199.txt", quote := "No additional nonrecurring tax shall be due upon the assignment by the obligee" },
   { id := "oldNote", group := "The loan", question := "Does the separate note only renew an older note without new money, or is it the slip of a payment by card?"
     refusal := "The stamp tax on notes is not due on these. Enter 0 for the separate note."
     cite := "ss. 201.08(2)(b), 201.09(1), Fla. Stat. (2026)", source := fs201, quote := "credit card, charge card, or debit card shall be exempt" }]

end TaxKernel.Business
