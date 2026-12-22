import TaxKernel.Business.Correct
/-!
# What is proved about the freelancer's return

Two questions matter for a calculator that is meant to refuse what it cannot do. Does it refuse every case that its own questions put out of scope? And if it answers, is every line what the forms say?
The second specification below is written from the forms, line by line, in plain integer arithmetic. It does not use the rules of the plan.
-/
namespace TaxKernel.Business
open TaxKernel TaxKernel.Federal

theorem freelancer_mem : freelancerPlan ∈ Plans := by simp [Plans]
theorem freelancer_value {ρ : Env} {rows : List Env} {out : Env} (h : freelancerPlan.run ρ rows = some out) (id : String)
    (k : (decide (freelancerPlan.first ≤ freelancerPlan.pos id) && decide (freelancerPlan.pos id - freelancerPlan.first < freelancerPlan.steps.length)) = true) :
    freelancerPlan.get out id = (freelancerPlan.stepOf id).value out := value_of freelancerPlan freelancer_mem h id k

/-! ## Refusals -/

theorem guards_get : ∀ (ss : List Step) (ρ : Env) (k : Nat) (s : Step), guardsOk ρ ss = true → ss[k]? = some s →
    ∃ σ : Env, σ.length = ρ.length + k ∧ s.passes σ (s.value σ) = true ∧ ∀ i, i < ρ.length + k → σ.getD i 0 = (vals ρ ss).getD i 0
  | [], _, _, _, _, h => by simp at h
  | t :: ss, ρ, 0, s, g, h => by
    obtain rfl : t = s := by simpa using h
    simp only [guardsOk, Bool.and_eq_true] at g
    refine ⟨ρ, rfl, g.1, fun i hi => ?_⟩
    rw [vals, vals_prefix ss _ i (by simp; omega)]
    simp only [List.getD_eq_getElem?_getD, List.getElem?_append_left hi]
  | t :: ss, ρ, k + 1, s, g, h => by
    simp only [guardsOk, Bool.and_eq_true] at g
    obtain ⟨σ, a, b, c⟩ := guards_get ss (ρ ++ [t.value ρ]) k s g.2 (by simpa using h)
    simp only [List.length_append, List.length_singleton] at a c
    exact ⟨σ, by omega, b, fun i hi => c i (by omega)⟩

/-- **A plan that answers has kept every promise about its values.**
Law: none.
Says: if a plan accepts an input, then every step with a range that applies has a value inside that range, in the answer itself.
Why: a refusal is written as a range that a value must keep. This turns "the plan answered" into facts about the answer. -/
theorem answered_in_range (p : Plan) (hp : p ∈ Plans) (ρ : Env) (rows : List Env) (out : Env) (hr : p.run ρ rows = some out) (k : Nat) (s : Step) (g : Ival)
    (hs : p.steps[k]? = some s) (hg : s.guard = some g) (hc : s.conds = []) : g.lo ≤ out.getD (p.first + k) 0 ∧ out.getD (p.first + k) 0 ≤ g.hi := by
  have w := (plans_checked p hp).2.1
  simp only [Plan.wellFormed, Bool.and_eq_true] at w
  have pl := List.all_eq_true.1 w.1.1.1 s (List.mem_of_getElem? hs)
  have sc := stepsScoped_get _ _ _ _ w.1.1.2 hs
  rw [answer_explains_itself p hp ρ rows out hr k s hs]
  unfold Plan.run at hr
  split at hr
  · rename_i d
    split at hr
    · exact absurd hr (by simp)
    · rename_i t ht
      split at hr
      · rename_i ok
        cases hr
        have len : (ρ ++ t).length = p.first := by
          rw [List.length_append, inDom_length _ _ d, addRows_length p ρ rows _ t (by simp [Plan.start]) ht]; rfl
        obtain ⟨σ, -, b, c⟩ := guards_get p.steps (ρ ++ t) k s ok hs
        rw [len] at c
        rw [← value_congr _ c s pl sc]
        have ap : s.applies σ = true := by unfold Step.applies; rw [hc]; rfl
        unfold Step.passes at b
        rw [hg] at b
        simpa [ap] using b
      · exact absurd hr (by simp)
  · exact absurd hr (by simp)

