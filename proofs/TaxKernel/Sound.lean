import TaxKernel.Lang
/-!
# Soundness: the Go program computes the mathematical rule

`range_sound` is the bridge between proof and source code. It is proved once, for every possible rule.
-/
namespace TaxKernel

theorem fit_some {lo hi : Int} {r : Ival} (h : fit lo hi = some r) :
    r = ⟨lo, hi⟩ ∧ minI64 ≤ lo ∧ hi ≤ maxI64 := by
  unfold fit at h; split at h <;> simp_all

/-- A product lies between the least and greatest corner products. -/
theorem mul_corners {a b x l h : Int} (hl : l ≤ x) (hh : x ≤ h)
    (h1 : a ≤ l * b) (h2 : a ≤ h * b) : a ≤ x * b := by
  rcases Int.le_total 0 b with hb | hb
  · exact Int.le_trans h1 (Int.mul_le_mul_of_nonneg_right hl hb)
  · exact Int.le_trans h2 (Int.mul_le_mul_of_nonpos_right hh hb)

theorem mul_corners' {a b x l h : Int} (hl : l ≤ x) (hh : x ≤ h)
    (h1 : l * b ≤ a) (h2 : h * b ≤ a) : x * b ≤ a := by
  rcases Int.le_total 0 b with hb | hb
  · exact Int.le_trans (Int.mul_le_mul_of_nonneg_right hh hb) h2
  · exact Int.le_trans (Int.mul_le_mul_of_nonpos_right hl hb) h1

theorem mulIval_sound {x y r : Ival} {a b : Int} (h : mulIval x y = some r)
    (ha : x.Has a) (hb : y.Has b) : r.Has (a * b) ∧ minI64 ≤ a * b ∧ a * b ≤ maxI64 := by
  obtain ⟨rfl, h1, h2⟩ := fit_some h
  obtain ⟨xl, xh⟩ := ha; obtain ⟨yl, yh⟩ := hb
  have lo : min (min (x.lo*y.lo) (x.lo*y.hi)) (min (x.hi*y.lo) (x.hi*y.hi)) ≤ a * b := by
    apply mul_corners xl xh
    · rw [Int.mul_comm x.lo b]
      apply mul_corners yl yh <;> rw [Int.mul_comm _ x.lo] <;> omega
    · rw [Int.mul_comm x.hi b]
      apply mul_corners yl yh <;> rw [Int.mul_comm _ x.hi] <;> omega
  have hi : a * b ≤ max (max (x.lo*y.lo) (x.lo*y.hi)) (max (x.hi*y.lo) (x.hi*y.hi)) := by
    apply mul_corners' xl xh
    · rw [Int.mul_comm x.lo b]
      apply mul_corners' yl yh <;> rw [Int.mul_comm _ x.lo] <;> omega
    · rw [Int.mul_comm x.hi b]
      apply mul_corners' yl yh <;> rw [Int.mul_comm _ x.hi] <;> omega
  exact ⟨⟨lo, hi⟩, Int.le_trans h1 lo, Int.le_trans hi h2⟩

theorem div_sound {x y : Ival} {a b : Int} (hx : x.Has a) (hy : y.Has b)
    (h0 : 0 ≤ x.lo) (h1 : 0 < y.lo) :
    0 ≤ a / b ∧ a / b ≤ x.hi / y.lo ∧ a / b ≤ a ∧ Int.tdiv a b = a / b := by
  obtain ⟨xl, xh⟩ := hx; obtain ⟨yl, yh⟩ := hy
  have ha : 0 ≤ a := by omega
  have hb : 0 < b := by omega
  refine ⟨Int.ediv_nonneg ha (by omega), ?_, Int.ediv_le_self _ ha, Int.tdiv_eq_ediv_of_nonneg ha⟩
  have hq : 0 ≤ a / b := Int.ediv_nonneg ha (by omega)
  apply (Int.le_ediv_iff_mul_le h1).2
  have e1 : a / b * b ≤ a := Int.ediv_mul_le a (by omega)
  have e2 : a / b * y.lo ≤ a / b * b := Int.mul_le_mul_of_nonneg_left yl hq
  omega

