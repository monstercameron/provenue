import TaxKernel.Scope
import TaxKernel.Business.Correct
/-!
# Is every condition asked?

A plan that calls a rule takes over the rule's conditions. Each condition is one of three things: asked by the plan, decided by its inputs, or open. An open condition is part of the answer (`kernel.OpenConditions`), so the reader sees what
nobody checked. The comparison is by quote, because the wording of a condition may be improved while the passage stays.

For the sale and the property purchase, `questionProblems` stops `make generate` when a rule gets a new condition: it needs a question, an input, or an entry here that says why it is only shown. For the other plans a new condition is open until
somebody decides otherwise.
-/
namespace TaxKernel.Business
open TaxKernel

/-- A condition that is no question of its own: `how` says what decides it, or why it is only shown. -/
structure Settled where
  quote : String
  /-- true: an input or a sentence of the answer decides it. false: it is listed as open in the answer. -/
  byInput : Bool
  how : String
  deriving Repr, Inhabited

def saleSettled : List Settled :=
  [⟨"when sold at retail in this state", true, "input exempt"⟩,
   ⟨"licensed by the state to sell alcoholic beverages for consumption on the premises, except for hotels and motels", true, "inputs servesAlcohol, inHotel, veterans and place"⟩,
   ⟨"for 45 days commencing with its first day of business", true, "input opened"⟩,
   ⟨"less than 45 days as of the end of its first calendar year is exempt", true, "input opened"⟩,
   ⟨"the establishment must cease or begin collection of the tax effective the following February 1, in accordance with its new exemption status.", true, "the text of input revenueLastYear"⟩,
   ⟨"restaurants, coffee shops, snack bars, wet bars, night clubs, banquet halls, catering or room services", true, "input inHotel"⟩,
   ⟨"If the 1-cent piece is no longer in production", false, "the cash total is shown beside the exact total, and the seller sees how the customer pays"⟩,
   ⟨"each dollar and major fraction of each dollar of the total consideration", false, "a second way to round the tourist tax, which can change it by a cent"⟩,
   ⟨"a proportionate share of the tax shall be paid with each installment", false, "changes when the tax is paid and not how much"⟩,
   ⟨"consumption away from and/or within the environs of the business (take out)", false, "says that Surfside taxes more than one might think; nothing is left out"⟩]

def closingSettled : List Settled :=
  [⟨"made, executed, delivered, sold, transferred, or assigned in the state", true, "the text of input unsecuredNote"⟩,
   ⟨"mortgage, deed of trust, or other lien upon real property situated in this state.", true, "input mortgage and question elsewhere"⟩,
   ⟨"Repealed October 1, 2031", false, "the plan is for 2026"⟩]

/-- What decides conditions of the other plans. Everything that is not here is open. -/
def paycheckSettled : List Settled := []
def payrollSettled : List Settled := []
def propertySettled : List Settled := [⟨"against all appropriately located property", true, "input area"⟩]
def estimateSettled : List Settled :=
  [⟨"Clause (ii) shall not apply if the preceding taxable year was not a taxable year of 12 months, or the corporation did not file a return for such preceding taxable year showing a liability for tax.", true, "input lastYearCounts and the refusal of a year without tax"⟩,
   ⟨"clause (ii) of paragraph (1)(B) shall not apply in the case of a large corporation.", true, "the input about large corporations"⟩,
   ⟨"on the basis of the facts shown on the return for, and the law applicable to, the preceding taxable year", true, "input lastYearCounts"⟩]
def yearSettled : List Settled :=
  [⟨"against all appropriately located property", true, "input area"⟩,
   ⟨"taxpayers doing business within and without this state", true, "input multiState and the sentence onlyFlorida"⟩,
   ⟨"conducting business, earning or receiving income in this state, or being a resident or citizen of this state.", true, "input entity; the plan is for a business in Miami-Dade County"⟩,
   ⟨"the greater of the tax determined under subsection (2)", true, "input minimumTaxGroup"⟩,
   ⟨"Employers notified of their qualification for the Employers' Annual Federal Tax Program (Form 944) are required to file Form 944", true, "the sentence quarterlyForms"⟩,
   ⟨"licensed by the state to sell alcoholic beverages for consumption on the premises, except for hotels and motels", true, "inputs servesAlcohol, inHotel, veterans and place"⟩,
   ⟨"for 45 days commencing with its first day of business", true, "input opened"⟩,
   ⟨"less than 45 days as of the end of its first calendar year is exempt", true, "input opened"⟩,
   ⟨"the establishment must cease or begin collection of the tax effective the following February 1, in accordance with its new exemption status.", true, "the sentence oneStatus"⟩,
   ⟨"restaurants, coffee shops, snack bars, wet bars, night clubs, banquet halls, catering or room services", true, "input inHotel"⟩]

