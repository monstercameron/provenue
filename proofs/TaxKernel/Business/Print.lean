import TaxKernel.Print
import TaxKernel.Business.Plans
import TaxKernel.Business.Places
import TaxKernel.Business.Calendar
/-!
# Printing plans as Go

Every plan becomes a type with one field for each input, and a method `Run` with one assignment for each step. Expressions are printed by the same function as the rules. A second, independent text (one line
for each input, total and step) goes to `kernel/testdata/plans.sexp`; `kernel/plan_test.go` parses the Go source, rebuilds that text from it and compares. Like the printer of the rules, this file is trusted only
as far as that test goes.
-/
namespace TaxKernel.Business
open TaxKernel

def goStr (s : String) : String :=
  "\"" ++ String.join (s.toList.map fun c =>
    if c = '"' then "\\\"" else if c = '\\' then "\\\\" else if c = '\n' then "\\n" else c.toString) ++ "\""
def upperFirst (s : String) : String := match s.toList with
  | c :: cs => String.ofList (c.toUpper :: cs)
  | [] => s

def Plan.rowName (p : Plan) : String := p.name ++ "Row"
def Plan.scope (p : Plan) : List String := p.names
def Plan.rowScope (p : Plan) : List String := p.inputs.map (·.name) ++ p.rowInputs.map (·.name)

def Cmp.go : Cmp → String | .eq => "==" | .ne => "!=" | .le => "<=" | .ge => ">="
def Cond.go (ns : List String) (c : Cond) : P String := match ns[c.var]? with
  | some n => pure s!"{n} {c.cmp.go} {goInt c.lit}"
  | none => throw "condition on a value out of scope"
/-- What the amount was computed on: the stated base, or the first argument. -/
def Step.baseExpr (s : Step) : Option Expr := s.base <|> match s.val with
  | .tax _ args => args.head?
  | .amount _ => none
def refuse (plan name : String) (lo hi : Int) : String := s!"return nil, &RangeError\{\"{plan}\", \"{name}\", {name}, {goInt lo}, {goInt hi}}"
def inputCheck (plan ind : String) (i : Input) : String :=
  s!"{ind}if {i.name} < {goInt i.lo} || {i.name} > {goInt i.hi} \{\n{ind}\t{refuse plan i.name i.lo i.hi}\n{ind}}\n"

/-- One step. A value that does not apply stays zero. -/
def Step.go (plan : String) (ns : List String) (k : Nat) (s : Step) : P String := do
  let e ← goExpr ns 0 s.val.expr
  let cs ← s.conds.mapM (·.go ns)
  let ind := if cs.isEmpty then "\t" else "\t\t"
  let shown ← match s.shown with
    | .tax | .taxIfDue => do
      let args ← match s.val with
        | .tax _ as => as.mapM (goExpr ns 0)
        | .amount _ => pure []
      let some b := s.baseExpr | throw s!"{s.id}: no base"
      pure s!"{ind}a.tax({k}, {", ".intercalate (s.id :: (← goExpr ns 0 b) :: args)})\n"
    | .income | .incomeIfAny | .result => pure s!"{ind}a.income({k}, {s.id})\n"
    | .assumption => pure s!"{ind}a.assume({k})\n"
    | .hidden => pure ""
  let guard := match s.guard with
    | some g => s!"{ind}if {s.id} < {goInt g.lo} || {s.id} > {goInt g.hi} \{\n{ind}\t{refuse plan s.id g.lo g.hi}\n{ind}}\n"
    | none => ""
  if cs.isEmpty then pure s!"\tvar {s.id} int64 = {e}\n{guard}{shown}"
  else pure s!"\tvar {s.id} int64\n\tif {" && ".intercalate cs} \{\n\t\t{s.id} = {e}\n{guard}{shown}\t}\n"

/-- One total over the rows: `count` times what one member adds. -/
def RowSum.go (plan : String) (ns : List String) (s : RowSum) : P String := do
  let one := s.id ++ "Each"
  pure (s!"\t\tvar {one} int64 = {← goExpr ns 0 s.each}\n\t\tif {one} > {goInt s.cap} \{\n\t\t\t{refuse plan one 0 s.cap}\n\t\t}\n" ++
    s!"\t\t{s.id} += {← goExpr ns 2 s.count} * {one}\n\t\tif {s.id} > {goInt s.hi} \{\n\t\t\t{refuse plan s.id 0 s.hi}\n\t\t}\n")

def Input.field (i : Input) : String := s!"\t{upperFirst i.name} int64 // {i.doc}{if i.unit.startsWith "choice:" ∧ i.hi ≤ 9 then ": " ++ ", ".intercalate (((i.unit.drop 7).toString.splitOn ",").zipIdx.map fun (l, k) => s!"{k} {l}") else ""}\n"
def unpack (from_ ind : String) (is : List Input) : String := String.join (is.map fun i => s!"{ind}{i.name} := {from_}.{upperFirst i.name}\n")

