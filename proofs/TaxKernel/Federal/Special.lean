import TaxKernel.Federal.Penalties
/-!
# Federal taxes, penalties and credits that only special cases meet, 2026

Law: IRC 6662, 6663, 6657, 6672, 6676 (penalties); 4971, 4972, 4975, 4979, 4980 (retirement plans); 280G, 4999 (golden parachutes); 4911, 4912, 4940 to 4945, 4955, 4958, 4960, 4966 to 4968 (exempt organizations);
4985, 5891, 4980B, 4980D, 5000 (stock of expatriated companies, structured settlements, health plans); 3405 (pension withholding); 3201, 3221, 3241 (railroads); 3121(a)(7), 3306(c)(2) as stated in IRS Pub. 15
(household workers); 831(b), 6225, 7519, 884, 887, 4981, 4982, 4671, 5000C (businesses of special kinds); 19 CFR 24.23 (customs processing fees); 41, 45E, 45F, 45P, 45R, 45S (credits); 170(b)(1)(I).

Facts that need judgement (was it fraud, who was responsible, does a treaty apply, is an entry formal) are inputs. A rule answers only: given that fact, how much?

What is left out, and why: customs duties themselves (the tariff schedule is a set of tables by product and origin that is not archived); tier 1 railroad taxes for years after 2026; periodic pension payments, which use the wage
tables in `Withholding.lean`; the overall limit on business credits (IRC 38(c)); the indexed pay limit of 45S. `research/notes-federal-special.md` has the details.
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
def valuationMin := usd "valuationPenaltyThreshold" 500000 "$5,000" "6662" "6662(e)(2)" "attributable to substantial valuation misstatements under chapter 1 exceeds $5,000"
def valuationCorp := usd "valuationPenaltyCorporateThreshold" 1000000 "$10,000" "6662" "6662(e)(2)" "$10,000 in the case of a corporation other than an S corporation or a personal holding company"
def accuracyRates : Rated :=
  { fn := "AccuracyOrFraudPenalty", title := "Penalty for paying too little tax through error or fraud", jur := "federal", cat := "penalty", records := ["fed-accuracy-fraud-penalties"], cite := "IRC 6662(a), (h), (i), (j), (l), 6663(a)"
    doc := "the penalty on the part of an income or payroll tax underpayment that has one of these causes: 20% for negligence or a substantial understatement, 40% or 50% for the graver cases the law lists, 75% for fraud. One part of an underpayment bears one of these rates, never two."
    input := amt "underpayment" "Part of the underpayment with this cause", kind := ("cause", "Cause of this part of the underpayment")
    first := { label := "Negligence or substantial understatement", first := accRate }
    rest := [{ label := "Gross chapter 1 valuation misstatement", first := accGross }, { label := "Undisclosed transaction without economic substance", first := accSubstance },
      { label := "Undisclosed foreign financial asset", first := accForeign }, { label := "Overstated gift deduction of a person who does not itemize", first := accCharity }, { label := "Fraud", first := fraudRate }]
    per := rateScale }

def accuracy : Rule :=
  { accuracyRates.rule with
    inputs := accuracyRates.rule.inputs ++ [amt "annualValuation" "Annual underpayment from all substantial income tax valuation misstatements",
      bizYesNo "corporation" "Is the taxpayer a corporation other than an S corporation or a personal holding company?"]
    body := .letE "threshold" (.ifEq (v 3) 1 valuationCorp valuationMin) <|
      .letE "rate" (pickE (v 1) 0 accuracyRates.first accuracyRates.rest) <|
      .letE "penalty" (atRate (v 0) (v 5)) <|
      .ifEq (v 1) 1 (.ifLe (v 2) (v 4) 0 (v 6)) (v 6) }

def subShare := pct "understatementShare" 10000 "10 percent" "6662" "6662(d)(1)(A)(i)" "(i) 10 percent of the tax required to be shown on the return for the taxable year, or (ii) $5,000."
def subLeast := usd "understatementLeast" 500000 "$5,000" "6662" "6662(d)(1)(A)(ii)" "(i) 10 percent of the tax required to be shown on the return for the taxable year, or (ii) $5,000."
def subShareQbi := pct "understatementShareQbi" 5000 "5 percent" "6662" "6662(d)(1)(C)" "who claims any deduction allowed under section 199A for the taxable year, subparagraph (A) shall be applied by substituting “5 percent” for “10 percent”."
def subLeastCorp := usd "understatementLeastCorporation" 1000000 "$10,000" "6662" "6662(d)(1)(B)(i)" "(i) 10 percent of the tax required to be shown on the return for the taxable year (or, if greater, $10,000), or (ii) $10,000,000."
def subMostCorp := usd "understatementMostCorporation" 1000000000 "$10,000,000" "6662" "6662(d)(1)(B)(ii)" "(i) 10 percent of the tax required to be shown on the return for the taxable year (or, if greater, $10,000), or (ii) $10,000,000."
def energyShare := pct "understatementEnergyShare" 1000 "1 percent" "6662" "6662(m)" "by substituting “1 percent” for “10 percent” each place it appears"
def substantial : Rule :=
  { fn := "IsSubstantialUnderstatement", title := "Is an income tax understatement substantial?", jur := "federal", cat := "penalty", unit := "flag", records := ["fed-accuracy-fraud-penalties"], cite := "IRC 6662(d)(1)"
    doc := "1 when the adjusted understatement strictly exceeds the applicable income tax threshold."
    inputs := [amt "understatement" "Correct tax less tax shown net of rebates before reductions, without section 6662A items", amt "correctTax" "Tax required to be shown on the return",
      choice "taxpayer" "Who filed the return" ["Individual or other", "Claims the QBI deduction", "C corporation other than a personal holding company", "Personal holding company"], bizYesNo "energyDisallowed" "Was a 45X, 45Y or 48E credit disallowed for overstating the material assistance cost ratio?",
      amt "reduction" "Portion supported by the penalty worksheet, counted once",
      choice "basis" "Ground for the reduction on the penalty worksheet" ["No reduction", "Substantial authority", "Disclosure with reasonable basis", "Both on separate items"]]
    body :=
      .letE "share" (.ifEq (v 3) 1 energyShare (.ifEq (v 2) 1 subShareQbi subShare)) <|
      .letE "least" (.ifEq (v 2) 2 subLeastCorp subLeast) <|
      .letE "general" (.max (v 1 * v 6) (v 7 * rateScale)) <|
      .letE "limit" (.ifEq (v 2) 2 (.min (v 8) (subMostCorp * rateScale)) (v 8)) <|
      .letE "adjusted" (.ifEq (v 5) 0 (v 0) (v 0 - v 4)) <|
      .ifLe (v 10 * rateScale) (v 9) 0 1 }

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
/-- The highest value while the act stood. The taxable period begins on the date of the act, so this is never less than the value on that date. -/
def highestValue : Input := amt "highestValue" "Highest value of the amount involved at any time in the taxable period (only counts if left uncorrected)"
def prohibited : Rule :=
  { fn := "ProhibitedTransactionTax", title := "Tax on dealings between a retirement plan and its insiders", jur := "federal", cat := "excise", records := ["fed-retirement-plan-excises"], cite := "IRC 4975(a), (b), (f)(4)"
    doc := "the tax when a retirement plan lends to, buys from or otherwise deals with its sponsor or another insider, or when employee deferrals are deposited late: 15% of the amount involved, valued on the day of the transaction, for each year or part of a year; plus 100% of its highest value in the period if it is not corrected in time."
    conditions :=
      [⟨"The plan’s Form 5330 worksheet names this participant in the transaction beyond acting solely as a fiduciary.", "IRC 4975", "federal/usc/sections/s4975.txt", "There is hereby imposed a tax on each prohibited transaction. The rate of tax shall be equal to 15 percent of the amount involved with respect to the prohibited transaction for each year (or part thereof) in the taxable period. The tax imposed by this subsection shall be paid by any disqualified person who participates in the prohibited transaction (other than a fiduciary acting only as such)."⟩,
       ⟨"The transaction schedule lists a sale, lease, loan, goods, services, personal benefit from plan assets or fiduciary payment.", "IRC 4975", "federal/usc/sections/s4975.txt", "(A) sale or exchange, or leasing, of any property between a plan and a disqualified person; (B) lending of money or other extension of credit between a plan and a disqualified person; (C) furnishing of goods, services, or facilities between a plan and a disqualified person; (D) transfer to, or use by or for the benefit of, a disqualified person of the income or assets of a plan; (E) act by a disqualified person who is a fiduciary whereby he deals with the income or assets of a plan in his own interest or for his own account; or (F) receipt of any consideration for his own personal account by any disqualified person who is a fiduciary from any party dealing with the plan in connection with a transaction involving the income or assets of the plan."⟩,
       ⟨"The plan file contains no individual or class exemption covering this transaction.", "IRC 4975", "federal/usc/sections/s4975.txt", "(2) Special exemption The Secretary shall establish an exemption procedure for purposes of this subsection. Pursuant to such procedure, he may grant a conditional or unconditional exemption of any disqualified person or transaction, orders of disqualified persons or transactions, from all or part of the restrictions imposed by paragraph (1) of this subsection. Action under this subparagraph may be taken only after consultation and coordination with the Secretary of Labor. The Secretary may not grant an exemption under this paragraph unless he finds that such exemption is—"⟩,
       ⟨"This is not an ordinary secured participant loan made under plan terms on equal terms at reasonable interest.", "IRC 4975", "federal/usc/sections/s4975.txt", "Except as provided in subsection (f)(6), the prohibitions provided in subsection (c) shall not apply to— (1) any loan made by the plan to a disqualified person who is a participant or beneficiary of the plan if such loan— (A) is available to all such participants or beneficiaries on a reasonably equivalent basis, (B) is not made available to highly compensated employees (within the meaning of section 414(q)) in an amount greater than the amount made available to other employees, (C) is made in accordance with specific provisions regarding such loans set forth in the plan, (D) bears a reasonable rate of interest, and (E) is adequately secured;"⟩,
       ⟨"The charge is not reasonable pay for necessary office space or plan services.", "IRC 4975", "federal/usc/sections/s4975.txt", "(2) any contract, or reasonable arrangement, made with a disqualified person for office space, or legal, accounting, or other services necessary for the establishment or operation of the plan, if no more than reasonable compensation is paid therefor;"⟩]
    inputs := [amt "amountInvolved" "Amount involved on the day of the transaction (for a loan, the interest)", startedYears, bizYesNo "notCorrected" "Was it left uncorrected at the end of the taxable period?", highestValue]
    body := .letE "second" (.ifEq (v 2) 1 (.max (v 0) (v 3) * ptSecond) 0) <| halfUp.app [v 0 * (v 1 * ptFirst) + v 4, rateScale] }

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
    doc := "the excess for one change-of-control payment. Compute each payment separately using the other payments’ total present value."
    inputs := [amt "payments" "This payment contingent on the change of control", amt "presentValue" "Present value of this payment at the change", amt "baseAmount" "Annualized includible compensation during the base period",
      amt "reasonablePay" "Eligible part of this payment proven by clear and convincing evidence to be reasonable past pay", bizYesNo "exempt" "Could the company be an S corporation, or did the owners of a private company approve the payments by a vote of more than 75%?", amt "otherPresentValue" "Present value of all other covered payments (zero for a single payment)"]
    body := .ifEq (v 4) 1 0 <|
      .ifLe (v 2 * paraMultiple) (v 1 + v 5)
        (.letE "share" (.ifEq (v 5) 0 (v 2)
          (.letE "total" (.max 1 (v 1 + v 5)) <|
           .letE "high" (v 2 / 1000000) <|
           .letE "low" (.min 999999 (.max 0 (v 2 - v 7 * 1000000))) <|
           .letE "whole" (.min (v 7) (v 7 * v 1 / v 6)) <|
           .letE "carry" (.min 2000000000000 (.max 0 (v 7 * v 1 - v 9 * v 6))) <|
           v 9 * 1000000 + halfUp.app [v 10 * 1000000 + v 8 * v 1, v 6])) <|
         .max 0 (v 0 - .max (v 6) (v 3))) 0 }
def golden : Rule :=
  { fn := "GoldenParachuteTax", title := "Executive's tax on a golden parachute", jur := "federal", cat := "excise", records := ["fed-golden-parachute"], cite := "IRC 4999(a), 280G"
    doc := "the 20% excise tax for one payment. Repeat for every covered payment."
    inputs := parachute.inputs, body := atRate (parachute.app [v 0, v 1, v 2, v 3, v 4, v 5]) goldenRate }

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
def dealConditions : List Condition :=
  [⟨"The foundation’s Form 4720 transaction schedule identifies a property deal, credit, goods, services, compensation, use of assets or payment agreement with a government official.", "IRC 4941", "federal/usc/sections/s4941.txt", "For purposes of this section, the term “self-dealing” means any direct or indirect— (A) sale or exchange, or leasing, of property between a private foundation and a disqualified person; (B) lending of money or other extension of credit between a private foundation and a disqualified person; (C) furnishing of goods, services, or facilities between a private foundation and a disqualified person; (D) payment of compensation (or payment or reimbursement of expenses) by a private foundation to a disqualified person; (E) transfer to, or use by or for the benefit of, a disqualified person of the income or assets of a private foundation; and (F) agreement by a private foundation to make any payment of money or other property to a government official (as defined in section 4946(c)), other than an agreement to employ such individual for any period after the termination of his government service if such individual is terminating his government service within a 90-day period."⟩,
   ⟨"This was not free credit, goods, services or space provided to the foundation solely for its charitable work.", "IRC 4941", "federal/usc/sections/s4941.txt", "(B) the lending of money by a disqualified person to a private foundation shall not be an act of self-dealing if the loan is without interest or other charge (determined without regard to section 7872) and if the proceeds of the loan are used exclusively for purposes specified in section 501(c)(3); (C) the furnishing of goods, services, or facilities by a disqualified person to a private foundation shall not be an act of self-dealing if the furnishing is without charge and if the goods, services, or facilities so furnished are used exclusively for purposes specified in section 501(c)(3);"⟩,
   ⟨"The foundation did not offer the same goods, services or facilities to the public on equal terms.", "IRC 4941", "federal/usc/sections/s4941.txt", "(D) the furnishing of goods, services, or facilities by a private foundation to a disqualified person shall not be an act of self-dealing if such furnishing is made on a basis no more favorable than that on which such goods, services, or facilities are made available to the general public;"⟩,
   ⟨"The payment is not ordinary compensation or reimbursement to a nonofficial for necessary personal services at reasonable rates.", "IRC 4941", "federal/usc/sections/s4941.txt", "(E) except in the case of a government official (as defined in section 4946(c)), the payment of compensation (and the payment or reimbursement of expenses) by a private foundation to a disqualified person for personal services which are reasonable and necessary to carrying out the exempt purpose of the private foundation shall not be an act of self-dealing if the compensation (or payment or reimbursement) is not excessive;"⟩,
   ⟨"This was not an equal-terms corporate reorganization or redemption at fair market value.", "IRC 4941", "federal/usc/sections/s4941.txt", "(F) any transaction between a private foundation and a corporation which is a disqualified person (as defined in section 4946(a)), pursuant to any liquidation, merger, redemption, recapitalization, or other corporate adjustment, organization, or reorganization, shall not be an act of self-dealing if all of the securities of the same class as that held by the foundation are subject to the same terms and such terms provide for receipt by the foundation of no less than fair market value;"⟩]
def selfDeal : Rule :=
  { fn := "SelfDealingTax", title := "Tax on dealing with one's own private foundation", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4941(a)(1), (b)(1), (e)(2)"
    doc := "the tax on a founder, relative or business that deals with a private foundation it is connected to: 10% of the amount involved, valued on the day of the act, for each year or part of a year; plus 200% of its highest value in the period if the act is not undone in time."
    conditions := dealConditions ++ [ircIf "The Form 4720 schedule names this person as participating beyond managing the foundation" "4941" "4941(a)(1)" "shall be paid by any disqualified person (other than a foundation manager acting only as such) who participates in the act of self-dealing."]
    inputs := [amt "amountInvolved" "Amount involved on the day of the act", startedYears, bizYesNo "notCorrected" "Was it left uncorrected at the end of the taxable period?", highestValue]
    body := .letE "second" (.ifEq (v 2) 1 (.max (v 0) (v 3) * dealSecond) 0) <| halfUp.app [v 0 * (v 1 * dealFirst) + v 4, rateScale] }
def selfDealManager : Rule :=
  { fn := "SelfDealingManagerTax", title := "Tax on a foundation manager who approved self-dealing", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4941(a)(2), (b)(2), (c), (e)(2)"
    doc := "the tax on the managers who took part, for one act: 5% of the amount involved for each year or part of a year, at most $20,000, unless the participation was not willful and had reasonable cause; plus 50% of its highest value in the period, again at most $20,000, for refusing to undo the act. Managers who are liable for the same act owe this amount together, not each."
    conditions := dealConditions ++ [ircIf "The manager knew about and participated in the transaction identified as self-dealing on Form 4720" "4941" "4941(a)(2)" "there is hereby imposed on the participation of any foundation manager in an act of self-dealing between a disqualified person and a private foundation, knowing that it is such an act, a tax equal to 5 percent"]
    inputs := [amt "amountInvolved" "Amount involved on the day of the act", startedYears, bizYesNo "excused" "Was the participation not willful and due to reasonable cause?",
      bizYesNo "refused" "Was the act left uncorrected and did the manager refuse to agree to all or part of the correction?", highestValue]
    body :=
      .letE "first" (.ifEq (v 2) 1 0 (.min (atRate (v 0) (v 1 * dealManager)) dealCap)) <|
      .letE "second" (.ifEq (v 3) 1 (.min (atRate (.max (v 0) (v 4)) dealRefuse) dealCap) 0) <| v 5 + v 6 }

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
    doc := "10% of the excess benefit, limited to $20,000 shared by managers for one transaction."
    inputs := [amt "excessBenefit" "Value received above value given", bizYesNo "excused" "Was participation both nonwillful and due to reasonable cause?"], body := .ifEq (v 1) 1 0 (.min (atRate (v 0) benefitManager) benefitCap) }

def execFrom := usd "exemptExecutivePayFrom" 100000000 "$1,000,000" "4960" "4960(a)(1)" "with respect to employment of any covered employee in excess of $1,000,000, plus"
def execPay : Rule :=
  { fn := "ExemptOrganizationExecutivePayTax", title := "Exempt organization's tax on executive pay over $1 million", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4960(a), 11(b)"
    doc := "the combined tax across related employers on vested pay over $1 million and excess separation payments for one covered employee."
    inputs := [amt "pay" "Covered vested pay across related employers excluding excess parachute payments", amt "excessParachute" "Excess parachute payment"]
    body := atRate (.max 0 (v 0 - execFrom) + v 1) corpRate }

def endowLow := pct "endowmentRateLow" 1400 "1.4 percent" "4968" "4968(b)(1)" "(1) 1.4 percent in the case of an institution with a student adjusted endowment of at least $500,000, and not in excess of $750,000,"
def endowMid := pct "endowmentRateMiddle" 4000 "4 percent" "4968" "4968(b)(2)" "(2) 4 percent in the case of an institution with a student adjusted endowment in excess of $750,000, and not in excess of $2,000,000, and"
def endowHigh := pct "endowmentRateHigh" 8000 "8 percent" "4968" "4968(b)(3)" "(3) 8 percent in the case of an institution with a student adjusted endowment in excess of $2,000,000."
def endowFrom := usd "endowmentLowFrom" 50000000 "$500,000" "4968" "4968(b)(1)" "(1) 1.4 percent in the case of an institution with a student adjusted endowment of at least $500,000, and not in excess of $750,000,"
def endowMidFrom := usd "endowmentMiddleAbove" 75000000 "$750,000" "4968" "4968(b)(2)" "(2) 4 percent in the case of an institution with a student adjusted endowment in excess of $750,000, and not in excess of $2,000,000, and"
def endowHighFrom := usd "endowmentHighAbove" 200000000 "$2,000,000" "4968" "4968(b)(3)" "(3) 8 percent in the case of an institution with a student adjusted endowment in excess of $2,000,000."
def endowStudents := ircP "endowmentStudentsFrom" 3000 "count" "3,000" "4968" "4968(c)(1)" "(1) which had at least 3,000 tuition-paying students during the preceding taxable year,"
def endowUsShare := pct "endowmentUnitedStatesShare" 50000 "50 percent" "4968" "4968(c)(2)" "(2) more than 50 percent of the tuition-paying students of which are located in the United States,"
def endowment : Rule :=
  { fn := "UniversityEndowmentTax", title := "Private university tax on investment income", jur := "federal", cat := "excise", records := ["fed-exempt-organization-excises"], cite := "IRC 4968(a) to (e)"
    doc := "the yearly tax on the net investment income of a private university with at least 3,000 tuition-paying students, more than half of them in the United States. The rate depends on endowment per student: 1.4% from $500,000, 4% above $750,000, 8% above $2,000,000, each on all of the income. Students are counted as a daily average, with part-time students as fractions of a full-time one."
    conditions :=
      [ircIf "The institution is a college or university that may take part in federal student aid programs" "4968" "4968(c); 25A(f)(2)" "the term “applicable educational institution” means an eligible educational institution (as defined in section 25A(f)(2))—",
       ircIf "It is not a State college or university" "4968" "4968(c)(4)" "(4) which is not described in the first sentence of section 511(a)(2)(B) (relating to State colleges and universities).",
       ⟨"The taxable year of the institution begins after December 31, 2025", "Pub. L. 119-21, sec. 70415(c), note to IRC 4968", usc "4968", "shall apply to taxable years beginning after December 31, 2025.”"⟩]
    inputs := [huge "netInvestmentIncome" "Net investment income for the year", huge "endowment" "Value of assets not used directly for education, at the end of last year", ⟨"students", "count", 1, 5000000, "Students, full-time equivalent"⟩,
      headcount "tuitionPayingStudents" "Tuition-paying students last year, full-time equivalent", headcount "tuitionPayingInUnitedStates" "How many of these tuition-paying students are located in the United States"]
    body :=
      .letE "rate" (.ifLe endowStudents (v 3) (.ifLe (v 4 * rateScale) (v 3 * endowUsShare) 0
        (.ifLe (v 2 * endowFrom) (v 1) (.ifLe (v 1) (v 2 * endowMidFrom) endowLow (.ifLe (v 1) (v 2 * endowHighFrom) endowMid endowHigh)) 0)) 0) <|
      atRate (v 0) (v 5) }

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
    doc := "the 20% tax on stock compensation held around expatriation."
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
def excusedDays : Input := ⟨"excusedDays", "count", 0, 3660, "Days excused by reasonable diligence or timely correction with reasonable cause and no willful neglect (30 days from discovery, special church plan period under 414(e)(4)(C))"⟩
def noticeInput : Input := choice "foundByIrs" "Did the failure occur or continue during the examined period and remain uncorrected when notice was sent?" ["No", "Yes and minor", "Yes and more than minor"]
def cobra : Rule :=
  { fn := "CobraFailureTax", title := "Tax for not offering COBRA coverage", jur := "federal", cat := "excise", records := ["fed-health-plan-penalties"], cite := "IRC 4980B(b), (c)(1) to (c)(3)"
    doc := "the COBRA charge for one event before annual limits or waivers. Count through the earlier of correction and six months after required coverage ends, disregarding nonpayment of premiums. Both periods start on the failure date."
    inputs := [⟨"beneficiaries", "count", 0, 100, "People who lost coverage through the same event"⟩, ⟨"days", "count", 0, 3660, "Days from the first failure through retroactive correction or the calculation date, inclusive"⟩,
      ⟨"excusedDays", "count", 0, 3660, "Days excused within the shorter period on the COBRA correction log"⟩, noticeInput, bizYesNo "smallAtEvent" "Did all plan employers normally have fewer than 20 employees on a typical business day in the calendar year before the qualifying event?", bizYesNo "exemptPlan" "Is this a government or church plan?",
      ⟨"deadlineDays", "count", 0, 3660, "Days from that same failure through six months after the required coverage end on the administrator’s schedule, inclusive. Ignore any earlier cutoff for unpaid premiums. Enter zero if already past that date."⟩]
    body := .ifEq (v 4) 1 0 <| .ifEq (v 5) 1 0 <|
      .letE "period" (.min (v 1) (v 6)) <|
      .letE "perDay" (.min (v 0 * cobraDay) cobraFamily) <|
      .letE "full" (v 7 * v 8) <|
      .letE "counted" (.max 0 (v 7 - v 2) * v 8) <|
      .letE "least" (.ifEq (v 3) 0 0 (.ifEq (v 3) 1 cobraLeast cobraLeastMore)) <|
      .max (v 10) (.min (v 0 * v 11) (v 9)) }
