import Agreement.Basic
import TaxKernel.Federal.Income
/-! Federal income taxes of businesses and owners: our own restatement of the Code and of Rev. Proc. 2025-32 and 2025-26, in plain numbers for 2026.
Filing status: 0 single, 1 married filing jointly, 2 head of household, 3 married filing separately. -/
namespace Agreement.FederalIncome
open TaxKernel TaxKernel.Federal Spec

/-- IRC 11(b): "21 percent of taxable income". A loss is not taxable income. -/
def Own.corporate (taxableIncome : Int) : Int := if taxableIncome ≤ 0 then 0 else percentOf taxableIncome 21000
/-- IRC 4501(a): "1 percent of the fair market value of any stock ... repurchased"; (c)(3): "reduced by the fair market value of any stock issued"; (e)(3): not if the repurchased stock "does not
exceed $1,000,000". -/
def Own.buyback (repurchased issued : Int) : Int := if repurchased ≤ 1000000 * 100 then 0 else roundHalfUp (excess repurchased issued) 100
/-- IRC 531: "20 percent of the accumulated taxable income". -/
def Own.accumulated (income : Int) : Int := roundHalfUp income 5
/-- IRC 541: "20 percent of the undistributed personal holding company income". -/
def Own.holding (income : Int) : Int := roundHalfUp income 5
/-- IRC 172(a)(2)(B): the lesser of the carryforward and "80 percent of the excess (if any) of ... taxable income computed without regard to the deductions under this section". -/
def Own.nol (income carryforward : Int) : Int := upTo carryforward (percentOf (excess income 0) 80000)
/-- IRC 163(j)(1): the deduction "shall not exceed the sum of" (A) business interest income, (B) "30 percent of the adjusted taxable income", which "shall not be less than zero",
and (C) floor plan financing interest. (3): not for a taxpayer "other than a tax shelter" whose average receipts do not exceed $32,000,000 (448(c), Rev. Proc. 2025-32 sec. 4.30). -/
def Own.interest (interestPaid interestIncome adjustedIncome floorPlan averageReceipts taxShelter : Int) : Int :=
  if ¬ Yes taxShelter ∧ averageReceipts ≤ 32000000 * 100 then interestPaid else
  upTo interestPaid (interestIncome + percentOf (atLeast adjustedIncome 0) 30000 + floorPlan)
/-- IRC 170(b)(2)(A): gifts are deductible to the extent that the total (i) "exceeds 1 percent of the taxpayer's taxable income" and (ii) "does not exceed 10 percent" of it. -/
def Own.gifts (gifts income : Int) : Int :=
  let base := atLeast income 0
  slice gifts (percentOf base 1000) (percentOf base 10000)
/-- IRC 179(b), Rev. Proc. 2025-32 sec. 4.24: (1) the cost "cannot exceed $2,560,000"; (2) this limit is reduced (not below zero) by the amount by which the cost "exceeds $4,090,000";
(3) not more than the taxable income of the business; what that held back in earlier years is added to the cost. (5): of a sport utility vehicle not more than $32,000. (a), (c): the
taxpayer elects which cost to deduct. -/
def Own.section179 (cost businessIncome notElected suv1 suv2 suv3 carryover : Int) : Int :=
  let dollarLimit := excess 256000000 (excess cost 409000000)
  let suvAbove := excess suv1 3200000 + excess suv2 3200000 + excess suv3 3200000
  let counted := excess (cost - notElected) suvAbove + carryover
  atLeast (upTo (upTo counted dollarLimit) businessIncome) 0

/-- Rev. Proc. 2025-32 sec. 4.01, Table 3, single, as rates on slices of taxable income. All four tables in 1/100,000 cent. -/
def Own.single (x : Int) : Int := brackets x [(0, 10000), (1240000, 12000), (5040000, 22000), (10570000, 24000), (20177500, 32000), (25622500, 35000), (64060000, 37000)]
/-- Table 1, joint returns and surviving spouses. -/
def Own.joint (x : Int) : Int := brackets x [(0, 10000), (2480000, 12000), (10080000, 22000), (21140000, 24000), (40355000, 32000), (51245000, 35000), (76870000, 37000)]
/-- Table 2, heads of household. -/
def Own.head (x : Int) : Int := brackets x [(0, 10000), (1770000, 12000), (6745000, 22000), (10570000, 24000), (20175000, 32000), (25620000, 35000), (64060000, 37000)]
/-- Table 4, married filing separately. -/
def Own.separate (x : Int) : Int := brackets x [(0, 10000), (1240000, 12000), (5040000, 22000), (10570000, 24000), (20177500, 32000), (25622500, 35000), (38435000, 37000)]
def Own.schedule (taxableIncome status : Int) : Int :=
  if status = 1 then Own.joint taxableIncome else if status = 2 then Own.head taxableIncome else if status = 3 then Own.separate taxableIncome else Own.single taxableIncome
