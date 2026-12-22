import Agreement.Federal.Income
import TaxKernel.Federal.Business
/-! Federal taxes of owners, S corporations, large corporations, employers and payments to foreign persons: our own restatement in plain numbers for 2026.
Filing status: 0 single, 1 married filing jointly, 2 head of household, 3 married filing separately. Yes is 1, no is 0. -/
namespace Agreement.FederalBusiness
open TaxKernel TaxKernel.Federal Spec
open FederalIncome (Own.schedule)

/-! ## Owners -/

/-- IRC 3101(b)(2), 1401(b)(2)(A): "0.9 percent" of wages, and of self-employment income, above $250,000 joint, half of that separate, $200,000 otherwise.
1401(b)(2)(B): for self-employment income the threshold is "reduced (but not below zero)" by the wages. 1402(b)(2): net earnings that "are less than $400" are no self-employment income.
3201(a), Form 8959 Part III: railroad pay bears the same tax above the same threshold, counted on its own. -/
def Own.additionalMedicare (wages netEarnings status railroadPay : Int) : Int :=
  let threshold := line status [20000000, 25000000, 20000000, 12500000]
  let seIncome := if netEarnings < 400 * 100 then 0 else netEarnings
  roundHalfUp (9 * (excess wages threshold + excess seIncome (excess threshold wages) + excess railroadPay threshold)) 1000
/-- IRC 1411(a), (b): "3.8 percent of the lesser of" net investment income or modified adjusted gross income above $250,000 joint, half of that separate, $200,000 otherwise.
Status 4 is an estate or trust: above the start of its highest bracket, $16,000. -/
def Own.netInvestment (investmentIncome adjustedIncome status : Int) : Int :=
  roundHalfUp (38 * upTo investmentIncome (excess adjustedIncome (line status [20000000, 25000000, 20000000, 12500000, 1600000]))) 1000

/-- Rev. Proc. 2025-32 sec. 4.03, "Maximum Zero Rate Amount": single $49,450, joint $98,900, head of household $66,200, separate $49,450. -/
def Own.zeroRateMax (status : Int) : Int := line status [4945000, 9890000, 6620000, 4945000]
/-- "Maximum 15-percent Rate Amount": $545,500, $613,700, $579,600, $306,850. -/
def Own.middleRateMax (status : Int) : Int := line status [54550000, 61370000, 57960000, 30685000]
/-- IRC 1(h)(1), for gain that is all long-term gain or qualified dividends taxed at the general rates. The tax "shall not exceed the sum of" (A) the ordinary tax on the other income,
(B) 0 percent of the gain up to the zero rate amount, (C) 15 percent of the gain up to the 15 percent rate amount, (D) 20 percent of the rest. -/
def Own.withGains (taxableIncome gain status : Int) : Int :=
  let taxedGain := upTo gain taxableIncome
  let other := excess taxableIncome gain
  let atZero := upTo taxedGain (excess (Own.zeroRateMax status) other)
  let atMiddle := upTo (taxedGain - atZero) (excess (Own.middleRateMax status) (other + atZero))
  let atHigh := taxedGain - atZero - atMiddle
  roundHalfUp (upTo (Own.schedule taxableIncome status) (Own.schedule other status + 15000 * atMiddle + 20000 * atHigh)) 100000

/-- IRC 55(b)(1), (d), Rev. Proc. 2025-32 sec. 4.10: twice the "taxable excess", so that half cents are whole numbers.
Exemption $90,100, joint $140,200, separate $70,100. (d)(2), (d)(4): reduced "(but not below zero)" by 50 percent of the income above $500,000, joint $1,000,000. For separate filers income is
first increased by "the lesser of" 50 percent of the excess over the income "for which the exemption amount ... is zero", or the exemption. -/
def Own.amtTwiceExcess (income status : Int) : Int :=
  let exemption := line status [9010000, 14020000, 9010000, 7010000]
  let phaseOutFrom := line status [50000000, 100000000, 50000000, 50000000]
  let twiceExemptionLeft := excess (2 * exemption) (excess income phaseOutFrom)
  let goneAt := phaseOutFrom + 2 * exemption
  let twiceAdded := if status = 3 then upTo (2 * exemption) (excess income goneAt) else 0
  excess (2 * income + twiceAdded) twiceExemptionLeft