/-- A choice may end with "Not stated". The Go code gets a name for it, so that no caller writes the number. -/
def goUnstated (p : Plan) : String := String.join ((p.inputs.filter fun i => i.unit.endsWith ",Not stated").map fun i =>
  comment "" s!"{p.name}{upperFirst i.name}NotStated is the value of {p.name}Plan.{upperFirst i.name} when the user did not say. The plan refuses it if a tax depends on the answer." ++
  s!"const {p.name}{upperFirst i.name}NotStated = {goInt i.hi}\n\n")

def Plan.go (p : Plan) : P String := do
  let ns := p.scope
  let fields := p.steps.filter (·.field ≠ "")
  let rows := if p.rows = "" then "" else comment "\t" s!"{p.rows} may be empty." ++ s!"\t{p.rows} []{p.rowName}\n"
  let mut out := s!"{comment "" s!"{p.name}Plan holds the inputs of the plan for {p.doc}"}type {p.name}Plan struct \{\n{String.join (p.inputs.map Input.field)}{rows}}\n\n"
  if p.rows ≠ "" then out := out ++ s!"{comment "" s!"{p.rowName} is one entry of {p.name}Plan.{p.rows}."}type {p.rowName} struct \{\n{String.join (p.rowInputs.map Input.field)}}\n\n"
  out := out ++ s!"// {p.name}Answer holds the named results of {p.name}Plan.\ntype {p.name}Answer struct \{\n\tAnswer\n{String.join (fields.map fun s => s!"\t{s.field} int64\n")}}\n\n"
  out := out ++ s!"// Run works out the plan. It returns a *RangeError for input outside the range covered by the proofs.\nfunc (p {p.name}Plan) Run() (*{p.name}Answer, error) \{\n"
  out := out ++ unpack "p" "\t" p.inputs ++ String.join (p.inputs.map (inputCheck p.name "\t"))
  if p.rows ≠ "" then
    out := out ++ s!"\tvar {", ".intercalate (p.sums.map (·.id))} int64\n\tfor _, r := range p.{p.rows} \{\n" ++ unpack "r" "\t\t" p.rowInputs ++ String.join (p.rowInputs.map (inputCheck p.name "\t\t"))
    for s in p.sums do out := out ++ (← s.go p.name p.rowScope)
    out := out ++ "\t}\n"
  out := out ++ s!"\ta := Answer\{plan: {lowerFirst p.name}Steps}\n"
  for (s, k) in p.steps.zipIdx do out := out ++ (← s.go p.name (ns.take (p.first + k)) k)
  out := out ++ s!"\ta.Values = []int64\{{", ".intercalate ns}}\n"
  out := goUnstated p ++ out
  pure (out ++ s!"\treturn &{p.name}Answer\{{", ".intercalate ("a" :: fields.map (·.id))}}, nil\n}\n")

def Step.fields (p : Plan) (k : Nat) (s : Step) : List (String × String) :=
  let mark := match p.marks[p.first + k]? with | some (some m) => m | _ => default
  let txt := [("ID", s.id), ("Shown", s.shown.text), ("Label", s.label), ("Government", s.gov.text), ("PaidBy", s.by_.text), ("Form", s.form), ("Due", s.due), ("Note", s.note), ("Period", s.per.text)] ++
    (match s.source with | some t => [("Rule", t.rule.fn), ("Settles", t.settles.text), ("PeriodLaw", t.law.cite)] | none => [])
  (txt.filter (·.2 ≠ "")) ++ (if mark.estimate then [("Estimate", "true")] else [])
/-- What the reader is told about each step. -/
def Plan.goTable (p : Plan) : String :=
  s!"var {lowerFirst p.name}Steps = []planStep\{\n" ++ String.join (p.steps.zipIdx.map fun (s, k) =>
    s!"\t\{{", ".intercalate ((s.fields p k).map fun (f, v) => s!"{f}: {if f = "Estimate" then v else goStr v}")}},\n") ++ "}\n"

/-- The questions behind a refusal, for the user interface. -/
def goScope (plan : String) (qs : List ScopeQuestion) : String :=
  s!"// {plan}Scope lists the questions that {plan}Plan asks before it answers. No answer is refused, and so is yes, except where Refusal is empty: there the answer decides whether one line is due.\nvar {plan}Scope = []ScopeQuestion\{\n" ++
  String.join (qs.map fun q => s!"\t\{ID: {goStr q.id}, Group: {goStr q.group},\n\t\tQuestion: {goStr q.question},\n\t\tRefusal: {goStr q.refusal},\n\t\tCite: {goStr q.cite},\n\t\tSource: {goStr q.source}, Quote: {goStr q.quote}},\n") ++ "}\n"

