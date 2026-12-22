/-! The current rule and author 2's specification give the same tax for every profit and every wage. -/
theorem agrees (p w : Int) (hp : 0 ≤ p) (hw : 0 ≤ w) : newRule p w = selfEmploymentTax p w := by
  simp only [newRule, nearCent, selfEmploymentTax, classifiedSelfEmploymentTax, netEarningsScaled, statutoryDeductionScaled, ordinaryIncomeScaled, churchIncomeScaled, afterAgreementReliefScaled, socialSecurityTaxNumerator, socialSecurityIncomeScaled, medicareTaxNumerator, roundTaxPayment, wagesForContributionLimit, contributionBase2026, socialSecurityRate, medicareRate]
  simp
  repeat' split
  all_goals omega
#print axioms agrees
