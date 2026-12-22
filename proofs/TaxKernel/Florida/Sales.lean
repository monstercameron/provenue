import TaxKernel.Families
/-!
# Florida sales and use tax with the county surtax

Law: s. 212.05 (6% state tax), s. 212.054 and 212.055 (discretionary county surtax, $5,000 limit per item), s. 212.12(1) (collection allowance), s. 212.12(10) (rounding algorithm
and, once cents are no longer minted, rounding of cash to the nickel).
-/
namespace TaxKernel.Florida
open TaxKernel

def ch212 : String := "florida/statutes/txt/ch212.txt"
def salesRate : Param := ⟨"flSalesTaxRate", 6000, "rate", "6 percent", "s. 212.05(1)(a)1.a., Fla. Stat. (2026)", ch212,
  "At the rate of 6 percent of the sales price of each item or article of tangible personal property when sold at retail in this state"⟩
def surtaxItemLimit : Param := ⟨"flSurtaxItemLimit", 500000, "cents", "$5,000", "s. 212.054(2)(b)1., Fla. Stat. (2026)", ch212,
  "The sales amount above $5,000 on any item of tangible personal property shall not be subject to the surtax."⟩
def allowanceRate : Param := ⟨"flCollectionAllowanceRate", 2500, "rate", "2.5 percent", "s. 212.12(1)(a), Fla. Stat. (2026)", ch212,
  "shall be allowed 2.5 percent of the amount of the tax due, accounted for, and remitted to the department in the form of a deduction"⟩
def allowanceLimit : Param := ⟨"flCollectionAllowanceLimit", 120000, "cents", "$1,200", "s. 212.12(1)(a), Fla. Stat. (2026)", ch212,
  "for the reporting period exceeds $1,200, an allowance is not allowed for all amounts in excess of $1,200"⟩

def salesInputs : List Input :=
  [ amt "price" "Taxable sales price of the item, service or rental",
    ⟨"surtaxRate", "rate", 0, 2500, "County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%)"⟩,
    ⟨"singleItem", "flag", 0, 1, "1 if this is a single item of tangible personal property, or items normally sold in bulk or as one working unit, so the surtax stops at $5,000; 0 for services, rentals and admissions"⟩ ]

/-- State tax and surtax are added before rounding, because the dealer applies the algorithm to the tax due, not to each rate. -/
def salesTax : Rule :=
  { fn := "FloridaSalesTax", title := "Florida sales tax with county surtax", jur := "florida", cat := "sales"
    records := ["fl-sales-tax-general", "fl-discretionary-surtax", "mdc-discretionary-sales-surtax"], cite := "ss. 212.05(1)(a), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)"
    doc := "sales tax to collect on one sale: 6% state tax on the whole price plus the county surtax, which on a single item of tangible property applies only to the first $5,000. Rounded once by the statutory algorithm."
    inputs := salesInputs
    body :=
      .letE "surtaxed" (.ifEq (v 2) 1 (.min (v 0) surtaxItemLimit) (v 0)) <|
      halfUp.app [v 0 * salesRate + v 3 * v 1, rateScale] }

def salesTaxState : Rule :=
  { salesTax with
    fn := "FloridaSalesTaxStatePart", title := "State part of the sales tax"
    doc := "the state's 6% part of the tax on one sale, rounded by the statutory algorithm."
    inputs := [amt "price" "Taxable sales price of the item, service or rental"], body := atRate (v 0) salesRate }

/-- What is left goes to the county, so the two parts always add up to what the customer paid. -/
def salesTaxCounty : Rule :=
  { salesTax with
    fn := "FloridaSalesTaxCountyPart", title := "County part of the sales tax"
    doc := "the county surtax part of the tax on one sale: tax collected less the state's part."
    body := salesTax.app [v 0, v 1, v 2] - salesTaxState.app [v 0] }

def collectionAllowance : Rule :=
  { fn := "FloridaCollectionAllowance", title := "Sales tax collection allowance", jur := "florida", cat := "sales"
    records := ["fl-sales-collection-allowance"], cite := "s. 212.12(1)(a), Fla. Stat. (2026)"
    doc := "the discount a dealer keeps for filing and paying electronically and on time: 2.5% of the first $1,200 of tax due in the period."
    inputs := [amt "taxDue" "Sales tax due for the reporting period"]
    body := atRate (.min (v 0) allowanceLimit) allowanceRate }

/-- **Florida's rounding algorithm is rounding half up.**
Law: s. 212.12(10)(a): "carried to the third decimal place" and "rounds up to the next cent whenever the third decimal place is greater than four".
Says: cutting the tax off after the third decimal and then looking at that digit gives the same cent as rounding the exact tax half up, for every amount and rate.
Why: the statute describes a procedure on digits; the kernel uses one integer division. Without this theorem the claim that they agree would be an assumption, and
the cut-off step looks as if it could lose something. -/
theorem statutory_rounding (n : Int) :
    (let tenths := n * 10 / 100000
     if 4 < tenths % 10 then tenths / 10 + 1 else tenths / 10) = halfUp.run [n, 100000] := by
  show (if 4 < n * 10 / 100000 % 10 then n * 10 / 100000 / 10 + 1 else n * 10 / 100000 / 10) = (n + 100000 / 2) / 100000
  omega

