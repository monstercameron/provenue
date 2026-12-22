import Agreement.Basic
import TaxKernel.Federal.Alcohol
/-! Federal alcohol and tobacco taxes: our own restatement of IRC 5001, 5041, 5051, 5701 and 5731, in plain numbers. Quantities come in hundredths of a gallon, barrel or pound.
Money inside a schedule is in 1/10,000 cent for each hundredth, that is, in millionths of a dollar for each unit. -/
namespace Agreement.FederalAlcohol
open TaxKernel TaxKernel.Federal Spec

/-- IRC 5001(c)(1): "$2.70 per proof gallon on the first 100,000 proof gallons", "$13.34 per proof gallon on the first 22,130,000" after these; (a)(1): "$13.50 on each proof gallon".
An importer pays $13.50 at entry. -/
def Own.spirits (proofGallons rates : Int) : Int :=
  let cents := if rates = 0 then brackets proofGallons [(0, 270), (100000 * 100, 1334), (22230000 * 100, 1350)] else 1350 * proofGallons
  roundHalfUp cents 100

/-- IRC 5041(d): the gallons are counted in tenths, "5/100 gallon or more" counting as a tenth. -/
def Own.tenths (gallons : Int) : Int := roundHalfUp gallons 10
/-- IRC 5041(b)(1) to (6): $1.07, $1.57, $3.15, $3.40, $3.30 per wine gallon and 22.6 cents for hard cider. -/
def Own.wine (gallons class_ : Int) : Int := roundHalfUp (Own.tenths gallons * line class_ [1070, 1570, 3150, 3400, 3300, 226]) 100
/-- IRC 5041(c)(1): "$1 per wine gallon on the first 30,000 wine gallons", "90 cents ... on the first 100,000" after these, "53.5 cents ... on the first 620,000" after these; for hard
cider 6.2, 5.6 and 3.3 cents. Nothing above 750,000 gallons. -/
def Own.wineCredit (gallons kind : Int) : Int :=
  let schedule := if kind = 0 then [(0, 1000), (30000 * 10, 900), (130000 * 10, 535), (750000 * 10, 0)] else [(0, 62), (30000 * 10, 56), (130000 * 10, 33), (750000 * 10, 0)]
  roundHalfUp (brackets (Own.tenths gallons) schedule) 100
/-- The tax less the credit of the same gallons; class 5 is hard cider. -/
def Own.wineAfter (gallons class_ : Int) : Int := Own.wine gallons class_ - Own.wineCredit gallons (if class_ = 5 then 1 else 0)

/-- IRC 5051(a)(1)(A): "$16 on the first 6,000,000 barrels of beer" removed by the brewer, "$18 on any barrels ... to which clause (i) does not apply"; (a)(2)(A): a brewer of not more
than 2,000,000 barrels (kind 0) pays "$3.50 on the first 60,000 barrels". An importer (kind 2) pays $18 at entry. -/
def Own.beer (barrels brewer : Int) : Int :=
  let schedule := if brewer = 0 then [(0, 350), (60000 * 100, 1600), (6000000 * 100, 1800)] else if brewer = 1 then [(0, 1600), (6000000 * 100, 1800)] else [(0, 1800)]
  roundHalfUp (brackets barrels schedule) 100

/-- IRC 5701(a)(1), (b): small cigars $50.33, small cigarettes $50.33, large cigarettes $105.69 per thousand. -/
def Own.sticks (sticks kind : Int) : Int := roundHalfUp (sticks * line kind [5033, 5033, 10569]) 1000
/-- IRC 5701(a)(2): "52.75 percent of the price for which sold but not more than 40.26 cents per cigar". In 1/10,000 of a cent for 1,000 cigars. -/
def Own.largeCigars (cigars pricePerThousand : Int) : Int :=
  roundHalfUp (cigars * upTo (5275 * pricePerThousand) (4026 * 100 * 1000)) (1000 * 10000)
/-- IRC 5701(c), (d): "3.15 cents for each 50 papers or fractional part thereof", "6.30 cents for each 50 tubes or fractional part thereof". -/
def Own.papers (pieces kind : Int) : Int := roundHalfUp (roundUp pieces 50 * line kind [315, 630]) 100
/-- IRC 5701(e), (f), (g), 27 CFR 40.25a: snuff $1.51, chewing tobacco 50.33 cents, pipe tobacco $2.8311, roll-your-own $24.78 per pound. -/
def Own.tobaccoWeight (pounds kind : Int) : Int := roundHalfUp (pounds * line kind [15100, 5033, 28311, 247800]) 10000
/-- IRC 5731(a), (b): "$1,000 per year in respect of each premises", "$500" for a small one; 4901(b): in the first year in proportion to the months left through June. -/
def Own.tobaccoYear (premises months size : Int) : Int := roundHalfUp (premises * months * line size [100000, 50000]) 12

theorem spirits_fixed : Fixes spirits Own.spirits := by inputs g r; law [Own.spirits]
theorem wine_fixed : Fixes wine Own.wine := by inputs g c; each_choice c <;> law [Own.wine, Own.tenths]
theorem wineCredit_fixed : Fixes wineCredit Own.wineCredit := by inputs g k; each_choice k <;> law [Own.wineCredit, Own.tenths]
theorem wineAfter_fixed : Fixes wineAfter Own.wineAfter := by
  inputs g c keeping wine wineCredit
  known wine_fixed wineCredit_fixed; rfl
theorem beer_fixed : Fixes beer Own.beer := by inputs b k; each_choice k <;> law [Own.beer]
theorem sticks_fixed : Fixes sticks Own.sticks := by inputs n k; each_choice k <;> law [Own.sticks]
theorem cigars_fixed : Fixes cigars Own.largeCigars := by
  inputs n p; rounding; refine round_scale (by decide) (by decide) ?_
  rw [show min (p * 52750) (402600 * (1000 * 100000 / 10000)) = 10 * upTo (5275 * p) (4026 * 100 * 1000) by unfold upTo; omega]; grind
theorem papers_fixed : Fixes papers Own.papers := by inputs n k; each_choice k <;> law [Own.papers]
theorem tobaccoWeight_fixed : Fixes tobaccoWeight.rule Own.tobaccoWeight := by inputs p k; each_choice k <;> law [Own.tobaccoWeight]
theorem tobaccoYear_fixed : Fixes tobaccoYear Own.tobaccoYear := by
  inputs p m s; each_choice s <;> fraction [Own.tobaccoYear]

end Agreement.FederalAlcohol
