import TaxKernel.Tables
import TaxKernel.Florida.Sales
import TaxKernel.Florida.Corporate
import TaxKernel.Florida.Employment
import TaxKernel.Florida.Documents
import TaxKernel.Composite
/-!
# Florida: paying late, paying early, property tax under state law, and yearly filing fees

Law: s. 213.235 with Rule 12-3.0015 and TIPs 26ADM-02 and 26ADM-06 (interest), s. 213.24(3) (collection fee), ss. 220.24 to 220.34 and 220.801 (corporate estimates and late penalties), s. 443.141
(reemployment reports), s. 201.17 (stamp tax), s. 203.01(2) (gross receipts), s. 192.001(6), 193.072, 193.1554, 193.1555, 196.183, 197.162, 197.172 and 197.222 (property tax), art. VII s. 4 of the
Florida Constitution as amended in November 2026, and ss. 605.0213, 607.0122, 607.193, 617.0122, 620.1109 (annual reports). Millage rates are inputs; the Miami-Dade ones belong to `MiamiDade/`.
-/
namespace TaxKernel.Florida
open TaxKernel

def fs (s : String) : String := s ++ ", Fla. Stat. (2026)"
def ch193 : String := "florida/statutes/txt/ch193.txt"
def ch197 : String := "florida/statutes/txt/ch197.txt"
def ch607 : String := "florida/statutes/txt/ch607.txt"
def ratesPage : String := "florida/pubs/page_tax_interest_rates.txt"
def tipInterest : String := "florida/pubs/TIP_26ADM-06.txt"

/-! ## Interest on late state taxes -/

/-- Daily interest factors have nine decimals: 1,000,000,000 means 1. -/
def nineDecimals : Param :=
  { name := "flNineDecimals", value := 1000000000, unit := "scale", shown := "", cite := "", source := "", quote := "" }
def interestYear : Param := ⟨"flInterestYearDays", 365, "count", "365 days", "Rule 12-3.0015(3)(a), F.A.C.", "florida/rules/12-3.0015.txt", "use a year based on 365 days, and 366 days in a leap year"⟩
def interestFirst : Item := ⟨"January to December 2025", ⟨"flInterestRate2025", 12000, "rate", "12%", "TIP 26ADM-06", tipInterest, "01/01/25 – 12/31/25 12% 0.000328767"⟩, []⟩
def interestRest : List Item :=
  [⟨"January to June 2026", ⟨"flInterestRate2026H1", 11000, "rate", "11%", "Department of Revenue, Tax and Interest Rates", ratesPage, "The floating rate of interest is 11% for January 1, 2026 through June 30, 2026."⟩, []⟩,
   ⟨"July to December 2026", ⟨"flInterestRate2026H2", 11000, "rate", "11%", "Department of Revenue, Tax and Interest Rates", ratesPage, "floating rate of interest is 11% for July 1, 2026 through December 31, 2026."⟩, []⟩,
   ⟨"January to June 2027", ⟨"flInterestRate2027H1", 11000, "rate", "11%", "TIP 26ADM-06", tipInterest, "The rate of interest for the period January 1, 2027, through June 30, 2027, is 11%."⟩, []⟩]

def interestFactor : Rule :=
  { fn := "FloridaDailyInterestFactor", title := "Daily interest factor", jur := "florida", cat := "penalty", unit := "billionths"
    records := ["fl-dor-interest"], cite := "Rule 12-3.0015(3), F.A.C."
    doc := "the daily interest factor the Department of Revenue publishes for a yearly rate: rate ÷ days in the year, to nine decimal places (0.000301370 is 301370)."
    inputs := [⟨"annualRate", "rate", 0, 18000, "Yearly rate per 100,000 (11% is 11000)"⟩, ⟨"daysInYear", "count", 365, 366, "365, or 366 in a leap year"⟩]
    body := halfUp.app [v 0 * nineDecimals, rateScale * v 1] }

def reemploymentCap : Param := ⟨"flReemploymentMonthlyCap", 1000, "rate", "1 percent", fs "s. 443.141(1)(a)",
  "florida/statutes/txt/ch443.txt", "the rate of interest may not exceed 1 percent per month"⟩

/-- Apply the statutory maximum to one calendar month's factor before rounding money. -/
def lateFactor (days period kind : Int) : Int :=
  let daily := if period = 0 then 328767 else 301370
  if kind = 1 then min (days * daily) 10000000 else days * daily

def interest : Rule :=
  { fn := "FloridaInterest", title := "Interest on late Florida tax", jur := "florida", cat := "penalty"
    records := ["fl-dor-interest"], cite := "s. 213.235, Fla. Stat. (2026); Rule 12-3.0015, F.A.C.; TIP 26ADM-06"
    doc := "interest the Department of Revenue charges on late tax within one rate period: tax times days late times the daily factor, to the nearest cent. For reemployment, calculate each calendar month separately with its 1% ceiling. Split other debts at rate changes."
    inputs := [amt "tax" "Tax paid late (at most $100 million)" 10000000000, ⟨"days", "count", 0, 366, "Days late inside the period: from the day after the late-after date to the day of payment, both included. If the Department sent a bill and it is paid within 30 days of its date, count only to the date of the bill"⟩,
      choice "period" "When those days fall" ((interestFirst :: interestRest).map (·.label)),
      choice "taxKind" "Tax on the late return or notice" ["Sales or use", "Reemployment", "Documentary stamp", "Fuel", "Other tax or fee listed in TIP 26ADM-06"]]
    body := .letE "annualRate" (pickE (v 2) 0 interestFirst interestRest) <|
      .letE "factor" (v 1 * interestFactor.app [v 4, interestYear]) <|
      .letE "limited" (.ifEq (v 3) 1 (.min (v 5) (.div (reemploymentCap * nineDecimals) rateScale)) (v 5)) <|
      halfUp.app [v 0 * v 6, nineDecimals] }

/-- **Reemployment interest cannot exceed one percent for a calendar month.**
Law: s. 443.141(1)(a), TIP 26ADM-06.
Says: use the daily factor for the chosen period, capping the accumulated factor at 0.01 only for reemployment. Round to cents after applying the factor.
Why: 31 days at the 2025 rate exceed the ceiling. In January 2026 the daily product is lower.
Limits: treats each calendar month independently, including rounding. -/
theorem interest_by_tax (x d k t : Int) :
    interest.run [x,d,k,t] = halfUp.run [x * lateFactor d k t, 1000000000] := by
  have h : interest.run [x,d,k,t] =
      (let f := d * interestFactor.run [if k = 0 then 12000 else if k = 1 then 11000 else if k = 2 then 11000 else 11000, 365]
       halfUp.run [x * (if t = 1 then min f 10000000 else f), 1000000000]) := rfl
  rw [h, show (if k = 1 then (11000 : Int) else if k = 2 then 11000 else 11000) = 11000 by split <;> (try split) <;> rfl]
  unfold lateFactor
  by_cases hk : k = 0
  · simp only [hk, ite_true, show interestFactor.run [12000, 365] = 328767 by decide +kernel]
  · simp only [hk, ite_false, show interestFactor.run [11000, 365] = 301370 by decide +kernel]

theorem interest_reemployment_boundary :
    interest.run [10000000,31,0,1] = 100000 ∧ interest.run [10000000,31,1,1] = 93425 := by decide +kernel

theorem interest_eval (x d k : Int) : interest.run [x, d, k, 0] = halfUp.run [x * d * (if k = 0 then 328767 else 301370), 1000000000] := by
  rw [interest_by_tax, Int.mul_assoc]
  rfl

/-- **The kernel derives every daily interest factor the Department publishes.**
Law: Rule 12-3.0015(3): a year "based on 365 days, and 366 days in a leap year"; the daily rate "will be carried out to nine decimal places"; factors printed in TIP 26ADM-06.
Says: rate ÷ days, rounded half up at the ninth decimal, reproduces all nine different factors printed for 7%, 8%, 9%, 11% and 12% in ordinary and leap years. Cutting off after nine decimals would not: 11%
would give 0.000301369 instead of the published 0.000301370.
Why: "carried out to nine decimal places" sounds like cutting off. The published tables settle that it means rounding, and deriving the factor means a new rate needs one number, not two. -/
theorem interestFactor_published :
    interestFactor.run [11000, 365] = 301370 ∧ interestFactor.run [12000, 365] = 328767 ∧ interestFactor.run [12000, 366] = 327869 ∧ interestFactor.run [11000, 366] = 300546 ∧
    interestFactor.run [9000, 365] = 246575 ∧ interestFactor.run [9000, 366] = 245902 ∧ interestFactor.run [8000, 365] = 219178 ∧ interestFactor.run [7000, 365] = 191781 ∧
    interestFactor.run [7000, 366] = 191257 ∧ (11000 * 1000000000 / (100000 * 365) : Int) = 301369 := by decide +kernel

/-- **Interest: tax × days × published factor, to the nearest cent per period.**
Law: s. 213.235; TIP 26ADM-06: "Multiply the amount of tax due by the number of days late and then by the appropriate daily interest rate factor(s)".
Says: the interest is the nearest cent to tax × days × 0.000328767 for 2025 and × 0.000301370 from January 2026 to June 2027; it is zero for zero days and never falls with more days.
Why: correctness against the published factors, which are not constants of the rule but are computed inside it.
Limits: the law does not state the rounding of each period's product; the Department's examples round it to the cent. -/
theorem interest_correct (x d e : Int) (hx : 0 ≤ x) (hd : d ≤ e) :
    Nearest (interest.run [x, d, 0, 0]) (x * d * 328767) 1000000000 ∧ (∀ k, k ≠ 0 → Nearest (interest.run [x, d, k, 0]) (x * d * 301370) 1000000000) ∧
    (∀ k, interest.run [x, 0, k, 0] = 0) ∧ (∀ k, interest.run [x, d, k, 0] ≤ interest.run [x, e, k, 0]) := by
  refine ⟨?_, fun k hk => ?_, fun k => ?_, fun k => ?_⟩
  · rw [interest_eval, ite_eq_left rfl]; exact halfUp_nearest _ _ (by decide)
  · rw [interest_eval, ite_eq_right hk]; exact halfUp_nearest _ _ (by decide)
  · rw [interest_eval, Int.mul_zero, Int.zero_mul]; rfl
  · rw [interest_eval, interest_eval]
    exact halfUp_mono (by decide) (Int.mul_le_mul_of_nonneg_right (Int.mul_le_mul_of_nonneg_left hd hx) (by split <;> decide))

/-- **All four official interest examples.**
Law: TIP 26ADM-06, Examples 1 and 2; TIP 26ADM-02, Examples 1 and 2.
Says: $2,000 for 21 days is $12.66; $4,000 for 11 days in 2025 and 97 days in 2026 is $14.47 + $116.93 = $131.40; $2,000 for 47 days is $28.33; $5,000 for 72 and 43 days is $118.36 + $64.79 = $183.15.
Why: checks the day count, the factor, the change of rate at New Year and the per-period rounding against the state's own arithmetic. -/
theorem interest_official :
    interest.run [200000, 21, 2, 0] = 1266 ∧ interest.run [400000, 11, 0, 0] = 1447 ∧ interest.run [400000, 97, 1, 0] = 11693 ∧ interest.run [400000, 11, 0, 0] + interest.run [400000, 97, 1, 0] = 13140 ∧
    interest.run [200000, 47, 1, 0] = 2833 ∧ interest.run [500000, 72, 0, 0] = 11836 ∧ interest.run [500000, 43, 1, 0] = 6479 ∧ interest.run [500000, 72, 0, 0] + interest.run [500000, 43, 1, 0] = 18315 := by
  decide +kernel

/-- **Splitting a period at a date where the rate does not change moves the interest by at most a cent.**
Law: Rule 12-3.0015(4): the rate can change on January 1 and July 1; it stayed at 11% on July 1, 2026 and will stay on January 1, 2027.
Says: interest for d + e days differs from interest for d days plus interest for e days by no more than one cent.
Why: software may or may not split at July 1, 2026, since both halves have the same rate. Either is within a cent, so a one-cent difference from a Department bill is not an error. -/
theorem interest_split (x d e k : Int) :
    interest.run [x, d, k, 0] + interest.run [x, e, k, 0] - 1 ≤ interest.run [x, d + e, k, 0] ∧ interest.run [x, d + e, k, 0] ≤ interest.run [x, d, k, 0] + interest.run [x, e, k, 0] + 1 := by
  rw [interest_eval, interest_eval, interest_eval, Int.mul_add, Int.add_mul]
  generalize x * d * (if k = 0 then 328767 else 301370) = a
  generalize x * e * (if k = 0 then 328767 else 301370) = b
  show (a + 1000000000 / 2) / 1000000000 + (b + 1000000000 / 2) / 1000000000 - 1 ≤ (a + b + 1000000000 / 2) / 1000000000 ∧
    (a + b + 1000000000 / 2) / 1000000000 ≤ (a + 1000000000 / 2) / 1000000000 + (b + 1000000000 / 2) / 1000000000 + 1
  omega

