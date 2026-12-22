import TaxKernel.Composite
import TaxKernel.Tables
/-!
# Payroll taxes settled over a quarter or a year

The rules in `Federal/Payroll.lean` work on one paycheck. That is what the law asks for the taxes an employer *withholds*. The employer's own taxes are not owed per paycheck:

* Form 941 (each quarter) multiplies the taxable wages of all employees together by the Social Security and Medicare rates. Its line 7 adjusts "for fractions of cents" only for the employee share.
* Form 940 (each year) multiplies the taxable wages of all employees together by 0.006.
* Form RT-6 (each quarter) multiplies the taxable wages of all employees together by the assigned rate.

So the employer's side is rounded once per return, not once per paycheck or per employee. These rules compute the bases and the taxes of the returns for employees who are paid the same amount on
every payday. The yearly amounts withheld are the paychecks added up one by one, because that is the money that really left the employees' pay.

One thing here is an assumption and not law: when `periods` paydays fall in a year, payday number i (counted from 0) is taken to fall in quarter floor(4 i / periods).
-/
namespace TaxKernel.Business
open TaxKernel TaxKernel.Federal

/-- $100 million: one employee's yearly pay, so that a single payday also fits the paycheck rules. -/
def maxPay : Int := Composite.maxWages
/-- $10 trillion: taxable wages of all employees together. It keeps every product with a rate inside 64 bits. -/
def maxTotal : Int := 1000000000000000

def annualInput : Input := amt "annualWages" "One employee's pay for the year" maxPay
def periodsInput : Input := ⟨"periods", "count", 1, 366, "Pay periods in the year (26 = every two weeks)"⟩
/-- The largest amount an employee can defer. It is the upper end of the plans' inputs, so a larger deferral is refused. -/
def deferralLimit : Param := ⟨"electiveDeferralLimit", 2450000, "cents", "$24,500", "IRC 402(g)(1); Notice 2025-67", "federal/pubs/n-25-67.txt",
  "described in section 402(g)(3), which includes elective deferrals made to the Thrift Savings Plan, is increased from $23,500 to $24,500."⟩
/-- Wages count against the yearly limits as if one employer had paid them all, when a business changes hands during the year. -/
def predecessorInput : Input :=
  amt "predecessorWages" "Paid to this employee earlier this year by the previous owner, if you took over the business and the employee came with it; otherwise 0" maxPay
def quarterInput : Input := choice "quarter" "Quarter of the year" ["January to March", "April to June", "July to September", "October to December"]

/-! ### Splitting a year's pay into paychecks -/

/-- What was paid before payday number `payday` (counted from 0). The first paydays carry the cents that do not divide evenly. -/
def paidBefore : Rule :=
  { fn := "PaidBefore", title := "Paid before a payday", jur := "shared", cat := "helper"
    doc := "the part of a year's pay paid before the given payday (counted from 0). The first paydays carry one cent more until the remainder is used up."
    inputs := [annualInput, periodsInput, ⟨"payday", "count", 0, 366, ""⟩]
    body := .letE "each" (v 0 / v 1) (.max 0 (.min (v 0) (v 2 * v 3 + .min (v 2) (v 0 - v 1 * v 3)))) }
def payOf : Rule :=
  { fn := "PayOf", title := "Pay on a payday", jur := "shared", cat := "helper"
    doc := "the pay on the given payday (counted from 0) when a year's pay is split evenly to the cent."
    inputs := paidBefore.inputs
    body := .letE "each" (v 0 / v 1) (.min (v 0) (v 3 + .min 1 (.max 0 (v 0 - v 1 * v 3 - v 2)))) }
/-- Paydays that fall before quarter `quarter` (0 to 4). -/
def paydaysBefore : Rule :=
  { fn := "PaydaysBefore", title := "Paydays before a quarter", jur := "shared", cat := "helper"
    doc := "how many of the year's paydays fall before the given quarter (0 to 4), when payday i (counted from 0) falls in quarter floor(4 i / periods)."
    inputs := [periodsInput, ⟨"quarter", "count", 0, 4, ""⟩]
    body := ceilDiv.app [v 0 * v 1, 4] }

/-- Paid before the start of quarter `q` (0 to 4), `annual` and `periods` being values 0 and 1. -/
def paidToQuarter (q : Expr) : Expr := paidBefore.app [v 0, v 1, paydaysBefore.app [v 1, q]]

def quarterWages : Rule :=
  { fn := "QuarterWages", title := "One employee's wages in a quarter", jur := "federal", cat := "payroll", records := ["fed-medicare-employer"], cite := "IRC 3111(b); Instructions for Form 941 (2026), line 5c"
    doc := "the part of a year's pay that is paid in one quarter, when the employee gets the same pay on every payday."
    inputs := [annualInput, periodsInput, quarterInput]
    body := .max 0 (paidToQuarter (v 2 + 1) - paidToQuarter (v 2)) }
/-- Pay of the quarter that lies under a yearly limit. -/
def quarterBelow (base : Param) : Expr := .max 0 (.min base (v 3 + paidToQuarter (v 2 + 1)) - .min base (v 3 + paidToQuarter (v 2)))
def quarterSsWages : Rule :=
  { quarterWages with
    fn := "QuarterSocialSecurityWages", title := "One employee's Social Security wages in a quarter", records := ["fed-social-security-employer"]
    cite := "IRC 3121(a)(1); Instructions for Form 941 (2026), line 5a"
    doc := "the part of one quarter's pay that is still below the yearly Social Security wage base. This is the employee's share of line 5a of Form 941. Wages from a previous owner of the business count against the base."
    inputs := quarterWages.inputs ++ [predecessorInput]
    body := quarterBelow ssWageBase }
def quarterRtWages : Rule :=
  { quarterWages with
    fn := "QuarterReemploymentWages", title := "One employee's Florida taxable wages in a quarter", jur := "florida", records := ["fl-reemployment-tax"]
    cite := "s. 443.1217(2)(a)2., Fla. Stat. (2026); Form RT-6, line 4"
    doc := "the part of one quarter's pay that is still below the $7,000 a year on which Florida reemployment tax is due. This is the employee's share of line 4 of Form RT-6. Wages from a previous owner of the business count against the $7,000."
    inputs := quarterWages.inputs ++ [predecessorInput]
    body := quarterBelow Florida.rtWageBase }
def futaWages : Rule :=
  { fn := "YearFutaWages", title := "One employee's FUTA wages for the year", jur := "federal", cat := "payroll", records := ["fed-futa"], cite := "IRC 3306(b)(1); Instructions for Form 940 (2026), line 7"
    doc := "the first $7,000 of one employee's pay for the year, on which federal unemployment tax is due. It does not matter how the pay is split over the year. Wages from a previous owner of the business count against the $7,000."
    inputs := [annualInput, predecessorInput], body := .min (v 0) (.max 0 (futaWageBase - v 1)) }

