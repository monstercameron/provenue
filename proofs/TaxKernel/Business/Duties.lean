import TaxKernel.Business.Correct
/-!
# Which taxes the law asks for, and when

The theorems about totals say that a plan adds up the lines it has. They cannot say that a line is missing. This file holds, for every plan but two, a table of the taxes that must be there: the rule, the government, who pays, the facts
that make the tax due and the amount it is computed on, each with its passage of the law. The tables were typed from the law and not derived from the plans, but by the same author, so they protect against a line that is lost or changed
later and not against a tax that the author does not know. The sale has a table of its own (`lawful` in Cases.lean), and the return of a freelancer has the lines of the official forms (Freelancer.lean).
-/
namespace TaxKernel.Business
open TaxKernel

/-! ## Facts by name -/

/-- A comparison of a value of the answer, given by its name, with a number. -/
structure Fact where
  name : String
  cmp : Cmp
  lit : Int
  deriving DecidableEq, Repr, Inhabited
/-- `on "place" .eq 1`: the place is number 1. -/
def on (name : String) (cmp : Cmp) (lit : Int) : Fact := ⟨name, cmp, lit⟩
def Fact.holds (c : Fact) (p : Plan) (out : Env) : Prop := match c.cmp with
  | .eq => p.get out c.name = c.lit
  | .ne => p.get out c.name ≠ c.lit
  | .le => p.get out c.name ≤ c.lit
  | .ge => c.lit ≤ p.get out c.name
/-- The same condition by position, as the plan writes it. -/
def Fact.cond (p : Plan) (c : Fact) : Cond := ⟨p.pos c.name, c.cmp, c.lit⟩
theorem Fact.cond_holds (p : Plan) (out : Env) (c : Fact) : (c.cond p).holds out = true ↔ c.holds p out := by
  obtain ⟨n, r, k⟩ := c
  cases r <;> simp [Fact.cond, Cond.holds, Fact.holds, Plan.get]

def sameConds : List Cond → List Cond → Bool
  | [], [] => true
  | a :: as, b :: bs => Nat.beq a.var b.var && (decide (a.cmp = b.cmp) && (decide (a.lit = b.lit) && sameConds as bs))
  | _, _ => false
theorem sameConds_eq : ∀ as bs : List Cond, sameConds as bs = true → as = bs
  | [], [], _ => rfl
  | ⟨a, r, k⟩ :: as, ⟨b, s, l⟩ :: bs, h => by
    simp only [sameConds, Bool.and_eq_true, decide_eq_true_eq] at h
    obtain ⟨h1, h2, h3, h4⟩ := h
    rw [Nat.eq_of_beq_eq_true h1, h2, h3, sameConds_eq as bs h4]
  | [], _ :: _, h | _ :: _, [], h => by simp [sameConds] at h

/-- A step with these conditions applies exactly if the named facts hold in the answer. -/
theorem applies_named (p : Plan) (out : Env) (s : Step) (cs : List Fact) (h : sameConds (cs.map (·.cond p)) s.conds = true) : s.applies out = true ↔ ∀ c ∈ cs, c.holds p out := by
  unfold Step.applies
  rw [← sameConds_eq _ _ h, List.all_map, List.all_eq_true]
  exact ⟨fun k c hc => (c.cond_holds p out).1 (k c hc), fun k c hc => (c.cond_holds p out).2 (k c hc)⟩

/-! ## Questions -/

/-- The step that refuses, or passes on, the answer to question `q` under the conditions `cs`. -/
def asksOf (p : Plan) (q : Question) (cs : List Fact) (s : Step) : Bool :=
  sameConds (cs.map (·.cond p)) s.conds && (match s.val with | .amount (.var i) => Nat.beq i (p.pos q.id) | _ => false) &&
  (match s.guard with | some g => decide (0 ≤ g.lo ∧ g.hi ≤ (if q.switches = true then 1 else 0)) | none => false)
/-- Every question has such a step for its entry in the table. -/
def askedAll (p : Plan) (qs : List Question) (asks : List (String × List Fact)) : Bool :=
  qs.all fun q => asks.all fun a => !Nat.beq (key a.1) (key q.id) || p.steps.any (asksOf p q a.2)

