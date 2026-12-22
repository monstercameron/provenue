import TaxKernel.Business.Taxes
import TaxKernel.Business.Questions
/-!
# The plans of the business layer

Eight questions, each answered by a list of steps: one paycheck, one sale, one property purchase, the yearly property tax bill, a year of payroll, a whole year of a business, the estimated payments of a corporation, and the federal return of a
freelancer.
Which taxes apply, in which place, over which period, on which amount and in which order is decided here and nowhere else; the Go package `tax` passes the inputs on and formats the result.

Points of law that decide the order and the conditions:
* The employer's payroll taxes are settled by quarterly and yearly returns on the wages of all employees together (`Taxes.lean`). On a single paycheck they are estimates.
* Florida is not a credit reduction state for 2026 (Instructions for Form 940 (2026): "For tax year 2026, California is the only credit reduction state."), so the credit reduction passed to the FUTA rules is 0.
* Miami Beach, Bal Harbour and Surfside levy their own resort tax and are outside the county's tourist and food taxes; the convention development tax does apply in Miami Beach
  (s. 125.0104(3)(b), s. 212.0305(4)(b), s. 212.0306(2)(d), Fla. Stat.).
* Conditions of the called rules are questions of the plan for a sale and for a purchase (`Questions.lean`). In the other plans they are shown with the rule and not asked.
* Florida's corporate income tax is deductible for the federal tax (IRC 164(a)(3)) and added back for its own (s. 220.13(1)(a)1.), so it is computed first.
-/
namespace TaxKernel.Business
open TaxKernel TaxKernel.Federal

/-! ## Building blocks -/

def yesNo (name doc : String) : Input := ⟨name, "choice:No,Yes", 0, 1, doc⟩
def one : Expr := .lit 1
def zero : Expr := .lit 0
/-- A tax line. -/
def line (id label : String) (gov : Gov) (by_ : Payer) (form due : String) (per : Period) (t : Tax) (args : List Expr) (conds : List Cond := []) (note : String := "") : Step :=
  { id := id, val := .tax t args, per := per, conds := conds, shown := .tax, label := label, gov := gov, by_ := by_, form := form, due := due, note := note }
/-- A value that is not shown. -/
def hidden (id : String) (per : Period) (v : Val) (conds : List Cond := []) (guard : Option Ival := none) : Step := { id := id, val := v, per := per, conds := conds, guard := guard }
/-- A named result: a field of the answer. -/
def result (id field : String) (per : Period) (e : Expr) (guard : Option Ival := none) : Step := { id := id, val := .amount e, per := per, guard := guard, field := field }
/-- A line of the income computation. -/
def income (id label : String) (e : Expr) (conds : List Cond := []) (note : String := "") : Step :=
  { id := id, val := .amount e, per := .year, conds := conds, shown := .income, label := label, note := note }
/-- A sentence about what the answer leaves out or takes for granted. -/
def assume_ (id text : String) (conds : List Cond := []) : B Unit := step_ { id := id, val := .amount zero, per := .year, conds := conds, shown := .assumption, label := text }

def byPayer (q : Payer) (s : Step) : Bool := decide (s.by_ = q)
def anyLine (_ : Step) : Bool := true

/-! ## One paycheck -/

def form941 := "Form 941"
def due941 := "Deposits monthly or semiweekly; return by the end of the month after each quarter"
def form940 := "Form 940"
def due940 := "January 31; deposit quarterly once more than $500 is owed"
def formRt6 := "Form RT-6"
def dueRt6 := "The last day of the month after each quarter"
def noteFuta := "Assumes Florida reemployment tax is paid on time, which gives the full credit."

def paycheckPlan : Plan := B.plan "Paycheck" "what happens to one paycheck: the taxes withheld from it, take-home pay, and what the employer's own taxes on it come to." "" do
  let w ← input (amt "wages" "Gross pay of this paycheck" maxPay)
  let p ← input (whInputs[1]?.getD default)
  let st ← input (whInputs[2]?.getD default)
  let bx ← input (whInputs[3]?.getD default)
  let o ← input (whInputs[4]?.getD default)
  let d ← input (whInputs[5]?.getD default)
  let c ← input (whInputs[6]?.getD default)
  let x ← input (whInputs[7]?.getD default)
  let y ← input (amt "ytdWages" "Wages already paid to this employee this year by this employer, or by the previous owner of the business")
  let r ← input (Florida.reemployment.inputs[2]?.getD default)
  let k ← input ⟨"deferral", "cents", 0, deferralLimit.value, "Part of this pay that the employee puts into a 401(k) plan before tax (a traditional elective deferral)"⟩
  -- IRC 3402(n): "an employer shall not be required to deduct and withhold any tax under this chapter upon a payment of wages to an employee if there is in effect with respect to such payment a withholding exemption certificate".
  let free ← input (yesNo "claimsExempt" "Does the employee claim exemption from withholding on this year's Form W-4?")
  let fromPay := fun id label t args => line id label .federal .employee form941 due941 .paycheck t args
  let onTop := fun id label gov form due t args note => line id label gov .business form due .paycheck t args [] note
  let early := "An estimate: this tax is settled on the quarterly return, for all employees together."
  -- Pub. 15 (2026), sec. 15, table 3: elective deferrals to a 401(k) plan are exempt from income tax withholding and taxable for Social Security, Medicare and FUTA. Florida: s. 443.1217(1).
  let taxed ← step (hidden "incomeTaxWages" .paycheck (.amount (w - k)) [] (some ⟨0, maxPay⟩))
  step_ { fromPay "incomeTax" "Federal income tax" tFitw [taxed, p, st, bx, o, d, c, x, zero] with conds := [is free 0] }
  step_ (fromPay "socialSecurity" "Social Security" tSsEmployee [w, y])
  step_ (fromPay "medicare" "Medicare" tMedEmployee [w])
  step_ (fromPay "additionalMedicare" "Additional Medicare Tax" tAddMed [w, y])
  step_ (onTop "employerSocialSecurity" "Social Security, employer share" .federal form941 due941 tSsEmployer [w, y] early)
  step_ (onTop "employerMedicare" "Medicare, employer share" .federal form941 due941 tMedEmployer [w] early)
  step_ (onTop "futa" "Federal unemployment tax (FUTA)" .federal form940 due940 tFuta [w, y, zero] ("An estimate: this tax is settled once a year, for all employees together. " ++ noteFuta))
  step_ (onTop "reemployment" "Florida reemployment tax" .florida formRt6 dueRt6 tRt [w, y, r] early)
  let t ← step (result "withheld" "Withheld" .paycheck (← linesSoFar (byPayer .employee)))
  step_ (result "net" "Net" .paycheck (.max 0 (w - k - t)))
  let e ← step (result "employerTax" "EmployerTax" .paycheck (← linesSoFar (byPayer .business)))
  step_ (result "employerCost" "EmployerCost" .paycheck (w + e))

/-! ## One sale -/

def formSales := "Form DR-15"
def dueSales := "The 20th of the month after the sale"
def formTourist := "County tourist and convention development tax return"
def formResort := "City resort tax return"
def dueSurfside := "The 30th of the month after the sale"

def collected (id label : String) (gov : Gov) (form due : String) (per : Period) (t : Tax) (args : List Expr) (conds : List Cond) (note : String := "") : B Unit :=
  step_ (line id label gov .customer form due per t args conds note)
/-- State and county parts of the sales tax. The two always add up to the tax on the receipt (`invoice_correct`). -/
def salesTaxSteps (pre what : String) (per : Period) (conds : List Cond) (price surtaxed : Expr) (note : String := "") : B Unit := do
  collected (pre ++ "StateTax") ("Florida sales tax" ++ what) .florida formSales dueSales per tSalesState [price] conds note
  collected (pre ++ "CountyTax") ("Miami-Dade sales surtax" ++ what) .miamiDade formSales dueSales per tSalesCounty [price, surtaxed] conds ("Collected by the state on the same return." ++ (if note = "" then "" else " " ++ note))
/-- County and city taxes on lodging. `place` is the input that decides which lines apply, `z` the same number after the check that it was stated; `city` holds what else must be true for a city's own tax. -/
def roomSteps (pre : String) (per : Period) (conds : List Cond) (rent place z : Expr) (city : List Cond := []) : B Unit := do
  collected (pre ++ "Tourist") "Tourist development tax" .miamiDade formTourist dueSales per tTourist [rent, z] (conds ++ [is place 0])
  collected (pre ++ "Sports") "Professional sports facility tax" .miamiDade formTourist dueSales per tSports [rent, z] (conds ++ [is place 0])
  collected (pre ++ "Convention") "Convention development tax" .miamiDade formTourist dueSales per tConvention [rent, z] (conds ++ [atMost place 1])
  collected (pre ++ "MiamiBeach") "Miami Beach resort tax on rooms" .miamiDade formResort dueSales per tBeachRooms [rent] (conds ++ [is place 1] ++ city)
  collected (pre ++ "BalHarbour") "Bal Harbour resort tax on rooms" .miamiDade formResort dueSales per tBalRooms [rent] (conds ++ [is place 2] ++ city)
  collected (pre ++ "Surfside") "Surfside resort tax on rooms" .miamiDade formResort dueSurfside per tSurfRooms [rent] (conds ++ [is place 3] ++ city)
/-- County and city taxes on prepared food and drinks. A hotel pays the hotel tax; any other place that serves alcohol may owe the homeless and domestic violence tax, whose steps are `homeless`. -/
def foodSteps (pre : String) (per : Period) (conds : List Cond) (sales place z hotel : Expr) (homeless : B Unit) (beach licensed : List Cond := []) : B Unit := do
  collected (pre ++ "Hotel") "Hotel food and drink tax" .miamiDade formTourist dueSales per tHotelFood [sales, z] (conds ++ [is place 0, is hotel 1])
  homeless
  collected (pre ++ "MiamiBeach") "Miami Beach resort tax on food and drink" .miamiDade formResort dueSales per tBeachFood [sales] (conds ++ [is place 1] ++ beach)
  collected (pre ++ "BalHarbour") "Bal Harbour resort tax on food and drink" .miamiDade formResort dueSales per tBalFood [sales] (conds ++ [is place 2] ++ licensed)
  collected (pre ++ "Surfside") "Surfside resort tax on food and drink" .miamiDade formResort dueSurfside per tSurfFood [sales] (conds ++ [is place 3] ++ licensed)
/-- Where the homeless and domestic violence tax can apply at all: outside the resort cities, not in a hotel, and only where alcohol is served. -/
def homelessWhere (conds : List Cond) (place hotel alcohol : Expr) : List Cond := conds ++ [is place 0, is hotel 0, is alcohol 1]
def homelessLine (id label : String) (per : Period) (conds : List Cond) (args : List Expr) (note : String) : B Unit :=
  step_ { line id label .miamiDade .customer formTourist dueSales per tHomeless args conds note with shown := .taxIfDue }
