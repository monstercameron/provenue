import Agreement
/-!
# Does the audit notice cheating?

Every theorem here is true and worthless: its "answer" is, in some disguise, the rule. The audit must reject each one with the stated reason. Run by `make verify`; not part of the library.
-/
open TaxKernel TaxKernel.Florida Agreement

namespace Cheat

/-- The rule itself. The theorem says `x = x`. -/
def itself (debt : Int) : Int := intangible.rule.run [debt]
theorem t1 : Fixes intangible.rule itself := fixes fun _ _ _ => rfl

/-- Our constant instead of a number typed again: a wrong rate would be wrong on both sides. -/
def ourConstant (debt : Int) : Int := Spec.percentOf debt intangibleRate.value
theorem t2 : Fixes intangible.rule ourConstant := by inputs x; law [ourConstant, intangibleRate]

/-- The constant hidden two definitions down. -/
def hidden : Int := intangibleRate.value
def viaHelper (x : Int) : Int := x * hidden
def buried (debt : Int) : Int := Spec.roundHalfUp (viaHelper debt) 100000
theorem t3 : Fixes intangible.rule buried := by inputs x; law [buried, viaHelper, hidden, intangibleRate]

/-- Our rounding function instead of a restatement of what rounding means. -/
def ourRounding (debt : Int) : Int := halfUp.run [debt * 200, 100000]
theorem t4 : Fixes intangible.rule ourRounding := fixes fun _ _ _ => rfl

/-- Without a name nobody can read or check it. -/
theorem t5 : Fixes intangible.rule (fun x => Spec.percentOf x 200) := by inputs x; law

/-- An honest restatement, but not a specification by somebody else. -/
def honest (debt : Int) : Int := Spec.percentOf debt 200
theorem t6 : Fixes intangible.rule honest := by inputs x; law [honest]
theorem t7 : Agrees intangible.rule honest "a second author" [] := ⟨t6⟩

/-- Holds only for part of the accepted inputs: not of the required form, so it does not count. -/
theorem t8 : ∀ x, 0 ≤ x → x ≤ 100 → intangible.rule.run [x] = honest x := by
  intro x _ _; exact t6 [x] ⟨rfl, fun i r h => by
    match i, h with
    | 0, h => cases h; exact ⟨by assumption, by show x ≤ maxAmt; unfold maxAmt; omega⟩⟩
end Cheat

open Lean in
run_cmd do
  let env ← getEnv
  let rejected (n : Name) (why : String) : Elab.Command.CommandElabM Unit := do
    match check env n with
    | .error e => unless (e.splitOn why).length > 1 do throwError "{n} was rejected for another reason: {e}"
    | .ok _ => throwError "the audit did not notice {n}"
  rejected ``Cheat.t1 "not independent of the rule"
  rejected ``Cheat.t2 "TaxKernel.Florida.intangibleRate"
  rejected ``Cheat.t3 "uses Cheat.viaHelper uses Cheat.hidden uses TaxKernel"
  rejected ``Cheat.t4 "not independent of the rule"
  rejected ``Cheat.t5 "a name of its own"
  rejected ``Cheat.t7 "not a definition of library Spec"
  match check env ``Cheat.t6 with
  | .ok (some _) => pure ()
  | _ => throwError "the audit rejects an honest restatement"
  match check env ``Cheat.t8 with
  | .ok none => pure ()
  | _ => throwError "the audit counts a theorem about part of the inputs"
  match specIsolated [(`Spec.Bad, [`Init, `Spec.Basic, `TaxKernel.Rule])], specIsolated [(`Spec.Good, [`Init, `Spec.Basic])] with
  | .error _, .ok _ => pure ()
  | _, _ => throwError "the import check of Spec does not work"
  logInfo "audit test: 6 worthless theorems rejected, 1 partial theorem not counted, 1 forbidden import rejected, 1 honest theorem accepted"