def Own.individual (taxableIncome status : Int) : Int := roundHalfUp (Own.schedule taxableIncome status) 100000
/-- Rev. Proc. 2025-32 sec. 4.14: single $16,100, joint $32,200, head of household $24,150, separate $16,100. IRC 63(c)(5): for a dependent not more than the greater of $1,350 or $450 plus
earned income. (f): for each of age 65 and blindness $1,650 more, $2,050 if the person "is not married and is not a surviving spouse". (c)(6)(A): zero for "a married individual filing a separate return
where either spouse itemizes deductions". -/
def Own.standardDeduction (status spouseItemizes additions dependent earnedIncome : Int) : Int :=
  if status = 3 ∧ Yes spouseItemizes then 0 else
  let basic := line status [1610000, 3220000, 2415000, 1610000]
  let limited := if Yes dependent then upTo basic (atLeast (45000 + earnedIncome) 135000) else basic
  limited + additions * line status [205000, 165000, 205000, 165000]
/-- Rev. Proc. 2025-32 sec. 4.26, for 2026: joint $403,500, separate $201,775, "All Other Returns $201,750". Rev. Proc. 2026-35 sec. 3.28, for 2027 (year 1): $416,600, $208,325, $208,300. -/
def Own.qbiThreshold (status year : Int) : Int :=
  if year = 1 then line status [20830000, 41660000, 20830000, 20832500] else line status [20175000, 40350000, 20175000, 20177500]

/-- IRC 4980H(c)(2)(E): full-time employees plus the hours of the others divided "by 120", averaged over 12 months; 26 CFR 54.4980H-2(b)(1): "rounded to the next lowest whole number".
(c)(2): the employer "may round the number of FTEs for each calendar month to the nearest one hundredth"; then the rounded months count. Twelve roundings move the year by at most 12 x 0.005 = 0.06, or 7.2 hours; a sum outside of that is no sum of rounded months.
All in hundredths of an hour. -/
def Own.employeeHours (fullTimeMonths partTimeHours rounds roundedEquivalents : Int) : Int :=
  12000 * fullTimeMonths + if Yes rounds then atLeast (upTo (120 * roundedEquivalents) (100 * partTimeHours + 720)) (100 * partTimeHours - 720) else 100 * partTimeHours
def Own.averageEmployees (fullTimeMonths partTimeHours rounds roundedEquivalents : Int) : Int := cutOff (Own.employeeHours fullTimeMonths partTimeHours rounds roundedEquivalents) (12000 * 12)
/-- IRC 4980H(c)(2)(A): "an average of at least 50 full-time employees": 50 x 12 months x 120 hours x 100. (B): not if the workforce exceeds 50 "for 120 days or fewer" and those in excess are seasonal. -/
def Own.isLarge (fullTimeMonths partTimeHours rounds roundedEquivalents seasonalOnly : Int) : Int :=
  if ¬ Yes seasonalOnly ∧ Own.employeeHours fullTimeMonths partTimeHours rounds roundedEquivalents ≥ 7200000 then 1 else 0
/-- IRC 4980H(a), (c)(1): each month, one twelfth of the yearly amount for each full-time employee, whose number "shall be reduced by 30". $3,340 for 2026 (year 0, Rev. Proc. 2025-26) and
$3,780 for 2027 (year 1, Rev. Proc. 2026-22). -/
def Own.noCoverage (fullTime year : Int) : Int := roundHalfUp (line year [334000, 378000] * excess fullTime 30) 12
/-- IRC 4980H(b)(1): one twelfth of $5,010 (2026) or $5,670 (2027) for each employee with a credit; (b)(2): never more than the payment under (a). -/
def Own.inadequateCoverage (fullTime credited year : Int) : Int := upTo (roundHalfUp (line year [501000, 567000] * credited) 12) (Own.noCoverage fullTime year)
/-- IRC 6656(b)(1)(A): "2 percent if the failure is for not more than 5 days", "5 percent if ... more than 5 days but not more than 15 days", "10 percent if ... more than 15 days". (B): "15 percent" if not deposited 10 days after the first notice or on the day of a
demand for immediate payment. Pub. 15, sec. 11: 10 percent for amounts "paid directly to the IRS, or paid with your tax return". -/
def Own.lateDeposit (deposit daysLate afterNotice paidDirectly : Int) : Int :=
  if Yes afterNotice then roundHalfUp (15 * deposit) 100
  else if Yes paidDirectly then roundHalfUp (10 * deposit) 100
  else if daysLate = 0 then 0
  else if daysLate ≤ 5 then roundHalfUp (2 * deposit) 100
  else if daysLate ≤ 15 then roundHalfUp (5 * deposit) 100
  else roundHalfUp (10 * deposit) 100

