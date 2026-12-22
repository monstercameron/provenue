import TaxKernel.Tables
import TaxKernel.Florida.Sales
/-!
# Florida sales tax: use tax, cash rounding, special rates, receipts with tax included, and small fees

Law: ch. 212, Fla. Stat. (use tax s. 212.05(1)(b) and 212.06(7); electricity s. 212.05(1)(e)1.c. and 203.01(1)(b)4.; machines s. 212.05(1)(h); mobile homes s. 212.05(1)(n); boats
s. 212.05(5); warranties s. 212.0506; remote sellers s. 212.0596; car surcharge s. 212.0606; late penalty and cash rounding s. 212.12), Rules 12A-15.010 to 12A-15.012 and 12A-16.002, F.A.C.
(divisors and surcharge), s. 403.718 and 403.7185 (tires, batteries), s. 376.70 (dry cleaning), s. 365.172 (prepaid wireless), and Rule 12C-2.005 with TIP 26C02-01 (leases of government land).
The ordinary sales tax, the surtax limit and the statutory rounding theorem are in `Sales.lean` and are reused here.
-/
namespace TaxKernel.Florida
open TaxKernel

def stat26 (s : String) : String := s ++ ", Fla. Stat. (2026)"

/-- The surtax rate input used by every rule in this file. -/
def surtaxInput : Input := ⟨"surtaxRate", "rate", 0, 2500, "County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%)"⟩

/-! ## Services, rentals, admissions: the whole amount bears surtax -/

def useRate : Param := ⟨"flUseTaxRate", 6000, "rate", "6 percent", stat26 "s. 212.05(1)(b)", ch212, "At the rate of 6 percent of the cost price of each item"⟩
def warrantyRate : Param := ⟨"flServiceWarrantyRate", 6000, "rate", "6 percent", stat26 "s. 212.0506(2)", ch212,
  "6 percent on the total consideration received or to be received by any person for issuing and delivering any service warranty"⟩
def servicesRate : Param := ⟨"flTaxableServicesRate", 6000, "rate", "6 percent", stat26 "s. 212.05(1)(i)", ch212, "At the rate of 6 percent on charges for all:"⟩
def transientRate : Param := ⟨"flTransientRentalRate", 6000, "rate", "6 percent", stat26 "s. 212.03(1)(a)", ch212,
  "a tax is hereby levied in an amount equal to 6 percent of and on the total rental charged for such living quarters"⟩
def parkingRate : Param := ⟨"flParkingRate", 6000, "rate", "6 percent", stat26 "s. 212.03(6)(a)", ch212,
  "For the exercise of this privilege, a tax is hereby levied at the rate of 6 percent on the total rental charged."⟩
def admissionsRate : Param := ⟨"flAdmissionsRate", 6000, "rate", "6 percent", stat26 "s. 212.04(1)(b)", ch212, "a tax is levied at the rate of 6 percent of sales price"⟩

def serviceFirst : Item := ⟨"Service warranty", warrantyRate, []⟩
def serviceRest : List Item := [⟨"Security, detective, commercial cleaning or pest control service", servicesRate, []⟩, ⟨"Lodging for six months or less", transientRate, []⟩,
  ⟨"Parking, boat dock or aircraft tie-down", parkingRate, []⟩, ⟨"Admission or club dues", admissionsRate, []⟩]
/-- Labels go into a comma-separated list, so they must not contain commas themselves. -/
def plainLabels (l : List Item) : List String := l.map fun i => i.label.replace "," " /"

def serviceTax : Rule :=
  { fn := "FloridaServiceAndRentalTax", title := "Sales tax on services, lodging, parking and admissions", jur := "florida", cat := "sales"
    records := ["fl-sales-service-warranties", "fl-sales-taxable-services", "fl-sales-transient-rentals", "fl-sales-parking-docking", "fl-sales-admissions"]
    cite := "ss. 212.03(1)(a), 212.03(6)(a), 212.04(1)(b), 212.05(1)(i), 212.0506(2), Fla. Stat. (2026); Rule 12A-15.004(2)(a), F.A.C."
    doc := "state sales tax and county surtax on a taxable service, service warranty, short-term lodging, parking or docking charge, or admission. The $5,000 surtax limit does not apply. Local room taxes are separate."
    inputs := [amt "charge" "Taxable charge", surtaxInput, choice "kind" "What is being sold" (plainLabels (serviceFirst :: serviceRest))]
    body := .letE "stateRate" (pickE (v 2) 0 serviceFirst serviceRest) <| halfUp.app [v 0 * (v 3 + v 1), rateScale] }

theorem serviceTax_eval (p r k : Int) : serviceTax.run [p, r, k] = halfUp.run [p * (pickV k 0 serviceFirst serviceRest + r), 100000] := by
  have h := eval_pick [p, r, k] (v 2) serviceRest 0 serviceFirst
  show halfUp.run [p * (eval [p, r, k] (pickE (v 2) 0 serviceFirst serviceRest) + r), 100000] = _
  rw [h]; rfl

/-- **Six different sections of the statute charge the same 6%, so one rule serves all of them.**
Law: ss. 212.03(1)(a), 212.03(6)(a), 212.04(1)(b), 212.05(1)(b), 212.05(1)(i), 212.0506(2): "6 percent" in each.
Says: for each of the five kinds of charge, the tax equals the ordinary sales tax with no $5,000 limit; and the use tax rate equals the sales tax rate.
Why: each rate is cited on its own, so if the Legislature changes one of them (as it did for commercial rent) this theorem stops checking and shows which business is affected.
Limits: whether a service is one of the taxable ones is decided before calling the rule. -/
theorem serviceTax_is_salesTax (p r k : Int) : serviceTax.run [p, r, k] = salesTax.run [p, r, 0] ∧ useRate.value = salesRate.value := by
  refine ⟨?_, rfl⟩
  have h : pickV k 0 serviceFirst serviceRest = 6000 := by
    have := pickV_bounds (lo := 6000) (hi := 6000) serviceRest k 0 serviceFirst (by decide +kernel); omega
  rw [serviceTax_eval, h, salesTax_eval, ite_eq_right (by decide), Int.mul_add]

/-- **Services: 6% plus the surtax on every dollar.**
Law: Rule 12A-15.004(2)(a): the surtax applies "without limitation" to services, warranties, transient accommodations, parking, docking and admissions.
Says: the tax is the nearest cent to charge times (6% + surtax rate). The official example, a security service of $8,000 a month, bears surtax on all $8,000: in Miami-Dade $560.00, not the $530.00
that a $5,000 limit would give.
Why: billing systems often apply the $5,000 limit to every invoice line. On an $8,000 service that loses $30 a month, which the seller then owes. -/
theorem serviceTax_correct (p r k : Int) : Nearest (serviceTax.run [p, r, k]) (p * (6000 + r)) 100000 ∧
    serviceTax.run [800000, 1000, 1] = 56000 ∧ salesTax.run [800000, 1000, 1] = 53000 := by
  refine ⟨?_, by decide +kernel, by decide +kernel⟩
  rw [(serviceTax_is_salesTax p r k).1, salesTax_eval, ite_eq_right (by decide), ← Int.mul_add]
  exact halfUp_nearest _ _ (by decide)

/-! ## Use tax -/

def useTax : Rule :=
  { fn := "FloridaUseTax", title := "Florida use tax", jur := "florida", cat := "sales"
    records := ["fl-use-tax-general"], cite := "ss. 212.05(1)(b), 212.06(7), 212.12(10), Fla. Stat. (2026)"
    doc := "use tax a business owes on a purchase on which no Florida tax was charged: the tax a Florida sale would have borne, less like tax lawfully paid to another state, never below zero."
    inputs := [amt "cost" "Cost price of the item", surtaxInput,
      ⟨"singleItem", "flag", 0, 1, "1 if this is a single item of tangible personal property, or items normally sold in bulk or as one working unit, so the surtax stops at $5,000; 0 for services"⟩,
      amt "paidElsewhere" "Like tax lawfully imposed by and paid to another state, a territory or the District of Columbia"]
    body := .max 0 (salesTax.app [v 0, v 1, v 2] - v 3) }

/-- **Use tax tops up the tax paid elsewhere to the Florida amount, and never refunds.**
Law: s. 212.06(7): the dealer pays "an amount sufficient to make the tax paid in the other state ... and in this state equal to the amount imposed by this chapter"; no tax if the other tax is "equal to or
greater".
Says: tax paid elsewhere plus Florida use tax equals the larger of the two taxes. With nothing paid elsewhere, use tax equals sales tax.
Why: crediting the rate instead of the amount, or refunding the excess of a higher-taxed state, are the two usual errors. Buying from an out-of-state seller never costs less tax than buying at home.
Limits: the credit is set against state tax and surtax together, because both are "imposed by this chapter". No official example confirms this for the surtax part. -/
theorem useTax_tops_up (p r s c : Int) (hp : 0 ≤ p) (hr : 0 ≤ r) :
    c + useTax.run [p, r, s, c] = max c (salesTax.run [p, r, s]) ∧ useTax.run [p, r, s, 0] = salesTax.run [p, r, s] ∧ 0 ≤ useTax.run [p, r, s, c] := by
  have e (c : Int) : useTax.run [p, r, s, c] = max 0 (salesTax.run [p, r, s] - c) := rfl
  have h0 : 0 ≤ salesTax.run [p, r, s] := by
    rw [salesTax_eval]
    have : 0 ≤ (if s = 1 then min p 500000 else p) * r := Int.mul_nonneg (by split <;> omega) hr
    show 0 ≤ (p * 6000 + (if s = 1 then min p 500000 else p) * r + 100000 / 2) / 100000
    omega
  rw [e, e]; omega

/-! ## Cash rounding -/

def nickel : Param := ⟨"flNickel", 5, "cents", "5 cents", stat26 "s. 212.12(10)(c)2.b.", ch212, "ends in 3 or 4 cents, it must be rounded up to 5 cents."⟩

def cashTotal : Rule :=
  { fn := "FloridaCashTotal", title := "Cash total rounded to the nickel", jur := "florida", cat := "sales"
    records := ["fl-sales-cash-rounding"], cite := "s. 212.12(10)(c), Fla. Stat. (2026)"
    doc := "the amount to collect in an in-person cash sale when the seller rounds to the nickel, as Florida allows since the penny is no longer made. The tax owed to the state does not change."
    inputs := [amt "total" "Price plus tax, before rounding"], body := halfUp.app [v 0, nickel] * nickel }

def cashChange : Rule :=
  { fn := "FloridaCashChange", title := "Cash change rounded to the nickel", jur := "florida", cat := "sales"
    records := ["fl-sales-cash-rounding"], cite := "s. 212.12(10)(c)5., Fla. Stat. (2026)"
    doc := "the change to hand back when the seller rounds the change, not the total, to the nickel."
    inputs := [amt "total" "Price plus tax, before rounding", amt "tendered" "Cash handed over by the customer, at least the total"]
    body := cashTotal.app [.max 0 (v 1 - v 0)] }

/-- The five cases of the statute, by last digit. -/
def nickelSpec (t : Int) : Int :=
  let d := t % 10
  if d = 1 ∨ d = 2 then t - d
  else if d = 3 ∨ d = 4 then t - d + 5
  else if d = 6 ∨ d = 7 then t - d + 5
  else if d = 8 ∨ d = 9 then t - d + 10
  else t

/-- **Nickel rounding follows the statute's table digit by digit, for every amount.**
Law: s. 212.12(10)(c)2.: "ends in 1 or 2 cents, it must be rounded down to zero"; "3 or 4 cents ... up to 5 cents"; "6 or 7 cents ... down to 5 cents"; "8 or 9 cents ... up to 10 cents"; "0 or 5 cents
are not rounded".
Says: the rule gives the statute's result for every amount, so in particular for all 100 endings of two digits (90 cents to $1.00 included); the result is a multiple of 5 and is never more than 2 cents away.
Why: the kernel rounds with one division. This shows that it is the same as the five printed cases, and bounds what a till can be out per sale. -/
theorem cashTotal_table (t : Int) :
    cashTotal.run [t] = nickelSpec t ∧ cashTotal.run [t] % 5 = 0 ∧ t - 2 ≤ cashTotal.run [t] ∧ cashTotal.run [t] ≤ t + 2 := by
  have e : cashTotal.run [t] = (t + 5 / 2) / 5 * 5 := rfl
  rw [e]; unfold nickelSpec; dsimp only
  refine ⟨?_, by omega, by omega, by omega⟩
  repeat' split
  all_goals omega

