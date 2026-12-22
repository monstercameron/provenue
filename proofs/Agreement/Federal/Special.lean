import Agreement.Federal.Income
import Agreement.Federal.Payroll
import TaxKernel.Federal.Special
/-! Federal penalties, excise taxes on plans and exempt organizations, special employers, customs fees and employer credits: our own restatement in plain numbers for 2026.
Yes is 1, no is 0. -/
namespace Agreement.FederalSpecial
open TaxKernel TaxKernel.Federal Spec

/-! ## Penalties -/

/-- IRC 6672(a): "a penalty equal to the total amount of the tax ... not collected, or not accounted for and paid over", for a person "required to collect" who "willfully fails". -/
def Own.trustFund (incomeTax employeeShare paidOver responsible : Int) : Int := if Yes responsible then excess (incomeTax + employeeShare) paidOver else 0
/-- IRC 6662(a) 20 percent; (h) gross valuation misstatement, (i) nondisclosed noneconomic transaction, (j) undisclosed foreign asset 40 percent; (l) 50 percent; 6663(a) fraud 75. -/
def Own.accuracy (underpayment cause : Int) : Int := roundHalfUp (underpayment * line cause [20, 40, 40, 40, 50, 75]) 100
/-- IRC 6662(d)(1)(A): substantial if it exceeds "the greater of" 10 percent of the correct tax or $5,000. (C): 5 percent for a taxpayer who claims the 199A deduction.
(B) for a corporation: if it exceeds "the lesser of" 10 percent of the correct tax (or, if greater, $10,000) or $10,000,000. -/
def Own.substantial (understatement correctTax taxpayer : Int) : Int :=
  let exceeds (percent least : Int) : Bool := 100 * understatement > percent * correctTax ∧ understatement > least
  if taxpayer = 2 then if exceeds 10 1000000 ∨ understatement > 1000000000 then 1 else 0
  else if taxpayer = 1 then if exceeds 5 500000 then 1 else 0
  else if exceeds 10 500000 then 1 else 0
/-- IRC 6657: "2 percent of the amount of such instrument"; if it "is less than $1,250", $25 or the amount, "whichever is the lesser". -/
def Own.badCheck (payment : Int) : Int := if payment < 125000 then upTo payment 2500 else roundHalfUp payment 50
/-- IRC 6676(a): "20 percent of the excessive amount". -/
def Own.excessRefund (excessive : Int) : Int := roundHalfUp excessive 5

/-! ## Retirement plans and change-of-control pay -/

/-- IRC 4975(a): 15 percent of the amount involved "for each year (or part thereof)"; (b): 100 percent if not corrected, where (f)(4)(B) takes "the highest fair market value during the
taxable period". -/
def Own.prohibited (amount years notCorrected highestValue : Int) : Int :=
  roundHalfUp (15 * (amount * years) + if Yes notCorrected then 100 * atLeast highestValue amount else 0) 100
/-- IRC 4972(a) 10 percent; 4979(a) 10; 4971(a)(1) 10, (a)(2) multiemployer 5, (a)(3) cooperative 10, (b)(1) not corrected 100; 4980(a) reversion 20, (d)(1) without a replacement plan 50. -/
def Own.planExcise (amount failure : Int) : Int := roundHalfUp (amount * line failure [10, 10, 10, 5, 10, 100, 20, 50]) 100
/-- IRC 280G(b)(2)(A): only if the present value "equals or exceeds an amount equal to 3 times the base amount"; (b)(1): then the excess of the payment over the base amount; (b)(4)(B): reduced
by reasonable compensation for past services, which is first set against the base amount; (b)(5): exempt corporations. -/
def Own.parachute (payments presentValue base reasonable exempt : Int) : Int :=
  if Yes exempt ∨ presentValue < 3 * base then 0 else excess payments (atLeast reasonable base)
/-- IRC 4999(a): "20 percent of the amount of such payment". -/
def Own.golden (payments presentValue base reasonable exempt : Int) : Int := roundHalfUp (Own.parachute payments presentValue base reasonable exempt) 5

/-! ## Exempt organizations -/

