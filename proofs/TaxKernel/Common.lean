import TaxKernel.Rule
/-!
# Shared arithmetic: rates and rounding
-/
namespace TaxKernel


/-- Inputs by position. -/
abbrev v (i : Nat) : Expr := .var i
instance : OfNat Expr n := ⟨.lit n⟩
instance : Add Expr := ⟨.add⟩
instance : Sub Expr := ⟨.sub⟩
instance : Mul Expr := ⟨.mul⟩
instance : Div Expr := ⟨.div⟩

/-- A condition quoted from a section of the Internal Revenue Code. -/
def ircIf (text sec cite quote : String) : Condition := ⟨text, "IRC " ++ cite, s!"federal/usc/sections/s{sec}.txt", quote⟩

/-- $10 billion, the largest dollar amount the kernel accepts for one item. -/
def maxAmt : Int := 1000000000000

def amt (name doc : String) (hi : Int := maxAmt) : Input := ⟨name, "cents", 0, hi, doc⟩

/-- Rates are whole numbers per 100,000: 6.2 percent is 6200. -/
def rateScale : Param :=
  { name := "rateScale", value := 100000, unit := "scale", shown := "", cite := "", source := "", quote := "" }

def halfUp : Rule :=
  { fn := "HalfUp", title := "Round half up", jur := "shared", cat := "helper"
    doc := "n/d rounded to the nearest whole number, with halves rounded up."
    inputs := [⟨"n", "", 0, 9000000000000000000, ""⟩, ⟨"d", "", 2, 1000000000, ""⟩]
    body := (v 0 + v 1 / 2) / v 1 }

def ceilDiv : Rule :=
  { fn := "CeilDiv", title := "Round up", jur := "shared", cat := "helper"
    doc := "n/d rounded up to a whole number."
    inputs := [⟨"n", "", 0, 9000000000000000000, ""⟩, ⟨"d", "", 1, 1000000000, ""⟩]
    body := (v 0 + (v 1 - 1)) / v 1 }

/-- `amount × rate`, to the nearest cent, halves up. -/
def atRate (amount rate : Expr) : Expr := halfUp.app [amount * rate, rateScale]

/-- `HalfUp` returns the nearest whole number, halves up, for every positive divisor. -/
theorem halfUp_nearest (n d : Int) (hd : 0 < d) : Nearest (halfUp.run [n, d]) n d := by
  show Nearest ((n + d / 2) / d) n d
  have h1 := Int.ediv_mul_le (n + d/2) (b := d) (by omega)
  have h2 := Int.lt_ediv_add_one_mul_self (n + d/2) hd
  rw [Int.add_mul, Int.one_mul] at h2
  unfold Nearest
  have e : 2 * d * ((n + d/2)/d) = 2 * ((n + d/2)/d * d) := by rw [Int.mul_assoc, Int.mul_comm d]
  rw [e]; omega

/-- Rounding preserves order. -/
theorem halfUp_mono {n m d : Int} (hd : 0 < d) (h : n ≤ m) : halfUp.run [n, d] ≤ halfUp.run [m, d] := by
  show (n + d/2) / d ≤ (m + d/2) / d
  exact Int.ediv_le_ediv hd (by omega)

theorem ceilDiv_ceil (n d : Int) (hd : 0 < d) : Ceil (ceilDiv.run [n, d]) n d := by
  show Ceil ((n + (d - 1)) / d) n d
  have h1 := Int.ediv_mul_le (n + (d-1)) (b := d) (by omega)
  have h2 := Int.lt_ediv_add_one_mul_self (n + (d-1)) hd
  rw [Int.add_mul, Int.one_mul] at h2
  unfold Ceil
  rw [Int.mul_comm d]; omega

end TaxKernel
