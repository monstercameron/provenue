import TaxKernel.Federal.Business
/-!
# Federal penalties, estimated tax and interest, 2026

Law: IRC 6651 (late return, late payment), 6654 and 6655 (estimated tax), 6698 and 6699 (late partnership and S corporation returns), 6721 and 6722 (information returns), 6621 and 6622
(interest rates and compounding), with the 2026 and 2027 amounts of Rev. Proc. 2025-32 and the quarterly revenue rulings. The late deposit penalty (IRC 6656) is in `Income.lean`.

What is left out, and why: interest on unpaid tax is "compounded daily" (IRC 6622(a)). The rule language has no loops, and the size of the daily rounding step is set by factor tables
(Rev. Proc. 95-17) that are not in the archive, so no rule here claims to give that amount. The additions for estimated tax are simple interest by law (IRC 6622(b)) and are covered.
`compound_ge_simple` and `year_at_seven` say how far simple interest falls short.
-/
namespace TaxKernel.Federal
open TaxKernel

def rp2532pen : String := "federal/pubs/rp-25-32.raw.txt"
/-- Number of months or parts of months. -/
def months (name doc : String) (hi : Int := 600) : Input := ⟨name, "count", 0, hi, doc⟩

/-! ## Late returns and late payment -/

def ftfRate : Param := ⟨"lateReturnRate", 5000, "rate", "5 percent", "IRC 6651(a)(1)", usc "6651", "5 percent of the amount of such tax if the failure is for not more than 1 month"⟩
def ftfMax : Param := ⟨"lateReturnMaxRate", 25000, "rate", "25 percent", "IRC 6651(a)(1)", usc "6651", "not exceeding 25 percent in the aggregate; (2) to pay the amount shown as tax on any return"⟩
def ftfLeast : Param := ⟨"lateReturnLeast", 53500, "cents", "$535", "IRC 6651(a), last sentence; Rev. Proc. 2025-32, sec. 4.52", rp2532pen, "In the case of any return required to be filed in 2027, the amount of the addition to tax under § 6651(a) for failure to file an income tax return within 60 days of the due date of such return (determined with regard to any extensions of time for filing) will not be less than the lesser of $535 or 100 percent of the amount required to be shown as tax on such return."⟩
def ftpRate : Param := ⟨"latePaymentRate", 500, "rate", "0.5 percent", "IRC 6651(a)(2)", usc "6651", "0.5 percent of the amount of such tax if the failure is for not more than 1 month"⟩
def ftpMax : Param := ⟨"latePaymentMaxRate", 25000, "rate", "25 percent", "IRC 6651(a)(2)", usc "6651", "not exceeding 25 percent in the aggregate; or (3) to pay any amount in respect of any tax"⟩
def ftpLevy : Param := ⟨"latePaymentRateAfterLevyNotice", 1000, "rate", "1 percent", "IRC 6651(d)(1)", usc "6651", "shall be applied by substituting “1 percent” for “0.5 percent” each place it appears."⟩
def ftpPlan : Param := ⟨"latePaymentRateInstallmentPlan", 250, "rate", "0.25%", "IRC 6651(h); IRS Pub. 15 (2026), sec. 11", p15, "the FTP penalty is reduced from 0.5% per month to 0.25% per month if an installment agreement is in effect."⟩

def lateReturn : Rule :=
  { fn := "LateReturnPenalty", title := "Penalty for a late tax return", jur := "federal", cat := "penalty", records := ["fed-failure-to-file"], cite := "IRC 6651(a)(1), (b)(1), (c)(1); Rev. Proc. 2025-32, sec. 4.52"
    doc := "the penalty for filing an income, payroll or excise tax return late: 5% of the unpaid tax for each month or part of a month, at most 25%, reduced by the late payment penalty for the same months. An income tax return more than 60 days late costs at least $535, or the whole tax if that is less. The late payment penalty is extra."
    inputs := [amt "unpaidTax" "Correct tax less credits and everything paid by the due date", amt "unpaidShown" "The part of it that the return itself shows as due", months "monthsLate" "Months or parts of months the return is late",
      months "monthsUnpaid" "Months or parts of months the tax shown stayed unpaid", bizYesNo "over60Days" "Is it an income tax return more than 60 days late (counted from the extended due date)?"]
    body :=
      .letE "gross" (v 0 * .min (v 2 * ftfRate) ftfMax) <|
      .letE "overlap" (.min (v 1) (v 0) * (.min (.min (v 2) (v 3)) (ftfMax / ftfRate) * ftpRate)) <|
      .letE "penalty" (halfUp.app [.max 0 (v 5 - v 6), rateScale]) <|
      .ifEq (v 4) 1 (.max (v 7) (.min ftfLeast (v 0))) (v 7) }

def latePayment : Rule :=
  { fn := "LatePaymentPenalty", title := "Penalty for paying tax late", jur := "federal", cat := "penalty", records := ["fed-failure-to-pay"], cite := "IRC 6651(a)(2), (c)(2), (d)(1), (h)"
    doc := "the penalty for paying the tax shown on a return late, or the correct tax if that is lower: 0.5% for each month or part of a month, 1% for months after an IRS levy notice, 0.25% for months under an installment plan of an individual who filed on time; at most 25% in all."
    inputs := [amt "unpaid" "Tax shown on the return and unpaid during all these months", months "monthsNormal" "Months at the normal rate", months "monthsAfterLevyNotice" "Months beginning more than 10 days after a levy notice",
      months "monthsInstallmentPlan" "Months under an installment agreement (individuals who filed on time)",
      amt "overstated" "How much too high the tax on the return was: the tax shown less the correct tax, or zero"]
    body := atRate (.max 0 (v 0 - v 4)) (.min (v 1 * ftpRate + v 2 * ftpLevy + v 3 * ftpPlan) ftpMax) }

/-! ## Estimated tax -/

def estQuarter : Param := ⟨"estimatedInstallmentShare", 25000, "rate", "25 percent", "IRC 6655(d)(1)(A), 6654(d)(1)(A)", usc "6655", "the amount of any required installment shall be 25 percent of the required annual payment."⟩
def estCorpLeast : Param := ⟨"estimatedCorporateLeast", 50000, "cents", "$500", "IRC 6655(f)", usc "6655", "(or, if no return is filed, the tax) is less than $500."⟩
def estLarge : Param := ⟨"estimatedLargeCorporationIncome", 100000000, "cents", "$1,000,000", "IRC 6655(g)(2)(A)", usc "6655", "had taxable income of $1,000,000 or more for any taxable year during the testing period."⟩
def corpInstallment : Rule :=
  { fn := "CorporateEstimatedInstallment", title := "Corporate estimated tax: one installment", jur := "federal", cat := "income", records := ["fed-estimated-tax-corporate"], cite := "IRC 6655(c), (d), (f), (g)(2)"
    doc := "what a corporation must pay by one of its four installment dates (April, June, September and December 15) to avoid a penalty: a quarter of this year's tax, or of last year's if less. A corporation with $1,000,000 of income in any of the last three years may use last year's tax for the first installment only and makes up the difference in the second. Nothing if this year's tax is under $500."
    inputs := [amt "currentTax" "Tax expected for this year, after credits", amt "priorTax" "Tax shown on last year's return", bizYesNo "priorYearUsable" "Did last year have 12 months, and was a return filed for it?",
      amt "largestIncome" "Highest taxable income in any of the last three years", ⟨"installment", "count", 1, 4, "Number of the installment, 1 to 4"⟩]
    body :=
      .letE "lesser" (.ifEq (v 2) 1 (.ifLe (v 1) 0 (v 0) (.min (v 0) (v 1))) (v 0)) <|
      .letE "annual" (.ifLe estLarge (v 3) (v 0) (v 5)) <|
      .letE "first" (atRate (v 5) estQuarter) <|
      .letE "regular" (atRate (v 6) estQuarter) <|
      .ifLe estCorpLeast (v 0) (.ifEq (v 4) 1 (v 7) (.ifEq (v 4) 2 (v 8 + (v 8 - v 7)) (v 8))) 0 }