/-- **Rounding the change instead of the total comes to the same thing.**
Law: s. 212.12(10)(c)5.: rounding "may apply to the amount of the transaction or to the amount of change tendered to the purchaser".
Says: if the customer hands over an amount that is a multiple of 5 cents and covers the total, then what the seller keeps is the same under both methods.
Why: the statute offers two methods and says nothing about them agreeing. They do, so the choice is not a way to gain a cent.
Limits: false when the customer still pays with pennies; see `cashChange_pennies`. -/
theorem cashChange_agrees (t c : Int) (h5 : c % 5 = 0) (h : t ≤ c) : c - cashChange.run [t, c] = cashTotal.run [t] := by
  show c - (max 0 (c - t) + 5 / 2) / 5 * 5 = (t + 5 / 2) / 5 * 5
  omega

/-- **With pennies on the counter the two methods can differ by up to 4 cents.**
Law: same.
Says: for a total of $10.53, a customer who hands over $10.56 pays $10.51 if the change is rounded (3 cents become 5) but $10.55 if the total is rounded.
Why: a counterexample to the general form of the previous theorem. A till should round the total whenever it accepts pennies. The gap is
4 cents here, and the theorem also shows that it is never more. -/
theorem cashChange_pennies (t c : Int) (h : t ≤ c) : (1056 - cashChange.run [1053, 1056] = 1051 ∧ cashTotal.run [1053] = 1055) ∧
    c - cashChange.run [t, c] - 4 ≤ cashTotal.run [t] ∧ cashTotal.run [t] ≤ c - cashChange.run [t, c] + 4 := by
  refine ⟨by decide +kernel, ?_⟩
  show c - (max 0 (c - t) + 5 / 2) / 5 * 5 - 4 ≤ (t + 5 / 2) / 5 * 5 ∧ (t + 5 / 2) / 5 * 5 ≤ c - (max 0 (c - t) + 5 / 2) / 5 * 5 + 4
  omega

/-- **Rounding favours neither side over the ten possible last digits.**
Law: same table.
Says: summed over ten totals that differ only in the last digit, the gains and losses cancel exactly.
Why: a seller that rounds every sale should expect its cash to agree with its books on average, if last digits are evenly spread. The tax return uses the unrounded tax in any case.
Limits: real prices are not evenly spread (prices ending in 99 cents are common). -/
theorem cashTotal_fair (t : Int) :
    ((List.range 10).map fun (i : Nat) => cashTotal.run [t * 10 + i] - (t * 10 + i)).sum = 0 := by
  have e (x : Int) : cashTotal.run [x] = (x + 5 / 2) / 5 * 5 := rfl
  simp only [e, List.range, List.range.loop, List.map, List.sum_cons, List.sum_nil]
  omega

/-- **Both official examples of cash rounding.**
Law: TIP 26A01-03, Examples 1 and 2.
Says: $9.84 at 7% gives tax $0.69, total $10.53, cash $10.55; $7.55 at 7.5% gives tax $0.57, total $8.12, cash $8.10.
Why: checks tax and rounding together against numbers printed by the Department of Revenue. -/
theorem cash_official : salesTax.run [984, 1000, 1] = 69 ∧ cashTotal.run [984 + 69] = 1055 ∧
    salesTax.run [755, 1500, 1] = 57 ∧ cashTotal.run [755 + 57] = 810 := by decide +kernel

/-! ## Late penalties -/

def latePenaltyRate : Param := ⟨"flSalesLatePenaltyRate", 10000, "rate", "10 percent", stat26 "s. 212.12(2)(a)", ch212,
  "in the amount of 10 percent of either the tax or fee shown on the return that is not timely filed or any tax or fee not paid timely"⟩
def latePenaltyLeast : Param := ⟨"flSalesLatePenaltyMinimum", 5000, "cents", "$50", stat26 "s. 212.12(2)(a)", ch212,
  "The penalty may not be less than $50 for failure to timely file a tax return required by s. 212.11(1)"⟩
def hiddenRate : Param := ⟨"flSalesUndisclosedPenaltyRate", 10000, "rate", "10 percent", stat26 "s. 212.12(2)(b)", ch212,
  "with an additional 10 percent of any such unpaid tax or fee for each additional 30 days, or fraction thereof, while the failure continues"⟩
def hiddenCeiling : Param := ⟨"flSalesUndisclosedPenaltyCeiling", 50000, "rate", "50 percent", stat26 "s. 212.12(2)(b)", ch212,
  "not to exceed a total penalty of 50 percent, in the aggregate, of any unpaid tax or fee"⟩

def salesLate : AtLeast :=
  { fn := "FloridaSalesTaxLatePenalty", title := "Sales tax: penalty for a late return or payment", jur := "florida", cat := "penalty"
    records := ["fl-sales-late-penalty"], cite := stat26 "s. 212.12(2)(a)"
    doc := "the single penalty for filing or paying a sales tax return late when the return shows the tax: 10% of the tax, at least $50, even if no tax is due. Interest is separate."
    input := amt "tax" "Tax shown on the late return, or paid late", rate := latePenaltyRate, least := latePenaltyLeast }
-- History selects the mandatory settlement questions under s. 213.21(10).
def lateSalesPenalty : Rule :=
  { salesLate.rule with inputs := salesLate.rule.inputs ++ [
      choice "history" "Sales and tourist tax returns in the preceding 12 months. Count late payments and late, incomplete or inaccurate returns."
        ["Monthly or quarterly with none", "Monthly with one", "Monthly with two or more", "Quarterly with one or more", "Other filing frequency"]] }

def salesHidden : Late :=
  { fn := "FloridaUndisclosedSalesTaxPenalty", title := "Sales tax: penalty for tax not disclosed on the return", jur := "florida"
    records := ["fl-sales-late-penalty"], cite := stat26 "s. 212.12(2)(b)"
    doc := "the penalty on sales tax that was left off the return: 10% for each 30 days or part of 30 days, at most 50%. Interest is separate."
    period := ⟨"periods", "count", 0, 1200, "Number of 30-day periods late, counting a started period as a whole one"⟩, rate := hiddenRate, ceiling := hiddenCeiling }

/-- **A late sales tax return costs $50 or 10%, whichever is more; the $50 governs up to $500.04 of tax.**
Law: s. 212.12(2)(a): "10 percent"; "may not be less than $50"; "only one penalty".
Says: the penalty is the larger of $50 and the nearest cent to 10% of the tax, and it is exactly $50 when the tax is $500.04 or less.
Why: the minimum can apply even when a late return shows no tax.
Limits: after excluding mandatory settlements under s. 213.21(10) and any other reduction.
Covers: FloridaSalesTaxLatePenalty -/
theorem salesLate_edge (x history : Int) : (∃ t, Nearest t (x * 10000) 100000 ∧ lateSalesPenalty.run [x, history] = max 5000 t) ∧
    (lateSalesPenalty.run [x, history] = 5000 ↔ x ≤ 50004) ∧ lateSalesPenalty.run [0, history] = 5000 := by
  obtain ⟨t, h1, h2, _⟩ := salesLate.correct x
  refine ⟨⟨t, h1, h2⟩, ?_, rfl⟩
  show max 5000 ((x * 10000 + 100000 / 2) / 100000) = 5000 ↔ _
  omega

/-- **Hiding tax costs up to five times as much as paying it late.**
Law: s. 212.12(2)(a) and (b).
Says: for undisclosed tax the penalty reaches its 50% ceiling in the fifth 30-day period and stays there; for tax of $500 or more shown on a return it stays at 10% however late it is.
Why: the two paragraphs are often merged. The month count matters only for tax that the return did not show. -/
theorem salesHidden_edge (x n history : Int) (hx : 0 ≤ x) (hn : 5 ≤ n) :
    Nearest (salesHidden.rule.run [x, n]) (x * 50000) 100000 ∧ salesHidden.rule.run [x, 1] ≤ lateSalesPenalty.run [x, history] ∧ salesHidden.rule.run [x, 1] ≤ salesHidden.rule.run [x, n] := by
  have e (n : Int) : salesHidden.rule.run [x, n] = (x * min (n * 10000) 50000 + 100000 / 2) / 100000 := rfl
  have h1 : min (n * 10000) 50000 = (50000 : Int) := by omega
  have h2 : min (1 * 10000) 50000 = (10000 : Int) := by decide
  have f : lateSalesPenalty.run [x, history] = max 5000 ((x * 10000 + 100000 / 2) / 100000) := rfl
  refine ⟨?_, ?_, ?_⟩
  · rw [e, h1]; exact halfUp_nearest (x * 50000) 100000 (by decide)
  · rw [e, h2, f]; omega
  · rw [e, e, h1, h2]; omega

/-! ## Tax included in receipts: published divisors by county surtax rate -/

/-- Tax inside receipts that include it, with a divisor chosen by the county surtax rate. The one-rate version is `Included` in `Tables.lean`. -/
structure IncludedBy where
  fn : String
  title : String
  records : List String
  cite : String
  doc : String
  receipts : String
  items : List Item

def headItem : List Item → Item
  | [] => ⟨"", rateScale, []⟩
  | i :: _ => i

/-- Column headings of the Department of Revenue's tables: surtax rate as printed, and as part of a Go name. -/
def surtaxRows : List (String × String) :=
  [("No surtax", "0"), ("1/4%", "025"), ("1/2%", "050"), ("3/4%", "075"), ("1%", "100"), ("1 1/4%", "125"), ("1 1/2%", "150"), ("1 3/4%", "175"), ("2%", "200")]
def surtaxChoice : Input := choice "surtax" "County surtax rate (Miami-Dade: 1%)" (surtaxRows.map (·.1))
/-- One cited constant per row of a published table: value, printed form, quoted row. -/
def surtaxTable (name cite source : String) (rows : List (Int × String × String)) : List Item :=
  (surtaxRows.zip rows).map fun ((label, key), value, shown, quote) => ⟨label, ⟨name ++ key, value, "rate", shown, cite, source, quote⟩, []⟩

def IncludedBy.rule (f : IncludedBy) : Rule :=
  { fn := f.fn, title := f.title, jur := "florida", cat := "sales", records := f.records, cite := f.cite, doc := f.doc
    inputs := [amt "receipts" f.receipts, surtaxChoice]
    body := .letE "divisor" (pickE (v 1) 0 (headItem f.items) f.items.tail) <| v 0 - .min (v 0) (halfUp.app [v 0 * rateScale, v 2]) }

theorem IncludedBy.eval (f : IncludedBy) (x s : Int) :
    f.rule.run [x, s] = x - min x (halfUp.run [x * 100000, pickV s 0 (headItem f.items) f.items.tail]) := by
  have h := eval_pick [x, s] (v 1) f.items.tail 0 (headItem f.items)
  show x - min x (halfUp.run [x * 100000, TaxKernel.eval [x, s] (pickE (v 1) 0 (headItem f.items) f.items.tail)]) = _
  rw [h]; rfl

theorem included_le (x d : Int) (hx : 0 ≤ x) (hd : 100000 ≤ d) : halfUp.run [x * 100000, d] ≤ x := by
  have h2 := halfUp_mono (d := d) (by omega) (Int.mul_le_mul_of_nonneg_left hd hx)
  have h3 : halfUp.run [x * d, d] = x := by
    show (x * d + d / 2) / d = x
    rw [Int.add_comm, Int.add_mul_ediv_right _ _ (by omega : d ≠ 0), Int.ediv_eq_zero_of_lt (by omega) (by omega), Int.zero_add]
  omega