/-- The six plans with their questions and what decides the other conditions. The return of a freelancer keeps its own list (Scope of Freelancer.lean). -/
def conditionsOf : List (Plan × List Question × List Settled) :=
  [(paycheckPlan, [], paycheckSettled), (salePlan, saleQuestions, saleSettled), (closingPlan, closingQuestions, closingSettled), (propertyPlan, [], propertySettled), (payrollPlan, [], payrollSettled),
   (yearPlan, [], yearSettled), (estimatePlan, [], estimateSettled)]

/-- These rules with the rules that they call. -/
def withCallees (names : List String) : List String := Id.run do
  let mut out := names.eraseDups
  for _ in [0:12] do out := (out ++ (Rules.filter fun r => out.contains r.fn).flatMap fun r => r.body.calls.map (·.1)).eraseDups
  return out
/-- The rules that a plan calls, with the rules that those call. -/
def Plan.allCalls (p : Plan) : List String := withCallees ((planCalls p).map (·.1))

/-- The rules behind each value of a plan in order: those it calls, and those behind the values that it reads. A tax line ends the search, because it brings its own conditions. -/
def Plan.behind (p : Plan) : List (List String) := Id.run do
  let own := fun (es : List Expr) => es.flatMap fun e => e.calls.map (·.1)
  let mut out : List (List String) := p.inputs.map (fun _ => []) ++ p.sums.map fun s => own [s.each, s.count]
  for s in p.steps do
    let read := (reads s.val.expr).flatMap fun i => if i < p.first then out.getD i [] else match p.steps[i - p.first]? with
      | some t => if t.shown.isTax then [] else out.getD i []
      | none => []
    out := out ++ [(own [s.val.expr] ++ read).eraseDups]
  return out

/-- An open condition with the rules of the tax lines that rest on it. -/
structure Open where
  cond : Condition
  rules : List String
  deriving Inhabited
def Plan.openConditions (p : Plan) (qs : List Question) (settled : List Settled) : List Open := Id.run do
  let done := (qs.flatMap fun q => q.quote :: q.covers) ++ (settled.filter (·.byInput)).map (·.quote)
  let mut out : List Open := []
  for (s, k) in p.steps.zipIdx do
    let some t := s.source | continue
    unless s.shown.isTax do continue
    for f in withCallees (p.behind.getD (p.first + k) []) do
      for r in Rules.filter (·.fn = f) do
        for c in r.allConditions do
          if done.contains c.quote then continue
          match out.findIdx? (fun o => o.cond.text = c.text ∧ o.cond.quote = c.quote) with
          | some i => out := out.modify i fun o => { o with rules := (o.rules ++ [t.rule.fn]).eraseDups }
          | none => out := out ++ [⟨c, [t.rule.fn]⟩]
  return out

/-- Conditions that nobody asks about, and entries for conditions that no rule has. -/
def askedProblems (p : Plan) (qs : List Question) (settled : List Settled) : List String :=
  let names := p.allCalls
  let have_ := (Rules.filter fun r => names.contains r.fn).flatMap fun r => r.allConditions.map fun c => (r.fn, c.quote)
  let asked := qs.flatMap fun q => q.quote :: q.covers
  let listed := asked ++ settled.map (·.quote)
  (have_.filter fun c => !listed.contains c.2).map (fun c => s!"{p.name}: nobody asks about a condition of {c.1}: {c.2}") ++
  (listed.filter fun t => !have_.any (·.2 = t)).map (fun t => s!"{p.name}: no called rule has the condition: {t}") ++
  (asked.filter fun t => settled.any (·.quote = t)).map (fun t => s!"{p.name}: asked and settled: {t}")

/-- An entry of a list that no called rule has is a leftover. For the plans that ask, a condition without an entry is a gap. -/
def questionProblems : List String := conditionsOf.flatMap fun (p, qs, settled) =>
  (askedProblems p qs settled).filter fun m => !qs.isEmpty || !(m.startsWith s!"{p.name}: nobody asks")

end TaxKernel.Business