def estCurrent : Param := ⟨"estimatedCurrentYearShare", 90000, "rate", "90 percent", "IRC 6654(d)(1)(B)(i)", usc "6654", "90 percent of the tax shown on the return for the taxable year"⟩
def estPrior : Param := ⟨"estimatedPriorYearShare", 100000, "rate", "100 percent", "IRC 6654(d)(1)(B)(ii)", usc "6654", "100 percent of the tax shown on the return of the individual for the preceding taxable year."⟩
def estPriorHigh : Param := ⟨"estimatedPriorYearShareHighIncome", 110000, "rate", "110 percent", "IRC 6654(d)(1)(C)(i)", usc "6654", "exceeds $150,000, clause (ii) of subparagraph (B) shall be applied by substituting “110 percent” for “100 percent”."⟩
def estAgi : Param := ⟨"estimatedHighIncomeFrom", 15000000, "cents", "$150,000", "IRC 6654(d)(1)(C)(i)", usc "6654", "for the preceding taxable year beginning in any calendar year exceeds $150,000"⟩
def estAgiMfs : Param := ⟨"estimatedHighIncomeFromMfs", 7500000, "cents", "$75,000", "IRC 6654(d)(1)(C)(ii)", usc "6654", "clause (i) shall be applied by substituting “$75,000” for “$150,000”."⟩
def estLeast : Param := ⟨"estimatedIndividualLeast", 100000, "cents", "$1,000", "IRC 6654(e)(1)", usc "6654", "reduced by the credit allowable under section 31, is less than $1,000."⟩
def ownerAnnual : Rule :=
  { fn := "OwnerEstimatedTaxRequired", title := "Owner's estimated tax: safe amount for the year", jur := "federal", cat := "income", records := ["fed-estimated-tax-individual"], cite := "IRC 6654(d)(1), (e)(1), (e)(2)"
    doc := "the amount an individual must pay during the year, by withholding and estimated tax together, to avoid a penalty: 90% of this year's tax, or all of last year's tax if less (110% if last year's adjusted gross income was above $150,000, or $75,000 when married filing separately). Nothing if this year's tax less withholding is under $1,000, or if there was no tax for last year."
    inputs := [amt "currentTax" "Total tax expected for this year after credits, including self-employment tax", amt "priorTax" "Total tax on last year's return", amt "priorIncome" "Adjusted gross income on last year's return",
      amt "withheld" "Tax withheld from wages this year", statusInput, bizYesNo "priorYearUsable" "Did last year have 12 months, and was a return filed for it?",
      bizYesNo "noPriorTax" "Did you owe no tax at all for last year, a full year of 12 months in which you were a U.S. citizen or resident all the time? (also if you did not have to file)"]
    body :=
      .letE "highFrom" (.ifEq (v 4) 3 estAgiMfs estAgi) <|
      .letE "priorShare" (.ifLe (v 2) (v 7) estPrior estPriorHigh) <|
      .letE "fromCurrent" (atRate (v 0) estCurrent) <|
      .letE "annual" (.ifEq (v 5) 1 (.min (v 9) (atRate (v 1) (v 8))) (v 9)) <|
      .ifEq (v 6) 1 0 (.ifLe estLeast (v 0 - v 3) (v 10) 0) }
def ownerInstallment : Rule :=
  { fn := "OwnerEstimatedInstallment", title := "Owner's estimated tax: one installment", jur := "federal", cat := "income", records := ["fed-estimated-tax-individual"], cite := "IRC 6654(c), (d)(1)(A)"
    doc := "a quarter of the safe amount for the year, due April 15, June 15, September 15 and January 15. Tax withheld from wages counts as paid in four equal parts on those dates."
    inputs := ownerAnnual.inputs, body := atRate (ownerAnnual.app [v 0, v 1, v 2, v 3, v 4, v 5, v 6]) estQuarter }

/-- **An owner's installment is the nearest cent to a quarter of the safe amount for the year.**
Law: IRC 6654(d)(1)(A): "the amount of any required installment shall be 25 percent of the required annual payment"; (c)(1): four installments.
Says: whatever the seven answers are, the installment is the nearest cent to 25% of the result of the annual rule for the same answers. Of an annual amount of $4,321.01 it is $1,080.25, not $1,080.26.
Why: without this only two worked examples covered the rule, both free of cents. A planted fault that always rounded up passed them (bench/mutation). It would ask for up to three cents too much a year.
Limits: four rounded installments can differ from the annual amount by up to two cents. The quarter is not the rule for everyone: a farmer or fisherman has one installment, due the next January 15 (6654(i)(1)), and an owner whose income
comes late in the year may pay less at first under the annualized method (6654(d)(2)). That neither applies are conditions of the rule. -/
theorem ownerInstallment_correct (t p a w s y z : Int) :
    Nearest (ownerInstallment.run [t, p, a, w, s, y, z]) (ownerAnnual.run [t, p, a, w, s, y, z] * 25000) 100000 ∧
    ownerAnnual.run [1000000, 432101, 0, 0, 1, 1, 0] = 432101 ∧ ownerInstallment.run [1000000, 432101, 0, 0, 1, 1, 0] = 108025 :=
  ⟨halfUp_nearest (ownerAnnual.run [t, p, a, w, s, y, z] * 25000) 100000 (by decide), by decide +kernel, by decide +kernel⟩

/-! ## Interest rates and the addition for late estimated tax -/

def irb2608 : String := "federal/pubs/irb-2026-08.txt"
def irb2622 : String := "federal/pubs/irb-2026-22.txt"
def irsQ1 : Param := ⟨"irsRateQ1of2026", 7000, "rate", "7 percent", "Rev. Rul. 2025-22", "federal/pubs/rr-25-22.raw.txt", "an underpayment rate of 7 percent are established for the calendar quarter beginning January 1, 2026."⟩
def irsQ2 : Param := ⟨"irsRateQ2of2026", 6000, "rate", "6 percent", "Rev. Rul. 2026-5", irb2608, "an underpayment rate of 6 percent are established for the calendar quarter beginning April 1, 2026."⟩
def irsQ3 : Param := ⟨"irsRateQ3of2026", 7000, "rate", "7 percent", "Rev. Rul. 2026-10", irb2622, "an underpayment rate of 7 percent are established for the calendar quarter beginning July 1, 2026."⟩
def irsQ4 : Param := ⟨"irsRateQ4of2026", 7000, "rate", "7 percent", "Rev. Rul. 2026-15", "federal/pubs/rr-26-15.raw.txt", "an underpayment rate of 7 percent are established for the calendar quarter beginning October 1, 2026."⟩
def irsQ5 : Param := ⟨"irsRateQ1of2027", 8000, "rate", "8 percent", "Rev. Rul. 2026-25", "federal/pubs/rr-26-25.raw.txt", "an underpayment rate of 8 percent are established for the calendar quarter beginning January 1, 2027."⟩
def addUnder : Param := ⟨"irsRateAddUnderpayment", 3000, "rate", "3 percentage points", "IRC 6621(a)(1)(B), (a)(2)(B)", usc "6621", "(B) 3 percentage points (2 percentage points in the case of a corporation)."⟩
def addLarge : Param := ⟨"irsRateAddLargeCorporation", 5000, "rate", "5 percentage points", "IRC 6621(c)(1)", usc "6621", "by substituting “5 percentage points” for “3 percentage points”."⟩
def addCorp : Param := ⟨"irsRateAddCorporateRefund", 2000, "rate", "2 percentage points", "IRC 6621(a)(1)(B)", usc "6621", "(B) 3 percentage points (2 percentage points in the case of a corporation)."⟩
def addCorpBig : Param := ⟨"irsRateAddLargeRefund", 500, "rate", "0.5 percentage point", "IRC 6621(a)(1), last sentence", usc "6621", "substituting “0.5 percentage point” for “2 percentage points”."⟩
def daysInYear : Param := ⟨"interestDaysInYear", 365, "count", "365", "IRS Instructions for Form 2210, penalty worksheet", "federal/pubs/i2210.raw.txt", "Underpayment on line 1a × Number of days on line 3 365"⟩

def irsRates : List Item := [{ label := "Apr to Jun 2026", first := irsQ2 }, { label := "Jul to Sep 2026", first := irsQ3 }, { label := "Oct to Dec 2026", first := irsQ4 }, { label := "Jan to Mar 2027", first := irsQ5 }]
def irsKinds : List Item := [{ label := "Unpaid tax", first := addUnder }, { label := "Unpaid tax over $100000 of a corporation after an IRS letter", first := addLarge }, { label := "Refund to a person", first := addUnder },
  { label := "Refund to a corporation up to $10000", first := addCorp }, { label := "Refund to a corporation above $10000", first := addCorpBig }]
def irsRate : Rule :=
  { fn := "IrsInterestRate", title := "IRS interest rate by quarter", jur := "federal", cat := "penalty", unit := "rate", records := ["fed-interest-rates"], cite := "IRC 6621(a), (c); Rev. Ruls. 2025-22, 2026-5, 2026-10, 2026-15 and 2026-25"
    doc := "the yearly interest rate, per 100,000, that the IRS charges on unpaid tax or pays on refunds in one calendar quarter: the federal short-term rate plus 3 points, 5 points for large corporate underpayments, 2 points for refunds to corporations and half a point for the part of such a refund above $10,000. Interest itself is compounded daily and is not computed here."
    inputs := [choice "quarter" "Calendar quarter" ("Jan to Mar 2026" :: irsRates.map (·.label)), choice "kind" "What bears the interest" (irsKinds.map (·.label))]
    body :=
      .letE "published" (pickE (v 0) 0 { label := "Jan to Mar 2026", first := irsQ1 } irsRates) <|
      .letE "points" (pickE (v 1) 0 { label := "Unpaid tax", first := addUnder } (irsKinds.drop 1)) <|
      v 2 - addUnder + v 3 }