/-- **Reemployment tax: the 1% a month ceiling does not matter at 11%, but it did at 12% in every 31-day month.**
Law: s. 443.141(1)(a): interest "calculated in accordance with s. 213.235, except that the rate of interest may not exceed 1 percent per month".
Says: at the 2026 factor, a month of 28 to 31 days costs less than 1%. At the 2025 factor a 31-day month costs 1.0191777%, above the ceiling, while 30 days cost 0.986301%.
Why: a finding. The Department prints one factor table and lists reemployment tax among the taxes it covers, without mentioning the ceiling. The reemployment branch now caps that factor.
Limits: reads "per month" as each calendar month taken alone. -/
theorem reemployment_interest_ceiling :
    (∀ d : Int, d ≤ 31 → d * interestFactor.run [11000, 365] < nineDecimals.value / 100) ∧
    nineDecimals.value / 100 < 31 * interestFactor.run [12000, 365] ∧ 31 * interestFactor.run [12000, 365] = 10191777 ∧ 30 * interestFactor.run [12000, 365] = 9863010 := by
  refine ⟨fun d hd => ?_, by decide +kernel⟩
  rw [show interestFactor.run [11000, 365] = 301370 by decide +kernel]
  show d * 301370 < 1000000000 / 100
  omega

def feeRate : Param := ⟨"flCollectionFeeRate", 10000, "rate", "10 percent", fs "s. 213.24(3)(c)", "florida/statutes/txt/ch213.txt",
  "The fee is equal to 10 percent of the total amount of tax, penalty, and interest which remains unpaid after 90 days"⟩
def feeLeast : Param := ⟨"flCollectionFeeMinimum", 1000, "cents", "$10", fs "s. 213.24(3)(c)", "florida/statutes/txt/ch213.txt", "or $10 for each collection event, whichever is greater."⟩
def collectionFee : AtLeast :=
  { fn := "FloridaCollectionFee", title := "Collection processing fee on old unpaid tax", jur := "florida", cat := "fee", records := ["fl-dor-collection-fee"], cite := fs "s. 213.24(3)"
    doc := "the fee added when a tax bill is still unpaid 90 days after the first notice: 10% of the tax, penalty and interest still owed, at least $10."
    input := amt "unpaid" "Tax, penalty and interest of one unpaid return, payment or audit result, as still unpaid after 90 days; each one has its own fee", rate := feeRate, least := feeLeast }

/-- **The collection fee is $10 up to a debt of $100.04 and 10% above.**
Law: s. 213.24(3)(c): "10 percent ... or $10 for each collection event, whichever is greater".
Says: the fee equals $10.00 exactly when the unpaid amount is $100.04 or less.
Why: the fee is charged on penalty and interest too, so it compounds the cost of ignoring a bill. A $5 balance costs $10 more. -/
theorem collectionFee_edge (x : Int) : (∃ t, Nearest t (x * 10000) 100000 ∧ collectionFee.rule.run [x] = max 1000 t) ∧ (collectionFee.rule.run [x] = 1000 ↔ x ≤ 10004) := by
  obtain ⟨t, h1, h2, _⟩ := collectionFee.correct x
  refine ⟨⟨t, h1, h2⟩, ?_⟩
  show max 1000 ((x * 10000 + 100000 / 2) / 100000) = 1000 ↔ _
  omega

/-! ## Corporate income tax: estimates and late returns -/

def estimateThreshold : Param := ⟨"flEstimatedTaxThreshold", 250000, "cents", "$2,500", fs "s. 220.24(1)", ch220, "if the amount payable as estimated tax can reasonably be expected to be more than $2,500."⟩
def estimateParts : Param := ⟨"flEstimatedTaxInstallments", 4, "count", "four", fs "s. 220.33(1)", ch220, "the estimated tax shall be paid in four equal installments"⟩
def estimateShare : Param := ⟨"flEstimatedTaxRequiredShare", 90000, "rate", "90 percent", fs "s. 220.34(2)(b)1.", ch220, "if the estimated tax were equal to 90 percent of the tax shown on the return for the taxable year"⟩
def estimatePenaltyRate : Param := ⟨"flEstimatedTaxPenaltyRate", 12000, "rate", "12 percent", fs "s. 220.34(2)(a)", ch220,
  "for a penalty in an amount determined at the rate of 12 percent per year upon the amount of any underpayment of estimated tax"⟩

def estimateThree : Param := ⟨"flEstimatedTaxInstallmentsMonth4", 3, "count", "three", fs "s. 220.33(2)", ch220, "the estimated tax shall be paid in three equal installments"⟩
def estimateTwo : Param := ⟨"flEstimatedTaxInstallmentsMonth6", 2, "count", "two", fs "s. 220.33(3)", ch220, "the estimated tax shall be paid in two equal installments"⟩
def estimateStart : Input := choice "firstExpected" "Month of the tax year in which the company could first expect to owe more than $2,500" ["Month 1 to 3", "Month 4 or 5", "Month 6 to 8", "Month 9 to 11"]
def installment : Rule :=
  { fn := "FloridaCorporateInstallment", title := "Florida corporate estimated tax instalment", jur := "florida", cat := "income", records := ["fl-corporate-estimated-tax"], cite := fs "ss. 220.24(1), 220.241(1), 220.33(1) to (4)"
    doc := "one of the equal instalments of estimated Florida corporate income tax: four if the company could expect to owe more than $2,500 in the first three months of its tax year, three if first in month 4 or 5, two if first in month 6 to 8, and one if later. Zero if the estimate is $2,500 or less, and for an instalment that does not exist. Odd cents are spread so that the instalments add up to the estimate."
    conditions :=
      [⟨"The company has not changed its declaration of estimated tax during the year", fs "s. 220.33(6)", ch220, "If an amended declaration is filed, the remaining installments, if any, shall be ratably increased or decreased"⟩,
       ⟨"The tax year has 12 months", fs "s. 220.33(8)", ch220, "The application of this section to taxable years of less than 12 months shall be in accordance with regulations prescribed by the department."⟩]
    inputs := [amt "estimate" "Estimated Florida tax for the year", ⟨"number", "count", 1, 4, "Which instalment, 1 to 4"⟩, estimateStart]
    body := .letE "parts" (.ifEq (v 2) 0 estimateParts (.ifEq (v 2) 1 estimateThree (.ifEq (v 2) 2 estimateTwo 1))) <|
      .ifLe (v 0) estimateThreshold 0 (.ifLe (v 1) (v 3) (halfUp.app [v 0 * v 1, v 3] - halfUp.app [v 0 * (v 1 - 1), v 3]) 0) }
def underpayment : Rule :=
  { fn := "FloridaCorporateUnderpayment", title := "Underpaid Florida corporate instalment", jur := "florida", cat := "income", records := ["fl-corporate-estimated-tax"], cite := fs "s. 220.34(2)(b)"
    doc := "how much one instalment fell short: an equal part of 90% of the tax for the year, less what was paid by the due date. The parts are four, three, two or one, depending on when the company could first expect to owe more than $2,500."
    inputs := [amt "finalTax" "Tax for the year after credits: as shown on the return, or the tax actually owed if no return was filed",
      amt "paid" "Paid on time for this instalment, with any overpayment carried forward. If the last day of June is a Saturday or Sunday, a June instalment is on time only by the last Friday", estimateStart]
    body := .letE "parts" (.ifEq (v 2) 0 estimateParts (.ifEq (v 2) 1 estimateThree (.ifEq (v 2) 2 estimateTwo 1))) <|
      .max 0 (halfUp.app [v 0 * estimateShare, v 3 * rateScale] - v 1) }
def estimateInputs : List Input :=
  [amt "underpayment" "Amount underpaid during these days. A later payment first covers its own instalment; only the rest of it reduces this amount, and then the days before and after it are calculated separately",
   ⟨"days", "count", 0, 500, "Days from the instalment date to payment or to the 1st day of the 5th month after the year, whichever is earlier. For a year that ends on June 30 and began before 2026, it is the 4th month"⟩]
def estimatePenalty : Rule :=
  { fn := "FloridaEstimatedTaxPenalty", title := "Penalty on underpaid Florida corporate estimates", jur := "florida", cat := "penalty", records := ["fl-corporate-estimated-tax"], cite := fs "s. 220.34(2)(a)"
    doc := "the penalty on an underpaid instalment of Florida corporate income tax: 12% a year for the days it was short. Interest comes on top.", inputs := estimateInputs
    body := halfUp.app [v 0 * v 1 * estimatePenaltyRate, rateScale * interestYear] }
def estimateInterest : Rule :=
  { fn := "FloridaEstimatedTaxInterest", title := "Interest on underpaid Florida corporate estimates", jur := "florida", cat := "penalty", records := ["fl-corporate-estimated-tax"], cite := "s. 220.807, Fla. Stat. (2026), Rules 12C-1.034(9)(i), 12C-1.343(5)–(6), TIP 26ADM-06"
    doc := "interest for one rate period on an underpaid instalment. Multiply by days in the period and the published daily factor. Calculate each period separately."
    inputs := estimateInputs ++ [choice "period" "When the days of underpayment fall" ((interestFirst :: interestRest).map (·.label))]
    -- Split the product before applying the nine-decimal factor to keep trillion-cent inputs in range.
    body := .letE "annualRate" (pickE (v 2) 0 interestFirst interestRest) <|
      .letE "factor" (interestFactor.app [v 3, interestYear]) <|
      .letE "amountDays" (v 0 * v 1) <|
      .letE "blocks" (v 5 / nineDecimals.e) <|
      v 6 * v 4 + halfUp.app [.min (nineDecimals.e - 1) (.max 0 (v 5 - v 6 * nineDecimals.e)) * v 4, nineDecimals] }

/-- Number of instalments for each answer: month 1 to 3, 4 or 5, 6 to 8, 9 to 11. -/
def partsFrom (k : Int) : Int := if k = 0 then 4 else if k = 1 then 3 else if k = 2 then 2 else 1
/-- **Four, three, two or one instalment, equal to within a cent, that add up to the estimate.**
Law: s. 220.33(1) to (4): "four equal installments", "three equal installments", "two equal installments", "paid in full"; s. 220.241(1): the filing date depends on when the requirement "is first met": after the 3rd and before the 6th month, after the 5th and
before the 9th, after the 8th and before the 12th; s. 220.24(1): only if "more than $2,500".
Says: above $2,500 the instalments that exist sum to the estimate exactly, each is within one cent of its equal share, and an instalment beyond the last is zero. At $2,500.00 or below, all are zero.
Why: a company whose profit comes late in the year pays larger instalments, not more of them; four quarters would leave it short on the first date. Rounding each share by itself can also miss the total by a cent or two.
Limits: the law gives no date if the requirement is first met in the 12th month. -/
theorem installment_sum (x k : Int) :
    (250000 < x → installment.run [x, 1, k] + installment.run [x, 2, k] + installment.run [x, 3, k] + installment.run [x, 4, k] = x ∧
      (∀ n ∈ [(1 : Int), 2, 3, 4], (n ≤ partsFrom k → x - partsFrom k ≤ partsFrom k * installment.run [x, n, k] ∧ partsFrom k * installment.run [x, n, k] ≤ x + partsFrom k) ∧
        (partsFrom k < n → installment.run [x, n, k] = 0))) ∧ (x ≤ 250000 → ∀ n, installment.run [x, n, k] = 0) := by
  have e (n : Int) : installment.run [x, n, k] = if x ≤ 250000 then 0 else if n ≤ partsFrom k then (x * n + partsFrom k / 2) / partsFrom k - (x * (n - 1) + partsFrom k / 2) / partsFrom k else 0 := rfl
  have p : partsFrom k = 4 ∨ partsFrom k = 3 ∨ partsFrom k = 2 ∨ partsFrom k = 1 := by unfold partsFrom; omega
  refine ⟨fun h => ?_, fun h n => by rw [e, ite_eq_left h]⟩
  simp only [e, ite_eq_right (show ¬ x ≤ 250000 by omega), List.mem_cons, List.not_mem_nil, or_false, forall_eq_or_imp, forall_eq, show (1 : Int) - 1 = 0 from rfl, show (2 : Int) - 1 = 1 from rfl,
    show (3 : Int) - 1 = 2 from rfl, show (4 : Int) - 1 = 3 from rfl]
  rcases p with p | p | p | p <;> rw [p] <;> simp <;> omega

