import TaxKernel.Common
/-! Conditions of the rules in `Florida/Employment.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
private def liable : List Condition :=
  [⟨"Florida Revenue opened a reemployment account for this employer, or its ordinary business payroll reached $1,500 in a quarter or employed someone in 20 weeks this year", "Florida Revenue, Reemployment Tax",
     "florida/pubs/page_reemployment.txt", "At least one quarterly payroll totaling $1,500 or more (including wages for both full and part-time employees) in a calendar year. One or more employees for a day (or portion of a day) during any 20 weeks in a calendar year."⟩,
   ⟨"The employer did not elect to reimburse benefit payments directly", "Florida Revenue, Reemployment Tax", "florida/pubs/page_reemployment.txt", "The reimbursing employer must repay benefits paid to former employees on a dollar-for-dollar basis."⟩]
def floridaEmployment : List (String × List Condition) :=
  [("FloridaReemploymentTax", liable),
   ("FloridaReemploymentTaxNewEmployer", liable ++
     [fla "443" "Florida Revenue’s account record or Form RT-20 shows the initial 2.7% rate before eight quarters of possible benefit charges" "s. 443.131(2)(a)" "whose employment record is chargeable with benefits for less than 8 calendar quarters shall pay contributions at the initial rate of 2.7 percent",
      fla "443" "The employer did not take over a business together with its reemployment tax record" "s. 443.131(3)(g)" "recompute a benefit ratio for the successor employer based on the combined employment records"])]
end TaxKernel.Scope
