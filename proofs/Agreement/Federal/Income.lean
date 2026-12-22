import Agreement.Basic
import TaxKernel.Federal.Income
/-! Federal income taxes of businesses and owners: our own restatement of the Code and of Rev. Proc. 2025-32 and 2025-26, in plain numbers for 2026.
Filing status: 0 single, 1 married filing jointly, 2 head of household, 3 married filing separately. -/
namespace Agreement.FederalIncome
open TaxKernel TaxKernel.Federal Spec

/-- IRC 11(b): "21 percent of taxable income". A loss is not taxable income. -/
def Own.corporate (taxableIncome : Int) : Int := if taxableIncome ≤ 0 then 0 else percentOf taxableIncome 21000
/-- IRC 4501(a): "1 percent of the fair market value of any stock ... repurchased". -/
def Own.buyback (repurchased : Int) : Int := roundHalfUp repurchased 100
/-- IRC 531: "20 percent of the accumulated taxable income". -/
def Own.accumulated (income : Int) : Int := roundHalfUp income 5
/-- IRC 541: "20 percent of the undistributed personal holding company income". -/
def Own.holding (income : Int) : Int := roundHalfUp income 5
/-- IRC 172(a)(2)(B): the lesser of the carryforward and "80 percent of the excess (if any) of ... taxable income computed without regard to the deductions under this section". -/
def Own.nol (income carryforward : Int) : Int := upTo carryforward (percentOf (excess income 0) 80000)
/-- IRC 163(j)(1): the deduction "shall not exceed the sum of" (A) business interest income, (B) "30 percent of the adjusted taxable income", which "shall not be less than zero",
and (C) floor plan financing interest. -/
def Own.interest (interestPaid interestIncome adjustedIncome floorPlan : Int) : Int :=
  upTo interestPaid (interestIncome + percentOf (atLeast adjustedIncome 0) 30000 + floorPlan)
/-- IRC 170(b)(2)(A): gifts are deductible to the extent that the total (i) "exceeds 1 percent of the taxpayer's taxable income" and (ii) "does not exceed 10 percent" of it. -/
def Own.gifts (gifts income : Int) : Int :=
  let base := atLeast income 0
  slice gifts (percentOf base 1000) (percentOf base 10000)
/-- IRC 179(b), Rev. Proc. 2025-32 sec. 4.24: (1) the cost "cannot exceed $2,560,000"; (2) this limit is reduced (not below zero) by the amount by which the cost "exceeds $4,090,000";
(3) not more than the taxable income of the business. -/
def Own.section179 (cost businessIncome : Int) : Int :=
  let dollarLimit := excess 256000000 (excess cost 409000000)
  atLeast (upTo (upTo cost dollarLimit) businessIncome) 0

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
/-- Rev. Proc. 2025-32 sec. 4.14: single $16,100, joint $32,200, head of household $24,150, separate $16,100. -/
def Own.standardDeduction (status : Int) : Int := line status [1610000, 3220000, 2415000, 1610000]
/-- Rev. Proc. 2025-32 sec. 4.26: joint $403,500, separate $201,775, "All Other Returns $201,750". -/
def Own.qbiThreshold (status : Int) : Int := line status [20175000, 40350000, 20175000, 20177500]
/-- IRC 199A(a): the lesser of "20 percent of the taxpayer's qualified business income" and 20 percent of taxable income in excess of net capital gain.
199A(i): if business income "is at least $1,000", the deduction is the greater of that amount "or $400". -/
def Own.qbi (businessIncome taxableIncome capitalGain : Int) : Int :=
  let general := upTo (roundHalfUp businessIncome 5) (roundHalfUp (excess taxableIncome capitalGain) 5)
  if businessIncome ≥ 100000 then atLeast general 40000 else general

/-- IRC 4980H(c)(2)(E): full-time employees plus the hours of the others divided "by 120", averaged over 12 months; 26 CFR 54.4980H-2(b)(1): "rounded to the next lowest whole number". -/
def Own.averageEmployees (fullTimeMonths partTimeHours : Int) : Int := cutOff (120 * fullTimeMonths + partTimeHours) (120 * 12)
/-- IRC 4980H(c)(2)(A): "an average of at least 50 full-time employees": 50 x 12 months x 120 hours. -/
def Own.isLarge (fullTimeMonths partTimeHours : Int) : Int := if fullTimeMonths * 120 + partTimeHours ≥ 72000 then 1 else 0
/-- IRC 4980H(a), (c)(1): each month, one twelfth of the yearly amount for each full-time employee, whose number "shall be reduced by 30". $3,340 for 2026 (year 0, Rev. Proc. 2025-26) and
$3,780 for 2027 (year 1, Rev. Proc. 2026-22). -/
def Own.noCoverage (fullTime year : Int) : Int := roundHalfUp (line year [334000, 378000] * excess fullTime 30) 12
/-- IRC 4980H(b)(1): one twelfth of $5,010 (2026) or $5,670 (2027) for each employee with a credit; (b)(2): never more than the payment under (a). -/
def Own.inadequateCoverage (fullTime credited year : Int) : Int := upTo (roundHalfUp (line year [501000, 567000] * credited) 12) (Own.noCoverage fullTime year)
/-- IRC 6656(b)(1)(A): "2 percent if the failure is for not more than 5 days", "5 percent if ... more than 5 days but not more than 15 days", "10 percent if ... more than 15 days". -/
def Own.lateDeposit (deposit daysLate : Int) : Int :=
  if daysLate = 0 then 0
  else if daysLate ≤ 5 then roundHalfUp (2 * deposit) 100
  else if daysLate ≤ 15 then roundHalfUp (5 * deposit) 100
  else roundHalfUp (10 * deposit) 100

theorem corporate_fixed : Fixes corporate Own.corporate := by inputs i; law [Own.corporate]
theorem buyback_fixed : Fixes buyback.rule Own.buyback := by inputs x; law [Own.buyback]
theorem accumulated_fixed : Fixes accumulated.rule Own.accumulated := by inputs x; law [Own.accumulated]
theorem holding_fixed : Fixes holding.rule Own.holding := by inputs x; law [Own.holding]
theorem nol_fixed : Fixes nol Own.nol := by inputs i c; law [Own.nol]
theorem interest_fixed : Fixes interest Own.interest := by inputs p i a f; law [Own.interest]
theorem gifts_fixed : Fixes gifts Own.gifts := by inputs g i; law [Own.gifts]
theorem s179_fixed : Fixes s179 Own.section179 := by inputs c b; law [Own.section179]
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
theorem standardDeduction_fixed : Fixes standardDeduction Own.standardDeduction := by inputs s; each_choice s <;> decide
theorem qbiThreshold_fixed : Fixes qbiThreshold Own.qbiThreshold := by inputs s; each_choice s <;> decide
theorem qbi_fixed : Fixes qbi Own.qbi := by inputs q t g; law [Own.qbi]
theorem aleSize_fixed : Fixes aleSize Own.averageEmployees := by inputs f h; law [Own.averageEmployees]
theorem aleTest_fixed : Fixes aleTest Own.isLarge := by inputs f h; law [Own.isLarge]
theorem acaNoOffer_fixed : Fixes acaNoOffer Own.noCoverage := by inputs n y; each_choice y <;> law [Own.noCoverage]
theorem acaOffer_fixed : Fixes acaOffer Own.inadequateCoverage := by inputs n c y; each_choice y <;> law [Own.inadequateCoverage, Own.noCoverage]
theorem lateDeposit_fixed : Fixes lateDeposit Own.lateDeposit := by inputs d n; law [Own.lateDeposit]

end Agreement.FederalIncome
