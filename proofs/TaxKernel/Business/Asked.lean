import TaxKernel.Scope
import TaxKernel.Business.Correct
/-!
# Is every condition asked?

A plan that calls a rule takes over the rule's conditions. Each condition is one of three things: asked by the plan, decided by its inputs, or open. An open condition is part of the answer (`kernel.OpenConditions`), so the reader sees what
nobody checked. An entry names a condition by its quote or by its text. The quote is better, because the wording of a condition may be improved while the passage stays. Where a rule has two conditions with the same quote, only the text tells them apart.

A condition can count for some choices only (`ConditionBranch`). Where a plan always passes another choice, the condition is out of the question and appears nowhere.

For the sale and the property purchase, `questionProblems` stops `make generate` when a rule gets a new condition: it needs a question, an input, or an entry here that says why it is only shown. For the other plans a new condition is open until
somebody decides otherwise.
-/
namespace TaxKernel.Business
open TaxKernel

/-- A condition that is no question of its own: `how` says what decides it, or why it is only shown. -/
structure Settled where
  /-- the quote of the condition, or its text -/
  quote : String
  /-- true: an input or a sentence of the answer decides it. false: it is listed as open in the answer. -/
  byInput : Bool
  how : String
  deriving Repr, Inhabited

/-- Three cities can change their resort tax by ordinance, and the archive ends on December 22, 2026. A seller sees the rate on the city's own return. -/
def noticeRate : String := "the rate is that of the archive of December 22, 2026; the city's own return shows a later change"
def saleSettled : List Settled :=
  [⟨"At the rate of 6 percent of the sales price of each item or article of tangible personal property when sold at retail in this state", true, "input exempt"⟩,
   ⟨"for any purpose other than for resale", true, "input exempt"⟩,
   ⟨"The buyer is the final customer and is not purchasing the boat for resale.", true, "input exempt"⟩,
   ⟨"licensed by the state to sell alcoholic beverages for consumption on the premises, except for hotels and motels", true, "inputs servesAlcohol, inHotel, veterans and place"⟩,
   ⟨"for 45 days commencing with its first day of business", true, "input opened"⟩,
   ⟨"less than 45 days as of the end of its first calendar year is exempt", true, "input opened"⟩,
   ⟨"the establishment must cease or begin collection of the tax effective the following February 1, in accordance with its new exemption status.", true, "the text of input revenueLastYear"⟩,
   ⟨"restaurants, coffee shops, snack bars, wet bars, night clubs, banquet halls, catering or room services", true, "input inHotel"⟩,
   ⟨"If the 1-cent piece is no longer in production", false, "the cash total is shown beside the exact total, and the seller sees how the customer pays"⟩,
   ⟨"There is a 4% tax on the rent of a room or rooms in any hotel, motel, rooming house or apartment house", false, noticeRate⟩,
   ⟨"a 2% tax levied on the total sales price of all food, beverages, alcoholic beverages (including beer and wine) sold in any restaurant, bar, or nightclub", false, noticeRate⟩,
   ⟨"a tax of four percent on the rent of every occupancy of a room in any hotel, motel or apartment house in the town", false, noticeRate⟩,
   ⟨"also two percent upon the total sales price of all items of food or beverages sold at retail", false, noticeRate⟩,
   ⟨"The receipt is for the village’s fiscal 2027 fee schedule, October 1, 2026 through September 30, 2027 (checked December 22, 2026).", false, noticeRate⟩,
   ⟨"a proportionate share of the tax shall be paid with each installment", false, "changes when the tax is paid and not how much"⟩,
   ⟨"consumption away from and/or within the environs of the business (take out)", false, "says that Surfside taxes more than one might think; nothing is left out"⟩]

def closingSettled : List Settled :=
  [⟨"The loan is a recorded lien for a Florida real estate purchase or transfer, or domestic financing without foreign borrowers, imported mortgage pools or international bank financing.", true, "the loan is secured by the property that changes hands"⟩,
   ⟨"This is not an interest-free alarm system obligation of $3,500 or less given to the contractor.", true, "the text of input unsecuredNote: a note for part of the price of real property"⟩,
   ⟨"mortgage, deed of trust, or other lien upon real property situated in this state.", true, "input mortgage and question elsewhere"⟩,
   ⟨"the transferor’s United States taxpayer identification number and that the transferor is not a foreign person.", true, "input foreignSeller: a buyer who says yes knows that such a statement is false"⟩,
   ⟨"Repealed October 1, 2031", false, "the plan is for 2026"⟩]

