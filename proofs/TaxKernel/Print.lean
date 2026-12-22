import TaxKernel.Rule
/-!
# Printing rules as Go, and as S-expressions

The Go printer is trusted code, so it is checked from outside: `kernel/roundtrip_test.go` parses the printed Go with Go's own
parser, rebuilds the expression tree and compares it with the S-expression printed here. A printer mistake would have to be
made twice, in two languages, in a way that cancels out.
-/
namespace TaxKernel

private partial def groupDigits (s : String) : String :=
  let rec go (cs : List Char) : List Char :=
    if cs.length ≤ 3 then cs else go (cs.take (cs.length - 3)) ++ ['_'] ++ cs.drop (cs.length - 3)
  String.ofList (go s.toList)

def goInt (n : Int) : String :=
  let d := groupDigits (toString n.natAbs)
  if n < 0 then "-" ++ d else d

def lowerFirst (s : String) : String :=
  match s.toList with
  | c :: cs => String.ofList (c.toLower :: cs)
  | [] => s

abbrev P := Except String

mutual
/-- An expression in value position. `p` is the binding strength of the context (0 none, 1 additive, 2 multiplicative). -/
partial def goExpr (ns : List String) (p : Nat) : Expr → P String
  | .lit n => pure (goInt n)
  | .cst c _ => pure c
  | .var i => match ns[i]? with | some n => pure n | none => throw s!"variable {i} out of scope"
  | .add a b => bin ns p 1 "+" a b
  | .sub a b => bin ns p 1 "-" a b
  | .mul a b => bin ns p 2 "*" a b
  | .div a b => bin ns p 2 "/" a b
  | .min a b => do pure s!"min({← goExpr ns 0 a}, {← goExpr ns 0 b})"
  | .max a b => do pure s!"max({← goExpr ns 0 a}, {← goExpr ns 0 b})"
  | .call f _ as => do pure s!"{lowerFirst f}({", ".intercalate (← as.mapM (goExpr ns 0))})"
  | .ifLe .. | .ifEq .. | .letE .. | .sum .. => throw "statement form in value position"
partial def bin (ns : List String) (p q : Nat) (op : String) (a b : Expr) : P String := do
  let s := s!"{← goExpr ns (q-1) a} {op} {← goExpr ns q b}"
  pure (if q ≤ p then s!"({s})" else s)
end

/-- Statements that leave the value of the expression in `dst` (`none`: return it). `op` is `=`, or `+=` inside a loop. -/
partial def goStmt (ns : List String) (dst : Option String) (ind : String) (e : Expr) (op : String := "=") : P String := do
  match e with
  | .letE n v b =>
    if ns.contains n then throw s!"name {n} bound twice"
    let head ← match v with
      | .ifLe .. | .ifEq .. | .letE .. => do pure s!"{ind}var {n} int64\n{← goStmt ns (some n) ind v}"
      | .sum i c b => do
        if ns.contains i then throw s!"name {i} bound twice"
        pure s!"{ind}var {n} int64\n{ind}for {i} := range {← goExpr ns 0 c} \{\n{← goStmt (ns ++ [i]) (some n) (ind ++ "\t") b "+="}{ind}}\n"
      | _ => do pure s!"{ind}{n} := {← goExpr ns 0 v}\n"
    pure (head ++ (← goStmt (ns ++ [n]) dst ind b op))
  | .sum .. => throw "a sum must be bound to a name"
  | .ifLe a b t f => ite "<=" a b t f
  | .ifEq a b t f => ite "==" a b t f
  | _ => match dst with
    | none => pure s!"{ind}return {← goExpr ns 0 e}\n"
    | some d => pure s!"{ind}{d} {op} {← goExpr ns 0 e}\n"
where ite (rel : String) (a b t f : Expr) : P String := do
  let c := s!"{← goExpr ns 0 a} {rel} {← goExpr ns 0 b}"
  let tb ← goStmt ns dst (ind ++ "\t") t op
  match dst with
  | none => pure s!"{ind}if {c} \{\n{tb}{ind}}\n{← goStmt ns dst ind f}"
  | some _ => pure s!"{ind}if {c} \{\n{tb}{ind}} else \{\n{← goStmt ns dst (ind ++ "\t") f op}{ind}}\n"