theorem InRange.snoc {Γ : List Ival} {ρ : Env} {r : Ival} {v : Int}
    (h : InRange Γ ρ) (hv : r.Has v) : InRange (Γ ++ [r]) (ρ ++ [v]) := by
  obtain ⟨hl, hg⟩ := h
  refine ⟨by simp [hl], ?_⟩
  intro i s hs
  rcases Nat.lt_trichotomy i Γ.length with hi | hi | hi
  · rw [List.getElem?_append_left hi] at hs
    have := hg i s hs
    rw [List.getD_eq_getElem?_getD, List.getElem?_append_left (by omega), ← List.getD_eq_getElem?_getD]
    exact this
  · subst hi
    simp at hs; subst hs
    simp [hl, List.getD]; exact hv
  · rw [List.getElem?_eq_none (by simp; omega)] at hs; cases hs

theorem InRange.nil : InRange [] [] := ⟨rfl, by intro i r h; simp at h⟩

theorem InRange.cons {Γ : List Ival} {ρ : Env} {r : Ival} {v : Int}
    (hv : r.Has v) (h : InRange Γ ρ) : InRange (r :: Γ) (v :: ρ) := by
  obtain ⟨hl, hg⟩ := h
  refine ⟨by simp [hl], ?_⟩
  intro i s hs
  cases i with
  | zero => simp at hs; subst hs; simpa using hv
  | succ n => simp at hs; simpa using hg n s hs

/-- The claim for one expression: result in range, inside int64, and Go agrees with the mathematics. -/
def Good (ρ : Env) (e : Expr) (r : Ival) : Prop :=
  r.Has (eval ρ e) ∧ evalGo ρ e = some (eval ρ e)

/-- Every declared input interval lies in int64. -/
def FitsAll (Γ : List Ival) : Prop := ∀ r ∈ Γ, minI64 ≤ r.lo ∧ r.hi ≤ maxI64

theorem FitsAll.snoc {Γ : List Ival} {r : Ival} (h : FitsAll Γ) (hr : minI64 ≤ r.lo ∧ r.hi ≤ maxI64) :
    FitsAll (Γ ++ [r]) := by
  intro s hs; rcases List.mem_append.1 hs with h' | h'
  · exact h s h'
  · simp at h'; subst h'; exact hr

/-- A partial sum of `m` out of at most `H` terms stays between the bounds the interval check uses. -/
theorem sum_bounds {l h H m : Int} (hm : 0 ≤ m) (hH : m ≤ H) : min 0 (H * l) ≤ m * l ∧ m * h ≤ max 0 (H * h) := by
  constructor
  · rcases Int.le_total 0 l with c | c
    · have := Int.mul_nonneg hm c; omega
    · have := Int.mul_le_mul_of_nonpos_right hH c; omega
  · rcases Int.le_total 0 h with c | c
    · have := Int.mul_le_mul_of_nonneg_right hH c; omega
    · have := Int.mul_nonpos_of_nonneg_of_nonpos hm c; omega

/-- The loop adds up the exact values, and no partial sum leaves int64. -/
theorem sumGo_sound {f : Nat → Int} {g : Nat → Option Int} {l h H : Int} (hlo : minI64 ≤ min 0 (H * l)) (hhi : max 0 (H * h) ≤ maxI64) :
    ∀ m : Nat, (m : Int) ≤ H → (∀ i, i < m → l ≤ f i ∧ f i ≤ h ∧ g i = some (f i)) →
      (m : Int) * l ≤ sumTo f m ∧ sumTo f m ≤ (m : Int) * h ∧ sumGo g m = some (sumTo f m)
  | 0, _, _ => by simp [sumTo, sumGo]
  | m + 1, hm, hf => by
    obtain ⟨a, b, c⟩ := sumGo_sound hlo hhi m (by omega) fun i hi => hf i (by omega)
    obtain ⟨p, q, r⟩ := hf m (by omega)
    have e : ∀ z : Int, ((m + 1 : Nat) : Int) * z = (m : Int) * z + z := fun z => by rw [Int.natCast_add, Int.add_mul]; simp
    obtain ⟨u, v⟩ := sum_bounds (l := l) (h := h) (H := H) (m := ((m + 1 : Nat) : Int)) (by omega) hm
    rw [e] at u v
    have lo : (m : Int) * l + l ≤ sumTo f m + f m := by omega
    have hi : sumTo f m + f m ≤ (m : Int) * h + h := by omega
    refine ⟨by rw [e]; exact lo, by rw [e]; exact hi, ?_⟩
    simp [sumGo, sumTo, c, r, wrap_id (z := sumTo f m + f m) (by omega) (by omega)]

