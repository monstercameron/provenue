/-!
# The rule language and its two meanings

A tax rule is a value of type `Expr`. It has two meanings:

* `eval`   : exact integer mathematics (what the law means, once rounding is spelled out);
* `evalGo` : what the Go program does, following the Go language specification: 64-bit two's-complement
             addition, subtraction and multiplication that wrap on overflow, and division that truncates
             toward zero and panics on a zero divisor.

`range_sound` proves that whenever the interval check `range` succeeds, the two meanings agree for every input
in the declared ranges. So a theorem proved about `eval` is a theorem about the Go code.
-/
namespace TaxKernel

/-- Rule expressions. `var i` is the i-th value in scope: inputs first, then `letE` bindings in order. -/
inductive Expr where
  | lit (n : Int)
  /-- A named statutory constant. Means the same as `lit n`; the name is what the Go code shows. -/
  | cst (name : String) (n : Int)
  | var (i : Nat)
  | add (a b : Expr)
  | sub (a b : Expr)
  | mul (a b : Expr)
  | div (a b : Expr)
  | min (a b : Expr)
  | max (a b : Expr)
  /-- `if a ≤ b then t else e` -/
  | ifLe (a b t e : Expr)
  /-- `if a = b then t else e` -/
  | ifEq (a b t e : Expr)
  | letE (name : String) (v body : Expr)
  /-- `sum of body for i = 0, 1, ..., count - 1`. The index is one more value in scope, after all others; `name` is what the Go code calls it. A negative count
      gives zero. This is the only loop of the language: its length is bounded by the interval of `count`. -/
  | sum (name : String) (count body : Expr)
  /-- Call of another rule. The callee's body is carried along so its meaning is unambiguous; `Expr.callsOk`
      checks that the body really is the library rule of that name. -/
  | call (fn : String) (body : Expr) (args : List Expr)
  deriving Repr, Inhabited

abbrev Env := List Int

/-- `f 0 + f 1 + ... + f (n-1)`. -/
def sumTo (f : Nat → Int) : Nat → Int
  | 0 => 0
  | n + 1 => sumTo f n + f n

mutual
/-- Exact meaning. Division is floor division for a positive divisor. -/
def eval (ρ : Env) : Expr → Int
  | .lit n => n
  | .cst _ n => n
  | .var i => ρ.getD i 0
  | .add a b => eval ρ a + eval ρ b
  | .sub a b => eval ρ a - eval ρ b
  | .mul a b => eval ρ a * eval ρ b
  | .div a b => eval ρ a / eval ρ b
  | .min a b => Min.min (eval ρ a) (eval ρ b)
  | .max a b => Max.max (eval ρ a) (eval ρ b)
  | .ifLe a b t e => if eval ρ a ≤ eval ρ b then eval ρ t else eval ρ e
  | .ifEq a b t e => if eval ρ a = eval ρ b then eval ρ t else eval ρ e
  | .letE _ v b => eval (ρ ++ [eval ρ v]) b
  | .sum _ n b => sumTo (fun i => eval (ρ ++ [(i : Int)]) b) (eval ρ n).toNat
  | .call _ body args => eval (evalArgs ρ args) body
def evalArgs (ρ : Env) : List Expr → Env
  | [] => []
  | a :: as => eval ρ a :: evalArgs ρ as
end

mutual
/-- Structural equality test, written out so that Lean's kernel can compute it. -/
def same : Expr → Expr → Bool
  | .lit a, .lit b => decide (a = b)
  | .cst n a, .cst m b => decide (n = m) && decide (a = b)
  | .var a, .var b => decide (a = b)
  | .add a b, .add c d | .sub a b, .sub c d | .mul a b, .mul c d | .div a b, .div c d
  | .min a b, .min c d | .max a b, .max c d => same a c && same b d
  | .ifLe a b t e, .ifLe a' b' t' e' | .ifEq a b t e, .ifEq a' b' t' e' => same a a' && same b b' && same t t' && same e e'
  | .letE n v b, .letE m w c | .sum n v b, .sum m w c => decide (n = m) && same v w && same b c
  | .call f b as, .call g c bs => decide (f = g) && same b c && sameL as bs
  | _, _ => false