theorem asked_first (p : Plan) (hp : p ∈ Plans) (qs : List Question) (asks : List (String × List Fact)) (check : askedAll p qs asks = true) (ρ : Env) (rows : List Env) (out : Env) (h : p.run ρ rows = some out) :
    ∀ q ∈ qs, ∀ a ∈ asks, a.1 = q.id → (∀ c ∈ a.2, c.holds p out) → 0 ≤ p.get out q.id ∧ p.get out q.id ≤ (if q.switches = true then 1 else 0) := by
  intro q hq a ha e k
  have c := List.all_eq_true.1 (List.all_eq_true.1 check q hq) a ha
  rw [e, Nat.beq_refl, Bool.not_true, Bool.false_or] at c
  obtain ⟨s, hs, c⟩ := List.any_eq_true.1 c
  obtain ⟨i, hi⟩ := List.getElem?_of_mem hs
  have g := guard_holds p hp ρ rows out h i s hi
  unfold asksOf at c
  simp only [Bool.and_eq_true] at c
  obtain ⟨⟨c1, c2⟩, c3⟩ := c
  have ap := (applies_named p out s a.2 c1).2 k
  have v : s.value out = p.get out q.id := by
    unfold Step.value; rw [ap, ite_eq_left rfl]
    split at c2
    · rename_i j hv
      rw [hv, Nat.eq_of_beq_eq_true c2]; rfl
    · cases c2
  unfold Step.passes at g
  split at c3
  · rename_i r hr
    rw [hr, v, ap] at g
    simp only [Bool.not_true, Bool.false_or, decide_eq_true_eq] at g c3
    omega
  · cases c3

/-- An accepted input is not below its range. -/
theorem input_low (p : Plan) (hp : p ∈ Plans) {ρ : Env} {rows : List Env} {out : Env} (h : p.run ρ rows = some out) (id : String) (lo : Int)
    (check : (match p.inputs[p.pos id]? with | some i => decide (lo ≤ i.lo) | none => false) = true) : lo ≤ p.get out id := by
  obtain ⟨t, -, e, -, -⟩ := run_parts p hp h
  have d : inDom p.inputs ρ = true := by
    unfold Plan.run at h; split at h
    · assumption
    · cases h
  split at check
  · rename_i i hi
    have r := (inDom_range _ _ d).2 (p.pos id) ⟨i.lo, i.hi⟩ (by simp [ivalsOf, hi])
    have l : p.pos id < ρ.length := by rw [inDom_length _ _ d]; exact (List.getElem?_eq_some_iff.1 hi).1
    have g : p.get out id = ρ.getD (p.pos id) 0 := by
      unfold Plan.get
      rw [e, vals_prefix _ _ _ (by rw [List.length_append]; omega)]
      simp only [List.getD_eq_getElem?_getD, List.getElem?_append_left l]
    have := r.1
    rw [g]; simp only [decide_eq_true_eq] at check
    exact Int.le_trans check this
  · cases check

/-! ## The tables -/

/-- One tax that must be in an answer: `rule`, levied by `gov` and paid by `by_`, computed on the value `base`, as soon as the facts `due` hold. -/
structure Duty where
  rule : String
  gov : Gov
  by_ : Payer
  base : String
  due : List Fact
  law : String
  deriving Repr, Inhabited

/-- One payment of wages. IRC 3101 to 3403 and s. 443.131, Fla. Stat., know no wages without these taxes; the amount may be zero. -/
def paycheckDuties : List Duty :=
  [⟨"FederalIncomeTaxWithheld", .federal, .employee, "incomeTaxWages", [on "claimsExempt" .eq 0], "IRC 3402(a), (n)"⟩,
   ⟨"SocialSecurityEmployee", .federal, .employee, "wages", [], "IRC 3101(a), 3102(a)"⟩,
   ⟨"MedicareEmployee", .federal, .employee, "wages", [], "IRC 3101(b)(1), 3102(a)"⟩,
   ⟨"AdditionalMedicareWithheld", .federal, .employee, "wages", [], "IRC 3101(b)(2), 3102(f)"⟩,
   ⟨"SocialSecurityEmployer", .federal, .business, "wages", [], "IRC 3111(a)"⟩,
   ⟨"MedicareEmployer", .federal, .business, "wages", [], "IRC 3111(b)"⟩,
   ⟨"FutaTax", .federal, .business, "wages", [], "IRC 3301"⟩,
   ⟨"FloridaReemploymentTax", .florida, .business, "wages", [], "s. 443.131(1), Fla. Stat."⟩]

