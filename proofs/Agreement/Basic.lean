import TaxKernel.Tables
import Spec.Basic
import Lean.Elab.Tactic
/-!
# One theorem that fixes the answer

`Fixes r f` says: for every input that rule `r` accepts, its result is `f` of that input. If `f` is an ordinary function on whole numbers that mentions neither the rule nor
our constants, the theorem leaves exactly one possible answer and a reader can compare `f` with the law without knowing our rule language.

`Agrees r f author switchedOff` says the same of a function that somebody else wrote from the law alone, in the library `Spec`. `switchedOff` names the exceptions that this specification
knows and that our rule neither asks for nor states as a condition. While the list is not empty the rule does not have the mark "independently specified" (`PROCESS.md`, step 4).

There is no list to maintain. `Agreement/Audit.lean` finds every theorem of one of these two forms, checks that `f` is really independent of the rule, and writes
`explain/status.json`.
-/
namespace Agreement
open TaxKernel

/-- Functions of `n` whole numbers: `Fn 2` is `Int → Int → Int`. -/
@[reducible] def Fn : Nat → Type
  | 0 => Int
  | n + 1 => Int → Fn n

/-- Give a function its arguments from a list. -/
def Fn.on : (n : Nat) → Fn n → Env → Int
  | 0, c, _ => c
  | n + 1, f, ρ => Fn.on n (f (ρ.getD 0 0)) ρ.tail

/-- **The answer of `r` is fixed**: on every accepted input it equals `f`. -/
def Fixes (r : Rule) (f : Fn r.inputs.length) : Prop := ∀ ρ, r.Dom ρ → r.run ρ = Fn.on _ f ρ

/-- **The answer of `r` agrees with a specification that `author` wrote from the law alone.** `f` must be a definition of library `Spec`. -/
structure Agrees (r : Rule) (f : Fn r.inputs.length) (author : String) (switchedOff : List String) : Prop where
  fixes : Fixes r f

/-- The rule a theorem is about (used by the audit). -/
def Fixes.rule {r : Rule} {f : Fn r.inputs.length} (_ : Fixes r f) : Rule := r
def Agrees.rule {r : Rule} {f : Fn r.inputs.length} {a : String} {l : List String} (_ : Agrees r f a l) : Rule := r

/-- The same statement with one named variable for each input. -/
def Each (r : Rule) : (is : List Input) → Env → Fn is.length → Prop
  | [], ρ, c => r.run ρ = c
  | i :: is, ρ, f => ∀ x : Int, i.lo ≤ x → x ≤ i.hi → Each r is (ρ ++ [x]) (f x)

theorem each_on (r : Rule) : ∀ (is : List Input) (ρ σ : Env) (f : Fn is.length), Each r is ρ f →
    InRange (is.map fun i => ⟨i.lo, i.hi⟩) σ → r.run (ρ ++ σ) = Fn.on _ f σ
  | [], ρ, σ, f, h, hσ => by
    have : σ = [] := List.length_eq_zero_iff.1 hσ.1.symm
    subst this; rw [List.append_nil]; exact h
  | i :: is, ρ, [], f, h, hσ => by have := hσ.1; simp at this
  | i :: is, ρ, x :: σ, f, h, hσ => by
    have h0 := hσ.2 0 ⟨i.lo, i.hi⟩ rfl
    have := each_on r is (ρ ++ [x]) σ (f x) (h x h0.1 h0.2)
      ⟨by have := hσ.1; simpa using this, fun k q hk => hσ.2 (k + 1) q (by simpa using hk)⟩
    rw [List.append_assoc] at this
    exact this

theorem fixes {r : Rule} {f : Fn r.inputs.length} (h : Each r r.inputs [] f) : Fixes r f :=
  fun ρ hρ => each_on r r.inputs [] ρ f h hρ

theorem each_of (r : Rule) : ∀ (is : List Input) (ρ : Env) (f : Fn is.length),
    (∀ σ, InRange (is.map fun i => ⟨i.lo, i.hi⟩) σ → r.run (ρ ++ σ) = Fn.on _ f σ) → Each r is ρ f
  | [], ρ, f, h => by have := h [] ⟨rfl, fun _ _ h => by simp at h⟩; rwa [List.append_nil] at this
  | i :: is, ρ, f, h => fun x h1 h2 => each_of r is (ρ ++ [x]) (f x) fun σ hσ => by
    rw [List.append_assoc]
    refine h (x :: σ) ⟨by have := hσ.1; simpa using this, fun k q hk => ?_⟩
    match k with
    | 0 => cases hk; exact ⟨h1, h2⟩
    | k + 1 => exact hσ.2 k q (by simpa using hk)

