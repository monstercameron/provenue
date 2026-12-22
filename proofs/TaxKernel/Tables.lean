import TaxKernel.Families
/-!
# Rule families with a choice

Three more shapes that cover most excise taxes, local rate tables and late penalties. As in `Families.lean`, each has one set of theorems for all members.

* `Rated`: amount or quantity times a rate picked from a table by category. A rate may have several statutory parts (state part + county part + ...).
* `Late`: a percentage of the tax for each started period of lateness, up to a maximum number of periods.
* `Included`: the tax hidden in a price that includes it.
-/
namespace TaxKernel

/-- One line of a rate table. Its rate is `first` plus everything in `more`, each with its own citation. -/
structure Item where
  label : String
  first : Param
  more : List Param := []

def sumE (e : Expr) : List Param → Expr
  | [] => e
  | p :: ps => sumE (e + p.e) ps
def sumV (n : Int) : List Param → Int
  | [] => n
  | p :: ps => sumV (n + p.value) ps
def Item.e (i : Item) : Expr := sumE i.first i.more
/-- The rate of a line: the sum of its parts. -/
def Item.value (i : Item) : Int := sumV i.first.value i.more

/-- Pick a line by its position; the last line is used for the last choice. -/
def pickE (s : Expr) (k : Int) (i : Item) : List Item → Expr
  | [] => i.e
  | j :: js => .ifEq s (.lit k) i.e (pickE s (k+1) j js)
def pickV (s k : Int) (i : Item) : List Item → Int
  | [] => i.value
  | j :: js => if s = k then i.value else pickV s (k+1) j js

theorem eval_sum (ρ : Env) : ∀ (ps : List Param) (e : Expr) (n : Int), eval ρ e = n → eval ρ (sumE e ps) = sumV n ps
  | [], _, _, h => h
  | p :: ps, e, n, h => eval_sum ρ ps (e + p.e) (n + p.value) (by show eval ρ e + p.value = _; rw [h])
theorem Item.eval (ρ : Env) (i : Item) : TaxKernel.eval ρ i.e = i.value := eval_sum ρ i.more i.first i.first.value rfl
theorem eval_pick (ρ : Env) (s : Expr) : ∀ (is : List Item) (k : Int) (i : Item), eval ρ (pickE s k i is) = pickV (eval ρ s) k i is
  | [], _, i => i.eval ρ
  | j :: js, k, i => by
    show (if eval ρ s = k then eval ρ i.e else eval ρ (pickE s (k+1) j js)) = _
    rw [i.eval, eval_pick ρ s js (k+1) j]; rfl

/-- Picking position `n` of a table gives exactly line `n`. -/
theorem pickV_get : ∀ (is : List Item) (k : Int) (i : Item) (n : Nat) (h : n < (i :: is).length), pickV (k + n) k i is = ((i :: is)[n]).value
  | [], k, i, n, h => by have : n = 0 := by simpa using h
                         subst this; rfl
  | j :: js, k, i, 0, _ => by simp [pickV]
  | j :: js, k, i, n+1, h => by
    have h' : n < (j :: js).length := by simpa using h
    have := pickV_get js (k+1) j n h'
    show (if k + ((n+1 : Nat) : Int) = k then i.value else pickV (k + ((n+1 : Nat) : Int)) (k+1) j js) = _
    rw [ite_eq_right (by omega), show k + ((n+1 : Nat) : Int) = k + 1 + n by omega, this]; rfl

theorem pickV_bounds {lo hi : Int} : ∀ (is : List Item) (s k : Int) (i : Item), (∀ j ∈ i :: is, lo ≤ j.value ∧ j.value ≤ hi) →
    lo ≤ pickV s k i is ∧ pickV s k i is ≤ hi
  | [], _, _, i, h => h i (List.mem_singleton.2 rfl)
  | j :: js, s, k, i, h => by
    show lo ≤ (if s = k then i.value else pickV s (k+1) j js) ∧ (if s = k then i.value else pickV s (k+1) j js) ≤ hi
    split
    · exact h i List.mem_cons_self
    · exact pickV_bounds js s (k+1) j fun x hx => h x (List.mem_cons_of_mem _ hx)

/-- Input holding a position in a table. The labels go to the generated documentation and to the portal. -/
def choice (name doc : String) (labels : List String) : Input :=
  ⟨name, "choice:" ++ ",".intercalate labels, 0, labels.length - 1, doc⟩

/-- Amount (cents) or quantity times a rate picked by category, divided by `per` and rounded to the nearest cent. `per` is `rateScale` for percentages of an amount,
`ucentsPerCent` for whole units at a dollar rate, `ucentsPerCentHundredths` for quantities given in hundredths of a unit. -/
structure Rated where
  fn : String
  title : String
  jur : String
  cat : String
  records : List String
  cite : String
  doc : String
  input : Input
  /-- name and description of the category input -/
  kind : String × String
  first : Item
  rest : List Item
  per : Param
  /-- facts the rule does not test, see `Rule.conditions` -/
  conditions : List Condition := []