/-- **Receipts that include tax: taxable sales plus tax equals the receipts, exactly.**
Law: Rules 12A-15.010(1)(a), 12A-15.011(1)(a), 12A-15.011(2)(a), 12A-15.012(2)(b) and (3)(b): "Divide the total gross receipts by the divisors"; "Subtract taxable sales from the total gross receipts".
Says: for every row n of the table, receipts minus tax is the nearest cent to receipts ÷ divisor n. So taxable sales and tax always add up to the cash counted. Tax is never negative, never more than
the receipts, and never falls when receipts grow.
Why: conservation. Computing the tax as its own rounded percentage can leave the return a cent away from the till.
Limits: one rounding per return. The rules do not say how to round; the official examples round taxable sales to the nearest cent. -/
theorem IncludedBy.correct (f : IncludedBy) (hd : ∀ i ∈ headItem f.items :: f.items.tail, 100000 ≤ i.value) (x y : Int) (hx : 0 ≤ x) (hy : x ≤ y) (n : Nat)
    (h : n < (headItem f.items :: f.items.tail).length) :
    Nearest (x - f.rule.run [x, n]) (x * 100000) ((headItem f.items :: f.items.tail)[n]).value ∧
    0 ≤ f.rule.run [x, n] ∧ f.rule.run [x, n] ≤ x ∧ f.rule.run [x, n] ≤ f.rule.run [y, n] := by
  have hg := pickV_get f.items.tail 0 (headItem f.items) n h
  rw [Int.zero_add] at hg
  have hv := hd _ (List.getElem_mem h)
  rw [IncludedBy.eval, IncludedBy.eval, hg]
  generalize ((headItem f.items :: f.items.tail)[n]).value = d at hv
  have h1 := included_le x d hx hv
  have h2 := included_le y d (by omega) hv
  have h0 : 0 ≤ halfUp.run [x * 100000, d] := by
    show 0 ≤ (x * 100000 + d / 2) / d
    exact Int.ediv_nonneg (by omega) (by omega)
  have h3 : halfUp.run [y * 100000, d] ≤ halfUp.run [x * 100000, d] + (y - x) := by
    have hm : (y - x) * 100000 ≤ (y - x) * d := Int.mul_le_mul_of_nonneg_left hv (by omega)
    have := halfUp_mono (d := d) (n := y * 100000) (m := x * 100000 + (y - x) * d) (by omega) (by omega)
    have e : halfUp.run [x * 100000 + (y - x) * d, d] = halfUp.run [x * 100000, d] + (y - x) := by
      show (x * 100000 + (y - x) * d + d / 2) / d = (x * 100000 + d / 2) / d + (y - x)
      rw [Int.add_right_comm, Int.add_mul_ediv_right _ _ (by omega : d ≠ 0)]
    omega
  refine ⟨?_, by omega, by omega, by omega⟩
  rw [show x - (x - min x (halfUp.run [x * 100000, d])) = halfUp.run [x * 100000, d] by omega]
  exact halfUp_nearest _ _ (by omega)

def amusementRate : Param := ⟨"flAmusementMachineRate", 4000, "rate", "4 percent", stat26 "s. 212.05(1)(h)1.", ch212,
  "A tax is imposed at the rate of 4 percent on the charges for the use of coin-operated amusement machines."⟩
def r010 : String := "florida/rules/12A-15.010.txt"
def r011 : String := "florida/rules/12A-15.011.txt"
def r012 : String := "florida/rules/12A-15.012.txt"

def amusementDivisors : List Item := surtaxTable "flAmusementDivisor" "Rule 12A-15.011(1)(b), F.A.C.; s. 212.05(1)(h)1., Fla. Stat. (2026)" r011
  [(104000, "1.040", "No Surtax 1.040"), (104250, "1.0425", "1/4% 1.0425"), (104500, "1.045", "1/2% 1.045"), (104750, "1.0475", "3/4% 1.0475"), (105000, "1.050", "1% 1.050"),
   (105250, "1.0525", "1 1/4% 1.0525"), (105500, "1.055", "1 1/2% 1.055"), (105750, "1.0575", "1 3/4% 1.0575"), (106000, "1.060", "2% 1.060")]
def vendingFoodDivisors : List Item := surtaxTable "flVendingFoodDivisor" "Rule 12A-15.011(2)(b), F.A.C., food and beverages" r011
  [(106450, "1.0645", "No Surtax 1.0645 1.0659"), (106655, "1.06655", "1/4% 1.06655 1.0683"), (106860, "1.0686", "1/2% 1.0686 1.0707"), (107060, "1.0706", "3/4% 1.0706 1.0727"),
   (107260, "1.0726", "1% 1.0726 1.0749"), (107465, "1.07465", "1 1/4% 1.07465 1.0770"), (107670, "1.0767", "1 1/2% 1.0767 1.0791"), (107880, "1.0788", "1 3/4% 1.0788 1.0812"),
   (108080, "1.0808", "2% 1.0808 1.0833")]
def vendingOtherDivisors : List Item := surtaxTable "flVendingOtherDivisor" "Rule 12A-15.011(2)(b), F.A.C., other items" r011
  [(106590, "1.0659", "No Surtax 1.0645 1.0659"), (106830, "1.0683", "1/4% 1.06655 1.0683"), (107070, "1.0707", "1/2% 1.0686 1.0707"), (107270, "1.0727", "3/4% 1.0706 1.0727"),
   (107490, "1.0749", "1% 1.0726 1.0749"), (107700, "1.0770", "1 1/4% 1.07465 1.0770"), (107910, "1.0791", "1 1/2% 1.0767 1.0791"), (108120, "1.0812", "1 3/4% 1.0788 1.0812"),
   (108330, "1.0833", "2% 1.0808 1.0833")]
def concessionDivisors : List Item := surtaxTable "flConcessionDivisor" "Rule 12A-15.010(1)(b), F.A.C." r010
  [(106590, "1.0659", "No Surtax 1.0659"), (106780, "1.0678", "1/4% 1.0678"), (106970, "1.0697", "1/2% 1.0697"), (107240, "1.0724", "3/4% 1.0724"), (107510, "1.0751", "1% 1.0751"),
   (107730, "1.0773", "1 1/4% 1.0773"), (107950, "1.0795", "1 1/2% 1.0795"), (108170, "1.0817", "1 3/4% 1.0817"), (108390, "1.0839", "2% 1.0839")]
def packageDivisors : List Item := surtaxTable "flPackageStoreDivisor" "Rule 12A-15.012(2)(b)1.a., F.A.C." r012
  [(106350, "1.0635", "No Surtax 1.0635"), (106560, "1.0656", "1/4% 1.0656"), (106770, "1.0677", "1/2% 1.0677"), (107035, "1.07035", "3/4% 1.07035"), (107300, "1.0730", "1% 1.0730"),
   (107530, "1.0753", "1 1/4% 1.0753"), (107760, "1.0776", "1 1/2% 1.0776"), (107990, "1.0799", "1 3/4% 1.0799"), (108220, "1.0822", "2% 1.0822")]
def mixedDivisors : List Item := surtaxTable "flMixedDrinksDivisor" "Rule 12A-15.012(3)(b)1.a., F.A.C." r012
  [(106590, "1.0659", "No Surtax 1.0659"), (106780, "1.0678", "1/4% 1.0678"), (106970, "1.0697", "1/2% 1.0697"), (107240, "1.0724", "3/4% 1.0724"), (107510, "1.0751", "1% 1.0751"),
   (107730, "1.0773", "1 1/4% 1.0773"), (107950, "1.0795", "1 1/2% 1.0795"), (108170, "1.0817", "1 3/4% 1.0817"), (108390, "1.0839", "2% 1.0839")]
def packageRates : List Item := surtaxTable "flPackageStoreRate" "Rule 12A-15.012(2)(a)1., F.A.C." r012
  [(6350, ".0635", "No Surtax .0635"), (6560, ".0656", "1/4% .0656"), (6770, ".0677", "1/2% .0677"), (7035, ".07035", "3/4% .07035"), (7300, ".0730", "1% .0730"),
   (7530, ".0753", "1 1/4% .0753"), (7760, ".0776", "1 1/2% .0776"), (7990, ".0799", "1 3/4% .0799"), (8220, ".0822", "2% .0822")]
def mixedRates : List Item := surtaxTable "flMixedDrinksRate" "Rule 12A-15.012(3)(a)1., F.A.C." r012
  [(6590, ".0659", "No Surtax .0659"), (6780, ".0678", "1/4% .0678"), (6970, ".0697", "1/2% .0697"), (7240, ".0724", "3/4% .0724"), (7510, ".0751", "1% .0751"),
   (7730, ".0773", "1 1/4% .0773"), (7950, ".0795", "1 1/2% .0795"), (8170, ".0817", "1 3/4% .0817"), (8390, ".0839", "2% .0839")]

def amusement : IncludedBy :=
  { fn := "FloridaAmusementMachineTax", title := "Tax in amusement machine receipts", records := ["fl-sales-amusement-machines"], cite := "s. 212.05(1)(h)1., Fla. Stat. (2026); Rule 12A-15.011(1), F.A.C."
    doc := "sales tax and surtax contained in the coin receipts of amusement machines (4% state rate): receipts less receipts divided by the published divisor."
    receipts := "Total coin receipts of the machines in the county for the period, before any rent or share for the owner of the place is taken off", items := amusementDivisors }
def vendingFood : IncludedBy :=
  { fn := "FloridaVendingFoodTax", title := "Tax in vending machine receipts, food and drink", records := ["fl-sales-vending-machines"], cite := "Rule 12A-15.011(2), F.A.C."
    doc := "sales tax and surtax contained in vending machine receipts from food and beverages: receipts less receipts divided by the published divisor."
    receipts := "Receipts from food and beverages, less receipts from exempt items such as bottled water", items := vendingFoodDivisors }
def vendingOther : IncludedBy :=
  { fn := "FloridaVendingOtherTax", title := "Tax in vending machine receipts, other goods", records := ["fl-sales-vending-machines"], cite := "Rule 12A-15.011(2), F.A.C."
    doc := "sales tax and surtax contained in vending machine receipts from goods other than food and beverages. Also required for a machine whose sales cannot be told apart by type."
    receipts := "Receipts from other goods, less receipts from exempt items", items := vendingOtherDivisors }
def concession : IncludedBy :=
  { fn := "FloridaConcessionStandTax", title := "Tax in concession stand receipts", records := ["fl-sales-concession-stands"], cite := "Rule 12A-15.010(1), F.A.C."
    doc := "sales tax and surtax contained in the receipts of a concession stand at an arena, theater, fair or similar place where tax cannot practically be stated on each sale."
    receipts := "Total gross receipts for the period, tax included", items := concessionDivisors }
def packageIncluded : IncludedBy :=
  { fn := "FloridaPackageStoreTaxIncluded", title := "Package store: tax included in the price", records := ["fl-sales-concession-stands"], cite := "Rule 12A-15.012(2)(b), F.A.C."
    doc := "sales tax and surtax contained in the receipts of a store that sells packaged alcohol but no mixed drinks and posts notice that prices include tax."
    receipts := "Total gross receipts for the period, tax included", items := packageDivisors }
def mixedIncluded : IncludedBy :=
  { fn := "FloridaMixedDrinksTaxIncluded", title := "Bar: tax included in the price", records := ["fl-sales-concession-stands"], cite := "Rule 12A-15.012(3)(b), F.A.C."
    doc := "sales tax and surtax contained in the receipts of a dealer that sells mixed drinks and posts notice that prices include tax."
    receipts := "Total gross receipts for the period, tax included", items := mixedDivisors }
def includedAll : List IncludedBy := [amusement, vendingFood, vendingOther, concession, packageIncluded, mixedIncluded]

def packageTax : Rated :=
  { fn := "FloridaPackageStoreTax", title := "Package store: effective rate, tax not included", jur := "florida", cat := "sales", records := ["fl-sales-concession-stands"]
    cite := "Rule 12A-15.012(2)(a), F.A.C.", doc := "sales tax and surtax, at the published effective rate, on the receipts of a store that sells packaged alcohol but no mixed drinks and does not tell the public that tax is included."
    input := amt "receipts" "Total gross receipts from package goods", kind := ("surtax", "County surtax rate (Miami-Dade: 1%)")
    first := headItem packageRates, rest := packageRates.tail, per := rateScale }
def mixedTax : Rated :=
  { fn := "FloridaMixedDrinksTax", title := "Bar: effective rate, tax not included", jur := "florida", cat := "sales", records := ["fl-sales-concession-stands"]
    cite := "Rule 12A-15.012(3)(a), F.A.C.", doc := "sales tax and surtax, at the published effective rate, on the receipts of a dealer that sells mixed drinks and does not tell the public that tax is included."
    input := amt "receipts" "Total gross receipts from mixed drinks and package goods", kind := ("surtax", "County surtax rate (Miami-Dade: 1%)")
    first := headItem mixedRates, rest := mixedRates.tail, per := rateScale }

/-- **The general theorem applies to all six kinds of receipts.**
Law: Rules 12A-15.010, 12A-15.011 and 12A-15.012.
Says: every table has nine rows and every divisor is above 1, so `IncludedBy.correct` holds for each of the six rules without further conditions.
Why: a proof about "every table with divisors above 1" would be empty if the printed tables did not qualify. -/
theorem included_tables : ∀ f ∈ includedAll, (headItem f.items :: f.items.tail).length = 9 ∧ ∀ i ∈ headItem f.items :: f.items.tail, 100000 < i.value := by decide +kernel