/-- Use a theorem `Fixes r f` for one call: `h.at a ha ha' b hb hb'` says `r.run [a, b] = f a b`. -/
theorem Fixes.at {r : Rule} {f : Fn r.inputs.length} (h : Fixes r f) : Each r r.inputs [] f := each_of r r.inputs [] f h

/-! ## From our usual theorems to an equation -/

/-- A theorem `Nearest (r.run [..]) n d` fixes the result: it is `n / d` to the nearest whole, halves up. -/
theorem near {t n d : Int} (h : Nearest t n d) (hd : 0 < d := by decide) : t = Spec.roundHalfUp n d :=
  h.unique hd (Spec.roundHalfUp_nearest n hd)

theorem ceil {t n d : Int} (h : Ceil t n d) (hd : 0 < d := by decide) : t = Spec.roundUp n d := by
  obtain ⟨a, b⟩ := h
  obtain ⟨c, e⟩ := Spec.roundUp_least n hd
  have h1 : d * t < d * (Spec.roundUp n d + 1) := by rw [Int.mul_add]; omega
  have h2 : d * Spec.roundUp n d < d * (t + 1) := by rw [Int.mul_add]; omega
  have := Int.lt_of_mul_lt_mul_left h1 (by omega)
  have := Int.lt_of_mul_lt_mul_left h2 (by omega)
  omega

theorem floor {t n d : Int} (h : Floor t n d) (hd : 0 < d := by decide) : t = Spec.cutOff n d := by
  obtain ⟨a, b⟩ := h
  obtain ⟨c, e⟩ := Spec.cutOff_greatest n hd
  have h1 : d * t < d * (Spec.cutOff n d + 1) := by rw [Int.mul_add]; omega
  have h2 : d * Spec.cutOff n d < d * (t + 1) := by rw [Int.mul_add]; omega
  have := Int.lt_of_mul_lt_mul_left h1 (by omega)
  have := Int.lt_of_mul_lt_mul_left h2 (by omega)
  omega

theorem halfUp_eq {n d : Int} (h : 0 < d) : halfUp.run [n, d] = Spec.roundHalfUp n d := near (halfUp_nearest n d h) h
theorem ceilDiv_eq {n d : Int} (h : 0 < d) : ceilDiv.run [n, d] = Spec.roundUp n d := ceil (ceilDiv_ceil n d h) h

/-- The words of `Spec.Basic` as minimum and maximum. -/
theorem excess_eq (x f : Int) : Spec.excess x f = max 0 (x - f) := by unfold Spec.excess; omega
theorem upTo_eq (x l : Int) : Spec.upTo x l = min x l := by unfold Spec.upTo; omega
theorem atLeast_eq (x l : Int) : Spec.atLeast x l = max x l := by unfold Spec.atLeast; omega