def homelessOld := "Due because the place serves alcohol and had more than $400,000 in revenue last year."
def homelessNew := "Every new place that serves alcohol collects this tax in its first 45 days."

/-- The positions 0 to 3 of the rules' `place` input, and 4 for a place that was not given. A tax that depends on the place is refused in that case; nothing falls back to a default. -/
def zoneInput (doc : String) : Input := choice "place" doc ["Elsewhere in the county", "Miami Beach", "Bal Harbour", "Surfside", "Not stated"]
def stated : Option Ival := some ⟨0, 3⟩

/-- When the place opened, for the homeless and domestic violence tax. The last choice is refused where that tax may be due. -/
def openedStated : Input := { openedInput with unit := openedInput.unit ++ ",Not stated", hi := 3 }
def first45Input : Input := amt "first45Days" "Gross revenue of the first 45 days of business, for a new place that is past them"
def veteransInput : Input := yesNo "veterans" "Is the seller a veterans' organization?"
def lastYearInput : Input := amt "revenueLastYear" "Gross revenue of the establishment in the previous calendar year. For January: of the year before that, because a new status starts on February 1"

def salePlan : Plan := B.plan "Sale" "the taxes to add to one sale or invoice in Miami-Dade County." "MoreItems" do
  let kind ← input (choice "kind" "What is sold" ["One item of goods", "Taxable service or admission", "Room for six months or less", "Prepared food and drink", "Boat"])
  let price ← input (amt "price" "Price before taxes. For goods: of one item, or of things that are normally sold in bulk or form one working unit")
  let place ← input (zoneInput "Where the sale takes place; needed for rooms and food")
  let exempt ← input (yesNo "exempt" "Is the whole sale exempt, or did the customer give a resale certificate?")
  let hotel ← input (yesNo "inHotel" "Is the food sold in a hotel or motel?")
  let alcohol ← input (yesNo "servesAlcohol" "Is the seller licensed to serve alcohol on the premises?")
  let opened ← input openedStated
  let last ← input lastYearInput
  let first ← input first45Input
  let veterans ← input veteransInput
  let answers ← saleQuestions.mapM fun q => input q.input
  let n ← rowInput ⟨"quantity", "count", 1, 100000, "How many of this item"⟩
  let each ← rowInput (amt "itemPrice" "Taxable price of one item of goods, before taxes")
  let more ← rowSum "moreItemsPrice" "Price of the further items" maxAmt n each .sale
  let moreSurtaxed ← rowSum "moreItemsSurtaxed" "Part of it under the county surtax" maxAmt n (surtaxedPart.onRow [each]) .sale
  let count ← rowSum "moreItemsCount" "Number of further items" 10000000 n (.lit 1) .sale
  let taxed := is exempt 0
  let zone ← step (hidden "zone" .sale (.amount place) [taxed, atLeast kind 2, atMost kind 3] stated)
  -- The invoice: what sales tax is due on, and the part of it that the surtax reaches ($5,000 of each item of goods, services and rentals in full).
  let main ← step (hidden "mainPrice" .sale (.amount price) [atMost kind 3])
  let cut ← step (hidden "mainItemSurtaxed" .sale (.tax tSurtaxed [price]) [is kind 0])
  let whole ← step (hidden "mainOtherSurtaxed" .sale (.amount price) [atLeast kind 1, atMost kind 3])
  let sold ← step (hidden "invoicePrice" .sale (.amount (main + more)) [] (some ⟨0, maxAmt⟩))
  let surtaxed ← step (hidden "invoiceSurtaxed" .sale (.amount (cut + whole + moreSurtaxed)) [] (some ⟨0, maxAmt⟩))
  let general ← step (hidden "general" .sale (.amount one) [atMost kind 3])
  let taxable ← step (hidden "withSalesTax" .sale (.amount (general + count)))
  -- What the conditions of the rules ask, each where it matters.
  let ask := askWhere .sale saleQuestions answers
  let ask_ := fun id conds => do let _ ← ask id conds
  let mainGoods ← step (hidden "mainIsGoods" .sale (.amount one) [is kind 0])
  let mainWork ← step (hidden "mainIsService" .sale (.amount one) [is kind 1])
  let mainBoat ← step (hidden "mainIsBoat" .sale (.amount one) [is kind 4])
  let things ← step (hidden "goodsSold" .sale (.amount (mainGoods + count)))
  let general6 ← step (hidden "goodsOrServices" .sale (.amount (things + mainWork)))
  let movable ← step (hidden "delivered" .sale (.amount (general6 + mainBoat)))
  let above ← step (hidden "aboveLimit" .sale (.amount (sold - surtaxed)))
  ask_ "otherRate" [taxed, atLeast general6 1]
  ask_ "elsewhere" [taxed, atLeast movable 1]
  ask_ "itemsWrong" [taxed, atLeast things 1, atLeast sold (Florida.surtaxItemLimit.value + 1)]
  ask_ "prepaid" [taxed, atLeast above 1]
  let room := [taxed, is kind 2]
  let meal := [taxed, is kind 3]
  let inCity := [atLeast place 1, atMost place 3]
  for id in ["exemptGuest", "longStay", "timeshare", "rentWrong"] do ask_ id room
  ask_ "publicBuyer" ([taxed, atLeast kind 2, atMost kind 3] ++ inCity)
  ask_ "packaged" (homelessWhere meal place hotel alcohol)
  ask_ "balExempt" (meal ++ [is place 2])
  for id in ["boatLeaves", "trailer"] do ask_ id [taxed, is kind 4]
  let lodging ← ask "cityLodging" (room ++ inCity)
  let restaurant ← ask "beachRestaurant" (meal ++ [is place 1])
  let licence ← ask "stateLicence" (meal ++ [atLeast place 2, atMost place 3])
  salesTaxSteps "sales" "" .sale [taxed, atLeast taxable 1] sold surtaxed
  collected "boatTax" "Florida and Miami-Dade tax on a boat" .florida formSales dueSales .sale tBoat [price] [taxed, is kind 4] "The tax on one boat, with the county surtax, stops at $18,000."
  roomSteps "room" .sale room price place zone [is lodging 1]
  let mine := homelessWhere meal place hotel alcohol
  foodSteps "food" .sale meal price place zone hotel (beach := [is restaurant 1]) (licensed := [is licence 1]) do
    let status ← step (hidden "foodOpened" .sale (.amount opened) mine (some ⟨0, 2⟩))
    homelessLine "foodHomeless" "Homeless and domestic violence tax" .sale mine [price, status, last, first, veterans, zone]
      "Due because the place serves alcohol and is in its first 45 days, or has more than $400,000 in revenue a year: last year's, or for a new place the projection from its first 45 days."
  let tax ← step (result "tax" "Tax" .sale (← linesSoFar anyLine))
  let before ← step (result "beforeTax" "BeforeTax" .sale (price + more))
  let total ← step (result "total" "Total" .sale (before + tax) (some ⟨0, maxAmt⟩))
  step_ { hidden "cash" .sale (.tax tCash [total]) with field := "CashTotal" }

/-! ## One property purchase -/

def closingPlan : Plan := B.plan "Closing" "the taxes when real property in Miami-Dade County changes hands, with or without a loan." "" do
  let price ← input (amt "price" "Price paid, including any mortgage on the property")
  let debt ← input (amt "mortgage" "Debt secured by the property")
  let home ← input (yesNo "singleFamily" "Does only a single-family home change hands (a house, condominium or cooperative unit)?")
  let foreign_ ← input (yesNo "foreignSeller" "Is the seller a foreign person?")
  let livesThere ← input (yesNo "buyerWillLiveThere" "Will the buyer use the property as a residence?")
  let note ← input (amt "unsecuredNote" "A separate promissory note for part of the price that is not secured by the property, signed or delivered in Florida")
  let answers ← closingQuestions.mapM fun q => input q.input
  let ask_ := fun id conds => do let _ ← askWhere .document closingQuestions answers id conds
  for id in ["elsewhere", "priceWrong", "exemptDeed"] do ask_ id []
  ask_ "leasedLand" [is home 1]
  for id in ["futureAdvances", "oldLoan"] do ask_ id [isNot debt 0]
  ask_ "oldNote" [isNot note 0]
  ask_ "lessWithheld" [is foreign_ 1]
  ask_ "specialLoan" [isNot debt 0]
  let recorded := "When the document is recorded"
  let clerk := "None; the county clerk collects it"
  let onDeed := fun id label gov form t args conds => line id label gov .business form recorded .document t args conds
  step_ (onDeed "deedTax" "State stamp tax on the deed" .florida "Form DR-219" tDeedState [price] [])
  step_ (onDeed "deedSurtax" "County surtax on the deed" .miamiDade "Form DR-219" tDeedSurtax [price] [is home 0])
  step_ (onDeed "mortgageTax" "Stamp tax on the mortgage" .florida clerk tMortgage [debt, 0] [isNot debt 0])
  step_ (onDeed "intangibleTax" "Intangible tax on the mortgage" .florida clerk tIntangible [debt, 0, debt, 0] [isNot debt 0])
  step_ { onDeed "noteTax" "Stamp tax on the separate note" .florida "Form DR-228" tNote [note] [isNot note 0] with note := "At most $2,450 for one note. A note that the mortgage secures is taxed with the mortgage, not here.", due := "The 20th of the month after the note is signed" }
  step_ (line "sellerTax" "Withheld from the foreign seller" .federal .seller "Forms 8288 and 8288-A" "The 20th day after the transfer" .document tFirpta [price, livesThere, 0, 0, 0] [is foreign_ 1]
    "The buyer keeps this part of the price and pays it to the IRS. It is an advance on the seller's own tax.")
  step_ (result "total" "Total" .document (← linesSoFar (byPayer .business)))
  step_ (result "withheld" "Withheld" .document (← linesSoFar (byPayer .seller)))

/-! ## The yearly property tax bill -/

def billForm := "Tax bill from the Tax Collector"
def billDue := "From November 1; late on April 1"
/-- The four parts of a bill, all for the same row of the county's chart. The schools' taxable value can be higher than that of the other levies: the limit of 10% on yearly increases does not count for school taxes
(s. 193.1555(2), (3), Fla. Stat.). -/
def billSteps (pre what : String) (conds : List Cond) (schools value area : Expr) : B Unit := do
  let part := fun id label t args => step_ (line (pre ++ id) ("Property tax on " ++ what ++ ": " ++ label) .miamiDade .business billForm billDue .bill t args conds)
  part "Schools" "schools" tSchools [schools]
  part "County" "county" tCounty [value, area]
  part "City" "city or unincorporated area" tCity [value, area]
  part "Regional" "regional districts" tRegional [value]