/-- For quantities in hundredths of a unit (gallons, tons, barrels): 100 × 10,000. -/
def ucentsPerCentHundredths : Param :=
  { name := "microsPerCentHundredths", value := 1000000, unit := "scale", shown := "", cite := "", source := "", quote := "" }

def Rated.items (f : Rated) : List Item := f.first :: f.rest
def Rated.rule (f : Rated) : Rule :=
  { fn := f.fn, title := f.title, jur := f.jur, cat := f.cat, records := f.records, cite := f.cite, doc := f.doc, conditions := f.conditions
    inputs := [f.input, choice f.kind.1 f.kind.2 (f.items.map (·.label))]
    body := .letE "unitRate" (pickE (v 1) 0 f.first f.rest) (halfUp.app [v 0 * v 2, f.per]) }

/-- Constants used by a table. -/
def Item.params (i : Item) : List Param := i.first :: i.more
def Rated.params (f : Rated) : List Param := f.items.flatMap Item.params

theorem Rated.eval (f : Rated) (x s : Int) :
    f.rule.run [x, s] = halfUp.run [x * pickV s 0 f.first f.rest, f.per.value] := by
  have h := eval_pick [x, s] (v 1) f.rest 0 f.first
  show halfUp.run [x * TaxKernel.eval [x, s] (pickE (v 1) 0 f.first f.rest), f.per.value] = _
  rw [h]; rfl

/-- **Table-rate taxes: the chosen line's rate times the amount, to the nearest cent.**
Law: the citations carried by each line of the table.
Says: for category number n, the tax is the unique whole number of cents nearest to amount times the rate of line n, where that rate is the sum of its cited parts.
Why: the two things that can go wrong with a rate table are reading the wrong line and rounding the parts separately. Both are excluded for every table at once.
Limits: that the business picked the right category is outside the kernel. -/
theorem Rated.correct (f : Rated) (hp : 0 < f.per.value) (x : Int) (n : Nat) (h : n < f.items.length) :
    Nearest (f.rule.run [x, n]) (x * (f.items[n]).value) f.per.value := by
  have hg := pickV_get f.rest 0 f.first n h
  rw [Int.zero_add] at hg
  rw [Rated.eval, hg]
  exact halfUp_nearest _ _ hp