/-- The same fraction in other units rounds to the same number. -/
theorem round_scale {n d n' d' : Int} (h : 0 < d) (h' : 0 < d') (e : n * d' = n' * d) : Spec.roundHalfUp n d = Spec.roundHalfUp n' d' := by
  refine Nearest.unique (n := n * d') (d := d * d') (Int.mul_pos h h') ?_ ?_
  · obtain ⟨a, b⟩ := Spec.roundHalfUp_nearest n h
    have a := Int.mul_le_mul_of_nonneg_right a (Int.le_of_lt h')
    have b := Int.mul_lt_mul_of_pos_right b h'
    constructor <;> grind
  · obtain ⟨a, b⟩ := Spec.roundHalfUp_nearest n' h'
    have a := Int.mul_le_mul_of_nonneg_right a (Int.le_of_lt h)
    have b := Int.mul_lt_mul_of_pos_right b h
    rw [e]
    constructor <;> grind

/-- The rule keeps a rate `k` times finer than the restatement. -/
theorem finer {x r q d d' : Int} (k : Int) (hk : 0 < k := by decide) (hd : 0 < d' := by decide) (e : d = k * d' := by decide) (h : r = k * q) :
    Spec.roundHalfUp (x * r) d = Spec.roundHalfUp (x * q) d' := by
  subst e h
  exact round_scale (Int.mul_pos hk hd) hd (by grind)

/-! ## The tactic `inputs`

`inputs a b c` turns the goal `Fixes r f` into an equation between numbers. It introduces one variable for each input with its accepted range, and writes out what the
rule computes: `eval` disappears, constants become plain numbers, `HalfUp` and `CeilDiv` stay as they are. `inputs a b c keeping r₁ r₂` also leaves calls of these rules as
`r₁.run [..]`, so that a theorem about them can be used. Everything is checked by the kernel: the tactic only replaces the goal by a definitionally equal one. -/
open Lean Meta Elab Tactic

private def intLit (n : Int) : Lean.Expr := toExpr n

private partial def readInt (e : Lean.Expr) : MetaM Int := do
  let some n := (← getIntValue? e) | do
    let e ← whnf e
    match e.getAppFnArgs with
    | (``Int.ofNat, #[n]) => match (← whnf n) with
      | .lit (.natVal k) => return k
      | n => match n.getAppFnArgs with
        | (``Nat.zero, _) => return 0
        | (``Nat.succ, _) => return (← reduceNat? n).elim 0 fun x => x.rawNatLit?.getD 0
        | _ => throwError "not a number: {n}"
    | (``Int.negSucc, #[n]) => match (← whnf n) with
      | .lit (.natVal k) => return -(k + 1 : Int)
      | n => throwError "not a number: {n}"
    | _ => throwError "not a number: {e}"
  return n

private partial def readList (e : Lean.Expr) : MetaM (List Lean.Expr) := do
  match (← whnf e).getAppFnArgs with
  | (``List.nil, _) => return []
  | (``List.cons, #[_, x, xs]) => return x :: (← readList xs)
  | _ => throwError "not a list: {e}"

private def mkEnv (xs : List Lean.Expr) : MetaM Lean.Expr := mkListLit (mkConst ``Int) xs

private def nameOf (fn : Lean.Expr) : MetaM (Option String) := do
  match (← whnf fn) with
  | .lit (.strVal s) => return some s
  | _ => return none

/-- What an expression of the rule language computes, as an ordinary term. -/
private partial def value (keep : List (String × Lean.Expr)) (ρ : Array Lean.Expr) (e : Lean.Expr) : MetaM Lean.Expr := do
  let bin (op : Name) (a b : Lean.Expr) : MetaM Lean.Expr := do mkAppM op #[← value keep ρ a, ← value keep ρ b]
  let cond (rel : Name) (a b t f : Lean.Expr) : MetaM Lean.Expr := do
    let c ← mkAppM rel #[← value keep ρ a, ← value keep ρ b]
    mkAppM ``ite #[c, ← value keep ρ t, ← value keep ρ f]
  let e' ← whnf e
  match e'.getAppFnArgs with
  | (``TaxKernel.Expr.lit, #[n]) => return intLit (← readInt n)
  | (``TaxKernel.Expr.cst, #[_, n]) => return intLit (← readInt n)
  | (``TaxKernel.Expr.var, #[i]) =>
    let i ← readInt (mkApp (mkConst ``Int.ofNat) i)
    let some x := ρ[i.toNat]? | throwError "variable {i} out of scope"
    return x
  | (``TaxKernel.Expr.add, #[a, b]) => bin ``HAdd.hAdd a b
  | (``TaxKernel.Expr.sub, #[a, b]) => bin ``HSub.hSub a b
  | (``TaxKernel.Expr.mul, #[a, b]) => bin ``HMul.hMul a b
  | (``TaxKernel.Expr.div, #[a, b]) => bin ``HDiv.hDiv a b
  | (``TaxKernel.Expr.min, #[a, b]) => bin ``Min.min a b
  | (``TaxKernel.Expr.max, #[a, b]) => bin ``Max.max a b
  | (``TaxKernel.Expr.ifLe, #[a, b, t, f]) => cond ``LE.le a b t f
  | (``TaxKernel.Expr.ifEq, #[a, b, t, f]) => cond ``Eq a b t f
  | (``TaxKernel.Expr.letE, #[_, v, b]) => value keep (ρ.push (← value keep ρ v)) b
  | (``TaxKernel.Expr.call, #[fn, body, as]) =>
    let args ← (← readList as).mapM (value keep ρ)
    if let some r := (← nameOf fn).bind (List.lookup · keep) then return ← mkAppM ``Rule.run #[r, ← mkEnv args]
    value keep args.toArray body
  | _ => throwError "cannot read rule expression {e'}"

syntax (name := inputsTac) "inputs" (ppSpace colGt ident)* (" keeping" (ppSpace colGt term:max)+)? : tactic

@[tactic inputsTac] def evalInputs : Tactic := fun stx => do
  let xs := stx[1].getArgs.map (·.getId)
  let more ← withMainContext do
    if stx[2].getNumArgs = 0 then pure [] else stx[2][1].getArgs.toList.mapM fun i => elabTerm i (mkConst ``TaxKernel.Rule)
  let keep ← (mkConst ``halfUp :: mkConst ``ceilDiv :: more).mapM fun r => do
    let some n ← nameOf (← mkAppM ``Rule.fn #[r]) | throwError "the name of {r} is not a plain string"
    return (n, r)
  liftMetaTactic fun g => g.withContext do
    let ty ← whnfR (← g.getType)
    let some (r, f) := (match ty.getAppFnArgs with | (``Fixes, #[r, f]) => some (r, f) | _ => none) | throwError "the goal is not of the form Fixes r f"
    let g' ← mkFreshExprSyntheticOpaqueMVar (← mkAppM ``Each #[r, ← mkAppM ``Rule.inputs #[r], ← mkEnv [], f])
    g.assign (← mkAppOptM ``fixes #[r, f, g'])
    let mut g := g'.mvarId!
    let ins ← readList (← mkAppM ``Rule.inputs #[r])
    unless ins.length = xs.size do throwError "{r} has {ins.length} inputs, {xs.size} names given"
    let mut vars : Array Lean.Expr := #[]
    for (x, i) in xs.toList.zip ins do
      let lo ← readInt (← mkAppM ``Input.lo #[i])
      let hi ← readInt (← mkAppM ``Input.hi #[i])
      let (v, g1) ← g.intro x
      let (h1, g2) ← g1.intro (x.appendAfter "_lo")
      let (h2, g3) ← g2.intro (x.appendAfter "_hi")
      let (ve, t1, t2) ← g3.withContext do
        let ve := mkFVar v
        pure (ve, ← mkAppM ``LE.le #[intLit lo, ve], ← mkAppM ``LE.le #[ve, intLit hi])
      let g4 ← g3.changeLocalDecl h1 t1
      let g5 ← g4.changeLocalDecl h2 t2
      vars := vars.push ve
      g := g5
    g.withContext do
      let lhs ← value keep vars (← mkAppM ``Rule.body #[r])
      let rhs := (mkAppN f vars).headBeta
      let g6 ← g.change (← mkEq lhs rhs)
      return [g6]

/-- Rewrite our rounding rules to the words of `Spec.Basic`, for divisors that are plain numbers. -/
macro "rounding" : tactic => `(tactic| simp (discharger := decide) only [halfUp_eq, ceilDiv_eq])

/-- `each_choice s` splits a goal about a choice `s` with a small accepted range into one goal for each of its values. It uses the range that `inputs` introduced. -/
elab "each_choice " x:ident : tactic => withMainContext do
  let some lo := (← getLCtx).findFromUserName? (x.getId.appendAfter "_lo") | throwError "no range known for {x}"
  let some hi := (← getLCtx).findFromUserName? (x.getId.appendAfter "_hi") | throwError "no range known for {x}"
  let lo ← readInt lo.type.getAppArgs[2]!
  let hi ← readInt hi.type.getAppArgs[3]!
  let num (n : Int) : TermElabM (TSyntax `term) := if n < 0 then `(-$(Syntax.mkNumLit (toString n.natAbs))) else `($(Syntax.mkNumLit (toString n)))
  let vals : List Int := (List.range (hi - lo + 1).toNat).map fun k => lo + Int.ofNat k
  let some last := vals.getLast? | throwError "empty range"
  let mut prop ← `($x = $(← num last))
  for v in vals.dropLast.reverse do prop ← `($x = $(← num v) ∨ $prop)
  let pats ← vals.toArray.mapM fun _ => `(rcasesPat| $(mkIdent `rfl):ident)
  let h := mkIdent `h_choice
  evalTactic (← `(tactic| (have $h : $prop := (by omega); rcases $h:ident with $pats|*)))

/-- `known h₁ h₂` uses theorems `hᵢ : Fixes r f`: every call `r.run [..]` in the goal is replaced by `f ..`. That the arguments lie in the accepted range is proved by `omega`. -/
elab "known" hs:(ppSpace colGt term:max)+ : tactic => do
  for h in hs do
    let mut found := false
    for _ in [0:20] do
      let step ← withMainContext do
        let g ← getMainGoal
        let e ← elabTerm h none
        let ty ← whnfR (← inferType e)
        let (``Fixes, #[r, f]) := ty.getAppFnArgs | throwError "{h} is not of the form Fixes r f"
        let goal ← instantiateMVars (← g.getType)
        let some call := goal.find? fun t => t.isAppOfArity ``TaxKernel.Rule.run 2 && t.appFn!.appArg! == r | return false
        let args ← readList call.appArg!
        let ins ← readList (← mkAppM ``Rule.inputs #[r])
        let mut pf ← mkAppM ``Fixes.at #[e]
        for (a, i) in args.zip ins do
          let side (t : Lean.Expr) : TacticM Lean.Expr := do
            let m ← mkFreshExprSyntheticOpaqueMVar t
            let rest ← Tactic.run m.mvarId! (evalTactic (← `(tactic| first | assumption | omega | decide | (split <;> omega))))
            unless rest.isEmpty do throwError "argument {a} may be outside the accepted range"
            instantiateMVars m
          let p1 ← side (← mkAppM ``LE.le #[intLit (← readInt (← mkAppM ``Input.lo #[i])), a])
          let p2 ← side (← mkAppM ``LE.le #[a, intLit (← readInt (← mkAppM ``Input.hi #[i]))])
          pf := mkAppN pf #[a, p1, p2]
        let eq ← mkEq call (mkAppN f args.toArray).headBeta
        let r ← g.rewrite goal (← mkExpectedTypeHint pf eq)
        replaceMainGoal [← g.replaceTargetEq r.eNew r.eqProof]
        return true
      if step then found := true else break
    unless found do throwErrorAt h "no call of this rule in the goal"

/-- Work out choices whose value is known: `if 2 = 1 then ..`, line 2 of a table. -/
macro "settle" : tactic => `(tactic| simp only [Spec.line, Spec.Yes, ↓reduceIte, Int.reduceEq, Int.reduceSub, Int.reduceLE, Int.reduceLT, Int.reduceNe, ite_true, ite_false,
  decide_true, decide_false, Bool.cond_true, Bool.cond_false, not_true, not_false_eq_true, true_and, and_true, false_and, and_false, true_or, or_true, false_or, or_false])

/-- Finish an equation between the rule and its restatement by unfolding the given definitions, for rules that are linear apart from choices. -/
syntax "law" ("[" ident,* "]")? : tactic
macro_rules
  | `(tactic| law) => `(tactic| law [Spec.percentOf])
  | `(tactic| law [$ds,*]) => `(tactic| (
      (try rounding)
      (try simp only [$[$ds:ident],*, Spec.percentOf, Spec.brackets, Spec.slice, excess_eq, upTo_eq, atLeast_eq])
      (try settle)
      (try simp only [Spec.roundHalfUp, Spec.roundUp, Spec.cutOff, Spec.brackets, Spec.slice, excess_eq, upTo_eq])
      first | done | rfl | omega | ((repeat' split) <;> omega) | grind))

/-- Write both sides with roundings, minimum and maximum only, and work out known choices. For rules where `law` needs help. -/
syntax "plain" ("[" ident,* "]")? : tactic
macro_rules
  | `(tactic| plain) => `(tactic| plain [Spec.percentOf])
  | `(tactic| plain [$ds,*]) => `(tactic| (
      (try rounding)
      (try simp only [$[$ds:ident],*, Spec.percentOf, Spec.brackets, Spec.slice, excess_eq, upTo_eq, atLeast_eq])
      (try settle)))

/-- Finish an equation between two roundings whose fractions are equal but contain products of inputs. -/
syntax "fraction" ("[" ident,* "]")? : tactic
macro_rules
  | `(tactic| fraction) => `(tactic| fraction [Spec.percentOf])
  | `(tactic| fraction [$ds,*]) => `(tactic| (
      (try rounding)
      (try simp only [$[$ds:ident],*, Spec.percentOf, excess_eq, upTo_eq, atLeast_eq])
      (try settle)
      refine round_scale (by decide) (by decide) ?_
      first | omega | grind))

end Agreement
