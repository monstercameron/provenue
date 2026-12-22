import Agreement.Basic
import TaxKernel.Federal.Penalties
/-! Federal penalties, estimated tax and interest rates: our own restatement of IRC 6621, 6651, 6654, 6655, 6698, 6699, 6721 and 6722, in plain numbers for 2026. -/
namespace Agreement.FederalPenalties
open TaxKernel TaxKernel.Federal Spec

/-- IRC 6651(a)(1): "5 percent of the amount of such tax" for each month or fraction of a month, "not exceeding 25 percent in the aggregate".
(c)(1): for a month in which the 0.5 percent of (a)(2) also runs, on the tax shown on the return, the 5 percent are reduced by it. After five months nothing is added any more.
(a), last sentence: an income tax return more than 60 days late costs not "less than the lesser of $535 or 100 percent of the amount" due. -/
def Own.lateReturn (unpaidTax unpaidShown monthsLate monthsUnpaid over60Days : Int) : Int :=
  let monthsCharged := upTo monthsLate 5
  let monthsBoth := upTo monthsCharged monthsUnpaid
  let tenthsOfPercent := 50 * (unpaidTax * monthsCharged) - 5 * (upTo unpaidShown unpaidTax * monthsBoth)
  let penalty := roundHalfUp tenthsOfPercent 1000
  if Yes over60Days then atLeast penalty (upTo unpaidTax 53500) else penalty

/-- IRC 6651(a)(2): "0.5 percent" a month, (d)(1): "1 percent" after a levy notice, (h): 0.25 percent under an installment agreement; "not exceeding 25 percent in the aggregate".
(c)(2): if the tax that should have been shown is less than the tax shown, on "such lower amount". -/
def Own.latePayment (unpaid monthsNormal monthsAfterLevyNotice monthsInstallmentPlan overstated : Int) : Int :=
  let quarterPercents := 2 * monthsNormal + 4 * monthsAfterLevyNotice + monthsInstallmentPlan
  roundHalfUp (excess unpaid overstated * upTo quarterPercents 100) 400

/-- A quarter of a year's amount, to the cent. IRC 6655(d)(1)(A), 6654(d)(1)(A): "25 percent of the required annual payment". -/
def Own.quarter (annual : Int) : Int := roundHalfUp annual 4

/-- IRC 6655(d)(1)(B): the required annual payment is the lesser of this year's tax and the tax of last year's return; the second does not count if last year was not a year of 12
months or its return showed no tax. (d)(2): a large corporation, one that "had taxable income of $1,000,000 or more for any taxable year during the testing period", uses only this
year's tax, except in the first installment, and the reduction of the first "shall be recaptured by increasing the amount of the next required installment".
(f): nothing if the tax "is less than $500". -/
def Own.corporateInstallment (currentTax priorTax priorYearUsable largestIncome installment : Int) : Int :=
  if currentTax < 50000 then 0 else
  let lesser := if Yes priorYearUsable ∧ priorTax > 0 then upTo currentTax priorTax else currentTax
  let large := largestIncome ≥ 100000000
  if ¬ large then Own.quarter lesser
  else if installment = 1 then Own.quarter lesser
  else if installment = 2 then Own.quarter currentTax + (Own.quarter currentTax - Own.quarter lesser)
  else Own.quarter currentTax

/-- IRC 6654(d)(1)(B): the lesser of (i) "90 percent of the tax shown on the return for the taxable year" and (ii) "100 percent of the tax shown on the return ... for the preceding
taxable year", if that was a full year with a return. (C): 110 percent if last year's adjusted gross income "exceeds $150,000", or $75,000 for a separate return (status 3).
(e)(1): nothing if the tax, "reduced by the credit allowable under section 31, is less than $1,000". (e)(2): nothing if there was no tax for a preceding taxable year of 12 months and the individual was a citizen or
resident throughout it. -/
def Own.ownerAnnual (currentTax priorTax priorIncome withheld status priorYearUsable noPriorTax : Int) : Int :=
  if Yes noPriorTax then 0 else
  if currentTax - withheld < 100000 then 0 else
  let clause1 := roundHalfUp (90 * currentTax) 100
  if ¬ Yes priorYearUsable then clause1 else
  let highIncome := priorIncome > (if status = 3 then 7500000 else 15000000)
  let clause2 := if highIncome then roundHalfUp (110 * priorTax) 100 else priorTax
  upTo clause1 clause2
