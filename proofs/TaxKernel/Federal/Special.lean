import TaxKernel.Federal.Penalties
/-!
# Federal taxes, penalties and credits that only special cases meet, 2026

Law: IRC 6662, 6663, 6657, 6672, 6676 (penalties); 4971, 4972, 4975, 4979, 4980 (retirement plans); 280G, 4999 (golden parachutes); 4911, 4912, 4940 to 4945, 4955, 4958, 4960, 4966 to 4968 (exempt organizations);
4985, 5891, 4980B, 4980D, 5000 (stock of expatriated companies, structured settlements, health plans); 3405 (pension withholding); 3201, 3221, 3241 (railroads); 3121(a)(7), 3306(c)(2) as stated in IRS Pub. 15
(household workers); 831(b), 6225, 7519, 884, 887, 4981, 4982, 4671, 5000C (businesses of special kinds); 19 CFR 24.23 (customs processing fees); 41, 45E, 45F, 45P, 45R, 45S (credits); 170(b)(1)(I).

Facts that need judgement (was it fraud, who was responsible, does a treaty apply, is an entry formal) are inputs. A rule answers only: given that fact, how much?

What is left out, and why: customs duties themselves (the tariff schedule is a set of tables by product and origin that is not archived); the railroad base for years after 2026; periodic pension payments, which use the wage
tables in `Withholding.lean`; the overall limit on business credits (IRC 38(c)); the indexed pay limits of 45E and 45S. `research/notes-federal-special.md` has the details.
-/
namespace TaxKernel.Federal
open TaxKernel

/-- A constant quoted from a section of the Internal Revenue Code. -/
def ircP (name : String) (val : Int) (unit shown sec cite quote : String) : Param := ⟨name, val, unit, shown, "IRC " ++ cite, usc sec, quote⟩
def pct (name : String) (val : Int) (shown sec cite quote : String) : Param := ircP name val "rate" shown sec cite quote
def usd (name : String) (val : Int) (shown sec cite quote : String) : Param := ircP name val "cents" shown sec cite quote
/-- Number of years or parts of years. -/
def startedYears : Input := ⟨"years", "count", 0, 100, "Years or parts of years in the taxable period"⟩

/-! ## Penalties -/

def trustFund : Rule :=
  { fn := "TrustFundRecoveryPenalty", title := "Personal penalty for payroll tax not paid over", jur := "federal", cat := "penalty", records := ["fed-trust-fund-recovery-penalty"], cite := "IRC 6672(a)"
    doc := "what an owner, officer or bookkeeper owes personally when the business withheld payroll taxes and did not pay them over: the whole of the withheld income tax and the employees' share of Social Security and Medicare that is still unpaid. The employer's own share is not included."
    inputs := [amt "withheldIncomeTax" "Income tax withheld from employees", amt "employeeShare" "Employees' share of Social Security and Medicare taxes", amt "paidOver" "Part of these two amounts already paid to the IRS",
      bizYesNo "responsible" "Was the person required to pay the taxes over, and was the failure willful?"]
    body := .ifEq (v 3) 1 (.max 0 (v 0 + v 1 - v 2)) 0 }

def accRate := pct "accuracyPenaltyRate" 20000 "20 percent" "6662" "6662(a)" "an amount equal to 20 percent of the portion of the underpayment to which this section applies."
def accGross := pct "accuracyPenaltyRateGrossValuation" 40000 "40 percent" "6662" "6662(h)(1)" "one or more gross valuation misstatements, subsection (a) shall be applied with respect to such portion by substituting “40 percent” for “20 percent”."
def accSubstance := pct "accuracyPenaltyRateNoSubstance" 40000 "40 percent" "6662" "6662(i)(1)" "one or more nondisclosed noneconomic substance transactions, subsection (a) shall be applied with respect to such portion by substituting “40 percent” for “20 percent”."
def accForeign := pct "accuracyPenaltyRateForeignAsset" 40000 "40 percent" "6662" "6662(j)(3)" "any undisclosed foreign financial asset understatement, subsection (a) shall be applied with respect to such portion by substituting “40 percent” for “20 percent”."
def accCharity := pct "accuracyPenaltyRateNonItemizerGift" 50000 "50 percent" "6662" "6662(l)" "the deduction provided in section 170(p), subsection (a) shall be applied with respect to such portion by substituting “50 percent” for “20 percent”."
def fraudRate := pct "fraudPenaltyRate" 75000 "75 percent" "6663" "6663(a)" "an amount equal to 75 percent of the portion of the underpayment which is attributable to fraud."
def accuracy : Rated :=
  { fn := "AccuracyOrFraudPenalty", title := "Penalty for paying too little tax through error or fraud", jur := "federal", cat := "penalty", records := ["fed-accuracy-fraud-penalties"], cite := "IRC 6662(a), (h), (i), (j), (l), 6663(a)"
    doc := "the penalty on the part of an income or payroll tax underpayment that has one of these causes: 20% for negligence or a substantial understatement, 40% or 50% for the graver cases the law lists, 75% for fraud. One part of an underpayment bears one of these rates, never two."
    input := amt "underpayment" "Part of the underpayment with this cause", kind := ("cause", "Cause of this part of the underpayment")
    first := { label := "Negligence or substantial understatement", first := accRate }
    rest := [{ label := "Gross valuation misstatement", first := accGross }, { label := "Undisclosed transaction without economic substance", first := accSubstance },
      { label := "Undisclosed foreign financial asset", first := accForeign }, { label := "Overstated gift deduction of a person who does not itemize", first := accCharity }, { label := "Fraud", first := fraudRate }]
    per := rateScale }

def subShare := pct "understatementShare" 10000 "10 percent" "6662" "6662(d)(1)(A)(i)" "(i) 10 percent of the tax required to be shown on the return for the taxable year, or (ii) $5,000."
def subLeast := usd "understatementLeast" 500000 "$5,000" "6662" "6662(d)(1)(A)(ii)" "(i) 10 percent of the tax required to be shown on the return for the taxable year, or (ii) $5,000."
def subShareQbi := pct "understatementShareQbi" 5000 "5 percent" "6662" "6662(d)(1)(C)" "who claims any deduction allowed under section 199A for the taxable year, subparagraph (A) shall be applied by substituting “5 percent” for “10 percent”."
def subLeastCorp := usd "understatementLeastCorporation" 1000000 "$10,000" "6662" "6662(d)(1)(B)(i)" "(i) 10 percent of the tax required to be shown on the return for the taxable year (or, if greater, $10,000), or (ii) $10,000,000."
def subMostCorp := usd "understatementMostCorporation" 1000000000 "$10,000,000" "6662" "6662(d)(1)(B)(ii)" "(i) 10 percent of the tax required to be shown on the return for the taxable year (or, if greater, $10,000), or (ii) $10,000,000."
def substantial : Rule :=
  { fn := "IsSubstantialUnderstatement", title := "Is an income tax understatement substantial?", jur := "federal", cat := "penalty", unit := "flag", records := ["fed-accuracy-fraud-penalties"], cite := "IRC 6662(d)(1)"
    doc := "1 if tax was understated by enough for the 20% penalty without any proof of negligence: more than 10% of the correct tax and more than $5,000. For someone who claims the business income (QBI) deduction 5% replaces 10%. For a C corporation: more than 10% of the correct tax (at least $10,000), or more than $10 million."
    inputs := [amt "understatement" "Correct tax less tax shown, leaving out items with substantial authority or adequate disclosure", amt "correctTax" "Tax required to be shown on the return",
      choice "taxpayer" "Who filed the return" ["Individual or other", "Claims the QBI deduction", "C corporation"]]
    body :=
      .letE "share" (.ifEq (v 2) 1 subShareQbi subShare) <|
      .letE "least" (.ifEq (v 2) 2 subLeastCorp subLeast) <|
      .letE "general" (.max (v 1 * v 3) (v 4 * rateScale)) <|
      .letE "limit" (.ifEq (v 2) 2 (.min (v 5) (subMostCorp * rateScale)) (v 5)) <|
      .ifLe (v 0 * rateScale) (v 6) 0 1 }

def checkRate := pct "badCheckRate" 2000 "2 percent" "6657" "6657" "an amount equal to 2 percent of the amount of such instrument, except that"
def checkFrom := usd "badCheckRateFrom" 125000 "$1,250" "6657" "6657" "if the amount of such instrument is less than $1,250, the penalty under this section shall be $25 or the amount of such instrument, whichever is the lesser."
def checkFlat := usd "badCheckFlat" 2500 "$25" "6657" "6657" "if the amount of such instrument is less than $1,250, the penalty under this section shall be $25 or the amount of such instrument, whichever is the lesser."
def badCheck : Rule :=
  { fn := "BadCheckPenalty", title := "Penalty for a tax payment that bounces", jur := "federal", cat := "penalty", records := ["fed-accuracy-fraud-penalties"], cite := "IRC 6657"
    doc := "the penalty when a check or electronic payment to the IRS is not honored: 2% of it, or for a payment under $1,250 the smaller of $25 and the payment. None if the payer reasonably believed it would be paid."
    inputs := [amt "payment" "Amount of the payment that was not honored"]
    body := .ifLe checkFrom (v 0) (atRate (v 0) checkRate) (.min checkFlat (v 0)) }

def refundRate := pct "excessiveRefundRate" 20000 "20 percent" "6676" "6676(a)" "a penalty in an amount equal to 20 percent of the excessive amount."
def excessRefund : Flat :=
  { fn := "ExcessiveRefundClaimPenalty", title := "Penalty for claiming too large a refund", jur := "federal", cat := "penalty", records := ["fed-accuracy-fraud-penalties"], cite := "IRC 6676(a)"
    doc := "20% of the part of an income tax refund claim that was not allowable, without reasonable cause. It does not apply to a part that already bears an accuracy or fraud penalty."
    input := amt "excessiveAmount" "Refund claimed less refund allowable", rate := refundRate }

