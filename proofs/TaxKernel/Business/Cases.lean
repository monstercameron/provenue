import TaxKernel.Business.Correct
/-!
# Plan by plan: the right taxes, for the right place, on the right amount
-/
namespace TaxKernel.Business
open TaxKernel TaxKernel.Federal

/-! ## One paycheck -/

/-- **A paycheck adds up, and a 401(k) deferral lowers the income tax base and nothing else.**
Law: IRC 3102, 3402, 3403 (withholding); 3111, 3301, s. 443.131, Fla. Stat. (the employer's taxes); IRS Pub. 15 (2026), section 15, table 3: elective deferrals to a 401(k) plan are "Generally exempt" from income tax withholding
and "Taxable" for Social Security, Medicare and FUTA; s. 443.1217(1), Fla. Stat. (all remuneration for employment).
Says: for every accepted paycheck with gross pay w and deferral k, the income tax withheld is the one for a paycheck of w - k; the Social Security, Medicare and Additional Medicare lines and all four employer taxes are those for w, so
the employer's total is EmployerPayrollTaxes of the gross pay and does not depend on k. Take-home pay is gross pay less the deferral less the tax withheld, or zero if the taxes are higher. Without a deferral, "withheld" is
PaycheckTaxesWithheld and take-home pay is NetPay.
Why: one number used to serve as gross pay and as the base of every tax. With a deferral either the income tax was too high or the Social Security tax too low (review 003, point 23).
Limits: traditional deferrals up to the yearly limit of $24,500. Catch-up and Roth contributions, and other benefits taken from pay, are not modelled. -/
theorem paycheck_adds_up (w p st bx o d c x y r k : Int) (out : Env) (h : paycheckPlan.run [w, p, st, bx, o, d, c, x, y, r, k] [] = some out) :
    paycheckPlan.get out "incomeTax" = federalWithholding.run [w - k, p, st, bx, o, d, c, x] ∧
    paycheckPlan.get out "withheld" = federalWithholding.run [w - k, p, st, bx, o, d, c, x] + ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y] ∧
    paycheckPlan.get out "employerTax" = Composite.employerTaxes.run [w, y, 0, r] ∧
    paycheckPlan.get out "net" = max 0 (w - k - paycheckPlan.get out "withheld") ∧
    paycheckPlan.get out "employerCost" = w + paycheckPlan.get out "employerTax" ∧
    (k = 0 → paycheckPlan.get out "withheld" = Composite.withheld.run [w, p, st, bx, o, d, c, x, y] ∧ paycheckPlan.get out "net" = Composite.netPay.run [w, p, st, bx, o, d, c, x, y]) := by
  have e := run_vals _ _ _ h
  have i : paycheckPlan.get out "incomeTax" = federalWithholding.run [w - k, p, st, bx, o, d, c, x] := by rw [e]; kernel_rfl
  have a : paycheckPlan.get out "withheld" = federalWithholding.run [w - k, p, st, bx, o, d, c, x] + ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y] := by rw [e]; kernel_rfl
  have b : paycheckPlan.get out "employerTax" = Composite.employerTaxes.run [w, y, 0, r] := by rw [e]; kernel_rfl
  have n : paycheckPlan.get out "net" = max 0 (w - k - (federalWithholding.run [w - k, p, st, bx, o, d, c, x] + ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y])) := by rw [e]; kernel_rfl
  have m : paycheckPlan.get out "employerCost" = w + Composite.employerTaxes.run [w, y, 0, r] := by rw [e]; kernel_rfl
  refine ⟨i, a, b, by rw [n, a], by rw [m, b], fun z => ?_⟩
  have t : Composite.withheld.run [w, p, st, bx, o, d, c, x, y] = federalWithholding.run [w, p, st, bx, o, d, c, x] + ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y] := rfl
  have u : Composite.netPay.run [w, p, st, bx, o, d, c, x, y] = w - min w (Composite.withheld.run [w, p, st, bx, o, d, c, x, y]) := rfl
  subst z
  rw [Int.sub_zero] at a n
  exact ⟨by rw [a, t], by rw [n, u, t]; omega⟩

/-- **The reviewer's paycheck: $1,000 a week with $100 for the 401(k) plan.**
Law: as above; IRS Pub. 15-T (2026) for the income tax.
Says: single, no year-to-date pay, a Florida rate of 2.7%: $66.08 income tax, $62.00 Social Security, $14.50 Medicare, take-home pay $757.42; the employer owes $62.00, $14.50, $6.00 of FUTA and $27.00 to Florida. A deferral above the
gross pay is refused.
Why: these amounts were worked out by the reviewer from the archived publications and not by this program (research/reviews/003-reading-of-the-law.md, point 23). -/
theorem deferral_example :
    (paycheckPlan.run [100000, 52, 0, 0, 0, 0, 0, 0, 0, 2700, 10000] []).map (fun o => ["incomeTax", "socialSecurity", "medicare", "net", "employerSocialSecurity", "employerMedicare", "futa", "reemployment"].map (paycheckPlan.get o)) =
      some [6608, 6200, 1450, 75742, 6200, 1450, 600, 2700] ∧
    paycheckPlan.run [100000, 52, 0, 0, 0, 0, 0, 0, 0, 2700, 100001] [] = none := by decide +kernel

/-! ## One sale -/

/-- The taxes on a sale, written from the law and not from the plan. Kinds: 0 goods, 1 service, 2 room, 3 food, 4 boat. Places: 0 elsewhere, 1 Miami Beach, 2 Bal Harbour, 3 Surfside.
* s. 212.05, 212.054: state tax and county surtax on every sale; a boat has one capped tax.
* s. 125.0104(3)(b), (l), s. 212.0305(4)(b): tourist and sports taxes outside the three resort cities; the convention development tax there and in Miami Beach.
* s. 212.0306(1), (2)(d): outside the resort cities, the hotel food tax in hotels, else the homeless and domestic violence tax where alcohol is served.
* the resort tax of the city itself, on rooms and on food. -/
def lawful (kind place : Nat) (exempt hotel alcohol : Bool) : List String :=
  if exempt then [] else
  let salesTax := ["FloridaSalesTaxStatePart", "MiamiDadeSalesTaxInvoiceCountyPart"]
  match kind with
  | 0 | 1 => salesTax
  | 2 => salesTax ++ (match place with
    | 0 => ["TouristDevelopmentTax", "ProfessionalSportsTax", "ConventionDevelopmentTax"]
    | 1 => ["ConventionDevelopmentTax", "MiamiBeachResortTaxRooms"]
    | 2 => ["BalHarbourResortTaxRooms"]
    | _ => ["SurfsideResortTaxRooms"])
  | 3 => salesTax ++ (match place with
    | 0 => if hotel then ["HotelFoodBeverageTax"] else if alcohol then ["HomelessTaxOnSale"] else []
    | 1 => ["MiamiBeachResortTaxFood"]
    | 2 => ["BalHarbourResortTaxFood"]
    | _ => ["SurfsideResortTaxFood"])
  | _ => ["MiamiDadeBoatTax"]

def bit01 (b : Bool) : Int := if b then 1 else 0
theorem fin5 (k : Fin 5) : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 := by omega
theorem fin4 (k : Fin 4) : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 := by omega

/-- One of the 160 cases. -/
def SaleCase (kind place : Nat) (exempt hotel alcohol : Bool) : Prop := ∀ price status last first veterans : Int,
  applied ([(kind : Int), price, (place : Int), bit01 exempt, bit01 hotel, bit01 alcohol, status, last, first, veterans] ++ salePlan.start) salePlan.steps = lawful kind place exempt hotel alcohol
theorem sale_cases (kind : Fin 5) (place : Fin 4) (exempt hotel alcohol : Bool) : SaleCase kind place exempt hotel alcohol := by
  rcases fin5 kind with rfl | rfl | rfl | rfl | rfl <;> rcases fin4 place with rfl | rfl | rfl | rfl <;> cases exempt <;> cases hotel <;> cases alcohol <;> (intro price status last first veterans; kernel_rfl)

