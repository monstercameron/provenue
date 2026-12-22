import TaxKernel.Common
import TaxKernel.Scope.FederalPayroll
import TaxKernel.Scope.FederalWithholding
import TaxKernel.Scope.FederalIncome
/-! Conditions of the rules in `Composite.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel

private def flIncome (text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch220.txt", quote⟩
private def flTpp (text quote : String) : Condition := ⟨text, "s. 196.183, Fla. Stat. (2026)", "florida/statutes/txt/ch196.txt", quote⟩

/-! ### A paycheck -/
private def paycheckForm : Condition :=
  ⟨"The answers are those of a Form W-4 of 2020 or later, or of an IRS letter; for an employee hired since 2020 who gave no form, they are single and nothing else",
    "IRS Pub. 15-T (2026)", p15tRaw, "A new employee who fails to furnish a Form W-4 will be treated as if they had checked the box for Single or Married filing separately in Step 1(c)"⟩
private def paycheckRegular : Condition :=
  ⟨"The payment is regular pay for one pay period, not a bonus taxed at the flat 22% or 37%", "IRS Pub. 15 (2026), sec. 7", "federal/pubs/p15-2026.txt", "Withhold a flat 22%"⟩
/-- For a nonresident alien Pub. 15-T adds pay that was never earned to the wages, for income tax only. These rules have no input for it. -/
private def paycheckAlien : Condition :=
  ⟨"The employee is a U.S. citizen or resident, or a student or business apprentice from India", "IRS Pub. 15-T (2026), Withholding Adjustment for Nonresident Alien Employees", p15tRaw,
    "Nonresident alien students from India and business apprentices from India aren’t subject to this procedure."⟩
private def paycheck : List Condition := [withholdingYear, paycheckForm, paycheckAlien, paycheckRegular, coveredWork, collectableTips]

/-! ### A corporation's year -/
private def corporateYear : List Condition :=
  [⟨"The corporation itself owes the Florida tax, and every Florida tax deducted this year was paid this year, or accrued this year under its method of accounting", "26 CFR 1.461-4(g)(6); IRC 164(a)", "federal/cfr/t26/part1.txt",
     "economic performance occurs as the tax is paid to the governmental authority that imposed the tax"⟩,
   flIncome "Income is federal taxable income before any deduction for state income tax, and Florida asks for no other adjustment, such as for depreciation" "s. 220.13(1)"
     "any tax upon or measured by income, excluding taxes based on gross receipts or revenues",
   flIncome "The corporation does business or has income in Florida" "s. 220.11(1)" "privilege of conducting business, earning or receiving income in this state",
   flIncome "The corporation does not owe the federal alternative minimum tax" "s. 220.11(4)" "shall be the greater of the tax determined under subsection (2)"]

def composite : List (String × List Condition) :=
  [("PaycheckTaxesWithheld", paycheck),
   ("NetPay", paycheck),
   ("EmployerPayrollTaxes",
    [wagesIn2026, coveredWork,
     ircIf "The employer paid wages of $1,500 or more in some quarter of this or last year, or had an employee in 20 different weeks, and is not a charity or a government" "3306" "3306(a), (c)"
       "during any calendar quarter in the calendar year or the preceding calendar year paid wages of $1,500 or more",
     ⟨"The employer owes Florida reemployment tax on this work and has not chosen to pay back benefits instead", "s. 443.1215(1)(a), Fla. Stat. (2026)", "florida/statutes/txt/ch443.txt",
       "In a calendar quarter during the current or preceding calendar year paid wages of at least $1,500 for service in employment"⟩,
     ⟨"Florida tax is due on these same wages and is paid in full and on time", "IRS Pub. 15 (2026), sec. 14; IRC 3302(a)(3)", "federal/pubs/p15-2026.txt",
       "if you paid your state unemployment taxes in full"⟩,
     ⟨"The state has not put a penalty rate on the employer for moving employees or a business to another employer's record in order to pay less", "s. 443.131(3)(g)3.a., Fla. Stat. (2026)", "florida/statutes/txt/ch443.txt",
       "then a penalty rate of contribution of 2 percent of taxable wages shall be imposed for such year and the following 3 rate years"⟩,
     ⟨"Florida owes the federal government no repayment of unemployment advances this year", "s. 443.1217(2)(a), Fla. Stat. (2026)", "florida/statutes/txt/ch443.txt",
       "wage base exemption adjustment authorized by this subparagraph shall be suspended"⟩]),
   ("FederalCorporateTaxAfterFlorida", corporateYear),
   ("CorporateIncomeTaxesCombined",
    corporateYear ++ [⟨"The corporation uses no credits; they are subtracted after this result", "Instructions for Form F-1120, line 12", "florida/pubs/f1120n.txt", "Enter the total credits against the tax from Schedule V"⟩]),
   ("SelfEmploymentTax", selfEmployedYear),
   ("OwnerTaxableIncome",
    [taxYear2026,
     ircIf "The owner takes the standard deduction and does not itemize" "63" "63(b)" "individual who does not elect to itemize",
     ircIf "The owner is not a nonresident alien, and the return covers a full year" "63" "63(c)(6)(B), (C)"
       "(B) a nonresident alien individual, (C) an individual making a return under section 443(a)(1) for a period of less than 12 months on account of a change in his annual accounting period"]),
   ("QualifiedBusinessIncome",
    [ircIf "The profit comes from a business in the United States (Puerto Rico counts if all its income is taxed on this return) and is counted in this year's taxable income" "199A" "199A(c)(3)(A), (f)(1)(C)"
       "effectively connected with the conduct of a trade or business within the United States",
     ⟨"The result is a profit, or the business is no service business (health, law, accounting, consulting, performing arts, athletics, finance and similar), or the owner's taxable income is at most $201,750, on a joint return $403,500 (2027: $208,300 and $416,600)",
       "26 CFR 1.199A-5(a)(2), 1.199A-1(d)(2)(i), (iii); Rev. Proc. 2025-32, sec. 4.26", "federal/cfr/t26/part1.txt", "If a trade or business is an SSTB, no qualified business income (QBI), W-2 wages, or unadjusted basis immediately after acquisition (UBIA) of qualified property from the SSTB may be taken into account by any individual whose taxable income exceeds the phase-in range"⟩,
     ⟨"The owner did not earn this as an employee, nor with the same work for a company that employed them within the last three years", "26 CFR 1.199A-5(a)(3), (d)(3)", "federal/cfr/t26/part1.txt",
       "is presumed, for three years after ceasing to be treated as an employee for Federal employment tax purposes, to be in the trade or business of performing services as an employee with regard to such services"⟩,
     ⟨"No loss of this business is held back this year, or comes back from an earlier year, because of the limits for passive owners, money at risk or large business losses", "26 CFR 1.199A-3(b)(1)(iv)", "federal/cfr/t26/part1.txt",
       "These previously disallowed losses include, but are not limited to losses disallowed under sections 461(l), 465, 469, 704(d), and 1366(d)."⟩]),
   ("FloridaTangibleTaxableValue",
    [flTpp "The return (Form DR-405) is filed on time, or the property appraiser needs no return this year because the last one stayed within the exemption" "does not apply in any year a taxpayer fails to timely file a return that is not waived",
     flTpp "The value covers one site where the owner does business. Machines placed at many sites, and railroad property, get one exemption for the whole county"
       "Owners of freestanding property placed at multiple sites, other than sites where the owner transacts business, must file a single return",
     ⟨"The property is equipment used in a business, not a mobile home, which is taxed as land or by its license plate", "s. 193.075, Fla. Stat. (2026)", "florida/statutes/txt/ch193.txt",
       "A mobile home that is not taxed as real property shall have a current license plate properly affixed"⟩]),
   -- Rules for one line of a form, or for a whole quarter or year, that use a yearly amount of 2026.
   ("QuarterSocialSecurityWages", [wagesIn2026]),
   ("YearSocialSecurityWithheld", [wagesIn2026]),
   ("YearIncomeTaxWithheld", [withholdingYear])]

end TaxKernel.Scope