/-- The transfer of real property. -/
def closingDuties : List Duty :=
  [⟨"MiamiDadeDeedStateTax", .florida, .business, "price", [], "s. 201.02(1), Fla. Stat."⟩,
   ⟨"MiamiDadeDeedSurtax", .miamiDade, .business, "price", [on "singleFamily" .eq 0], "s. 201.031(1), Fla. Stat."⟩,
   ⟨"FloridaMortgageStampTax", .florida, .business, "mortgage", [on "mortgage" .ne 0], "s. 201.08(1)(b), Fla. Stat."⟩,
   ⟨"FloridaIntangibleTax", .florida, .business, "mortgage", [on "mortgage" .ne 0], "s. 199.133(1), Fla. Stat."⟩,
   ⟨"FloridaNoteStampTax", .florida, .business, "unsecuredNote", [on "unsecuredNote" .ne 0], "s. 201.08(1)(a), Fla. Stat."⟩,
   ⟨"ForeignSellerWithholding", .federal, .seller, "price", [on "foreignSeller" .eq 1], "IRC 1445(a)"⟩]

/-- The levies of the county's chart, for one property. The schools have a taxable value of their own (s. 193.1555(2), (3), Fla. Stat.). -/
def levies (schools other : String) (due : List Fact) : List Duty :=
  [⟨"PropertyTaxSchools2026", .miamiDade, .business, schools, due, "s. 200.001(3), Fla. Stat."⟩,
   ⟨"PropertyTaxCounty2026", .miamiDade, .business, other, due, "s. 200.001(1), Fla. Stat."⟩,
   ⟨"PropertyTaxCity2026", .miamiDade, .business, other, due, "s. 200.001(2), Fla. Stat."⟩,
   ⟨"PropertyTaxRegional2026", .miamiDade, .business, other, due, "s. 200.001(4), Fla. Stat."⟩]

/-- A year of wages: due as soon as there is one employee. -/
def payrollDuties : List Duty :=
  let staff := [on "people" .ge 1]
  [⟨"YearIncomeTaxWithheld", .federal, .employee, "totalWages", staff, "IRC 3402(a)"⟩,
   ⟨"YearSocialSecurityWithheld", .federal, .employee, "totalWages", staff, "IRC 3101(a), 3102(a)"⟩,
   ⟨"YearMedicareWithheld", .federal, .employee, "totalWages", staff, "IRC 3101(b)(1), 3102(a)"⟩,
   ⟨"YearAdditionalMedicareWithheld", .federal, .employee, "totalWages", staff, "IRC 3101(b)(2), 3102(f)"⟩,
   ⟨"SocialSecurityEmployerYear", .federal, .business, "totalWages", staff, "IRC 3111(a)"⟩,
   ⟨"MedicareEmployerYear", .federal, .business, "totalWages", staff, "IRC 3111(b)"⟩,
   ⟨"FutaTaxYear", .federal, .business, "totalWages", staff, "IRC 3301"⟩,
   ⟨"FloridaReemploymentTaxYear", .florida, .business, "totalWages", staff, "s. 443.131(1), Fla. Stat."⟩]

/-- State sales tax and county surtax on a kind of sales. -/
def salesDuties (base : String) : List Duty :=
  [⟨"FloridaSalesTaxStatePart", .florida, .customer, base, [on base .ne 0], "ss. 212.03, 212.05, 212.08(1), Fla. Stat."⟩,
   ⟨"MiamiDadeSalesTaxInvoiceCountyPart", .miamiDade, .customer, base, [on base .ne 0], "ss. 212.054, 212.055, Fla. Stat."⟩]