/-! ### The employer's own taxes, rounded once per return -/

def total (name doc : String) : Input := amt name doc maxTotal
def quarterTotals (what : String) : List Input :=
  ["January to March", "April to June", "July to September", "October to December"].zipIdx.map fun (q, i) => total s!"quarter{i + 1}" s!"{what} of all employees, {q}"
/-- A small employer that the IRS has told so files one yearly Form 944 with one rounding instead of four. -/
def files941 : Condition :=
  ⟨"You file Form 941 every quarter. The IRS has not told you in writing to file Form 944 once a year", "26 CFR 31.6011(a)-1(a)(5)(i)", "federal/cfr/t26/part31.txt",
   "Employers notified of their qualification for the Employers' Annual Federal Tax Program (Form 944) are required to file Form 944"⟩
/-- Four quarterly returns added up. -/
def fourQuarters (r : Rule) (more : List Expr := []) : Expr := r.app (v 0 :: more) + r.app (v 1 :: more) + r.app (v 2 :: more) + r.app (v 3 :: more)

def ssQuarter : Rule :=
  { fn := "SocialSecurityEmployerQuarter", title := "Employer's Social Security tax for a quarter", jur := "federal", cat := "payroll", records := ["fed-social-security-employer"]
    cite := "IRC 3111(a); Instructions for Form 941 (2026), lines 5a and 7"
    doc := "the employer's own 6.2% on the Social Security wages of all employees for one quarter, rounded once."
    inputs := [total "taxableWages" "Social Security wages of all employees in the quarter"], body := atRate (v 0) ssRateEmployer }
def medicareQuarter : Rule :=
  { ssQuarter with
    fn := "MedicareEmployerQuarter", title := "Employer's Medicare tax for a quarter", records := ["fed-medicare-employer"], cite := "IRC 3111(b); Instructions for Form 941 (2026), lines 5c and 7"
    doc := "the employer's own 1.45% on the wages of all employees for one quarter, rounded once."
    inputs := [total "wages" "Medicare wages of all employees in the quarter"], body := atRate (v 0) medRateEmployer }
def ssYear : Rule :=
  { ssQuarter with
    fn := "SocialSecurityEmployerYear", title := "Employer's Social Security tax for a year"
    doc := "the employer's own 6.2% Social Security tax on the four quarterly returns of a year added up. Each return is rounded once, on the wages of all employees."
    conditions := [files941], inputs := quarterTotals "Social Security wages", body := fourQuarters ssQuarter }
def medicareYear : Rule :=
  { medicareQuarter with
    fn := "MedicareEmployerYear", title := "Employer's Medicare tax for a year"
    doc := "the employer's own 1.45% Medicare tax on the four quarterly returns of a year added up. Each return is rounded once, on the wages of all employees."
    conditions := [files941], inputs := quarterTotals "Medicare wages", body := fourQuarters medicareQuarter }
/-- The employer's rate, as in the paycheck rule. Zero stands for an employer without employees. -/
def rateInput : Input := { (Florida.reemployment.inputs[2]?).getD default with lo := 0 }
def rtQuarter : Rule :=
  { fn := "FloridaReemploymentTaxQuarter", title := "Florida reemployment tax for a quarter", jur := "florida", cat := "payroll", records := ["fl-reemployment-tax"]
    cite := "s. 443.131(1)-(3), Fla. Stat. (2026); Form RT-6, line 5"
    doc := "the employer's assigned rate on the taxable wages of all employees for one quarter, rounded once."
    inputs := [total "taxableWages" "Wages of all employees in the quarter that are below $7,000 a year each", rateInput], body := atRate (v 0) (v 1) }
def rtYear : Rule :=
  { rtQuarter with
    fn := "FloridaReemploymentTaxYear", title := "Florida reemployment tax for a year"
    doc := "the four quarterly Florida reemployment taxes of a year added up. Each return is rounded once, on the taxable wages of all employees."
    inputs := quarterTotals "Taxable wages" ++ [rateInput], body := fourQuarters rtQuarter [v 4] }
def futaYear : Rule :=
  { fn := "FutaTaxYear", title := "Federal unemployment tax for a year", jur := "federal", cat := "payroll", records := ["fed-futa", "fed-futa-credit-reduction"]
    cite := "IRC 3301, 3302(a)-(c), 3306(b)(1); Instructions for Form 940 (2026), lines 7, 8 and 11"
    doc := "the federal unemployment tax on Form 940: 6% less the 5.4% credit for state tax, plus any credit reduction, on the FUTA wages of all employees for the year, rounded once."
    inputs := [total "futaWages" "FUTA wages of all employees for the year, at most $7,000 each", ⟨"creditReduction", "rate", 0, 5400, "Credit reduction rate for the state, per 100,000 of wages (0 for Florida in 2026)"⟩]
    body := atRate (v 0) (futaRate - (futaCreditRate - v 1)) }

/-! ### Amounts withheld, paycheck by paycheck -/

/-- Paychecks of the year added up; `f` gives the tax on payday `i` from that day's pay and the pay before it. -/
def overPaydays (f : Expr → Expr → Expr) (i : Nat) : Expr :=
  .letE "sum" (.sum "payday" (v 1) (f (payOf.app [v 0, v 1, v i]) (paidBefore.app [v 0, v 1, v i]))) (v i)
def yearSs : Rule :=
  { ssEmployee with
    fn := "YearSocialSecurityWithheld", title := "Social Security withheld in a year"
    doc := "the Social Security tax withheld from one employee in a year: every paycheck's rounded amount added up, for equal pay on every payday."
    inputs := [annualInput, periodsInput, predecessorInput], body := overPaydays (fun w y => ssEmployee.app [w, y + v 2]) 3 }
def yearMedicare : Rule :=
  { medicareEmployee with
    fn := "YearMedicareWithheld", title := "Medicare tax withheld in a year"
    doc := "the Medicare tax withheld from one employee in a year: every paycheck's rounded amount added up, for equal pay on every payday."
    inputs := [annualInput, periodsInput], body := overPaydays (fun w _ => medicareEmployee.app [w]) 2 }
def yearAdditional : Rule :=
  { additionalMedicare with
    fn := "YearAdditionalMedicareWithheld", title := "Additional Medicare Tax withheld in a year"
    doc := "the Additional Medicare Tax withheld from one employee in a year: every paycheck's rounded amount added up, for equal pay on every payday."
    inputs := [annualInput, periodsInput, predecessorInput], body := overPaydays (fun w y => additionalMedicare.app [w, y + v 2]) 3 }
