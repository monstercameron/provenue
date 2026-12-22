import TaxKernel.Tables
import TaxKernel.Federal.Withholding
import TaxKernel.Federal.Payroll
import TaxKernel.Federal.Income
import TaxKernel.Florida.Sales
import TaxKernel.Florida.Corporate
import TaxKernel.Florida.Employment
import TaxKernel.Florida.Documents
import TaxKernel.Composite
import TaxKernel.Names
import TaxKernel.Print
import TaxKernel.Federal.Alcohol
import TaxKernel.Federal.Business
import TaxKernel.Federal.Return
import TaxKernel.Federal.Penalties
import TaxKernel.Federal.Special
import TaxKernel.Florida.SalesMore
import TaxKernel.Florida.Utilities
import TaxKernel.Florida.Filing
import TaxKernel.Florida.Industry
import TaxKernel.MiamiDade.Property
import TaxKernel.MiamiDade.Local
import TaxKernel.MiamiDade.BusinessTax
import TaxKernel.MiamiDade.Combined
import TaxKernel.Business.Payroll
import TaxKernel.Business.Sales
import TaxKernel.Business.Estimates
import TaxKernel.Business.Taxes
/-!
# The library: every rule and constant that is shipped, and the checks that hold for all of them
-/
namespace TaxKernel

def Params : List Param :=
  [rateScale, ucentsPerCent, ucentsPerCentHundredths, hundredDollars] ++ Federal.withholdingParams ++ Federal.payrollParams ++ Federal.incomeParams ++
  Florida.salesParams ++ Florida.corporateParams ++ Florida.employmentParams ++ Florida.documentParams ++ Composite.compositeParams ++
  Federal.businessParams ++ Federal.returnParams ++ Federal.penaltyParams ++ Federal.specialParams ++ Federal.exciseParams ++ Federal.alcoholTobaccoParams ++ Florida.salesMoreParams ++ Florida.utilityParams ++ Florida.filingParams ++ Florida.industryParams ++
  MiamiDade.propertyParams ++ MiamiDade.localParams ++ MiamiDade.businessTaxParams

/-- Numbers printed on official forms that appear only in theorems, and the words that fix the period of a tax. They are checked against the archived law like all others but are not constants of the Go code. -/
def CrossChecks : List Param := Federal.exciseCrossChecks ++ Federal.specialCrossChecks ++ Business.payrollPeriodCrossChecks ++ Business.periodParams

def Rules : List Rule :=
  [halfUp, ceilDiv] ++ Federal.withholdingRules ++ Federal.payrollRules ++ Federal.incomeRules ++
  Florida.salesRules ++ Florida.corporateRules ++ Florida.employmentRules ++ Florida.documentRules ++ Composite.compositeRules ++
  Federal.businessRules ++ Federal.returnRules ++ Federal.penaltyRules ++ Federal.specialRules ++ Federal.exciseRules ++ Federal.alcoholTobaccoRules ++ Florida.salesMoreRules ++ Florida.utilityRules ++ Florida.filingRules ++ Florida.industryRules ++
  MiamiDade.propertyRules ++ MiamiDade.localRules ++ MiamiDade.businessTaxRules ++ MiamiDade.combinedRules ++ Business.payrollPeriodRules ++ Business.saleRules ++ Business.estimateRules

/-- **No rule can overflow, divide by zero or leave its declared range.**
Law: none; this is about the machine.
Says: the interval check succeeds for every shipped rule on its whole input range.
Why: it is the hypothesis of `Rule.go_correct`. -/
theorem all_safe : ∀ r ∈ Rules, r.safe = true := by
  have h : Rules.all (·.safe) = true := by decide +kernel
  exact fun r hr => List.all_eq_true.1 h r hr

/-- **For every shipped rule and every accepted input, the Go code computes the specified number.**
Law: none; this is the bridge from mathematics to the program.
Says: running the rule with Go's int64 semantics neither panics nor wraps, and returns the exact mathematical value.
Why: every other theorem is about mathematics. This one carries them over to the source code.
Limits: relies on the model of Go arithmetic in `Lang.lean`, on the printer (checked by parsing its output back) and on the Go compiler. -/
theorem go_computes_spec : ∀ r ∈ Rules, ∀ ρ, r.Dom ρ → evalGo ρ r.body = some (r.run ρ) :=
  fun r hr ρ h => r.go_correct (all_safe r hr) ρ h

theorem rules_scoped : Rules.all (fun r => r.body.scoped r.inputs.length) = true := by decide +kernel
theorem calls_covered : covers (fun c => key c.1) (fun q => key q.fn) (fun c q => same q.body c.2) 7 (Rules.flatMap (·.body.calls)) Rules = true := by decide +kernel
theorem constants_covered : covers (fun c => key c.1) (fun p => key p.name) (fun c p => decide (p.value = c.2)) 9 (Rules.flatMap (·.body.csts)) Params = true := by
  decide +kernel
theorem names_distinct : distinct 7 ((Rules.map (·.fn)).map key) = true := by decide +kernel
theorem all_names_distinct : distinct 9 ((Rules.map (lowerFirst ·.fn) ++ Params.map (·.name)).map key) = true := by decide +kernel

/-- **Calls and constants mean what their names say.**
Law: none.
Says: whenever a rule calls another by name, the body it was proved with is the body shipped under that name; every named constant has the one value listed in `Params`; no
variable is out of scope; exported functions, internal functions and constants all have different names.
Why: the Go code refers to functions and constants by name, while the proofs refer to their contents. This closes the gap between the two. -/
theorem all_consistent :
    (∀ r ∈ Rules, r.body.scoped r.inputs.length = true ∧ (∀ c ∈ r.body.calls, ∃ q ∈ Rules, q.fn = c.1 ∧ q.body = c.2) ∧
      (∀ c ∈ r.body.csts, ∃ p ∈ Params, p.name = c.1 ∧ p.value = c.2)) ∧
    (Rules.map (·.fn)).Nodup ∧ (Rules.map (lowerFirst ·.fn) ++ Params.map (·.name)).Nodup := by
  refine ⟨fun r hr => ⟨List.all_eq_true.1 rules_scoped r hr, fun c hc => ?_, fun c hc => ?_⟩, nodup_of_keys 7 names_distinct, nodup_of_keys 9 all_names_distinct⟩
  · obtain ⟨q, hq, e, m⟩ := covers_mem _ _ _ _ _ _ calls_covered c (List.mem_flatMap.2 ⟨r, hr, hc⟩)
    exact ⟨q, hq, (key_injective e).symm, same_eq _ _ m⟩
  · obtain ⟨p, hp, e, m⟩ := covers_mem _ _ _ _ _ _ constants_covered c (List.mem_flatMap.2 ⟨r, hr, hc⟩)
    exact ⟨p, hp, (key_injective e).symm, of_decide_eq_true m⟩

end TaxKernel