/-- **Amusement machine divisors are 1 + 4% + surtax; the alcohol divisors are 1 + the printed effective rate.**
Law: s. 212.05(1)(h)1. (4 percent, and the rule that further divisors keep "the same mathematical relationship"); Rule 12A-15.012(2) and (3), which print a rate table and a divisor table.
Says: in all nine rows the amusement divisor is 104% plus the surtax rate, and in all eighteen rows for alcohol the divisor equals one plus the effective rate printed elsewhere in the same rule. Bars and
concession stands have the same divisors.
Why: 54 printed numbers checked against each other. A misprint in the rule or a typing error here would show. -/
theorem divisor_tables :
    amusementDivisors.map (·.value) = [0, 250, 500, 750, 1000, 1250, 1500, 1750, 2000].map (100000 + amusementRate.value + ·) ∧
    packageDivisors.map (·.value) = packageRates.map (100000 + ·.value) ∧ mixedDivisors.map (·.value) = mixedRates.map (100000 + ·.value) ∧
    concessionDivisors.map (·.value) = mixedDivisors.map (·.value) := by decide +kernel

/-- **"Highest divisor" for a mixed vending machine always means the one for other goods.**
Law: Rule 12A-15.011(2)(c): "the highest divisor rate must be used" when an operator cannot account for each type of item.
Says: in every county the divisor for other goods is above the one for food, so the tax computed with it is never lower.
Why: lets the portal turn the rule into one plain instruction instead of a comparison. -/
theorem vending_highest (x : Int) (hx : 0 ≤ x) (n : Nat) (h : n < 9) : vendingFood.rule.run [x, n] ≤ vendingOther.rule.run [x, n] := by
  have key : ∀ d e : Int, 0 < d → d ≤ e → halfUp.run [x * 100000, e] ≤ halfUp.run [x * 100000, d] := by
    intro d e hd he
    have h1 := halfUp_nearest (x * 100000) d hd
    have h2 := halfUp_nearest (x * 100000) e (by omega)
    unfold Nearest at h1 h2
    generalize halfUp.run [x * 100000, d] = a at *
    generalize halfUp.run [x * 100000, e] = b at *
    refine Int.not_lt.1 fun hlt => ?_
    have ha : 0 ≤ 2 * a + 1 := by
      refine Int.not_lt.1 fun hn => ?_
      have : d * (2 * a + 1) < 0 := Int.mul_neg_of_pos_of_neg hd hn
      grind
    have h3 : d * (2 * a + 1) ≤ e * (2 * a + 1) := Int.mul_le_mul_of_nonneg_right he ha
    have h4 : e * (2 * a + 1) ≤ e * (2 * b - 1) := Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
    grind
  have hd : ∀ n : Nat, n < 9 → 0 < pickV n 0 (headItem vendingFoodDivisors) vendingFoodDivisors.tail ∧
      pickV n 0 (headItem vendingFoodDivisors) vendingFoodDivisors.tail ≤ pickV n 0 (headItem vendingOtherDivisors) vendingOtherDivisors.tail := by decide +kernel
  have := key _ _ (hd n h).1 (hd n h).2
  rw [IncludedBy.eval, IncludedBy.eval]
  show x - min x (halfUp.run [x * 100000, pickV n 0 (headItem vendingFoodDivisors) vendingFoodDivisors.tail]) ≤
    x - min x (halfUp.run [x * 100000, pickV n 0 (headItem vendingOtherDivisors) vendingOtherDivisors.tail])
  omega

/-- **All seven official examples of tax included in receipts and of effective rates.**
Law: GT-300015 (vending and amusement machines); Rule 12A-15.012(2)(a)2., (2)(b)2., (3)(a)2. and (3)(b)2.
Says: $100 of vending receipts in a 1/2% county hold $6.42 of tax, and $95 (after $5 of exempt sales) hold $6.10; $100 of amusement receipts hold $4.31, of which $0.48 is surtax. On $2,000 the package store at
1 1/2% owes $155.20 if tax is not included and $144.02 if it is; the bar at 1% owes $150.20 or $139.71.
Why: outside numbers, printed by the state, for four of the eight tables. -/
theorem included_official :
    vendingFood.rule.run [10000, 2] = 642 ∧ vendingFood.rule.run [10000 - 500, 2] = 610 ∧
    amusement.rule.run [10000, 2] = 431 ∧ halfUp.run [(10000 - 431) * 500, 100000] = 48 ∧
    packageTax.rule.run [200000, 6] = 15520 ∧ packageIncluded.rule.run [200000, 6] = 14402 ∧
    mixedTax.rule.run [200000, 4] = 15020 ∧ mixedIncluded.rule.run [200000, 4] = 13971 := by decide +kernel

/-! ## Electricity, mobile homes, boats, rent -/

def powerSales : Param := ⟨"flElectricitySalesRate", 4350, "rate", "4.35 percent", stat26 "s. 212.05(1)(e)1.c.", ch212, "the tax rate for charges for electrical power or energy is 4.35 percent"⟩
def powerGross : Param := ⟨"flElectricityGrossReceiptsRate", 2600, "rate", "2.6 percent", stat26 "s. 203.01(1)(b)4.", "florida/statutes/txt/ch203.txt",
  "The rate applied to electrical power or energy taxed under subparagraph (a)3. shall be 2.6 percent."⟩
def powerCombined : Param := ⟨"flElectricityCombinedRate", 6950, "rate", "6.95 percent", stat26 "s. 203.0011", "florida/statutes/txt/ch203.txt",
  "may collect a combined rate of 6.95 percent, which consists of the 4.35 percent and 2.6 percent"⟩

def electricity : Rule :=
  { fn := "FloridaCommercialElectricityTax", title := "Sales tax on commercial electricity", jur := "florida", cat := "sales"
    records := ["fl-sales-electricity"], cite := "ss. 212.05(1)(e)1.c., 203.01(1)(b)4., 203.0011, 212.054(2)(b), Fla. Stat. (2026); Rule 12A-15.004(2), F.A.C."
    doc := "sales tax on a business's electricity bill: 4.35% plus 2.6%, together 6.95%, plus the county surtax. The utility's own 2.5% gross receipts tax and any municipal utility tax are separate."
    inputs := [amt "charge" "Taxable electricity charge on the bill", surtaxInput,
      choice "surtaxBase" "Which reading to follow: the rule limits the surtax to the first $5,000 of a bill; the statute speaks of the entire charge" ["First $5000 (Rule 12A-15.004)", "Entire charge (s. 212.054(2)(b)2.)"]]
    body := .letE "surtaxed" (.ifEq (v 2) 0 (.min (v 0) surtaxItemLimit) (v 0)) <| halfUp.app [v 0 * (powerSales + powerGross) + v 3 * v 1, rateScale] }

theorem electricity_eval (p r k : Int) : electricity.run [p, r, k] = (p * 6950 + (if k = 0 then min p 500000 else p) * r + 100000 / 2) / 100000 := rfl

/-- **Commercial electricity: 6.95% on the bill plus surtax, with the two published parts adding up.**
Law: s. 203.0011: "a combined rate of 6.95 percent, which consists of the 4.35 percent and 2.6 percent"; Rule 12A-15.004(2)(c)2.: on a $6,700 bill "the first $5,000 ... is subject to the surtax".
Says: 4.35% + 2.6% = 6.95% as printed; the tax is the nearest cent to 6.95% of the bill plus surtax on the surtaxed part; in the official $6,700 example the surtaxed part is $5,000 and $1,700 is not surtaxed.
Why: rounding the two taxes separately, or taking 6% as for goods, are the likely errors on a utility bill. -/
theorem electricity_correct (p r : Int) : powerSales.value + powerGross.value = powerCombined.value ∧
    Nearest (electricity.run [p, r, 0]) (p * powerCombined.value + min p 500000 * r) 100000 ∧ min 670000 surtaxItemLimit.value = 500000 ∧ 670000 - min 670000 surtaxItemLimit.value = 170000 :=
  ⟨rfl, halfUp_nearest (p * 6950 + min p 500000 * r) 100000 (by decide), rfl, rfl⟩

/-- **What the conflict between statute and rule about electricity is worth.**
Law: Rule 12A-15.004(2)(a) and (c)2. (limit applies to "electric power or energy") against s. 212.054(2)(b)2. ("the entire amount of the charge for utility services shall be subject to the surtax").
Says: the two readings give the same tax up to a $5,000 bill. Above it, the statute's words cost more by the surtax on the excess, within a cent. On the official $6,700 bill in Miami-Dade that is $17.00.
Why: the sources disagree, so the rule takes the reading as an input and this puts a price on the question.
Limits: does not decide which reading is right. The passage in the statute is about bills that straddle a rate change. -/
theorem electricity_conflict (p r : Int) :
    (p ≤ 500000 → electricity.run [p, r, 1] = electricity.run [p, r, 0]) ∧
    (500000 ≤ p → (p - 500000) * r - 100000 < 100000 * (electricity.run [p, r, 1] - electricity.run [p, r, 0]) ∧
      100000 * (electricity.run [p, r, 1] - electricity.run [p, r, 0]) < (p - 500000) * r + 100000) ∧
    electricity.run [670000, 1000, 1] - electricity.run [670000, 1000, 0] = 1700 := by
  refine ⟨fun h => ?_, fun h => ?_, by decide +kernel⟩
  · rw [electricity_eval, electricity_eval, ite_eq_right (by decide), ite_eq_left rfl, show min p 500000 = p by omega]
  · rw [electricity_eval, electricity_eval, ite_eq_right (by decide), ite_eq_left rfl, show min p 500000 = 500000 by omega, Int.sub_mul]
    omega

def mobileHomeRate : Param := ⟨"flNewMobileHomeRate", 3000, "rate", "3 percent", stat26 "s. 212.05(1)(n)", ch212, "At the rate of 3 percent of the sales price on the retail sale of a new mobile home."⟩
def mobileHome : Rule :=
  { fn := "FloridaNewMobileHomeTax", title := "Sales tax on a new mobile home", jur := "florida", cat := "sales"
    records := ["fl-sales-new-mobile-homes"], cite := "ss. 212.05(1)(n), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)"
    doc := "sales tax on the retail sale of a new mobile home: 3% of the price plus the county surtax on the first $5,000."
    inputs := [amt "price" "Sales price", surtaxInput]
    body := halfUp.app [v 0 * mobileHomeRate + .min (v 0) surtaxItemLimit * v 1, rateScale] }

/-- **A new mobile home bears half the state tax of other goods and the same surtax.**
Law: s. 212.05(1)(n): "3 percent of the sales price"; s. 212.054(2)(b)1. ($5,000 limit).
Says: the tax is the nearest cent to 3% of the price plus surtax on at most $5,000. Compared with the ordinary tax on one item of the same price it is lower by 3% of the price, within a cent.
Why: only the state rate is halved. Halving the whole tax would lose half of the surtax. -/
theorem mobileHome_correct (p r : Int) : Nearest (mobileHome.run [p, r]) (p * 3000 + min p 500000 * r) 100000 ∧
    p * 3000 - 100000 < 100000 * (salesTax.run [p, r, 1] - mobileHome.run [p, r]) ∧ 100000 * (salesTax.run [p, r, 1] - mobileHome.run [p, r]) < p * 3000 + 100000 := by
  refine ⟨halfUp_nearest (p * 3000 + min p 500000 * r) 100000 (by decide), ?_⟩
  have e1 : mobileHome.run [p, r] = (p * 3000 + min p 500000 * r + 100000 / 2) / 100000 := rfl
  have e2 : salesTax.run [p, r, 1] = (p * 6000 + min p 500000 * r + 100000 / 2) / 100000 := rfl
  rw [e1, e2]; omega

def boatSaleCap : Param := ⟨"flBoatSaleCap", 1800000, "cents", "$18,000", stat26 "s. 212.05(5)", ch212, "collected on each sale or use of a boat in this state may not exceed $18,000"⟩
def boatRepairCap : Param := ⟨"flBoatRepairCap", 6000000, "cents", "$60,000", stat26 "s. 212.05(5)", ch212, "on each repair of a boat in this state may not exceed $60,000"⟩
def boatTax : Rule :=
  { fn := "FloridaBoatTax", title := "Sales tax on a boat or a boat repair", jur := "florida", cat := "sales"
    records := ["fl-sales-boats"], cite := "ss. 212.05(5), 212.05(1)(a), 212.054(2)(b)1., Fla. Stat. (2026)"
    doc := "sales or use tax on one boat without carrier mileage proration or credit for prior sales or use tax paid elsewhere, or on one boat repair, with the county surtax on the first $5,000. The total is limited to $18,000 for a sale or use and to $60,000 for a repair."
    inputs := [amt "price" "Price of the boat (with a trailer on the same invoice) or of the repair", surtaxInput, choice "kind" "Sale or use of a boat, or repair" ["Sale or use", "Repair"]]
    body := .letE "limit" (.ifEq (v 2) 0 boatSaleCap boatRepairCap) <| .min (salesTax.app [v 0, v 1, 1]) (v 3) }