/-- The rows of the county's chart, and one more for an area that was not given. -/
def areaInput : Input := choice "area" "Row of the Property Appraiser's millage chart for the property" (MiamiDade.areas ++ ["Not stated"])
def areaStated : Option Ival := some ⟨0, 37⟩

/-- The taxable value for school taxes, or -1 if it was not given. It is often higher, so nothing is filled in. -/
def schoolValueInput (name : String) : Input :=
  ⟨name, "cents", -1, maxAmt, "Taxable value for school taxes, or -1 if it was not stated. The tax bill and the notice of proposed taxes show it apart from the other value, because the limit of 10% on yearly increases does not count for school taxes"⟩
/-- The rates and dates are those of 2026, so any other year is refused. -/
def yearInput : Input := ⟨"year", "count", 2026, 2026, "Calendar year of the taxes. Only 2026 is covered"⟩

def propertyPlan : Plan := B.plan "PropertyBill" "the property tax bill for 2026, before the discount for paying early." "" do
  let schools ← input (schoolValueInput "schoolValue")
  let value ← input (amt "value" "Taxable value of the property for all other taxes: county, city and regional districts")
  let area ← input areaInput
  let _ ← input yearInput
  let row ← step (hidden "row" .bill (.amount area) [] areaStated)
  let forSchools ← step (hidden "schoolsStated" .bill (.amount schools) [] (some ⟨0, maxAmt⟩))
  billSteps "bill" "the property" [] forSchools value row
  step_ (result "total" "Total" .bill (← linesSoFar anyLine))

/-! ## A year of payroll -/

/-- Totals over the groups of employees. Every one is a number of employees times one employee's amount for the year or for a quarter. -/
structure Staff where
  people : Expr
  wages : Expr
  incomeTax : Expr
  socialSecurity : Expr
  medicare : Expr
  additional : Expr
  ssWages : List Expr
  quarterWages : List Expr
  futaWages : Expr
  rtWages : List Expr
  /-- pay that employees put into 401(k) plans before tax -/
  deferred : Expr

def staff : B Staff := do
  let n ← rowInput ⟨"employees", "count", 0, 100000, "Number of employees in the group"⟩
  let a ← rowInput annualInput
  let p ← rowInput periodsInput
  let w4 ← w4Inputs.mapM rowInput
  let k ← rowInput ⟨"deferral", "cents", 0, deferralLimit.value, "What one employee puts into a 401(k) plan in the year before tax (traditional elective deferrals, the same part of every paycheck)"⟩
  let b ← rowInput predecessorInput
  let sum := fun id doc each => rowSum id doc maxTotal n each
  let quarters := fun id doc (r : Rule) => ["1", "2", "3", "4"].zipIdx.mapM fun (q, i) => sum (id ++ q) (doc ++ " in quarter " ++ q) (r.onRow (([a, p, .lit i, b] : List RowE).take r.inputs.length))
  let people ← rowSum "people" "Employees" 5000000 n (.lit 1)
  let wages ← sum "totalWages" "Wages" a
  let fit ← sum "incomeTaxTotal" "Federal income tax withheld" (yearIncomeTax.onRow ([a.less k, p] ++ w4))
  let ss ← sum "socialSecurityTotal" "Social Security withheld" (yearSs.onRow [a, p, b])
  let med ← sum "medicareTotal" "Medicare tax withheld" (yearMedicare.onRow [a, p])
  let add ← sum "additionalMedicareTotal" "Additional Medicare Tax withheld" (yearAdditional.onRow [a, p, b])
  let ssW ← quarters "ssWages" "Social Security wages" quarterSsWages
  let qW ← quarters "wagesQuarter" "Wages" quarterWages
  let futaW ← sum "futaWages" "FUTA wages" (futaWages.onRow [a, b])
  let rtW ← quarters "rtWages" "Florida taxable wages" quarterRtWages
  let deferred ← sum "deferredTotal" "Pay put into 401(k) plans" k
  -- Each row may add only 0 here: a group that defers more than its pay is refused.
  let _ ← rowSum "deferredTooMuch" "Deferrals above the pay" 0 n (k.less a) .year 0
  pure ⟨people, wages, fit, ss, med, add, ssW, qW, futaW, rtW, deferred⟩

def paidChecks := "The amounts withheld from every paycheck of the year, added up."
def quarterly := "Four quarterly returns, each computed once on the wages of all employees."
def isPayrollForm (s : Step) : Bool := [form941, form940, formRt6].any fun f => Nat.beq (key f) (key s.form)
/-- What the payroll returns of the year say. `rate` is the employer's Florida rate. -/
def payrollSteps (t : Staff) (rate : Expr) : B Unit := do
  let some_ := [atLeast t.people 1]
  let r ← step (hidden "rateUsed" .year (.amount rate) some_ (some ⟨100, 6400⟩))
  let fromPay := fun id label total via => step_ {
    id := id, val := .amount total, per := .year, conds := some_, shown := .tax, label := label, gov := .federal, by_ := .employee, form := form941, due := due941,
    note := paidChecks, via := some via, base := some t.wages }
  let onTop := fun id label gov form due tax args note => step_ { line id label gov .business form due .year tax args some_ note with base := some t.wages }
  fromPay "yearIncomeTax" "Federal income tax" t.incomeTax tYearFitw
  fromPay "yearSocialSecurity" "Social Security" t.socialSecurity tYearSs
  fromPay "yearMedicare" "Medicare" t.medicare tYearMed
  fromPay "yearAdditionalMedicare" "Additional Medicare Tax" t.additional tYearAddMed
  onTop "yearEmployerSocialSecurity" "Social Security, employer share" .federal form941 due941 tSsYear t.ssWages quarterly
  onTop "yearEmployerMedicare" "Medicare, employer share" .federal form941 due941 tMedYear t.quarterWages quarterly
  onTop "yearFuta" "Federal unemployment tax (FUTA)" .federal form940 due940 tFutaYear [t.futaWages, zero] ("Computed once on the wages of all employees for the year, as on Form 940. " ++ noteFuta)
  onTop "yearReemployment" "Florida reemployment tax" .florida formRt6 dueRt6 tRtYear (t.rtWages ++ [r]) quarterly
  assume_ "quarterlyForms" "You file Form 941 every quarter. If the IRS has told you in writing to file Form 944 once a year, your own share of Social Security and Medicare is rounded once instead of four times, which can change each by up to two cents." some_

def payrollPlan : Plan := B.plan "PayrollYear" "the payroll taxes of one year for groups of employees who are paid the same on every payday, as the quarterly and yearly returns settle them." "Groups" do
  let rate ← input rateInput
  let t ← staff
  payrollSteps t rate
  step_ (result "wages" "Wages" .year t.wages)
  let w ← step (result "withheld" "Withheld" .year (← linesSoFar (byPayer .employee)))
  step_ (result "deferred" "Deferred" .year t.deferred)
  step_ (result "net" "Net" .year (.max 0 (t.wages - t.deferred - w)))
  step_ (result "employerTax" "EmployerTax" .year (← linesSoFar (byPayer .business)))

/-! ## A business year -/

/-- The amounts behind a corporation's income computation and the owner's. -/
def signedYear : Option Ival := some ⟨-maxAmt, maxAmt⟩

def corporationSteps (profit : Expr) (factors : List Expr) (multi : Expr) (corp : Cond) : B Unit := do
  let fraction ← step (hidden "fraction" .year (.tax tFraction (factors ++ [0, 0, 0])) [corp])
  let state ← step (line "floridaCorporate" "Florida corporate income tax" .florida .business "Form F-1120" "May 3, 2027" .year tFloridaCorporate [profit, fraction, 0, 0, 0] [corp]
    "Computed first, because the federal tax allows a deduction for it.")
  step_ (income "lessFlorida" "Florida corporate income tax" (0 - state) [corp] "Deductible for the federal tax, but not for Florida's own.")
  step_ { income "federalTaxable" "Federal taxable income" (profit - state) [corp] with shown := .result }
  let federal ← step (line "federalCorporate" "Federal corporate income tax" .federal .business "Form 1120" "April 15, 2027" .year tFederalCorporate [profit, fraction, zero, zero, zero, zero, zero] [corp]
    "Estimated payments are due on April 15, June 15, September 15 and December 15, 2026.")
  step_ (income "lessFederal" "Federal corporate income tax" (0 - federal) [corp])
  step_ { income "afterTaxes" "Profit after income taxes" (profit - state - federal) [corp] with shown := .result }
  assume_ "noMinimumTax" "You said that the corporation does not belong to a very large group, so the federal corporate minimum tax is not due. It applies to groups whose financial statement income averages more than $1,000,000,000 a year (IRC 55(b)(2), 59(k)(1))." [corp]
  assume_ "onlyFlorida" "The corporation does business only in Florida." [corp, is multi 0]
  assume_ "noDividends" "Dividends are not included. Owners pay their own tax on them." [corp]