/-- IRC 4940(a): "1.39 percent of the net investment income". -/
def Own.foundation (income : Int) : Int := roundHalfUp (139 * income) 10000
/-- IRC 4941(a)(1): 10 percent of the amount involved "for each year (or part thereof)"; (b)(1): 200 percent if not corrected, where (e)(2)(B) takes the highest value in the period. -/
def Own.selfDealing (amount years notCorrected highestValue : Int) : Int :=
  roundHalfUp (10 * (amount * years) + if Yes notCorrected then 200 * atLeast highestValue amount else 0) 100
/-- IRC 4941(a)(2): 5 percent for each year, "unless such participation is not willful and is due to reasonable cause"; (b)(2): 50 percent, of the highest value, for refusing to agree to the
correction; (c)(2): each "shall not exceed $20,000". -/
def Own.selfDealingManager (amount years excused refused highestValue : Int) : Int :=
  (if Yes excused then 0 else upTo (roundHalfUp (5 * (amount * years)) 100) 2000000)
  + if Yes refused then upTo (roundHalfUp (atLeast highestValue amount) 2) 2000000 else 0
/-- IRC 4958(a)(1): "25 percent of the excess benefit"; (b): 200 percent if not corrected. -/
def Own.excessBenefit (benefit notCorrected : Int) : Int := roundHalfUp (benefit * (25 + if Yes notCorrected then 200 else 0)) 100
/-- IRC 4958(a)(2): "10 percent of the excess benefit"; (d)(2): not more than $20,000. -/
def Own.excessBenefitManager (benefit : Int) : Int := upTo (roundHalfUp benefit 10) 2000000
/-- IRC 4960(a): the rate of section 11 (21 percent) times pay "in excess of $1,000,000" plus any excess parachute payment. -/
def Own.executivePay (pay excessParachute : Int) : Int := roundHalfUp (21 * (excess pay 100000000 + excessParachute)) 100
/-- IRC 4968(b): endowment per student "of at least $500,000, and not in excess of $750,000": 1.4 percent; up to $2,000,000: 4 percent; above: 8 percent. (c)(1): "at least 3,000
tuition-paying students". (c)(2): "more than 50 percent" of them in the United States. -/
def Own.endowment (income endowment students tuitionPaying inUnitedStates : Int) : Int :=
  if tuitionPaying < 3000 ∨ 2 * inUnitedStates ≤ tuitionPaying ∨ endowment < 50000000 * students then 0
  else if endowment ≤ 75000000 * students then roundHalfUp (14 * income) 1000
  else if endowment ≤ 200000000 * students then roundHalfUp (4 * income) 100
  else roundHalfUp (8 * income) 100
/-- First-tier taxes, in percent: IRC 4942(a) 30, 4943(a) 10, 4944(a) 10, 4945(a) 20, 4911(a) 25, 4912(a) 5, 4955(a) 10, 4966(a) 20, 4967(a) 125. -/
def Own.exemptExcise (amount act : Int) : Int := roundHalfUp (amount * line act [30, 10, 10, 20, 25, 5, 10, 20, 125]) 100
/-- IRC 4985(a): the highest rate of section 1(h)(1), 20 percent, on the value of the stock compensation. -/
def Own.insiderStock (value : Int) : Int := roundHalfUp value 5
/-- IRC 5891(a): "40 percent of the factoring discount"; (c)(4): the undiscounted payments over the price; (b)(1): none with a qualified order. -/
def Own.factoring (payments price courtApproved : Int) : Int := if Yes courtApproved then 0 else roundHalfUp (2 * excess payments price) 5

/-! ## Health plans -/

/-- IRC 4980B(b)(1): $100 a day for each beneficiary, (c)(3)(B): for a family $200 a day in all. (c)(1), (2): excused days are left out. (b)(3): if the IRS sent a notice of examination first,
not less than "the lesser of $2,500 or the amount of tax" without the excuses, for each beneficiary; $15,000 if the violations are more than de minimis. -/
def Own.cobra (beneficiaries days excusedDays foundByIrs : Int) : Int :=
  let perDay := upTo (10000 * beneficiaries) 20000
  let tax := excess days excusedDays * perDay
  if foundByIrs = 0 then tax
  else atLeast tax (upTo (beneficiaries * if foundByIrs = 1 then 250000 else 1500000) (days * perDay))
