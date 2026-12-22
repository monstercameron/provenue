import TaxKernel
import TaxKernel.Business.Print
import TaxKernel.Business.Asked
/-!
`lake exe emit OUT` writes the Go kernel, the round-trip file and test vectors from the proved library.
-/
open TaxKernel TaxKernel.Business

/-- The plans that ask questions, with their questions. -/
def questionsOf : List (Plan × List ScopeQuestion) :=
  [(freelancerPlan, freelancerScope), (salePlan, saleQuestions.map (·.toScopeQuestion)), (closingPlan, closingQuestions.map (·.toScopeQuestion))]

def header := "// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.\n\npackage kernel\n\n"

def ok (name : String) (p : P String) : IO String := match p with
  | .ok s => pure s
  | .error e => throw (IO.userError s!"{name}: {e}")

def goParams : String := Id.run do
  let mut out := header ++ "// Statutory constants. Money is in cents, rates are per 100,000.\nconst (\n"
  for p in Params do
    let why := if p.shown = "" then p.unit else s!"{p.shown} — {p.cite}"
    out := out ++ s!"\t{p.name} = {goInt p.value} // {why}\n"
  return out ++ ")\n"

def goBranch (c : Condition) : String :=
  match c.branch with
  | .always => ""
  | .on name vs => s!", Branch: &Branch\{Input: {goStr name}, Values: []int64\{{", ".intercalate (vs.map goInt)}}}"

def goRegistry : String := Id.run do
  let mut out := header ++ "// Rules lists every exported rule, in a stable order.\nvar Rules = []Rule{\n"
  for r in Rules do
    if r.cat = "helper" then continue
    let ins := String.join (r.inputs.map fun i =>
      s!"\t\t\t\{Name: {goStr i.name}, Unit: {goStr i.unit}, Min: {goInt i.lo}, Max: {goInt i.hi}, Doc: {goStr i.doc}},\n")
    let conds := if r.allConditions.isEmpty then "" else "\t\tConditions: []Condition{\n" ++ String.join (r.allConditions.map fun c =>
      s!"\t\t\t\{Text: {goStr c.text}, Cite: {goStr c.cite},\n\t\t\t\tSource: {goStr c.source}, Quote: {goStr c.quote}{goBranch c}},\n") ++ "\t\t},\n"
    let args := ", ".intercalate ((List.range r.inputs.length).map fun i => s!"a[{i}]")
    out := out ++ s!"\t\{\n\t\tName: {goStr r.fn}, Title: {goStr r.title}, Jurisdiction: {goStr r.jur}, Category: {goStr r.cat},\n\t\tUnit: {goStr r.unit}, Doc: {goStr r.doc},\n\t\tLaw: {goStr r.cite},\n\t\tRecords: []string\{{", ".intercalate (r.records.map goStr)}},\n\t\tInputs: []Input\{\n{ins}\t\t},\n{conds}\t\tcall: func(a []int64) (int64, error) \{ return {r.fn}({args}) },\n\t},\n"
  return out ++ "}\n"

def json (s : String) : String := "\"" ++ String.join (s.toList.map fun c =>
    if c = '"' then "\\\"" else if c = '\\' then "\\\\" else if c = '\n' then "\\n" else if c = '\t' then "\\t" else c.toString) ++ "\""

def paramsJson : String :=
  "[\n" ++ ",\n".intercalate (((Params ++ CrossChecks).filter (·.shown ≠ "")).map fun p =>
    s!"\{\"name\":{json p.name},\"value\":{p.value},\"unit\":{json p.unit},\"shown\":{json p.shown},\"cite\":{json p.cite},\"source\":{json p.source},\"quote\":{json p.quote}}") ++ "\n]\n"

def branchJson (c : Condition) : String :=
  match c.branch with
  | .always => ""
  | .on name vs => s!",\"branch\":\{\"input\":{json name},\"values\":[{",".intercalate (vs.map toString)}]}"

