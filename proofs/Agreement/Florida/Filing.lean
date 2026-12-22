import Agreement.Florida.Employment
import TaxKernel.Florida.Filing
/-! Florida interest, penalties, estimated tax and property tax payment: our own restatement of the statutes and rules, in plain numbers for 2026. -/
namespace Agreement.FloridaFiling
open TaxKernel TaxKernel.Florida Spec

/-! ## Interest, collection, corporate income tax -/

/-- Rule 12-3.0015(3): the yearly rate divided by the days of the year, to nine decimal places. Rate in 1/1000 percent, result in billionths. -/
def Own.dailyFactor (annualRate daysInYear : Int) : Int := roundHalfUp (10000 * annualRate) daysInYear
/-- s. 213.235; TIP 26ADM-06 prints the daily factors: 12 percent in 2025, 0.000328767; 11 percent from January 2026 to June 2027, 0.000301370. -/
def Own.interest (tax days period taxKind : Int) : Int :=
  let factor := days * line period [328767, 301370, 301370, 301370]
  -- Section 443.141(1)(a) limits reemployment to 1% in one month.
  roundHalfUp (tax * (if taxKind = 1 then upTo factor 10000000 else factor)) 1000000000
/-- s. 213.24(3)(c): "10 percent of the total amount of tax, penalty, and interest which remains unpaid ... or $10 ..., whichever is greater". -/
def Own.collectionFee (unpaid : Int) : Int := atLeast (roundHalfUp unpaid 10) 1000
/-- s. 220.24(1): only if the tax is expected "to be more than $2,500". s. 220.33(1) to (4): four equal installments if this is first so in the first three months, three before the sixth
month, two before the ninth, else one. "Equal" is met to the cent: the installments up to number k add up to k parts of the estimate, rounded. -/
def Own.installment (estimate number firstExpected : Int) : Int :=
  let parts := line firstExpected [4, 3, 2, 1]
  if estimate ≤ 250000 ∨ number > parts then 0
  else roundHalfUp (estimate * number) parts - roundHalfUp (estimate * (number - 1)) parts
/-- s. 220.34(2)(b)1.: the installment due "if the estimated tax were equal to 90 percent of the tax shown on the return", less what was paid by its date. s. 220.33(1) to (4): four, three or two
equal installments or one, by the month in which the tax could first be expected to be more than $2,500. -/
def Own.underpayment (finalTax paid firstExpected : Int) : Int := excess (roundHalfUp (90 * finalTax) (line firstExpected [4, 3, 2, 1] * 100)) paid
/-- s. 220.34(2)(a): a penalty "at the rate of 12 percent per year"; days of a 365-day year in 2025–2027. -/
def Own.estimatePenalty (underpayment days : Int) : Int := roundHalfUp (12 * (underpayment * days)) (365 * 100)
/-- Rule 12C-1.034(9)(i) applies s. 220.807. Rule 12C-1.343(5) and TIP 26ADM-06 give the daily factor to nine places. -/
def Own.estimateInterest (underpayment days period : Int) : Int :=
  roundHalfUp (underpayment * days * line period [328767, 301370, 301370, 301370]) 1000000000
/-- s. 220.801(1): 10 percent for the first month and "an additional 10 percent for each additional month or fraction thereof ... not exceeding 50 percent". -/
def Own.corporateLateTax (tax months : Int) : Int := roundHalfUp (tax * upTo (10 * months) 50) 100
/-- s. 220.801(2): if no tax is due, "$50 for each month or portion thereof ... not to exceed $300". -/
def Own.corporateLate (tax months : Int) : Int := if tax = 0 then upTo (5000 * months) 30000 else Own.corporateLateTax tax months
/-- s. 443.141(1)(b)1.: "$25 for each 30 days or fraction thereof". -/
def Own.reemploymentLate (days : Int) : Int := 2500 * roundUp days 30
/-- s. 443.1216(1)(a)2.: a leasing company pays at its own rate, or with the client method at the client's rate. -/
def Own.leased (wages ytdWages ownRate clientRate method : Int) : Int := FloridaEmployment.Own.reemployment wages ytdWages (if method = 0 then ownRate else clientRate)
/-- s. 201.17(2)(b): 10 percent for each 30 days or fraction, not more than 50 percent "in the aggregate", and a $10 minimum only "for failure to timely file a tax return required". -/
def Own.stampLate (tax days lateReturn : Int) : Int := if days = 0 then 0 else atLeast (roundHalfUp (tax * upTo (10 * roundUp days 30) 50) 100) (if lateReturn = 1 then 1000 else 0)
/-- s. 203.01(2)(a): 10 percent for each 30 days or fraction, not "less than $10 or exceed a total of 50 percent in the aggregate". -/
def Own.grossLate (tax days : Int) : Int := if days = 0 then 0 else atLeast (roundHalfUp (tax * upTo (10 * roundUp days 30) 50) 100) 1000