theorem salesTax_eval (p r s : Int) : salesTax.run [p, r, s] =
    halfUp.run [p * 6000 + (if s = 1 then min p 500000 else p) * r, 100000] := rfl

/-- **Sales tax: 6% on everything, county surtax on the first $5,000 of an item.**
Law: s. 212.05(1)(a)1.a. (6 percent); s. 212.054(2)(b)1. ("The sales amount above $5,000 on any item of tangible personal property shall not be subject to the surtax").
Says: the tax is 6% of the price plus the surtax rate times the surtaxed amount, rounded once. The surtaxed amount is capped at $5,000 only for a single item of tangible property.
Why: correctness statement. Three things go wrong in practice: capping the state tax too, capping services, and rounding the two taxes separately.
Limits: whether goods count as "a single item" (sets, bulk sales) is a legal judgement made before calling the rule. -/
theorem salesTax_correct (p r s : Int) :
    Nearest (salesTax.run [p, r, s]) (p * 6000 + (if s = 1 then min p 500000 else p) * r) 100000 :=
  halfUp_nearest (p * 6000 + (if s = 1 then min p 500000 else p) * r) 100000 (by decide)

/-- **State part plus county part equals what the customer paid.**
Law: s. 212.054(4) requires the surtax to be accounted for separately.
Says: the two parts sum to the collected tax, to the cent, and the county part is never negative.
Why: two separately rounded taxes can add up to a cent more or less than the combined tax. Defining the county part as the remainder makes the books balance by construction; this proves it. -/
theorem salesTax_split (p r s : Int) (hp : 0 ≤ p) (hr : 0 ≤ r) :
    salesTaxState.run [p] + salesTaxCounty.run [p, r, s] = salesTax.run [p, r, s] ∧ 0 ≤ salesTaxCounty.run [p, r, s] := by
  have e : salesTaxCounty.run [p, r, s] = salesTax.run [p, r, s] - salesTaxState.run [p] := rfl
  refine ⟨by omega, ?_⟩
  rw [e, salesTax_eval]
  show 0 ≤ (p * 6000 + (if s = 1 then min p 500000 else p) * r + 100000 / 2) / 100000 - (p * 6000 + 100000 / 2) / 100000
  have : 0 ≤ (if s = 1 then min p 500000 else p) * r := Int.mul_nonneg (by split <;> omega) hr
  omega

/-- **The surtax on one item never exceeds the surtax on $5,000.**
Law: s. 212.054(2)(b)1.
Says: for a single item, the county part is at most $5,000 times the rate, plus one cent from rounding. In Miami-Dade (1%) that is $50.01.
Why: the limit is the reason the rule has a flag, and a car or machine sale is where getting it wrong costs real money. -/
theorem surtax_cap (p r : Int) (hr : 0 ≤ r) :
    100000 * salesTaxCounty.run [p, r, 1] ≤ 500000 * r + 100000 := by
  have e : salesTaxCounty.run [p, r, 1] =
    (p * 6000 + min p 500000 * r + 100000 / 2) / 100000 - (p * 6000 + 100000 / 2) / 100000 := rfl
  rw [e]
  have : min p 500000 * r ≤ 500000 * r := Int.mul_le_mul_of_nonneg_right (by omega) hr
  omega

/-- **A higher price never means less tax.**
Law: none; sanity property.
Says: sales tax is non-decreasing in the price, including across the $5,000 limit.
Why: the limit changes the slope of the tax; a coding error there would show up as a drop. -/
theorem salesTax_mono (p q r s : Int) (hr : 0 ≤ r) (h : p ≤ q) : salesTax.run [p, r, s] ≤ salesTax.run [q, r, s] := by
  rw [salesTax_eval, salesTax_eval]
  apply halfUp_mono (by decide)
  have : (if s = 1 then min p 500000 else p) * r ≤ (if s = 1 then min q 500000 else q) * r :=
    Int.mul_le_mul_of_nonneg_right (by split <;> omega) hr
  omega

/-- **Collection allowance: 2.5% of the first $1,200, so never more than $30.**
Law: s. 212.12(1)(a).
Says: the allowance is 2.5% of min(tax due, $1,200) to the nearest cent, and is at most $30.
Why: the statute never states $30; Department of Revenue forms do. Deriving it checks both constants.
Limits: conditional on electronic filing and payment on time, which the caller must know. -/
theorem allowance_correct (t : Int) :
    Nearest (collectionAllowance.run [t]) (min t 120000 * 2500) 100000 ∧ collectionAllowance.run [t] ≤ 3000 := by
  show Nearest ((min t 120000 * 2500 + 100000 / 2) / 100000) _ _ ∧ (min t 120000 * 2500 + 100000 / 2) / 100000 ≤ 3000
  unfold Nearest; omega

def salesRules : List Rule := [salesTax, salesTaxState, salesTaxCounty, collectionAllowance]
def salesParams : List Param := [salesRate, surtaxItemLimit, allowanceRate, allowanceLimit]
end TaxKernel.Florida
