import TaxKernel.Common
import TaxKernel.Names
/-!
# Plans: which rule, for which period, with which arguments

A rule answers "how much is this tax on this amount". A plan answers a business question such as "what comes on top of this sale": it lists the taxes that apply, in order, with the condition under
which each applies, the period it covers and the arguments it gets. A plan is data, like a rule. The same printer writes it as Go, and the theorems below hold for every plan that passes `Plan.safe`:

* the Go code neither overflows nor panics, and it returns the values of the mathematical plan or refuses the input (`plan_go_correct`);
* no rule is ever called outside the range for which it was proved (`plan_args_in_range`);
* a total is the sum of the lines it stands for (`totals_add_up`).

A plan contains no tax arithmetic of its own. Its expressions may add, subtract and compare; every rate, limit and rounding is inside a rule.
-/
namespace TaxKernel.Business
open TaxKernel

/-! ## Periods -/

/-- The unit over which the law or the return settles a tax. -/
inductive Period where
  /-- one payment of wages: amounts really withheld -/
  | paycheck
  /-- a calendar quarter: Forms 941 and RT-6 -/
  | quarter
  /-- a calendar or taxable year: Form 940 and the income taxes -/
  | year
  | month
  /-- one sale, rental or admission -/
  | sale
  /-- one deed, mortgage or property transfer -/
  | document
  /-- one yearly property tax bill -/
  | bill
  deriving DecidableEq, Repr, Inhabited

def Period.code : Period → Nat
  | .paycheck => 0 | .quarter => 1 | .year => 2 | .month => 3 | .sale => 4 | .document => 5 | .bill => 6
def Period.text : Period → String
  | .paycheck => "paycheck" | .quarter => "quarter" | .year => "year" | .month => "month" | .sale => "sale" | .document => "document" | .bill => "bill"

/-- A rule together with the period one call covers and the period over which the law settles the tax. -/
structure Tax where
  rule : Rule
  covers : Period
  settles : Period
  /-- the rule adds up whole settled amounts, such as four quarterly returns -/
  adds : Bool := false
  /-- the passage of the law or of the form instructions that fixes `settles` -/
  law : Param
  deriving Inhabited

/-- A call covers another period than the one the law settles, and does not add up settled amounts: the result is an estimate. -/
def Tax.estimate (t : Tax) : Bool := !decide (t.covers = t.settles) && !t.adds

/-! ## Steps -/

inductive Gov where | none | federal | florida | miamiDade
  deriving DecidableEq, Repr, Inhabited
def Gov.text : Gov → String
  | .none => "" | .federal => "federal" | .florida => "florida" | .miamiDade => "miami-dade"

/-- Whose money pays. -/
inductive Payer where | none | business | employee | customer | owner | seller
  deriving DecidableEq, Repr, Inhabited
def Payer.text : Payer → String
  | .none => "" | .business => "business" | .employee => "employee" | .customer => "customer" | .owner => "owner" | .seller => "seller"

inductive Cmp where | eq | ne | le | ge
  deriving DecidableEq, Repr, Inhabited
/-- A comparison of one value in scope with a fixed number. -/
structure Cond where
  var : Nat
  cmp : Cmp
  lit : Int
  deriving Repr, Inhabited
def Cond.holds (ρ : Env) (c : Cond) : Bool := match c.cmp with
  | .eq => decide (ρ.getD c.var 0 = c.lit)
  | .ne => !decide (ρ.getD c.var 0 = c.lit)
  | .le => decide (ρ.getD c.var 0 ≤ c.lit)
  | .ge => decide (c.lit ≤ ρ.getD c.var 0)

/-- Where the amount of a step comes from: a proved rule, or adding and subtracting amounts that are already there. -/
inductive Val where
  | tax (t : Tax) (args : List Expr)
  | amount (e : Expr)
  deriving Inhabited
def Val.expr : Val → Expr
  | .tax t args => t.rule.app args
  | .amount e => e

/-- How a step is shown to the reader. -/
inductive Shown where
  /-- a tax line; "nothing due" is an answer and is shown -/
  | tax
  /-- a tax line that is left out when it is zero -/
  | taxIfDue
  /-- a line of the income computation -/
  | income
  /-- a line of the income computation that is left out when it is zero -/
  | incomeIfAny
  /-- a subtotal of the income computation -/
  | result
  /-- a sentence about what was assumed; the label is the sentence -/
  | assumption
  | hidden
  deriving DecidableEq, Repr, Inhabited
def Shown.text : Shown → String
  | .tax => "tax" | .taxIfDue => "taxIfDue" | .income => "income" | .incomeIfAny => "incomeIfAny" | .result => "result" | .assumption => "assumption" | .hidden => "hidden"
def Shown.isTax : Shown → Bool
  | .tax | .taxIfDue => true
  | _ => false

structure Step where
  /-- name of the value, also in the Go code -/
  id : String
  val : Val
  /-- the period the amount covers in this plan -/
  per : Period
  /-- the step applies when all of these hold; otherwise its value is zero and nothing is shown -/
  conds : List Cond := []
  /-- when the step applies, a value outside this range is refused -/
  guard : Option Ival := none
  shown : Shown := .hidden
  label : String := ""
  gov : Gov := .none
  by_ : Payer := .none
  form : String := ""
  due : String := ""
  note : String := ""
  /-- for a line whose amount was added up over the rows: the tax it is a sum of -/
  via : Option Tax := none
  /-- what the amount was computed on, if not the first argument -/
  base : Option Expr := none
  /-- Go field of the plan's result that holds the value -/
  field : String := ""
  deriving Inhabited