def Own.ownerInstallment (currentTax priorTax priorIncome withheld status priorYearUsable noPriorTax : Int) : Int :=
  Own.quarter (Own.ownerAnnual currentTax priorTax priorIncome withheld status priorYearUsable noPriorTax)

/-- IRC 6621(a), (c): the federal short-term rate plus "3 percentage points (2 percentage points in the case of a corporation)" for overpayments, "0.5 percentage point" for the part of
a corporation's overpayment above $10,000, 3 points for underpayments and 5 for large corporate underpayments. The short-term rates behind Rev. Rul. 2025-22, 2026-5, 2026-10,
2026-15 and 2026-25, which publish underpayment rates of 7, 6, 7, 7 and 8 percent, are 4, 3, 4, 4 and 5 percent. -/
def Own.irsRate (quarter kind : Int) : Int :=
  1000 * line quarter [4, 3, 4, 4, 5] + line kind [3000, 5000, 3000, 2000, 500]

/-- IRC 6654(a), (b), 6655(a), (b): the underpayment rate of each quarter on the shortfall, by days of a 365-day year, simple interest (6622(b)): 6, 7, 7 and 8 percent.
Days stop at the 15th day of the fourth month after the year, April 15; for an S corporation (payer 2) of the third month, March 15, 6655(g)(4)(E); for an exempt organization (payer 3) of
the fifth, May 15, 6655(g)(3). From April 1 the new quarter's rate; for persons (payer 0) the January rate goes on for 15 days, 6621(b)(2)(B). Rate in 1/1000 percent. -/
def Own.estimatedAddition (shortfall payer daysAprToJun daysJulToSep daysOctToDec daysJanToMar daysFromApril rateFromApril : Int) : Int :=
  let winter := if payer = 2 then upTo daysJanToMar (31 + 28 + 15) else daysJanToMar
  let spring := upTo daysFromApril (line payer [15, 15, 0, 30 + 15])
  let rate := if payer = 0 then 8000 else rateFromApril
  roundHalfUp (shortfall * (6000 * daysAprToJun + 7000 * daysJulToSep + 7000 * daysOctToDec + 8000 * winter + spring * rate)) (365 * 100000)

/-- IRC 6698, 6699, Rev. Proc. 2025-32 secs. 4.55 and 4.56: $260 for each owner and month "(but not to exceed 12 months)", for partnerships and for S corporations. -/
def Own.passThroughLate (owners monthsLate _business : Int) : Int := 26000 * (owners * upTo monthsLate 12)

/-- IRC 6721, 6722, Rev. Proc. 2025-32 secs. 4.57 and 4.58: $340 a return; $130 if corrected by August 1, together at most $2,095,500 (small business $698,500); $60 if corrected
within 30 days, together at most $698,500 (small business $244,500); for all at most $4,191,500 (small business $1,397,000). -/
def Own.informationReturnsCounted (notFixed fixedByAugust fixedIn30Days smallBusiness : Int) : Int :=
  let small := decide (Yes smallBusiness)
  let within30 := upTo (6000 * fixedIn30Days) (bif small then 24450000 else 69850000)
  let byAugust := upTo (13000 * fixedByAugust) (bif small then 69850000 else 209550000)
  upTo (34000 * notFixed + byAugust + within30) (bif small then 139700000 else 419150000)

/-- IRC 6721(c), 6722(c): returns that were filed on time with an error and corrected by August 1 are treated "as if" they had been right, but not more of them than "the greater of" 10 or
"one-half of 1 percent of the total number of information returns". 26 CFR 301.6721-1(d)(2): if there are more, the exception applies to the returns "that will afford the filer the greatest reduction in
penalty". So the cost is figured twice, once with the returns corrected by August 1 taken first and once with those corrected within 30 days, and the lower one counts. -/
def Own.informationReturns (notFixed fixedByAugust fixedIn30Days smallBusiness contentByAugust contentIn30Days allReturns : Int) : Int :=
  let free := atLeast (cutOff (5 * allReturns) 1000) 10
  let errorsAugust := upTo contentByAugust fixedByAugust
  let errorsEarly := upTo contentIn30Days fixedIn30Days
  let augustFirst := upTo errorsAugust free
  let earlyFirst := upTo errorsEarly free
  let cost (freeAugust freeEarly : Int) := Own.informationReturnsCounted notFixed (excess fixedByAugust freeAugust) (excess fixedIn30Days freeEarly) smallBusiness
  upTo (cost augustFirst (upTo errorsEarly (excess free augustFirst))) (cost (upTo errorsAugust (excess free earlyFirst)) earlyFirst)