/-- IRC 55(b)(1)(A): "26 percent of so much of the taxable excess as does not exceed" $244,500 (separate $122,250) and 28 percent of the rest; less the foreign tax credit.
55(a): the tax is the excess of this over the regular tax. -/
def Own.individualAmt (income regularTax foreignCredit status : Int) : Int :=
  let highFrom := line status [24450000, 24450000, 24450000, 12225000]
  let tentative := brackets (Own.amtTwiceExcess income status) [(0, 26000), (2 * highFrom, 28000)]
  roundHalfUp (excess tentative (2 * 100000 * (foreignCredit + regularTax))) (2 * 100000)

/-- IRC 199A for one business.
(b)(3)(B): in a range of $75,000 (joint $150,000) above the threshold, the wage limit is phased in: 20 percent of the income is reduced by the same share of its excess over the limit as the
share of the range that is used. (b)(2)(B): the limit is the greater of 50 percent of wages, or 25 percent of wages plus 2.5 percent of property.
(d)(3): of a specified service business only "the applicable percentage" of income, wages and property counts, 100 percent less the share of the range that is used.
(c)(2): a loss counts in the next year, not in this one. (b)(1)(B): plus 20 percent of real estate trust dividends and publicly traded partnership income.
(a)(2): not more than 20 percent of taxable income above net capital gain. (i): with $1,000 of income from an active business at least $400; for 2027 (year 1) $1,030 and $415. -/
def Own.qbiFull (businessIncome wages property taxableIncome capitalGain status service active reitIncome year : Int) : Int :=
  let income := atLeast businessIncome 0
  let range := if status = 1 then 15000000 else 7500000
  let used := upTo range (excess taxableIncome (FederalIncome.Own.qbiThreshold status year))
  let counted (x : Int) := if Yes service then roundHalfUp (x * (range - used)) range else x
  let share := 8 * counted income                                                                        -- 20 percent, in fortieths
  let limit := atLeast (20 * counted wages) (10 * counted wages + counted property)                       -- in fortieths
  let component := roundHalfUp (excess (share * range) (used * excess share limit)) (40 * range)
  let deduction := upTo (component + roundHalfUp (atLeast reitIncome 0) 5) (roundHalfUp (excess taxableIncome capitalGain) 5)
  if Yes active ∧ counted income ≥ (if year = 1 then 103000 else 100000) then atLeast deduction (if year = 1 then 41500 else 40000) else deduction

/-! ## S corporations that used to be C corporations -/

/-- IRC 1374(d)(2)(A), (c)(2): the lesser of the recognized built-in gains less losses and the taxable income, and not more than the unrealized gain at the start less what was taxed before. -/
def Own.builtInTaxed (atStart taxedBefore recognized taxableIncome : Int) : Int :=
  atLeast (upTo (upTo recognized taxableIncome) (excess atStart taxedBefore)) 0
/-- IRC 1374(d)(2)(B): gain not taxed because of the taxable income limit "shall be treated as a recognized built-in gain in the succeeding taxable year". (c)(2): if instead the unrealized gain of
the start, less what was taxed before, is the lowest of the three, all of that gain is used up and nothing is carried. -/
def Own.builtInCarry (atStart taxedBefore recognized taxableIncome : Int) : Int :=
  if excess atStart taxedBefore < atLeast taxableIncome 0 then 0 else excess recognized (atLeast taxableIncome 0)
/-- IRC 1374(b)(1): the highest rate of section 11(b), 21 percent; (b)(2): old operating losses are deducted; (b)(3): old business credits reduce the tax. -/
def Own.builtInTax (atStart taxedBefore recognized taxableIncome losses credits : Int) : Int :=
  excess (percentOf (excess (Own.builtInTaxed atStart taxedBefore recognized taxableIncome) losses) 21000) credits