/-- **On every sale exactly the taxes that the law puts there, and never another city's.**
Law: ss. 212.05, 212.054, 125.0104(3)(b) and (l), 212.0305(4)(b), 212.0306(1) and (2)(d), Fla. Stat.; the resort tax codes of Miami Beach, Bal Harbour and Surfside.
Says: for each of the 5 kinds of sale, 4 kinds of place, exempt or not, in a hotel or not, with or without alcohol, and for every price, age and revenue of the place, the rules that apply are the ones in the table `lawful`,
in this order. The table is written from the statutes, next to this theorem.
Why: this choice was made by `switch` statements in Go. Now it is compared with an independent table in all 160 cases, for all amounts.
Limits: the homeless and domestic violence tax is listed as applying wherever alcohol is served outside hotels; the tests of revenue and opening date are inside its rule (`homelessSale_correct`), and the line is left out when the tax is zero. -/
theorem sale_has_exactly_the_lawful_taxes (kind : Fin 5) (place : Fin 4) (exempt hotel alcohol : Bool) (price status last first veterans : Int) :
    applied ([((kind : Nat) : Int), price, ((place : Nat) : Int), bit01 exempt, bit01 hotel, bit01 alcohol, status, last, first, veterans] ++ salePlan.start) salePlan.steps = lawful kind place exempt hotel alcohol := by
  exact sale_cases kind place exempt hotel alcohol price status last first veterans

/-- The resort tax a city takes on food, by place. -/
def cityFood (place : Nat) (x : Int) : Int := match place with
  | 0 => 0
  | 1 => MiamiDade.beachFood.rule.run [x]
  | 2 => MiamiDade.balFood.rule.run [x]
  | _ => MiamiDade.surfFood.rule.run [x]

/-- The county's part of the sales tax is what the state's part leaves. -/
theorem county_part (x i : Int) : Florida.salesTaxState.run [x] + invoiceCountyPart.run [x, i] = invoiceTax.run [x, i] := (invoice_correct x i).2.2.2.1
/-- The total tax of a sale, by kind and place, as the sum of its lines. -/
def saleTax (kind place : Nat) (hotel alcohol : Bool) (x status last first veterans : Int) : Int := match kind with
  | 0 => Florida.salesTaxState.run [x] + invoiceCountyPart.run [x, min x 500000]
  | 1 => Florida.salesTaxState.run [x] + invoiceCountyPart.run [x, x]
  | 2 => Florida.salesTaxState.run [x] + invoiceCountyPart.run [x, x] + (match place with
    | 0 => MiamiDade.touristTax.run [x, 0] + MiamiDade.sportsTax.run [x, 0] + MiamiDade.conventionTax.run [x, 0]
    | 1 => MiamiDade.conventionTax.run [x, 1] + MiamiDade.beachRooms.rule.run [x]
    | 2 => MiamiDade.balRooms.rule.run [x]
    | _ => MiamiDade.surfRooms.rule.run [x])
  | 3 => Florida.salesTaxState.run [x] + invoiceCountyPart.run [x, x] + (match place with
    | 0 => if hotel then MiamiDade.hotelFoodTax.run [x, 0] else if alcohol then homelessSale.run [x, status, last, first, veterans, 0] else 0
    | _ => 0) + cityFood place x
  | _ => MiamiDade.boatHere.run [x]
/-- The fourteen possible tax lines of a sale, added up. -/
def saleLines (kind place : Nat) (hotel alcohol : Bool) (x status last first veterans : Int) : Int :=
  let on (b : Bool) (z : Int) : Int := if b then z else 0
  let room := Nat.beq kind 2; let food := Nat.beq kind 3; let z := Nat.beq place
  on (Nat.ble kind 3) (Florida.salesTaxState.run [x + 0]) + on (Nat.ble kind 3) (invoiceCountyPart.run [x + 0, on (Nat.beq kind 0) (min x 500000) + on (!Nat.beq kind 0) x + 0]) + on (Nat.beq kind 4) (MiamiDade.boatHere.run [x]) +
  on (room && z 0) (MiamiDade.touristTax.run [x, 0]) + on (room && z 0) (MiamiDade.sportsTax.run [x, 0]) + on (room && Nat.ble place 1) (MiamiDade.conventionTax.run [x, (place : Int)]) +
  on (room && z 1) (MiamiDade.beachRooms.rule.run [x]) + on (room && z 2) (MiamiDade.balRooms.rule.run [x]) + on (room && z 3) (MiamiDade.surfRooms.rule.run [x]) +
  on (food && z 0 && hotel) (MiamiDade.hotelFoodTax.run [x, 0]) + on (food && z 0 && !hotel && alcohol) (homelessSale.run [x, status, last, first, veterans, 0]) +
  on (food && z 1) (MiamiDade.beachFood.rule.run [x]) + on (food && z 2) (MiamiDade.balFood.rule.run [x]) + on (food && z 3) (MiamiDade.surfFood.rule.run [x])
def SaleSum (kind place : Nat) (hotel alcohol : Bool) (id : String) (f : Int → Int → Int) : Prop := ∀ price status last first veterans : Int,
  salePlan.get (vals ([(kind : Int), price, (place : Int), 0, bit01 hotel, bit01 alcohol, status, last, first, veterans] ++ salePlan.start) salePlan.steps) id = f price (saleLines kind place hotel alcohol price status last first veterans)
theorem sale_sums (kind : Fin 5) (place : Fin 4) (hotel alcohol : Bool) : SaleSum kind place hotel alcohol "tax" (fun _ t => t) ∧ SaleSum kind place hotel alcohol "total" (fun x t => x + 0 + t) := by
  rcases fin5 kind with rfl | rfl | rfl | rfl | rfl <;> rcases fin4 place with rfl | rfl | rfl | rfl <;> cases hotel <;> cases alcohol <;> constructor <;> (intro price status last first veterans; kernel_rfl)
/-- The lines that do not apply are zero. -/
theorem sale_lines (k p : Nat) (hk : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4) (hp : p = 0 ∨ p = 1 ∨ p = 2 ∨ p = 3) (hotel alcohol : Bool) (x status last first veterans : Int) :
    saleLines k p hotel alcohol x status last first veterans = saleTax k p hotel alcohol x status last first veterans := by
  rcases hk with rfl | rfl | rfl | rfl | rfl <;> rcases hp with rfl | rfl | rfl | rfl <;> cases hotel <;> cases alcohol <;>
    simp only [saleLines, saleTax, cityFood, Nat.beq, Nat.ble, Bool.and_true, Bool.and_false, Bool.not_true, Bool.not_false, ite_true, ite_false, Int.add_zero, Int.zero_add,
      Bool.false_eq_true, Int.add_assoc, Int.ofNat_zero, Int.ofNat_one] <;> rfl

/-- The total tax by independent composite rules. -/
def saleTotal (kind place : Nat) (hotel alcohol : Bool) (price status last first veterans : Int) : Int := match kind with
  | 0 => MiamiDade.salesTaxHere.run [price, 1]
  | 1 => MiamiDade.salesTaxHere.run [price, 0]
  | 2 => MiamiDade.roomTaxesAll.run [price, place]
  | 3 => MiamiDade.salesTaxHere.run [price, 0] + (if hotel then MiamiDade.hotelFoodTax.run [price, place] else if alcohol then homelessSale.run [price, status, last, first, veterans, place] else 0) + cityFood place price
  | _ => MiamiDade.boatHere.run [price]

