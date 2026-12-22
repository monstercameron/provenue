import TaxKernel.Rule
/-!
# Fast name checks

The library check compares about two thousand names. Comparing strings two by two inside Lean's proof checker took more than 17 GB of memory and never
finished, so names are first turned into numbers, which the checker compares quickly, and the lists are split by the bits of those numbers before anything
is compared. The theorems here say that the fast checks prove the same facts as the slow ones.
-/
namespace TaxKernel

/-- The bytes of a list read as one number in base 256, with a leading 1 so that length counts. -/
def bytesKey (l : List UInt8) : Nat := l.foldl (fun n c => n * 256 + c.toNat) 1

theorem bytesKey_inj : ∀ (a b : List UInt8) (n m : Nat), 0 < n → 0 < m → n < 256 ^ 0 * (n + 1) → 
    a.foldl (fun n c => n * 256 + c.toNat) n = b.foldl (fun n c => n * 256 + c.toNat) m → a.length = b.length → n = m ∧ a = b
  | [], [], _, _, _, _, _, h, _ => ⟨h, rfl⟩
  | x :: a, y :: b, n, m, hn, hm, _, h, hl => by
    have := bytesKey_inj a b (n * 256 + x.toNat) (m * 256 + y.toNat) (by omega) (by omega) (by omega) h (by simpa using hl)
    have hx := x.toNat_lt; have hy := y.toNat_lt
    have e : n = m ∧ x.toNat = y.toNat := by omega
    exact ⟨e.1, by rw [UInt8.toNat_inj.1 e.2, this.2]⟩

theorem fold_bounds : ∀ (a : List UInt8) (n : Nat),
    n * 256 ^ a.length ≤ a.foldl (fun n c => n * 256 + c.toNat) n ∧ a.foldl (fun n c => n * 256 + c.toNat) n < (n + 1) * 256 ^ a.length
  | [], n => by simp
  | x :: a, n => by
    have ih := fold_bounds a (n * 256 + x.toNat)
    have hx := x.toNat_lt
    have p : 0 < 256 ^ a.length := Nat.pow_pos (by decide)
    simp only [List.foldl_cons, List.length_cons, Nat.pow_succ]
    have l1 : n * (256 ^ a.length * 256) ≤ (n * 256 + x.toNat) * 256 ^ a.length := by
      rw [Nat.mul_comm (256 ^ a.length), ← Nat.mul_assoc]; exact Nat.mul_le_mul_right _ (by omega)
    have l2 : (n * 256 + x.toNat + 1) * 256 ^ a.length ≤ (n + 1) * (256 ^ a.length * 256) := by
      rw [Nat.mul_comm (256 ^ a.length), ← Nat.mul_assoc]; exact Nat.mul_le_mul_right _ (by omega)
    omega

theorem bytesKey_injective {a b : List UInt8} (h : bytesKey a = bytesKey b) : a = b := by
  have ha := fold_bounds a 1; have hb := fold_bounds b 1
  unfold bytesKey at h
  have hl : a.length = b.length := by
    rcases Nat.lt_trichotomy a.length b.length with c | c | c
    · have := Nat.pow_le_pow_right (n := 256) (by decide) c
      rw [Nat.pow_succ] at this; omega
    · exact c
    · have := Nat.pow_le_pow_right (n := 256) (by decide) c
      rw [Nat.pow_succ] at this; omega
  exact (bytesKey_inj a b 1 1 (by decide) (by decide) (by decide) h hl).2

/-- A name as a number. -/
def key (s : String) : Nat := bytesKey s.toByteArray.data.toList

theorem key_injective {s t : String} (h : key s = key t) : s = t :=
  String.toByteArray_inj.1 (ByteArray.ext (Array.toList_inj.1 (bytesKey_injective h)))

/-- One bit of a number, spread out by a prime so that similar names separate. -/
def bit (d n : Nat) : Bool := Nat.beq (n % 1000003 / 2 ^ d % 2) 0

