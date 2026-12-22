/-! The current rule and author 4's specification give the same tax for every profit and every wage. -/
open SelfEmployment in
theorem agrees (p w : Int) (hp : 0 ≤ p) (hw : 0 ≤ w) : newRule p w = selfEmploymentTax p w := by
  simp only [newRule, nearCent, selfEmploymentTax, selfEmploymentTaxOf, outsideTheTax, payableCents, oasdiTax, hospitalTax, oasdiIncome, hospitalIncome, partOverBase, baseLeftAfterWages, netEarnings, deductionForTax, halfSumOfRates, oasdiRate, hospitalRate, underMinimum, minimumNetEarnings, earningsParts, taxParts, rateParts, contributionBase]
  by_cases h : p * 1847 < 80000000
  · have h' : p * 2000 - p * 153 < 80000000 := by omega
    simp [h']
    omega
  · have h' : ¬ p * 2000 - p * 153 < 80000000 := by omega
    simp [h']
    repeat' split
    all_goals omega
#print axioms agrees