theorem sale_composite (k p : Nat) (hk : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4) (hp : p = 0 ∨ p = 1 ∨ p = 2 ∨ p = 3) (hotel alcohol : Bool) (x status last first veterans : Int) :
    saleTax k p hotel alcohol x status last first veterans = saleTotal k p hotel alcohol x status last first veterans := by
  have s := fun i => county_part x i
  rcases hk with rfl | rfl | rfl | rfl | rfl
  · exact (s _).trans (invoice_correct x 0).2.1
  · exact (s x).trans (invoice_correct x 0).2.2.1
  · have r := fun p => MiamiDade.roomTaxesLocal_eval x p
    have a : ∀ p, MiamiDade.roomTaxesAll.run [x, p] = MiamiDade.salesTaxHere.run [x, 0] + MiamiDade.roomTaxesLocal.run [x, p] := fun _ => rfl
    have z := (s x).trans (invoice_correct x 0).2.2.1
    have b0 := a 0; have b1 := a 1; have b2 := a 2; have b3 := a 3
    have r0 := r 0; have r1 := r 1; have r2 := r 2; have r3 := r 3
    have t : ∀ p : Int, p ≠ 0 → MiamiDade.touristTax.run [x, p] = 0 ∧ MiamiDade.sportsTax.run [x, p] = 0 := fun p h => ⟨by rw [MiamiDade.touristTax_eval, ite_eq_right h], by rw [MiamiDade.sportsTax_eval, ite_eq_right h]⟩
    have c : ∀ p : Int, 1 < p → MiamiDade.conventionTax.run [x, p] = 0 := fun p h => by rw [MiamiDade.conventionTax_eval, ite_eq_right (by omega)]
    have t1 := t 1 (by decide); have t2 := t 2 (by decide); have t3 := t 3 (by decide); have c2 := c 2 (by decide); have c3 := c 3 (by decide)
    have m : MiamiDade.beachRooms.rule.run [x] = (if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0) := rfl
    have n : MiamiDade.balRooms.rule.run [x] = (if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0) := rfl
    have o : MiamiDade.surfRooms.rule.run [x] = (if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0) := rfl
    simp only [show (0 : Int) = 1 ↔ False by decide, show (0 : Int) = 2 ↔ False by decide, show (0 : Int) = 3 ↔ False by decide, show (2 : Int) = 1 ↔ False by decide, show (3 : Int) = 1 ↔ False by decide,
      show (3 : Int) = 2 ↔ False by decide, ite_true, ite_false] at r0 r1 r2 r3
    rcases hp with rfl | rfl | rfl | rfl
    · show _ + _ + (_ + _ + _) = MiamiDade.roomTaxesAll.run [x, 0]; omega
    · show _ + _ + (_ + _) = MiamiDade.roomTaxesAll.run [x, 1]; omega
    · show _ + _ + MiamiDade.balRooms.rule.run [x] = MiamiDade.roomTaxesAll.run [x, 2]; omega
    · show _ + _ + MiamiDade.surfRooms.rule.run [x] = MiamiDade.roomTaxesAll.run [x, 3]; omega
  · show Florida.salesTaxState.run [x] + invoiceCountyPart.run [x, x] + _ + _ = MiamiDade.salesTaxHere.run [x, 0] + _ + _
    rw [county_part, (invoice_correct x 0).2.2.1]
    have h0 : ∀ p : Int, p ≠ 0 → homelessSale.run [x, status, last, first, veterans, p] = 0 := fun p h => (homelessSale_correct x last first).2.2.2.2.2 status veterans p h
    have h1 := h0 ((1 : Nat) : Int) (by decide); have h2 := h0 ((2 : Nat) : Int) (by decide); have h3 := h0 ((3 : Nat) : Int) (by decide)
    rcases hp with rfl | rfl | rfl | rfl <;> cases hotel <;> cases alcohol <;> first | rfl | (simp only [h1, h2, h3]; rfl)
  · rfl

/-- **The tax on a sale is the sum computed by the independent composite rules.**
Law: as for the lines; s. 212.12(10), Fla. Stat., for one rounding of the sales tax on a receipt.
Says: for every accepted sale that is not exempt, the total tax is: on one item, MiamiDadeSalesTax for a single item; on a service, the same without the $5,000 limit; on a room, AllRoomTaxes for that place; on food,
MiamiDadeSalesTax plus the hotel tax or the homeless tax of that place plus the city's own food tax; on a boat, MiamiDadeBoatTax. The total price is the price plus this tax.
Why: AllRoomTaxes was proved against the published total rates (13%, 14% and 11%) before plans existed. Agreement ties the list of lines to those totals. -/
theorem sale_total_is_right (place : Fin 4) (hotel alcohol : Bool) (kind : Fin 5) (price status last first veterans : Int) (out : Env)
    (h : salePlan.run [(kind : Nat), price, (place : Nat), 0, bit01 hotel, bit01 alcohol, status, last, first, veterans] [] = some out) :
    salePlan.get out "tax" = saleTotal kind place hotel alcohol price status last first veterans ∧ salePlan.get out "total" = price + salePlan.get out "tax" := by
  have e := run_vals _ _ _ h
  have hk : (kind : Nat) = 0 ∨ (kind : Nat) = 1 ∨ (kind : Nat) = 2 ∨ (kind : Nat) = 3 ∨ (kind : Nat) = 4 := by omega
  have hp : (place : Nat) = 0 ∨ (place : Nat) = 1 ∨ (place : Nat) = 2 ∨ (place : Nat) = 3 := by omega
  obtain ⟨a, b⟩ := sale_sums kind place hotel alcohol
  have t := a price status last first veterans
  have u := b price status last first veterans
  rw [← e] at t u
  exact ⟨by rw [t, sale_lines _ _ hk hp, sale_composite _ _ hk hp], by rw [u, t]; simp only [Int.add_zero]⟩

/-- The rows of an invoice: how many, and the price of one. -/
def itemRows (items : List (Int × Int)) : List Env := items.map fun i => [i.1, i.2]

/-- **On an invoice, the $5,000 surtax limit counts for each item, and one rounding for the whole.**
Law: s. 212.054(2)(b)1., Fla. Stat. ("on any item of tangible personal property"); s. 212.12(10) (one calculation for the sale).
Says: for every accepted sale that is not exempt and not a boat, with any list of further items (quantity and price of one), the two sales tax lines add up to MiamiDadeSalesTaxInvoice on two sums. The first is the price of everything. The
second is the part under the surtax: for each item its price up to $5,000, times the quantity, and a service, room or meal in full. Two items of $3,000 owe $420.00; one of $6,000 owes $410.00.
Why: the plan had room for one price. A user with two items had to enter their sum, and $10 too little was collected (review 003, point 20).
Limits: which things form one item (sold in bulk or as one working unit) is for the user to say. -/
theorem surtax_limit_per_item (kind price place hotel alcohol status last first veterans : Int) (hk : kind ≤ 3) (h0 : 0 ≤ kind) (items : List (Int × Int)) (out : Env)
    (h : salePlan.run [kind, price, place, 0, hotel, alcohol, status, last, first, veterans] (itemRows items) = some out) :
    salePlan.get out "salesStateTax" + salePlan.get out "salesCountyTax" =
      invoiceTax.run [price + (items.map fun i => i.1 * i.2).sum, (if kind = 0 then min price 500000 else price) + (items.map fun i => i.1 * min i.2 500000).sum] := by
  have hp : salePlan ∈ Plans := by simp [Plans]
  have v := fun id k => value_of salePlan hp h id k
  -- the inputs and the totals over the rows
  obtain ⟨t, ht, e, hl, nn⟩ := run_parts salePlan hp h
  replace hl : t.length = 3 := hl
  have s0 := addRows_get salePlan _ 0 (salePlan.sums[0]?.getD default) (by rfl) _ _ t rfl ht
  have s1 := addRows_get salePlan _ 1 (salePlan.sums[1]?.getD default) (by rfl) _ _ t rfl ht
  have a0 : ∀ i : Int × Int, (salePlan.sums[0]?.getD default).adds ([kind, price, place, 0, hotel, alcohol, status, last, first, veterans] ++ [i.1, i.2]) = i.1 * i.2 := by intro i; kernel_rfl
  have a1 : ∀ i : Int × Int, (salePlan.sums[1]?.getD default).adds ([kind, price, place, 0, hotel, alcohol, status, last, first, veterans] ++ [i.1, i.2]) = i.1 * min i.2 500000 := by intro i; kernel_rfl
  have at_ : ∀ i, i < 13 → out.getD i 0 = ([kind, price, place, 0, hotel, alcohol, status, last, first, veterans] ++ t).getD i 0 := fun i hi => by rw [e, vals_prefix _ _ _ (by simp [hl]; omega)]
  match t, hl with
  | [t0, t1, t2], _ =>
  simp only [itemRows, List.map_map, Function.comp_def, a0, a1] at s0 s1
  have z : ∀ i, salePlan.start.getD i 0 = 0 := fun i => by
    have : salePlan.start = [0, 0, 0] := rfl
    rw [this]; match i with | 0 | 1 | 2 => rfl | n + 3 => rfl
  rw [z, Int.zero_add] at s0 s1
  have g0 : salePlan.get out "kind" = kind := at_ 0 (by decide)
  have g1 : salePlan.get out "price" = price := at_ 1 (by decide)
  have g3 : salePlan.get out "exempt" = 0 := at_ 3 (by decide)
  have gm : salePlan.get out "moreItemsPrice" = t0 := at_ 10 (by decide)
  have gs : salePlan.get out "moreItemsSurtaxed" = t1 := at_ 11 (by decide)
  have gc : salePlan.get out "moreItemsCount" = t2 := at_ 12 (by decide)
  have b1 := v "mainPrice" (by decide +kernel)
  have b2 := v "mainItemSurtaxed" (by decide +kernel)
  have b3 := v "mainOtherSurtaxed" (by decide +kernel)
  have b4 := v "invoicePrice" (by decide +kernel)
  have b5 := v "invoiceSurtaxed" (by decide +kernel)
  have b6 := v "general" (by decide +kernel)
  have b7 := v "withSalesTax" (by decide +kernel)
  have b8 := v "salesStateTax" (by decide +kernel)
  have b9 := v "salesCountyTax" (by decide +kernel)
  rw [show (salePlan.stepOf "mainPrice").value out = if (decide (salePlan.get out "kind" ≤ 3) && true) = true then salePlan.get out "price" else 0 by kernel_rfl, g0, g1] at b1
  rw [show (salePlan.stepOf "mainItemSurtaxed").value out = if (decide (salePlan.get out "kind" = 0) && true) = true then min (salePlan.get out "price") 500000 else 0 by kernel_rfl, g0, g1] at b2
  rw [show (salePlan.stepOf "mainOtherSurtaxed").value out = if (decide (1 ≤ salePlan.get out "kind") && (decide (salePlan.get out "kind" ≤ 3) && true)) = true then salePlan.get out "price" else 0 by kernel_rfl, g0, g1] at b3
  rw [show (salePlan.stepOf "invoicePrice").value out = salePlan.get out "mainPrice" + salePlan.get out "moreItemsPrice" by kernel_rfl, gm] at b4
  rw [show (salePlan.stepOf "invoiceSurtaxed").value out = salePlan.get out "mainItemSurtaxed" + salePlan.get out "mainOtherSurtaxed" + salePlan.get out "moreItemsSurtaxed" by kernel_rfl, gs] at b5
  rw [show (salePlan.stepOf "general").value out = if (decide (salePlan.get out "kind" ≤ 3) && true) = true then 1 else 0 by kernel_rfl, g0] at b6
  rw [show (salePlan.stepOf "withSalesTax").value out = salePlan.get out "general" + salePlan.get out "moreItemsCount" by kernel_rfl, gc] at b7
  rw [show (salePlan.stepOf "salesStateTax").value out = if (decide (salePlan.get out "exempt" = 0) && (decide (1 ≤ salePlan.get out "withSalesTax") && true)) = true then
    Florida.salesTaxState.run [salePlan.get out "invoicePrice"] else 0 by kernel_rfl, g3] at b8
  rw [show (salePlan.stepOf "salesCountyTax").value out = if (decide (salePlan.get out "exempt" = 0) && (decide (1 ≤ salePlan.get out "withSalesTax") && true)) = true then
    invoiceCountyPart.run [salePlan.get out "invoicePrice", salePlan.get out "invoiceSurtaxed"] else 0 by kernel_rfl, g3] at b9
  have c0 : 0 ≤ t2 := nn 2
  rw [show decide (kind ≤ 3) = true from decide_eq_true hk] at b1 b6
  simp only [Bool.and_true, ite_true] at b1 b6
  have one_ : decide (1 ≤ salePlan.get out "withSalesTax") = true := decide_eq_true (by rw [b7, b6]; omega)
  rw [one_] at b8 b9
  simp only [decide_true, Bool.and_true, ite_true] at b8 b9
  have sur : salePlan.get out "invoiceSurtaxed" = (if kind = 0 then min price 500000 else price) + t1 := by
    rw [b5, b2, b3]
    by_cases c : kind = 0
    · subst c; simp
    · simp [c, hk, show 1 ≤ kind by omega]
  rw [b8, b9, (invoice_correct _ _).2.2.2.1, sur, b4, b1]
  rw [show t0 = _ from s0, show t1 = _ from s1]

