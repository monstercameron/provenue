import TaxKernel
/-!
`lake exe emit OUT` writes the Go kernel, the round-trip file and test vectors from the proved library.
-/
open TaxKernel

def header := "// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.\n\npackage kernel\n\n"

def goStr (s : String) : String :=
  "\"" ++ String.join (s.toList.map fun c =>
    if c = '"' then "\\\"" else if c = '\\' then "\\\\" else if c = '\n' then "\\n" else c.toString) ++ "\""

def ok (name : String) (p : P String) : IO String := match p with
  | .ok s => pure s
  | .error e => throw (IO.userError s!"{name}: {e}")

def goParams : String := Id.run do
  let mut out := header ++ "// Statutory constants. Money is in cents, rates are per 100,000.\nconst (\n"
  for p in Params do
    let why := if p.shown = "" then p.unit else s!"{p.shown} — {p.cite}"
    out := out ++ s!"\t{p.name} = {goInt p.value} // {why}\n"
  return out ++ ")\n"

def goRegistry : String := Id.run do
  let mut out := header ++ "// Rules lists every exported rule, in a stable order.\nvar Rules = []Rule{\n"
  for r in Rules do
    if r.cat = "helper" then continue
    let ins := String.join (r.inputs.map fun i =>
      s!"\t\t\t\{Name: {goStr i.name}, Unit: {goStr i.unit}, Min: {goInt i.lo}, Max: {goInt i.hi}, Doc: {goStr i.doc}},\n")
    let conds := if r.conditions.isEmpty then "" else "\t\tConditions: []Condition{\n" ++ String.join (r.conditions.map fun c =>
      s!"\t\t\t\{Text: {goStr c.text}, Cite: {goStr c.cite},\n\t\t\t\tSource: {goStr c.source}, Quote: {goStr c.quote}},\n") ++ "\t\t},\n"
    let args := ", ".intercalate ((List.range r.inputs.length).map fun i => s!"a[{i}]")
    out := out ++ s!"\t\{\n\t\tName: {goStr r.fn}, Title: {goStr r.title}, Jurisdiction: {goStr r.jur}, Category: {goStr r.cat},\n\t\tUnit: {goStr r.unit}, Doc: {goStr r.doc},\n\t\tLaw: {goStr r.cite},\n\t\tRecords: []string\{{", ".intercalate (r.records.map goStr)}},\n\t\tInputs: []Input\{\n{ins}\t\t},\n{conds}\t\tcall: func(a []int64) (int64, error) \{ return {r.fn}({args}) },\n\t},\n"
  return out ++ "}\n"

def json (s : String) : String := "\"" ++ String.join (s.toList.map fun c =>
    if c = '"' then "\\\"" else if c = '\\' then "\\\\" else if c = '\n' then "\\n" else if c = '\t' then "\\t" else c.toString) ++ "\""

def paramsJson : String :=
  "[\n" ++ ",\n".intercalate (((Params ++ CrossChecks).filter (·.shown ≠ "")).map fun p =>
    s!"\{\"name\":{json p.name},\"value\":{p.value},\"unit\":{json p.unit},\"shown\":{json p.shown},\"cite\":{json p.cite},\"source\":{json p.source},\"quote\":{json p.quote}}") ++ "\n]\n"

/-- Every condition with its rule, so that `tools/lawcheck.py` can compare the quotes with the archived law. -/
def conditionsJson : String :=
  "[\n" ++ ",\n".intercalate (Rules.flatMap fun r => r.conditions.map fun c =>
    s!"\{\"rule\":{json r.fn},\"text\":{json c.text},\"cite\":{json c.cite},\"source\":{json c.source},\"quote\":{json c.quote}}") ++ "\n]\n"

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

def main (args : List String) : IO Unit := do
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
  IO.println s!"{Rules.length} rules, {Params.length} constants, {n} vectors"
