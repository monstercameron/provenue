import TaxKernel.Common
/-! Conditions of the rules in `Florida/Documents.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
private def advances (chapter cite quote : String) : Condition :=
  fla chapter "The debt entered contains no future advances still undrawn" cite quote
def floridaDocuments : List (String × List Condition) :=
  [("FloridaDeedTax",
     [fla "201" "Florida land, a building or an interest in it outside Miami-Dade changes hands, or a company that received it untaxed within the last three years" "s. 201.02(1)"
        "any lands, tenements, or other real property, or any interest therein",
      fla "201" "This is neither a divorce transfer of the marital home nor a homestead transfer between spouses for existing liens alone" "s. 201.02(7)" "(a) A deed, transfer, or conveyance between spouses or former spouses pursuant to an action for dissolution of their marriage wherein the real property is or was their marital home or an interest therein. Taxes paid pursuant to this section shall be refunded in those cases in which a deed, transfer, or conveyance occurred 1 year before a dissolution of marriage. This paragraph applies in spite of any consideration as defined in subsection (1). This paragraph does not apply to a deed, transfer, or conveyance executed before July 1, 1997. (b) A deed or other instrument that transfers or conveys homestead property or any interest in homestead property between spouses, if the only consideration for the transfer or conveyance is the amount of a mortgage or other lien encumbering the homestead property at the time of the transfer or conveyance. This paragraph applies to transfers or conveyances from one spouse to another, from one spouse to both spouses, or from both spouses to one spouse. For the purpose of this paragraph, the term “homestead property” has the same meaning as the term “homestead” as defined in s. 192.001."]),
   ("FloridaMortgageStampTax",
     [advances "201" "s. 201.08(1)(b)" "on the initial debt or obligation secured, excluding future advances"]),
   ("FloridaNoteStampTax",
     [fla "201" "The note was made, signed, delivered, sold, transferred or assigned in Florida without a recorded mortgage" "s. 201.08(1)(a)" "made, executed, delivered, sold, transferred, or assigned in the state",
      fla "201" "The document is not a credit, charge or debit card transaction" "ss. 201.08(2)(b), 201.09(1)" "credit card, charge card, or debit card shall be exempt",
      fla "201" "This is not a renewal that only continues the same obligations on the original principal" "s. 201.09(1)" "only extends or continues the identical contractual obligations of the original promissory note"]),
   ("FloridaIntangibleTax",
     [fla "199" "A debt of money is secured by a mortgage or other lien on real property in Florida" "s. 199.133(1)" "mortgage, deed of trust, or other lien upon real property situated in this state.",
      advances "199" "s. 199.143(1)" "Each time a future advance is made, additional nonrecurring tax shall be paid on the amount of the advance.",
      fla "199" "The loan is not merely assigned to another lender, nor taken over by another borrower with the same balance" "s. 199.145(2) and (3)" "No additional nonrecurring tax shall be due upon the assignment by the obligee"])]
end TaxKernel.Scope