/-- IRC 4980D(b)(1): $100 a day for each individual, with no family limit; (c)(1), (2) and (b)(3) as for COBRA. -/
def Own.healthPlanFailure (individuals days excusedDays foundByIrs : Int) : Int :=
  let perDay := 10000 * individuals
  let tax := excess days excusedDays * perDay
  if foundByIrs = 0 then tax
  else atLeast tax (upTo (individuals * if foundByIrs = 1 then 250000 else 1500000) (days * perDay))
/-- IRC 4980B(c)(4)(A) and 4980D(c)(3)(A), the same words: not more than the lesser of 10 percent of last year's cost of group health plans or $500,000. -/
def Own.failureLimit (taxes priorYearCost _law : Int) : Int := upTo taxes (upTo (roundHalfUp priorYearCost 10) 50000000)
/-- IRC 5000(a): "25 percent of the employer's ... expenses". -/
def Own.nonconforming (expenses : Int) : Int := roundHalfUp expenses 4

/-! ## Withholding, railroads, household workers -/

/-- IRC 3405(b)(1): 10 percent of a one-time payment, (b)(2) unless the person elects out; (c)(1): 20 percent of an eligible rollover distribution unless it goes straight to another plan. -/
def Own.pension (payment kind : Int) : Int := roundHalfUp (payment * line kind [10, 0, 20, 0]) 100
/-- IRC 3201(a): the rates of 3101(a) and (b): 6.2 percent up to $184,500 a year, 1.45 percent, and 0.9 percent above $200,000. Rounded once. In 1/10,000. -/
def Own.railEmployee (wages ytdWages : Int) : Int :=
  roundHalfUp (620 * upTo wages (excess 18450000 ytdWages) + 145 * wages + 90 * upTo wages (excess (wages + ytdWages) 20000000)) 10000
/-- IRC 3221(a): the rates of 3111(a) and (b): 6.2 and 1.45 percent. -/
def Own.railEmployer (wages ytdWages : Int) : Int := roundHalfUp (620 * upTo wages (excess 18450000 ytdWages) + 145 * wages) 10000
/-- 90 FR 53444 for 2026, on pay up to $137,100: employees 4.9 percent, railroads 13.1, employee representatives 13.1. -/
def Own.railTier2 (wages ytdWages payer : Int) : Int := roundHalfUp (upTo wages (excess 13710000 ytdWages) * line payer [49, 131, 131]) 1000
/-- IRC 3121(a)(7)(B), Pub. 15 (2026): household workers paid "$3,000 or more in cash wages": then all of it. -/
def Own.householdWages (cashWages : Int) : Int := if cashWages < 300000 then 0 else cashWages
/-- IRC 3306(a)(3): "$1,000 or more ... in any calendar quarter" of this year or the last. -/
def Own.householdFuta (thisYear lastYear : Int) : Int := if thisYear ≥ 100000 ∨ lastYear ≥ 100000 then 1 else 0

/-! ## Special taxpayers -/

/-- IRC 831(b): premiums "do not exceed" $2,900,000 for 2026 and an election: the rate of section 11(b) on taxable investment income only. 831(a): otherwise on taxable income. -/
def Own.smallInsurer (taxableIncome investmentIncome premiums elected : Int) : Int :=
  FederalIncome.Own.corporate (if Yes elected ∧ premiums ≤ 290000000 then investmentIncome else taxableIncome)
/-- IRC 6225(b)(1): the net increase times "the highest rate of tax", 37 percent, with changes in credits taken into account. -/
def Own.imputed (netIncrease creditChange : Int) : Int := roundHalfUp (excess (37 * netIncrease + 100 * creditChange) 0) 100
/-- IRC 7519(d)(1): (A) "the deferral ratio" (months over 12) of the net income, plus (B) the excess of the deferral ratio of the payments to owners over those paid during the deferral period. -/
def Own.baseYearIncome (netIncome months payments paidEarly : Int) : Int := roundHalfUp (netIncome * months + excess (payments * months) (12 * paidEarly)) 12
/-- IRC 7519(b): the highest rate plus one point, 38 percent, of the net base year income, less the balance already paid. (a)(2): a payment is due only if it, or that of an earlier year,
"exceeds $500"; (c)(2): a balance above the required amount is refunded. -/
def Own.fiscalYearPayment (netBaseYearIncome onDeposit exceededBefore : Int) : Int :=
  let due := roundHalfUp (38 * netBaseYearIncome) 100 - onDeposit
  if ¬ Yes exceededBefore ∧ 0 < due ∧ due ≤ 50000 then 0 else due