/-- **A room or food tax without a place is refused, not guessed.**
Law: none.
Says: if the place is "Not stated" (4) and the sale is a room or food and not exempt, the plan gives no answer at all.
Why: an unknown place used to count as "elsewhere in the county", which charges the tourist taxes and leaves out the city's. -/
theorem place_must_be_stated (kind : Int) (hk : kind = 2 ∨ kind = 3) (price hotel alcohol status last first veterans : Int) :
    salePlan.run [kind, price, 4, 0, hotel, alcohol, status, last, first, veterans] [] = none := by
  have g : guardsOk ([kind, price, 4, 0, hotel, alcohol, status, last, first, veterans] ++ salePlan.start) salePlan.steps = false := by rcases hk with rfl | rfl <;> kernel_rfl
  unfold Plan.run
  split
  · simp only [addRows, g]; simp
  · rfl

/-! ## One property purchase -/

/-- **Buying property: which taxes, and what they add up to.**
Law: ss. 201.02, 201.031 and 125.0167 (deed), 201.08(1)(b) and 199.133 (mortgage), 201.08(1)(a) (separate note), Fla. Stat.; IRC 1445 (foreign seller).
Says: for every accepted purchase the buyer's total is MiamiDadeDeedTax for that kind of property plus the mortgage stamp tax and the intangible tax on the debt, plus the stamp tax on a separate unsecured note; and the amount withheld is ForeignSellerWithholding if the
seller is a foreign person, otherwise zero.
Why: MiamiDadeDeedTax was proved on the county's official examples with and without the surtax. The plan must agree with it. A note beside the mortgage was left out before (review 003, point 22).
Limits: every party to the documents can be made to pay the stamp taxes; the plan shows them as the buyer's. One note only: the limit of $2,450 counts for each document. -/
theorem closing_total (price debt home foreign_ lives note : Int) (hh : home = 0 ∨ home = 1) (hf : foreign_ = 0 ∨ foreign_ = 1) (out : Env)
    (h : closingPlan.run [price, debt, home, foreign_, lives, note] [] = some out) :
    closingPlan.get out "total" = MiamiDade.deedTotal.run [price, home] + Florida.mortgage.run [debt, 0] + Florida.intangible.run [debt, 0, debt, 0] + Florida.note.run [note] ∧
    closingPlan.get out "withheld" = if foreign_ = 1 then firpta.run [price, lives] else 0 := by
  have e := run_vals _ _ _ h
  have m0 : Florida.mortgage.run [0, 0] = 0 := by decide +kernel
  have i0 : Florida.intangible.run [0, 0, 0, 0] = 0 := by decide +kernel
  have n0 : Florida.note.run [0] = 0 := by decide +kernel
  have t : ∀ d f l, closingPlan.get (vals ([price, debt, d, f, l, note] ++ closingPlan.start) closingPlan.steps) "total" =
      MiamiDade.deedState.rule.run [price] + (if ((decide (d = 0)) && true) = true then MiamiDade.deedSurtax.rule.run [price] else 0) +
      (if ((!decide (debt = 0)) && true) = true then Florida.mortgage.run [debt, 0] else 0) + (if ((!decide (debt = 0)) && true) = true then Florida.intangible.run [debt, 0, debt, 0] else 0) +
      (if ((!decide (note = 0)) && true) = true then Florida.note.run [note] else 0) := by
    intro d f l; kernel_rfl
  have d0 : MiamiDade.deedTotal.run [price, 0] = MiamiDade.deedState.rule.run [price] + MiamiDade.deedSurtax.rule.run [price] := rfl
  have d1 : MiamiDade.deedTotal.run [price, 1] = MiamiDade.deedState.rule.run [price] := rfl
  constructor
  · rw [e, t]
    by_cases z : debt = 0 <;> by_cases y : note = 0 <;> (try subst z) <;> (try subst y) <;> rcases hh with rfl | rfl <;> simp [*]
  · rw [e]; rcases hf with rfl | rfl <;> kernel_rfl

/-! ## The yearly property tax bill -/

