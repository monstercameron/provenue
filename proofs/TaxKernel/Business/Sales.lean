import TaxKernel.MiamiDade.Combined
/-!
# Rules for a whole sale: several items, and restaurants of any age

The sales tax rule of `MiamiDade/Local.lean` takes one price. An invoice can have several items, each with its own $5,000 limit for the county surtax (s. 212.054(2)(b)1., Fla. Stat.).
The rule for the 1% tax there asks for the collection period, so its user has to know the result of the projection for a new restaurant (s. 212.0306(2)(a)3.). The rule here asks for the age of the place and its revenue, and
works the period out (`homelessSale_period`). The plans use these rules.
-/
namespace TaxKernel.Business
open TaxKernel TaxKernel.MiamiDade

def fl212 : String := "florida/statutes/txt/ch212.txt"

/-! ## The homeless and domestic violence tax by the age of the place -/

def homelessConditions : List Condition :=
  [⟨"The food or drink is not alcohol sold by the package to be drunk elsewhere", "s. 212.0306(1)(b), Fla. Stat. (2026)", fl212, "however, the tax shall not apply to any alcoholic beverage sold by the package for off-premises consumption."⟩,
   ⟨"In January, the revenue entered is that of the year before last, because a new status starts on February 1", "s. 212.0306(2)(a)2., Fla. Stat. (2026)", fl212,
    "the establishment must cease or begin collection of the tax effective the following February 1, in accordance with its new exemption status."⟩]
/-- Which test decides the 1% tax on the day of a sale. -/
def openedInput : Input :=
  choice "opened" "How long the place has been open on the day of the sale. Choose \"New\" also if it opened fewer than 45 days before the end of last year"
    ["Open since last year or longer", "In its first 45 days", "New and past its first 45 days"]
def homelessSale : Rule :=
  { fn := "HomelessTaxOnSale", title := "Homeless and domestic violence tax, new and older restaurants", jur := "miami-dade", cat := "excise"
    records := ["mdc-food-beverage-homeless-tax"], cite := "s. 212.0306(1)(b), (2), Fla. Stat. (2026)"
    doc := "the county's 1% tax on a sale of food and drink by a place licensed to serve alcohol on the premises, other than a hotel or motel. An older place owes it if last calendar year's gross revenue was above $400,000, a new one always in its first 45 days, and after that if its projected yearly revenue is above $400,000. Never due from a veterans' organization or in a resort-tax city."
    conditions := homelessConditions
    inputs := [foodInput, openedInput, amt "lastYearRevenue" "Gross revenue of the establishment in the previous calendar year, for a place open since then",
      amt "first45Days" "Gross revenue of the first 45 days of business, for a new place that is past them", ⟨"veterans", "choice:No,Yes", 0, 1, "Is the seller a veterans' organization?"⟩, placeInput]
    body := .ifEq (v 4) 1 0 (.ifEq (v 1) 0 (homelessTax.app [v 0, v 2, v 5, 0])
      (.ifEq (v 5) 0 (.ifEq (v 1) 1 (atRate (v 0) homelessRate) (.ifEq (homelessStart.app [v 3]) 1 (atRate (v 0) homelessRate) 0)) 0)) }

