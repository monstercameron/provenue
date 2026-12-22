import TaxKernel.Library
import TaxKernel.Scope.FederalPayroll
import TaxKernel.Scope.FederalWithholding
import TaxKernel.Scope.FederalIncome
import TaxKernel.Scope.FederalBusiness
import TaxKernel.Scope.FederalPenalties
import TaxKernel.Scope.Composite
import TaxKernel.Scope.FloridaFiling
import TaxKernel.Scope.FloridaSalesMore
import TaxKernel.Scope.FloridaSales
import TaxKernel.Scope.FloridaCorporate
import TaxKernel.Scope.FloridaDocuments
import TaxKernel.Scope.FloridaEmployment
import TaxKernel.Scope.FloridaUtilities
import TaxKernel.Scope.MiamiDadeProperty
import TaxKernel.Scope.MiamiDadeBusinessTax
import TaxKernel.Scope.MiamiDadeCombined
import TaxKernel.Scope.MiamiDadeLocal
import TaxKernel.Scope.FloridaIndustry
import TaxKernel.Scope.FederalSpecial
import TaxKernel.Scope.FederalExcise
import TaxKernel.Scope.FederalAlcohol
import TaxKernel.Scope.Business
/-!
# When a rule applies: conditions added after the proofs

A rule computes an amount from its inputs. Whether the tax applies at all often depends on facts that the rule cannot see: who the taxpayer is, what kind of goods, which election was made. Those facts are conditions, each with a passage of
the law. The first ones stand in the rules themselves. The others were found by comparing every rule with a list of facts that somebody else had made from the law alone (`research/facts/`), and stand here, one file for each file of rules.

A condition is not proved and changes no amount. The portal asks it before it shows a result, and `tools/lawcheck.py` finds its quote in the archived law. `make generate` stops if a name here belongs to no rule or if a rule has the same condition twice.
-/
namespace TaxKernel
open Scope

private def listed : List (String × List Condition) :=
  federalPayroll ++ federalWithholding ++ federalIncome ++ federalBusiness ++ federalPenalties ++ Scope.composite ++
  floridaFiling ++ floridaSalesMore ++ floridaSales ++ floridaCorporate ++ floridaDocuments ++ floridaEmployment ++ floridaUtilities ++ floridaIndustry ++
  miamiDadeProperty ++ miamiDadeBusinessTax ++ miamiDadeCombined ++ miamiDadeLocal ++ federalSpecial ++ federalExcise ++ federalAlcohol
def scopes : List (String × List Condition) := listed ++ business listed

/-- All conditions of a rule: its own, then those listed here. -/
def Rule.allConditions (r : Rule) : List Condition := r.conditions ++ (scopes.filter (·.1 = r.fn)).flatMap (·.2)

/-- Names without a rule, and conditions that a rule has twice. Must be empty. -/
def scopeProblems : List String :=
  let names := Rules.map (·.fn)
  (scopes.filter fun s => !names.contains s.1).map (s!"{·.1}: no such rule") ++
  -- Go splits choice labels on commas. A stray comma shifts later questions
  -- onto the wrong display labels even if the branch numbers are in range.
  (Rules.flatMap fun r => r.inputs.filterMap fun i =>
    if i.unit.startsWith "choice:" && (i.lo != 0 || i.hi + 1 != Int.ofNat (i.unit.splitOn ",").length)
    then some s!"{r.fn}: choice labels disagree with the range of {i.name}"
    else none) ++
  (Rules.flatMap fun r => r.allConditions.filterMap fun c =>
    match c.branch with
    | .always => none
    | .on name vs =>
      if !vs.isEmpty && r.inputs.any (fun i =>
          i.name == name && (i.unit == "flag" || i.unit.startsWith "choice:") &&
          vs.all (fun v => i.lo ≤ v && v ≤ i.hi &&
            (i.unit == "flag" || v < (i.unit.splitOn ",").length))) then none
      else some s!"{r.fn}: invalid branch {name} {vs}") ++
  (Rules.filter fun r => let ts := r.allConditions.map (·.text); ts.eraseDups.length ≠ ts.length).map (s!"{·.fn}: the same condition twice")

end TaxKernel