def ownerSteps (profit wages status other ownerWages service entity : Expr) : B Unit := do
  let owned := atMost entity 1
  let sole := is entity 0
  let sCorp := is entity 1
  let mine := fun id label form note tax args conds => line id label .federal .owner form "April 15, 2027" .year tax args conds note
  let joint ← step (hidden "joint" .year (.amount one) [is status 1])
  let gain ← step (hidden "gain" .year (.amount (.max 0 profit)) [sole] (some ⟨0, maxPay⟩))
  let se ← step (mine "ownSelfEmployment" "Self-employment tax" "Schedule SE" "Social Security and Medicare for the owner." tSelfEmployment [gain, ownerWages] [sole])
  let net ← step (hidden "netEarnings" .year (.tax tNetEarnings [gain]) [sole])
  step_ { mine "ownAdditionalMedicare" "Additional Medicare Tax" "Form 8959" "On the owner's wages and business earnings together. Tax an employer already withheld counts as paid." tAddMedOwed [ownerWages, net, status, zero] [owned]
    with shown := .taxIfDue }
  step_ (income "lessSelfEmployment" "Self-employment tax" (0 - se) [sole] "Half of it is deducted from the owner's income.")
  assume_ "sCorporation" "The S corporation pays no income tax itself. One owner holds all shares, takes a reasonable salary (included in the payroll) and reports the profit on their own return." [sCorp]
  let loss ← step { id := "lossNotAllowed", val := .tax tExcessLoss [.max 0 (0 - profit), 0, joint], per := .year, conds := [owned], shown := .incomeIfAny, label := "Loss that cannot be used this year", note := "Carried to later years." }
  let all ← step (hidden "ownerIncome" .year (.amount (profit + loss + other)) [owned] signedYear)
  step_ (income "otherOwnerIncome" "Owner's other income" other [owned])
  let before ← step { id := "beforeDeduction", val := .tax tTaxable [all, se, 0, status, zero, zero, zero, zero, zero], per := .year, conds := [owned], shown := .result, label := "Taxable income before the business income deduction", note := "After the standard deduction." }
  let qualifiedSole ← step (hidden "qualifiedSole" .year (.tax tQbiIncome [profit, se, zero, zero, zero]) [sole])
  let qualifiedShare ← step (hidden "qualifiedShare" .year (.amount (.max 0 profit)) [sCorp])
  let qualified ← step (hidden "qualified" .year (.amount (qualifiedSole + qualifiedShare)) [owned] (some ⟨-25000000000, 25000000000⟩))
  let wagesPaid ← step (hidden "wagesPaid" .year (.amount wages) [owned] (some ⟨0, 500000000000⟩))
  let qbi ← step (hidden "businessDeduction" .year (.tax tQbi [qualified, wagesPaid, 0, before, 0, status, service, one, zero, zero]) [owned])
  step_ (income "lessDeduction" "Business income deduction" (0 - qbi) [owned] "Up to 20% of qualified business income.")
  let taxable ← step { id := "ownerTaxable", val := .tax tTaxable [all, se, qbi, status, zero, zero, zero, zero, zero], per := .year, conds := [owned], shown := .result, label := "Owner's taxable income" }
  let baseWithout ← step (hidden "taxableWithout" .year (.tax tTaxable [other, 0, 0, status, zero, zero, zero, zero, zero]) [owned])
  let without ← step (hidden "taxWithout" .year (.tax tIndividual [baseWithout, status]) [owned])
  let tax ← step (mine "ownIncomeTax" "Owner's income tax" "Form 1040" "On the owner's whole return, including other income." tIndividual [taxable, status] [owned])
  step_ { income "ownIncomeTaxResult" "Owner's income tax" tax [owned] with shown := .result }
  step_ (income "causedByBusiness" "Part caused by this business" (tax - without) [owned] "The tax above less the tax the owner would pay without the business.")
  assume_ "noStateTax" "Florida has no personal income tax." [owned]
  assume_ "simpleReturn" "The owner takes part in the business, uses the standard deduction, is under 65 and not blind, and is nobody's dependent. For a married owner who files separately, the spouse does not itemize. There are no capital gains, dependents or credits, and the alternative minimum tax is not checked." [owned]
  assume_ "wageLimit" "The deduction limit for higher incomes counts the wages paid but not the cost of buildings and equipment, which can only raise it." [owned]

def governments : List (String × String × Gov) := [("federal", "Federal", .federal), ("florida", "Florida", .florida), ("county", "County", .miamiDade)]
def fromGov (g : Gov) (qs : List Payer) (s : Step) : Bool := decide (s.gov = g) && qs.any fun q => decide (s.by_ = q)
def fromAny (qs : List Payer) (s : Step) : Bool := qs.any fun q => decide (s.by_ = q)
/-- Who bears a tax, for the summary: the business, the owner, or customers and employees whose money is only passed on. -/
def bearers : List (String × String × List Payer) := [("Business", "Business", [.business]), ("Owner", "Owner", [.owner]), ("Collected", "Collected", [.customer, .employee])]

def yearPlan : Plan := B.plan "BusinessYear" "the taxes of a business in Miami-Dade County for one calendar year, 2026: taxes that are deductible come first, then the income taxes that deduct them, Florida's before the federal." "Groups" do
  let entity ← input (choice "entity" "Legal form of the business" ["Sole owner", "S corporation", "C corporation"])
  let revenue ← input (amt "revenue" "All income of the year, without sales taxes collected")
  let expenses ← input (amt "expenses" "Deductible costs other than wages and the taxes computed here")
  let rate ← input rateInput
  let covered ← input (yesNo "offersCoverage" "Does the employer offer health coverage to at least 95% of its full-time employees, or to all but five of them?")
  let goods ← input (amt "taxableGoods" "The year's taxable sales of goods and services")
  let rooms ← input (amt "roomSales" "The year's taxable room sales")
  let food ← input (amt "foodSales" "The year's taxable sales of food and drink")
  let place ← input (zoneInput "Where rooms and food are sold")
  let hotel ← input (yesNo "inHotel" "Is the food sold in a hotel or motel?")
  let alcohol ← input (yesNo "servesAlcohol" "Is the business licensed to serve alcohol on the premises?")
  let opened ← input { openedStated with
    unit := "choice:Open since last year or longer,Opened this year,Not stated", hi := 2, doc := "Did the place that serves food open this year? Choose \"Opened this year\" also if it opened fewer than 45 days before the end of last year" }
  let last ← input { lastYearInput with doc := "Gross revenue of the establishment in the previous calendar year" }
  let first ← input first45Input
  let firstFood ← input (amt "first45DaysFood" "The part of the year's food and drink sales made in the first 45 days of business, for a new place")
  let veterans ← input veteransInput
  let area ← input areaInput
  let land ← input (amt "realProperty" "Taxable value of land and buildings for all taxes except those of the schools")
  let equipment ← input (amt "equipment" "Assessed value of furniture, machines and tools")
  let status ← input { statusInput with name := "ownerStatus", doc := "Filing status of the owner" }
  let other ← input (signed "ownerOtherIncome" "The owner's ordinary income from other sources, wages included")
  let ownerWages ← input (amt "ownerWages" "The part of it that is wages")
  let service ← input (yesNo "serviceBusiness" "Is it a specified service business (health, law, accounting, consulting, finance and similar)?")
  let multi ← input (yesNo "multiState" "Is the corporation also taxable in another state?")
  let factors ← (Florida.apportionment.inputs.take 6).mapM input
  let large ← input (choice "minimumTaxGroup" "Has the corporation, together with all companies under common control, ever averaged more than $1,000,000,000 a year of financial statement income over three years ending after 2021?" ["No", "Yes", "Not stated"])
  let landSchools ← input (schoolValueInput "realPropertySchools")
  let _ ← input yearInput
  let months ← input ⟨"subsidyMonths", "count", -1, 12, "Months of 2026 without an offer of coverage in which the Marketplace certified to the employer that a full-time employee had a subsidized health plan, or -1 if this was not stated"⟩
  let average ← input ⟨"averageLastYear", "count", -1, 5000000, "Average number of full-time employees last year (30 hours a week or more, with part-time hours counted as full-time equivalents), or -1 if this was not stated. A business that is new this year states what it expects for this year"⟩
  let fullTime ← input ⟨"fullTimeEmployees", "count", -1, 5000000, "Full-time employees in each of these months, or -1 if this was not stated"⟩
  let t ← staff
  -- Payroll
  payrollSteps t rate
  let employerTax ← step (hidden "employerTax" .year (.amount (← linesSoFar fun s => byPayer .business s && isPayrollForm s)))
  assume_ "samePay" "Pay is the same on every payday, and each employee works for you all year. Overtime, tips, benefits and employer contributions to retirement plans are not included. Nobody claims on Form W-4 to be exempt from income tax withholding." [atLeast t.people 1]
  assume_ "deferrals" "Pay that employees put into a 401(k) plan before tax lowers only the income tax withheld. It stays in the wages for all other payroll taxes and in your deductible wages. Catch-up contributions from age 50 and Roth contributions are not included." [isNot t.deferred 0]
  -- Health coverage: an amount only from stated facts. `possible` is the payment for one month if all employees were full-time, so the sentences leave out employers that are too small for any payment.
  let noOffer := is covered 0
  let possible ← step (hidden "coveragePossible" .month (.tax tAcaMonth [t.people, zero]) [noOffer])
  let payment ← step { line "coveragePayment" "Payment for not offering health coverage" .federal .business "Letter 226-J" "When the IRS sends a bill" .year tAcaYear [.max 0 fullTime, .max 0 average, .max 0 months]
    [noOffer, atLeast months 1, atLeast average 0, atLeast fullTime 0] "One payment for each month in which a full-time employee was certified as having a subsidized health plan. It cannot be deducted." with shown := .taxIfDue }
  assume_ "coverageMonths" "The payment for not offering health coverage is not included, because you did not say in how many months the Marketplace certified to you that a full-time employee had a subsidized health plan. It is due for such months if you averaged 50 or more full-time employees last year." [noOffer, isNot possible 0, is months (-1)]
  assume_ "coverageAverage" "The payment for not offering health coverage is not included, because you did not state last year's average number of full-time employees. It is due if that was 50 or more." [noOffer, isNot possible 0, atLeast months 1, is average (-1)]
  assume_ "coverageFullTime" "The payment for not offering health coverage is not included, because you did not state the number of full-time employees in the months with a subsidized plan." [noOffer, isNot possible 0, atLeast months 1, is fullTime (-1)]
  assume_ "coverageSame" "The number of full-time employees was the same in each month with a subsidized health plan." [isNot payment 0]
  assume_ "coverageOffered" "You offer health coverage. If it is too expensive for an employee or covers too little, and the employee has a subsidized plan instead, another payment can be due (IRC 4980H(b)). It is not included." [is covered 1, atLeast t.people 1]
  -- Sales
  let onTotal := "Computed on the year's total, so it is an estimate: the tax is due on each receipt."
  let zoneRooms ← step (hidden "zoneRooms" .year (.amount place) [isNot rooms 0] stated)
  let zoneFood ← step (hidden "zoneFood" .year (.amount place) [isNot food 0] stated)
  salesTaxSteps "goods" " on goods and services" .year [isNot goods 0] goods goods onTotal
  salesTaxSteps "rooms" " on rooms" .year [isNot rooms 0] rooms rooms onTotal
  roomSteps "room" .year [isNot rooms 0] rooms place zoneRooms
  salesTaxSteps "food" " on food and drink" .year [isNot food 0] food food onTotal
  let mine := homelessWhere [isNot food 0] place hotel alcohol
  foodSteps "food" .year [isNot food 0] food place zoneFood hotel do
    step_ (hidden "foodOpened" .year (.amount opened) mine (some ⟨0, 1⟩))
    let later ← step (hidden "foodLater" .year (.amount (food - firstFood)) (mine ++ [is opened 1]) (some ⟨0, maxAmt⟩))
    homelessLine "foodHomeless" "Homeless and domestic violence tax" .year (mine ++ [is opened 0]) [food, zero, last, zero, veterans, zoneFood] homelessOld
    homelessLine "foodHomelessStart" "Homeless and domestic violence tax, first 45 days" .year (mine ++ [is opened 1]) [firstFood, one, zero, zero, veterans, zoneFood] homelessNew
    homelessLine "foodHomelessLater" "Homeless and domestic violence tax, after 45 days" .year (mine ++ [is opened 1]) [later, one + one, zero, first, veterans, zoneFood]
      "Due because the revenue of the first 45 days, divided by 45 and multiplied by 365, is more than $400,000."
    assume_ "oneStatus" "The homeless and domestic violence tax uses one status for the whole year. If yours changed on February 1, January still follows the old one." (mine ++ [is opened 0])
    assume_ "mayStop" "A new place whose projected revenue is $400,000 or less stops collecting the homeless and domestic violence tax after 45 days and tells the county within 20 days." (mine ++ [is opened 1])
  let sales ← step (hidden "allSales" .year (.amount (goods + rooms + food)))
  assume_ "salesOnTotal" "Sales taxes are computed on the year's total. Your returns add up tax charged on each receipt, so they can differ by some cents, and by more if you sell single items for over $5,000 (the county surtax stops there)." [isNot sales 0]
  assume_ "noAllowance" "The collection allowance for filing sales tax returns on time is not subtracted." [isNot sales 0]
  -- Property
  let landAny ← step (hidden "landOwned" .bill (.amount (land + .max 0 landSchools)))
  let owned ← step (hidden "owned" .bill (.amount (landAny + equipment)))
  let row ← step (hidden "row" .bill (.amount area) [isNot owned 0] areaStated)
  let schools ← step (hidden "landSchoolValue" .bill (.amount landSchools) [isNot landAny 0] (some ⟨0, maxAmt⟩))
  billSteps "land" "land and buildings" [isNot landAny 0] schools land row
  let taxedEquipment ← step (hidden "taxedEquipment" .bill (.tax tTangible [equipment]))
  billSteps "equipment" "equipment" [isNot taxedEquipment 0] taxedEquipment taxedEquipment row
  assume_ "smallEquipment" "Equipment worth $25,000 or less is not taxed, if you file Form DR-405 on time." [isNot equipment 0, is taxedEquipment 0]
  assume_ "noDiscount" "Property tax is shown before the discount for paying early (4% in November) and without fees such as waste collection that appear on the same bill." [isNot owned 0]
  let propertyTax ← step (hidden "propertyTax" .year (.amount (← linesSoFar fun s => fromGov .miamiDade [.business] s)))
  -- Profit before income taxes
  step_ (income "incomeRevenue" "Revenue" revenue [] "Without the sales taxes collected from customers.")
  step_ (income "lessExpenses" "Business expenses" (0 - expenses))
  step_ (income "lessWages" "Wages" (0 - t.wages) [isNot t.wages 0])
  step_ (income "lessEmployerTax" "Employer's payroll taxes" (0 - employerTax) [isNot t.wages 0])
  step_ (income "lessPropertyTax" "Property taxes" (0 - propertyTax) [isNot propertyTax 0])
  let profit ← step { income "profit" "Profit before income taxes" (revenue - expenses - t.wages - employerTax - propertyTax) with shown := .result, guard := signedYear }
  assume_ "deductible" "All expenses you entered are deductible this year. Credits, losses from earlier years and special deductions are not included."
  -- Income taxes
  step_ (hidden "minimumTaxCheck" .year (.amount large) [is entity 2] (some ⟨0, 0⟩))
  corporationSteps profit factors multi (is entity 2)
  ownerSteps profit t.wages status other ownerWages service entity
  assume_ "leftOut" "Not included: the local business tax, licence fees, the base erosion tax of groups with $500,000,000 or more in receipts, and taxes on particular products such as fuel, alcohol and tobacco. The portal's rule list has calculators for many of them."
  -- Totals
  for (id, field, g) in governments do
    for (who, whoField, qs) in bearers do
      step_ (result (id ++ who) (field ++ whoField) .year (← linesSoFar (fromGov g qs)))
  for (who, whoField, qs) in bearers do
    step_ (result ("all" ++ who) whoField .year (← linesSoFar (fromAny qs)))