/-! ## Property tax -/

/-- s. 192.001(6), (10): a millage is a rate for each $1,000 of taxable value. Millage in 1/10,000. -/
def Own.levy (taxableValue millage : Int) : Int := roundHalfUp (taxableValue * millage) (1000 * 10000)
/-- ss. 193.1554(3), 193.1555(3): a yearly change "may not exceed 10 percent of the assessed value ... for the prior year"; art. VII, s. 4, as amended, from January 1, 2027: 5 percent. (4): lowered to just value if above it. (5): "at just value" in the year after a change of ownership or, s. 193.1555(5)(a), an improvement that adds
at least 25 percent. (6)(a), (7): additions, improvements and the gain from splitting or joining parcels count at just value, on top of the limit. -/
def Own.nonHomestead (justValue priorAssessed roll added reset : Int) : Int :=
  if Yes reset then justValue
  else upTo justValue (priorAssessed + roundHalfUp (priorAssessed * if roll = 0 then 10 else 5) 100 + added)
/-- s. 196.183(1): the levy on the assessed value over $25,000. (5): the exemption "does not apply in any year a taxpayer fails to timely file a return that is not waived". -/
def Own.tangibleTax (assessed millage filedOrWaived : Int) : Int := Own.levy (if Yes filedOrWaived then excess assessed 2500000 else assessed) millage
/-- s. 193.072(1)(a): "25 percent of the total tax levied". -/
def Own.noReturn (tax : Int) : Int := roundHalfUp tax 4
/-- s. 193.072(1)(b): 5 percent for each month or portion of it, "not to exceed 25 percent of the total tax". -/
def Own.tangibleLate (tax months : Int) : Int := roundHalfUp (tax * upTo (5 * months) 25) 100
/-- s. 193.072(1)(c): "15 percent of the tax attributable to the omitted property". -/
def Own.omitted (tax : Int) : Int := roundHalfUp (15 * tax) 100
/-- s. 197.162(1): 4 percent "in the month of November or at any time within 30 days after the sending of the original tax notice", then December 3, January 2, February 1, March 0. Days are counted
from November 1. The day of sending is the first of the thirty: Rule 12D-13.002(4)(c) lets the discount for a notice of November 6 run through December 5. (4): a period that ends on a Saturday, Sunday or holiday "extends to the next working day": a payment then counts as made on the last day of
the period, `daysClosed` days before. Result in 1/1000 percent. -/
def Own.discountRate (noticeDay payDay daysClosed : Int) : Int :=
  let day := payDay - daysClosed
  if day ≤ 30 ∨ day < noticeDay + 30 then 4000
  else if day ≤ 30 + 31 then 3000
  else if day ≤ 30 + 31 + 31 then 2000
  else if day ≤ 30 + 31 + 31 + 28 then 1000 else 0
def Own.discounted (tax noticeDay payDay daysClosed : Int) : Int := tax - percentOf tax (Own.discountRate noticeDay payDay daysClosed)
/-- s. 197.222(1): (a), (b) one quarter of the estimated tax, last year's, less 6 and 4.5 percent; (c), (d) one quarter "plus one-half of any adjustment" to the actual tax, less 3 percent and
less nothing. Not below zero. (2): after a missed payment the next one also includes "any installment amount due but unpaid", "without allowance for any discount". -/
def Own.installmentPlan (priorTax actualTax number arrears : Int) : Int :=
  arrears + if number = 1 then roundHalfUp (priorTax * 940) (4 * 1000)
  else if number = 2 then roundHalfUp (priorTax * 955) (4 * 1000)
  else
    let quarterPlusHalf := excess (priorTax + 2 * (actualTax - priorTax)) 0       -- times four
    if number = 3 then roundHalfUp (quarterPlusHalf * 970) (4 * 1000) else roundHalfUp quarterPlusHalf 4
/-- s. 197.172(1), (3): "18 percent per year", (4): by calendar months; for real property not less than "3 percent" before a certificate is sold. -/
def Own.delinquency (tax months kind : Int) : Int :=
  let interest := roundHalfUp (18 * (tax * months)) (12 * 100)
  if months = 0 then 0 else if kind = 0 then atLeast interest (roundHalfUp (3 * tax) 100) else interest
/-- Annual report: s. 605.0213(5) limited liability company $50, s. 607.0122(17) corporation $61.25, s. 620.1109(7) limited partnership $411.25, each and the supplemental fee of $88.75
(s. 607.193(1)) and after May 1 a late charge of $400 ((2)(b)); s. 617.0122(17) nonprofit corporation $61.25 only. ss. 605.0213, 607.0122,
620.1109: a mailed check "shall be deemed to have been received ... as of the postmark date", so an answer of 2 (late, but postmarked in time) costs nothing more. -/
def Own.annualReport (entity late : Int) : Int :=
  line entity [5000, 6125, 41125, 6125] + if entity = 3 then 0 else 8875 + if Yes late then 40000 else 0