/-- IRC 1375(b)(1)(A): the part of net passive income that "bears the same ratio" to it as the passive income above 25 percent of gross receipts bears to the passive income:
net x (passive - receipts / 4) / passive. (b)(1)(B): not more than taxable income. (b)(4): recognized built-in gain is not passive income here. -/
def Own.excessPassive (receipts allPassive netPassive taxableIncome builtIn : Int) : Int :=
  let passive := excess allPassive builtIn
  if passive = 0 then 0
  else upTo (roundHalfUp (netPassive * excess (4 * passive) receipts) (4 * passive)) (atLeast taxableIncome 0)
/-- IRC 1375(a): a tax at the highest rate of section 11(b) on it, only if the corporation has accumulated earnings from its years as a C corporation. -/
def Own.passiveTax (receipts passive netPassive taxableIncome builtIn hasOldEarnings : Int) : Int :=
  if Yes hasOldEarnings then percentOf (Own.excessPassive receipts passive netPassive taxableIncome builtIn) 21000 else 0

/-! ## Large corporations and other entities -/

/-- IRC 59(k)(1)(B): average income of three years "exceeds $1,000,000,000"; for a member of a foreign-parented group also: its own average "is $100,000,000 or more". -/
def Own.camtTest (group3Years foreignParent own3Years : Int) : Int :=
  if group3Years > 3 * 100000000000 ∧ (Yes foreignParent → own3Years ≥ 3 * 10000000000) then 1 else 0
/-- IRC 55(b)(2)(A): "15 percent of the adjusted financial statement income" less the foreign tax credit; 55(a)(2): in excess of the regular tax plus the tax of section 59A. -/
def Own.camt (income foreignCredit regularTax baseErosionTax : Int) : Int :=
  excess (percentOf (atLeast income 0) 15000 - foreignCredit) (regularTax + baseErosionTax)
/-- IRC 59A(e)(1): average receipts of three years "at least $500,000,000" and base erosion benefits of 3 percent (banks 2 percent) of deductions or more. Without benefits there is no
percentage to compare, and no tax. -/
def Own.beatTest (receipts3Years benefits deductions bank : Int) : Int :=
  if receipts3Years ≥ 3 * 50000000000 ∧ benefits > 0 ∧ 100 * benefits ≥ (if Yes bank then 2 else 3) * deductions then 1 else 0
/-- IRC 59A(b)(1): 10.5 percent (banks one point more) of modified taxable income, over the regular tax "reduced (but not below zero) by the excess (if any)" of credits over the sum of
the research credit and the other listed credits, these "not in excess of 80 percent of the lesser of" (I) their amount and (II) this tax figured without them. -/
def Own.beat (modifiedIncome regularTax credits research other bank : Int) : Int :=
  let minimum := percentOf (atLeast modifiedIncome 0) (if Yes bank then 11500 else 10500)
  let taxIfKept (kept : Int) := excess minimum (excess regularTax (excess credits kept))
  taxIfKept (research + percentOf (upTo other (taxIfKept research)) 80000)

/-- IRC 168(k)(1)(A), (a) as amended for property acquired after January 19, 2025: 100 percent of the basis that section 179 leaves. -/
def Own.bonus (cost section179 : Int) : Int := excess cost section179
/-- IRC 461(l)(3)(A), Rev. Proc. 2025-32 sec. 4.31: business deductions over the sum of business income and $256,000, joint $512,000. -/
def Own.excessLoss (deductions income joint : Int) : Int := excess deductions (income + if Yes joint then 51200000 else 25600000)
/-- IRC 511(a)(1), 512(a)(6): each business figured on its own, none below zero; (b)(12): "a specific deduction of $1,000"; 21 percent. -/
def Own.ubit (income1 income2 income3 : Int) : Int := percentOf (excess (atLeast income1 0 + atLeast income2 0 + atLeast income3 0) 100000) 21000

/-! ## Employers -/

