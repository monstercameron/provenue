import Lean.Elab.Tactic
/-!
# Equality by computation, checked by the kernel only

`rfl` first asks Lean's elaborator whether the two sides are equal, and the elaborator gives up on long computations such as a whole business plan. `kernel_rfl` hands the same proof term,
`Eq.refl`, directly to the kernel, which computes it in milliseconds. Nothing is trusted that `rfl` would not trust: a wrong equation is rejected by the kernel when the theorem is added.
-/
open Lean Elab Tactic Meta in
/-- Proves `a = b` when both sides compute to the same value. -/
elab "kernel_rfl" : tactic => do
  let g ← getMainGoal
  let some (α, a, _) := (← instantiateMVars (← g.getType)).eq? | throwError "kernel_rfl: the goal is not an equation"
  g.assign (mkApp2 (mkConst ``Eq.refl [← getLevel α]) α a)
