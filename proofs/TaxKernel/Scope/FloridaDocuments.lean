import TaxKernel.Common
/-! Conditions of the rules in `Florida/Documents.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
private def advances (chapter cite quote : String) : Condition :=
  fla chapter "Money the lender may advance later is not counted; it is taxed when it is advanced" cite quote
def floridaDocuments : List (String × List Condition) :=
  [("FloridaDeedTax",
     [fla "201" "Florida land, a building or an interest in it outside Miami-Dade changes hands, or a company that received it untaxed within the last three years" "s. 201.02(1)"
        "any lands, tenements, or other real property, or any interest therein",
      fla "201" "The transfer is not exempt, such as the marital home in a divorce or a homestead between spouses" "s. 201.02(7)" "marital home"]),
   ("FloridaMortgageStampTax",
     [advances "201" "s. 201.08(1)(b)" "on the initial debt or obligation secured, excluding future advances"]),
   ("FloridaNoteStampTax",
     [fla "201" "The note is signed or delivered in Florida and is not secured by a recorded mortgage" "s. 201.08(1)(a)" "made, executed, delivered, sold, transferred, or assigned in the state",
      fla "201" "The document is not a renewal of the same debt without new money, nor a credit card or other card transaction" "ss. 201.08(2)(b), 201.09(1)" "credit card, charge card, or debit card shall be exempt"]),
   ("FloridaIntangibleTax",
     [fla "199" "A debt of money is secured by a mortgage or other lien on real property in Florida" "s. 199.133(1)" "mortgage, deed of trust, or other lien upon real property situated in this state.",
      advances "199" "s. 199.143(1)" "Each time a future advance is made, additional nonrecurring tax shall be paid on the amount of the advance.",
      fla "199" "The loan is not merely assigned to another lender, nor taken over by another borrower with the same balance" "s. 199.145(2) and (3)" "No additional nonrecurring tax shall be due upon the assignment by the obligee"])]
end TaxKernel.Scope