/-- **The four parts of a property tax bill are for the same place, and match the total rate the county prints for it.**
Law: Property Appraiser, 2026 Adopted Millage Rates; s. 192.042, Fla. Stat.
Says: for every value and each of the 38 rows, the bill's four lines are the school, county, city and regional taxes of that one row and of the same value; their total is PropertyTaxBill2026 for that row; and it lies within
seven cents (half a cent per levy, at most 14 levies) of the value times the "Total Millage" printed in the row whose quoted source carries the same place name (`table_rows_name_their_place`).
Why: an example once combined one city's name with another city's millage. With one row for all four lines and the printed total as a check, that cannot happen inside the plan.
Limits: that the property lies in the place the user chose is not checked. -/
theorem bill_is_for_one_place (value : Int) (area : Fin 38) (out : Env) (h : propertyPlan.run [value, (area.val : Int)] [] = some out) :
    propertyPlan.get out "billSchools" = MiamiDade.chart26.schoolTax.run [value] ∧ propertyPlan.get out "billCounty" = MiamiDade.chart26.countyTax.run [value, area.val] ∧
    propertyPlan.get out "billCity" = MiamiDade.chart26.cityTax.run [value, area.val] ∧ propertyPlan.get out "billRegional" = MiamiDade.chart26.regionalTax.run [value] ∧
    propertyPlan.get out "total" = MiamiDade.chart26.bill.run [value, value, area.val] ∧
    2 * (value * (MiamiDade.totals26[area.val]?.getD default).value) - 140000000 ≤ 20000000 * propertyPlan.get out "total" ∧
    20000000 * propertyPlan.get out "total" ≤ 2 * (value * (MiamiDade.totals26[area.val]?.getD default).value) + 140000000 := by
  have e := run_vals _ _ _ h
  have c : ∀ a : Int, (fun o => (propertyPlan.get o "billSchools", propertyPlan.get o "billCounty", propertyPlan.get o "billCity", propertyPlan.get o "billRegional", propertyPlan.get o "total"))
      (vals ([value, a] ++ propertyPlan.start) propertyPlan.steps) =
      (MiamiDade.chart26.schoolTax.run [value], MiamiDade.chart26.countyTax.run [value, a], MiamiDade.chart26.cityTax.run [value, a], MiamiDade.chart26.regionalTax.run [value],
       MiamiDade.chart26.schoolTax.run [value] + MiamiDade.chart26.countyTax.run [value, a] + MiamiDade.chart26.cityTax.run [value, a] + MiamiDade.chart26.regionalTax.run [value]) := by
    intro a; kernel_rfl
  have b : ∀ a : Int, MiamiDade.chart26.bill.run [value, value, a] =
      MiamiDade.chart26.schoolTax.run [value] + MiamiDade.chart26.cityTax.run [value, a] + MiamiDade.chart26.regionalTax.run [value] + MiamiDade.chart26.countyTax.run [value, a] := fun _ => rfl
  have n := (MiamiDade.bill_near_total_rate area value).1
  have k := c area.val
  rw [← e] at k
  simp only [Prod.mk.injEq] at k
  obtain ⟨k1, k2, k3, k4, k5⟩ := k
  have t : propertyPlan.get out "total" = MiamiDade.chart26.bill.run [value, value, area.val] := by rw [k5, b]; omega
  refine ⟨k1, k2, k3, k4, t, ?_, ?_⟩ <;> rw [t] <;> omega

/-! ## A year of payroll -/

/-- The values of the payroll plan for a list of groups, once they are accepted. -/
theorem payroll_vals (rate : Int) (rows : List Env) (out : Env) (h : payrollPlan.run [rate] rows = some out) :
    ∃ t, addRows payrollPlan [rate] payrollPlan.start rows = some t ∧ out = vals ([rate] ++ t) payrollPlan.steps := by
  unfold Plan.run at h
  split at h
  · split at h
    · exact absurd h (by simp)
    · rename_i t ht
      split at h
      · exact ⟨t, ht, (Option.some.inj h).symm⟩
      · exact absurd h (by simp)
  · exact absurd h (by simp)

/-- The seven settled amounts of the payroll plan, from the totals over the groups. -/
theorem payroll_lines (rate n w i s m d s1 s2 s3 s4 q1 q2 q3 q4 f r1 r2 r3 r4 k j : Int) :
    (fun o => [payrollPlan.get o "yearIncomeTax", payrollPlan.get o "yearSocialSecurity", payrollPlan.get o "yearMedicare", payrollPlan.get o "yearEmployerSocialSecurity",
      payrollPlan.get o "yearEmployerMedicare", payrollPlan.get o "yearFuta", payrollPlan.get o "yearReemployment"])
      (vals ([rate] ++ [n, w, i, s, m, d, s1, s2, s3, s4, q1, q2, q3, q4, f, r1, r2, r3, r4, k, j]) payrollPlan.steps) =
    (fun on : Int → Int => [on i, on s, on m, on (ssYear.run [s1, s2, s3, s4]), on (medicareYear.run [q1, q2, q3, q4]), on (futaYear.run [f, 0]), on (rtYear.run [r1, r2, r3, r4, on rate])])
      (fun z => if (decide (1 ≤ n) && true) = true then z else 0) := by kernel_rfl
/-- What one group adds to the totals. -/
theorem payroll_group (rate n a p st bx o d c x k b : Int) : addRow ([rate] ++ [n, a, p, st, bx, o, d, c, x, k, b]) payrollPlan.sums payrollPlan.start =
    [0 + n * 1, 0 + n * a, 0 + n * yearIncomeTax.run [max 0 (a - k), p, st, bx, o, d, c, x], 0 + n * yearSs.run [a, p, b], 0 + n * yearMedicare.run [a, p], 0 + n * yearAdditional.run [a, p, b],
     0 + n * quarterSsWages.run [a, p, 0, b], 0 + n * quarterSsWages.run [a, p, 1, b], 0 + n * quarterSsWages.run [a, p, 2, b], 0 + n * quarterSsWages.run [a, p, 3, b],
     0 + n * quarterWages.run [a, p, 0], 0 + n * quarterWages.run [a, p, 1], 0 + n * quarterWages.run [a, p, 2], 0 + n * quarterWages.run [a, p, 3], 0 + n * futaWages.run [a, b],
     0 + n * quarterRtWages.run [a, p, 0, b], 0 + n * quarterRtWages.run [a, p, 1, b], 0 + n * quarterRtWages.run [a, p, 2, b], 0 + n * quarterRtWages.run [a, p, 3, b], 0 + n * k, 0 + n * max 0 (k - a)] := by kernel_rfl

/-- **A year of payroll for one group: withholding is per employee, the employer's taxes are per return.**
Law: IRC 3102(a) and 3402(a) (withholding from each payment); Forms 941 and RT-6 (each quarter) and 940 (the year) on the wages of all employees.
Says: for n employees with yearly pay a on p paydays, each of whom defers k into a 401(k) plan, the Social Security and Medicare withheld are n times one employee's paychecks added up; the income tax withheld is n times that on a year's
pay of a - k. The deferral changes no other tax. An amount b that a predecessor paid to each of them counts against the yearly limits. The employer's taxes are computed on n times one employee's taxable wages:
four quarters for Social Security and Florida, one year for FUTA.
Why: this is the correction of the old code, which multiplied one employee's rounded employer taxes by n. `headcount_counterexample` shows the difference. -/
theorem payroll_year_settles (rate n a p st bx o d c x k b : Int) (hn : 1 ≤ n) (out : Env) (h : payrollPlan.run [rate] [[n, a, p, st, bx, o, d, c, x, k, b]] = some out) :
    payrollPlan.get out "yearIncomeTax" = n * yearIncomeTax.run [max 0 (a - k), p, st, bx, o, d, c, x] ∧
    payrollPlan.get out "yearSocialSecurity" = n * yearSs.run [a, p, b] ∧ payrollPlan.get out "yearMedicare" = n * yearMedicare.run [a, p] ∧
    payrollPlan.get out "yearEmployerSocialSecurity" = ssYear.run ([0, 1, 2, 3].map fun q => n * quarterSsWages.run [a, p, q, b]) ∧
    payrollPlan.get out "yearEmployerMedicare" = medicareYear.run ([0, 1, 2, 3].map fun q => n * quarterWages.run [a, p, q]) ∧
    payrollPlan.get out "yearFuta" = futaYear.run [n * futaWages.run [a, b], 0] ∧
    payrollPlan.get out "yearReemployment" = rtYear.run ([0, 1, 2, 3].map (fun q => n * quarterRtWages.run [a, p, q, b]) ++ [rate]) := by
  obtain ⟨t, ht, ho⟩ := payroll_vals rate _ _ h
  simp only [addRows] at ht
  split at ht
  · have e := (Option.some.inj ht).symm
    rw [payroll_group] at e
    simp only [Int.zero_add] at e
    have l := payroll_lines rate (n * 1) (n * a) (n * yearIncomeTax.run [max 0 (a - k), p, st, bx, o, d, c, x]) (n * yearSs.run [a, p, b]) (n * yearMedicare.run [a, p]) (n * yearAdditional.run [a, p, b])
      (n * quarterSsWages.run [a, p, 0, b]) (n * quarterSsWages.run [a, p, 1, b]) (n * quarterSsWages.run [a, p, 2, b]) (n * quarterSsWages.run [a, p, 3, b])
      (n * quarterWages.run [a, p, 0]) (n * quarterWages.run [a, p, 1]) (n * quarterWages.run [a, p, 2]) (n * quarterWages.run [a, p, 3]) (n * futaWages.run [a, b])
      (n * quarterRtWages.run [a, p, 0, b]) (n * quarterRtWages.run [a, p, 1, b]) (n * quarterRtWages.run [a, p, 2, b]) (n * quarterRtWages.run [a, p, 3, b]) (n * k) (n * max 0 (k - a))
    rw [← e, ← ho] at l
    simp only [show decide (1 ≤ n * 1) = true from decide_eq_true (by omega), Bool.and_true, ite_true, List.cons.injEq, and_true] at l
    exact l
  · exact absurd ht (by simp)

