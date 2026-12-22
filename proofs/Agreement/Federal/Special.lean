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
/-- IRC 6662(a) 20 percent; (h) gross valuation misstatement, (i) nondisclosed noneconomic transaction, (j) undisclosed foreign asset 40 percent; (l) 50 percent; 6663(a) fraud 75.
(e)(2): "No penalty shall be imposed" for valuation misstatements "unless the portion of the underpayment for the taxable year attributable to" them "exceeds $5,000 ($10,000 in the case of a
corporation other than an S corporation or a personal holding company)". -/
def Own.accuracy (underpayment cause allMisstatements corporation : Int) : Int :=
  if cause = 1 ∧ allMisstatements ≤ (if Yes corporation then 1000000 else 500000) then 0
  else roundHalfUp (underpayment * line cause [20, 40, 40, 40, 50, 75]) 100
/-- IRC 6662(d)(1)(A): substantial if it exceeds "the greater of" 10 percent of the correct tax or $5,000. (C): 5 percent for a taxpayer who claims the 199A deduction.
(B) for a corporation "other than an S corporation or a personal holding company": if it exceeds "the lesser of" 10 percent of the correct tax (or, if greater, $10,000) or $10,000,000.
(m): if an energy credit is disallowed, "1 percent" for "10 percent" in (A) and (B), "without regard to subparagraph (C)". -/
def Own.substantial (gross correctTax taxpayer energy reduction basis : Int) : Int :=
  -- IRC 6662(d)(2)(B)-(C), once per supported portion outside shelters.
  let understatement := if basis = 0 then gross else gross - reduction
  let exceeds (percent least : Int) : Bool := 100 * understatement > percent * correctTax ∧ understatement > least
  let ten := if Yes energy then 1 else 10
  if taxpayer = 2 then if exceeds ten 1000000 ∨ understatement > 1000000000 then 1 else 0
  else if taxpayer = 1 ∧ ¬ Yes energy then if exceeds 5 500000 then 1 else 0
  else if exceeds ten 500000 then 1 else 0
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
/-- 26 CFR 1.280G-1, A-38: "the portion of the base amount allocated to any parachute payment is determined by multiplying the base amount by a fraction, the numerator of which is the present
value of such parachute payment and the denominator of which is the aggregate present value of all such payments". To the cent. -/
def Own.baseShare (presentValue base others : Int) : Int := roundHalfUp (base * presentValue) (presentValue + others)
/-- IRC 280G(b)(2)(A)(ii): only if "the aggregate present value of the payments ... equals or exceeds an amount equal to 3 times the base amount"; (b)(1): then the excess of the payment over the
base amount allocated to it; A-39: pay proven reasonable "is first reduced by" the allocated base amount, "any remaining portion ... then reduces the excess"; (b)(5): exempt corporations. -/
def Own.parachute (payment presentValue base reasonable exempt others : Int) : Int :=
  let allocated := if others = 0 then base else Own.baseShare presentValue base others
  if Yes exempt ∨ presentValue + others < 3 * base then 0 else excess (excess payment allocated) (excess reasonable allocated)
/-- IRC 4999(a): "20 percent of the amount of such payment". -/
def Own.golden (payment presentValue base reasonable exempt others : Int) : Int := roundHalfUp (Own.parachute payment presentValue base reasonable exempt others) 5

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
/-- IRC 4958(a)(2): "10 percent of the excess benefit", "unless such participation is not willful and is due to reasonable cause"; (d)(2): not more than $20,000. -/
def Own.excessBenefitManager (benefit excused : Int) : Int := if Yes excused then 0 else upTo (roundHalfUp benefit 10) 2000000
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