/-- What decides conditions of the other plans. Everything that is not here is open. -/
def predecessorWages : String := "If you took over a business and its workers this year, the wages already paid include what the former owner paid this employee this year"
def paycheckSettled : List Settled := [⟨predecessorWages, true, "the text of input ytdWages"⟩]
def payrollSettled : List Settled := [⟨predecessorWages, true, "input predecessorWages of each group"⟩]
def propertySettled : List Settled := [⟨"against all appropriately located property", true, "input area"⟩]
def estimateSettled : List Settled :=
  [⟨"Clause (ii) shall not apply if the preceding taxable year was not a taxable year of 12 months, or the corporation did not file a return for such preceding taxable year showing a liability for tax.", true, "input lastYearCounts and the refusal of a year without tax"⟩,
   ⟨"clause (ii) of paragraph (1)(B) shall not apply in the case of a large corporation.", true, "the input about large corporations"⟩,
   ⟨"on the basis of the facts shown on the return for, and the law applicable to, the preceding taxable year", true, "input lastYearCounts"⟩]
def yearSettled : List Settled :=
  [⟨predecessorWages, true, "input predecessorWages of each group"⟩,
   ⟨"Federal Income Tax Withholding Methods For use in 2026", true, "input year"⟩,
   ⟨"$184,500 for remuneration paid in 2026", true, "input year"⟩,
   ⟨"self-employment income earned in tax years beginning in 2026.", true, "input year"⟩,
   ⟨"SECTION 4. 2026 ADJUSTED ITEMS .01 Tax Rate Tables. For taxable years beginning in 2026", true, "input year"⟩,
   ⟨"employed an average of at least 50 full-time employees on business days during the preceding calendar year", true, "input averageLastYear"⟩,
   ⟨"has been certified to the employer under section 1411 of the Patient Protection and Affordable Care Act", true, "input subsidyMonths"⟩,
   ⟨"all but five percent (or, if greater, five) of its full-time employees", true, "input offersCoverage"⟩,
   ⟨"not in existence on any business day in the prior calendar year", true, "the text of input averageLastYear"⟩,
   ⟨"a proportionate share of the tax shall be paid with each installment", true, "the plan gives the tax of the whole year, and installments change only when it is paid"⟩,
   ⟨"A mobile home that is not taxed as real property shall have a current license plate properly affixed", true, "the text of input equipment"⟩,
   ⟨"privilege of conducting business, earning or receiving income in this state", true, "input entity; the plan is for a business in Miami-Dade County"⟩,
   ⟨"shall be the greater of the tax determined under subsection (2)", true, "input minimumTaxGroup"⟩,
   ⟨"In the case of a taxpayer other than a corporation", true, "input entity"⟩,
   ⟨"individual who does not elect to itemize", true, "the sentence simpleReturn"⟩,
   ⟨"The person is not a nonresident alien, an estate or a trust, and the return covers a full year", true, "the condition of OwnerTaxableIncome that says the same about the owner"⟩,
   ⟨"(A) is not a capital gain dividend, as defined in section 857(b)(3)", true, "the plan has no such dividends: the owner's other income is ordinary income"⟩,
   ⟨"normally sold in bulk or are items that, when assembled, comprise a working unit or part of a working unit", true, "the surtax is on the whole amount, and the sentence salesOnTotal says so"⟩,
   ⟨"However, charges for prepaid calling arrangements, as defined in s. 212.05(1)(e)1.a., shall be subject to the surtax.", true, "the surtax is on the whole amount"⟩,
   ⟨"first $5,000 of the lease or rental payment when the lease or rental payment is due", true, "the surtax is on the whole amount, and the sentence salesOnTotal says so"⟩,
   ⟨"against all appropriately located property", true, "input area"⟩,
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

/-- What is known of a value before any input is read: a number that the plan or a rule writes down, or nothing. -/
abbrev Known := Option Int

/-- One call that a plan can reach, with the arguments that are the same for every input. -/
structure Reached where
  fn : String
  args : List Known
  deriving BEq, Inhabited

/-- The value of an expression, where it is a fixed number, and all calls that it can reach, down to the last rule. A choice between two cases that a fixed number decides is followed on one side only. -/
partial def reach (ρ : List Known) (e : Expr) : Known × List Reached :=
  let two := fun (a b : Expr) (f : Int → Int → Int) =>
    let (x, cx) := reach ρ a
    let (y, cy) := reach ρ b
    ((do return f (← x) (← y)), cx ++ cy)
  let choose := fun (a b t e : Expr) (f : Int → Int → Bool) =>
    let (x, cx) := reach ρ a
    let (y, cy) := reach ρ b
    match x, y with
    | some x, some y => let (z, cz) := reach ρ (if f x y then t else e); (z, cx ++ cy ++ cz)
    | _, _ => (none, cx ++ cy ++ (reach ρ t).2 ++ (reach ρ e).2)
  match e with
  | .lit n | .cst _ n => (some n, [])
  | .var i => (ρ.getD i none, [])
  | .add a b => two a b (· + ·)
  | .sub a b => two a b (· - ·)
  | .mul a b => two a b (· * ·)
  | .div a b => two a b (· / ·)
  | .min a b => two a b min
  | .max a b => two a b max
  | .ifLe a b t e => choose a b t e (fun x y => decide (x ≤ y))
  | .ifEq a b t e => choose a b t e (fun x y => decide (x = y))
  | .letE _ v b => let (x, cx) := reach ρ v; let (y, cy) := reach (ρ ++ [x]) b; (y, cx ++ cy)
  | .sum _ v b => (none, (reach ρ v).2 ++ (reach (ρ ++ [none]) b).2)
  | .call f b as =>
    let xs := as.map (reach ρ)
    let (y, cy) := reach (xs.map (·.1)) b
    (y, xs.flatMap (·.2) ++ ⟨f, xs.map (·.1)⟩ :: cy)

/-- Is a condition of this rule out of the question for this call? So it is when the plan always passes a choice for which the condition does not count. A choice that depends on an input keeps the condition. -/
def Reached.skips (c : Reached) (r : Rule) (x : Condition) : Bool := match x.branch with
  | .always => false
  | .on name vs => match (r.inputs.zip c.args).find? (·.1.name = name) with
    | some (_, some v) => !vs.contains v
    | _ => false

/-- The calls behind each value of a plan in order: its own, and those behind the values that it reads. A tax line ends the search, because it brings its own conditions. -/
def Plan.behind (p : Plan) : List (List Reached) := Id.run do
  let own := fun (es : List Expr) => es.flatMap fun e => (reach [] e).2
  let mut out : List (List Reached) := p.inputs.map (fun _ => []) ++ p.sums.map fun s => own [s.each, s.count]
  for s in p.steps do
    let read := (reads s.val.expr).flatMap fun i => if i < p.first then out.getD i [] else match p.steps[i - p.first]? with
      | some t => if t.shown.isTax then [] else out.getD i []
      | none => []
    out := out ++ [(own [s.val.expr] ++ read).eraseDups]
  return out
/-- Every call that a plan can reach. -/
def Plan.reached (p : Plan) : List Reached :=
  (((p.sums.flatMap fun s => [s.each, s.count]) ++ p.steps.map (·.val.expr)).flatMap fun e => (reach [] e).2).eraseDups

/-- Does this entry name this condition of a rule? Its text always does, its quote only if no other condition of the rule has the same one. -/
def isEntry (r : Rule) (x : Condition) (entry : String) : Bool := x.text = entry || (x.quote = entry && (r.allConditions.filter (·.quote = entry)).length = 1)
/-- Every condition that counts for a call, with its rule. -/
def Reached.ruled (c : Reached) : List (Rule × Condition) := (Rules.filter (·.fn = c.fn)).flatMap fun r => (r.allConditions.filter fun x => !c.skips r x).map fun x => (r, x)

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
    for f in p.behind.getD (p.first + k) [] do
      for (r, c) in f.ruled do
        if done.any (isEntry r c) then continue
        match out.findIdx? (fun o => o.cond.text = c.text ∧ o.cond.quote = c.quote) with
        | some i => out := out.modify i fun o => { o with rules := (o.rules ++ [t.rule.fn]).eraseDups }
        | none => out := out ++ [⟨{ c with branch := .always }, [t.rule.fn]⟩]
  return out

/-- Conditions that nobody asks about, and entries for conditions that no rule has. -/
def askedProblems (p : Plan) (qs : List Question) (settled : List Settled) : List String :=
  let have_ := p.reached.flatMap (·.ruled)
  let entries := (qs.flatMap fun q => q.quote :: q.covers) ++ settled.map (·.quote)
  -- A question that covers named conditions may quote another passage of its own, so its quote need not belong to a condition.
  let needed := (qs.flatMap fun q => if q.aboutInput then [] else if q.covers.isEmpty then [q.quote] else q.covers) ++ settled.map (·.quote)
  let asked := qs.flatMap fun q => q.quote :: q.covers
  ((have_.filter fun (r, c) => !entries.any (isEntry r c)).map fun (r, c) => s!"{p.name}: nobody asks about a condition of {r.fn}: {c.text} ({c.quote})").eraseDups ++
  (needed.filter fun t => !have_.any fun (r, c) => isEntry r c t).map (fun t => s!"{p.name}: no called rule has exactly one condition with this text or quote: {t}") ++
  (asked.filter fun t => settled.any (·.quote = t)).map (fun t => s!"{p.name}: asked and settled: {t}")

/-- An entry of a list that no called rule has is a leftover. For the plans that ask, a condition without an entry is a gap. -/
def questionProblems : List String := conditionsOf.flatMap fun (p, qs, settled) =>
  (askedProblems p qs settled).filter fun m => !qs.isEmpty || !(m.startsWith s!"{p.name}: nobody asks")

end TaxKernel.Business