/-- IRC 884(b): earnings, (1) "reduced (but not below zero)" by an increase in U.S. net equity, (2) increased by a decrease, (2)(B) but not by more than the accumulated earnings, which count as zero if negative. -/
def Own.dividendEquivalent (earnings equityStart equityEnd accumulated : Int) : Int :=
  if equityEnd ≥ equityStart then excess earnings (equityEnd - equityStart) else atLeast (earnings + upTo (equityStart - equityEnd) (atLeast accumulated 0)) 0
/-- IRC 884(a): 30 percent; (e): a lower treaty rate. Rates in 1/1000 percent. -/
def Own.branchTax (earnings equityStart equityEnd accumulated treatyRate : Int) : Int :=
  percentOf (Own.dividendEquivalent earnings equityStart equityEnd accumulated) (upTo treatyRate 30000)
/-- IRC 887(a): "4 percent" of gross transportation income. -/
def Own.shipping (income : Int) : Int := roundHalfUp income 25
/-- IRC 4981(a), (b): 4 percent of the excess of 85 percent of ordinary income, 95 percent of capital gain net income and last year's shortfall over the amount distributed. -/
def Own.reit (ordinary gain shortfall distributed : Int) : Int := roundHalfUp (4 * excess (85 * ordinary + 95 * gain + 100 * shortfall) (100 * distributed)) 10000
/-- IRC 4982(a), (b): the same for mutual funds with 98 and 98.2 percent. -/
def Own.fund (ordinary gain shortfall distributed : Int) : Int := roundHalfUp (4 * excess (980 * ordinary + 982 * gain + 1000 * shortfall) (1000 * distributed)) 100000
/-- IRC 4671(b)(2): "10 percent of the appraised value". -/
def Own.importedSubstance (value : Int) : Int := roundHalfUp value 10
/-- IRC 5000C(a): "2 percent" of the payment. -/
def Own.procurement (payment : Int) : Int := roundHalfUp payment 50

/-! ## Customs user fees -/

/-- 19 CFR 24.23(b)(1): 0.3464 percent of the value, at least $33.58 and at most $651.50, $4.03 more for a manual entry (CBP Dec. 25-10); from October 1, 2026: $34.58, $670.86, $4.15. -/
def Own.merchandise (value year manual : Int) : Int :=
  upTo (atLeast (roundHalfUp (3464 * value) 1000000) (line year [3358, 3458])) (line year [65150, 67086]) + if Yes manual then line year [403, 415] else 0
/-- 19 CFR 24.23(b)(2): informal entry, automated, manual, or prepared by customs: $2.69, $8.06, $12.09; from October 1, 2026: $2.77, $8.30, $12.45. -/
def Own.informal (year how : Int) : Int := if year = 0 then line how [269, 806, 1209] else line how [277, 830, 1245]

/-! ## Employer credits -/

/-- IRC 45R(b): 50 percent (tax-exempt 35) of the lesser of the premiums paid and the premiums at average prices. (c): reduced, not below zero, by the sum of that amount times
(employees above 10) / 15 and times (average wages above $34,100) / $34,100. (d)(1): "no more than 25" employees and wages of not more than twice $34,100. -/
def Own.healthCredit (premiumsPaid premiumLimit employees wageThousands taxExempt : Int) : Int :=
  let wages := 1000 * wageThousands                                                            -- dollars, rounded down to the thousand
  let left := excess (15 * 34100) (excess employees 10 * 34100 + 15 * excess wages 34100)      -- of 15 x 34,100
  if employees > 25 ∨ wages > 2 * 34100 then 0
  else roundHalfUp ((if Yes taxExempt then 35 else 50) * upTo premiumsPaid premiumLimit * left) (100 * (15 * 34100))