/-- IRC 4980B(b)(1): $100 a day for each beneficiary, (c)(3)(B): for more than one from the same event $200 a day in all. (c)(1), (2): excused days are left out. (b)(3): if the IRS sent a notice
of examination first, not less than "the lesser of $2,500 or the amount of tax" without the excuses, for each beneficiary; $15,000 if the violations are more than de minimis.
(d): "This section shall not apply to" a plan of employers with fewer than 20 employees, a governmental plan or a church plan. -/
-- Section 4980B(b)(2) limits both the daily amount and the amount used
-- for the minimum. The two periods begin on the same day.
def Own.cobra (beneficiaries toCorrection excusedDays foundByIrs small exemptPlan toDeadline : Int) : Int :=
  let days := min toCorrection toDeadline
  let perDay := upTo (10000 * beneficiaries) 20000
  let tax := excess days excusedDays * perDay
  if Yes small ∨ Yes exemptPlan then 0
  else if foundByIrs = 0 then tax
  else atLeast tax (upTo (beneficiaries * if foundByIrs = 1 then 250000 else 1500000) (days * perDay))
/-- IRC 4980D(b)(1): $100 a day for each individual, with no family limit; (c)(1), (2) and (b)(3) as for COBRA; (b)(3)(C): "This paragraph shall not apply to any failure under a church plan";
(c)(4): the Secretary "may waive part or all of the tax". -/
def Own.healthPlanFailure (individuals days excusedDays foundByIrs churchPlan waived insured issuer staff newborn : Int) : Int :=
  -- IRC 4980D(d) preserves the section 9811 charge.
  if Yes insured ∧ Yes issuer ∧ Yes staff ∧ ¬ Yes newborn then 0 else
  let perDay := 10000 * individuals
  let tax := excess days excusedDays * perDay
  let least := if foundByIrs = 0 ∨ Yes churchPlan then 0 else upTo (individuals * if foundByIrs = 1 then 250000 else 1500000) (days * perDay)
  excess (atLeast tax least) waived
/-- IRC 4980B(c)(4)(A) and 4980D(c)(3)(A), the same words: not more than the lesser of 10 percent of last year's cost of group health plans or $500,000. -/
def Own.failureLimit (taxes priorYearCost _law : Int) : Int := upTo taxes (upTo (roundHalfUp priorYearCost 10) 50000000)
/-- IRC 5000(a): "25 percent of the employer's ... expenses". -/
def Own.nonconforming (expenses : Int) : Int := roundHalfUp expenses 4

/-! ## Withholding, railroads, household workers -/

/-- IRC 3405(b)(1): 10 percent of a one-time payment. (b)(2) and Pub. 15-A (2026): the payee may choose "a rate between 0% and 100%" on Form W-4R, but not "less than 10%" for a payment outside the
United States or without a correct number ((e)(12), (13)). (c)(1): 20 percent of an eligible rollover distribution, (c)(2) unless it goes straight to another plan; Pub. 15-A: "the payee can't
choose a rate of less than 20%". -/
def Own.pension (payment kind restricted requested : Int) : Int :=
  let percent :=
    if kind = 0 then 10
    else if kind = 1 then (if Yes restricted then atLeast requested 10 else requested)
    else if kind = 2 then atLeast requested 20
    else 0
  roundHalfUp (payment * percent) 100
/-- IRC 3201(a): the rates of 3101(a) and (b): 6.2 percent up to $184,500 a year ($192,300 in 2027, notice of the Social Security Administration), 1.45 percent, and 0.9 percent above $200,000. Rounded once. In 1/10,000. -/
def Own.railEmployee (wages ytdWages year : Int) : Int :=
  roundHalfUp (620 * upTo wages (excess (line year [18450000, 19230000]) ytdWages) + 145 * wages + 90 * upTo wages (excess (wages + ytdWages) 20000000)) 10000
/-- IRC 3221(a): the rates of 3111(a) and (b): 6.2 and 1.45 percent, with the same yearly limit. -/
def Own.railEmployer (wages ytdWages year : Int) : Int := roundHalfUp (620 * upTo wages (excess (line year [18450000, 19230000]) ytdWages) + 145 * wages) 10000
/-- 90 FR 53444 for 2026 and the notice of December 2026 for 2027, both: employees 4.9 percent, railroads 13.1, employee representatives 13.1. On pay up to the "old-law contribution and benefit
base", $137,100 for 2026 and $142,800 for 2027. -/
def Own.railTier2 (wages ytdWages payer year : Int) : Int :=
  roundHalfUp (upTo wages (excess (line year [13710000, 14280000]) ytdWages) * line payer [49, 131, 131]) 1000