/-- **The 1% tax on a new restaurant: always for 45 days, then by its own projection, and last year's revenue only once there is a last year.**
Law: s. 212.0306(2)(a)1. (last year's revenue), (2)(a)3. ("Each newly opened establishment must collect the tax ... for 45 days commencing with its first day of business. After such time a newly opened business may cease
collecting the tax if its projected gross annual revenues are $400,000 or less."), (2)(b) (veterans' organizations), (2)(d) (the resort-tax cities).
Says: outside the resort-tax cities and for a seller that is no veterans' organization, the rule gives the tax by last year's revenue for an older place; the nearest cent to 1% in the first 45 days, whatever the revenue; and later 1%
exactly if the revenue of the first 45 days, times 365 and divided by 45 without rounding, is above $400,000. It gives zero for a veterans' organization and in the cities.
Why: a new restaurant has no revenue last year. The earlier question about last year's revenue alone made every new restaurant exempt, although it owes the tax from the first day (review 003, point 20).
Limits: a new place may stop collecting, it need not; the rule takes it that it does. The notices to the tax collector are not checked. -/
theorem homelessSale_correct (x r g : Int) :
    homelessSale.run [x, 0, r, g, 0, 0] = homelessTax.run [x, r, 0, 0] ∧ Nearest (homelessSale.run [x, 1, r, g, 0, 0]) (x * 1000) 100000 ∧
    (40000000 * 45 < g * 365 → Nearest (homelessSale.run [x, 2, r, g, 0, 0]) (x * 1000) 100000) ∧ (g * 365 ≤ 40000000 * 45 → homelessSale.run [x, 2, r, g, 0, 0] = 0) ∧
    (∀ k p, homelessSale.run [x, k, r, g, 1, p] = 0) ∧ (∀ k w p, p ≠ 0 → homelessSale.run [x, k, r, g, w, p] = 0) := by
  have two : homelessSale.run [x, 2, r, g, 0, 0] = if homelessStart.run [g] = 1 then (x * 1000 + 100000 / 2) / 100000 else 0 := rfl
  have s := (homelessStart_correct g).1
  refine ⟨rfl, halfUp_nearest (x * 1000) 100000 (by decide), fun h => ?_, fun h => ?_, fun _ _ => rfl, fun k w p h => ?_⟩
  · rw [two, ite_eq_left (s.2 h)]; exact halfUp_nearest (x * 1000) 100000 (by decide)
  · rw [two, ite_eq_right (fun c => by have := s.1 c; omega)]
  · have e : homelessSale.run [x, k, r, g, w, p] = if w = 1 then 0 else if k = 0 then homelessTax.run [x, r, p, 0] else if p = 0 then _ else 0 := rfl
    rw [e, ite_eq_right h, (homelessTax_correct x r).2.2 p h]; split <;> (try split) <;> rfl

/-- **The two rules for the 1% tax agree, whichever way the age of a restaurant is asked.**
Law: s. 212.0306(2)(a)1. and 3., Fla. Stat.
Says: for a seller that is no veterans' organization, HomelessTaxOnSale is HomelessDomesticViolenceTax for the collection period that follows from the age: the annual test for an older place, "first 45 days" for a new one, and later "continuing
collection" or "exempt under the projection", as HomelessTaxNewBusinessMustContinue decides.
Why: the two rules were written by different authors at the same time, one from the age and the revenue, the other from the period. Agreement in every case is a check on both.
Limits: January has periods of its own in the other rule. Here the user enters the revenue of the year before last, which gives the status that is still in force. -/
theorem homelessSale_period (x r g p : Int) :
    homelessSale.run [x, 0, r, g, 0, p] = homelessTax.run [x, r, p, 0] ∧ homelessSale.run [x, 1, r, g, 0, p] = homelessTax.run [x, r, p, 3] ∧
    homelessSale.run [x, 2, r, g, 0, p] = homelessTax.run [x, r, p, if homelessStart.run [g] = 1 then 5 else 4] := by
  refine ⟨rfl, rfl, ?_⟩
  by_cases h : homelessStart.run [g] = 1
  · rw [ite_eq_left h]
    show (if p = 0 then (if homelessStart.run [g] = 1 then _ else (0 : Int)) else 0) = _
    rw [ite_eq_left h]; rfl
  · rw [ite_eq_right h]
    show (if p = 0 then (if homelessStart.run [g] = 1 then _ else (0 : Int)) else 0) = _
    rw [ite_eq_right h]; rfl

/-! ## An invoice with several items -/

/-- The part of one item's price that the surtax reaches. -/
def surtaxedPart : Rule :=
  { fn := "SurtaxedPartOfItem", title := "Part of an item's price under the county surtax", jur := "miami-dade", cat := "sales", unit := "cents"
    records := ["mdc-discretionary-sales-surtax", "fl-discretionary-surtax"], cite := "s. 212.054(2)(b)1., Fla. Stat. (2026)"
    doc := "the first $5,000 of the price of one item of tangible property. The county surtax does not reach the rest."
    conditions := [⟨"Things that are normally sold in bulk, or that form one working unit, and are sold together to one buyer were entered as one item", "s. 212.054(2)(b)1.a., Fla. Stat. (2026)", fl212,
      "such items must be considered a single item for purposes of the $5,000 limitation when supported by a charge ticket, sales slip, invoice, or other tangible evidence of a single sale or rental."⟩]
    inputs := [amt "price" "Taxable price of one item"], body := .min (v 0) Florida.surtaxItemLimit }
def invoiceTax : Rule :=
  { fn := "MiamiDadeSalesTaxInvoice", title := "Sales tax on an invoice with several items in Miami-Dade", jur := "miami-dade", cat := "sales", records := salesTaxHere.records, cite := salesTaxHere.cite
    conditions := salesTaxHere.conditions
    doc := "state sales tax of 6% on everything on one invoice plus Miami-Dade's 1% surtax on the part that the surtax reaches, rounded once. The $5,000 limit counts for each item, so the surtaxed parts are added up item by item (SurtaxedPartOfItem)."
    inputs := [amt "price" "Taxable price of everything on the invoice", amt "surtaxed" "The part of it that the surtax reaches: at most $5,000 of each item, and services, rentals and admissions in full"]
    body := halfUp.app [v 0 * Florida.salesRate + .min (v 1) (v 0) * salesSurtax, rateScale] }
/-- What the customer paid less the state's part, for an invoice. -/
def invoiceCountyPart : Rule :=
  { invoiceTax with
    fn := "MiamiDadeSalesTaxInvoiceCountyPart", title := "County part of the sales tax on an invoice in Miami-Dade"
    doc := "the county's 1% surtax in the tax on one invoice: tax collected less the state's 6% part. It reaches at most $5,000 of each item of tangible property."
    body := invoiceTax.app [v 0, v 1] - Florida.salesTaxState.app [v 0] }

/-- **The $5,000 limit counts for each item on an invoice, not for the invoice.**
Law: s. 212.054(2)(b)1., Fla. Stat.: "The sales amount above $5,000 on any item of tangible personal property shall not be subject to the surtax."
Says: the tax on an invoice is the nearest cent to 6% of the total plus 1% of its surtaxed part. For one item it is MiamiDadeSalesTax for a single item, and with everything surtaxed it is MiamiDadeSalesTax without the limit. Two items of
$3,000 owe $420.00, while one item of $6,000 owes $410.00. State part and county part add up to the tax.
Why: the business layer took one price for a whole invoice, so two items of $3,000 were taxed as one of $6,000 and $10 too little was collected (review 003, point 20). -/
theorem invoice_correct (p t : Int) :
    Nearest (invoiceTax.run [p, t]) (p * 6000 + min t p * 1000) 100000 ∧ invoiceTax.run [p, surtaxedPart.run [p]] = salesTaxHere.run [p, 1] ∧ invoiceTax.run [p, p] = salesTaxHere.run [p, 0] ∧
    Florida.salesTaxState.run [p] + invoiceCountyPart.run [p, t] = invoiceTax.run [p, t] ∧
    invoiceTax.run [600000, surtaxedPart.run [300000] + surtaxedPart.run [300000]] = 42000 ∧ invoiceTax.run [600000, surtaxedPart.run [600000]] = 41000 := by
  have a : ∀ t, invoiceTax.run [p, t] = (p * 6000 + min t p * 1000 + 100000 / 2) / 100000 := fun _ => rfl
  have b : ∀ s, salesTaxHere.run [p, s] = (p * 6000 + (if s = 1 then min p 500000 else p) * 1000 + 100000 / 2) / 100000 := fun _ => rfl
  have c : invoiceCountyPart.run [p, t] = invoiceTax.run [p, t] - Florida.salesTaxState.run [p] := rfl
  refine ⟨halfUp_nearest (p * 6000 + min t p * 1000) 100000 (by decide), ?_, ?_, by omega, by decide +kernel, by decide +kernel⟩
  · rw [a, b, ite_eq_left rfl, show surtaxedPart.run [p] = min p 500000 from rfl, show min (min p 500000) p = min p 500000 by omega]
  · rw [a, b, ite_eq_right (by decide), Int.min_self]

def saleRules : List Rule := [homelessSale, surtaxedPart, invoiceTax, invoiceCountyPart]
example : saleRules.all (·.safe) = true := by decide +kernel
end TaxKernel.Business