/-- IRC 45E(a): 50 percent of the startup costs of an employer with no more than 100 employees, (e)(4): 100 percent with no more than 50. (b)(1): not more than the greater of $500 or the lesser
of $250 for each eligible lower-paid employee and $5,000. -/
def Own.startupCredit (costs employees lowerPaid : Int) : Int :=
  let percent := if employees ≤ 50 then 100 else if employees ≤ 100 then 50 else 0
  upTo (roundHalfUp (percent * costs) 100) (atLeast (upTo (25000 * lowerPaid) 500000) 50000)
/-- IRC 45S(a)(2): "12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point by which the rate of payment ... exceeds 50 percent";
(c)(1)(B): nothing if leave is paid at less than 50 percent of normal wages. In 1/100 percent. -/
def Own.leaveCredit (leaveWages payPercent : Int) : Int :=
  if payPercent < 50 then 0 else roundHalfUp (leaveWages * upTo (1250 + 25 * (payPercent - 50)) 2500) 10000
/-- IRC 45F(a): 40 percent (eligible small business 50) of child care costs and 10 percent of referral costs; (b)(1): at most $500,000 ($600,000). -/
def Own.childCareCredit (care referral small : Int) : Int :=
  if Yes small then upTo (roundHalfUp (50 * care + 10 * referral) 100) 60000000 else upTo (roundHalfUp (40 * care + 10 * referral) 100) 50000000
/-- IRC 45P(a), (b)(1): 20 percent of the differential pay that "does not exceed $20,000". -/
def Own.dutyCredit (pay : Int) : Int := roundHalfUp (upTo pay 2000000) 5
/-- IRC 41(a)(1): 20 percent of research expenses over the base amount; (c)(1): the fixed-base percentage of average gross receipts; (c)(2): not "less than 50 percent of the qualified
research expenses". Percentage in 1/1000 percent. -/
def Own.researchCredit (expenses fixedBase receipts : Int) : Int :=
  roundHalfUp (excess (100000 * expenses) (atLeast (receipts * fixedBase) (50000 * expenses))) (5 * 100000)
/-- IRC 41(c)(4)(A): 14 percent of the expenses that exceed 50 percent of the average of the last three years (one sixth of their sum); (B): 6 percent if there were none "in any one of
the 3 taxable years". -/
def Own.researchSimple (expenses year1 year2 year3 : Int) : Int :=
  if year1 = 0 ∨ year2 = 0 ∨ year3 = 0 then roundHalfUp (6 * expenses) 100
  else roundHalfUp (14 * excess (6 * expenses) (year1 + year2 + year3)) (6 * 100)
/-- IRC 170(b)(1)(I): gifts count "only to the extent that the aggregate ... exceeds 0.5 percent of the taxpayer's contribution base". -/
def Own.giftAfterFloor (gifts base : Int) : Int := roundHalfUp (excess (1000 * gifts) (5 * base)) 1000

/-! ## Proofs -/

theorem trustFund_fixed : Fixes trustFund Own.trustFund := by inputs i e p r; each_choice r <;> law [Own.trustFund]
theorem accuracy_fixed : Fixes accuracy.rule Own.accuracy := by inputs u c; each_choice c <;> law [Own.accuracy]
theorem substantial_fixed : Fixes substantial Own.substantial := by
  inputs u c t; each_choice t <;> simp only [Own.substantial, decide_eq_true_eq] <;> settle <;> omega
theorem badCheck_fixed : Fixes badCheck Own.badCheck := by inputs p; law [Own.badCheck]
theorem excessRefund_fixed : Fixes excessRefund.rule Own.excessRefund := by inputs x; law [Own.excessRefund]
theorem prohibited_fixed : Fixes prohibited Own.prohibited := by 
  inputs a y n h; plain [Own.prohibited]; rw [show a * (y * 15000) = 15000 * (a * y) by grind]; generalize a * y = p at *
  each_choice n <;> law
theorem planExcise_fixed : Fixes planExcise.rule Own.planExcise := by inputs a f; each_choice f <;> law [Own.planExcise]
theorem parachute_fixed : Fixes parachute Own.parachute := by inputs p v b r e; each_choice e <;> law [Own.parachute]
theorem golden_fixed : Fixes golden Own.golden := by
  inputs p v b r e keeping parachute; known parachute_fixed; law [Own.golden]