/-- IRC 3121(a)(7)(B), (x): household workers paid less than the threshold owe nothing: "$3,000 or more in cash wages" (Pub. 15, 2026); for 2027 the notice of the Social Security Administration
gives $3,100. From there on all of it is taxed. -/
def Own.householdWages (cashWages year : Int) : Int := if cashWages < line year [300000, 310000] then 0 else cashWages
/-- IRC 3306(a)(3): "$1,000 or more ... in any calendar quarter" of this year or the last. -/
def Own.householdFuta (thisYear lastYear : Int) : Int := if thisYear ≥ 100000 ∨ lastYear ≥ 100000 then 1 else 0

/-! ## Special taxpayers -/

/-- IRC 831(b)(2)(A)(i): premiums "do not exceed" $2,900,000 for 2026, $3,000,000 for 2027, and an election: the rate of section 11(b) on taxable investment income only. 831(a): otherwise on
taxable income. -/
def Own.smallInsurer (taxableIncome investmentIncome premiums elected year : Int) : Int :=
  FederalIncome.Own.corporate (if Yes elected ∧ premiums ≤ line year [290000000, 300000000] then investmentIncome else taxableIncome)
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
/-- IRC 4981(a), (b): 4 percent of the excess of 85 percent of ordinary income, 95 percent of capital gain net income, which (e)(2)(B) reduces "by the amount of the trust's net ordinary loss", and
last year's shortfall over the amount distributed, which (c)(2) increases "by prior year overdistribution". -/
def Own.reit (ordinary gain shortfall distributed ordinaryLoss overdistributed : Int) : Int :=
  roundHalfUp (4 * excess (85 * ordinary + 95 * excess gain ordinaryLoss + 100 * shortfall) (100 * (distributed + overdistributed))) 10000
/-- IRC 4982(a), (b), (c)(2): the same for mutual funds with 98 and 98.2 percent; (e)(2)(B): the net ordinary loss reduces the gain "but not below the net capital gain". -/
def Own.fund (ordinary gain shortfall distributed ordinaryLoss overdistributed netCapitalGain : Int) : Int :=
  roundHalfUp (4 * excess (980 * ordinary + 982 * atLeast (gain - ordinaryLoss) netCapitalGain + 1000 * shortfall) (1000 * (distributed + overdistributed))) 100000
/-- IRC 4671(b)(2): "10 percent of the appraised value". -/
def Own.importedSubstance (value : Int) : Int := roundHalfUp value 10
/-- IRC 5000C(a): "2 percent" of the payment. -/
def Own.procurement (payment : Int) : Int := roundHalfUp payment 50

/-! ## Customs user fees -/

/-- 19 CFR 24.23(b)(1): 0.3464 percent of the value, at least $33.58 and at most $651.50, $4.03 more for a manual entry (CBP Dec. 25-10); from October 1, 2026: $34.58, $670.86, $4.15. (c): no fee
for exempt entries. -/
def Own.merchandise (value year manual exempt : Int) : Int :=
  if Yes exempt then 0
  else upTo (atLeast (roundHalfUp (3464 * value) 1000000) (line year [3358, 3458])) (line year [65150, 67086]) + if Yes manual then line year [403, 415] else 0
/-- 19 CFR 24.23(b)(2): informal entry, automated, manual, or prepared by customs: $2.69, $8.06, $12.09; from October 1, 2026: $2.77, $8.30, $12.45. (c): no fee for exempt entries. -/
def Own.informal (year how exempt : Int) : Int :=
  if Yes exempt then 0 else if year = 0 then line how [269, 806, 1209] else line how [277, 830, 1245]

/-! ## Employer credits -/