/-- IRC 45B(b)(1): the employer's 1.45 percent, and 6.2 percent as far as the tips are under the Social Security base, on tips except those needed to bring pay to the minimum wage:
$5.15 an hour for food and drink, $7.25 for hair, nail, skin and body care. Hours in hundredths. The needed tips are taken first from those above the base. -/
def Own.tipCredit (tips wages hours service tipsUnderBase : Int) : Int :=
  let neededTips := excess ((if service = 0 then 515 else 725) * hours) (100 * wages)          -- in 1/100 cent
  let creditable := excess (100 * tips) neededTips
  roundHalfUp (145 * creditable + 620 * upTo creditable (100 * tipsUnderBase)) (100 * 10000)
/-- IRC 4375, 4376: $3.47, $3.84 or $4.05 for each covered life, by the date on which the plan year ends. Lives in hundredths. -/
def Own.planFee (lives yearEnd : Int) : Int := roundHalfUp (lives * line yearEnd [347, 384, 405]) 100
/-- IRC 3509(a): "1.5 percent of the wages" and "20 percent" of the employee's share of Social Security (6.2, up to $184,500), Medicare (1.45) and Additional Medicare tax (0.9 above
$200,000), (b): 3 and 40 percent if no Form 1099 was filed, unless for "reasonable cause and not willful neglect"; section 3111: the employer's own 6.2 and 1.45 percent in full. In 1/10,000,000 cent. -/
def Own.misclassified (wages filed1099 excused : Int) : Int :=
  let incomeRate := if Yes filed1099 ∨ Yes excused then 15 else 30
  let share := if Yes filed1099 ∨ Yes excused then 20 else 40
  let employee := 6200 * upTo wages 18450000 + 1450 * wages + 900 * excess wages 20000000
  let employer := 6200 * upTo wages 18450000 + 1450 * wages
  roundHalfUp (incomeRate * wages * 10000 + share * employee + 100 * employer) (100 * 100000)
/-- Pub. 15-T (2026), Withholding Adjustment for Nonresident Alien Employees. Table 1 is for Forms W-4 of 2019 or earlier, Table 2 for 2020 or later. Rows: weekly, biweekly,
semimonthly, monthly, quarterly, semiannually, annually, and "daily or miscellaneous (each day of the payroll period)". -/
def Own.alienAddOn (period form days : Int) : Int :=
  let amount := line period (if form = 0 then [22690, 45380, 49170, 98330, 295000, 590000, 1180000, 4540] else [30960, 61920, 67080, 134170, 402500, 805000, 1610000, 6190])
  if period = 7 then amount * days else amount
/-- IRC 3402(q)(1), (3): 24 percent of winnings less the wager, if "more than $5,000"; for bets other than lotteries, sweepstakes and pools also "at least 300 times as large as the amount
wagered". -/
def Own.gambling (winnings bet kind : Int) : Int :=
  let proceeds := excess winnings bet
  if proceeds > 500000 ∧ (kind = 1 → proceeds ≥ 300 * bet) then roundHalfUp (24 * proceeds) 100 else 0
/-- Form 940 line 10 worksheet; IRC 3302(a), (b): the full credit is 5.4 percent of FUTA wages. Allowed are the state tax paid on time, the credit for a state rate below 5.4 percent, and
"90 percent" of what was paid late, up to the credit still open. What remains is added to the tax. In 1/100,000 cent, rates in 1/1000 percent. -/
def Own.futaAdjust (futaWages stateWages stateRate paidOnTime paidLate : Int) : Int :=
  let stillOpen := excess (5400 * futaWages) (100000 * paidOnTime + stateWages * excess 5400 stateRate)
  let countedLate := upTo (100000 * paidLate) stillOpen
  roundHalfUp (10 * stillOpen - 9 * countedLate) (10 * 100000)