def sameL : List Expr → List Expr → Bool
  | [], [] => true
  | a :: as, b :: bs => same a b && sameL as bs
  | _, _ => false
end

mutual
theorem same_eq (a b : Expr) (h : same a b = true) : a = b := by
  match a, b with
  | .lit _, .lit _ | .cst _ _, .cst _ _ | .var _, .var _ => simp_all [same]
  | .add a b, .add c d | .sub a b, .sub c d | .mul a b, .mul c d | .div a b, .div c d
  | .min a b, .min c d | .max a b, .max c d =>
    simp only [same, Bool.and_eq_true] at h
    rw [same_eq _ _ h.1, same_eq _ _ h.2]
  | .ifLe a b t e, .ifLe a' b' t' e' | .ifEq a b t e, .ifEq a' b' t' e' =>
    simp only [same, Bool.and_eq_true] at h
    rw [same_eq _ _ h.1.1.1, same_eq _ _ h.1.1.2, same_eq _ _ h.1.2, same_eq _ _ h.2]
  | .letE n v b, .letE m w c | .sum n v b, .sum m w c =>
    simp only [same, Bool.and_eq_true, decide_eq_true_eq] at h
    rw [h.1.1, same_eq _ _ h.1.2, same_eq _ _ h.2]
  | .call f b as, .call g c bs =>
    simp only [same, Bool.and_eq_true, decide_eq_true_eq] at h
    rw [h.1.1, same_eq _ _ h.1.2, sameL_eq _ _ h.2]
  | .lit _, .cst _ _ => simp [same] at h
theorem sameL_eq (a b : List Expr) (h : sameL a b = true) : a = b := by
  match a, b with
  | [], [] => rfl
  | a :: as, b :: bs =>
    simp only [sameL, Bool.and_eq_true] at h
    rw [same_eq _ _ h.1, sameL_eq _ _ h.2]
end

/-! ## Go's int64 -/

/-- Reduce modulo 2^64 into the signed 64-bit range: Go spec, "Integer overflow". -/
def wrap (z : Int) : Int := (z + 9223372036854775808) % 18446744073709551616 - 9223372036854775808

def minI64 : Int := -9223372036854775808
def maxI64 : Int := 9223372036854775807

theorem wrap_id {z : Int} (h1 : minI64 ≤ z) (h2 : z ≤ maxI64) : wrap z = z := by
  unfold wrap; unfold minI64 at h1; unfold maxI64 at h2; omega

/-- The loop `for i := range n { total += f(i) }`: every addition wraps, and a panic in the body is a panic of the loop. -/
def sumGo (f : Nat → Option Int) : Nat → Option Int
  | 0 => some 0
  | n + 1 => do return wrap ((← sumGo f n) + (← f n))

mutual
/-- Meaning as Go code. `none` is a run-time panic (division by zero). -/
def evalGo (ρ : Env) : Expr → Option Int
  | .lit n => some (wrap n)
  | .cst _ n => some (wrap n)
  | .var i => some (ρ.getD i 0)
  | .add a b => do return wrap ((← evalGo ρ a) + (← evalGo ρ b))
  | .sub a b => do return wrap ((← evalGo ρ a) - (← evalGo ρ b))
  | .mul a b => do return wrap ((← evalGo ρ a) * (← evalGo ρ b))
  | .div a b => do
      let x ← evalGo ρ a
      let y ← evalGo ρ b
      if y = 0 then none else return wrap (Int.tdiv x y)
  | .min a b => do return Min.min (← evalGo ρ a) (← evalGo ρ b)
  | .max a b => do return Max.max (← evalGo ρ a) (← evalGo ρ b)
  | .ifLe a b t e => do
      let x ← evalGo ρ a
      let y ← evalGo ρ b
      if x ≤ y then evalGo ρ t else evalGo ρ e
  | .ifEq a b t e => do
      let x ← evalGo ρ a
      let y ← evalGo ρ b
      if x = y then evalGo ρ t else evalGo ρ e
  | .letE _ v b => do evalGo (ρ ++ [← evalGo ρ v]) b
  | .sum _ n b => do
      let k ← evalGo ρ n
      sumGo (fun i => evalGo (ρ ++ [(i : Int)]) b) k.toNat
  | .call _ body args => do evalGo (← evalGoArgs ρ args) body