/-- IRC 45R(b): 50 percent (tax-exempt 35) of the lesser of the premiums paid and the premiums at average prices. (c): reduced, not below zero, by the sum of that amount times
(employees above 10) / 15 and times (average wages above the dollar amount) / the dollar amount: $34,100 for 2026, $35,162.04 for 2027. (d)(1): "no more than 25" employees and wages of not more
than twice that amount. 26 CFR 1.45R-3: not more than the net premium payments; 45R(f)(1)(B): for a tax-exempt employer not more than its payroll taxes. -/
def Own.healthCredit (premiumsPaid premiumLimit employees wageThousands taxExempt year netPremiums payrollTaxes : Int) : Int :=
  let wages := 100000 * wageThousands                                                          -- cents, rounded down to $1,000
  let amount := line year [3410000, 3516204]
  let left := excess (15 * amount) (excess employees 10 * amount + 15 * excess wages amount)   -- of 15 x the amount
  let credit := if employees > 25 ∨ wages > 2 * amount then 0
    else roundHalfUp ((if Yes taxExempt then 35 else 50) * upTo premiumsPaid premiumLimit * left) (100 * (15 * amount))
  upTo credit (if Yes taxExempt then upTo netPremiums payrollTaxes else netPremiums)
/-- IRC 45E(a): 50 percent of the startup costs of an employer with no more than 100 employees, (e)(4): 100 percent with no more than 50. (b)(1): not more than the greater of $500 or the lesser
of $250 for each eligible lower-paid employee and $5,000. (d)(1)(B): only for a plan with "at least 1 employee eligible to participate who is not a highly compensated employee". -/
-- Notice 2024-2 B-4 and IRC 408(p)(2)(C)(i)(II). Both thresholds need
-- the first-year test. A prior year of maintaining the plan can protect
-- the current test at that year's size, unless a transaction caused growth.
def Own.startupCredit (costs current lowerPaid initial transaction maintained prior : Int) : Int :=
  let employees := max initial (if transaction = 1 then current else if maintained = 1 then min current prior else current)
  let percent := if employees ≤ 50 then 100 else if employees ≤ 100 then 50 else 0
  if lowerPaid = 0 then 0 else upTo (roundHalfUp (percent * costs) 100) (atLeast (upTo (25000 * lowerPaid) 500000) 50000)
/-- IRC 45S(a)(2): "12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point by which the rate of payment ... exceeds 50 percent";
(c)(1)(B): nothing if leave is paid at less than 50 percent of normal wages. (b)(1): the wages counted "shall not exceed" the normal hourly wage times the hours of leave; (a)(1)(B): or, by
election, the premiums of an insurance policy. In 1/100 percent. -/
def Own.leaveCredit (paid payPercent normalPay premium : Int) : Int :=
  let counted := if Yes premium then paid else upTo paid normalPay
  if payPercent < 50 then 0 else roundHalfUp (counted * upTo (1250 + 25 * (payPercent - 50)) 2500) 10000
/-- IRC 45F(a): 40 percent (eligible small business 50) of child care costs and 10 percent of referral costs; (b)(1): at most $500,000 ($600,000); for 2027 $515,943.67 ($619,132.40).
(c)(4): small is a business that meets the gross receipts test of section 448(c): the average "does not exceed" $32,000,000 for 2026, $33,000,000 for 2027. -/
def Own.childCareCredit (care referral averageReceipts year : Int) : Int :=
  if averageReceipts ≤ line year [3200000000, 3300000000] then upTo (roundHalfUp (50 * care + 10 * referral) 100) (line year [60000000, 61913240])
  else upTo (roundHalfUp (40 * care + 10 * referral) 100) (line year [50000000, 51594367])
/-- IRC 45E(f)(1), (3): "the applicable percentage of employer contributions", 100, 100, 75, 50 and 25 percent in the first five years; (2)(A): "The amount determined under paragraph (1) (before the
application of subparagraph (B)) with respect to any employee ... shall not exceed $1,000"; (B): 2 percentage points less for each employee above 50; (C) and Notice 2025-67: nothing for an
employee who receives more than $110,000. Form 8881 instructions, lines 6a and 6c, count preceding-year employees and apply the limit after the percentage. -/
-- Notice 2024-2 B-3. Later shrinkage cannot cure failure in year one.
def Own.contributionCredit (contribution planYear employees wages initial : Int) : Int :=
  if initial ≤ 100 then
    if wages > 11000000 ∨ planYear > 5 ∨ employees > 100 then 0
    else roundHalfUp (upTo (contribution * line (planYear - 1) [100, 100, 75, 50, 25]) (100 * 100000) * excess 100 (2 * excess employees 50)) (100 * 100)
  else 0
