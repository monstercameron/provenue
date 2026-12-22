import Agreement.Basic
import Agreement.Open
import TaxKernel.Library
import Lean.Elab.Command
/-!
# Is the answer really independent of the rule?

A theorem `Fixes r f` would be worthless if `f` were the rule itself, or were built from our constants: it would say `x = x`. This file checks, for every such theorem in the
library, that everything the definition of `f` uses, followed to the bottom, comes from Lean's core library, from `Spec`, or from plain definitions next to the theorem. One reached
constant of `TaxKernel` (a rule, a statutory constant, an expression, even a helper function) fails the build. So every number in a restatement had to be typed again.

It also checks that files of `Spec` import nothing but Lean's core and each other, and that no file of the two libraries was forgotten.
-/
namespace Agreement
open Lean Elab Command

/-- One theorem that fixes an answer. -/
structure Entry where
  thm : Name
  /-- the function that gives the answer -/
  answer : Name
  file : String
  /-- empty for our own restatement -/
  author : String
  /-- exceptions that the specification knows and the rule does not ask for -/
  switchedOff : List String := []
  deriving Inhabited

def moduleOf (env : Environment) (n : Name) : Option Name := env.getModuleIdxFor? n |>.map (env.header.moduleNames[·]!)

/-- Everything `start` uses, directly or not. Returns the first path to a constant whose module is not allowed. Core modules are not searched: they cannot know our rules. -/
partial def leak (env : Environment) (allowed : List Name) (start : Name) : Option (List Name) := Id.run do
  let mut seen : NameSet := NameSet.empty.insert start
  let mut todo : Array (Name × List Name) := #[(start, [])]
  while h : todo.size > 0 do
    let (n, path) := todo[todo.size - 1]
    todo := todo.pop
    let path := n :: path
    let root := (moduleOf env n).map Name.getRoot
    if let some m := root then
      if m == `Init || m == `Std then continue
      unless allowed.contains m do return some path.reverse
    let some info := env.find? n | continue
    let mut used := info.type.getUsedConstants
    if let some v := info.value? (allowOpaque := true) then used := used ++ v.getUsedConstants
    if let .inductInfo i := info then used := used ++ i.ctors.toArray
    for c in used do
      unless seen.contains c do
        seen := seen.insert c
        todo := todo.push (c, path)
  return none