/-- A year of a business. Places: 0 elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside. Legal forms: 0 sole owner, 1 S corporation, 2 C corporation. -/
def yearDuties : List Duty :=
  let rooms := [on "roomSales" .ne 0]
  let food := [on "foodSales" .ne 0]
  let homeless := food ++ [on "place" .eq 0, on "inHotel" .eq 0, on "servesAlcohol" .eq 1]
  let corporation := [on "entity" .eq 2]
  payrollDuties ++
  [⟨"AcaPaymentNoCoverageYear", .federal, .business, "fullTimeEmployees", [on "offersCoverage" .eq 0, on "subsidyMonths" .ge 1, on "averageLastYear" .ge 0, on "fullTimeEmployees" .ge 0], "IRC 4980H(a), (c)"⟩] ++
  salesDuties "taxableGoods" ++ salesDuties "roomSales" ++
  [⟨"TouristDevelopmentTax", .miamiDade, .customer, "roomSales", rooms ++ [on "place" .eq 0], "s. 125.0104(3)(c), Fla. Stat."⟩,
   ⟨"ProfessionalSportsTax", .miamiDade, .customer, "roomSales", rooms ++ [on "place" .eq 0], "s. 125.0104(3)(l), Fla. Stat."⟩,
   ⟨"ConventionDevelopmentTax", .miamiDade, .customer, "roomSales", rooms ++ [on "place" .le 1], "s. 212.0305(4)(b), Fla. Stat."⟩,
   ⟨"MiamiBeachResortTaxRooms", .miamiDade, .customer, "roomSales", rooms ++ [on "place" .eq 1], "Miami Beach resort tax"⟩,
   ⟨"BalHarbourResortTaxRooms", .miamiDade, .customer, "roomSales", rooms ++ [on "place" .eq 2], "Bal Harbour Village Code s. 18-29"⟩,
   ⟨"SurfsideResortTaxRooms", .miamiDade, .customer, "roomSales", rooms ++ [on "place" .eq 3], "Surfside Town Code s. 70-109"⟩] ++
  salesDuties "foodSales" ++
  [⟨"HotelFoodBeverageTax", .miamiDade, .customer, "foodSales", food ++ [on "place" .eq 0, on "inHotel" .eq 1], "s. 212.0306(1)(a), Fla. Stat."⟩,
   ⟨"HomelessTaxOnSale", .miamiDade, .customer, "foodSales", homeless ++ [on "opened" .eq 0], "s. 212.0306(1)(b), Fla. Stat."⟩,
   ⟨"HomelessTaxOnSale", .miamiDade, .customer, "first45DaysFood", homeless ++ [on "opened" .eq 1], "s. 212.0306(1)(b), (2)(a)3., Fla. Stat."⟩,
   ⟨"HomelessTaxOnSale", .miamiDade, .customer, "foodLater", homeless ++ [on "opened" .eq 1], "s. 212.0306(1)(b), (2)(a)3., Fla. Stat."⟩,
   ⟨"MiamiBeachResortTaxFood", .miamiDade, .customer, "foodSales", food ++ [on "place" .eq 1], "Miami Beach resort tax"⟩,
   ⟨"BalHarbourResortTaxFood", .miamiDade, .customer, "foodSales", food ++ [on "place" .eq 2], "Bal Harbour Village Code s. 18-29"⟩,
   ⟨"SurfsideResortTaxFood", .miamiDade, .customer, "foodSales", food ++ [on "place" .eq 3], "Surfside Town Code s. 70-109"⟩] ++
  levies "landSchoolValue" "realProperty" [on "landOwned" .ne 0] ++ levies "taxedEquipment" "taxedEquipment" [on "taxedEquipment" .ne 0] ++
  [⟨"FloridaCorporateIncomeTax", .florida, .business, "profit", corporation, "s. 220.11, Fla. Stat."⟩,
   ⟨"FederalCorporateTaxAfterFlorida", .federal, .business, "profit", corporation, "IRC 11(a), 164(a)(3)"⟩,
   ⟨"SelfEmploymentTax", .federal, .owner, "gain", [on "entity" .eq 0], "IRC 1401"⟩,
   ⟨"AdditionalMedicareLiability", .federal, .owner, "ownerWages", [on "entity" .le 1], "IRC 1401(b)(2), 3101(b)(2)"⟩,
   ⟨"IndividualIncomeTax", .federal, .owner, "ownerTaxable", [on "entity" .le 1], "IRC 1, 1366(a)"⟩]

