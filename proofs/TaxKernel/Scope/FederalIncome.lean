import TaxKernel.Common
/-! Conditions of the rules in `Federal/Income.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel

private def cfr54 : String := "federal/cfr/t26/part54.txt"
private def p2532 : String := "federal/pubs/rp-25-32.txt"
/-- For every rule whose dollar amounts are adjusted for inflation each year and that holds only those of 2026. -/
def taxYear2026 : Condition :=
  ⟨"The tax year begins in 2026", "Rev. Proc. 2025-32, sec. 4", p2532, "SECTION 4. 2026 ADJUSTED ITEMS .01 Tax Rate Tables. For taxable years beginning in 2026"⟩

/-! ### Health coverage by larger employers -/
private def acaGroupSize : Condition :=
  ircIf "The numbers include the employees of all companies under common control and of a predecessor" "4980H" "4980H(c)(2)(C)" "shall be treated as 1 employer."
private def acaWho : Condition :=
  ⟨"The numbers leave out sole owners, partners, owners of more than 2% of an S corporation, leased workers, and months in which an employee had military or veterans health coverage",
    "26 CFR 54.4980H-1(a)(15); IRC 4980H(c)(2)(F)", cfr54, "a sole proprietor, a partner in a partnership, a 2-percent S corporation shareholder, or a worker described in section 3508 is not an employee."⟩
private def acaHoursCount : Condition :=
  ⟨"Hours include paid leave and leave out work outside the United States. Full time means at least 30 hours a week, or 130 hours in the month",
    "26 CFR 54.4980H-1(a)(24)", cfr54, "no duties are performed due to vacation, holiday, illness, incapacity (including disability), layoff, jury duty, military duty or leave of absence"⟩
private def acaExisted : Condition :=
  ⟨"The employer existed last year. A new employer is judged by the number of employees it expects and has this year", "26 CFR 54.4980H-2(b)(3)", cfr54,
    "not in existence on any business day in the prior calendar year"⟩
private def acaSizeConditions : List Condition := [acaGroupSize, acaWho, acaHoursCount, acaExisted]
private def acaLarge : Condition :=
  ircIf "The employer is large for this year: it had at least 50 full-time employees and equivalents on average last year" "4980H" "4980H(c)(2)(A)"
    "employed an average of at least 50 full-time employees on business days during the preceding calendar year"
private def acaAlone : Condition :=
  ⟨"The employer is not one of several companies under common control. Such companies share one reduction of 30 employees", "26 CFR 54.4980H-4(e)", cfr54, "30 allocated ratably among all members"⟩
private def acaAssessable : Condition :=
  ⟨"The employee numbers leave out those in a protected waiting period, such as the first three months after being hired", "26 CFR 54.4980H-4(a)", cfr54,
    "(other than employees in a limited non-assessment period for certain employees and as adjusted in accordance with paragraph (e) of this section)"⟩

def federalIncome : List (String × List Condition) :=
  [("StockRepurchaseExcise",
    [ircIf "The company is a U.S. corporation whose stock is traded on an established securities market" "4501" "4501(b)" "domestic corporation the stock of which is traded on an established securities market",
     ircIf "It repurchased stock worth more than $1 million in the year" "4501" "4501(e)(3)" "in any case in which the total value of the stock repurchased during the taxable year does not exceed $1,000,000",
     ⟨"Stock is valued at its market price on the day it was repurchased, and purchases by affiliates are included", "26 CFR 58.4501-2(h)(1); IRC 4501(c)(2)", "federal/cfr/t26/part58.txt",
       "market price of the stock on the date the stock is repurchased or acquired"⟩,
     ircIf "The value leaves out repurchases that are exempt, such as those in a tax-free reorganization, for an employee retirement plan, or taxed as a dividend" "4501" "4501(e)"
       "to the extent that the repurchase is part of a reorganization (within the meaning of section 368(a)) and no gain or loss is recognized on such repurchase by the shareholder"]),
   ("AccumulatedEarningsTax",
    [ircIf "The corporation keeps its profits so that its shareholders avoid income tax. Profits beyond the reasonable needs of the business point to that, unless the corporation proves the contrary" "532" "532(a), 533(a)"
       "purpose of avoiding the income tax with respect to its shareholders",
     ircIf "The corporation is not a personal holding company, a tax-exempt corporation or a passive foreign investment company" "532" "532(b)"
       "The accumulated earnings tax imposed by section 531 shall not apply to— (1) a personal holding company"]),
   ("PersonalHoldingCompanyTax",
    [ircIf "At least 60% of the corporation's adjusted ordinary gross income is passive income as section 543 defines it, for example dividends, interest, and some rents and royalties" "542" "542(a)(1)"
       "At least 60 percent of its adjusted ordinary gross income (as defined in section 543(b)(2)) for the taxable year is personal holding company income",
     ircIf "At some time in the last half of the year, five or fewer individuals owned more than 50% of the stock, counting stock of relatives and partners" "542" "542(a)(2)"
       "more than 50 percent in value of its outstanding stock is owned, directly or indirectly, by or for not more than 5 individuals.",
     ircIf "The corporation is not a bank, insurer, lending company, foreign or tax-exempt corporation, or another corporation that section 542(c) leaves out" "542" "542(c)"
       "a corporation exempt from tax under subchapter F (sec. 501 and following); (2) a bank as defined in section 581"]),
   ("NetOperatingLossDeduction",
    [ircIf "No losses from tax years before 2018 are left, or they are already taken off the income entered" "172" "172(a)(2)(A)" "the aggregate amount of net operating losses arising in taxable years beginning before January 1, 2018",
     ircIf "If the ownership of the corporation changed, the losses entered are those that may still be used under section 382" "172" "172(g)(2)"
       "For special limitation on net operating loss carryovers in case of a corporate change of ownership, see section 382."]),
   ("BusinessInterestAllowed",
    [ircIf "The business is not an electing real estate or farming business, or a utility with regulated rates; those are outside the limit" "163" "163(j)(7)(A)"
       "any electing real property trade or business, (iii) any electing farming business",
     ircIf "None of the interest has to be added to the cost of property or inventory. Such interest uses up the limit first" "163" "163(j)(10)(B)"
       "shall be applied first to the aggregate amount of business interest which would otherwise be capitalized",
     ircIf "The business is not a partnership or S corporation passing excess amounts to its owners, nor an owner who receives such amounts" "163" "163(j)(4)"
       "this subsection shall be applied at the partnership level and any deduction for business interest shall be taken into account in determining the non-separately stated taxable income"]),
   ("CorporateCharitableDeduction",
    [ircIf "The gifts went to organizations that qualify, such as U.S. charities or governments, and there is a written receipt for each gift of $250 or more" "170" "170(c), (f)(8)"
       "No deduction shall be allowed under subsection (a) for any contribution of $250 or more unless the taxpayer substantiates the contribution by a contemporaneous written acknowledgment",
     ircIf "The gifts were paid this year. A corporation on the accrual basis may add gifts its board approved this year and that it paid by the 15th day of the fourth month after it" "170" "170(a)(1), (2)"
       "board of directors authorizes a charitable contribution",
     ircIf "Unused gifts of earlier years are at most five years old, and are entered after the reductions the law makes to them" "170" "170(d)(2)"
       "No charitable contribution may be carried forward under subparagraph (A) to any taxable year following the fifth taxable year",
     ircIf "The gifts are not food from inventory or land for conservation by a farm or Native Corporation; these have limits of their own" "170" "170(b)(2)(B), (C), (e)(3)(C)"
       "in the case of a C corporation, 15 percent of taxable income (as defined in subsection (b)(2)(D))"]),
   ("Section179Allowed",
    [taxYear2026,
     ircIf "The property is equipment or other property that qualifies, bought from an unrelated seller for use in an active business" "179" "179(d)(1), (2)" "acquired by purchase for use in the active conduct of a trade or business",
     ircIf "The taxpayer does not lease the property to others, or is a corporation, made the property itself, or leases it for a short term as the law allows" "179" "179(d)(5)" "Section not to apply to certain noncorporate lessors",
     ircIf "The taxpayer shares the yearly limit with nobody: no group of companies, no spouse with a separate return, and no partnership or S corporation that passes on a deduction" "179" "179(b)(4), (d)(6), (8)"
       "all component members of a controlled group shall be treated as one taxpayer",
     ircIf "The taxpayer is not an estate or trust" "179" "179(d)(4)" "This section shall not apply to estates and trusts."]),
   ("IndividualIncomeTax",
    [taxYear2026,
     ircIf "The return uses the rate schedules. Below a certain income the IRS Tax Table must be used instead; it is worked out from the same rates and can differ by a few dollars" "3" "3(a)"
       "In lieu of the tax imposed by section 1, there is hereby imposed for each taxable year on the taxable income of every individual"]),
   ("StandardDeduction",
    [taxYear2026,
     ircIf "The person is not a nonresident alien, an estate or a trust, and the return covers a full year" "63" "63(c)(6)(B) to (D)"
       "(B) a nonresident alien individual, (C) an individual making a return under section 443(a)(1) for a period of less than 12 months on account of a change in his annual accounting period"]),
   ("QbiDeductionBelowThreshold",
    [taxYear2026,
     ircIf "The owner is a person, estate or trust, not a corporation" "199A" "199A(a)" "In the case of a taxpayer other than a corporation",
     ircIf "Taxable income is at or below the threshold for the filing status (see the rule QbiThreshold)" "199A" "199A(b)(3)(A), (d)(3)"
       "In the case of any taxpayer whose taxable income for the taxable year does not exceed the threshold amount, paragraph (2) shall be applied without regard to subparagraph (B).",
     ircIf "The business did not sell through a farm cooperative that passes on payments to its members" "199A" "199A(b)(7)" "patron of a specified agricultural or horticultural cooperative"]),
   ("QbiThreshold", [taxYear2026]),
   ("AcaAverageEmployees", acaSizeConditions),
   ("AcaIsLargeEmployer", acaSizeConditions),
   ("AcaPaymentNoCoverage",
    [acaLarge,
     ircIf "The IRS certified that at least one full-time employee got a premium tax credit for coverage in this month" "4980H" "4980H(a)(2)"
       "has been certified to the employer under section 1411 of the Patient Protection and Affordable Care Act",
     ⟨"In this month, more than 5% of the full-time employees, and more than five of them, had no offer of coverage for themselves and their children", "26 CFR 54.4980H-4(a)", cfr54,
       "all but five percent (or, if greater, five) of its full-time employees"⟩,
     acaAlone, acaAssessable]),
   ("AcaPaymentInadequateCoverage",
    [acaLarge,
     ⟨"In this month, no more than 5% of the full-time employees, or no more than five of them, had no offer of coverage for themselves and their children", "26 CFR 54.4980H-5(a)", cfr54,
       "(including an offer of coverage to all but five percent or less (or, if greater, five or less) of its full-time employees"⟩,
     ⟨"The employees counted with a tax credit leave out those who were offered coverage of minimum value that passes one of the affordability tests", "26 CFR 54.4980H-5(a)", cfr54,
       "satisfied minimum value and met one or more of the affordability safe harbors"⟩,
     acaAlone, acaAssessable]),
   ("LateDepositPenalty",
    [ircIf "The lateness has no reasonable cause that the IRS accepts, and the IRS has not waived the penalty, for example for a first deposit" "6656" "6656(a), (c), (d)"
       "unless it is shown that such failure is due to reasonable cause and not due to willful neglect",
     ircIf "The amount is what is still missing after your deposits were counted, which the IRS applies to the most recent period unless you choose another within 90 days of its notice" "6656" "6656(e)"
       "shall be applied to the most recent period or periods within the specified tax period to which the deposit relates"])]

end TaxKernel.Scope