partial def stringList (e : Lean.Expr) : Option (List String) := match e.getAppFnArgs with
  | (``List.nil, _) => some []
  | (``List.cons, #[_, .lit (.strVal s), t]) => (s :: ·) <$> stringList t
  | _ => none

/-- Check one theorem. The error says what is wrong with it. -/
def check (env : Environment) (thm : Name) : Except String (Option Entry) := do
  let some info := env.find? thm | throw s!"{thm}: no such theorem"
  let file := match moduleOf env thm with
    | some m => "proofs/" ++ "/".intercalate (m.components.map toString) ++ ".lean"
    | none => "this file"
  let name (f : Lean.Expr) : Except String Name := match f.eta with
    | .const n _ => pure n
    | _ => throw s!"{thm}: give the function that states the answer a name of its own"
  match info.type.getAppFnArgs with
  | (``Fixes, #[_, f]) =>
    let f ← name f
    if (moduleOf env f).map Name.getRoot == some `Spec then throw s!"{thm}: {f} is a definition of library Spec; state this theorem with Agrees and name the author"
    if let some path := leak env [`Agreement, `Spec] f then throw s!"{thm}: the answer is not independent of the rule: {" uses ".intercalate (path.map toString)}"
    return some ⟨thm, f, file, "", []⟩
  | (``Agrees, #[_, f, a, l]) =>
    let f ← name f
    let .lit (.strVal author) := a | throw s!"{thm}: the author must be written out as a string"
    let some off := stringList l | throw s!"{thm}: the exceptions must be written out as a list of strings"
    if author.trimAscii.isEmpty then throw s!"{thm}: the author of the specification is missing"
    if (moduleOf env f).map Name.getRoot != some `Spec then throw s!"{thm}: {f} is not a definition of library Spec"
    if let some path := leak env [`Spec] f then throw s!"{thm}: the specification is not independent: {" uses ".intercalate (path.map toString)}"
    return some ⟨thm, f, file, author, off⟩
  | _ => return none

/-- All theorems of the library that fix an answer. A statement with extra hypotheses is not of this form and does not count. -/
def entries (env : Environment) : Except String (Array Entry) := do
  let mut out := #[]
  for i in [0:env.header.moduleNames.size] do
    if (env.header.moduleNames[i]!).getRoot == `Agreement then
      let md := env.header.moduleData[i]!
      for (n, info) in md.constNames.zip md.constants do
        if let .thmInfo _ := info then
          if let some e ← check env n then out := out.push e
  return out

/-- Every module of the library with the modules it imports. -/
def imports (env : Environment) : List (Name × List Name) :=
  (env.header.moduleNames.toList.zip env.header.moduleData.toList).map fun (m, d) => (m, d.imports.toList.map (·.module))

/-- Files of `Spec` may import only Lean's core and each other. -/
def specIsolated (modules : List (Name × List Name)) : Except String Unit := do
  for (m, is) in modules do
    if m.getRoot == `Spec then
      for i in is do
        unless i.getRoot == `Init || i.getRoot == `Spec do throw s!"{m} imports {i}. A specification may see only Lean's core library and Spec."

partial def leanFiles (dir : System.FilePath) : IO (Array System.FilePath) := do
  let mut out := #[]
  for e in ← dir.readDir do
    if ← e.path.isDir then out := out ++ (← leanFiles e.path)
    else if e.path.extension == some "lean" then out := out.push e.path
  return out

/-- Every file on disk is part of the audited library, and no file of `Spec` names our libraries. -/
def filesComplete (env : Environment) : IO Unit := do
  for dir in ["Spec", "Agreement"] do
    for f in ← leanFiles dir do
      let m := (f.withExtension "").components.foldl (init := Name.anonymous) fun n c => .str n c
      unless env.header.moduleNames.contains m do throw <| IO.userError s!"{f} is not imported by {dir}.lean, so nothing checks it"
      if dir == "Spec" then
        let text ← IO.FS.readFile f
        for w in ["TaxKernel", "import Agreement", "Agreement."] do
          if (text.splitOn w).length > 1 then throw <| IO.userError s!"{f} mentions {w}. A specification is written from the law alone."

def str (s : String) : String := (Json.str s).compress

/-- Second half of the audit, run with the rules themselves: each theorem is about the exported rule of that name, and no rule is fixed twice in the same way. -/
def finish (out : Option System.FilePath) (es : List (Entry × TaxKernel.Rule)) : CommandElabM Unit := do
  let exported := TaxKernel.Rules.filter (·.cat ≠ "helper")
  let mut own : Std.HashMap String Entry := {}
  let mut other : Std.HashMap String Entry := {}
  for (e, r) in es do
    let some q := TaxKernel.Rules.find? (·.fn = r.fn) | throwError "{e.thm}: {r.fn} is not a rule of the library"
    unless TaxKernel.same q.body r.body && q.inputs.map (fun i => (i.name, i.unit, i.lo, i.hi)) == r.inputs.map (fun i => (i.name, i.unit, i.lo, i.hi)) do
      throwError "{e.thm}: this is not the rule that the library ships as {r.fn}"
    if q.cat = "helper" then continue
    if e.author = "" then
      if let some o := own[r.fn]? then throwError "{r.fn} is fixed by {o.thm} and by {e.thm}"
      own := own.insert r.fn e
    else
      if let some o := other[r.fn]? then throwError "{r.fn} agrees with {o.thm} and with {e.thm}"
      other := other.insert r.fn e
  for (fn, _) in notFixed do
    unless exported.any (·.fn = fn) do throwError "Agreement/Open.lean lists {fn}, which is not an exported rule"
    if own.contains fn || other.contains fn then throwError "Agreement/Open.lean lists {fn}, but its answer is fixed"
  for d in disputed do
    let some r := exported.find? (·.fn = d.fn) | throwError "Agreement/Open.lean disputes {d.fn}, which is not an exported rule"
    unless own.contains d.fn do throwError "Agreement/Open.lean disputes {d.fn}, but no theorem fixes its answer; list it in notFixed"
    if other.contains d.fn then throwError "Agreement/Open.lean disputes {d.fn}, but it agrees with an independent specification; settle that first"
    unless d.input.length = r.inputs.length && (d.input.zip r.inputs).all (fun (x, i) => decide (i.lo ≤ x ∧ x ≤ i.hi)) do throwError "Agreement/Open.lean: {d.input} is not an input that {d.fn} accepts"
    if r.run d.input = d.law then throwError "{d.fn} now gives {d.law} for {d.input}, as the law does. Check the restatement and remove the entry from Agreement/Open.lean"
  let obj (e : Option Entry) : String := match e with
    | none => "null"
    | some e => s!"\{\"theorem\": {str e.thm.toString}, \"definition\": {str e.answer.toString}, \"file\": {str e.file}, \"author\": {str (if e.author = "" then "this project" else e.author)}, \"switchedOff\": [{", ".intercalate (e.switchedOff.map str)}]}"
  let mut lines := #[]
  for r in exported do
    let dispute := disputed.find? (·.fn = r.fn)
    let fixed := (own.contains r.fn || other.contains r.fn) && dispute.isNone
    let why := if fixed then "" else match dispute with
      | some d => s!"rule and restatement differ from the law: for {d.input} the law gives {d.law}, the rule {r.run d.input}. {d.why}"
      | none => (notFixed.lookup r.fn).getD "no theorem yet"
    lines := lines.push s!" {str r.fn}: \{\"fixed\": {fixed}, \"fixedBy\": {obj own[r.fn]?}, \"agreesWith\": {obj other[r.fn]?}, \"open\": {str why}}"
  if let some out := out then
    IO.FS.writeFile out ("{\n" ++ ",\n".intercalate lines.toList ++ "\n}\n")
  let n := (exported.filter fun r => (own.contains r.fn || other.contains r.fn) && !disputed.any (·.fn = r.fn)).length
  let whole := (other.toList.filter (·.2.switchedOff.isEmpty)).length
  logInfo m!"agreement: {exported.length} exported rules, answer fixed for {n}, not fixed {exported.length - n}. Equal to an independent specification: {whole} with all its exceptions, {other.size - whole} with exceptions switched off"

/-- Theorems of the two libraries rest on Lean's three standard axioms only: no `sorry`, no axiom of ours, no compiled evaluation. -/
def axiomsStandard (env : Environment) : CommandElabM Unit := do
  for i in [0:env.header.moduleNames.size] do
    if [`Agreement, `Spec].contains (env.header.moduleNames[i]!).getRoot then
      let md := env.header.moduleData[i]!
      for (n, info) in md.constNames.zip md.constants do
        if let .axiomInfo _ := info then throwError "{n} is an axiom"
        if let .thmInfo _ := info then
          for a in ← liftCoreM (collectAxioms n) do
            unless [``propext, ``Classical.choice, ``Quot.sound].contains a do throwError "{n} is not proved: it uses {a}"

/-- The whole audit. With a file name it also writes the result as JSON. -/
def audit (out : Option System.FilePath := none) : CommandElabM Unit := do
  let env ← getEnv
  let ok {α : Type} (x : Except String α) : CommandElabM α := match x with
    | .ok a => pure a
    | .error e => throwError e
  ok (specIsolated (imports env))
  filesComplete env
  axiomsStandard env
  let es ← ok (entries env)
  let items ← es.mapM fun e => do
    let get := mkIdent (if e.author = "" then ``Fixes.rule else ``Agrees.rule)
    `(((⟨$(quote e.thm), $(quote e.answer), $(quote e.file), $(quote e.author), $(quote e.switchedOff)⟩ : Entry), $get $(mkCIdent e.thm)))
  let mut chunks : Array (TSyntax `term) := #[]
  for i in [0:items.size:40] do
    chunks := chunks.push (← `(([$(items.extract i (i + 40)),*] : List (Entry × TaxKernel.Rule))))
  let all ← `([$chunks,*].flatten)
  let path ← match out with
    | some p => `(some (System.FilePath.mk $(quote p.toString)))
    | none => `(none)
  elabCommand (← `(run_cmd finish $path $all))

end Agreement