/-! ## Retirement plans -/

def ptFirst := pct "prohibitedTransactionRate" 15000 "15 percent" "4975" "4975(a)" "15 percent of the amount involved with respect to the prohibited transaction for each year (or part thereof) in the taxable period"
def ptSecond := pct "prohibitedTransactionRateUncorrected" 100000 "100 percent" "4975" "4975(b)" "a tax equal to 100 percent of the amount involved"
def prohibited : Rule :=
  { fn := "ProhibitedTransactionTax", title := "Tax on dealings between a retirement plan and its insiders", jur := "federal", cat := "excise", records := ["fed-retirement-plan-excises"], cite := "IRC 4975(a), (b)"
    doc := "the tax when a retirement plan lends to, buys from or otherwise deals with its sponsor or another insider, or when employee deferrals are deposited late: 15% of the amount involved for each year or part of a year, plus 100% if it is not corrected in time."
    inputs := [amt "amountInvolved" "Amount involved in the transaction (for a loan, the interest)", startedYears, bizYesNo "notCorrected" "Was it left uncorrected at the end of the taxable period?"]
    body := .letE "second" (.ifEq (v 2) 1 ptSecond 0) <| atRate (v 0) (v 1 * ptFirst + v 3) }

def planExtra := pct "planNondeductibleRate" 10000 "10 percent" "4972" "4972(a)" "a tax equal to 10 percent of the nondeductible contributions under the plan"
def planExcess := pct "planExcessContributionRate" 10000 "10 percent" "4979" "4979(a)" "a tax for the taxable year equal to 10 percent of the sum of—"
def planShort := pct "planUnpaidMinimumRate" 10000 "10 percent" "4971" "4971(a)(1)" "10 percent of the aggregate unpaid minimum required contributions"
def planMulti := pct "planDeficiencyRateMultiemployer" 5000 "5 percent" "4971" "4971(a)(2)" "5 percent of the accumulated funding deficiency"
def planCsec := pct "planDeficiencyRateCsec" 10000 "10 percent" "4971" "4971(a)(3)" "10 percent of the CSEC accumulated funding deficiency"
def planStill := pct "planStillUnpaidRate" 100000 "100 percent" "4971" "4971(b)(1)" "a tax equal to 100 percent of the unpaid minimum required contribution"
def planRevert := pct "planReversionRate" 20000 "20 percent" "4980" "4980(a)" "a tax of 20 percent of the amount of any employer reversion from a qualified plan."
def planRevertHigh := pct "planReversionRateNoReplacement" 50000 "50 percent" "4980" "4980(d)(1)" "by substituting “50 percent” for “20 percent”"
def planExcise : Rated :=
  { fn := "RetirementPlanExciseTax", title := "Excise taxes on retirement plan failures", jur := "federal", cat := "excise", records := ["fed-retirement-plan-excises"], cite := "IRC 4971(a), (b), 4972(a), 4979(a), 4980(a), (d)"
    doc := "one year's excise tax on an employer whose retirement plan has too much or too little money in it, or that takes money back when the plan ends. The rate depends on what went wrong, from 5% to 100%."
    input := amt "amount" "Amount of the failure at year end", kind := ("failure", "What went wrong")
    first := { label := "Contributions above the deductible limit", first := planExtra }
    rest := [{ label := "Excess 401(k) contributions not returned in time", first := planExcess }, { label := "Minimum contribution not paid", first := planShort },
      { label := "Funding deficiency of a multiemployer plan", first := planMulti }, { label := "Funding deficiency of a cooperative or charity plan", first := planCsec },
      { label := "Minimum contribution still unpaid at the end of the taxable period (added to the 10%)", first := planStill }, { label := "Money returned to the employer with a replacement plan or benefit increases", first := planRevert },
      { label := "Money returned to the employer without them", first := planRevertHigh }]
    per := rateScale }

/-! ## Golden parachutes -/

def paraMultiple := ircP "parachuteMultiple" 3 "count" "3 times" "280G" "280G(b)(2)(A)(ii)" "equals or exceeds an amount equal to 3 times the base amount."
def goldenRate := pct "goldenParachuteRate" 20000 "20 percent" "4999" "4999(a)" "a tax equal to 20 percent of the amount of such payment."
def parachute : Rule :=
  { fn := "ExcessParachutePayment", title := "Excess parachute payment", jur := "federal", cat := "excise", records := ["fed-golden-parachute"], cite := "IRC 280G(b)(1), (b)(2)(A), (b)(4)(B), (b)(5); 26 CFR 1.280G-1, Q&A 30, 38 and 39"
    doc := "the part of an executive's change-of-control payments that the company cannot deduct and on which the executive owes a 20% tax. Nothing if the payments are worth less than three times the executive's average pay of the last five years; otherwise everything above one times that average (or above proven reasonable pay for past work, if that is more)."
    inputs := [amt "payments" "Payments that depend on the change of control", amt "presentValue" "Their value on the day of the change (used only for the three-times test)", amt "baseAmount" "Average yearly pay from the company in the five years before",
      amt "reasonablePay" "Part shown by clear and convincing evidence to be reasonable pay for work before the change", bizYesNo "exempt" "Could the company be an S corporation, or did the owners of a private company approve the payments by a vote of more than 75%?"]
    body := .ifEq (v 4) 1 0 (.ifLe (v 2 * paraMultiple) (v 1) (.max 0 (v 0 - .max (v 2) (v 3))) 0) }
def golden : Rule :=
  { fn := "GoldenParachuteTax", title := "Executive's tax on a golden parachute", jur := "federal", cat := "excise", records := ["fed-golden-parachute"], cite := "IRC 4999(a), 280G"
    doc := "the 20% tax an executive owes on the excess parachute payment, on top of income tax. The company withholds it from the pay."
    inputs := parachute.inputs, body := atRate (parachute.app [v 0, v 1, v 2, v 3, v 4]) goldenRate }

/-! ## Exempt organizations -/

def foundationRate := pct "foundationInvestmentRate" 1390 "1.39 percent" "4940" "4940(a)" "a tax equal to 1.39 percent of the net investment income"
def foundation : Flat :=
  { fn := "FoundationInvestmentIncomeTax", title := "Private foundation tax on investment income", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4940(a)"
    doc := "the 1.39% yearly tax on a private foundation's net investment income, including capital gains."
    input := amt "netInvestmentIncome" "Net investment income for the year", rate := foundationRate }

def dealFirst := pct "selfDealingRate" 10000 "10 percent" "4941" "4941(a)(1)" "The rate of tax shall be equal to 10 percent of the amount involved with respect to the act of self-dealing for each year (or part thereof) in the taxable period."
def dealSecond := pct "selfDealingRateUncorrected" 200000 "200 percent" "4941" "4941(b)(1)" "a tax equal to 200 percent of the amount involved. The tax imposed by this paragraph shall be paid by any disqualified person"
def dealManager := pct "selfDealingManagerRate" 5000 "5 percent" "4941" "4941(a)(2)" "a tax equal to 5 percent of the amount involved with respect to the act of self-dealing for each year (or part thereof) in the taxable period"
def dealRefuse := pct "selfDealingManagerRateRefusal" 50000 "50 percent" "4941" "4941(b)(2)" "a tax equal to 50 percent of the amount involved."
def dealCap := usd "selfDealingManagerMost" 2000000 "$20,000" "4941" "4941(c)(2)" "the maximum amount of the tax imposed by subsection (a)(2) shall not exceed $20,000, and the maximum amount of the tax imposed by subsection (b)(2) shall not exceed $20,000."
def selfDeal : Rule :=
  { fn := "SelfDealingTax", title := "Tax on dealing with one's own private foundation", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4941(a)(1), (b)(1)"
    doc := "the tax on a founder, relative or business that deals with a private foundation it is connected to: 10% of the amount involved for each year or part of a year, plus 200% if the act is not undone in time."
    inputs := [amt "amountInvolved" "Amount involved in the act", startedYears, bizYesNo "notCorrected" "Was it left uncorrected at the end of the taxable period?"]
    body := .letE "second" (.ifEq (v 2) 1 dealSecond 0) <| atRate (v 0) (v 1 * dealFirst + v 3) }
def selfDealManager : Rule :=
  { fn := "SelfDealingManagerTax", title := "Tax on a foundation manager who approved self-dealing", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4941(a)(2), (b)(2), (c)(2)"
    doc := "the tax on a manager who knowingly took part: 5% of the amount involved for each year or part of a year, at most $20,000 for each act, plus 50%, again at most $20,000, for refusing to undo it."
    inputs := [amt "amountInvolved" "Amount involved in the act", startedYears, bizYesNo "refused" "Did the manager refuse to agree to the correction?"]
    body := .letE "second" (.ifEq (v 2) 1 (.min (atRate (v 0) dealRefuse) dealCap) 0) <| .min (atRate (v 0) (v 1 * dealManager)) dealCap + v 3 }