def estLastDay : Param := ⟨"estimatedTaxLastDay", 15, "count", "15th", "IRC 6654(b)(2)(A), 6655(b)(2)(A)", usc "6655", "(A) the 15th day of the 4th month following the close of the taxable year, or"⟩
def estAddition : Rule :=
  { fn := "EstimatedTaxAddition", title := "Penalty for a late or short estimated tax installment", jur := "federal", cat := "penalty", records := ["fed-estimated-tax-corporate", "fed-estimated-tax-individual", "fed-interest-rates"]
    cite := "IRC 6654(a), (b), 6655(a), (b), (g)(3), (g)(4)(E), 6621(a), (b)(2)(B), 6622(b); Rev. Ruls. 2026-5, 2026-10, 2026-15 and 2026-25"
    doc := "the addition to tax on one installment for calendar year 2026 that was short or late: the shortfall times the IRS underpayment rate of each quarter, by days, without compounding. Days count from the due date to the day of payment, but not after April 15, 2027 for persons and C corporations, March 15, 2027 for S corporations and May 15, 2027 for tax-exempt organizations and private foundations; later days are ignored. If the shortfall was paid in parts, compute each part by itself."
    conditions :=
      [ircIf "The tax year is the calendar year 2026" "6654" "6654(k)(1), 6655(i)(1)" "In applying this section to a taxable year beginning on any date other than January 1, there shall be substituted, for the months specified in this section, the months which correspond thereto.",
       ircIf "The tax for the year is at least $1,000 after withholding, or at least $500 for a corporation, S corporation or exempt organization" "6655" "6654(e)(1), 6655(f)" "No addition to tax shall be imposed under subsection (a) for any taxable year if the tax shown on the return for such taxable year (or, if no return is filed, the tax) is less than $500."]
    inputs := [amt "shortfall" "Installment due less what was paid by the due date", choice "payer" "Who owes the installment" ["Person or estate or trust", "C corporation", "S corporation", "Tax-exempt organization or private foundation"],
      ⟨"daysAprToJun", "count", 0, 91, "Days unpaid in April to June 2026"⟩, ⟨"daysJulToSep", "count", 0, 92, "Days unpaid in July to September 2026"⟩,
      ⟨"daysOctToDec", "count", 0, 92, "Days unpaid in October to December 2026"⟩, ⟨"daysJanToMar", "count", 0, 90, "Days unpaid in January to March 2027"⟩, ⟨"daysFromApril", "count", 0, 45, "Days unpaid from April 1 to May 15, 2027"⟩,
      ⟨"rateFromApril", "rate", 0, 100000, "IRS underpayment rate for April to June 2027, once published (not used for persons, estates, trusts and S corporations)"⟩]
    body :=
      .letE "winterDays" (.ifEq (v 1) 2 (.min (v 5) (59 + estLastDay)) (v 5)) <|
      .letE "springLimit" (.ifEq (v 1) 2 0 (.ifEq (v 1) 3 (30 + estLastDay) estLastDay)) <|
      .letE "springRate" (.ifEq (v 1) 0 irsQ5 (v 7)) <|
      halfUp.app [v 0 * (v 2 * irsQ2 + v 3 * irsQ3 + v 4 * irsQ4 + v 8 * irsQ5 + .min (v 6) (v 9) * v 10), daysInYear * rateScale] }

/-! ## Late partnership and S corporation returns; information returns -/

def partnerLate : Param := ⟨"latePartnershipReturn", 26000, "cents", "$260", "IRC 6698(b)(1); Rev. Proc. 2025-32, sec. 4.55", rp2532pen, "determine the amount of the penalty under § 6698(b)(1) is $260."⟩
def sCorpLate : Param := ⟨"lateSCorporationReturn", 26000, "cents", "$260", "IRC 6699(b)(1); Rev. Proc. 2025-32, sec. 4.56", rp2532pen, "determine the amount of the penalty under § 6699(b)(1) is $260."⟩
def passLateMonths : Param := ⟨"latePassThroughMaxMonths", 12, "count", "12 months", "IRC 6698(a), 6699(a)", usc "6698", "during which such failure continues (but not to exceed 12 months)"⟩
def passThroughLate : Rule :=
  { fn := "LatePassThroughReturn", title := "Penalty for a late partnership or S corporation return", jur := "federal", cat := "penalty", records := ["fed-late-partnership-s-corp-return"], cite := "IRC 6698(a), (b), 6699(a), (b); Rev. Proc. 2025-32, secs. 4.55 and 4.56"
    doc := "the penalty when Form 1065 or Form 1120-S due in 2027 is late or incomplete, even if no tax is due: $260 for each owner and each month or part of a month, for at most 12 months."
    inputs := [headcount "owners" "Persons who were partners or shareholders at any time in the year", months "monthsLate" "Months or parts of months late", choice "business" "Kind of business" ["Partnership", "S corporation"]]
    body := .letE "each" (.ifEq (v 2) 0 partnerLate sCorpLate) <| v 0 * .min (v 1) passLateMonths * v 3 }