/-- The Form W-4 answers of a payroll rule, without wages and pay periods. -/
def w4Inputs : List Input := whInputs.drop 2
def yearIncomeTax : Rule :=
  { federalWithholding with
    fn := "YearIncomeTaxWithheld", title := "Federal income tax withheld in a year"
    doc := "the federal income tax withheld from one employee in a year: every paycheck's rounded amount added up, for equal pay on every payday."
    inputs := [annualInput, periodsInput] ++ w4Inputs
    -- The withholding rule asks for this claim. The yearly rule has no place for the answer yet and always computes the tax of an employee who did not make it.
    conditions := federalWithholding.conditions ++ [ircIf "The employee has not claimed to be exempt from income tax withholding for this year" "3402" "3402(n)"
      "incurred no liability for income tax imposed under subtitle A for his preceding taxable year, and (2) anticipates that he will incur no liability"]
    body := overPaydays (fun w _ => federalWithholding.app [w, v 1, v 2, v 3, v 4, v 5, v 6, v 7, 0]) 8 }

/-! ### Health coverage -/

def acaYear : Rule :=
  { fn := "AcaPaymentNoCoverageYear", title := "Yearly payment for not offering health coverage", jur := "federal", cat := "payroll", records := ["fed-aca-4980h-a", "fed-aca-ale-status"]
    cite := acaNoOffer.cite
    doc := "the payment for 2026 of an employer that did not offer health coverage: one monthly payment for each month in which a full-time employee was certified as having a subsidized plan, for the same number of full-time employees in each of these months. Zero without such a month, and zero if last year's average was below 50."
    inputs := [headcount "fullTime" "Full-time employees (30 hours a week or more) in each of these months",
      headcount "averageLastYear" "Average number of full-time employees last year, with part-time hours counted as full-time equivalents, rounded down",
      ⟨"months", "count", 0, 12, "Months of 2026 without an offer of coverage in which the Marketplace certified to the employer that a full-time employee had a subsidized plan"⟩]
    body := .ifEq (aleTest.app [v 1 * 12, 0, 0, 0, 0]) 1 (acaNoOffer.app [v 0, 0] * v 2) 0 }

/-! ## Theorems -/

theorem paid_eval (a n i : Int) : paidBefore.run [a, n, i] = max 0 (min a (i * (a / n) + min i (a - n * (a / n)))) := rfl
theorem pay_eval (a n i : Int) : payOf.run [a, n, i] = min a (a / n + min 1 (max 0 (a - n * (a / n) - i))) := rfl
theorem before_eval (n q : Int) : paydaysBefore.run [n, q] = (n * q + 3) / 4 := rfl

/-- Division with remainder, in the form the proofs below use. -/
theorem split_facts {a n : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) : 0 ≤ a / n ∧ 0 ≤ a - n * (a / n) ∧ a - n * (a / n) < n := by
  have h1 := Int.emod_nonneg a (show n ≠ 0 by omega)
  have h2 := Int.emod_lt_of_pos a (show 0 < n by omega)
  rw [Int.emod_def] at h1 h2
  exact ⟨Int.ediv_nonneg ha (by omega), h1, h2⟩

/-- Inside the year the two caps of `PaidBefore` never bite. -/
theorem paid_eq {a n i : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) (h0 : 0 ≤ i) (hi : i ≤ n) :
    paidBefore.run [a, n, i] = i * (a / n) + min i (a - n * (a / n)) := by
  obtain ⟨q0, r0, r1⟩ := split_facts ha hn
  have m1 := Int.mul_nonneg h0 q0
  have m2 := Int.mul_le_mul_of_nonneg_right hi q0
  rw [paid_eval]; omega

theorem pay_eq {a n i : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) (h0 : 0 ≤ i) (hi : i < n) :
    payOf.run [a, n, i] = paidBefore.run [a, n, i + 1] - paidBefore.run [a, n, i] := by
  obtain ⟨q0, r0, r1⟩ := split_facts ha hn
  have m := Int.mul_le_mul_of_nonneg_right hn q0
  rw [paid_eq ha hn (by omega) (by omega), paid_eq ha hn h0 (by omega), pay_eval, Int.add_mul]; omega

theorem paid_mono {a n i j : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) (h0 : 0 ≤ i) (hij : i ≤ j) (hj : j ≤ n) :
    paidBefore.run [a, n, i] ≤ paidBefore.run [a, n, j] := by
  obtain ⟨q0, r0, r1⟩ := split_facts ha hn
  have m := Int.mul_le_mul_of_nonneg_right hij q0
  rw [paid_eq ha hn h0 (by omega), paid_eq ha hn (by omega) hj]; omega

theorem paid_ends {a n : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) : paidBefore.run [a, n, 0] = 0 ∧ paidBefore.run [a, n, n] = a := by
  obtain ⟨q0, r0, r1⟩ := split_facts ha hn
  rw [paid_eq ha hn (by omega) (by omega), paid_eq ha hn (by omega) (by omega)]; omega

/-- A sum of differences leaves only the two ends. -/
theorem sumTo_telescope (f : Nat → Int) (g : Int → Int) : ∀ n : Nat, (∀ i, i < n → f i = g ((i : Int) + 1) - g i) → sumTo f n = g n - g 0
  | 0, _ => by simp [sumTo]
  | n + 1, h => by
    rw [sumTo, sumTo_telescope f g n (fun i hi => h i (by omega)), h n (by omega), Int.natCast_add]
    simp only [Int.natCast_one]; omega

/-- **Splitting a year's pay into paychecks neither loses nor adds a cent.**
Law: none; this is the assumption "the same pay on every payday" made exact.
Says: for every yearly pay and every number of paydays, the paychecks add up to the yearly pay, each payday's year-to-date amount is what was paid on the days before it, and two paychecks never
differ by more than one cent.
Why: yearly pay divided by 26 is rarely a whole number of cents. Dropping the remainder would understate the wages of the year by up to 25 cents an employee. -/
theorem pay_split (a : Int) (n : Nat) (ha : 0 ≤ a) (hn : 1 ≤ n) :
    sumTo (fun i => payOf.run [a, n, i]) n = a ∧
    (∀ i : Nat, i < n → paidBefore.run [a, n, (i : Int) + 1] = paidBefore.run [a, n, i] + payOf.run [a, n, i]) ∧
    ∀ i : Nat, i < n → a / n ≤ payOf.run [a, n, i] ∧ payOf.run [a, n, i] ≤ a / n + 1 := by
  have e : ∀ i : Nat, i < n → payOf.run [a, n, i] = paidBefore.run [a, n, (i : Int) + 1] - paidBefore.run [a, n, i] :=
    fun i hi => pay_eq ha (by omega) (by omega) (by omega)
  obtain ⟨z, w⟩ := paid_ends (n := (n : Int)) ha (by omega)
  refine ⟨?_, fun i hi => by rw [e i hi]; omega, fun i hi => ?_⟩
  · rw [sumTo_telescope (fun i => payOf.run [a, n, i]) (fun x => paidBefore.run [a, n, x]) n e]
    show paidBefore.run [a, n, n] - paidBefore.run [a, n, 0] = a
    omega
  · obtain ⟨q0, r0, r1⟩ := split_facts (n := (n : Int)) ha (by omega)
    have m := Int.mul_le_mul_of_nonneg_right (show (1 : Int) ≤ n by omega) q0
    rw [pay_eval]; omega