/-- **An estimate of $3,600 is $900, $1,200, $1,800 or $3,600 a time.**
Law: ss. 220.241(1), 220.33(1) to (4).
Says: the first instalment for each of the four starting periods, and no third instalment for a company that starts in month 6 to 8.
Why: figures that can be checked in the head. With a calendar year, a company that first expects the tax in August pays $1,800 before October 1 and $1,800 before January 1. -/
theorem installment_starts : ([0, 1, 2, 3].map fun k => installment.run [360000, 1, k]) = [90000, 120000, 180000, 360000] ∧ installment.run [360000, 2, 2] = 180000 ∧ installment.run [360000, 3, 2] = 0 ∧
    installment.run [360000, 2, 3] = 0 := by decide +kernel

/-- **Paying an equal part of 90% of the final tax by each date is always enough.**
Law: s. 220.34(2)(b)1.: "the amount of the installment which would be required to be paid if the estimated tax were equal to 90 percent of the tax shown on the return ... or, if no return were filed, 90 percent of the tax for such year"; s. 220.33(1) to
(4): four, three, two or one instalment.
Says: the shortfall is zero exactly when the payment reaches the nearest cent to 90% of the tax divided by the number of instalments, and otherwise payment plus shortfall equals that amount. On $10,000 of tax an instalment must reach $2,250, $3,000,
$4,500 or $9,000 for a company that first expects the tax in month 1 to 3, 4 or 5, 6 to 8, or later.
Why: the safe share is 90%, not 100%, so a business that estimates 10% too low owes nothing extra. An earlier version always divided by four and found no shortfall where a company that started late had paid too little.
Limits: the other escape, paying what last year's income would give at this year's rates, is a condition of the penalty and interest rules. -/
theorem underpayment_correct (x p k : Int) : (∃ q, Nearest q (x * 90000) (partsFrom k * 100000) ∧ underpayment.run [x, p, k] = max 0 (q - p) ∧ (underpayment.run [x, p, k] = 0 ↔ q ≤ p)) ∧
    ([0, 1, 2, 3].map fun k => underpayment.run [1000000, 0, k]) = [225000, 300000, 450000, 900000] := by
  have e : underpayment.run [x, p, k] = max 0 (halfUp.run [x * 90000, partsFrom k * 100000] - p) := rfl
  refine ⟨⟨halfUp.run [x * 90000, partsFrom k * 100000], halfUp_nearest _ _ (by unfold partsFrom; omega), e, ?_⟩, by decide +kernel⟩
  rw [e]; omega