/-- IRC 6721(e)(2)(A), Rev. Proc. 2025-32 sec. 4.57(3): "Greater of (i) $690, or (ii) 10% of aggregate amount of items required to be reported correctly". -/
def Own.intentional (amountNotReported : Int) : Int := atLeast (roundHalfUp amountNotReported 10) 69000

theorem lateReturn_fixed : Fixes lateReturn Own.lateReturn := fixes fun x hx _ s hs _ m hm _ u _ _ f _ _ => by
  show lateReturn.run [x, s, m, u, f] = _
  have hx : (0 : Int) ≤ x := hx
  have hm : (0 : Int) ≤ m := hm
  have less : upTo s x * upTo (upTo m 5) u ≤ x * upTo m 5 := by
    have h5 : 0 ≤ upTo m 5 := by unfold upTo; omega
    by_cases h : 0 ≤ upTo s x
    · exact Int.le_trans (Int.mul_le_mul_of_nonneg_left (by unfold upTo; omega) h) (Int.mul_le_mul_of_nonneg_right (by unfold upTo; omega) h5)
    · exfalso; have hs : (0 : Int) ≤ s := hs; unfold upTo at h; omega
  have pos : 0 ≤ x * upTo m 5 := Int.mul_nonneg hx (by unfold upTo; omega)
  have a : min (m * 5000) 25000 = 5000 * upTo m 5 := by unfold upTo; omega
  have b : min (min m u) 5 * 500 = 500 * upTo (upTo m 5) u := by unfold upTo; omega
  have c : min s x = upTo s x := by unfold upTo; omega
  rw [lateReturn_eval, halfUp_eq (by decide)]
  unfold lateReturnScaled Own.lateReturn; dsimp only
  rw [a, b, c, show x * (5000 * upTo m 5) = 5000 * (x * upTo m 5) by grind, show upTo s x * (500 * upTo (upTo m 5) u) = 500 * (upTo s x * upTo (upTo m 5) u) by grind]
  generalize x * upTo m 5 = A at *
  generalize upTo s x * upTo (upTo m 5) u = B at *
  clear a b c; rw [show max 0 (5000 * A - 500 * B) = 5000 * A - 500 * B by omega]; unfold roundHalfUp atLeast upTo Yes; omega
theorem latePayment_fixed : Fixes latePayment Own.latePayment := by
  inputs x a b c o; rounding
  refine round_scale (by decide) (by decide) ?_
  rw [show min (a * 500 + b * 1000 + c * 250) 25000 = 250 * upTo (2 * a + 4 * b + c) 100 by unfold upTo; omega, excess_eq]; grind
theorem corpInstallment_fixed : Fixes corpInstallment Own.corporateInstallment := by inputs c p u i n; law [Own.corporateInstallment, Own.quarter]
theorem ownerAnnual_fixed : Fixes ownerAnnual Own.ownerAnnual := by inputs c p i w s y z; law [Own.ownerAnnual]
theorem ownerInstallment_fixed : Fixes ownerInstallment Own.ownerInstallment := by
  inputs c p i w s y z keeping ownerAnnual
  known ownerAnnual_fixed; law [Own.ownerInstallment, Own.quarter]
theorem irsRate_fixed : Fixes irsRate Own.irsRate := by inputs q k; law [Own.irsRate]
theorem estAddition_fixed : Fixes estAddition Own.estimatedAddition := by
  inputs x k a b c d e r
  each_choice k <;> plain [Own.estimatedAddition] <;> refine round_scale (by decide) (by decide) ?_ <;> grind
theorem passThroughLate_fixed : Fixes passThroughLate Own.passThroughLate := by
  inputs o m b
  rw [Own.passThroughLate, show upTo m 12 = min m 12 by unfold upTo; omega]; split <;> grind
theorem infoCounted_fixed : Fixes infoCounted Own.informationReturnsCounted := by
  inputs a b c s; each_choice s <;> law [Own.informationReturnsCounted]
theorem infoReturns_fixed : Fixes infoReturns Own.informationReturns := by
  inputs a b c s x y n keeping infoCounted
  known infoCounted_fixed
  rw [show max 10 (n * 500 / 100000) = atLeast (cutOff (5 * n) 1000) 10 by unfold atLeast cutOff; omega]
  simp only [Own.informationReturns, upTo_eq, excess_eq]
theorem infoIntentional_fixed : Fixes infoIntentional.rule Own.intentional := by inputs x; law [Own.intentional]

end Agreement.FederalPenalties