theorem foundation_fixed : Fixes foundation.rule Own.foundation := by inputs x; law [Own.foundation]
theorem selfDeal_fixed : Fixes selfDeal Own.selfDealing := by 
  inputs a y n h; plain [Own.selfDealing]; rw [show a * (y * 10000) = 10000 * (a * y) by grind]; generalize a * y = p at *
  each_choice n <;> law
theorem selfDealManager_fixed : Fixes selfDealManager Own.selfDealingManager := by
  inputs a y x n h
  plain [Own.selfDealingManager]
  rw [show a * (y * 5000) = 5000 * (a * y) by grind]; generalize a * y = p at *
  each_choice x <;> each_choice n <;> law
theorem excessBenefit_fixed : Fixes excessBenefit Own.excessBenefit := by inputs b n; each_choice n <;> law [Own.excessBenefit]
theorem excessBenefitManager_fixed : Fixes excessBenefitManager Own.excessBenefitManager := by inputs b; law [Own.excessBenefitManager]
theorem execPay_fixed : Fixes execPay Own.executivePay := by inputs p x; law [Own.executivePay]
theorem endowment_fixed : Fixes endowment Own.endowment := by
  inputs i e s t u; unfold Own.endowment; repeat' split
  all_goals law
theorem exemptExcise_fixed : Fixes exemptExcise.rule Own.exemptExcise := by inputs a k; each_choice k <;> law [Own.exemptExcise]
theorem insider_fixed : Fixes insider.rule Own.insiderStock := by inputs v; law [Own.insiderStock]
theorem factoring_fixed : Fixes factoring Own.factoring := by inputs p q c; each_choice c <;> law [Own.factoring]

theorem cobra_fixed : Fixes cobra Own.cobra := by
  inputs n d x f
  plain [Own.cobra]
  rw [Int.mul_comm n 10000]
  have h1 : 0 ≤ max 0 (d - x) * min (10000 * n) 20000 := Int.mul_nonneg (by omega) (by omega)
  have h2 : 0 ≤ d * min (10000 * n) 20000 := Int.mul_nonneg (by omega) (by omega)
  generalize max 0 (d - x) * min (10000 * n) 20000 = a at *
  generalize d * min (10000 * n) 20000 = b at *
  each_choice f <;> settle <;> omega
theorem planFailure_fixed : Fixes planFailure Own.healthPlanFailure := by
  inputs n d x f
  plain [Own.healthPlanFailure]
  rw [Int.mul_comm n 10000]
  have h1 : 0 ≤ max 0 (d - x) * (10000 * n) := Int.mul_nonneg (by omega) (by omega)
  have h2 : 0 ≤ d * (10000 * n) := Int.mul_nonneg (by omega) (by omega)
  generalize max 0 (d - x) * (10000 * n) = a at *
  generalize d * (10000 * n) = b at *
  each_choice f <;> settle <;> omega
theorem failureCap_fixed : Fixes failureCap Own.failureLimit := by inputs t p l; each_choice l <;> law [Own.failureLimit]
theorem nonconform_fixed : Fixes nonconform.rule Own.nonconforming := by inputs x; law [Own.nonconforming]

theorem pension_fixed : Fixes pension Own.pension := by inputs p k; each_choice k <;> law [Own.pension]
theorem rail1Employee_fixed : Fixes rail1Employee Own.railEmployee := by inputs w y; law [Own.railEmployee]
theorem rail1Employer_fixed : Fixes rail1Employer Own.railEmployer := by inputs w y; law [Own.railEmployer]
theorem rail2_fixed : Fixes rail2 Own.railTier2 := by inputs w y p; each_choice p <;> law [Own.railTier2]
theorem houseWages_fixed : Fixes houseWages Own.householdWages := by inputs w; law [Own.householdWages]
theorem houseFuta_fixed : Fixes houseFuta Own.householdFuta := by inputs a b; law [Own.householdFuta]

theorem smallInsurer_fixed : Fixes smallInsurer Own.smallInsurer := by
  inputs t i p e keeping corporate
  known FederalIncome.corporate_fixed
  unfold Own.smallInsurer; each_choice e <;> settle <;> grind