def planFailure : Rule :=
  { fn := "HealthPlanFailureTax", title := "Tax for a group health plan that breaks federal rules", jur := "federal", cat := "excise", records := ["fed-health-plan-penalties"], cite := "IRC 4980D(b), (c)(1), (c)(2)"
    doc := "the daily plan tax after excused days, examination minimum, waiver and the insured small employer exception under IRC 4980D(d)."
    inputs := [headcount "individuals" "People affected", failureDays, excusedDays, noticeInput, bizYesNo "churchPlan" "Is this a church plan under section 414(e)?", amt "waiver" "Amount the IRS waived for this failure for reasonable cause without willful neglect",
      bizYesNo "insured" "Does one insurer contract provide all plan coverage?",
      bizYesNo "issuer" "Did only the insurer’s coverage cause the failure?",
      bizYesNo "staff" "Counting related employers together, was the prior business-day average 2 to 50 employees with at least two on plan day one? New employers use this year’s expected average.",
      bizYesNo "newborn" "Does the failure concern childbirth hospital stays under section 9811?"]
    body :=
      .letE "perDay" (v 0 * planDay) <|
      .letE "full" (v 1 * v 10) <|
      .letE "counted" (.max 0 (v 1 - v 2) * v 10) <|
      .letE "least" (.ifEq (v 4) 1 0 (.ifEq (v 3) 0 0 (.ifEq (v 3) 1 planLeast planLeastMore))) <|
      .letE "charge" (.max (v 12) (.min (v 0 * v 13) (v 11))) <|
      .letE "net" (.ifEq (v 5) 0 (v 14) (.max 0 (v 14 - v 5))) <|
      .ifEq (v 6) 1 (.ifEq (v 7) 1 (.ifEq (v 8) 1 (.ifEq (v 9) 1 (v 15) 0) (v 15)) (v 15)) (v 15) }
def failureCap : Rule :=
  { fn := "HealthPlanFailureYearLimit", title := "Yearly limit on health plan taxes for honest mistakes", jur := "federal", cat := "excise", records := ["fed-health-plan-penalties"], cite := "IRC 4980B(c)(4)(A), 4980D(c)(3)(A)"
    doc := "the annual cap on a single employer’s eligible health plan taxes."
    inputs := [amt "taxes" "Taxes for all failures of the year", amt "priorYearCost" "Paid or incurred by the employer or predecessor for group health plans in the previous taxable year", choice "law" "Which tax" ["COBRA (4980B)", "Group health plan rules (4980D)"]]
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
    doc := "withholding on a nonperiodic retirement payment or eligible rollover, using the statutory default or Form W-4R election."
    inputs := [amt "payment" "Taxable amount paid", choice "kind" "Kind of payout" ["One-time payment", "One-time payment with a requested rate including zero", "Eligible rollover distribution paid to the person", "Eligible rollover distribution paid straight to another plan"], bizYesNo "restricted" "Is the TIN missing or IRS-rejected, or is delivery outside the U.S. and possessions without a section 3405(e)(13) exception?", ⟨"percent", "count", 0, 100, "Requested whole percent on Form W-4R (zero if none for a rollover)"⟩]
    body := .letE "requested" (v 3 * (rateScale.e / 100)) <|
      .letE "rate" (.ifEq (v 1) 3 0 (.ifEq (v 1) 2 (.max pensionRoll (v 4))
        (.ifEq (v 1) 0 pensionOnce (.ifEq (v 2) 1 (.max pensionOnce (v 4)) (v 4))))) <|
      atRate (v 0) (v 5) }

/-! ## Railroads and household workers -/

def railNotice : String := "federal/pubs/fr-2025-21000-tier2-2026.htm"
def railEmployee : Param := ⟨"railroadTier2Employee", 4900, "rate", "4.9 percent", "IRC 3201(b), 3241; 90 FR 53444 (2026), 91 FR 73872 (2027)", railNotice, "The tier 2 tax rate for 2026 under section 3201(b) on employees is 4.9 percent of compensation."⟩
def railEmployer : Param := ⟨"railroadTier2Employer", 13100, "rate", "13.1 percent", "IRC 3221(b), 3241; 90 FR 53444 (2026), 91 FR 73872 (2027)", railNotice, "The tier 2 tax rate for 2026 under section 3221(b) on employers is 13.1 percent of compensation."⟩
def railRep : Param := ⟨"railroadTier2Representative", 13100, "rate", "13.1 percent", "IRC 3211(b), 3241; 90 FR 53444 (2026), 91 FR 73872 (2027)", railNotice, "The tier 2 tax rate for 2026 under section 3211(b) on employee representatives is 13.1 percent of compensation."⟩
def railBase : Param := ⟨"railroadTier2Base", 13710000, "cents", "$137,100", "IRC 3231(e)(2)(B)(ii); SSA notice for 2026", "federal/pubs/fr-2025-19763-ssa-2026.raw.txt", "The old-law contribution and benefit base for 2026 is $137,100."⟩
def specialYear : Input := choice "year" "Year of payment or start of tax year" ["2026", "2027"]
def railTier1Base27 : Param := ⟨"railroadTier1Base2027", 19230000, "cents", "$192,300", "IRC 3231(e)(2)(B)(i), Social Security notice for 2027", "federal/pubs/fr-2026-21796-ssa-2027.raw.txt", "The OASDI contribution and benefit base is $192,300 for remuneration paid in 2027"⟩
def railroadPay := checkInputs "Covered railroad compensation in this paycheck" "Earlier covered compensation this year including qualifying predecessors and common paymaster disbursements"
def rail1Employee : Rule :=
  { fn := "RailroadTier1Employee", title := "Railroad retirement tax, tier 1, employee", jur := "federal", cat := "payroll", records := ["fed-railroad-retirement"], cite := "IRC 3201(a), 3101(a), (b), 3231(e)(2); 26 CFR 31.3201-2"
    doc := "the tier 1 tax withheld from a railroad employee's paycheck. It takes the place of Social Security and Medicare and uses the same rates and yearly limit."
    inputs := railroadPay ++ [specialYear]
    body := .letE "base" (.ifEq (v 2) 0 ssWageBase railTier1Base27) <|
      halfUp.app [.min (v 0) (.max 0 (v 3 - v 1)) * ssRateEmployee + v 0 * medRateEmployee + .min (v 0) (.max 0 (v 0 + v 1 - addMedWithholdFrom)) * addMedRate, rateScale] }
def rail1Employer : Rule :=
  { fn := "RailroadTier1Employer", title := "Railroad retirement tax, tier 1, employer", jur := "federal", cat := "payroll", records := ["fed-railroad-retirement"], cite := "IRC 3221(a), 3111(a), (b), 3231(e)(2)"
    doc := "the tier 1 tax a railroad pays on a paycheck: the employer rates of Social Security and Medicare, 6.2% up to the yearly limit and 1.45% on all pay."
    inputs := railroadPay ++ [specialYear]
    body := .letE "base" (.ifEq (v 2) 0 ssWageBase railTier1Base27) <|
      halfUp.app [.min (v 0) (.max 0 (v 3 - v 1)) * ssRateEmployer + v 0 * medRateEmployer, rateScale] }
def railBase27 : Param := ⟨"railroadBase2027", 14280000, "cents", "$142,800", "SSA old-law base for 2027", "federal/pubs/fr-2026-21796-ssa-2027.raw.txt", "The old-law contribution and benefit base for 2027 is $142,800."⟩
def houseFrom27 : Param := ⟨"householdWagesFrom2027", 310000, "cents", "$3,100", "IRS Publication 926 (2027)", "federal/pubs/p926.txt", "Pay cash wages of $3,100 or more in 2027 to any one household"⟩
def special27 (name : String) (val : Int) (shown cite quote : String) : Param :=
  ⟨name, val, "cents", shown, "Rev. Proc. 2026-35, IRC " ++ cite, "federal/pubs/rp-26-35.txt", quote⟩
def premium27 := special27 "smallInsurerPremiumsMost2027" 300000000 "$3,000,000" "831" "premiums or direct written premiums (whichever is greater) is $3,000,000 to elect"
def hcWage27 := special27 "smallHealthCreditWage2027" 3516204 "$35,162.04" "45R" "beginning in 2027, the dollar amount in effect under § 45R(d)(3)(B) is $35,162.04."
def careMost27 := special27 "childCareLimit2027" 51594367 "$515,943.67" "45F" "maximum allowable credit under § 45F(b) is $515,943.67"
def careSmall27 := special27 "childCareSmallLimit2027" 61913240 "$619,132.40" "45F" "$619,132.40 in the case of an eligible small business"
def contribWageLimit : Param := ⟨"planContributionWageLimit", 11000000, "cents", "$110,000", "IRC 45E(f)(2)(C), Notice 2025-67", "federal/pubs/n-25-67.txt", "credit for certain employer contributions is increased from $105,000 to $110,000."⟩
def rail2 : Rule :=
  { fn := "RailroadTier2", title := "Railroad retirement tax, tier 2", jur := "federal", cat := "payroll", records := ["fed-railroad-retirement"], cite := "IRC 3201(b), 3211(b), 3221(b), 3241; 90 FR 53444 (2026), 91 FR 73872 (2027)"
    doc := "tier 2 tax on railroad compensation up to the annual old-law base."
    inputs := railroadPay ++ [choice "payer" "Who pays" ["Employee", "Railroad", "Employee representative"], specialYear]
    body :=
      .letE "rate" (.ifEq (v 2) 0 railEmployee (.ifEq (v 2) 1 railEmployer railRep)) <|
      .letE "base" (.ifEq (v 3) 0 railBase railBase27) <|
      atRate (.min (v 0) (.max 0 (v 5 - v 1))) (v 4) }

def houseFrom : Param := ⟨"householdWagesFrom", 300000, "cents", "$3,000", "IRC 3121(a)(7)(B), (x); IRS Pub. 15 (2026)", p15, "Social security and Medicare taxes apply to the wages of household workers you pay $3,000 or more in cash wages in 2026."⟩
def houseFutaFrom : Param := ⟨"householdFutaQuarterFrom", 100000, "cents", "$1,000", "IRC 3306(a)(3); IRS Pub. 15 (2026), sec. 14", p15, "cash wages of $1,000 or more to household employees in any calendar quarter in 2025 or 2026."⟩
def houseWages : Rule :=
  { fn := "HouseholdWagesTaxable", title := "Household worker's wages subject to Social Security and Medicare", jur := "federal", cat := "payroll", records := ["fed-household-employment"], cite := "IRC 3121(a)(7)(B), (x); IRS Pub. 15 (2026)"
    doc := "cash wages subject to Social Security and Medicare once the annual household threshold is reached."
    inputs := [amt "cashWages" "Cash wages paid to this worker in the year", specialYear], body := .letE "threshold" (.ifEq (v 1) 0 houseFrom houseFrom27) <| .ifLe (v 2) (v 0) (v 0) 0 }
def houseFuta : Rule :=
  { fn := "HouseholdOwesFuta", title := "Does a household employer owe FUTA tax?", jur := "federal", cat := "payroll", unit := "flag", records := ["fed-household-employment"], cite := "IRC 3306(a)(3); IRS Pub. 15 (2026), sec. 14"
    doc := "1 if cash wages to all household workers together reached $1,000 in any calendar quarter of this year or last year. Then FUTA tax is due on the first $7,000 of each worker's wages this year."
    inputs := [amt "highestQuarterThisYear" "Highest total of cash wages in one quarter of 2026", amt "highestQuarterLastYear" "Highest total of cash wages in one quarter of 2025"]
    body := .ifLe houseFutaFrom (.max (v 0) (v 1)) 1 0 }

/-! ## Businesses of special kinds -/

