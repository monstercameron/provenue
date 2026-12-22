import TaxKernel.Library
import TaxKernel.Kernel
import TaxKernel.Business.Plans
import TaxKernel.Business.Places
/-!
# What is proved about the plans

The first theorems hold for every plan: the Go code computes the plan, no rule is called outside its range, no estimate is added up, totals are sums of lines. The others say, plan by plan, that the
right taxes are there with the right arguments. Their right-hand sides are written independently of the plans, from the law or from rules proved elsewhere.
-/
namespace TaxKernel.Business
open TaxKernel TaxKernel.Federal

/-! ## Every plan -/

theorem plans_checked : ∀ p ∈ Plans, p.safe = true ∧ p.wellFormed = true ∧ p.periodsOk Taxes Measures = true := by
  have h : Plans.all (fun p => p.safe && p.wellFormed && p.periodsOk Taxes Measures) = true := by decide +kernel
  intro p hp
  have := List.all_eq_true.1 h p hp
  simp only [Bool.and_eq_true] at this
  exact ⟨this.1.1, this.1.2, this.2⟩

/-- **For every plan and every input, the Go code returns the planned amounts or refuses the input.**
Law: none; this carries the results about plans over to the program.
Says: running a plan with Go's int64 arithmetic never panics and never wraps. It refuses exactly the inputs that the mathematical plan refuses (a value outside its declared range, or a total too large), and
otherwise every value, line and total is the exact one.
Why: the business layer used to be hand-written Go that no proof touched. Its additions, multiplications by a headcount and range checks are now inside the proved part.
Limits: as for single rules, this relies on the model of Go arithmetic, on the printer (checked by reading the printed Go back) and on the Go compiler. -/
theorem plan_go_correct : ∀ p ∈ Plans, ∀ ρ rows, p.runGo ρ rows = some (p.run ρ rows) :=
  fun p hp ρ rows => (plan_sound p (plans_checked p hp).1 ρ rows).1

/-- **A plan never calls a rule outside the range for which the rule was proved.**
Law: none.
Says: for every accepted input, whenever a step of a plan applies, the arguments it passes lie in the declared input range of the rule it calls.
Why: the plans call the proved functions directly, without their run-time range checks. This theorem is what makes that safe, and it means that every theorem about a rule applies to each call. -/
theorem plan_args_in_range : ∀ p ∈ Plans, ∀ ρ rows t, inDom p.inputs ρ = true → addRows p ρ p.start rows = some t → argsOk (ρ ++ t) p.steps :=
  fun p hp ρ rows t h1 h2 => (plan_sound p (plans_checked p hp).1 ρ rows).2 h1 t h2

mutual
theorem plain_congr {ρ σ : Env} (n : Nat) (h : ∀ i, i < n → ρ.getD i 0 = σ.getD i 0) : ∀ e : Expr, Business.plain e = true → e.scoped n = true → eval ρ e = eval σ e
  | .lit _, _, _ => rfl
  | .var i, _, s => h i (by simpa [Expr.scoped] using s)
  | .add a b, p, s | .sub a b, p, s | .min a b, p, s | .max a b, p, s => by
    simp only [Business.plain, Expr.scoped, Bool.and_eq_true] at p s
    simp only [eval, plain_congr n h a p.1 s.1, plain_congr n h b p.2 s.2]
  | .cst .., p, _ | .mul .., p, _ | .div .., p, _ | .ifLe .., p, _ | .ifEq .., p, _ | .letE .., p, _ | .sum .., p, _ | .call .., p, _ => by simp [Business.plain] at p
end
theorem plainL_congr {ρ σ : Env} (n : Nat) (h : ∀ i, i < n → ρ.getD i 0 = σ.getD i 0) : ∀ es : List Expr, es.all Business.plain = true → scopedL n es = true → evalArgs ρ es = evalArgs σ es
  | [], _, _ => rfl
  | e :: es, p, s => by
    simp only [List.all_cons, scopedL, Bool.and_eq_true] at p s
    simp only [evalArgs, plain_congr n h e p.1 s.1, plainL_congr n h es p.2 s.2]

