import TaxKernel
import Lean.Elab.Command
/-!
Fails the build if any theorem depends on anything beyond Lean's three standard axioms, and lists the theorems.
Run by `make verify`.
-/
open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let allowed := [``propext, ``Classical.choice, ``Quot.sound]
  let mut n : Nat := 0
  let mut bad : Array (Name × Array Name) := #[]
  let mut all : Array (Name × ConstantInfo) := #[]
  for i in [0:env.header.moduleNames.size] do
    if (`TaxKernel).isPrefixOf env.header.moduleNames[i]! then
      let md := env.header.moduleData[i]!
      all := all ++ md.constNames.zip md.constants
  for (name, info) in all do
    match info with
    | .axiomInfo _ => bad := bad.push (name, #[name])
    | .thmInfo _ =>
      let ax ← liftCoreM (collectAxioms name)
      n := n + 1
      let extra := ax.filter (!allowed.contains ·)
      unless extra.isEmpty do bad := bad.push (name, extra)
    | _ => pure ()
  if bad.isEmpty then logInfo m!"audit: {n} theorems (including compiler-generated lemmas), only standard axioms"
  else throwError "audit: non-standard axioms used: {bad}"
