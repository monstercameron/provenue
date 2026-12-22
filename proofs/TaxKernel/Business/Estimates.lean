import TaxKernel.Federal.Penalties
import TaxKernel.Florida.Filing
/-!
# Estimated income tax when this year's profit is not known yet

A corporation pays its income tax in four parts during the year, before it knows the year's profit. Both governments offer a safe way out: payments based on *last* year are never short, whatever this year brings
(IRC 6655(d)(1)(B)(ii); s. 220.34(2)(d)1., Fla. Stat.). The two rules here give these payments. They do not ask for this year's profit, so nobody can enter the wrong year.
`CorporateEstimatedInstallment` and `FloridaCorporateInstallment` give the parts when this year's tax is known or estimated.
-/
namespace TaxKernel.Business
open TaxKernel TaxKernel.Federal

def ch220 : String := "florida/statutes/txt/ch220.txt"

def safeInstallment : Rule :=
  { fn := "FederalInstallmentFromLastYear", title := "Federal estimated tax: one installment based on last year", jur := "federal", cat := "income"
    records := ["fed-estimated-tax-corporate"], cite := "IRC 6655(c)(1), (d)(1)"
    doc := "a quarter of the tax on last year's return, rounded up to a cent. A corporation that pays this on each of the four dates owes no addition to tax for underpayment, whatever this year's tax turns out to be."
    conditions :=
      [⟨"Last year had 12 months, and the corporation filed a return for it that showed a tax", "IRC 6655(d)(1), last sentence", usc "6655",
          "Clause (ii) shall not apply if the preceding taxable year was not a taxable year of 12 months, or the corporation did not file a return for such preceding taxable year showing a liability for tax."⟩,
       ⟨"The corporation, with any predecessor, had less than $1,000,000 of taxable income in each of the last three years", "IRC 6655(d)(2)(A), (g)(2)", usc "6655",
          "clause (ii) of paragraph (1)(B) shall not apply in the case of a large corporation."⟩]
    inputs := [amt "priorTax" "Total tax shown on last year's federal return"]
    body := ceilDiv.app [v 0 * estQuarter, rateScale] }

def floridaSafeInstallment : Rule :=
  { fn := "FloridaInstallmentFromLastYear", title := "Florida estimated tax: one instalment based on last year", jur := "florida", cat := "income"
    records := ["fl-corporate-estimated-tax"], cite := "ss. 220.33(1), 220.34(2)(d)1., Fla. Stat. (2026)"
    doc := "one of four equal instalments of the tax on last year's income at this year's rate. Odd cents go into the earliest instalments. A corporation that pays them on time owes no penalty or interest for underpayment, whatever this year's tax turns out to be."
    conditions :=
      [⟨"The corporation filed a Florida return for last year, and that was a full tax year or was short only because the accounting period changed", "s. 220.34(2)(d)1., Fla. Stat. (2026); Form F-2220, instructions", ch220,
          "on the basis of the facts shown on the return for, and the law applicable to, the preceding taxable year"⟩]
    inputs := [amt "priorTax" "Tax on last year's income at this year's rate", ⟨"number", "count", 1, 4, "Which instalment, 1 to 4"⟩]
    body := ceilDiv.app [v 0 * v 1, Florida.estimateParts] - ceilDiv.app [v 0 * (v 1 - 1), Florida.estimateParts] }

def estimateRules : List Rule := [safeInstallment, floridaSafeInstallment]
example : estimateRules.all (·.safe) = true := by decide +kernel

theorem safeInstallment_eval (p : Int) : safeInstallment.run [p] = (p * 25000 + (100000 - 1)) / 100000 := rfl
theorem floridaSafe_eval (x n : Int) : floridaSafeInstallment.run [x, n] = (x * n + (4 - 1)) / 4 - (x * (n - 1) + (4 - 1)) / 4 := rfl