/-- Four payments to each government in a year. -/
def estimateDuties : List Duty :=
  List.replicate 4 ⟨"FederalInstallmentFromLastYear", .federal, .business, "federalTaxLastYear", [], "IRC 6655(c)(1), (d)(1)(B)(ii)"⟩ ++
  List.replicate 4 ⟨"FloridaInstallmentFromLastYear", .florida, .business, "floridaTaxLastYear", [], "ss. 220.33(1), 220.34(2)(d), Fla. Stat."⟩

def Duties : List (Plan × List Duty) :=
  [(paycheckPlan, paycheckDuties), (closingPlan, closingDuties), (propertyPlan, levies "schoolsStated" "value" []), (payrollPlan, payrollDuties), (yearPlan, yearDuties), (estimatePlan, estimateDuties)]

/-! ## The comparison -/

/-- What an amount was computed on: the value that the stated base, or the first argument, reads first. -/
def Step.computedOn (s : Step) : Option Nat := match s.base with
  | some e => (reads e).head?
  | none => match s.val with
    | .tax _ (e :: _) => (reads e).head?
    | _ => none
/-- The step is a tax line for this duty: same rule, government, payer and base. -/
def Duty.isLine (p : Plan) (d : Duty) (s : Step) : Prop := s.shown.isTax = true ∧ (∃ t, s.source = some t ∧ t.rule.fn = d.rule) ∧ s.gov = d.gov ∧ s.by_ = d.by_ ∧ s.computedOn = some (p.pos d.base)
def Duty.fits (p : Plan) (d : Duty) (s : Step) : Bool :=
  s.shown.isTax && ((match s.source with | some t => Nat.beq (key t.rule.fn) (key d.rule) | none => false) && (decide (s.gov = d.gov) && (decide (s.by_ = d.by_) &&
  ((match s.computedOn with | some i => Nat.beq i (p.pos d.base) | none => false) && sameConds (d.due.map (·.cond p)) s.conds))))
theorem Duty.fits_line {p : Plan} {d : Duty} {s : Step} (h : d.fits p s = true) : d.isLine p s ∧ sameConds (d.due.map (·.cond p)) s.conds = true := by
  unfold Duty.fits at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := h
  refine ⟨⟨h1, ?_, h3, h4, ?_⟩, h6⟩
  · split at h2
    · rename_i t ht; exact ⟨t, ht, key_injective (Nat.eq_of_beq_eq_true h2)⟩
    · cases h2
  · split at h5
    · rename_i i hi; rw [hi, Nat.eq_of_beq_eq_true h5]
    · cases h5

/-- Row by row, the table and the tax lines of the plan. -/
def fitsAll (p : Plan) : List Duty → List Step → Bool
  | [], [] => true
  | d :: ds, s :: ss => d.fits p s && fitsAll p ds ss
  | _, _ => false
theorem fitsAll_get (p : Plan) : ∀ (ds : List Duty) (ss : List Step), fitsAll p ds ss = true →
    ds.length = ss.length ∧ (∀ d ∈ ds, ∃ s ∈ ss, d.fits p s = true) ∧ ∀ s ∈ ss, ∃ d ∈ ds, d.fits p s = true
  | [], [], _ => ⟨rfl, by simp, by simp⟩
  | d :: ds, s :: ss, h => by
    simp only [fitsAll, Bool.and_eq_true] at h
    obtain ⟨a, b, c⟩ := fitsAll_get p ds ss h.2
    refine ⟨by simp [a], fun x hx => ?_, fun x hx => ?_⟩
    · rcases List.mem_cons.1 hx with rfl | hx
      · exact ⟨s, List.mem_cons_self, h.1⟩
      · obtain ⟨y, hy, k⟩ := b x hx; exact ⟨y, List.mem_cons_of_mem _ hy, k⟩
    · rcases List.mem_cons.1 hx with rfl | hx
      · exact ⟨d, List.mem_cons_self, h.1⟩
      · obtain ⟨y, hy, k⟩ := c x hx; exact ⟨y, List.mem_cons_of_mem _ hy, k⟩
  | [], _ :: _, h | _ :: _, [], h => by simp [fitsAll] at h