theorem estimated_interest_eval (x d k : Int) :
    estimateInterest.run [x, d, k] = halfUp.run [x * d * (if k = 0 then 328767 else 301370), 1000000000] := by
  let n := x * d
  let f := interestFactor.run [if k = 0 then 12000 else if k = 1 then 11000 else if k = 2 then 11000 else 11000, 365]
  have rate : f = if k = 0 then 328767 else 301370 := by
    unfold f
    split <;> (repeat' split) <;> rfl
  change n / 1000000000 * f + halfUp.run [min 999999999 (max 0 (n - n / 1000000000 * 1000000000)) * f, 1000000000] = _
  rw [← rate, show min 999999999 (max 0 (n - n / 1000000000 * 1000000000)) = n - n / 1000000000 * 1000000000 by omega]
  change n / 1000000000 * f + ((n - n / 1000000000 * 1000000000) * f + 500000000) / 1000000000 = (n * f + 500000000) / 1000000000
  rw [Int.sub_mul, show n / 1000000000 * 1000000000 * f = n / 1000000000 * f * 1000000000 by grind]
  omega

/-- **Underpaid estimates draw a fixed penalty and floating interest.**
Law: Rule 12C-1.034(9)(i) directs interest to s. 220.807 and the 12% penalty to s. 220.34(2)(a). Rule 12C-1.343(5) specifies nine decimals for the daily interest rate. See Form F-2220 lines 12–13.
Says: the penalty is 12% a year. Interest uses 0.000328767 a day in 2025 and 0.000301370 from January 2026 through June 2027. Round each charge to cents.
Why: on $10,000 for 100 days in 2026 the penalty is $328.77 and interest $301.37. The two charges differ even though s. 220.34(2)(a) names 12% for both.
Limits: one rate period per calculation. All listed years have 365 days. -/
theorem estimate_charges (x d k : Int) :
    Nearest (estimatePenalty.run [x, d]) (x * d * 12000) (100000 * 365) ∧
    Nearest (estimateInterest.run [x, d, k]) (x * d * (if k = 0 then 328767 else 301370)) 1000000000 ∧
    estimatePenalty.run [1000000, 100] = 32877 ∧ estimateInterest.run [1000000, 100, 1] = 30137 ∧
    estimateInterest.run [1000000000000, 100, 1] = 30137000000 := by
  rw [estimated_interest_eval]
  exact ⟨halfUp_nearest (x * d * 12000) 36500000 (by decide), halfUp_nearest _ _ (by decide), by decide +kernel⟩

def corpLateRate : Param := ⟨"flCorporateLateRate", 10000, "rate", "10 percent", fs "s. 220.801(1)", ch220, "plus an additional 10 percent for each additional month or fraction thereof during which such failure continues"⟩
def corpLateCeiling : Param := ⟨"flCorporateLateCeiling", 50000, "rate", "50 percent", fs "s. 220.801(1)", ch220, "during which such failure continues, not exceeding 50 percent in the aggregate."⟩
def corpNoTaxMonthly : Param := ⟨"flCorporateNoTaxLateMonthly", 5000, "cents", "$50", fs "s. 220.801(2)", ch220,
  "notwithstanding that no tax is shown to be due thereon, a penalty in the amount of $50 for each month or portion thereof"⟩
def corpNoTaxCeiling : Param := ⟨"flCorporateNoTaxLateCeiling", 30000, "cents", "$300", fs "s. 220.801(2)", ch220, "for each month or portion thereof, not to exceed $300 in the aggregate"⟩
def corpLateTax : Late :=
  { fn := "FloridaCorporateLatePenaltyOnTax", title := "Corporate return late, tax due", jur := "florida", records := ["fl-corporate-late-penalty"], cite := fs "s. 220.801(1)"
    doc := "the penalty for a late Florida corporate return on which tax is due: 10% of the unpaid tax for each month or part of a month, at most 50%."
    period := ⟨"months", "count", 0, 1200, "Months late, counting a started month as a whole one"⟩, rate := corpLateRate, ceiling := corpLateCeiling }
/-- The base of both corporate late penalties. -/
def corpUnpaid : Input := amt "tax" "Tax due with the return, less payments made by the original due date and less credits that could be claimed on the date the return was due; 0 if none is left"
def corpLateOnTax : Rule := { corpLateTax.rule with inputs := [corpUnpaid, corpLateTax.period] }
def corpLate : Rule :=
  { fn := "FloridaCorporateLatePenalty", title := "Florida corporate late return penalty", jur := "florida", cat := "penalty", records := ["fl-corporate-late-penalty"], cite := fs "s. 220.801(1)-(3)"
    doc := "the penalty for filing a Florida corporate income tax return late: 10% of the unpaid tax per started month up to 50%, or, if no tax is due, $50 per started month up to $300."
    inputs := [corpUnpaid, ⟨"months", "count", 0, 1200, "Months late, counting a started month as a whole one"⟩]
    body := .ifEq (v 0) 0 (.min (v 1 * corpNoTaxMonthly) corpNoTaxCeiling) (corpLateOnTax.app [v 0, v 1]) }

/-- **A late corporate return with $1 of tax due is penalised less than one with none.**
Law: s. 220.801(1) (percentage of the tax), (2) ("notwithstanding that no tax is shown to be due", $50 a month up to $300), (3) (never both).
Says: with no tax due the penalty is $50 per started month, $300 from the sixth. With tax due it is the capped percentage. Six months late, no tax costs $300.00 and $1.00 of tax costs 50 cents; the
percentage reaches $300 only when the tax is $599.99 or more.
Why: a counterexample to "owing more never costs less". An S corporation or a loss-making company that files late pays more than one owing a few hundred dollars. The rule follows the text.
Limits: subsection (2) applies only to a corporation that also has to file a federal return. -/
theorem corpLate_not_monotone (x n : Int) (hx : 0 < x) (hn : 0 ≤ n) :
    corpLate.run [0, n] = min (n * 5000) 30000 ∧ Nearest (corpLate.run [x, n]) (x * min (n * 10000) 50000) 100000 ∧ corpLate.run [0, 6] = 30000 ∧ corpLate.run [100, 6] = 50 ∧
    (6 ≤ n → (corpLate.run [0, n] ≤ corpLate.run [x, n] ↔ 59999 ≤ x)) := by
  have e : corpLate.run [x, n] = corpLateTax.rule.run [x, n] := by
    show (if x = 0 then _ else _) = _
    rw [ite_eq_right (by omega)]; rfl
  have e0 : corpLate.run [0, n] = min (n * 5000) 30000 := rfl
  refine ⟨e0, ?_, by decide +kernel, by decide +kernel, fun h => ?_⟩
  · rw [e]; exact (corpLateTax.correct (by decide) (by decide) x n n (by omega) hn (Int.le_refl n)).1
  · rw [e, e0, show corpLateTax.rule.run [x, n] = (x * min (n * 10000) 50000 + 100000 / 2) / 100000 from rfl, show min (n * 10000) 50000 = 50000 by omega]
    omega

/-! ## Reemployment tax: late reports and leased workers -/

def rtLateAmount : Param := ⟨"flReemploymentLateAmount", 2500, "cents", "$25", fs "s. 443.141(1)(b)1.", ch443, "for each delinquent report the sum of $25 for each 30 days or fraction thereof that the employing unit is delinquent"⟩
def rtLateDays : Param := ⟨"flReemploymentLateDays", 30, "count", "30 days", fs "s. 443.141(1)(b)1.", ch443, "for each delinquent report the sum of $25 for each 30 days or fraction thereof that the employing unit is delinquent"⟩
def rtLate : Rule :=
  { fn := "FloridaReemploymentLatePenalty", title := "Late reemployment tax report", jur := "florida", cat := "penalty", records := ["fl-reemployment-late-penalty"], cite := fs "s. 443.141(1)(b)1."
    doc := "the penalty for a late quarterly reemployment tax report: $25 for each 30 days or part of 30 days, whatever the tax. Interest on unpaid tax is separate."
    inputs := [⟨"days", "count", 0, 36500, "Days from the due date to the day the report was filed. If it is still missing when the state issues its final assessment, count to that day; filing it later adds the rest"⟩], body := ceilDiv.app [v 0, rtLateDays] * rtLateAmount }

/-- **A late reemployment report costs $25 for every started 30 days, with no maximum.**
Law: s. 443.141(1)(b)1.: "$25 for each 30 days or fraction thereof".
Says: the penalty is $25 times days ÷ 30 rounded up: nothing when on time, $25 for 1 to 30 days, $50 from day 31, and $325 for a full year.
Why: the penalty is owed even when no wages were paid, and unlike the other Florida late penalties it has no ceiling. Four forgotten quarterly reports, one year late each, cost $1,300. -/
theorem rtLate_correct (d : Int) : (∃ k, Ceil k d 30 ∧ rtLate.run [d] = 2500 * k) ∧ (rtLate.run [d] = 2500 ↔ 1 ≤ d ∧ d ≤ 30) ∧ rtLate.run [0] = 0 ∧ rtLate.run [31] = 5000 ∧ rtLate.run [365] = 32500 := by
  have e : rtLate.run [d] = (d + (30 - 1)) / 30 * 2500 := rfl
  refine ⟨⟨ceilDiv.run [d, 30], ceilDiv_ceil d 30 (by decide), ?_⟩, ?_, by decide +kernel⟩
  · rw [Int.mul_comm]; rfl
  · rw [e]; omega

def leasingInitial : Param := ⟨"flLeasingClientInitialRate", 2700, "rate", "2.7%", "Department of Revenue, Reemployment Tax for Professional Employer Organizations", "florida/pubs/page_rt_elc.txt",
  "If the client has no wage and benefit history under the PEO, the client will have the initial rate of .0270 (2.7%)."⟩
def leased : Rule :=
  { fn := "FloridaLeasedWorkerReemploymentTax", title := "Reemployment tax on leased workers", jur := "florida", cat := "payroll", records := ["fl-reemployment-employee-leasing"]
    cite := fs "ss. 443.1216(1)(a)2., 443.1217(2), 443.131"
    doc := "the reemployment tax an employee leasing company owes on one paycheck of a leased worker: at its own rate, or at the client's rate if it made the one-time election to report by client."
    inputs := [amt "wages" taxableWages 10000000000, amt "ytdWages" "Such wages already paid to this worker this year by the same reporting employer or its predecessor",
      ⟨"ownRate", "rate", 100, 6400, "The leasing company's own rate per 100,000"⟩, ⟨"clientRate", "rate", 100, 6400, "The client's rate per 100,000; 2700 for a client without history"⟩,
      choice "method" "Reporting method" ["Leasing company's rate", "Client method"]]
    body := .letE "rate" (.ifEq (v 4) 0 (v 2) (v 3)) <| reemployment.app [v 0, v 1, v 5] }

/-- **Leased workers bear the ordinary tax, and the client method is cheaper exactly when the client's rate is lower.**
Law: s. 443.1216(1)(a)2.: "one-time election to report and pay contributions under the tax identification number and contribution rate for each client".
Says: each method gives the ordinary reemployment tax at the rate it selects; a client without history pays the new employer's 2.7%; and if the client's rate is not above the leasing company's, the client method
never costs more.
Why: the election "is binding on all current and future clients", so its cost should be known before it is made.
Limits: does not treat a worker who moves between methods or companies in mid-year. What happens to the $7,000 wage base then is an open question in the research notes. -/
theorem leased_correct (w y a b : Int) (hw : 0 ≤ w) (hab : b ≤ a) :
    leased.run [w, y, a, b, 0] = reemployment.run [w, y, a] ∧ leased.run [w, y, a, b, 1] = reemployment.run [w, y, b] ∧ leased.run [w, y, a, leasingInitial.value, 1] = reemploymentNew.run [w, y] ∧
    leased.run [w, y, a, b, 1] ≤ leased.run [w, y, a, b, 0] := by
  refine ⟨rfl, rfl, rfl, ?_⟩
  show halfUp.run [min w (max 0 (700000 - y)) * b, 100000] ≤ halfUp.run [min w (max 0 (700000 - y)) * a, 100000]
  exact halfUp_mono (by decide) (Int.mul_le_mul_of_nonneg_left hab (by omega))

/-! ## Stamp tax and gross receipts tax: capped percentage with a $10 minimum -/

/-- So much percent per started period of days up to a ceiling, but not less than a fixed amount once late. -/
structure LateLeast where
  fn : String
  title : String
  records : List String
  cite : String
  doc : String
  rate : Param
  ceiling : Param
  least : Param
  periodDays : Param

def LateLeast.rule (f : LateLeast) : Rule :=
  { fn := f.fn, title := f.title, jur := "florida", cat := "penalty", records := f.records, cite := f.cite, doc := f.doc
    inputs := [amt "tax" "Tax not paid on time", ⟨"days", "count", 0, 36500, "Days late"⟩]
    body := .ifLe (v 1) 0 0 <| .max f.least (atRate (v 0) (.min (ceilDiv.app [v 1, .max 1 f.periodDays] * f.rate) f.ceiling)) }

/-- **Late by days, with a ceiling and a floor.**
Law: s. 201.17(2)(b) and s. 203.01(2)(a): 10 percent, an additional 10 percent "for each additional 30 days, or fraction thereof", at most 50 percent, at least $10 for a late return.
Says: for any member with positive period: on time, nothing. Late, the larger of the minimum and the nearest cent to tax × min(k × rate, ceiling), where k is days ÷ period rounded up. More days never cost less.
Why: three limits interact (started periods, ceiling, minimum); one proof fixes their order for both taxes. -/
theorem LateLeast.correct (f : LateLeast) (hp : 0 < f.periodDays.value) (hr : 0 ≤ f.rate.value) (x d e : Int) (hx : 0 ≤ x) (hd : 0 < d) (hde : d ≤ e) :
    f.rule.run [x, 0] = 0 ∧ (∃ k t, Ceil k d f.periodDays.value ∧ Nearest t (x * min (k * f.rate.value) f.ceiling.value) 100000 ∧ f.rule.run [x, d] = max f.least.value t) ∧
    f.rule.run [x, d] ≤ f.rule.run [x, e] := by
  have ev (d : Int) (h : 0 < d) : f.rule.run [x, d] = max f.least.value (halfUp.run [x * min (ceilDiv.run [d, f.periodDays.value] * f.rate.value) f.ceiling.value, 100000]) := by
    show (if d ≤ 0 then 0 else max f.least.value (halfUp.run [x * min (ceilDiv.run [d, max 1 f.periodDays.value] * f.rate.value) f.ceiling.value, 100000])) = _
    rw [ite_eq_right (by omega), show max 1 f.periodDays.value = f.periodDays.value by omega]
  refine ⟨rfl, ⟨_, _, ceilDiv_ceil d _ hp, halfUp_nearest _ _ (by decide), ev d hd⟩, ?_⟩
  rw [ev d hd, ev e (by omega)]
  have h1 : ceilDiv.run [d, f.periodDays.value] ≤ ceilDiv.run [e, f.periodDays.value] := by
    show (d + (f.periodDays.value - 1)) / f.periodDays.value ≤ (e + (f.periodDays.value - 1)) / f.periodDays.value
    exact Int.ediv_le_ediv hp (by omega)
  have h2 := Int.mul_le_mul_of_nonneg_right h1 hr
  have h3 := halfUp_mono (d := 100000) (by decide) (Int.mul_le_mul_of_nonneg_left
    (show min (ceilDiv.run [d, f.periodDays.value] * f.rate.value) f.ceiling.value ≤ min (ceilDiv.run [e, f.periodDays.value] * f.rate.value) f.ceiling.value by omega) hx)
  omega

def stampLate : LateLeast :=
  { fn := "FloridaStampTaxLatePenalty", title := "Late documentary stamp tax", records := ["fl-doc-stamp-late-penalty"], cite := fs "s. 201.17(2)(b)"
    doc := "the penalty on documentary stamp tax paid late: 10% for each 30 days or part of 30 days, at most 50%, and at least $10 only for a late required return. Interest is separate."
    rate := ⟨"flStampLateRate", 10000, "rate", "10 percent", fs "s. 201.17(2)(b)", ch201, "with an additional 10 percent of any unpaid tax for each additional 30 days, or fraction thereof"⟩
    ceiling := ⟨"flStampLateCeiling", 50000, "rate", "50 percent", fs "s. 201.17(2)(b)", ch201, "not to exceed a total penalty of 50 percent, in the aggregate, of any unpaid tax. In no event shall the penalty be less than $10"⟩
    least := ⟨"flStampLateMinimum", 1000, "cents", "$10", fs "s. 201.17(2)(b)", ch201, "In no event shall the penalty be less than $10 for failure to timely file a tax return required."⟩
    periodDays := ⟨"flStampLateDays", 30, "count", "30 days", fs "s. 201.17(2)(b)", ch201, "10 percent of any unpaid tax if the failure is for not more than 30 days"⟩ }
def stampPenalty : Rule :=
  { stampLate.rule with
    inputs := stampLate.rule.inputs ++ [choice "lateReturn" "Was a required stamp tax return late or still missing after its due date?" ["No", "Yes"]]
    body := .ifLe (v 1) 0 0 <|
      .letE "minimum" (.ifEq (v 2) 1 stampLate.least 0) <|
      .max (v 3) (atRate (v 0) (.min (ceilDiv.app [v 1, .max 1 stampLate.periodDays] * stampLate.rate) stampLate.ceiling)) }

/-- **Only a late required return turns on the $10 stamp penalty minimum.**
Law: s. 201.17(2)(b), "for failure to timely file a tax return required".
Says: for a positive delay the percentage is 10% per started 30 days up to 50%. A shortfall found at recording or audit alone has no $10 floor.
Why: on $5 unpaid for ten days the filing failure changes 50 cents to $10.
Covers: FloridaStampTaxLatePenalty -/
theorem stampPenalty_correct (x d f : Int) :
    stampPenalty.run [x, d, f] = if d ≤ 0 then 0 else
      max (if f = 1 then 1000 else 0) (halfUp.run [x * min (ceilDiv.run [d, 30] * 10000) 50000, 100000]) := rfl

def grossLate : LateLeast :=
  { fn := "FloridaGrossReceiptsLatePenalty", title := "Late gross receipts tax on utilities", records := ["fl-gross-receipts-tax-utilities"], cite := fs "s. 203.01(2)(a)"
    doc := "the penalty on utility gross receipts tax reported and paid late: 10% for each 30 days or part of 30 days, at most 50%, and at least $10."
    rate := ⟨"flGrossReceiptsLateRate", 10000, "rate", "10 percent", fs "s. 203.01(2)(a)", "florida/statutes/txt/ch203.txt", "plus an additional 10 percent of any unpaid tax for each additional 30 days or fraction thereof"⟩
    ceiling := ⟨"flGrossReceiptsLateCeiling", 50000, "rate", "50 percent", fs "s. 203.01(2)(a)", "florida/statutes/txt/ch203.txt",
      "such penalty may not be less than $10 or exceed a total of 50 percent in the aggregate of any unpaid tax"⟩
    least := ⟨"flGrossReceiptsLateMinimum", 1000, "cents", "$10", fs "s. 203.01(2)(a)", "florida/statutes/txt/ch203.txt", "such penalty may not be less than $10 or exceed a total of 50 percent in the aggregate of any unpaid tax"⟩
    periodDays := ⟨"flGrossReceiptsLateDays", 30, "count", "30 days", fs "s. 203.01(2)(a)", "florida/statutes/txt/ch203.txt", "for each additional 30 days or fraction thereof. However, such penalty"⟩ }

/-- **For tax under $20 the $10 minimum and the 50% maximum cannot both hold.**
Law: s. 203.01(2)(a): "such penalty may not be less than $10 or exceed a total of 50 percent in the aggregate of any unpaid tax"; s. 201.17(2)(b) has the same two limits for a late required return.
Says: the penalty is above half of the tax exactly when the tax is below $19.99. On $5 of late tax the rule charges $10.00, although 50% is $2.50. From $19.99 up both limits are met.
Why: a finding: the statute contradicts itself for very small amounts. The rule lets the minimum win, because s. 201.17 says "In no event" about it.
Limits: "above half" is measured against 50% rounded to the nearest cent. -/
theorem lateLeast_conflict (x d : Int) (hx : 0 ≤ x) (hd : 0 < d) :
    (x < 19999 / 10 → (x * 50000 + 50000) / 100000 < grossLate.rule.run [x, d]) ∧ (1999 ≤ x → grossLate.rule.run [x, d] ≤ (x * 50000 + 50000) / 100000) ∧
    grossLate.rule.run [500, 10] = 1000 ∧ stampPenalty.run [x, d, 1] = grossLate.rule.run [x, d] := by
  have e : grossLate.rule.run [x, d] = if d ≤ 0 then 0 else max 1000 ((x * min ((d + (30 - 1)) / 30 * 10000) 50000 + 100000 / 2) / 100000) := rfl
  have h1 : x * min ((d + (30 - 1)) / 30 * 10000) 50000 ≤ x * 50000 := Int.mul_le_mul_of_nonneg_left (by omega) hx
  have h2 : 0 ≤ x * min ((d + (30 - 1)) / 30 * 10000) 50000 := Int.mul_nonneg hx (by omega)
  refine ⟨fun h => ?_, fun h => ?_, by decide +kernel, rfl⟩ <;> rw [e, ite_eq_right (by omega)] <;> omega

/-! ## Property tax under state law -/

/-- A millage in ten-thousandths of a mill times an amount in cents, over 1,000 (dollars per mill) times 10,000. -/
def millageScale : Param :=
  { name := "flMillageScale", value := 10000000, unit := "scale", shown := "", cite := "", source := "", quote := "" }

def levy : Rule :=
  { fn := "FloridaPropertyLevy", title := "Property tax of one taxing authority", jur := "florida", cat := "property", records := ["fl-property-tax-computation"], cite := fs "s. 192.001(6)"
    doc := "the property tax one taxing authority levies on one property: taxable value times its millage rate (tax per $1,000 of value), to the nearest cent. A tax bill is the sum over all authorities."
    inputs := [amt "taxableValue" "Assessed value for this authority less the exemptions that apply to it", ⟨"millage", "mill4", 0, 1000000, "Millage in ten-thousandths of a mill (4.5740 mills is 45740)"⟩]
    body := halfUp.app [v 0 * v 1, millageScale] }

/-- **One levy: value times millage per $1,000, to the nearest cent.**
Law: s. 192.001(6): "the millage is converted to a decimal number representing one one-thousandth of a dollar and then multiplied by the taxable value".
Says: the tax is the nearest cent to value × mills ÷ 1,000, and grows with the value. One mill on $1,000.00 is $1.00; 4.5740 mills on $250,000 is $1,143.50.
Why: a millage has four decimals, and one misplaced decimal is a factor of ten on the largest local tax a business pays.
Limits: no statute or rule says how to round. The kernel rounds each authority's line to the nearest cent, as a tax bill lists them. -/
theorem levy_correct (x y m : Int) (hm : 0 ≤ m) (h : x ≤ y) :
    Nearest (levy.run [x, m]) (x * m) (1000 * 10000) ∧ levy.run [x, m] ≤ levy.run [y, m] ∧ levy.run [100000, 10000] = 100 ∧ levy.run [25000000, 45740] = 114350 :=
  ⟨halfUp_nearest (x * m) 10000000 (by decide), halfUp_mono (d := 10000000) (by decide) (Int.mul_le_mul_of_nonneg_right h hm), by decide +kernel, by decide +kernel⟩

/-- **Rounding every authority's line, instead of the total, moves the bill by at most a cent per extra line.**
Law: none on rounding; s. 192.001(6) defines only the product.
Says: for two authorities on the same value, the sum of the two rounded levies differs from the levy at the combined millage by at most one cent. It can differ: $150 at 0.5 and 0.5 mills gives
8 + 8 = 16 cents, but 1 mill gives 15.
Why: bounds the only open question about the arithmetic of the bill. With ten authorities the two methods can be apart by a few cents, not more. -/
theorem levy_split (x a b : Int) :
    levy.run [x, a] + levy.run [x, b] - 1 ≤ levy.run [x, a + b] ∧ levy.run [x, a + b] ≤ levy.run [x, a] + levy.run [x, b] + 1 ∧
    levy.run [15000, 5000] + levy.run [15000, 5000] = 16 ∧ levy.run [15000, 10000] = 15 := by
  have e (m : Int) : levy.run [x, m] = (x * m + 10000000 / 2) / 10000000 := rfl
  refine ⟨?_, ?_, by decide +kernel⟩ <;> rw [e, e, e, Int.mul_add] <;> omega

def cap26 : Param := ⟨"flNonHomesteadCap2026", 10000, "rate", "10 percent", fs "ss. 193.1554(3), 193.1555(3)", ch193,
  "Any change resulting from such reassessment may not exceed 10 percent of the assessed value of the property for the prior year."⟩
def cap27 : Param := ⟨"flNonHomesteadCap2027", 5000, "rate", "5%", "Art. VII, s. 4(g)(1) and (h)(1), Fla. Const., as amended by HJR 1-F (2026)", "florida/sessionlaws/hjr1F_2026.txt", "Beginning January 1, 2027, five percent (5%)."⟩
def nonHomestead : Rule :=
  { fn := "FloridaNonHomesteadAssessedValue", title := "Assessed value of business and rental property", jur := "florida", cat := "property", records := ["fl-property-nonhomestead-cap", "mdc-nonhomestead-assessment-cap"]
    cite := "ss. 193.1554, 193.1555, Fla. Stat. (2026); art. VII, s. 4(g) and (h), Fla. Const. (as amended November 3, 2026)"
    doc := "the assessed value, for all levies except school levies, of real property that is not a homestead: market value, but at most last year's assessed value plus 10% (2026 roll) or 5% (2027 roll), plus the full value of what was added. After a change of ownership or, for larger and commercial property, a major improvement it is the market value."
    inputs := [amt "justValue" "Just (market) value on January 1", amt "priorAssessed" "Last year's assessed value for non-school levies, less the part for anything removed or destroyed since", choice "roll" "Tax roll" ["2026", "2027"],
      amt "added" "Market value of additions and improvements completed last year, and of the gain from splitting or joining parcels. Leave out rebuilding after a disaster within the size limit of the law",
      choice "reset" "Since the last assessment at market value, was there a sale, foreclosure, transfer of title or control, or a transfer of more than 50% of the owning entity in total across all years? Also yes for a completed improvement raising the value of commercial property or ten or more homes by at least 25%. Title corrections, legal-to-equitable transfers and public exchange trading outside a merger or acquisition do not count. Neither do spousal transfers of property with up to nine homes." ["No", "Yes"]]
    body := .letE "cap" (.ifEq (v 2) 0 cap26 cap27) <| .ifEq (v 4) 1 (v 0) (.min (v 0) (v 1 + atRate (v 1) (v 5) + v 3)) }

theorem nonHomestead_eval (j p k a r : Int) : nonHomestead.run [j, p, k, a, r] = if r = 1 then j else min j (p + (p * (if k = 0 then 10000 else 5000) + 100000 / 2) / 100000 + a) := rfl

/-- **Business property: assessed value never exceeds market value, nor last year's plus 10% (5% from 2027).**
Law: s. 193.1555(3) ("may not exceed 10 percent of the assessed value of the property for the prior year"), (4) (never above just value), (5) ("shall be assessed at just value" in the year after "a qualifying improvement or change of ownership or control"), (6)(a) ("changes, additions, or improvements ... shall be assessed at just value");
HJR 1-F: "Beginning January 1, 2027, five percent (5%)".
Says: for a prior value in whole dollars and no change of ownership, the assessed value is exactly the smaller of market value and 110% (2026) or 105% (2027) of the prior value plus the value of additions. The 2027 result is never above the 2026 one.
After a change of ownership or control it is the market value.
Why: the voters halved the cap in November 2026, but the 2026 bills now being paid still use 10%, and the statute book still says 10%. The roll year must be an input.
Limits: school levies use market value. A Department bulletin treats the amendment as adopted;
certified vote totals were not archived. -/
theorem nonHomestead_correct (j d k a r : Int) (hd : 0 ≤ d) :
    10 * nonHomestead.run [j, 100 * d, 0, a, 0] = min (10 * j) (11 * (100 * d) + 10 * a) ∧ 20 * nonHomestead.run [j, 100 * d, 1, a, 0] = min (20 * j) (21 * (100 * d) + 20 * a) ∧
    nonHomestead.run [j, 100 * d, k, a, r] ≤ j ∧ nonHomestead.run [j, 100 * d, 1, a, r] ≤ nonHomestead.run [j, 100 * d, 0, a, r] ∧ nonHomestead.run [j, 100 * d, k, a, 1] = j := by
  simp only [nonHomestead_eval]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> simp <;> omega

/-- **The assessed value can rise in a year when the market value falls.**
Law: s. 193.1555(3) and (4), Fla. Stat.: the assessed value may rise by up to 10 percent a year and may not exceed just value; HJR 1-F (2026), art. VII, s. 4(g)(1) and (h)(1), Fla. Const.: "Beginning January 1, 2027, five percent (5%)."
Says: for all levies except school levies, a building assessed at $500,000 last year whose market value drops from $1,000,000 to $900,000 is assessed at $550,000 in 2026. On the 2027 roll, with the 5% limit of the amendment, it would be $525,000.
Why: a counterexample to "my value went down, so my tax goes down". The cap defers increases; it does not cancel them. Owners who budget from market trends are caught by this.
Limits: the limit does not protect against school levies. For them the building is assessed at its market value, $900,000. -/
theorem nonHomestead_recapture : nonHomestead.run [90000000, 50000000, 0, 0, 0] = 55000000 ∧ nonHomestead.run [90000000, 50000000, 1, 0, 0] = 52500000 := by decide +kernel

/-- **A sale lifts the cap, and an extension comes on top of it.**
Law: s. 193.1555(5) and (6)(a).
Says: a building assessed at $500,000 with a market value of $900,000 is assessed at $900,000 after a sale. If it was not sold and got an extension worth $80,000, it is assessed at $630,000 on the 2026 roll and at $605,000 on the 2027 roll.
Why: a buyer who budgets with the seller's tax bill is surprised in the next year. Both facts were only sentences in the description of the rule before. -/
theorem nonHomestead_reset : nonHomestead.run [90000000, 50000000, 0, 0, 1] = 90000000 ∧ nonHomestead.run [90000000, 50000000, 0, 8000000, 0] = 63000000 ∧
    nonHomestead.run [90000000, 50000000, 1, 8000000, 0] = 60500000 := by decide +kernel

/-! `FloridaTangibleTaxableValue` (assessed value less $25,000) is defined in `Composite.lean`. -/

def tppTax : Rule :=
  { fn := "FloridaTangiblePropertyTax", title := "Tax on business equipment, one authority", jur := "florida", cat := "property", records := ["fl-property-tangible-personal", "fl-property-tax-computation", "mdc-tpp-return-exemption"]
    cite := fs "ss. 192.001(6), 196.183(1)", doc := "the property tax one authority levies on the business equipment at one site, after the $25,000 exemption if the return was filed on time or waived."
    inputs := [amt "assessedValue" "Value set by the property appraiser for one owner's equipment at the site; separate owners who file separate returns are calculated separately", ⟨"millage", "mill4", 0, 1000000, "Millage in ten-thousandths of a mill"⟩,
      choice "exempt" "Was this year's return filed on time, or did it not have to be filed because an earlier return claimed the exemption and the value has stayed at $25,000 or less, or because the appraiser waived it?" ["No", "Yes"]]
    body := .letE "taxable" (.ifEq (v 2) 1 (Composite.tangibleTaxable.app [v 0]) (v 0)) <| levy.app [v 3, v 1] }

/-- **Equipment worth $25,000 or less bears no tax, and the exemption counts once per site.**
Law: s. 196.183(1): "Each tangible personal property tax return is eligible for an exemption ... of up to $25,000"; "A single return must be filed for each site"; (5): the exemption "does not apply in any year a taxpayer fails to timely file a return that is not waived".
Says: with a return on time or waived, the tax is zero up to $25,000.00 and otherwise is the levy on the excess only. Without it, the tax is the levy on the whole value: at 10 mills, equipment worth $50,000 owes $500.00 instead of $250.00. Two sites filed separately never have a larger taxable value than one return for both, and at most $25,000 less.
Why: a business with several shops loses up to $25,000 of exemption per shop if it files one return for all of them. The theorem prices the mistake.
Limits: vending machines, leased equipment and similar items spread over many places share one exemption. The rule assumes that the return claimed it. -/
theorem tpp_exemption (a b m : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) :
    (a ≤ 2500000 → tppTax.run [a, m, 1] = 0) ∧ (2500000 ≤ a → tppTax.run [a, m, 1] = levy.run [a - 2500000, m]) ∧ tppTax.run [a, m, 0] = levy.run [a, m] ∧
    tppTax.run [5000000, 100000, 0] = 50000 ∧ tppTax.run [5000000, 100000, 1] = 25000 ∧
    Composite.tangibleTaxable.run [a] + Composite.tangibleTaxable.run [b] ≤ Composite.tangibleTaxable.run [a + b] ∧ Composite.tangibleTaxable.run [a + b] ≤ Composite.tangibleTaxable.run [a] + Composite.tangibleTaxable.run [b] + 2500000 := by
  have e : tppTax.run [a, m, 1] = levy.run [max 0 (a - 2500000), m] := rfl
  have e2 (x : Int) : Composite.tangibleTaxable.run [x] = max 0 (x - 2500000) := rfl
  refine ⟨fun h => ?_, fun h => ?_, rfl, by decide +kernel, by decide +kernel, ?_, ?_⟩
  · rw [e, show max 0 (a - 2500000) = 0 by omega]
    show (0 * m + 10000000 / 2) / 10000000 = 0
    omega
  · rw [e, show max 0 (a - 2500000) = a - 2500000 by omega]
  · simp only [e2]; omega
  · simp only [e2]; omega

def tppNoReturnRate : Param := ⟨"flTangibleNoReturnRate", 25000, "rate", "25 percent", fs "s. 193.072(1)(a)", ch193, "For failure to file a return—25 percent of the total tax levied against the property for each year that no return is filed."⟩
def tppLateRate : Param := ⟨"flTangibleLateRate", 5000, "rate", "5 percent", fs "s. 193.072(1)(b)", ch193, "For filing returns after the due date—5 percent of the total tax levied against the property covered by that return for each year"⟩
def tppLateCeiling : Param := ⟨"flTangibleLateCeiling", 25000, "rate", "25 percent", fs "s. 193.072(1)(b)", ch193, "that a return is filed after the due date, but not to exceed 25 percent of the total tax."⟩
def tppOmittedRate : Param := ⟨"flTangibleOmittedRate", 15000, "rate", "15 percent", fs "s. 193.072(1)(c)", ch193, "For property unlisted on the return—15 percent of the tax attributable to the omitted property."⟩
/-- The base of the two penalties on the whole property, s. 193.072(2). -/
def equipmentCharges : Input := amt "tax" "Total property tax on the equipment for the year, with penalties and interest already charged on it"
def tppNoReturn : Flat :=
  { fn := "FloridaTangibleNoReturnPenalty", title := "Equipment tax return not filed", jur := "florida", cat := "penalty", records := ["fl-property-tpp-penalties", "mdc-tpp-late-penalties"], cite := fs "s. 193.072(1)(a)"
    doc := "the penalty for filing no tangible personal property return for a year: 25% of that year's tax.", input := equipmentCharges, rate := tppNoReturnRate }
def tppLate : Late :=
  { fn := "FloridaTangibleLatePenalty", title := "Equipment tax return filed late", jur := "florida", records := ["fl-property-tpp-penalties", "mdc-tpp-late-penalties"], cite := fs "s. 193.072(1)(b)"
    doc := "the penalty for filing a tangible personal property return late: 5% of the year's tax for each month or part of a month, at most 25%."
    period := ⟨"months", "count", 0, 1200, "Months late, counting a started month as a whole one"⟩, rate := tppLateRate, ceiling := tppLateCeiling }
def tppLateRule : Rule := { tppLate.rule with inputs := [equipmentCharges, tppLate.period] }
def tppOmitted : Flat :=
  { fn := "FloridaTangibleOmittedPenalty", title := "Equipment left off the return", jur := "florida", cat := "penalty", records := ["fl-property-tpp-penalties", "mdc-tpp-late-penalties"], cite := fs "s. 193.072(1)(c)"
    doc := "the penalty for leaving property off a tangible personal property return: 15% of the tax on what was left off.", input := amt "tax" "Tax on the omitted property", rate := tppOmittedRate }

/-- **Filing an equipment return late is never worse than not filing, and equals it from the fifth month.**
Law: s. 193.072(1)(a) (25 percent, no return) and (b) (5 percent a month, "not to exceed 25 percent").
Says: for every number of months the late penalty is at most the no-return penalty, and from month five on they are the same amount to the cent.
Why: answers the practical question whether a forgotten return is still worth filing. For the first four months it saves money; afterwards it costs nothing extra. -/
theorem tppLate_vs_none (x n : Int) (hx : 0 ≤ x) : tppLate.rule.run [x, n] ≤ tppNoReturn.rule.run [x] ∧ (5 ≤ n → tppLate.rule.run [x, n] = tppNoReturn.rule.run [x]) := by
  have e : tppLate.rule.run [x, n] = (x * min (n * 5000) 25000 + 100000 / 2) / 100000 := rfl
  have e2 : tppNoReturn.rule.run [x] = (x * 25000 + 100000 / 2) / 100000 := rfl
  have : x * min (n * 5000) 25000 ≤ x * 25000 := Int.mul_le_mul_of_nonneg_left (by omega) hx
  refine ⟨by rw [e, e2]; omega, fun h => ?_⟩
  rw [e, e2, show min (n * 5000) 25000 = 25000 by omega]

/-! ### Discount for early payment -/

def discNov : Param := ⟨"flPropertyDiscountNovember", 4000, "rate", "4 percent", fs "s. 197.162(1)", ch197, "4 percent in the month of November or at any time within 30 days after the sending of the original tax notice"⟩
def discDec : Param := ⟨"flPropertyDiscountDecember", 3000, "rate", "3 percent", fs "s. 197.162(1)", ch197, "3 percent in the following month of December"⟩
def discJan : Param := ⟨"flPropertyDiscountJanuary", 2000, "rate", "2 percent", fs "s. 197.162(1)", ch197, "2 percent in the following month of January"⟩
def discFeb : Param := ⟨"flPropertyDiscountFebruary", 1000, "rate", "1 percent", fs "s. 197.162(1)", ch197, "1 percent in the following month of February"⟩
def discMar : Param := ⟨"flPropertyDiscountMarch", 0, "rate", "zero percent", fs "s. 197.162(1)", ch197, "zero percent in the following month of March"⟩
def discDays : Param := ⟨"flPropertyDiscountNoticeDays", 30, "count", "30 days", fs "s. 197.162(1)", ch197, "4 percent in the month of November or at any time within 30 days after the sending of the original tax notice"⟩
def discountInputs : List Input :=
  [⟨"noticeDay", "count", 1, 121, "Day the tax notice was sent, counted from November 1 as day 1 (use 1 for an earlier day). After a decision of the value adjustment board, the day the corrected notice was sent"⟩,
   ⟨"payDay", "count", 1, 156, "Day of payment, counted the same way: December 1 is 31, January 1 is 62, February 1 is 93, March 1 is 121, March 31 is 151. For mail the postmark counts, online the day of submission. If you asked for a correction of the notice and pay within 30 days after the corrected one, the day you asked"⟩,
   ⟨"daysClosed", "count", 0, 5, "If the last day of a discount period was a Saturday, Sunday or legal holiday and you pay at the collector's office on the next working day: the days from that last day to the payment. Otherwise 0"⟩]

/-- Month ends are calendar facts: November has 30 days, so December ends on day 61, January on 92, February (28 days) on 120. -/
def discountRate : Rule :=
  { fn := "FloridaPropertyDiscountRate", title := "Property tax discount rate by date", jur := "florida", cat := "property", unit := "rate", records := ["fl-property-early-payment-discount", "mdc-property-early-payment-discount"]
    cite := "s. 197.162(1), Fla. Stat. (2026); Rule 12D-13.002(4), F.A.C."
    doc := "the discount rate for paying a property tax bill on a given day before delinquency: 4% in November or within 30 days of the notice, then 3% in December, 2% in January, 1% in February and none in March. A period that ends on a weekend or holiday runs to the next working day for payment at the office. For a February of 28 days."
    inputs := discountInputs
    body := .letE "day" (v 1 - v 2) <| .ifLe (v 3) (.max 30 (v 0 + (discDays - 1))) discNov <| .ifLe (v 3) 61 discDec <| .ifLe (v 3) 92 discJan <| .ifLe (v 3) 120 discFeb discMar }
def discounted : Rule :=
  { discountRate with
    fn := "FloridaPropertyTaxPayment", title := "Property tax after early payment discount", unit := "cents"
    doc := "what to pay on a property tax bill on a given day from November to March: the tax less the discount for that day, the discount being rounded to the nearest cent."
    inputs := amt "tax" "Total of the tax notice" :: discountInputs, body := v 0 - atRate (v 0) (discountRate.app [v 1, v 2, v 3]) }

theorem discountRate_eval (n p c : Int) : discountRate.run [n, p, c] =
    if p - c ≤ max 30 (n + (30 - 1)) then 4000 else if p - c ≤ 61 then 3000 else if p - c ≤ 92 then 2000 else if p - c ≤ 120 then 1000 else 0 := rfl

/-- **The discount calendar matches both official examples.**
Law: Rule 12D-13.002(4)(c)1.b.: notices sent November 6 give "a four-percent discount through December 5", then three percent "(December 6 through 31)"; 2.b.: notices sent January 6 give four percent until
February 4, then "the one-percent discount" for the rest of February.
Says: with the notice on day 6 the rate is 4% through day 35 and 3% on days 36 to 61; with the notice on day 67 it is 4% through day 96 and 1% on days 97 to 120, never 3% or 2%.
Why: "within 30 days after the sending" could mean 30 or 31 days. The examples count the day of sending as the first of the thirty, and the rule follows them. -/
theorem discount_official :
    (∀ p : Int, p ≤ 35 → discountRate.run [6, p, 0] = 4000) ∧ (∀ p : Int, 36 ≤ p → p ≤ 61 → discountRate.run [6, p, 0] = 3000) ∧
    (∀ p : Int, p ≤ 96 → discountRate.run [67, p, 0] = 4000) ∧ (∀ p : Int, 97 ≤ p → p ≤ 120 → discountRate.run [67, p, 0] = 1000) := by
  refine ⟨fun p h => ?_, fun p h1 h2 => ?_, fun p h => ?_, fun p h1 h2 => ?_⟩ <;> rw [discountRate_eval] <;> (repeat' split) <;> omega

/-- **A discount period that ends on a weekend runs to the next working day.**
Law: s. 197.162(4): "If the discount period ends on a Saturday, Sunday, or legal holiday, the discount period, including the zero percent period, extends to the next working day, if payment is delivered to the designated collection office of the
tax collector."
Says: paying c days after a period that ended on a closed day gives the rate of that last day. January 31, 2027 is a Sunday: on a bill of $1,000.00 the owner who pays at the office on Monday, February 1 (day 93) pays $980.00. By mail on that day it is
$990.00.
Why: the earlier version took the discount away a day too early. One day is worth 1% of the bill.
Limits: whether the last day was a legal holiday, and which day was the next working day, is for the user to say. -/
theorem discount_weekend (x n p c : Int) : discountRate.run [n, p, c] = discountRate.run [n, p - c, 0] ∧ discounted.run [x, n, p, c] = discounted.run [x, n, p - c, 0] ∧
    discountRate.run [1, 93, 1] = 2000 ∧ discounted.run [100000, 1, 93, 1] = 98000 ∧ discounted.run [100000, 1, 93, 0] = 99000 := by
  have h : discountRate.run [n, p, c] = discountRate.run [n, p - c, 0] := by rw [discountRate_eval, discountRate_eval, Int.sub_zero]
  refine ⟨h, ?_, by decide +kernel, by decide +kernel, by decide +kernel⟩
  show x - halfUp.run [x * discountRate.run [n, p, c], 100000] = x - halfUp.run [x * discountRate.run [n, p - c, 0], 100000]
  rw [h]

/-- **Waiting never lowers a property tax bill, and a late notice never costs the taxpayer discount.**
Law: s. 197.162(1).
Says: the amount to pay is the tax less the nearest cent to rate × tax; it never falls as the payment day moves later, and never rises when the notice was sent later. With notices sent by November 1 the rates
at the ends of the five months are 4, 3, 2, 1 and 0 percent.
Why: lets a cash-flow plan treat the discount as a simple step function: each month of delay from November to March costs 1% of the bill. -/
theorem discounted_correct (x n m p q c : Int) (hx : 0 ≤ x) (hn : n ≤ m) (hp : p ≤ q) :
    Nearest (x - discounted.run [x, n, p, c]) (x * discountRate.run [n, p, c]) 100000 ∧ discounted.run [x, n, p, c] ≤ discounted.run [x, n, q, c] ∧ discounted.run [x, m, p, c] ≤ discounted.run [x, n, p, c] ∧
    [30, 61, 92, 120, 151].map (fun d => discountRate.run [1, d, 0]) = [4000, 3000, 2000, 1000, 0] := by
  have e (n p : Int) : discounted.run [x, n, p, c] = x - halfUp.run [x * discountRate.run [n, p, c], 100000] := rfl
  have h1 : discountRate.run [n, q, c] ≤ discountRate.run [n, p, c] := by rw [discountRate_eval, discountRate_eval]; (repeat' split) <;> omega
  have h2 : discountRate.run [n, p, c] ≤ discountRate.run [m, p, c] := by rw [discountRate_eval, discountRate_eval]; (repeat' split) <;> omega
  have h3 := halfUp_mono (d := 100000) (by decide) (Int.mul_le_mul_of_nonneg_left h1 hx)
  have h4 := halfUp_mono (d := 100000) (by decide) (Int.mul_le_mul_of_nonneg_left h2 hx)
  refine ⟨?_, by rw [e, e]; omega, by rw [e, e]; omega, by decide +kernel⟩
  rw [e, show x - (x - halfUp.run [x * discountRate.run [n, p, c], 100000]) = halfUp.run [x * discountRate.run [n, p, c], 100000] by omega]
  exact halfUp_nearest _ _ (by decide)

/-! ### Instalment plan -/

def planFirst : Param := ⟨"flInstallmentDiscountJune", 6000, "rate", "6 percent", fs "s. 197.222(1)(a)", ch197, "A 6 percent discount applied against the amount of the installment shall be granted for such payment."⟩
def planSecond : Param := ⟨"flInstallmentDiscountSeptember", 4500, "rate", "4.5 percent", fs "s. 197.222(1)(b)", ch197, "A 4.5 percent discount applied against the amount of the installment shall be granted for such payment."⟩
def planThird : Param := ⟨"flInstallmentDiscountDecember", 3000, "rate", "3 percent", fs "s. 197.222(1)(c)", ch197, "A 3 percent discount applied against the amount of the installment shall be granted for such payment."⟩

/-- A quarter of last year's tax plus half of (this year's minus last year's) is a quarter of (2 × this year's minus last year's). -/
def plan : Rule :=
  { fn := "FloridaPropertyInstallment", title := "Property tax instalment plan", jur := "florida", cat := "property", records := ["fl-property-installment-plan"], cite := fs "s. 197.222(1)"
    doc := "one payment of the property tax instalment plan: a quarter of last year's tax less 6% in June and 4.5% in September; a quarter plus half of the change in tax, less 3% in December and without discount in March, plus instalments missed before."
    inputs := [amt "priorTax" "Actual tax on the property last year", amt "actualTax" "Actual tax this year, known from November (use last year's for payments 1 and 2)",
      ⟨"number", "count", 1, 4, "1 for June 30, 2 for September 30, 3 for December 31, 4 for March 31. If that day is a Saturday, Sunday or legal holiday, payment at the office on the next working day is on time"⟩,
      amt "arrears" "Earlier instalments that were not paid, each at its full amount without discount; 0 if none"]
    body := .letE "current" (.ifEq (v 2) 1 (halfUp.app [v 0 * (rateScale - planFirst), 4 * rateScale]) <| .ifEq (v 2) 2 (halfUp.app [v 0 * (rateScale - planSecond), 4 * rateScale]) <|
      .ifEq (v 2) 3 (halfUp.app [.max 0 (2 * v 1 - v 0) * (rateScale - planThird), 4 * rateScale]) (halfUp.app [.max 0 (2 * v 1 - v 0), 4])) <| v 3 + v 4 }

def planTotal (p a : Int) : Int := plan.run [p, a, 1, 0] + plan.run [p, a, 2, 0] + plan.run [p, a, 3, 0] + plan.run [p, a, 4, 0]
/-- Without arrears. -/
theorem plan_now (p a n : Int) : plan.run [p, a, n, 0] = if n = 1 then (p * 94000 + 400000 / 2) / 400000 else if n = 2 then (p * 95500 + 400000 / 2) / 400000 else
    if n = 3 then (max 0 (2 * a - p) * 97000 + 400000 / 2) / 400000 else (max 0 (2 * a - p) + 4 / 2) / 4 := Int.zero_add _
theorem planTotal_eval (p a : Int) : planTotal p a = (p * 94000 + 400000 / 2) / 400000 + (p * 95500 + 400000 / 2) / 400000 + (max 0 (2 * a - p) * 97000 + 400000 / 2) / 400000 + (max 0 (2 * a - p) + 4 / 2) / 4 := by
  simp [planTotal, plan_now]

/-- **A missed instalment is added to the next one at its full amount.**
Law: s. 197.222(2): "an amount equal to the current installment amount plus any installment amount due but unpaid. Delinquent payments shall be computed without allowance for any discount."
Says: for every payment, what is due is the ordinary instalment plus the arrears, unchanged. If last year's and this year's tax are $4,000 and the September payment was missed, December costs $970.00 + $1,000.00 = $1,970.00.
Why: the discount of the missed payment is lost, but no interest is added before April 1. -/
theorem plan_arrears (p a n r : Int) : plan.run [p, a, n, r] = plan.run [p, a, n, 0] + r ∧ plan.run [400000, 400000, 3, 100000] = 197000 := by
  have e (r : Int) : plan.run [p, a, n, r] = r + (if n = 1 then (p * 94000 + 400000 / 2) / 400000 else if n = 2 then (p * 95500 + 400000 / 2) / 400000 else
    if n = 3 then (max 0 (2 * a - p) * 97000 + 400000 / 2) / 400000 else (max 0 (2 * a - p) + 4 / 2) / 4) := rfl
  exact ⟨by rw [e, e]; omega, by decide +kernel⟩

/-- **The four instalments of the plan add up to 98.5% of this year's tax less 1.875% of last year's.**
Law: s. 197.222(1)(a)-(d): quarters of the prior year's tax, "one-half of any adjustment" in the third and fourth payments, discounts of 6, 4.5, 3 and no percent.
Says: if this year's tax is at least half of last year's, each payment is its statutory formula to the nearest cent and the total is within two cents of 0.985 × this year's tax - 0.01875 × last year's tax. If
the tax did not change, that is 96.625%, a saving of 3.375%.
Why: the statute gives four formulas and no total. The total is what a business compares with paying once.
Limits: if this year's tax is below half of last year's, the last two formulas turn negative; the rule returns zero and a refund is due, which is not modelled. -/
theorem plan_total (p a : Int) (h : p ≤ 2 * a) :
    Nearest (plan.run [p, a, 1, 0]) (p * 94000) 400000 ∧ Nearest (plan.run [p, a, 2, 0]) (p * 95500) 400000 ∧ Nearest (plan.run [p, a, 3, 0]) ((p + 2 * (a - p)) * 97000) 400000 ∧
    Nearest (plan.run [p, a, 4, 0]) (p + 2 * (a - p)) 4 ∧
    394000 * a - 7500 * p - 800000 ≤ 400000 * planTotal p a ∧ 400000 * planTotal p a ≤ 394000 * a - 7500 * p + 800000 := by
  have e1 : plan.run [p, a, 1, 0] = (p * 94000 + 400000 / 2) / 400000 := by simp [plan_now]
  have e2 : plan.run [p, a, 2, 0] = (p * 95500 + 400000 / 2) / 400000 := by simp [plan_now]
  have e3 : plan.run [p, a, 3, 0] = (max 0 (2 * a - p) * 97000 + 400000 / 2) / 400000 := by simp [plan_now]
  have e4 : plan.run [p, a, 4, 0] = (max 0 (2 * a - p) + 4 / 2) / 4 := by simp [plan_now]
  refine ⟨by rw [e1]; exact halfUp_nearest (p * 94000) 400000 (by decide), by rw [e2]; exact halfUp_nearest (p * 95500) 400000 (by decide), ?_, ?_, ?_, ?_⟩
  · rw [e3]; unfold Nearest; omega
  · rw [e4]; unfold Nearest; omega
  · rw [planTotal_eval]; omega
  · rw [planTotal_eval]; omega

/-- **The instalment plan costs more than one payment in November, unless the tax falls by more than a quarter.**
Law: s. 197.222(1) against s. 197.162(1) (4 percent in November).
Says: if this year's tax is at least 75% of last year's, the four instalments together are never less than the single November payment, except for up to two cents of rounding. For an unchanged tax of $4,000
the plan costs $3,865.00 and November costs $3,840.00. If the tax falls to $2,000, the plan costs $1,895.00 against $1,920.00.
Why: a finding. The plan advertises discounts of up to 6%, but half of the money is paid with 3% or nothing off, so it averages 3.375% against 4%, although two of the four payments are
due before November. It helps cash flow only through the December and March payments.
Limits: compares amounts, not the time value of money. A taxpayer in the plan cannot use the November discount. -/
theorem plan_vs_november (p a : Int) (h0 : 0 ≤ a) (h : 3 * p ≤ 4 * a) :
    discounted.run [a, 1, 30, 0] ≤ planTotal p a + 2 ∧ planTotal 400000 400000 = 386500 ∧ discounted.run [400000, 1, 30, 0] = 384000 ∧
    planTotal 400000 200000 = 189500 ∧ discounted.run [200000, 1, 30, 0] = 192000 := by
  refine ⟨?_, by decide +kernel⟩
  have e : discounted.run [a, 1, 30, 0] = a - (a * 4000 + 100000 / 2) / 100000 := rfl
  rw [planTotal_eval, e]
  omega

/-! ### Interest from delinquency -/

def lateReal : Param := ⟨"flPropertyInterestRate", 18000, "rate", "18 percent", fs "s. 197.172(1)", ch197, "Real property taxes shall bear interest at the rate of 18 percent per year from the date of delinquency until a certificate is sold"⟩
def lateRealLeast : Param := ⟨"flPropertyInterestMinimum", 3000, "rate", "3 percent", fs "s. 197.172(1)", ch197, "the minimum charge for delinquent taxes paid prior to the sale of a tax certificate shall be 3 percent."⟩
def lateTangible : Param := ⟨"flTangibleInterestRate", 18000, "rate", "18 percent", fs "s. 197.172(3)", ch197, "Personal property taxes shall bear interest at the rate of 18 percent per year from the date of delinquency until paid"⟩
def delinquency : Rule :=
  { fn := "FloridaPropertyDelinquencyInterest", title := "Interest on delinquent property tax", jur := "florida", cat := "penalty", records := ["fl-property-delinquency-interest"], cite := "ss. 197.162(4), 197.172, 197.333, 197.402(3), Fla. Stat. (2026) and Rule 12D-13.002, F.A.C."
    doc := "interest on delinquent property tax at 18% a year. Before a certificate sale, the minimum for delinquent real property is 3%. A timely postmark or electronic submission counts even if payment arrives later."
    inputs := [amt "tax" "Unpaid property tax",
      ⟨"months", "count", 0, 240, "Calendar months of delinquency. Enter 0 for payment through the last interest-free day, including any extension for office delivery or late mailing of the original bill. Otherwise count every calendar month from the first delinquent day through payment, including both partial months"⟩,
      choice "kind" "Kind of property" ["Real property", "Tangible personal property"]]
    body := .ifEq (v 1) 0 0 <| .ifEq (v 2) 0 (.max (halfUp.app [v 0 * v 1 * lateReal, 12 * rateScale]) (atRate (v 0) lateRealLeast)) (halfUp.app [v 0 * v 1 * lateTangible, 12 * rateScale]) }

/-- **Interest starts with delinquency. The first month costs 3% on real property and 1.5% on equipment.**
Law: ss. 197.162(4), 197.333 and Rule 12D-13.002 govern timely payment. Section 197.172(1), (3) and (4) charges 18 percent a year from delinquency, calculated "from the first day of each month", with a 3 percent minimum for real property before sale.
Says: zero months gives zero interest. For each positive count the personal property charge is 1.5% times months times unpaid tax, rounded once to cents. Real property costs 3% for one or two months and matches personal property thereafter.
Why: delivery to the designated office on Monday, April 2, 2029 still counts as timely after Saturday, March 31. The calendar month alone cannot decide the charge.
Limits: the caller counts the months and checks payment dates. The actual certificate sale ends this calculation even if the sale deadline moved under s. 197.402(3). Advertising costs and fees are separate. -/
theorem delinquency_correct (x n k : Int) (hx : 0 ≤ x) (hn : 1 ≤ n) :
    Nearest (delinquency.run [x, n, 1]) (x * n * 1500) 100000 ∧ (2 ≤ n → delinquency.run [x, n, 0] = delinquency.run [x, n, 1]) ∧ Nearest (delinquency.run [x, 1, 0]) (x * 3000) 100000 ∧
    delinquency.run [x, 1, 0] = delinquency.run [x, 2, 0] ∧ delinquency.run [x, 0, k] = 0 := by
  have e (n : Int) (h : n ≠ 0) : delinquency.run [x, n, 1] = (x * n * 18000 + 1200000 / 2) / 1200000 := by
    show (if n = 0 then 0 else (x * n * 18000 + 1200000 / 2) / 1200000) = _
    rw [ite_eq_right h]
  have e0 (n : Int) (h : n ≠ 0) : delinquency.run [x, n, 0] = max ((x * n * 18000 + 1200000 / 2) / 1200000) ((x * 3000 + 100000 / 2) / 100000) := by
    show (if n = 0 then 0 else max ((x * n * 18000 + 1200000 / 2) / 1200000) ((x * 3000 + 100000 / 2) / 100000)) = _
    rw [ite_eq_right h]
  refine ⟨?_, fun h => ?_, ?_, ?_, rfl⟩
  · rw [e n (by omega)]; unfold Nearest; omega
  · rw [e n (by omega), e0 n (by omega)]
    have : x * 2 ≤ x * n := Int.mul_le_mul_of_nonneg_left h hx
    omega
  · rw [e0 1 (by decide)]; unfold Nearest; omega
  · rw [e0 1 (by decide), e0 2 (by decide)]; omega

theorem delinquency_extension :
    delinquency.run [100000, 0, 0] = 0 ∧ delinquency.run [100000, 1, 0] = 3000 ∧
    delinquency.run [100000, 0, 1] = 0 ∧ delinquency.run [100000, 1, 1] = 1500 := by decide +kernel

/-! ## Annual reports to the Division of Corporations -/

def reportLlc : Param := ⟨"flAnnualReportLlc", 5000, "cents", "$50", fs "s. 605.0213(5)", "florida/statutes/txt/ch605.txt", "For filing an annual report, $50."⟩
def reportCorp : Param := ⟨"flAnnualReportCorporation", 6125, "cents", "$61.25", fs "s. 607.0122(17)", ch607, "Annual report: $61.25."⟩
def reportLp : Param := ⟨"flAnnualReportLimitedPartnership", 41125, "cents", "$411.25", fs "s. 620.1109(7)", "florida/statutes/txt/ch620.txt", "For filing an annual report: $411.25."⟩
def reportNonprofit : Param := ⟨"flAnnualReportNonprofit", 6125, "cents", "$61.25", fs "s. 617.0122(17)", "florida/statutes/txt/ch617.txt", "Annual report: $61.25."⟩
def reportSupplement : Param := ⟨"flAnnualReportSupplement", 8875, "cents", "$88.75", fs "s. 607.193(1)", ch607, "an annual supplemental corporate fee of $88.75 is imposed on each business entity"⟩
def reportLate : Param := ⟨"flAnnualReportLateCharge", 40000, "cents", "$400", fs "s. 607.193(2)(b)", ch607, "a late charge of $400 shall be imposed if the supplemental corporate fee is remitted after May 1"⟩
def sunbiz : String := "florida/pubs/sunbiz_fees.txt"
def printedLlc : Param := ⟨"flAnnualReportLlcPrinted", 13875, "cents", "$138.75", "Division of Corporations fee schedule", sunbiz, "| Annual Report (with supplemental fee) | $138.75 |"⟩
def printedLlcLate : Param := ⟨"flAnnualReportLlcLatePrinted", 53875, "cents", "$538.75", "Division of Corporations fee schedule", sunbiz, "| Annual Report (received after May 1st) | $538.75 |"⟩
def printedCorp : Param := ⟨"flAnnualReportCorporationPrinted", 15000, "cents", "$150.00", "Division of Corporations fee schedule", sunbiz, "| Profit Annual Report (with supplemental fee) | $150.00 |"⟩
def printedCorpLate : Param := ⟨"flAnnualReportCorporationLatePrinted", 55000, "cents", "$550.00", "Division of Corporations fee schedule", sunbiz, "| Profit Annual Report (received after May 1st) | $550.00 |"⟩
def printedLp : Param := ⟨"flAnnualReportLimitedPartnershipPrinted", 50000, "cents", "$500.00", "Division of Corporations fee schedule", sunbiz, "| Annual Report | $411.25 | | Supplemental Fee | $88.75 | | TOTAL | $500.00 |"⟩
def printedLpLate : Param := ⟨"flAnnualReportLimitedPartnershipLatePrinted", 90000, "cents", "$900.00", "Division of Corporations fee schedule", sunbiz, "| Annual Report (received after May 1st) | $900.00 |"⟩
def printedNonprofit : Param := ⟨"flAnnualReportNonprofitPrinted", 6125, "cents", "$61.25", "Division of Corporations fee schedule", sunbiz, "| Non-Profit Annual Report | $61.25 |"⟩

def annualReport : Rule :=
  { fn := "FloridaAnnualReportFee", title := "Annual report fee", jur := "florida", cat := "fee"
    records := ["fl-annual-report-llc", "fl-annual-report-corporation", "fl-annual-report-limited-partnership", "fl-annual-report-nonprofit"]
    cite := fs "ss. 605.0213(5), 607.0122(17), 607.193, 617.0122(17), 620.1109(7)"
    doc := "the yearly fee a registered business pays the Division of Corporations with its annual report, including the supplemental fee, and the $400 late charge after May 1. A check that arrives counts from its postmark. Nonprofit corporations owe neither of the last two."
    inputs := [choice "entity" "Kind of business" ["Limited liability company", "Profit corporation", "Limited partnership", "Nonprofit corporation"], choice "late" "When the report and fee are received" ["By May 1", "After May 1", "A check that arrived after May 1 in an envelope postmarked by May 1"]]
    body := .letE "filing" (.ifEq (v 0) 0 reportLlc (.ifEq (v 0) 1 reportCorp (.ifEq (v 0) 2 reportLp reportNonprofit))) <|
      .letE "lateCharge" (.ifEq (v 1) 1 reportLate 0) <| .ifEq (v 0) 3 (v 2) (v 2 + reportSupplement + v 3) }

/-- **Annual report fees: seven totals on the state's price list equal the sums of the statutory parts.**
Law: s. 605.0213(5) $50, s. 607.0122(17) $61.25, s. 620.1109(7) $411.25, s. 617.0122(17) $61.25, s. 607.193(1) $88.75, s. 607.193(2)(b) $400; the Division of Corporations fee schedule.
Says: on time $138.75 (LLC), $150.00 (corporation), $500.00 (limited partnership), $61.25 (nonprofit); received after May 1, and not by a check with a postmark of May 1 or earlier, $538.75, $550.00 and $900.00, and still $61.25 for a nonprofit.
Why: the late charge is about three times the fee and falls on every LLC that forgets, with or without income. The parts come from four chapters; the printed totals confirm that they were combined correctly.
Limits: reinstatement is excluded by a condition of the rule; its fees are not covered. -/
theorem annualReport_printed :
    [0, 1, 2, 3].map (fun k => annualReport.run [k, 0]) = [printedLlc.value, printedCorp.value, printedLp.value, printedNonprofit.value] ∧
    [0, 1, 2, 3].map (fun k => annualReport.run [k, 1]) = [printedLlcLate.value, printedCorpLate.value, printedLpLate.value, printedNonprofit.value] := by decide +kernel

/-- **A check posted by May 1 is on time, even if it arrives later.**
Law: ss. 605.0118(3) and 607.05032(3): "the check shall be deemed to have been received by the department as of the postmark date appearing on the envelope or package transmitting the check".
Says: for each kind of business the fee with such a check equals the fee by May 1: $138.75 for a limited liability company, not $538.75.
Why: the earlier version looked only at the day of arrival, which costs $400.
Limits: the envelope must arrive; the rule is only for checks. -/
theorem annualReport_postmark : (∀ k : Int, annualReport.run [k, 2] = annualReport.run [k, 0]) ∧ annualReport.run [0, 2] = 13875 := ⟨fun _ => rfl, by decide +kernel⟩

/-! ## Official worked examples for the rules in the other Florida files -/

/-- **Official stamp, intangible, sales, surtax, apportionment and reemployment examples.**
Law: Department of Revenue pages on documentary stamp tax and nonrecurring intangible tax; GT-300015, Tax Calculation; Form DR-15N, line 15(a); Rule 12A-15.004(2)(c); Rule 12C-1.015(4), Corporation W; Form RT-89.
Says: deeds of $180,000, $40,675, $5,000 and $2,500,000 outside Miami-Dade bear $1,260.00, $284.90, $35.00 and $17,500.00. Mortgages: $151,250 bears $302.50; with Florida property worth only $150,000,
$300.00; with half of the value in Florida, $151.25. Sales tax on $50.45 at 6% is $3.03. Of a $7,000 item $2,000 escapes the surtax, and of a $12,000 vehicle $7,000. Corporation W's fraction is 0.462500. Two
employees paid $3,000 four times, or $9,000, $9,000 and $6,000, have taxable wages of $3,000, $3,000, $1,000 and 0, or $7,000, 0 and 0.
Why: checks rules proved in other files against numbers computed by the state. The proofs show that code and formula agree; examples like these are evidence that the formula is the law's. -/
theorem florida_official_examples :
    [18000000, 4067500, 500000, 250000000].map (fun x => deedOther.rule.run [x]) = [126000, 28490, 3500, 1750000] ∧
    intangible.run [15125000, 0, 15125000, 0] = 30250 ∧ intangible.run [15125000, 0, 15000000, 0] = 30000 ∧ intangible.run [15125000, 0, 15125000, 15125000] = 15125 ∧
    salesTaxState.run [5045] = 303 ∧ 700000 - min 700000 surtaxItemLimit.value = 200000 ∧ 1200000 - min 1200000 surtaxItemLimit.value = 700000 ∧
    apportionment.run [500000000, 800000000, 0, 27500000, 7500000, 12500000, 0, 0, 0] = 462500 ∧
    [0, 300000, 600000, 900000].map (fun y => reemployment.run [300000, y, 2700]) = [300000, 300000, 100000, 0].map (fun w => halfUp.run [w * 2700, 100000]) ∧
    [reemployment.run [900000, 0, 2700], reemployment.run [900000, 900000, 2700], reemployment.run [600000, 1800000, 2700]] = [halfUp.run [700000 * 2700, 100000], 0, 0] := by decide +kernel

/-! ## Library lists -/

/-- **Each Florida late penalty uses the percentage, ceiling and minimum of its own law.**
Law: ss. 213.24(3)(c), 220.801(1), 201.17(2)(b), 203.01(2)(a), 193.072(1)(a) to (c), quoted at the constants.
Says: worked amounts on $1,000.00, written from the words of the law and not from the constants. Collection fee: $100. Corporate return with tax due: $100 one month late, $500 at seven months. Stamp tax and gross receipts tax: $100 up to
30 days late, $200 on day 31, $500 at 200 days; on $1.00 of tax, $10 with a late return and 10 cents for late payment alone. Equipment tax: $250 with no return, $50 one month late, $250 at seven months, $150 for property left off the return.
Why: these rules share proofs that hold for any percentage. They would accept 25% for property left off, where the law says 15%. The need was found by planting such faults (bench/mutation). -/
theorem filing_rates :
    collectionFee.rule.run [100000] = 10000 ∧ ([1, 7].map fun m => corpLateTax.rule.run [100000, m]) = [10000, 50000] ∧
    ([1, 30, 31, 200].map fun d => stampPenalty.run [100000, d, 1]) = [10000, 10000, 20000, 50000] ∧ stampPenalty.run [100, 1, 1] = 1000 ∧ stampPenalty.run [100, 1, 0] = 10 ∧
    ([1, 30, 31, 200].map fun d => grossLate.rule.run [100000, d]) = [10000, 10000, 20000, 50000] ∧ grossLate.rule.run [100, 1] = 1000 ∧
    tppNoReturn.rule.run [100000] = 25000 ∧ ([1, 7].map fun m => tppLate.rule.run [100000, m]) = [5000, 25000] ∧ tppOmitted.rule.run [100000] = 15000 := by decide +kernel

def filingRules : List Rule :=
  [interestFactor, interest, collectionFee.rule, installment, underpayment, estimatePenalty, estimateInterest, corpLateOnTax, corpLate, rtLate, leased, stampPenalty, grossLate.rule, levy, nonHomestead,
   tppTax, tppNoReturn.rule, tppLateRule, tppOmitted.rule, discountRate, discounted, plan, delinquency, annualReport]
def LateLeast.params (f : LateLeast) : List Param := [f.rate, f.ceiling, f.least, f.periodDays]
/-- `nineDecimals` and `millageScale` are scales, not law; they are listed because the generated Go code names them. -/
def filingParams : List Param :=
  [nineDecimals, millageScale, interestYear, reemploymentCap] ++ (interestFirst :: interestRest).flatMap Item.params ++
  [feeRate, feeLeast, estimateThreshold, estimateParts, estimateThree, estimateTwo, estimateShare, estimatePenaltyRate, corpLateRate, corpLateCeiling, corpNoTaxMonthly, corpNoTaxCeiling, rtLateAmount, rtLateDays,
   leasingInitial] ++ stampLate.params ++ grossLate.params ++
  [cap26, cap27, tppNoReturnRate, tppLateRate, tppLateCeiling, tppOmittedRate, discNov, discDec, discJan, discFeb, discMar, discDays, planFirst, planSecond, planThird, lateReal, lateRealLeast,
   lateTangible, reportLlc, reportCorp, reportLp, reportNonprofit, reportSupplement, reportLate, printedLlc, printedLlcLate, printedCorp, printedCorpLate, printedLp, printedLpLate, printedNonprofit]

example : filingRules.all (·.safe) = true := by decide +kernel
end TaxKernel.Florida
