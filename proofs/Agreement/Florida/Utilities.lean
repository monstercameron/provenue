import Agreement.Basic
import TaxKernel.Florida.Utilities
/-! Florida communications, gross receipts, fuel and surplus lines taxes: our own restatement in plain numbers. -/
namespace Agreement.FloridaUtilities
open TaxKernel TaxKernel.Florida Spec

/-- s. 202.12(1)(a): "4.92 percent"; s. 203.01(1)(b)3.: "An additional rate of 0.15 percent"; s. 203.01(1)(b)2.: "2.37 percent"; s. 202.12(1)(b): "9.07 percent" on satellite service.
s. 202.125(1) frees a landline in a private home from the first two. One rounding for the bill. -/
def Own.communications (charge service : Int) : Int :=
  let salesTax := if service = 0 then 4920 else if service = 1 then 0 else 9070
  let additional := if service = 0 then 150 else 0
  percentOf charge (salesTax + additional + 2370)

/-- s. 202.19: the local rate on the sales price, rounded on its own (s. 202.16(3)(b)). -/
def Own.localCommunications (charge localRate : Int) : Int := percentOf charge localRate

/-- s. 203.01(1)(b)1.: "2.5 percent". -/
def Own.grossReceipts (receipts : Int) : Int := percentOf receipts 2500

/-- s. 203.01(1)(e)1.: "dividing the number of cubic feet delivered by 1,000, multiplying the resulting number by the index price, and applying the rate". The prices are those of TIP 25B06-01
(July 2025 to June 2026) and TIP 26B06-01R (July 2026 to June 2027). Rounded once, at the end. -/
def Own.gasIndex (cubicFeet customer period : Int) : Int :=
  let price := if period = 0 then line customer [2602, 1181, 467] else line customer [2548, 1219, 694]
  roundHalfUp (cubicFeet * price * 25) (1000 * 1000)

/-- The totals the Department of Revenue prints for Miami-Dade gasoline ("$0.42025", "$0.43025") and diesel in all counties ("$0.389", "$0.399"), in thousandths of a cent per gallon. -/
def Own.fuel (hundredthGallons fuel : Int) : Int := roundHalfUp (hundredthGallons * line fuel [42025, 38900, 43025, 39900]) 100000

/-- s. 626.932(1): "4.94 percent of all gross premiums". -/
def Own.surplusLines (premium : Int) : Int := percentOf premium 4940

/-- s. 626.921(3)(f): "a service fee of up to 0.3 percent, as determined by the office, of the total gross premium". -/
def Own.surplusFee (premium feeRate : Int) : Int := percentOf premium (upTo feeRate 300)

theorem communications_fixed : Fixes communications.rule Own.communications := by inputs c s; each_choice s <;> law [Own.communications]
theorem localCommunications_fixed : Fixes localCommunications Own.localCommunications := by inputs c r; plain [Own.localCommunications]
theorem grossReceipts_fixed : Fixes grossReceipts.rule Own.grossReceipts := by inputs r; law [Own.grossReceipts]
theorem gasIndex_fixed : Fixes gasIndex Own.gasIndex := by
  inputs c k p; unfold Own.gasIndex; dsimp only; rw [halfUp_eq (by decide)]
  rw [finer (q := 25) (d' := 1000 * 1000) 100 (h := by decide)]; each_choice k <;> each_choice p <;> rfl
theorem fuel_fixed : Fixes fuel.rule Own.fuel := by
  inputs g k; rw [halfUp_eq (by decide)]; refine finer 10 (h := ?_); each_choice k <;> decide
theorem surplusLines_fixed : Fixes surplusLines.rule Own.surplusLines := by inputs p; law [Own.surplusLines]
theorem surplusFee_fixed : Fixes surplusFee Own.surplusFee := by inputs p r; plain [Own.surplusFee]

end Agreement.FloridaUtilities