theorem applies_congr {ρ σ : Env} (n : Nat) (h : ∀ i, i < n → ρ.getD i 0 = σ.getD i 0) (s : Step) (c : s.scoped n = true) : s.applies ρ = s.applies σ := by
  simp only [Step.scoped, Bool.and_eq_true] at c
  have k : ∀ cs : List Cond, cs.all (fun c => decide (c.var < n)) = true → cs.all (·.holds ρ) = cs.all (·.holds σ) := by
    intro cs
    induction cs with
    | nil => intro _; rfl
    | cons d ds ih =>
      intro q
      simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at q
      have d1 : d.holds ρ = d.holds σ := by unfold Cond.holds; rw [h _ q.1]
      simp only [List.all_cons, d1, ih q.2]
  exact k _ c.1.2
theorem value_congr {ρ σ : Env} (n : Nat) (h : ∀ i, i < n → ρ.getD i 0 = σ.getD i 0) (s : Step) (p : s.plain = true) (c : s.scoped n = true) : s.value ρ = s.value σ := by
  simp only [Step.plain, Step.scoped, Bool.and_eq_true] at p c
  have a := applies_congr n h s (by simpa only [Step.scoped, Bool.and_eq_true] using c)
  have v : eval ρ s.val.expr = eval σ s.val.expr := by
    cases hv : s.val with
    | amount e => rw [hv] at p c; exact plain_congr n h e p.1 c.1.1
    | tax t args =>
      rw [hv] at p c
      show eval (evalArgs ρ args) t.rule.body = eval (evalArgs σ args) t.rule.body
      rw [plainL_congr n h args p.1 (by simpa [Val.expr, Rule.app, Expr.scoped] using c.1.1)]
  unfold Step.value; rw [a, v]

theorem stepsScoped_get : ∀ (ss : List Step) (n k : Nat) (s : Step), stepsScoped n ss = true → ss[k]? = some s → s.scoped (n + k) = true
  | [], _, _, _, _, h => by simp at h
  | t :: ss, n, 0, s, c, h => by
    obtain rfl : t = s := by simpa using h
    simp only [stepsScoped, Bool.and_eq_true] at c; exact c.1
  | t :: ss, n, k + 1, s, c, h => by
    simp only [stepsScoped, Bool.and_eq_true] at c
    have := stepsScoped_get ss (n + 1) k s c.2 (by simpa using h)
    rwa [show n + 1 + k = n + (k + 1) by omega] at this

/-- **Every amount of an answer is its rule applied to other amounts of the same answer.**
Law: none.
Says: take any accepted input of any plan and any of its steps. If the step's conditions hold for the values in the answer, its value is the result of its rule on arguments built from the values in the answer;
otherwise it is zero.
Why: an answer explains itself. What a line says it was computed from is what it was computed from, and nothing hidden or outdated is used. The theorems about single plans below rest on this. -/
theorem answer_explains_itself (p : Plan) (hp : p ∈ Plans) (ρ : Env) (rows : List Env) (out : Env) (hr : p.run ρ rows = some out) (k : Nat) (s : Step) (hs : p.steps[k]? = some s) :
    out.getD (p.first + k) 0 = s.value out := by
  have w := (plans_checked p hp).2.1
  simp only [Plan.wellFormed, Bool.and_eq_true] at w
  have pl := List.all_eq_true.1 w.1.1.1 s (List.mem_of_getElem? hs)
  have sc := stepsScoped_get _ _ _ _ w.1.1.2 hs
  unfold Plan.run at hr
  split at hr
  · rename_i d
    split at hr
    · exact absurd hr (by simp)
    · rename_i t ht
      split at hr
      · cases hr
        have len : (ρ ++ t).length = p.first := by
          rw [List.length_append, inDom_length _ _ d, addRows_length p ρ rows _ t (by simp [Plan.start]) ht]; rfl
        obtain ⟨σ, -, b, c⟩ := vals_get p.steps (ρ ++ t) k s hs
        rw [len] at b c
        rw [b]; exact value_congr _ c s pl sc
      · exact absurd hr (by simp)
  · exact absurd hr (by simp)