/-! ## Estimated income tax -/

/-- The ends of the four parts of a tax year, with the dates for the calendar year 2026. The numbers are written as sums of ones, because a plan holds no other numbers. -/
def quarters : List (String × String × Expr × String × String) :=
  [("1", "First", one, "April 15, 2026", "June 1, 2026"), ("2", "Second", one + one, "June 15, 2026", "June 30, 2026"), ("3", "Third", one + one + one, "September 15, 2026", "September 30, 2026"),
   ("4", "Fourth", one + one + one + one, "December 15, 2026", "December 31, 2026")]

/-- It asks for nothing about this year, so the wrong year cannot be entered. -/
def estimatePlan : Plan := B.plan "EstimatedTax" "the four estimated income tax payments of a corporation for 2026, based on last year alone, so that no payment is short whatever this year's profit is." "" do
  let prior ← input (amt "federalTaxLastYear" "Total tax shown on last year's federal return")
  let income_ ← input ⟨"incomeLastYear", "cents", -maxAmt, maxAmt, "Last year's adjusted federal income on the Florida return: federal taxable income with Florida's additions, among them Florida tax deducted, and subtractions"⟩
  let fraction ← input ⟨"fraction", "fraction", 0, 1000000, "Last year's Florida apportionment fraction to six decimals; 1,000,000 for a corporation doing business only in Florida"⟩
  let full ← input (yesNo "lastYearCounts" "Was last year a full tax year of 12 months, and did the corporation file its federal and Florida returns for it?")
  let largest ← input (amt "largestIncome" "Highest federal taxable income in any of the last three years, also of a business that the corporation took over")
  step_ (hidden "lastYearCheck" .year (.amount full) [] (some ⟨1, 1⟩))
  step_ (hidden "taxShown" .year (.amount prior) [] (some ⟨1, maxAmt⟩))
  step_ (hidden "notLarge" .year (.amount largest) [] (some ⟨0, estLarge.value - 1⟩))
  let state ← step (hidden "floridaTaxLastYear" .year (.tax tFloridaCorporate [income_, fraction, 0, 0, 0]))
  for (n, name, _, due, _) in quarters do
    step_ { line ("federal" ++ n) (name ++ " federal estimated payment") .federal .business "Estimated tax" due .year tFederalInstallment [prior] with field := "Federal" ++ n }
  for (n, name, e, _, due) in quarters do
    step_ { line ("florida" ++ n) (name ++ " Florida estimated payment") .florida .business "Form F-1120ES" due .year tFloridaInstallment [state, e] with field := "Florida" ++ n }
  step_ (result "federalTotal" "FederalTotal" .year (← linesSoFar (fromGov .federal [.business])))
  step_ (result "floridaTotal" "FloridaTotal" .year (← linesSoFar (fromGov .florida [.business])))
  assume_ "safe" "These payments avoid underpayment charges whatever this year's tax is. If this year's tax will be lower than last year's, smaller payments can be enough."

/-! ## The return of a freelancer -/

