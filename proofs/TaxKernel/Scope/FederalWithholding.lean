import TaxKernel.Common
/-! Conditions of the rules in `Federal/Withholding.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel

def p15tRaw : String := "federal/pubs/p15t-2026.raw.txt"
private def p15tTitle : String := "IRS Pub. 15-T (2026)"

/-- Which wages and which paydays the worksheet is for. The first four are used again for the whole paycheck in `Scope/Composite.lean`. -/
def withholdingYear : Condition :=
  ⟨"The wages are paid in 2026", p15tTitle, p15tRaw, "Federal Income Tax Withholding Methods For use in 2026"⟩
def withholdingForm : Condition :=
  ⟨"The Form W-4 answers are the ones in force: those of the employee's last valid form, those the IRS ordered in a letter, or, for an employee hired since 2020 who gave no form, single and nothing else",
    p15tTitle, p15tRaw, "A new employee who fails to furnish a Form W-4 will be treated as if they had checked the box for Single or Married filing separately in Step 1(c)"⟩
def withholdingAlien : Condition :=
  ⟨"The employee is a U.S. citizen or resident, or a student or business apprentice from India; for any other nonresident alien, the wages entered already include the extra amount of Pub. 15-T",
    p15tTitle ++ ", Withholding Adjustment for Nonresident Alien Employees", p15tRaw, "Nonresident alien students from India and business apprentices from India aren’t subject to this procedure."⟩
def withholdingPeriod : Condition :=
  ircIf "The employee is paid at regular intervals, such as every week or every month, and this payment is for one such period"
    "3402" "3402(b)(1), (2)" "a miscellaneous payroll period containing a number of days (including Sundays and holidays) equal to the number of days in the period with respect to which such wages are paid"
private def withholdingWages : Condition :=
  ircIf "The wages entered are those that bear income tax withholding: without retirement contributions made before tax, health premiums under a cafeteria plan, and cash tips of less than $20 a month"
    "3401" "3401(a)" "(B) as cash tips to an employee in any calendar month in the course of his employment by an employer unless the amount of such cash tips is $20 or more"

def federalWithholding : List (String × List Condition) :=
  [("FederalIncomeTaxWithheld", [withholdingYear, withholdingForm, withholdingAlien, withholdingPeriod, withholdingWages]),
   ("FederalIncomeTaxWithheldWholeDollars",
    [withholdingYear, withholdingForm, withholdingAlien, withholdingPeriod, withholdingWages,
     ⟨"You round to whole dollars on every payday and for every employee", p15tTitle ++ ", Rounding", p15tRaw, "If rounding is used, it must be used consistently."⟩]),
   ("FederalIncomeTaxWithheldOldForm",
    [withholdingYear,
     ⟨"The employee was first paid before 2020 and gave no Form W-4 for 2020 or later. The answers are those of the last valid form or of an IRS letter, or, without any form, single and no allowances",
      p15tTitle, p15tRaw, "W-4 should continue to be treated as Single and claiming zero allowances on a 2019 or earlier Form W-4."⟩,
     withholdingAlien, withholdingPeriod, withholdingWages,
     ircIf "The employee has not claimed to be exempt from income tax withholding for this year" "3402" "3402(n)"
       "incurred no liability for income tax imposed under subtitle A for his preceding taxable year, and (2) anticipates that he will incur no liability"])]

end TaxKernel.Scope