def smallPremium : Param := ⟨"smallInsurerPremiumsMost", 290000000, "cents", "$2,900,000", "IRC 831(b)(2)(A)(i); Rev. Proc. 2025-32, sec. 4.37", rp2532pen, "(whichever is greater) is $2,900,000 to elect the alternative tax for certain small companies"⟩
def smallInsurer : Rule :=
  { fn := "SmallInsuranceCompanyTax", title := "Income tax of a small insurance company", jur := "federal", cat := "income", records := ["fed-small-insurance-company"], cite := "IRC 831(a), (b), 11(b); Rev. Proc. 2025-32, sec. 4.37"
    doc := "the corporate tax on all taxable income or, for a qualifying electing insurer, investment income only."
    inputs := [signed "taxableIncome" "Taxable income under the general rule", signed "investmentIncome" "Taxable investment income", amt "premiums" "Greater of total net and total direct written premiums for all companies in the controlled group (more than 50% ownership test)",
      bizYesNo "elected" "Does the election file show an active 831(b) election with a completed diversification schedule for this year?", specialYear]
    body := .letE "limit" (.ifEq (v 4) 0 smallPremium premium27) <| .ifEq (v 3) 1 (.ifLe (v 2) (v 5) (corporate.app [v 1]) (corporate.app [v 0])) (corporate.app [v 0]) }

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
    inputs := [amt "netIncome" "Base-year net income after adding back guaranteed partner payments, with a floor of zero", ⟨"deferralMonths", "count", 0, 11, "Months from the start of the fiscal year to December 31"⟩, amt "ownerPayments" "Payments to owners during the base year that are income to them, such as salary",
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
def branchIf : List Condition :=
  [⟨"The company did not end all of its U.S. business completely in this year", "26 CFR 1.884-2T(a)(1)", "federal/cfr/t26/part1.txt", "A foreign corporation shall not be subject to the branch profits tax for the taxable year in which it completely terminates all of its U.S. trade or business within the meaning of paragraph (a)(2) of this section."⟩,
   ⟨"The corporation did not transfer part or all of its US assets to a US corporation it controlled in exchange for stock or securities under section 351.", "26 CFR 1.884-2T(d)(1)–(3)", "federal/cfr/t26/part1.txt", "(d) Incorporation under section 351—(1) In general. The following rules apply to the transfer by a foreign corporation engaged (or deemed engaged) in the conduct of a U.S. trade or business (the “transferor”) of part or all of its U.S. assets to a U.S. corporation (the “transferee”) in exchange for stock or securities in the transferee in a transaction that qualifies under section 351(a) (a “section 351 transaction”), provided that immediately after the transaction, the transferor is in control (as defined in section 368(c)) of the transferee, without regard to other transferors. (2) Inapplicability of paragraph (a)(1) of this section to section 351 transactions. Paragraph (a)(1) of this section does not apply to exempt the transferor from branch profits tax liability for the taxable year in which a section 351 transaction described in paragraph (d)(1) of this section occurs and shall not apply for any subsequent taxable year of the transferor in which it, or a successor-in-interest, owns stock or securities of a transferee as of the close of the transferor's taxable year. (3) Transferor's dividend equivalent amount for the taxable year in which a section 351 transaction occurs. The dividend equivalent amount of the transferor for the taxable year in which a section 351 transaction described in paragraph (d)(1) of this section occurs shall be determined under the provisions of § 1.884-1, as modified by the provisions of this paragraph (d)(3) provided that the transferee elects under paragraph (d)(4) of this section to be allocated a proportionate amount of the transferor's effectively connected earnings and profits and non-previously taxed accumulated effectively connected earnings and profits and the foreign corporation files a statement as provided in paragraph (d)(5)(i) of this section and complies with the agreement included in such statement with respect to a subsequent disposition of the transferee's stock. (i) U.S. net equity. The transferor's U.S. net equity as of the close of the taxable year shall be determined without regard to any transfer in that taxable year of U.S. assets to or from the transferee pursuant to a section 351 transaction, and without regard to any U.S. liabilities assumed or acquired by the transferee from the transferor in that taxable year pursuant to a section 351 transaction. The transferor's adjusted basis for earnings and profits purposes in U.S. assets transferred to the transferee pursuant to a section 351 transaction shall be the adjusted basis of those assets for earnings and profits purposes immediately prior to the section 351 transaction, increased by the amount of any gain recognized by the transferor on the transfer of such assets in the section 351 transaction to the extent taken into account for earnings and profits purposes. (ii) Effectively connected earnings and profits. Subject to the limitation in paragraph (d)(3)(iii) of this section, the calculation of the transferor's dividend equivalent amount shall take into account the transferor's effectively connected earnings and profits for the taxable year in which a section 351 transaction occurs (including any amount of gain recognized to the transferor pursuant to the section 351 transaction to the extent the gain is taken into account for earnings and profits purposes) and, for purposes of applying the limitation of § 1.884-1(b)(3)(ii), its non-previously taxed accumulated effectively connected earnings and profits, determined without regard to the allocation to the transferee of the transferor's effectively connected earnings and profits and non-previously taxed accumulated effectively connected earnings and profits pursuant to the election under paragraph (d)(4)(i) of this section. (iii) Limitation on dividend equivalent amount. The dividend equivalent amount determined under this paragraph (d)(3) shall not exceed the sum of the transferor's effectively connected earnings and profits and non-previously taxed accumulated effectively connected earnings and profits determined after taking into account the allocation to the transferee of the transferor's earnings pursuant to an election under paragraph (d)(4)(i) of this section."⟩,
   ⟨"The corporate tax return shows no transfer of US assets in a section 381 liquidation or reorganization.", "26 CFR 1.884-2T(c)(1)–(2)", "federal/cfr/t26/part1.txt", "(c) Liquidation, reorganization, etc. of a foreign corporation. The following rules apply to the transfer by a foreign corporation engaged (or deemed engaged) in the conduct of a U.S. trade or business (the “transferor”) of its U.S. assets to another corporation (the “transferee”) in a complete liquidation or reorganization described in section 381(a) (a “section 381(a) transaction”) if the transferor is engaged (or deemed engaged) in the conduct of a U.S. trade or business immediately prior to the section 381(a) transaction. For purposes of this paragraph (c), a section 381(a) transaction is considered to occur in the taxable year that ends on the date of distribution or transfer (as defined in § 1.381(b)-1(b)) pursuant to the section 381(a) transaction. (1) Inapplicability of paragraph (a)(1) of this section to section 381(a) transactions. Paragraph (a)(1) of this section (relating to the complete termination of a U.S. trade or business of a foreign corporation) does not apply to exempt the transferor from branch profits tax liability for the taxable year in which the section 381(a) transaction occurs or in any succeeding taxable year. (2) Transferor's dividend equivalent amount for the taxable year in which a section 381(a) transaction occurs. The dividend equivalent amount for the taxable year, including a short taxable year, in which a section 381(a) transaction occurs shall be determined under the provisions of § 1.884-1, as modified under the provisions of this paragraph (c)(2)."⟩,
   ⟨"The US earnings schedule and related asset and liability figures exclude the special shipping, export, real property stock, insurance and election items listed in section 884(d)(2).", "IRC 884", "federal/usc/sections/s884.txt", "(2) Exception for certain income The term “effectively connected earnings and profits” shall not include any earnings and profits attributable to— (A) income not includible in gross income under paragraph (1) or (2) of section 883(a), (B) income treated as effectively connected with the conduct of a trade or business within the United States under section 921(d) or 926(b) (as in effect before their repeal by the FSC Repeal and Extraterritorial Income Exclusion Act of 2000), (C) gain on the disposition of a United States real property interest described in section 897(c)(1)(A)(ii), (D) income treated as effectively connected with the conduct of a trade or business within the United States under section 953(c)(3)(C), or (E) income treated as effectively connected with the conduct of a trade or business within the United States under section 882(e). Property and liabilities of the foreign corporation treated as connected with such income under regulations prescribed by the Secretary shall not be taken into account in determining the U.S. assets or U.S. liabilities of the foreign corporation."⟩]
def branchAmount : Rule :=
  { fn := "DividendEquivalentAmount", title := "Profit a foreign company takes out of its U.S. branch", jur := "federal", cat := "income", records := ["fed-branch-profits-tax"], cite := "IRC 884(b); 26 CFR 1.884-1(b)"
    conditions := branchIf
    doc := "U.S. business profits after tax, less any growth of the branch's net equity (profit left in the business), plus any fall in it (earlier profit taken out), the latter up to earlier profits not yet taxed. If earlier years ended in a net loss, a fall in equity adds nothing, but the profit of the year itself still counts."
    inputs := [signed "earnings" "Effectively connected earnings and profits of the year", signed "equityStart" "U.S. net equity at the end of last year", signed "equityEnd" "U.S. net equity at the end of this year",
      signed "accumulated" "Earlier effectively connected earnings and profits less the amounts already counted as taken out (negative after net losses)"]
    body :=
      .letE "growth" (v 2 - v 1) <|
      .ifLe 0 (v 4) (.max 0 (v 0 - v 4)) (.max 0 (v 0 + .min (0 - v 4) (.max 0 (v 3)))) }
def branch : Rule :=
  { fn := "BranchProfitsTax", title := "Branch profits tax", jur := "federal", cat := "income", records := ["fed-branch-profits-tax"], cite := "IRC 884(a), (e)"
    conditions := branchIf
    doc := "the 30% tax on profit that a foreign company takes out of its continuing U.S. branch outside incorporation, liquidation or reorganization, on top of the 21% corporate tax. A treaty may set a lower rate."
    inputs := branchAmount.inputs ++ [⟨"treatyRate", "rate", 0, 100000, "Rate in a treaty the company qualifies for (100,000 if none)"⟩]
    body := atRate (branchAmount.app [v 0, v 1, v 2, v 3]) (.min (v 4) branchRate) }

def transportRate := pct "foreignTransportRate" 4000 "4 percent" "887" "887(a)" "a tax equal to 4 percent of such individual’s or corporation’s United States source gross transportation income"
def shipping : Flat :=
  { fn := "ForeignTransportationIncomeTax", title := "Tax on foreign ship and aircraft operators", jur := "federal", cat := "income", records := ["fed-foreign-shipping-air-income"], cite := "IRC 887(a)"
    doc := "the 4% tax on gross U.S. transportation income."
    input := amt "grossIncome" "U.S. source gross transportation income", rate := transportRate }

def reitRate := pct "reitShortfallRate" 4000 "4 percent" "4981" "4981(a)" "a tax on every real estate investment trust for each calendar year equal to 4 percent of the excess (if any) of—"
def reitOrdinary := pct "reitOrdinaryShare" 85000 "85 percent" "4981" "4981(b)(1)(A)" "85 percent of the real estate investment trust’s ordinary income for such calendar year"
def reitGain := pct "reitGainShare" 95000 "95 percent" "4981" "4981(b)(1)(B)" "95 percent of the real estate investment trust’s capital gain net income for such calendar year."
def fundRate := pct "fundShortfallRate" 4000 "4 percent" "4982" "4982(a)" "a tax on every regulated investment company for each calendar year equal to 4 percent of the excess (if any) of—"
def fundOrdinary := pct "fundOrdinaryShare" 98000 "98 percent" "4982" "4982(b)(1)(A)" "98 percent of the regulated investment company’s ordinary income for such calendar year"
def fundGain := pct "fundGainShare" 98200 "98.2 percent" "4982" "4982(b)(1)(B)" "98.2 percent of the regulated investment company’s capital gain net income for the 1-year period ending on October 31 of such calendar year."
def payoutInputs : List Input :=
  [amt "ordinaryIncome" "Ordinary income of the calendar year", amt "capitalGain" "Capital gain before ordinary loss (funds use October 31 or elected year end and adjust post-cutoff items)", amt "priorShortfall" "Last year's income not distributed by the end of last year", amt "distributed" "Current distributions including taxable retained amounts and net estimated-tax election adjustments. For funds, without exempt-interest dividends or section 855 carrybacks",
   amt "ordinaryLoss" "Net ordinary loss for the year (enter zero ordinary income if a loss)", amt "priorExcess" "Prior distributions above the grossed-up required distribution"]
def payoutBody (ordinary gain rate : Param) (gainFloor : Expr := 0) : Expr :=
  halfUp.app [.max 0 (v 0 * ordinary + .max gainFloor (v 1 - v 4) * gain + v 2 * rateScale - (v 3 + v 5) * rateScale), rateScale.e * .max 1 (rateScale / rate)]
def reit : Rule :=
  { fn := "ReitDistributionTax", title := "Tax on a REIT that distributes too little", jur := "federal", cat := "excise", records := ["fed-reit-ric-excise"], cite := "IRC 4981(a), (b)"
    doc := "4% of the amount by which a real estate investment trust's distributions for a year fall short of 85% of its ordinary income, 95% of its capital gains and last year's shortfall."
    inputs := payoutInputs, body := payoutBody reitOrdinary reitGain reitRate }
def fund : Rule :=
  { fn := "FundDistributionTax", title := "Tax on a mutual fund that distributes too little", jur := "federal", cat := "excise", records := ["fed-reit-ric-excise"], cite := "IRC 4982(a), (b)"
    doc := "4% of the amount by which a mutual fund's distributions for a year fall short of 98% of its ordinary income, 98.2% of its capital gains and last year's shortfall."
    inputs := payoutInputs ++ [amt "netCapitalGain" "Section 1222(11) net capital gain for the same gain period, the minimum after ordinary losses"], body := payoutBody fundOrdinary fundGain fundRate (v 6) }

def importRate := pct "importedSubstanceFallbackRate" 10000 "10 percent" "4671" "4671(b)(2)" "shall be 10 percent of the appraised value of such substance"
def importedSubstance : Flat :=
  { fn := "ImportedSubstanceFallbackTax", title := "Superfund tax on an imported substance of unknown make-up", jur := "federal", cat := "excise", records := ["fed-superfund-imported-substances"], cite := "IRC 4671(b)(2); IRS Instructions for Form 6627"
    doc := "10% of the customs value of an imported chemical substance when the importer cannot show which taxed chemicals went into it and the IRS has set no rate. With that information the tax is the tax on those chemicals (see SuperfundChemicalTax)."
    input := amt "entryValue" "Appraised value at entry", rate := importRate }

def procureRate := pct "foreignProcurementRate" 2000 "2 percent" "5000C" "5000C(a)" "a tax equal to 2 percent of the amount of such specified Federal procurement payment."
def procurement : Flat :=
  { fn := "ForeignProcurementTax", title := "Tax on federal contract payments to foreign suppliers", jur := "federal", cat := "excise", records := ["fed-foreign-procurement"], cite := "IRC 5000C(a)"
    doc := "2% withholding on the prepared share of a federal procurement payment."
    input := amt "payment" "Payment share from the agency worksheet after applying the Section 5000C Certificate ratio or identified contract lines", rate := procureRate }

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
def exemptEntry : Input := bizYesNo "exempt" "Is the entire entry exempt under USMCA, another preference, section 1321 or a mail exception (excluding formally entered inbound EMS)?"
def mpf : Rule :=
  { fn := "MerchandiseProcessingFee", title := "Customs merchandise processing fee, formal entry", jur := "federal", cat := "fee", records := ["fed-customs-duties"], cite := "19 U.S.C. 58c; 19 CFR 24.23(b)(1); CBP Dec. 25-10 and 26-14"
    doc := "the fee for a formal customs entry (in general, goods worth more than $2,500): 0.3464% of the customs value, at least $33.58 and at most $651.50 (from October 2026: $34.58 and $670.86), plus a surcharge for a paper entry. Customs duty is separate and not computed here."
    inputs := [amt "customsValue" "Customs value of nonexempt goods only", fiscalInput, bizYesNo "manual" "Is the entry on paper?", exemptEntry]
    body := .ifEq (v 3) 1 0 (.letE "least" (.ifEq (v 1) 0 mpfLeast26 mpfLeast27) <|
      .letE "most" (.ifEq (v 1) 0 mpfMost26 mpfMost27) <|
      .letE "surcharge" (.ifEq (v 2) 1 (.ifEq (v 1) 0 mpfManual26 mpfManual27) 0) <|
      .min (v 5) (.max (v 4) (halfUp.app [v 0 * mpfRate, hundredDollars * ucentsPerCent])) + v 6) }
def informal : Rule :=
  { fn := "InformalEntryFee", title := "Customs processing fee, informal entry", jur := "federal", cat := "fee", records := ["fed-customs-duties"], cite := "19 U.S.C. 58c; 19 CFR 24.23(b)(2); CBP Dec. 25-10 and 26-14"
    doc := "the flat fee for an informal customs entry (in general, goods worth up to $2,500): $2.69 electronic, $8.06 on paper, $12.09 when a customs officer prepares it (from October 2026: $2.77, $8.30 and $12.45)."
    inputs := [fiscalInput, choice "how" "How the entry is made" ["Electronic", "On paper", "Prepared by customs staff"], exemptEntry]
    body := .ifEq (v 2) 1 0 (.ifEq (v 0) 0 (.ifEq (v 1) 0 informalAuto26 (.ifEq (v 1) 1 informalManual26 informalCbp26)) (.ifEq (v 1) 0 informalAuto27 (.ifEq (v 1) 1 informalManual27 informalCbp27))) }

/-! ## Credits for employers -/

def hcRate := pct "smallHealthCreditRate" 50000 "50 percent" "45R" "45R(b)" "is equal to 50 percent (35 percent in the case of a tax-exempt eligible small employer) of the lesser of—"
def hcRateExempt := pct "smallHealthCreditRateExempt" 35000 "35 percent" "45R" "45R(b)" "is equal to 50 percent (35 percent in the case of a tax-exempt eligible small employer) of the lesser of—"
def hcFree := ircP "smallHealthCreditFullUpTo" 10 "count" "10" "45R" "45R(c)(1)" "the numerator of which is the total number of full-time equivalent employees of the employer in excess of 10 and the denominator of which is 15."
def hcSpan := ircP "smallHealthCreditSpan" 15 "count" "15" "45R" "45R(c)(1)" "the numerator of which is the total number of full-time equivalent employees of the employer in excess of 10 and the denominator of which is 15."
def hcMost := ircP "smallHealthCreditMostEmployees" 25 "count" "25" "45R" "45R(d)(1)(A)" "(A) which has no more than 25 full-time equivalent employees for the taxable year,"
def hcWage : Param := ⟨"smallHealthCreditWage", 3410000, "cents", "$34,100", "IRC 45R(d)(3)(B); Rev. Proc. 2025-32", rp2532pen, "the dollar amount in effect under § 45R(d)(3)(B) is $34,100"⟩
/-- The wage amount in hundreds of dollars, which keeps the common denominator small. -/
def wageUnits : Expr := hcWage.e / hundredDollars.e
/-- Four-cent units preserve the 2027 cents. Inline this constant expression so Go keeps it untyped until it meets an int64 operand. -/
def wageUnits27 : Expr := hcWage27.e / 4
def healthCredit : Rule :=
  { fn := "SmallEmployerHealthCredit", title := "Small employer health insurance credit", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45R(b), (c), (d); Rev. Proc. 2025-32"
    doc := "the small employer health insurance credit after workforce and wage reductions, net premium limits and any payroll tax cap."
    inputs := [amt "premiumsPaid" "Employer premiums before state help, excluding employee salary reductions" 1000000000, amt "premiumLimit" "The same premiums at the average small-group price of the area" 1000000000, headcount "fullTimeEmployees" "Full-time equivalent employees, rounded down, without owners and family",
      ⟨"averageWageThousands", "count", 0, 100000, "Average yearly wages, in whole thousands of dollars, rounded down"⟩, bizYesNo "taxExempt" "Is the employer tax-exempt?", specialYear, amt "netPremiums" "Employer premiums net of state credits and subsidies", amt "payrollTaxes" "For exempt employers, federal income tax withheld and both Medicare shares in the calendar year the tax year starts"]
    body :=
      .letE "rate" (.ifEq (v 4) 1 hcRateExempt hcRate) <|
      .letE "gross" (.ifEq (v 5) 0 (
      .letE "wage" (v 3 * 10) <|
      .letE "left" (.max 0 (hcSpan.e * wageUnits - .max 0 (v 2 - hcFree) * wageUnits - hcSpan.e * .max 0 (v 9 - wageUnits))) <|
      .letE "credit" (halfUp.app [.min (v 0) (v 1) * v 8 * v 10, rateScale.e * (hcSpan.e * .max 1 wageUnits)]) <|
      .ifLe (v 2) hcMost (.ifLe (v 9) (wageUnits * 2) (v 11) 0) 0)
      (.letE "remaining" (.max 0 (hcSpan.e * wageUnits27 - .max 0 (v 2 - hcFree) * wageUnits27 - hcSpan.e * .max 0 (v 3 * 25000 - wageUnits27))) <|
       halfUp.app [.min (v 0) (v 1) * (v 8 / 5000) * v 9, .max 1 (rateScale.e / 5000) * (hcSpan.e * .max 1 wageUnits27)])) <|
      .letE "cap" (.ifEq (v 4) 1 (.min (v 6) (v 7)) (v 6)) <| .min (v 9) (v 10) }

def startRate := pct "planStartupCreditRate" 50000 "50 percent" "45E" "45E(a)" "is an amount equal to 50 percent of the qualified startup costs paid or incurred by the taxpayer during the taxable year."
def startRateSmall := pct "planStartupCreditRateSmall" 100000 "100 percent" "45E" "45E(e)(4)" "“50 employees” for “100 employees”, subsection (a) shall be applied by substituting “100 percent” for “50 percent”."
def startSmall := ircP "planStartupSmallEmployees" 50 "count" "50 employees" "45E" "45E(e)(4)" "if section 408(p)(2)(C)(i) was applied by substituting “50 employees” for “100 employees”"
def startMost := ircP "planStartupMostEmployees" 100 "count" "100 employees" "45E" "45E(c), (e)(4); 408(p)(2)(C)(i)" "if section 408(p)(2)(C)(i) was applied by substituting “50 employees” for “100 employees”"
def startLeast := usd "planStartupCreditFloor" 50000 "$500" "45E" "45E(b)(1)(A)" "the 2 taxable years immediately following the first credit year, the greater of— (A) $500, or"
def startEach := usd "planStartupCreditPerEmployee" 25000 "$250" "45E" "45E(b)(1)(B)(i)" "(i) $250 for each employee of the eligible employer who is not a highly compensated employee"
def startCap := usd "planStartupCreditMost" 500000 "$5,000" "45E" "45E(b)(1)(B)(ii)" "to participate in the eligible employer plan maintained by the eligible employer, or (ii) $5,000, and"
def startupCredit : Rule :=
  { fn := "PensionStartupCredit", title := "Credit for starting a retirement plan", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45E(a), (b), (c), (e)(4), Notice 2024-2 B-4 and footnote 1"
    doc := "the annual plan startup credit in the first three credit years. The first credit year can precede the plan. Growth relief requires an earlier year with the plan in place."
    inputs := [amt "startupCosts" "Ordinary costs to set up and run the plan this year", headcount "employees" "Employees paid at least $5,000 last year", headcount "eligibleLowerPaid" "Employees who may join the plan and are not highly compensated",
      headcount "initial" "Employees paid at least $5,000 in the year before the first startup credit year",
      bizYesNo "transaction" "Did an acquisition, disposition or similar transaction cause the payroll count to cross the 50 or 100 employee threshold?",
      bizYesNo "maintained" "Before this claim year, did the employer establish and keep the plan for at least one year?",
      headcount "prior" "Lowest count paid at least $5,000 in the year preceding any earlier year with this plan in place during the credit period. Enter zero if there was no such year."]
    body := .letE "afterGrace" (.ifEq (v 4) 1 (v 1) (.ifEq (v 5) 1 (.min (v 1) (v 6)) (v 1))) <|
      .letE "size" (.max (v 3) (v 7)) <|
      .ifEq (v 2) 0 0 (.letE "rate" (.ifLe (v 8) startSmall startRateSmall (.ifLe (v 8) startMost startRate 0)) <|
      .min (atRate (v 0) (v 9)) (.max startLeast (.min (v 2 * startEach) startCap))) }

def contribQuote : String := "1st | 100% | 2nd | 75% | 3rd | 50% | 4th | 25% |"
def contribFull := pct "planContributionShareFirst" 100000 "100%" "45E" "45E(f)(3)" contribQuote
def contrib2 := pct "planContributionShareYear3" 75000 "75%" "45E" "45E(f)(3)" contribQuote
def contrib3 := pct "planContributionShareYear4" 50000 "50%" "45E" "45E(f)(3)" contribQuote
def contrib4 := pct "planContributionShareYear5" 25000 "25%" "45E" "45E(f)(3)" contribQuote
def contribStart := ircP "planContributionReductionAbove" 50 "count" "50 employees" "45E" "45E(f)(2)(B)(ii)" "for each employee of the employer for the preceding taxable year in excess of 50 employees."
def contribCut := pct "planContributionCutPerEmployee" 2000 "2 percentage points" "45E" "45E(f)(2)(B)(ii)" "a percentage equal to 2 percentage points for each employee of the employer for the preceding taxable year in excess of 50 employees."
def contribEach := usd "planContributionMostPerEmployee" 100000 "$1,000" "45E" "45E(f)(2)(A)" "with respect to any employee of the employer shall not exceed $1,000."
def contribCredit : Rule :=
  { fn := "PensionContributionCredit", title := "Credit for employer contributions to a new retirement plan", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45E(f), Form 8881 lines 6a–6g, Notice 2024-2 B-2, B-3 and B-7"
    doc := "the credit on one employee’s contributions. More than 100 employees paid at least $5,000 before the first plan year rule out the credit. Apply the annual percentage, cap at $1,000, then reduce for headcount."
    inputs := [amt "contribution" "Employer contributions deductible for this employee for this tax year under section 404(a), before the credit adjustment and excluding elective deferrals", ⟨"planYear", "count", 1, 100, "Tax year of the plan, counting from 1 in the year it became effective for this employer"⟩, headcount "employees" "All employees during the preceding tax year (Form 8881 line 6a). The $5,000 test concerns employer eligibility", amt "wages" "Employee’s section 3121(a) wages for the tax year",
      headcount "initial" "Employees paid at least $5,000 in the year before the first plan year"]
    body := .ifLe (v 4) startMost (
      .ifLe (v 3) contribWageLimit (.letE "share" (.ifLe (v 1) 2 contribFull (.ifEq (v 1) 3 contrib2 (.ifEq (v 1) 4 contrib3 (.ifEq (v 1) 5 contrib4 0)))) <|
      -- Both statutory rates are whole percentages. Keep the credit in hundredths of a cent through the cap.
      .letE "capped" (.min (v 0 * (v 5 / 1000)) (contribEach.e * 100)) <|
      .letE "left" (.max 0 (100 - .max 0 (v 2 - contribStart) * (contribCut.e / 1000))) <|
      halfUp.app [v 6 * v 7, 10000]) 0) 0 }

def leaveRate := pct "paidLeaveCreditRate" 12500 "12.5 percent" "45S" "45S(a)(2)" "the term “applicable percentage” means 12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point"
def leaveMost := pct "paidLeaveCreditRateMost" 25000 "25 percent" "45S" "45S(a)(2)" "the term “applicable percentage” means 12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point"
def leaveStep := pct "paidLeaveCreditStep" 250 "0.25 percentage points" "45S" "45S(a)(2)" "the term “applicable percentage” means 12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point"
def leaveLeast := ircP "paidLeaveLeastPercent" 50 "count" "50 percent" "45S" "45S(c)(1)(B)" "the rate of payment under the program is not less than 50 percent of the wages normally paid to such employee"
def leaveCredit : Rule :=
  { fn := "PaidLeaveCredit", title := "Credit for paid family and medical leave", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45S(a), (b), (c)(1)(B)"
    doc := "the elected wage or insurance premium credit for paid family and medical leave."
    inputs := [amt "leaveWages" "Wages paid during leave, or premiums if elected", ⟨"payPercent", "count", 0, 1000, "Leave pay as a percent of normal wages, whole points"⟩, amt "normalPay" "Normal hourly wage times qualifying leave hours for this employee", bizYesNo "premium" "Did the employer elect premiums instead of wages?"]
    body := .letE "rate" (.ifLe leaveLeast (v 1) (.min (leaveRate + (v 1 - leaveLeast) * leaveStep) leaveMost) 0) <|
      .letE "base" (.ifEq (v 3) 1 (v 0) (.min (v 0) (v 2))) <| atRate (v 5) (v 4) }

def careRate := pct "childCareCreditRate" 40000 "40 percent" "45F" "45F(a)(1)" "40 percent (50 percent in the case of an eligible small business) of the qualified child care expenditures"
def careRateSmall := pct "childCareCreditRateSmall" 50000 "50 percent" "45F" "45F(a)(1)" "40 percent (50 percent in the case of an eligible small business) of the qualified child care expenditures"
def careRefer := pct "childCareReferralRate" 10000 "10 percent" "45F" "45F(a)(2)" "10 percent of the qualified child care resource and referral expenditures"
def careMost := usd "childCareCreditMost" 50000000 "$500,000" "45F" "45F(b)(1)" "shall not exceed $500,000 ($600,000 in the case of an eligible small business)."
def careMostSmall := usd "childCareCreditMostSmall" 60000000 "$600,000" "45F" "45F(b)(1)" "shall not exceed $500,000 ($600,000 in the case of an eligible small business)."
def careReceipts26 : Param := ⟨"childCareReceipts2026", 3200000000, "cents", "$32,000,000", "IRC 45F(c)(4), 448(c), Rev. Proc. 2025-32", "federal/pubs/rp-25-32.txt", "period ending with the taxable year which precedes such taxable year does not exceed $32,000,000."⟩
def careReceipts27 := special27 "childCareReceipts2027" 3300000000 "$33,000,000" "45F(c)(4), 448(c)" "period ending with the taxable year which precedes such taxable year does not exceed $33,000,000."
def careCredit : Rule :=
  { fn := "ChildCareCredit", title := "Credit for employer-provided child care", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45F(a)–(c), 448(c), Rev. Proc. 2025-32 and 2026-35"
    doc := "the employer credit for eligible child care and referral expenses, subject to the annual group cap."
    inputs := [amt "careCosts" "Child care facility costs and payments to a licensed provider", amt "referralCosts" "Costs of resource and referral services", amt "averageReceipts" "Average annual gross receipts of the group over the preceding five tax years under section 45F(c)(4)", specialYear]
    body :=
      .letE "threshold" (.ifEq (v 3) 0 careReceipts26 careReceipts27) <|
      .letE "rate" (.ifLe (v 2) (v 4) careRateSmall careRate) <|
      .letE "most" (.ifEq (v 3) 0 (.ifLe (v 2) (v 4) careMostSmall careMost) (.ifLe (v 2) (v 4) careSmall27 careMost27)) <|
      .min (halfUp.app [v 0 * v 5 + v 1 * careRefer, rateScale]) (v 6) }

def dutyRate := pct "militaryPayCreditRate" 20000 "20 percent" "45P" "45P(a)" "an amount equal to 20 percent of the sum of the eligible differential wage payments for each of the qualified employees"
def dutyMost := usd "militaryPayCreditWages" 2000000 "$20,000" "45P" "45P(b)(1)" "paid to such employee for the taxable year as does not exceed $20,000."
def dutyCredit : Rule :=
  { fn := "MilitaryDifferentialPayCredit", title := "Credit for topping up pay during military service", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 45P(a), (b)(1)"
    doc := "the military differential wage credit for one employee."
    inputs := [amt "differentialPay" "Differential wage payments to this employee in the year"], body := atRate (.min (v 0) dutyMost) dutyRate }

def resRate := pct "researchCreditRate" 20000 "20 percent" "41" "41(a)(1)" "20 percent of the excess (if any) of—"
def resLeast := pct "researchBaseLeast" 50000 "50 percent" "41" "41(c)(2)" "In no event shall the base amount be less than 50 percent of the qualified research expenses for the credit year."
def resSimple := pct "researchSimplifiedRate" 14000 "14 percent" "41" "41(c)(4)(A)" "shall be equal to 14 percent of so much of the qualified research expenses for the taxable year as exceeds 50 percent of the average"
def resSimpleBase := pct "researchSimplifiedBase" 50000 "50 percent" "41" "41(c)(4)(A)" "as exceeds 50 percent of the average qualified research expenses for the 3 taxable years preceding the taxable year"
def resNew := pct "researchNewcomerRate" 6000 "6 percent" "41" "41(c)(4)(B)(ii)" "shall be equal to 6 percent of the qualified research expenses for the taxable year."
def research : Rule :=
  { fn := "ResearchCredit", title := "Research credit, regular method", jur := "federal", cat := "income", records := ["fed-employer-credits"], cite := "IRC 41(a)(1), (c)(1), (c)(2)"
    doc := "20% of research expenses above a base amount: the company's fixed-base percentage (3% for the first five years of a newer company) times its average receipts of the last four years, but at least half of this year's research expenses. Before the reduction that some companies elect under section 280C(c)."
    inputs := [amt "researchExpenses" "Qualified research expenses this year", ⟨"fixedBase", "rate", 0, 16000, "Prepared research credit worksheet fixed-base percentage under section 41(c)(3), at most 16%"⟩, amt "averageReceipts" "Average gross receipts of the last four years"]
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
    doc := "the current-year itemized gift amount above the floor before other limits and carryovers from 2026: only what exceeds half a percent of adjusted gross income. Gifts made by a partnership or S corporation count at the owner's level."
    inputs := [amt "gifts" "Charitable gifts within the percentage limits", amt "contributionBase" "Adjusted gross income without any loss carryback"]
    body := halfUp.app [.max 0 (v 0 * rateScale - v 1 * ownerGiftFloor), rateScale] }

/-- Printed figures that appear only in theorems below. They are not constants of the Go code. -/
def futaStep := pct "futaCreditReductionStep" 5000 "5 percent" "3302" "3302(c)(2)(A)(i)" "by 5 percent of the tax imposed by section 3301 with respect to the wages paid by such taxpayer"
def futaCalifornia : Param := ⟨"futaCreditReductionCalifornia2026", 1500, "rate", "1.5%", "IRC 3302(c)(2); IRS Schedule A (Form 940) for 2026", "federal/pubs/f940sa-2026.raw.txt", "The credit reduction rate for California is 0.015 (1.5%)."⟩
def specialCrossChecks : List Param := [futaStep, futaCalifornia]

/-! ## Theorems: penalties -/

/-- A result that is `HalfUp` of a scaled amount is the nearest cent to it. -/
theorem nearCent {t n : Int} (h : t = halfUp.run [n, 100000]) : Nearest t n 100000 := h ▸ halfUp_nearest n 100000 (by decide)

/-- **Personal penalty for unpaid payroll tax: everything withheld, nothing of the employer's own share.**
Law: IRC 6672(a): "a penalty equal to the total amount of the tax evaded, or not collected, or not accounted for and paid over."
Says: for a responsible person the penalty is withheld income tax plus the employees' share less what was paid over, never below zero; for anyone else it is zero. For one paycheck on which nothing was paid over, the penalty and the employer's own
6.2% and 1.45% together are exactly the whole payroll tax.
Why: owners who pay suppliers first often do not know that this debt follows them personally, even when the company is gone. The second part shows which half of Form 941 is at stake.
Limits: who was responsible and willful is a question of fact and an input. Several people can each be liable for the full amount, but the IRS collects it once. -/
theorem trustFund_correct (a b p w y t : Int) (h : 0 ≤ t ∧ 0 ≤ ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y]) :
    trustFund.run [a, b, p, 1] = max 0 (a + b - p) ∧ trustFund.run [a, b, p, 0] = 0 ∧
    trustFund.run [t, ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y], 0, 1] + (ssEmployer.run [w, y] + medicareEmployer.run [w]) =
      t + ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y] + ssEmployer.run [w, y] + medicareEmployer.run [w] := by
  refine ⟨rfl, rfl, ?_⟩
  show max 0 (t + (ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y]) - 0) + _ = _
  omega