/-! ## Proofs -/

theorem interestFactor_fixed : Fixes interestFactor Own.dailyFactor := by
  inputs r d
  obtain rfl | rfl : d = 365 ∨ d = 366 := by omega
  all_goals law [Own.dailyFactor]
theorem interest_fixed : Fixes interest Own.interest := by
  inputs x d p k; each_choice p <;> plain [Own.interest] <;> rfl
theorem collectionFee_fixed : Fixes collectionFee.rule Own.collectionFee := by inputs x; law [Own.collectionFee]
theorem installment_fixed : Fixes installment Own.installment := by
  inputs e n f; each_choice f <;> each_choice n <;> law [Own.installment]
theorem underpayment_fixed : Fixes underpayment Own.underpayment := by
  inputs x p f; each_choice f <;> law [Own.underpayment]
theorem estimatePenalty_fixed : Fixes estimatePenalty Own.estimatePenalty := by inputs x d; fraction [Own.estimatePenalty]
theorem estimateInterest_fixed : Fixes estimateInterest Own.estimateInterest := by
  inputs x d b
  change estimateInterest.run [x, d, b] = Own.estimateInterest x d b
  rw [estimated_interest_eval, halfUp_eq (by decide)]
  each_choice b <;> rfl
theorem late_eq (t p q : Int) (h : p = 1000 * q) : roundHalfUp (t * p) 100000 = roundHalfUp (t * q) 100 :=
  round_scale (by decide) (by decide) (by subst h; grind)
theorem corpLateTax_fixed : Fixes corpLateTax.rule Own.corporateLateTax := by inputs t m; plain [Own.corporateLateTax]; exact late_eq t _ _ (by omega)
theorem corpLate_fixed : Fixes corpLate Own.corporateLate := by
  inputs t m keeping corpLateTax.rule
  known corpLateTax_fixed
  unfold Own.corporateLate; split <;> law
theorem rtLate_fixed : Fixes rtLate Own.reemploymentLate := by inputs d; law [Own.reemploymentLate]
theorem leased_fixed : Fixes leased Own.leased := by
  inputs w y a b m keeping reemployment
  each_choice m <;> settle <;> known FloridaEmployment.reemployment_fixed <;> rfl
theorem stampLate_fixed : Fixes stampPenalty Own.stampLate := by
  inputs t d f; plain [Own.stampLate]
  simp only [show max 1 30 = (30 : Int) from rfl, late_eq t (min (roundUp d 30 * 10000) 50000) (min (10 * roundUp d 30) 50) (by omega)]
  split <;> omega
theorem grossLate_fixed : Fixes grossLate.rule Own.grossLate := by
  inputs t d; plain [Own.grossLate]
  simp only [show max 1 30 = (30 : Int) from rfl, late_eq t (min (roundUp d 30 * 10000) 50000) (min (10 * roundUp d 30) 50) (by omega)]
  split <;> omega

theorem levy_fixed : Fixes levy Own.levy := by inputs v m; rounding; rfl
theorem nonHomestead_fixed : Fixes nonHomestead Own.nonHomestead := by
  inputs j p r a s; each_choice r <;> each_choice s <;> law [Own.nonHomestead]
theorem tppTax_fixed : Fixes tppTax Own.tangibleTax := by
  inputs a m e; each_choice e <;> plain [Own.tangibleTax, Own.levy] <;> rfl
theorem tppNoReturn_fixed : Fixes tppNoReturn.rule Own.noReturn := by inputs t; law [Own.noReturn]
theorem tppLate_fixed : Fixes tppLate.rule Own.tangibleLate := by inputs t m; plain [Own.tangibleLate]; exact late_eq t _ _ (by omega)
theorem tppOmitted_fixed : Fixes tppOmitted.rule Own.omitted := by inputs t; law [Own.omitted]
theorem discountRate_fixed : Fixes discountRate Own.discountRate := by inputs n p c; law [Own.discountRate]
theorem discounted_fixed : Fixes discounted Own.discounted := by
  inputs t n p c keeping discountRate; known discountRate_fixed; rounding; rfl
theorem plan_fixed : Fixes plan Own.installmentPlan := by inputs a b n r; each_choice n <;> law [Own.installmentPlan]
theorem delinquency_fixed : Fixes delinquency Own.delinquency := by
  inputs t m k
  plain [Own.delinquency]
  rw [round_scale (n := t * m * 18000) (n' := 18 * (t * m)) (d' := 12 * 100) (by decide) (by decide) (by grind)]
  each_choice k <;> law
theorem annualReport_fixed : Fixes annualReport Own.annualReport := by inputs e l; each_choice e <;> each_choice l <;> decide

end Agreement.FloridaFiling
