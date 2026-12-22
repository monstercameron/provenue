import Agreement.Basic
import TaxKernel.Florida.Employment
/-! Florida reemployment tax: our own restatement of ss. 443.1217 and 443.131, Fla. Stat. (2026), in plain numbers. -/
namespace Agreement.FloridaEmployment
open TaxKernel TaxKernel.Florida Spec

/-- s. 443.1217(2)(b)2.: not taxed are wages "during a calendar year in excess of the first $7,000 of remuneration paid to the individual".
The taxable part of a paycheck is what it adds to the first $7,000 of the year. -/
def Own.taxableWages (wages ytdWages : Int) : Int := upTo (ytdWages + wages) 700000 - upTo ytdWages 700000

/-- s. 443.131(3): the employer's assigned rate on taxable wages. -/
def Own.reemployment (wages ytdWages rate : Int) : Int := percentOf (Own.taxableWages wages ytdWages) rate

/-- s. 443.131(2)(a): "shall pay contributions at the initial rate of 2.7 percent". -/
def Own.reemploymentNew (wages ytdWages : Int) : Int := percentOf (Own.taxableWages wages ytdWages) 2700

theorem taxable (w y : Int) (_ : 0 ≤ w) : min (y + w) 700000 - min y 700000 = Own.taxableWages w y := by unfold Own.taxableWages upTo; omega

theorem reemployment_fixed : Fixes reemployment Own.reemployment := fixes fun w hw _ y _ _ r _ _ => by
  rw [Own.reemployment, ← taxable w y hw]; exact near (reemployment_correct w y r hw)
theorem reemploymentNew_fixed : Fixes reemploymentNew Own.reemploymentNew := fixes fun w hw _ y _ _ => by
  rw [Own.reemploymentNew, ← taxable w y hw]; exact near (reemployment_correct w y 2700 hw)

end Agreement.FloridaEmployment