/-- An accepted answer starts with the inputs and the totals over the rows, and no total is negative. -/
theorem run_parts (p : Plan) (hp : p ∈ Plans) {ρ : Env} {rows : List Env} {out : Env} (h : p.run ρ rows = some out) :
    ∃ t, addRows p ρ p.start rows = some t ∧ out = vals (ρ ++ t) p.steps ∧ t.length = p.sums.length ∧ ∀ i, 0 ≤ t.getD i 0 := by
  have safe := (plans_checked p hp).1
  simp only [Plan.safe, Bool.and_eq_true] at safe
  obtain ⟨⟨⟨⟨-, hi⟩, hr⟩, hs⟩, -⟩ := safe
  unfold Plan.run at h
  split at h
  · rename_i d
    split at h
    · exact absurd h (by simp)
    · rename_i t ht
      split at h
      · have k := (addRows_sound p ρ (inDom_range _ _ d) (fits_of_all hi) (fits_of_all hr) hs rows p.start (start_range p _ hs)).2 t ht
        have l := addRows_length p ρ rows _ t (by simp [Plan.start]) ht
        refine ⟨t, ht, (Option.some.inj h).symm, l, fun i => ?_⟩
        by_cases c : i < p.sums.length
        · have q := (k.2 i ⟨0, (p.sums[i]'c).hi⟩ (by simp [Plan.sumIvals, List.getElem?_eq_getElem c])).1
          simpa [List.getD_eq_getElem?_getD] using q
        · simp [List.getD_eq_getElem?_getD, List.getElem?_eq_none (show t.length ≤ i by omega)]
      · exact absurd h (by simp)
  · exact absurd h (by simp)

/-- An accepted input lies in the range of every step that applies. -/
theorem guard_holds (p : Plan) (hp : p ∈ Plans) (ρ : Env) (rows : List Env) (out : Env) (hr : p.run ρ rows = some out) (k : Nat) (s : Step) (hs : p.steps[k]? = some s) :
    s.passes out (s.value out) = true := by
  have w := (plans_checked p hp).2.1
  simp only [Plan.wellFormed, Bool.and_eq_true] at w
  have pl := List.all_eq_true.1 w.1.1.1 s (List.mem_of_getElem? hs)
  have sc := stepsScoped_get _ _ _ _ w.1.1.2 hs
  unfold Plan.run at hr
  split at hr
  · rename_i d
    split at hr
    · exact absurd hr (by simp)
    · rename_i t ht
      split at hr
      · rename_i g
        cases hr
        have len : (ρ ++ t).length = p.first := by
          rw [List.length_append, inDom_length _ _ d, addRows_length p ρ rows _ t (by simp [Plan.start]) ht]; rfl
        obtain ⟨σ, b, c⟩ := guards_get p.steps (ρ ++ t) k s g hs
        rw [len] at c
        rw [← value_congr _ c s pl sc]
        unfold Step.passes at b ⊢
        rw [← applies_congr _ c s sc]; exact b
      · exact absurd hr (by simp)
  · exact absurd hr (by simp)

/-- The step with a given name. -/
def Plan.stepOf (p : Plan) (id : String) : Step := (p.steps[p.pos id - p.first]?).getD default
/-- The same, for a step given by name. -/
theorem value_of (p : Plan) (hp : p ∈ Plans) {ρ : Env} {rows : List Env} {out : Env} (hr : p.run ρ rows = some out) (id : String)
    (h : (decide (p.first ≤ p.pos id) && decide (p.pos id - p.first < p.steps.length)) = true) : p.get out id = (p.stepOf id).value out := by
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  have e : p.steps[p.pos id - p.first]? = some (p.stepOf id) := by unfold Plan.stepOf; rw [List.getElem?_eq_getElem h.2]; rfl
  have := answer_explains_itself p hp ρ rows out hr _ _ e
  rwa [show p.first + (p.pos id - p.first) = p.pos id by omega] at this

theorem guard_of (p : Plan) (hp : p ∈ Plans) {ρ : Env} {rows : List Env} {out : Env} (hr : p.run ρ rows = some out) (id : String)
    (h : (decide (p.first ≤ p.pos id) && decide (p.pos id - p.first < p.steps.length)) = true) : (p.stepOf id).passes out ((p.stepOf id).value out) = true := by
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact guard_holds p hp ρ rows out hr _ _ (by unfold Plan.stepOf; rw [List.getElem?_eq_getElem h.2]; rfl)

/-- Inputs of a plan by name; those that are not named are zero, or the end of their range that is closest to zero. For examples. -/
def Plan.given (p : Plan) (xs : List (String × Int)) : Env := p.inputs.map fun i => match xs.find? fun x => Nat.beq (key x.1) (key i.name) with
  | some x => x.2
  | none => max i.lo (min 0 i.hi)

def planCalls (p : Plan) : List (String × Expr) := p.steps.flatMap (fun s => s.val.expr.calls) ++ p.sums.flatMap fun s => s.each.calls ++ s.count.calls

/-- **Plans call shipped rules by their real names.**
Law: none.
Says: every function a plan calls is in the library, with the body that was proved; every rule behind a line is one of the listed taxes with a settlement period; and no value of a plan has the name of a
function or constant of the library.
Why: the printed Go refers to rules by name. A local value with the name of a rule would silently replace it. -/
theorem plans_consistent : ∀ p ∈ Plans,
    (∀ c ∈ planCalls p, ∃ q ∈ Rules, q.fn = c.1 ∧ q.body = c.2) ∧
    (∀ s ∈ p.steps, ∀ t, s.source = some t → ∃ q ∈ Taxes, q.rule.fn = t.rule.fn ∧ q.covers = t.covers ∧ q.settles = t.settles) ∧
    (p.names ++ p.rowInputs.map (·.name) ++ (Rules.map (lowerFirst ·.fn) ++ Params.map (·.name))).Nodup := by
  have calls : covers (fun c => key c.1) (fun q => key q.fn) (fun c q => same q.body c.2) 7 (Plans.flatMap planCalls) Rules = true := by decide +kernel
  have srcs : covers (fun t => key t.rule.fn) (fun q => key q.rule.fn) (fun t q => decide (q.covers = t.covers) && decide (q.settles = t.settles)) 5
      (Plans.flatMap fun p => p.steps.filterMap Step.source) Taxes = true := by decide +kernel
  have names : Plans.all (fun p => distinct 9 ((p.names ++ p.rowInputs.map (·.name) ++ (Rules.map (lowerFirst ·.fn) ++ Params.map (·.name))).map key)) = true := by decide +kernel
  refine fun p hp => ⟨fun c hc => ?_, fun s hs t ht => ?_, nodup_of_keys 9 (List.all_eq_true.1 names p hp)⟩
  · obtain ⟨q, hq, e, m⟩ := covers_mem _ _ _ _ _ _ calls c (List.mem_flatMap.2 ⟨p, hp, hc⟩)
    exact ⟨q, hq, (key_injective e).symm, same_eq _ _ m⟩
  · obtain ⟨q, hq, e, m⟩ := covers_mem _ _ _ _ _ _ srcs t (List.mem_flatMap.2 ⟨p, hp, List.mem_filterMap.2 ⟨s, hs, ht⟩⟩)
    simp only [Bool.and_eq_true, decide_eq_true_eq] at m
    exact ⟨q, hq, (key_injective e).symm, m.1, m.2⟩

/-! ## Estimates -/

/-- The mark of step `k`. -/
def Plan.markOf (p : Plan) (k : Nat) : Option Mark := (p.marks[p.first + k]?).getD none
def readsMarked (p : Plan) : Bool := p.steps.zipIdx.all fun (s, k) => (reads s.val.expr).all fun i => match (p.marks[i]?).getD none with
  | some m => !m.estimate || (decide (m.per = s.per) && (match p.markOf k with | some n => n.estimate | none => false))
  | none => true
/-- The ids of the values that are estimates. -/
def Plan.estimates (p : Plan) : List String := p.steps.zipIdx.filterMap fun (s, k) => match p.markOf k with
  | some m => if m.estimate then some s.id else none
  | none => none

/-- **Which amounts are estimates.**
Law: Forms 941, 940 and RT-6 for the employer's taxes on a paycheck; ss. 212.05 and 125.0104, Fla. Stat., for sales taxes, which are due on each sale.
Says: on a paycheck the estimates are the employer's four taxes, their total and the cost that includes it. A sale, a purchase, a property tax bill, a year of payroll and the estimated payments of a corporation have none: a payment on account is fixed when it is due. In the business year they
are the sales, room and food taxes, which are computed on the year's total instead of each receipt, and the totals of money collected that include them; the business's and the owner's own taxes are not among them.
Why: the reader sees this mark. The list is written out here so that it cannot change unnoticed. -/
theorem estimates_listed : Plans.map (fun p => (p.name, p.estimates)) =
    [("Paycheck", ["employerSocialSecurity", "employerMedicare", "futa", "reemployment", "employerTax", "employerCost"]), ("Sale", []), ("Closing", []), ("PropertyBill", []), ("PayrollYear", []),
     ("BusinessYear", ["goodsStateTax", "goodsCountyTax", "roomsStateTax", "roomsCountyTax", "roomTourist", "roomSports", "roomConvention", "roomMiamiBeach", "roomBalHarbour", "roomSurfside",
       "foodStateTax", "foodCountyTax", "foodHotel", "foodHomeless", "foodHomelessStart", "foodHomelessLater", "foodMiamiBeach", "foodBalHarbour", "foodSurfside", "floridaCollected", "countyCollected", "allCollected"]), ("EstimatedTax", []), ("FreelancerReturn", [])] := by decide +kernel

/-- A year of FUTA added up from paychecks, as the business layer once did it: groups of paychecks, each multiplied and added to a yearly total. -/
def addsPaychecks : Plan := B.plan "AddsPaychecks" "" "Checks" do
  let n ← rowInput ⟨"checks", "count", 0, 366, ""⟩
  let w ← rowInput (amt "wages" "" maxPay)
  let y ← rowInput (amt "ytdWages" "")
  let t ← rowSum "futaOfPaychecks" "" maxTotal n (futa.onRow [w, y, .lit 0])
  step_ (result "tax" "Tax" .year t)
/-- The same mistake inside the steps: a paycheck's estimate used as part of a yearly amount. -/
def usesPaycheck : Plan := B.plan "UsesPaycheck" "" "" do
  let w ← input (amt "wages" "" maxPay)
  let a ← step (line "first" "" .federal .business "" "" .paycheck tFuta [w, 0, 0])
  let b ← step (line "second" "" .federal .business "" "" .paycheck tFuta [w, w, 0])
  step_ (result "tax" "Tax" .year (a + b))
/-- A rule called outside its range: the wages of a paycheck may be at most $100 million. -/
def outOfRange : Plan := B.plan "OutOfRange" "" "" do
  let w ← input (amt "wages" "")
  step_ (line "tax" "" .federal .business "" "" .paycheck tSsEmployer [w, 0])

/-- A plan adds up settled amounts only. For the totals over rows: each row is multiplied by a plain number, and every rule called for a row gives what a return settles (`Taxes` says so with the passage) or only measures wages. For the steps:
one that reads an estimate covers the same period as the estimate and is marked as an estimate itself. -/
def AddsSettledOnly (p : Plan) : Prop :=
  (∀ s ∈ p.sums, s.count.calls = [] ∧ ∀ c ∈ s.each.calls, (∃ t ∈ Taxes, t.rule.fn = c.1 ∧ t.estimate = false) ∨ ∃ r ∈ Measures, r.fn = c.1) ∧
  ∀ (k : Nat) (s : Step), p.steps[k]? = some s → ∀ i ∈ reads s.val.expr, ∀ m, (p.marks[i]?).getD none = some m → m.estimate = true → m.per = s.per ∧ ∃ n, p.markOf k = some n ∧ n.estimate = true

theorem rows_settled {p : Plan} (h : p.periodsOk Taxes Measures = true) :
    ∀ s ∈ p.sums, s.count.calls = [] ∧ ∀ c ∈ s.each.calls, (∃ t ∈ Taxes, t.rule.fn = c.1 ∧ t.estimate = false) ∨ ∃ r ∈ Measures, r.fn = c.1 := by
  intro s hs
  simp only [Plan.periodsOk, Bool.and_eq_true] at h
  have a := List.all_eq_true.1 h.2 s hs
  simp only [Bool.and_eq_true] at a
  refine ⟨List.isEmpty_iff.1 a.2, fun c hc => ?_⟩
  have b := List.all_eq_true.1 a.1 c hc
  cases f : findTax Taxes (key c.1) with
  | some t =>
    rw [f] at b
    exact .inl ⟨t, List.mem_of_find?_eq_some f, key_injective (Nat.eq_of_beq_eq_true (List.find?_some (p := fun t : Tax => Nat.beq (key t.rule.fn) (key c.1)) f)), by simpa using b⟩
  | none =>
    rw [f] at b
    obtain ⟨r, hr, e⟩ := List.any_eq_true.1 b
    exact .inr ⟨r, hr, key_injective (Nat.eq_of_beq_eq_true e)⟩

theorem steps_settled {p : Plan} (h : readsMarked p = true) :
    ∀ (k : Nat) (s : Step), p.steps[k]? = some s → ∀ i ∈ reads s.val.expr, ∀ m, (p.marks[i]?).getD none = some m → m.estimate = true → m.per = s.per ∧ ∃ n, p.markOf k = some n ∧ n.estimate = true := by
  intro k s hs i hi m hm he
  have := List.all_eq_true.1 h (s, k) (List.mk_mem_zipIdx_iff_getElem?.2 hs)
  have := List.all_eq_true.1 this i hi
  simp only [hm, he, Bool.not_true, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at this
  refine ⟨this.1, ?_⟩
  cases hk : p.markOf k with
  | none => rw [hk] at this; exact absurd this.2 (by simp)
  | some n => rw [hk] at this; exact ⟨n, rfl, this.2⟩

/-- No listed tax with the name of the FUTA rule for one paycheck gives a settled amount, and no measuring rule has that name. -/
theorem futa_of_a_paycheck_is_open : (∀ t ∈ Taxes, t.rule.fn = futa.fn → t.estimate = true) ∧ ∀ r ∈ Measures, r.fn ≠ futa.fn := by
  have a : Taxes.all (fun t => !Nat.beq (key t.rule.fn) (key futa.fn) || t.estimate) = true := by decide +kernel
  have b : Measures.all (fun r => !Nat.beq (key r.fn) (key futa.fn)) = true := by decide +kernel
  have refl : ∀ n : Nat, Nat.beq n n = true := fun n => Nat.beq_refl n
  refine ⟨fun t ht e => ?_, fun r hr e => ?_⟩
  · have := List.all_eq_true.1 a t ht
    rw [e, refl] at this; simpa using this
  · have := List.all_eq_true.1 b r hr
    rw [e, refl] at this; simp at this

/-- **Every plan adds up settled amounts only, and a plan that adds up paychecks fails this test.**
Law: the settlement periods quoted in `Taxes.lean`, among them the Instructions for Form 941 (a quarter) and Form 940 (a year).
Says: every plan passes the period check, which means two things. A total over rows (the employees of a year) is made of taxes for a period that a return settles, or of wages, never of estimates. And a step that reads an estimate
covers the same period and is marked as an estimate itself. The plan `addsPaychecks`, which adds up the unemployment tax of single paychecks over rows into a year, fails the check and the first part. The plan `usesPaycheck`, which does the
same inside its steps, fails the check and the second part.
Why: a yearly tax added up from rounded paychecks looked like a settled amount, and this defect started the work. An earlier theorem, `no_estimate_added_up`, had the second part alone. It was also true of `addsPaychecks`, because totals over
rows are never marked as estimates, so it did not exclude the very mistake its note named (research/theorem-checks/round-04.md).
Limits: which period a rule covers and which one the law settles is stated in `Taxes`, with a quote for the second. The theorem relies on both. -/
theorem only_settled_amounts_add_up :
    (∀ p ∈ Plans, p.periodsOk Taxes Measures = true ∧ AddsSettledOnly p) ∧
    (addsPaychecks.periodsOk Taxes Measures = false ∧ ¬ AddsSettledOnly addsPaychecks) ∧ (usesPaycheck.periodsOk Taxes Measures = false ∧ ¬ AddsSettledOnly usesPaycheck) := by
  have h : Plans.all readsMarked = true := by decide +kernel
  refine ⟨fun p hp => ⟨(plans_checked p hp).2.2, rows_settled (plans_checked p hp).2.2, steps_settled (List.all_eq_true.1 h p hp)⟩, ⟨by decide +kernel, fun k => ?_⟩, by decide +kernel, fun k => ?_⟩
  · have n : 0 < addsPaychecks.sums.length := by decide +kernel
    have c : ∃ c ∈ (addsPaychecks.sums[0]).each.calls, c.1 = futa.fn := by
      have x : (addsPaychecks.sums[0]).each.calls.any (fun c => Nat.beq (key c.1) (key futa.fn)) = true := by decide +kernel +revert
      obtain ⟨c, hc, e⟩ := List.any_eq_true.1 x
      exact ⟨c, hc, key_injective (Nat.eq_of_beq_eq_true e)⟩
    obtain ⟨c, hc, e⟩ := c
    rcases (k.1 _ (List.getElem_mem n)).2 c hc with ⟨t, ht, e1, e2⟩ | ⟨r, hr, e1⟩
    · rw [futa_of_a_paycheck_is_open.1 t ht (e1.trans e)] at e2; exact absurd e2 (by decide)
    · exact futa_of_a_paycheck_is_open.2 r hr (e1.trans e)
  · have n : 2 < usesPaycheck.steps.length := by decide +kernel
    have x := k.2 2 _ (List.getElem?_eq_getElem n) 1 (by decide +kernel +revert) ⟨.paycheck, true⟩ (by decide +kernel) rfl
    exact absurd x.1 (by decide +kernel +revert)

/-- **The checks reject the mistakes they were made for.**
Law: none; these are planted errors.
Says: a plan that adds up FUTA over paychecks, a plan that puts two paycheck estimates into a yearly amount, and a plan that calls a paycheck rule with up to $10 billion are each rejected, the first two by the
period check only and the third by the range check only.
Why: a check that accepts everything would also accept the shipped plans. -/
theorem planted_errors_rejected :
    (addsPaychecks.safe = true ∧ addsPaychecks.periodsOk Taxes Measures = false) ∧ (usesPaycheck.safe = true ∧ usesPaycheck.periodsOk Taxes Measures = false) ∧
    (outOfRange.safe = false ∧ outOfRange.periodsOk Taxes Measures = true) := by decide +kernel

/-! ## Totals -/

/-- Every total of every plan, with the lines it must add up. -/
def Totals : List (Plan × String × (Step → Bool)) :=
  [(paycheckPlan, "withheld", byPayer .employee), (paycheckPlan, "employerTax", byPayer .business), (salePlan, "tax", anyLine),
   (closingPlan, "total", byPayer .business), (closingPlan, "withheld", byPayer .seller), (propertyPlan, "total", anyLine),
   (payrollPlan, "withheld", byPayer .employee), (payrollPlan, "employerTax", byPayer .business),
   (yearPlan, "allBusiness", fromAny [.business]), (yearPlan, "allOwner", fromAny [.owner]), (yearPlan, "allCollected", fromAny [.customer, .employee])] ++
  governments.flatMap fun (id, _, g) => bearers.map fun (who, _, qs) => (yearPlan, id ++ who, fromGov g qs)

/-- **Every total adds up exactly the lines it stands for.**
Law: none.
Says: for each of the 20 totals of the plans, and every accepted input, the total is the sum of the amounts of the tax lines paid by the payer (and, in the business year, to the government) it names.
Why: a reader who adds the lines gets the total, to the cent, and no line is counted for the wrong payer. -/
theorem lines_add_up : ∀ t ∈ Totals, ∀ ρ rows out, t.1.run ρ rows = some out → t.1.get out t.2.1 = addUp out (linesAt t.2.2 t.1.first t.1.steps) := by
  have h : Totals.all (fun t => decide (t.1.first ≤ t.1.pos t.2.1) && t.1.totals (t.1.pos t.2.1 - t.1.first) t.2.2) = true := by decide +kernel
  intro t ht ρ rows out hr
  have := List.all_eq_true.1 h t ht
  simp only [Bool.and_eq_true, decide_eq_true_eq] at this
  have e := totals_add_up t.1 _ t.2.2 this.2 ρ rows out hr
  rwa [show t.1.first + (t.1.pos t.2.1 - t.1.first) = t.1.pos t.2.1 by omega] at e

/-- Lines selected by one of two tests that never both hold. -/
theorem addUp_split (ρ : Env) (p q : Step → Bool) : ∀ (ss : List Step) (n : Nat), (∀ s ∈ ss, ¬(p s = true ∧ q s = true)) →
    addUp ρ (linesAt (fun s => p s || q s) n ss) = addUp ρ (linesAt p n ss) + addUp ρ (linesAt q n ss)
  | [], _, _ => rfl
  | s :: ss, n, h => by
    have ih := addUp_split ρ p q ss (n + 1) fun x hx => h x (List.mem_cons_of_mem _ hx)
    have := h s List.mem_cons_self
    cases a : s.shown.isTax <;> cases b : p s <;> cases c : q s <;> simp_all [linesAt, addUp] <;> omega
theorem linesAt_congr (p q : Step → Bool) : ∀ (ss : List Step) (n : Nat), (∀ s ∈ ss, s.shown.isTax = true → p s = q s) → linesAt p n ss = linesAt q n ss
  | [], _, _ => rfl
  | s :: ss, n, h => by
    have ih := linesAt_congr p q ss (n + 1) fun x hx => h x (List.mem_cons_of_mem _ hx)
    have := h s List.mem_cons_self
    cases a : s.shown.isTax <;> simp_all [linesAt]

/-- **In a business year, the business's taxes, the owner's taxes and the money collected are all the lines, each once.**
Law: none.
Says: for every accepted input the three grand totals together are the sum of all tax lines.
Why: a tax without a payer, or with two, would make the summary disagree with the list. -/
theorem year_totals_cover_all_lines (ρ : Env) (rows : List Env) (out : Env) (h : yearPlan.run ρ rows = some out) :
    yearPlan.get out "allBusiness" + yearPlan.get out "allOwner" + yearPlan.get out "allCollected" = addUp out (linesAt anyLine yearPlan.first yearPlan.steps) := by
  have a := lines_add_up (yearPlan, "allBusiness", fromAny [.business]) (by simp [Totals]) ρ rows out h
  have b := lines_add_up (yearPlan, "allOwner", fromAny [.owner]) (by simp [Totals]) ρ rows out h
  have c := lines_add_up (yearPlan, "allCollected", fromAny [.customer, .employee]) (by simp [Totals]) ρ rows out h
  simp only at a b c
  rw [a, b, c, ← addUp_split out _ _ _ _ ?_, ← addUp_split out _ _ _ _ ?_]
  · refine congrArg (addUp out) (linesAt_congr _ _ _ _ fun s hs ht => ?_)
    have := List.all_eq_true.1 (by decide +kernel : yearPlan.steps.all (fun s => !s.shown.isTax || ((fromAny [.business] s || fromAny [.owner] s) || fromAny [.customer, .employee] s)) = true) s hs
    rw [ht] at this; simpa [anyLine] using this
  · intro s _ k; cases e : s.by_ <;> simp [fromAny, e] at k
  · intro s _ k; cases e : s.by_ <;> simp [fromAny, e] at k

end TaxKernel.Business