/-- The tax lines of a plan. -/
def Plan.taxLines (p : Plan) : List Step := p.steps.filter (·.shown.isTax)

/-- **Every tax that the law puts on the stated facts has its line, and no line is there without them.**
Law: one passage for each row of the tables in Duties.lean, for example IRC 3111(a), s. 443.131(1), s. 201.02(1) and s. 212.0305(4)(b), Fla. Stat.
Says: take a paycheck, a property purchase, a property tax bill, a year of payroll, a year of a business or the estimated payments of a corporation, and any accepted input. For each row of the plan's table whose facts hold in the answer, the
answer has a line with that rule, that government and that payer, computed on that value, and the amount in the answer is what the line's own expression gives. Conversely, each tax line that applies belongs to a row whose facts hold. The plan
has as many tax lines as the table has rows.
Why: the totals only add up the lines that exist. A reviewer took one county tax out of the business year and changed nothing else: every theorem still held, and only one Go test noticed (review 005, mutation table). With the table, a line
that is dropped, added, or given another payer or condition breaks this proof.
Limits: the tables name taxes that the project knows, and their author also wrote the plans. The hidden values they mention (for example "landOwned" and "taxedEquipment") are computed by the plan. The arguments after the first are the
subject of the theorems about each plan in Cases.lean. The sale is covered by `sale_has_exactly_the_lawful_taxes`. -/
theorem duties_are_the_law : ∀ x ∈ Duties, ∀ (ρ : Env) (rows : List Env) (out : Env), x.1.run ρ rows = some out →
    (∀ d ∈ x.2, (∀ c ∈ d.due, c.holds x.1 out) → ∃ k s, x.1.steps[k]? = some s ∧ d.isLine x.1 s ∧ s.applies out = true ∧ out.getD (x.1.first + k) 0 = eval out s.val.expr) ∧
    (∀ s ∈ x.1.steps, s.shown.isTax = true → s.applies out = true → ∃ d ∈ x.2, d.isLine x.1 s ∧ ∀ c ∈ d.due, c.holds x.1 out) ∧
    x.1.taxLines.length = x.2.length := by
  have h : Duties.all (fun x => fitsAll x.1 x.2 x.1.taxLines) = true := by decide +kernel
  have m : ∀ x ∈ Duties, x.1 ∈ Plans := by simp [Duties, Plans]
  intro x hx ρ rows out hr
  obtain ⟨a, b, c⟩ := fitsAll_get x.1 _ _ (List.all_eq_true.1 h x hx)
  refine ⟨fun d hd k => ?_, fun s hs t ap => ?_, a.symm⟩
  · obtain ⟨s, hs, f⟩ := b d hd
    obtain ⟨l, sc⟩ := Duty.fits_line f
    obtain ⟨i, hi⟩ := List.getElem?_of_mem (List.mem_filter.1 hs).1
    have ap := (applies_named x.1 out s d.due sc).2 k
    refine ⟨i, s, hi, l, ap, ?_⟩
    rw [answer_explains_itself x.1 (m x hx) ρ rows out hr i s hi, Step.value, ap, ite_eq_left rfl]
  · obtain ⟨d, hd, f⟩ := c s (List.mem_filter.2 ⟨hs, t⟩)
    obtain ⟨l, sc⟩ := Duty.fits_line f
    exact ⟨d, hd, l, (applies_named x.1 out s d.due sc).1 ap⟩

/-- The business year without the county's convention development tax, as in the reviewer's planted error. -/
def withoutConventionTax : Plan := { yearPlan with steps := yearPlan.steps.filter fun s => !Nat.beq (key s.id) (key "roomConvention") }
/-- **The comparison notices a missing line.**
Law: none; this is the planted error of review 005.
Says: the business year without the convention development tax does not fit its table.
Why: a comparison that accepts every plan would prove nothing. -/
theorem missing_line_is_noticed : fitsAll yearPlan yearDuties yearPlan.taxLines = true ∧ fitsAll withoutConventionTax yearDuties withoutConventionTax.taxLines = false := by decide +kernel

end TaxKernel.Business