mutual
theorem range_sound (e : Expr) {Γ : List Ival} {ρ : Env} {r : Ival}
    (hΓ : InRange Γ ρ) (hF : FitsAll Γ) (h : range Γ e = some r) :
    Good ρ e r ∧ minI64 ≤ r.lo ∧ r.hi ≤ maxI64 := by
  match e with
  | .lit n =>
    simp only [range] at h
    obtain ⟨rfl, h1, h2⟩ := fit_some h
    refine ⟨⟨⟨by simp [eval], by simp [eval]⟩, ?_⟩, h1, h2⟩
    simp [evalGo, eval, wrap_id h1 h2]
  | .cst _ n =>
    simp only [range] at h
    obtain ⟨rfl, h1, h2⟩ := fit_some h
    refine ⟨⟨⟨by simp [eval], by simp [eval]⟩, ?_⟩, h1, h2⟩
    simp [evalGo, eval, wrap_id h1 h2]
  | .var i =>
    simp only [range] at h
    refine ⟨⟨hΓ.2 i r h, by simp [evalGo, eval]⟩, hF r (List.mem_of_getElem? h)⟩
  | .add a b =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨x, hx, y, hy, h⟩ := h
    obtain ⟨⟨⟨a1, a2⟩, ag⟩, -⟩ := range_sound a hΓ hF hx
    obtain ⟨⟨⟨b1, b2⟩, bg⟩, -⟩ := range_sound b hΓ hF hy
    obtain ⟨rfl, h1, h2⟩ := fit_some h
    refine ⟨⟨⟨by simp only [eval]; omega, by simp only [eval]; omega⟩, ?_⟩, h1, h2⟩
    simp [evalGo, eval, ag, bg, wrap_id (z := eval ρ a + eval ρ b) (by omega) (by omega)]
  | .sub a b =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨x, hx, y, hy, h⟩ := h
    obtain ⟨⟨⟨a1, a2⟩, ag⟩, -⟩ := range_sound a hΓ hF hx
    obtain ⟨⟨⟨b1, b2⟩, bg⟩, -⟩ := range_sound b hΓ hF hy
    obtain ⟨rfl, h1, h2⟩ := fit_some h
    refine ⟨⟨⟨by simp only [eval]; omega, by simp only [eval]; omega⟩, ?_⟩, h1, h2⟩
    simp [evalGo, eval, ag, bg, wrap_id (z := eval ρ a - eval ρ b) (by omega) (by omega)]
  | .mul a b =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨x, hx, y, hy, h⟩ := h
    obtain ⟨⟨ah, ag⟩, -⟩ := range_sound a hΓ hF hx
    obtain ⟨⟨bh, bg⟩, -⟩ := range_sound b hΓ hF hy
    obtain ⟨hr, h1, h2⟩ := mulIval_sound h ah bh
    have hf := fit_some h
    refine ⟨⟨by simpa only [eval] using hr, ?_⟩, by rw [hf.1]; exact hf.2.1, by rw [hf.1]; exact hf.2.2⟩
    simp [evalGo, eval, ag, bg, wrap_id h1 h2]
  | .div a b =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨x, hx, y, hy, h⟩ := h
    obtain ⟨⟨ah, ag⟩, -⟩ := range_sound a hΓ hF hx
    obtain ⟨⟨bh, bg⟩, -⟩ := range_sound b hΓ hF hy
    split at h
    · rename_i hc
      obtain ⟨c1, c2, c3⟩ := hc
      simp only [Option.some.injEq] at h; subst h
      obtain ⟨d0, d1, d2, d3⟩ := div_sound ah bh c1 c2
      have hle : x.hi / y.lo ≤ maxI64 := by
        have := Int.ediv_le_self y.lo (a := x.hi) (by obtain ⟨_, _⟩ := ah; omega)
        omega
      have hb0 : eval ρ b ≠ 0 := by obtain ⟨_, _⟩ := bh; omega
      refine ⟨⟨⟨by simpa only [eval] using d0, by simpa only [eval] using d1⟩, ?_⟩, by simp [minI64], hle⟩
      have w := wrap_id (z := eval ρ a / eval ρ b) (by unfold minI64; omega) (by omega)
      simp [evalGo, eval, ag, bg, hb0, d3, w]
    · cases h
  | .min a b =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨x, hx, y, hy, h⟩ := h
    obtain ⟨⟨⟨a1, a2⟩, ag⟩, a3, a4⟩ := range_sound a hΓ hF hx
    obtain ⟨⟨⟨b1, b2⟩, bg⟩, b3, b4⟩ := range_sound b hΓ hF hy
    simp only [Option.some.injEq] at h; subst h
    refine ⟨⟨⟨by simp only [eval]; omega, by simp only [eval]; omega⟩, by simp [evalGo, eval, ag, bg]⟩, ?_, ?_⟩ <;>
      simp only <;> omega
  | .max a b =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨x, hx, y, hy, h⟩ := h
    obtain ⟨⟨⟨a1, a2⟩, ag⟩, a3, a4⟩ := range_sound a hΓ hF hx
    obtain ⟨⟨⟨b1, b2⟩, bg⟩, b3, b4⟩ := range_sound b hΓ hF hy
    simp only [Option.some.injEq] at h; subst h
    refine ⟨⟨⟨by simp only [eval]; omega, by simp only [eval]; omega⟩, by simp [evalGo, eval, ag, bg]⟩, ?_, ?_⟩ <;>
      simp only <;> omega
  | .ifLe a b t e =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨_, ha, _, hb, x, hx, y, hy, h⟩ := h
    obtain ⟨⟨-, ag⟩, -⟩ := range_sound a hΓ hF ha
    obtain ⟨⟨-, bg⟩, -⟩ := range_sound b hΓ hF hb
    obtain ⟨⟨⟨t1, t2⟩, tg⟩, t3, t4⟩ := range_sound t hΓ hF hx
    obtain ⟨⟨⟨e1, e2⟩, eg⟩, e3, e4⟩ := range_sound e hΓ hF hy
    simp only [Option.some.injEq] at h; subst h
    refine ⟨⟨?_, ?_⟩, ?_, ?_⟩
    · simp only [Ival.Has, hull, eval]; split <;> omega
    · simp only [evalGo, eval, ag, bg]
      by_cases hc : eval ρ a ≤ eval ρ b <;> simp [hc, tg, eg]
    · simp only [hull]; omega
    · simp only [hull]; omega
  | .ifEq a b t e =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨_, ha, _, hb, x, hx, y, hy, h⟩ := h
    obtain ⟨⟨-, ag⟩, -⟩ := range_sound a hΓ hF ha
    obtain ⟨⟨-, bg⟩, -⟩ := range_sound b hΓ hF hb
    obtain ⟨⟨⟨t1, t2⟩, tg⟩, t3, t4⟩ := range_sound t hΓ hF hx
    obtain ⟨⟨⟨e1, e2⟩, eg⟩, e3, e4⟩ := range_sound e hΓ hF hy
    simp only [Option.some.injEq] at h; subst h
    refine ⟨⟨?_, ?_⟩, ?_, ?_⟩
    · simp only [Ival.Has, hull, eval]; split <;> omega
    · simp only [evalGo, eval, ag, bg]
      by_cases hc : eval ρ a = eval ρ b <;> simp [hc, tg, eg]
    · simp only [hull]; omega
    · simp only [hull]; omega
  | .letE n v b =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨x, hx, h⟩ := h
    obtain ⟨⟨vh, vg⟩, v1, v2⟩ := range_sound v hΓ hF hx
    obtain ⟨⟨bh, bg⟩, b1, b2⟩ := range_sound b (hΓ.snoc vh) (hF.snoc ⟨v1, v2⟩) h
    exact ⟨⟨by simpa only [eval] using bh, by simp [evalGo, eval, vg, bg]⟩, b1, b2⟩
  | .sum _ n b =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨x, hx, y, hy, h⟩ := h
    split at h
    · rename_i hc
      obtain ⟨⟨⟨n1, n2⟩, ng⟩, -⟩ := range_sound n hΓ hF hx
      obtain ⟨rfl, h1, h2⟩ := fit_some h
      have body : ∀ i : Nat, i < (eval ρ n).toNat → y.lo ≤ eval (ρ ++ [(i : Int)]) b ∧ eval (ρ ++ [(i : Int)]) b ≤ y.hi ∧
          evalGo (ρ ++ [(i : Int)]) b = some (eval (ρ ++ [(i : Int)]) b) := fun i hi => by
        obtain ⟨⟨⟨p, q⟩, g⟩, -⟩ := range_sound b (hΓ.snoc (r := ⟨0, x.hi - 1⟩) (v := i) ⟨by simp, by simp only; omega⟩)
          (hF.snoc ⟨by simp [minI64], by simp only; omega⟩) hy
        exact ⟨p, q, g⟩
      obtain ⟨a, c, d⟩ := sumGo_sound (g := fun i => evalGo (ρ ++ [(i : Int)]) b) h1 h2 (eval ρ n).toNat (by omega) body
      obtain ⟨u, w⟩ := sum_bounds (l := y.lo) (h := y.hi) (H := x.hi) (m := ((eval ρ n).toNat : Int)) (by omega) (by omega)
      exact ⟨⟨⟨by simp only [eval]; omega, by simp only [eval]; omega⟩, by simp [evalGo, eval, ng, d]⟩, h1, h2⟩
    · cases h
  | .call n body args =>
    simp only [range, Option.bind_eq_bind, Option.bind_eq_some_iff] at h
    obtain ⟨xs, hxs, h⟩ := h
    obtain ⟨hr, hf, hg⟩ := rangeArgs_sound args hΓ hF hxs
    obtain ⟨⟨bh, bg⟩, b1, b2⟩ := range_sound body hr hf h
    exact ⟨⟨by simpa only [eval] using bh, by simp [evalGo, eval, hg, bg]⟩, b1, b2⟩