def Step.applies (ρ : Env) (s : Step) : Bool := s.conds.all (·.holds ρ)
def Step.value (ρ : Env) (s : Step) : Int := if s.applies ρ then eval ρ s.val.expr else 0
def Step.valueGo (ρ : Env) (s : Step) : Option Int := if s.applies ρ then evalGo ρ s.val.expr else some 0
def Step.passes (ρ : Env) (s : Step) (z : Int) : Bool := match s.guard with
  | none => true
  | some g => !s.applies ρ || decide (g.lo ≤ z ∧ z ≤ g.hi)

/-- The values of all steps, appended to the values already in scope. -/
def vals (ρ : Env) : List Step → Env
  | [] => ρ
  | s :: ss => vals (ρ ++ [s.value ρ]) ss
/-- No step leaves the range it promises. -/
def guardsOk (ρ : Env) : List Step → Bool
  | [] => true
  | s :: ss => s.passes ρ (s.value ρ) && guardsOk (ρ ++ [s.value ρ]) ss
/-- The steps as Go code. `none` is a panic, `some none` a refusal with a RangeError. -/
def goSteps (ρ : Env) : List Step → Option (Option Env)
  | [] => some (some ρ)
  | s :: ss => match s.valueGo ρ with
    | none => none
    | some z => if s.passes ρ z then goSteps (ρ ++ [z]) ss else some none

/-! ## Rows

Some questions have a list in them: the groups of employees of a business. Every row adds to a fixed set of totals, and the steps see only the totals. -/

structure RowSum where
  id : String
  doc : String
  /-- a total above this is refused -/
  hi : Int
  /-- A row stands for `count` equal members and adds `count` times what one member adds. Scope of both: the plan's inputs, then the row's inputs. -/
  count : Expr
  each : Expr
  /-- one member's amount above this is refused -/
  cap : Int := 1000000000000
  per : Period := .year
  deriving Inhabited

/-- What a row adds to a total. -/
def RowSum.adds (σ : Env) (s : RowSum) : Int := eval σ s.count * eval σ s.each
def addRow (σ : Env) : List RowSum → Env → Env
  | s :: ss, a :: as => (a + s.adds σ) :: addRow σ ss as
  | _, _ => []
def addRowOk (σ : Env) : List RowSum → Env → Bool
  | s :: ss, a :: as => decide (eval σ s.each ≤ s.cap) && (decide (a + s.adds σ ≤ s.hi) && addRowOk σ ss as)
  | _, _ => true
def addRowGo (σ : Env) : List RowSum → Env → Option (Option Env)
  | s :: ss, a :: as => match evalGo σ s.each with
    | none => none
    | some x => if x ≤ s.cap then (match evalGo σ s.count with
      | none => none
      | some n => if wrap (a + wrap (n * x)) ≤ s.hi then (match addRowGo σ ss as with
          | none => none
          | some none => some none
          | some (some r) => some (some (wrap (a + wrap (n * x)) :: r))) else some none) else some none
  | _, _ => some (some [])

/-- One value for each input, inside its range. -/
def inDom : List Input → Env → Bool
  | [], [] => true
  | i :: is, x :: xs => decide (i.lo ≤ x ∧ x ≤ i.hi) && inDom is xs
  | _, _ => false

structure Plan where
  name : String
  doc : String
  inputs : List Input
  /-- name of the list of rows in the Go code -/
  rows : String := ""
  rowInputs : List Input := []
  sums : List RowSum := []
  steps : List Step
  /-- the draft was written in a legal order; see `Draft` -/
  ok : Bool := true
  deriving Inhabited

def Plan.start (p : Plan) : Env := p.sums.map fun _ => 0
def addRows (p : Plan) (ρ : Env) : Env → List Env → Option Env
  | acc, [] => some acc
  | acc, r :: rs => if inDom p.rowInputs r && addRowOk (ρ ++ r) p.sums acc then addRows p ρ (addRow (ρ ++ r) p.sums acc) rs else none
def addRowsGo (p : Plan) (ρ : Env) : Env → List Env → Option (Option Env)
  | acc, [] => some (some acc)
  | acc, r :: rs => if inDom p.rowInputs r then (match addRowGo (ρ ++ r) p.sums acc with
      | none => none
      | some none => some none
      | some (some a) => addRowsGo p ρ a rs) else some none

/-- **The meaning of a plan**: the values in scope at the end (inputs, totals over the rows, steps), or `none` when the input is refused. -/
def Plan.run (p : Plan) (ρ : Env) (rows : List Env) : Option Env :=
  if inDom p.inputs ρ then (match addRows p ρ p.start rows with
    | none => none
    | some t => if guardsOk (ρ ++ t) p.steps then some (vals (ρ ++ t) p.steps) else none) else none
/-- The plan as the generated Go code runs it. -/
def Plan.runGo (p : Plan) (ρ : Env) (rows : List Env) : Option (Option Env) :=
  if inDom p.inputs ρ then (match addRowsGo p ρ p.start rows with
    | none => none
    | some none => some none
    | some (some t) => goSteps (ρ ++ t) p.steps) else some none

/-! ## The check -/

def Ival.within (a b : Ival) : Bool := decide (b.lo ≤ a.lo ∧ a.hi ≤ b.hi)
def allWithin : List Ival → List Ival → Bool
  | [], [] => true
  | a :: as, b :: bs => Ival.within a b && allWithin as bs
  | _, _ => false