example : Own.contributionCredit 200000 3 50 0 50 = 100000 := by decide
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
theorem accuracy_fixed : Fixes accuracy Own.accuracy := by inputs u c v k; each_choice c <;> each_choice k <;> law [Own.accuracy]
set_option maxHeartbeats 1600000 in
theorem substantial_fixed : Fixes substantial Own.substantial := by
  inputs u c t e r b; by_cases hb : b = 0 <;> simp only [hb, ↓reduceIte] <;> each_choice t <;> each_choice e <;> simp only [Own.substantial, decide_eq_true_eq, hb, ↓reduceIte] <;> (try settle) <;> omega
theorem badCheck_fixed : Fixes badCheck Own.badCheck := by inputs p; law [Own.badCheck]
theorem excessRefund_fixed : Fixes excessRefund.rule Own.excessRefund := by inputs x; law [Own.excessRefund]
theorem prohibited_fixed : Fixes prohibited Own.prohibited := by 
  inputs a y n h; plain [Own.prohibited]; rw [show a * (y * 15000) = 15000 * (a * y) by grind]; generalize a * y = p at *
  each_choice n <;> law
theorem planExcise_fixed : Fixes planExcise.rule Own.planExcise := by inputs a f; each_choice f <;> law [Own.planExcise]
/-- The rule multiplies in two steps to stay inside 64 bits. The quotient is the same. -/
private theorem two_steps {base pv total : Int} (hb : 0 ≤ base) (hp : 0 ≤ pv) (ht : 0 < total) (hle : pv ≤ total) (hm : total ≤ 2000000000000) :
    min (base / 1000000) (base / 1000000 * pv / total) * 1000000 +
      halfUp.run [min 2000000000000 (max 0 (base / 1000000 * pv - min (base / 1000000) (base / 1000000 * pv / total) * total)) * 1000000 +
        min 999999 (max 0 (base - base / 1000000 * 1000000)) * pv, total] = roundHalfUp (base * pv) total := by
  have hh : 0 ≤ base / 1000000 := by omega
  have q1 : base / 1000000 * pv / total ≤ base / 1000000 := by
    refine Int.ediv_le_of_le_mul ht ?_
    exact Int.mul_le_mul_of_nonneg_left hle hh
  have e1 := Int.emod_add_mul_ediv (base / 1000000 * pv) total
  have e2 := Int.emod_nonneg (base / 1000000 * pv) (show total ≠ 0 by omega)
  have e3 := Int.emod_lt_of_pos (base / 1000000 * pv) ht
  rw [Int.min_eq_right q1, halfUp_eq ht]
  rw [show min 999999 (max 0 (base - base / 1000000 * 1000000)) = base - base / 1000000 * 1000000 by omega]
  generalize base / 1000000 = h at *
  generalize h * pv / total = w at *
  rw [show min 2000000000000 (max 0 (h * pv - w * total)) = h * pv - w * total by rw [Int.mul_comm w total]; omega]
  unfold roundHalfUp
  rw [show 2 * (base * pv) + total = 2 * ((h * pv - w * total) * 1000000 + (base - h * 1000000) * pv) + total + w * 1000000 * (2 * total) by grind,
    Int.add_mul_ediv_right _ _ (by omega)]
  omega
theorem parachute_fixed : Fixes parachute Own.parachute := by
  inputs p v b r e o
  plain [Own.parachute, Own.baseShare]
  by_cases ho : o = 0
  · subst ho; each_choice e <;> settle <;> omega
  · rw [show max 1 (v + o) = v + o by omega, two_steps (by omega) (by omega) (by omega) (by omega) (by omega)]
    each_choice e <;> settle <;> omega
theorem golden_fixed : Fixes golden Own.golden := by
  inputs p v b r e o keeping parachute; known parachute_fixed; law [Own.golden]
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
theorem excessBenefitManager_fixed : Fixes excessBenefitManager Own.excessBenefitManager := by inputs b x; each_choice x <;> law [Own.excessBenefitManager]
theorem execPay_fixed : Fixes execPay Own.executivePay := by inputs p x; law [Own.executivePay]
theorem endowment_fixed : Fixes endowment Own.endowment := by
  inputs i e s t u; unfold Own.endowment; repeat' split
  all_goals law