/-- **Table-rate taxes are never negative and grow with the amount.**
Law: none; sanity property.
Says: in any category, a non-negative amount gives a non-negative tax and a larger amount never gives a smaller one.
Why: as for flat-rate taxes. -/
theorem Rated.nonneg_mono (f : Rated) (hp : 0 < f.per.value) (hr : ∀ i ∈ f.items, 0 ≤ i.value) (x y s : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    0 ≤ f.rule.run [x, s] ∧ f.rule.run [x, s] ≤ f.rule.run [y, s] := by
  have hb : 0 ≤ pickV s 0 f.first f.rest := by
    have hi : ∀ (l : List Item), ∃ M : Int, ∀ j ∈ l, j.value ≤ M := by
      intro l; induction l with
      | nil => exact ⟨0, by simp⟩
      | cons a t ih =>
        obtain ⟨M, hM⟩ := ih
        refine ⟨max a.value M, fun j hj => ?_⟩
        rcases List.mem_cons.1 hj with rfl | hj
        · omega
        · have := hM j hj; omega
    obtain ⟨M, hM⟩ := hi (f.first :: f.rest)
    exact (pickV_bounds f.rest s 0 f.first fun j hj => ⟨hr j hj, hM j hj⟩).1
  rw [Rated.eval, Rated.eval]
  refine ⟨?_, halfUp_mono hp (Int.mul_le_mul_of_nonneg_right h hb)⟩
  show 0 ≤ (x * pickV s 0 f.first f.rest + f.per.value / 2) / f.per.value
  have := Int.mul_nonneg hx hb
  exact Int.ediv_nonneg (by omega) (by omega)

/-- So much percent of the tax for each started period of lateness, for at most `most` periods. -/
structure Late where
  fn : String
  title : String
  jur : String
  records : List String
  cite : String
  doc : String
  period : Input
  rate : Param
  /-- the statutory ceiling, as a rate -/
  ceiling : Param

def Late.rule (f : Late) : Rule :=
  { fn := f.fn, title := f.title, jur := f.jur, cat := "penalty", records := f.records, cite := f.cite, doc := f.doc
    inputs := [amt "tax" "Tax that was due and not paid on time", f.period]
    body := atRate (v 0) (.min (v 1 * f.rate) f.ceiling) }

theorem Late.eval (f : Late) (x n : Int) : f.rule.run [x, n] = (x * min (n * f.rate.value) f.ceiling.value + 100000 / 2) / 100000 := rfl

/-- **Late penalties: so much per started period, up to the ceiling, to the nearest cent.**
Law: the citation carried by each member.
Says: the penalty is the nearest cent to tax times the smaller of (periods × rate) and the ceiling; it is zero with no lateness, never negative, never above the ceiling, and never falls as
lateness grows.
Why: computing the capped percentage first and rounding once is the literal reading; adding up rounded monthly penalties would drift by up to a cent a month. -/
theorem Late.correct (f : Late) (hr : 0 ≤ f.rate.value) (hc : 0 ≤ f.ceiling.value) (x n m : Int) (hx : 0 ≤ x) (hn : 0 ≤ n) (hm : n ≤ m) :
    Nearest (f.rule.run [x, n]) (x * min (n * f.rate.value) f.ceiling.value) 100000 ∧ f.rule.run [x, 0] = 0 ∧ 0 ≤ f.rule.run [x, n] ∧
    2 * 100000 * f.rule.run [x, n] ≤ 2 * (x * f.ceiling.value) + 100000 ∧ f.rule.run [x, n] ≤ f.rule.run [x, m] := by
  have h0 : 0 ≤ n * f.rate.value := Int.mul_nonneg hn hr
  have h1 : n * f.rate.value ≤ m * f.rate.value := Int.mul_le_mul_of_nonneg_right hm hr
  have h2 : 0 ≤ x * min (n * f.rate.value) f.ceiling.value := Int.mul_nonneg hx (by omega)
  have h3 : x * min (n * f.rate.value) f.ceiling.value ≤ x * f.ceiling.value := Int.mul_le_mul_of_nonneg_left (by omega) hx
  have h4 : x * min (n * f.rate.value) f.ceiling.value ≤ x * min (m * f.rate.value) f.ceiling.value := Int.mul_le_mul_of_nonneg_left (by omega) hx
  refine ⟨halfUp_nearest _ 100000 (by decide), ?_, ?_, ?_, ?_⟩
  · rw [Late.eval, Int.zero_mul, show min 0 f.ceiling.value = 0 by omega, Int.mul_zero]; rfl
  all_goals simp only [Late.eval]; omega

/-- Tax contained in a price that already includes it: `price - price / (1 + rate)`. -/
structure Included where
  fn : String
  title : String
  jur : String
  cat : String
  records : List String
  cite : String
  doc : String
  input : Input
  /-- the published divisor, for example 1.0726 -/
  divisor : Param

def Included.rule (f : Included) : Rule :=
  { fn := f.fn, title := f.title, jur := f.jur, cat := f.cat, records := f.records, cite := f.cite, doc := f.doc
    inputs := [f.input], body := v 0 - .min (v 0) (halfUp.app [v 0 * rateScale, f.divisor]) }

/-- **Tax inside a price: the price less the nearest cent of price ÷ divisor.**
Law: the citation carried by each member.
Says: price minus tax is the nearest cent to price ÷ (1 + rate), so taxable amount and tax always add up to the price exactly; the tax is never negative.
Why: conservation. If tax were computed as a separately rounded percentage, the two parts could miss the cash in the till by a cent. -/
theorem Included.correct (f : Included) (hd : 100000 ≤ f.divisor.value) (x : Int) (hx : 0 ≤ x) :
    Nearest (x - f.rule.run [x]) (x * 100000) f.divisor.value ∧ 0 ≤ f.rule.run [x] := by
  have hn := halfUp_nearest (x * 100000) f.divisor.value (by omega)
  have hle : halfUp.run [x * 100000, f.divisor.value] ≤ x := by
    have h1 : x * 100000 ≤ x * f.divisor.value := Int.mul_le_mul_of_nonneg_left hd hx
    have h2 := halfUp_mono (d := f.divisor.value) (by omega) h1
    have h3 : halfUp.run [x * f.divisor.value, f.divisor.value] = x := by
      show (x * f.divisor.value + f.divisor.value / 2) / f.divisor.value = x
      rw [Int.add_comm, Int.add_mul_ediv_right _ _ (by omega : f.divisor.value ≠ 0), Int.ediv_eq_zero_of_lt (by omega) (by omega), Int.zero_add]
    omega
  have e : f.rule.run [x] = x - min x (halfUp.run [x * 100000, f.divisor.value]) := rfl
  have e2 : x - f.rule.run [x] = halfUp.run [x * 100000, f.divisor.value] := by rw [e]; omega
  exact ⟨by rw [e2]; exact hn, by rw [e]; omega⟩

/-- Percentage of an amount with a floor, for example "10 percent, but not less than $50". -/
structure AtLeast where
  fn : String
  title : String
  jur : String
  cat : String
  records : List String
  cite : String
  doc : String
  input : Input
  rate : Param
  least : Param

def AtLeast.rule (f : AtLeast) : Rule :=
  { fn := f.fn, title := f.title, jur := f.jur, cat := f.cat, records := f.records, cite := f.cite, doc := f.doc
    inputs := [f.input], body := .max f.least (atRate (v 0) f.rate) }

/-- **Percentage with a minimum.**
Law: the citation carried by each member.
Says: the result is the larger of the minimum and the nearest cent to amount times rate.
Why: the minimum applies to the penalty, not to the base. -/
theorem AtLeast.correct (f : AtLeast) (x : Int) :
    ∃ t, Nearest t (x * f.rate.value) 100000 ∧ f.rule.run [x] = max f.least.value t ∧ f.least.value ≤ f.rule.run [x] :=
  ⟨halfUp.run [x * f.rate.value, 100000], halfUp_nearest _ _ (by decide), rfl, by show _ ≤ max f.least.value _; omega⟩

end TaxKernel