/-- What the plan `freelancerPlan` cannot handle. Most entries can change a line of the return. Some are cautious: they also refuse a person whose lines would be the same, because the facts that would settle it are
not asked (a relative in the home at a high income, for example). The questions of the groups "Your health insurance" and "Your SEP" are about the amount entered, so for an amount of zero the true answer is no. -/
def freelancerScope : List ScopeQuestion :=
  [⟨"otherPeriod", "You", "Is the return for anything other than the calendar year 2026?", "Only returns for the calendar year 2026 are supported. Rates and limits of other years are different.", "Form 1040 (2026)", "federal/pubs/f1040-2026.txt", "For the year Jan. 1–Dec. 31, 2026"⟩,
   ⟨"notUsResident", "You", "Were you a nonresident or dual-status alien, or a resident of a US territory, at any time in 2026, or did any of your income come from a territory?", "The standard deduction and the taxed income follow other rules for you.", "Form 1040 (2026), line 12c", "federal/pubs/f1040-2026.txt", "You were a dual-status alien"⟩,
   ⟨"married", "You", "Were you married or in a registered domestic partnership at any time in 2026?", "Not supported yet. A joint or separate return uses other brackets, also for the year in which a spouse died. And if a marriage ended during 2026, community property laws can give part of your income to your former spouse.", "IRC 7703(a); Form 1040 (2026), Filing Status", "federal/pubs/f1040-2026.txt", "Married filing jointly (even if only one had income)"⟩,
   ⟨"otherStatus", "You", "Do you file with any status other than Single, such as head of household?", "Only the filing status Single is supported.", "Form 1040 (2026), Filing Status", "federal/pubs/f1040-2026.txt", "Head of household (HOH)"⟩,
   ⟨"dependent", "You", "Can someone else claim you as a dependent?", "The standard deduction of a dependent is smaller.", "IRC 63(c)(5); Form 1040 (2026), line 12a", "federal/pubs/f1040-2026.txt", "Someone can claim"⟩,
   ⟨"ownDependents", "You", "Do you have a child or another dependent?", "Credits for children and dependents are not supported yet.", "IRC 24; Form 1040 (2026), line 19", "federal/pubs/f1040-2026.txt", "Child tax credit or credit for other dependents from Schedule 8812"⟩,
   ⟨"relative", "You", "Did a brother, sister, niece, nephew, stepchild, grandchild or foster child who was younger than you and under 24, or one of any age who is permanently disabled, live with you for more than half of 2026?", "You may be entitled to the earned income credit with a qualifying child, even if the relative is not your dependent. This credit is not supported yet. The check is cautious: it does not look at your income.", "IRC 32(c)(1)(A)(i), (3), 152(c); Form 1040 (2026), line 27a", "federal/usc/sections/s32.txt", "any individual who has a qualifying child for the taxable year, or"⟩,
   ⟨"senior", "You", "Were you born before January 2, 1962?", "From 65 on the standard deduction is larger and there is an extra deduction for seniors. Neither is supported yet.", "IRC 63(f), 151(d)(5)(C); Form 1040 (2026), line 12d", "federal/pubs/f1040-2026.txt", "Were born before January 2, 1962"⟩,
   ⟨"blind", "You", "On December 31, 2026, were you blind, or was your sight 20/200 or less in the better eye with glasses, or your field of vision 20 degrees or less?", "The larger standard deduction for blind persons is not supported yet.", "IRC 63(f)(2), (4); Form 1040 (2026), line 12d", "federal/usc/sections/s63.txt", "an individual is blind only if his central visual acuity does not exceed 20/200 in the better eye with correcting lenses"⟩,
   ⟨"notSoleOwner", "Your business", "Is the business a partnership or a corporation, or is it taxed as one?", "Only a business that you own alone and report on Schedule C is supported. An LLC with one owner is fine unless it chose to be taxed as a corporation.", "Schedule C (Form 1040) (2026)", "federal/pubs/f1040sc-2026.txt", "(Sole Proprietorship)"⟩,
   ⟨"otherBusiness", "Your business", "Do you have a second business, a farm, or a share in a partnership or S corporation?", "Several businesses are combined by rules that are not supported yet.", "Schedule SE (2026), line 2", "federal/pubs/f1040sse-2026.txt", "Net profit or (loss) from Schedule C, line 31; and Schedule K-1 (Form 1065), box 14, code A"⟩,
   ⟨"notActive", "Your business", "Is it a hobby, or a business in which you do not materially participate?", "A hobby is not a business. Without material participation, losses and the minimum business income deduction follow other rules.", "IRC 199A(i)(2)(B), 469; Schedule C (2026), line G", "federal/pubs/f1040sc-2026.txt", "Did you “materially participate” in the operation of this business during 2026?"⟩,
   ⟨"ownWork", "Your business", "Does the business earn its money with little work of your own, for example from equipment, property or money you invested?", "The deductions for a SEP and for health insurance need a business in which your own work matters for the income. Any other business is refused, also without these deductions, to be cautious.", "IRC 401(c)(2)(A)(i), 162(l)(2)(A), 404(a)(8)", "federal/usc/sections/s401.txt", "only with respect to a trade or business in which personal services of the taxpayer are a material income-producing factor"⟩,
   ⟨"specialWork", "Your business", "Are you a minister, a member of a religious order, a church or statutory employee, a notary public or a public official, or is part of your pay exempt from self-employment tax, or do you use an optional method for it?", "Self-employment tax works differently for you.", "Schedule SE (2026), Part I, line A, and Part II", "federal/pubs/f1040sse-2026.txt", "If you are a minister, member of a religious order, or Christian Science practitioner"⟩,
   ⟨"formerEmployer", "Your business", "Do you do the same work for a company that employed you in the last three years?", "The law then presumes that you are still an employee for the business income deduction.", "26 CFR 1.199A-5(d)(3)", "federal/cfr/t26/part1.txt", "is presumed, for three years after ceasing to be treated as an employee for Federal employment tax purposes, to be in the trade or business of performing services as an employee"⟩,
   ⟨"cooperative", "Your business", "Are you a patron of an agricultural or horticultural cooperative?", "The business income deduction must then be figured on Form 8995-A.", "IRC 199A(b)(7), (g); Form 8995 (2026)", "federal/usc/sections/s199A.txt", "In the case of any qualified trade or business of a patron of a specified agricultural or horticultural cooperative"⟩,
   ⟨"lossesCarried", "Your business", "Do you carry a loss from an earlier year into 2026?", "Loss carryforwards change income and the business income deduction. They are not supported yet.", "IRC 199A(c)(2), 172; Form 8995 (2026), line 3", "federal/usc/sections/s199A.txt", "such amount shall be treated as a loss from a qualified trade or business in the succeeding taxable year."⟩,
   ⟨"foreign", "Your business", "Did you earn any of the income outside the United States, or pay foreign tax?", "Foreign income, exclusions and credits are not supported yet.", "IRC 199A(c)(3)(A)(i), 911; Schedule 1 (2026), line 8d", "federal/pubs/f1040s1-2026.txt", "Foreign earned income exclusion from Form 2555"⟩,
   ⟨"inventory", "Your business", "Do you make or resell goods and keep a stock of them?", "The cost of goods sold has to be worked out from your stock at the start and the end of the year. That is not supported yet.", "IRC 471; Schedule C (2026), Part III", "federal/pubs/f1040sc-2026.txt", "Inventory at beginning of year."⟩,
   ⟨"specialIncome", "Your business", "Does a special tax rule apply to some of the income: tribal fishing rights, a long-term contract, gains on foreign currency, or averaging for farming and fishing?", "Such income is taxed or counted in another way, which is not supported.", "IRC 1402(a)(15), 199A(c)(3)(B), 460, 1301", "federal/usc/sections/s1402.txt", "the special rules of section 7873"⟩,
   ⟨"receiptsWrong", "Your totals", "Does your total of gross receipts leave out anything you earned in 2026 (cash, crypto, work without a Form 1099)? Or does it include anything that is not income of 2026, such as a payment that bounced, a loan or money of another year?", "Correct the total of your gross receipts first. Every line below depends on it.", "IRC 61, 451; Schedule C (2026), line 1", "federal/pubs/f1040sc-2026.txt", "Gross receipts or sales. See instructions for line 1"⟩,
   ⟨"refunds", "Your totals", "Did you give any customer money back in 2026?", "Refunds have a line of their own on Schedule C. They are not supported yet.", "Schedule C (2026), line 2", "federal/pubs/f1040sc-2026.txt", "Returns and allowances"⟩,
   ⟨"expensesWrong", "Your totals", "Does your total of expenses include personal costs, private or commuting miles, meals in full, equipment that has to be depreciated, anything you did not really pay in 2026, or anything twice?", "Correct the total of your expenses first. Every line below depends on it.", "IRC 162, 262, 263, 274; Schedule C (2026), line 28", "federal/usc/sections/s162.txt", "ordinary and necessary expenses paid or incurred during the taxable year in carrying on any trade or business"⟩,
   ⟨"expensesBarred", "Your totals", "Does your total of expenses include anything that the law does not let a business deduct: political or lobbying costs (also the part of association dues used for lobbying), fines, bribes, entertainment, club dues, or gifts above $25 per person?", "Such a cost cannot be deducted, or only in part, even if it was for the business. Correct the total of your expenses first.", "IRC 162(c), (e), (f), 274(a), (b)", "federal/usc/sections/s162.txt", "No deduction shall be allowed under subsection (a) for any amount paid or incurred in connection with"⟩,
   ⟨"expensesMissing", "Your totals", "Is a cost missing from your total of expenses that you want to deduct, such as a home office?", "Add it to the total of your expenses first. Every line below depends on it.", "IRC 162, 280A; Schedule C (2026), lines 28 and 30", "federal/pubs/f1040sc-2026.txt", "Expenses for business use of your home."⟩,
   ⟨"ownCosts", "Your totals", "Did you count your own health insurance or retirement savings among the expenses?", "These are not expenses of the business. They have fields of their own.", "IRC 162(l)(4), 404(a)(8); Schedule 1 (2026), lines 16 and 17", "federal/pubs/f1040s1-2026.txt", "Self-employed SEP, SIMPLE, and qualified plans"⟩,
   ⟨"paymentsWrong", "Your totals", "Does your total of estimated tax include state tax, a payment made together with a former spouse, or a payment that bounced or that you have not made yet? Or does it leave out a refund from 2025 that you left with the IRS?", "Correct the total of your payments first.", "IRC 6315, 6402(b); Form 1040 (2026), line 26", "federal/pubs/f1040-2026.txt", "2026 estimated tax payments and amount applied from 2025 return"⟩,
   ⟨"extensionPayment", "Your totals", "Did you pay any 2026 tax together with a request for more time to file?", "Such a payment goes to another line of the return. That is not supported yet.", "Form 1040 (2026), line 31; Schedule 3 (2026)", "federal/pubs/f1040-2026.txt", "Amount from Schedule 3, line 15"⟩,
   ⟨"wages", "Other income", "Did you have wages, tips or other pay from a job in 2026?", "Wages change the brackets, the Social Security part of self-employment tax and the withheld tax. They are not supported yet.", "Form 1040 (2026), line 1a; Schedule SE (2026), line 8a", "federal/pubs/f1040-2026.txt", "Total amount from Form(s) W-2, box 1"⟩,
   ⟨"investments", "Other income", "Did you have interest, dividends, or gains or losses from selling anything, digital assets included?", "Investment income has its own rates and limits and is not supported yet.", "Form 1040 (2026), lines 2 to 3 and 7", "federal/pubs/f1040-2026.txt", "Capital gain or (loss). Attach Schedule D if required"⟩,
   ⟨"otherIncome", "Other income", "Did you have any other income, taxed or not: rent, a pension, a withdrawal or rollover from a retirement account, Social Security, unemployment pay, alimony, prizes, cancelled debt?", "Only income from the one business is supported.", "Form 1040 (2026), lines 4 to 6 and 8", "federal/pubs/f1040-2026.txt", "Additional income from Schedule 1, line 10"⟩,
   ⟨"scheduleK1", "Other income", "Did you get a Schedule K-1 from anyone, such as an estate, a trust or a partnership?", "Amounts from a Schedule K-1 go to other lines of the return. They are not supported yet.", "Schedule 1 (2026), lines 5 and 24k", "federal/pubs/f1040s1-2026.txt", "Excess deductions of section 67(e) expenses from Schedule K-1 (Form 1041)"⟩,
   ⟨"healthEmployer", "Your health insurance", "In any month of the premiums you entered, could you have joined a health plan that is partly paid by your own employer, or by the employer of your dependent or of your child under 27? One day is enough, even if you did not join. A health reimbursement arrangement counts too.", "The law gives no deduction for the premiums of such a month, even if you did not join the plan. The same holds for the employer of a spouse. It does not hold for the employer of anybody else, such as a parent, nor for an offer of long-term care insurance alone.", "IRC 162(l)(2)(B); Form 7206 (2026), line 1", "federal/usc/sections/s162.txt", "eligible to participate in any subsidized health plan maintained by any employer of the taxpayer or of the spouse of"⟩,
   ⟨"healthFormer", "Your health insurance", "In any month of the premiums you entered, could you have joined a health plan that a former employer helps to pay for?", "The law speaks of any employer and does not say whether a former one counts. This engine does not decide it. That does not mean that the premiums cannot be deducted.", "IRC 162(l)(2)(B)", "federal/usc/sections/s162.txt", "any subsidized health plan maintained by any employer of the taxpayer"⟩,
   ⟨"healthPaid", "Your health insurance", "Do the premiums you entered include anything you did not really pay, such as a free month, an open bill, a payment that bounced, or part of a quote for a whole year?", "Only what was really paid counts. Enter the sum of your payments.", "IRC 162(l)(1); Form 7206 (2026), line 1", "federal/pubs/f7206-2026.txt", "Enter the total amount paid in 2026 for health insurance coverage established under your business"⟩,
   ⟨"healthPolicy", "Your health insurance", "Is any of these health policies in the name of somebody else, or kept from a former job?", "Only a policy in your name or in the name of your business is supported. That does not mean that the premiums of another policy cannot be deducted.", "IRC 162(l)(2)(A); Instructions for Form 7206 (2026)", "federal/pubs/i7206-2026.raw.txt", "a policy can be either in the name of the business or in the name of the individual."⟩,
   ⟨"healthOthers", "Your health insurance", "Do the premiums cover anyone besides you?", "Only your own cover is supported. Whether cover for somebody else counts depends on who they are.", "IRC 162(l)(1)", "federal/usc/sections/s162.txt", "for insurance which constitutes medical care for—"⟩,
   ⟨"healthKind", "Your health insurance", "Do the premiums include anything other than medical, dental or vision insurance?", "Other insurance, such as life or disability insurance, is not part of this deduction. Sharing plans are refused to be cautious.", "IRC 162(l)(1); Instructions for Form 7206 (2026)", "federal/pubs/i7206-2026.raw.txt", "health insurance, which includes medical, dental, and vision insurance"⟩,
   ⟨"longTermCare", "Your health insurance", "Do the premiums include long-term care insurance?", "Only a part of these premiums counts, and the limit depends on your age. That is not supported yet.", "IRC 162(l)(2)(C), 213(d)(10); Form 7206 (2026), line 2", "federal/usc/sections/s162.txt", "only eligible long-term care premiums (as defined in section 213(d)(10)) shall be taken into account under paragraph (1)"⟩,
   ⟨"healthYear", "Your health insurance", "Were any of the premiums paid outside 2026, or for months outside 2026 or before the business began?", "Only premiums paid in 2026 for months of 2026 under your business are supported.", "IRC 162(l)(1), (2)(A); Form 7206 (2026), line 1", "federal/pubs/f7206-2026.txt", "Enter the total amount paid in 2026 for health insurance coverage established under your business"⟩,
   ⟨"healthRefund", "Your health insurance", "Did someone else pay part of the premiums, or did you get any of the money back?", "Only what you paid yourself and did not get back counts. Enter that amount.", "IRC 162(l)(1)", "federal/usc/sections/s162.txt", "an amount equal to the amount paid during the taxable year for insurance which constitutes medical care"⟩,
   ⟨"sepAgreement", "Your SEP", "Are you without a written SEP agreement, such as Form 5305-SEP, or not sure that you have one? If you will sign one before your 2026 return is due, the answer is no.", "Without a written agreement there is no SEP, and the payment cannot be deducted as a contribution to one.", "IRC 408(k)(5); Pub. 560 (2026), ch. 2", "federal/usc/sections/s408.txt", "employer contributions to such pension are determined under a definite written allocation formula"⟩,
   ⟨"sepAccount", "Your SEP", "Is the money in anything other than a SEP IRA that a bank, a broker or an insurer keeps for you, such as an ordinary savings or investment account?", "A SEP is an individual retirement account or annuity under a SEP agreement. Money in another account is not a contribution, whatever the account is called.", "IRC 408(k)(1), (a)(2)", "federal/usc/sections/s408.txt", "means an individual retirement account or individual retirement annuity"⟩,
   ⟨"sepLowRate", "Your SEP", "Does your SEP agreement set a fixed rate below 25%, or do you not know the rate? If the agreement lets you choose the rate each year, the answer is no.", "The agreement can set a lower limit than the law. This engine knows only the limit of the law, so it cannot check your contribution.", "IRC 408(k)(5)(B); Pub. 560 (2026), ch. 5", "federal/usc/sections/s408.txt", "the manner in which the amount allocated is computed"⟩,
   ⟨"sepMoney", "Your SEP", "Does your SEP amount include anything other than money that your business paid in, such as growth, interest, shares, or a transfer from another plan?", "A contribution has to be made in money. Growth and transfers are not contributions.", "IRC 408(a)(1); Pub. 560 (2026), ch. 2", "federal/usc/sections/s408.txt", "no contribution will be accepted unless it is in cash"⟩,
   ⟨"sepReturned", "Your SEP", "Does your SEP amount include a payment that bounced, was refused or was sent back to you?", "A payment that did not stay in the SEP is not a contribution. A new payment in its place counts if it is made in time.", "IRC 404(h)(1)(A), (B)", "federal/usc/sections/s404.txt", "are made not later than the time prescribed by law for filing the return for such taxable year"⟩,
   ⟨"sepStaff", "Your SEP", "Do you have a SEP, and did you have employees in 2026?", "Employees may have to get a contribution as well, and it is an expense of the business. That is not supported yet.", "IRC 408(k)(2), (3); Pub. 560 (2026), ch. 2", "federal/usc/sections/s408.txt", "the employer contributes to the simplified employee pension of each employee who"⟩,
   ⟨"sepRoth", "Your SEP", "Did any of the SEP contribution go into a Roth account?", "A contribution to a Roth account is taxed. That is not supported yet.", "IRC 408(k)(7)", "federal/usc/sections/s408.txt", "unless the employee elects for such plan to be so treated"⟩,
   ⟨"sepSpecial", "Your SEP", "Does your SEP let you set aside salary (SARSEP), or does it run on a year other than the calendar year?", "Such a SEP follows other limits and dates. That is not supported yet.", "IRC 408(k)(6), 404(h)(1)(A)", "federal/usc/sections/s408.txt", "as elective employer contributions to the simplified employee pension on behalf of the employee"⟩,
   ⟨"sepLate", "Your SEP", "Was or will any of the SEP contribution be paid after the due date of your 2026 return, with extensions?", "A payment after that date is not deductible for 2026.", "IRC 404(h)(1)(B)", "federal/usc/sections/s404.txt", "are made not later than the time prescribed by law for filing the return for such taxable year (including extensions thereof)"⟩,
   ⟨"sepOtherYear", "Your SEP", "Is any of the SEP contribution for another year than 2026?", "Only a contribution for 2026 is supported.", "IRC 404(h)(1)(B)", "federal/usc/sections/s404.txt", "if they were made for a taxable year if such contributions are made on account of such taxable year"⟩,
   ⟨"itemizes", "Deductions and credits", "Do you want to itemize deductions (mortgage interest, state taxes, medical costs) or claim a disaster loss?", "Only the standard deduction is supported.", "IRC 63(b), (e); Form 1040 (2026), line 12e", "federal/pubs/f1040-2026.txt", "Standard deduction or itemized deductions (from Schedule A)"⟩,
   ⟨"charity", "Deductions and credits", "Did you give money to charity that you want to deduct?", "The deduction for gifts without itemizing is not supported yet.", "IRC 170(p); Form 1040 (2026), line 12f", "federal/pubs/f1040-2026.txt", "Charitable contribution deduction for non-itemizers"⟩,
   ⟨"marketplace", "Deductions and credits", "Did you have Marketplace health insurance (HealthCare.gov or a state exchange) with a premium tax credit, or might you be entitled to one?", "The premium tax credit has to be settled on Form 8962. It depends on your income, and your income depends on the premiums that the credit leaves for you to deduct. This circular calculation is not supported.", "IRC 36B; 26 CFR 1.162(l)-1; Pub. 974 (2025)", "federal/pubs/p974.raw.txt", "may affect the amount of the PTC, and the amount of the PTC may affect the amount of the deduction"⟩,
   ⟨"retirement", "Deductions and credits", "Did you pay, or will you pay, into another retirement plan for 2026, such as a solo 401(k) or a SIMPLE?", "Only a SEP is supported. Other plans have other limits, and some of them share their limit with the SEP.", "IRC 404, 408(p); Schedule 1 (2026), line 16", "federal/pubs/f1040s1-2026.txt", "Self-employed SEP, SIMPLE, and qualified plans"⟩,
   ⟨"personalIra", "Deductions and credits", "Did you put, or will you put, your own yearly IRA savings into any IRA for 2026, even into the same account as a SEP? Such a deposit is separate from what the business pays under a SEP agreement.", "A personal deposit is not a SEP contribution. It has a line and limits of its own, which are not supported yet.", "IRC 219, 404(h)(1); Schedule 1 (2026), line 20", "federal/pubs/f1040s1-2026.txt", "IRA deduction"⟩,
   ⟨"sepCarried", "Deductions and credits", "Did you pay more into a SEP or another retirement plan in an earlier year than you could deduct then?", "An amount carried over from an earlier year is not supported yet.", "IRC 404(h)(1)(C)", "federal/usc/sections/s404.txt", "The excess of the amount contributed over the amount deductible for a taxable year shall be deductible in the succeeding taxable years in order of time"⟩,
   ⟨"otherAdjustments", "Deductions and credits", "Do you want to deduct anything else: a health savings account, student loan interest, alimony paid, an early withdrawal penalty, teaching supplies, a military move, travel as a reservist, repaid benefits, or anything else on Schedule 1?", "Other adjustments to income are not supported yet.", "IRC 62(a); Schedule 1 (2026), Part II", "federal/pubs/f1040s1-2026.txt", "Add lines 11 through 23 and 25. These are your adjustments to income."⟩,
   ⟨"tips", "Deductions and credits", "Did your customers pay you tips?", "The deduction for tips is not supported yet.", "IRC 224; Schedule 1-A (2026), Part II", "federal/pubs/f1040s1a-2026.txt", "Qualified tips received in the course of a trade or business."⟩,
   ⟨"overtime", "Deductions and credits", "Was any overtime pay reported to you on a Form 1099?", "The deduction for overtime is not supported yet.", "IRC 225; Schedule 1-A (2026), Part III", "federal/pubs/f1040s1a-2026.txt", "Qualified overtime compensation reported on Form 1099-MISC or 1099-NEC."⟩,
   ⟨"carLoan", "Deductions and credits", "Did you pay interest on a loan for a new car?", "The deduction for car loan interest is not supported yet.", "IRC 163(h)(4); Schedule 1-A (2026), Part IV", "federal/pubs/f1040s1a-2026.txt", "Qualified passenger vehicle loan interest deduction."⟩,
   ⟨"credits", "Deductions and credits", "Do you want to claim a credit: earned income, education, child care, energy, electric vehicle, adoption, retirement savings, business credits?", "Credits are not supported yet.", "Form 1040 (2026), lines 20 and 28 to 31", "federal/pubs/f1040-2026.txt", "Amount from Schedule 3, line 8"⟩,
   ⟨"otherTaxes", "Other taxes and payments", "Do you owe a tax besides income tax, self-employment tax and Additional Medicare Tax: for a household employee, an early withdrawal from a retirement or health account, the repayment of a credit, interest on a long-term contract, or anything else on Schedule 2?", "Other taxes are not supported yet.", "Schedule 2 (2026), Part II", "federal/pubs/f1040s2-2026.txt", "Household employment taxes. Attach Schedule H"⟩,
   ⟨"latePenalty", "Other taxes and payments", "Do you want the penalty for paying too little estimated tax (Form 2210) included in what you owe?", "The penalty is not worked out, so the amount you owe would be too low.", "IRC 6654; Form 1040 (2026), line 38", "federal/pubs/f1040-2026.txt", "Estimated tax penalty"⟩,
   ⟨"minimumTaxItems", "Other taxes and payments", "Did you exercise incentive stock options, or have other items for the alternative minimum tax?", "Items that enter only the alternative minimum tax are not supported.", "IRC 56, 57; Schedule 2 (2026), line 2", "federal/pubs/f1040s2-2026.txt", "Alternative minimum tax. Attach Form 6251"⟩,
   ⟨"withheld", "Other taxes and payments", "Did anyone withhold federal income tax from a payment to you?", "Withheld tax is not supported yet. Enter only estimated tax that you paid yourself.", "Form 1040 (2026), line 25", "federal/pubs/f1040-2026.txt", "Federal income tax withheld from:"⟩]

