import TaxKernel.Library
/-! Conditions for the rules of `Business/Sales.lean` and `Business/Payroll.lean`. These rules compute a tax of another file for several items, a quarter or a year, so the tax is due under the same conditions. They take the conditions over instead
of repeating them, so a new condition of the first rule reaches them too. A rule that calls the other one does not stand here: `Business/Asked.lean` follows calls by itself. -/
namespace TaxKernel.Scope
open TaxKernel

/-- A rule and the rule whose conditions it takes over. -/
def sameTax : List (String × String) :=
  [("MiamiDadeSalesTaxInvoice", "MiamiDadeSalesTax"), ("MiamiDadeSalesTaxInvoiceCountyPart", "MiamiDadeSalesTax"),
   ("SocialSecurityEmployerQuarter", "SocialSecurityEmployer"), ("SocialSecurityEmployerYear", "SocialSecurityEmployer"),
   ("MedicareEmployerQuarter", "MedicareEmployer"), ("MedicareEmployerYear", "MedicareEmployer"),
   ("FloridaReemploymentTaxQuarter", "FloridaReemploymentTax"), ("FloridaReemploymentTaxYear", "FloridaReemploymentTax"), ("FutaTaxYear", "FutaTax")]

/-- The conditions taken over. `listed` holds the conditions of all other files. A condition that counts only for some choices counts always where the new rule has no such choice. -/
def business (listed : List (String × List Condition)) : List (String × List Condition) := sameTax.map fun (new, old) =>
  let mine := (Rules.filter (·.fn = new)).flatMap (·.conditions)
  let inputs := (Rules.filter (·.fn = new)).flatMap (·.inputs)
  let theirs := (Rules.filter (·.fn = old)).flatMap (·.conditions) ++ (listed.filter (·.1 = old)).flatMap (·.2)
  (new, (theirs.filter fun c => !mine.any (·.text = c.text)).map fun c => match c.branch with
    | .on name _ => if inputs.any (·.name = name) then c else { c with branch := .always }
    | .always => c)

end TaxKernel.Scope