/-- **The freelancer's return is refused unless every scope question is answered, and answered with no.**
Law: each question quotes its passage, for example Form 1040 (2026), line 12b: "Spouse itemizes on a separate return".
Says: whenever the plan gives an answer, the value of each of the questions in `freelancerScope` is 0, which stands for no. The values for yes (1) and for a missing answer (2) therefore always lead to a refusal, in
any combination and with any amounts.
Why: a wrong amount for a case that the engine does not know is worse than no amount. This does not depend on the order of the checks in the Go code or on the user interface.
Limits: it holds for the questions that are asked. That the list is complete is a reading of the forms; an author who had not seen it wrote a second list (bench/return). -/
theorem freelancer_refuses (ρ : Env) (rows : List Env) (out : Env) (h : freelancerPlan.run ρ rows = some out) :
    ∀ q ∈ freelancerScope, freelancerPlan.get out q.id = 0 := by
  have table : freelancerScope.zipIdx.all (fun (q, i) =>
      Nat.beq (freelancerPlan.pos q.id) (3 + i) && (match freelancerPlan.steps[i]? with
        | some s => s.conds.isEmpty && decide (s.guard = some ⟨0, 0⟩) && (match s.val with | .amount (.var j) => Nat.beq j (3 + i) | _ => false)
        | none => false)) = true := by decide +kernel
  intro q hq
  obtain ⟨i, hi, e⟩ := List.getElem_of_mem hq
  have := List.all_eq_true.1 table (q, i) (List.mk_mem_zipIdx_iff_getElem?.2 (by rw [List.getElem?_eq_getElem hi, e]))
  simp only [Bool.and_eq_true] at this
  obtain ⟨p, m⟩ := this
  split at m
  · rename_i s hs
    simp only [Bool.and_eq_true, decide_eq_true_eq, List.isEmpty_iff] at m
    obtain ⟨⟨c, g⟩, v⟩ := m
    have r := answered_in_range freelancerPlan freelancer_mem ρ rows out h i s ⟨0, 0⟩ hs g c
    rw [answer_explains_itself freelancerPlan freelancer_mem ρ rows out h i s hs] at r
    split at v
    · rename_i j hv
      have ap : s.applies out = true := by unfold Step.applies; rw [c]; rfl
      rw [Step.value, ite_eq_left ap, hv] at r
      have r' : 0 ≤ out.getD j 0 ∧ out.getD j 0 ≤ 0 := r
      unfold Plan.get
      rw [Nat.eq_of_beq_eq_true p, ← Nat.eq_of_beq_eq_true v]; omega
    · cases v
  · cases m

/-! ## The second specification -/

/-- `n / d` dollars, to the nearest whole dollar, half a dollar up. -/
def nearestDollar (n d : Int) : Int := (2 * n + d) / (2 * d)

/-- 2026 tax of a single person on `c` cents of taxable income, times 10,000,000: IRC 1(j)(2)(C), Rev. Proc. 2025-32, Table 3, as marginal rates. -/
def singleSchedule (c : Int) : Int :=
  c * 10000 + max 0 (c - 1240000) * 2000 + max 0 (c - 5040000) * 10000 + max 0 (c - 10570000) * 2000 + max 0 (c - 20177500) * 8000 + max 0 (c - 25622500) * 3000 + max 0 (c - 64060000) * 2000
/-- Form 1040, line 16, for a single person with `d` whole dollars of taxable income. -/
def taxSingle (d : Int) : Int :=
  if 100000 ≤ d then nearestDollar (singleSchedule (100 * d)) 10000000
  else nearestDollar (singleSchedule (((tableRowOf (100 * d)).1 + (tableRowOf (100 * d)).2) / 2)) 10000000

