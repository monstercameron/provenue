import Agreement.Basic
import Spec.SelfEmployment
import TaxKernel.Composite
/-! Rules whose answer agrees with a specification written by somebody who saw only the law. -/
namespace Agreement.Independent
open TaxKernel TaxKernel.Composite Spec.SelfEmployment

/-- The specification is author 2 of the trial in `research/process/se400`, copied without a change. The author got the sections of the law and the task, not our rule. The author's own list of
doubtful points, and the results of the other four authors, are in the same directory: two of them round once like this one, three round each part of the tax. -/
theorem seTax_agrees : Agrees seTax selfEmploymentTax "GPT-6.2 Sol, author 2 of 5 in research/process/se400" := ⟨by
  inputs p w
  rounding
  simp only [selfEmploymentTax, classifiedSelfEmploymentTax, netEarningsScaled, statutoryDeductionScaled, ordinaryIncomeScaled, churchIncomeScaled, afterAgreementReliefScaled,
    socialSecurityTaxNumerator, socialSecurityIncomeScaled, medicareTaxNumerator, roundTaxPayment, wagesForContributionLimit, contributionBase2026, socialSecurityRate, medicareRate,
    Spec.roundHalfUp]
  simp
  repeat' split
  all_goals omega⟩

end Agreement.Independent