theorem exemptExcise_fixed : Fixes exemptExcise.rule Own.exemptExcise := by inputs a k; each_choice k <;> law [Own.exemptExcise]
theorem insider_fixed : Fixes insider.rule Own.insiderStock := by inputs v; law [Own.insiderStock]
theorem factoring_fixed : Fixes factoring Own.factoring := by inputs p q c; each_choice c <;> law [Own.factoring]

theorem cobra_fixed : Fixes cobra Own.cobra := by
  inputs n actual x f m g limit
  plain [Own.cobra]
  have hd : 0 ≤ min actual limit := by omega
  generalize min actual limit = d at *
  rw [Int.mul_comm n 10000]
  have h1 : 0 ≤ max 0 (d - x) * min (10000 * n) 20000 := Int.mul_nonneg (by omega) (by omega)
  have h2 : 0 ≤ d * min (10000 * n) 20000 := Int.mul_nonneg (by omega) (by omega)
  generalize max 0 (d - x) * min (10000 * n) 20000 = a at *
  generalize d * min (10000 * n) 20000 = b at *
  each_choice m <;> each_choice g <;> each_choice f <;> settle <;> omega
set_option maxHeartbeats 1500000 in
theorem planFailure_fixed : Fixes planFailure Own.healthPlanFailure := by
  inputs n d x f c w i r s z
  plain [Own.healthPlanFailure]
  rw [Int.mul_comm n 10000]
  have h1 : 0 ≤ max 0 (d - x) * (10000 * n) := Int.mul_nonneg (by omega) (by omega)
  have h2 : 0 ≤ d * (10000 * n) := Int.mul_nonneg (by omega) (by omega)
  generalize max 0 (d - x) * (10000 * n) = a at *
  generalize d * (10000 * n) = b at *
  have cancel (u v : Int) (h : u = v) :
      (if i = 1 then (if r = 1 then (if s = 1 then (if z = 1 then u else 0) else u) else u) else u) =
      (if Yes i ∧ Yes r ∧ Yes s ∧ ¬ Yes z then 0 else v) := by
    unfold Yes
    grind
  apply cancel
  each_choice c <;> each_choice f <;> settle <;> omega
theorem failureCap_fixed : Fixes failureCap Own.failureLimit := by inputs t p l; each_choice l <;> law [Own.failureLimit]
theorem nonconform_fixed : Fixes nonconform.rule Own.nonconforming := by inputs x; law [Own.nonconforming]

theorem pension_fixed : Fixes pension Own.pension := by inputs p k r q; each_choice k <;> each_choice r <;> fraction [Own.pension]
theorem rail1Employee_fixed : Fixes rail1Employee Own.railEmployee := by inputs w y t; each_choice t <;> law [Own.railEmployee]
theorem rail1Employer_fixed : Fixes rail1Employer Own.railEmployer := by inputs w y t; each_choice t <;> law [Own.railEmployer]
theorem rail2_fixed : Fixes rail2 Own.railTier2 := by inputs w y p t; each_choice p <;> each_choice t <;> law [Own.railTier2]
theorem houseWages_fixed : Fixes houseWages Own.householdWages := by inputs w t; each_choice t <;> law [Own.householdWages]
theorem houseFuta_fixed : Fixes houseFuta Own.householdFuta := by inputs a b; law [Own.householdFuta]

theorem smallInsurer_fixed : Fixes smallInsurer Own.smallInsurer := by
  inputs t i p e y keeping corporate
  known FederalIncome.corporate_fixed
  unfold Own.smallInsurer; each_choice e <;> each_choice y <;> settle <;> grind
theorem imputed_fixed : Fixes imputed Own.imputed := by inputs n c; law [Own.imputed]
theorem baseIncome_fixed : Fixes baseIncome Own.baseYearIncome := by inputs n m p e; law [Own.baseYearIncome]
theorem electPay_fixed : Fixes electPay Own.fiscalYearPayment := by inputs n d e; each_choice e <;> law [Own.fiscalYearPayment]
theorem branchAmount_fixed : Fixes branchAmount Own.dividendEquivalent := by inputs e s f a; law [Own.dividendEquivalent]
theorem branch_fixed : Fixes branch Own.branchTax := by
  inputs e s f a t keeping branchAmount
  known branchAmount_fixed
  plain [Own.branchTax]