/-- The return in whole dollars, line by line from the 2026 forms, for a single person under 65 with one business. -/
structure FormLines where
  c31 : Int
  se6 : Int
  se10 : Int
  se11 : Int
  se12 : Int
  se13 : Int
  agi : Int
  q5 : Int
  q11 : Int
  q14 : Int
  q16 : Int
  q17 : Int
  taxable : Int
  tax : Int
  medicare : Int
  total : Int
  paid : Int
  over : Int
  owe : Int

/-- `receipts`, `costs` and `paid` are in whole dollars. -/
def returnByForms (receipts costs paid : Int) : FormLines :=
  let c31 := receipts - costs
  let se6 := if c31 * 9235 < 400 * 10000 then 0 else nearestDollar (c31 * 9235) 10000
  let se10 := nearestDollar (min se6 184500 * 124) 1000
  let se11 := nearestDollar (se6 * 29) 1000
  let se12 := se10 + se11
  let se13 := nearestDollar se12 2
  let agi := c31 - se13
  let q5 := nearestDollar (max 0 agi) 5
  let q11 := max 0 (agi - 16100)
  let q14 := nearestDollar q11 5
  let q16 := if 1000 ≤ max 0 agi then 400 else 0
  let q17 := max (min q5 q14) q16
  let taxable := max 0 (agi - (16100 + q17))
  let tax := taxSingle taxable
  let medicare := nearestDollar (max 0 (se6 - 200000) * 9) 1000
  let total := tax + (se12 + medicare)
  ⟨c31, se6, se10, se11, se12, se13, agi, q5, q11, q14, q16, q17, taxable, tax, medicare, total, paid, max 0 (paid - total), max 0 (total - paid)⟩

/-- The lines of `returnByForms`, each from the ones before. -/
theorem forms_lines (r c p : Int) (f : FormLines) (h : f = returnByForms r c p) :
    f.c31 = r - c ∧ f.se6 = (if f.c31 * 9235 < 400 * 10000 then 0 else nearestDollar (f.c31 * 9235) 10000) ∧ f.se10 = nearestDollar (min f.se6 184500 * 124) 1000 ∧
    f.se11 = nearestDollar (f.se6 * 29) 1000 ∧ f.se12 = f.se10 + f.se11 ∧ f.se13 = nearestDollar f.se12 2 ∧ f.agi = f.c31 - f.se13 ∧ f.q5 = nearestDollar (max 0 f.agi) 5 ∧
    f.q11 = max 0 (f.agi - 16100) ∧ f.q14 = nearestDollar f.q11 5 ∧ f.q16 = (if 1000 ≤ max 0 f.agi then 400 else 0) ∧ f.q17 = max (min f.q5 f.q14) f.q16 ∧
    f.taxable = max 0 (f.agi - (16100 + f.q17)) ∧ f.tax = taxSingle f.taxable ∧ f.medicare = nearestDollar (max 0 (f.se6 - 200000) * 9) 1000 ∧ f.total = f.tax + (f.se12 + f.medicare) ∧
    f.paid = p ∧ f.over = max 0 (f.paid - f.total) ∧ f.owe = max 0 (f.total - f.paid) := by
  subst h
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> rfl

/-! Each rule of the plan, on whole dollars, against the arithmetic of the forms. -/
theorem fl_whole (a : Int) : lineWhole.run [a] = 100 * nearestDollar a 100 := by
  obtain ⟨⟨k, e, m⟩, -⟩ := lineWhole_correct a
  rw [e]; unfold Nearest at m; unfold nearestDollar; omega
theorem fl_net (d : Int) : lineSeNet.run [100 * d] = 100 * (if d * 9235 < 400 * 10000 then 0 else nearestDollar (d * 9235) 10000) := by
  have a : lineSeNet.run [100 * d] = if 40000 * 200000 ≤ 100 * d * 184700 then (100 * d * 184700 + 20000000 / 2) / 20000000 * 100 else 0 := rfl
  rw [a]; unfold nearestDollar
  by_cases c : d * 9235 < 400 * 10000
  · rw [ite_eq_left c, ite_eq_right (by omega)]; rfl
  · rw [ite_eq_right c, ite_eq_left (by omega)]; omega
