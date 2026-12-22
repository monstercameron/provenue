import TaxKernel.Common
/-!
# Rule families

Many taxes have the same shape: a percentage of an amount, or so much per gallon. Each family has one constructor and one set of theorems, proved for every
possible member. They are about the arithmetic. That a member stores the rate of the law is a statement of its own, with the rate as a number (`FlatRates.lean` and next to the rules).
-/
namespace TaxKernel


/-- A percentage of an amount. -/
structure Flat where
  fn : String
  title : String
  jur : String
  cat : String
  records : List String
  cite : String
  doc : String
  input : Input
  rate : Param
  /-- facts the rule does not test, see `Rule.conditions` -/
  conditions : List Condition := []

def Flat.rule (f : Flat) : Rule :=
  { fn := f.fn, title := f.title, jur := f.jur, cat := f.cat, records := f.records, cite := f.cite, doc := f.doc, conditions := f.conditions
    inputs := [f.input], body := atRate (v 0) f.rate }

/-- An amount per unit: gallons, tons, employees. The unit rate is in millionths of a dollar so that rates such as $0.194 are exact. -/
structure PerUnit where
  fn : String
  title : String
  jur : String
  cat : String
  records : List String
  cite : String
  doc : String
  input : Input
  rate : Param
  /-- facts the rule does not test, see `Rule.conditions` -/
  conditions : List Condition := []

/-- Millionths of a dollar in one cent. -/
def ucentsPerCent : Param :=
  { name := "microsPerCent", value := 10000, unit := "scale", shown := "", cite := "", source := "", quote := "" }

def PerUnit.rule (f : PerUnit) : Rule :=
  { fn := f.fn, title := f.title, jur := f.jur, cat := f.cat, records := f.records, cite := f.cite, doc := f.doc, conditions := f.conditions
    inputs := [f.input], body := halfUp.app [v 0 * f.rate, ucentsPerCent] }

/-- So much on each $100 "or fraction thereof". -/
structure PerHundred where
  fn : String
  title : String
  jur : String
  cat : String
  records : List String
  cite : String
  doc : String
  input : Input
  rate : Param
  /-- facts the rule does not test, see `Rule.conditions` -/
  conditions : List Condition := []

/-- $100 in cents. -/
def hundredDollars : Param :=
  { name := "hundredDollars", value := 10000, unit := "scale", shown := "", cite := "", source := "", quote := "" }

def PerHundred.rule (f : PerHundred) : Rule :=
  { fn := f.fn, title := f.title, jur := f.jur, cat := f.cat, records := f.records, cite := f.cite, doc := f.doc, conditions := f.conditions
    inputs := [f.input], body := ceilDiv.app [v 0, hundredDollars] * f.rate }

theorem Flat.eval (f : Flat) (x : Int) : f.rule.run [x] = (x * f.rate.value + 100000 / 2) / 100000 := rfl
theorem PerUnit.eval (f : PerUnit) (x : Int) : f.rule.run [x] = (x * f.rate.value + 10000 / 2) / 10000 := rfl
theorem PerHundred.eval (f : PerHundred) (x : Int) : f.rule.run [x] = (x + (10000 - 1)) / 10000 * f.rate.value := rfl

/-- **Arithmetic of flat-rate taxes: the stored rate times the amount, to the nearest cent.**
Law: none. This is a lemma about arithmetic; the citation of each member supports its rate, not this theorem.
Says: for every amount, the result is the unique whole number of cents nearest to amount times the rate that the member stores, halves up.
Why: one proof of the rounding covers every present and future member.
Limits: it does not say that the stored rate is the legal one. A member that stores 10% where the law says 20% satisfies it too. Each member needs a statement with its own rate as a number; most are in `FlatRates.lean`. -/
theorem Flat.correct (f : Flat) (x : Int) : Nearest (f.rule.run [x]) (x * f.rate.value) 100000 :=
  halfUp_nearest (x * f.rate.value) 100000 (by decide)