def benefitFirst := pct "excessBenefitRate" 25000 "25 percent" "4958" "4958(a)(1)" "a tax equal to 25 percent of the excess benefit."
def benefitSecond := pct "excessBenefitRateUncorrected" 200000 "200 percent" "4958" "4958(b)" "a tax equal to 200 percent of the excess benefit involved."
def benefitManager := pct "excessBenefitManagerRate" 10000 "10 percent" "4958" "4958(a)(2)" "a tax equal to 10 percent of the excess benefit, unless such participation is not willful"
def benefitCap := usd "excessBenefitManagerMost" 2000000 "$20,000" "4958" "4958(d)(2)" "the maximum amount of the tax imposed by subsection (a)(2) shall not exceed $20,000."
def excessBenefit : Rule :=
  { fn := "ExcessBenefitTax", title := "Tax on an insider overpaid by a charity", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4958(a)(1), (b)"
    doc := "the tax on an insider of a public charity who got more than fair value: 25% of the excess, plus 200% if it is not paid back in time."
    inputs := [amt "excessBenefit" "Value received above value given", bizYesNo "notCorrected" "Was it left uncorrected at the end of the taxable period?"]
    body := .letE "second" (.ifEq (v 1) 1 benefitSecond 0) <| atRate (v 0) (benefitFirst + v 2) }
def excessBenefitManager : Rule :=
  { fn := "ExcessBenefitManagerTax", title := "Tax on a charity manager who approved an excess benefit", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4958(a)(2), (d)(2)"
    doc := "10% of the excess benefit, at most $20,000 for one transaction, for a manager who knowingly approved it. All managers share one tax."
    inputs := [amt "excessBenefit" "Value received above value given"], body := .min (atRate (v 0) benefitManager) benefitCap }

def execFrom := usd "exemptExecutivePayFrom" 100000000 "$1,000,000" "4960" "4960(a)(1)" "with respect to employment of any covered employee in excess of $1,000,000, plus"
def execPay : Rule :=
  { fn := "ExemptOrganizationExecutivePayTax", title := "Exempt organization's tax on executive pay over $1 million", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4960(a), 11(b)"
    doc := "the tax a tax-exempt employer owes for one covered employee: the corporate rate (21%) on pay above $1,000,000 and on any excess parachute payment."
    inputs := [amt "pay" "Pay for the year without any excess parachute payment", amt "excessParachute" "Excess parachute payment"]
    body := atRate (.max 0 (v 0 - execFrom) + v 1) corpRate }

def endowLow := pct "endowmentRateLow" 1400 "1.4 percent" "4968" "4968(b)(1)" "(1) 1.4 percent in the case of an institution with a student adjusted endowment of at least $500,000, and not in excess of $750,000,"
def endowMid := pct "endowmentRateMiddle" 4000 "4 percent" "4968" "4968(b)(2)" "(2) 4 percent in the case of an institution with a student adjusted endowment in excess of $750,000, and not in excess of $2,000,000, and"
def endowHigh := pct "endowmentRateHigh" 8000 "8 percent" "4968" "4968(b)(3)" "(3) 8 percent in the case of an institution with a student adjusted endowment in excess of $2,000,000."
def endowFrom := usd "endowmentLowFrom" 50000000 "$500,000" "4968" "4968(b)(1)" "(1) 1.4 percent in the case of an institution with a student adjusted endowment of at least $500,000, and not in excess of $750,000,"
def endowMidFrom := usd "endowmentMiddleAbove" 75000000 "$750,000" "4968" "4968(b)(2)" "(2) 4 percent in the case of an institution with a student adjusted endowment in excess of $750,000, and not in excess of $2,000,000, and"
def endowHighFrom := usd "endowmentHighAbove" 200000000 "$2,000,000" "4968" "4968(b)(3)" "(3) 8 percent in the case of an institution with a student adjusted endowment in excess of $2,000,000."
def endowStudents := ircP "endowmentStudentsFrom" 3000 "count" "3,000" "4968" "4968(c)(1)" "(1) which had at least 3,000 tuition-paying students during the preceding taxable year,"
def endowment : Rule :=
  { fn := "UniversityEndowmentTax", title := "Private university tax on investment income", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4968(a) to (d)"
    doc := "the yearly tax on the net investment income of a private university with at least 3,000 tuition-paying students, more than half of them in the United States. The rate depends on endowment per student: 1.4% from $500,000, 4% above $750,000, 8% above $2,000,000, each on all of the income."
    inputs := [huge "netInvestmentIncome" "Net investment income for the year", huge "endowment" "Value of assets not used directly for education, at the end of last year", ⟨"students", "count", 1, 5000000, "Students, full-time equivalent"⟩,
      headcount "tuitionPayingStudents" "Tuition-paying students last year"]
    body :=
      .letE "rate" (.ifLe endowStudents (v 3) (.ifLe (v 2 * endowFrom) (v 1) (.ifLe (v 1) (v 2 * endowMidFrom) endowLow (.ifLe (v 1) (v 2 * endowHighFrom) endowMid endowHigh)) 0) 0) <|
      atRate (v 0) (v 4) }

def fdUndistributed := pct "foundationUndistributedRate" 30000 "30 percent" "4942" "4942(a)" "a tax equal to 30 percent of the amount of such income remaining undistributed at the beginning of such second (or succeeding) taxable year."
def fdHoldings := pct "foundationHoldingsRate" 10000 "10 percent" "4943" "4943(a)(1)" "a tax equal to 10 percent of the value of such holdings."
def fdRisky := pct "foundationRiskyInvestmentRate" 10000 "10 percent" "4944" "4944(a)(1)" "there is hereby imposed on the making of such investment a tax equal to 10 percent of the amount so invested for each year (or part thereof) in the taxable period."
def fdSpending := pct "foundationTaxableExpenditureRate" 20000 "20 percent" "4945" "4945(a)(1)" "a tax equal to 20 percent of the amount thereof. The tax imposed by this paragraph shall be paid by the private foundation."
def eoLobbyExcess := pct "charityExcessLobbyingRate" 25000 "25 percent" "4911" "4911(a)(1)" "a tax equal to 25 percent of the amount of the excess lobbying expenditures for the taxable year."
def eoLobbyLost := pct "charityLobbyingStatusLostRate" 5000 "5 percent" "4912" "4912(a)" "a tax on the lobbying expenditures of such organization for such taxable year equal to 5 percent of the amount of such expenditures."
def eoPolitical := pct "charityPoliticalRate" 10000 "10 percent" "4955" "4955(a)(1)" "a tax equal to 10 percent of the amount thereof. The tax imposed by this paragraph shall be paid by the organization."
def eoDonorFund := pct "donorAdvisedDistributionRate" 20000 "20 percent" "4966" "4966(a)(1)" "There is hereby imposed on each taxable distribution a tax equal to 20 percent of the amount thereof."
def eoDonorBenefit := pct "donorAdvisedBenefitRate" 125000 "125 percent" "4967" "4967(a)(1)" "a tax equal to 125 percent of such benefit."
def exemptExcise : Rated :=
  { fn := "ExemptOrganizationExciseTax", title := "First-level excise taxes on charities and foundations", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"]
    cite := "IRC 4911(a), 4912(a), 4942(a), 4943(a), 4944(a), 4945(a), 4955(a), 4966(a), 4967(a)"
    doc := "the first tax on a charity or private foundation for one forbidden act or omission in one year. If it is not corrected in time, a second and much higher tax follows, which is not computed here."
    input := amt "amount" "Amount involved", kind := ("act", "What happened")
    first := { label := "Foundation income not paid out in time", first := fdUndistributed }
    rest := [{ label := "Foundation owns too much of a business", first := fdHoldings }, { label := "Foundation investment that endangers its purpose (each year or part)", first := fdRisky },
      { label := "Foundation spending on lobbying or grants without control", first := fdSpending }, { label := "Lobbying above the elected limit", first := eoLobbyExcess },
      { label := "Lobbying that cost the charity its status", first := eoLobbyLost }, { label := "Political campaign spending", first := eoPolitical },
      { label := "Improper distribution from a donor-advised fund", first := eoDonorFund }, { label := "Donor or relative benefited from a donor-advised fund", first := eoDonorBenefit }]
    per := rateScale }

/-! ## Stock of expatriated companies, structured settlements -/

def insider : Flat :=
  { fn := "InsiderStockCompensationTax", title := "Insider stock pay when a company moves abroad", jur := "federal", cat := "excise", records := ["fed-insider-stock-expatriation"], cite := "IRC 4985(a), 1(h)(1)(D)"
    doc := "the tax on an officer, director or 10% owner of a company that moves its tax home abroad: the highest capital gains rate (20%) on the value of stock pay held around that date. Only if shareholders had to recognize gain on the move."
    input := amt "stockCompensation" "Value of options and other stock compensation held", rate := gainRate20 }

def factorRate := pct "settlementFactoringRate" 40000 "40 percent" "5891" "5891(a)" "a tax equal to 40 percent of the factoring discount"
def factoring : Rule :=
  { fn := "StructuredSettlementFactoringTax", title := "Tax on buying structured settlement payments", jur := "federal", cat := "excise", records := ["fed-structured-settlement-factoring"], cite := "IRC 5891(a), (b)(1), (c)(4)"
    doc := "the tax on a business that buys an injured person's right to future settlement payments: 40% of the difference between those payments, not discounted, and the price paid. None if a court approved the sale in advance."
    inputs := [amt "paymentsAcquired" "Total of the future payments bought, not discounted", amt "pricePaid" "Total amount paid for them", bizYesNo "courtApproved" "Was the sale approved in advance in a qualified order?"]
    body := .ifEq (v 2) 1 0 (atRate (.max 0 (v 0 - v 1)) factorRate) }

/-! ## Health plan failures -/