/-- Form 940: line 8, 0.6 percent of wages. Line 9: if all wages were exempt from state tax (choice 1), 5.4 percent more. Line 10: the worksheet (choice 2). -/
def Own.futaYear (futaWages stateWages stateRate paidOnTime paidLate situation : Int) : Int :=
  roundHalfUp (6 * futaWages) 1000 +
    line situation [0, roundHalfUp (54 * futaWages) 1000, Own.futaAdjust futaWages stateWages stateRate paidOnTime paidLate]
/-- IRC 3121(a)(8)(B): taxed if cash pay of the worker "is $150 or more" or the farm's expenditures for labor "equal or exceed $2,500"; the second test does not apply to hand harvest
workers of the exception. (b)(3)(A): work "performed by a child under the age of 18 in the employ of his father or mother" is no employment. -/
def Own.farmTest (workerCash farmTotal handHarvest ownChild : Int) : Int :=
  if Yes ownChild then 0 else
  if workerCash ≥ 15000 ∨ (¬ Yes handHarvest ∧ farmTotal ≥ 250000) then 1 else 0
/-- 26 CFR 31.6302-1(b)(2), (3): semiweekly if the lookback period had "more than $50,000", or once $100,000 was reached on a day. -/
def Own.semiweekly (lookbackTax largestDay : Int) : Int := if lookbackTax > 5000000 ∨ largestDay ≥ 10000000 then 1 else 0
/-- 26 CFR 31.6302-1(c)(3): "$100,000 or more" must be deposited the next day. -/
def Own.nextDay (accumulated : Int) : Int := if accumulated ≥ 10000000 then 1 else 0
/-- 26 CFR 31.6302-1(f)(4): no deposits needed if this quarter or the one before "is less than $2,500" and there was no next-day obligation. -/
def Own.withReturn (thisQuarter lastQuarter nextDay : Int) : Int :=
  if ¬ Yes nextDay ∧ (thisQuarter < 250000 ∨ lastQuarter < 250000) then 1 else 0
/-- 26 CFR 31.6302-1(f)(1)(i): "the greater of $100 or 2 percent" of the deposit due. -/
def Own.shortfall (depositDue : Int) : Int := atLeast (roundHalfUp (2 * depositDue) 100) 10000

/-! ## Payments to foreign persons -/

/-- IRC 1441(a): "30 percent"; payee 1: a treaty rate, if lower; payee 2, foreign private foundation, IRC 1443(b): "4 percent"; payee 3, certain scholarships, 1441(b): "14 percent". Treaty rate in 1/1000 percent. -/
def Own.foreignPayment (payment payee treatyRate : Int) : Int :=
  percentOf payment (line payee [30000, upTo treatyRate 30000, 4000, 14000])
/-- IRC 1445(a): 15 percent of the amount realized. If the buyer will live there: (b)(5) nothing up to $300,000, (c)(4) 10 percent up to $1,000,000; both limits are for the property as a whole.
26 CFR 1.1445-1(b)(3): of several sellers, only the amounts of the foreign ones are subject to withholding. -/
def Own.ordinarySeller (amountRealized buyerHome domesticPart : Int) : Int :=
  if Yes buyerHome ∧ amountRealized ≤ 30000000 then 0
  else if Yes buyerHome ∧ amountRealized ≤ 100000000 then roundHalfUp (excess amountRealized domesticPart) 10
  else roundHalfUp (15 * excess amountRealized domesticPart) 100
/-- 26 CFR 1.1445-2(d)(3)(i): way 1, foreclosure: the lesser of the ordinary amount and what "accrues to the debtor/transferor"; way 2, deed in lieu of foreclosure: "no withholding is required". -/
def Own.foreignSeller (amountRealized buyerHome domesticPart way toFormerOwner : Int) : Int :=
  line way [Own.ordinarySeller amountRealized buyerHome domesticPart, upTo toFormerOwner (Own.ordinarySeller amountRealized buyerHome domesticPart), 0]
/-- IRC 1446(b)(2): the highest rate, 37 percent for persons and trusts, 21 percent for corporations. -/
def Own.foreignPartner (amount payee : Int) : Int := roundHalfUp (amount * line payee [37, 21]) 100
/-- IRC 1446(f)(1): "10 percent of the amount realized on the disposition". -/
def Own.partnershipSale (amountRealized : Int) : Int := roundHalfUp amountRealized 10