/-- **Flat-rate taxes are never negative and grow with the amount.**
Law: none; a sanity property of any percentage tax.
Says: a non-negative amount gives a non-negative tax, and a larger amount never gives a smaller tax.
Why: these are the two properties published studies of tax software test for ("metamorphic" properties); here they are proved for all inputs. -/
theorem Flat.nonneg_mono (f : Flat) (hr : 0 ≤ f.rate.value) (x y : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    0 ≤ f.rule.run [x] ∧ f.rule.run [x] ≤ f.rule.run [y] := by
  rw [Flat.eval, Flat.eval]
  have h1 : 0 ≤ x * f.rate.value := Int.mul_nonneg hx hr
  have h2 : x * f.rate.value ≤ y * f.rate.value := Int.mul_le_mul_of_nonneg_right h hr
  omega

/-- **Splitting an invoice moves a flat-rate tax by at most one cent.**
Law: Florida s. 212.12(10)(b) lets a dealer round per item or per invoice; other flat taxes are silent.
Says: tax on a + b differs from tax on a plus tax on b by no more than one cent.
Why: shows that splitting transactions is not a way to avoid (or be overcharged) tax, and quantifies the choice that Florida law leaves open. -/
theorem Flat.split (f : Flat) (a b : Int) :
    f.rule.run [a] + f.rule.run [b] - 1 ≤ f.rule.run [a + b] ∧ f.rule.run [a + b] ≤ f.rule.run [a] + f.rule.run [b] + 1 := by
  simp only [Flat.eval, Int.add_mul]
  omega

/-- **Every per-unit tax is its rate times the quantity, to the nearest cent.**
Law: the citation carried by each member.
Says: quantity times unit rate, rounded once, halves up. Rates are held in millionths of a dollar, so rates like 18.4 cents or $1.0725 are exact.
Why: rounding the unit rate itself to cents (for example 18 cents for 18.4) is a real source of error in fuel and excise software. -/
theorem PerUnit.correct (f : PerUnit) (x : Int) : Nearest (f.rule.run [x]) (x * f.rate.value) 10000 :=
  halfUp_nearest (x * f.rate.value) 10000 (by decide)

/-- **Per-unit taxes are never negative and grow with the quantity.**
Law: none; sanity property.
Says: as for flat-rate taxes.
Why: as for flat-rate taxes. -/
theorem PerUnit.nonneg_mono (f : PerUnit) (hr : 0 ≤ f.rate.value) (x y : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    0 ≤ f.rule.run [x] ∧ f.rule.run [x] ≤ f.rule.run [y] := by
  rw [PerUnit.eval, PerUnit.eval]
  have h1 : 0 ≤ x * f.rate.value := Int.mul_nonneg hx hr
  have h2 : x * f.rate.value ≤ y * f.rate.value := Int.mul_le_mul_of_nonneg_right h hr
  omega

/-- **"On each $100 or fraction thereof": a started hundred counts in full.**
Law: Florida s. 201.02(1)(a) and s. 201.08(1): "for each $100 or fractional part thereof".
Says: the tax is the rate times the number of hundreds, where that number is the amount divided by $100 rounded up.
Why: multiplying by a percentage instead (0.7% rather than 70 cents per started $100) is the standard mistake with stamp taxes; it undercharges by up to one unit rate. -/
theorem PerHundred.correct (f : PerHundred) (x : Int) :
    ∃ k, Ceil k x 10000 ∧ f.rule.run [x] = k * f.rate.value :=
  ⟨ceilDiv.run [x, 10000], ceilDiv_ceil x 10000 (by decide), rfl⟩

/-- **The rounding-up in "$100 or fraction thereof" costs less than one unit rate.**
Law: same.
Says: the tax is at least rate × amount / $100 and exceeds it by less than one unit rate.
Why: bounds the difference between the stamp-tax wording and a plain percentage. -/
theorem PerHundred.bounds (f : PerHundred) (hr : 0 ≤ f.rate.value) (x : Int) :
    x * f.rate.value ≤ 10000 * f.rule.run [x] ∧ 10000 * f.rule.run [x] ≤ (x + 9999) * f.rate.value := by
  obtain ⟨k, hk, e⟩ := f.correct x
  rw [e]; unfold Ceil at hk
  have h1 : x * f.rate.value ≤ (10000 * k) * f.rate.value := Int.mul_le_mul_of_nonneg_right (by omega) hr
  have h2 : (10000 * k) * f.rate.value ≤ (x + 9999) * f.rate.value := Int.mul_le_mul_of_nonneg_right (by omega) hr
  rw [Int.mul_assoc] at h1 h2
  exact ⟨h1, h2⟩

end TaxKernel