def cobraDay := usd "cobraFailurePerDay" 10000 "$100" "4980B" "4980B(b)(1)" "shall be $100 for each day in the noncompliance period with respect to such failure."
def cobraFamily := usd "cobraFailurePerDayFamily" 20000 "$200" "4980B" "4980B(c)(3)(B)" "on all failures on any day during the noncompliance period with respect to such qualified beneficiaries shall be $200."
def cobraLeast := usd "cobraFailureLeast" 250000 "$2,500" "4980B" "4980B(b)(3)(A)" "shall not be less than the lesser of $2,500 or the amount of tax which would be imposed by subsection (a) without regard to such paragraphs."
def cobraLeastMore := usd "cobraFailureLeastSerious" 1500000 "$15,000" "4980B" "4980B(b)(3)(B)" "subparagraph (A) shall be applied by substituting “$15,000” for “$2,500” with respect to the employer (or such plan)."
def cobraCapRate := pct "cobraFailureCapShare" 10000 "10 percent" "4980B" "4980B(c)(4)(A)(i)(I)" "(I) 10 percent of the aggregate amount paid or incurred by the employer (or predecessor employer) during the preceding taxable year for group health plans, or"
def cobraCapMost := usd "cobraFailureCapMost" 50000000 "$500,000" "4980B" "4980B(c)(4)(A)(i)(II)" "during the preceding taxable year for group health plans, or (II) $500,000."
def planDay := usd "healthPlanFailurePerDay" 10000 "$100" "4980D" "4980D(b)(1)" "shall be $100 for each day in the noncompliance period with respect to each individual to whom such failure relates."
def planLeast := usd "healthPlanFailureLeast" 250000 "$2,500" "4980D" "4980D(b)(3)(A)" "shall not be less than the lesser of $2,500 or the amount of tax which would be imposed by subsection (a) without regard to such paragraphs."
def planLeastMore := usd "healthPlanFailureLeastSerious" 1500000 "$15,000" "4980D" "4980D(b)(3)(B)" "subparagraph (A) shall be applied by substituting “$15,000” for “$2,500” with respect to such person."
def planCapRate := pct "healthPlanFailureCapShare" 10000 "10 percent" "4980D" "4980D(c)(3)(A)(i)(I)" "(I) 10 percent of the aggregate amount paid or incurred by the employer (or predecessor employer) during the preceding taxable year for group health plans, or"
def planCapMost := usd "healthPlanFailureCapMost" 50000000 "$500,000" "4980D" "4980D(c)(3)(A)(i)(II)" "during the preceding taxable year for group health plans, or (II) $500,000."

def failureDays : Input := ⟨"days", "count", 0, 3660, "Days from the failure to its correction"⟩
def excusedDays : Input := ⟨"excusedDays", "count", 0, 3660, "Days to leave out because nobody knew or could have known, or all days if there was reasonable cause and correction within 30 days"⟩
def noticeInput : Input := choice "foundByIrs" "Was the failure still uncorrected when the IRS announced an examination?" ["No", "Yes and minor", "Yes and more than minor"]
def cobra : Rule :=
  { fn := "CobraFailureTax", title := "Tax for not offering COBRA coverage", jur := "federal", cat := "excise", records := ["fed-health-plan-penalties"], cite := "IRC 4980B(b), (c)(1) to (c)(3)"
    doc := "the tax for failing to offer continued health coverage after one event such as a dismissal: $100 a day for one person, $200 a day for a family. If the IRS finds it first, excused days still cost up to $2,500 a person ($15,000 if the failures are more than minor)."
    inputs := [⟨"beneficiaries", "count", 0, 100, "People who lost coverage through the same event"⟩, failureDays, excusedDays, noticeInput]
    body :=
      .letE "perDay" (.min (v 0 * cobraDay) cobraFamily) <|
      .letE "full" (v 1 * v 4) <|
      .letE "counted" (.max 0 (v 1 - v 2) * v 4) <|
      .letE "least" (.ifEq (v 3) 0 0 (.ifEq (v 3) 1 cobraLeast cobraLeastMore)) <|
      .max (v 6) (.min (v 0 * v 7) (v 5)) }
def planFailure : Rule :=
  { fn := "HealthPlanFailureTax", title := "Tax for a group health plan that breaks federal rules", jur := "federal", cat := "excise", records := ["fed-health-plan-penalties"], cite := "IRC 4980D(b), (c)(1), (c)(2)"
    doc := "the tax when a group health plan breaks portability, nondiscrimination or coverage rules, or when an employer reimburses individual policies outside a permitted arrangement: $100 a day for each person affected. If the IRS finds it first, excused days still cost up to $2,500 a person ($15,000 if the failures are more than minor)."
    inputs := [headcount "individuals" "People affected", failureDays, excusedDays, noticeInput]
    body :=
      .letE "perDay" (v 0 * planDay) <|
      .letE "full" (v 1 * v 4) <|
      .letE "counted" (.max 0 (v 1 - v 2) * v 4) <|
      .letE "least" (.ifEq (v 3) 0 0 (.ifEq (v 3) 1 planLeast planLeastMore)) <|
      .max (v 6) (.min (v 0 * v 7) (v 5)) }
def failureCap : Rule :=
  { fn := "HealthPlanFailureYearLimit", title := "Yearly limit on health plan taxes for honest mistakes", jur := "federal", cat := "excise", records := ["fed-health-plan-penalties"], cite := "IRC 4980B(c)(4)(A), 4980D(c)(3)(A)"
    doc := "the most a single employer pays for a year's failures that had reasonable cause and were not willful neglect: the taxes themselves, limited to 10% of what it paid for group health plans last year, and to $500,000."
    inputs := [amt "taxes" "Taxes for all failures of the year", amt "priorYearCost" "Paid for group health plans last year", choice "law" "Which tax" ["COBRA (4980B)", "Group health plan rules (4980D)"]]
    body :=
      .letE "share" (.ifEq (v 2) 0 cobraCapRate planCapRate) <|
      .letE "most" (.ifEq (v 2) 0 cobraCapMost planCapMost) <|
      .min (v 0) (.min (atRate (v 1) (v 3)) (v 4)) }

def nonconformRate := pct "nonconformingPlanRate" 25000 "25 percent" "5000" "5000(a)" "a tax equal to 25 percent of the employer’s or employee organization’s expenses"
def nonconform : Flat :=
  { fn := "NonconformingHealthPlanTax", title := "Tax on a health plan that shifts costs to Medicare", jur := "federal", cat := "excise", records := ["fed-health-plan-penalties"], cite := "IRC 5000(a)"
    doc := "25% of an employer's yearly spending on all its group health plans if one of them ignores the rules on who pays first, the plan or Medicare."
    input := amt "planExpenses" "Expenses for all group health plans in the calendar year", rate := nonconformRate }

/-! ## Withholding on pensions -/

def pensionOnce := pct "pensionLumpWithholdRate" 10000 "10 percent" "3405" "3405(b)(1)" "shall withhold from such distribution an amount equal to 10 percent of such distribution."
def pensionRoll := pct "pensionRolloverWithholdRate" 20000 "20 percent" "3405" "3405(c)(1)(B)" "shall withhold from such distribution an amount equal to 20 percent of such distribution."
def pension : Rule :=
  { fn := "PensionDistributionWithheld", title := "Income tax withheld from a retirement plan payout", jur := "federal", cat := "withholding", records := ["fed-pension-withholding"], cite := "IRC 3405(b), (c)"
    doc := "the income tax a plan withholds from a payout that is not a regular pension: 10% unless the person chooses otherwise on Form W-4R, and 20%, which cannot be refused, when the money could have gone straight to another plan but is paid to the person."
    inputs := [amt "payment" "Taxable amount paid", choice "kind" "Kind of payout" ["One-time payment", "One-time payment and the person chose no withholding", "Eligible rollover distribution paid to the person", "Eligible rollover distribution paid straight to another plan"]]
    body := .letE "rate" (.ifEq (v 1) 0 pensionOnce (.ifEq (v 1) 2 pensionRoll 0)) <| atRate (v 0) (v 2) }

/-! ## Railroads and household workers -/

def railNotice : String := "federal/pubs/fr-2025-21000-tier2-2026.htm"
def railEmployee : Param := ⟨"railroadTier2Employee", 4900, "rate", "4.9 percent", "IRC 3201(b), 3241; 90 FR 53444", railNotice, "The tier 2 tax rate for 2026 under section 3201(b) on employees is 4.9 percent of compensation."⟩
def railEmployer : Param := ⟨"railroadTier2Employer", 13100, "rate", "13.1 percent", "IRC 3221(b), 3241; 90 FR 53444", railNotice, "The tier 2 tax rate for 2026 under section 3221(b) on employers is 13.1 percent of compensation."⟩
def railRep : Param := ⟨"railroadTier2Representative", 13100, "rate", "13.1 percent", "IRC 3211(b), 3241; 90 FR 53444", railNotice, "The tier 2 tax rate for 2026 under section 3211(b) on employee representatives is 13.1 percent of compensation."⟩
def railBase : Param := ⟨"railroadTier2Base", 13710000, "cents", "$137,100", "IRC 3231(e)(2)(B)(ii); SSA notice for 2026", "federal/pubs/fr-2025-19763-ssa-2026.raw.txt", "The old-law contribution and benefit base for 2026 is $137,100."⟩
def rail1Employee : Rule :=
  { fn := "RailroadTier1Employee", title := "Railroad retirement tax, tier 1, employee", jur := "federal", cat := "payroll", records := ["fed-railroad-retirement"], cite := "IRC 3201(a), 3101(a), (b), 3231(e)(2); 26 CFR 31.3201-2"
    doc := "the tier 1 tax withheld from a railroad employee's paycheck. It takes the place of Social Security and Medicare and uses the same rates and yearly limit."
    inputs := ssEmployee.inputs
    body := halfUp.app [.min (v 0) (.max 0 (ssWageBase - v 1)) * ssRateEmployee + v 0 * medRateEmployee + .min (v 0) (.max 0 (v 0 + v 1 - addMedWithholdFrom)) * addMedRate, rateScale] }