/-- **Accuracy and fraud penalties: six causes, one rate each, fraud always the highest.**
Law: IRC 6662(a), (h), (i), (j), (l); 6663(a); 6662(b): the accuracy penalty "shall not apply to any portion of an underpayment on which a penalty is imposed under section 6663."
Says: once the annual threshold applies, the rate table gives the nearest cent to the underpayment times 20, 40, 40, 40, 50 or 75% in the order of the table, and no cause costs more than fraud.
Why: the cause is chosen once for each part of the underpayment, so rates cannot be added up by mistake.
Limits: use the separate understatement rule for the energy credit percentage. Check transfer pricing and the section 6676 overlap separately. -/
theorem accuracy_rates_correct (x : Int) (n : Nat) (h : n < 6) :
    Nearest (accuracyRates.rule.run [x, n]) (x * (accuracyRates.items[n]).value) 100000 ∧ accuracyRates.items.map Item.value = [20000, 40000, 40000, 40000, 50000, 75000] ∧
    (0 ≤ x → accuracyRates.rule.run [x, n] ≤ accuracyRates.rule.run [x, 5]) := by
  refine ⟨Rated.correct accuracyRates (by decide) x n h, by decide, fun hx => ?_⟩
  have e : ∀ s, accuracyRates.rule.run [x, s] = halfUp.run [x * pickV s 0 accuracyRates.first accuracyRates.rest, 100000] := fun s => Rated.eval accuracyRates x s
  rw [e, e]
  exact halfUp_mono (by decide) (Int.mul_le_mul_of_nonneg_left (pickV_bounds (lo := 0) (hi := 75000) accuracyRates.rest n 0 accuracyRates.first (by decide)).2 hx)

/-- **When an understatement is "substantial": both limits must be passed, and passed strictly.**
Law: IRC 6662(d)(1)(A), (B), (C): "exceeds the greater of ... 10 percent of the tax required to be shown ... or $5,000"; for corporations "exceeds the lesser of" 10 percent (or, if greater, $10,000) and $10,000,000.
Says: the flag is 1 exactly when the understatement is above the larger of 10% (5% with a QBI deduction) of the correct tax and $5,000. For a corporation it is 1 exactly when the understatement is above the smaller of $10,000,000 and the larger
of 10% and $10,000. The comparison is exact, without rounding.
Why: the QBI line matters most here: nearly every profitable small business owner claims that deduction and so has half the margin of an employee.
Limits: these three comparisons use zero reductions. The general theorem handles supported reductions. -/
theorem substantial_correct (u t : Int) :
    (substantial.run [u, t, 0, 0,0,0] = 1 ↔ max (t * 10000) (500000 * 100000) < u * 100000) ∧ (substantial.run [u, t, 1, 0,0,0] = 1 ↔ max (t * 5000) (500000 * 100000) < u * 100000) ∧
    (substantial.run [u, t, 2, 0,0,0] = 1 ↔ min (max (t * 10000) (1000000 * 100000)) (1000000000 * 100000) < u * 100000) := by
  refine ⟨?_, ?_, ?_⟩
  · show (if u * 100000 ≤ max (t * 10000) (500000 * 100000) then (0:Int) else 1) = 1 ↔ _; split <;> omega
  · show (if u * 100000 ≤ max (t * 5000) (500000 * 100000) then (0:Int) else 1) = 1 ↔ _; split <;> omega
  · show (if u * 100000 ≤ min (max (t * 10000) (1000000 * 100000)) (1000000000 * 100000) then (0:Int) else 1) = 1 ↔ _; split <;> omega

/-- **The QBI deduction halves the room for error.**
Law: IRC 6662(d)(1)(A), (C).
Says: on a correct tax of $100,000, an understatement of $6,000 is not substantial for most people, is substantial for someone who claims the QBI deduction, and is not for a corporation. Exactly $5,000 is not substantial for anybody.
Why: a concrete case for the difference between the three tests. -/
theorem substantial_examples : [0, 1, 2].map (fun k => substantial.run [600000, 10000000, k, 0,0,0]) = [0, 1, 0] ∧ [0, 1, 2].map (fun k => substantial.run [500000, 10000000, k, 0,0,0]) = [0, 0, 0] := by decide +kernel

