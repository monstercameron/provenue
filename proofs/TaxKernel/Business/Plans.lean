import TaxKernel.Business.Taxes
/-!
# The plans of the business layer

Six questions a business asks, each answered by a list of steps: one paycheck, one sale, one property purchase, the yearly property tax bill, a year of payroll, and a whole year of a business.
Which taxes apply, in which place, over which period, on which amount and in which order is decided here and nowhere else; the Go package `tax` passes the inputs on and formats the result.

Points of law that decide the order and the conditions:
* The employer's payroll taxes are settled by quarterly and yearly returns on the wages of all employees together (`Taxes.lean`). On a single paycheck they are estimates.
* Florida is not a credit reduction state for 2026 (Instructions for Form 940 (2026): "For tax year 2026, California is the only credit reduction state."), so the credit reduction passed to the FUTA rules is 0.
* Miami Beach, Bal Harbour and Surfside levy their own resort tax and are outside the county's tourist and food taxes; the convention development tax does apply in Miami Beach
  (s. 125.0104(3)(b), s. 212.0305(4)(b), s. 212.0306(2)(d), Fla. Stat.).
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
  let fromPay := fun id label t args => line id label .federal .employee form941 due941 .paycheck t args
  let onTop := fun id label gov form due t args note => line id label gov .business form due .paycheck t args [] note
  let early := "An estimate: this tax is settled on the quarterly return, for all employees together."
  -- Pub. 15 (2026), sec. 15, table 3: elective deferrals to a 401(k) plan are exempt from income tax withholding and taxable for Social Security, Medicare and FUTA. Florida: s. 443.1217(1).
  let taxed ← step (hidden "incomeTaxWages" .paycheck (.amount (w - k)) [] (some ⟨0, maxPay⟩))
  step_ (fromPay "incomeTax" "Federal income tax" tFitw [taxed, p, st, bx, o, d, c, x])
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
/-- County and city taxes on lodging. -/
def roomSteps (pre : String) (per : Period) (conds : List Cond) (rent z : Expr) : B Unit := do
  collected (pre ++ "Tourist") "Tourist development tax" .miamiDade formTourist dueSales per tTourist [rent, z] (conds ++ [is z 0])
  collected (pre ++ "Sports") "Professional sports facility tax" .miamiDade formTourist dueSales per tSports [rent, z] (conds ++ [is z 0])
  collected (pre ++ "Convention") "Convention development tax" .miamiDade formTourist dueSales per tConvention [rent, z] (conds ++ [atMost z 1])
  collected (pre ++ "MiamiBeach") "Miami Beach resort tax on rooms" .miamiDade formResort dueSales per tBeachRooms [rent] (conds ++ [is z 1])
  collected (pre ++ "BalHarbour") "Bal Harbour resort tax on rooms" .miamiDade formResort dueSales per tBalRooms [rent] (conds ++ [is z 2])
  collected (pre ++ "Surfside") "Surfside resort tax on rooms" .miamiDade formResort dueSurfside per tSurfRooms [rent] (conds ++ [is z 3])
/-- County and city taxes on prepared food and drinks. A hotel pays the hotel tax; any other place that serves alcohol may owe the homeless and domestic violence tax, whose steps are `homeless`. -/
def foodSteps (pre : String) (per : Period) (conds : List Cond) (sales z hotel : Expr) (homeless : B Unit) : B Unit := do
  collected (pre ++ "Hotel") "Hotel food and drink tax" .miamiDade formTourist dueSales per tHotelFood [sales, z] (conds ++ [is z 0, is hotel 1])
  homeless
  collected (pre ++ "MiamiBeach") "Miami Beach resort tax on food and drink" .miamiDade formResort dueSales per tBeachFood [sales] (conds ++ [is z 1])
  collected (pre ++ "BalHarbour") "Bal Harbour resort tax on food and drink" .miamiDade formResort dueSales per tBalFood [sales] (conds ++ [is z 2])
  collected (pre ++ "Surfside") "Surfside resort tax on food and drink" .miamiDade formResort dueSurfside per tSurfFood [sales] (conds ++ [is z 3])