theorem corporate_fixed : Fixes corporate Own.corporate := by inputs i; law [Own.corporate]
theorem buyback_fixed : Fixes buyback Own.buyback := by inputs x i; law [Own.buyback]
theorem accumulated_fixed : Fixes accumulated.rule Own.accumulated := by inputs x; law [Own.accumulated]
theorem holding_fixed : Fixes holding.rule Own.holding := by inputs x; law [Own.holding]
theorem nol_fixed : Fixes nol Own.nol := by inputs i c; law [Own.nol]
theorem interest_fixed : Fixes interest Own.interest := by inputs p i a f r s; each_choice s <;> law [Own.interest]
theorem gifts_fixed : Fixes gifts Own.gifts := by inputs g i; law [Own.gifts]
theorem s179_fixed : Fixes s179 Own.section179 := by
  inputs c b n x y z u; plain [Own.section179]; omega
theorem single_eq (x : Int) (h : 0 ≤ x) : incomeSingle.run [x] = Own.single x := by
  rw [income_single x h]; simp only [Own.single, brackets, Spec.slice, excess, upTo, Federal.slice]; omega
theorem joint_eq (x : Int) (h : 0 ≤ x) : incomeMfj.run [x] = Own.joint x := by
  rw [income_mfj x h]; simp only [Own.joint, brackets, Spec.slice, excess, upTo, Federal.slice]; omega
theorem head_eq (x : Int) (h : 0 ≤ x) : incomeHoh.run [x] = Own.head x := by
  rw [income_hoh x h]; simp only [Own.head, brackets, Spec.slice, excess, upTo, Federal.slice]; omega
theorem separate_eq (x : Int) (h : 0 ≤ x) : incomeMfs.run [x] = Own.separate x := by
  rw [income_mfs x h]; simp only [Own.separate, brackets, Spec.slice, excess, upTo, Federal.slice]; omega
theorem schedule_eq (x st : Int) (h : 0 ≤ x) : tableSpec x st = Own.schedule x st := by
  unfold tableSpec Own.schedule; rw [single_eq x h, joint_eq x h, head_eq x h, separate_eq x h]
theorem individual_fixed : Fixes individual Own.individual := fixes fun x hx _ s _ _ => by
  have := near (individual_correct x s hx); rwa [schedule_eq x s hx] at this
theorem standardDeduction_fixed : Fixes standardDeduction Own.standardDeduction := by
  inputs s i a d e; each_choice s <;> each_choice i <;> each_choice d <;> law [Own.standardDeduction]
theorem qbiThreshold_fixed : Fixes qbiThreshold Own.qbiThreshold := by inputs s y; each_choice s <;> each_choice y <;> decide
theorem aleSize_fixed : Fixes aleSize Own.averageEmployees := by inputs f h r e; each_choice r <;> law [Own.averageEmployees, Own.employeeHours]
theorem aleTest_fixed : Fixes aleTest Own.isLarge := by inputs f h r e s; each_choice r <;> each_choice s <;> law [Own.isLarge, Own.employeeHours]
theorem acaNoOffer_fixed : Fixes acaNoOffer Own.noCoverage := by inputs n y; each_choice y <;> law [Own.noCoverage]
theorem acaOffer_fixed : Fixes acaOffer Own.inadequateCoverage := by inputs n c y; each_choice y <;> law [Own.inadequateCoverage, Own.noCoverage]
theorem lateDeposit_fixed : Fixes lateDeposit Own.lateDeposit := by inputs d n a p; each_choice a <;> each_choice p <;> law [Own.lateDeposit]

end Agreement.FederalIncome