/-- Every item of the first list has a match in the second. `f` and `g` give the numbers of the items; `m` tests a pair whose numbers agree. Both lists are halved by
one bit at each level. -/
def covers (f : α → Nat) (g : β → Nat) (m : α → β → Bool) : Nat → List α → List β → Bool
  | 0, xs, ys => xs.all fun x => ys.any fun y => Nat.beq (f x) (g y) && m x y
  | d + 1, xs, ys =>
    covers f g m d (xs.filter fun x => bit d (f x)) (ys.filter fun y => bit d (g y)) &&
    covers f g m d (xs.filter fun x => !bit d (f x)) (ys.filter fun y => !bit d (g y))

theorem covers_mem (f : α → Nat) (g : β → Nat) (m : α → β → Bool) :
    ∀ (d : Nat) (xs : List α) (ys : List β), covers f g m d xs ys = true → ∀ x ∈ xs, ∃ y ∈ ys, f x = g y ∧ m x y = true
  | 0, xs, ys, h, x, hx => by
    obtain ⟨y, hy, e⟩ := List.any_eq_true.1 (List.all_eq_true.1 h x hx)
    rw [Bool.and_eq_true] at e
    exact ⟨y, hy, Nat.eq_of_beq_eq_true e.1, e.2⟩
  | d + 1, xs, ys, h, x, hx => by
    rw [covers, Bool.and_eq_true] at h
    cases c : bit d (f x)
    · obtain ⟨y, hy, e⟩ := covers_mem f g m d _ _ h.2 x (List.mem_filter.2 ⟨hx, by simp [c]⟩)
      exact ⟨y, (List.mem_filter.1 hy).1, e⟩
    · obtain ⟨y, hy, e⟩ := covers_mem f g m d _ _ h.1 x (List.mem_filter.2 ⟨hx, c⟩)
      exact ⟨y, (List.mem_filter.1 hy).1, e⟩

/-- No number occurs twice, compared pair by pair. -/
def apart : List Nat → Bool
  | [] => true
  | x :: xs => xs.all (fun y => !Nat.beq x y) && apart xs

/-- No number occurs twice, after halving the list `d` times. -/
def distinct : Nat → List Nat → Bool
  | 0, xs => apart xs
  | d + 1, xs => distinct d (xs.filter (bit d)) && distinct d (xs.filter fun x => !bit d x)

theorem apart_nodup : ∀ l : List Nat, apart l = true → l.Nodup
  | [], _ => List.nodup_nil
  | x :: xs, h => by
    rw [apart, Bool.and_eq_true] at h
    refine List.nodup_cons.2 ⟨fun m => ?_, apart_nodup xs h.2⟩
    have := List.all_eq_true.1 h.1 x m
    rw [Nat.beq_refl] at this
    exact Bool.noConfusion this

theorem nodup_split (p : Nat → Bool) : ∀ l : List Nat, (l.filter p).Nodup → (l.filter fun x => !p x).Nodup → l.Nodup
  | [], _, _ => List.nodup_nil
  | x :: l, h1, h2 => by
    cases c : p x
    · simp only [List.filter_cons, c, Bool.not_false, ite_true] at h1 h2
      have := List.nodup_cons.1 h2
      exact List.nodup_cons.2 ⟨fun m => this.1 (List.mem_filter.2 ⟨m, by simp [c]⟩), nodup_split p l (by simpa using h1) this.2⟩
    · simp only [List.filter_cons, c, Bool.not_true, ite_true] at h1 h2
      have := List.nodup_cons.1 h1
      exact List.nodup_cons.2 ⟨fun m => this.1 (List.mem_filter.2 ⟨m, c⟩), nodup_split p l this.2 (by simpa using h2)⟩

theorem distinct_nodup : ∀ (d : Nat) (l : List Nat), distinct d l = true → l.Nodup
  | 0, l, h => apart_nodup l h
  | d + 1, l, h => by
    rw [distinct, Bool.and_eq_true] at h
    exact nodup_split _ l (distinct_nodup d _ h.1) (distinct_nodup d _ h.2)

theorem nodup_of_keys {l : List String} (d : Nat) (h : distinct d (l.map key) = true) : l.Nodup :=
  List.Pairwise.of_map key (fun _ _ hne e => hne (congrArg key e)) (distinct_nodup d _ h)

end TaxKernel