/-- Where the homeless and domestic violence tax can apply at all: outside the resort cities, not in a hotel, and only where alcohol is served. -/
def homelessWhere (conds : List Cond) (z hotel alcohol : Expr) : List Cond := conds ++ [is z 0, is hotel 0, is alcohol 1]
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
  salesTaxSteps "sales" "" .sale [taxed, atLeast taxable 1] sold surtaxed
  collected "boatTax" "Florida and Miami-Dade tax on a boat" .florida formSales dueSales .sale tBoat [price] [taxed, is kind 4] "The tax on one boat, with the county surtax, stops at $18,000."
  roomSteps "room" .sale [taxed, is kind 2] price zone
  let mine := homelessWhere [taxed, is kind 3] zone hotel alcohol
  foodSteps "food" .sale [taxed, is kind 3] price zone hotel do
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
  let recorded := "When the document is recorded"
  let clerk := "None; the county clerk collects it"
  let onDeed := fun id label gov form t args conds => line id label gov .business form recorded .document t args conds
  step_ (onDeed "deedTax" "State stamp tax on the deed" .florida "Form DR-219" tDeedState [price] [])
  step_ (onDeed "deedSurtax" "County surtax on the deed" .miamiDade "Form DR-219" tDeedSurtax [price] [is home 0])
  step_ (onDeed "mortgageTax" "Stamp tax on the mortgage" .florida clerk tMortgage [debt] [isNot debt 0])
  step_ (onDeed "intangibleTax" "Intangible tax on the mortgage" .florida clerk tIntangible [debt] [isNot debt 0])
  step_ { onDeed "noteTax" "Stamp tax on the separate note" .florida "Form DR-228" tNote [note] [isNot note 0] with note := "At most $2,450 for one note. A note that the mortgage secures is taxed with the mortgage, not here.", due := "The 20th of the month after the note is signed" }
  step_ (line "sellerTax" "Withheld from the foreign seller" .federal .seller "Forms 8288 and 8288-A" "The 20th day after the transfer" .document tFirpta [price, livesThere] [is foreign_ 1]
    "The buyer keeps this part of the price and pays it to the IRS. It is an advance on the seller's own tax.")
  step_ (result "total" "Total" .document (← linesSoFar (byPayer .business)))
  step_ (result "withheld" "Withheld" .document (← linesSoFar (byPayer .seller)))

/-! ## The yearly property tax bill -/

def billForm := "Tax bill from the Tax Collector"
def billDue := "From November 1; late on April 1"
/-- The four parts of a bill, all for the same taxable value and the same row of the county's chart. -/
def billSteps (pre what : String) (conds : List Cond) (value area : Expr) : B Unit := do
  let part := fun id label t args => step_ (line (pre ++ id) ("Property tax on " ++ what ++ ": " ++ label) .miamiDade .business billForm billDue .bill t args conds)
  part "Schools" "schools" tSchools [value]
  part "County" "county" tCounty [value, area]
  part "City" "city or unincorporated area" tCity [value, area]
  part "Regional" "regional districts" tRegional [value]
/-- The rows of the county's chart, and one more for an area that was not given. -/
def areaInput : Input := choice "area" "Row of the Property Appraiser's millage chart for the property" (MiamiDade.areas ++ ["Not stated"])
def areaStated : Option Ival := some ⟨0, 37⟩