theorem fl_ss (d : Int) : lineSeSs.run [100 * d, 0] = 100 * nearestDollar (min d 184500 * 124) 1000 := by
  have a : lineSeSs.run [100 * d, 0] = (min (100 * d) (max 0 (18450000 - 0)) * 12400 + 10000000 / 2) / 10000000 * 100 := rfl
  rw [a, show min (100 * d) (max 0 (18450000 - 0)) = 100 * min d 184500 by omega]; unfold nearestDollar; omega
theorem fl_med (d : Int) : lineSeMed.run [100 * d] = 100 * nearestDollar (d * 29) 1000 := by
  have a : lineSeMed.run [100 * d] = (100 * d * 2900 + 10000000 / 2) / 10000000 * 100 := rfl
  rw [a]; unfold nearestDollar; omega
theorem fl_half (d : Int) : lineSeHalf.run [100 * d] = 100 * nearestDollar d 2 := by
  have a : lineSeHalf.run [100 * d] = (100 * d + 200 / 2) / 200 * 100 := rfl
  rw [a]; unfold nearestDollar; omega
theorem fl_twenty (d : Int) : lineTwenty.run [100 * d] = 100 * nearestDollar d 5 := by
  have a : lineTwenty.run [100 * d] = (100 * d * 20000 + 10000000 / 2) / 10000000 * 100 := rfl
  rw [a]; unfold nearestDollar; omega
theorem fl_least (d : Int) : lineQbiMin.run [100 * d] = 100 * (if 1000 ≤ d then 400 else 0) := by
  have a : lineQbiMin.run [100 * d] = if 100000 ≤ 100 * d then 40000 else 0 := rfl
  rw [a]; split <;> split <;> omega
theorem fl_medicare (d : Int) : lineAddMed.run [100 * d] = 100 * nearestDollar (max 0 (d - 200000) * 9) 1000 := by
  have a : lineAddMed.run [100 * d] = (max 0 (100 * d - 20000000) * 900 + 10000000 / 2) / 10000000 * 100 := rfl
  rw [a, show max 0 (100 * d - 20000000) = 100 * max 0 (d - 200000) by omega]; unfold nearestDollar; omega
theorem single_nonneg (c : Int) (h : 0 ≤ c) : 0 ≤ singleSchedule c := by unfold singleSchedule; omega
theorem single_is_schedule (c : Int) (h : 0 ≤ c) : tableSpec c 0 = singleSchedule c := by
  unfold tableSpec singleSchedule
  rw [ite_eq_right (by decide), ite_eq_right (by decide), ite_eq_right (by decide), income_single c h]
theorem whole_is_nearest {r n : Int} (h : WholeOf r n 100000) : r = 100 * nearestDollar n 10000000 := by
  obtain ⟨k, e, m⟩ := h
  unfold Nearest at m
  unfold nearestDollar; omega
theorem fl_tax (d : Int) (h : 0 ≤ d) : lineTax.run [100 * d, 0] = 100 * taxSingle d := by
  obtain ⟨a, b, -, -⟩ := lineTax_correct (100 * d) 0 (by omega)
  unfold taxSingle
  by_cases c : 100000 ≤ d
  · rw [ite_eq_left c, ← single_is_schedule _ (by omega)]; exact whole_is_nearest (b (by omega))
  · obtain ⟨l, u, w⟩ := a (by omega)
    have z : 0 ≤ ((tableRowOf (100 * d)).1 + (tableRowOf (100 * d)).2) / 2 := by
      have : 0 ≤ (tableRowOf (100 * d)).1 := by unfold tableRowOf; repeat' split
                                                all_goals simp only; omega
      omega
    rw [ite_eq_right c, ← single_is_schedule _ z]; exact whole_is_nearest w