/-- What was paid by the start of quarter `q`. -/
def paidBy (a n q : Int) : Int := paidBefore.run [a, n, (n * q + 3) / 4]

theorem quarter_eval (a n q : Int) : quarterWages.run [a, n, q] = max 0 (paidBy a n (q + 1) - paidBy a n q) := rfl
theorem quarterSs_eval (a n q b : Int) : quarterSsWages.run [a, n, q, b] = max 0 (min 18450000 (b + paidBy a n (q + 1)) - min 18450000 (b + paidBy a n q)) := rfl
theorem quarterRt_eval (a n q b : Int) : quarterRtWages.run [a, n, q, b] = max 0 (min 700000 (b + paidBy a n (q + 1)) - min 700000 (b + paidBy a n q)) := rfl

theorem paidBy_facts {a n : Int} (ha : 0 ≤ a) (hn : 1 ≤ n) :
    paidBy a n 0 = 0 ∧ paidBy a n 0 ≤ paidBy a n 1 ∧ paidBy a n 1 ≤ paidBy a n 2 ∧ paidBy a n 2 ≤ paidBy a n 3 ∧ paidBy a n 3 ≤ paidBy a n 4 ∧ paidBy a n 4 = a := by
  obtain ⟨z, w⟩ := paid_ends ha hn
  refine ⟨?_, paid_mono ha hn ?_ ?_ ?_, paid_mono ha hn ?_ ?_ ?_, paid_mono ha hn ?_ ?_ ?_, paid_mono ha hn ?_ ?_ ?_, ?_⟩ <;> try omega
  · show paidBefore.run [a, n, (n * 0 + 3) / 4] = 0
    rw [show (n * 0 + 3) / 4 = 0 by omega]; exact z
  · show paidBefore.run [a, n, (n * 4 + 3) / 4] = a
    rw [show (n * 4 + 3) / 4 = n by omega]; exact w

/-- **The four quarters of a year add up to the year, whatever the pay schedule, and each yearly limit is used once, also when the business changed hands.**
Law: IRC 3121(a)(1) and s. 443.1217(2)(a)2., Fla. Stat., set yearly limits, and both count wages of a predecessor: "any remuneration ... paid ... to such individual by such predecessor during such calendar year and prior to such acquisition shall
be considered as having been paid by such successor employer"; "paid to the individual by an employer or his or her predecessor". Forms 941 and RT-6 ask for the part that falls in each quarter.
Says: for any yearly pay, any number of paydays and any amount b paid earlier in the year by a predecessor, one employee's quarterly wages add up to the yearly pay; the quarterly Social Security wages to what is left of $184,500 after b, at
most the pay; and the quarterly Florida wages to what is left of $7,000 after b, at most the pay. If the predecessor paid $184,500 and the successor $10,000, all of the $10,000 is wages and none of it is taxable under either limit.
Why: the limits are yearly and the returns quarterly. If a quarter forgot the pay of the quarters before it, the limit would be applied four times. The first version of this theorem had no predecessor, and was false for a buyer of a business
(research/theorem-checks/round-01.md).
Limits: which payday falls in which quarter is an assumption of the model (see the top of this file). The total does not depend on it. Whether the seller is a predecessor (substantially all the property of the business or of a separate unit was
acquired, and the employee worked there right before) is for the user to say. -/
theorem quarters_add_up (a n b : Int) (ha : 0 ≤ a) (hn : 1 ≤ n) :
    quarterWages.run [a, n, 0] + quarterWages.run [a, n, 1] + quarterWages.run [a, n, 2] + quarterWages.run [a, n, 3] = a ∧
    quarterSsWages.run [a, n, 0, b] + quarterSsWages.run [a, n, 1, b] + quarterSsWages.run [a, n, 2, b] + quarterSsWages.run [a, n, 3, b] = min a (max 0 (18450000 - b)) ∧
    quarterRtWages.run [a, n, 0, b] + quarterRtWages.run [a, n, 1, b] + quarterRtWages.run [a, n, 2, b] + quarterRtWages.run [a, n, 3, b] = min a (max 0 (700000 - b)) ∧
    ([0, 1, 2, 3].map fun q => (quarterWages.run [1000000, 26, q], quarterSsWages.run [1000000, 26, q, 18450000], quarterRtWages.run [1000000, 26, q, 18450000])) = [(269234, 0, 0), (230772, 0, 0), (269228, 0, 0), (230766, 0, 0)] := by
  obtain ⟨h0, h1, h2, h3, h4, h5⟩ := paidBy_facts ha hn
  refine ⟨?_, ?_, ?_, by decide +kernel⟩ <;>
    simp only [quarter_eval, quarterSs_eval, quarterRt_eval, show (0 : Int) + 1 = 1 from rfl, show (1 : Int) + 1 = 2 from rfl, show (2 : Int) + 1 = 3 from rfl, show (3 : Int) + 1 = 4 from rfl] <;>
    omega

/-- The part of each payment that is still below a yearly limit, added up over any sequence of payments. -/
theorem taxable_adds_up (base : Int) (ws : List Int) (hw : ∀ w ∈ ws, 0 ≤ w) :
    ∀ y, 0 ≤ y → overYear (fun w y => min w (max 0 (base - y))) y ws = min (y + ws.sum) base - min y base := by
  induction ws with
  | nil => intro y _; simp [overYear]
  | cons w ws ih =>
    intro y hy
    have h0 := hw w (by simp)
    have := ih (fun x hx => hw x (by simp [hx])) (y + w) (by omega)
    simp only [overYear, List.sum_cons, this, ← Int.add_assoc]; omega

/-- **The yearly federal unemployment tax does not depend on how pay is split into paychecks, and a predecessor's wages use up the limit.**
Law: IRC 3301 imposes the tax "for each calendar year"; 3306(b)(1) limits it to the first $7,000 paid "during any calendar year", counting remuneration paid by a predecessor; Form 940 multiplies the year's taxable wages once.
Says: take any two sequences of payments to an employee with the same total, equal or not, weekly or once, after the same amount b from a predecessor. The taxable parts of the payments add up to the same amount, namely YearFutaWages of the
total and b, so FutaTaxYear returns the same tax for both. After $7,000 from the predecessor nothing is taxable.
Why: this is what "a yearly tax" means. The first version of the business layer added up 26 rounded paychecks and got $378.01 where Form 940 gives $378.00. -/
theorem futa_split_independent (ws vs : List Int) (hw : ∀ w ∈ ws, 0 ≤ w) (hv : ∀ v ∈ vs, 0 ≤ v) (h : ws.sum = vs.sum) (r b : Int) (hb : 0 ≤ b) :
    let taxable := overYear (fun w y => min w (max 0 (700000 - y))) b
    taxable ws = futaWages.run [ws.sum, b] ∧ futaYear.run [taxable ws, r] = futaYear.run [taxable vs, r] ∧ (700000 ≤ b → taxable ws = 0) := by
  have a := taxable_adds_up 700000 ws hw b hb
  have c := taxable_adds_up 700000 vs hv b hb
  have e : futaWages.run [ws.sum, b] = min ws.sum (max 0 (700000 - b)) := rfl
  have p : 0 ≤ ws.sum := by
    clear h a c e
    induction ws with
    | nil => simp
    | cons w ws ih =>
      have := hw w (by simp)
      have := ih fun x hx => hw x (by simp [hx])
      rw [List.sum_cons]; omega
  simp only at *
  rw [e, a, c, h]
  rw [h] at p
  exact ⟨by omega, rfl, fun k => by omega⟩