/-- **Bounced payment: never more than the payment, and no jump at $1,250.**
Law: IRC 6657: 2 percent, "except that if the amount of such instrument is less than $1,250, the penalty under this section shall be $25 or the amount of such instrument, whichever is the lesser."
Says: from $1,250 the penalty is the nearest cent to 2%; below, it is the smaller of $25 and the payment. It is never negative, never above the payment, never falls as the payment grows, and is $25 on both sides of $1,250.
Why: 2% of $1,250 is $25, so Congress chose the two numbers to meet; a wrong pair would show up here.
Limits: the regulation in the archive (26 CFR 301.6657-1) still has the older figures of 1%, $500 and $5. The statute controls. -/
theorem badCheck_correct (x y : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    (125000 ≤ x → Nearest (badCheck.run [x]) (x * 2000) 100000) ∧ (x < 125000 → badCheck.run [x] = min 2500 x) ∧ 0 ≤ badCheck.run [x] ∧ badCheck.run [x] ≤ x ∧ badCheck.run [x] ≤ badCheck.run [y] ∧
    badCheck.run [124999] = 2500 ∧ badCheck.run [125000] = 2500 := by
  have e : ∀ x, badCheck.run [x] = if 125000 ≤ x then (x * 2000 + 100000 / 2) / 100000 else min 2500 x := fun _ => rfl
  refine ⟨fun k => ?_, fun k => ?_, ?_, ?_, ?_, by decide +kernel, by decide +kernel⟩
  · rw [e, ite_eq_left k]; exact halfUp_nearest (x * 2000) 100000 (by decide)
  · rw [e, ite_eq_right (by omega)]
  all_goals simp only [e]
  · split <;> omega
  · split <;> omega
  · split <;> split <;> omega

/-- **Eight more percentage taxes: rate times amount, to the nearest cent.**
Law: IRC 6676(a), 4940(a), 4985(a) with 1(h)(1)(D), 5000(a), 887(a), 4671(b)(2), 5000C(a).
Says: the penalty for an excessive refund claim is 20%; a foundation's tax on investment income 1.39%; the tax on insider stock pay in an expatriation 20%; the tax on a health plan that shifts costs to Medicare 25%; the tax on foreign carriers 4%;
the fallback tax on imported substances 10%; the tax on foreign federal contractors 2%. Each is the nearest cent, halves up.
Why: these taxes have no brackets, caps or thresholds, so the family theorem `Flat.correct` says all there is to say. `Flat.nonneg_mono` and `Flat.split` hold for them too.
Limits: whether the tax applies at all (reasonable cause, a treaty or reciprocal exemption, a qualified order, a country with a procurement agreement) is for the caller. -/
theorem special_flat_correct (x : Int) :
    Nearest (excessRefund.rule.run [x]) (x * 20000) 100000 ∧ Nearest (foundation.rule.run [x]) (x * 1390) 100000 ∧ Nearest (insider.rule.run [x]) (x * 20000) 100000 ∧
    Nearest (nonconform.rule.run [x]) (x * 25000) 100000 ∧ Nearest (shipping.rule.run [x]) (x * 4000) 100000 ∧ Nearest (importedSubstance.rule.run [x]) (x * 10000) 100000 ∧
    Nearest (procurement.rule.run [x]) (x * 2000) 100000 :=
  ⟨Flat.correct excessRefund x, Flat.correct foundation x, Flat.correct insider x, Flat.correct nonconform x, Flat.correct shipping x, Flat.correct importedSubstance x, Flat.correct procurement x⟩

/-! ## Theorems: retirement plans and parachutes -/

/-- **Prohibited transactions: 15% of the value on the day for each started year, plus the whole highest value if it is not undone.**
Law: IRC 4975(a) "15 percent of the amount involved ... for each year (or part thereof) in the taxable period"; (b) "100 percent of the amount involved" if not corrected; (f)(4): for (a) the value "as of the date on which the prohibited transaction occurs", for (b)
"the highest fair market value during the taxable period".
Says: with x the value on the day and h the highest value in the period, the tax is the nearest cent to x × 15% × years, plus max(x, h) if uncorrected. h has no effect on a corrected transaction. $1,000 that rose to $1,500, two started years, not corrected: $1,800.
$10,000 without a change in value, three started years, not corrected: $14,500.
Why: the two levels use two values of the same thing. With one value the second tax is too low whenever the property gained value.
Limits: a loan or a lease counts as a new transaction each year, so its tax is the sum of several runs of this rule. -/
theorem prohibited_correct (x n h : Int) :
    Nearest (prohibited.run [x, n, 0, h]) (x * (n * 15000)) 100000 ∧ Nearest (prohibited.run [x, n, 1, h]) (x * (n * 15000) + max x h * 100000) 100000 ∧
    prohibited.run [100000, 2, 1, 150000] = 180000 ∧ prohibited.run [1000000, 3, 1, 1000000] = 1450000 ∧ prohibited.run [1000000, 7, 0, 0] = 1050000 := by
  refine ⟨nearCent ?_, nearCent rfl, by decide +kernel, by decide +kernel, by decide +kernel⟩
  show halfUp.run [x * (n * 15000) + 0, 100000] = _; rw [Int.add_zero]

/-- **Retirement plan excise taxes: eight failures, eight rates.**
Law: IRC 4972(a), 4979(a), 4971(a)(1) to (3), 4971(b), 4980(a), (d)(1).
Says: the tax is the nearest cent to the amount times 10, 10, 10, 5, 10, 100, 20 or 50% in the order of the table.
Why: a multiemployer plan pays half the rate of a single-employer plan for the same shortfall, and taking surplus back without a replacement plan costs two and a half times as much as with one. A single "10 percent" would be wrong in four of the eight cases.
Limits: excess 401(k) contributions returned within 2 1/2 months (6 for plans with automatic enrollment) bear no tax. -/
theorem planExcise_correct (x : Int) (n : Nat) (h : n < 8) :
    Nearest (planExcise.rule.run [x, n]) (x * (planExcise.items[n]).value) 100000 ∧ planExcise.items.map Item.value = [10000, 10000, 10000, 5000, 10000, 100000, 20000, 50000] :=
  ⟨Rated.correct planExcise (by decide) x n h, by decide⟩

theorem parachute_eval (p q b r e : Int) : parachute.run [p, q, b, r, e, 0] = if e = 1 then 0 else if b * 3 ≤ q then max 0 (p - max b r) else 0 := by
  change (if e = 1 then 0 else if b * 3 ≤ q + 0 then max 0 (p - max b r) else 0) = _
  rw [Int.add_zero]
theorem golden_eval (p q b r e : Int) : golden.run [p, q, b, r, e, 0] = halfUp.run [parachute.run [p, q, b, r, e, 0] * 20000, 100000] := rfl

/-- **Golden parachute: nothing below three times base pay, everything above one times base pay from there.**
Law: IRC 280G(b)(2)(A)(ii): payments whose present value "equals or exceeds an amount equal to 3 times the base amount"; (b)(1): the excess is measured from the base amount; (b)(4)(B): reduced by reasonable compensation; 4999(a) 20 percent.
Says: if the value is below three times the base, or the company is exempt, there is no excess and no tax. Otherwise the excess is the payments less the larger of the base amount and the reasonable pay for past work, and the tax is the nearest cent to 20% of it.
Why: the test uses 3, the tax uses 1. Mixing them up (taxing only what is above three times) understates the tax most when it matters.
Limits: one payment with no other contingent payments. See golden_correct for multiple payments. -/
theorem golden_single_correct (p q b r : Int) :
    (q < b * 3 → parachute.run [p, q, b, r, 0, 0] = 0 ∧ golden.run [p, q, b, r, 0, 0] = 0) ∧
    (b * 3 ≤ q → parachute.run [p, q, b, r, 0, 0] = max 0 (p - max b r) ∧ Nearest (golden.run [p, q, b, r, 0, 0]) (max 0 (p - max b r) * 20000) 100000) ∧
    parachute.run [p, q, b, r, 1, 0] = 0 ∧ golden.run [p, q, b, r, 1, 0] = 0 := by
  have a : parachute.run [p, q, b, r, 0, 0] = if b * 3 ≤ q then max 0 (p - max b r) else 0 := parachute_eval p q b r 0
  refine ⟨fun h => ?_, fun h => ?_, rfl, rfl⟩
  · have z : parachute.run [p, q, b, r, 0, 0] = 0 := by rw [a, ite_eq_right (by omega)]
    exact ⟨z, by rw [golden_eval, z]; rfl⟩
  · have z : parachute.run [p, q, b, r, 0, 0] = max 0 (p - max b r) := by rw [a, ite_eq_left h]
    exact ⟨z, by rw [golden_eval, z]; exact halfUp_nearest _ _ (by decide)⟩

/-- **The regulation's parachute examples come out to the dollar.**
Law: 26 CFR 1.280G-1, Q&A 30 (examples 1 and 2), Q&A 38 (example) and Q&A 39 (examples 1 and 2).
Says: with a base of $100,000, payments of $400,000 are parachute payments (excess $300,000) and $290,000 are not. Payments of $200,000 now and $400,000 later, worth $500,000 on the day of the change, have an excess of $160,000 + $340,000. A $600,000
payment with $300,000 of proven reasonable pay has an excess of $300,000; with $600,000 of it, none.
Why: official worked examples, including the order in which base amount and reasonable pay are used. -/
theorem parachute_examples : parachute.run [40000000, 40000000, 10000000, 0, 0, 0] = 30000000 ∧ parachute.run [29000000, 29000000, 10000000, 0, 0, 0] = 0 ∧ parachute.run [20000000, 20000000, 10000000, 0, 0, 30000000] = 16000000 ∧ parachute.run [40000000, 30000000, 10000000, 0, 0, 20000000] = 34000000 ∧
    parachute.run [60000000, 60000000, 10000000, 30000000, 0, 0] = 50000000 - 20000000 ∧ parachute.run [60000000, 60000000, 10000000, 60000000, 0, 0] = 0 := by decide +kernel

/-- **Counterexample: one more cent of severance can cost $40,000.**
Law: IRC 280G(b)(2)(A)(ii), 4999(a).
Says: with a base of $100,000, a payment of $299,999.99 bears no tax and a payment of $300,000 bears $40,000. In general, for any payment from three times to three and a half times the base, the executive keeps no more after this tax than
three times the base.
Why: "a higher payment leaves the executive better off" is false in that range, before income tax is even counted. This is why contracts cut payments back to just under three times the base. -/
theorem golden_cliff : golden.run [29999999, 29999999, 10000000, 0, 0, 0] = 0 ∧ golden.run [30000000, 30000000, 10000000, 0, 0, 0] = 4000000 ∧
    ∀ p b : Int, 0 ≤ b → b * 3 ≤ p → 2 * p ≤ 7 * b → p - golden.run [p, p, b, 0, 0, 0] ≤ 3 * b := by
  refine ⟨by decide +kernel, by decide +kernel, fun p b hb h1 h2 => ?_⟩
  rw [golden_eval, parachute_eval, ite_eq_right (by decide), ite_eq_left h1]
  show p - (max 0 (p - max b 0) * 20000 + 100000 / 2) / 100000 ≤ _
  omega

/-! ## Theorems: exempt organizations -/

/-- **Self-dealing and excess benefits: the insider's tax has no limit, the manager's stops at $20,000.**
Law: IRC 4941(a), (b), (c), (e)(2); 4958(a), (b), (d)(2).
Says: with x the value on the day of the act and h the highest value in the taxable period, the self-dealer pays the nearest cent to x × 10% × started years, plus 200% of max(x, h) if uncorrected; the person who got an excess benefit 25%, plus 200% if uncorrected.
Foundation managers pay 5% of x per started year, at most $20,000, and nothing of it if the participation was not willful and had reasonable cause; for refusing to correct they pay 50% of max(x, h), again at most $20,000, whether or not the first tax was
excused. So one act costs them at most $40,000. A public charity's managers pay 10%, at most $20,000.
Why: the two sets of rules look alike but differ in the first rate, in whether time counts and in who is taxed for refusing. The excuse in 4941(a)(2) is "not willful and is due to reasonable cause": both, not one of them.
Limits: knowledge is a condition of the rule. All managers together share one limit for an act (4941(c)(1), (2)). -/
theorem dealing_correct (x n h : Int) :
    Nearest (selfDeal.run [x, n, 1, h]) (x * (n * 10000) + max x h * 200000) 100000 ∧ Nearest (selfDeal.run [x, n, 0, h]) (x * (n * 10000)) 100000 ∧
    Nearest (excessBenefit.run [x, 0]) (x * 25000) 100000 ∧ Nearest (excessBenefit.run [x, 1]) (x * 225000) 100000 ∧
    (∃ a b, Nearest a (x * (n * 5000)) 100000 ∧ Nearest b (max x h * 50000) 100000 ∧
      selfDealManager.run [x, n, 0, 0, h] = min a 2000000 ∧ selfDealManager.run [x, n, 0, 1, h] = min a 2000000 + min b 2000000 ∧
      selfDealManager.run [x, n, 1, 0, h] = 0 ∧ selfDealManager.run [x, n, 1, 1, h] = min b 2000000 ∧ selfDealManager.run [x, n, 0, 1, h] ≤ 4000000) ∧
    (∃ a, Nearest a (x * 10000) 100000 ∧ excessBenefitManager.run [x, 0] = min a 2000000) := by
  refine ⟨nearCent rfl, nearCent (by show halfUp.run [x * (n * 10000) + 0, 100000] = _; rw [Int.add_zero]), nearCent rfl, nearCent rfl,
    ⟨_, _, halfUp_nearest _ _ (by decide), halfUp_nearest _ _ (by decide), ?_, rfl, rfl, ?_, ?_⟩, ⟨_, halfUp_nearest _ _ (by decide), rfl⟩⟩
  · show min (halfUp.run [x * (n * 5000), 100000]) 2000000 + 0 = _; omega
  · show 0 + min (halfUp.run [max x h * 50000, 100000]) 2000000 = _; omega
  · show min (halfUp.run [x * (n * 5000), 100000]) 2000000 + min (halfUp.run [max x h * 50000, 100000]) 2000000 ≤ _; omega

/-- **The later value counts only for the second tax: $1,000 that rose to $1,500.**
Law: IRC 4941(e)(2)(A), (B).
Says: two started years: the self-dealer owes $200 if the act was undone and $3,200 if not; a manager who refused to undo it owes $100 plus $750.
Why: small cases that can be checked by hand, in which every value of the two bases gives a different answer. -/
theorem dealing_values : selfDeal.run [100000, 2, 0, 150000] = 20000 ∧ selfDeal.run [100000, 2, 1, 150000] = 320000 ∧ selfDealManager.run [100000, 2, 0, 1, 150000] = 85000 := by decide +kernel

/-- **Pay over $1 million costs a charity what it costs a public company.**
Law: IRC 4960(a): "the rate of tax under section 11" on pay "in excess of $1,000,000" plus any excess parachute payment. Compare 162(m), which denies public companies the deduction.
Says: the tax is the nearest cent to 21% of pay above $1,000,000 plus the parachute part; it is zero at exactly $1,000,000 without a parachute; and it equals the corporate income tax on an additional income of the same amount.
Why: section 4960 names no rate of its own. If Congress changes section 11, this tax changes with it, and so does the code, because both use the same constant.
Limits: one covered employee and one year; pay counts when it is no longer at risk of forfeiture. Pay for medical services is left out. -/
theorem execPay_correct (p e : Int) (he : 0 ≤ e) :
    Nearest (execPay.run [p, e]) ((max 0 (p - 100000000) + e) * 21000) 100000 ∧ execPay.run [100000000, 0] = 0 ∧ execPay.run [p, e] = corporate.run [max 0 (p - 100000000) + e] := by
  refine ⟨nearCent rfl, by decide +kernel, ?_⟩
  show halfUp.run [(max 0 (p - 100000000) + e) * 21000, 100000] = halfUp.run [max 0 (max 0 (p - 100000000) + e) * 21000, 100000]
  rw [show max 0 (max 0 (p - 100000000) + e) = max 0 (p - 100000000) + e by omega]

/-- The rate of section 4968(b), from the value of the endowment `a`, the number of students `s`, the number `t` who pay tuition and the number `u` of these in the United States. Dollar limits are multiplied by the number of students instead of dividing the
endowment. -/
def endowmentRate (a s t u : Int) : Int :=
  if t < 3000 ∨ 2 * u ≤ t ∨ a < s * 50000000 then 0 else if a ≤ s * 75000000 then 1400 else if a ≤ s * 200000000 then 4000 else 8000
theorem endowment_eval (x a s t u : Int) : endowment.run [x, a, s, t, u] = halfUp.run [x * endowmentRate a s t u, 100000] := by
  have e : endowment.run [x, a, s, t, u] =
      halfUp.run [x * (if 3000 ≤ t then (if u * 100000 ≤ t * 50000 then 0 else (if s * 50000000 ≤ a then (if a ≤ s * 75000000 then 1400 else (if a ≤ s * 200000000 then 4000 else 8000)) else 0)) else 0), 100000] := rfl
  rw [e]; congr 2; unfold endowmentRate
  by_cases h : t < 3000 ∨ 2 * u ≤ t ∨ a < s * 50000000
  · rw [ite_eq_left h]; (repeat' split) <;> omega
  · rw [ite_eq_right h, ite_eq_left (show 3000 ≤ t by omega), ite_eq_right (show ¬ u * 100000 ≤ t * 50000 by omega), ite_eq_left (show s * 50000000 ≤ a by omega)]

/-- **University endowment tax: the rate follows the endowment per student and applies to all income.**
Law: IRC 4968(b)(1) to (3), (c)(1), (c)(2) "more than 50 percent of the tuition-paying students of which are located in the United States", (d), (e).
Says: the tax is the nearest cent to investment income times 0, 1.4, 4 or 8%, where the rate depends on whether the endowment is at least $500,000, above $750,000 or above $2,000,000 for each student. It is zero below 3,000 tuition-paying students, and zero
when no more than half of these are in the United States. With the same endowment and students the tax never falls as income grows.
Why: the limits are compared without dividing, so there is no rounding of the endowment per student or of the share of students that could move a school across a line.
Limits: assets and income of related organizations must be included. That the institution is private and eligible for student aid is a condition of the rule. -/
theorem endowment_correct (x y a s t u : Int) (h : x ≤ y) :
    Nearest (endowment.run [x, a, s, t, u]) (x * endowmentRate a s t u) 100000 ∧ endowment.run [x, a, s, t, u] ≤ endowment.run [y, a, s, t, u] ∧
    (2 * u ≤ t → endowment.run [x, a, s, t, u] = 0) := by
  rw [endowment_eval, endowment_eval]
  have r : 0 ≤ endowmentRate a s t u := by unfold endowmentRate; repeat' split
                                           all_goals omega
  refine ⟨halfUp_nearest _ _ (by decide), halfUp_mono (by decide) (Int.mul_le_mul_of_nonneg_right h r), fun hu => ?_⟩
  have z : endowmentRate a s t u = 0 := by unfold endowmentRate; rw [ite_eq_left (by omega)]
  rw [z, Int.mul_zero]; rfl

/-- **Counterexample: one more cent of endowment, or one more student, can change the tax by millions.**
Law: IRC 4968(b), (c)(1), (c)(2).
Says: a university with 3,000 students, all in the United States, and $100 million of investment income pays $1.4 million with an endowment of exactly $2.25 billion and $4 million with one cent more. With $6 billion it pays $4 million, with one cent more
$8 million. With 2,999 tuition-paying students it pays nothing. With 1,500 of its 3,000 tuition-paying students in the United States it pays nothing either, and with 1,501 the full $1.4 million.
Why: "a slightly larger endowment means a slightly larger tax" is false: the higher rate applies to all of the income, not to a slice of it. "More than 50 percent" excludes exactly half. -/
theorem endowment_cliffs : endowment.run [10000000000, 225000000000, 3000, 3000, 3000] = 140000000 ∧ endowment.run [10000000000, 225000000001, 3000, 3000, 3000] = 400000000 ∧
    endowment.run [10000000000, 600000000000, 3000, 3000, 3000] = 400000000 ∧ endowment.run [10000000000, 600000000001, 3000, 3000, 3000] = 800000000 ∧ endowment.run [10000000000, 600000000001, 3000, 2999, 2999] = 0 ∧
    endowment.run [10000000000, 225000000000, 3000, 3000, 1500] = 0 ∧ endowment.run [10000000000, 225000000000, 3000, 3000, 1501] = 140000000 := by decide +kernel

/-- **First-level excise taxes on charities: nine acts, one table.**
Law: IRC 4942(a), 4943(a)(1), 4944(a)(1), 4945(a)(1), 4911(a)(1), 4912(a), 4955(a)(1), 4966(a)(1), 4967(a)(1).
Says: the tax is the nearest cent to the amount times 30, 10, 10, 20, 25, 5, 10, 20 or 125% in the order of the table.
Why: the last rate is above 100%: a donor who gets a $1,000 dinner from a donor-advised fund owes $1,250.
Limits: the second-level taxes for acts that are not corrected (25% to 200%) and the taxes on managers are not covered here. -/
theorem exemptExcise_correct (x : Int) (n : Nat) (h : n < 9) :
    Nearest (exemptExcise.rule.run [x, n]) (x * (exemptExcise.items[n]).value) 100000 ∧ exemptExcise.items.map Item.value = [30000, 10000, 10000, 20000, 25000, 5000, 10000, 20000, 125000] ∧ exemptExcise.rule.run [100000, 8] = 125000 :=
  ⟨Rated.correct exemptExcise (by decide) x n h, by decide, by decide +kernel⟩

/-- **Structured settlements: 40% of the discount, or nothing with a court order.**
Law: IRC 5891(a), (b)(1), (c)(4).
Says: without an order the tax is the nearest cent to 40% of the payments bought less the price, and zero when the price is at least as high. With an order it is zero.
Why: buying $100,000 of future payments for $40,000 without approval costs $24,000, which takes 40% of the buyer's whole margin before any time value. That is the point of the tax.
Limits: the discount is measured on undiscounted payments, as the statute says, not on present value. -/
theorem factoring_correct (a p : Int) :
    Nearest (factoring.run [a, p, 0]) (max 0 (a - p) * 40000) 100000 ∧ (a ≤ p → factoring.run [a, p, 0] = 0) ∧ factoring.run [a, p, 1] = 0 ∧ factoring.run [10000000, 4000000, 0] = 2400000 := by
  refine ⟨nearCent rfl, fun h => ?_, rfl, by decide +kernel⟩
  show halfUp.run [max 0 (a - p) * 40000, 100000] = 0
  rw [show max 0 (a - p) = 0 by omega]; rfl

/-! ## Theorems: health plans and pension payouts -/

/-- Minimum for each person when the IRS announced an examination first. -/
def noticeLeast (k : Int) : Int := if k = 0 then 0 else if k = 1 then 250000 else 1500000
theorem cobra_period (n days x k deadline : Int) :
    let d := min days deadline
    cobra.run [n, days, x, k, 0, 0, deadline] = max (max 0 (d - x) * min (n * 10000) 20000) (min (n * noticeLeast k) (d * min (n * 10000) 20000)) := rfl
theorem cobra_eval (n d x k : Int) : cobra.run [n, d, x, k, 0, 0, d] = max (max 0 (d - x) * min (n * 10000) 20000) (min (n * noticeLeast k) (d * min (n * 10000) 20000)) := by
  simpa only [show min d d = d by omega] using cobra_period n d x k d
theorem planFailure_eval (n d x k : Int) : planFailure.run [n, d, x, k, 0, 0,0,0,0,0] = max (max 0 (d - x) * (n * 10000)) (min (n * noticeLeast k) (d * (n * 10000))) := rfl

/-- **COBRA and group health plan failures: $100 a day, a family limit for COBRA only, and a minimum once the IRS has called.**
Law: IRC 4980B(b)(1)–(3), (c)(1) to (c)(3); 4980D(b)(1), (b)(3), (c)(1), (c)(2).
Says: for COBRA the day count already stops at the statutory cutoff. With no excused days the tax is $100 for each person and day; for COBRA $100 a day for one person and $200 a day for two or more from the same event. Excused days lower it, but never below zero, and if the IRS announced an examination first not below
the smaller of the full amount and $2,500 ($15,000) for each person. It is never above the full amount.
Why: the per-person tax of 4980D has no family limit, so a plan defect that touches 50 people for 30 days costs $150,000, where one missed COBRA notice for a family costs $6,000.
Limits: the yearly limits for honest mistakes are in `failureCap`. The statute states the minimum for each person; for a COBRA family the $200 a day is shared equally here to apply it. Church plans and insured small employers have exceptions. -/
theorem healthFailure_correct (n d x k : Int) (hn : 0 ≤ n) (hd : 0 ≤ d) (hx : 0 ≤ x) :
    planFailure.run [n, d, 0, k, 0, 0,0,0,0,0] = d * (n * 10000) ∧ cobra.run [1, d, 0, k, 0, 0, d] = d * 10000 ∧ (2 ≤ n → cobra.run [n, d, 0, k, 0, 0, d] = d * 20000) ∧
    planFailure.run [n, d, x, 0, 0, 0,0,0,0,0] = max 0 (d - x) * (n * 10000) ∧ planFailure.run [n, d, x, k, 0, 0,0,0,0,0] ≤ d * (n * 10000) ∧ cobra.run [n, d, x, k, 0, 0, d] ≤ d * min (n * 10000) 20000 ∧
    (d ≤ x → planFailure.run [n, d, x, 1, 0, 0,0,0,0,0] = min (n * 250000) (d * (n * 10000)) ∧ planFailure.run [n, d, x, 2, 0, 0,0,0,0,0] = min (n * 1500000) (d * (n * 10000))) ∧
    planFailure.run [50, 30, 0, 0, 0, 0,0,0,0,0] = 15000000 ∧ cobra.run [4, 30, 0, 0, 0, 0, 30] = 600000 := by
  have p1 : 0 ≤ d * (n * 10000) := Int.mul_nonneg hd (by omega)
  have p2 : max 0 (d - x) * (n * 10000) ≤ d * (n * 10000) := Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
  have p3 : 0 ≤ max 0 (d - x) * (n * 10000) := Int.mul_nonneg (by omega) (by omega)
  have p4 : max 0 (d - x) * min (n * 10000) 20000 ≤ d * min (n * 10000) 20000 := Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
  have e0 : max 0 (d - 0) = d := by omega
  refine ⟨?_, ?_, fun h2 => ?_, ?_, ?_, ?_, fun h => ?_, by decide +kernel, by decide +kernel⟩
  · rw [planFailure_eval, e0]; omega
  · rw [cobra_eval, e0, show min ((1:Int) * 10000) 20000 = 10000 by decide]; omega
  · rw [cobra_eval, e0, show min (n * 10000) 20000 = 20000 by omega]; omega
  · rw [planFailure_eval, show noticeLeast 0 = 0 from rfl]; omega
  · rw [planFailure_eval]; omega
  · rw [cobra_eval]; omega
  · rw [planFailure_eval, planFailure_eval, show noticeLeast 1 = 250000 from rfl, show noticeLeast 2 = 1500000 from rfl, show max 0 (d - x) = 0 by omega, Int.zero_mul]
    omega

/-- **Honest mistakes: at most 10% of last year's health plan cost, and at most $500,000.**
Law: IRC 4980B(c)(4)(A)(i), 4980D(c)(3)(A)(i): the lesser of 10 percent of the amount paid or incurred during the preceding taxable year for group health plans, or $500,000.
Says: the result is the smallest of the taxes, the nearest cent to 10% of last year's cost, and $500,000. Both laws give the same result. It never falls when the taxes or last year's cost grow.
Why: for a small employer the 10% limit decides: with $60,000 of premiums last year, $150,000 of tax becomes $6,000.
Limits: reasonable cause and no willful neglect are for the caller; multiemployer plans and administrators have other limits. -/
theorem failureCap_correct (t t' c c' : Int) (h : t ≤ t') (h' : c ≤ c') :
    (∃ s, Nearest s (c * 10000) 100000 ∧ failureCap.run [t, c, 0] = min t (min s 50000000)) ∧ failureCap.run [t, c, 1] = failureCap.run [t, c, 0] ∧ failureCap.run [t, c, 0] ≤ failureCap.run [t', c', 0] ∧
    failureCap.run [15000000, 6000000, 1] = 600000 := by
  refine ⟨⟨_, nearCent rfl, rfl⟩, rfl, ?_, by decide +kernel⟩
  show min t (min ((c * 10000 + 100000 / 2) / 100000) 50000000) ≤ min t' (min ((c' * 10000 + 100000 / 2) / 100000) 50000000)
  omega

/-- **Counterexample: the "minimum" tax is not always a minimum.**
Law: IRC 4980D(b)(3)(A) sets aside only paragraphs (1) and (2) of subsection (c); the yearly limit is in paragraph (3).
Says: one person, 100 days, all excused, found by the IRS: the minimum is $2,500. An employer that spent $10,000 on health plans last year still pays only $1,000, because the yearly limit applies after the minimum.
Why: reading "shall not be less than" as final would overcharge the smallest employers. -/
theorem healthFailure_minimum_capped : planFailure.run [1, 100, 100, 1, 0, 0,0,0,0,0] = 250000 ∧ failureCap.run [250000, 1000000, 1] = 100000 := by decide +kernel

/-- **Retirement plan payouts: 10% unless refused, 20% without a choice, nothing on a direct transfer.**
Law: IRC 3405(b)(1), (b)(2), (c)(1)(B), (c)(2).
Says: withholding is the nearest cent to 10% of a one-time payment, zero if the person chose none, the nearest cent to 20% of an eligible rollover distribution paid to the person, and zero if it goes straight to another plan.
Why: someone who takes $100,000 in hand to roll it over within 60 days receives $80,000 and must find the other $20,000 elsewhere, or the missing part is taxed. The direct transfer avoids that.
Limits: a person can ask for any higher rate on Form W-4R, and payments abroad cannot go below 10%. Regular pension payments use the wage tables. -/
theorem pension_correct (x : Int) :
    Nearest (pension.run [x, 0, 0, 0]) (x * 10000) 100000 ∧ pension.run [x, 1, 0, 0] = 0 ∧ Nearest (pension.run [x, 2, 0, 0]) (x * 20000) 100000 ∧ pension.run [x, 3, 0, 0] = 0 ∧ 10000000 - pension.run [10000000, 2, 0, 0] = 8000000 := by
  have z : halfUp.run [x * 0, 100000] = 0 := by rw [Int.mul_zero]; rfl
  exact ⟨nearCent rfl, z, nearCent rfl, z, by decide +kernel⟩

/-! ## Theorems: railroads, household workers, FUTA credit reduction -/

/-- **Tier 1 uses the Social Security base for the year of payment.**
Law: IRC 3231(e)(2)(A)–(C), 3201(a), 3221(a) and the 2026 and 2027 Social Security notices.
Says: apply the 6.2% component until $184,500 in 2026 or $192,300 in 2027. Neither Medicare component uses that limit.
Why: the railroad uses two different annual limits and neither limits the Medicare tax.
Limits: the caller combines covered compensation from qualifying predecessors and common paymasters. -/
theorem railTier1_years (w y yr : Int) :
    let basic := min w (max 0 ((if yr = 0 then 18450000 else 19230000) - y)) * 6200 + w * 1450
    rail1Employee.run [w, y, yr] = (basic + min w (max 0 (w + y - 20000000)) * 900 + 50000) / 100000 ∧
    rail1Employer.run [w, y, yr] = (basic + 50000) / 100000 := ⟨rfl, rfl⟩

theorem railTier1_year_example :
    rail1Employee.run [100000,18450000,0] = 1450 ∧ rail1Employee.run [100000,18450000,1] = 7650 := by decide +kernel

/-- **Railroad tier 1 is Social Security and Medicare under another name, to within a cent.**
Law: IRC 3201(a): "the sum of the rates of tax in effect under subsections (a) and (b) of section 3101"; 3221(a) the same for 3111; 26 CFR 31.3201-2 for the bases.
Says: for every paycheck, the employee's tier 1 tax differs by at most one cent from the sum of the three separately rounded FICA amounts, and the railroad's from the sum of its two. Each is the nearest cent to the exact sum.
Why: tier 1 is one tax with one rate, so it is rounded once; FICA is two or three taxes, each rounded. Payroll software that reuses its FICA code can therefore be a cent off per paycheck.
Limits: the comparison is for 2026 pay as defined by section 3231(e), which is not quite the same as FICA wages. -/
theorem railTier1_correct (w y : Int) (hw : 0 ≤ w) :
    Nearest (rail1Employee.run [w, y, 0]) ((below 18450000 (y + w) - below 18450000 y) * 6200 + w * 1450 + (above 20000000 (y + w) - above 20000000 y) * 900) 100000 ∧
    Nearest (rail1Employer.run [w, y, 0]) ((below 18450000 (y + w) - below 18450000 y) * 6200 + w * 1450) 100000 ∧
    (let f := ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y]; f - 1 ≤ rail1Employee.run [w, y, 0] ∧ rail1Employee.run [w, y, 0] ≤ f + 1) ∧
    (let g := ssEmployer.run [w, y] + medicareEmployer.run [w]; g - 1 ≤ rail1Employer.run [w, y, 0] ∧ rail1Employer.run [w, y, 0] ≤ g + 1) := by
  have a : below 18450000 (y + w) - below 18450000 y = min w (max 0 (18450000 - y)) := by unfold below; omega
  have b : above 20000000 (y + w) - above 20000000 y = min w (max 0 (w + y - 20000000)) := by unfold above; omega
  rw [a, b]
  refine ⟨nearCent rfl, nearCent rfl, ?_, ?_⟩
  · show (min w (max 0 (18450000 - y)) * 6200 + 100000 / 2) / 100000 + (w * 1450 + 100000 / 2) / 100000 + (min w (max 0 (w + y - 20000000)) * 900 + 100000 / 2) / 100000 - 1 ≤
        (min w (max 0 (18450000 - y)) * 6200 + w * 1450 + min w (max 0 (w + y - 20000000)) * 900 + 100000 / 2) / 100000 ∧
      (min w (max 0 (18450000 - y)) * 6200 + w * 1450 + min w (max 0 (w + y - 20000000)) * 900 + 100000 / 2) / 100000 ≤
        (min w (max 0 (18450000 - y)) * 6200 + 100000 / 2) / 100000 + (w * 1450 + 100000 / 2) / 100000 + (min w (max 0 (w + y - 20000000)) * 900 + 100000 / 2) / 100000 + 1
    omega
  · show (min w (max 0 (18450000 - y)) * 6200 + 100000 / 2) / 100000 + (w * 1450 + 100000 / 2) / 100000 - 1 ≤ (min w (max 0 (18450000 - y)) * 6200 + w * 1450 + 100000 / 2) / 100000 ∧
      (min w (max 0 (18450000 - y)) * 6200 + w * 1450 + 100000 / 2) / 100000 ≤ (min w (max 0 (18450000 - y)) * 6200 + 100000 / 2) / 100000 + (w * 1450 + 100000 / 2) / 100000 + 1
    omega