theorem boatTax_eval (p r k : Int) : boatTax.run [p, r, k] = min (salesTax.run [p, r, 1]) (if k = 0 then 1800000 else 6000000) := rfl

/-- **The boat limits: tax follows the ordinary rule until it reaches $18,000 (sale) or $60,000 (repair).**
Law: s. 212.05(5): "the maximum amount of tax imposed under this chapter and collected on each sale or use of a boat in this state may not exceed $18,000 and on each repair ... $60,000".
Says: the tax is the smaller of the ordinary tax on one item and the limit, and it never falls when the price rises.
Why: the limit covers "tax imposed under this chapter", which includes the county surtax, so the surtax is not added on top of $18,000.
Limits: the sale or use amount assumes no like tax was paid elsewhere under s. 212.06(7). For a repair the surtax is taken on the first $5,000, as the research record reads the law; no official example was found. The two readings differ only below the limit. -/
theorem boatTax_correct (p q r k : Int) (hr : 0 ≤ r) (h : p ≤ q) :
    (∃ t, Nearest t (p * 6000 + min p 500000 * r) 100000 ∧ boatTax.run [p, r, k] = min t (if k = 0 then 1800000 else 6000000)) ∧ boatTax.run [p, r, k] ≤ boatTax.run [q, r, k] := by
  have hm := salesTax_mono p q r 1 hr h
  refine ⟨⟨salesTax.run [p, r, 1], salesTax_correct p r 1, rfl⟩, ?_⟩
  rw [boatTax_eval, boatTax_eval]; split <;> omega

/-- **Where the boat limits start for a full-price base: $299,166.59 in Miami-Dade, $299,999.92 without surtax.**
Law: same.
Says: on sales and repairs without mileage proration, with a 1% surtax the sale limit is reached at a price of $299,166.59 and the repair limit at $999,166.59; with no surtax the sale limit is reached at $299,999.92.
Why: the often quoted "$300,000" is right only where there is no surtax. In Miami-Dade the $50 of surtax uses up part of the limit, so it binds $833.33 earlier. -/
theorem boatTax_binds (p : Int) :
    (boatTax.run [p, 1000, 0] = 1800000 ↔ 29916659 ≤ p) ∧ (boatTax.run [p, 1000, 1] = 6000000 ↔ 99916659 ≤ p) ∧ (boatTax.run [p, 0, 0] = 1800000 ↔ 29999992 ≤ p) := by
  have e1 : boatTax.run [p, 1000, 0] = min ((p * 6000 + min p 500000 * 1000 + 100000 / 2) / 100000) 1800000 := rfl
  have e2 : boatTax.run [p, 1000, 1] = min ((p * 6000 + min p 500000 * 1000 + 100000 / 2) / 100000) 6000000 := rfl
  have e3 : boatTax.run [p, 0, 0] = min ((p * 6000 + min p 500000 * 0 + 100000 / 2) / 100000) 1800000 := rfl
  rw [e1, e2, e3]; omega

def oldRentRate : Param := ⟨"flOldCommercialRentRate", 2000, "rate", "2%", "TIP 25A01-04", "florida/pubs/TIP_25A01-04.txt",
  "state sales tax of 2% plus any applicable discretionary sales surtax must be reported and remitted"⟩
def commercialRent : Rule :=
  { fn := "FloridaCommercialRentTax", title := "Sales tax on commercial rent (repealed)", jur := "florida", cat := "sales"
    records := ["fl-sales-commercial-rent-repealed"], cite := "ch. 2025-208, Laws of Florida; TIP 25A01-04"
    doc := "sales tax on rent for commercial real property: zero for occupancy from October 1, 2025. Rent for July to September 2025 still bears 2% plus surtax, even if it is paid later."
    inputs := [amt "rent" "Rent or licence fee for the occupancy period", surtaxInput, choice "occupancy" "When the tenant occupied the space, not when the rent was paid" ["From October 1 2025", "July to September 2025"]]
    body := .ifEq (v 2) 0 0 (halfUp.app [v 0 * (oldRentRate + v 1), rateScale]) }

/-- **Commercial rent is free of state sales tax and surtax from October 1, 2025.**
Law: TIP 25A01-04: "no state sales tax or discretionary sales surtax applies to rent or license fees for rental or occupancy periods beginning on or after October 1, 2025".
Says: for occupancy from that date the tax is zero for every rent and every surtax rate. For the months just before, it is the nearest cent to rent times (2% + surtax): $300.00 on $10,000 in Miami-Dade.
Why: the Department's own guide GT-300015, still online, describes the 2% tax as current, and many calculators charge it. A landlord who collects it now is charging a tax that does not exist.
Limits: the period is an input; the portal must ask for the occupancy month, not the payment date. -/
theorem commercialRent_zero (x r : Int) : commercialRent.run [x, r, 0] = 0 ∧ Nearest (commercialRent.run [x, r, 1]) (x * (2000 + r)) 100000 ∧ commercialRent.run [1000000, 1000, 1] = 30000 :=
  ⟨rfl, halfUp_nearest (x * (2000 + r)) 100000 (by decide), by decide +kernel⟩

/-! ## Remote sellers and the car rental surcharge -/

def remoteThreshold : Param := ⟨"flRemoteSellerThreshold", 10000000, "cents", "$100,000", stat26 "s. 212.0596(1)(b)", ch212,
  "in which the sum of the sales prices, as defined in s. 212.02(16), exceeded $100,000."⟩
def remoteSeller : Rule :=
  { fn := "FloridaRemoteSellerMustRegister", title := "Must an out-of-state seller register?", jur := "florida", cat := "sales", unit := "flag"
    records := ["fl-sales-remote-sellers"], cite := stat26 "ss. 212.02(16), 212.0596(1)-(2), 212.05965(1), (3)-(4)"
    doc := "whether an out-of-state seller must register in Florida. Physical presence or more than $100,000 in qualifying remote sales gives 1. Otherwise the answer is 0. Collection on a particular marketplace sale is a separate question."
    inputs := [amt "remoteSales" "Previous calendar year's taxable remote sales into Florida. Exclude sales through a marketplace under your agreement with a provider that is a Florida dealer, even if it failed to collect. Use s. 212.02(16) sales prices including related services, payment in kind and full coupon value if manufacturer reimbursement is partial, full or uncertain. Exclude discounts and trade-ins taken at sale",
      choice "presence" "Does the seller have a physical presence in Florida, such as an office, employees or stock in a warehouse?" ["No", "Yes"]]
    body := .ifEq (v 1) 1 1 (.ifLe (v 0) remoteThreshold 0 1) }

/-- **Remote sellers must register with physical presence or qualifying sales above $100,000.**
Law: s. 212.0596(1)(b): taxable remote sales in the previous calendar year "exceeded $100,000"; s. 212.05965(4)(b)1.: "A marketplace seller who has a physical presence in this state shall register", 2.: only "sales made outside of a marketplace" count.
Says: the answer is 1 exactly when the seller has a physical presence or its prior calendar year’s taxable remote sales outside the marketplace are above $100,000.00, and 0 otherwise. With a warehouse in Florida and $50,000 of sales the answer is 1.
Why: "exceeded" and "at least" differ by one cent, and a threshold test is the easiest place to write the wrong comparison. The earlier version told a seller with a Florida warehouse that it need not register.
Limits: the user determines physical presence. Provider certification affects collection under s. 212.05965(4)(a). Actual collection does not decide which sales count toward registration. -/
theorem remoteSeller_correct (x p : Int) : (remoteSeller.run [x, p] = 1 ↔ p = 1 ∨ 10000000 < x) ∧ (remoteSeller.run [x, p] = 0 ↔ p ≠ 1 ∧ x ≤ 10000000) ∧ remoteSeller.run [5000000, 1] = 1 := by
  have e : remoteSeller.run [x, p] = if p = 1 then 1 else if x ≤ 10000000 then 0 else 1 := rfl
  refine ⟨?_, ?_, by decide +kernel⟩ <;> rw [e] <;> repeat' split
  all_goals omega

def carPerDay : Param := ⟨"flRentalCarPerDay", 200, "cents", "$2", stat26 "s. 212.0606(2)", ch212, "a surcharge of $2 per day or any part of a day is imposed upon the lease or rental by a motor vehicle rental company"⟩
def peerPerDay : Param := ⟨"flPeerCarPerDay", 100, "cents", "$1", stat26 "s. 212.0606(3)", ch212, "A surcharge of $1 per day or any part of a day is imposed upon each peer-to-peer car-sharing program agreement"⟩
def memberPerUse : Param := ⟨"flCarSharePerUse", 100, "cents", "$1", stat26 "s. 212.0606(4)", ch212, "pursuant to an agreement with the car-sharing service shall pay a surcharge of $1 per usage."⟩
def memberPerDay : Param := ⟨"flCarSharePerDay", 200, "cents", "$2", stat26 "s. 212.0606(4)", ch212, "for 24 hours or more shall pay a surcharge of $2 per day or any part of a day as provided in subsection (2)"⟩
def carMaxDays : Param := ⟨"flRentalCarMaxDays", 30, "count", "30 days", stat26 "s. 212.0606(2)", ch212, "The surcharge applies to only the first 30 days of the term of a lease or rental"⟩
def carDayHours : Param := ⟨"flRentalCarDayHours", 24, "count", "24 consecutive hours", "Rule 12A-16.002(1)(b), F.A.C.", "florida/rules/12A-16.002.txt", "The term “day” means 24 consecutive hours."⟩

/-- Rule 12A-16.002(5). The outside rental presumption needs all three facts.
The evidence is continuous outside use, not just pickup outside Florida. -/
def carSurcharge : Rule :=
  { fn := "FloridaRentalCarSurcharge", title := "Rental car surcharge", jur := "florida", cat := "fee"
    records := ["fl-rental-car-surcharge"], cite := "s. 212.0606(2)-(4), Fla. Stat. (2026); Rule 12A-16.002, F.A.C."
    doc := "the daily surcharge on renting a passenger car: $2 a day from a rental company and $1 a day through a peer-to-peer program, for at most 30 days; $1 per use for a car-sharing member under 24 hours, otherwise $2 a day, but nothing for a member's car from an airport location. A day is 24 consecutive hours and a started day counts. The surcharge is itself subject to sales tax."
    inputs := [⟨"minutes", "count", 1, 5270400, "Length of the rental in minutes, up to ten years. An extension counts as part of the same rental unless it needs a new contract or some action by the rental company"⟩,
      choice "kind" "Who provides the car" ["Rental company", "Peer-to-peer car-sharing program", "Car-sharing service member"],
      choice "airport" "For a car-sharing member: is the car taken from a place that an airport owns, operates or leases, including for its benefit?" ["No", "Yes"],
      choice "outside" "Was the car rented outside Florida?" ["No", "Yes"],
      choice "fullYear" "For an outside rental, does the contract run for at least 12 months?" ["No", "Yes"],
      choice "flTitle" "For a long outside rental, is the car registered, licensed or titled in Florida?" ["No", "Yes"],
      choice "outsideProof" "Do documents show continuous use outside Florida for the first 30 days before entry?" ["No", "Yes"]]
    body := .letE "collect" (.ifEq (v 3) 1 (.ifEq (v 4) 1 (.ifEq (v 5) 1 (.ifEq (v 6) 1 0 1) 0) 0) 1) <|
      .ifEq (v 7) 0 0 <| .letE "days" (ceilDiv.app [v 0, carDayHours * 60]) <|
      .ifEq (v 1) 0 (carPerDay * .min (v 8) carMaxDays) <| .ifEq (v 1) 1 (peerPerDay * .min (v 8) carMaxDays) <|
      .ifEq (v 2) 1 0 <| .ifLe (carDayHours * 60) (v 0) (memberPerDay * v 8) memberPerUse }

/-- **Where the car is rented and evidence of the first thirty days.**
Law: Rule 12A-16.002(5)(a)-(b), F.A.C.
Says: outside Florida the normal amount applies only for a term of at least twelve months with Florida papers and no documentary rebuttal. Otherwise it is zero.
Why: bringing a short rental into Florida is insufficient, and collecting on all long rentals misses documented continuous use elsewhere.
Limits: the rental record supplies calendar months separately from elapsed minutes. That the paragraph also covers shared cars and members of a car-sharing service is our reading; proofs/AMBIGUITIES.md has the other one. -/
theorem carSurcharge_location (m k a o y f e : Int) :
    carSurcharge.run [m,k,a,o,y,f,e] =
      if o = 1 then (if y = 1 then (if f = 1 then (if e = 1 then 0 else carSurcharge.run [m,k,a,0,0,0,0]) else 0) else 0)
      else carSurcharge.run [m,k,a,0,0,0,0] := by
  have h : carSurcharge.run [m,k,a,o,y,f,e] =
      if (if o = 1 then (if y = 1 then (if f = 1 then (if e = 1 then (0:Int) else 1) else 0) else 0) else 1) = 0
      then 0 else carSurcharge.run [m,k,a,0,0,0,0] := rfl
  rw [h]
  by_cases ho : o = 1 <;> by_cases hy : y = 1 <;> by_cases hf : f = 1 <;> by_cases he : e = 1 <;> simp [ho, hy, hf, he]

