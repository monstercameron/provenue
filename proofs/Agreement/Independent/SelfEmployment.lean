import Agreement.Basic
import Spec.SelfEmployment
import TaxKernel.Composite
/-! Rules whose answer agrees with a specification written by somebody who saw only the law. -/
namespace Agreement.Independent
open TaxKernel TaxKernel.Composite Spec.SelfEmployment

/-- The specification is author 2 of the trial in `research/process/se400`, copied without a change. The author got the sections of the law and the task, not our rule. The author's own list of
doubtful points, and the results of the other four authors, are in the same directory: two of them round once like this one, three round each part of the tax.

`selfEmploymentTax` is the author's own function for the ordinary case. The full function, `classifiedSelfEmploymentTax`, also knows the persons and incomes in the list below. Our rule does not ask for
them and does not state them as conditions, so this theorem does not give the rule the mark "independently specified". -/
theorem seTax_agrees : Agrees seTax selfEmploymentTax "GPT-6.2 Sol, author 2 of 5 in research/process/se400"
    ["nonresident aliens and persons with a religious exemption (IRC 1402(b), (e), (g))",
     "church employee income, with its own limit of $100 (1402(j))",
     "income subject only to the social security law of another country (1401(c))",
     "the optional methods for small earnings (1402(a), (l))",
     "railroad compensation, which also uses up the wage base (1402(b)(1), (d))"] := ⟨by
  inputs p w
  rounding
  simp only [selfEmploymentTax, classifiedSelfEmploymentTax, netEarningsScaled, statutoryDeductionScaled, ordinaryIncomeScaled, churchIncomeScaled, afterAgreementReliefScaled,
    socialSecurityTaxNumerator, socialSecurityIncomeScaled, medicareTaxNumerator, roundTaxPayment, wagesForContributionLimit, contributionBase2026, socialSecurityRate, medicareRate,
    Spec.roundHalfUp]
  simp
  repeat' split
  all_goals omega⟩

end Agreement.Independent