/-- The arithmetic behind `freelancer_correct`: amounts that are connected as the plan connects them are the lines of the forms. -/
theorem forms_follow (receiptsLine grossReceipts expensesLine expenses netProfit netEarnings socialSecurityPart medicarePart selfEmployment halfSelfEmployment adjustedIncome standardAmount taxableBefore businessIncome fifthOfBusiness fifthOfTaxable smallestDeduction businessDeduction taxableAmount taxLine additionalMedicare otherTaxesLine totalTax paymentsLine estimatedPayments overpaid balanceDue : Int)
    (v1 : receiptsLine = lineWhole.run [grossReceipts])
    (v2 : expensesLine = lineWhole.run [expenses])
    (v3 : netProfit = receiptsLine - expensesLine)
    (v4 : netEarnings = lineSeNet.run [netProfit])
    (v5 : socialSecurityPart = lineSeSs.run [netEarnings, 0])
    (v6 : medicarePart = lineSeMed.run [netEarnings])
    (v7 : selfEmployment = socialSecurityPart + medicarePart)
    (v8 : halfSelfEmployment = lineSeHalf.run [selfEmployment])
    (v9 : adjustedIncome = netProfit - halfSelfEmployment)
    (v10 : standardAmount = 1610000)
    (v11 : taxableBefore = max 0 (adjustedIncome - standardAmount))
    (v12 : businessIncome = max 0 (netProfit - halfSelfEmployment))
    (v13 : fifthOfBusiness = lineTwenty.run [businessIncome])
    (v14 : fifthOfTaxable = lineTwenty.run [taxableBefore])
    (v15 : smallestDeduction = lineQbiMin.run [businessIncome])
    (v16 : businessDeduction = max (min (fifthOfBusiness) (fifthOfTaxable)) (smallestDeduction))
    (v17 : taxableAmount = max 0 (adjustedIncome - (standardAmount + businessDeduction)))
    (v18 : taxLine = lineTax.run [taxableAmount, 0])
    (v19 : additionalMedicare = lineAddMed.run [netEarnings])
    (v20 : otherTaxesLine = selfEmployment + additionalMedicare)
    (v21 : totalTax = taxLine + otherTaxesLine)
    (v22 : paymentsLine = lineWhole.run [estimatedPayments])
    (v23 : overpaid = max 0 (paymentsLine - totalTax))
    (v24 : balanceDue = max 0 (totalTax - paymentsLine))
    (f : FormLines) (hf : f = returnByForms (nearestDollar grossReceipts 100) (nearestDollar expenses 100) (nearestDollar estimatedPayments 100)) :
    netProfit = 100 * f.c31 ∧ netEarnings = 100 * f.se6 ∧ socialSecurityPart = 100 * f.se10 ∧ medicarePart = 100 * f.se11 ∧ selfEmployment = 100 * f.se12 ∧
    halfSelfEmployment = 100 * f.se13 ∧ adjustedIncome = 100 * f.agi ∧ fifthOfBusiness = 100 * f.q5 ∧ taxableBefore = 100 * f.q11 ∧ fifthOfTaxable = 100 * f.q14 ∧
    smallestDeduction = 100 * f.q16 ∧ businessDeduction = 100 * f.q17 ∧ taxableAmount = 100 * f.taxable ∧ taxLine = 100 * f.tax ∧ additionalMedicare = 100 * f.medicare ∧
    totalTax = 100 * f.total ∧ paymentsLine = 100 * f.paid ∧ overpaid = 100 * f.over ∧ balanceDue = 100 * f.owe := by
  obtain ⟨g3, g4, g5, g6, g7, g8, g9, g13, g11, g14, g15, g16, g17, g18, g19, g21, g22, g23, g24⟩ :=
    forms_lines (nearestDollar (grossReceipts) 100) (nearestDollar (expenses) 100) (nearestDollar (estimatedPayments) 100) f hf
  clear hf
  have e3 : netProfit = 100 * f.c31 := by rw [v3, v1, v2, fl_whole, fl_whole, g3]; omega
  have e4 : netEarnings = 100 * f.se6 := by rw [v4, e3, fl_net, g4]
  have e5 : socialSecurityPart = 100 * f.se10 := by rw [v5, e4, fl_ss, g5]
  have e6 : medicarePart = 100 * f.se11 := by rw [v6, e4, fl_med, g6]
  have e7 : selfEmployment = 100 * f.se12 := by rw [v7, e5, e6, g7]; omega
  have e8 : halfSelfEmployment = 100 * f.se13 := by rw [v8, e7, fl_half, g8]
  have e9 : adjustedIncome = 100 * f.agi := by rw [v9, e3, e8, g9]; omega
  have e11 : taxableBefore = 100 * f.q11 := by rw [v11, e9, v10, g11]; omega
  have e12 : businessIncome = 100 * max 0 f.agi := by rw [v12, e3, e8, g9]; omega
  have e13 : fifthOfBusiness = 100 * f.q5 := by rw [v13, e12, fl_twenty, g13]
  have e14 : fifthOfTaxable = 100 * f.q14 := by rw [v14, e11, fl_twenty, g14]
  have e15 : smallestDeduction = 100 * f.q16 := by rw [v15, e12, fl_least, g15]
  have e16 : businessDeduction = 100 * f.q17 := by rw [v16, e13, e14, e15, g16]; omega
  have e17 : taxableAmount = 100 * f.taxable := by rw [v17, e9, v10, e16, g17]; omega
  have e18 : taxLine = 100 * f.tax := by rw [v18, e17, fl_tax _ (by rw [g17]; omega), g18]
  have e19 : additionalMedicare = 100 * f.medicare := by rw [v19, e4, fl_medicare, g19]
  have e21 : totalTax = 100 * f.total := by rw [v21, v20, e18, e7, e19, g21]; omega
  have e22 : paymentsLine = 100 * f.paid := by rw [v22, fl_whole, g22]
  have e23 : overpaid = 100 * f.over := by rw [v23, e22, e21, g23]; omega
  have e24 : balanceDue = 100 * f.owe := by rw [v24, e22, e21, g24]; omega
  exact ⟨e3, e4, e5, e6, e7, e8, e9, e13, e11, e14, e15, e16, e17, e18, e19, e21, e22, e23, e24⟩