/-- **Railroad tier 2: 4.9% and 13.1% on pay up to $137,100, a lower limit than for tier 1.**
Law: IRC 3201(b), 3211(b), 3221(b), 3241; the Treasury notice of 2026 rates (90 FR 53444); the 2026 base of $137,100 in the Social Security notice.
Says: the tax is the rate times the increase in "year-to-date pay below $137,100", to the nearest cent. In a full year it comes to $6,717.90 for the employee and $17,960.10 for the railroad, and pay above the limit adds nothing.
Why: two limits run side by side in a railroad payroll: tier 2 stops at $137,100 while tier 1 goes on to $184,500.
Limits: this comparison is for 2026. For 2027 the published rates are the same and the limit is $142,800 (Social Security notice for 2027). -/
theorem railTier2_correct (w y : Int) (hw : 0 ≤ w) :
    Nearest (rail2.run [w, y, 0, 0]) ((below 13710000 (y + w) - below 13710000 y) * 4900) 100000 ∧ Nearest (rail2.run [w, y, 1, 0]) ((below 13710000 (y + w) - below 13710000 y) * 13100) 100000 ∧
    rail2.run [w, y, 2, 0] = rail2.run [w, y, 1, 0] ∧ (13710000 ≤ y → rail2.run [w, y, 1, 0] = 0) ∧ rail2.run [20000000, 0, 0, 0] = 671790 ∧ rail2.run [20000000, 0, 1, 0] = 1796010 := by
  have a : below 13710000 (y + w) - below 13710000 y = min w (max 0 (13710000 - y)) := by unfold below; omega
  rw [a]
  refine ⟨nearCent rfl, nearCent rfl, rfl, fun h => ?_, by decide +kernel, by decide +kernel⟩
  show (min w (max 0 (13710000 - y)) * 13100 + 100000 / 2) / 100000 = 0; omega

/-- **Household workers: $2,999.99 costs nothing, $3,000 costs $459.**
Law: IRC 3121(a)(7)(B); IRS Pub. 15 (2026): "household workers you pay $3,000 or more in cash wages in 2026"; FUTA: "cash wages of $1,000 or more to household employees in any calendar quarter in 2025 or 2026."
Says: below $3,000 no wages are taxable; from $3,000 all of them are, from the first dollar. At $3,000 the Social Security and Medicare taxes of both sides are $459 together. FUTA applies exactly when the highest quarter of this year or last year reaches $1,000.
Why: a threshold like this is a cliff, not an exemption: the last cent of wages brings $459 of tax. A household that hires near the line should know before December.
Limits: pay to a spouse, a child under 21 and, in most cases, a parent or a worker under 18 is left out by law. The $3,000 is for each worker, the $1,000 for all workers together. -/
theorem household_correct (x a b : Int) :
    houseWages.run [x, 0] = (if x < 300000 then 0 else x) ∧ (houseFuta.run [a, b] = 1 ↔ 100000 ≤ a ∨ 100000 ≤ b) ∧ houseWages.run [299999, 0] = 0 ∧
    (let w := houseWages.run [300000, 0]; ssEmployee.run [w, 0] + medicareEmployee.run [w] + ssEmployer.run [w, 0] + medicareEmployer.run [w] = 45900) := by
  refine ⟨?_, ?_, by decide +kernel, by decide +kernel⟩
  · show (if 300000 ≤ x then x else 0) = _; split <;> split <;> omega
  · show (if 100000 ≤ max a b then (1:Int) else 0) = 1 ↔ _; split <;> omega

/-- **FUTA credit reduction: the extra tax is the reduction rate times the same first $7,000.**
Law: IRC 3302(c)(2)(A): the credits are reduced "by 5 percent of the tax imposed by section 3301" for each year a state's federal loan stays unpaid; IRS Schedule A (Form 940).
Says: `FutaTax` with a reduction r differs from `FutaTax` without one by the nearest cent to r times the wages below $7,000, give or take one cent of rounding, and never falls as r grows. One yearly step is 5% of 6%, or 0.3 percentage points, and five steps are
California's 1.5% for 2026.
Why: this proves that the existing rule already charges the credit reduction as the form does, on the same wages and with no second limit, so no separate rule is needed.
Limits: the further additions of 3302(c)(2)(B) and (C) are part of the rate the Labor Department publishes. The reduction applies only to wages that were also subject to state unemployment tax; a condition of `FutaTax` says that these wages were. -/
theorem futa_creditReduction (w y r s : Int) (hw : 0 ≤ w) (hrs : r ≤ s) :
    (∃ e, Nearest e ((below 700000 (y + w) - below 700000 y) * r) 100000 ∧ futa.run [w, y, 0] + e - 1 ≤ futa.run [w, y, r] ∧ futa.run [w, y, r] ≤ futa.run [w, y, 0] + e + 1) ∧
    futa.run [w, y, r] ≤ futa.run [w, y, s] ∧ futaStep.value * futaRate.value = 300 * 100000 ∧ futaCalifornia.value = 5 * 300 := by
  have a : below 700000 (y + w) - below 700000 y = min w (max 0 (700000 - y)) := by unfold below; omega
  have c0 : 0 ≤ min w (max 0 (700000 - y)) := by omega
  rw [a]
  have e : ∀ r, futa.run [w, y, r] = (min w (max 0 (700000 - y)) * (6000 - (5400 - r)) + 100000 / 2) / 100000 := fun _ => rfl
  have d : ∀ r, min w (max 0 (700000 - y)) * (6000 - (5400 - r)) = min w (max 0 (700000 - y)) * 600 + min w (max 0 (700000 - y)) * r := fun r => by rw [← Int.mul_add]; congr 1; omega
  have m := Int.mul_le_mul_of_nonneg_left hrs c0
  refine ⟨⟨_, nearCent rfl, ?_⟩, ?_, by decide, by decide⟩
  · show _ + (min w (max 0 (700000 - y)) * r + 100000 / 2) / 100000 - 1 ≤ _ ∧ _ ≤ _ + (min w (max 0 (700000 - y)) * r + 100000 / 2) / 100000 + 1
    simp only [e, d, Int.mul_zero]
    generalize min w (max 0 (700000 - y)) * r = z; omega
  · simp only [e, d]; omega

/-- **The IRS example for California comes out to the cent.**
Law: IRS Schedule A (Form 940) for 2026, example 1.
Says: three employees paid $20,000 each in a state with a 1.5% reduction: $315.00 of credit reduction on FUTA wages of $21,000. The FUTA tax rises from $42 to $147 for each employee.
Why: official worked example for the rate of 0.015. -/
theorem futa_california : 3 * (futa.run [2000000, 0, 1500] - futa.run [2000000, 0, 0]) = 31500 ∧ futa.run [2000000, 0, 0] = 4200 ∧ futa.run [2000000, 0, 1500] = 14700 := by decide +kernel

/-! ## Theorems: businesses of special kinds -/

/-- **Small insurers: premiums leave the tax base up to $2,900,000, and all of them come back one cent later.**
Law: IRC 831(b)(1), (b)(2)(A)(i); Rev. Proc. 2025-32, sec. 4.37.
Says: with the election and premiums of at most $2,900,000 the tax is the corporate tax on investment income; in every other case it is the corporate tax on taxable income. A captive with $1.6 million of taxable income, $100,000 of it from investments, pays
$21,000 at the limit and $336,000 one cent above.
Why: the limit is a cliff of up to 21% of the whole underwriting profit. The statute prints $2,200,000; the 2026 figure is indexed, so code that copies the statute shuts out companies that qualify.
Limits: diversification and the abuse rules for captives are for the caller. An underwriting loss is lost under the election. -/
theorem smallInsurer_correct (i j p : Int) :
    (p ≤ 290000000 → smallInsurer.run [i, j, p, 1, 0] = corporate.run [j]) ∧ (290000000 < p → smallInsurer.run [i, j, p, 1, 0] = corporate.run [i]) ∧ smallInsurer.run [i, j, p, 0, 0] = corporate.run [i] ∧
    smallInsurer.run [160000000, 10000000, 290000000, 1, 0] = 2100000 ∧ smallInsurer.run [160000000, 10000000, 290000001, 1, 0] = 33600000 := by
  have e : smallInsurer.run [i, j, p, 1, 0] = if p ≤ 290000000 then corporate.run [j] else corporate.run [i] := rfl
  exact ⟨fun h => by rw [e, ite_eq_left h], fun h => by rw [e, ite_eq_right (by omega)], rfl, by decide +kernel, by decide +kernel⟩

/-- An imputed underpayment at any rate. The examples in the regulation assume 40 percent. -/
def imputedAt (rate n c : Int) : Int := halfUp.run [max 0 (n * rate + c * 100000), 100000]
/-- **Partnership audits: 37% of the net increase plus lost credits, never a refund.**
Law: IRC 6225(b)(1)(B): "the highest rate of tax in effect for the reviewed year under section 1 or 11"; 26 CFR 301.6225-1(b)(1), (h) examples 1, 3, 4, 5 and 14.
Says: the amount is the nearest cent to 37% of the net positive adjustments plus the change in credits, or zero if that is negative. 37% is the top rate of all four individual schedules and is higher than the corporate rate. The same formula at the 40% that
the regulation assumes gives its results: $5 to $2, $355 with $2 of credits to $144, $125 to $50, $25 to $10, and $100 with $50 of extra credits to nothing.
Why: the partnership pays the top rate even if its partners were in the 12% bracket. That is why partnerships elect to push the adjustments out to the partners instead.
Limits: netting within groups, and lower rates for corporate or tax-exempt partners after a request for modification, are for the caller. -/
theorem imputed_correct (n c : Int) :
    imputed.run [n, c] = imputedAt 37000 n c ∧ Nearest (imputed.run [n, c]) (max 0 (n * 37000 + c * 100000)) 100000 ∧ highestRate.value = partnerHigh.value ∧ corpRate.value < highestRate.value ∧
    imputedAt 40000 500 0 = 200 ∧ imputedAt 40000 35500 200 = 14400 ∧ imputedAt 40000 12500 0 = 5000 ∧ imputedAt 40000 2500 0 = 1000 ∧ imputedAt 40000 10000 (-5000) = 0 :=
  ⟨rfl, nearCent rfl, by decide, by decide, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩

theorem electPay_eval (n b h : Int) : electPay.run [n, b, h] =
    if h = 1 then halfUp.run [n * 38000, 100000] - b else if halfUp.run [n * 38000, 100000] - b ≤ 50000 then min 0 (halfUp.run [n * 38000, 100000] - b) else halfUp.run [n * 38000, 100000] - b := rfl

/-- **Fiscal-year deposit: the balance always ends at 38% of the deferred income.**
Law: IRC 7519(b): "the highest rate of tax in effect under section 1 ... plus 1 percentage point" times net base year income, less "the net required payment balance"; (c)(1) refund of any excess; (a)(2) nothing until the amount "exceeds $500".
Says: once the $500 test has been met in any year, the old balance plus this year's payment (or less this year's refund) is exactly the nearest cent to 38% of the deferred income. Before that, a payment of $500 or less is not due, and $500.01 is due in full.
Why: the payments of many years therefore never add up to more than the last year's amount. It is a deposit without interest, not a yearly tax; booking it as an expense is the usual mistake.
Limits: elections that end, and the 10% penalty for paying late, are not covered. -/
theorem electPay_correct (n b : Int) :
    Nearest (b + electPay.run [n, b, 1]) (n * 38000) 100000 ∧ (∀ a, a = halfUp.run [n * 38000, 100000] → (0 ≤ a - b → a - b ≤ 50000 → electPay.run [n, b, 0] = 0) ∧ (50000 < a - b → electPay.run [n, b, 0] = a - b)) := by
  refine ⟨nearCent ?_, fun a ha => ⟨fun h1 h2 => ?_, fun h => ?_⟩⟩
  · rw [electPay_eval, ite_eq_left rfl]; omega
  · rw [electPay_eval, ← ha, ite_eq_right (by decide), ite_eq_left h2]; omega
  · rw [electPay_eval, ← ha, ite_eq_right (by decide), ite_eq_right (by omega)]

/-- **Income deferred by a fiscal year: months over twelve, plus owner pay that was held back.**
Law: IRC 7519(d)(1); 26 CFR 1.7519-1T(a)(4) examples 1 to 3 and (b)(5) examples 1 and 2.
Says: the result is the nearest cent to income x months / 12 plus the excess of owner payments x months / 12 over those paid in the deferral months. $200,000 with three months gives $50,000; $140,000 with $60,000 of owner pay, $15,000 of it in the three
months, gives $35,000. Required amounts of $400, $800 and $1,200 in three years lead to payments of nothing, $800 and $400.
Why: the second part stops a company from paying its owner only after December 31. Owner pay spread evenly over the year adds nothing, as the second example shows.
Limits: the base year is taken as twelve months. -/
theorem baseIncome_correct (n m a d : Int) :
    Nearest (baseIncome.run [n, m, a, d]) (n * m + max 0 (a * m - d * 12)) 12 ∧ baseIncome.run [20000000, 3, 0, 0] = 5000000 ∧ baseIncome.run [14000000, 3, 6000000, 1500000] = 3500000 ∧
    halfUp.run [105263 * 38000, 100000] = 40000 ∧ electPay.run [105263, 0, 0] = 0 ∧ electPay.run [210526, 0, 0] = 80000 ∧ electPay.run [315789, 80000, 1] = 40000 :=
  ⟨halfUp_nearest (n * m + max 0 (a * m - d * 12)) 12 (by decide), by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- **Branch profits: the regulation's six examples.**
Law: IRC 884(b); 26 CFR 1.884-1(b)(3)(ii) "Accumulated ECEP may be less than zero"; 1.884-1(b)(4), examples 1 to 6.
Says: earnings of 100 with equity up by 100 give 0, with equity up by 40 give 60; no earnings and equity down by 40 give 40; earnings of 125 and equity down by 50 with only 40 of earlier profit give 165; a loss of 90 and equity down by 100 give 10;
earnings of 90 with unchanged equity give 90 although earlier years left a deficit of 200. If equity also falls by 50 after such a deficit, the amount is still 90.
Why: official worked examples for growth, partial growth, withdrawal, the limit on withdrawals, a loss in the year and a deficit from earlier years. The last case is not in the regulation. It follows from 884(b)(2): the amount is "increased", and a negative
limit leaves nothing to add; it cannot turn an increase into a reduction. -/
theorem branch_examples : branchAmount.run [100, 1000, 1100, 0] = 0 ∧ branchAmount.run [100, 1000, 1040, 0] = 60 ∧ branchAmount.run [0, 1100, 1060, 100] = 40 ∧ branchAmount.run [125, 1040, 990, 40] = 165 ∧
    branchAmount.run [-90, 450, 350, 150] = 10 ∧ branchAmount.run [90, 2000, 2000, -200] = 90 ∧ branchAmount.run [90, 2000, 1950, -200] = 90 := by decide +kernel

theorem branchAmount_eval (e s t a : Int) : branchAmount.run [e, s, t, a] = if 0 ≤ t - s then max 0 (e - (t - s)) else max 0 (e + min (0 - (t - s)) (max 0 a)) := rfl

/-- **Branch profits tax: 30% of what leaves the branch, and leaving profit in only postpones it.**
Law: IRC 884(a) "30 percent of the dividend equivalent amount"; (b)(1), (b)(2); (e) treaties.
Says: the tax is the nearest cent to the amount times the smaller of 30% and the treaty rate; the amount is never negative. If a branch earns E and leaves g of it in the business (0 up to E), and takes g out in a later year without earnings, the two amounts add
up to E exactly.
Why: the tax stands in for the 30% on dividends that a subsidiary would pay. Together with the 21% corporate tax it takes 44.7% of profit that is taken out at once.
Limits: ordinary continuing branches only. Section 351 transfers of part or all of a branch, section 381 transfers and complete termination require separate computations. Use the corporate return for equity, earnings and any treaty rate. -/
theorem branch_correct (e s t a r g : Int) (hg : 0 ≤ g) (hge : g ≤ e) :
    Nearest (branch.run [e, s, t, a, r]) (branchAmount.run [e, s, t, a] * min r 30000) 100000 ∧ 0 ≤ branchAmount.run [e, s, t, a] ∧
    branchAmount.run [e, s, s + g, 0] + branchAmount.run [0, s + g, s, e - branchAmount.run [e, s, s + g, 0]] = e ∧ 21000 + (100000 - 21000) * 30000 / 100000 = (44700 : Int) := by
  refine ⟨nearCent rfl, ?_, ?_, by decide⟩
  · rw [branchAmount_eval]; split <;> omega
  · have h1 : branchAmount.run [e, s, s + g, 0] = e - g := by rw [branchAmount_eval, ite_eq_left (by omega)]; omega
    rw [h1, branchAmount_eval]; split <;> omega

/-- Required distribution less distributions, times 100,000. -/
def payoutShort (ordinary gain o g p d : Int) : Int := max 0 (o * ordinary + g * gain + p * 100000 - d * 100000)
theorem payout_nearest {t s : Int} (h : t = halfUp.run [s, 2500000]) : Nearest t (s * 4000) 10000000000 := by
  have := halfUp_nearest s 2500000 (by decide); rw [← h] at this; unfold Nearest at *; omega

