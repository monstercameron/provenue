import Agreement.Basic
import TaxKernel.Florida.Documents
/-! Florida stamp and intangible taxes: our own restatement of ss. 201.02, 201.08 and 199.133, Fla. Stat. (2026), in plain numbers. -/
namespace Agreement.FloridaDocuments
open TaxKernel TaxKernel.Florida Spec

/-- s. 201.02(1)(a): "on each $100 of the consideration therefor the tax shall be 70 cents", also on a fraction of $100. -/
def Own.deed (consideration : Int) : Int := 70 * roundUp consideration 10000
/-- s. 201.08(1)(b): "35 cents on each $100 or fraction thereof of the indebtedness"; if tax was paid on the note before, tax is paid "on the amount of the indebtedness ... which exceeds the
aggregate amount upon which tax was previously paid". -/
def Own.mortgage (debt alreadyTaxed : Int) : Int := 35 * roundUp (excess debt alreadyTaxed) 10000
/-- s. 201.08(1)(a): the same for a note, but the tax "may not exceed $2,450". -/
def Own.note (debt : Int) : Int := upTo (35 * roundUp debt 10000) 245000
/-- s. 199.133(1): "2 mills ... on each dollar": two thousandths. s. 199.145(4)(b): after a refinancing with the same lender or its assignee and continued liability only "on the excess" over the old balance and its interest.
s. 199.133(2): only the portion "which bears the same ratio to the entire principal balance ... as the value of the real property situated in this state bears to the value of all of the security",
and "In no event" more than "the value of the real property situated in this state". The law rounds neither the ratio nor the portion, so the only rounding is that of the tax.
Two mills is one part in 500. Zero Florida value gives zero even when all security has zero value. -/
def Own.intangible (debt alreadyTaxed floridaValue otherValue : Int) : Int :=
  let new := excess debt alreadyTaxed
  if new ≤ floridaValue + otherValue then roundHalfUp (new * floridaValue) (max 1 (floridaValue + otherValue) * 500) else roundHalfUp floridaValue 500

theorem deed_fixed : Fixes deedOther.rule Own.deed := by inputs x; law [Own.deed]
theorem mortgage_fixed : Fixes mortgage Own.mortgage := by inputs x t; law [Own.mortgage]
theorem note_fixed : Fixes note Own.note := by inputs x; law [Own.note]
theorem intangible_fixed : Fixes intangible Own.intangible := by
  inputs x t f o
  change intangible.run [x, t, f, o] = Own.intangible x t f o
  rw [intangible_eval x t f o (by omega) (by omega)]
  simp only [Own.intangible, excess_eq]
  split <;> apply halfUp_eq <;> omega

/-- $100 million of debt, one third of the security in Florida: the law gives $66,666.67. -/
example : Own.intangible 10000000000 0 100000000000 200000000000 = 6666667 := by decide

end Agreement.FloridaDocuments