def propertyPlan : Plan := B.plan "PropertyBill" "the property tax bill for one year, before the discount for paying early." "" do
  let value ← input (amt "value" "Taxable value of the property")
  let area ← input areaInput
  let row ← step (hidden "row" .bill (.amount area) [] areaStated)
  billSteps "bill" "the property" [] value row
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
  let fraction ← step (hidden "fraction" .year (.tax tFraction factors) [corp])
  let state ← step (line "floridaCorporate" "Florida corporate income tax" .florida .business "Form F-1120" "May 3, 2027" .year tFloridaCorporate [profit, fraction] [corp]
    "Computed first, because the federal tax allows a deduction for it.")
  step_ (income "lessFlorida" "Florida corporate income tax" (0 - state) [corp] "Deductible for the federal tax, but not for Florida's own.")
  step_ { income "federalTaxable" "Federal taxable income" (profit - state) [corp] with shown := .result }
  let federal ← step (line "federalCorporate" "Federal corporate income tax" .federal .business "Form 1120" "April 15, 2027" .year tFederalCorporate [profit, fraction] [corp]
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
  step_ { mine "ownAdditionalMedicare" "Additional Medicare Tax" "Form 8959" "On the owner's wages and business earnings together. Tax an employer already withheld counts as paid." tAddMedOwed [ownerWages, net, status] [owned]
    with shown := .taxIfDue }
  step_ (income "lessSelfEmployment" "Self-employment tax" (0 - se) [sole] "Half of it is deducted from the owner's income.")
  assume_ "sCorporation" "The S corporation pays no income tax itself. One owner holds all shares, takes a reasonable salary (included in the payroll) and reports the profit on their own return." [sCorp]
  let loss ← step { id := "lossNotAllowed", val := .tax tExcessLoss [.max 0 (0 - profit), 0, joint], per := .year, conds := [owned], shown := .incomeIfAny, label := "Loss that cannot be used this year", note := "Carried to later years." }
  let all ← step (hidden "ownerIncome" .year (.amount (profit + loss + other)) [owned] signedYear)
  step_ (income "otherOwnerIncome" "Owner's other income" other [owned])
  let before ← step { id := "beforeDeduction", val := .tax tTaxable [all, se, 0, status], per := .year, conds := [owned], shown := .result, label := "Taxable income before the business income deduction", note := "After the standard deduction." }
  let qualifiedSole ← step (hidden "qualifiedSole" .year (.tax tQbiIncome [profit, se]) [sole])
  let qualifiedShare ← step (hidden "qualifiedShare" .year (.amount (.max 0 profit)) [sCorp])
  let qualified ← step (hidden "qualified" .year (.amount (qualifiedSole + qualifiedShare)) [owned] (some ⟨0, 25000000000⟩))
  let wagesPaid ← step (hidden "wagesPaid" .year (.amount wages) [owned] (some ⟨0, 500000000000⟩))
  let qbi ← step (hidden "businessDeduction" .year (.tax tQbi [qualified, wagesPaid, 0, before, 0, status, service, one]) [owned])
  step_ (income "lessDeduction" "Business income deduction" (0 - qbi) [owned] "Up to 20% of qualified business income.")
  let taxable ← step { id := "ownerTaxable", val := .tax tTaxable [all, se, qbi, status], per := .year, conds := [owned], shown := .result, label := "Owner's taxable income" }
  let baseWithout ← step (hidden "taxableWithout" .year (.tax tTaxable [other, 0, 0, status]) [owned])
  let without ← step (hidden "taxWithout" .year (.tax tIndividual [baseWithout, status]) [owned])
  let tax ← step (mine "ownIncomeTax" "Owner's income tax" "Form 1040" "On the owner's whole return, including other income." tIndividual [taxable, status] [owned])
  step_ { income "ownIncomeTaxResult" "Owner's income tax" tax [owned] with shown := .result }
  step_ (income "causedByBusiness" "Part caused by this business" (tax - without) [owned] "The tax above less the tax the owner would pay without the business.")
  assume_ "noStateTax" "Florida has no personal income tax." [owned]
  assume_ "simpleReturn" "The owner takes part in the business, uses the standard deduction, and has no capital gains, dependents or credits. The alternative minimum tax is not checked." [owned]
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
  let covered ← input (yesNo "offersCoverage" "Does the employer offer affordable health coverage to its full-time employees?")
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
  let land ← input (amt "realProperty" "Taxable value of land and buildings")
  let equipment ← input (amt "equipment" "Assessed value of furniture, machines and tools")
  let status ← input { statusInput with name := "ownerStatus", doc := "Filing status of the owner" }
  let other ← input (signed "ownerOtherIncome" "The owner's ordinary income from other sources, wages included")
  let ownerWages ← input (amt "ownerWages" "The part of it that is wages")
  let service ← input (yesNo "serviceBusiness" "Is it a specified service business (health, law, accounting, consulting, finance and similar)?")
  let multi ← input (yesNo "multiState" "Is the corporation also taxable in another state?")
  let factors ← Florida.apportionment.inputs.mapM input
  let large ← input (choice "minimumTaxGroup" "Has the corporation, together with all companies under common control, ever averaged more than $1,000,000,000 a year of financial statement income over three years ending after 2021?" ["No", "Yes", "Not stated"])
  let t ← staff
  -- Payroll
  payrollSteps t rate
  let employerTax ← step (hidden "employerTax" .year (.amount (← linesSoFar fun s => byPayer .business s && isPayrollForm s)))
  assume_ "samePay" "Pay is the same on every payday, and each employee works for you all year. Overtime, tips, benefits and employer contributions to retirement plans are not included." [atLeast t.people 1]
  assume_ "deferrals" "Pay that employees put into a 401(k) plan before tax lowers only the income tax withheld. It stays in the wages for all other payroll taxes and in your deductible wages. Catch-up contributions from age 50 and Roth contributions are not included." [isNot t.deferred 0]
  let noCoverage ← step { line "coveragePayment" "Payment for not offering health coverage" .federal .business "Letter 226-J" "When the IRS sends a bill" .year tAcaYear [t.people] [is covered 0]
    "Twelve monthly payments. Due only if at least one full-time employee bought subsidised coverage. It cannot be deducted." with shown := .taxIfDue }
  assume_ "fullTime" "All employees work at least 30 hours a week, and last year's headcount was the same as this year's." [isNot noCoverage 0]
  -- Sales
  let onTotal := "Computed on the year's total, so it is an estimate: the tax is due on each receipt."
  let zoneRooms ← step (hidden "zoneRooms" .year (.amount place) [isNot rooms 0] stated)
  let zoneFood ← step (hidden "zoneFood" .year (.amount place) [isNot food 0] stated)
  salesTaxSteps "goods" " on goods and services" .year [isNot goods 0] goods goods onTotal
  salesTaxSteps "rooms" " on rooms" .year [isNot rooms 0] rooms rooms onTotal
  roomSteps "room" .year [isNot rooms 0] rooms zoneRooms
  salesTaxSteps "food" " on food and drink" .year [isNot food 0] food food onTotal
  let mine := homelessWhere [isNot food 0] zoneFood hotel alcohol
  foodSteps "food" .year [isNot food 0] food zoneFood hotel do
    let status ← step (hidden "foodOpened" .year (.amount opened) mine (some ⟨0, 1⟩))
    let later ← step (hidden "foodLater" .year (.amount (food - firstFood)) (mine ++ [is status 1]) (some ⟨0, maxAmt⟩))
    homelessLine "foodHomeless" "Homeless and domestic violence tax" .year (mine ++ [is status 0]) [food, zero, last, zero, veterans, zoneFood] homelessOld
    homelessLine "foodHomelessStart" "Homeless and domestic violence tax, first 45 days" .year (mine ++ [is status 1]) [firstFood, one, zero, zero, veterans, zoneFood] homelessNew
    homelessLine "foodHomelessLater" "Homeless and domestic violence tax, after 45 days" .year (mine ++ [is status 1]) [later, one + one, zero, first, veterans, zoneFood]
      "Due because the revenue of the first 45 days, divided by 45 and multiplied by 365, is more than $400,000."
    assume_ "oneStatus" "The homeless and domestic violence tax uses one status for the whole year. If yours changed on February 1, January still follows the old one." (mine ++ [is status 0])
    assume_ "mayStop" "A new place whose projected revenue is $400,000 or less stops collecting the homeless and domestic violence tax after 45 days and tells the county within 20 days." (mine ++ [is status 1])
  let sales ← step (hidden "allSales" .year (.amount (goods + rooms + food)))
  assume_ "salesOnTotal" "Sales taxes are computed on the year's total. Your returns add up tax charged on each receipt, so they can differ by some cents, and by more if you sell single items for over $5,000 (the county surtax stops there)." [isNot sales 0]
  assume_ "noAllowance" "The collection allowance for filing sales tax returns on time is not subtracted." [isNot sales 0]
  -- Property
  let owned ← step (hidden "owned" .bill (.amount (land + equipment)))
  let row ← step (hidden "row" .bill (.amount area) [isNot owned 0] areaStated)
  billSteps "land" "land and buildings" [isNot land 0] land row
  let taxedEquipment ← step (hidden "taxedEquipment" .bill (.tax tTangible [equipment]))
  billSteps "equipment" "equipment" [isNot taxedEquipment 0] taxedEquipment row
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
  let state ← step (hidden "floridaTaxLastYear" .year (.tax tFloridaCorporate [income_, fraction]))
  for (n, name, _, due, _) in quarters do
    step_ { line ("federal" ++ n) (name ++ " federal estimated payment") .federal .business "Estimated tax" due .year tFederalInstallment [prior] with field := "Federal" ++ n }
  for (n, name, e, _, due) in quarters do
    step_ { line ("florida" ++ n) (name ++ " Florida estimated payment") .florida .business "Form F-1120ES" due .year tFloridaInstallment [state, e] with field := "Florida" ++ n }
  step_ (result "federalTotal" "FederalTotal" .year (← linesSoFar (fromGov .federal [.business])))
  step_ (result "floridaTotal" "FloridaTotal" .year (← linesSoFar (fromGov .florida [.business])))
  assume_ "safe" "These payments avoid underpayment charges whatever this year's tax is. If this year's tax will be lower than last year's, smaller payments can be enough."

def Plans : List Plan := [paycheckPlan, salePlan, closingPlan, propertyPlan, payrollPlan, yearPlan, estimatePlan]

end TaxKernel.Business