/-- **Take-home pay of a year, with 401(k) deferrals.**
Law: IRS Pub. 15 (2026), section 15, table 3; IRC 402(g)(1) and Notice 2025-67 for the yearly limit of $24,500.
Says: for every accepted payroll, the year's take-home pay is wages less deferrals less the tax withheld, or zero if that is negative. For ten employees at $1,000 a week who each defer $100 a week, $34,361.60 of income tax, $32,240.00
of Social Security and $7,540.00 of Medicare are withheld and $393,858.40 is left; the employer owes the same $32,240.00 and $7,540.00 as without deferrals. A group that defers more than its pay, or more than the limit, is refused.
Why: 52 paychecks of the example `deferral_example`, times ten. It ties the yearly plan to the single paycheck. -/
theorem payroll_year_net :
    (∀ (rate : Int) (rows : List Env) (out : Env), payrollPlan.run [rate] rows = some out →
      payrollPlan.get out "net" = max 0 (payrollPlan.get out "totalWages" - payrollPlan.get out "deferredTotal" - payrollPlan.get out "withheld")) ∧
    (payrollPlan.run [2700] [[10, 5200000, 52, 0, 0, 0, 0, 0, 0, 520000, 0]]).map (fun o => ["yearIncomeTax", "yearSocialSecurity", "yearMedicare", "net", "yearEmployerSocialSecurity", "yearEmployerMedicare"].map (payrollPlan.get o)) =
      some [3436160, 3224000, 754000, 39385840, 3224000, 754000] ∧
    payrollPlan.run [2700] [[1, 100000, 52, 0, 0, 0, 0, 0, 0, 100001, 0]] = none ∧ payrollPlan.run [2700] [[1, 5200000, 52, 0, 0, 0, 0, 0, 0, 2450001, 0]] = none := by
  refine ⟨fun rate rows out h => ?_, by decide +kernel, by decide +kernel, by decide +kernel⟩
  rw [value_of payrollPlan (by simp [Plans]) h "net" (by decide +kernel)]
  show _ = _
  kernel_rfl

/-- What a group adds is its number of employees times one employee's amounts. -/
theorem group_adds (rate a p st bx o d c x k b : Int) (n : Int) : ∀ s ∈ payrollPlan.sums, s.adds ([rate] ++ [n, a, p, st, bx, o, d, c, x, k, b]) = n * eval ([rate] ++ [1, a, p, st, bx, o, d, c, x, k, b]) s.each := by
  have h : payrollPlan.sums.map (fun s => s.adds ([rate] ++ [n, a, p, st, bx, o, d, c, x, k, b])) = payrollPlan.sums.map fun s => n * eval ([rate] ++ [1, a, p, st, bx, o, d, c, x, k, b]) s.each := by kernel_rfl
  exact List.map_inj_left.1 h

theorem addRow_twice (σ τ υ : Env) : ∀ (ss : List RowSum) (acc : Env), (∀ s ∈ ss, s.adds σ = s.adds τ + s.adds υ) → addRow σ ss acc = addRow υ ss (addRow τ ss acc)
  | [], _, _ => rfl
  | _ :: _, [], _ => rfl
  | s :: ss, a :: acc, h => by
    simp only [addRow]
    rw [h s List.mem_cons_self, addRow_twice σ τ υ ss acc fun x hx => h x (List.mem_cons_of_mem _ hx), Int.add_assoc]

/-- **Equal employees may be listed together or in several groups.**
Law: Forms 941, 940 and RT-6 ask for the wages of all employees; nothing depends on how a business groups them.
Says: a group of m + n equal employees adds exactly the same to every total of the payroll plan as a group of m followed by a group of n. All taxes of the year are computed from these totals.
Why: here "n equal employees count n times" is true without any rounding error, because the totals are exact and rounding comes after them. In the old code the split could change the answer. -/
theorem groups_can_be_split (rate m n a p st bx o d c x k b : Int) (acc : Env) :
    addRow ([rate] ++ [m + n, a, p, st, bx, o, d, c, x, k, b]) payrollPlan.sums acc =
    addRow ([rate] ++ [n, a, p, st, bx, o, d, c, x, k, b]) payrollPlan.sums (addRow ([rate] ++ [m, a, p, st, bx, o, d, c, x, k, b]) payrollPlan.sums acc) :=
  addRow_twice _ _ _ _ _ fun s hs => by
    rw [group_adds rate a p st bx o d c x k b (m + n) s hs, group_adds rate a p st bx o d c x k b m s hs, group_adds rate a p st bx o d c x k b n s hs, Int.add_mul]

/-- **The restaurant of the examples: nine employees, one year.**
Law: Forms 941, 940 and RT-6 for 2026.
Says: eight employees at $39,000 and one at $72,000, paid every two weeks, with a Florida rate of 2.7%: the employer owes $23,808.00 of Social Security, $5,568.00 of Medicare, $378.00 of FUTA and $1,701.00 of
Florida reemployment tax; $23,807.94 of Social Security and $5,567.90 of Medicare were withheld from the paychecks.
Why: a complete case that can be checked by hand: 6.2% and 1.45% of $384,000, and 0.6% and 2.7% of nine times $7,000. The amounts withheld differ by a few cents, which is what line 7 of Form 941 is for. The old code
gave the rounded paychecks also as the employer's share, and FUTA of $378.01 in its first version. -/
theorem restaurant_year :
    (payrollPlan.run [2700] [[8, 3900000, 26, 0, 0, 0, 0, 0, 0, 0, 0], [1, 7200000, 26, 1, 0, 0, 0, 0, 0, 0, 0]]).map (fun o => ["yearEmployerSocialSecurity", "yearEmployerMedicare", "yearFuta", "yearReemployment",
      "yearSocialSecurity", "yearMedicare"].map (payrollPlan.get o)) = some [2380800, 556800, 37800, 170100, 2380794, 556790] := by decide +kernel

/-! ## A business year -/

theorem year_value {ρ : Env} {rows : List Env} {out : Env} (h : yearPlan.run ρ rows = some out) (id : String)
    (k : (decide (yearPlan.first ≤ yearPlan.pos id) && decide (yearPlan.pos id - yearPlan.first < yearPlan.steps.length)) = true) : yearPlan.get out id = (yearPlan.stepOf id).value out :=
  value_of yearPlan (by simp [Plans]) h id k

/-- The condition "the business is a C corporation" in the plan, for an answer. -/
def isCorporation (out : Env) : Prop := yearPlan.get out "entity" = 2

/-- **A corporation that may owe the corporate minimum tax gets no total.**
Law: IRC 55(b)(2) (15% of adjusted financial statement income for an applicable corporation, zero for any other); 59(k)(1)(B) (three-year average above $1,000,000,000).
Says: whenever the plan gives an answer for a C corporation, the user has answered "No" to the question about such a group. "Yes" and "Not stated" are refused, whatever the other inputs.
Why: the plan does not compute this tax, because it needs the group's financial statements. A total without it looked complete (review 003, point 21).
Limits: the answer is taken as given. The base erosion tax for groups with receipts of $500,000,000 or more is named in the answer's list of things left out and is not asked. -/
theorem minimum_tax_is_asked (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) (hc : isCorporation out) : yearPlan.get out "minimumTaxGroup" = 0 := by
  have g := guard_of yearPlan (by simp [Plans]) h "minimumTaxCheck" (by decide +kernel)
  rw [show (yearPlan.stepOf "minimumTaxCheck").passes out ((yearPlan.stepOf "minimumTaxCheck").value out) =
    (!(decide (yearPlan.get out "entity" = 2) && true) || (fun z => decide (0 ≤ z ∧ z ≤ 0)) (if (decide (yearPlan.get out "entity" = 2) && true) = true then yearPlan.get out "minimumTaxGroup" else 0)) by kernel_rfl] at g
  unfold isCorporation at hc
  simp only [hc, decide_true, Bool.and_true, ite_true, Bool.not_true, Bool.false_or, decide_eq_true_eq] at g
  omega