partial def sexp (ns : List String) : Expr → String
  | .lit n => toString n
  | .cst c n => s!"(cst {c} {n})"
  | .var i => ns.getD i "?"
  | .add a b => s!"(+ {sexp ns a} {sexp ns b})"
  | .sub a b => s!"(- {sexp ns a} {sexp ns b})"
  | .mul a b => s!"(* {sexp ns a} {sexp ns b})"
  | .div a b => s!"(/ {sexp ns a} {sexp ns b})"
  | .min a b => s!"(min {sexp ns a} {sexp ns b})"
  | .max a b => s!"(max {sexp ns a} {sexp ns b})"
  | .ifLe a b t e => s!"(if<= {sexp ns a} {sexp ns b} {sexp ns t} {sexp ns e})"
  | .ifEq a b t e => s!"(if== {sexp ns a} {sexp ns b} {sexp ns t} {sexp ns e})"
  | .letE n v b => s!"(let {n} {sexp ns v} {sexp (ns ++ [n]) b})"
  | .sum i c b => s!"(sum {i} {sexp ns c} {sexp (ns ++ [i]) b})"
  | .call f _ as => s!"(call {f}{String.join (as.map fun a => " " ++ sexp ns a)})"

/-- Wrap text as Go line comments. -/
def comment (ind text : String) (width : Nat := 100) : String := Id.run do
  let mut out := ""
  for para in text.splitOn "\n" do
    let mut line := ""
    for w in (para.splitOn " ").filter (· ≠ "") do
      if line ≠ "" && line.length + w.length + 1 > width then
        out := out ++ ind ++ "// " ++ line ++ "\n"; line := w
      else line := if line = "" then w else line ++ " " ++ w
    out := out ++ ind ++ (if line = "" then "//" else "// " ++ line) ++ "\n"
  return out

def Rule.names (r : Rule) : List String := r.inputs.map (·.name)

/-- The unit of an input in words. A Go caller sees only `int64`, so the comment must say what one unit is. -/
def unitWords (unit : String) : String :=
  if unit.startsWith "choice:" then
    ", ".intercalate (((unit.drop 7).toString.splitOn ",").zipIdx.map fun (c, i) => s!"{i} {c}")
  else match unit with
    | "cents" => "cents"
    | "count" => "whole number"
    | "flag" => "0 no, 1 yes"
    | "qty" | "hundredths" => "in hundredths: 12.5 is 1250"
    | "rate" => "per 100,000: 1% is 1000"
    | "mill4" => "ten-thousandths of a mill"
    | "fraction" => "millionths: 1,000,000 is all"
    | u => u

/-- One rule as Go: a checked exported function and the unexported body that was proved. -/
def Rule.go (r : Rule) : P String := do
  let ps := ", ".intercalate r.names
  let sig := if r.inputs.isEmpty then "" else ps ++ " int64"
  let docs := comment "" (s!"{r.fn} computes {r.doc}" ++ (if r.cite = "" then "" else s!"\n\nLaw: {r.cite}")) ++
    (if r.inputs.isEmpty then "" else "//\n// Arguments:\n" ++ String.join (r.inputs.map fun i => s!"//   - {i.name}: {i.doc} ({unitWords i.unit})\n"))
  let conds := if r.conditions.isEmpty then "" else
    "//\n// Applies only if:\n" ++ String.join (r.conditions.map fun c => s!"//   - {c.text} ({c.cite})\n")
  let checks := String.join (r.inputs.map fun i =>
    s!"\tif {i.name} < {goInt i.lo} || {i.name} > {goInt i.hi} \{\n\t\treturn 0, &RangeError\{\"{r.fn}\", \"{i.name}\", {i.name}, {goInt i.lo}, {goInt i.hi}}\n\t}\n")
  let inner ← goStmt r.names none "\t" r.body
  let lf := lowerFirst r.fn
  if r.cat = "helper" then
    pure s!"{comment "" s!"{lf} computes {r.doc}"}func {lf}({sig}) int64 \{\n{inner}}\n"
  else
    pure s!"{docs}{conds}func {r.fn}({sig}) (int64, error) \{\n{checks}\treturn {lf}({ps}), nil\n}\n\nfunc {lf}({sig}) int64 \{\n{inner}}\n"

/-- One line per rule: `name|helper or rule|input:lo:hi,...|body`. -/
def Rule.sexpLine (r : Rule) : String :=
  s!"{r.fn}|{if r.cat = "helper" then "helper" else "rule"}|{",".intercalate (r.inputs.map fun i => s!"{i.name}:{i.lo}:{i.hi}")}|{sexp r.names r.body}"

end TaxKernel
