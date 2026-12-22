import TaxKernel.Common
import TaxKernel.Scope.FederalIncome
import TaxKernel.Scope.FederalPayroll
import TaxKernel.Scope.FederalWithholding
/-! Conditions of the rules in `Federal/Business.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel

private def cfr31 : String := "federal/cfr/t26/part31.txt"
private def cfr46 : String := "federal/cfr/t26/part46.txt"
private def i940 : String := "federal/pubs/i940-2026.raw.txt"
private def cfr1If (text cite quote : String) : Condition := ⟨text, cite, "federal/cfr/t26/part1.txt", quote⟩
private def deposits (text cite quote : String) : Condition := ⟨text, "26 CFR 31.6302-1" ++ cite, cfr31, quote⟩

/-! ### S corporations -/
private def sIncome : Condition :=
  ircIf "Taxable income is figured as for a C corporation, but without the deduction for dividends received and other special deductions; only the deduction for organization costs stays"
    "1375" "1375(b)(1)(B), 1374(d)(2)(A)(ii)" "without regard to the deductions allowed by part VIII of subchapter B (other than the deduction allowed by section 248, relating to organization expenditures)"
private def builtInWindow : Condition :=
  ircIf "The tax year begins within five years of the first day as an S corporation, or payments still arrive from an installment sale made in those years"
    "1374" "1374(a), (d)(7)" "5-year period beginning with the 1st day"
private def builtInPool : Condition :=
  ircIf "The gains entered all come from assets the company held when it became an S corporation, or all from one C corporation whose assets it later took over tax-free"
    "1374" "1374(d)(8)" "an S corporation acquires any asset, and (ii) the S corporation’s basis in such asset is determined (in whole or in part) by reference to the basis of such asset"
private def builtInAlways : Condition :=
  ircIf "The corporation, or one it took over, was once a C corporation" "1374" "1374(c)(1)" "an S corporation and any predecessor corporation shall be treated as 1 corporation"
private def passiveBase : Condition :=
  ircIf "The deductions entered against passive income include no operating losses and no deduction for dividends received" "1375" "1375(b)(2)(B)"
    "directly connected with the production of such income (other than deductions allowable under section 172 and part VIII of subchapter B)."
private def passiveReceipts : Condition :=
  ircIf "Gross receipts include only the gain, not the whole price, of stock and capital assets sold, and passive income is rents, royalties, dividends, interest and annuities"
    "1362" "1362(d)(3)(B), (C)" "only to the extent of the gains therefrom"
private def passiveKinds : Condition :=
  ircIf "The passive income leaves out interest on customers' notes for goods sold, interest of a lending business or bank, and dividends that an 80% subsidiary paid from its active business"
    "1362" "1362(d)(3)(C)(ii) to (v)" "shall not include interest on any obligation acquired in the ordinary course of the corporation’s trade or business from its sale of property described in section 1221(a)(1)."
private def passiveRents : Condition :=
  cfr1If "The rents leave out what was earned with significant services to the tenants or with high costs of the rental business" "26 CFR 1.1362-2(c)(5)(ii)(B)(2)"
    "only if, based on all the facts and circumstances, the corporation provides significant services or incurs substantial costs in the rental business"

/-! ### Very large corporations -/
private def beatCorporation : Condition :=
  ircIf "The taxpayer is a corporation, but not an S corporation, a mutual fund or a real estate investment trust" "59A" "59A(e)(1)(A)"
    "other than a regulated investment company, a real estate investment trust, or an S corporation"

/-! ### Unemployment tax for the year -/
private def futaNotBankrupt : Condition :=
  ircIf "The wages were not paid by the trustee of a bankruptcy estate who paid the state tax late without fault" "3302" "3302(a)(5)" "(5) In the case of wages paid by the trustee of an estate under title 11 of the United States Code"
private def futaOneState : Condition :=
  ⟨"All wages fall under the unemployment law of one state, and that state is not a credit reduction state. For 2026 only California is one", "Instructions for Form 940 (2026), line 11", i940,
    "For 2026, California is the only credit reduction state."⟩

def federalBusiness : List (String × List Condition) :=
  [("NetInvestmentIncomeTax",
    [⟨"If an estate or trust is chosen, its tax year begins in 2026. The limit of $16,000 holds for that year only", "Rev. Proc. 2025-32, sec. 4.01, Table 5; IRC 1411(a)(2)(B)", "federal/pubs/rp-25-32.txt",
       "For taxable years beginning in 2026"⟩,
     ircIf "The taxpayer is not a nonresident alien, and not a trust devoted entirely to charity" "1411" "1411(e)" "This section shall not apply to— (1) a nonresident alien",
     ircIf "If the owner has a business that trades in financial instruments or commodities, its income is part of the net investment income entered" "1411" "1411(c)(2)(B)"
       "a trade or business of trading in financial instruments or commodities"]),
   ("IndividualIncomeTaxWithGains",
    [taxYear2026,
     ircIf "The owner did not choose to treat any of the gain entered as investment income in order to deduct investment interest" "1" "1(h)(2)"
       "the net capital gain for any taxable year shall be reduced (but not below zero) by the amount which the taxpayer takes into account as investment income under section 163(d)(4)(B)(iii).",
     ircIf "There is no gain taxed at up to 25% (past depreciation of real estate) or up to 28% (collectibles and some small business stock)" "1" "1(h)(3)" "(i) unrecaptured section 1250 gain, and (ii) 28-percent rate gain"]),
   ("IndividualAlternativeMinimumTax",
    [taxYear2026,
     ircIf "There is no long-term capital gain and there are no qualified dividends. With them the tax can be lower than shown" "55" "55(b)(3)" "Maximum rate of tax on net capital gain"]),
   ("QbiDeduction",
    [ircIf "The owner has one qualified business, or groups several as one, and carries no business loss over from earlier years" "199A" "199A(b)(1), (c)(2)"
       "such amount shall be treated as a loss from a qualified trade or business in the succeeding taxable year.",
     ircIf "Real estate trust dividends entered are not capital gain dividends, and no partnership income entered comes from a service business such as health, law, consulting or finance" "199A" "199A(e)(3), (d)(3)"
       "(A) is not a capital gain dividend, as defined in section 857(b)(3)",
     ircIf "The business did not sell through a farm cooperative that passes on payments to its members" "199A" "199A(b)(7)" "patron of a specified agricultural or horticultural cooperative",
     ircIf "Any wages entered were reported on Forms W-2 no later than 60 days after their due date, and any property entered was still held and in use at the end of the year" "199A" "199A(b)(4)(C), (b)(6)(A)"
       "filed with the Social Security Administration on or before the 60th day",
     ircIf "The owner is a person, estate or trust, not a corporation" "199A" "199A(a)" "In the case of a taxpayer other than a corporation",
     cfr1If "If the business sells to a service business in which the same people own half or more, it is entered as a service business itself, or that part is left out" "26 CFR 1.199A-5(c)(2)(i)"
       "will be treated as a separate SSTB with respect to the related parties"]),
   ("BuiltInGainTaxed", [builtInAlways, builtInWindow, builtInPool, sIncome]),
   ("BuiltInGainCarriedForward", [builtInAlways, builtInWindow, builtInPool, sIncome]),
   ("BuiltInGainsTax",
    [builtInAlways, builtInWindow, builtInPool, sIncome,
     ircIf "The losses entered come from years as a C corporation, were not used before, and capital losses are not more than the capital gains" "1374" "1374(b)(2)"
       "capital loss carryforward arising in a taxable year"]),
   ("ExcessNetPassiveIncome", [sIncome, passiveBase, passiveReceipts, passiveKinds, passiveRents]),
   ("ExcessPassiveIncomeTax",
    [sIncome, passiveBase, passiveReceipts, passiveKinds, passiveRents,
     ircIf "The IRS has not waived the tax" "1375" "1375(d)" "the Secretary may waive the tax imposed by subsection (a) for such taxable year."]),
   ("MeetsCorporateAmtIncomeTest",
    [ircIf "The incomes entered include every company of the group and are not reduced by losses of earlier years" "59" "59(k)(1)(B), (D)" "determined without regard to section 56A(d)",
     ircIf "The corporation, with any predecessor, existed for all three years, and each was a full year or its income was scaled up to twelve months" "59" "59(k)(1)(E)" "period during which such corporation was in existence"]),
   ("CorporateAlternativeMinimumTax",
    [ircIf "The corporation met the income test for an earlier year that ended after 2021, and the IRS has not released it since" "55" "55(b)(2)(B), 59(k)(1)"
       "In the case of any corporation which is not an applicable corporation, the tentative minimum tax for the taxable year shall be zero.",
     ircIf "It is not an S corporation, a mutual fund or a real estate investment trust" "59" "59(k)(1)(A)" "other than an S corporation, a regulated investment company, or a real estate investment trust"]),
   ("OwesBaseErosionTax",
    [beatCorporation,
     ircIf "Receipts include every company treated as one employer with the taxpayer, foreign ones with their U.S. business income only, for three years or all years so far" "59A" "59A(e)(2), (3)"
       "All persons treated as a single employer under subsection (a) of section 52 shall be treated as 1 person",
     ircIf "None of the payments to foreign affiliates entered is a charge for services at cost, and none bore the full U.S. withholding tax" "59A" "59A(c)(2), (4), (d)(5)"
       "the aggregate amount of base erosion tax benefits of the taxpayer for the taxable year"]),
   ("BaseErosionTax",
    [ircIf "The rule OwesBaseErosionTax answers yes for this corporation and year" "59A" "59A(a), (e)" "on each applicable taxpayer for any taxable year",
     ircIf "If losses of earlier years were deducted, the income entered adds back the part of them that came from payments to related foreign persons" "59A" "59A(c)(1)(B)"
       "the base erosion percentage of any net operating loss deduction allowed under section 172 for the taxable year"]),
   ("ExcessBusinessLoss",
    [taxYear2026,
     ircIf "The losses entered are only those that the passive loss rules allow this year" "461" "461(l)(6)" "This subsection shall be applied after the application of section 469.",
     ircIf "The amounts entered include no pay as an employee, no losses of earlier years, no business income deduction and no losses on capital assets" "461" "461(l)(3)(A), (B)"
       "attributable to any trade or business of performing services as an employee. (B) Treatment of capital gains and losses (i) Losses Deductions for losses from sales or exchanges of capital assets shall not be taken into account",
     ircIf "The taxpayer is not a corporation" "461" "461(l)(1)" "In the case of a taxpayer other than a corporation"]),
   ("UnrelatedBusinessIncomeTax",
    [ircIf "The organization is a corporation or a state college that is exempt from income tax, not a trust" "511" "511(a)(2), (b)" "which is exempt, except as provided in this part or part II",
     ircIf "The organization carries on each business regularly, and none is run by volunteers, for the convenience of members or patients, or by selling donated goods" "512" "512(a)(1), 513(a)"
       "from any unrelated trade or business (as defined in section 513) regularly carried on by it",
     ircIf "The incomes entered include no dividends, interest, royalties or ordinary rent, except from property bought with debt" "512" "512(b)" "There shall be excluded all dividends, interest"]),
   ("HealthPlanResearchFee",
    [ircIf "The sponsor itself, and not an insurer, pays for at least part of the plan's health coverage" "4376" "4376(c)"
       "any portion of such coverage is provided other than through an insurance policy",
     ⟨"The average number of covered people was found by one permitted method: actual count, snapshot or Form 5500", "26 CFR 46.4376-1(c)(2)", cfr46,
       "a plan sponsor must use one of the following methods"⟩,
     ircIf "The people counted live in the United States, and none is covered only by Medicare, Medicaid or separate dental or vision insurance" "4377" "4375(c), 4376(c), 4377(b)"
       "no fee shall be imposed under section 4375 or section 4376 on any covered life under such program.",
     ⟨"If the sponsor offers only a spending or reimbursement account, each participant is counted as one person, without the family", "26 CFR 46.4376-1(c)(2)(vi)", cfr46,
       "the plan sponsor is not required to include as lives covered any spouse, dependent, or other beneficiary of the individual participant"⟩]),
   ("MisclassifiedWorkerTax",
    [wagesIn2026,
     ircIf "The tax was not withheld because the employer took the worker for a contractor, and the employer did not ignore the duty to withhold on purpose" "3509" "3509(a), (c)"
       "by reason of treating such employee as not being an employee",
     ircIf "The employer withheld no income tax from this pay, or it also withheld Social Security and Medicare tax" "3509" "3509(d)(2)" "the employer deducted and withheld any amount of the tax imposed by chapter 24 on such wages",
     ircIf "The worker is not one of the drivers, insurance agents, home workers or salespersons whom the law makes employees for Social Security" "3509" "3509(d)(3)" "Section not to apply to certain statutory employees"]),
   ("NonresidentAlienAddOn",
    [withholdingYear,
     ⟨"The wages are for work in the United States and bear income tax withholding by the ordinary tables, not by the flat rate for bonuses", "IRS Pub. 15-T (2026)", p15tRaw, "who have wages subject to income tax withholding"⟩,
     ⟨"The employee is not a student or business apprentice from India", "IRS Pub. 15-T (2026)", p15tRaw, "Nonresident alien students from India and business apprentices from India aren’t subject to this procedure."⟩,
     ⟨"If the older form is chosen, the employee was first paid before 2020, has given no Form W-4 since, and the old answers were not converted to the new form", "IRS Pub. 15-T (2026), Table 1", p15tRaw,
       "before 2020 and has not submitted a Form W-4 for 2020 or later"⟩,
     ⟨"The amount is used only to figure income tax withholding, not for pay, Form W-2 or any other tax", "IRS Pub. 15-T (2026)", p15tRaw,
       "solely for calculating income tax withholding on the wages of the nonresident alien employee"⟩]),
   ("FutaCreditAdjustment",
    [⟨"Some, but not all, of the FUTA wages were exempt from state unemployment tax, or some state tax was paid late", "Instructions for Form 940 (2026), lines 9 and 10", i940,
       "Some of the taxable FUTA wages you paid were excluded from state unemployment tax"⟩,
     futaNotBankrupt,
     futaOneState,
     ircIf "The state tax entered includes no penalty, interest or special charge, and any tax first paid to the wrong state is entered by the day of that first payment" "3302" "3302(a)(4)"
       "shall, for purposes of credit against the tax, be deemed to have been made at the time of the erroneous payment",
     ircIf "The highest unemployment tax rate of the state is at least 5.4%" "3302" "3302(b)" "or to a rate of 5.4 percent, whichever rate is lower."]),
   ("FutaTaxForYear",
    [futaOneState, futaNotBankrupt,
     ircIf "The employer paid wages of $1,500 or more in some quarter of this or last year, or had an employee in 20 different weeks of one of these years (farms and households have other tests)"
       "3306" "3306(a)" "during any calendar quarter in the calendar year or the preceding calendar year paid wages of $1,500 or more",
     ircIf "The employer is not a charity that is exempt from income tax, or a government" "3306" "3306(c)(7), (8)" "described in section 501(c)(3) which is exempt from income tax under section 501(a);"]),
   ("FarmWagesTaxable",
    [ircIf "If the worker is entered as a hand-harvest worker, such work is usually paid by the piece in the region" "3121" "3121(a)(8)(B)"
       "customarily and generally recognized as having been, paid on a piece rate basis in the region of employment",
     ircIf "The worker is not a foreign farm worker admitted for temporary farm work, for example with an H-2A visa" "3121" "3121(b)(1)" "on a temporary basis to perform agricultural labor"]),
   ("IsSemiweeklyDepositor",
    [deposits "If a payroll tax return of the lookback period was corrected later, the amount entered is still that of the original return" "(b)(4)"
       "The employment tax liability reported on the original return",
     deposits "The employer filed Form 941, not Form 944, for this year and the last two, or the lookback amount entered is that of the calendar year two years ago" "(b)(4)"
       "the second calendar year preceding the current calendar year"]),
   ("IsNextDayDepositDue",
    [⟨"If $100,000 was already reached on an earlier day of this deposit period, the amount entered counts only the days after it", "IRS Pub. 15 (2026), sec. 11", "federal/pubs/p15-2026.raw.txt",
       "stop accumulating at the end of that day and begin to accumulate anew on the next day."⟩]),
   ("MayPayWithForm941", [deposits "The return is filed on time and the full amount is paid with it" "(f)(4)(i)" "fully deposited or remitted with a timely filed return for the return period"]),
   ("DepositShortfallAllowed",
    [deposits "The missing part is paid by the make-up date: for a monthly depositor, the due date of the quarterly return; for others, the first Wednesday or Friday on or after the 15th of the next month" "(f)(1), (3)"
       "no later than the due date for the quarterly return"]),
   ("ForeignPersonWithholding",
    [ircIf "If the payment is a scholarship, the student is working for a degree, or the payer is a charity, a government or an international organization" "1441" "1441(b)(1), (2)"
       "(A) an organization described in section 501(c)(3) which is exempt from tax under section 501(a), (B) a foreign government, (C) an international organization"]),
   ("ForeignSellerWithholding",
    [⟨"The price is the whole amount realized: cash, other property at its value, and debts the buyer takes over", "IRS Pub. 515 (2026)", "federal/pubs/p515-2026.raw.txt", "liability assumed by the transferee"⟩,
     ircIf "The seller gave no signed statement, with a taxpayer number, that they are not a foreign person, or the buyer knows that it is false" "1445" "1445(b)(2), (7)"
       "the transferor’s United States taxpayer identification number and that the transferor is not a foreign person.",
     ircIf "The IRS has not set a lower amount for this sale, and no valid notice says that the gain is not recognized" "1445" "1445(b)(4), (c)(1); 26 CFR 1.1445-2(d)(2)" "as the transferor’s maximum tax liability",
     cfr1If "The buyer is not the United States, a state or a local government" "26 CFR 1.1445-2(d)(5)" "No withholding of tax is required under section 1445 with respect to any acquisition of property by the United States, a state or possession of the United States, a political subdivision thereof, or the District of Columbia.",
     cfr1If "The buyer gets the real estate from its owner: not shares in a company, not an option that is only granted or lapses, and not property handed out by a company, partnership, trust or estate to its owners"
       "26 CFR 1.1445-1(a), (b)(4); IRC 1445(b)(3), (6), (e)" "Section 1445(e) provides special rules requiring withholding on distributions and certain other transactions by corporations, partnerships, trusts, and estates.",
     whenInput "way" [1] <| cfr1If "The buyer told the court or trustee about the withholding on the day of the sale, and later which amount goes to the IRS" "26 CFR 1.1445-2(d)(3)(ii)"
       "must provide notice to the court or trustee with jurisdiction over the foreclosure action on the day the property is transferred",
     whenInput "way" [1, 2] <| cfr1If "The IRS gets a notice within 20 days after the court's final decision or after the deed. A lender's Form 1099-A is enough if nothing is withheld" "26 CFR 1.1445-2(d)(3)(iii)"
       "on or before the 20th day following the final determination by a court or trustee in a foreclosure action or on or before the 20th day following the date of the transfer with respect to a transfer pursuant to a deed in lieu of foreclosure",
     whenInput "way" [2] <| cfr1If "The buyer is the only one with a mortgage, lien or other security on the property" "26 CFR 1.1445-2(d)(3)(i)(B)(1)" "The transferee is the only person with a security interest in the property",
     whenInput "way" [2] <| cfr1If "Nobody gets money or other property for the transfer, apart from small fees" "26 CFR 1.1445-2(d)(3)(i)(B)(2)"
       "No cash or other property (other than incidental fees incurred with respect to the transfer) is paid, directly or indirectly, to any person with respect to the transfer",
     whenInput "way" [1, 2] <| cfr1If "The foreclosure or deed is not a way to avoid the withholding. The IRS assumes that it is one when the lender takes the property for a loan that had nothing to do with buying or improving it, and the debts exceed 90% of its value"
       "26 CFR 1.1445-2(d)(3)(v)" "for a principal purpose of avoiding the requirements of section 1445(a), then the provisions of this paragraph (d)(3) shall not apply"])]

end TaxKernel.Scope