theorem carSurcharge_outside_examples :
    carSurcharge.run [525600,0,0,1,1,1,0] = 6000 ∧ carSurcharge.run [525600,0,0,1,1,1,1] = 0 ∧
    carSurcharge.run [480000,0,0,1,0,1,0] = 0 := by decide +kernel

/-- **Rental car surcharge: so much per started 24 hours, for at most 30 days.**
Law: s. 212.0606(2) ("$2 per day or any part of a day", "only the first 30 days"), (3) ($1, same limit); Rule 12A-16.002(1)(b) ("day" means 24 consecutive hours).
Says: with d the number of started 24-hour days, a rental company charges $2 × min(d, 30) and a peer-to-peer program half of that; so at most $60.00 and $30.00. The statute's special $1 for a
peer-to-peer use under 24 hours is what the daily formula gives anyway.
Why: counting calendar dates instead of 24-hour periods overcharges overnight rentals: 6 p.m. to 9 a.m. is one day, not two. -/
theorem carSurcharge_correct (m a : Int) (hm : 1 ≤ m) :
    ∃ d, Ceil d m 1440 ∧ carSurcharge.run [m, 0, a, 0, 0, 0, 0] = 200 * min d 30 ∧ carSurcharge.run [m, 1, a, 0, 0, 0, 0] = 100 * min d 30 ∧ carSurcharge.run [m, 0, a, 0, 0, 0, 0] = 2 * carSurcharge.run [m, 1, a, 0, 0, 0, 0] ∧
      carSurcharge.run [m, 0, a, 0, 0, 0, 0] ≤ 6000 ∧ (m < 1440 → carSurcharge.run [m, 1, a, 0, 0, 0, 0] = 100) := by
  refine ⟨ceilDiv.run [m, 1440], ceilDiv_ceil m 1440 (by decide), rfl, rfl, ?_, ?_, ?_⟩
  · show 200 * min ((m + (1440 - 1)) / 1440) 30 = 2 * (100 * min ((m + (1440 - 1)) / 1440) 30); omega
  · show 200 * min ((m + (1440 - 1)) / 1440) 30 ≤ 6000; omega
  · intro h; show 100 * min ((m + (1440 - 1)) / 1440) 30 = 100; omega

/-- **A car-sharing member pays $1 for 23 hours 59 minutes, $2 for 24 hours and $4 one minute later.**
Law: s. 212.0606(4): under 24 hours "$1 per usage"; "24 hours or more" "$2 per day or any part of a day".
Says: under 24 hours the surcharge is $1; from 24 hours it is $2 for each started day, and it is always at least what a peer-to-peer rental would pay. The 30-day limit is not in subsection (4), so a member's
31-day use costs $62.00 where a rental company's customer pays $60.00.
Why: the step at 24 hours doubles or quadruples the charge, and the missing limit is easy to add by habit.
Limits: subsection (4) says "as provided in subsection (2)", which could be read to bring in the 30-day limit. The rule follows Rule 12A-16.002(4)(b), which states no limit. -/
theorem carSurcharge_member (m : Int) (hm : 1 ≤ m) :
    (m < 1440 → carSurcharge.run [m, 2, 0, 0, 0, 0, 0] = 100) ∧ (1440 ≤ m → ∃ d, Ceil d m 1440 ∧ carSurcharge.run [m, 2, 0, 0, 0, 0, 0] = 200 * d) ∧ carSurcharge.run [m, 1, 0, 0, 0, 0, 0] ≤ carSurcharge.run [m, 2, 0, 0, 0, 0, 0] ∧
    carSurcharge.run [1439, 2, 0, 0, 0, 0, 0] = 100 ∧ carSurcharge.run [1440, 2, 0, 0, 0, 0, 0] = 200 ∧ carSurcharge.run [1441, 2, 0, 0, 0, 0, 0] = 400 ∧ carSurcharge.run [31 * 1440, 2, 0, 0, 0, 0, 0] = 6200 ∧ carSurcharge.run [31 * 1440, 0, 0, 0, 0, 0, 0] = 6000 := by
  have e : carSurcharge.run [m, 2, 0, 0, 0, 0, 0] = if 1440 ≤ m then 200 * ((m + (1440 - 1)) / 1440) else 100 := rfl
  have e1 : carSurcharge.run [m, 1, 0, 0, 0, 0, 0] = 100 * min ((m + (1440 - 1)) / 1440) 30 := rfl
  refine ⟨fun h => ?_, fun h => ⟨ceilDiv.run [m, 1440], ceilDiv_ceil m 1440 (by decide), ?_⟩, ?_, ?_⟩
  · rw [e, ite_eq_right (by omega)]
  · rw [e, ite_eq_left h]; rfl
  · rw [e, e1]; split <;> omega
  · decide +kernel

/-- **Airport pickup cancels the member surcharge and leaves the other two schedules unchanged.**
Law: s. 212.0606(4): "The surcharge imposed under this subsection does not apply to the lease, rental, or use of a motor vehicle from a location owned, operated, or leased by or for the benefit of an airport or airport authority."
Says: for a member the surcharge at an airport location is zero for every length of use, for example two hours. For in-state rentals with consideration, airport pickup leaves the rental-company and peer-to-peer calculations unchanged.
Why: the exception says "under this subsection", which is the one about car-sharing members. The earlier version charged the member $1.00. -/
theorem carSurcharge_airport (m a : Int) : carSurcharge.run [m, 2, 1, 0, 0, 0, 0] = 0 ∧ carSurcharge.run [120, 2, 1, 0, 0, 0, 0] = 0 ∧ carSurcharge.run [m, 0, a, 0, 0, 0, 0] = carSurcharge.run [m, 0, 0, 0, 0, 0, 0] ∧
    carSurcharge.run [m, 1, a, 0, 0, 0, 0] = carSurcharge.run [m, 1, 0, 0, 0, 0, 0] := ⟨rfl, by decide +kernel, rfl, rfl⟩

/-! ## Fees per item, dry cleaning -/

def tireFee : Param := ⟨"flNewTireFee", 1000000, "ucents", "$1", stat26 "s. 403.718(1)", "florida/statutes/txt/ch403.txt", "imposed at the rate of $1 for each new tire sold."⟩
def batteryFee : Param := ⟨"flBatteryFee", 1500000, "ucents", "$1.50", stat26 "s. 403.7185(1)", "florida/statutes/txt/ch403.txt",
  "imposed at the rate of $1.50 for each new or remanufactured lead-acid battery sold."⟩
def wirelessFee : Param := ⟨"flPrepaidWirelessFee", 400000, "ucents", "40 cents", stat26 "s. 365.172(8)(f) and (9)(a)", "florida/statutes/txt/ch365.txt",
  "Effective January 1, 2015, the fee shall be 40 cents per month for each service identifier."⟩
def dryCleanRate : Param := ⟨"flDryCleaningRate", 2000, "rate", "2 percent", stat26 "s. 376.70(1)", "florida/statutes/txt/ch376.txt", "The tax shall be at a rate of 2 percent of all charges imposed by the drycleaning facility"⟩
def itemCount (doc : String) : Input := ⟨"count", "count", 0, 1000000000, doc⟩

def tires : PerUnit :=
  { fn := "FloridaNewTireFee", title := "New tire fee", jur := "florida", cat := "fee", records := ["fl-new-tire-fee"], cite := stat26 "s. 403.718(1)"
    doc := "the $1 state fee on each new motor vehicle tire sold at retail, including tires on a new vehicle. The fee is part of the price for sales tax.", input := itemCount "New motor vehicle tires sold at retail, including those on a vehicle that is sold and the spare", rate := tireFee }
def batteries : Rule :=
  { fn := "FloridaBatteryFee", title := "Lead-acid battery fee", jur := "florida", cat := "fee", records := ["fl-battery-fee"], cite := stat26 "s. 403.7185(1)"
    doc := "the $1.50 state fee on each new or remanufactured lead-acid battery sold at retail, unless the state's tax on pollutants was already paid on it."
    inputs := [itemCount "New or remanufactured lead-acid batteries sold at retail, also to governments, plus those a dealer took from stock for its own use or to put into a vehicle for sale. Leave out sales refunded in full and free exchanges",
      ⟨"alreadyTaxed", "count", 0, 1000000000, "How many of them bore the pollutants tax of s. 206.9935(2) before, with proof of payment; 0 if none"⟩]
    body := halfUp.app [.max 0 (v 0 - v 1) * batteryFee, ucentsPerCent] }
def wireless : PerUnit :=
  { fn := "FloridaPrepaidWirelessFee", title := "Prepaid wireless E911 fee", jur := "florida", cat := "fee", records := ["fl-prepaid-wireless-e911"], cite := stat26 "s. 365.172(8)(f) and (9)(a)"
    doc := "the 40-cent emergency-call fee on each retail sale of prepaid wireless service.", input := itemCount "Prepaid wireless services sold at retail; each service in one purchase counts. Leave out sales to the state and local governments, and small plans (10 minutes or $5 at most) sold with a phone for one price if you choose not to charge the fee", rate := wirelessFee }
def dryCleaning : Flat :=
  { fn := "FloridaDryCleaningTax", title := "Dry-cleaning gross receipts tax", jur := "florida", cat := "excise", records := ["fl-dry-cleaning-gross-receipts"], cite := stat26 "s. 376.70(1)"
    doc := "the 2% tax on what a dry-cleaning plant or drop-off shop charges for dry-cleaning or laundering. Coin laundry and wash-dry-fold are not taxed.", input := amt "charges" "Dry-cleaning and laundering charges"
    rate := dryCleanRate }

/-- **The three per-item fees are exact: $1.00 a tire, $1.50 a battery, 40 cents a prepaid sale.**
Law: ss. 403.718(1), 403.7185(1), 365.172(8)(f) and (9)(a).
Says: for every count the fee is the count times 100, 150 or 40 cents, with no rounding, so charging per sale or per month gives the same total. A battery that bore the pollutants tax before is not counted: s. 403.7185(1), "the fee shall not be
imposed on any battery which has previously been taxed pursuant to s. 206.9935(2)". One such battery owes nothing.
Why: the general per-unit theorem only promises the nearest cent. Here nothing is ever rounded. The earlier version charged $1.50 again on a battery taxed before. -/
theorem itemFees_exact (n t : Int) : tires.rule.run [n] = 100 * n ∧ batteries.run [n, t] = 150 * max 0 (n - t) ∧ wireless.rule.run [n] = 40 * n ∧ batteries.run [1, 1] = 0 := by
  have e1 : tires.rule.run [n] = (n * 1000000 + 10000 / 2) / 10000 := rfl
  have e2 : batteries.run [n, t] = (max 0 (n - t) * 1500000 + 10000 / 2) / 10000 := rfl
  have e3 : wireless.rule.run [n] = (n * 400000 + 10000 / 2) / 10000 := rfl
  refine ⟨by rw [e1]; omega, by rw [e2]; omega, by rw [e3]; omega, by decide +kernel⟩

/-! ## Leases of government property -/

def leaseholdRate : Param := ⟨"flLeaseholdIntangibleRate", 50, "rate", "0.5 mill", "2026 Florida Tax Handbook, Intangibles Tax", "florida/pubs/taxhandbook2026.txt",
  "An annual 0.5 mill tax is imposed on non-exempt governmental leaseholds."⟩
def leaseholdLeast : Param := ⟨"flLeaseholdMinimumTax", 6000, "cents", "$60", "Rule 12C-2.005(1)(b), F.A.C.", "florida/rules/12C-2.005.txt",
  "When the tax due, before discount, is less than $60, no return is required to be filed and no tax is due."⟩
def valuationRate : Param := ⟨"flLeaseholdValuationRate2026", 4750, "rate", "4.75%", "TIP 26C02-01", "florida/pubs/TIP_26C02-01.txt", "Valuation Factor Table – 2026 (4.75%)"⟩

