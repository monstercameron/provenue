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
  /-- Call of another rule. The callee's body is carried along so its meaning is unambiguous; `Expr.callsOk`
      checks that the body really is the library rule of that name. -/
  | call (fn : String) (body : Expr) (args : List Expr)
  deriving Repr, Inhabited, BEq

abbrev Env := List Int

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
  | .call _ body args => eval (evalArgs ρ args) body
def evalArgs (ρ : Env) : List Expr → Env
  | [] => []
  | a :: as => eval ρ a :: evalArgs ρ as
end

/-! ## Go's int64 -/

/-- Reduce modulo 2^64 into the signed 64-bit range: Go spec, "Integer overflow". -/
def wrap (z : Int) : Int := (z + 9223372036854775808) % 18446744073709551616 - 9223372036854775808

def minI64 : Int := -9223372036854775808
def maxI64 : Int := 9223372036854775807

theorem wrap_id {z : Int} (h1 : minI64 ≤ z) (h2 : z ≤ maxI64) : wrap z = z := by
  unfold wrap; unfold minI64 at h1; unfold maxI64 at h2; omega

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
  | .call _ body args => do let xs ← rangeArgs Γ args; range xs body
def rangeArgs (Γ : List Ival) : List Expr → Option (List Ival)
  | [] => some []
  | a :: as => do let x ← range Γ a; let xs ← rangeArgs Γ as; some (x :: xs)
end

/-- Every value in scope lies in its interval. -/
def InRange (Γ : List Ival) (ρ : Env) : Prop :=
  Γ.length = ρ.length ∧ ∀ (i : Nat) (r : Ival), Γ[i]? = some r → r.Has (ρ.getD i 0)

end TaxKernel