/-- **If the engine answers, every line is what the 2026 forms say.**
Law: Schedule C, Schedule SE, Form 8995, Form 8959 and Form 1040 (2026), with IRC 1(j)(2), 3(a), 63(c), 164(f), 199A, 1401 and 1402.
Says: take any accepted input whose amounts are r, c and p cents. Round them to whole dollars and work through `returnByForms`, which is written from the forms in plain arithmetic and uses none of the kernel's rules
or rounding functions. Each of the 19 lines of the engine's answer is that number of dollars: profit, the lines of Schedule SE, both limits of the business income deduction, taxable income, tax, total,
overpayment and balance due.
Why: this fixes the answer. A theorem about bounds or single lines would leave room for a line taken from the wrong place; here nothing is left open.
Limits: "what the forms say" is our transcription in `returnByForms`. It was compared with the calculator of an author who saw only the forms, and with every cell of the official Tax Table. The answer supposes that all scope
questions were answered truthfully. -/
theorem freelancer_correct (ρ : Env) (rows : List Env) (out : Env) (h : freelancerPlan.run ρ rows = some out) :
    let get := freelancerPlan.get out
    let f := returnByForms (nearestDollar (get "grossReceipts") 100) (nearestDollar (get "expenses") 100) (nearestDollar (get "estimatedPayments") 100)
    get "netProfit" = 100 * f.c31 ∧ get "netEarnings" = 100 * f.se6 ∧ get "socialSecurityPart" = 100 * f.se10 ∧ get "medicarePart" = 100 * f.se11 ∧ get "selfEmployment" = 100 * f.se12 ∧
    get "halfSelfEmployment" = 100 * f.se13 ∧ get "adjustedIncome" = 100 * f.agi ∧ get "fifthOfBusiness" = 100 * f.q5 ∧ get "taxableBefore" = 100 * f.q11 ∧ get "fifthOfTaxable" = 100 * f.q14 ∧
    get "smallestDeduction" = 100 * f.q16 ∧ get "businessDeduction" = 100 * f.q17 ∧ get "taxableAmount" = 100 * f.taxable ∧ get "taxLine" = 100 * f.tax ∧ get "additionalMedicare" = 100 * f.medicare ∧
    get "totalTax" = 100 * f.total ∧ get "paymentsLine" = 100 * f.paid ∧ get "overpaid" = 100 * f.over ∧ get "balanceDue" = 100 * f.owe :=
  forms_follow _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _ _
    ((freelancer_value h "receiptsLine" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "expensesLine" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "netProfit" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "netEarnings" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "socialSecurityPart" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "medicarePart" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "selfEmployment" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "halfSelfEmployment" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "adjustedIncome" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "standardAmount" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "taxableBefore" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "businessIncome" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "fifthOfBusiness" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "fifthOfTaxable" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "smallestDeduction" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "businessDeduction" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "taxableAmount" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "taxLine" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "additionalMedicare" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "otherTaxesLine" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "totalTax" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "paymentsLine" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "overpaid" (by decide +kernel)).trans (by kernel_rfl))
    ((freelancer_value h "balanceDue" (by decide +kernel)).trans (by kernel_rfl)) _ rfl

