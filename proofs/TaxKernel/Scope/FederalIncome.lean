import TaxKernel.Common
/-! Conditions of the rules in `Federal/Income.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel

private def cfr54 : String := "federal/cfr/t26/part54.txt"
private def p2532 : String := "federal/pubs/rp-25-32.txt"
/-- Relief that the IRS gives without being asked, since July 2026. It is a practice of the IRS and not in the sections on penalties. -/
def noAutomaticRelief : Condition :=
  ⟨"The IRS did not drop the penalty by itself, as it does since July 2026 for most taxpayers who filed and paid on time in the three years (for quarterly returns, twelve quarters) before",
    "IRS Pub. 15 (2027), New automatic penalty relief", "federal/pubs/p15.raw.txt", "When taxpayers qualify, penalties are not assessed during processing for:"⟩

/-- For every rule whose dollar amounts are adjusted for inflation each year and that holds only those of 2026. -/
def taxYear2026 : Condition :=
  ⟨"The tax year begins in 2026", "Rev. Proc. 2025-32, sec. 4", p2532, "SECTION 4. 2026 ADJUSTED ITEMS .01 Tax Rate Tables. For taxable years beginning in 2026"⟩

private def form1040 (text cite quote : String) : Condition := ⟨text, "Instructions for Form 1040 (2026 draft), " ++ cite, "federal/pubs/i1040gi-2026-draft.txt", quote⟩

/-! ### Health coverage by larger employers -/
private def acaGroupSize : Condition :=
  ircIf "The numbers include the employees of every company under common control and of a business taken over, if there are any" "4980H" "4980H(c)(2)(C)" "shall be treated as 1 employer."
private def acaWho : Condition :=
  ⟨"None of the people counted is a sole owner, a partner, an owner of more than 2% of an S corporation, a leased worker, or, in the months counted, covered by military or veterans health insurance",
    "26 CFR 54.4980H-1(a)(15); IRC 4980H(c)(2)(F)", cfr54, "a sole proprietor, a partner in a partnership, a 2-percent S corporation shareholder, or a worker described in section 3508 is not an employee."⟩
private def acaHoursCount : Condition :=
  ⟨"The hours include paid leave, include no work outside the United States, and full time was counted from 30 hours a week or 130 hours a month",
    "26 CFR 54.4980H-1(a)(24)", cfr54, "no duties are performed due to vacation, holiday, illness, incapacity (including disability), layoff, jury duty, military duty or leave of absence"⟩
private def acaExisted : Condition :=
  ⟨"The employer already existed last year", "26 CFR 54.4980H-2(b)(3)", cfr54,
    "not in existence on any business day in the prior calendar year"⟩
private def acaSizeConditions : List Condition := [acaGroupSize, acaWho, acaHoursCount, acaExisted]
private def acaLarge : Condition :=
  ircIf "The employer had at least 50 full-time employees and equivalents on average last year" "4980H" "4980H(c)(2)(A)"
    "employed an average of at least 50 full-time employees on business days during the preceding calendar year"
private def acaAlone : Condition :=
  ⟨"The employer is not one of several companies under common control", "26 CFR 54.4980H-4(e)", cfr54, "30 allocated ratably among all members"⟩
private def acaAssessable : Condition :=
  ⟨"None of the employees counted is in a waiting period for coverage, such as the first three months after being hired", "26 CFR 54.4980H-4(a)", cfr54,
    "(other than employees in a limited non-assessment period for certain employees and as adjusted in accordance with paragraph (e) of this section)"⟩
/-- The relief for the first year as a large employer, by employee. -/
private def acaFirstYear (value : String) : Condition :=
  ⟨"This is not January to March of the employer's first year as a large employer, or no employee counted got an offer" ++ value ++ " by April 1 of that year", "26 CFR 54.4980H-2(b)(5)", cfr54,
    "the employer will not be subject to an assessable payment under section 4980H by reason of its failure to offer coverage to the employee for January through March of that year"⟩

def federalIncome : List (String × List Condition) :=
  [("StockRepurchaseExcise",
    [ircIf "The company is a U.S. corporation whose stock is traded on an established securities market" "4501" "4501(b)" "domestic corporation the stock of which is traded on an established securities market",
     ⟨"Stock is valued at its market price on the day it was repurchased, and purchases by affiliates are included", "26 CFR 58.4501-2(h)(1); IRC 4501(c)(2)", "federal/cfr/t26/part58.txt",
       "market price of the stock on the date the stock is repurchased or acquired"⟩,
     ircIf "None of the stock entered was bought back in a tax-free reorganization, went to an employee retirement plan, or was taxed to the seller as a dividend" "4501" "4501(e)"
       "to the extent that the repurchase is part of a reorganization (within the meaning of section 368(a)) and no gain or loss is recognized on such repurchase by the shareholder"]),
   ("AccumulatedEarningsTax",
    [ircIf "The corporation keeps profits beyond the reasonable needs of the business and cannot show that this has nothing to do with saving its shareholders tax" "532" "532(a), 533(a)"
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
    [ircIf "The income entered is already reduced by any losses left from tax years before 2018" "172" "172(a)(2)(A)" "the aggregate amount of net operating losses arising in taxable years beginning before January 1, 2018",
     ircIf "If more than half of the corporation changed hands, the losses entered are only what the yearly limit after such a change still allows" "172" "172(g)(2)"
       "For special limitation on net operating loss carryovers in case of a corporate change of ownership, see section 382."]),
   ("BusinessInterestAllowed",
    [taxYear2026,
     ircIf "The business is not an electing real estate or farming business, or a utility with regulated rates; those are outside the limit" "163" "163(j)(7)(A)"
       "any electing real property trade or business, (iii) any electing farming business",
     ircIf "None of the interest entered has to be added to the cost of property or inventory" "163" "163(j)(10)(B)"
       "shall be applied first to the aggregate amount of business interest which would otherwise be capitalized",
     ircIf "The business is not a partnership or S corporation, and no such business passed unused interest limits or excess interest on to it" "163" "163(j)(4)"
       "this subsection shall be applied at the partnership level and any deduction for business interest shall be taken into account in determining the non-separately stated taxable income"]),
   ("CorporateCharitableDeduction",
    [ircIf "The gifts went to U.S. charities or governments, and there is a written receipt for each gift of $250 or more" "170" "170(c), (f)(8)"
       "No deduction shall be allowed under subsection (a) for any contribution of $250 or more unless the taxpayer substantiates the contribution by a contemporaneous written acknowledgment",
     ircIf "The gifts were paid this year, or, if the corporation uses the accrual method, approved by its board this year and paid by the 15th day of the fourth month after it" "170" "170(a)(1), (2)"
       "board of directors authorizes a charitable contribution",
     ircIf "Any unused gifts of earlier years are at most five years old, and are the amounts that last year's return carried forward" "170" "170(d)(2)"
       "No charitable contribution may be carried forward under subparagraph (A) to any taxable year following the fifth taxable year",
     ircIf "The gifts include no food from inventory, and no land given for conservation by a farm or Native Corporation" "170" "170(b)(2)(B), (C), (e)(3)(C)"
       "in the case of a C corporation, 15 percent of taxable income (as defined in subsection (b)(2)(D))"]),
   ("Section179Allowed",
    [taxYear2026,
     ircIf "The property is equipment, a vehicle, software or an improvement inside a business building, bought from an unrelated seller for use in an active business" "179" "179(d)(1), (2)" "acquired by purchase for use in the active conduct of a trade or business",
     ircIf "The property is not rented out to others, unless the owner is a corporation, made the property, or rents it out for a short part of its life" "179" "179(d)(5)" "Section not to apply to certain noncorporate lessors",
     ircIf "The taxpayer shares the yearly limit with nobody: no group of companies, no spouse with a separate return, and no partnership or S corporation that passes on a deduction" "179" "179(b)(4), (d)(6), (8)"
       "all component members of a controlled group shall be treated as one taxpayer",
     ircIf "The taxpayer is not an estate or trust" "179" "179(d)(4)" "This section shall not apply to estates and trusts."]),
   ("IndividualIncomeTax",
    [taxYear2026,
     ircIf "Taxable income is $100,000 or more, or an estimate is enough. Below $100,000 a return must use the IRS Tax Table, which can differ by a few dollars" "3" "3(a)"
       "In lieu of the tax imposed by section 1, there is hereby imposed for each taxable year on the taxable income of every individual"]),
   ("StandardDeduction",
    [taxYear2026,
     ircIf "The person is not a nonresident alien, an estate or a trust, and the return covers a full year" "63" "63(c)(6)(B) to (D)"
       "(B) a nonresident alien individual, (C) an individual making a return under section 443(a)(1) for a period of less than 12 months on account of a change in his annual accounting period"]),
   ("Form1040Tax",
    [taxYear2026,
     form1040 "No foreign earned income or housing was left out of taxable income on Form 2555. With it the rates start higher" "line 16; IRC 911(f)"
       "If you claimed the foreign earned income exclusion, housing exclusion, or housing deduction on Form 2555, you must figure your tax using the Foreign Earned Income Tax Worksheet.",
     form1040 "The person is not under 18, or a student under 24, with more than $2,700 of interest, dividends and other unearned income" "line 16, Form 8615" "to figure the tax on your unearned income over $2,700 if you are under age 18, and in certain situations if you are older",
     form1040 "Taxable income has no qualified dividends and no long-term capital gain" "line 16, Qualified Dividends and Capital Gain Tax Worksheet" "You reported qualified dividends on Form 1040 or 1040-SR, line 3a.",
     form1040 "Nothing else belongs on line 16, such as a tax on a child's interest, on a lump sum from a pension plan or on an education credit that is paid back" "line 16" "Tax from Form 4972 (relating to lump-sum distributions). Check the appropriate box.",
     form1040 "The person does not average farm or fishing income over earlier years" "line 16, Schedule J" "If you had income from farming or fishing, your tax may be less if you choose to figure it using income averaging on Schedule J."]),
   ("AcaAverageEmployees", acaSizeConditions),
   ("AcaIsLargeEmployer", acaSizeConditions),
   ("AcaPaymentNoCoverage",
    [acaLarge,
     ircIf "The IRS certified that at least one full-time employee got a premium tax credit for coverage in this month" "4980H" "4980H(a)(2)"
       "has been certified to the employer under section 1411 of the Patient Protection and Affordable Care Act",
     ⟨"In this month, more than 5% of the full-time employees, and more than five of them, had no offer of coverage for themselves and their children", "26 CFR 54.4980H-4(a)", cfr54,
       "all but five percent (or, if greater, five) of its full-time employees"⟩,
     acaFirstYear "", acaAlone, acaAssessable]),
   ("AcaPaymentInadequateCoverage",
    [acaLarge,
     ⟨"In this month, no more than 5% of the full-time employees, or no more than five of them, had no offer of coverage for themselves and their children", "26 CFR 54.4980H-5(a)", cfr54,
       "(including an offer of coverage to all but five percent or less (or, if greater, five or less) of its full-time employees"⟩,
     ⟨"None of the employees counted with a tax credit had been offered coverage of minimum value that passed one of the affordability tests", "26 CFR 54.4980H-5(a)", cfr54,
       "satisfied minimum value and met one or more of the affordability safe harbors"⟩,
     acaFirstYear " of minimum value", acaAlone, acaAssessable]),
   ("LateDepositPenalty",
    [noAutomaticRelief,
     ircIf "The lateness has no reasonable cause that the IRS accepts, and the IRS has not waived the penalty, for example for a first deposit" "6656" "6656(a), (c), (d)"
       "unless it is shown that such failure is due to reasonable cause and not due to willful neglect",
     ircIf "The amount entered is what was still missing after the deposits that the employer did make were counted, the most recent period first or as the employer chose" "6656" "6656(e)"
       "shall be applied to the most recent period or periods within the specified tax period to which the deposit relates"])]

end TaxKernel.Scope