/-- **Quarterly payroll taxes depend only on what was paid by the end of each quarter.**
Law: Form 941, lines 5a and 7, and Form RT-6, lines 4 and 5: one multiplication per quarter, on the wages that are still below the yearly limit.
Says: split one quarter's pay into any two sequences of payments with the same total, after the same earlier pay `y`. The Social Security wages and the Florida taxable wages of the quarter are the same,
and so are SocialSecurityEmployerQuarter and FloridaReemploymentTaxQuarter.
Why: a business that moves from weekly to monthly pay should not see its quarterly returns change. -/
theorem quarter_split_independent (ws vs : List Int) (hw : ∀ w ∈ ws, 0 ≤ w) (hv : ∀ v ∈ vs, 0 ≤ v) (h : ws.sum = vs.sum) (y r : Int) (hy : 0 ≤ y) :
    ssQuarter.run [overYear (fun w y => min w (max 0 (18450000 - y))) y ws] = ssQuarter.run [overYear (fun w y => min w (max 0 (18450000 - y))) y vs] ∧
    rtQuarter.run [overYear (fun w y => min w (max 0 (700000 - y))) y ws, r] = rtQuarter.run [overYear (fun w y => min w (max 0 (700000 - y))) y vs, r] := by
  rw [taxable_adds_up _ ws hw y hy, taxable_adds_up _ vs hv y hy, taxable_adds_up _ ws hw y hy, taxable_adds_up _ vs hv y hy, h]
  exact ⟨rfl, rfl⟩

/-- **The employer's returns are 6.2%, 1.45%, the state rate and the FUTA rate of all taxable wages together, rounded once.**
Law: IRC 3111(a) and (b), 3301, 3302(b), s. 443.131; Instructions for Forms 941, 940 and RT-6.
Says: each quarterly or yearly tax is the nearest cent to its rate times the total taxable wages of all employees.
Why: correctness statement. The base is a total, so the rounding error is at most half a cent for the whole return, not half a cent per employee and paycheck. -/
theorem employer_return_correct (t r : Int) :
    Nearest (ssQuarter.run [t]) (t * 6200) 100000 ∧ Nearest (medicareQuarter.run [t]) (t * 1450) 100000 ∧ Nearest (rtQuarter.run [t, r]) (t * r) 100000 ∧
    Nearest (futaYear.run [t, r]) (t * (6000 - (5400 - r))) 100000 :=
  ⟨halfUp_nearest (t * 6200) 100000 (by decide), halfUp_nearest (t * 1450) 100000 (by decide), halfUp_nearest (t * r) 100000 (by decide), halfUp_nearest (t * (6000 - (5400 - r))) 100000 (by decide)⟩

/-- **For an employer that files Form 941, a year is four quarterly returns, not one yearly product.**
Law: 26 CFR 31.6011(a)-1(a)(1) and s. 443.131(1), Fla. Stat.: a return for each calendar quarter; 26 CFR 31.6011(a)-1(a)(5)(i): employers "notified of their qualification for the Employers' Annual Federal Tax Program (Form 944) are
required to file Form 944" once a year instead.
Says: the yearly employer amounts for Social Security, Medicare and Florida's reemployment tax are the four quarterly taxes added up. For Social Security the sum lies within two cents of 6.2% of the year's taxable wages.
Why: the four returns are the settled amounts. The year is their sum, and this bounds what the four roundings can add.
Limits: not for a Form 944 employer. It rounds once, so its tax can differ by up to two cents: on $1,000.25 a quarter the four returns give $248.08 and one yearly return $248.06. The two federal rules carry this as a condition, after
a check of random theorems against the law found the first version, which said "a year is four quarterly returns" without exception, too wide (research/theorem-checks/round-02.md). The bound is stated for Social Security only. -/
theorem employer_year (a b c d r : Int) :
    ssYear.run [a, b, c, d] = ssQuarter.run [a] + ssQuarter.run [b] + ssQuarter.run [c] + ssQuarter.run [d] ∧
    medicareYear.run [a, b, c, d] = medicareQuarter.run [a] + medicareQuarter.run [b] + medicareQuarter.run [c] + medicareQuarter.run [d] ∧
    rtYear.run [a, b, c, d, r] = rtQuarter.run [a, r] + rtQuarter.run [b, r] + rtQuarter.run [c, r] + rtQuarter.run [d, r] ∧
    -200000 ≤ 100000 * ssYear.run [a, b, c, d] - 6200 * (a + b + c + d) ∧ 100000 * ssYear.run [a, b, c, d] - 6200 * (a + b + c + d) ≤ 200000 := by
  have e : ssYear.run [a, b, c, d] = ssQuarter.run [a] + ssQuarter.run [b] + ssQuarter.run [c] + ssQuarter.run [d] := rfl
  have h := fun t => (employer_return_correct t 0).1
  have h1 := h a; have h2 := h b; have h3 := h c; have h4 := h d
  unfold Nearest at h1 h2 h3 h4
  refine ⟨e, rfl, rfl, ?_, ?_⟩ <;> rw [e] <;> omega

/-! ### Form 941, Form 940 and the state's own example -/

def i941 : String := "federal/pubs/i941-2026.raw.txt"
def line5a : Param := ⟨"form941Line5a", 12400, "rate", "0.124", "Instructions for Form 941 (2026), line 5a", i941, "line 5a (column 1) 0.124 line 5a (column 2)"⟩
def line5c : Param := ⟨"form941Line5c", 2900, "rate", "0.029", "Instructions for Form 941 (2026), line 5c", i941, "line 5c (column 1) 0.029 line 5c (column 2)"⟩
def form940Rate : Param := ⟨"form940Line8", 600, "rate", "0.006", "Instructions for Form 940 (2026), line 8", "federal/pubs/i940-2026.raw.txt", "multiply line 7 by 0.006 and then enter the result on line 8."⟩