/-- Every condition with its rule, so that `tools/lawcheck.py` can compare the quotes with the archived law. -/
def conditionsJson : String :=
  "[\n" ++ ",\n".intercalate (Rules.flatMap fun r => r.allConditions.map fun c =>
    s!"\{\"rule\":{json r.fn},\"text\":{json c.text},\"cite\":{json c.cite},\"source\":{json c.source},\"quote\":{json c.quote}{branchJson c}}") ++ ",\n" ++ ",\n".intercalate (questionsOf.flatMap fun (p, qs) => qs.map fun q =>
    s!"\{\"rule\":{json p.name},\"text\":{json q.question},\"cite\":{json q.cite},\"source\":{json q.source},\"quote\":{json q.quote}}") ++ "\n]\n"

def calendarJson : String :=
  "[\n" ++ ",\n".intercalate (calendarPassages.map fun (what, p) =>
    s!"\{\"for\":{json what},\"cite\":{json p.cite},\"source\":{json p.source},\"quote\":{json p.quote}}") ++ "\n]\n"

/-- Values worth trying for one input: ends of the range and both sides of every constant in the rule. -/
def probes (r : Rule) (i : Input) : List Int :=
  let cs := (r.body.csts.map (·.2)) ++ (r.inputs.map (·.hi)).filter (· ≤ 100)
  let near := cs.flatMap fun c => [c - 1, c, c + 1]
  let base := [i.lo, i.lo + 1, i.lo + 2, i.hi - 1, i.hi, (i.lo + i.hi) / 2]
  ((base ++ near).filter fun x => i.lo ≤ x ∧ x ≤ i.hi).eraseDups

/-- Test points: probes chosen pseudo-randomly per input, mixed with values spread over several magnitudes. -/
def points (r : Rule) (n : Nat) : List (List Int) := Id.run do
  let ps := r.inputs.map (probes r)
  let mut seed : Nat := 88172645463325252
  let mut out := []
  for _ in [0:n] do
    let mut pt := []
    for (i, cand) in r.inputs.zip ps do
      seed := (seed * 6364136223846793005 + 1442695040888963407) % 18446744073709551616
      let x : Nat := seed / 4294967296
      seed := (seed * 6364136223846793005 + 1442695040888963407) % 18446744073709551616
      let y : Nat := seed / 2048
      let z : Int :=
        if x % 2 = 0 ∧ cand ≠ [] then cand[(x / 2) % cand.length]?.getD i.lo
        else
          let mag := 10 ^ (1 + (x / 2) % 13)
          let span := min (i.hi - i.lo + 1) mag
          i.lo + (y : Int) % span
      pt := pt ++ [z]
    out := pt :: out
  return out.eraseDups

/-- Input for one plan: mostly values of everyday size, sometimes the ends of a range. `seed` steps through a fixed sequence, so every run writes the same file. -/
def planValue (i : Input) : StateM Nat Int := do
  let next : StateM Nat Nat := do
    set (((← get) * 6364136223846793005 + 1442695040888963407) % 18446744073709551616)
    pure ((← get) / 4294967296)
  let x ← next
  let y ← next
  let ends := [i.lo, min (i.lo + 1) i.hi, max (i.hi - 1) i.lo, i.hi]
  if x % 16 = 0 then pure (ends[(x / 16) % 4]?.getD i.lo)
  else if x % 16 < 4 ∧ i.hi > 100 then pure (max i.lo (min i.hi 0))
  else pure (i.lo + (y : Int) % (min (i.hi - i.lo + 1) (10 ^ (3 + (x / 16) % 7))))
def planPoint (p : Plan) : StateM Nat (List Int × List (List Int)) := do
  let ρ ← p.inputs.mapM planValue
  -- Random answers to its many questions are never all "no", so every second point of this plan says no to each of them.
  if p.name = freelancerPlan.name ∧ (← get) / 65536 % 2 = 0 then
    return ((p.inputs.zip ρ).map fun (i, v) => 
      if freelancerScope.any (·.id = i.name) then 1
      else if i.name = "grossReceipts" then 2000000 + v % 24000000
      -- mostly below the limit for a SEP, or few points would be accepted
      else if i.name = "sepContribution" then v % 1000000
      else v % 2000000, [])
  -- The same for the sale and the purchase, but with no answer left open and with both answers to a question that switches a line on or off.
  let questions := if p.name = salePlan.name then saleQuestions else if p.name = closingPlan.name then closingQuestions else []
  let ρ := if (← get) / 65536 % 2 = 0 then (p.inputs.zip ρ).map fun (i, v) => match questions.find? (·.id = i.name) with
      | some q => if q.switches then v % 2 else 0
      | none => v
    else ρ
  if p.rows = "" then return (ρ, [])
  let n ← modifyGet fun s => ((s / 65536) % 4, s)
  let rows ← (List.replicate n ()).mapM fun _ => p.rowInputs.mapM planValue
  return (ρ, rows)