/-- **Federal payments based on last year are enough for every possible tax of this year.**
Law: IRC 6655(d)(1): the required installment is "25 percent of the required annual payment", and that payment is "the lesser of" this year's tax and "100 percent of the tax shown on the return of the corporation for the preceding taxable
year".
Says: for last year's tax p and every tax c of this year, four times the payment is at least the smaller of c and p. The payment is also at least what CorporateEstimatedInstallment asks on each of the four dates, if last year counts and the
corporation is not large. It is never a cent more than needed: four times the payment is less than p plus four cents.
Why: the year on which a payment is based used to be chosen in ordinary code, and no test would have noticed the wrong one. "For every c" is what makes last year the right choice in December, when this year's tax is still unknown.
Limits: a corporation whose tax falls may pay less, by the other rule. The annualized and seasonal methods (6655(e)) are not covered. -/
theorem safeInstallment_enough (p c i n : Int) (hp : 0 < p) (hi : i < 100000000) :
    min c p ≤ 4 * safeInstallment.run [p] ∧ 4 * safeInstallment.run [p] < p + 4 ∧ corpInstallment.run [c, p, 1, i, n] ≤ safeInstallment.run [p] := by
  rw [safeInstallment_eval, corpInstallment_eval]
  have l : corpLesser c p 1 = min c p := by unfold corpLesser; rw [ite_eq_left ⟨rfl, hp⟩]
  simp only [l, ite_eq_right (show ¬ 100000000 ≤ i by omega)]
  unfold quarter
  refine ⟨by omega, by omega, ?_⟩
  repeat' split
  all_goals omega

/-- Paid to Florida up to and including instalment n. -/
def floridaPaid (x : Int) : Nat → Int
  | 0 => 0
  | n + 1 => floridaPaid x n + floridaSafeInstallment.run [x, n + 1]
/-- **Florida payments based on last year are enough for every possible tax of this year, and add up to last year's tax.**
Law: s. 220.34(2)(d), Fla. Stat.: no penalty or interest if "the total amount of all such payments made on or before the last date prescribed" reaches what would be due "if the estimated tax were the lesser amount of" the tax on
last year's facts at this year's rates and "90 percent of the tax finally due"; s. 220.33(1): "four equal installments".
Says: after n of the four payments, the total paid is n quarters of last year's tax x, rounded up to a cent. So it reaches n quarters of the smaller of x and 90% of this year's tax t, whatever t is. After four payments it is exactly x.
Why: Florida tests the total paid so far, not each payment, so odd cents must go into the early ones. Rounding each quarter to the nearest cent could leave the first payment short.
Limits: the statute asks for a declaration only if the expected tax is above $2,500. Form F-2220 repeats no such limit for last year's tax, so the rule has none either; a company that expects $2,500 or less need not pay (see
`installment_sum`). -/
theorem floridaSafe_enough (x t : Int) (n : Nat) (hn : n ≤ 4) :
    Ceil (floridaPaid x n) (x * n) 4 ∧ (10 * x ≤ 9 * t → n * (10 * x) ≤ 40 * floridaPaid x n) ∧ (0 ≤ x → 9 * t ≤ 10 * x → n * (9 * t) ≤ 40 * floridaPaid x n) ∧ floridaPaid x 4 = x := by
  have s : ∀ k : Nat, floridaPaid x k = (x * k + 3) / 4 := by
    intro k; induction k with
    | zero => show (0 : Int) = (x * 0 + 3) / 4; omega
    | succ k ih =>
      show floridaPaid x k + floridaSafeInstallment.run [x, (k : Int) + 1] = _
      rw [ih, floridaSafe_eval]
      rw [show (k : Int) + 1 - 1 = k by omega, show ((k + 1 : Nat) : Int) = (k : Int) + 1 by omega, show (4 : Int) - 1 = 3 by decide]
      omega
  rw [s, s]
  unfold Ceil
  have : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl <;> refine ⟨⟨?_, ?_⟩, fun h => ?_, fun h0 h => ?_, ?_⟩ <;> omega

/-- **Odd cents: $100.01 a year is $25.01 to the IRS each time, and $25.01, then three times $25.00, to Florida.**
Law: as above.
Says: the four amounts for a tax of $100.01.
Why: figures that can be checked in the head. The IRS tests each payment, Florida the total so far. -/
theorem safe_odd_cents : safeInstallment.run [10001] = 2501 ∧ ([1, 2, 3, 4].map fun n => floridaSafeInstallment.run [10001, n]) = [2501, 2500, 2500, 2500] := by decide +kernel

end TaxKernel.Business