/-- **The employer's share agrees with lines 5a and 5c of Form 941, and the FUTA tax with line 8 of Form 940.**
Law: Instructions for Form 941 (2026): column 1 of line 5a times 0.124 and of line 5c times 0.029, both for all employees together; line 7 adjusts only the employee share for "fractions of cents".
Instructions for Form 940 (2026): "multiply line 7 by 0.006".
Says: twice the employer's Social Security and Medicare tax for a quarter differs from line 5a plus line 5c by at most three cents, for any wages, and line 8 of Form 940 is exactly FutaTaxYear without a
credit reduction.
Why: the forms print combined rates and never the employer's half. The constants 0.124, 0.029 and 0.006 are read from the forms and the rule uses the statutes' 6.2%, 1.45% and 6% less 5.4%, so a wrong rate
on either side would break the statement.
Limits: the form does not say which half gets an odd cent. -/
theorem form941_shares (s m : Int) :
    let col2 := halfUp.run [s * line5a.value, 100000] + halfUp.run [m * line5c.value, 100000]
    let ours := 2 * (ssQuarter.run [s] + medicareQuarter.run [m])
    ours - 3 ≤ col2 ∧ col2 ≤ ours + 3 ∧ futaYear.run [s, 0] = halfUp.run [s * form940Rate.value, 100000] := by
  have a := halfUp_nearest (s * 12400) 100000 (by decide)
  have b := halfUp_nearest (m * 2900) 100000 (by decide)
  obtain ⟨c, _, _, _⟩ := employer_return_correct s 0
  obtain ⟨_, d, _, _⟩ := employer_return_correct m 0
  unfold Nearest at a b c d
  refine ⟨?_, ?_, rfl⟩ <;> show _ ≤ _ <;> simp only [line5a, line5c] <;> omega

/-- **Form RT-89: quarterly tax on taxable wages computed in the theorem.**
Law: Form RT-89 of the Department of Revenue prints four quarterly reports of an employer with a rate of .0270. Employee 1 earns $3,000 every quarter; employee 2 earns $9,000, $9,000, $6,000 and nothing;
employee 3 earns $4,000, $3,000, $7,000 and $500; employee 4 earns $1,000, $2,000, $2,000 and $2,000.
Says: the wages still below $7,000 a year add up to $15,000, $8,000, $3,000 and $2,000, and the tax on line 5 is $405.00, $216.00, $81.00 and $54.00, as printed.
Why: the published worksheet checks the multiplication on each quarter’s taxable wages.
Limits: the theorem’s helper applies the $7,000 annual limit and sums the employees. The quarterly rule takes that total as input. -/
theorem rt89_example :
    let taxable (paid : List Int) (q : Nat) : Int := min 700000 (paid.take (q + 1)).sum - min 700000 (paid.take q).sum
    let staff : List (List Int) := [[300000, 300000, 300000, 300000], [900000, 900000, 600000, 0], [400000, 300000, 700000, 50000], [100000, 200000, 200000, 200000]]
    let line4 (q : Nat) : Int := (staff.map (taxable · q)).sum
    [line4 0, line4 1, line4 2, line4 3] = [1500000, 800000, 300000, 200000] ∧
    [rtQuarter.run [line4 0, 2700], rtQuarter.run [line4 1, 2700], rtQuarter.run [line4 2, 2700], rtQuarter.run [line4 3, 2700]] = [40500, 21600, 8100, 5400] := by decide +kernel

/-! ### Paychecks added up against the settled amount -/

/-- Rounded amounts added up stay within half a cent each of the exact total. -/
theorem sumTo_drift (f : Nat → Int) (g : Int → Int) : ∀ n : Nat, (∀ i, i < n → Nearest (f i) (g ((i : Int) + 1) - g i) 100000) →
    2 * (100000 * sumTo f n - (g n - g 0)) ≤ 100000 * n ∧ -(100000 * n) ≤ 2 * (100000 * sumTo f n - (g n - g 0))
  | 0, _ => by simp [sumTo]
  | n + 1, h => by
    have a := sumTo_drift f g n (fun i hi => h i (by omega))
    have b := h n (by omega)
    unfold Nearest at b
    rw [sumTo, Int.natCast_add]; simp only [Int.natCast_one] at *
    omega

theorem yearSs_eval (a n b : Int) : yearSs.run [a, n, b] = sumTo (fun i => ssEmployee.run [payOf.run [a, n, i], paidBefore.run [a, n, i] + b]) n.toNat := rfl
theorem yearMedicare_eval (a n : Int) : yearMedicare.run [a, n] = sumTo (fun i => medicareEmployee.run [payOf.run [a, n, i]]) n.toNat := rfl
theorem yearAdditional_eval (a n b : Int) : yearAdditional.run [a, n, b] = sumTo (fun i => additionalMedicare.run [payOf.run [a, n, i], paidBefore.run [a, n, i] + b]) n.toNat := rfl

/-- **What is withheld in a year is the paychecks added up, within half a cent per paycheck of the yearly rate.**
Law: IRC 3102(a) (deduct "as and when paid"); 26 CFR 31.3102-1(d) (round each deduction); IRC 3121(a)(1) and 3102(f)(1) (yearly limits); IRS Pub. 15 (2026), section 9: wages of a predecessor count for the wage base and for the $200,000 threshold.
Says: for n paydays, the Social Security, Medicare and Additional Medicare Tax withheld in the year after an amount b from a predecessor, differ from 6.2% of the part of the pay that lies between b and $184,500, 1.45% of the pay and 0.9% of the part above $200,000 by at
most n half-cents.
Why: this difference is the one Form 941 line 7 calls "fractions of cents". It is real money that was withheld, so the sum of paychecks is the right answer here, and the bound says how far from the
yearly product it can be. -/
theorem withheld_year (a b : Int) (n : Nat) (ha : 0 ≤ a) (hn : 1 ≤ n) :
    (2 * (100000 * yearSs.run [a, n, b] - (min (a + b) 18450000 - min b 18450000) * 6200) ≤ 100000 * n ∧ -(100000 * n) ≤ 2 * (100000 * yearSs.run [a, n, b] - (min (a + b) 18450000 - min b 18450000) * 6200)) ∧
    (2 * (100000 * yearMedicare.run [a, n] - a * 1450) ≤ 100000 * n ∧ -(100000 * n) ≤ 2 * (100000 * yearMedicare.run [a, n] - a * 1450)) ∧
    (2 * (100000 * yearAdditional.run [a, n, b] - (max 0 (a + b - 20000000) - max 0 (b - 20000000)) * 900) ≤ 100000 * n ∧ -(100000 * n) ≤ 2 * (100000 * yearAdditional.run [a, n, b] - (max 0 (a + b - 20000000) - max 0 (b - 20000000)) * 900)) := by
  obtain ⟨z, w⟩ := paid_ends (n := (n : Int)) ha (by omega)
  have p0 : ∀ i : Nat, i < n → 0 ≤ payOf.run [a, n, i] := fun i hi => Int.le_trans (split_facts ha (by omega)).1 ((pay_split a n ha hn).2.2 i hi).1
  have e := (pay_split a n ha hn).2.1
  have s := sumTo_drift (fun i => ssEmployee.run [payOf.run [a, n, i], paidBefore.run [a, n, i] + b]) (fun x => below 18450000 (paidBefore.run [a, n, x] + b) * 6200) n fun i hi => by
    have := ssEmployee_correct (payOf.run [a, n, i]) (paidBefore.run [a, n, i] + b) (p0 i hi)
    rwa [show paidBefore.run [a, n, i] + b + payOf.run [a, n, i] = paidBefore.run [a, n, (i : Int) + 1] + b by rw [e i hi]; omega, Int.sub_mul] at this
  have m := sumTo_drift (fun i => medicareEmployee.run [payOf.run [a, n, i]]) (fun x => paidBefore.run [a, n, x] * 1450) n fun i hi => by
    have := medicare_correct (payOf.run [a, n, i])
    rwa [show payOf.run [a, n, i] * 1450 = paidBefore.run [a, n, (i : Int) + 1] * 1450 - paidBefore.run [a, n, i] * 1450 by rw [e i hi]; omega] at this
  have d := sumTo_drift (fun i => additionalMedicare.run [payOf.run [a, n, i], paidBefore.run [a, n, i] + b]) (fun x => above 20000000 (paidBefore.run [a, n, x] + b) * 900) n fun i hi => by
    have := additionalMedicare_correct (payOf.run [a, n, i]) (paidBefore.run [a, n, i] + b) (p0 i hi)
    rwa [show paidBefore.run [a, n, i] + b + payOf.run [a, n, i] = paidBefore.run [a, n, (i : Int) + 1] + b by rw [e i hi]; omega, Int.sub_mul] at this
  simp only [z, w] at s m d
  rw [yearSs_eval, yearMedicare_eval, yearAdditional_eval, Int.toNat_natCast]
  unfold below at s; unfold above at d
  omega

