import TaxKernel.Common
/-! Conditions of the rules in `Florida/Employment.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
private def liable : List Condition :=
  [⟨"The employer must pay Florida reemployment tax, for example after paying wages of $1,500 in a quarter or having an employee in 20 weeks of a year", "Department of Revenue, Reemployment Tax; s. 443.1215, Fla. Stat. (2026)",
     "florida/pubs/page_reemployment.txt", "At least one quarterly payroll totaling $1,500 or more"⟩,
   fla "443" "The employer pays contributions and has not chosen to reimburse the state for benefits, as some nonprofit and public employers do" "s. 443.036(39)" "in lieu of contributions"]
def floridaEmployment : List (String × List Condition) :=
  [("FloridaReemploymentTax", liable),
   ("FloridaReemploymentTaxNewEmployer", liable ++
     [fla "443" "The employer's record could be charged with benefits for fewer than eight calendar quarters" "s. 443.131(2)(a)" "whose employment record is chargeable with benefits for less than 8 calendar quarters",
      fla "443" "The employer did not take over a business together with its reemployment tax record" "s. 443.131(3)(g)" "recompute a benefit ratio for the successor employer based on the combined employment records"])]
end TaxKernel.Scope