/-- **The amounts can also lead out of scope: a loss, a low income and a high income are refused.**
Law: IRC 32(b) and Rev. Proc. 2025-32, sec. 4.06 ($19,540); IRC 199A(e)(2) and sec. 4.26 ($201,750).
Says: whenever the engine answers, there is a profit of at least a dollar, adjusted gross income is at least $19,540, so that no earned income credit without children is possible, and taxable income before the
business income deduction is at most $201,750, so that Form 8995 is the right form.
Why: the user does not know these limits and is not asked. -/
theorem freelancer_amounts_in_scope (ρ : Env) (rows : List Env) (out : Env) (h : freelancerPlan.run ρ rows = some out) :
    100 ≤ freelancerPlan.get out "netProfit" ∧ 1954000 ≤ freelancerPlan.get out "adjustedIncome" ∧ freelancerPlan.get out "taxableBefore" ≤ 20175000 := by
  have range : ∀ (id : String) (g : Ival), (decide (freelancerPlan.first ≤ freelancerPlan.pos id) && (match freelancerPlan.steps[freelancerPlan.pos id - freelancerPlan.first]? with
      | some s => decide (s.guard = some g) && s.conds.isEmpty | none => false)) = true → g.lo ≤ freelancerPlan.get out id ∧ freelancerPlan.get out id ≤ g.hi := by
    intro id g k
    simp only [Bool.and_eq_true, decide_eq_true_eq] at k
    obtain ⟨k1, k2⟩ := k
    split at k2
    · rename_i s hs
      simp only [Bool.and_eq_true, decide_eq_true_eq, List.isEmpty_iff] at k2
      have := answered_in_range freelancerPlan freelancer_mem ρ rows out h _ s g hs k2.1 k2.2
      rwa [show freelancerPlan.first + (freelancerPlan.pos id - freelancerPlan.first) = freelancerPlan.pos id by omega] at this
    · cases k2
  have a := range "netProfit" ⟨100, maxPay⟩ (by decide +kernel)
  have b := range "creditPossible" ⟨0, 0⟩ (by decide +kernel)
  have c := range "simpleForm" ⟨1, 1⟩ (by decide +kernel)
  have b' : freelancerPlan.get out "creditPossible" = lineEic.run [freelancerPlan.get out "adjustedIncome"] := (freelancer_value h "creditPossible" (by decide +kernel)).trans (by kernel_rfl)
  have c' : freelancerPlan.get out "simpleForm" = lineQbiSimple.run [freelancerPlan.get out "taxableBefore", 0] := (freelancer_value h "simpleForm" (by decide +kernel)).trans (by kernel_rfl)
  refine ⟨a.1, ?_, ?_⟩
  · rw [b', lineEic_correct] at b
    by_cases k : freelancerPlan.get out "adjustedIncome" < 1954000
    · rw [ite_eq_left k] at b; exact absurd b.2 (by decide)
    · omega
  · have := ((line8995_correct (freelancerPlan.get out "taxableBefore") 0).2.2.1).1 (by rw [← c']; have := c.1; have := c.2; simp only at *; omega)
    simpa using this

end TaxKernel.Business