/-- FUTA worked out on every paycheck and added up: not a rule, but the mistake this file exists to prevent. -/
def futaPaychecks (a : Int) (n : Nat) : Int := sumTo (fun i => futa.run [payOf.run [a, n, i], paidBefore.run [a, n, i], 0]) n
/-- The employer's Social Security share worked out on every paycheck and added up. -/
def ssPaychecks (a : Int) (n : Nat) : Int := sumTo (fun i => ssEmployer.run [payOf.run [a, n, i], paidBefore.run [a, n, i]]) n

/-- **Adding up rounded paychecks misses the settled tax by at most half a cent per paycheck, and it does miss.**
Law: Form 940 is a yearly return and Form 941 a quarterly one; neither is a sum of paychecks.
Says: for one employee with n paydays, FUTA added up from paychecks differs from FutaTaxYear by at most (n + 1) half-cents. It is not zero in general. With $36,000 a year paid every two weeks the
paychecks add up to $42.01 of FUTA and the return says $42.00. For nine people who earn $50,000 each, the paychecks add up to $27,899.82 of employer Social Security and the four quarterly returns to
$27,900.00.
Why: this is the reason why per-paycheck employer taxes are marked as estimates and may not be added up. The bound says how wrong such a sum can be, the examples that it happens with ordinary numbers. -/
theorem paychecks_drift :
    (∀ (a : Int) (n : Nat), 0 ≤ a → 1 ≤ n →
      200000 * (futaPaychecks a n - futaYear.run [futaWages.run [a, 0], 0]) ≤ 100000 * (n + 1) ∧
      -(100000 * (n + 1)) ≤ 200000 * (futaPaychecks a n - futaYear.run [futaWages.run [a, 0], 0])) ∧
    futaPaychecks 3600000 26 = 4201 ∧ futaYear.run [futaWages.run [3600000, 0], 0] = 4200 ∧
    9 * ssPaychecks 5000000 26 = 2789982 ∧ ssYear.run ([0, 1, 2, 3].map fun q => 9 * quarterSsWages.run [5000000, 26, q, 0]) = 2790000 := by
  refine ⟨fun a n ha hn => ?_, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  obtain ⟨z, w⟩ := paid_ends (n := (n : Int)) ha (by omega)
  have p0 : ∀ i : Nat, i < n → 0 ≤ payOf.run [a, n, i] := fun i hi => Int.le_trans (split_facts ha (by omega)).1 ((pay_split a n ha hn).2.2 i hi).1
  have e := (pay_split a n ha hn).2.1
  have s := sumTo_drift (fun i => futa.run [payOf.run [a, n, i], paidBefore.run [a, n, i], 0]) (fun x => below 700000 (paidBefore.run [a, n, x]) * 600) n fun i hi => by
    have := futa_correct (payOf.run [a, n, i]) (paidBefore.run [a, n, i]) 0 (p0 i hi)
    rwa [← e i hi, show (6000 - (5400 - 0) : Int) = 600 from rfl, Int.sub_mul] at this
  simp only [z, w] at s
  have t := (employer_return_correct (futaWages.run [a, 0]) 0).2.2.2
  rw [show futaWages.run [a, 0] = min a 700000 from rfl, show (6000 - (5400 - 0) : Int) = 600 from rfl] at t
  rw [show futaWages.run [a, 0] = min a 700000 from rfl]
  unfold Nearest at t; unfold below at s; unfold futaPaychecks
  omega