theorem rangeArgs_sound (es : List Expr) {Γ : List Ival} {ρ : Env} {rs : List Ival}
    (hΓ : InRange Γ ρ) (hF : FitsAll Γ) (h : rangeArgs Γ es = some rs) :
    InRange rs (evalArgs ρ es) ∧ FitsAll rs ∧ evalGoArgs ρ es = some (evalArgs ρ es) := by
  match es with
  | [] =>
    simp only [rangeArgs, Option.some.injEq] at h; subst h
    exact ⟨InRange.nil, (by intro r hr; cases hr), by simp [evalGoArgs, evalArgs]⟩
  | a :: as =>
    simp only [rangeArgs, Option.bind_eq_bind, Option.bind_eq_some_iff, Option.some.injEq] at h
    obtain ⟨x, hx, xs, hxs, rfl⟩ := h
    obtain ⟨⟨ah, ag⟩, a1, a2⟩ := range_sound a hΓ hF hx
    obtain ⟨r1, r2, r3⟩ := rangeArgs_sound as hΓ hF hxs
    refine ⟨InRange.cons ah r1, ?_, by simp [evalGoArgs, evalArgs, ag, r3]⟩
    intro s hs; rcases List.mem_cons.1 hs with rfl | hs
    · exact ⟨a1, a2⟩
    · exact r2 s hs
end

end TaxKernel