/-- The year of a restaurant that serves alcohol outside the resort cities, with $500,000 of food sales. -/
def restaurantInputs (more : List (String × Int)) : Env := yearPlan.given ([("foodSales", 50000000), ("servesAlcohol", 1)] ++ more)
/-- **A restaurant that opens during the year owes the homeless and domestic violence tax from its first day.**
Law: s. 212.0306(2)(a)3., Fla. Stat.
Says: with $500,000 of food and drink sales in the year, $60,000 of them in the first 45 days: the first 45 days cost $600.00. The projection from $60,000 is $486,666.67 a year, so the rest costs $4,400.00 more. With $45,000 in the first
45 days the projection is $365,000, and only $450.00 is due. If the user does not say when the place opened, there is no answer.
Why: with last year's revenue as the only question, a new restaurant entered zero and got no tax at all (review 003, point 20). -/
theorem new_restaurant :
    (yearPlan.run (restaurantInputs [("opened", 1), ("first45Days", 6000000), ("first45DaysFood", 6000000)]) []).map (fun o => ["foodHomeless", "foodHomelessStart", "foodHomelessLater"].map (yearPlan.get o)) = some [0, 60000, 440000] ∧
    (yearPlan.run (restaurantInputs [("opened", 1), ("first45Days", 4500000), ("first45DaysFood", 4500000)]) []).map (fun o => ["foodHomeless", "foodHomelessStart", "foodHomelessLater"].map (yearPlan.get o)) = some [0, 45000, 0] ∧
    (yearPlan.run (restaurantInputs [("opened", 0), ("revenueLastYear", 40000001)]) []).map (fun o => yearPlan.get o "foodHomeless") = some 500000 ∧
    yearPlan.run (restaurantInputs [("opened", 2)]) [] = none := by decide +kernel

