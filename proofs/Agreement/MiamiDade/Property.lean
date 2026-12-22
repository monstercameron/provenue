import Agreement.Basic
import TaxKernel.MiamiDade.Property
/-! Miami-Dade property tax: our own restatement of the two adopted millage charts in plain numbers. The tables were read again from the archived charts by a script that decides the column of a number
by its position on the page; they do not use the constants of the rules. -/
namespace Agreement.MiamiDadeProperty
open TaxKernel TaxKernel.MiamiDade Spec

/-- s. 192.001(10): "Mill means one one-thousandth of a United States dollar"; (6): the millage is multiplied by the taxable value. The millage comes in ten-thousandths of a mill. To the nearest cent,
which is our assumption: the statutes do not say how to round. -/
def Own.levy (value millage : Int) : Int := roundHalfUp (value * millage) (1000 * 10000)

/-! The 38 rows of both charts: 0100 Miami, 0101 Miami (DDA), 0200 Miami Beach, 0201 Miami Beach, 0300 Coral Gables, 0400 Hialeah, 0500 Miami Springs, 0600 North Miami, 0700 North Miami Beach, 0701 North Miami Beach, 0800 Opa-Locka, 0900 South Miami, 1000 Homestead, 1100 Miami Shores, 1200 Bal Harbour, 1300 Bay Harbor Island, 1400 Surfside, 1500 West Miami, 1600 Florida City, 1700 Biscayne Park, 1800 El Portal, 1900 Golden Beach, 2000 Pinecrest, 2100 Indian Creek, 2200 Medley, 2300 North Bay Village, 2400 Key Biscayne, 2500 Sweetwater, 2600 Virginia Gardens, 2700 Hialeah Gardens, 2800 Aventura, 3000 Uninc. County, 3100 Sunny Isles, 3200 Miami Lakes, 3300 Palmetto Bay, 3400 Miami Gardens, 3500 Doral, 3600 Cutler Bay. -/

/-! ### 2026 -/
/-- "City / UMSA Millage". -/
def Own.city26 (area : Int) : Int := line area
   [71080, 71080, 58060, 58060, 55590, 63018, 68100, 74000, 61000, 0, 89797, 39500, 59604, 78000, 25132, 36136, 37743, 57700, 64304,
    92000, 80500, 75110, 25030, 49833, 38500, 60478, 28708, 35634, 52131, 46782, 17261, 19090, 16514, 21577, 23500, 69363, 15994, 28332]
/-- "Debt Service". -/
def Own.cityDebt26 (area : Int) : Int := line area
   [2536, 2536, 2693, 2693, 0, 0, 0, 0, 1926, 1926, 0, 0, 2316, 1244, 0, 0, 0, 0, 0,
    0, 0, 4790, 0, 0, 0, 21659, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4137, 3600, 0]
