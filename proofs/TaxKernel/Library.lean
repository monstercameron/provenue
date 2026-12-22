import TaxKernel.Tables
import TaxKernel.Federal.Withholding
import TaxKernel.Federal.Payroll
import TaxKernel.Federal.Income
import TaxKernel.Florida.Sales
import TaxKernel.Florida.Corporate
import TaxKernel.Florida.Employment
import TaxKernel.Florida.Documents
import TaxKernel.Composite
/-!
# The library: every rule and constant that is shipped, and the checks that hold for all of them
-/
namespace TaxKernel

def Params : List Param :=
  [rateScale, ucentsPerCent, ucentsPerCentHundredths, hundredDollars] ++ Federal.withholdingParams ++ Federal.payrollParams ++ Federal.incomeParams ++
  Florida.salesParams ++ Florida.corporateParams ++ Florida.employmentParams ++ Florida.documentParams ++ Composite.compositeParams

def Rules : List Rule :=
  [halfUp, ceilDiv] ++ Federal.withholdingRules ++ Federal.payrollRules ++ Federal.incomeRules ++
  Florida.salesRules ++ Florida.corporateRules ++ Florida.employmentRules ++ Florida.documentRules ++ Composite.compositeRules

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

/-- **Calls and constants mean what their names say.**
Law: none.
Says: whenever a rule calls another by name, the body it was proved with is the body shipped under that name; every named constant has the one value listed in `Params`; no
variable is out of scope; rule and constant names are unique.
Why: the Go code refers to functions and constants by name, while the proofs refer to their contents. This closes the gap between the two. -/
theorem all_consistent :
    Rules.all (fun r => r.body.scoped r.inputs.length &&
      r.body.calls.all (fun c => Rules.any fun q => q.fn == c.1 && same q.body c.2) &&
      r.body.csts.all (fun c => Params.any fun p => p.name == c.1 && p.value == c.2)) = true ∧
    (Rules.map (·.fn)).Nodup ∧ (Params.map (·.name)).Nodup := by decide +kernel

end TaxKernel