/-- The arguments lie in the range for which the called rule was proved. -/
def argsFit (Γ : List Ival) : Val → Bool
  | .amount _ => true
  | .tax t args => match rangeArgs Γ args with
    | none => false
    | some xs => allWithin xs t.rule.ivals
def Step.ival (s : Step) (r : Ival) : Ival := hull (s.guard.getD r) ⟨0, 0⟩
def inInt64 (r : Ival) : Bool := decide (minI64 ≤ r.lo ∧ r.hi ≤ maxI64)
def stepsSafe (Γ : List Ival) : List Step → Bool
  | [] => true
  | s :: ss => match range Γ s.val.expr with
    | none => false
    | some r => argsFit Γ s.val && inInt64 (s.ival r) && stepsSafe (Γ ++ [s.ival r]) ss
def sumsSafe (Γ : List Ival) : List RowSum → Bool
  | [] => true
  | s :: ss => (match range Γ s.count, range Γ s.each with
    | some n, some r => decide (0 ≤ n.lo ∧ 0 ≤ r.lo ∧ 0 ≤ s.hi ∧ 0 ≤ n.hi ∧ 0 ≤ s.cap ∧ s.hi + n.hi * s.cap ≤ maxI64)
    | _, _ => false) && sumsSafe Γ ss
def ivalsOf (is : List Input) : List Ival := is.map fun i => ⟨i.lo, i.hi⟩
def Plan.sumIvals (p : Plan) : List Ival := p.sums.map fun s => ⟨0, s.hi⟩
/-- No overflow, no division by zero, and every rule is called inside its range, for every accepted input. -/
def Plan.safe (p : Plan) : Bool :=
  p.ok && (ivalsOf p.inputs).all inInt64 && (ivalsOf p.rowInputs).all inInt64 && sumsSafe (ivalsOf p.inputs ++ ivalsOf p.rowInputs) p.sums &&
  stepsSafe (ivalsOf p.inputs ++ p.sumIvals) p.steps

/-! ## Soundness -/

theorem _root_.TaxKernel.InRange.append {Γ Δ : List Ival} {ρ σ : Env} (h : InRange Γ ρ) : InRange Δ σ → InRange (Γ ++ Δ) (ρ ++ σ) := by
  induction Δ generalizing Γ ρ σ with
  | nil => intro k; have := List.eq_nil_of_length_eq_zero k.1.symm; subst this; simpa using h
  | cons r Δ ih =>
    intro k
    match σ, k with
    | [], k => exact absurd k.1 (by simp)
    | x :: σ, k =>
      have hx : r.Has x := by simpa using k.2 0 r (by simp)
      have hk : InRange Δ σ := ⟨by simpa using k.1, fun i s hs => by simpa using k.2 (i + 1) s (by simpa using hs)⟩
      have := ih (h.snoc hx) hk
      simpa [List.append_assoc] using this

theorem _root_.TaxKernel.FitsAll.append {Γ Δ : List Ival} (h : FitsAll Γ) (k : FitsAll Δ) : FitsAll (Γ ++ Δ) := fun r hr => (List.mem_append.1 hr).elim (h r) (k r)
theorem fits_of_all {Γ : List Ival} (h : Γ.all inInt64 = true) : FitsAll Γ := fun r hr => of_decide_eq_true (List.all_eq_true.1 h r hr)

theorem inDom_range : ∀ (is : List Input) (ρ : Env), inDom is ρ = true → InRange (ivalsOf is) ρ
  | [], [], _ => InRange.nil
  | i :: is, x :: xs, h => by
    simp only [inDom, Bool.and_eq_true, decide_eq_true_eq] at h
    exact (inDom_range is xs h.2).cons h.1
  | [], _ :: _, h => by simp [inDom] at h
  | _ :: _, [], h => by simp [inDom] at h

theorem _root_.TaxKernel.InRange.tail {r : Ival} {Γ : List Ival} {x : Int} {ρ : Env} (h : InRange (r :: Γ) (x :: ρ)) : r.Has x ∧ InRange Γ ρ :=
  ⟨by simpa using h.2 0 r (by simp), ⟨by simpa using h.1, fun i s hs => by simpa using h.2 (i + 1) s (by simpa using hs)⟩⟩