def rail1Employer : Rule :=
  { fn := "RailroadTier1Employer", title := "Railroad retirement tax, tier 1, employer", jur := "federal", cat := "payroll", records := ["fed-railroad-retirement"], cite := "IRC 3221(a), 3111(a), (b), 3231(e)(2)"
    doc := "the tier 1 tax a railroad pays on a paycheck: the employer rates of Social Security and Medicare, 6.2% up to the yearly limit and 1.45% on all pay."
    inputs := ssEmployee.inputs
    body := halfUp.app [.min (v 0) (.max 0 (ssWageBase - v 1)) * ssRateEmployer + v 0 * medRateEmployer, rateScale] }
def rail2 : Rule :=
  { fn := "RailroadTier2", title := "Railroad retirement tax, tier 2", jur := "federal", cat := "payroll", records := ["fed-railroad-retirement"], cite := "IRC 3201(b), 3211(b), 3221(b), 3241; 90 FR 53444"
    doc := "the tier 2 railroad pension tax on a 2026 paycheck, on pay up to $137,100 a year: 4.9% from the employee and 13.1% from the railroad. An employee representative pays 13.1%."
    inputs := ssEmployee.inputs ++ [choice "payer" "Who pays" ["Employee", "Railroad", "Employee representative"]]
    body :=
      .letE "rate" (.ifEq (v 2) 0 railEmployee (.ifEq (v 2) 1 railEmployer railRep)) <|
      atRate (.min (v 0) (.max 0 (railBase - v 1))) (v 3) }

def houseFrom : Param := ⟨"householdWagesFrom", 300000, "cents", "$3,000", "IRC 3121(a)(7)(B), (x); IRS Pub. 15 (2026)", p15, "Social security and Medicare taxes apply to the wages of household workers you pay $3,000 or more in cash wages in 2026."⟩
def houseFutaFrom : Param := ⟨"householdFutaQuarterFrom", 100000, "cents", "$1,000", "IRC 3306(a)(3); IRS Pub. 15 (2026), sec. 14", p15, "cash wages of $1,000 or more to household employees in any calendar quarter in 2025 or 2026."⟩
def houseWages : Rule :=
  { fn := "HouseholdWagesTaxable", title := "Household worker's wages subject to Social Security and Medicare", jur := "federal", cat := "payroll", records := ["fed-household-employment"], cite := "IRC 3121(a)(7)(B), (x); IRS Pub. 15 (2026)"
    doc := "the cash wages of one nanny, housekeeper or gardener that bear Social Security and Medicare taxes in 2026: all of them once they reach $3,000 for the year, and none below that."
    inputs := [amt "cashWages" "Cash wages paid to this worker in the year"], body := .ifLe houseFrom (v 0) (v 0) 0 }
def houseFuta : Rule :=
  { fn := "HouseholdOwesFuta", title := "Does a household employer owe FUTA tax?", jur := "federal", cat := "payroll", unit := "flag", records := ["fed-household-employment"], cite := "IRC 3306(a)(3); IRS Pub. 15 (2026), sec. 14"
    doc := "1 if cash wages to all household workers together reached $1,000 in any calendar quarter of this year or last year. Then FUTA tax is due on the first $7,000 of each worker's wages this year."
    inputs := [amt "highestQuarterThisYear" "Highest total of cash wages in one quarter of 2026", amt "highestQuarterLastYear" "Highest total of cash wages in one quarter of 2025"]
    body := .ifLe houseFutaFrom (.max (v 0) (v 1)) 1 0 }

/-! ## Businesses of special kinds -/

def smallPremium : Param := ⟨"smallInsurerPremiumsMost", 290000000, "cents", "$2,900,000", "IRC 831(b)(2)(A)(i); Rev. Proc. 2025-32, sec. 4.37", rp2532pen, "(whichever is greater) is $2,900,000 to elect the alternative tax for certain small companies"⟩
def smallInsurer : Rule :=
  { fn := "SmallInsuranceCompanyTax", title := "Income tax of a small insurance company", jur := "federal", cat := "income", records := ["fed-small-insurance-company"], cite := "IRC 831(a), (b), 11(b); Rev. Proc. 2025-32, sec. 4.37"
    doc := "the 21% tax of a property and casualty insurer. A company, including a captive, with premiums of at most $2,900,000 in 2026 that meets the diversification test and elects section 831(b) pays it on investment income only."
    inputs := [signed "taxableIncome" "Taxable income under the general rule", signed "investmentIncome" "Taxable investment income", amt "premiums" "Net or direct written premiums for the year, whichever is more",
      bizYesNo "elected" "Is an 831(b) election in effect, and is the diversification test met?"]
    body := .ifEq (v 3) 1 (.ifLe (v 2) smallPremium (corporate.app [v 1]) (corporate.app [v 0])) (corporate.app [v 0]) }

def highestRate := pct "highestIndividualRate" 37000 "37%" "1" "1(j)(2)(A)" "$161,379, plus 37% of the excess over $600,000."
def imputed : Rule :=
  { fn := "ImputedUnderpayment", title := "Partnership's tax after an IRS audit", jur := "federal", cat := "income", records := ["fed-partnership-imputed-underpayment"], cite := "IRC 6225(b)(1), 1(j)(2), 11(b); 26 CFR 301.6225-1(b)"
    doc := "what a partnership itself pays when an audit raises its income: the highest individual rate (37%) on the net increase, plus or minus changes in credits. No refund if the result is negative."
    inputs := [amt "netIncrease" "Total of the net positive adjustments, after netting within each group", signed "creditChange" "Net decrease in credits (a net increase in credits is negative)"]
    body := halfUp.app [.max 0 (v 0 * highestRate + v 1 * rateScale), rateScale] }

def electPoint := pct "fiscalYearRateAdd" 1000 "1 percentage point" "7519" "7519(b), last sentence" "the highest rate of tax in effect under section 1 as of the end of the base year plus 1 percentage point"
def electLeast := usd "fiscalYearPaymentAbove" 50000 "$500" "7519" "7519(a)(2)" "(or any preceding taxable year) exceeds $500."
def baseIncome : Rule :=
  { fn := "NetBaseYearIncome", title := "Income deferred by a fiscal year", jur := "federal", cat := "income", records := ["fed-section-444-required-payment"], cite := "IRC 7519(d)(1); 26 CFR 1.7519-1T(b)(5)"
    doc := "the part of last year's income of a partnership or S corporation whose tax is put off by its fiscal year: the income times deferral months over 12, plus the same share of payments to owners that were not made during the deferral months."
    inputs := [amt "netIncome" "Net income of the base year (not below zero)", ⟨"deferralMonths", "count", 0, 11, "Months from the start of the fiscal year to December 31"⟩, amt "ownerPayments" "Payments to owners during the base year that are income to them, such as salary",
      amt "ownerPaymentsEarly" "The part of them paid during the deferral months"]
    body := halfUp.app [v 0 * v 1 + .max 0 (v 2 * v 1 - v 3 * 12), 12] }
def electPay : Rule :=
  { fn := "FiscalYearRequiredPayment", title := "Deposit for keeping a fiscal year (Form 8752)", jur := "federal", cat := "income", records := ["fed-section-444-required-payment"], cite := "IRC 7519(a), (b), (c)(1)"
    doc := "the deposit a partnership or S corporation makes for a section 444 election, due May 15: 38% (the highest individual rate plus one point) of the deferred income, less what is already on deposit. A negative result is refunded. Nothing until the amount first exceeds $500."
    inputs := [amt "netBaseYearIncome" "Result of NetBaseYearIncome (zero in the first year of a new business)", amt "onDeposit" "Earlier payments less earlier refunds", bizYesNo "exceededBefore" "Did the required payment exceed $500 in an earlier year?"]
    body :=
      .letE "amount" (atRate (v 0) (highestRate + electPoint)) <|
      .letE "due" (v 3 - v 1) <|
      .ifEq (v 2) 1 (v 4) (.ifLe (v 4) electLeast (.min 0 (v 4)) (v 4)) }

def branchRate := pct "branchProfitsRate" 30000 "30 percent" "884" "884(a)" "a tax equal to 30 percent of the dividend equivalent amount for the taxable year."
def branchAmount : Rule :=
  { fn := "DividendEquivalentAmount", title := "Profit a foreign company takes out of its U.S. branch", jur := "federal", cat := "income", records := ["fed-branch-profits-tax"], cite := "IRC 884(b); 26 CFR 1.884-1(b)"
    doc := "U.S. business profits after tax, less any growth of the branch's net equity (profit left in the business), plus any fall in it (earlier profit taken out), the latter up to earlier profits not yet taxed."
    inputs := [signed "earnings" "Effectively connected earnings and profits of the year", signed "equityStart" "U.S. net equity at the end of last year", signed "equityEnd" "U.S. net equity at the end of this year",
      amt "accumulated" "Earlier effectively connected earnings and profits not yet counted as taken out"]
    body :=
      .letE "growth" (v 2 - v 1) <|
      .ifLe 0 (v 4) (.max 0 (v 0 - v 4)) (.max 0 (v 0 + .min (0 - v 4) (v 3))) }
def branch : Rule :=
  { fn := "BranchProfitsTax", title := "Branch profits tax", jur := "federal", cat := "income", records := ["fed-branch-profits-tax"], cite := "IRC 884(a), (e)"
    doc := "the 30% tax on profit that a foreign company takes out of its U.S. branch, on top of the 21% corporate tax. A treaty may set a lower rate."
    inputs := branchAmount.inputs ++ [⟨"treatyRate", "rate", 0, 100000, "Rate in a treaty the company qualifies for (100,000 if none)"⟩]
    body := atRate (branchAmount.app [v 0, v 1, v 2, v 3]) (.min (v 4) branchRate) }