theorem imputed_fixed : Fixes imputed Own.imputed := by inputs n c; law [Own.imputed]
theorem baseIncome_fixed : Fixes baseIncome Own.baseYearIncome := by inputs n m p e; law [Own.baseYearIncome]
theorem electPay_fixed : Fixes electPay Own.fiscalYearPayment := by inputs n d e; each_choice e <;> law [Own.fiscalYearPayment]
theorem branchAmount_fixed : Fixes branchAmount Own.dividendEquivalent := by inputs e s f a; law [Own.dividendEquivalent]
theorem branch_fixed : Fixes branch Own.branchTax := by
  inputs e s f a t keeping branchAmount
  known branchAmount_fixed
  plain [Own.branchTax]
theorem shipping_fixed : Fixes shipping.rule Own.shipping := by inputs x; law [Own.shipping]
theorem reit_fixed : Fixes reit Own.reit := by inputs o g s d; fraction [Own.reit]
theorem fund_fixed : Fixes fund Own.fund := by inputs o g s d; fraction [Own.fund]
theorem importedSubstance_fixed : Fixes importedSubstance.rule Own.importedSubstance := by inputs x; law [Own.importedSubstance]
theorem procurement_fixed : Fixes procurement.rule Own.procurement := by inputs x; law [Own.procurement]

theorem mpf_fixed : Fixes mpf Own.merchandise := by inputs v y m; each_choice y <;> each_choice m <;> law [Own.merchandise]
theorem informal_fixed : Fixes informal Own.informal := by inputs y h; each_choice y <;> each_choice h <;> decide

theorem healthCredit_fixed : Fixes healthCredit Own.healthCredit := by
  inputs p l n w x
  plain [Own.healthCredit]
  rw [show max 0 (15 * 34100 - (max 0 (n - 10) * 34100 + 15 * max 0 (1000 * w - 34100))) =
      100 * max 0 (15 * (3410000 / 10000) - max 0 (n - 10) * (3410000 / 10000) - 15 * max 0 (w * 10 - 3410000 / 10000)) by omega]
  generalize max 0 (15 * (3410000 / 10000) - max 0 (n - 10) * (3410000 / 10000) - 15 * max 0 (w * 10 - 3410000 / 10000)) = left
  generalize min p l = m
  have e (a b : Int) (h : a = 1000 * b) : roundHalfUp (m * a * left) (100000 * (15 * max 1 (3410000 / 10000))) = roundHalfUp (b * m * (100 * left)) (100 * (15 * 34100)) :=
    round_scale (by decide) (by decide) (by subst h; simp only [show max 1 (3410000 / 10000 : Int) = 341 from rfl]; grind)
  each_choice x <;> settle
  · rw [e 50000 50 rfl]; repeat' split
    all_goals omega
  · rw [e 35000 35 rfl]; repeat' split
    all_goals omega
theorem startupCredit_fixed : Fixes startupCredit Own.startupCredit := by inputs c n l; law [Own.startupCredit]
theorem leaveCredit_fixed : Fixes leaveCredit Own.leaveCredit := by
  inputs w p
  unfold Own.leaveCredit; rw [halfUp_eq (by decide), upTo_eq]
  by_cases h : 50 ≤ p
  · rw [if_pos h, if_neg (by omega), show min (12500 + (p - 50) * 250) 25000 = 10 * min (1250 + 25 * (p - 50)) 2500 by omega]
    exact round_scale (by decide) (by decide) (by grind)
  · rw [if_neg h, if_pos (by omega), Int.mul_zero]; rfl
theorem careCredit_fixed : Fixes careCredit Own.childCareCredit := by inputs c r s; each_choice s <;> law [Own.childCareCredit]
theorem dutyCredit_fixed : Fixes dutyCredit Own.dutyCredit := by inputs p; law [Own.dutyCredit]
theorem research_fixed : Fixes research Own.researchCredit := by inputs e f r; fraction [Own.researchCredit]
theorem researchSimple_fixed : Fixes researchSimple Own.researchSimple := by inputs e a b c; law [Own.researchSimple]
theorem giftAfterFloor_fixed : Fixes giftAfterFloor Own.giftAfterFloor := by inputs g b; law [Own.giftAfterFloor]

end Agreement.FederalSpecial