theorem shipping_fixed : Fixes shipping.rule Own.shipping := by inputs x; law [Own.shipping]
theorem reit_fixed : Fixes reit Own.reit := by inputs o g s d l x; fraction [Own.reit]
theorem fund_fixed : Fixes fund Own.fund := by inputs o g s d l x n; fraction [Own.fund]
theorem importedSubstance_fixed : Fixes importedSubstance.rule Own.importedSubstance := by inputs x; law [Own.importedSubstance]
theorem procurement_fixed : Fixes procurement.rule Own.procurement := by inputs x; law [Own.procurement]

theorem mpf_fixed : Fixes mpf Own.merchandise := by inputs v y m e; each_choice e <;> each_choice y <;> each_choice m <;> law [Own.merchandise]
theorem informal_fixed : Fixes informal Own.informal := by inputs y h e; each_choice e <;> each_choice y <;> each_choice h <;> decide

/-- The rule for 2026 counts wages in units of $100. -/
private theorem hundreds {m n w r r' : Int} (hr : r = 1000 * r') (hn : 0 ≤ n) :
    (if n ≤ 25 then if w * 10 ≤ 3410000 / 10000 * 2 then
      roundHalfUp (m * r * max 0 (15 * (3410000 / 10000) - max 0 (n - 10) * (3410000 / 10000) - 15 * max 0 (w * 10 - 3410000 / 10000))) (100000 * (15 * max 1 (3410000 / 10000)))
      else 0 else 0) =
    if n > 25 ∨ 100000 * w > 2 * 3410000 then 0
    else roundHalfUp (r' * m * max 0 (15 * 3410000 - (max 0 (n - 10) * 3410000 + 15 * max 0 (100000 * w - 3410000)))) (100 * (15 * 3410000)) := by
  subst hr
  rw [show max 0 (15 * 3410000 - (max 0 (n - 10) * 3410000 + 15 * max 0 (100000 * w - 3410000))) =
    10000 * max 0 (15 * (3410000 / 10000) - max 0 (n - 10) * (3410000 / 10000) - 15 * max 0 (w * 10 - 3410000 / 10000)) by omega]
  generalize max 0 (15 * (3410000 / 10000) - max 0 (n - 10) * (3410000 / 10000) - 15 * max 0 (w * 10 - 3410000 / 10000)) = left
  rw [show roundHalfUp (m * (1000 * r') * left) (100000 * (15 * max 1 (3410000 / 10000))) = roundHalfUp (r' * m * (10000 * left)) (100 * (15 * 3410000)) from
    round_scale (by decide) (by decide) (by simp only [show max 1 (3410000 / 10000 : Int) = 341 from rfl]; grind)]
  repeat' split
  all_goals omega
/-- The rule for 2027 counts wages in units of 4 cents. -/
private theorem fourCentUnits {m n w r r' : Int} (hr : r = 1000 * r') (h5 : r / 5000 * 5 = r') (hn : 0 ≤ n) (hw : 0 ≤ w) :
    roundHalfUp (m * (r / 5000) * max 0 (15 * (3516204 / 4) - max 0 (n - 10) * (3516204 / 4) - 15 * max 0 (w * 25000 - 3516204 / 4)))
      (max 1 (100000 / 5000) * (15 * max 1 (3516204 / 4))) =
    if n > 25 ∨ 100000 * w > 2 * 3516204 then 0
    else roundHalfUp (r' * m * max 0 (15 * 3516204 - (max 0 (n - 10) * 3516204 + 15 * max 0 (100000 * w - 3516204)))) (100 * (15 * 3516204)) := by
  rw [show max 0 (15 * 3516204 - (max 0 (n - 10) * 3516204 + 15 * max 0 (100000 * w - 3516204))) =
    4 * max 0 (15 * (3516204 / 4) - max 0 (n - 10) * (3516204 / 4) - 15 * max 0 (w * 25000 - 3516204 / 4)) by omega]
  split
  · rw [show max 0 (15 * (3516204 / 4) - max 0 (n - 10) * (3516204 / 4) - 15 * max 0 (w * 25000 - 3516204 / 4)) = 0 by omega, Int.mul_zero]; decide
  · generalize max 0 (15 * (3516204 / 4) - max 0 (n - 10) * (3516204 / 4) - 15 * max 0 (w * 25000 - 3516204 / 4)) = left
    generalize r / 5000 = q at *
    subst h5
    exact round_scale (by decide) (by decide) (by simp only [show max 1 (3516204 / 4 : Int) = 879051 from rfl, show max 1 (100000 / 5000 : Int) = 20 from rfl]; grind)
theorem healthCredit_fixed : Fixes healthCredit Own.healthCredit := by
  inputs p l n w x y a b
  plain [Own.healthCredit]
  each_choice y <;> each_choice x <;> settle <;>
    first | rw [hundreds (r' := 50) (by decide) n_lo] | rw [hundreds (r' := 35) (by decide) n_lo]
          | rw [fourCentUnits (r' := 50) (by decide) (by decide) n_lo w_lo] | rw [fourCentUnits (r' := 35) (by decide) (by decide) n_lo w_lo]
theorem startupCredit_fixed : Fixes startupCredit Own.startupCredit := by
  inputs c n l b t m p
  unfold Own.startupCredit
  generalize max b (if t = 1 then n else if m = 1 then min n p else n) = size
  law
theorem leaveCredit_fixed : Fixes leaveCredit Own.leaveCredit := by
  inputs w p n x
  unfold Own.leaveCredit; rw [halfUp_eq (by decide), upTo_eq, upTo_eq]
  have e : (if x = 1 then w else min w n) = if Yes x then w else min w n := rfl
  rw [e]; generalize (if Yes x then w else min w n) = c
  by_cases h : 50 ≤ p
  · rw [if_pos h, if_neg (by omega), show min (12500 + (p - 50) * 250) 25000 = 10 * min (1250 + 25 * (p - 50)) 2500 by omega]
    exact round_scale (by decide) (by decide) (by grind)
  · rw [if_neg h, if_pos (by omega), Int.mul_zero]; rfl
theorem careCredit_fixed : Fixes careCredit Own.childCareCredit := by inputs c r a y; each_choice y <;> law [Own.childCareCredit]
theorem contributionCredit_fixed : Fixes contribCredit Own.contributionCredit := by
  inputs c y n w b
  unfold Own.contributionCredit
  by_cases hb : b ≤ 100
  case neg => simp only [if_neg hb]
  simp only [if_pos hb]
  simp only [excess_eq, upTo_eq]
  by_cases hw : w ≤ 11000000
  · rw [ite_eq_left hw, halfUp_eq (by decide)]
    have share : (if y ≤ 2 then 100000 else if y = 3 then 75000 else if y = 4 then 50000 else if y = 5 then 25000 else (0 : Int)) / 1000 =
        line (y - 1) [100, 100, 75, 50, 25] := by
      simp only [line]
      (repeat' split) <;> omega
    rw [share]
    split
    · rename_i h
      rcases h with h | h | h
      · omega
      · have hz : line (y - 1) [100, 100, 75, 50, 25] = 0 := by simp only [line]; (repeat' split) <;> omega
        rw [hz, Int.mul_zero, show min (0:Int) (100000 * 100) = 0 by decide, Int.zero_mul]
        rfl
      · rw [show max 0 (100 - max 0 (n - 50) * (2000 / 1000)) = 0 by omega, Int.mul_zero]
        rfl
    · rw [Int.mul_comm 2]; rfl
  · rw [ite_eq_right hw, ite_eq_left (by omega)]

theorem dutyCredit_fixed : Fixes dutyCredit Own.dutyCredit := by inputs p; law [Own.dutyCredit]
theorem research_fixed : Fixes research Own.researchCredit := by inputs e f r; fraction [Own.researchCredit]
theorem researchSimple_fixed : Fixes researchSimple Own.researchSimple := by inputs e a b c; law [Own.researchSimple]
theorem giftAfterFloor_fixed : Fixes giftAfterFloor Own.giftAfterFloor := by inputs g b; law [Own.giftAfterFloor]

end Agreement.FederalSpecial