/-! ## Proofs -/

theorem additionalMedicareLiability_fixed : Fixes additionalMedicareLiability Own.additionalMedicare := by
  inputs w s st r; each_choice st <;> law [Own.additionalMedicare]
theorem netInvestment_fixed : Fixes netInvestment Own.netInvestment := by
  inputs i a st; each_choice st <;> law [Own.netInvestment]
theorem withGains_fixed : Fixes withGains Own.withGains := by
  inputs t g st keeping ordinaryScaled
  rw [ordinaryScaled_eval, ordinaryScaled_eval, FederalIncome.schedule_eq _ _ (by omega), FederalIncome.schedule_eq _ _ (by omega)]
  have a := (table_bounds t t st t_lo (by omega)).1
  have b := (table_bounds (max 0 (t - g)) _ st (by omega) (Int.le_refl _)).1
  rw [FederalIncome.schedule_eq _ _ (by omega)] at a b
  plain [Own.withGains]
  rw [show max 0 (t - min g t) = max 0 (t - g) by omega]
  generalize Own.schedule t st = A at *
  generalize Own.schedule (max 0 (t - g)) st = B at *
  have hF : (if st = 1 then (9890000 : Int) else if st = 2 then 6620000 else if st = 3 then 4945000 else 4945000) = Own.zeroRateMax st ∧
      (if st = 1 then (61370000 : Int) else if st = 2 then 57960000 else if st = 3 then 30685000 else 54550000) = Own.middleRateMax st ∧
      0 ≤ Own.zeroRateMax st ∧ Own.zeroRateMax st ≤ Own.middleRateMax st := by each_choice st <;> decide
  rw [hF.1, hF.2.1]
  generalize Own.zeroRateMax st = F at *
  generalize Own.middleRateMax st = G at *
  rw [show max 0 (min t F - max 0 (t - g)) = min (min g t) (max 0 (F - max 0 (t - g))) by omega]
  generalize h : min (min g t) (max 0 (F - max 0 (t - g))) = z at *
  rw [show max 0 (min t G - (max 0 (t - g) + z)) = min (min g t - z) (max 0 (G - (max 0 (t - g) + z))) by omega]
  congr 1; omega