/-- **REITs and mutual funds: 4% of the shortfall, measured against different shares.**
Law: IRC 4981(a), (b)(1): 85 percent of ordinary income and 95 percent of capital gain; 4982(a), (b)(1): 98 percent and 98.2 percent; both add last year's shortfall.
Says: the tax is the nearest cent to 4% of (the share of ordinary income + the share of gains + last year's shortfall - distributions), or zero if enough was distributed. Whenever a REIT and a fund have the same figures, the fund's tax is at least the REIT's.
Why: a REIT must pay out 90% to keep its status but only 85% to avoid this tax, and a fund 98%. Using one set of shares for both is wrong by up to 13 points of income.
Limits: which dividends count as distributed (some paid in January do) is for the caller. -/
theorem payout_correct (o g p d loss excess : Int) (ho : 0 ≤ o) :
    Nearest (reit.run [o, g, p, d, loss, excess]) (payoutShort 85000 95000 o (max 0 (g - loss)) p (d + excess) * 4000) 10000000000 ∧ Nearest (fund.run [o, g, p, d, loss, excess, 0]) (payoutShort 98000 98200 o (max 0 (g - loss)) p (d + excess) * 4000) 10000000000 ∧ reit.run [o, g, p, d, loss, excess] ≤ fund.run [o, g, p, d, loss, excess, 0] := by
  have e1 : reit.run [o, g, p, d, loss, excess] = halfUp.run [payoutShort 85000 95000 o (max 0 (g - loss)) p (d + excess), 2500000] := rfl
  have e2 : fund.run [o, g, p, d, loss, excess, 0] = halfUp.run [payoutShort 98000 98200 o (max 0 (g - loss)) p (d + excess), 2500000] := rfl
  refine ⟨payout_nearest e1, payout_nearest e2, ?_⟩
  rw [e1, e2]; refine halfUp_mono (by decide) ?_
  unfold payoutShort; omega

/-! ## Theorems: customs fees -/

/-- The three customs fees for one fiscal year: minimum, maximum, surcharge for paper. -/
def mpfLimits (fy : Int) : Int × Int × Int := if fy = 0 then (3358, 65150, 403) else (3458, 67086, 415)

/-- **Merchandise processing fee: 0.3464% of value, held between a minimum and a maximum.**
Law: 19 CFR 24.23(b)(1)(i)(A) "an ad valorem fee of 0.3464 percent"; (B) minimum and maximum; (ii) the surcharge "in addition to any ad valorem fee"; CBP Dec. 25-10 and 26-14.
Says: the fee is the nearest cent to 0.3464% of the value, raised to the minimum or cut to the maximum of the fiscal year, with the paper surcharge added afterwards. It never falls when the value grows and never leaves the limits (plus surcharge).
Why: in fiscal year 2026 the minimum applies to every formal entry worth up to $9,695.43 and the maximum from $188,075.93, so for most small shipments the percentage does not matter at all.
Limits: exemptions under trade agreements, monthly pipeline entries and express carriers are not covered. The rate is held as $0.3464 per $100 because 0.3464% is not a whole number per 100,000. -/
theorem mpf_correct (x y fy : Int) (h : x ≤ y) :
    (∃ t, Nearest t (x * 346400) 100000000 ∧ mpf.run [x, fy, 0, 0] = min (mpfLimits fy).2.1 (max (mpfLimits fy).1 t)) ∧ mpf.run [x, fy, 1, 0] = mpf.run [x, fy, 0, 0] + (mpfLimits fy).2.2 ∧
    mpf.run [x, fy, 0, 0] ≤ mpf.run [y, fy, 0, 0] ∧ (mpfLimits fy).1 ≤ mpf.run [x, fy, 0, 0] ∧ mpf.run [x, fy, 0, 0] ≤ (mpfLimits fy).2.1 := by
  have e0 : ∀ x, mpf.run [x, fy, 0, 0] = min (if fy = 0 then 65150 else 67086) (max (if fy = 0 then 3358 else 3458) (halfUp.run [x * 346400, 100000000])) + 0 := fun _ => rfl
  have e1 : ∀ x, mpf.run [x, fy, 1, 0] = min (if fy = 0 then 65150 else 67086) (max (if fy = 0 then 3358 else 3458) (halfUp.run [x * 346400, 100000000])) + (if fy = 0 then 403 else 415) := fun _ => rfl
  have m := halfUp_mono (d := 100000000) (by decide) (show x * 346400 ≤ y * 346400 by omega)
  refine ⟨⟨_, halfUp_nearest _ _ (by decide), ?_⟩, ?_, ?_, ?_, ?_⟩ <;> simp only [e0, e1, mpfLimits] <;> by_cases hf : fy = 0 <;> simp only [hf, reduceIte] <;> omega

/-- **Where the customs minimum ends and the maximum begins.**
Law: as above, fiscal year 2026.
Says: a value of $9,695.43 pays the minimum of $33.58 and $9,695.44 one cent more; $188,075.92 pays $651.49 and $188,075.93 the maximum of $651.50. The six informal fees are $2.69, $8.06, $12.09 and $2.77, $8.30, $12.45.
Why: the break points are not printed anywhere; they tell an importer when splitting or combining shipments changes the fee. -/
theorem customs_edges : mpf.run [969543, 0, 0, 0] = 3358 ∧ mpf.run [969544, 0, 0, 0] = 3359 ∧ mpf.run [18807592, 0, 0, 0] = 65149 ∧ mpf.run [18807593, 0, 0, 0] = 65150 ∧
    ([0, 1].map fun y => [0, 1, 2].map fun k => informal.run [y, k, 0]) = [[269, 806, 1209], [277, 830, 1245]] := by decide +kernel

/-- **Finding: the 2027 customs notice misprints its own inflation factor.**
Law: 19 CFR 24.22(k) and part 24, appendix B: base amounts $25, $485, $3, $2, $6 and $9; CBP Dec. 26-14, which prints the factor once as 38.222 percent and twice as 38.322 percent.
Says: all six published fees for fiscal year 2027 are the base amounts raised by 38.322% to the nearest cent. With 38.222% the maximum would be $670.38 and not the published $670.86.
Why: the fees are what an importer pays, so they had to be checked against something. The check also shows which of the two printed factors is right. For fiscal year 2026 (34.331%) five of the six agree; the maximum of $651.50 is one cent below the product,
which fits a factor that was rounded for printing. -/
theorem customs_factor :
    [2500, 48500, 300, 200, 600, 900].map (fun b => halfUp.run [b * 138322, 100000]) = [mpfLeast27, mpfMost27, mpfManual27, informalAuto27, informalManual27, informalCbp27].map (·.value) ∧ halfUp.run [48500 * 138222, 100000] = 67038 ∧
    [2500, 300, 200, 600, 900].map (fun b => halfUp.run [b * 134331, 100000]) = [mpfLeast26, mpfManual26, informalAuto26, informalManual26, informalCbp26].map (·.value) ∧ halfUp.run [48500 * 134331, 100000] = mpfMost26.value + 1 := by decide +kernel

/-! ## Theorems: credits and gifts -/

/-- Small employer health credit from section 45R(c), for any wage amount D (in hundreds of dollars): the full credit less two fractions of it, over the common denominator 15 x D. -/
def healthCreditScaled (base rate D fte wage : Int) : Int := base * rate * max 0 (15 * D - max 0 (fte - 10) * D - 15 * max 0 (wage - D))
/-! ## Answers for the interfaces added after comparison -/

/-- **The understatement threshold follows the filer and the disallowed credit.**
Law: IRC 6662(d)(1), (m). Personal holding companies are excluded from the corporate test. The material assistance rule substitutes “1 percent” and disregards the QBI substitution.
Says: compare without rounding, using the ordinary floor for personal holding companies and overriding either percentage for a qualifying energy disallowance.
Why: the corporate floor alone would protect a personal holding company with a $7,500 understatement on $30,000 of tax.
Limits: a prepared penalty worksheet must support any reduction, including both disclosure and reasonable basis for the disclosure route. -/
theorem substantial_all (u t k energy reduction basis : Int) :
    substantial.run [u,t,k,energy,reduction,basis] =
      (let r := if energy = 1 then 1000 else if k = 1 then 5000 else 10000
       let floor := if k = 2 then 1000000 else 500000
       let bound := max (t * r) (floor * 100000)
       let adjusted := if basis = 0 then u else u - reduction
       if adjusted * 100000 ≤ (if k = 2 then min bound (1000000000 * 100000) else bound) then 0 else 1) := rfl

theorem substantial_reduction_example :
    substantial.run [600000,3000000,0,0,100000,1] = 0 ∧ substantial.run [600000,3000000,0,0,100000,0] = 1 := by decide +kernel

theorem holdingCompany_example : substantial.run [750000,3000000,3,0,0,0] = 1 := by decide +kernel

/-- **Defenses and exceptions to manager and health plan taxes.**
Law: IRC 4958(a)(2), 4980B(b)(2), (d), 4980D(b)(3)(C), (c)(4), (d).
Says: COBRA days stop at correction or six months after required continuation ends, whichever comes first, ignoring premium default. The same cutoff limits the examination minimum. The manager defense and COBRA exclusions cancel the tax. Church plans keep the daily charge but have no examination minimum. A fully insured small employer owes nothing for insurer-only failures outside section 9811. Deduct only the waiver granted.
Why: the minimum otherwise reinstates $2,500 even where every day was excused.
Limits: the workforce test is for the event year, preserving earlier rights. A waiver here is the amount allocated to this failure. -/
theorem special_defenses (a n d x k deadline defense small exempt church waiver insured issuer staff newborn : Int) :
    excessBenefitManager.run [a,defense] = (if defense = 1 then 0 else min ((a * 10000 + 50000) / 100000) 2000000) ∧
    cobra.run [n,d,x,k,small,exempt,deadline] =
      (let d := min d deadline
       if small = 1 then 0 else if exempt = 1 then 0 else
       max (max 0 (d - x) * min (n * 10000) 20000)
         (min (n * (if k = 0 then 0 else if k = 1 then 250000 else 1500000)) (d * min (n * 10000) 20000))) ∧
    planFailure.run [n,d,x,k,church,waiver,insured,issuer,staff,newborn] =
      (let floor := if church = 1 then 0 else if k = 0 then 0 else if k = 1 then 250000 else 1500000
       let charge := max (max 0 (d - x) * (n * 10000)) (min (n * floor) (d * (n * 10000)))
       let net := if waiver = 0 then charge else max 0 (charge - waiver)
       if insured = 1 then (if issuer = 1 then (if staff = 1 then (if newborn = 1 then net else 0) else net) else net) else net) := ⟨rfl,rfl,rfl⟩

theorem planFailure_insurer_example :
    planFailure.run [1,1,0,0,0,0,1,1,1,0] = 0 ∧ planFailure.run [1,1,0,0,0,0,1,1,1,1] = 10000 := by decide +kernel

theorem managerDefense_example : excessBenefitManager.run [100000,1] = 0 := by decide +kernel
theorem cobraCutoff_example :
    cobra.run [1,300,0,0,0,0,213] = 2130000 ∧ cobra.run [2,300,300,2,0,0,10] = 200000 := by decide +kernel
theorem smallEmployerCobra_example : cobra.run [1,30,0,0,1,0,30] = 0 := by decide +kernel
theorem churchPlan_example : planFailure.run [1,30,30,1,1,0,0,0,0,0] = 0 := by decide +kernel

/-- **Nonperiodic withholding elections and identification.**
Law: IRC 3405(b), (c), (e)(12) and (13), IRS Publication 15-A on Form W-4R.
Says: pay direct rollovers gross. Enforce the 20% minimum for eligible cash rollovers and the 10% minimum when the election is barred. Otherwise honor the chosen whole percentage.
Why: an absent or rejected taxpayer number defeats a request for zero withholding.
Limits: only designated cash distributions, after any foreign withholding exclusions. -/
theorem pension_all (x k barred pct : Int) :
    pension.run [x,k,barred,pct] =
      (let rate := if k = 3 then 0 else if k = 2 then max 20000 (pct * 1000)
                   else if k = 0 then 10000 else if barred = 1 then max 10000 (pct * 1000) else pct * 1000
       (x * rate + 50000) / 100000) := rfl

theorem missingTin_example : pension.run [100000,1,1,0] = 10000 := by decide +kernel

/-- **Year-specific thresholds and credit limits.**
Law: IRC 3201, 3221, 3121, 831, 45E and 45F. SSA old-law base, IRS Publication 926, Notice 2025-67 and Rev. Proc. 2026-35.
Says: year index zero selects 2026 and one selects 2027. The pension contribution credit ends above $110,000 of wages. Setup costs require at least one eligible lower-paid employee.
Why: a wage or premium between consecutive years’ thresholds changes which dollars qualify.
Limits: contribution amounts are for one employee. Child care limits apply to the group. Section 45F(c)(4) applies the section 448(c) receipts limit to a five-year average. -/
theorem special_years (x y k yr i j p e c r n : Int) :
    rail2.run [x,y,k,yr] =
      (min x (max 0 ((if yr = 0 then 13710000 else 14280000) - y)) *
        (if k = 0 then 4900 else if k = 1 then 13100 else 13100) + 50000) / 100000 ∧
    houseWages.run [x,yr] = (if (if yr = 0 then 300000 else 310000) ≤ x then x else 0) ∧
    smallInsurer.run [i,j,p,e,yr] =
      (let tax := fun a : Int => (max 0 a * 21000 + 50000) / 100000
       if e = 1 then (if p ≤ (if yr = 0 then 290000000 else 300000000) then tax j else tax i) else tax i) ∧
    careCredit.run [c,r,k,yr] =
      (let threshold := if yr = 0 then 3200000000 else 3300000000
       min ((c * (if k ≤ threshold then 50000 else 40000) + r * 10000 + 50000) / 100000)
         (if yr = 0 then (if k ≤ threshold then 60000000 else 50000000) else if k ≤ threshold then 61913240 else 51594367)) ∧
    startupCredit.run [c,e,n,e,0,0,0] = (if n = 0 then 0 else min ((c * (if max e e ≤ 50 then 100000 else if max e e ≤ 100 then 50000 else 0) + 50000) / 100000) (max 50000 (min (n * 25000) 500000))) ∧
    contribCredit.run [x,y,e,p,50] =
      (if p ≤ 11000000 then
         (let rate := if y ≤ 2 then 100000 else if y = 3 then 75000 else if y = 4 then 50000 else if y = 5 then 25000 else 0
          (min (x * (rate / 1000)) (100000 * 100) * max 0 (100 - max 0 (e - 50) * 2) + 5000) / 10000)
       else 0) := ⟨rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem careReceipt_limit :
    careCredit.run [150000000,0,3300000000,0] = 50000000 ∧
    careCredit.run [150000000,0,3300000000,1] = 61913240 ∧
    careCredit.run [150000000,0,3300000001,1] = 51594367 := by decide +kernel

theorem noParticipant_example : startupCredit.run [100000, 10, 0, 10, 0, 0, 0] = 0 := by decide +kernel

/-- **Customs exemptions remove the minimum and any manual surcharge too.**
Law: 19 CFR 24.23(b), (c) and the fiscal year fee notices.
Says: the fee is zero on an exempt entry, otherwise use the fiscal year's bounds or flat fee.
Why: entering a value of zero would still incur the minimum.
Limits: for mixed entries only nonexempt value is entered. -/
theorem customs_all (x fy m exempt : Int) :
    mpf.run [x,fy,m,exempt] =
      (if exempt = 1 then 0 else
        min (if fy = 0 then 65150 else 67086) (max (if fy = 0 then 3358 else 3458) ((x * 346400 + 50000000) / 100000000)) +
        (if m = 1 then (if fy = 0 then 403 else 415) else 0)) ∧
    informal.run [fy,m,exempt] =
      (if exempt = 1 then 0 else if fy = 0 then (if m = 0 then 269 else if m = 1 then 806 else 1209)
       else if m = 0 then 277 else if m = 1 then 830 else 1245) := ⟨rfl,rfl⟩

/-- **The small employer credit after subsidies and the payroll tax limit.**
Law: IRC 45R(b), (c), (f), 26 CFR 1.45R-3 and Rev. Proc. 2026-35.
Says: use the exact annual benchmark, then limit the result to net premiums and, for exempt employers, payroll taxes.
Why: rounding the 2027 benchmark to whole hundreds loses the published cents.
Limits: the 2027 calculation measures wages in four-cent units and rates in twentieths. Both conversions are exact. The positive divisor guards return the unchanged values 20 and 879051. -/
theorem healthCredit_all (p q f w x yr net payroll : Int) :
    healthCredit.run [p,q,f,w,x,yr,net,payroll] =
      (let base := min p q
       let raw := if yr = 0 then
          (if f ≤ 25 then (if w * 10 ≤ 682 then
            (healthCreditScaled base (if x = 1 then 35000 else 50000) 341 f (w * 10) + 255750000) / 511500000 else 0) else 0)
         else (healthCreditScaled base ((if x = 1 then 35000 else 50000) / 5000) 879051 f (w * 25000) + 131857650) / 263715300
       min raw (if x = 1 then min net payroll else net)) := rfl

/-- **Distribution shortfalls after losses and earlier excess distributions.**
Law: IRC 4981 and 4982, subsections (b) to (e).
Says: ordinary losses offset gains before the percentage applies. Prior excess distributions increase distributions, dollar for dollar.
Why: both adjustments can remove a shortfall entirely.
Limits: the caller prepares the statutory income periods and election adjustments. -/
theorem payout_all (o g p d loss excess floor : Int) :
    reit.run [o,g,p,d,loss,excess] =
      (max 0 (o * 85000 + max 0 (g - loss) * 95000 + p * 100000 - (d + excess) * 100000) + 1250000) / 2500000 ∧
    fund.run [o,g,p,d,loss,excess,floor] =
      (max 0 (o * 98000 + max floor (g - loss) * 98200 + p * 100000 - (d + excess) * 100000) + 1250000) / 2500000 := ⟨rfl,rfl⟩


/-- **Both section 45R reductions apply to the same premium base.**
Law: IRC 45R(b), (c), (f), Rev. Proc. 2025-32.
Says: for 2026 the gross award rounds once, before the net premium and payroll caps. Outside the workforce or pay limits the final credit vanishes.
Why: reducing an already reduced credit overstates the result. -/
theorem healthCredit_correct (p q f w x net payroll : Int) (hn : 0 ≤ net) (hp : 0 ≤ payroll) :
    (f ≤ 25 → w * 10 ≤ 682 →
      ∃ gross, Nearest gross (healthCreditScaled (min p q) (if x = 1 then 35000 else 50000) 341 f (w * 10)) 511500000 ∧
        healthCredit.run [p,q,f,w,x,0,net,payroll] = min gross (if x = 1 then min net payroll else net)) ∧
    (f ≤ 10 → w ≤ 34 → ∃ gross, Nearest gross (min p q * 50000) 100000 ∧ healthCredit.run [p,q,f,w,0,0,net,payroll] = min gross net) ∧
    (25 < f ∨ 682 < w * 10 → healthCredit.run [p,q,f,w,x,0,net,payroll] = 0) := by
  refine ⟨fun hf hw => ?_, fun hf hw => ?_, fun h => ?_⟩
  · refine ⟨_, halfUp_nearest _ _ (by decide), ?_⟩
    rw [healthCredit_all]; simp only [ite_eq_left hf, ite_eq_left hw, ↓reduceIte]; rfl
  · have k : healthCreditScaled (min p q) 50000 341 f (w * 10) = min p q * 50000 * 5115 := by unfold healthCreditScaled; congr 1; omega
    refine ⟨(min p q * 50000 * 5115 + 255750000) / 511500000, ?_, ?_⟩
    · unfold Nearest; omega
    · rw [healthCredit_all]; simp only [show f ≤ 25 by omega, show w * 10 ≤ 682 by omega, show (0:Int) ≠ 1 by decide, ↓reduceIte, k]
  · rw [healthCredit_all]; simp only [↓reduceIte]; split <;> split <;> omega

/-- **The regulation's credit examples, and a company inside both limits that gets nothing.**
Law: 26 CFR 1.45R-3, the two examples on the phase-out (with the older wage amount of $25,000) and the example for a tax-exempt employer; IRC 45R(c).
Says: with $25,000 as the wage amount the formula gives $36,000 on $72,000 of premiums (9 employees, wages of $23,000) and $32,000 on $96,000 (12 employees, wages of $30,000). The 2026 rule itself gives the $28,000 of the third example ($80,000, 10 employees, $21,000, tax-exempt). In 2026, 18 employees with average wages of $51,000 are inside both limits (25 and $68,200),
but the two reductions add up to more than the whole credit.
Why: "at most 25 employees and at most twice the wage amount means some credit" is false. The two limits are necessary, not sufficient. -/
theorem healthCredit_examples : halfUp.run [healthCreditScaled 7200000 50000 250 9 230, 100000 * (15 * 250)] = 3600000 ∧ halfUp.run [healthCreditScaled 9600000 50000 250 12 300, 100000 * (15 * 250)] = 3200000 ∧ healthCredit.run [8000000, 8000000, 10, 21, 1, 0, 10000000, 10000000] = 2800000 ∧
    healthCredit.run [9600000, 9600000, 18, 51, 0, 0, 10000000, 10000000] = 0 ∧ 0 < healthCredit.run [9600000, 9600000, 17, 51, 0, 0, 10000000, 10000000] := by decide +kernel

/-- **Credit for starting a retirement plan: all of the cost up to 50 employees, half up to 100, within a band.**
Law: IRC 45E(a), (b)(1), (e)(4), 408(p)(2)(C)(i) and Notice 2024-2 B-4.
Says: the first and current credit years must both meet each size test. Within the three credit years, an earlier year with the plan established and maintained can preserve its size band for organic growth. An election to start the credit early does not by itself preserve that band. With no eligible lower-paid employee the credit is zero. Otherwise the credit is the smaller of the cost share (100%, 50% or nothing, to the nearest cent) and a limit that is $250 for each eligible lower-paid employee, but at least $500 and at most $5,000. The limit is $500 up to two such employees and $5,000 from twenty.
Why: the band has a floor and a ceiling for the limit, not for the credit: costs of $300 give $300, not $500.
Limits: first credit year and the two after it. An owner alone, without other employees, does not qualify. -/
theorem startupCredit_correct (c current n initial transaction maintained prior : Int) :
    let e := max initial (if transaction = 1 then current else if maintained = 1 then min current prior else current)
    (∃ s, Nearest s (c * (if e ≤ 50 then 100000 else if e ≤ 100 then 50000 else 0)) 100000 ∧ startupCredit.run [c, current, n, initial, transaction, maintained, prior] = (if n = 0 then 0 else min s (max 50000 (min (n * 25000) 500000)))) ∧
    (n ≤ 2 → max 50000 (min (n * 25000) 500000) = 50000) ∧ (20 ≤ n → max 50000 (min (n * 25000) 500000) = 500000) ∧ startupCredit.run [30000, 5, 1, 5, 0, 0, 0] = 30000 ∧ startupCredit.run [1000000, 51, 30, 51, 0, 0, 0] = 500000 ∧ startupCredit.run [600000, 51, 30, 51, 0, 0, 0] = 300000 :=
  ⟨⟨_, nearCent rfl, rfl⟩, fun h => by omega, fun h => by omega, by decide +kernel, by decide +kernel, by decide +kernel⟩

theorem startupGrace_example :
    startupCredit.run [100000,101,4,50,0,0,0] = 0 ∧
    startupCredit.run [100000,101,4,50,0,1,50] = 100000 ∧
    startupCredit.run [100000,101,4,50,0,1,51] = 50000 := by decide +kernel

/-- The share of section 45E(f)(3) for each year of the plan. -/
def contribShare (y : Int) : Int := if y ≤ 2 then 100000 else if y = 3 then 75000 else if y = 4 then 50000 else if y = 5 then 25000 else 0
/-- **The $1,000 ceiling limits the credit after applying the plan-year percentage.**
Law: IRC 45E(f)(1)–(3), Notice 2024-2 B-3 and Form 8881 instructions, line 6c. The limit applies to "The amount determined under paragraph (1)" before the reduction for employee count.
Says: no credit if more than 100 employees met the pay threshold before the first plan year. Otherwise for an employee within the wage limit, take 100%, 100%, 75%, 50% or 25% of contributions by year, cap at $1,000 and reduce that credit by 2% per employee above 50. Round once. At 100 employees or from year six on the result is zero.
Why: $2,000 in year three gives a capped $1,000 at 50 employees and $980 at 51. Limiting the contribution itself would give only $750 at 50.
Limits: a single employee’s share, before adding across employees. The third-year shortcut in the instructions allows $1,334 of contributions, which at 75% exceeds the statutory ceiling by 50 cents. -/
theorem contribCredit_correct (x y e w initial : Int) :
    (initial ≤ 100 →
    (w ≤ 11000000 → Nearest (contribCredit.run [x, y, e, w, initial])
      (min (x * (contribShare y / 1000)) 10000000 * max 0 (100 - max 0 (e - 50) * 2)) 10000) ∧
    (11000000 < w ∨ 100 ≤ e ∨ 6 ≤ y → contribCredit.run [x, y, e, w, initial] = 0)) ∧
    (100 < initial → contribCredit.run [x, y, e, w, initial] = 0) := by
  have ev : contribCredit.run [x, y, e, w, initial] = if initial ≤ 100 then
      (if w ≤ 11000000 then
        halfUp.run [min (x * (contribShare y / 1000)) 10000000 * max 0 (100 - max 0 (e - 50) * 2), 10000] else 0) else 0 := rfl
  rw [ev]
  constructor
  case right =>
    intro hi
    rw [if_neg (by omega)]
  intro hi
  rw [if_pos hi]
  refine ⟨fun h => ?_, fun h => ?_⟩
  · rw [ite_eq_left h]; exact halfUp_nearest _ _ (by decide)
  · split
    · rcases h with h | h | h
      · omega
      · rw [show max 0 (100 - max 0 (e - 50) * 2) = 0 by omega, Int.mul_zero]; rfl
      · rw [show contribShare y / 1000 = 0 by unfold contribShare; (repeat' split) <;> omega, Int.mul_zero,
          show min (0:Int) 10000000 = 0 by decide, Int.zero_mul]; rfl
    · rfl

theorem contribCredit_examples :
    contribCredit.run [200000, 3, 50, 11000000, 50] = 100000 ∧ contribCredit.run [200000, 3, 51, 0, 50] = 98000 ∧
    contribCredit.run [200000, 3, 50, 11000001, 50] = 0 ∧ contribCredit.run [400000, 5, 99, 0, 50] = 2000 := by decide +kernel

/-- **Paid leave credit: 12.5% at half pay, 25% at full pay, a straight line between.**
Law: IRC 45S(a)(2): "12.5 percent increased (but not above 25 percent) by 0.25 percentage points for each percentage point by which the rate of payment ... exceeds 50 percent"; (c)(1)(B) at least 50 percent.
Says: from 50% to 100% of normal wages the credit rate is a quarter of the pay rate, so the credit is the nearest cent to eligible wages capped at normal pay (or elected premiums) x pay percent / 400; above 100% it stays at 25%; below 50% there is none.
Why: "a quarter of the pay rate" is not in the statute but follows from its three numbers, and it shows a cliff: a policy that pays 49% earns nothing.
Limits: pay percent in whole points. Leave required by state law, highly paid employees and more than 12 weeks are for the caller. -/
theorem leaveCredit_correct (w p normal premium : Int) :
    let base := if premium = 1 then w else min w normal
    (50 ≤ p → p ≤ 100 → Nearest (leaveCredit.run [w, p, normal, premium]) (base * p) 400) ∧ (100 ≤ p → Nearest (leaveCredit.run [w, p, normal, premium]) (base * 25000) 100000) ∧ (p < 50 → leaveCredit.run [w, p, normal, premium] = 0) := by
  intro base
  have e : leaveCredit.run [w, p, normal, premium] = halfUp.run [base * (if 50 ≤ p then min (12500 + (p - 50) * 250) 25000 else 0), 100000] := rfl
  refine ⟨fun h1 h2 => ?_, fun h => ?_, fun h => ?_⟩
  · have := halfUp_nearest (base * p * 250) 100000 (by decide)
    rw [e, ite_eq_left h1, show min (12500 + (p - 50) * 250) 25000 = p * 250 by omega, ← Int.mul_assoc]
    unfold Nearest at *; omega
  · rw [e, ite_eq_left (by omega), show min (12500 + (p - 50) * 250) 25000 = 25000 by omega]; exact nearCent rfl
  · rw [e, ite_eq_right (by omega), Int.mul_zero]; rfl

/-- **Child care and military pay credits: a percentage up to a limit.**
Law: IRC 45F(a), (b)(1); 45P(a), (b)(1).
Says: the child care credit is the nearest cent to 40% (small business 50%) of care costs plus 10% of referral costs, at most $500,000 ($600,000). The limit is reached at $1,250,000 of care costs, or $1,200,000 for a small business. The military pay credit is the
nearest cent to 20% of at most $20,000 for each employee, so at most $4,000.
Why: a small business reaches its higher limit at a lower cost, because its rate is higher too.
Limits: child care limits for 2026; they are indexed later. Costs used for the credit reduce the deduction or the basis. -/
theorem careDuty_correct (c r x : Int) :
    (∃ t, Nearest t (c * 40000 + r * 10000) 100000 ∧ careCredit.run [c, r, 3200000001, 0] = min t 50000000) ∧ (∃ t, Nearest t (c * 50000 + r * 10000) 100000 ∧ careCredit.run [c, r, 3200000000, 0] = min t 60000000) ∧
    careCredit.run [124999900, 0, 3200000001, 0] < 50000000 ∧ careCredit.run [125000000, 0, 3200000001, 0] = 50000000 ∧ careCredit.run [120000000, 0, 3200000000, 0] = 60000000 ∧ Nearest (dutyCredit.run [x]) (min x 2000000 * 20000) 100000 ∧ dutyCredit.run [x] ≤ 400000 := by
  refine ⟨⟨_, nearCent rfl, rfl⟩, ⟨_, nearCent rfl, rfl⟩, by decide +kernel, by decide +kernel, by decide +kernel, nearCent rfl, ?_⟩
  show (min x 2000000 * 20000 + 100000 / 2) / 100000 ≤ _; omega

/-- **Research credit: at most 10% of expenses, because the base is never less than half.**
Law: IRC 41(a)(1) "20 percent of the excess"; (c)(1), (c)(2) "In no event shall the base amount be less than 50 percent of the qualified research expenses for the credit year."
Says: the regular credit is the nearest cent to 20% of expenses above the larger of (fixed percentage x average receipts) and half of the expenses. It is never negative and never above 10% of expenses (plus half a cent). The simplified credit is the nearest cent to 14%
of expenses above half of the three-year average, which is a sixth of the three years' sum; or to 6% of expenses if one of the three years had none.
Why: advertised as "20 percent", the credit is really 10% or less.
Limits: before the choice between a smaller deduction and a credit reduced by 21% (280C(c)). Basic research payments and energy consortia are not covered. -/
theorem research_correct (q f r a b c : Int) (hq : 0 ≤ q) :
    Nearest (research.run [q, f, r]) (max 0 (q * 100000 - max (r * f) (q * 50000)) * 20000) 10000000000 ∧ 0 ≤ research.run [q, f, r] ∧ 10 * research.run [q, f, r] ≤ q + 5 ∧
    (0 < a → 0 < b → 0 < c → Nearest (researchSimple.run [q, a, b, c]) (max 0 (q * 6 - (a + b + c)) * 14000) 600000) ∧ (min a (min b c) ≤ 0 → Nearest (researchSimple.run [q, a, b, c]) (q * 6000) 100000) := by
  have e : research.run [q, f, r] = halfUp.run [max 0 (q * 100000 - max (r * f) (q * 50000)), 500000] := rfl
  have s : researchSimple.run [q, a, b, c] = if min a (min b c) ≤ 0 then halfUp.run [q * 6000, 100000] else halfUp.run [max 0 (q * 6 - (a + b + c)) * 14000, 600000] := rfl
  refine ⟨?_, ?_, ?_, fun h1 h2 h3 => ?_, fun h => ?_⟩
  · have := halfUp_nearest (max 0 (q * 100000 - max (r * f) (q * 50000))) 500000 (by decide); rw [← e] at this; unfold Nearest at *; omega
  · rw [e]; show 0 ≤ (max 0 (q * 100000 - max (r * f) (q * 50000)) + 500000 / 2) / 500000; omega
  · rw [e]; show 10 * ((max 0 (q * 100000 - max (r * f) (q * 50000)) + 500000 / 2) / 500000) ≤ _; omega
  · rw [s, ite_eq_right (by omega)]; exact halfUp_nearest _ _ (by decide)
  · rw [s, ite_eq_left h]; exact nearCent rfl

/-- **Counterexample: having done a little research before more than doubles the simplified credit.**
Law: IRC 41(c)(4)(A), (B): 6 percent applies if there were no expenses "in any one of the 3 taxable years preceding".
Says: with $100,000 of research expenses this year, a company with none in the last three years gets $6,000. One with a single dollar in each of them gets $13,999.93.
Why: "more past spending means a smaller credit" is false at zero. A start-up that missed the paperwork for small early expenses loses more than half of the credit. -/
theorem research_newcomer : researchSimple.run [10000000, 0, 0, 0] = 600000 ∧ researchSimple.run [10000000, 100, 100, 100] = 1399993 := by decide +kernel

/-- **Gifts of business owners: only what is above half a percent of income counts.**
Law: IRC 170(b)(1)(I): "only to the extent that the aggregate of such contributions exceeds 0.5 percent of the taxpayer's contribution base"; (H): the base is adjusted gross income without loss carrybacks.
Says: the deduction is the nearest cent to gifts less 0.5% of income, zero if gifts are at or below that, never more than the gifts, and it rises dollar for dollar above the floor. An owner with $200,000 of income who gives $5,000 deducts $4,000.
Why: from 2026 an S corporation or partnership that passes a small gift through to its owners usually passes through nothing deductible.
Limits: itemizers only. The percentage limits come first, and the order in which kinds of gifts use up the floor matters for what is carried forward. -/
theorem giftAfterFloor_correct (g a k : Int) (ha : 0 ≤ a) (hg : 0 ≤ g) :
    Nearest (giftAfterFloor.run [g, a]) (max 0 (g * 100000 - a * 500)) 100000 ∧ (g * 200 ≤ a → giftAfterFloor.run [g, a] = 0) ∧ giftAfterFloor.run [g, a] ≤ g ∧ (0 ≤ k → a ≤ g * 200 → giftAfterFloor.run [g + k, a] = giftAfterFloor.run [g, a] + k) ∧
    giftAfterFloor.run [500000, 20000000] = 400000 := by
  have e : ∀ g, giftAfterFloor.run [g, a] = (max 0 (g * 100000 - a * 500) + 100000 / 2) / 100000 := fun _ => rfl
  refine ⟨nearCent rfl, fun h => ?_, ?_, fun h1 h2 => ?_, by decide +kernel⟩ <;> simp only [e] <;> omega

/-! ## Every table line and flat rate, worked by hand from the words of the law -/

/-- **What each percentage in this file comes to on $1,000.**
Law: IRC 6662(a) "20 percent", (h), (i), (j) "40 percent", (l) "50 percent", 6663(a) "75 percent"; 4972, 4979, 4971(a)(1) and (3) "10 percent", 4971(a)(2) "5 percent", 4971(b) "100 percent", 4980 "20 percent" and "50 percent"; 4942 "30 percent", 4943, 4944, 4955
"10 percent", 4945, 4966 "20 percent", 4911 "25 percent", 4912 "5 percent", 4967 "125 percent"; 6676 "20 percent", 4940 "1.39 percent", 4985 with 1(h)(1)(D) "20 percent", 5000 "25 percent", 887 "4 percent", 4671(b)(2) "10 percent", 5000C "2 percent".
Says: on $1,000 the six accuracy and fraud penalties are $200, $400, $400, $400, $500 and $750. The eight retirement plan taxes are $100, $100, $100, $50, $100, $1,000, $200 and $500. The nine taxes on charities are $300, $100, $100, $200, $250, $50, $100, $200 and
$1,250. The seven single-rate taxes, in the order listed above, are $200, $13.90, $200, $250, $40, $100 and $20.
Why: the family theorems hold for any rate, so they would still pass with a wrong one. These amounts were worked out from the statute's words and not from the constants, so a wrong rate, or two table lines in the wrong order, fails here. -/
theorem special_rates :
    [0, 1, 2, 3, 4, 5].map (fun k => accuracy.run [100000, k, 600000, 0]) = [20000, 40000, 40000, 40000, 50000, 75000] ∧
    [0, 1, 2, 3, 4, 5, 6, 7].map (fun k => planExcise.rule.run [100000, k]) = [10000, 10000, 10000, 5000, 10000, 100000, 20000, 50000] ∧
    [0, 1, 2, 3, 4, 5, 6, 7, 8].map (fun k => exemptExcise.rule.run [100000, k]) = [30000, 10000, 10000, 20000, 25000, 5000, 10000, 20000, 125000] ∧
    [excessRefund, foundation, insider, nonconform, shipping, importedSubstance, procurement].map (fun f => f.rule.run [100000]) = [20000, 1390, 20000, 25000, 4000, 10000, 2000] := by decide +kernel

/-- **Allocate the annual base separately to every contingent payment.**
Law: 26 CFR 1.280G-1 Q&A 38 and 39, IRC 280G(b) and 4999.
Says: test all present values together. Assign this payment its proportional base, then deduct the larger of its share and its own proven past compensation.
Why: using an aggregate offset lets a second payment absorb the first payment’s reasonable compensation.
Limits: round the allocated base to cents. Splitting the base at a million cents keeps each product in range. The leading quotient cannot exceed the leading digits because this payment's value is at most the total. Its remainder is below the total, at most two trillion cents. -/
def allocatedShare (b q other : Int) : Int :=
  if other = 0 then b else
  let total := max 1 (q + other)
  let high := b / 1000000
  let low := min 999999 (max 0 (b - high * 1000000))
  let whole := min high (high * q / total)
  let carry := min 2000000000000 (max 0 (high * q - whole * total))
  whole * 1000000 + (carry * 1000000 + low * q + total / 2) / total

/-- **The bounded allocation computes the rounded present-value ratio.**
Law: 26 CFR 1.280G-1 Q&A 38 allocates in proportion to present values.
Says: with other payments present, the result equals the nearest cent to the annual base times this present value divided by the total present value.
Why: multiplying first could overflow on large awards. Splitting the numerator must preserve the allocation down to the cent.
Limits: half cents round up. The single-payment case receives the full base by definition. -/
theorem allocatedShare_ratio (b q other : Int) (hb : 0 ≤ b) (hq : 0 ≤ q)
    (ho : 0 < other) (ht : q + other ≤ 2000000000000) :
    allocatedShare b q other = (b * q + (q + other) / 2) / (q + other) := by
  let t := q + other
  let h := b / 1000000
  let w := h * q / t
  have pos : 0 < t := by unfold t; omega
  have nz : t ≠ 0 := by omega
  have small : w ≤ h := Int.ediv_le_of_le_mul pos
    (Int.mul_le_mul_of_nonneg_left (by unfold t; omega) (by unfold h; omega))
  have rest : min 2000000000000 (max 0 (h * q - w * t)) = h * q - w * t := by
    have eq : w * t + h * q % t = h * q := Int.ediv_mul_add_emod _ _
    have lo := Int.emod_nonneg (h * q) nz
    have hi := Int.emod_lt_of_pos (h * q) pos
    have lim : t ≤ 2000000000000 := ht
    omega
  have digits : min 999999 (max 0 (b - h * 1000000)) = b - h * 1000000 := by unfold h; omega
  have balance : b * q + t / 2 =
      ((h * q - w * t) * 1000000 + (b - h * 1000000) * q + t / 2) + w * 1000000 * t := by
    rw [Int.sub_mul, Int.sub_mul, show h * 1000000 * q = h * q * 1000000 by ac_rfl,
      show w * 1000000 * t = w * t * 1000000 by ac_rfl]
    omega
  unfold allocatedShare
  rw [ite_eq_right (by omega : other ≠ 0), show max 1 (q + other) = t by unfold t; omega]
  dsimp only
  rw [show min h (h * q / t) = w from Int.min_eq_right small]
  rw [digits, rest]
  change w * 1000000 + _ = (b * q + t / 2) / t
  rw [balance, Int.add_mul_ediv_right _ _ nz, Int.add_comm]

/-- **Apply the parachute test jointly and the compensation offset separately.**
Law: IRC 280G(b)(1)–(4), 4999 and 26 CFR 1.280G-1 Q&A 38–39.
Says: for each payment above the joint trigger, subtract its allocated share or its proven past pay, whichever is larger, before applying 20%.
Why: two equal $150,000 payments with $100,000 of past pay in just one yield $30,000 tax.
Limits: enter each payment separately. The allocation rounds to cents. The high and low parts of the base are split at one million cents. Because the payment value is at most the total, the quotient cannot exceed the high part, the carry is below the total and the low part is below one million. The range guards therefore leave the amounts unchanged. -/
theorem golden_correct (p q b r e other : Int) :
    let excess := if e = 1 then 0 else if b * 3 ≤ q + other then max 0 (p - max (allocatedShare b q other) r) else 0
    parachute.run [p,q,b,r,e,other] = excess ∧ golden.run [p,q,b,r,e,other] = (excess * 20000 + 50000) / 100000 := ⟨rfl,rfl⟩

theorem golden_split_example :
    parachute.run [15000000,15000000,10000000,10000000,0,15000000] = 5000000 ∧
    parachute.run [15000000,15000000,10000000,0,0,15000000] = 10000000 ∧
    golden.run [15000000,15000000,10000000,10000000,0,15000000] +
    golden.run [15000000,15000000,10000000,0,0,15000000] = 3000000 := by decide +kernel

/-- **Gross valuation penalties require an annual underpayment above the applicable limit.**
Law: IRC 6662(e)(2) and (h). Gross valuation changes the percentage but retains the strict dollar test.
Says: the gross income tax valuation rate is zero through $5,000 or $10,000 for a corporation other than an S corporation or personal holding company.
Why: a claim of twice the correct basis alone does not establish the dollar test.
Limits: the annual total includes all substantial chapter 1 valuation misstatements.
Covers: AccuracyOrFraudPenalty -/
theorem accuracy_correct (x k total corp : Int) :
    accuracy.run [x,k,total,corp] =
      (let rate := if k = 0 then 20000 else if k = 1 then 40000 else if k = 2 then 40000 else if k = 3 then 40000 else if k = 4 then 50000 else 75000
       let amount := (x * rate + 50000) / 100000
       if k = 1 then (if total ≤ (if corp = 1 then 1000000 else 500000) then 0 else amount) else amount) := rfl

theorem valuation_example :
    accuracy.run [500000,1,500000,0] = 0 ∧ accuracy.run [500001,1,500001,0] = 200000 ∧
    accuracy.run [1000000,1,1000000,1] = 0 ∧ accuracy.run [1000001,1,1000001,1] = 400000 := by decide +kernel

/-- **Normal pay caps wages independently of the percentage cap.**
Law: IRC 45S(a)(1) and (b)(1).
Says: cap each employee's wages at normal wages for the leave hours. The insurance election instead uses premiums.
Why: 120% pay for 40 hours at $25 gives a $250 credit rather than $300. -/
theorem leaveCredit_all (w p normal premium : Int) :
    leaveCredit.run [w,p,normal,premium] =
      ((if premium = 1 then w else min w normal) * (if 50 ≤ p then min (12500 + (p - 50) * 250) 25000 else 0) + 50000) / 100000 := rfl

theorem leaveCredit_example : leaveCredit.run [120000,120,100000,0] = 25000 ∧ leaveCredit.run [120000,120,100000,1] = 30000 := by decide +kernel

/-- **Official example: understatements of $8,163 and $5,775 are substantial.**
Law: 26 CFR 1.6662-4(b)(6), Example 1, and (c)(5), Example 3 (federal/cfr/t26/part1.txt): a return with "tax liability of $2,734" and a correct tax of "$12,339"; because of an item with substantial authority "the amount of tax that is treated as shown on A's return is $4,176"; "Because the $8,163 understatement exceeds the greater of 10 percent of the tax
required to be shown on the return for the year, i.e., $1,234 ($12,339 × .10) or $5,000, A has a substantial understatement"; an understatement of "$5,775" with a correct tax of "$7,279" is substantial too.
Says: in the first example the understatement before the reduction is $9,605 ($12,339 less $2,734), the reduction for substantial authority is $1,442 ($4,176 less $2,734), and $8,163 remain. The rule answers yes for both individuals.
Why: the inputs and answers are copied from the regulation, and the two differences are taken from its figures. In both cases the $5,000 floor decides and not the 10 percent.
Limits: the regulation prints no example with the answer no, so the examples alone would accept a rule that always says yes. The theorems above fix the limit from both sides. -/
theorem substantial_official :
    1233900 - 273400 = (960500 : Int) ∧ 417600 - 273400 = (144200 : Int) ∧ 960500 - 144200 = (816300 : Int) ∧
    substantial.run [960500, 1233900, 0, 0, 144200, 1] = 1 ∧ substantial.run [577500, 727900, 0, 0, 0, 0] = 1 := by decide +kernel

/-- **Official example: 2% of a $50 million federal purchase, and of the taxed part of two payments of $5 million.**
Law: 26 CFR 1.5000C-6, Examples 3, 4 and 5 (federal/cfr/t26/part1.txt): "Agency M must withhold $1 million (2 percent of $50 million) on the payment"; with a contract price of $10 million of which $3 million is not exempt, "Agency N withholds $30,000 on each payment"; the tax on both payments together
"is $60,000".
Says: the rule gives $1,000,000 on $50,000,000. Of each payment of $5,000,000 the part 3/10 is taxed, which is $1,500,000, and gives $30,000; the $3,000,000 of both payments give $60,000.
Why: the inputs and results are copied from the regulation. The second example shows what the input means: the part of the payment that is not exempt, and not the whole payment. -/
theorem procurement_official :
    procurement.rule.run [5000000000] = 100000000 ∧ procurement.rule.run [500000000 * 3 / 10] = 3000000 ∧ procurement.rule.run [300000000] = 6000000 := by decide +kernel

/-- **Official example: income deferred by a fiscal year, $40,000, $137,500 and $150,000.**
Law: 26 CFR 1.7519-1T(b)(5)(vi), Examples 3 and 4, and (d), Example 1 (federal/cfr/t26/part1.txt): "D has net base year income of $40,000"; "E's net base year income is $137,500"; "G's net base year income is $150,000 ($300,000 × 6/12)".
Says: income of $140,000 with $60,000 of owner pay, $10,000 of it in the three deferral months, gives $40,000. Income of $120,000 with $90,000 of owner pay, $55,000 of it in eleven deferral months, gives $137,500. Income of $300,000 with six months and no owner pay gives $150,000.
Why: these are the examples of the regulation that the theorem on this rule above does not use. The second has a bonus paid after the deferral months, which makes the deferred income larger than the income itself.
Limits: the deposit printed in the last example ($13,500) uses the rates of 1987. Another example has a base year of two months; the rule is for twelve months and does not cover it. -/
theorem baseIncome_official :
    baseIncome.run [14000000, 3, 6000000, 1000000] = 4000000 ∧ baseIncome.run [12000000, 11, 9000000, 5500000] = 13750000 ∧
    baseIncome.run [30000000, 6, 0, 0] = 15000000 := by decide +kernel

def specialRules : List Rule :=
  [trustFund, accuracy, substantial, badCheck, excessRefund.rule, prohibited, planExcise.rule, parachute, golden, foundation.rule, selfDeal, selfDealManager, excessBenefit, excessBenefitManager, execPay, endowment, exemptExcise.rule,
   insider.rule, factoring, cobra, planFailure, failureCap, nonconform.rule, pension, rail1Employee, rail1Employer, rail2, houseWages, houseFuta, smallInsurer, imputed, baseIncome, electPay, branchAmount, branch, shipping.rule, reit, fund,
   importedSubstance.rule, procurement.rule, mpf, informal, healthCredit, startupCredit, contribCredit, leaveCredit, careCredit, dutyCredit, research, researchSimple, giftAfterFloor]

def specialParams : List Param :=
  [valuationMin, valuationCorp, energyShare, railTier1Base27, railBase27, houseFrom27, premium27, hcWage27, careMost27, careSmall27, careReceipts26, careReceipts27, contribWageLimit,
   accRate, accGross, accSubstance, accForeign, accCharity, fraudRate, subShare, subLeast, subShareQbi, subLeastCorp, subMostCorp, checkRate, checkFrom, checkFlat, refundRate, ptFirst, ptSecond, planExtra, planExcess, planShort,
   planMulti, planCsec, planStill, planRevert, planRevertHigh, paraMultiple, goldenRate, foundationRate, dealFirst, dealSecond, dealManager, dealRefuse, dealCap, benefitFirst, benefitSecond, benefitManager, benefitCap, execFrom,
   endowLow, endowMid, endowHigh, endowFrom, endowMidFrom, endowHighFrom, endowStudents, endowUsShare, fdUndistributed, fdHoldings, fdRisky, fdSpending, eoLobbyExcess, eoLobbyLost, eoPolitical, eoDonorFund, eoDonorBenefit, factorRate, cobraDay,
   cobraFamily, cobraLeast, cobraLeastMore, cobraCapRate, cobraCapMost, planDay, planLeast, planLeastMore, planCapRate, planCapMost, nonconformRate, pensionOnce, pensionRoll, railEmployee, railEmployer, railRep, railBase,
   houseFrom, houseFutaFrom, smallPremium, highestRate, electPoint, electLeast, branchRate, transportRate, reitRate, reitOrdinary, reitGain, fundRate, fundOrdinary, fundGain, importRate, procureRate, mpfRate, mpfLeast26, mpfMost26,
   mpfManual26, informalAuto26, informalManual26, informalCbp26, mpfLeast27, mpfMost27, mpfManual27, informalAuto27, informalManual27, informalCbp27, hcRate, hcRateExempt, hcFree, hcSpan, hcMost, hcWage, startRate, startRateSmall,
   startSmall, startMost, startLeast, startEach, startCap, contribFull, contrib2, contrib3, contrib4, contribStart, contribCut, contribEach, leaveRate, leaveMost, leaveStep, leaveLeast, careRate, careRateSmall, careRefer, careMost,
   careMostSmall, dutyRate, dutyMost, resRate, resLeast, resSimple, resSimpleBase, resNew, ownerGiftFloor]

example : specialRules.all (·.safe) = true := by decide +kernel

end TaxKernel.Federal