/-- "Misc. Millage". -/
def Own.district26 (area : Int) : Int := line area
   [0, 3800, 0, 7364, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
/-- "Fire & Rescue"; blank for areas with their own fire department. -/
def Own.fire26 (area : Int) : Int := line area
   [0, 0, 0, 0, 0, 0, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965,
    23965, 23965, 23965, 23965, 23965, 23965, 23965, 0, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965]
/-- "Library". -/
def Own.library26 (area : Int) : Int := line area
   [2812, 2812, 2812, 2812, 2812, 0, 2812, 0, 0, 0, 2812, 2812, 0, 0, 0, 2812, 0, 2812, 2812,
    2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812]
/-- The three municipal columns, each a line of the bill with its own rounding. -/
def Own.cityTax26 (value area : Int) : Int := Own.levy value (Own.city26 area) + Own.levy value (Own.cityDebt26 area) + Own.levy value (Own.district26 area)
/-- "School Millages": operating, voted operating, debt service. The same in every row. -/
def Own.schoolTax26 (value : Int) : Int := Own.levy value 54990 + Own.levy value 10000 + Own.levy value 1240
/-- "Regional Millages": water management district, Everglades projects, Okeechobee Basin, inland navigation. -/
def Own.regionalTax26 (value : Int) : Int := Own.levy value 948 + Own.levy value 327 + Own.levy value 1026 + Own.levy value 270
/-- "County Wide Millages" and "Children's Trust": county, debt service, fire, library, trust. -/
def Own.countyTax26 (value area : Int) : Int :=
  Own.levy value 45740 + Own.levy value 3937 + Own.levy value (Own.fire26 area) + Own.levy value (Own.library26 area) + Own.levy value 4638
/-- The bill: school levies on the school value, all others on the other value. -/
def Own.bill26 (schoolValue value area : Int) : Int := Own.schoolTax26 schoolValue + Own.cityTax26 value area + Own.regionalTax26 value + Own.countyTax26 value area

/-! ### 2025 -/
/-- "City / UMSA Millage". -/
def Own.city25 (area : Int) : Int := line area
   [71080, 71080, 58560, 58560, 55590, 63018, 68100, 74000, 61000, 0, 89797, 39500, 59604, 78000, 21439, 34583, 38830, 57700, 64304,
    93000, 82000, 78000, 25030, 55000, 38500, 57062, 28846, 35634, 48500, 46782, 17261, 19090, 17000, 21577, 23018, 69363, 17166, 28332]
/-- "Debt Service". -/
def Own.cityDebt25 (area : Int) : Int := line area
   [2536, 2536, 2779, 2779, 0, 0, 0, 0, 2000, 2000, 0, 0, 2446, 1331, 0, 0, 0, 0, 0,
    0, 0, 6000, 0, 0, 0, 11666, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4331, 4810, 0]
/-- "Misc. Millage". -/
def Own.district25 (area : Int) : Int := line area
   [0, 3900, 0, 7305, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
/-- "Fire & Rescue"; blank for areas with their own fire department. -/
def Own.fire25 (area : Int) : Int := line area
   [0, 0, 0, 0, 0, 0, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965,
    23965, 23965, 23965, 23965, 23965, 23965, 23965, 0, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965, 23965]
/-- "Library". -/
def Own.library25 (area : Int) : Int := line area
   [2812, 2812, 2812, 2812, 2812, 0, 2812, 0, 0, 0, 2812, 2812, 0, 0, 0, 2812, 0, 2812, 2812,
    2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812, 2812]
/-- The three municipal columns, each a line of the bill with its own rounding. -/
def Own.cityTax25 (value area : Int) : Int := Own.levy value (Own.city25 area) + Own.levy value (Own.cityDebt25 area) + Own.levy value (Own.district25 area)
/-- "School Millages": operating, voted operating, debt service. The same in every row. -/
def Own.schoolTax25 (value : Int) : Int := Own.levy value 54990 + Own.levy value 10000 + Own.levy value 1340
/-- "Regional Millages": water management district, Everglades projects, Okeechobee Basin, inland navigation. -/
def Own.regionalTax25 (value : Int) : Int := Own.levy value 948 + Own.levy value 327 + Own.levy value 1026 + Own.levy value 270
/-- "County Wide Millages" and "Children's Trust": county, debt service, fire, library, trust. -/
def Own.countyTax25 (value area : Int) : Int :=
  Own.levy value 45740 + Own.levy value 4171 + Own.levy value (Own.fire25 area) + Own.levy value (Own.library25 area) + Own.levy value 4638
/-- The bill: school levies on the school value, all others on the other value. -/
def Own.bill25 (schoolValue value area : Int) : Int := Own.schoolTax25 schoolValue + Own.cityTax25 value area + Own.regionalTax25 value + Own.countyTax25 value area

theorem levy_eq (x r : Int) : levy.run [x, r] = Own.levy x r := by
  show halfUp.run [x * r, 10000000] = _; exact halfUp_eq (by decide)
theorem levy_fixed : Fixes levy Own.levy := fixes fun x _ _ r _ _ => levy_eq x r

/-- Two tables with 38 rows are the same if all rows are. -/
theorem rows {r : Rule} {f : Int → Int} (h : ∀ k ∈ List.range 38, r.run [Int.ofNat k] = f (Int.ofNat k)) (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : r.run [a] = f a := by
  have := h a.toNat (List.mem_range.2 (by omega))
  rwa [show Int.ofNat a.toNat = a by simp; omega] at this

theorem city26_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart26.cityRate.run [a] = Own.city26 a := rows (by decide +kernel) a h1 h2
theorem city26_fixed : Fixes chart26.cityRate Own.city26 := fixes city26_eq
theorem cityDebt26_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart26.cityDebtRate.run [a] = Own.cityDebt26 a := rows (by decide +kernel) a h1 h2
theorem cityDebt26_fixed : Fixes chart26.cityDebtRate Own.cityDebt26 := fixes cityDebt26_eq
theorem district26_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart26.districtRate.run [a] = Own.district26 a := rows (by decide +kernel) a h1 h2
theorem district26_fixed : Fixes chart26.districtRate Own.district26 := fixes district26_eq
theorem fire26_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart26.fireRate.run [a] = Own.fire26 a := rows (by decide +kernel) a h1 h2
theorem fire26_fixed : Fixes chart26.fireRate Own.fire26 := fixes fire26_eq
theorem library26_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart26.libraryRate.run [a] = Own.library26 a := rows (by decide +kernel) a h1 h2
theorem library26_fixed : Fixes chart26.libraryRate Own.library26 := fixes library26_eq
theorem schoolTax26_eq (x : Int) : chart26.schoolTax.run [x] = Own.schoolTax26 x := by
  show levy.run [x, _] + levy.run [x, _] + levy.run [x, _] = _; simp only [levy_eq]; rfl
theorem regionalTax26_eq (x : Int) : chart26.regionalTax.run [x] = Own.regionalTax26 x := by
  show levy.run [x, _] + levy.run [x, _] + levy.run [x, _] + levy.run [x, _] = _; simp only [levy_eq]; rfl
theorem cityTax26_eq (x a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart26.cityTax.run [x, a] = Own.cityTax26 x a := by
  show levy.run [x, chart26.cityRate.run [a]] + levy.run [x, chart26.cityDebtRate.run [a]] + levy.run [x, chart26.districtRate.run [a]] = _
  rw [city26_eq a h1 h2, cityDebt26_eq a h1 h2, district26_eq a h1 h2]; simp only [levy_eq]; rfl
theorem countyTax26_eq (x a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart26.countyTax.run [x, a] = Own.countyTax26 x a := by
  show levy.run [x, chart26.county.value] + levy.run [x, chart26.countyDebt.value] + levy.run [x, chart26.fireRate.run [a]] + levy.run [x, chart26.libraryRate.run [a]] + levy.run [x, chart26.children.value] = _
  rw [fire26_eq a h1 h2, library26_eq a h1 h2]; simp only [levy_eq]; rfl
theorem schoolTax26_fixed : Fixes chart26.schoolTax Own.schoolTax26 := fixes fun x _ _ => schoolTax26_eq x
theorem regionalTax26_fixed : Fixes chart26.regionalTax Own.regionalTax26 := fixes fun x _ _ => regionalTax26_eq x
theorem cityTax26_fixed : Fixes chart26.cityTax Own.cityTax26 := fixes fun x _ _ a h1 h2 => cityTax26_eq x a h1 h2
theorem countyTax26_fixed : Fixes chart26.countyTax Own.countyTax26 := fixes fun x _ _ a h1 h2 => countyTax26_eq x a h1 h2
theorem bill26_fixed : Fixes chart26.bill Own.bill26 := by
  refine fixes fun s _ _ x _ _ a h1 h2 => ?_
  show chart26.schoolTax.run [s] + chart26.cityTax.run [x, a] + chart26.regionalTax.run [x] + chart26.countyTax.run [x, a] = _
  rw [schoolTax26_eq, cityTax26_eq x a h1 h2, regionalTax26_eq, countyTax26_eq x a h1 h2]; rfl

theorem city25_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart25.cityRate.run [a] = Own.city25 a := rows (by decide +kernel) a h1 h2
theorem city25_fixed : Fixes chart25.cityRate Own.city25 := fixes city25_eq
theorem cityDebt25_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart25.cityDebtRate.run [a] = Own.cityDebt25 a := rows (by decide +kernel) a h1 h2
theorem cityDebt25_fixed : Fixes chart25.cityDebtRate Own.cityDebt25 := fixes cityDebt25_eq
theorem district25_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart25.districtRate.run [a] = Own.district25 a := rows (by decide +kernel) a h1 h2
theorem district25_fixed : Fixes chart25.districtRate Own.district25 := fixes district25_eq
theorem fire25_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart25.fireRate.run [a] = Own.fire25 a := rows (by decide +kernel) a h1 h2
theorem fire25_fixed : Fixes chart25.fireRate Own.fire25 := fixes fire25_eq
theorem library25_eq (a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart25.libraryRate.run [a] = Own.library25 a := rows (by decide +kernel) a h1 h2
theorem library25_fixed : Fixes chart25.libraryRate Own.library25 := fixes library25_eq
theorem schoolTax25_eq (x : Int) : chart25.schoolTax.run [x] = Own.schoolTax25 x := by
  show levy.run [x, _] + levy.run [x, _] + levy.run [x, _] = _; simp only [levy_eq]; rfl
theorem regionalTax25_eq (x : Int) : chart25.regionalTax.run [x] = Own.regionalTax25 x := by
  show levy.run [x, _] + levy.run [x, _] + levy.run [x, _] + levy.run [x, _] = _; simp only [levy_eq]; rfl
theorem cityTax25_eq (x a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart25.cityTax.run [x, a] = Own.cityTax25 x a := by
  show levy.run [x, chart25.cityRate.run [a]] + levy.run [x, chart25.cityDebtRate.run [a]] + levy.run [x, chart25.districtRate.run [a]] = _
  rw [city25_eq a h1 h2, cityDebt25_eq a h1 h2, district25_eq a h1 h2]; simp only [levy_eq]; rfl
theorem countyTax25_eq (x a : Int) (h1 : 0 ≤ a) (h2 : a ≤ 37) : chart25.countyTax.run [x, a] = Own.countyTax25 x a := by
  show levy.run [x, chart25.county.value] + levy.run [x, chart25.countyDebt.value] + levy.run [x, chart25.fireRate.run [a]] + levy.run [x, chart25.libraryRate.run [a]] + levy.run [x, chart25.children.value] = _
  rw [fire25_eq a h1 h2, library25_eq a h1 h2]; simp only [levy_eq]; rfl
theorem schoolTax25_fixed : Fixes chart25.schoolTax Own.schoolTax25 := fixes fun x _ _ => schoolTax25_eq x
theorem regionalTax25_fixed : Fixes chart25.regionalTax Own.regionalTax25 := fixes fun x _ _ => regionalTax25_eq x
theorem cityTax25_fixed : Fixes chart25.cityTax Own.cityTax25 := fixes fun x _ _ a h1 h2 => cityTax25_eq x a h1 h2
theorem countyTax25_fixed : Fixes chart25.countyTax Own.countyTax25 := fixes fun x _ _ a h1 h2 => countyTax25_eq x a h1 h2
theorem bill25_fixed : Fixes chart25.bill Own.bill25 := by
  refine fixes fun s _ _ x _ _ a h1 h2 => ?_
  show chart25.schoolTax.run [s] + chart25.cityTax.run [x, a] + chart25.regionalTax.run [x] + chart25.countyTax.run [x, a] = _
  rw [schoolTax25_eq, cityTax25_eq x a h1 h2, regionalTax25_eq, countyTax25_eq x a h1 h2]; rfl

end Agreement.MiamiDadeProperty