def transportRate := pct "foreignTransportRate" 4000 "4 percent" "887" "887(a)" "a tax equal to 4 percent of such individual’s or corporation’s United States source gross transportation income"
def shipping : Flat :=
  { fn := "ForeignTransportationIncomeTax", title := "Tax on foreign ship and aircraft operators", jur := "federal", cat := "income", records := ["fed-foreign-shipping-air-income"], cite := "IRC 887(a)"
    doc := "4% of a foreign carrier's gross U.S. transportation income (half of the income from voyages that start or end in the United States), unless its home country exempts U.S. carriers or the income belongs to a U.S. office."
    input := amt "grossIncome" "U.S. source gross transportation income", rate := transportRate }

def reitRate := pct "reitShortfallRate" 4000 "4 percent" "4981" "4981(a)" "a tax on every real estate investment trust for each calendar year equal to 4 percent of the excess (if any) of—"
def reitOrdinary := pct "reitOrdinaryShare" 85000 "85 percent" "4981" "4981(b)(1)(A)" "85 percent of the real estate investment trust’s ordinary income for such calendar year"
def reitGain := pct "reitGainShare" 95000 "95 percent" "4981" "4981(b)(1)(B)" "95 percent of the real estate investment trust’s capital gain net income for such calendar year."
def fundRate := pct "fundShortfallRate" 4000 "4 percent" "4982" "4982(a)" "a tax on every regulated investment company for each calendar year equal to 4 percent of the excess (if any) of—"
def fundOrdinary := pct "fundOrdinaryShare" 98000 "98 percent" "4982" "4982(b)(1)(A)" "98 percent of the regulated investment company’s ordinary income for such calendar year"
def fundGain := pct "fundGainShare" 98200 "98.2 percent" "4982" "4982(b)(1)(B)" "98.2 percent of the regulated investment company’s capital gain net income for the 1-year period ending on October 31 of such calendar year."
def payoutInputs : List Input :=
  [amt "ordinaryIncome" "Ordinary income of the calendar year", amt "capitalGain" "Capital gain net income", amt "priorShortfall" "Last year's income not distributed by the end of last year", amt "distributed" "Dividends for the year and other amounts that count as distributed"]
def payoutBody (ordinary gain rate : Param) : Expr :=
  halfUp.app [.max 0 (v 0 * ordinary + v 1 * gain + v 2 * rateScale - v 3 * rateScale), rateScale.e * .max 1 (rateScale / rate)]
def reit : Rule :=
  { fn := "ReitDistributionTax", title := "Tax on a REIT that distributes too little", jur := "federal", cat := "excise", records := ["fed-reit-ric-excise"], cite := "IRC 4981(a), (b)"
    doc := "4% of the amount by which a real estate investment trust's distributions for a year fall short of 85% of its ordinary income, 95% of its capital gains and last year's shortfall."
    inputs := payoutInputs, body := payoutBody reitOrdinary reitGain reitRate }
def fund : Rule :=
  { fn := "FundDistributionTax", title := "Tax on a mutual fund that distributes too little", jur := "federal", cat := "excise", records := ["fed-reit-ric-excise"], cite := "IRC 4982(a), (b)"
    doc := "4% of the amount by which a mutual fund's distributions for a year fall short of 98% of its ordinary income, 98.2% of its capital gains and last year's shortfall."
    inputs := payoutInputs, body := payoutBody fundOrdinary fundGain fundRate }

def importRate := pct "importedSubstanceFallbackRate" 10000 "10 percent" "4671" "4671(b)(2)" "shall be 10 percent of the appraised value of such substance"
def importedSubstance : Flat :=
  { fn := "ImportedSubstanceFallbackTax", title := "Superfund tax on an imported substance of unknown make-up", jur := "federal", cat := "excise", records := ["fed-superfund-imported-substances"], cite := "IRC 4671(b)(2); IRS Instructions for Form 6627"
    doc := "10% of the customs value of an imported chemical substance when the importer cannot show which taxed chemicals went into it and the IRS has set no rate. With that information the tax is the tax on those chemicals (see SuperfundChemicalTax)."
    input := amt "entryValue" "Appraised value at entry", rate := importRate }

def procureRate := pct "foreignProcurementRate" 2000 "2 percent" "5000C" "5000C(a)" "a tax equal to 2 percent of the amount of such specified Federal procurement payment."
def procurement : Flat :=
  { fn := "ForeignProcurementTax", title := "Tax on federal contract payments to foreign suppliers", jur := "federal", cat := "excise", records := ["fed-foreign-procurement"], cite := "IRC 5000C(a)"
    doc := "2% of a federal contract payment to a foreign person for goods made or services performed in a country without a procurement agreement with the United States. The agency withholds it."
    input := amt "payment" "Contract payment", rate := procureRate }

/-! ## Customs processing fees -/