theorem amtExcess_eq (m st : Int) (h : 0 ≤ st) (h' : st ≤ 3) : amtExcess.run [m, st] = Own.amtTwiceExcess m st := by
  rw [amtExcess_correct]
  obtain rfl | rfl | rfl | rfl : st = 0 ∨ st = 1 ∨ st = 2 ∨ st = 3 := by omega
  all_goals plain [Own.amtTwiceExcess, amtExemption, amtPhaseFrom]
  all_goals omega
theorem individualAmt_fixed : Fixes individualAmt Own.individualAmt := by
  inputs m r c st keeping amtExcess
  rw [amtExcess_eq m st st_lo st_hi]
  unfold Own.individualAmt
  have : 0 ≤ Own.amtTwiceExcess m st := by unfold Own.amtTwiceExcess; simp only [excess_eq]; omega
  generalize Own.amtTwiceExcess m st = E at *
  each_choice st <;> plain <;> (congr 1; omega)
set_option maxHeartbeats 1000000 in
theorem qbiFull_fixed : Fixes qbiFull Own.qbiFull := fixes fun q _ _ w _ _ p _ _ t _ _ g _ _ st hs hs' sv hv hv' ac ha ha' r _ _ y hy hy' => by
  show qbiFull.run [q, w, p, t, g, st, sv, ac, r, y] = Own.qbiFull q w p t g st sv ac r y
  have hs : (0 : Int) ≤ st := hs
  have hs' : st ≤ (3 : Int) := hs'
  have hv : (0 : Int) ≤ sv := hv
  have hv' : sv ≤ (1 : Int) := hv'
  have e : qbiThreshold.run [st, y] = FederalIncome.Own.qbiThreshold st y := FederalIncome.qbiThreshold_fixed.at st hs hs' y hy hy'
  have hW := qbiW_pos st
  rw [qbiFull_eval]
  unfold Own.qbiFull qbiPart qbiKept qbiOver qbiTwenty qbiFrom qbiLeast
  rw [e]
  simp only [show (if st = 1 then (15000000 : Int) else 7500000) = qbiW st from rfl, excess_eq, upTo_eq, atLeast_eq, Yes]
  generalize qbiW st = W at *
  generalize FederalIncome.Own.qbiThreshold st y = T
  rw [Int.max_comm q 0]
  generalize max 0 q = q
  generalize hu : min W (max 0 (t - T)) = used
  have hc : ∀ x, halfUp.run [x * (if sv = 1 then max 0 (W - used) else W), W] = if sv = 1 then roundHalfUp (x * (W - used)) W else x := by
    intro x; split
    · rw [halfUp_eq hW, show max 0 (W - used) = W - used by omega]
    · exact halfUp_exact x W hW
  simp only [hc]
  generalize (if sv = 1 then roundHalfUp (q * (W - used)) W else q) = Q
  generalize (if sv = 1 then roundHalfUp (w * (W - used)) W else w) = A
  generalize (if sv = 1 then roundHalfUp (p * (W - used)) W else p) = B
  rw [show max 1 (W * 40) = 40 * W by omega, halfUp_eq (by omega), halfUp_eq (by decide), halfUp_eq (by decide), Int.mul_comm Q 8, Int.mul_comm A 20, Int.mul_comm A 10]
  have tw : ∀ x, roundHalfUp (x * 20000) 100000 = roundHalfUp x 5 := fun x => round_scale (by decide) (by decide) (by omega)
  rw [tw, tw, Int.max_comm r 0]
  generalize roundHalfUp _ (40 * W) = x
  generalize roundHalfUp _ 5 = R
  generalize roundHalfUp _ 5 = L
  clear hW hc hu e tw
  repeat' split
  all_goals omega

theorem builtInRecognized_fixed : Fixes builtInRecognized Own.builtInTaxed := by inputs a b r t; law [Own.builtInTaxed]
theorem builtInCarry_fixed : Fixes builtInCarry Own.builtInCarry := by inputs a b r t; law [Own.builtInCarry]
theorem builtInTax_fixed : Fixes builtInTax Own.builtInTax := by inputs a b r t l c; law [Own.builtInTax, Own.builtInTaxed]
theorem excessPassive_fixed : Fixes excessPassive Own.excessPassive := fixes fun r hr _ q _ _ n hn _ t _ _ b _ _ => by
  show excessPassive.run [r, q, n, t, b] = Own.excessPassive r q n t b
  unfold Own.excessPassive
  generalize hx : excess q b = p
  rw [excess_eq] at hx
  dsimp only
  split
  · rename_i h; subst h
    show min (max 0 t) (halfUp.run [n * max 0 (max 0 (q - b) * (100000 / 25000) - r), max 1 (max 0 (q - b) * (100000 / 25000))]) = 0
    rw [show max 0 (q - b) = 0 by omega]
    have hr : (0 : Int) ≤ r := hr
    rw [show max 0 (0 * (100000 / 25000) - r) = 0 by omega, Int.mul_zero, show halfUp.run [0, max 1 (0 * (100000 / 25000))] = 0 by decide]; omega
  · obtain ⟨x, h, _, _, e, _⟩ := excessPassive_correct r q n t b p (by omega) hr (by omega) hn
    rw [e, near h (by omega), upTo_eq, atLeast_eq, excess_eq]; omega
theorem passiveTax_fixed : Fixes passiveTax Own.passiveTax := by
  inputs r p n t b o keeping excessPassive
  known excessPassive_fixed
  have : 0 ≤ Own.excessPassive r p n t b := by
    unfold Own.excessPassive
    have hq : 0 ≤ excess p b := by rw [excess_eq]; omega
    generalize excess p b = q at *
    dsimp only; split
    · omega
    · have h := Int.mul_nonneg n_lo (show 0 ≤ max 0 (4 * q - r) by omega)
      have := Int.ediv_nonneg (show 0 ≤ 2 * (n * max 0 (4 * q - r)) + 4 * q by omega) (show 0 ≤ 2 * (4 * q) by omega)
      rw [upTo_eq, atLeast_eq, excess_eq]; unfold roundHalfUp; omega
  unfold Own.passiveTax
  generalize Own.excessPassive r p n t b = x at *
  each_choice o <;> law
theorem camtTest_fixed : Fixes camtTest Own.camtTest := by inputs g f o; each_choice f <;> law [Own.camtTest]
theorem camt_fixed : Fixes camt Own.camt := by inputs i c r b; law [Own.camt]
theorem beatTest_fixed : Fixes beatTest Own.beatTest := by inputs r b d k; each_choice k <;> law [Own.beatTest]
theorem beat_fixed : Fixes beat Own.beat := by
  inputs m r c q o k
  each_choice k <;> plain [Own.beat] <;> simp only [Int.max_comm m 0, Int.reduceAdd]
theorem bonus_fixed : Fixes bonus Own.bonus := by inputs c s; law [Own.bonus]
theorem excessLoss_fixed : Fixes excessLoss Own.excessLoss := by inputs d i j; each_choice j <;> law [Own.excessLoss]
theorem ubit_fixed : Fixes ubit Own.ubit := by inputs a b c; law [Own.ubit]

theorem tipCredit_fixed : Fixes tipCredit Own.tipCredit := by inputs t w h s b; each_choice s <;> law [Own.tipCredit]
theorem planFee_fixed : Fixes pcoriFee.rule Own.planFee := by inputs n y; each_choice y <;> law [Own.planFee]
theorem misclassified_fixed : Fixes misclassified Own.misclassified := by inputs w f e; each_choice f <;> each_choice e <;> law [Own.misclassified]
theorem alienAddOn_fixed : Fixes alienAddOn Own.alienAddOn := by inputs p f d; each_choice p <;> each_choice f <;> law [Own.alienAddOn]
theorem gambling_fixed : Fixes gambling Own.gambling := by inputs w b k; each_choice k <;> law [Own.gambling]
theorem futaAdjust_fixed : Fixes futaAdjust Own.futaAdjust := by
  inputs w s r p l
  plain [Own.futaAdjust]
  generalize s * max 0 (5400 - r) = x
  congr 1; omega
theorem futaYear_fixed : Fixes futaYear Own.futaYear := by
  inputs w s r p l c keeping futaAdjust
  known futaAdjust_fixed
  each_choice c <;> law [Own.futaYear]
theorem farmTest_fixed : Fixes farmTest Own.farmTest := by inputs w t h c; each_choice h <;> each_choice c <;> law [Own.farmTest]
theorem semiweekly_fixed : Fixes semiweekly Own.semiweekly := by inputs l d; law [Own.semiweekly]
theorem nextDay_fixed : Fixes nextDay Own.nextDay := by inputs a; law [Own.nextDay]
theorem withReturn_fixed : Fixes withReturn Own.withReturn := by inputs a b n; each_choice n <;> law [Own.withReturn]
theorem shortfall_fixed : Fixes shortfall.rule Own.shortfall := by inputs d; law [Own.shortfall]

theorem fdap_fixed : Fixes fdap Own.foreignPayment := by inputs a p r; each_choice p <;> law [Own.foreignPayment]
theorem firpta_fixed : Fixes firpta Own.foreignSeller := by inputs a h d w o; each_choice h <;> each_choice w <;> law [Own.foreignSeller, Own.ordinarySeller]
theorem partner_fixed : Fixes partner.rule Own.foreignPartner := by inputs a p; each_choice p <;> law [Own.foreignPartner]
theorem interestSale_fixed : Fixes interestSale.rule Own.partnershipSale := by inputs a; law [Own.partnershipSale]

end Agreement.FederalBusiness