/-- No answer, no, or yes, for the return of a freelancer. No answer is 0, the value that a field has in Go when nobody set it. The questions of a sale and a purchase have their own order (`ScopeQuestion.input`). -/
def ScopeQuestion.returnInput (q : ScopeQuestion) : Input := ⟨q.id, "choice:Not stated,No,Yes", 0, 2, q.question⟩
/-- The answer must be no. -/
def ScopeQuestion.gate (q : ScopeQuestion) (e : Expr) : Step := hidden q.gateName .year (.amount e) [] (some ⟨1, 1⟩)

/-- A line of the return. -/
def formLine (id label form note : String) (v : Val) (guard : Option Ival := none) (shown : Shown := .income) : Step :=
  { id := id, val := v, per := .year, shown := shown, label := label, form := form, note := note, guard := guard }

/-- The lines of the 2026 return of one freelancer who is single, under 65 and has no other income, in whole dollars. All amounts are positive; the note says how a line follows from the ones before. -/
def freelancerPlan : Plan := B.plan "FreelancerReturn" "the 2026 federal return of a single US freelancer with one business and no other income, in whole dollars. It refuses a case that needs a rule it does not have." "" do
  let receipts ← input (amt "grossReceipts" "Gross receipts of the business for the year" maxPay)
  let costs ← input (amt "expenses" "Schedule C, lines 28 and 30, and cost of goods: the lines of the form added up, each in whole dollars" maxPay)
  let paid ← input (amt "estimatedPayments" "Estimated tax paid for 2026" maxPay)
  let premiums ← input (amt "healthPremiums" "Premiums paid in 2026 for the owner's own medical, dental and vision insurance" maxPay)
  let contribution ← input (amt "sepContribution" "Money that the business pays into the owner's own SEP IRA for 2026 under a written SEP agreement" maxPay)
  let answers ← freelancerScope.mapM fun q => input q.returnInput
  for (q, e) in freelancerScope.zip answers do step_ (q.gate e)
  -- Schedule C
  let receiptsLine ← step (formLine "receiptsLine" "Gross receipts" "Schedule C, line 1" "Your total, rounded to whole dollars." (.tax tWhole [receipts]))
  let costsLine ← step (formLine "expensesLine" "Expenses, home office and cost of goods" "Schedule C, lines 28 and 30, and cost of goods" "Your total, rounded to whole dollars." (.tax tWhole [costs]))
  let profit ← step (formLine "netProfit" "Net profit" "Schedule C, line 31" "Gross receipts less expenses." (.amount (receiptsLine - costsLine)) (some ⟨100, maxPay⟩) .result)
  -- Schedule SE
  let net ← step (formLine "netEarnings" "Net earnings from self-employment" "Schedule SE, line 6" "92.35% of the net profit." (.tax tSeNet [profit]))
  let ss ← step (formLine "socialSecurityPart" "Social Security part" "Schedule SE, line 10" "12.4% of net earnings, up to $184,500 of them." (.tax tSeSs [net, zero]))
  let med ← step (formLine "medicarePart" "Medicare part" "Schedule SE, line 11" "2.9% of net earnings." (.tax tSeMed [net]))
  let se ← step (formLine "selfEmployment" "Self-employment tax" "Schedule SE, line 12" "The two parts added." (.amount (ss + med)) none .result)
  let half ← step (formLine "halfSelfEmployment" "Deductible half of self-employment tax" "Schedule SE, line 13; Schedule 1, line 15" "Half of the self-employment tax." (.tax tSeHalf [se]))
  -- Pub. 560 and Schedule 1: the owner's SEP
  let earned ← step (formLine "earnedIncome" "Earned income before the deductions" "Pub. 560 worksheet, step 3; Form 7206, line 8" "Net profit less the deductible half of self-employment tax. Self-employment tax itself does not change with a SEP or with health insurance." (.amount (profit - half)) (some ⟨0, maxPay⟩))
  step_ (formLine "sepLimit" "Most that the law allows into a SEP" "Pub. 560 worksheet, step 21" "20% of earned income, at most $72,000. This is 25% of what is left after a contribution of that size. It is the limit of the law; an agreement can set a lower one. This line is rounded, and the exact limit can be up to 50 cents lower." (.tax tSepLimit [earned]))
  let sep ← step (formLine "sepLine" "SEP contribution" "Schedule 1, line 16; Form 7206, line 9" "Your total, rounded to whole dollars. The limit is checked before rounding, and more than the limit is refused." (.tax tWhole [contribution]))
  -- The limit binds what was really paid in, so it is checked to the cent and not on the rounded lines.
  step_ (hidden "sepAboveLimit" .year (.tax tSepExcess [contribution, earned]) [] (some ⟨0, 0⟩))
  -- Form 7206
  let premiumsLine ← step (formLine "premiumsLine" "Health insurance premiums" "Form 7206, line 3" "Your total, rounded to whole dollars." (.tax tWhole [premiums]))
  let health ← step (formLine "healthLine" "Self-employed health insurance deduction" "Form 7206, line 14; Schedule 1, line 17" "The smaller of the premiums and the earned income after the SEP." (.tax tHealth [premiumsLine, earned, sep]))
  let adjustments ← step (formLine "adjustments" "Adjustments to income" "Schedule 1, line 26; Form 1040, line 10" "Half of self-employment tax, the SEP contribution and the health insurance deduction added." (.amount (half + sep + health)))
  -- Form 1040, income
  let agi ← step (formLine "adjustedIncome" "Adjusted gross income" "Form 1040, line 11a" "Net profit less the adjustments." (.amount (profit - adjustments)) (some ⟨0, maxPay⟩) .result)
  -- The credit is out of reach as soon as earned income or adjusted gross income is high enough. The deductions lower only the second one.
  step_ (hidden "creditPossible" .year (.tax tEic [agi, earned]) [] (some ⟨0, 0⟩))
  let std ← step (formLine "standardAmount" "Standard deduction" "Form 1040, line 12e" "The amount for a single person under 65." (.tax tStandard [zero, zero, zero, zero, zero]))
  -- Form 8995
  let before ← step (formLine "taxableBefore" "Taxable income before the business income deduction" "Form 8995, line 13" "Adjusted gross income less the standard deduction (line 11, which can be negative), less net capital gain (line 12, zero here), not below zero." (.amount (.max 0 (agi - std))))
  step_ (hidden "simpleForm" .year (.tax tQbiSimple [before, zero]) [] (some ⟨1, 1⟩))
  let business ← step (formLine "businessIncome" "Qualified business income" "Form 8995, lines 2 and 4" "Net profit less the deductible half of self-employment tax, the SEP contribution and the health insurance deduction. All three belong to the business." (.tax tBusinessIncome [profit, half, sep, health]))
  let fifth ← step (formLine "fifthOfBusiness" "20% of business income" "Form 8995, line 5" "A fifth of qualified business income." (.tax tTwenty [business]))
  let cap ← step (formLine "fifthOfTaxable" "20% of taxable income" "Form 8995, line 14" "A fifth of taxable income before the deduction. The deduction cannot be more, except for the minimum." (.tax tTwenty [before]))
  let least ← step (formLine "smallestDeduction" "Minimum deduction" "Form 8995, line 16" "$400 for an active business with at least $1,000 of business income." (.tax tQbiMin [business]))
  let deduction ← step (formLine "businessDeduction" "Business income deduction" "Form 8995, line 17; Form 1040, line 13b" "The smaller of the two fifths, but at least the minimum." (.amount (.max (.min fifth cap) least)) none .result)
  -- Form 1040, tax
  let taxable ← step (formLine "taxableAmount" "Taxable income" "Form 1040, line 15" "Adjusted gross income less the standard deduction and the business income deduction, not below zero." (.amount (.max 0 (agi - (std + deduction)))) none .result)
  let tax ← step (formLine "taxLine" "Income tax" "Form 1040, line 16" "From the 2026 Tax Table below $100,000, from the Tax Computation Worksheet above." (.tax tTaxLine [taxable, zero]))
  step_ (hidden "minimumTax" .year (.tax tMinimumTax [taxable + std, tax, zero, zero]) [] (some ⟨0, 0⟩))
  let more ← step (formLine "additionalMedicare" "Additional Medicare Tax" "Form 8959, line 18; Schedule 2, line 11" "0.9% of net earnings above $200,000." (.tax tAddMedLine [net]))
  let others ← step (formLine "otherTaxesLine" "Self-employment and additional Medicare tax" "Schedule 2, line 21; Form 1040, line 23" "The two taxes added." (.amount (se + more)))
  let total ← step { formLine "totalTax" "Total tax" "Form 1040, line 24a" "Income tax and the other taxes added." (.amount (tax + others)) none .result with field := "TotalTax" }
  let payments ← step (formLine "paymentsLine" "Estimated tax payments" "Form 1040, line 26" "Your total, rounded to whole dollars." (.tax tWhole [paid]))
  step_ { formLine "overpaid" "Overpaid" "Form 1040, line 34" "Payments less total tax, if that is more than zero." (.amount (.max 0 (payments - total))) none .result with field := "Overpaid" }
  step_ { formLine "balanceDue" "Amount you owe" "Form 1040, line 37" "Total tax less payments, if that is more than zero." (.amount (.max 0 (total - payments))) none .result with field := "BalanceDue" }
  assume_ "expensesDeductible" "The receipts are all of the business's income for 2026, and no customer got money back. The expenses are deductible in 2026 and within the limits for meals, vehicles, a home office and equipment."
  assume_ "ownBusiness" "Your customers treat you as an independent business, and rightly so: you are not their employee."
  assume_ "ownPayments" "The payments are your own estimated tax for 2026, with any overpayment from 2025 that was applied to it."
  assume_ "noPenalty" "The penalty for paying too little estimated tax during the year (Form 1040, line 38) is not worked out."
  assume_ "federalOnly" "State and local taxes are not included."
  assume_ "roundedLines" "Every line is rounded to whole dollars. The instructions for Form 1040 allow this, but do not demand it. A return with cents can differ by a few dollars."

def Plans : List Plan := [paycheckPlan, salePlan, closingPlan, propertyPlan, payrollPlan, yearPlan, estimatePlan, freelancerPlan]

end TaxKernel.Business