def words (l : List Int) : String := " ".intercalate (l.map toString)

def main (args : List String) : IO Unit := do
  unless scopeProblems.isEmpty do throw (IO.userError ("; ".intercalate scopeProblems))
  unless questionProblems.isEmpty do throw (IO.userError ("\n".intercalate questionProblems))
  let out := args.headD "../kernel"
  IO.FS.createDirAll s!"{out}/testdata"
  let mut files : List (String × String) := []
  for (jur, file, text) in [("shared", "shared", "Shared helpers and totals."), ("federal", "federal", "Federal taxes."),
      ("florida", "florida", "State of Florida taxes."), ("miami-dade", "miamidade", "Miami-Dade County taxes."),
      ("combined", "combined", "Results that combine several taxes.")] do
    let mut s := header ++ s!"// {text}\n"
    for r in Rules.filter (·.jur = jur) do s := s ++ "\n" ++ (← ok r.fn r.go)
    files := (s!"{file}_gen.go", s) :: files
  for (f, s) in files do IO.FS.writeFile s!"{out}/{f}" s
  IO.FS.writeFile s!"{out}/params_gen.go" goParams
  IO.FS.writeFile s!"{out}/registry_gen.go" goRegistry
  IO.FS.writeFile s!"{out}/testdata/rules.sexp" (String.join (Rules.map (·.sexpLine ++ "\n")))
  IO.FS.writeFile s!"{out}/testdata/params.json" paramsJson
  IO.FS.writeFile s!"{out}/testdata/conditions.json" conditionsJson
  let h ← IO.FS.Handle.mk s!"{out}/testdata/vectors.txt" .write
  let mut n := 0
  for r in Rules.filter (·.cat ≠ "helper") do
    for pt in points r 400 do
      h.putStrLn s!"{r.fn} {" ".intercalate (pt.map toString)} = {r.run pt}"
      n := n + 1
  let mut plans := header
  for p in Plans do plans := plans ++ (← ok p.name p.go) ++ "\n" ++ p.goTable ++ "\n"
  IO.FS.writeFile s!"{out}/plan_gen.go" plans
  IO.FS.writeFile s!"{out}/places_gen.go" (header ++ goPlaces)
  IO.FS.writeFile s!"{out}/scope_gen.go" (header ++ "\n".intercalate (questionsOf.map fun (p, qs) => goScope p.name qs) ++
    "\n// OpenConditions lists, by plan, the conditions of its rules that the plan neither asks nor decides. Rules names the lines that rest on each.\nvar OpenConditions = map[string][]OpenCondition{\n" ++
    String.join (conditionsOf.map fun (p, qs, settled) => goOpen p.name ((p.openConditions qs settled).map fun o => (o.cond, o.rules))) ++ "}\n")
  IO.FS.writeFile s!"{out}/testdata/plans.sexp" (String.join (Plans.map Plan.sexpLines))
  IO.FS.writeFile s!"{out}/testdata/places.txt" placeLines
  IO.FS.writeFile s!"{out}/calendar_gen.go" (header ++ goCalendar 2026)
  IO.FS.writeFile s!"{out}/testdata/calendar.txt" (calendarLines 2026)
  IO.FS.writeFile s!"{out}/testdata/calendar.json" calendarJson
  let h ← IO.FS.Handle.mk s!"{out}/testdata/plan_vectors.txt" .write
  for p in Plans do
    let mut seed : Nat := 88172645463325252
    let mut accepted := 0
    for _ in [0:400] do
      let ((ρ, rows), s) := (planPoint p).run seed
      seed := s
      let result ← match p.run ρ rows with
        | some out => do accepted := accepted + 1; pure (words out)
        | none => pure "refused"
      h.putStrLn ("|".intercalate [p.name, words ρ, ";".intercalate (rows.map words), result])
    IO.println s!"plan {p.name}: {p.steps.length} steps, 400 vectors, {accepted} accepted"
  IO.println s!"{Rules.length} rules, {Params.length} constants, {n} vectors"