/-- **Florida first, then federal: the order of a corporation's income taxes.**
Law: IRC 164(a)(3) (state income tax is deductible); s. 220.13(1)(a)1., Fla. Stat. (added back for Florida's own tax).
Says: for a C corporation, whatever its other inputs, the plan's Florida tax is computed on the profit before income taxes; the plan's federal tax is the nearest cent to 21% of the profit less that same Florida tax (zero for
a loss); and the line "Federal taxable income" shows exactly this difference.
Why: `corporate_order` proves this for the rules. This theorem says that the plan passes them the same profit and the same fraction, so that the lines on the screen belong together. -/
theorem corporation_order (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) (hc : isCorporation out) :
    yearPlan.get out "floridaCorporate" = Florida.corporateTax.run [yearPlan.get out "profit", yearPlan.get out "fraction", 0, 0, 0] ∧
    Nearest (yearPlan.get out "federalCorporate") (max 0 (yearPlan.get out "profit" - yearPlan.get out "floridaCorporate") * 21000) 100000 ∧
    yearPlan.get out "federalTaxable" = yearPlan.get out "profit" - yearPlan.get out "floridaCorporate" := by
  have a := year_value h "floridaCorporate" (by decide +kernel)
  have b := year_value h "federalCorporate" (by decide +kernel)
  have c := year_value h "federalTaxable" (by decide +kernel)
  rw [show (yearPlan.stepOf "floridaCorporate").value out = if (decide (yearPlan.get out "entity" = 2) && true) = true then
    Florida.corporateTax.run [yearPlan.get out "profit", yearPlan.get out "fraction", 0, 0, 0] else 0 by kernel_rfl] at a
  rw [show (yearPlan.stepOf "federalCorporate").value out = if (decide (yearPlan.get out "entity" = 2) && true) = true then
    Composite.corporateFederal.run [yearPlan.get out "profit", yearPlan.get out "fraction"] else 0 by kernel_rfl] at b
  rw [show (yearPlan.stepOf "federalTaxable").value out = if (decide (yearPlan.get out "entity" = 2) && true) = true then
    yearPlan.get out "profit" - yearPlan.get out "floridaCorporate" else 0 by kernel_rfl] at c
  unfold isCorporation at hc
  simp only [hc, decide_true, Bool.and_true, ite_true] at a b c
  exact ⟨a, by rw [a, b]; exact (Composite.corporate_order _ _).1, c⟩

/-- **No business owes both kinds of income tax.**
Law: IRC 11(a) (tax on corporations), 1363(a) (an S corporation is not subject to it), 1 (individuals).
Says: in every answer for a C corporation the owner's three lines (income tax, self-employment tax, Additional Medicare Tax) are zero, and in every other answer both corporate income taxes are zero.
Why: the choice of the tax by legal form was an `if` in Go. -/
theorem one_kind_of_income_tax (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) :
    (yearPlan.get out "entity" = 2 → yearPlan.get out "ownIncomeTax" = 0 ∧ yearPlan.get out "ownSelfEmployment" = 0 ∧ yearPlan.get out "ownAdditionalMedicare" = 0) ∧
    (yearPlan.get out "entity" ≠ 2 → yearPlan.get out "floridaCorporate" = 0 ∧ yearPlan.get out "federalCorporate" = 0) := by
  have zero : ∀ s : Step, s.applies out = false → s.value out = 0 := fun s k => by unfold Step.value; rw [k]; rfl
  refine ⟨fun e => ⟨?_, ?_, ?_⟩, fun e => ⟨?_, ?_⟩⟩
  · rw [year_value h "ownIncomeTax" (by decide +kernel)]; refine zero _ ?_
    rw [show (yearPlan.stepOf "ownIncomeTax").applies out = (decide (yearPlan.get out "entity" ≤ 1) && true) by kernel_rfl, e]; rfl
  · rw [year_value h "ownSelfEmployment" (by decide +kernel)]; refine zero _ ?_
    rw [show (yearPlan.stepOf "ownSelfEmployment").applies out = (decide (yearPlan.get out "entity" = 0) && true) by kernel_rfl, e]; rfl
  · rw [year_value h "ownAdditionalMedicare" (by decide +kernel)]; refine zero _ ?_
    rw [show (yearPlan.stepOf "ownAdditionalMedicare").applies out = (decide (yearPlan.get out "entity" ≤ 1) && true) by kernel_rfl, e]; rfl
  · rw [year_value h "floridaCorporate" (by decide +kernel)]; refine zero _ ?_
    rw [show (yearPlan.stepOf "floridaCorporate").applies out = (decide (yearPlan.get out "entity" = 2) && true) by kernel_rfl, decide_eq_false e]; rfl
  · rw [year_value h "federalCorporate" (by decide +kernel)]; refine zero _ ?_
    rw [show (yearPlan.stepOf "federalCorporate").applies out = (decide (yearPlan.get out "entity" = 2) && true) by kernel_rfl, decide_eq_false e]; rfl

/-- **Profit before income taxes: every deductible tax comes off once, and only the deductible ones.**
Law: IRC 162(a), 164(a) (wages, payroll taxes and property taxes are deductible); IRC 4980H(c)(7) (the health coverage payment is not).
Says: in every answer, the profit is revenue less expenses, less wages, less the employer's four payroll taxes, less the eight property tax lines. Sales taxes collected and the payment for not offering health coverage do
not enter.
Why: the amounts taken off are the lines shown, so a tax cannot be shown and forgotten, or taken off twice. -/
theorem profit_takes_each_tax_once (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) :
    let get := yearPlan.get out
    get "profit" = get "revenue" - get "expenses" - get "totalWages" -
        (get "yearEmployerSocialSecurity" + get "yearEmployerMedicare" + get "yearFuta" + get "yearReemployment") -
        (get "landSchools" + get "landCounty" + get "landCity" + get "landRegional" + get "equipmentSchools" + get "equipmentCounty" + get "equipmentCity" + get "equipmentRegional") := by
  intro get
  have a := year_value h "profit" (by decide +kernel)
  have b := year_value h "employerTax" (by decide +kernel)
  have c := year_value h "propertyTax" (by decide +kernel)
  rw [show (yearPlan.stepOf "profit").value out = get "revenue" - get "expenses" - get "totalWages" - get "employerTax" - get "propertyTax" by kernel_rfl] at a
  rw [show (yearPlan.stepOf "employerTax").value out = get "yearEmployerSocialSecurity" + get "yearEmployerMedicare" + get "yearFuta" + get "yearReemployment" by kernel_rfl] at b
  rw [show (yearPlan.stepOf "propertyTax").value out = get "landSchools" + get "landCounty" + get "landCity" + get "landRegional" + get "equipmentSchools" + get "equipmentCounty" + get "equipmentCity" + get "equipmentRegional" by kernel_rfl] at c
  show yearPlan.get out "profit" = _
  rw [a]; show _ - yearPlan.get out "employerTax" - yearPlan.get out "propertyTax" = _
  rw [b, c]

/-! ## Estimated income tax -/

/-- **The four estimated payments of a corporation are based on last year, and no result of this year makes one of them short.**
Law: IRC 6655(d)(1)(B)(ii), (d)(2) and (g)(2); ss. 220.33(1) and 220.34(2)(d), Fla. Stat.
Says: for every accepted input, each federal payment is at least a quarter of the smaller of last year's tax p and this year's tax c, for every c; the Florida payments up to date n reach n quarters of the smaller of 90% of this
year's tax t and the tax on last year's income at this year's rate, for every t, and add up to the latter. The plan refuses a corporation without a full year and its returns before this one, one whose last return showed no
tax, and one with $1,000,000 or more of income in one of the last three years.
Why: the choice of the year was made in ordinary code. Here it is a theorem about all possible outcomes, which this year's profit so far does not satisfy. A test may miss the wrong year; this statement would be false.
Limits: a large corporation needs an estimate of this year's tax (`corpInstallment_sum`). -/
theorem estimates_safe (p x f w g : Int) (out : Env) (h : estimatePlan.run [p, x, f, w, g] [] = some out) (c t : Int) :
    (w = 1 ∧ 0 < p ∧ g < 100000000) ∧
    (∀ k ∈ ["federal1", "federal2", "federal3", "federal4"], min c p ≤ 4 * estimatePlan.get out k ∧ 4 * estimatePlan.get out k < p + 4) ∧
    (let y := Florida.corporateTax.run [x, f, 0, 0, 0]; let paid := fun n => floridaPaid y n
      (∀ n ≤ 4, 10 * y ≤ 9 * t → n * (10 * y) ≤ 40 * paid n) ∧ (0 ≤ y → ∀ n ≤ 4, 9 * t ≤ 10 * y → n * (9 * t) ≤ 40 * paid n) ∧
      estimatePlan.get out "florida1" = paid 1 ∧ estimatePlan.get out "florida1" + estimatePlan.get out "florida2" = paid 2 ∧
      estimatePlan.get out "florida1" + estimatePlan.get out "florida2" + estimatePlan.get out "florida3" = paid 3 ∧ estimatePlan.get out "floridaTotal" = y) := by
  have e := run_vals _ _ _ h
  have hp : estimatePlan ∈ Plans := by simp [Plans]
  have g1 := guard_of estimatePlan hp h "lastYearCheck" (by decide +kernel)
  have g2 := guard_of estimatePlan hp h "taxShown" (by decide +kernel)
  have g3 := guard_of estimatePlan hp h "notLarge" (by decide +kernel)
  have a1 : decide (1 ≤ w ∧ w ≤ 1) = true := by rw [e] at g1; refine Eq.trans ?_ g1; kernel_rfl
  have a2 : decide (1 ≤ p ∧ p ≤ maxAmt) = true := by rw [e] at g2; refine Eq.trans ?_ g2; kernel_rfl
  have a3 : decide (0 ≤ g ∧ g ≤ 99999999) = true := by rw [e] at g3; refine Eq.trans ?_ g3; kernel_rfl
  simp only [decide_eq_true_eq] at a1 a2 a3
  have fed : ∀ k ∈ ["federal1", "federal2", "federal3", "federal4"], estimatePlan.get out k = safeInstallment.run [p] := by
    intro k hk
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hk
    rcases hk with rfl | rfl | rfl | rfl <;> rw [e] <;> kernel_rfl
  have enough := safeInstallment_enough p c 0 1 (by omega) (by decide)
  refine ⟨⟨by omega, by omega, by omega⟩, fun k hk => by rw [fed k hk]; exact ⟨enough.1, enough.2.1⟩, ?_⟩
  have f1 : estimatePlan.get out "florida1" = floridaSafeInstallment.run [Florida.corporateTax.run [x, f, 0, 0, 0], 1] := by rw [e]; kernel_rfl
  have f2 : estimatePlan.get out "florida2" = floridaSafeInstallment.run [Florida.corporateTax.run [x, f, 0, 0, 0], 2] := by rw [e]; kernel_rfl
  have f3 : estimatePlan.get out "florida3" = floridaSafeInstallment.run [Florida.corporateTax.run [x, f, 0, 0, 0], 3] := by rw [e]; kernel_rfl
  have ft : estimatePlan.get out "floridaTotal" = floridaSafeInstallment.run [Florida.corporateTax.run [x, f, 0, 0, 0], 1] + floridaSafeInstallment.run [Florida.corporateTax.run [x, f, 0, 0, 0], 2] +
      floridaSafeInstallment.run [Florida.corporateTax.run [x, f, 0, 0, 0], 3] + floridaSafeInstallment.run [Florida.corporateTax.run [x, f, 0, 0, 0], 4] := by rw [e]; kernel_rfl
  rw [f1, f2, f3, ft]
  generalize Florida.corporateTax.run [x, f, 0, 0, 0] = y
  have z : ∀ n ≤ 4, _ := fun n hn => floridaSafe_enough y t n hn
  have total := (z 0 (by decide)).2.2.2
  have u : floridaPaid y 4 = 0 + floridaSafeInstallment.run [y, 1] + floridaSafeInstallment.run [y, 2] + floridaSafeInstallment.run [y, 3] + floridaSafeInstallment.run [y, 4] := rfl
  have u1 : floridaPaid y 1 = 0 + floridaSafeInstallment.run [y, 1] := rfl
  have u2 : floridaPaid y 2 = 0 + floridaSafeInstallment.run [y, 1] + floridaSafeInstallment.run [y, 2] := rfl
  have u3 : floridaPaid y 3 = 0 + floridaSafeInstallment.run [y, 1] + floridaSafeInstallment.run [y, 2] + floridaSafeInstallment.run [y, 3] := rfl
  show (∀ n ≤ 4, _ → n * (10 * y) ≤ 40 * floridaPaid y n) ∧ (_ → ∀ n ≤ 4, _ → n * (9 * t) ≤ 40 * floridaPaid y n) ∧ _ = floridaPaid y 1 ∧ _ = floridaPaid y 2 ∧ _ = floridaPaid y 3 ∧ _ = y
  refine ⟨fun n hn => (z n hn).2.1, fun hy n hn => (z n hn).2.2.1 hy, by omega, by omega, by omega, by omega⟩

/-- **A corporation with $298,000 of income last year pays $14,928.90 to the IRS and $3,410.00 to Florida each time.**
Law: as above; IRC 11(b) (21%), ss. 220.11(2) and 220.14, Fla. Stat. (5.5% above $50,000).
Says: Florida's tax on last year is 5.5% of $248,000, which is $13,640.00; the federal tax is 21% of $284,360, which is $59,715.60. The eight payments are quarters of these. With $1,000,000 of income in one of the last three years, or
without tax last year, the plan refuses.
Why: worked by hand. This is the invented company of the demo. -/
theorem estimates_example :
    (estimatePlan.run [5971560, 29800000, 1000000, 1, 29800000] []).map (fun o => ["federal1", "federal4", "federalTotal", "florida1", "florida4", "floridaTotal"].map (estimatePlan.get o)) =
      some [1492890, 1492890, 5971560, 341000, 341000, 1364000] ∧
    estimatePlan.run [5971560, 29800000, 1000000, 1, 100000000] [] = none ∧ estimatePlan.run [0, 29800000, 1000000, 1, 29800000] [] = none ∧ estimatePlan.run [5971560, 29800000, 1000000, 0, 29800000] [] = none := by decide +kernel

end TaxKernel.Business