/-- The 100 valuation factors for 2026: value, printed form, and the printed line it stands in (each line holds up to three). -/
def leaseRows : List (Int × String × String) :=
  [
   (95470, "0.9547", "1 0.9547 34 16.7068 67 20.1129"),
   (186600, "1.8660", "2 1.8660 35 16.9039 68 20.1555"),
   (273610, "2.7361", "3 2.7361 36 17.0920 69 20.1962"),
   (356660, "3.5666", "4 3.5666 37 17.2716 70 20.2351"),
   (435960, "4.3596", "5 4.3596 38 17.4431 71 20.2721"),
   (511650, "5.1165", "6 5.1165 39 17.6068 72 20.3075"),
   (583920, "5.8392", "7 5.8392 40 17.7630 73 20.3413"),
   (652900, "6.5290", "8 6.5290 41 17.9122 74 20.3736"),
   (718760, "7.1876", "9 7.1876 42 18.0546 75 20.4044"),
   (781630, "7.8163", "10 7.8163 43 18.1905 76 20.4338"),
   (841660, "8.4166", "11 8.4166 44 18.3203 77 20.4618"),
   (898960, "8.9896", "12 8.9896 45 18.4442 78 20.4886"),
   (953660, "9.5366", "13 9.5366 46 18.5625 79 20.5142"),
   (1005880, "10.0588", "14 10.0588 47 18.6754 80 20.5386"),
   (1055730, "10.5573", "15 10.5573 48 18.7832 81 20.5619"),
   (1103320, "11.0332", "16 11.0332 49 18.8861 82 20.5842"),
   (1148760, "11.4876", "17 11.4876 50 18.9844 83 20.6054"),
   (1192130, "11.9213", "18 11.9213 51 19.0782 84 20.6257"),
   (1233540, "12.3354", "19 12.3354 52 19.1677 85 20.6451"),
   (1273070, "12.7307", "20 12.7307 53 19.2532 86 20.6635"),
   (1310800, "13.1080", "21 13.1080 54 19.3348 87 20.6812"),
   (1346830, "13.4683", "22 13.4683 55 19.4127 88 20.6980"),
   (1381220, "13.8122", "23 13.8122 56 19.4870 89 20.7141"),
   (1414050, "14.1405", "24 14.1405 57 19.5580 90 20.7295"),
   (1445400, "14.4540", "25 14.4540 58 19.6258 91 20.7441"),
   (1475320, "14.7532", "26 14.7532 59 19.6905 92 20.7581"),
   (1503890, "15.0389", "27 15.0389 60 19.7523 93 20.7715"),
   (1531160, "15.3116", "28 15.3116 61 19.8112 94 20.7842"),
   (1557190, "15.5719", "29 15.5719 62 19.8675 95 20.7964"),
   (1582040, "15.8204", "30 15.8204 63 19.9213 96 20.8080"),
   (1605770, "16.0577", "31 16.0577 64 19.9726 97 20.8191"),
   (1628420, "16.2842", "32 16.2842 65 20.0215 98 20.8297"),
   (1650040, "16.5004", "33 16.5004 66 20.0683 99 20.8398"),
   (1670680, "16.7068", "1 0.9547 34 16.7068 67 20.1129"),
   (1690390, "16.9039", "2 1.8660 35 16.9039 68 20.1555"),
   (1709200, "17.0920", "3 2.7361 36 17.0920 69 20.1962"),
   (1727160, "17.2716", "4 3.5666 37 17.2716 70 20.2351"),
   (1744310, "17.4431", "5 4.3596 38 17.4431 71 20.2721"),
   (1760680, "17.6068", "6 5.1165 39 17.6068 72 20.3075"),
   (1776300, "17.7630", "7 5.8392 40 17.7630 73 20.3413"),
   (1791220, "17.9122", "8 6.5290 41 17.9122 74 20.3736"),
   (1805460, "18.0546", "9 7.1876 42 18.0546 75 20.4044"),
   (1819050, "18.1905", "10 7.8163 43 18.1905 76 20.4338"),
   (1832030, "18.3203", "11 8.4166 44 18.3203 77 20.4618"),
   (1844420, "18.4442", "12 8.9896 45 18.4442 78 20.4886"),
   (1856250, "18.5625", "13 9.5366 46 18.5625 79 20.5142"),
   (1867540, "18.6754", "14 10.0588 47 18.6754 80 20.5386"),
   (1878320, "18.7832", "15 10.5573 48 18.7832 81 20.5619"),
   (1888610, "18.8861", "16 11.0332 49 18.8861 82 20.5842"),
   (1898440, "18.9844", "17 11.4876 50 18.9844 83 20.6054"),
   (1907820, "19.0782", "18 11.9213 51 19.0782 84 20.6257"),
   (1916770, "19.1677", "19 12.3354 52 19.1677 85 20.6451"),
   (1925320, "19.2532", "20 12.7307 53 19.2532 86 20.6635"),
   (1933480, "19.3348", "21 13.1080 54 19.3348 87 20.6812"),
   (1941270, "19.4127", "22 13.4683 55 19.4127 88 20.6980"),
   (1948700, "19.4870", "23 13.8122 56 19.4870 89 20.7141"),
   (1955800, "19.5580", "24 14.1405 57 19.5580 90 20.7295"),
   (1962580, "19.6258", "25 14.4540 58 19.6258 91 20.7441"),
   (1969050, "19.6905", "26 14.7532 59 19.6905 92 20.7581"),
   (1975230, "19.7523", "27 15.0389 60 19.7523 93 20.7715"),
   (1981120, "19.8112", "28 15.3116 61 19.8112 94 20.7842"),
   (1986750, "19.8675", "29 15.5719 62 19.8675 95 20.7964"),
   (1992130, "19.9213", "30 15.8204 63 19.9213 96 20.8080"),
   (1997260, "19.9726", "31 16.0577 64 19.9726 97 20.8191"),
   (2002150, "20.0215", "32 16.2842 65 20.0215 98 20.8297"),
   (2006830, "20.0683", "33 16.5004 66 20.0683 99 20.8398"),
   (2011290, "20.1129", "1 0.9547 34 16.7068 67 20.1129"),
   (2015550, "20.1555", "2 1.8660 35 16.9039 68 20.1555"),
   (2019620, "20.1962", "3 2.7361 36 17.0920 69 20.1962"),
   (2023510, "20.2351", "4 3.5666 37 17.2716 70 20.2351"),
   (2027210, "20.2721", "5 4.3596 38 17.4431 71 20.2721"),
   (2030750, "20.3075", "6 5.1165 39 17.6068 72 20.3075"),
   (2034130, "20.3413", "7 5.8392 40 17.7630 73 20.3413"),
   (2037360, "20.3736", "8 6.5290 41 17.9122 74 20.3736"),
   (2040440, "20.4044", "9 7.1876 42 18.0546 75 20.4044"),
   (2043380, "20.4338", "10 7.8163 43 18.1905 76 20.4338"),
   (2046180, "20.4618", "11 8.4166 44 18.3203 77 20.4618"),
   (2048860, "20.4886", "12 8.9896 45 18.4442 78 20.4886"),
   (2051420, "20.5142", "13 9.5366 46 18.5625 79 20.5142"),
   (2053860, "20.5386", "14 10.0588 47 18.6754 80 20.5386"),
   (2056190, "20.5619", "15 10.5573 48 18.7832 81 20.5619"),
   (2058420, "20.5842", "16 11.0332 49 18.8861 82 20.5842"),
   (2060540, "20.6054", "17 11.4876 50 18.9844 83 20.6054"),
   (2062570, "20.6257", "18 11.9213 51 19.0782 84 20.6257"),
   (2064510, "20.6451", "19 12.3354 52 19.1677 85 20.6451"),
   (2066350, "20.6635", "20 12.7307 53 19.2532 86 20.6635"),
   (2068120, "20.6812", "21 13.1080 54 19.3348 87 20.6812"),
   (2069800, "20.6980", "22 13.4683 55 19.4127 88 20.6980"),
   (2071410, "20.7141", "23 13.8122 56 19.4870 89 20.7141"),
   (2072950, "20.7295", "24 14.1405 57 19.5580 90 20.7295"),
   (2074410, "20.7441", "25 14.4540 58 19.6258 91 20.7441"),
   (2075810, "20.7581", "26 14.7532 59 19.6905 92 20.7581"),
   (2077150, "20.7715", "27 15.0389 60 19.7523 93 20.7715"),
   (2078420, "20.7842", "28 15.3116 61 19.8112 94 20.7842"),
   (2079640, "20.7964", "29 15.5719 62 19.8675 95 20.7964"),
   (2080800, "20.8080", "30 15.8204 63 19.9213 96 20.8080"),
   (2081910, "20.8191", "31 16.0577 64 19.9726 97 20.8191"),
   (2082970, "20.8297", "32 16.2842 65 20.0215 98 20.8297"),
   (2083980, "20.8398", "33 16.5004 66 20.0683 99 20.8398"),
   (2084940, "20.8494", "100 20.8494")
  ]
def leaseFactors : List Item := (leaseRows.zip (List.range leaseRows.length)).map fun ((value, shown, quote), i) =>
  ⟨toString (i + 1), ⟨"flLeaseFactor2026Y" ++ toString (i + 1), value, "rate", shown, "TIP 26C02-01", "florida/pubs/TIP_26C02-01.txt", quote⟩, []⟩

def leaseFactor : Rule :=
  { fn := "FloridaLeaseFactor2026", title := "Lease valuation factor for 2026", jur := "florida", cat := "helper", unit := "rate"
    doc := "the published 2026 factor for a lease of government property with the given number of years left, per 100,000."
    inputs := [⟨"years", "count", 1, 100, ""⟩], body := pickE (v 0) 1 (headItem leaseFactors) leaseFactors.tail }

def leaseholdValue : Rule :=
  { fn := "FloridaLeaseholdValue", title := "Value of a lease of government property", jur := "florida", cat := "property"
    records := ["fl-governmental-leasehold-intangible-tax"], cite := "Rule 12C-2.010(1)(a), F.A.C.; TIP 26C02-01"
    doc := "the 2026 taxable value of a tenant's lease of government-owned property: yearly rent times the Department of Revenue's factor for the years left on the lease on January 1."
    inputs := [amt "yearlyRent" "Rent for one year for the government's property alone, without taxes, interest, insurance, repairs, utilities, franchise or concession fees and the tenant's own improvements. For rent that depends on sales, the average of up to five earlier years; for a rent far below the market, the market rent", ⟨"years", "count", 1, 100, "Years left on January 1, without renewal options; the last, partial year counts as one"⟩]
    body := halfUp.app [v 0 * leaseFactor.app [v 1], rateScale] }

def leaseholdTax : Rule :=
  { leaseholdValue with
    fn := "FloridaLeaseholdIntangibleTax", title := "Annual intangible tax on a lease of government property"
    cite := "Rules 12C-2.005(1), 12C-2.010(1), F.A.C.; TIP 26C02-01; 2026 Florida Tax Handbook"
    doc := "the annual 0.5-mill tax on the value of a business's lease of government-owned property, before the early payment discount. In the last year of a lease only the months in which it runs count. Nothing is due if the tax is under $60."
    inputs := leaseholdValue.inputs ++ [⟨"months", "count", 1, 12, "If the lease ends this year, with 1 year left: the number of months it runs in the year. Otherwise 12"⟩]
    body := .letE "taxedMonths" (.ifEq (v 1) 1 (v 2) 12) <| .letE "tax" (halfUp.app [leaseholdValue.app [v 0, v 1] * v 3 * leaseholdRate, 12 * rateScale]) <| .ifLe leaseholdLeast (v 4) (v 4) 0 }

def leaseDiscounts : List Item :=
  [⟨"January or February", ⟨"flLeaseholdDiscountFebruary", 4000, "rate", "4%", "Rule 12C-2.005(1)(a)3.a., F.A.C.", "florida/rules/12C-2.005.txt", "4% during January and February"⟩, []⟩,
   ⟨"March", ⟨"flLeaseholdDiscountMarch", 3000, "rate", "3%", "Rule 12C-2.005(1)(a)3.b., F.A.C.", "florida/rules/12C-2.005.txt", "3% during March"⟩, []⟩,
   ⟨"April", ⟨"flLeaseholdDiscountApril", 2000, "rate", "2%", "Rule 12C-2.005(1)(a)3.c., F.A.C.", "florida/rules/12C-2.005.txt", "2% during April"⟩, []⟩,
   ⟨"May", ⟨"flLeaseholdDiscountMay", 1000, "rate", "1%", "Rule 12C-2.005(1)(a)3.d., F.A.C.", "florida/rules/12C-2.005.txt", "1% during May"⟩, []⟩]