/-- The conditions that a plan neither asks nor decides, with the rules of the lines that rest on them. -/
def goOpen (plan : String) (cs : List (Condition × List String)) : String :=
  s!"\t{goStr plan}: \{\n" ++ String.join (cs.map fun (c, rules) =>
    s!"\t\t\{Rules: []string\{{", ".intercalate (rules.map goStr)}},\n\t\t\tCondition: Condition\{Text: {goStr c.text}, Cite: {goStr c.cite},\n\t\t\t\tSource: {goStr c.source}, Quote: {goStr c.quote}}},\n") ++ "\t},\n"

/-! ## The second text, for the comparison -/

def bar (fs : List String) : String := "|".intercalate fs ++ "\n"
def Input.sexpLine (kind : String) (i : Input) : String := bar [kind, i.name, toString i.lo, toString i.hi]
def Step.sexpLine (p : Plan) (k : Nat) (s : Step) : String :=
  let ns := p.scope.take (p.first + k)
  let conds := String.intercalate " && " (s.conds.map fun c => s!"{ns.getD c.var "?"} {c.cmp.go} {c.lit}")
  let guard := match s.guard with | some g => s!"{g.lo}:{g.hi}" | none => ""
  let base := if s.shown.isTax then (match s.baseExpr with | some b => sexp ns b | none => "?") else ""
  bar (["step", s.id, conds, sexp ns s.val.expr, guard, base, s.field] ++ (s.fields p k).tail.map fun (f, v) => s!"{f}={v}")
def Plan.sexpLines (p : Plan) : String :=
  bar ["plan", p.name, p.rows] ++ String.join (p.inputs.map (Input.sexpLine "input")) ++ String.join (p.rowInputs.map (Input.sexpLine "row")) ++
  String.join (p.sums.map fun s => bar ["sum", s.id, sexp p.rowScope s.count, sexp p.rowScope s.each, toString s.cap, toString s.hi]) ++
  String.join (p.steps.zipIdx.map fun (s, k) => s.sexpLine p k)

/-! ## Places -/

def goPlaces : String :=
  "// placeTable has one row for every label of every place. Chart is the row of the Property Appraiser's millage chart, or -1 when the label does not name a single row.\nvar placeTable = []foundPlace{\n" ++
  String.join (Lookup.map fun f => s!"\t\{{goStr f.label}, {f.zone}, {match f.row with | some k => toString k | none => "-1"}},\n") ++ "}\n"
def placeLines : String := String.join (Lookup.map fun f => bar [f.label, toString f.zone, match f.row with | some k => toString k | none => "-1"])

/-! ## The calendar -/

def Applies.go : Applies → String
  | .always => ""
  | .lines rs => s!" Rules: []string\{{", ".intercalate (rs.map goStr)}},"
  | .choice i vs => s!" Input: {goStr i}, Values: []int64\{{", ".intercalate (vs.map toString)}},"
  | .given i => s!" Input: {goStr i},"
def Applies.line : Applies → String
  | .always => "always"
  | .lines rs => " ".intercalate ("rules" :: rs)
  | .choice i vs => " ".intercalate ("input" :: i :: vs.map toString)
  | .given i => "input " ++ i
/-- The due dates for one tax year, one element for each date. -/
def goCalendar (y : Int) : String :=
  s!"// DueDates lists the returns and payments for the taxes of {y}, in the order of the calendar in proofs/TaxKernel/Business/Calendar.lean.\nvar DueDates = []DueDate\{\n" ++
  String.join (Returns.flatMap fun e => (e.dates y).map fun (x, due, pay) =>
    s!"\t\{Form: {goStr e.form}, What: {goStr e.what}, Government: {goStr e.gov.text},\n\t\tLawDay: {goStr x.iso}, Due: {goStr due.iso}, PayBy: {goStr pay.iso},{e.applies.go}\n\t\tLaw: {goStr e.law.cite}, MovedBy: {goStr ("; ".intercalate (e.move.passages.map (·.cite)).eraseDups)}, Note: {goStr e.move.note}},\n") ++ "}\n"
/-- The same dates in another form, to compare the printed Go table with. -/
def calendarLines (y : Int) : String := String.join (Returns.flatMap fun e => (e.dates y).map fun (x, due, pay) =>
  bar [e.form, e.what, e.gov.text, x.iso, due.iso, pay.iso, e.applies.line, e.law.cite])
/-- Every passage behind the calendar with what it is for. `tools/lawcheck.py` compares them with the archived law. -/
def calendarPassages : List (String × Passage) :=
  (Returns.flatMap fun e => (e.form, e.law) :: e.move.passages.map (e.form, ·)) ++ (dcHolidays ++ floridaHolidays).map fun h => (h.name, h.law)

end TaxKernel.Business