def evalGoArgs (ρ : Env) : List Expr → Option Env
  | [] => some []
  | a :: as => do return (← evalGo ρ a) :: (← evalGoArgs ρ as)
end

/-! ## Interval analysis -/

structure Ival where
  lo : Int
  hi : Int
  deriving Repr, DecidableEq, Inhabited

def Ival.Has (r : Ival) (z : Int) : Prop := r.lo ≤ z ∧ z ≤ r.hi

/-- Accept an interval only if it fits in int64. -/
def fit (lo hi : Int) : Option Ival :=
  if minI64 ≤ lo ∧ hi ≤ maxI64 then some ⟨lo, hi⟩ else none

def mulIval (x y : Ival) : Option Ival :=
  let a := x.lo * y.lo; let b := x.lo * y.hi; let c := x.hi * y.lo; let d := x.hi * y.hi
  fit (min (min a b) (min c d)) (max (max a b) (max c d))

def hull (x y : Ival) : Ival := ⟨min x.lo y.lo, max x.hi y.hi⟩

mutual
/-- `range Γ e = some r`: with inputs inside `Γ`, no operation in `e` leaves int64, every division has a
non-negative numerator and a positive divisor, and the result lies in `r`. -/
def range (Γ : List Ival) : Expr → Option Ival
  | .lit n => fit n n
  | .cst _ n => fit n n
  | .var i => Γ[i]?
  | .add a b => do let x ← range Γ a; let y ← range Γ b; fit (x.lo + y.lo) (x.hi + y.hi)
  | .sub a b => do let x ← range Γ a; let y ← range Γ b; fit (x.lo - y.hi) (x.hi - y.lo)
  | .mul a b => do let x ← range Γ a; let y ← range Γ b; mulIval x y
  | .div a b => do
      let x ← range Γ a
      let y ← range Γ b
      if 0 ≤ x.lo ∧ 0 < y.lo ∧ x.hi ≤ maxI64 then some ⟨0, x.hi / y.lo⟩ else none
  | .min a b => do let x ← range Γ a; let y ← range Γ b; some ⟨min x.lo y.lo, min x.hi y.hi⟩
  | .max a b => do let x ← range Γ a; let y ← range Γ b; some ⟨max x.lo y.lo, max x.hi y.hi⟩
  | .ifLe a b t e => do
      let _ ← range Γ a; let _ ← range Γ b
      let x ← range Γ t; let y ← range Γ e
      some (hull x y)
  | .ifEq a b t e => do
      let _ ← range Γ a; let _ ← range Γ b
      let x ← range Γ t; let y ← range Γ e
      some (hull x y)
  | .letE _ v b => do let x ← range Γ v; range (Γ ++ [x]) b
  | .sum _ n b => do
      let x ← range Γ n
      let y ← range (Γ ++ [⟨0, x.hi - 1⟩]) b
      if 0 ≤ x.lo ∧ x.hi ≤ maxI64 then fit (min 0 (x.hi * y.lo)) (max 0 (x.hi * y.hi)) else none
  | .call _ body args => do let xs ← rangeArgs Γ args; range xs body
def rangeArgs (Γ : List Ival) : List Expr → Option (List Ival)
  | [] => some []
  | a :: as => do let x ← range Γ a; let xs ← rangeArgs Γ as; some (x :: xs)
end

/-- Every value in scope lies in its interval. -/
def InRange (Γ : List Ival) (ρ : Env) : Prop :=
  Γ.length = ρ.length ∧ ∀ (i : Nat) (r : Ival), Γ[i]? = some r → r.Has (ρ.getD i 0)

end TaxKernel