def infoCite : String := "IRC 6721, 6722; Rev. Proc. 2025-32, secs. 4.57 and 4.58"
def infoP (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, infoCite, rp2532pen, quote⟩
def infoFull := infoP "infoReturnFull" 34000 "$340" "General Rule (§ 6721(a)(1)) $340 $4,191,500"
def infoFast := infoP "infoReturnWithin30Days" 6000 "$60" "Corrected on or before 30 days after required filing date (§ 6721(b)(1)) $60 $698,500"
def infoAug := infoP "infoReturnByAugust" 13000 "$130" "Corrected after 30th day but on or before August 1, 2026 (§ 6721(b)(2)) $130 $2,095,500"
def capFull := infoP "infoReturnCap" 419150000 "$4,191,500" "General Rule (§ 6721(a)(1)) $340 $4,191,500"
def capFast := infoP "infoReturnCapWithin30Days" 69850000 "$698,500" "Corrected on or before 30 days after required filing date (§ 6721(b)(1)) $60 $698,500"
def capAug := infoP "infoReturnCapByAugust" 209550000 "$2,095,500" "Corrected after 30th day but on or before August 1, 2026 (§ 6721(b)(2)) $130 $2,095,500"
def capFullSmall := infoP "infoReturnCapSmall" 139700000 "$1,397,000" "General Rule (§ 6721(d)(1)(A)) $340 $1,397,000"
def capFastSmall := infoP "infoReturnCapSmallWithin30Days" 24450000 "$244,500" "Corrected on or before 30 days after required filing date (§ 6721(d)(1)(B)) $60 $244,500"
def capAugSmall := infoP "infoReturnCapSmallByAugust" 69850000 "$698,500" "Corrected after 30th day but on or before August 1, 2026 (§ 6721(d)(1)(C)) $130 $698,500"
def infoIntent := infoP "infoReturnIntentional" 69000 "$690" "(§ 6721(e)(2)(A)) Greater of (i) $690, or (ii) No limit 10% of aggregate amount of items required to be reported correctly"
def infoIntentRate : Param := ⟨"infoReturnIntentionalRate", 10000, "rate", "10%", infoCite, rp2532pen, "(§ 6721(e)(2)(A)) Greater of (i) $690, or (ii) No limit 10% of aggregate amount of items required to be reported correctly"⟩

def infoFew : Param := ⟨"infoReturnSmallErrors", 10, "count", "10", "IRC 6721(c)(2)(A)", usc "6721", "The number of information returns to which paragraph (1) applies for any calendar year shall not exceed the greater of— (A) 10, or"⟩
def infoFewShare : Param := ⟨"infoReturnSmallErrorShare", 500, "rate", "one-half of 1 percent", "IRC 6721(c)(2)(B)", usc "6721", "(B) one-half of 1 percent of the total number of information returns required to be filed by the person during the calendar year."⟩

def infoCounted : Rule :=
  { fn := "InformationReturnPenaltyByCount", title := "Penalty for a number of late or wrong information returns", jur := "federal", cat := "helper"
    doc := "the yearly penalty for given numbers of information returns in the three price groups, with the cap of each group and the cap over all."
    inputs := [headcount "notFixed" "", headcount "fixedByAugust" "", headcount "fixedIn30Days" "", bizYesNo "smallBusiness" ""]
    body :=
      .letE "capTotal" (.ifEq (v 3) 1 capFullSmall capFull) <|
      .letE "capAugust" (.ifEq (v 3) 1 capAugSmall capAug) <|
      .letE "capEarly" (.ifEq (v 3) 1 capFastSmall capFast) <|
      .min (v 4) (v 0 * infoFull + .min (v 5) (v 1 * infoAug) + .min (v 6) (v 2 * infoFast)) }
def infoReturns : Rule :=
  { fn := "InformationReturnPenalty", title := "Penalty for late or wrong Forms W-2 and 1099", jur := "federal", cat := "penalty", records := ["fed-information-return-penalties"], cite := "IRC 6721(a) to (d), 6722(a) to (d); 26 CFR 301.6721-1(d); Rev. Proc. 2025-32, secs. 4.57 and 4.58"
    doc := "the yearly penalty for information returns due in 2027 that are missing, late or wrong: $60 each if fixed within 30 days, $130 if fixed by August 1, $340 after that or never, with yearly caps that are lower for a business with average receipts of $5 million or less. A few returns are free if they were filed on time and only their content had to be corrected: ten, or half a percent of all returns if that is more."
    inputs := [headcount "notFixed" "Returns fixed after August 1 or never", headcount "fixedByAugust" "Returns fixed after 30 days but by August 1", headcount "fixedIn30Days" "Returns fixed within 30 days",
      bizYesNo "smallBusiness" "Were average yearly receipts of the last three years $5 million or less?",
      headcount "contentByAugust" "Of the returns fixed after 30 days but by August 1: those that were filed on time and had only wrong or missing content",
      headcount "contentIn30Days" "Of the returns fixed within 30 days: those that were filed on time and had only wrong or missing content",
      headcount "allReturns" "All information returns the business had to file in the year"]
    body :=
      .letE "free" (.max infoFew (v 6 * infoFewShare / rateScale)) <|
      .letE "contentAugust" (.min (v 4) (v 1)) <|
      .letE "contentEarly" (.min (v 5) (v 2)) <|
      .letE "augustFirst" (.min (v 8) (v 7)) <|
      .letE "earlyFirst" (.min (v 9) (v 7)) <|
      .min (infoCounted.app [v 0, .max 0 (v 1 - v 10), .max 0 (v 2 - .min (v 9) (.max 0 (v 7 - v 10))), v 3])
        (infoCounted.app [v 0, .max 0 (v 1 - .min (v 8) (.max 0 (v 7 - v 11))), .max 0 (v 2 - v 11), v 3]) }
def infoIntentional : AtLeast :=
  { fn := "IntentionalInformationReturnPenalty", title := "Penalty for ignoring an information return on purpose", jur := "federal", cat := "penalty", records := ["fed-information-return-penalties"], cite := "IRC 6721(e)(2)(A), 6722(e)(2)(A); Rev. Proc. 2025-32, sec. 4.57(3)"
    doc := "the penalty for one Form W-2 or 1099-NEC that was not filed on purpose: $690 or 10% of the amount that should have been reported, whichever is more, with no yearly cap. Brokers, mortgage lenders and some other filers have different percentages."
    input := amt "amountNotReported" "Total that should have been reported on the return", rate := infoIntentRate, least := infoIntent }

/-! ## Theorems: late returns and late payment -/

/-- Late return penalty before the minimum, times 100,000. -/
def lateReturnScaled (x s m u : Int) : Int := max 0 (x * min (m * 5000) 25000 - min s x * (min (min m u) 5 * 500))
theorem lateReturn_eval (x s m u f : Int) : lateReturn.run [x, s, m, u, f] =
    if f = 1 then max (halfUp.run [lateReturnScaled x s m u, 100000]) (min 53500 x) else halfUp.run [lateReturnScaled x s m u, 100000] := rfl

/-- **Late return: 5% a month up to 25%, less the late payment penalty of the same months, with a floor after 60 days.**
Law: IRC 6651(a)(1); (c)(1): the addition "shall be reduced by the amount of the addition under paragraph (2) ... for any month ... to which an addition to tax applies under both", but not below the minimum.
Says: before the minimum, the penalty is the nearest cent to unpaid tax times 5% per started month (at most 25%) less 0.5% of the unpaid tax shown on the return for each of the first five months in which both penalties run.
For an income tax return over 60 days late it is at least the smaller of $535 and the unpaid tax. It is never negative and never more than 25% of the unpaid tax or that minimum.
Why: the two penalties overlap only while the late return penalty is still running, which is five months; subtracting all months of late payment gives too little.
Limits: no fraud (15% a month), no reasonable cause. The overlap assumes the normal 0.5% rate, since a levy notice within five months of the due date is not realistic. The statute writes the minimum against the
tax on the return; the unpaid part is used here, as subsection (b)(1) provides for paragraph (1). -/
theorem lateReturn_correct (x s m u f : Int) (hx : 0 ≤ x) (hs : 0 ≤ s) (hm : 0 ≤ m) (hu : 0 ≤ u) :
    ∃ p, Nearest p (lateReturnScaled x s m u) 100000 ∧ 0 ≤ p ∧ 100000 * p ≤ x * 25000 + 50000 ∧ lateReturn.run [x, s, m, u, f] = (if f = 1 then max p (min 53500 x) else p) := by
  refine ⟨_, halfUp_nearest _ _ (by decide), ?_, ?_, lateReturn_eval x s m u f⟩
  · show 0 ≤ (lateReturnScaled x s m u + 100000 / 2) / 100000; unfold lateReturnScaled; omega
  · have h1 := Int.mul_le_mul_of_nonneg_left (show min (m * 5000) 25000 ≤ 25000 by omega) hx
    have h2 : 0 ≤ min s x * (min (min m u) 5 * 500) := Int.mul_nonneg (by omega) (by omega)
    have h3 : lateReturnScaled x s m u ≤ x * 25000 := by unfold lateReturnScaled; omega
    show 100000 * ((lateReturnScaled x s m u + 100000 / 2) / 100000) ≤ _; omega

/-- **The regulation's two examples come out to the cent.**
Law: 26 CFR 301.6651-1(f), examples 1 and 2.
Says: example 1 ($300 unpaid, $100 of it shown on the return, four months late, paid in the fifth month): $58 for the late return and $2.50 for the late payment. Example 2 ($500, eight months): $112.50 and $20.
Why: official worked examples for the overlap.
Limits: the archived text of example 1 prints $50 in its table, but its words say "$58" and $60 less $2 is $58, so the table has a misprint. -/
theorem late_examples : lateReturn.run [30000, 10000, 4, 5, 0] = 5800 ∧ latePayment.run [10000, 5, 0, 0, 0] = 250 ∧ lateReturn.run [50000, 50000, 8, 8, 0] = 11250 ∧ latePayment.run [50000, 8, 0, 0, 0] = 2000 := by
  decide +kernel

/-- **Late filing costs ten times as much as late payment, and both together cost 5% a month at first.**
Law: IRC 6651(a)(1), (a)(2), (c)(1).
Says: when a return and its payment are both m months late (m up to 5), the two penalties add up to 5% of the tax per month, to within one cent of separate rounding. However long it lasts, the two together stay at or below 47.5% of the
tax (plus a cent), unless the $535 minimum applies.
Why: the practical advice that follows is to file on time even without money. 47.5% is not in the statute; it is 22.5% plus 25%. -/
theorem late_both (x m : Int) (hx : 0 ≤ x) (hm : 0 ≤ m) :
    (m ≤ 5 → 100000 * (lateReturn.run [x, x, m, m, 0] + latePayment.run [x, m, 0, 0, 0]) ≤ x * (m * 5000) + 100000 ∧ x * (m * 5000) - 100000 ≤ 100000 * (lateReturn.run [x, x, m, m, 0] + latePayment.run [x, m, 0, 0, 0])) ∧
    100000 * (lateReturn.run [x, x, m, m, 0] + latePayment.run [x, m, 0, 0, 0]) ≤ x * 47500 + 100000 := by
  have e2 : latePayment.run [x, m, 0, 0, 0] = (x * min (m * 500 + 0 * 1000 + 0 * 250) 25000 + 100000 / 2) / 100000 := by
    show (max 0 (x - 0) * min (m * 500 + 0 * 1000 + 0 * 250) 25000 + 100000 / 2) / 100000 = _
    rw [show max 0 (x - 0) = x by omega]
  have e1 : lateReturn.run [x, x, m, m, 0] = (lateReturnScaled x x m m + 100000 / 2) / 100000 := rfl
  have h5 : m = 0 ∨ m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ 5 ≤ m := by omega
  rw [e1, e2]; unfold lateReturnScaled
  rcases h5 with h | h | h | h | h | h
  iterate 5 (subst h; simp only [show min x x = x by omega, Int.min_def, Int.reduceMul, Int.reduceAdd, Int.reduceLE, reduceIte, Int.le_refl]; omega)
  have k := Int.mul_le_mul_of_nonneg_left (show min (m * 500 + 0 * 1000 + 0 * 250) 25000 ≤ 25000 by omega) hx
  rw [show min x x = x by omega, show min (m * 5000) 25000 = 25000 by omega, show min (min m m) 5 = 5 by omega]
  refine ⟨fun h' => ?_, ?_⟩
  · have : m = 5 := by omega
    subst this; simp only [Int.min_def, Int.reduceMul, Int.reduceAdd, Int.reduceLE, reduceIte]; omega
  · omega

/-- **A longer delay never lowers the late return penalty.**
Law: IRC 6651(a)(1), (c)(1).
Says: with everything else fixed, the penalty does not fall as the number of months late grows; crossing the 60-day line never lowers it either.
Why: the subtraction of the other penalty grows with time too, so this is not obvious; it holds because 5% per month always outweighs 0.5%. -/
theorem lateReturn_mono (x s m m' u f : Int) (hx : 0 ≤ x) (h : m ≤ m') :
    lateReturn.run [x, s, m, u, f] ≤ lateReturn.run [x, s, m', u, f] ∧ lateReturn.run [x, s, m, u, 0] ≤ lateReturn.run [x, s, m, u, 1] := by
  have key : lateReturnScaled x s m u ≤ lateReturnScaled x s m' u := by
    unfold lateReturnScaled
    have a : x * min (m' * 5000) 25000 = x * min (m * 5000) 25000 + x * (min (m' * 5000) 25000 - min (m * 5000) 25000) := by rw [← Int.mul_add]; congr 1; omega
    have b : min s x * (min (min m' u) 5 * 500) = min s x * (min (min m u) 5 * 500) + min s x * (min (min m' u) 5 * 500 - min (min m u) 5 * 500) := by rw [← Int.mul_add]; congr 1; omega
    have c : min s x * (min (min m' u) 5 * 500 - min (min m u) 5 * 500) ≤ x * (min (min m' u) 5 * 500 - min (min m u) 5 * 500) := Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
    have d : x * (min (min m' u) 5 * 500 - min (min m u) 5 * 500) ≤ x * (min (m' * 5000) 25000 - min (m * 5000) 25000) := Int.mul_le_mul_of_nonneg_left (by omega) hx
    omega
  have k := halfUp_mono (d := 100000) (by decide) key
  simp only [lateReturn_eval, reduceIte, show ¬ ((0:Int) = 1) by decide]
  constructor
  · split <;> omega
  · omega

/-- **Late payment: 0.5%, 1% or 0.25% per month of the smaller of the tax shown and the correct tax, 25% at most.**
Law: IRC 6651(a)(2), (b)(2), (d)(1), (h); (c)(2): "If the amount required to be shown as tax on a return is less than the amount shown as tax on such return, subsections (a)(2) and (b)(2) shall be applied by substituting such lower amount."
Says: take the smaller of the tax shown and the tax required, less what was paid. The penalty is the nearest cent to that amount times the sum of the monthly rates, capped at 25%; it is never negative, never above the cap, and the cap
is reached after 50 months at the normal rate and not before.
Why: the cap applies to the total over all three rates, not to each. An overstated return does not raise the penalty.
Limits: the unpaid amount is the same in all months. If part was paid earlier, use the rule once for each part. -/
theorem latePayment_correct (shown required paid a b c : Int) (hp : paid ≤ min shown required) (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) :
    let owed := min shown required - paid
    let penalty := latePayment.run [shown - paid, a, b, c, max 0 (shown - required)]
    Nearest penalty (owed * min (a * 500 + b * 1000 + c * 250) 25000) 100000 ∧ 0 ≤ penalty ∧ 100000 * penalty ≤ owed * 25000 + 50000 ∧ (min (a * 500) 25000 = 25000 ↔ 50 ≤ a) := by
  intro owed penalty
  have e : penalty = halfUp.run [owed * min (a * 500 + b * 1000 + c * 250) 25000, 100000] := by
    show halfUp.run [max 0 (shown - paid - max 0 (shown - required)) * min (a * 500 + b * 1000 + c * 250) 25000, 100000] = _
    rw [show max 0 (shown - paid - max 0 (shown - required)) = owed by simp only [owed]; omega]
  have hx : 0 ≤ owed := by simp only [owed]; omega
  have h1 := Int.mul_le_mul_of_nonneg_left (show min (a * 500 + b * 1000 + c * 250) 25000 ≤ 25000 by omega) hx
  have h0 : 0 ≤ owed * min (a * 500 + b * 1000 + c * 250) 25000 := Int.mul_nonneg hx (by omega)
  rw [e]; refine ⟨halfUp_nearest _ _ (by decide), ?_, ?_, by omega⟩ <;>
    generalize owed * min (a * 500 + b * 1000 + c * 250) 25000 = y at *
  · show 0 ≤ (y + 100000 / 2) / 100000; omega
  · show 100000 * ((y + 100000 / 2) / 100000) ≤ _; omega

/-- **A return that shows too much tax: the penalty runs on the correct tax.**
Law: IRC 6651(c)(2).
Says: a return shows $10,000, nothing is paid for one month, and only $8,000 was required. The penalty is $40, and $50 if the return was right.
Why: this rule once gave $50 in both cases; a check of its theorem against the law found it. -/
theorem latePayment_overstated : latePayment.run [1000000, 1, 0, 0, 200000] = 4000 ∧ latePayment.run [1000000, 1, 0, 0, 0] = 5000 := by decide +kernel

/-! ## Theorems: estimated tax -/

/-- Last year's tax counts only if that year is usable and showed a tax. -/
def corpLesser (cur prior usable : Int) : Int := if usable = 1 ∧ 0 < prior then min cur prior else cur
def quarter (x : Int) : Int := (x * 25000 + 50000) / 100000
theorem corpInstallment_eval (c p u i n : Int) : corpInstallment.run [c, p, u, i, n] =
    if 50000 ≤ c then
      let a := quarter (corpLesser c p u); let b := quarter (if 100000000 ≤ i then c else corpLesser c p u)
      if n = 1 then a else if n = 2 then b + (b - a) else b
    else 0 := by
  have h : (if u = 1 then (if p ≤ 0 then c else min c p) else c) = corpLesser c p u := by
    unfold corpLesser; by_cases hu : u = 1 <;> by_cases hp : 0 < p <;> simp only [hu, hp, reduceIte, and_self, and_true, and_false] <;> omega
  show (let l := if u = 1 then (if p ≤ 0 then c else min c p) else c
    let y := if 100000000 ≤ i then c else l
    let a := (l * 25000 + 100000 / 2) / 100000; let b := (y * 25000 + 100000 / 2) / 100000
    if 50000 ≤ c then (if n = 1 then a else if n = 2 then b + (b - a) else b) else 0) = _
  simp only [h]; rfl

/-- The required annual payment: this year's tax for a large corporation, else the smaller of the two years. -/
def corpAnnual (c p u i : Int) : Int := if 100000000 ≤ i then c else corpLesser c p u
def corpTotal (c p u i : Int) : Int := corpInstallment.run [c, p, u, i, 1] + corpInstallment.run [c, p, u, i, 2] + corpInstallment.run [c, p, u, i, 3] + corpInstallment.run [c, p, u, i, 4]
/-- **Corporate estimated tax: the four installments add up to the required annual payment, also when the first is lowered.**
Law: IRC 6655(d)(1), (d)(2)(B): the reduction of the first installment "shall be recaptured by increasing the amount of the next required installment".
Says: for tax of $500 or more, the four installments together are the required annual payment to within two cents of quarter rounding. That payment is this year's tax for a large corporation, and the smaller of this year's
and last year's tax for others. For a large corporation the first two installments together are always two quarters of this year's tax.
Why: the catch-up in June is what large corporations miss. A rule that only lowers the first installment would leave a penalty from June on.
Limits: the annualized and seasonal methods (6655(e)) can lower installments and are not covered; the grouping of related corporations for the $1,000,000 test is for the caller. -/
theorem corpInstallment_sum (c p u i : Int) (h : 50000 ≤ c) :
    corpAnnual c p u i - 2 ≤ corpTotal c p u i ∧ corpTotal c p u i ≤ corpAnnual c p u i + 2 ∧
    (100000000 ≤ i → corpInstallment.run [c, p, u, i, 1] + corpInstallment.run [c, p, u, i, 2] = 2 * quarter c) := by
  unfold corpTotal corpAnnual
  simp only [corpInstallment_eval, h, reduceIte, show ¬ ((2:Int) = 1) by decide, show ¬ ((3:Int) = 1) by decide, show ¬ ((3:Int) = 2) by decide, show ¬ ((4:Int) = 1) by decide, show ¬ ((4:Int) = 2) by decide]
  generalize corpLesser c p u = l
  unfold quarter
  split <;> omega

/-- **Corporate estimated tax edges: $500, and a year without tax gives no shelter.**
Law: IRC 6655(f); (d)(1)(B), last sentence: last year counts only if its return showed "a liability for tax".
Says: tax of $499.99 needs no installment; at $500 the first is $125. A corporation with $100,000 of tax now and zero last year must pay $25,000 each time, not zero.
Why: the last case is the trap in the first profitable year of a start-up. For individuals the law is the opposite; see `owner_zero_prior`.
Limits: the ordinary method. A corporation whose income comes late in the year may pay less at first under the annualized income method of 6655(e), even nothing in April; that it does not use this method is a condition of the rule. -/
theorem corpInstallment_edges : corpInstallment.run [49999, 0, 1, 0, 1] = 0 ∧ corpInstallment.run [50000, 0, 1, 0, 1] = 12500 ∧ corpInstallment.run [10000000, 0, 1, 0, 1] = 2500000 ∧
    corpInstallment.run [10000000, 1, 1, 0, 1] = 0 := by decide +kernel

def ownerPriorShare (agi st : Int) : Int := if agi ≤ (if st = 3 then 7500000 else 15000000) then 100000 else 110000
theorem ownerAnnual_eval (c p a w st u z : Int) : ownerAnnual.run [c, p, a, w, st, u, z] = if z = 1 then 0 else
    if 100000 ≤ c - w then (if u = 1 then min (halfUp.run [c * 90000, 100000]) (halfUp.run [p * ownerPriorShare a st, 100000]) else halfUp.run [c * 90000, 100000]) else 0 := rfl

/-- **Owner's safe amount: 90% of this year or 100% (110%) of last year, whichever is less.**
Law: IRC 6654(d)(1)(B), (C), (e)(1).
Says: if tax less withholding is $1,000 or more and last year is usable, the amount is the smaller of the two, each to the nearest cent; it is never more than 90% of this year's tax (plus half a cent), and paying either amount is enough.
Below $1,000 nothing is required. This is for a person who owed some tax for last year; `owner_zero_prior` has the other case.
Why: the last-year figure is known on January 1, so an owner with rising income can be safe without forecasting. The 110% step is a cliff at $150,000 ($75,000 separate) of last year's income, not of this year's.
Limits: farmers and fishermen (66 2/3 percent, one installment) and the annualized method are not covered. -/
theorem ownerAnnual_correct (c p a w st : Int) (hc : 0 ≤ c) :
    (100000 ≤ c - w → ∃ x y, Nearest x (c * 90000) 100000 ∧ Nearest y (p * ownerPriorShare a st) 100000 ∧ ownerAnnual.run [c, p, a, w, st, 1, 0] = min x y ∧ ownerAnnual.run [c, p, a, w, st, 0, 0] = x) ∧
    (c - w < 100000 → ∀ u z, ownerAnnual.run [c, p, a, w, st, u, z] = 0) ∧ (∀ u z, 100000 * ownerAnnual.run [c, p, a, w, st, u, z] ≤ c * 90000 + 50000) := by
  refine ⟨fun h => ⟨_, _, halfUp_nearest _ _ (by decide), halfUp_nearest _ _ (by decide), ?_, ?_⟩, fun h u z => ?_, fun u z => ?_⟩
  · rw [ownerAnnual_eval, ite_eq_right (by decide), ite_eq_left h]; rfl
  · rw [ownerAnnual_eval, ite_eq_right (by decide), ite_eq_left h]; rfl
  · rw [ownerAnnual_eval]; split
    · rfl
    · exact ite_eq_right (by omega)
  · rw [ownerAnnual_eval, show halfUp.run [c * 90000, 100000] = (c * 90000 + 100000 / 2) / 100000 from rfl]
    generalize halfUp.run [p * ownerPriorShare a st, 100000] = y
    split <;> (try split) <;> (try split) <;> omega

/-- **An individual who owed nothing last year needs no estimated tax this year.**
Law: IRC 6654(e)(2): no addition if "the preceding taxable year was a taxable year of 12 months", "the individual did not have any liability for tax for the preceding taxable year" and was "a citizen or resident of the United States throughout" it.
Says: with that answer the required amount is zero, whatever this year brings and whether or not a return was filed. It is also zero if last year's return, for a full year, shows no tax.
Why: the same facts give a corporation full installments (`corpInstallment_edges`). A business that changes form changes sides here. -/
theorem owner_zero_prior (c a w st : Int) (hc : 0 ≤ c) : (∀ p u, ownerAnnual.run [c, p, a, w, st, u, 1] = 0) ∧ ownerAnnual.run [c, 0, a, w, st, 1, 0] = 0 := by
  refine ⟨fun p u => by rw [ownerAnnual_eval]; rfl, ?_⟩
  rw [ownerAnnual_eval, Int.zero_mul, show halfUp.run [c * 90000, 100000] = (c * 90000 + 100000 / 2) / 100000 from rfl, show halfUp.run [0, 100000] = 0 from rfl]
  simp only [reduceIte]; split <;> (try split) <;> omega

/-- **No return filed last year because nothing was owed: no estimated tax.**
Law: IRC 6654(e)(2).
Says: $5,000 of tax this year needs $4,500 in advance if last year's return is missing, and nothing if there was no tax for last year.
Why: this rule once asked only about the return and gave $4,500 in both cases. -/
theorem owner_not_filed : ownerAnnual.run [500000, 0, 0, 0, 0, 0, 1] = 0 ∧ ownerAnnual.run [500000, 0, 0, 0, 0, 0, 0] = 450000 := by decide +kernel

/-- **One dollar of last year's income can raise the safe amount by a tenth.**
Law: IRC 6654(d)(1)(C)(i): income that "exceeds $150,000".
Says: with $50,000 of tax last year and $100,000 this year, the safe amount is $50,000 at an income of exactly $150,000 and $55,000 one cent above; the quarterly installments are $12,500 and $13,750.
Why: shows the cliff and that the limit itself is still on the good side. -/
theorem owner_cliff : ownerAnnual.run [10000000, 5000000, 15000000, 0, 1, 1, 0] = 5000000 ∧ ownerAnnual.run [10000000, 5000000, 15000001, 0, 1, 1, 0] = 5500000 ∧
    ownerInstallment.run [10000000, 5000000, 15000000, 0, 1, 1, 0] = 1250000 ∧ ownerInstallment.run [10000000, 5000000, 15000001, 0, 1, 1, 0] = 1375000 := by decide +kernel

/-! ## Theorems: interest -/

/-- **All 25 published interest rates follow from one federal short-term rate per quarter.**
Law: IRC 6621(a)(1), (a)(2), (c)(1); Rev. Ruls. 2025-22, 2026-5, 2026-10, 2026-15 and 2026-25; the IRS table of quarterly rates.
Says: the rule takes only the published underpayment rate of each quarter and the statute's points. It returns 7, 6, 7, 7 and 8% for unpaid tax; 9, 8, 9, 9 and 10% for large corporations; the first series again for refunds to persons;
6, 5, 6, 6 and 7% for refunds to corporations; and 4.5, 3.5, 4.5, 4.5 and 5.5% above $10,000.
Why: the last four series are printed in the rulings and were not used as inputs, so their agreement checks the rulings against the statute. -/
theorem irsRate_published : ([0, 1, 2, 3, 4].map fun k => [0, 1, 2, 3, 4].map fun q => irsRate.run [q, k]) =
    [[7000, 6000, 7000, 7000, 8000], [9000, 8000, 9000, 9000, 10000], [7000, 6000, 7000, 7000, 8000], [6000, 5000, 6000, 6000, 7000], [4500, 3500, 4500, 4500, 5500]] := by decide +kernel

/-- Days from January 1, 2027 that count at the rate of the first quarter, and days from April 1 that count at all, for each kind of payer. -/
def winterDays (k d : Int) : Int := if k = 2 then min d 74 else d
def springDays (k d : Int) : Int := min d (if k = 2 then 0 else if k = 3 then 45 else 15)
/-- **Addition for a short installment: simple interest by days, each quarter at its own rate, up to the last day the law counts, rounded once.**
Law: IRC 6654(a), (b)(2)(A), 6655(a), (b)(2)(A): "the 15th day of the 4th month following the close of the taxable year"; 6655(g)(4)(E) "3rd month" for S corporations; 6655(g)(3) "5th month" for exempt organizations and private foundations; 6621(b)(2)(B): under
section 6654 the rate of the third month "shall also apply during the first 15 days of the 4th month"; 6622(b): daily compounding "shall not apply" here.
Says: the addition is the nearest cent to the shortfall times the sum over quarters of days times rate, divided by 365. Of the days from January 1, 2027, an S corporation (2) counts 74, to March 15. Of the days from April 1, a person or a C corporation counts 15,
an exempt organization (3) 45, an S corporation none. These April days bear the first-quarter rate of 8% for persons and the rate of the second quarter for all others. The addition is never negative, grows with every number of days, and is zero without days.
Why: rounding each quarter separately, or applying one rate to the whole period, gives a different amount; the 2026 rate changes three times. The extension of the March rate to April 15 is written for section 6654 only.
Limits: installments for calendar year 2026. The rate for April to June 2027 was not published when this was written, so it is an input. Payments are applied to the oldest installment first; the caller does that. -/
theorem estAddition_correct (x k a b c d e r a' b' c' d' e' : Int) (hx : 0 ≤ x) (hr : 0 ≤ r) (h : 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ 0 ≤ d ∧ 0 ≤ e) (h' : a ≤ a' ∧ b ≤ b' ∧ c ≤ c' ∧ d ≤ d' ∧ e ≤ e') :
    Nearest (estAddition.run [x, k, a, b, c, d, e, r]) (x * (a * 6000 + b * 7000 + c * 7000 + winterDays k d * 8000 + springDays k e * (if k = 0 then 8000 else r))) 36500000 ∧ 0 ≤ estAddition.run [x, k, a, b, c, d, e, r] ∧
    estAddition.run [x, k, a, b, c, d, e, r] ≤ estAddition.run [x, k, a', b', c', d', e', r] ∧ estAddition.run [x, k, 0, 0, 0, 0, 0, r] = 0 := by
  have ev : ∀ a b c d e, estAddition.run [x, k, a, b, c, d, e, r] = halfUp.run [x * (a * 6000 + b * 7000 + c * 7000 + winterDays k d * 8000 + springDays k e * (if k = 0 then 8000 else r)), 36500000] := fun _ _ _ _ _ => rfl
  have r0 : 0 ≤ (if k = 0 then 8000 else r) := by omega
  have w0 : ∀ d, 0 ≤ d → 0 ≤ winterDays k d := fun d h => by unfold winterDays; omega
  have s0 : ∀ d, 0 ≤ d → 0 ≤ springDays k d := fun d h => by unfold springDays; omega
  have w1 : winterDays k d ≤ winterDays k d' := by unfold winterDays; omega
  have s1 := Int.mul_le_mul_of_nonneg_right (show springDays k e ≤ springDays k e' by unfold springDays; omega) r0
  have s2 := Int.mul_nonneg (s0 e h.2.2.2.2) r0
  have w2 := w0 d h.2.2.2.1
  rw [ev, ev, ev]
  have h0 : 0 ≤ x * (a * 6000 + b * 7000 + c * 7000 + winterDays k d * 8000 + springDays k e * (if k = 0 then 8000 else r)) := Int.mul_nonneg hx (by omega)
  refine ⟨halfUp_nearest _ _ (by decide), ?_, halfUp_mono (by decide) (Int.mul_le_mul_of_nonneg_left (by omega) hx), ?_⟩
  · generalize x * (a * 6000 + b * 7000 + c * 7000 + winterDays k d * 8000 + springDays k e * (if k = 0 then 8000 else r)) = y at *
    show 0 ≤ (y + 36500000 / 2) / 36500000; omega
  · rw [show winterDays k 0 = 0 by unfold winterDays; omega, show springDays k 0 = 0 by unfold springDays; omega, Int.zero_mul]
    simp only [Int.zero_mul, Int.add_zero, Int.mul_zero]; rfl

/-- **Skipping all of 2026's first installment costs about 7%, and the last day depends on who owes it.**
Law: as above; April 15, 2026 to April 15, 2027 is 365 days (76 + 92 + 92 + 90 + 15).
Says: $10,000 due April 15, 2026 and not paid by May 15, 2027 costs a person $707.95, whatever the rate from April 2027 is. If that rate were 7%, it would cost a C corporation $703.84, an S corporation $640.00 and an exempt organization $761.37.
Why: a concrete figure for the price of not paying estimated tax, to compare with a loan, and one case for each last day. The 7% is an assumption of this example, not a published rate. -/
theorem estAddition_year : (76 + 92 + 92 + 90 + 15 : Int) = 365 ∧ (∀ r, estAddition.run [1000000, 0, 76, 92, 92, 90, 45, r] = 70795) ∧
    estAddition.run [1000000, 1, 76, 92, 92, 90, 45, 7000] = 70384 ∧ estAddition.run [1000000, 2, 76, 92, 92, 90, 45, 7000] = 64000 ∧ estAddition.run [1000000, 3, 76, 92, 92, 90, 45, 7000] = 76137 :=
  ⟨by decide, fun _ => rfl, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- **Simple interest never overstates compound interest.**
Law: IRC 6622(a): interest on unpaid tax is "compounded daily".
Says: for a daily rate of r/D, growth over n days with daily compounding, ((D + r)/D)^n, is at least 1 + n x r/D. Written without fractions.
Why: this is why the kernel offers no rule for interest on unpaid tax: a simple-interest figure would always be too low or equal, never too high, and must not be shown as the amount due.
Limits: exact arithmetic; the official daily rounding is not archived. -/
theorem compound_ge_simple (D r : Int) (hD : 0 ≤ D) (hr : 0 ≤ r) (n : Nat) : (D + n * r) * D ^ n ≤ (D + r) ^ n * D := by
  induction n with
  | zero => simp
  | succ n ih =>
    have p : 0 ≤ D ^ n := Int.pow_nonneg hD
    have h1 := Int.mul_le_mul_of_nonneg_right ih (show 0 ≤ D + r by omega)
    have h2 : 0 ≤ (n : Int) * r * r * D ^ n := Int.mul_nonneg (Int.mul_nonneg (Int.mul_nonneg (by omega) hr) hr) p
    have e1 : (D + r) ^ (n + 1) * D = (D + r) ^ n * D * (D + r) := by rw [Int.pow_succ]; ac_rfl
    have e2 : (D + n * r) * D ^ n * (D + r) = (D + ((n + 1 : Nat) : Int) * r) * D ^ (n + 1) + n * r * r * D ^ n := by
      rw [Int.pow_succ, Int.natCast_succ]
      simp only [Int.add_mul, Int.mul_add, Int.one_mul]
      have a1 : D * D ^ n * D = D * (D ^ n * D) := by ac_rfl
      have a2 : (n : Int) * r * D ^ n * D = n * r * (D ^ n * D) := by ac_rfl
      have a3 : D * D ^ n * r = r * (D ^ n * D) := by ac_rfl
      have a4 : (n : Int) * r * D ^ n * r = n * r * r * D ^ n := by ac_rfl
      rw [a1, a2, a3, a4]; omega
    rw [e1]; rw [e2] at h1; omega

/-- **One year at 7% compounded daily is 7.25%, not 7%.**
Law: IRC 6622(a).
Says: (1 + 0.07/365)^365 lies between 1.0725 and 1.0726.
Why: puts a number on the gap: about $25 a year on $10,000 of unpaid tax. -/
theorem year_at_seven : 10725 * (36500000 : Nat) ^ 365 < 10000 * (36500000 + 7000) ^ 365 ∧ 10000 * (36500000 + 7000) ^ 365 < 10726 * (36500000 : Nat) ^ 365 := by decide +kernel

/-! ## Theorems: late pass-through returns and information returns -/

/-- **Late partnership or S corporation return: $260 per owner and month, twelve months at most, tax or no tax.**
Law: IRC 6698, 6699; Rev. Proc. 2025-32, secs. 4.55 and 4.56.
Says: the penalty is exactly 260 dollars x owners x months, the same for both kinds of business, and stays at $3,120 per owner from month 12 on.
Why: owners expect no penalty when the business itself owes no tax. A two-member company one day late owes $520.
Limits: nothing is owed if the business shows reasonable cause for the delay (6698(a), 6699(a)); that it did not is a condition of the rule. -/
theorem passThrough_correct (n m k : Int) : passThroughLate.run [n, m, k] = n * min m 12 * 26000 ∧ (12 ≤ m → passThroughLate.run [n, m, k] = n * 312000) ∧ passThroughLate.run [2, 1, 0] = 52000 := by
  have e : passThroughLate.run [n, m, k] = n * min m 12 * (if k = 0 then 26000 else 26000) := rfl
  rw [e]; refine ⟨by split <;> rfl, fun h => ?_, by decide +kernel⟩
  rw [show min m 12 = 12 by omega]; split <;> omega

/-- **Information returns: three prices, three caps, and one cap over everything.**
Law: IRC 6721(a)(1), (b), (d); Rev. Proc. 2025-32, sec. 4.57.
Says: the total never exceeds $4,191,500 ($1,397,000 for a small business), never exceeds $340 per return, never falls when there are more bad returns, and is never higher for a small business. Below the caps it is exactly
$340, $130 and $60 per return.
Why: the overall cap in (a)(1) covers "all such failures during any calendar year", so it also limits returns corrected in time.
Limits: before the exception for a few small errors, see `infoReturns_correct`. Covers returns to the government; run it again for the copies to payees (6722). The ruling prints "August 1, 2026" for returns due in 2027, which looks like a slip for 2027. -/
theorem infoCounted_correct (a b c a' b' c' s : Int) (h : 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c) (h' : a ≤ a' ∧ b ≤ b' ∧ c ≤ c') :
    infoCounted.run [a, b, c, s] ≤ (if s = 1 then 139700000 else 419150000) ∧ infoCounted.run [a, b, c, s] ≤ 34000 * (a + b + c) ∧ infoCounted.run [a, b, c, s] ≤ infoCounted.run [a', b', c', s] ∧
    infoCounted.run [a, b, c, 1] ≤ infoCounted.run [a, b, c, 0] ∧ (a ≤ 1000 → b ≤ 5000 → c ≤ 4000 → infoCounted.run [a, b, c, 1] = 34000 * a + 13000 * b + 6000 * c) := by
  have e : ∀ a b c s, infoCounted.run [a, b, c, s] = min (if s = 1 then 139700000 else 419150000) (a * 34000 + min (if s = 1 then 69850000 else 209550000) (b * 13000) + min (if s = 1 then 24450000 else 69850000) (c * 6000)) := fun _ _ _ _ => rfl
  simp only [e, reduceIte, show ¬ ((0:Int) = 1) by decide]; omega

/-- Two capped sums: of all ways to forgive x and y items, one of the two extreme orders is best. (p1, q1) forgives as many of the first kind as possible, (p2, q2) as many of the second. -/
theorem two_orders (A E b c x y p1 q1 p2 q2 : Int) (h1 : x ≤ p1) (h2 : y ≤ q2) (h3 : x + y ≤ p1 + q1) (h4 : p1 + q1 = p2 + q2) (h5 : p2 ≤ p1) :
    min (min A ((b - p1) * 13000) + min E ((c - q1) * 6000)) (min A ((b - p2) * 13000) + min E ((c - q2) * 6000)) ≤ min A ((b - x) * 13000) + min E ((c - y) * 6000) := by
  have step : ∃ x' y', p2 ≤ x' ∧ x' ≤ p1 ∧ x' + y' = p1 + q1 ∧ x ≤ x' ∧ y ≤ y' := ⟨max x p2, p1 + q1 - max x p2, by omega, by omega, by omega, by omega, by omega⟩
  obtain ⟨x', y', g1, g2, g3, g4, g5⟩ := step
  have mono : min A ((b - x') * 13000) + min E ((c - y') * 6000) ≤ min A ((b - x) * 13000) + min E ((c - y) * 6000) := by omega
  refine Int.le_trans ?_ mono
  by_cases hA : A ≤ (b - x') * 13000
  · refine Int.le_trans (Int.min_le_right _ _) ?_
    rw [Int.min_eq_left hA]; omega
  · refine Int.le_trans (Int.min_le_left _ _) ?_
    rw [Int.min_eq_right (a := A) (b := (b - x') * 13000) (by omega)]; omega

/-- How many corrected returns are free, IRC 6721(c)(2). -/
def infoAllowance (total : Int) : Int := max 10 (total * 500 / 100000)

/-- **Small errors: up to ten returns, or half a percent, are free, and the rule picks the ones that save the most.**
Law: IRC 6721(c)(1), (2), 6722(c)(1), (2); 26 CFR 301.6721-1(d)(2): if there are more than the allowed number, the exception "applies to those returns that will afford the filer the greatest reduction in penalty."
Says: let x of the returns fixed by August 1 and y of those fixed within 30 days be free, each at most the number that was on time and only had wrong content, and together at most the greater of 10 and half a percent of all returns. The
rule's amount is the penalty for some such choice, and no such choice gives less.
Why: this is the regulation's own wording. Because each price group has a cap, taking the $130 returns first is not always best; the rule compares both orders and the proof shows that nothing in between is better.
Limits: returns that stay wrong after August 1 are never free. -/
theorem infoReturns_correct (a b c s e f n : Int) (h : 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c) (he : 0 ≤ e ∧ 0 ≤ f) :
    (∃ x y, 0 ≤ x ∧ x ≤ min e b ∧ 0 ≤ y ∧ y ≤ min f c ∧ x + y ≤ infoAllowance n ∧ infoReturns.run [a, b, c, s, e, f, n] = infoCounted.run [a, b - x, c - y, s]) ∧
    (∀ x y, 0 ≤ x → x ≤ min e b → 0 ≤ y → y ≤ min f c → x + y ≤ infoAllowance n → infoReturns.run [a, b, c, s, e, f, n] ≤ infoCounted.run [a, b - x, c - y, s]) := by
  have hn : 10 ≤ infoAllowance n := by unfold infoAllowance; omega
  have r : infoReturns.run [a, b, c, s, e, f, n] = min
      (infoCounted.run [a, max 0 (b - min (min e b) (infoAllowance n)), max 0 (c - min (min f c) (max 0 (infoAllowance n - min (min e b) (infoAllowance n)))), s])
      (infoCounted.run [a, max 0 (b - min (min e b) (max 0 (infoAllowance n - min (min f c) (infoAllowance n)))), max 0 (c - min (min f c) (infoAllowance n)), s]) := rfl
  generalize infoAllowance n = k at *
  have h1 : 0 ≤ min e b ∧ min e b ≤ b := by omega
  have h2 : 0 ≤ min f c ∧ min f c ≤ c := by omega
  generalize min e b = p at *
  generalize min f c = q at *
  rw [show max 0 (b - min p k) = b - min p k by omega, show max 0 (c - min q (max 0 (k - min p k))) = c - min q (max 0 (k - min p k)) by omega,
    show max 0 (b - min p (max 0 (k - min q k))) = b - min p (max 0 (k - min q k)) by omega, show max 0 (c - min q k) = c - min q k by omega] at r
  constructor
  · rcases Int.le_total (infoCounted.run [a, b - min p k, c - min q (max 0 (k - min p k)), s]) (infoCounted.run [a, b - min p (max 0 (k - min q k)), c - min q k, s]) with g | g
    · exact ⟨min p k, min q (max 0 (k - min p k)), by omega, by omega, by omega, by omega, by omega, by rw [r]; exact Int.min_eq_left g⟩
    · exact ⟨min p (max 0 (k - min q k)), min q k, by omega, by omega, by omega, by omega, by omega, by rw [r]; exact Int.min_eq_right g⟩
  · intro x y hx hx' hy hy' hxy
    have ev : ∀ b c, infoCounted.run [a, b, c, s] = min (if s = 1 then 139700000 else 419150000) (a * 34000 + min (if s = 1 then 69850000 else 209550000) (b * 13000) + min (if s = 1 then 24450000 else 69850000) (c * 6000)) := fun _ _ => rfl
    rw [r, ev, ev, ev]
    generalize (if s = 1 then (69850000 : Int) else 209550000) = A
    generalize (if s = 1 then (24450000 : Int) else 69850000) = E
    generalize (if s = 1 then (139700000 : Int) else 419150000) = T
    have key := two_orders A E b c x y (min p k) (min q (max 0 (k - min p k))) (min p (max 0 (k - min q k))) (min q k) (by omega) (by omega) (by omega) (by omega) (by omega)
    simp only [Int.add_assoc]
    generalize min A ((b - min p k) * 13000) + min E ((c - min q (max 0 (k - min p k))) * 6000) = u1 at *
    generalize min A ((b - min p (max 0 (k - min q k))) * 13000) + min E ((c - min q k) * 6000) = u2 at *
    generalize min A ((b - x) * 13000) + min E ((c - y) * 6000) = u3 at *
    clear ev r h1 h2 hx hx' hy hy' hxy hn
    omega

/-- **Eleven small errors: ten are free.**
Law: IRC 6721(c).
Says: one return filed on time and corrected in July costs nothing. Of eleven such returns one costs $130. A business with 10,000 returns that corrects 70 in July pays for 20 of them (50 are half a percent), $2,600. A late return is never free.
Why: this rule once charged $130 for the first case. The third case has the facts of Example 1 of 26 CFR 301.6721-1(d)(3), at the amount for 2027. -/
theorem infoReturns_small_errors : infoReturns.run [0, 1, 0, 1, 1, 0, 1] = 0 ∧ infoReturns.run [0, 11, 0, 1, 11, 0, 100] = 13000 ∧
    infoReturns.run [0, 70, 0, 0, 70, 0, 10000] = 260000 ∧ infoReturns.run [0, 1, 0, 1, 0, 0, 1] = 13000 := by decide +kernel

/-- **Counterexample: correcting a return sooner can raise the total penalty.**
Law: IRC 6721(b)(1)(B), (b)(2)(B): each correction period has its own cap.
Says: 17,000 returns all corrected by August 1 cost $2,095,500, the cap. If one of them had been corrected within 30 days, the total would be $2,095,560.
Why: "earlier is never worse" is false once a cap is reached, because the early return moves to a period whose cap still has room. The effect is $60 per return and matters only to very large filers. -/
theorem infoReturns_sooner_costs_more : infoReturns.run [0, 17000, 0, 0, 0, 0, 17000] = 209550000 ∧ infoReturns.run [0, 16999, 1, 0, 0, 0, 17000] = 209556000 := by decide +kernel

/-- **Ignoring a return on purpose: 10% of the amount, at least $690.**
Law: IRC 6721(e)(2)(A), 6722(e)(2)(A); Rev. Proc. 2025-32, sec. 4.57(3).
Says: the penalty is the larger of $690 and the nearest cent to 10% of the unreported amount; it is $690 up to an amount of $6,900.
Why: for a contractor paid $50,000 without a Form 1099 this is $5,000, against $340 for a mere oversight.
Limits: returns required to be filed in 2027, and only kinds of return for which the law takes 10%. Broker, partnership interest and donated property returns have 5%, cash reports a floor of $25,000, and mortgage interest returns no percentage at all
(6721(e)(2)(A) to (C)). Both are conditions of the rule. -/
theorem infoIntentional_correct (x : Int) : (∃ t, Nearest t (x * 10000) 100000 ∧ infoIntentional.rule.run [x] = max 69000 t) ∧ (x ≤ 690000 → infoIntentional.rule.run [x] = 69000) ∧ infoIntentional.rule.run [5000000] = 500000 := by
  obtain ⟨t, h1, h2, _⟩ := AtLeast.correct infoIntentional x
  exact ⟨⟨t, h1, h2⟩, fun h => by show max 69000 ((x * 10000 + 100000 / 2) / 100000) = 69000; omega, by decide +kernel⟩

def penaltyRules : List Rule :=
  [lateReturn, latePayment, corpInstallment, ownerAnnual, ownerInstallment, irsRate, estAddition, passThroughLate, infoCounted, infoReturns, infoIntentional.rule]
def penaltyParams : List Param :=
  [ftfRate, ftfMax, ftfLeast, ftpRate, ftpMax, ftpLevy, ftpPlan, estQuarter, estCorpLeast, estLarge, estCurrent, estPrior, estPriorHigh, estAgi, estAgiMfs, estLeast,
   irsQ1, irsQ2, irsQ3, irsQ4, irsQ5, estLastDay, addUnder, addLarge, addCorp, addCorpBig, daysInYear, partnerLate, sCorpLate, passLateMonths,
   infoFull, infoFast, infoAug, capFull, capFast, capAug, capFullSmall, capFastSmall, capAugSmall, infoFew, infoFewShare, infoIntent, infoIntentRate]

example : penaltyRules.all (·.safe) = true := by decide +kernel

end TaxKernel.Federal
