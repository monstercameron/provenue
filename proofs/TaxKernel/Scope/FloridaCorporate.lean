import TaxKernel.Common
/-! Conditions of the rules in `Florida/Corporate.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
def floridaCorporate : List (String × List Condition) :=
  [("FloridaApportionmentFraction",
     [fla "220" "The corporation does business both inside and outside Florida; otherwise the whole income is taxed" "s. 220.15(1)" "taxpayers doing business within and without this state",
      fla "220" "The corporation is not an insurer or transport company and has no approval for a sales-only fraction or another special method" "ss. 220.15(1), 220.151 to 220.153" "Except as provided in ss. 220.151, 220.152, and 220.153"]),
   ("FloridaCorporateIncomeTax",
     [fla "220" "The corporation does business, has income or is organized in Florida, and is taxed as a corporation" "s. 220.11(1)"
        "conducting business, earning or receiving income in this state, or being a resident or citizen of this state.",
      fla "220" "No other member of the same corporate group uses the $50,000 exemption; a consolidated return or controlled group has only one" "s. 220.14(3) and (4)"
        "Only one exemption shall be allowed to taxpayers filing a consolidated return",
      fla "220" "The corporation does not owe the federal alternative minimum tax, for which Florida has its own calculation" "s. 220.11(4)" "the greater of the tax determined under subsection (2)"])]
end TaxKernel.Scope
