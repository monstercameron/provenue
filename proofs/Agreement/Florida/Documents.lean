import Agreement.Basic
import TaxKernel.Florida.Documents
/-! Florida stamp and intangible taxes: our own restatement of ss. 201.02, 201.08 and 199.133, Fla. Stat. (2026), in plain numbers. -/
namespace Agreement.FloridaDocuments
open TaxKernel TaxKernel.Florida Spec

/-- s. 201.02(1)(a): "on each $100 of the consideration therefor the tax shall be 70 cents", also on a fraction of $100. -/
def Own.deed (consideration : Int) : Int := 70 * roundUp consideration 10000
/-- s. 201.08(1): "35 cents on each $100 or fraction thereof of the indebtedness". -/
def Own.mortgage (debt : Int) : Int := 35 * roundUp debt 10000
/-- s. 201.08(1)(a): the same for a note, but the tax "may not exceed $2,450". -/
def Own.note (debt : Int) : Int := upTo (35 * roundUp debt 10000) 245000
/-- s. 199.133(1): "2 mills ... on each dollar": two thousandths. -/
def Own.intangible (debt : Int) : Int := roundHalfUp (2 * debt) 1000

theorem deed_fixed : Fixes deedOther.rule Own.deed := by inputs x; law [Own.deed]
theorem mortgage_fixed : Fixes mortgage.rule Own.mortgage := by inputs x; law [Own.mortgage]
theorem note_fixed : Fixes note Own.note := by inputs x; law [Own.note]
theorem intangible_fixed : Fixes intangible.rule Own.intangible := by inputs x; law [Own.intangible]

end Agreement.FloridaDocuments