theorem allWithin_sound : ∀ (xs ys : List Ival) (ρ : Env), allWithin xs ys = true → InRange xs ρ → InRange ys ρ
  | [], [], _, _, h => h
  | a :: as, b :: bs, x :: ρ, h, k => by
    simp only [allWithin, Ival.within, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨hx, hk⟩ := k.tail
    exact (allWithin_sound as bs ρ h.2 hk).cons ⟨Int.le_trans h.1.1 hx.1, Int.le_trans hx.2 h.1.2⟩
  | _ :: _, _ :: _, [], _, k => absurd k.1 (by simp)
  | [], _ :: _, _, h, _ => by simp [allWithin] at h
  | _ :: _, [], _, h, _ => by simp [allWithin] at h

/-- Every rule that is called gets arguments inside its declared range. -/
def argsOk (ρ : Env) : List Step → Prop
  | [] => True
  | s :: ss => (s.applies ρ = true → match s.val with | .amount _ => True | .tax t args => t.rule.Dom (evalArgs ρ args)) ∧
      (s.passes ρ (s.value ρ) = true → argsOk (ρ ++ [s.value ρ]) ss)

theorem step_sound {Γ : List Ival} {ρ : Env} {s : Step} {r : Ival} (hΓ : InRange Γ ρ) (hF : FitsAll Γ) (h : range Γ s.val.expr = some r) :
    s.valueGo ρ = some (s.value ρ) ∧ (s.passes ρ (s.value ρ) = true → (s.ival r).Has (s.value ρ)) := by
  obtain ⟨⟨⟨lo, hi⟩, g⟩, -⟩ := range_sound _ hΓ hF h
  unfold Step.valueGo Step.value Step.passes Step.ival
  by_cases c : s.applies ρ = true
  · refine ⟨by simpa [c] using g, ?_⟩
    cases s.guard with
    | none => intro _; simp only [Option.getD, hull, Ival.Has, c, ite_true]; omega
    | some g =>
      intro k
      simp only [c, Bool.not_true, Bool.false_or, decide_eq_true_eq, ite_true] at k
      simp only [Option.getD, hull, Ival.Has, c, ite_true]; omega
  · refine ⟨by simp [c], fun _ => ?_⟩
    simp only [hull, Ival.Has, c]
    simp; omega

theorem steps_sound : ∀ (ss : List Step) (Γ : List Ival) (ρ : Env), InRange Γ ρ → FitsAll Γ → stepsSafe Γ ss = true →
    goSteps ρ ss = some (if guardsOk ρ ss then some (vals ρ ss) else none) ∧ argsOk ρ ss
  | [], _, _, _, _, _ => ⟨by simp [goSteps, guardsOk, vals], trivial⟩
  | s :: ss, Γ, ρ, hΓ, hF, h => by
    unfold stepsSafe at h
    split at h
    · cases h
    · rename_i r hr
      simp only [Bool.and_eq_true] at h
      obtain ⟨⟨ha, hi⟩, hs⟩ := h
      obtain ⟨g, k⟩ := step_sound hΓ hF hr
      have rest := fun p : s.passes ρ (s.value ρ) = true => steps_sound ss _ _ (hΓ.snoc (k p)) (hF.snoc (of_decide_eq_true hi)) hs
      refine ⟨?_, fun _ => ?_, fun p => (rest p).2⟩
      · simp only [goSteps, g, guardsOk, vals]
        by_cases p : s.passes ρ (s.value ρ) = true
        · simpa [p] using (rest p).1
        · simp [p]
      · unfold argsFit at ha
        cases hv : s.val with
        | amount e => trivial
        | tax t args =>
          simp only [hv] at ha ⊢
          split at ha
          · cases ha
          · rename_i xs hxs
            exact allWithin_sound _ _ _ ha (rangeArgs_sound args hΓ hF hxs).1

theorem addRow_sound (Γ : List Ival) (σ : Env) (hΓ : InRange Γ σ) (hF : FitsAll Γ) : ∀ (ss : List RowSum) (acc : Env), sumsSafe Γ ss = true →
    InRange (ss.map fun s => ⟨0, s.hi⟩) acc →
    addRowGo σ ss acc = some (if addRowOk σ ss acc then some (addRow σ ss acc) else none) ∧
    (addRowOk σ ss acc = true → InRange (ss.map fun s => ⟨0, s.hi⟩) (addRow σ ss acc))
  | [], [], _, _ => ⟨by simp [addRowGo, addRowOk, addRow], fun _ => InRange.nil⟩
  | [], _ :: _, _, h => absurd h.1 (by simp)
  | _ :: _, [], _, h => absurd h.1 (by simp)
  | s :: ss, a :: acc, h, k => by
    simp only [sumsSafe, Bool.and_eq_true] at h
    obtain ⟨h1, h2⟩ := h
    split at h1
    · rename_i n r hn hr
      obtain ⟨n0, r0, s0, n1, c0, h1⟩ := of_decide_eq_true h1
      obtain ⟨⟨⟨lo, hi⟩, g⟩, -⟩ := range_sound _ hΓ hF hr
      obtain ⟨⟨⟨lo', hi'⟩, g'⟩, -⟩ := range_sound _ hΓ hF hn
      obtain ⟨⟨a0, a1⟩, k'⟩ := k.tail
      simp only at a0 a1
      obtain ⟨i1, i2⟩ := addRow_sound Γ σ hΓ hF ss acc h2 k'
      have p0 : 0 ≤ s.adds σ := Int.mul_nonneg (by omega) (by omega)
      simp only [addRowGo, addRowOk, addRow, g, g', i1]
      by_cases e : eval σ s.each ≤ s.cap
      · have p1 : s.adds σ ≤ n.hi * s.cap := Int.le_trans (Int.mul_le_mul_of_nonneg_left e (by omega)) (Int.mul_le_mul_of_nonneg_right hi' c0)
        have w : wrap (eval σ s.count * eval σ s.each) = s.adds σ := wrap_id (by unfold minI64; unfold RowSum.adds at p0; omega) (by unfold RowSum.adds at p1; omega)
        have w' : wrap (a + s.adds σ) = a + s.adds σ := wrap_id (by unfold minI64; omega) (by omega)
        simp only [w, w', e, decide_true, Bool.true_and, ite_true]
        constructor
        · by_cases c : a + s.adds σ ≤ s.hi
          · by_cases d : addRowOk σ ss acc = true <;> simp [c, d]
          · simp [c]
        · intro c
          simp only [Bool.and_eq_true, decide_eq_true_eq] at c
          exact (i2 c.2).cons ⟨by simp only; omega, c.1⟩
      · simp [e]
    · cases h1

theorem addRows_sound (p : Plan) (ρ : Env) (hρ : InRange (ivalsOf p.inputs) ρ) (hF : FitsAll (ivalsOf p.inputs)) (hR : FitsAll (ivalsOf p.rowInputs))
    (hs : sumsSafe (ivalsOf p.inputs ++ ivalsOf p.rowInputs) p.sums = true) : ∀ (rows : List Env) (acc : Env), InRange p.sumIvals acc →
    addRowsGo p ρ acc rows = some (addRows p ρ acc rows) ∧ ∀ t, addRows p ρ acc rows = some t → InRange p.sumIvals t
  | [], acc, h => ⟨rfl, fun t e => by cases e; exact h⟩
  | r :: rows, acc, h => by
    simp only [addRowsGo, addRows]
    cases d : inDom p.rowInputs r
    · simp
    · obtain ⟨g, k⟩ := addRow_sound _ (ρ ++ r) (hρ.append (inDom_range _ _ d)) (hF.append hR) p.sums acc hs h
      simp only [g, Bool.true_and]
      cases c : addRowOk (ρ ++ r) p.sums acc
      · simp
      · simpa using addRows_sound p ρ hρ hF hR hs rows _ (k c)

theorem start_range (p : Plan) (Γ : List Ival) (h : sumsSafe Γ p.sums = true) : InRange p.sumIvals p.start := by
  unfold Plan.sumIvals Plan.start
  generalize p.sums = ss at h
  induction ss with
  | nil => exact InRange.nil
  | cons s ss ih =>
    simp only [sumsSafe, Bool.and_eq_true] at h
    refine (ih h.2).cons ?_
    have := h.1
    split at this
    · have := of_decide_eq_true this; exact ⟨by simp, by simp only; omega⟩
    · cases this

theorem sums_fit : ∀ (ss : List RowSum) (Γ : List Ival), sumsSafe Γ ss = true → FitsAll (ss.map fun s => (⟨0, s.hi⟩ : Ival))
  | [], _, _ => fun r hr => by simp at hr
  | s :: ss, Γ, h => by
    simp only [sumsSafe, Bool.and_eq_true] at h
    intro r hr
    rcases List.mem_cons.1 hr with rfl | hr
    · have := h.1
      split at this
      · obtain ⟨n0, r0, s0, n1, c0, h1⟩ := of_decide_eq_true this
        have := Int.mul_nonneg n1 c0
        exact ⟨by simp [minI64], by simp only; omega⟩
      · cases this
    · exact sums_fit ss Γ h.2 r hr

/-- What a safe plan guarantees, for one input. -/
theorem plan_sound (p : Plan) (h : p.safe = true) (ρ : Env) (rows : List Env) :
    p.runGo ρ rows = some (p.run ρ rows) ∧ (inDom p.inputs ρ = true → ∀ t, addRows p ρ p.start rows = some t → argsOk (ρ ++ t) p.steps) := by
  simp only [Plan.safe, Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨-, hi⟩, hr⟩, hs⟩, hp⟩ := h
  unfold Plan.runGo Plan.run
  cases d : inDom p.inputs ρ
  · simp
  · have hρ := inDom_range _ _ d
    obtain ⟨g, k⟩ := addRows_sound p ρ hρ (fits_of_all hi) (fits_of_all hr) hs rows p.start (start_range p _ hs)
    simp only [g]
    cases ht : addRows p ρ p.start rows with
    | none => simp
    | some t =>
      obtain ⟨a, b⟩ := steps_sound p.steps _ (ρ ++ t) (hρ.append (k _ ht)) ((fits_of_all hi).append (sums_fit _ _ hs)) hp
      refine ⟨by simpa using a, fun _ u e => ?_⟩
      cases e; exact b

/-- The final values of a plan without rows, once the input is accepted. -/
theorem run_vals (p : Plan) (ρ : Env) (out : Env) (h : p.run ρ [] = some out) : out = vals (ρ ++ p.start) p.steps := by
  unfold Plan.run at h
  split at h
  · simp only [addRows] at h
    split at h
    · exact (Option.some.inj h).symm
    · exact absurd h (by simp)
  · exact absurd h (by simp)

/-! ## Totals -/

theorem vals_prefix : ∀ (ss : List Step) (ρ : Env) (i : Nat), i < ρ.length → (vals ρ ss).getD i 0 = ρ.getD i 0
  | [], _, _, _ => rfl
  | s :: ss, ρ, i, h => by
    rw [vals, vals_prefix ss _ i (by simp; omega)]
    simp only [List.getD_eq_getElem?_getD, List.getElem?_append_left h]

theorem vals_get : ∀ (ss : List Step) (ρ : Env) (k : Nat) (s : Step), ss[k]? = some s →
    ∃ σ : Env, σ.length = ρ.length + k ∧ (vals ρ ss).getD (ρ.length + k) 0 = s.value σ ∧ ∀ i, i < ρ.length + k → σ.getD i 0 = (vals ρ ss).getD i 0
  | [], _, _, _, h => by simp at h
  | t :: ss, ρ, 0, s, h => by
    obtain rfl : t = s := by simpa using h
    refine ⟨ρ, rfl, ?_, fun i hi => ?_⟩
    · rw [vals, vals_prefix ss _ _ (by simp)]; simp [List.getD]
    · rw [vals, vals_prefix ss _ i (by simp; omega)]
      simp only [List.getD_eq_getElem?_getD, List.getElem?_append_left hi]
  | t :: ss, ρ, k + 1, s, h => by
    obtain ⟨σ, a, b, c⟩ := vals_get ss (ρ ++ [t.value ρ]) k s (by simpa using h)
    simp only [List.length_append, List.length_singleton] at a b c
    have e : ρ.length + 1 + k = ρ.length + (k + 1) := by omega
    rw [e] at a b c
    exact ⟨σ, a, b, c⟩

theorem guards_get : ∀ (ss : List Step) (ρ : Env) (k : Nat) (s : Step), guardsOk ρ ss = true → ss[k]? = some s →
    ∃ σ : Env, s.passes σ (s.value σ) = true ∧ ∀ i, i < ρ.length + k → σ.getD i 0 = (vals ρ ss).getD i 0
  | [], _, _, _, _, h => by simp at h
  | t :: ss, ρ, 0, s, g, h => by
    obtain rfl : t = s := by simpa using h
    simp only [guardsOk, Bool.and_eq_true] at g
    refine ⟨ρ, g.1, fun i hi => ?_⟩
    rw [vals, vals_prefix ss _ i (by simp; omega)]
    simp only [List.getD_eq_getElem?_getD, List.getElem?_append_left hi]
  | t :: ss, ρ, k + 1, s, g, h => by
    simp only [guardsOk, Bool.and_eq_true] at g
    obtain ⟨σ, a, b⟩ := guards_get ss (ρ ++ [t.value ρ]) k s g.2 (by simpa using h)
    refine ⟨σ, a, fun i hi => ?_⟩
    rw [vals]; exact b i (by simp; omega)

theorem addRow_len (σ : Env) : ∀ (ss : List RowSum) (a : Env), a.length = ss.length → (addRow σ ss a).length = ss.length
  | [], _, _ => rfl
  | _ :: ss, _ :: as, h => by simp [addRow, addRow_len σ ss as (by simpa using h)]
  | _ :: _, [], h => by simp at h
/-- What the rows add to the total in position `j`. -/
theorem addRow_get (σ : Env) : ∀ (ss : List RowSum) (acc : Env) (j : Nat) (s : RowSum), acc.length = ss.length → ss[j]? = some s → (addRow σ ss acc).getD j 0 = acc.getD j 0 + s.adds σ
  | [], _, _, _, _, h => by simp at h
  | _ :: _, [], _, _, l, _ => by simp at l
  | t :: ss, a :: acc, 0, s, _, h => by
    obtain rfl : t = s := by simpa using h
    rfl
  | t :: ss, a :: acc, j + 1, s, l, h => by
    have := addRow_get σ ss acc j s (by simpa using l) (by simpa using h)
    simpa [addRow] using this
theorem addRows_get (p : Plan) (ρ : Env) (j : Nat) (s : RowSum) (hs : p.sums[j]? = some s) : ∀ (rows : List Env) (acc t : Env), acc.length = p.sums.length → addRows p ρ acc rows = some t →
    t.getD j 0 = acc.getD j 0 + (rows.map fun r => s.adds (ρ ++ r)).sum
  | [], acc, t, _, e => by cases e; simp
  | r :: rows, acc, t, l, e => by
    simp only [addRows] at e
    split at e
    · rw [addRows_get p ρ j s hs rows _ t (addRow_len _ _ _ l) e, addRow_get _ _ _ j s l hs, List.map_cons, List.sum_cons]; omega
    · cases e

/-- `x + y + ...` over positions. -/
def sumVars : List Nat → Expr
  | [] => 0
  | i :: is => is.foldl (fun e j => e + .var j) (.var i)
def addUp (ρ : Env) : List Nat → Int
  | [] => 0
  | i :: is => ρ.getD i 0 + addUp ρ is

theorem eval_fold (ρ : Env) : ∀ (is : List Nat) (e : Expr), eval ρ (is.foldl (fun e j => e + .var j) e) = eval ρ e + addUp ρ is
  | [], e => by simp [addUp]
  | i :: is, e => by
    rw [List.foldl_cons, eval_fold ρ is]
    show eval ρ e + ρ.getD i 0 + addUp ρ is = _
    rw [addUp]; omega
theorem eval_sumVars (ρ : Env) : ∀ is, eval ρ (sumVars is) = addUp ρ is
  | [] => rfl
  | i :: is => eval_fold ρ is (.var i)
theorem addUp_congr {ρ σ : Env} : ∀ is : List Nat, (∀ i ∈ is, ρ.getD i 0 = σ.getD i 0) → addUp ρ is = addUp σ is
  | [], _ => rfl
  | i :: is, h => by rw [addUp, addUp, h i (by simp), addUp_congr is fun j hj => h j (by simp [hj])]

/-- Positions, among the values in scope, of the tax lines that `pick` selects. -/
def linesAt (pick : Step → Bool) : Nat → List Step → List Nat
  | _, [] => []
  | n, s :: ss => if s.shown.isTax && pick s then n :: linesAt pick (n + 1) ss else linesAt pick (n + 1) ss
def Plan.first (p : Plan) : Nat := p.inputs.length + p.sums.length
/-- Step `k` is unconditional and adds up exactly the tax lines that `pick` selects, all of which come before it. -/
def Plan.totals (p : Plan) (k : Nat) (pick : Step → Bool) : Bool := match p.steps[k]? with
  | none => false
  | some s => (match s.val with | .tax .. => false | .amount e => same e (sumVars (linesAt pick p.first p.steps))) && s.conds.isEmpty &&
      (linesAt pick p.first p.steps).all fun i => decide (i < p.first + k)

theorem addRows_length (p : Plan) (ρ : Env) : ∀ (rows : List Env) (a t : Env), a.length = p.sums.length → addRows p ρ a rows = some t → t.length = p.sums.length
  | [], a, t, h, e => by cases e; exact h
  | r :: rows, a, t, h, e => by
    simp only [addRows] at e
    split at e
    · exact addRows_length p ρ rows _ t (addRow_len _ _ _ h) e
    · cases e
theorem inDom_length : ∀ (is : List Input) (ρ : Env), inDom is ρ = true → ρ.length = is.length
  | [], [], _ => rfl
  | _ :: is, _ :: xs, h => by
    simp only [inDom, Bool.and_eq_true] at h
    simp [inDom_length is xs h.2]
  | [], _ :: _, h => by simp [inDom] at h
  | _ :: _, [], h => by simp [inDom] at h

/-- **A total is the sum of the lines it stands for.**
Law: none.
Says: if step k of a plan passes the check `totals`, then for every accepted input its value is the sum, over the tax lines selected, of the amounts shown on those lines.
Why: totals used to be added up by hand-written Go, which had to select the lines a second time. Here a total cannot miss a line, count one twice or include a line of another payer. -/
theorem totals_add_up (p : Plan) (k : Nat) (pick : Step → Bool) (h : p.totals k pick = true) (ρ : Env) (rows : List Env) (out : Env) (hr : p.run ρ rows = some out) :
    out.getD (p.first + k) 0 = addUp out (linesAt pick p.first p.steps) := by
  unfold Plan.totals at h
  split at h
  · cases h
  · rename_i s hs
    simp only [Bool.and_eq_true] at h
    obtain ⟨⟨h1, h2⟩, h3⟩ := h
    unfold Plan.run at hr
    split at hr
    · rename_i d
      split at hr
      · exact absurd hr (by simp)
      · rename_i t ht
        split at hr
        · cases hr
          have len : (ρ ++ t).length = p.first := by
            rw [List.length_append, inDom_length _ _ d, addRows_length p ρ rows _ t (by simp [Plan.start]) ht]; rfl
          obtain ⟨σ, a, b, c⟩ := vals_get p.steps (ρ ++ t) k s hs
          rw [len] at a b c
          have ap : s.applies σ = true := by unfold Step.applies; rw [List.isEmpty_iff.1 h2]; rfl
          rw [b, Step.value, ite_eq_left ap]
          cases hv : s.val with
          | tax t args => rw [hv] at h1; cases h1
          | amount e =>
            rw [hv] at h1
            rw [Val.expr, same_eq _ _ h1, eval_sumVars]
            exact addUp_congr _ fun i hi => c i (of_decide_eq_true (List.all_eq_true.1 h3 i hi))
        · exact absurd hr (by simp)
    · exact absurd hr (by simp)

/-! ## Periods and estimates -/

mutual
/-- Positions an expression reads. -/
def reads : Expr → List Nat
  | .lit _ | .cst _ _ => []
  | .var i => [i]
  | .add a b | .sub a b | .mul a b | .div a b | .min a b | .max a b => reads a ++ reads b
  | .ifLe a b t e | .ifEq a b t e => reads a ++ reads b ++ reads t ++ reads e
  | .letE _ v b | .sum _ v b => reads v ++ reads b
  | .call _ _ as => readsL as
def readsL : List Expr → List Nat
  | [] => []
  | a :: as => reads a ++ readsL as
end

/-- What is known about a value in scope: the period it covers and whether it is an estimate of what the law settles. -/
structure Mark where
  per : Period
  estimate : Bool
  deriving DecidableEq, Repr, Inhabited

def Step.source (s : Step) : Option Tax := match s.val with
  | .tax t _ => some t
  | .amount _ => s.via
/-- A step is an estimate when its rule gives one, when the step covers another period than one call of the rule does, or when it uses an estimate. -/
def Step.mark (μ : List (Option Mark)) (s : Step) : Mark :=
  ⟨s.per, (match s.source with | some t => !decide (t.covers = s.per) || t.estimate | none => false) || (reads s.val.expr).any fun i => match μ[i]? with | some (some m) => m.estimate | _ => false⟩
/-- An estimate may only be used for the period it covers. -/
def Step.usesOk (μ : List (Option Mark)) (s : Step) : Bool :=
  (reads s.val.expr).all fun i => match μ[i]? with | some (some m) => !m.estimate || decide (m.per = s.per) | _ => true
def marks (μ : List (Option Mark)) : List Step → List (Option Mark)
  | [] => μ
  | s :: ss => marks (μ ++ [some (s.mark μ)]) ss
def usesOk (μ : List (Option Mark)) : List Step → Bool
  | [] => true
  | s :: ss => s.usesOk μ && usesOk (μ ++ [some (s.mark μ)]) ss
/-- Nothing is known about inputs; totals over rows contain settled amounts only (see `Plan.periodsOk`). -/
def Plan.before (p : Plan) : List (Option Mark) := (p.inputs.map fun _ => none) ++ p.sums.map fun s => some ⟨s.per, false⟩
def Plan.marks (p : Plan) : List (Option Mark) := Business.marks p.before p.steps

/-- The entry of a rule in the list of taxes. -/
def findTax (ts : List Tax) (k : Nat) : Option Tax := ts.find? fun t => Nat.beq (key t.rule.fn) k
/-- Every rule that `e` calls is in the list and gives settled amounts, or is one of the exact rules that only measure wages. -/
def settledCalls (ts : List Tax) (exact_ : List Rule) (e : Expr) : Bool :=
  e.calls.all fun c => match findTax ts (key c.1) with
    | some t => !t.estimate
    | none => exact_.any fun r => Nat.beq (key r.fn) (key c.1)
/-- The plan never uses an estimate for a longer period than its own, and rows add up settled amounts only. -/
def Plan.periodsOk (p : Plan) (ts : List Tax) (exact_ : List Rule) : Bool :=
  usesOk p.before p.steps && p.sums.all fun s => settledCalls ts exact_ s.each && s.count.calls.isEmpty

/-! ## Structure -/

mutual
/-- Only adding, subtracting and comparing: no rate, limit, product or rounding. -/
def plain : Expr → Bool
  | .lit n => decide (n = 0 ∨ n = 1)
  | .var _ => true
  | .add a b | .sub a b | .min a b | .max a b => plain a && plain b
  | _ => false
end
def Step.plain (s : Step) : Bool := (match s.val with
  | .amount e => Business.plain e
  | .tax _ args => args.all Business.plain) && (match s.base with | some e => Business.plain e | none => true)
def Step.scoped (n : Nat) (s : Step) : Bool := s.val.expr.scoped n && s.conds.all (fun c => decide (c.var < n)) && (match s.base with | some e => e.scoped n | none => true)
def stepsScoped : Nat → List Step → Bool
  | _, [] => true
  | n, s :: ss => s.scoped n && stepsScoped (n + 1) ss
def Plan.names (p : Plan) : List String := p.inputs.map (·.name) ++ p.sums.map (·.id) ++ p.steps.map (·.id)
/-- Position of a value among all values of the plan. -/
def Plan.pos (p : Plan) (id : String) : Nat := (p.names.map key).findIdx (Nat.beq (key id))
/-- A value of the answer, by name. -/
def Plan.get (p : Plan) (out : Env) (id : String) : Int := out.getD (p.pos id) 0
/-- The rules behind the tax lines that apply, in order. A line that is left out when it is zero counts as long as its conditions hold. -/
def applied (ρ : Env) : List Step → List String
  | [] => []
  | s :: ss => (match s.source with | some t => if s.shown.isTax && s.applies ρ then [t.rule.fn] else [] | none => []) ++ applied (ρ ++ [s.value ρ]) ss
/-- The plan has no arithmetic of its own, uses values only after they are computed, and gives every value its own name. -/
def Plan.wellFormed (p : Plan) : Bool :=
  p.steps.all (·.plain) && stepsScoped p.first p.steps && p.sums.all (fun s => s.each.scoped (p.inputs.length + p.rowInputs.length) && s.count.scoped (p.inputs.length + p.rowInputs.length)) &&
  distinct 3 ((p.names ++ p.rowInputs.map (·.name)).map key)

/-! ## Writing plans -/

structure Draft where
  inputs : List Input := []
  rowInputs : List Input := []
  sums : List RowSum := []
  steps : List Step := []
  /-- everything so far came in the order inputs, row inputs, sums, steps; only then are the positions handed out right -/
  ok : Bool := true
abbrev B := StateM Draft

/-- A value that exists only inside a row. Being a type of its own, it cannot be used in a step by mistake. -/
structure RowE where
  e : Expr
def _root_.TaxKernel.Rule.onRow (r : Rule) (args : List RowE) : RowE := ⟨r.app (args.map (·.e))⟩
/-- A choice inside a row, such as the number of a quarter. -/
def RowE.lit (n : Int) : RowE := ⟨.lit n⟩
/-- `a - b`, or zero if that is negative. -/
def RowE.less (a b : RowE) : RowE := ⟨.max 0 (a.e - b.e)⟩

def input (i : Input) : B Expr := fun d =>
  (.var d.inputs.length, { d with inputs := d.inputs ++ [i], ok := d.ok && d.rowInputs.isEmpty && d.sums.isEmpty && d.steps.isEmpty })
def rowInput (i : Input) : B RowE := fun d =>
  (⟨.var (d.inputs.length + d.rowInputs.length)⟩, { d with rowInputs := d.rowInputs ++ [i], ok := d.ok && d.sums.isEmpty && d.steps.isEmpty })
def rowSum (id doc : String) (hi : Int) (count each : RowE) (per : Period := .year) (cap : Int := 1000000000000) : B Expr := fun d =>
  (.var (d.inputs.length + d.sums.length), { d with sums := d.sums ++ [{ id := id, doc := doc, hi := hi, count := count.e, each := each.e, cap := cap, per := per }], ok := d.ok && d.steps.isEmpty })
def step (s : Step) : B Expr := fun d => (.var (d.inputs.length + d.sums.length + d.steps.length), { d with steps := d.steps ++ [s] })
def step_ (s : Step) : B Unit := fun d => ((), (step s d).2)
/-- The sum of the tax lines so far that `pick` selects. -/
def linesSoFar (pick : Step → Bool) : B Expr := fun d => (sumVars (linesAt pick (d.inputs.length + d.sums.length) d.steps), d)

def cond (cmp : Cmp) (e : Expr) (k : Int) : Cond := match e with
  | .var i => ⟨i, cmp, k⟩
  | _ => ⟨1000000, cmp, k⟩   -- out of scope: rejected by `wellFormed`
def is (e : Expr) (k : Int) : Cond := cond .eq e k
def isNot (e : Expr) (k : Int) : Cond := cond .ne e k
def atMost (e : Expr) (k : Int) : Cond := cond .le e k
def atLeast (e : Expr) (k : Int) : Cond := cond .ge e k

def B.plan (name doc : String) (rows : String) (b : B Unit) : Plan :=
  let d := (b {}).2
  { name := name, doc := doc, rows := rows, inputs := d.inputs, rowInputs := d.rowInputs, sums := d.sums, steps := d.steps, ok := d.ok }

end TaxKernel.Business
