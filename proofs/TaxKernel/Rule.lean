import TaxKernel.Sound
/-!
# Rules, statutory constants and the checks every rule must pass
-/
namespace TaxKernel

/-- A number taken from the law. `shown` is how the source writes it, `quote` is the verbatim passage in the archived
file `source`. `tools/lawcheck` verifies that the quote is in the file, that `shown` is in the quote, and that
`value` is `shown` converted to `unit`. -/
structure Param where
  name : String
  value : Int
  /-- cents | rate (per 100,000) | mill4 (1/10,000 mill) | count | ucents (1/1,000,000 dollar) -/
  unit : String
  shown : String
  cite : String
  source : String
  quote : String
  deriving Repr, Inhabited

/-- Use a statutory constant in a rule. -/
def Param.e (p : Param) : Expr := .cst p.name p.value
instance : Coe Param Expr := ⟨Param.e⟩

structure Input where
  name : String
  /-- cents | count | flag | rate | mill4 | choice:a,b,c | qty -/
  unit : String
  lo : Int
  hi : Int
  doc : String
  deriving Repr, Inhabited

/-- The default keeps four-field condition literals unconditional, including in independent rule files. -/
inductive ConditionBranch where
  | always
  | on (input : String) (values : List Int)
  deriving Repr, Inhabited

attribute [class] ConditionBranch
instance : ConditionBranch := .always

/-- A fact that decides whether a rule applies at all and that the rule does not test. The result of the rule is the tax only
when every condition is true. `tools/lawcheck` verifies that `quote` is in the archived file `source`. -/
structure Condition where
  /-- one plain statement the user can answer yes or no to, true when the rule applies -/
  text : String
  cite : String
  source : String
  quote : String
  [branch : ConditionBranch]
  deriving Repr, Inhabited

/-- Ask a question only on the listed input choices. -/
def whenInput (name : String) (values : List Int) (c : Condition) : Condition :=
  { c with branch := .on name values }

structure Rule where
  /-- Go function name. -/
  fn : String
  title : String
  /-- federal | florida | miami-dade | combined | shared -/
  jur : String
  /-- payroll | income | sales | property | excise | transfer | penalty | helper -/
  cat : String
  /-- ids of the research records this rule implements -/
  records : List String := []
  cite : String := ""
  doc : String
  /-- What must be true for the result to be the tax. The rule does not test these facts: it cannot see them. -/
  conditions : List Condition := []
  /-- unit of the result -/
  unit : String := "cents"
  inputs : List Input
  body : Expr
  deriving Repr, Inhabited

def Rule.ivals (r : Rule) : List Ival := r.inputs.map fun i => ⟨i.lo, i.hi⟩

/-- The inputs satisfy the declared domain. -/
def Rule.Dom (r : Rule) (ρ : Env) : Prop := InRange r.ivals ρ

/-- Value of the rule, as mathematics. -/
def Rule.run (r : Rule) (ρ : Env) : Int := eval ρ r.body

/-- Call a rule from another rule. -/
def Rule.app (r : Rule) (args : List Expr) : Expr := .call r.fn r.body args

def Rule.safe (r : Rule) : Bool :=
  (range r.ivals r.body).isSome && r.ivals.all fun i => decide (minI64 ≤ i.lo ∧ i.hi ≤ maxI64)

/-- **Go code = mathematics**, for any rule passing `safe`, on its whole declared domain. -/
theorem Rule.go_correct (r : Rule) (hs : r.safe = true) (ρ : Env) (h : r.Dom ρ) :
    evalGo ρ r.body = some (r.run ρ) := by
  simp only [Rule.safe, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at hs
  obtain ⟨g, hg⟩ := Option.isSome_iff_exists.1 hs.1
  exact (range_sound r.body h hs.2 hg).1.2

/-! ## Structural checks -/
mutual
/-- All calls, as (name, body) pairs. -/
def Expr.calls : Expr → List (String × Expr)
  | .lit _ | .cst _ _ | .var _ => []
  | .add a b | .sub a b | .mul a b | .div a b | .min a b | .max a b => a.calls ++ b.calls
  | .ifLe a b t e | .ifEq a b t e => a.calls ++ b.calls ++ t.calls ++ e.calls
  | .letE _ v b | .sum _ v b => v.calls ++ b.calls
  | .call f b as => (f, b) :: callsL as
def callsL : List Expr → List (String × Expr)
  | [] => []
  | a :: as => a.calls ++ callsL as
end

mutual
def Expr.csts : Expr → List (String × Int)
  | .cst n v => [(n, v)]
  | .lit _ | .var _ => []
  | .add a b | .sub a b | .mul a b | .div a b | .min a b | .max a b => a.csts ++ b.csts
  | .ifLe a b t e | .ifEq a b t e => a.csts ++ b.csts ++ t.csts ++ e.csts
  | .letE _ v b | .sum _ v b => v.csts ++ b.csts
  | .call _ _ as => cstsL as
def cstsL : List Expr → List (String × Int)
  | [] => []
  | a :: as => a.csts ++ cstsL as
end

mutual
/-- Every variable is in scope (`n` values so far). -/
def Expr.scoped (n : Nat) : Expr → Bool
  | .lit _ | .cst _ _ => true
  | .var i => i < n
  | .add a b | .sub a b | .mul a b | .div a b | .min a b | .max a b => a.scoped n && b.scoped n
  | .ifLe a b t e | .ifEq a b t e => a.scoped n && b.scoped n && t.scoped n && e.scoped n
  | .letE _ v b | .sum _ v b => v.scoped n && b.scoped (n+1)
  | .call _ _ as => scopedL n as
def scopedL (n : Nat) : List Expr → Bool
  | [] => true
  | a :: as => a.scoped n && scopedL n as
end

/-! ## Rounding: what "to the nearest cent" means -/

/-- `t` is `n/d` rounded to the nearest whole, halves up: `t - 1/2 ≤ n/d < t + 1/2`, cleared of fractions. -/
def Nearest (t n d : Int) : Prop := 2 * d * t ≤ 2 * n + d ∧ 2 * n + d < 2 * d * t + 2 * d

/-- `t` is `n/d` rounded up to a whole. -/
def Ceil (t n d : Int) : Prop := n ≤ d * t ∧ d * t < n + d

/-- `t` is `n/d` rounded down to a whole. -/
def Floor (t n d : Int) : Prop := d * t ≤ n ∧ n < d * t + d

/-- The nearest cent is unique, so `Nearest` pins the tax down completely. -/
theorem Nearest.unique {t u n d : Int} (hd : 0 < d) (h1 : Nearest t n d) (h2 : Nearest u n d) : t = u := by
  obtain ⟨a, b⟩ := h1; obtain ⟨c, e⟩ := h2
  have h3 : d * t < d * u + d := by rw [Int.mul_assoc] at *; omega
  have h4 : d * u < d * t + d := by rw [Int.mul_assoc] at *; omega
  have e1 : d * u + d = d * (u + 1) := by rw [Int.mul_add, Int.mul_one]
  have e2 : d * t + d = d * (t + 1) := by rw [Int.mul_add, Int.mul_one]
  rw [e1] at h3; rw [e2] at h4
  have := Int.lt_of_mul_lt_mul_left h3 (by omega)
  have := Int.lt_of_mul_lt_mul_left h4 (by omega)
  omega

end TaxKernel