/-- **n equal employees owe n times the tax only where the tax is rounded per person.**
Law: Instructions for Form 941 (2026), lines 5a and 5c, and for Form 940 (2026), line 8: the rate is multiplied by the wages of all employees together. Withholding is per employee (IRC 3102(a)).
Says: for n employees with taxable wages t each, the employer's tax on the return differs from n times the tax on one employee by at most n half-cents plus half a cent, for Social Security, Medicare and FUTA (at the
basic rate of 0.6%). For each of these three, it is equal whenever the tax on one employee is a whole number of cents before rounding.
Why: multiplying one employee's rounded tax by the headcount is the obvious shortcut, and the business layer took it. The next theorem shows that it is wrong. The equality was once stated and proved for Social Security alone while the text
named no limit (research/theorem-checks/round-03.md).
Limits: nothing is said about Florida's tax here. -/
theorem equal_employees (n t : Int) (hn : 0 ≤ n) :
    (200000 * (ssQuarter.run [n * t] - n * ssQuarter.run [t]) ≤ 100000 * (n + 1) ∧ -(100000 * (n + 1)) ≤ 200000 * (ssQuarter.run [n * t] - n * ssQuarter.run [t])) ∧
    (200000 * (medicareQuarter.run [n * t] - n * medicareQuarter.run [t]) ≤ 100000 * (n + 1) ∧ -(100000 * (n + 1)) ≤ 200000 * (medicareQuarter.run [n * t] - n * medicareQuarter.run [t])) ∧
    (200000 * (futaYear.run [n * t, 0] - n * futaYear.run [t, 0]) ≤ 100000 * (n + 1) ∧ -(100000 * (n + 1)) ≤ 200000 * (futaYear.run [n * t, 0] - n * futaYear.run [t, 0])) ∧
    (∀ k, t * 6200 = 100000 * k → ssQuarter.run [n * t] = n * ssQuarter.run [t]) ∧ (∀ k, t * 1450 = 100000 * k → medicareQuarter.run [n * t] = n * medicareQuarter.run [t]) ∧
    (∀ k, t * 600 = 100000 * k → futaYear.run [n * t, 0] = n * futaYear.run [t, 0]) := by
  have key : ∀ r x y : Int, Nearest x (n * t * r) 100000 → Nearest y (t * r) 100000 → 200000 * (x - n * y) ≤ 100000 * (n + 1) ∧ -(100000 * (n + 1)) ≤ 200000 * (x - n * y) := by
    intro r x y h1 h2
    unfold Nearest at h1 h2
    have u := Int.mul_le_mul_of_nonneg_left h2.1 hn
    have w := Int.mul_le_mul_of_nonneg_left (Int.le_of_lt h2.2) hn
    have e1 : n * (2 * 100000 * y) = 200000 * (n * y) := by rw [Int.mul_left_comm]; rfl
    have e2 : n * (2 * (t * r) + 100000) = 2 * (n * t * r) + 100000 * n := by rw [Int.mul_add, Int.mul_left_comm, ← Int.mul_assoc n t r, Int.mul_comm n 100000]
    have e3 : n * (2 * 100000 * y + 2 * 100000) = 200000 * (n * y) + 200000 * n := by rw [Int.mul_add, e1]; omega
    rw [e1, e2] at u; rw [e2, e3] at w
    omega
  have c := employer_return_correct
  have whole : ∀ r x y k : Int, Nearest x (n * t * r) 100000 → Nearest y (t * r) 100000 → t * r = 100000 * k → x = n * y := by
    intro r x y k h2 h1 hk
    have e : n * t * r = 100000 * (n * k) := by rw [Int.mul_assoc, hk, Int.mul_left_comm]
    rw [e] at h2; rw [hk] at h1
    unfold Nearest at h1 h2
    have : y = k := by omega
    rw [this]; omega
  exact ⟨key 6200 _ _ (c (n * t) 0).1 (c t 0).1, key 1450 _ _ (c (n * t) 0).2.1 (c t 0).2.1, key 600 _ _ (c (n * t) 0).2.2.2 (c t 0).2.2.2,
    fun k => whole 6200 _ _ k (c (n * t) 0).1 (c t 0).1, fun k => whole 1450 _ _ k (c (n * t) 0).2.1 (c t 0).2.1, fun k => whole 600 _ _ k (c (n * t) 0).2.2.2 (c t 0).2.2.2⟩

/-- **Nine employees do not always owe nine times the tax of one.**
Law: line 8 of Form 940 and line 5a of Form 941 multiply the total for all employees.
Says: nine employees with $1,000.90 of FUTA wages each owe $54.05 on Form 940, while nine times the rounded $6.01 is $54.09. For Social Security on the same wages it is $558.50 against 9 x $62.06 = $558.54.
Why: a counterexample with ordinary numbers. The old business layer gave the larger amounts. -/
theorem headcount_counterexample :
    futaYear.run [9 * 100090, 0] = 5405 ∧ 9 * futaYear.run [100090, 0] = 5409 ∧
    ssQuarter.run [9 * 100090] = 55850 ∧ 9 * ssQuarter.run [100090] = 55854 := by decide +kernel

/-- **No health coverage payment without a certified employee, and none below an average of 50 last year.**
Law: IRC 4980H(a): a payment for a month in which "at least one full-time employee of the applicable large employer has been certified to the employer ... as having enrolled" in a subsidized plan, times the employees "during such month";
(c)(1) (a twelfth of the yearly amount); (c)(2)(A) ("an average of at least 50 full-time employees on business days during the preceding calendar year"); (c)(2)(D) (less 30).
Says: with n full-time employees in each of m months with a certified employee and an average of a last year, the payment is zero if m is zero, zero if a is below 50, zero if n is at most 30, and otherwise m times the payment for one month,
rounded to the cent. Fifty employees and no certified employee: nothing. The same employer with twelve such months: $66,800.04.
Why: the first version asked for one headcount and charged twelve months. It took this year's payroll for last year's average and never asked whether anybody had a subsidized plan, so it charged $66,800.04 to an employer that owed nothing
(review 005, finding 1).
Limits: the amounts of 2026; the same number of full-time employees in each of the months; no transition or seasonal worker relief (IRC 4980H(c)(2)(B)). An employer that offers coverage which is too expensive or too thin can owe the other
payment, AcaPaymentInadequateCoverage. -/
theorem acaYear_correct (n a m : Int) :
    acaYear.run [n, a, 0] = 0 ∧ (a < 50 → acaYear.run [n, a, m] = 0) ∧ (n ≤ 30 → acaYear.run [n, a, m] = 0) ∧ (50 ≤ a → acaYear.run [n, a, m] = m * acaNoOffer.run [n, 0]) ∧
    acaYear.run [50, 50, 0] = 0 ∧ acaYear.run [50, 50, 12] = 6680004 := by
  have e : ∀ m, acaYear.run [n, a, m] = if (if (0 : Int) = 1 then 0 else if 50 ≤ (a * 12 * 120 + 0) / (120 * 12) then (1 : Int) else 0) = 1 then acaNoOffer.run [n, 0] * m else 0 := fun _ => rfl
  have big : 50 ≤ a → ∀ m, acaYear.run [n, a, m] = acaNoOffer.run [n, 0] * m := fun h m => by rw [e, ite_eq_left (t := (1 : Int)) (by omega)]; rfl
  have small : a < 50 → ∀ m, acaYear.run [n, a, m] = 0 := fun h m => by rw [e, ite_eq_right (t := (1 : Int)) (by omega)]; rfl
  refine ⟨?_, fun h => small h m, fun h => ?_, fun h => by rw [big h, Int.mul_comm], by decide +kernel, by decide +kernel⟩
  · by_cases h : a < 50
    · exact small h 0
    · rw [big (by omega), Int.mul_zero]
  · by_cases k : a < 50
    · exact small k m
    · rw [big (by omega), (aca_correct n 0 0).2.1 h, Int.zero_mul]

def payrollPeriodRules : List Rule :=
  [paidBefore, payOf, paydaysBefore, quarterWages, quarterSsWages, quarterRtWages, futaWages, ssQuarter, medicareQuarter, ssYear, medicareYear, rtQuarter, rtYear, futaYear,
   yearSs, yearMedicare, yearAdditional, yearIncomeTax, acaYear]
def payrollPeriodCrossChecks : List Param := [line5a, line5c, form940Rate, deferralLimit]
example : payrollPeriodRules.all (·.safe) = true := by decide +kernel
end TaxKernel.Business