def cbp26 : String := "federal/pubs/fr-2025-13869-cbp-fees-2026.htm"
def cbp27 : String := "federal/pubs/fr-2026-15530-cbp-fees-2027.htm"
def fee26 (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "19 CFR 24.23(b); CBP Dec. 25-10, table 2 (from October 1, 2025)", cbp26, quote⟩
def fee27 (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "19 CFR 24.23(b); CBP Dec. 26-14, table 2 (from October 1, 2026)", cbp27, quote⟩
/-- 0.3464 percent is $0.3464 on each $100. As a rate per 100,000 it would not be a whole number. -/
def mpfRate : Param := ⟨"customsProcessingPer100", 346400, "ucents", "0.3464", "19 CFR 24.23(b)(1)(i)(A)", "federal/cfr/t19/part24.txt", "merchandise that is formally entered or released is subject to the payment to CBP of an ad valorem fee of 0.3464 percent."⟩
def mpfLeast26 := fee26 "customsProcessingLeast2026" 3358 "33.58" "Limitation: Minimum Merchandise 33.58"
def mpfMost26 := fee26 "customsProcessingMost2026" 65150 "651.50" "Limitation: Maximum Merchandise 651.50"
def mpfManual26 := fee26 "customsManualSurcharge2026" 403 "4.03" "Fee: Surcharge for Manual Entry or 4.03"
def informalAuto26 := fee26 "customsInformalAutomated2026" 269 "2.69" "Fee: Informal Entry or Release; 2.69 Automated and Not Prepared by CBP Personnel."
def informalManual26 := fee26 "customsInformalManual2026" 806 "8.06" "Fee: Informal Entry or Release; 8.06 Manual and Not Prepared by CBP Personnel."
def informalCbp26 := fee26 "customsInformalByCbp2026" 1209 "12.09" "Fee: Informal Entry or Release; 12.09 Manual; Prepared by CBP Personnel."
def mpfLeast27 := fee27 "customsProcessingLeast2027" 3458 "34.58" "Limitation: Minimum 34.58"
def mpfMost27 := fee27 "customsProcessingMost2027" 67086 "670.86" "Limitation: Maximum 670.86"
def mpfManual27 := fee27 "customsManualSurcharge2027" 415 "4.15" "Fee: Surcharge for Manual 4.15 Entry or Release."
def informalAuto27 := fee27 "customsInformalAutomated2027" 277 "2.77" "Fee: Informal Entry or 2.77 Release; Automated and Not Prepared by CBP Personnel."
def informalManual27 := fee27 "customsInformalManual2027" 830 "8.30" "Fee: Informal Entry or 8.30 Release; Manual and Not Prepared by CBP Personnel."
def informalCbp27 := fee27 "customsInformalByCbp2027" 1245 "12.45" "Fee: Informal Entry or 12.45 Release; Manual; Prepared by CBP Personnel."
def fiscalInput : Input := choice "fiscalYear" "Date of entry" ["October 2025 to September 2026", "October 2026 to September 2027"]
def mpf : Rule :=
  { fn := "MerchandiseProcessingFee", title := "Customs merchandise processing fee, formal entry", jur := "federal", cat := "fee", records := ["fed-customs-duties"], cite := "19 U.S.C. 58c; 19 CFR 24.23(b)(1); CBP Dec. 25-10 and 26-14"
    doc := "the fee for a formal customs entry (in general, goods worth more than $2,500): 0.3464% of the customs value, at least $33.58 and at most $651.50 (from October 2026: $34.58 and $670.86), plus a surcharge for a paper entry. Customs duty is separate and not computed here."
    inputs := [amt "customsValue" "Customs value of the goods", fiscalInput, bizYesNo "manual" "Is the entry on paper?"]
    body :=
      .letE "least" (.ifEq (v 1) 0 mpfLeast26 mpfLeast27) <|
      .letE "most" (.ifEq (v 1) 0 mpfMost26 mpfMost27) <|
      .letE "surcharge" (.ifEq (v 2) 1 (.ifEq (v 1) 0 mpfManual26 mpfManual27) 0) <|
      .min (v 4) (.max (v 3) (halfUp.app [v 0 * mpfRate, hundredDollars * ucentsPerCent])) + v 5 }
def informal : Rule :=
  { fn := "InformalEntryFee", title := "Customs processing fee, informal entry", jur := "federal", cat := "fee", records := ["fed-customs-duties"], cite := "19 U.S.C. 58c; 19 CFR 24.23(b)(2); CBP Dec. 25-10 and 26-14"
    doc := "the flat fee for an informal customs entry (in general, goods worth up to $2,500): $2.69 electronic, $8.06 on paper, $12.09 when a customs officer prepares it (from October 2026: $2.77, $8.30 and $12.45)."
    inputs := [fiscalInput, choice "how" "How the entry is made" ["Electronic", "On paper", "Prepared by customs staff"]]
    body := .ifEq (v 0) 0 (.ifEq (v 1) 0 informalAuto26 (.ifEq (v 1) 1 informalManual26 informalCbp26)) (.ifEq (v 1) 0 informalAuto27 (.ifEq (v 1) 1 informalManual27 informalCbp27)) }

/-! ## Credits for employers -/

def hcRate := pct "smallHealthCreditRate" 50000 "50 percent" "45R" "45R(b)" "is equal to 50 percent (35 percent in the case of a tax-exempt eligible small employer) of the lesser of—"
def hcRateExempt := pct "smallHealthCreditRateExempt" 35000 "35 percent" "45R" "45R(b)" "is equal to 50 percent (35 percent in the case of a tax-exempt eligible small employer) of the lesser of—"
def hcFree := ircP "smallHealthCreditFullUpTo" 10 "count" "10" "45R" "45R(c)(1)" "the numerator of which is the total number of full-time equivalent employees of the employer in excess of 10 and the denominator of which is 15."
def hcSpan := ircP "smallHealthCreditSpan" 15 "count" "15" "45R" "45R(c)(1)" "the numerator of which is the total number of full-time equivalent employees of the employer in excess of 10 and the denominator of which is 15."
def hcMost := ircP "smallHealthCreditMostEmployees" 25 "count" "25" "45R" "45R(d)(1)(A)" "(A) which has no more than 25 full-time equivalent employees for the taxable year,"
def hcWage : Param := ⟨"smallHealthCreditWage", 3410000, "cents", "$34,100", "IRC 45R(d)(3)(B); Rev. Proc. 2025-32", rp2532pen, "the dollar amount in effect under § 45R(d)(3)(B) is $34,100"⟩
/-- The wage amount in hundreds of dollars, which keeps the common denominator small. -/
def wageUnits : Expr := hcWage.e / hundredDollars.e
def healthCredit : Rule :=
  { fn := "SmallEmployerHealthCredit", title := "Small employer health insurance credit", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45R(b), (c), (d); Rev. Proc. 2025-32"
    doc := "the income tax credit for a small employer that pays at least half of its employees' premiums through the SHOP marketplace: 50% (35% for a tax-exempt employer) with up to 10 full-time employees and average pay up to $34,100, shrinking to nothing at 25 employees or twice that pay. For two years only."
    inputs := [amt "premiumsPaid" "Premiums the employer paid" 1000000000, amt "premiumLimit" "The same premiums at the average small-group price of the area" 1000000000, headcount "fullTimeEmployees" "Full-time equivalent employees, rounded down, without owners and family",
      ⟨"averageWageThousands", "count", 0, 100000, "Average yearly wages, in whole thousands of dollars, rounded down"⟩, bizYesNo "taxExempt" "Is the employer tax-exempt?"]
    body :=
      .letE "rate" (.ifEq (v 4) 1 hcRateExempt hcRate) <|
      .letE "wage" (v 3 * 10) <|
      .letE "left" (.max 0 (hcSpan.e * wageUnits - .max 0 (v 2 - hcFree) * wageUnits - hcSpan.e * .max 0 (v 6 - wageUnits))) <|
      .letE "credit" (halfUp.app [.min (v 0) (v 1) * v 5 * v 7, rateScale.e * (hcSpan.e * .max 1 wageUnits)]) <|
      .ifLe (v 2) hcMost (.ifLe (v 6) (wageUnits * 2) (v 8) 0) 0 }

def startRate := pct "planStartupCreditRate" 50000 "50 percent" "45E" "45E(a)" "is an amount equal to 50 percent of the qualified startup costs paid or incurred by the taxpayer during the taxable year."
def startRateSmall := pct "planStartupCreditRateSmall" 100000 "100 percent" "45E" "45E(e)(4)" "“50 employees” for “100 employees”, subsection (a) shall be applied by substituting “100 percent” for “50 percent”."
def startSmall := ircP "planStartupSmallEmployees" 50 "count" "50 employees" "45E" "45E(e)(4)" "if section 408(p)(2)(C)(i) was applied by substituting “50 employees” for “100 employees”"
def startMost := ircP "planStartupMostEmployees" 100 "count" "100 employees" "45E" "45E(c), (e)(4); 408(p)(2)(C)(i)" "if section 408(p)(2)(C)(i) was applied by substituting “50 employees” for “100 employees”"
def startLeast := usd "planStartupCreditFloor" 50000 "$500" "45E" "45E(b)(1)(A)" "the 2 taxable years immediately following the first credit year, the greater of— (A) $500, or"
def startEach := usd "planStartupCreditPerEmployee" 25000 "$250" "45E" "45E(b)(1)(B)(i)" "(i) $250 for each employee of the eligible employer who is not a highly compensated employee"
def startCap := usd "planStartupCreditMost" 500000 "$5,000" "45E" "45E(b)(1)(B)(ii)" "to participate in the eligible employer plan maintained by the eligible employer, or (ii) $5,000, and"
def startupCredit : Rule :=
  { fn := "PensionStartupCredit", title := "Credit for starting a retirement plan", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45E(a), (b), (c), (e)(4)"
    doc := "the yearly credit, for three years, for the cost of setting up a first retirement plan and teaching employees about it: all of the cost for an employer with up to 50 employees, half with 51 to 100. At most $250 for each eligible lower-paid employee, but never limited below $500 nor allowed above $5,000."
    inputs := [amt "startupCosts" "Ordinary costs to set up and run the plan this year", headcount "employees" "Employees paid at least $5,000 last year", headcount "eligibleLowerPaid" "Employees who may join the plan and are not highly compensated"]
    body :=
      .letE "rate" (.ifLe (v 1) startSmall startRateSmall (.ifLe (v 1) startMost startRate 0)) <|
      .min (atRate (v 0) (v 3)) (.max startLeast (.min (v 2 * startEach) startCap)) }

def contribQuote : String := "1st | 100% | 2nd | 75% | 3rd | 50% | 4th | 25% |"
def contribFull := pct "planContributionShareFirst" 100000 "100%" "45E" "45E(f)(3)" contribQuote
def contrib2 := pct "planContributionShareYear3" 75000 "75%" "45E" "45E(f)(3)" contribQuote
def contrib3 := pct "planContributionShareYear4" 50000 "50%" "45E" "45E(f)(3)" contribQuote
def contrib4 := pct "planContributionShareYear5" 25000 "25%" "45E" "45E(f)(3)" contribQuote
def contribCut := pct "planContributionCutPerEmployee" 2000 "2 percentage points" "45E" "45E(f)(2)(B)(ii)" "a percentage equal to 2 percentage points for each employee of the employer for the preceding taxable year in excess of 50 employees."
def contribEach := usd "planContributionMostPerEmployee" 100000 "$1,000" "45E" "45E(f)(2)(A)" "with respect to any employee of the employer shall not exceed $1,000."
def contribCredit : Rule :=
  { fn := "PensionContributionCredit", title := "Credit for employer contributions to a new retirement plan", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45E(f)"
    doc := "the extra credit for what a small employer pays into a new plan for one employee, up to $1,000: all of it in the first two years, then 75%, 50%, 25% and nothing. Above 50 employees it shrinks by 2% for each further employee. Employees paid more than an indexed limit (first set at $100,000) do not count."
    inputs := [amt "contribution" "Employer contribution for this employee, without the employee's own deferrals", ⟨"planYear", "count", 1, 100, "Year of the plan: 1 for the year it was set up"⟩, headcount "employees" "Employees paid at least $5,000 last year"]
    body :=
      .letE "share" (.ifLe (v 1) 2 contribFull (.ifEq (v 1) 3 contrib2 (.ifEq (v 1) 4 contrib3 (.ifEq (v 1) 5 contrib4 0)))) <|
      .letE "left" (.max 0 (rateScale.e - .max 0 (v 2 - startSmall) * contribCut)) <|
      .letE "rate" (v 3 * v 4 / rateScale) <|
      atRate (.min (v 0) contribEach) (v 5) }

def leaveRate := pct "paidLeaveCreditRate" 12500 "12.5 percent" "45S" "45S(a)(2)" "the term “applicable percentage” means 12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point"
def leaveMost := pct "paidLeaveCreditRateMost" 25000 "25 percent" "45S" "45S(a)(2)" "the term “applicable percentage” means 12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point"
def leaveStep := pct "paidLeaveCreditStep" 250 "0.25 percentage points" "45S" "45S(a)(2)" "the term “applicable percentage” means 12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point"
def leaveLeast := ircP "paidLeaveLeastPercent" 50 "count" "50 percent" "45S" "45S(c)(1)(B)" "the rate of payment under the program is not less than 50 percent of the wages normally paid to such employee"
def leaveCredit : Rule :=
  { fn := "PaidLeaveCredit", title := "Credit for paid family and medical leave", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45S(a), (b), (c)(1)(B)"
    doc := "the income tax credit for wages paid during family or medical leave (or, by election, for premiums of a policy that pays them): 12.5% when leave is paid at half of normal wages, rising to 25% at full pay. Nothing below half pay. At most 12 weeks a year for each employee, and only employees below a pay limit."
    inputs := [amt "leaveWages" "Wages paid during leave, or premiums if elected", ⟨"payPercent", "count", 0, 1000, "Leave pay as a percent of normal wages, whole points"⟩]
    body := .letE "rate" (.ifLe leaveLeast (v 1) (.min (leaveRate + (v 1 - leaveLeast) * leaveStep) leaveMost) 0) <| atRate (v 0) (v 2) }

def careRate := pct "childCareCreditRate" 40000 "40 percent" "45F" "45F(a)(1)" "40 percent (50 percent in the case of an eligible small business) of the qualified child care expenditures"
def careRateSmall := pct "childCareCreditRateSmall" 50000 "50 percent" "45F" "45F(a)(1)" "40 percent (50 percent in the case of an eligible small business) of the qualified child care expenditures"
def careRefer := pct "childCareReferralRate" 10000 "10 percent" "45F" "45F(a)(2)" "10 percent of the qualified child care resource and referral expenditures"
def careMost := usd "childCareCreditMost" 50000000 "$500,000" "45F" "45F(b)(1)" "shall not exceed $500,000 ($600,000 in the case of an eligible small business)."
def careMostSmall := usd "childCareCreditMostSmall" 60000000 "$600,000" "45F" "45F(b)(1)" "shall not exceed $500,000 ($600,000 in the case of an eligible small business)."
def careCredit : Rule :=
  { fn := "ChildCareCredit", title := "Credit for employer-provided child care", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45F(a), (b)(1)"
    doc := "the 2026 credit for an employer that builds, runs or pays for child care for its employees: 40% of the cost (50% for a small business) plus 10% of the cost of helping employees find care, at most $500,000 ($600,000 for a small business)."
    inputs := [amt "careCosts" "Child care facility costs and payments to a licensed provider", amt "referralCosts" "Costs of resource and referral services", bizYesNo "smallBusiness" "Is it an eligible small business?"]
    body :=
      .letE "rate" (.ifEq (v 2) 1 careRateSmall careRate) <|
      .letE "most" (.ifEq (v 2) 1 careMostSmall careMost) <|
      .min (halfUp.app [v 0 * v 3 + v 1 * careRefer, rateScale]) (v 4) }

def dutyRate := pct "militaryPayCreditRate" 20000 "20 percent" "45P" "45P(a)" "an amount equal to 20 percent of the sum of the eligible differential wage payments for each of the qualified employees"
def dutyMost := usd "militaryPayCreditWages" 2000000 "$20,000" "45P" "45P(b)(1)" "paid to such employee for the taxable year as does not exceed $20,000."
def dutyCredit : Rule :=
  { fn := "MilitaryDifferentialPayCredit", title := "Credit for topping up pay during military service", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45P(a), (b)(1)"
    doc := "20% of what an employer pays one employee on active duty for more than 30 days to make up the difference between military pay and wages, on at most $20,000 a year."
    inputs := [amt "differentialPay" "Differential wage payments to this employee in the year"], body := atRate (.min (v 0) dutyMost) dutyRate }

def resRate := pct "researchCreditRate" 20000 "20 percent" "41" "41(a)(1)" "20 percent of the excess (if any) of—"
def resLeast := pct "researchBaseLeast" 50000 "50 percent" "41" "41(c)(2)" "In no event shall the base amount be less than 50 percent of the qualified research expenses for the credit year."
def resSimple := pct "researchSimplifiedRate" 14000 "14 percent" "41" "41(c)(4)(A)" "shall be equal to 14 percent of so much of the qualified research expenses for the taxable year as exceeds 50 percent of the average"
def resSimpleBase := pct "researchSimplifiedBase" 50000 "50 percent" "41" "41(c)(4)(A)" "as exceeds 50 percent of the average qualified research expenses for the 3 taxable years preceding the taxable year"
def resNew := pct "researchNewcomerRate" 6000 "6 percent" "41" "41(c)(4)(B)(ii)" "shall be equal to 6 percent of the qualified research expenses for the taxable year."
def research : Rule :=
  { fn := "ResearchCredit", title := "Research credit, regular method", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 41(a)(1), (c)(1), (c)(2)"
    doc := "20% of research expenses above a base amount: the company's fixed-base percentage (3% for the first five years of a newer company) times its average receipts of the last four years, but at least half of this year's research expenses. Before the reduction that some companies elect under section 280C(c)."
    inputs := [amt "researchExpenses" "Qualified research expenses this year", ⟨"fixedBase", "rate", 0, 16000, "Fixed-base percentage, at most 16%"⟩, amt "averageReceipts" "Average gross receipts of the last four years"]
    body := halfUp.app [.max 0 (v 0 * rateScale - .max (v 2 * v 1) (v 0 * resLeast)), rateScale.e * .max 1 (rateScale / resRate)] }
/-- Half of the average of three years is a sixth of their sum. -/
def sixYears : Expr := 3 * .max 1 (rateScale.e / resSimpleBase.e)
def researchSimple : Rule :=
  { fn := "ResearchCreditSimplified", title := "Research credit, simplified method", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 41(c)(4)"
    doc := "14% of research expenses above half of their average over the last three years, or 6% of this year's expenses if any of those three years had none. Before the reduction that some companies elect under section 280C(c)."
    inputs := [amt "researchExpenses" "Qualified research expenses this year", amt "oneYearAgo" "Qualified research expenses last year", amt "twoYearsAgo" "Two years ago", amt "threeYearsAgo" "Three years ago"]
    body :=
      .letE "smallest" (.min (v 1) (.min (v 2) (v 3))) <|
      .letE "simplified" (halfUp.app [.max 0 (v 0 * sixYears - (v 1 + v 2 + v 3)) * resSimple, sixYears * rateScale]) <|
      .ifLe (v 4) 0 (atRate (v 0) resNew) (v 5) }

/-! ## Charitable gifts of individuals -/

def ownerGiftFloor := pct "individualGiftFloor" 500 "0.5 percent" "170" "170(b)(1)(I)" "only to the extent that the aggregate of such contributions exceeds 0.5 percent of the taxpayer’s contribution base for the taxable year."
def giftAfterFloor : Rule :=
  { fn := "CharitableDeductionAfterFloor", title := "Owner's charitable gifts after the 0.5% floor", jur := "federal", cat := "income", records := ["fed-individual-charitable-floor"], cite := "IRC 170(b)(1)(H), (I)"
    doc := "the part of an individual's itemized charitable gifts that can be deducted from 2026: only what exceeds half a percent of adjusted gross income. Gifts made by a partnership or S corporation count at the owner's level."
    inputs := [amt "gifts" "Charitable gifts within the percentage limits", amt "contributionBase" "Adjusted gross income without any loss carryback"]
    body := halfUp.app [.max 0 (v 0 * rateScale - v 1 * ownerGiftFloor), rateScale] }

def specialRules : List Rule :=
  [trustFund, accuracy.rule, substantial, badCheck, excessRefund.rule, prohibited, planExcise.rule, parachute, golden, foundation.rule, selfDeal, selfDealManager, excessBenefit, excessBenefitManager, execPay, endowment, exemptExcise.rule,
   insider.rule, factoring, cobra, planFailure, failureCap, nonconform.rule, pension, rail1Employee, rail1Employer, rail2, houseWages, houseFuta, smallInsurer, imputed, baseIncome, electPay, branchAmount, branch, shipping.rule, reit, fund,
   importedSubstance.rule, procurement.rule, mpf, informal, healthCredit, startupCredit, contribCredit, leaveCredit, careCredit, dutyCredit, research, researchSimple, giftAfterFloor]

/-- Printed figures that appear only in theorems below. They are not constants of the Go code. -/
def futaStep := pct "futaCreditReductionStep" 5000 "5 percent" "3302" "3302(c)(2)(A)(i)" "by 5 percent of the tax imposed by section 3301 with respect to the wages paid by such taxpayer"
def futaCalifornia : Param := ⟨"futaCreditReductionCalifornia2026", 1500, "rate", "1.5%", "IRC 3302(c)(2); IRS Schedule A (Form 940) for 2026", "federal/pubs/f940sa-2026.raw.txt", "The credit reduction rate for California is 0.015 (1.5%)."⟩
def specialCrossChecks : List Param := [futaStep, futaCalifornia]

def specialParams : List Param :=
  [accRate, accGross, accSubstance, accForeign, accCharity, fraudRate, subShare, subLeast, subShareQbi, subLeastCorp, subMostCorp, checkRate, checkFrom, checkFlat, refundRate, ptFirst, ptSecond, planExtra, planExcess, planShort,
   planMulti, planCsec, planStill, planRevert, planRevertHigh, paraMultiple, goldenRate, foundationRate, dealFirst, dealSecond, dealManager, dealRefuse, dealCap, benefitFirst, benefitSecond, benefitManager, benefitCap, execFrom,
   endowLow, endowMid, endowHigh, endowFrom, endowMidFrom, endowHighFrom, endowStudents, fdUndistributed, fdHoldings, fdRisky, fdSpending, eoLobbyExcess, eoLobbyLost, eoPolitical, eoDonorFund, eoDonorBenefit, factorRate, cobraDay,
   cobraFamily, cobraLeast, cobraLeastMore, cobraCapRate, cobraCapMost, planDay, planLeast, planLeastMore, planCapRate, planCapMost, nonconformRate, pensionOnce, pensionRoll, railEmployee, railEmployer, railRep, railBase,
   houseFrom, houseFutaFrom, smallPremium, highestRate, electPoint, electLeast, branchRate, transportRate, reitRate, reitOrdinary, reitGain, fundRate, fundOrdinary, fundGain, importRate, procureRate, mpfRate, mpfLeast26, mpfMost26,
   mpfManual26, informalAuto26, informalManual26, informalCbp26, mpfLeast27, mpfMost27, mpfManual27, informalAuto27, informalManual27, informalCbp27, hcRate, hcRateExempt, hcFree, hcSpan, hcMost, hcWage, startRate, startRateSmall,
   startSmall, startMost, startLeast, startEach, startCap, contribFull, contrib2, contrib3, contrib4, contribCut, contribEach, leaveRate, leaveMost, leaveStep, leaveLeast, careRate, careRateSmall, careRefer, careMost,
   careMostSmall, dutyRate, dutyMost, resRate, resLeast, resSimple, resSimpleBase, resNew, ownerGiftFloor]

example : specialRules.all (·.safe) = true := by decide +kernel

end TaxKernel.Federal
