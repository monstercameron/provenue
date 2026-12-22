import TaxKernel.Common
/-! Conditions of the rules in `Federal/Payroll.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel

/-! ### Social Security and Medicare on a paycheck -/

/-- The wage base is announced each year; the rules hold the one of 2026. -/
def wagesIn2026 : Condition :=
  ⟨"The wages are paid in 2026. The limit of $184,500 holds for that year only", "Social Security Administration notice for 2026", "federal/pubs/fr-2025-19763-ssa-2026.raw.txt", "$184,500 for remuneration paid in 2026"⟩

def coveredWork : Condition :=
  ircIf "The worker is not the owner's child under 18, a student working for the school, a minister, someone who pays into another country's social security under an agreement, or in another group that section 3121(b) leaves out"
    "3121" "3121(b)" "(3) (A) service performed by a child under the age of 18 in the employ of his father or mother"
private def coveredWages : Condition :=
  ircIf "None of the wages entered are health premiums under a cafeteria plan, cash tips of less than $20 a month, or other pay that section 3121(a) leaves out"
    "3121" "3121(a)(5)(G), (a)(12) and the other exclusions of 3121(a)" "(B) cash tips received by an employee in any calendar month in the course of his employment by an employer unless the amount of such cash tips is $20 or more"
def collectableTips : Condition :=
  ircIf "If the wages include tips, the employee reported them in writing, and the employer holds enough of the employee's other pay to take the tax from it"
    "3102" "3102(c)(1)" "only to such tips as are included in a written statement furnished to the employer pursuant to section 6053(a), and only to the extent that collection can be made by the employer"
private def predecessorWages : Condition :=
  ircIf "If you took over a business and its workers this year, the wages already paid include what the former owner paid this employee this year"
    "3121" "3121(a)(1)" "acquires substantially all the property used in a trade or business of another employer (hereinafter referred to as a predecessor)"

/-! ### Self-employment tax -/

private def seCovered : Condition :=
  ircIf "The owner is a U.S. citizen or resident, or an agreement between the United States and another country puts the owner under U.S. Social Security"
    "1402" "1402(b)" "other than a nonresident alien individual, except as provided by an agreement under section 233 of the Social Security Act"
private def seNoForeign : Condition :=
  ircIf "The owner does not pay into the social security of another country instead of the U.S. one under an agreement between the two countries"
    "1401" "1401(c)" "the self-employment income of an individual shall be exempt from the taxes imposed by this section to the extent that such self-employment income is subject under such agreement exclusively to the laws"
private def seNoFaith : Condition :=
  ircIf "The owner has no approved exemption as a minister, member of a religious order, Christian Science practitioner or member of a religious group opposed to insurance"
    "1402" "1402(e), (g)" "for an exemption from the tax imposed by this chapter if he is a member of a recognized religious sect or division thereof"
private def seNoChurch : Condition :=
  ircIf "None of the income is an employee's pay from a church that chose not to pay Social Security tax; such pay is taxed from $100 on"
    "1402" "1402(j)" "church employee income shall not be reduced by any deduction;"
private def seProfit : Condition :=
  ircIf "The profit is the owner's own share from all businesses together, and none of it is rent from real estate, interest, dividends or gain from selling property"
    "1402" "1402(a)" "less the deductions allowed by this subtitle which are attributable to such trade or business, plus his distributive share"
private def seRegular : Condition :=
  ircIf "The owner does not use an optional method, which lets farmers and others with small profits report a share of gross income instead"
    "1402" "1402(a), last sentences" "at his option, be deemed to be 66⅔ percent of such gross income"
/-- The wage base of Social Security is the one of 2026. -/
private def seYear : Condition :=
  ⟨"The income is earned in a tax year that begins in 2026", "SSA notice for 2026", "federal/pubs/fr-2025-19763-ssa-2026.raw.txt", "self-employment income earned in tax years beginning in 2026."⟩
/-- Who is under the tax: the same for each part of it. -/
private def sePerson : List Condition := [seCovered, seNoForeign, seNoFaith, seNoChurch]
/-- Also used for the whole tax, in `Scope/Composite.lean`. -/
def selfEmployed : List Condition := [seCovered, seNoForeign, seNoFaith, seNoChurch, seProfit, seRegular]
/-- For the rules that use the yearly wage base. -/
def selfEmployedYear : List Condition := seYear :: selfEmployed

def federalPayroll : List (String × List Condition) :=
  [("SocialSecurityEmployee", [wagesIn2026, coveredWork, coveredWages, collectableTips, predecessorWages]),
   ("SocialSecurityEmployer", [wagesIn2026, coveredWork, coveredWages, predecessorWages]),
   ("MedicareEmployee", [coveredWork, coveredWages, collectableTips]),
   ("MedicareEmployer", [coveredWork, coveredWages]),
   ("AdditionalMedicareWithheld", [coveredWork, coveredWages, collectableTips, predecessorWages]),
   ("FutaTax",
    [ircIf "The employer paid wages of $1,500 or more in some quarter of this or last year, or had an employee in 20 different weeks of one of these years (farms and households have other tests)"
       "3306" "3306(a)" "during any calendar quarter in the calendar year or the preceding calendar year paid wages of $1,500 or more",
     ircIf "The worker is not the owner's spouse, parent or child under 21, and the employer is not a charity or a government"
       "3306" "3306(c)(5), (8)" "service performed by an individual in the employ of his son, daughter, or spouse, and service performed by a child under the age of 21 in the employ of his father or mother",
     ircIf "State unemployment tax is due on these same wages and will be paid in full by the due date of Form 940, so that the full credit is allowed"
       "3302" "3302(a)(3)" "The credit against the tax for any taxable year shall be permitted only for contributions paid on or before the last day",
     ircIf "If you took over a business and its workers this year, the wages already paid include what the former owner paid this employee this year"
       "3306" "3306(b)(1)" "successor employer) during any calendar year acquires substantially all the property used in a trade or business of another employer"]),
   ("SupplementalWageWithheld",
    [⟨"Up to $1 million for the year: the payment is made apart from regular wages or listed apart in the payroll records, and income tax was withheld from this employee's regular wages this year or last year",
      "26 CFR 31.3402(g)-1(a)(7)(i)", "federal/cfr/t26/part31.txt", "Income tax has been withheld from regular wages of the employee during the calendar year of the payment or the preceding calendar year."⟩,
     ⟨"The payments already made this year include those of companies under common control and of agents who pay for the employer", "26 CFR 31.3402(g)-1(a)(3)", "federal/cfr/t26/part31.txt",
      "all persons treated as a single employer under subsection (a) or (b) of section 52 shall be treated as one employer."⟩]),
   ("BackupWithholding",
    [ircIf "The payee gave no taxpayer number, or the IRS has told the payer that the number is wrong or must be certified, and the time the payee had to correct it is over"
       "3406" "3406(a)(1)" "payee fails to furnish his TIN to the payor in the manner required, (B) the Secretary notifies the payor that the TIN furnished by the payee is incorrect",
     ircIf "The payment must be reported to the IRS, for example because it is interest, because payments for services or rent reach $2,000 in the year, or because you had to report this payee last year"
       "6041" "6041(a), 3406(b)(6)" "$2,000 or more in any calendar year",
     ircIf "The payee is not a charity or a government body, and no other U.S. tax is withheld from the payment"
       "3406" "3406(g)(1), (2)" "Subsection (a) shall not apply to any payment made to— (A) any organization or governmental unit",
     ⟨"The payment is not interest or a dividend of a payee who has certified that they applied for a taxpayer number, for the 60 days, or shorter time, that the payer allows them", "26 CFR 31.3406(g)-3(a)", "federal/cfr/t26/part31.txt",
       "the payor must exempt the payee from withholding under section 3406(a)(1)(A) during the 60-day exemption period"⟩,
     ⟨"If a payment network such as an online marketplace makes the payment, its payments to this seller come to more than $20,000 and more than 200 sales in the year, or it had to report this seller last year",
      "IRC 6050W(e), 3406(b)(8)", "federal/usc/sections/s6050W.txt", "exceeds $20,000, and (2) the aggregate number of such transactions exceeds 200"⟩]),
   ("SelfEmploymentNetEarnings", selfEmployed),
   ("SelfEmploymentSocialSecurity", seYear :: sePerson),
   ("SelfEmploymentMedicare", sePerson)]

end TaxKernel.Scope