def leaseMonths : List String := leaseDiscounts.map (·.label) ++ ["June"]
def leaseholdPayment : Rule :=
  { leaseholdValue with
    fn := "FloridaLeaseholdTaxPayment", title := "Lease of government property: tax after early payment discount", cite := "Rule 12C-2.005(1)(a)3., F.A.C."
    doc := "what to pay for the annual intangible tax on a lease of government property: the tax less 4% in January or February, 3% in March, 2% in April, 1% in May and nothing in June. The discount is that of the month in which both the return and the payment have been made."
    inputs := [amt "tax" "Annual tax before discount", choice "month" "Month of payment; for mail the postmark counts, or without one the date beside the signature or the day of delivery" leaseMonths,
      choice "returnMonth" "Month in which the return was filed, counted the same way" leaseMonths]
    body := .letE "later" (.max (v 1) (v 2)) <| .letE "discount" (.ifEq (v 3) 4 0 (pickE (v 3) 0 (headItem leaseDiscounts) leaseDiscounts.tail)) <| v 0 - atRate (v 0) (v 4) }

/-- **Paying the lease tax early saves 4, 3, 2, 1 or 0 percent, and waiting never saves money.**
Law: Rule 12C-2.005(1)(a)3.: "4% during January and February; 3% during March; 2% during April; 1% during May; No discount during June", each "when the return and payment are postmarked or delivered to the Department on or before the last day of the month".
Says: the amount to pay is the tax less the nearest cent to 4, 3, 2, 1 or 0 percent of it, by the later of the two months, and it never falls from one period to the next. $100.00 paid in May with a return filed in June has no discount.
Why: the discount comes off the tax after the $60 test, which the rule makes "before discount". A tax of $60.00 paid in January is $57.60 and still due. -/
theorem leaseholdPayment_correct (x : Int) (hx : 0 ≤ x) (p r : Int) (n : Nat) (h : n < 5) (hn : max p r = n) :
    Nearest (x - leaseholdPayment.run [x, p, r]) (x * ((4 - n) * 1000)) 100000 ∧ (n < 4 → leaseholdPayment.run [x, p, r] ≤ leaseholdPayment.run [x, n + 1, n + 1]) ∧
    leaseholdPayment.run [6000, 0, 0] = 5760 ∧ leaseholdPayment.run [10000, 3, 4] = 10000 ∧ leaseholdPayment.run [10000, 3, 3] = 9900 := by
  have e (p r : Int) : leaseholdPayment.run [x, p, r] =
      x - (x * (if max p r = 4 then 0 else if max p r = 0 then 4000 else if max p r = 1 then 3000 else if max p r = 2 then 2000 else 1000) + 100000 / 2) / 100000 := rfl
  rw [e, e, hn, show max ((n : Int) + 1) (n + 1) = n + 1 by omega]
  unfold Nearest
  refine ⟨?_, ?_, by decide +kernel, by decide +kernel, by decide +kernel⟩ <;> rcases n with _ | _ | _ | _ | _ | n <;> simp_all <;> omega

/-- Running numerator of 1/1.0475 + ... + 1/1.0475^n over the denominator 419^n, since 1/1.0475 = 400/419. -/
def annuityRows : Nat → Nat → Nat → Nat → List (Nat × Nat)
  | 0, _, _, _ => []
  | k + 1, num, p, den => (num * 419 + p * 400, den * 419) :: annuityRows k (num * 419 + p * 400) (p * 400) (den * 419)

/-- Half-up to four decimals, held per 100,000 like the factors. -/
def fourDecimals (x : Nat × Nat) : Int := ((2 * x.1 * 10000 + x.2) / (2 * x.2) : Nat) * 10

/-- **All 100 published lease factors are the present value of $1 a year at 4.75%.**
Law: Rule 12C-2.010(1)(a)4.: factors "are based on the Federal Reserve discount rate - Atlanta - on the last business day of the preceding year, plus one percent"; TIP 26C02-01 prints 100 of them for 2026.
Says: for every n from 1 to 100, the printed factor equals 1/1.0475 + 1/1.0475² + ... + 1/1.0475ⁿ, rounded half up to four decimals. The arithmetic is exact, with whole numbers of up to 260 digits.
Why: the table is copied by hand into this file. Recomputing all of it from the one interest rate in its heading rules out both a copying error and a printing error. -/
theorem leaseFactors_present_value :
    valuationRate.value = 4750 ∧ 419 * 100000 = 400 * (100000 + valuationRate.value) ∧ leaseFactors.length = 100 ∧
    leaseFactors.map (·.value) = (annuityRows 100 0 1 1).map fourDecimals := by decide +kernel

theorem leaseholdValue_eval (x y : Int) : leaseholdValue.run [x, y] = halfUp.run [x * pickV y 1 (headItem leaseFactors) leaseFactors.tail, 100000] := by
  have h := eval_pick [y] (v 0) leaseFactors.tail 1 (headItem leaseFactors)
  show halfUp.run [x * eval [y] (pickE (v 0) 1 (headItem leaseFactors) leaseFactors.tail), 100000] = _
  rw [h]; rfl

/-- **Lease value: rent times the factor for the years remaining.**
Law: Rule 12C-2.010(1)(a): value is found "by valuing the lease payments for the remaining term of the lease".
Says: for a lease with n + 1 years left (n from 0 to 99), the value is the nearest cent to yearly rent times printed factor number n + 1.
Why: reading a table of 100 lines one line off is the likely error; the theorem ties the years to the line. -/
theorem leaseholdValue_correct (x : Int) (n : Nat) (h : n < (headItem leaseFactors :: leaseFactors.tail).length) :
    Nearest (leaseholdValue.run [x, 1 + n]) (x * ((headItem leaseFactors :: leaseFactors.tail)[n]).value) 100000 := by
  rw [leaseholdValue_eval, pickV_get _ _ _ n h]
  exact halfUp_nearest _ _ (by decide)

/-- **The $60 minimum is a cliff: $59.99 of tax is forgiven, $60.00 is due in full.**
Law: Rule 12C-2.005(1)(b): "When the tax due, before discount, is less than $60 ... no tax is due."; Rule 12C-2.010(1)(a)6.: in a final period of less than a year "the tax apportioned based on the number of months during the year that the lease is in effect".
Says: let k be the months of the lease in the year if this is its last one, and 12 otherwise. The tax is the nearest cent to 0.5 mill of the value times k / 12 if that reaches $60.00, and otherwise zero. For a whole year that happens at a value of
$119,990.00. A rent of $400,000 with six months left bears $95.47, not $190.94; a rent of $200,000 with six months left would bear $47.74, so nothing is due.
Why: it is a threshold, not an exemption. One more dollar of rent can turn a zero bill into $60. The earlier version charged a whole year for a lease that ends in June.
Limits: two readings are assumptions. The $60 test is applied to the tax for the months, and to the tax rounded to the cent: at a value of $119,990.43 the exact tax is $59.9952, and the rule charges $60.00. The text says only "the tax due". -/
theorem leaseholdTax_cliff (x y m k : Int) (hk : k = if y = 1 then m else 12) :
    (leaseholdTax.run [x, y, m] = 0 ∨ 6000 ≤ leaseholdTax.run [x, y, m]) ∧
    (12 * 11999000 ≤ leaseholdValue.run [x, y] * k → Nearest (leaseholdTax.run [x, y, m]) (leaseholdValue.run [x, y] * k * 50) (12 * 100000)) ∧
    (leaseholdValue.run [x, y] * k < 12 * 11999000 → leaseholdTax.run [x, y, m] = 0) ∧ leaseholdTax.run [20000000, 1, 6] = 0 ∧ leaseholdTax.run [40000000, 1, 6] = 9547 ∧ leaseholdTax.run [40000000, 1, 12] = 19094 := by
  have e : leaseholdTax.run [x, y, m] = if 6000 ≤ (leaseholdValue.run [x, y] * (if y = 1 then m else 12) * 50 + 1200000 / 2) / 1200000 then
    (leaseholdValue.run [x, y] * (if y = 1 then m else 12) * 50 + 1200000 / 2) / 1200000 else 0 := rfl
  rw [e, ← hk]; unfold Nearest
  generalize leaseholdValue.run [x, y] * k = z
  refine ⟨by split <;> omega, fun h => ?_, fun h => ?_, by decide +kernel, by decide +kernel, by decide +kernel⟩
  · rw [ite_eq_left (by omega)]; omega
  · rw [ite_eq_right (by omega)]

/-! ## Library lists -/

/-- **Each table of divisors and rates belongs to its own kind of business, and dry-cleaning is taxed at 2%.**
Law: Rules 12A-15.010(1)(b), 12A-15.011(1)(b) and (2)(b), 12A-15.012(2) and (3), F.A.C., rows "1%"; s. 212.12(2)(b); s. 376.70(1) ("2 percent").
Says: worked amounts on $1,000.00, written from the printed 1% rows and not from the constants. Tax contained in the receipts: $47.62 for amusement machines (divisor 1.050), $67.69 for vended food (1.0726), $69.68 for other vended goods (1.0749),
$69.85 for concession stands (1.0751), $68.03 for package stores (1.0730) and $69.85 for bars (1.0751). Tax added to the receipts: $73.00 for package stores and $75.10 for bars. Dry-cleaning tax: $20.00. Undisclosed sales tax: $100 for one period, $500 for seven.
Why: these rules share proofs that hold for any table. They would accept a snack machine computed with the divisor of a slot machine. The need was found by planting such faults (bench/mutation). -/
theorem salesMore_rates :
    amusement.rule.run [100000, 4] = 4762 ∧ vendingFood.rule.run [100000, 4] = 6769 ∧ vendingOther.rule.run [100000, 4] = 6968 ∧ concession.rule.run [100000, 4] = 6985 ∧
    packageIncluded.rule.run [100000, 4] = 6803 ∧ mixedIncluded.rule.run [100000, 4] = 6985 ∧ packageTax.rule.run [100000, 4] = 7300 ∧ mixedTax.rule.run [100000, 4] = 7510 ∧ dryCleaning.rule.run [100000] = 2000 ∧
    ([1, 7].map fun p => salesHidden.rule.run [100000, p]) = [10000, 50000] := by decide +kernel

/-- **Official example: a $7,500 vehicle bought in Alabama and brought to Florida owes $250.**
Law: Rule 12A-15.0035(5)(d)2., Fla. Admin. Code (florida/rules/12A-15.0035.txt): "The amount of tax due prior to deducting the like tax paid in Alabama is $475 [($7,500 x .06) + ($5,000 x .005)]", "A credit of $225 tax paid in Alabama will be allowed", "The purchaser is required to pay $250 in tax and surtax due".
Says: with a price of $7,500, a county surtax of one half percent and $225 paid to Alabama, the tax before the credit is $475 and the use tax is $250.
Why: the inputs and both results are copied from the rule. The example shows two things at once: the surtax stops at $5,000, and Alabama's local tax counts toward the credit although it is larger than the Florida surtax.
Limits: the vehicle came to Florida within 6 months. After 6 months the rule presumes that it was not bought for use here. -/
theorem useTax_official : salesTax.run [750000, 500, 1] = 47500 ∧ useTax.run [750000, 500, 1, 22500] = 25000 := by decide +kernel

def salesMoreRules : List Rule :=
  [useTax, serviceTax, cashTotal, cashChange, lateSalesPenalty, salesHidden.rule] ++ includedAll.map (·.rule) ++
  [packageTax.rule, mixedTax.rule, electricity, mobileHome, boatTax, commercialRent, remoteSeller, carSurcharge, tires.rule, batteries, wireless.rule, dryCleaning.rule, leaseFactor, leaseholdValue, leaseholdTax,
   leaseholdPayment]
def salesMoreParams : List Param :=
  [useRate, warrantyRate, servicesRate, transientRate, parkingRate, admissionsRate, nickel, latePenaltyRate, latePenaltyLeast, hiddenRate, hiddenCeiling, amusementRate] ++
  (amusementDivisors ++ vendingFoodDivisors ++ vendingOtherDivisors ++ concessionDivisors ++ packageDivisors ++ mixedDivisors ++ packageRates ++ mixedRates).flatMap Item.params ++
  [powerSales, powerGross, powerCombined, mobileHomeRate, boatSaleCap, boatRepairCap, oldRentRate, remoteThreshold, carPerDay, peerPerDay, memberPerUse, memberPerDay, carMaxDays, carDayHours,
   tireFee, batteryFee, wirelessFee, dryCleanRate, leaseholdRate, leaseholdLeast, valuationRate] ++ (leaseFactors ++ leaseDiscounts).flatMap Item.params

example : salesMoreRules.all (·.safe) = true := by decide +kernel
end TaxKernel.Florida
