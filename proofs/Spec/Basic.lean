/-!
# Words of the law as arithmetic

A small vocabulary for people who write a specification of a tax rule from the text of the law. It uses only Lean's core library and whole numbers (`Int`).
Nothing here comes from, or knows about, the rules of this project.

Money is counted in cents and percentages in parts of 100,000 (6.2 percent is 6200) unless a specification says otherwise. A fraction is always written as
two whole numbers, numerator `n` and denominator `d`, with `d` greater than zero.
-/
namespace Spec

/-- "To the nearest cent": `n / d` rounded to the nearest whole number; exactly one half goes up. -/
def roundHalfUp (n d : Int) : Int := (2 * n + d) / (2 * d)

/-- "Or fraction thereof", "round up": the smallest whole number that is not less than `n / d`. -/
def roundUp (n d : Int) : Int := -((-n) / d)

/-- "Disregard any fraction", "full", "completed": the largest whole number that is not more than `n / d`. -/
def cutOff (n d : Int) : Int := n / d

/-- `amount` times a rate in parts of 100,000, to the nearest whole number. -/
def percentOf (amount rate : Int) : Int := roundHalfUp (amount * rate) 100000

/-- "In excess of": how much of `x` lies above `floor`; zero if nothing does. -/
def excess (x floor : Int) : Int := if x ≤ floor then 0 else x - floor

/-- "Not to exceed": `x`, but not more than `limit`. -/
def upTo (x limit : Int) : Int := if x ≤ limit then x else limit

/-- "But not less than": `x`, but not less than `least`. -/
def atLeast (x least : Int) : Int := if x ≤ least then least else x

/-- The part of `x` that lies between `from_` and `to_`. -/
def slice (x from_ to_ : Int) : Int := excess (upTo x to_) from_

/-- A schedule of brackets, lowest first. `(s, r)` means: the part of the amount above `s`, up to where the next bracket starts, is charged at rate `r`.
The last bracket has no upper end. The result is the exact sum in units of `1 / scale of r`; round it afterwards. -/
def brackets (x : Int) : List (Int × Int) → Int
  | [] => 0
  | [(s, r)] => excess x s * r
  | (s, r) :: (s', r') :: rest => slice x s s' * r + brackets x ((s', r') :: rest)

/-- Line number `i` of a printed table, counted from 0. Zero for a line that does not exist. -/
def line (i : Int) : List Int → Int
  | [] => 0
  | first :: rest => if i = 0 then first else line (i - 1) rest

/-- "For each": the sum of `f 0`, `f 1` and so on, `n` terms. -/
def total (f : Int → Int) : Nat → Int
  | 0 => 0
  | n + 1 => total f n + f n

/-- A yes-or-no fact is given as 0 (no) or 1 (yes). -/
abbrev Yes (fact : Int) : Prop := fact = 1

/-! What the words mean, as facts that can be checked without reading the definitions. -/

theorem roundHalfUp_nearest (n : Int) {d : Int} (h : 0 < d) :
    2 * d * roundHalfUp n d ≤ 2 * n + d ∧ 2 * n + d < 2 * d * roundHalfUp n d + 2 * d := by
  have a := Int.mul_ediv_self_le (x := 2 * n + d) (k := 2 * d) (by omega)
  have b := Int.lt_mul_ediv_self_add (x := 2 * n + d) (k := 2 * d) (by omega)
  exact ⟨a, b⟩

theorem roundUp_least (n : Int) {d : Int} (h : 0 < d) : n ≤ d * roundUp n d ∧ d * roundUp n d < n + d := by
  have a := Int.mul_ediv_self_le (x := -n) (k := d) (by omega)
  have b := Int.lt_mul_ediv_self_add (x := -n) (k := d) h
  unfold roundUp; rw [Int.mul_neg]; omega

theorem cutOff_greatest (n : Int) {d : Int} (h : 0 < d) : d * cutOff n d ≤ n ∧ n < d * cutOff n d + d :=
  ⟨Int.mul_ediv_self_le (by omega), Int.lt_mul_ediv_self_add h⟩

example : roundHalfUp 5 10 = 1 ∧ roundHalfUp 4 10 = 0 ∧ roundHalfUp 15 10 = 2 := by decide
example : roundUp 1 100 = 1 ∧ roundUp 100 100 = 1 ∧ roundUp 101 100 = 2 ∧ roundUp 0 100 = 0 := by decide
example : cutOff 199 100 = 1 ∧ cutOff 200 100 = 2 := by decide
example : slice 70 20 50 = 30 ∧ slice 10 20 50 = 0 ∧ slice 40 20 50 = 20 := by decide
example : line 0 [7, 8, 9] = 7 ∧ line 2 [7, 8, 9] = 9 ∧ line 3 [7, 8, 9] = 0 := by decide
/-- 10% up to 100, 20% from 100 to 300, 30% above: on 350 that is 10 + 40 + 15. -/
example : brackets 350 [(0, 10), (100, 20), (300, 30)] = 6500 := by decide

end Spec
