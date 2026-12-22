import TaxKernel.Kernel
import TaxKernel.Tables
import TaxKernel.Federal.Payroll
import TaxKernel.Federal.Income
/-!
# Federal taxes on owners, corporations and payments, 2026: the second group

Law: IRC 1(h) and 1(j)(5) (capital gains), 1411 (net investment income tax), 3101(b)(2) and 1401(b)(2) (Additional Medicare Tax liability), 55 (alternative minimum taxes),
59A (base erosion), 168(k) (bonus depreciation), 199A (business income deduction with its wage limit), 461(l) (excess business losses), 512 (exempt organizations), 1374 and 1375
(S corporations), 45B (tip credit), 3302 (unemployment credit), 3402(q) (gambling), 3509 (misclassified workers), 1441 to 1446 (payments to foreign persons), 4375 and 4376 (health plan fee),
26 CFR 31.6302-1 (deposits).

Many of these taxes start from an amount that a formula cannot find (adjusted financial statement income, recognized built-in gain, adjusted net capital gain). Such an amount is an input,
and the note of each theorem says so.
-/
namespace TaxKernel.Federal
open TaxKernel

/-- Amounts for the largest corporations: up to $1 trillion. -/
def hugeAmt : Int := 100000000000000
def p505 : String := "federal/pubs/p505-2026.raw.txt"

/-! ## Additional Medicare Tax and net investment income tax -/

def addMedJoint : Param := ⟨"additionalMedicareFromJoint", 25000000, "cents", "$250,000", "IRC 3101(b)(2)(A), 1401(b)(2)(A)(i)", usc "3101", "(A) in the case of a joint return, $250,000"⟩
def addMedOther : Param := ⟨"additionalMedicareFromOther", 20000000, "cents", "$200,000", "IRC 3101(b)(2)(C), 1401(b)(2)(A)(iii)", usc "3101", "(C) in any other case, $200,000."⟩
def additionalMedicareLiability : Rule :=
  { fn := "AdditionalMedicareLiability", title := "Additional Medicare Tax owed for the year", jur := "federal", cat := "income"
    records := ["fed-additional-medicare-liability"], cite := "IRC 3101(b)(2), 1401(b)(2)(A), (B), 1402(b)(2)"
    doc := "the 0.9% Additional Medicare Tax a person owes for the year on Medicare wages and self-employment income above $250,000 (joint), $125,000 (married filing separately) or $200,000 (all others, including a surviving spouse). Net earnings under $400 do not count. Railroad pay has a threshold of its own of the same size. Tax already withheld by employers is credited separately."
    inputs := [amt "medicareWages" "Medicare wages of the year from all employers (of both spouses on a joint return)", amt "seIncome" "Net earnings from self-employment, or zero for a loss; on a joint return leave out those of a spouse who earned less than $400", statusSingleSurvivor,
      amt "railroadPay" "Pay of the year under the Railroad Retirement Tax Act (Form W-2, box 14a)"]
    body := .letE "threshold" (byStatus (v 2) addMedOther addMedJoint addMedOther (addMedJoint / 2)) <|
      .letE "taxedEarnings" (.ifLe seFloor (v 1) (v 1) 0) <|
      atRate (.max 0 (v 0 - v 4) + .max 0 (v 5 - .max 0 (v 4 - v 0)) + .max 0 (v 3 - v 4)) addMedRate }

def niitRate : Param := ⟨"netInvestmentIncomeRate", 3800, "rate", "3.8 percent", "IRC 1411(a)(1)", usc "1411", "a tax equal to 3.8 percent of the lesser of— (A) net investment income for such taxable year"⟩
def niitJoint : Param := ⟨"netInvestmentIncomeFromJoint", 25000000, "cents", "$250,000", "IRC 1411(b)(1)", usc "1411", "or a surviving spouse (as defined in section 2(a)), $250,000"⟩
def niitOther : Param := ⟨"netInvestmentIncomeFromOther", 20000000, "cents", "$200,000", "IRC 1411(b)(3)", usc "1411", "(3) in any other case, $200,000."⟩
def niitEstate : Param := ⟨"netInvestmentIncomeFromEstate", 1600000, "cents", "$16,000", "IRC 1411(a)(2)(B)(ii); Rev. Proc. 2025-32, sec. 4.01, Table 5", rp2532, "Over $16,000 $3,851 plus 37% of"⟩
def netInvestment : Rule :=
  { fn := "NetInvestmentIncomeTax", title := "Net investment income tax", jur := "federal", cat := "income", records := ["fed-net-investment-income-tax"], cite := "IRC 1411(a), (b)"
    doc := "the 3.8% tax on net investment income, or on income above the yearly threshold if that is less. Income from a business in which the owner takes an active part is not investment income."
    inputs := [amt "investmentIncome" "Net investment income (for an estate or trust: the undistributed part)", signed "adjustedIncome" "Modified adjusted gross income (estate or trust: adjusted gross income)",
      ⟨"status", "choice:Single,Married filing jointly or surviving spouse,Head of household,Married filing separately,Estate or trust", 0, 4, "Filing status"⟩]
    body := .letE "threshold" (.ifEq (v 2) 4 niitEstate (byStatus (v 2) niitOther niitJoint niitOther (niitJoint / 2))) <|
      atRate (.min (v 0) (.max 0 (v 1 - v 3))) niitRate }

/-! ## Capital gains of individuals -/

def gainRate15 : Param := ⟨"capitalGainRateMiddle", 15000, "rate", "15 percent", "IRC 1(h)(1)(C)", usc "1", "(C) 15 percent of the lesser of— (i) so much of the adjusted net capital gain"⟩
def gainRate20 : Param := ⟨"capitalGainRateHigh", 20000, "rate", "20 percent", "IRC 1(h)(1)(D)", usc "1", "(D) 20 percent of the adjusted net capital gain (or, if less, taxable income)"⟩
def gainLimit (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "Rev. Proc. 2025-32, sec. 4.03; IRC 1(j)(5)(B)", rp2532, quote⟩
def zeroMfj := gainLimit "gainZeroRateMaxMfj" 9890000 "$98,900" "Married Individuals Filing Joint Returns and $98,900 $613,700"
def midMfj := gainLimit "gainMiddleRateMaxMfj" 61370000 "$613,700" "Married Individuals Filing Joint Returns and $98,900 $613,700"
def zeroMfs := gainLimit "gainZeroRateMaxMfs" 4945000 "$49,450" "Married Individuals Filing Separate Returns $49,450 $306,850"
def midMfs := gainLimit "gainMiddleRateMaxMfs" 30685000 "$306,850" "Married Individuals Filing Separate Returns $49,450 $306,850"
def zeroHoh := gainLimit "gainZeroRateMaxHoh" 6620000 "$66,200" "Heads of Household $66,200 $579,600"
def midHoh := gainLimit "gainMiddleRateMaxHoh" 57960000 "$579,600" "Heads of Household $66,200 $579,600"
def zeroSingle := gainLimit "gainZeroRateMaxSingle" 4945000 "$49,450" "All Other Individuals $49,450 $545,500"
def midSingle := gainLimit "gainMiddleRateMaxSingle" 54550000 "$545,500" "All Other Individuals $49,450 $545,500"

def ordinaryScaled : Rule :=
  { fn := "OrdinaryTaxScaled", title := "Rate-table tax by filing status", jur := "federal", cat := "helper", unit := "scaled"
    doc := "income tax from the 2026 rate table for this filing status, in units of 1/100,000 cent."
    inputs := [⟨"taxable", "cents", 0, maxAnnual, ""⟩, ⟨"status", "choice", 0, 3, ""⟩]
    body := byStatus (v 1) (incomeSingle.app [v 0]) (incomeMfj.app [v 0]) (incomeHoh.app [v 0]) (incomeMfs.app [v 0]) }

def withGains : Rule :=
  { fn := "IndividualIncomeTaxWithGains", title := "Owner's federal income tax with long-term gains", jur := "federal", cat := "income", records := ["fed-individual-capital-gains", "fed-individual-income-tax"]
    cite := "IRC 1(h)(1)(A) to (D), 1(j)(5); Rev. Proc. 2025-32, sec. 4.03"
    doc := "regular income tax when taxable income includes long-term capital gain or qualified dividends: the rate tables on the rest, and 0%, 15% and 20% on the gain, but never more than the rate tables on everything."
    inputs := [amt "taxableIncome" "Taxable income, including the gain", amt "gain" "Adjusted net capital gain: long-term gain plus qualified dividends, without 25% and 28% gain", statusJointSurvivor]
    body :=
      .letE "gainTaxed" (.min (v 1) (v 0)) <|
      .letE "zeroRateMax" (byStatus (v 2) zeroSingle zeroMfj zeroHoh zeroMfs) <|
      .letE "middleRateMax" (byStatus (v 2) midSingle midMfj midHoh midMfs) <|
      .letE "ordinary" (.max 0 (v 0 - v 3)) <|
      .letE "atZero" (.max 0 (.min (v 0) (v 4) - v 6)) <|
      .letE "atMiddle" (.min (v 3 - v 7) (.max 0 (.min (v 0) (v 5) - (v 6 + v 7)))) <|
      .letE "special" (ordinaryScaled.app [v 6, v 2] + v 8 * gainRate15 + (v 3 - v 7 - v 8) * gainRate20) <|
      halfUp.app [.max 0 (.min (ordinaryScaled.app [v 0, v 2]) (v 9)), rateScale] }

/-! ## Alternative minimum tax of individuals -/

def amtP (name : String) (val : Int) (shown quote cite : String) : Param := ⟨name, val, "cents", shown, "Rev. Proc. 2025-32, sec. 4.10; " ++ cite, rp2532, quote⟩
def amtExMfj := amtP "amtExemptionMfj" 14020000 "$140,200" "Joint Returns or Surviving Spouses $140,200" "IRC 55(d)(1)(A)"
def amtExSingle := amtP "amtExemptionSingle" 9010000 "$90,100" "Unmarried Individuals (other than Surviving Spouses) $90,100" "IRC 55(d)(1)(B)"
def amtExMfs := amtP "amtExemptionMfs" 7010000 "$70,100" "Married Individuals Filing Separate Returns $70,100" "IRC 55(d)(1)(C)"
def amtHighMfs := amtP "amtHighRateFromMfs" 12225000 "$122,250" "Married Individuals Filing Separate Returns $122,250" "IRC 55(b)(1)(C)"
def amtHighOther := amtP "amtHighRateFromOther" 24450000 "$244,500" "All Other Taxpayers $244,500" "IRC 55(b)(1)(A)"
def amtOutMfj := amtP "amtPhaseOutFromMfj" 100000000 "$1,000,000" "Joint Returns or Surviving Spouses $1,000,000 $1,280,400" "IRC 55(d)(2)(A)"
def amtOutSingle := amtP "amtPhaseOutFromSingle" 50000000 "$500,000" "Unmarried Individuals (other than $500,000 $680,200" "IRC 55(d)(2)(B)"
def amtOutMfs := amtP "amtPhaseOutFromMfs" 50000000 "$500,000" "Married Individuals Filing Separate $500,000 $640,200" "IRC 55(d)(2)(C)"
def amtLow : Param := ⟨"amtRateLow", 26000, "rate", "26 percent", "IRC 55(b)(1)(A)(i)", usc "55", "26 percent of so much of the taxable excess as does not exceed $175,000"⟩
def amtHigh : Param := ⟨"amtRateHigh", 28000, "rate", "28 percent", "IRC 55(b)(1)(A)(ii)", usc "55", "28 percent of so much of the taxable excess as exceeds $175,000."⟩
def amtPhase : Param := ⟨"amtPhaseOutRate", 50000, "rate", "50 percent", "IRC 55(d)(4)(A)(ii)(IV)", usc "55", "by substituting “50 percent” for “25 percent”"⟩

def amtExcess : Rule :=
  { fn := "AmtTaxableExcess", title := "Taxable excess for the alternative minimum tax", jur := "federal", cat := "helper", unit := "half cents"
    doc := "alternative minimum taxable income less the exemption that is left after its phase-out, in half cents. For married filing separately, income is first increased as section 55(d)(2) requires."
    inputs := [amt "minimumIncome" "", ⟨"status", "choice", 0, 3, ""⟩]
    body :=
      .letE "exemption" (byStatus (v 1) amtExSingle amtExMfj amtExSingle amtExMfs) <|
      .letE "phaseOutFrom" (byStatus (v 1) amtOutSingle amtOutMfj amtOutSingle amtOutMfs) <|
      .letE "exemptionLeft" (.max 0 (v 2 * 2 - .max 0 (v 0 - v 3) * (amtPhase * 2) / rateScale)) <|
      .letE "added" (.ifEq (v 1) 3 (.min (v 2 * 2) (.max 0 (v 0 - (v 3 + v 2 * 2)) * (amtPhase * 2) / rateScale)) 0) <|
      .max 0 (v 0 * 2 + v 5 - v 4) }

def individualAmt : Rule :=
  { fn := "IndividualAlternativeMinimumTax", title := "Owner's alternative minimum tax", jur := "federal", cat := "income", records := ["fed-individual-amt"]
    cite := "IRC 55(a), (b)(1), (d); Rev. Proc. 2025-32, sec. 4.10"
    doc := "the alternative minimum tax of an individual: 26% and 28% of alternative minimum taxable income above the exemption, less the regular tax."
    inputs := [amt "minimumIncome" "Alternative minimum taxable income before the amount that married persons filing separately must add; that is added here (Form 6251, line 4, already contains it)", amt "regularTax" "Regular income tax after the foreign tax credit", amt "foreignCredit" "Alternative minimum tax foreign tax credit", statusJointSurvivor]
    body :=
      .letE "excess" (amtExcess.app [v 0, v 3]) <|
      .letE "highFrom" (.ifEq (v 3) 3 (amtHighMfs * 2) (amtHighOther * 2)) <|
      .letE "tentative" (.min (v 4) (v 5) * amtLow + .max 0 (v 4 - v 5) * amtHigh) <|
      halfUp.app [.max 0 (v 6 - (v 1 + v 2) * (rateScale * 2)), rateScale * 2] }

/-! ## Qualified business income deduction with the wage and property limit -/

def qbiWage50 : Param := ⟨"qbiWageLimit", 50000, "rate", "50 percent", "IRC 199A(b)(2)(B)(i)", usc "199A", "(i) 50 percent of the W–2 wages with respect to the qualified trade or business"⟩
def qbiWage25 : Param := ⟨"qbiWageLimitWithProperty", 25000, "rate", "25 percent", "IRC 199A(b)(2)(B)(ii)", usc "199A", "the sum of 25 percent of the W–2 wages with respect to the qualified trade or business"⟩
def qbiProperty : Param := ⟨"qbiPropertyLimit", 2500, "rate", "2.5 percent", "IRC 199A(b)(2)(B)(ii)", usc "199A", "plus 2.5 percent of the unadjusted basis immediately after acquisition of all qualified property"⟩
def qbiWidth : Param := ⟨"qbiPhaseInWidth", 7500000, "cents", "$75,000", "IRC 199A(b)(3)(B)(ii)(II)", usc "199A", "bears to (II) $75,000 ($150,000 in the case of a joint return)."⟩
def qbiWidthJoint : Param := ⟨"qbiPhaseInWidthJoint", 15000000, "cents", "$150,000", "IRC 199A(b)(3)(B)(ii)(II)", usc "199A", "bears to (II) $75,000 ($150,000 in the case of a joint return)."⟩

def qbiFull : Rule :=
  { fn := "QbiDeduction", title := "Qualified business income deduction (any income)", jur := "federal", cat := "income", records := ["fed-qbi-deduction"]
    cite := "IRC 199A(a), (b)(1) to (3), (d)(3), (i); 26 CFR 1.199A-1(d); Rev. Proc. 2025-32, sec. 4.26; Rev. Proc. 2026-35, sec. 3.28"
    doc := "the owner's deduction for qualified business income, at any level of taxable income: 20% of the income of one business, cut back to a limit based on wages and property as taxable income passes through the phase-in range. A specified service business (health, law, accounting, consulting, finance and similar) loses the whole deduction over the same range. 20% of real estate trust dividends and publicly traded partnership income comes on top. The sum is at most 20% of taxable income less net capital gain, but at least $400 for an active business with an income of $1,000 or more ($415 and $1,030 in 2027). A business loss gives no deduction and counts in the next year, except a loss of a service business when taxable income is above the range."
    inputs := [⟨"businessIncome", "cents", -25000000000, 25000000000, "Qualified business income of the business, without tips that are deducted under section 224; negative for a loss"⟩, amt "wages" "Owner's share of Form W-2 wages paid by the business" 500000000000, amt "property" "Owner's share of the unadjusted basis of qualified property" 500000000000,
      amt "taxableIncome" "Taxable income before this deduction and before the limit on itemized deductions of section 68", amt "capitalGain" "Net capital gain and qualified dividends", statusSingleSurvivor,
      bizYesNo "serviceBusiness" "Does the business work in health, law, accounting, actuarial science, performing arts, consulting, athletics, finance, brokerage, investing or trading, or does it live from the fame or skill of its people? Usually No. Also No if this work brings less than 10% of its gross receipts (5% if they are above $25 million)", bizYesNo "active" "Does the owner materially participate, in general by working in the business more than 500 hours a year? (needed for the $400 minimum)",
      signed "reitIncome" "Qualified dividends of real estate investment trusts and income of publicly traded partnerships, less losses", startYear]
    body :=
      .letE "width" (.ifEq (v 5) 1 qbiWidthJoint qbiWidth) <|
      .letE "over" (.min (v 10) (.max 0 (v 3 - qbiThreshold.app [v 5, v 9]))) <|
      .letE "kept" (.ifEq (v 6) 1 (.max 0 (v 10 - v 11)) (v 10)) <|
      .letE "income" (halfUp.app [.max 0 (v 0) * v 12, v 10]) <|
      .letE "wagesKept" (halfUp.app [v 1 * v 12, v 10]) <|
      .letE "propertyKept" (halfUp.app [v 2 * v 12, v 10]) <|
      .letE "share" (v 13 * (qbiRate / qbiProperty)) <|
      .letE "limit" (.max (v 14 * (qbiWage50 / qbiProperty)) (v 14 * (qbiWage25 / qbiProperty) + v 15)) <|
      .letE "component" (halfUp.app [.max 0 (v 16 * v 10 - v 11 * .max 0 (v 16 - v 17)), .max 1 (v 10 * (rateScale / qbiProperty))]) <|
      .letE "deduction" (.min (v 18 + atRate (.max 0 (v 8)) qbiRate) (atRate (.max 0 (v 3 - v 4)) qbiRate)) <|
      .letE "leastIncome" (.ifEq (v 9) 1 qbiMinFrom27 qbiMinFrom) <|
      .letE "least" (.ifEq (v 9) 1 qbiMin27 qbiMin) <|
      .ifEq (v 7) 1 (.ifLe (v 20) (v 13) (.max (v 19) (v 21)) (v 19)) (v 19) }

/-! ## S corporations that used to be C corporations -/

def builtInRecognized : Rule :=
  { fn := "BuiltInGainTaxed", title := "Built-in gain taxed this year", jur := "federal", cat := "income", records := ["fed-s-corp-built-in-gains"], cite := "IRC 1374(c)(2), (d)(2)(A)"
    doc := "the net recognized built-in gain of an S corporation for one year within five years of its conversion: the least of the net gain recognized, the taxable income, and the part of the gain built in at conversion that has not been taxed yet."
    inputs := [amt "builtInAtStart" "Net unrealized built-in gain on the first day as an S corporation, with income earned and costs owed on that day but not yet taxed or deducted", amt "taxedBefore" "Net recognized built-in gain of earlier years in the recognition period",
      signed "recognized" "Recognized built-in gains less recognized built-in losses of the year, plus any amount carried from last year. Include income earned before the change to an S corporation and received this year, and deduct costs from before it that are deducted this year", signed "taxableIncome" "Taxable income figured as if it were a C corporation, without loss carryforwards"]
    body := .max 0 (.min (.min (v 2) (v 3)) (.max 0 (v 0 - v 1))) }
def builtInCarry : Rule :=
  { fn := "BuiltInGainCarriedForward", title := "Built-in gain carried to next year", jur := "federal", cat := "income", records := ["fed-s-corp-built-in-gains"], cite := "IRC 1374(d)(2)(B); 26 CFR 1.1374-2(c)"
    doc := "built-in gain that escapes tax this year only because taxable income is too low, and is treated as recognized next year. Nothing is carried when the gain built in at conversion is used up before that."
    inputs := builtInRecognized.inputs
    body := .ifLe (.max 0 (v 3)) (.max 0 (v 0 - v 1)) (.max 0 (v 2 - .max 0 (v 3))) 0 }
def builtInTax : Rule :=
  { fn := "BuiltInGainsTax", title := "Built-in gains tax of an S corporation", jur := "federal", cat := "income", records := ["fed-s-corp-built-in-gains"], cite := "IRC 1374(a), (b), 11(b)"
    doc := "the 21% tax on an S corporation's taxed built-in gain, after losses and business credits carried forward from its years as a C corporation."
    inputs := builtInRecognized.inputs ++ [amt "lossCarryforward" "Net operating losses from C corporation years", amt "creditCarryforward" "Business credits from C corporation years that may be used this year"]
    body := .max 0 (corporate.app [.max 0 (builtInRecognized.app [v 0, v 1, v 2, v 3] - v 4)] - v 5) }

def passiveShare : Param := ⟨"passiveIncomeShare", 25000, "rate", "25 percent", "IRC 1375(b)(1)(A)(i)", usc "1375", "the passive investment income for the taxable year exceeds 25 percent of the gross receipts for the taxable year"⟩
def excessPassive : Rule :=
  { fn := "ExcessNetPassiveIncome", title := "Excess net passive income of an S corporation", jur := "federal", cat := "income", records := ["fed-s-corp-excess-passive-income"], cite := "IRC 1375(b)"
    doc := "the part of net passive income that is taxed: the share of passive income above 25% of gross receipts, applied to net passive income, and at most taxable income. Passive income that is recognized built-in gain is left out, because the built-in gains tax covers it."
    inputs := [amt "grossReceipts" "Gross receipts of the year, with all passive income", amt "passiveIncome" "Passive investment income of the year: rents, royalties, dividends, interest and annuities" 1000000000,
      amt "netPassiveIncome" "Passive investment income, without the part entered below as built-in gain, less the deductions directly connected with the rest" 1000000000,
      signed "taxableIncome" "Taxable income figured as if it were a C corporation, without loss carryforwards",
      amt "builtInPart" "Part of the passive income that counts as recognized built-in gain, such as rent or interest earned before the company became an S corporation and paid this year (Form 1120-S, Schedule D, Part III). Usually 0; above 0 only within five years of the change from a C corporation" 1000000000]
    body :=
      .letE "counted" (.max 0 (v 1 - v 4)) <|
      .letE "scaledIncome" (v 5 * (rateScale / passiveShare)) <|
      .min (.max 0 (v 3)) (halfUp.app [v 2 * .max 0 (v 6 - v 0), .max 1 (v 6)]) }
def passiveTax : Rule :=
  { fn := "ExcessPassiveIncomeTax", title := "Tax on excess passive income of an S corporation", jur := "federal", cat := "income", records := ["fed-s-corp-excess-passive-income"], cite := "IRC 1375(a), 11(b)"
    doc := "the 21% tax on excess net passive income of an S corporation that still has earnings from its years as a C corporation. Zero without such earnings."
    inputs := excessPassive.inputs ++ [bizYesNo "hasOldEarnings" "Does it have accumulated earnings and profits from C corporation years at year end?"]
    body := .ifEq (v 5) 1 (corporate.app [excessPassive.app [v 0, v 1, v 2, v 3, v 4]]) 0 }

/-! ## Minimum taxes of very large corporations -/

def huge (name doc : String) : Input := amt name doc hugeAmt
def hugeSigned (name doc : String) : Input := ⟨name, "cents", -hugeAmt, hugeAmt, doc⟩
def camtRate : Param := ⟨"corporateAmtRate", 15000, "rate", "15 percent", "IRC 55(b)(2)(A)(i)", usc "55", "15 percent of the adjusted financial statement income for the taxable year"⟩
def camtFrom : Param := ⟨"corporateAmtFrom", 100000000000, "cents", "$1,000,000,000", "IRC 59(k)(1)(B)(i)", usc "59", "for the 3-taxable-year period ending with such taxable year exceeds $1,000,000,000"⟩
def camtForeign : Param := ⟨"corporateAmtForeignParentFrom", 10000000000, "cents", "$100,000,000", "IRC 59(k)(1)(B)(ii)(II)", usc "59", "for the 3-taxable-year-period ending with such taxable year is $100,000,000 or more"⟩
def camtTest : Rule :=
  { fn := "MeetsCorporateAmtIncomeTest", title := "Corporate minimum tax: income test", jur := "federal", cat := "income", unit := "flag", records := ["fed-corporate-amt"], cite := "IRC 59(k)(1)(A), (B)"
    doc := "whether a corporation meets the $1 billion income test for one test year (1 = yes). A corporation that has met the test for any year ending after 2021 owes the tax in every later year, unless the IRS agrees to release it."
    inputs := [hugeSigned "groupIncome3Years" "Adjusted financial statement income of the whole group, three years ending with the test year added together", bizYesNo "foreignParent" "Is it part of a group with a foreign parent?",
      hugeSigned "ownIncome3Years" "Only for a foreign parent: the corporation's own income for the same three years"]
    body := .ifLe (v 0) (camtFrom * 3) 0 (.ifEq (v 1) 1 (.ifLe (camtForeign * 3) (v 2) 1 0) 1) }
def camt : Rule :=
  { fn := "CorporateAlternativeMinimumTax", title := "Corporate alternative minimum tax", jur := "federal", cat := "income", records := ["fed-corporate-amt"], cite := "IRC 55(a), (b)(2)"
    doc := "the 15% minimum tax on adjusted financial statement income of an applicable corporation, less its regular tax and its base erosion tax."
    inputs := [hugeSigned "statementIncome" "Adjusted financial statement income of the year (IRC 56A)", huge "foreignCredit" "Corporate AMT foreign tax credit", huge "regularTax" "Regular tax after the foreign tax credit", huge "baseErosionTax" "Base erosion and anti-abuse tax of the year"]
    body := .max 0 (atRate (.max 0 (v 0)) camtRate - v 1 - v 2 - v 3) }

def beatRate : Param := ⟨"baseErosionRate", 10500, "rate", "10.5 percent", "IRC 59A(b)(1)(A)", usc "59A", "an amount equal to 10.5 percent (5 percent in the case of taxable years beginning in calendar year 2018) of the modified taxable income"⟩
def beatBank : Param := ⟨"baseErosionBankIncrease", 1000, "rate", "one percentage point", "IRC 59A(b)(2)(A)", usc "59A", "the percentages otherwise in effect under paragraph (1)(A) shall be increased by one percentage point"⟩
def beatCredits : Param := ⟨"baseErosionCreditShare", 80000, "rate", "80 percent", "IRC 59A(b)(1)(B)(ii)(II)", usc "59A", "the portion of the applicable section 38 credits not in excess of 80 percent of the lesser of"⟩
def beatReceipts : Param := ⟨"baseErosionReceiptsFrom", 50000000000, "cents", "$500,000,000", "IRC 59A(e)(1)(B)", usc "59A", "for the 3-taxable-year period ending with the preceding taxable year are at least $500,000,000"⟩
def beatShare : Param := ⟨"baseErosionShareFrom", 3000, "rate", "3 percent", "IRC 59A(e)(1)(C)", usc "59A", "is 3 percent (2 percent in the case of a taxpayer described in subsection (b)(2)(B)) or higher"⟩
def beatShareBank : Param := ⟨"baseErosionShareFromBank", 2000, "rate", "2 percent", "IRC 59A(e)(1)(C)", usc "59A", "is 3 percent (2 percent in the case of a taxpayer described in subsection (b)(2)(B)) or higher"⟩
def beatTest : Rule :=
  { fn := "OwesBaseErosionTax", title := "Base erosion tax: size and share tests", jur := "federal", cat := "income", unit := "flag", records := ["fed-beat"], cite := "IRC 59A(e)(1), (c)(4)"
    doc := "whether a corporation (not an S corporation, mutual fund or REIT) must compute the base erosion tax: average receipts of at least $500 million and deductible payments to foreign affiliates of at least 3% of deductions, 2% for groups with a bank or securities dealer (1 = yes)."
    inputs := [huge "receipts3Years" "Gross receipts of the group for the three years before this one, added together", amt "erosionBenefits" "Deductions for payments to related foreign persons (base erosion tax benefits)", amt "deductions" "All deductions counted in the base erosion percentage",
      bizYesNo "bankOrDealer" "Does the group include a bank or a registered securities dealer?"]
    body := .letE "share" (.ifEq (v 3) 1 beatShareBank beatShare) <|
      .ifLe (beatReceipts * 3) (v 0) (.ifLe (.max 1 (v 2 * v 4)) (v 1 * rateScale) 1 0) 0 }
def beat : Rule :=
  { fn := "BaseErosionTax", title := "Base erosion and anti-abuse tax", jur := "federal", cat := "income", records := ["fed-beat"], cite := "IRC 59A(b)"
    doc := "the base erosion tax: 10.5% (11.5% for groups with a bank or dealer) of modified taxable income, less the regular tax reduced by most credits. The research credit, and most of the housing and energy credits, do not reduce the regular tax here."
    inputs := [hugeSigned "modifiedIncome" "Taxable income with payments to related foreign persons added back", huge "regularTax" "Regular tax before credits", huge "credits" "All credits allowed against the regular tax", huge "researchCredit" "The part of those credits that is the research credit",
      huge "otherCredits" "The part of those credits that is low-income housing, renewable electricity or energy investment credit", bizYesNo "bankOrDealer" "Does the group include a bank or a registered securities dealer?"]
    body :=
      .letE "rate" (.ifEq (v 5) 1 (beatRate + beatBank) beatRate) <|
      .letE "floor" (atRate (.max 0 (v 0)) (v 6)) <|
      .letE "before" (.max 0 (v 7 - .max 0 (v 1 - .max 0 (v 2 - v 3)))) <|
      .letE "spared" (atRate (.min (v 4) (v 8)) beatCredits) <|
      .max 0 (v 7 - .max 0 (v 1 - .max 0 (v 2 - (v 3 + v 9)))) }

/-! ## Deductions and losses -/

def bonusRate : Param := ⟨"bonusDepreciationRate", 100000, "rate", "100 percent", "IRC 168(k)(1)(A)", usc "168", "shall include an allowance equal to 100 percent of the adjusted basis of the qualified property"⟩
def bonus : Rule :=
  { fn := "BonusDepreciation", title := "Bonus depreciation", jur := "federal", cat := "income", records := ["fed-bonus-depreciation"], cite := "IRC 168(k)(1), (2), (7)"
    doc := "the first-year deduction for equipment and similar property placed in service in the year and acquired after January 19, 2025: 100% of its adjusted basis, which is the cost less any part already deducted under section 179. Property counts as acquired no later than the day of a written binding contract to buy it."
    conditions :=
      [ircIf "The property was placed in service in this tax year" "168" "168(k)(1)(A)" "the depreciation deduction provided by section 167(a) for the taxable year in which such property is placed in service shall include an allowance",
       ⟨"The property was acquired after January 19, 2025, with no written binding contract to buy it on or before that day", "Pub. L. 119-21, sec. 70301(c)(1), (4), note to IRC 168", usc "168", "property shall not be treated as acquired after the date on which a written binding contract is entered into for such acquisition."⟩,
       ircIf "The property is qualified property, for example with a recovery period of 20 years or less, and is not excluded by its use" "168" "168(k)(2)(A), (D), (9)" "(I) to which this section applies which has a recovery period of 20 years or less,",
       ircIf "The property is new, or it is used property that the business never used before and bought from an unrelated seller" "168" "168(k)(2)(A)(ii), (E)(i)" "(ii) the original use of which begins with the taxpayer or the acquisition of which by the taxpayer meets the requirements of clause (i) of subparagraph (E).",
       ircIf "The business did not elect out of bonus depreciation for this class of property" "168" "168(k)(7)" "paragraphs (1) and (2)(F) shall not apply to any qualified property in such class placed in service during such taxable year."]
    inputs := [amt "cost" "Basis of the property placed in service this year, before any section 179 deduction (usually its cost)", amt "section179" "Part of that basis deducted under section 179"]
    body := atRate (.max 0 (v 0 - v 1)) bonusRate }
def ebl (name : String) (val : Int) (shown : String) : Param := ⟨name, val, "cents", shown, "Rev. Proc. 2025-32, sec. 4.31; IRC 461(l)(3)(A)(ii)(II)", rp2532, "the amount under § 461(l)(3)(A)(ii)(II) is $256,000 ($512,000 for joint returns)."⟩
def eblOther := ebl "excessLossFrom" 25600000 "$256,000"
def eblJoint := ebl "excessLossFromJoint" 51200000 "$512,000"
def excessLoss : Rule :=
  { fn := "ExcessBusinessLoss", title := "Business loss not allowed this year", jur := "federal", cat := "income", records := ["fed-excess-business-loss"], cite := "IRC 461(l)(1), (3); Rev. Proc. 2025-32, sec. 4.31"
    doc := "the part of an individual's business loss that may not be used against other income this year: losses above $256,000, or $512,000 on a joint return. It becomes a net operating loss for later years."
    inputs := [amt "deductions" "Deductions of all businesses of the taxpayer", amt "income" "Gross income and gains of all those businesses", bizYesNo "joint" "Is it a joint return?"]
    body := .letE "allowed" (.ifEq (v 2) 1 eblJoint eblOther) <| .max 0 (v 0 - (v 1 + v 3)) }
def ubitFree : Param := ⟨"unrelatedIncomeDeduction", 100000, "cents", "$1,000", "IRC 512(b)(12)", usc "512", "there shall be allowed a specific deduction of $1,000."⟩
def ubit : Rule :=
  { fn := "UnrelatedBusinessIncomeTax", title := "Unrelated business income tax of a nonprofit", jur := "federal", cat := "income", records := ["fed-unrelated-business-income-tax"], cite := "IRC 511(a)(1), 512(a)(6), 512(b)(12), 11(b)"
    doc := "the 21% tax on a nonprofit corporation's income from up to three businesses unrelated to its purpose, after one $1,000 deduction. A loss in one business does not reduce the income of another."
    inputs := [signed "income1" "Taxable income or loss of the first unrelated business", signed "income2" "Second unrelated business, or zero", signed "income3" "Third unrelated business, or zero"]
    body := corporate.app [.max 0 (v 0) + .max 0 (v 1) + .max 0 (v 2) - ubitFree] }

/-! ## Employer credit, fee and payroll rules -/

def tipWageFood : Param := ⟨"tipCreditFoodMinimumWage", 515, "cents", "$5.15", "IRC 45B(b)(1)(B); 29 USC 206(a)(1) as in effect on January 1, 2007", "federal/usc/sections29/s206.txt", "not less than $5.15 an hour beginning September 1, 1997"⟩
def tipWageBeauty : Param := ⟨"tipCreditBeautyMinimumWage", 725, "cents", "$7.25", "IRC 45B(b)(1)(B); 29 USC 206(a)(1)(C)", "federal/usc/sections29/s206.txt", "(C) $7.25 an hour, beginning 24 months after that 60th day;"⟩
def tipCredit : Rule :=
  { fn := "TipCredit", title := "Credit for employer taxes on tips", jur := "federal", cat := "income", records := ["fed-credit-tip-45b"], cite := "IRC 45B(a), (b); 3111; Form 8846"
    doc := "the income tax credit for one employee and one month: the employer's Social Security tax (6.2%) and Medicare tax (1.45%) on tips above what was needed to bring pay up to the federal minimum wage ($5.15 an hour for food and drink, $7.25 for hair, nail, skin and body care). Tips over the yearly Social Security wage base earn only the 1.45%."
    conditions :=
      [ircIf "Customers customarily tip the employees who provide this service" "45B" "45B(b)(2)" "if the tipping of employees delivering or serving food or beverages by customers is customary.",
       ircIf "The employer does not also deduct the tax for which it claims the credit" "45B" "45B(c)" "No deduction shall be allowed under this chapter for any amount taken into account in determining the credit under this section.",
       ircIf "The employer has not elected to go without this credit for the year" "45B" "45B(d)" "This section shall not apply to a taxpayer for any taxable year if such taxpayer elects to have this section not apply for such taxable year."]
    inputs := [amt "tips" "Tips of the month on which the employer paid Medicare tax, whether or not the employee reported them" 10000000000, amt "wages" "Wages paid for the month, without tips" 10000000000, ⟨"hours", "hundredths", 0, 74400, "Hours worked in the month, in hundredths of an hour"⟩,
      choice "service" "Kind of business" ["Food or drink", "Hair nail skin or body care"],
      amt "tipsUnderWageBase" "Part of these tips on which the employer also paid Social Security tax (all of them until the employee passes the yearly wage base)" 10000000000]
    body :=
      .letE "minimumWage" (.ifEq (v 3) 0 tipWageFood tipWageBeauty) <|
      .letE "creditable" (.max 0 (v 0 * 100 - .max 0 (v 5 * v 2 - v 1 * 100))) <|
      halfUp.app [v 6 * medRateEmployer + .min (v 6) (v 4 * 100) * ssRateEmployer, rateScale * 100] }

def pcori (name : String) (val : Int) (shown file quote : String) : Param := ⟨name, val, "ucents", shown, "Notice 2025-61 and its 2026 successor; IRC 4375, 4376", file, quote⟩
def pcoriFee : Rated :=
  { fn := "HealthPlanResearchFee", title := "Health plan research (PCORI) fee", jur := "federal", cat := "fee", records := ["fed-pcori-fee"], cite := "IRC 4375, 4376; Notice 2025-61; notice in IRB 2026-48"
    doc := "the yearly fee an employer with a self-insured health plan (or an insurer) pays for each covered life, employees and dependents together. The rate depends on the date the plan year ends."
    input := ⟨"averageLives", "hundredths", 0, 1000000000, "Average number of covered lives in the plan year, in hundredths"⟩
    kind := ("planYearEnd", "When the plan year ends")
    first := { label := "Oct 2024 to Sep 2025", first := pcori "planFee2025" 3470000 "$3.47" "federal/pubs/irb-2025-45.txt" "ending on or after October 1, 2024, and before October 1, 2025, is $3.47." }
    rest := [{ label := "Oct 2025 to Sep 2026", first := pcori "planFee2026" 3840000 "$3.84" "federal/pubs/irb-2025-45.txt" "that end on or after October 1, 2025, and before October 1, 2026, is $3.84." },
      { label := "Oct 2026 to Sep 2027", first := pcori "planFee2027" 4050000 "$4.05" "federal/pubs/irb-2026-48.txt" "that end on or after October 1, 2026, and before October 1, 2027, is $4.05." }]
    per := ucentsPerCentHundredths }

def misIncome : Param := ⟨"misclassifiedIncomeTaxRate", 1500, "rate", "1.5 percent", "IRC 3509(a)(1)", usc "3509", "as if the amount required to be deducted and withheld were equal to 1.5 percent of the wages"⟩
def misShare : Param := ⟨"misclassifiedEmployeeShare", 20000, "rate", "20 percent", "IRC 3509(a)(2)", usc "3509", "as if the taxes imposed under such subchapter were 20 percent of the amount imposed under such subchapter"⟩
def misIncomeHigh : Param := ⟨"misclassifiedIncomeTaxRateNo1099", 3000, "rate", "3 percent", "IRC 3509(b)(1)(A)", usc "3509", "by substituting “3 percent” for “1.5 percent” in paragraph (1)"⟩
def misShareHigh : Param := ⟨"misclassifiedEmployeeShareNo1099", 40000, "rate", "40 percent", "IRC 3509(b)(1)(B)", usc "3509", "by substituting “40 percent” for “20 percent” in paragraph (2)."⟩
def misclassified : Rule :=
  { fn := "MisclassifiedWorkerTax", title := "Payroll tax on a misclassified worker", jur := "federal", cat := "payroll", records := ["fed-worker-misclassification-3509"], cite := "IRC 3509(a), (b), 3111; IRS Pub. 15 (2026), sec. 2"
    doc := "what an employer owes for one worker and one year after treating an employee as a contractor by mistake: a reduced share of the income tax and employee taxes that were not withheld, plus the full employer share. The share doubles if required Forms 1099 were not filed and there was no reasonable cause."
    inputs := [amt "wages" "Pay of the worker for the year" 10000000000, bizYesNo "filed1099" "Were the required Forms 1099 filed?",
      bizYesNo "excused" "If not: was there a reasonable cause for that, and no willful neglect?"]
    body :=
      .letE "low" (.ifEq (v 1) 1 1 (v 2)) <|
      .letE "incomeRate" (.ifEq (v 3) 1 misIncome misIncomeHigh) <|
      .letE "share" (.ifEq (v 3) 1 misShare misShareHigh) <|
      .letE "socialRate" (ssRateEmployer + ssRateEmployee * v 5 / rateScale) <|
      .letE "medicareRate" (medRateEmployer + medRateEmployee * v 5 / rateScale) <|
      halfUp.app [v 0 * (v 4 + v 7) + .min (v 0) ssWageBase * v 6 + .max 0 (v 0 - addMedWithholdFrom) * (addMedRate * v 5 / rateScale), rateScale] }

def nra1 (name label : String) (val : Int) (shown quote : String) : Item := { label := label, first := ⟨name, val, "cents", shown, "IRS Pub. 15-T (2026), Withholding Adjustment for Nonresident Alien Employees, Table 1", p15t, quote⟩ }
def nra2 (name label : String) (val : Int) (shown quote : String) : Item := { label := label, first := ⟨name, val, "cents", shown, "IRS Pub. 15-T (2026), Withholding Adjustment for Nonresident Alien Employees, Table 2", p15t, quote⟩ }
def dots (n : Nat) : String := String.join (List.replicate n " .")
def nraOldFirst : Item := nra1 "alienAddOldWeekly" "Weekly" 22690 "$226.90" ("Weekly" ++ dots 28 ++ " $226.90")
def nraOldRest : List Item :=
  [ nra1 "alienAddOldBiweekly" "Every two weeks" 45380 "453.80" ("Biweekly" ++ dots 27 ++ " 453.80"), nra1 "alienAddOldSemimonthly" "Twice a month" 49170 "491.70" ("Semimonthly" ++ dots 24 ++ " 491.70"),
    nra1 "alienAddOldMonthly" "Monthly" 98330 "983.30" ("Monthly" ++ dots 27 ++ " 983.30"), nra1 "alienAddOldQuarterly" "Quarterly" 295000 "2,950.00" ("Quarterly" ++ dots 26 ++ " 2,950.00"),
    nra1 "alienAddOldSemiannually" "Twice a year" 590000 "5,900.00" ("Semiannually" ++ dots 24 ++ " 5,900.00"), nra1 "alienAddOldAnnually" "Yearly" 1180000 "11,800.00" ("Annually" ++ dots 27 ++ " 11,800.00"),
    nra1 "alienAddOldDaily" "Daily or irregular" 4540 "45.40" ("period)" ++ dots 28 ++ " 45.40") ]
def nraNewFirst : Item := nra2 "alienAddNewWeekly" "Weekly" 30960 "$309.60" ("Weekly" ++ dots 28 ++ " $309.60")
def nraNewRest : List Item :=
  [ nra2 "alienAddNewBiweekly" "Every two weeks" 61920 "619.20" ("Biweekly" ++ dots 27 ++ " 619.20"), nra2 "alienAddNewSemimonthly" "Twice a month" 67080 "670.80" ("Semimonthly" ++ dots 24 ++ " 670.80"),
    nra2 "alienAddNewMonthly" "Monthly" 134170 "1,341.70" ("Monthly" ++ dots 27 ++ " 1,341.70"), nra2 "alienAddNewQuarterly" "Quarterly" 402500 "4,025.00" ("Quarterly" ++ dots 26 ++ " 4,025.00"),
    nra2 "alienAddNewSemiannually" "Twice a year" 805000 "8,050.00" ("Semiannually" ++ dots 24 ++ " 8,050.00"), nra2 "alienAddNewAnnually" "Yearly" 1610000 "16,100.00" ("Annually" ++ dots 27 ++ " 16,100.00"),
    nra2 "alienAddNewDaily" "Daily or irregular" 6190 "61.90" ("period)" ++ dots 28 ++ " 61.90") ]
def alienAddOn : Rule :=
  { fn := "NonresidentAlienAddOn", title := "Amount added to a nonresident alien's wages for withholding", jur := "federal", cat := "withholding", records := ["fed-withholding-nonresident-alien-addon"], cite := "IRS Pub. 15-T (2026), Withholding Adjustment for Nonresident Alien Employees, Tables 1 and 2"
    doc := "the amount added to one paycheck of a nonresident alien employee before figuring federal income tax withholding, because such employees have no standard deduction. It is not pay: it is not taxed, and does not count for Social Security, Medicare, FUTA or Form W-2. Students and apprentices from India are exempt from it."
    inputs := [choice "payPeriod" "How often the employee is paid" ((nraNewFirst :: nraNewRest).map (·.label)), choice "formW4" "Which Form W-4 the employee has on file" ["2019 or earlier", "2020 or later"],
      ⟨"days", "count", 1, 366, "Only for daily or irregular pay: days in the payroll period"⟩]
    body :=
      .letE "days2" (.ifEq (v 0) 7 (v 2) 1) <|
      .letE "each" (.ifEq (v 1) 0 (pickE (v 0) 0 nraOldFirst nraOldRest) (pickE (v 0) 0 nraNewFirst nraNewRest)) <|
      v 4 * v 3 }

def gambRate : Param := ⟨"gamblingWithholdingRate", 24000, "rate", "24%", "IRC 3402(q)(1), 1(j)(2)(F); IRS Pub. 505 (2026)", p505, "Income tax is withheld at a flat 24% rate from certain kinds of gambling winnings."⟩
def gambFrom : Param := ⟨"gamblingWithholdingFrom", 500000, "cents", "$5,000", "IRC 3402(q)(3)", usc "3402", "proceeds of more than $5,000 from a wagering transaction"⟩
def gambTimes : Param := ⟨"gamblingWithholdingOdds", 300, "count", "300", "IRC 3402(q)(3)(A)", usc "3402", "if the amount of such proceeds is at least 300 times as large as the amount wagered."⟩
def gambling : Rule :=
  { fn := "GamblingWinningsWithheld", title := "Regular income tax withheld from gambling winnings", jur := "federal", cat := "withholding", records := ["fed-gambling-winnings-withholding"], cite := "IRC 3402(q); IRC 1(j)(2)(F); 26 CFR 31.3402(q)-1"
    doc := "the 24% income tax withheld from winnings of more than $5,000 after subtracting the bet. Bets other than lotteries, sweepstakes and pools count only when the winnings are at least 300 times the bet. Identical bets, placed with the same payer on the same event, count as one: add their winnings and add the bets. A prize that is not money counts at its fair market value, and winnings paid in installments count with all payments together. Backup withholding is a different rule."
    conditions :=
      [ircIf "The winnings are not from a slot machine, keno or bingo" "3402" "3402(q)(5)" "The tax imposed under paragraph (1) shall not apply to winnings from a slot machine, keno, and bingo.",
       ircIf "The winner is not a foreign person whose winnings bear the 30% withholding tax" "3402" "3402(q)(2)" "the tax imposed under paragraph (1) shall not apply to any such payment subject to tax under section 1441(a) (relating to withholding on nonresident aliens) or tax under section 1442(a) (relating to withholding on foreign corporations)."]
    inputs := [amt "winnings" "Amount paid to the winner on all identical bets together, prizes at fair market value", amt "bet" "Amount of all these identical bets together" 10000000000,
      choice "kind" "Kind of bet" ["Lottery or sweepstakes or wagering pool", "Other bet including horse and dog races and jai alai"]]
    body :=
      .letE "proceeds" (.max 0 (v 0 - v 1)) <|
      .letE "odds" (.ifEq (v 2) 0 0 gambTimes) <|
      .ifLe (v 3) gambFrom 0 (.ifLe (v 1 * v 4) (v 3) (atRate (v 3) gambRate) 0) }

def futaLate : Param := ⟨"futaLatePaymentShare", 90000, "rate", "90 percent", "IRC 3302(a)(3)", usc "3302", "shall not exceed 90 percent of the amount which would have been allowable as credit on account of such contributions"⟩
def futaInputs : List Input :=
  [ amt "futaWages" "Taxable FUTA wages of the year (Form 940, line 7)", amt "stateWages" "Taxable state unemployment wages of the year", ⟨"experienceRate", "rate", 0, 100000, "State unemployment tax rate of the employer, per 100,000 (2.7% is 2700)"⟩,
    amt "paidOnTime" "State unemployment tax paid by the due date of Form 940", amt "paidLate" "State unemployment tax paid after that date" ]
def futaAdjust : Rule :=
  { fn := "FutaCreditAdjustment", title := "FUTA adjustment for late or missing state tax (Form 940, line 10)", jur := "federal", cat := "payroll", records := ["fed-futa"], cite := "IRC 3302(a), (b), (c)(1); Instructions for Form 940 (2026), Worksheet for line 10"
    doc := "the part of the 5.4% state credit an employer in one state loses because some wages were exempt from state tax or some state tax was paid late or not at all. Computed exactly and rounded once, as the worksheet asks."
    inputs := futaInputs
    body :=
      .letE "maximum" (v 0 * futaCreditRate) <|
      .letE "timely" (v 3 * rateScale + v 1 * .max 0 (futaCreditRate - v 2)) <|
      .letE "remaining" (.max 0 (v 5 - v 6)) <|
      .letE "late" (.min (v 7) (v 4 * rateScale)) <|
      halfUp.app [.max 0 (v 7 * 10 - v 8 * (futaLate * 10 / rateScale)), rateScale * 10] }
def futaYear : Rule :=
  { fn := "FutaTaxForYear", title := "Federal unemployment tax for the year (Form 940)", jur := "federal", cat := "payroll", records := ["fed-futa"], cite := "IRC 3301, 3302; Form 940 (2026), lines 8 to 12"
    doc := "the employer's federal unemployment tax for the year in one state without a credit reduction: 0.6% of taxable wages, plus 5.4% if all wages were exempt from state unemployment tax, or plus the line 10 adjustment if only some were exempt or some state tax was paid late."
    inputs := futaInputs ++ [choice "stateTax" "State unemployment tax situation" ["All paid on time", "All wages exempt from state tax", "Some wages exempt or some tax late"]]
    body :=
      .letE "adjustment" (.ifEq (v 5) 0 0 (.ifEq (v 5) 1 (atRate (v 0) futaCreditRate) (futaAdjust.app [v 0, v 1, v 2, v 3, v 4]))) <|
      atRate (v 0) (futaRate - futaCreditRate) + v 6 }

def farmWorker : Param := ⟨"farmWorkerTest", 15000, "cents", "$150", "IRC 3121(a)(8)(B)(i)", usc "3121", "the cash remuneration paid in such year by the employer to the employee for such labor is $150 or more"⟩
def farmGroup : Param := ⟨"farmGroupTest", 250000, "cents", "$2,500", "IRC 3121(a)(8)(B)(ii)", usc "3121", "the employer’s expenditures for agricultural labor in such year equal or exceed $2,500"⟩
def farmTest : Rule :=
  { fn := "FarmWagesTaxable", title := "Are a farm worker's wages subject to Social Security and Medicare?", jur := "federal", cat := "payroll", unit := "flag", records := ["fed-farm-employment"], cite := "IRC 3121(a)(8)(B), (b)(3)(A)"
    doc := "whether cash wages of a farm worker count for Social Security and Medicare tax this year (1 = yes): the worker got $150 or more, or the farm spent $2,500 or more on farm labor. A child under 18 on the farm of its parents is never covered."
    inputs := [amt "workerCash" "Cash wages paid to this worker for farm work this year", amt "farmTotal" "All amounts the employer spent on farm labor this year", bizYesNo "handHarvest" "Is this a piece-rate hand-harvest worker who commutes daily and did farm work for less than 13 weeks last year?",
      bizYesNo "ownChild" "Is this worker under 18 and the child of the farm's only owner, or of every partner?"]
    body := .ifEq (v 3) 1 0 (.ifLe farmWorker (v 0) 1 (.ifEq (v 2) 1 0 (.ifLe farmGroup (v 1) 1 0))) }

/-! ## When payroll taxes must be deposited -/

def p15 : String := "federal/pubs/p15-2026.raw.txt"
def lookback : Param := ⟨"depositLookbackLimit", 5000000, "cents", "$50,000", "26 CFR 31.6302-1(b)(2); IRS Pub. 15 (2026), sec. 11", p15, "if you reported more than $50,000, you’re a semiweekly schedule depositor."⟩
def nextDayFrom : Param := ⟨"depositNextDayFrom", 10000000, "cents", "$100,000", "26 CFR 31.6302-1(c)(3); IRS Pub. 15 (2026), sec. 11", p15, "If you accumulate $100,000 or more in taxes on any day during a monthly or semiweekly deposit period"⟩
def smallQuarter : Param := ⟨"depositSmallQuarter", 250000, "cents", "$2,500", "26 CFR 31.6302-1(f)(4); IRS Pub. 15 (2026), sec. 11", p15, "either the current quarter or the prior quarter is less than $2,500, and you didn’t incur a $100,000 next-day deposit obligation during the current quarter"⟩
def shortRate : Param := ⟨"depositShortfallRate", 2000, "rate", "2 percent", "26 CFR 31.6302-1(f)(1)(i)", "federal/cfr/t26/part31.txt", "The amount of any shortfall does not exceed the greater of $100 or 2 percent of the amount of employment taxes required to be deposited"⟩
def shortLeast : Param := ⟨"depositShortfallLeast", 10000, "cents", "$100", "26 CFR 31.6302-1(f)(1)(i)", "federal/cfr/t26/part31.txt", "The amount of any shortfall does not exceed the greater of $100 or 2 percent of the amount of employment taxes required to be deposited"⟩
def semiweekly : Rule :=
  { fn := "IsSemiweeklyDepositor", title := "Must payroll taxes be deposited semiweekly?", jur := "federal", cat := "payroll", unit := "flag", records := ["fed-employment-tax-deposits"], cite := "26 CFR 31.6302-1(b)(2), (3); IRS Pub. 15 (2026), sec. 11"
    doc := "whether an employer deposits payroll taxes semiweekly (1) or monthly (0): semiweekly when more than $50,000 was reported for the lookback period, or once $100,000 has built up on any day this year or last year. New employers have a lookback amount of zero."
    inputs := [amt "lookbackTax" "Form 941 taxes reported for the lookback period (for 2026: July 1, 2024 to June 30, 2025); 0 for quarters before the business had employees", amt "largestDay" "Largest amount of tax built up within one deposit period on any earlier day of this year or last year"]
    body := .ifLe nextDayFrom (v 1) 1 (.ifLe (v 0) lookback 0 1) }
def nextDay : Rule :=
  { fn := "IsNextDayDepositDue", title := "Is a next-day payroll tax deposit due?", jur := "federal", cat := "payroll", unit := "flag", records := ["fed-employment-tax-deposits"], cite := "26 CFR 31.6302-1(c)(3); IRS Pub. 15 (2026), sec. 11"
    doc := "whether payroll taxes must be deposited by the next business day (1 = yes) because $100,000 or more has built up since the current deposit period began, or since the last day on which $100,000 was reached."
    inputs := [amt "accumulated" "Tax built up since the current monthly or semiweekly deposit period began, counted anew from the day after a day on which it reached $100,000"], body := .ifLe nextDayFrom (v 0) 1 0 }
def withReturn : Rule :=
  { fn := "MayPayWithForm941", title := "May payroll tax be paid with the quarterly return?", jur := "federal", cat := "payroll", unit := "flag", records := ["fed-employment-tax-deposits"], cite := "26 CFR 31.6302-1(f)(4)(i), (ii); IRS Pub. 15 (2026), sec. 11"
    doc := "whether the tax of a quarter may be paid with a timely Form 941 instead of being deposited (1 = yes): the tax of this quarter or of the quarter before is under $2,500 and no next-day deposit was due this quarter."
    inputs := [amt "thisQuarter" "Total tax for this quarter (Form 941, line 12)", amt "lastQuarter" "Total tax for the quarter before", bizYesNo "nextDayThisQuarter" "Did $100,000 or more build up on any day this quarter?"]
    body := .ifEq (v 2) 1 0 (.ifLe smallQuarter (.min (v 0) (v 1)) 0 1) }
def shortfall : AtLeast :=
  { fn := "DepositShortfallAllowed", title := "Largest deposit shortfall without a penalty", jur := "federal", cat := "payroll", records := ["fed-employment-tax-deposits"], cite := "26 CFR 31.6302-1(f)(1)"
    doc := "how much a payroll tax deposit may fall short without a penalty: $100 or 2% of the deposit due, whichever is more, if the rest is paid by the make-up date."
    input := amt "depositDue" "Payroll tax that had to be deposited", rate := shortRate, least := shortLeast }

/-! ## Payments to foreign persons -/

def fdapRate : Param := ⟨"foreignPersonRate", 30000, "rate", "30 percent", "IRC 1441(a), 1442(a)", usc "1441", "deduct and withhold from such items a tax equal to 30 percent thereof"⟩
def fdapCharity : Param := ⟨"foreignFoundationRate", 4000, "rate", "4 percent", "IRC 1443(b)", usc "1443", "the deduction and withholding shall be at the rate of 4 percent"⟩
def fdapScholar : Param := ⟨"foreignScholarRate", 14000, "rate", "14 percent", "IRC 1441(a), (b)", usc "1441", "in the case of any item of income specified in the second sentence of subsection (b), the tax shall be equal to 14 percent of such item."⟩
def fdap : Rule :=
  { fn := "ForeignPersonWithholding", title := "Tax withheld from payments to a foreign person", jur := "federal", cat := "withholding", records := ["fed-foreign-withholding-fdap"], cite := "IRC 1441(a), (b), (c), 1442(a), 1443(b)"
    doc := "the tax withheld from U.S.-source interest, dividends, rents, royalties, service fees and similar income paid to a foreign person: 30%, a lower treaty rate if the payee claims one, 14% of a taxable scholarship for a student or scholar on an F, J, M or Q visa, or 4% of investment income of a foreign private foundation. Pay for services performed outside the United States is not U.S.-source income."
    conditions :=
      [ircIf "The payment is income from sources within the United States" "1441" "1441(a)" "(to the extent that any of such items constitutes gross income from sources within the United States)",
       ircIf "The income does not belong to a U.S. business of the payee, or it is pay for personal services" "1441" "1441(c)(1)" "No deduction or withholding under subsection (a) shall be required in the case of any item of income (other than compensation for personal services) which is effectively connected with the conduct of a trade or business within the United States",
       ircIf "If the payment is interest, it is not portfolio interest or interest on a bank deposit" "1441" "1441(c)(9), (10)" "In the case of portfolio interest (within the meaning of section 871(h)), no tax shall be required to be deducted and withheld from such interest",
       ircIf "No other exception applies, such as those for certain annuities, fund dividends, table game winnings and employee pay" "1441" "1441(a), (c)(4) to (12)" "Except as otherwise provided in subsection (c), all persons, in whatever capacity acting"]
    inputs := [amt "payment" "Gross amount of the payment", choice "payee" "Which rate applies" ["No treaty claim", "Treaty claim on file", "Foreign private foundation with tax on its investment income", "Taxable scholarship of a person on an F or J or M or Q visa"],
      ⟨"treatyRate", "rate", 0, 100000, "Only with a treaty claim: the treaty rate per 100,000 (15% is 15000)"⟩]
    body := .letE "rate" (.ifEq (v 1) 1 (.min (v 2) fdapRate) (.ifEq (v 1) 2 fdapCharity (.ifEq (v 1) 3 fdapScholar fdapRate))) <| atRate (v 0) (v 3) }

def firptaRate : Param := ⟨"foreignSellerRate", 15000, "rate", "15 percent", "IRC 1445(a)", usc "1445", "deduct and withhold a tax equal to 15 percent of the amount realized on the disposition."⟩
def firptaHome : Param := ⟨"foreignSellerHomeRate", 10000, "rate", "10 percent", "IRC 1445(c)(4)", usc "1445", "by substituting “10 percent” for “15 percent”."⟩
def firptaFree : Param := ⟨"foreignSellerHomeExempt", 30000000, "cents", "$300,000", "IRC 1445(b)(5)", usc "1445", "the amount realized for the property does not exceed $300,000."⟩
def firptaMid : Param := ⟨"foreignSellerHomeReducedTo", 100000000, "cents", "$1,000,000", "IRC 1445(c)(4)(B)", usc "1445", "the amount realized for such property does not exceed $1,000,000"⟩
def firpta : Rule :=
  { fn := "ForeignSellerWithholding", title := "Tax withheld when a foreign person sells U.S. real estate (FIRPTA)", jur := "federal", cat := "withholding", records := ["fed-firpta"], cite := "IRC 1445(a), (b)(5), (c)(4); 26 CFR 1.1445-1(b), 1.1445-2(d)(3)"
    doc := "the tax a buyer withholds from the price when the seller of U.S. real estate is a foreign person: 15%; for a home the buyer will live in, nothing up to $300,000 and 10% up to $1,000,000. The share of sellers who are not foreign is left out. In a foreclosure with the notices to the court and the IRS it is at most what the former owner gets from the sale, and nothing is withheld when the only secured lender takes the property and nobody gets money."
    inputs := [amt "amountRealized" "Amount realized for the whole property, usually the price", bizYesNo "buyerHome" "Is the buyer an individual who, with family, will live there on at least half of the days it is used in each of the first two years?",
      amt "domesticPart" "Part of that amount that belongs to sellers who are not foreign, split by what each seller paid into the property; a married couple counts half each. Usually 0: every seller is foreign",
      choice "way" "How does the property change hands? Usually an ordinary sale. The other two answers need notices to the IRS; without them answer: ordinary sale" ["Ordinary sale", "Foreclosure sale", "Deed to the lender in lieu of foreclosure"],
      amt "toFormerOwner" "Only in a foreclosure sale: the amount that the court or trustee gives to the foreign former owner. Debts that the sale pays off or ends do not count. Otherwise 0"]
    body := .letE "rate" (.ifEq (v 1) 1 (.ifLe (v 0) firptaFree 0 (.ifLe (v 0) firptaMid firptaHome firptaRate)) firptaRate) <|
      .letE "ordinary" (atRate (.max 0 (v 0 - v 2)) (v 5)) <| .ifEq (v 3) 0 (v 6) (.ifEq (v 3) 1 (.min (v 6) (v 4)) 0) }

def partnerHigh : Param := ⟨"foreignPartnerRate", 37000, "rate", "37%", "IRC 1446(b)(2)(A); IRS Pub. 515 (2026)", "federal/pubs/p515-2026.raw.txt", "ECTI is 37% for noncorporate partners and 21% for corporate partners."⟩
def partnerSale : Param := ⟨"foreignPartnerSaleRate", 10000, "rate", "10 percent", "IRC 1446(f)(1)", usc "1446", "a tax equal to 10 percent of the amount realized on the disposition."⟩
def partner : Rated :=
  { fn := "ForeignPartnerWithholding", title := "Tax a partnership withholds on a foreign partner's share of income", jur := "federal", cat := "withholding", records := ["fed-partnership-foreign-partner-withholding"], cite := "IRC 1446(a), (b); IRS Pub. 515 (2026)"
    doc := "the tax a partnership pays on a foreign partner's share of its U.S. business income: 37% for persons and trusts, 21% for corporations. These are the highest rates of the law, which apply unless the partner has documented income of a type that is taxed less. The sale of an interest in a partnership has its own rule."
    conditions := [⟨"The partnership does not use a lower rate for a particular type of income, such as long-term capital gain, that the partner has documented", "IRS Pub. 515 (2026); 26 CFR 1.1446-3(a)(2)(ii)", "federal/pubs/p515-2026.raw.txt",
      "However, the partnership may withhold at the highest rate applicable to a particular type of income allocated to a partner provided the partnership received the appropriate documentation."⟩]
    input := amt "amount" "Partner's share of the partnership's effectively connected taxable income"
    kind := ("payee", "Who the partner is")
    first := { label := "Person or trust or estate", first := partnerHigh }, rest := [{ label := "Corporation", first := corpRate }]
    per := rateScale }
def interestSale : Flat :=
  { fn := "PartnershipInterestSaleWithholding", title := "Tax withheld when a foreign partner sells an interest in a partnership", jur := "federal", cat := "withholding", records := ["fed-partnership-foreign-partner-withholding"], cite := "IRC 1446(f)(1), (2), (3)"
    doc := "the 10% a buyer withholds from the price of an interest in a partnership when a foreign person sells it and some of the gain, if there is one, belongs to a U.S. business."
    conditions :=
      [ircIf "Some part of the seller's gain would be taxed as income of a U.S. business" "1446" "1446(f)(1)" "if any portion of the gain (if any) on any disposition of an interest in a partnership would be treated under section 864(c)(8) as effectively connected with the conduct of a trade or business within the United States",
       ircIf "The seller gave no affidavit that they are not a foreign person" "1446" "1446(f)(2)(A)" "if the transferor furnishes to the transferee an affidavit by the transferor stating, under penalty of perjury, the transferor’s United States taxpayer identification number and that the transferor is not a foreign person.",
       ircIf "The IRS has not set a reduced amount for this sale" "1446" "1446(f)(3)" "At the request of the transferor or transferee, the Secretary may prescribe a reduced amount to be withheld under this section"]
    input := amt "amountRealized" "Amount the seller realized: money and property received, plus the share of partnership debts passed on", rate := partnerSale }

/-! ## Theorems: Additional Medicare Tax and net investment income tax -/

def addMedThreshold (st : Int) : Int := if st = 1 then 25000000 else if st = 3 then 12500000 else 20000000

/-- **Additional Medicare Tax for the year: 0.9% of wages and self-employment income together above one threshold, and of railroad pay above its own.**
Law: IRC 3101(b)(2) and 1401(b)(2)(A); 1401(b)(2)(B): the self-employment threshold is "reduced (but not below zero) by the amount of wages taken into account"; Form 8959 (2026), Parts I, II and IV, for railroad pay; 1402(b)(2):
self-employment income does not include net earnings of "less than $400".
Says: net earnings under $400 count as zero. The statute's two separate taxes, one on wages and one on self-employment income with a threshold lowered by wages, always add up to 0.9% of (wages + self-employment income - threshold), and railroad pay adds 0.9% of what it exceeds
the full threshold by; the total is to the nearest cent. The threshold is $250,000 for a joint return, $125,000 for married filing separately and $200,000 for all others. On wages
of $300,000 and net earnings of $399.99 the tax is $900.00.
Why: people with both a job and a business are the ones who get this wrong, by using the full threshold twice or by letting a business loss reduce wages. The floor of $400 was missing here until the fourth check of theorems against
the law.
Limits: the floor belongs to each person, so on a joint return the earnings of a spouse under $400 are left out before they are added. Pay from a church that opted out has a floor of its own ($100). A surviving spouse uses $200,000 here (but $250,000 for the net investment income tax). Form 8959 rounds each part; this rule rounds once. -/
theorem additionalMedicareLiability_correct (w s st r : Int) :
    Nearest (additionalMedicareLiability.run [w, s, st, r]) ((max 0 (w + (if s < 40000 then 0 else s) - addMedThreshold st) + max 0 (r - addMedThreshold st)) * 900) 100000 ∧
    additionalMedicareLiability.run [30000000, 39999, 0, 0] = 90000 := by
  refine ⟨?_, by decide +kernel⟩
  generalize hg : (if s < 40000 then (0 : Int) else s) = g
  have hs : 0 ≤ g := by omega
  have e : additionalMedicareLiability.run [w, s, st, r] =
      halfUp.run [(max 0 (w - addMedThreshold st) + max 0 (g - max 0 (addMedThreshold st - w)) + max 0 (r - addMedThreshold st)) * 900, 100000] := by
    show (let t := if st = 1 then (25000000 : Int) else if st = 2 then 20000000 else if st = 3 then 25000000 / 2 else 20000000
      halfUp.run [(max 0 (w - t) + max 0 ((if 40000 ≤ s then s else 0) - max 0 (t - w)) + max 0 (r - t)) * 900, 100000]) = _
    have hf : (if 40000 ≤ s then s else (0 : Int)) = g := by omega
    have : (if st = 1 then (25000000 : Int) else if st = 2 then 20000000 else if st = 3 then 25000000 / 2 else 20000000) = addMedThreshold st := by unfold addMedThreshold; omega
    simp only [this, hf]
  have h : max 0 (w - addMedThreshold st) + max 0 (g - max 0 (addMedThreshold st - w)) = max 0 (w + g - addMedThreshold st) := by omega
  rw [e, h]; exact halfUp_nearest _ _ (by decide)

/-- **Railroad pay and wages each use the full threshold.**
Law: Form 8959 (2026), lines 5 and 9.
Says: a single person with $150,000 of ordinary wages and $150,000 of railroad pay owes nothing; with $210,000 of railroad pay alone the tax is $90.
Why: adding both kinds of pay together would charge $900 in the first case. -/
theorem additionalMedicare_railroad : additionalMedicareLiability.run [15000000, 0, 0, 15000000] = 0 ∧ additionalMedicareLiability.run [0, 0, 0, 21000000] = 9000 := by decide +kernel

/-- **Two earners can owe Additional Medicare Tax although no employer withheld any.**
Law: IRC 3102(f)(1): each employer withholds only on its own wages above $200,000; 3101(b)(2)(A): the joint threshold is $250,000.
Says: a couple with two jobs paying exactly $200,000 each has nothing withheld by either employer and owes $1,350 on the joint return; a single person with one job at $200,000 owes nothing.
Why: a counterexample to "it is covered by withholding". An owner who pays themselves and a spouse needs this amount in the estimated tax. -/
theorem additionalMedicare_two_earners : additionalMedicare.run [20000000, 0] = 0 ∧ additionalMedicareLiability.run [40000000, 0, 1, 0] = 135000 ∧
    additionalMedicareLiability.run [20000000, 0, 0, 0] = 0 := by decide +kernel

/-- Form 8959 style cases: $130,000 wages with $145,000 self-employment income, single: tax on $75,000. Separate return, $200,000 wages and $150,000 self-employment income: tax on $225,000. -/
example : additionalMedicareLiability.run [13000000, 14500000, 0, 0] = 67500 ∧ additionalMedicareLiability.run [20000000, 15000000, 3, 0] = 202500 := by decide +kernel

def niitThreshold (st : Int) : Int := if st = 4 then 1600000 else if st = 1 then 25000000 else if st = 3 then 12500000 else 20000000

/-- **Net investment income tax: 3.8% of the smaller of investment income and income above the threshold.**
Law: IRC 1411(a)(1), (a)(2), (b): "3.8 percent of the lesser of" the two amounts.
Says: exactly that, to the nearest cent; the tax is never more than 3.8% of investment income (plus half a cent), and zero at or below the threshold: $250,000 joint and surviving spouse, $125,000
married separately, $200,000 other, $16,000 estates and trusts.
Why: the threshold does not grow with inflation for people but does for estates and trusts, so a yearly update must change one number and not the others.
Limits: which income is investment income is decided outside the kernel. -/
theorem netInvestment_correct (n a st : Int) :
    Nearest (netInvestment.run [n, a, st]) (min n (max 0 (a - niitThreshold st)) * 3800) 100000 ∧
    100000 * netInvestment.run [n, a, st] ≤ n * 3800 + 50000 ∧ (0 ≤ n → a ≤ niitThreshold st → netInvestment.run [n, a, st] = 0) := by
  have e : netInvestment.run [n, a, st] = halfUp.run [min n (max 0 (a - niitThreshold st)) * 3800, 100000] := by
    show (let t := if st = 4 then (1600000 : Int) else if st = 1 then 25000000 else if st = 2 then 20000000 else if st = 3 then 25000000 / 2 else 20000000
      halfUp.run [min n (max 0 (a - t)) * 3800, 100000]) = _
    have : (if st = 4 then (1600000 : Int) else if st = 1 then 25000000 else if st = 2 then 20000000 else if st = 3 then 25000000 / 2 else 20000000) = niitThreshold st := by unfold niitThreshold; omega
    simp only [this]
  rw [e]
  refine ⟨halfUp_nearest _ _ (by decide), ?_, ?_⟩
  · show 100000 * ((min n (max 0 (a - niitThreshold st)) * 3800 + 100000 / 2) / 100000) ≤ _; omega
  · show 0 ≤ n → a ≤ niitThreshold st → (min n (max 0 (a - niitThreshold st)) * 3800 + 100000 / 2) / 100000 = 0; omega

/-! ## Theorems: capital gains -/

def gainZeroTo (st : Int) : Int := if st = 1 then 9890000 else if st = 2 then 6620000 else 4945000
def gainMiddleTo (st : Int) : Int := if st = 1 then 61370000 else if st = 2 then 57960000 else if st = 3 then 30685000 else 54550000
/-- Tax on gain that fills taxable income from 0 up to `x`: 0% up to the first limit, 15% up to the second, 20% above. -/
def gainStack (x st : Int) : Int := (min x (gainMiddleTo st) - min x (gainZeroTo st)) * 15000 + (x - min x (gainMiddleTo st)) * 20000
/-- Taxable income `t` of which `g` is gain. -/
def gainsSpec (t g st : Int) : Int := min (tableSpec t st) (tableSpec (t - g) st + gainStack t st - gainStack (t - g) st)

theorem ordinaryScaled_eval (x st : Int) : ordinaryScaled.run [x, st] = tableSpec x st := by
  show (if st = 1 then incomeMfj.run [x] else if st = 2 then incomeHoh.run [x] else if st = 3 then incomeMfs.run [x] else incomeSingle.run [x]) = _
  rfl

theorem withGains_eval (t g st : Int) (ht : 0 ≤ t) (hg : 0 ≤ g) :
    withGains.run [t, g, st] = halfUp.run [gainsSpec t (min g t) st, 100000] := by
  have hF : (if st = 1 then (9890000 : Int) else if st = 2 then 6620000 else if st = 3 then 4945000 else 4945000) = gainZeroTo st := by unfold gainZeroTo; omega
  have hG : (if st = 1 then (61370000 : Int) else if st = 2 then 57960000 else if st = 3 then 30685000 else 54550000) = gainMiddleTo st := by unfold gainMiddleTo; omega
  have hFG : 0 ≤ gainZeroTo st ∧ gainZeroTo st ≤ gainMiddleTo st := by unfold gainZeroTo gainMiddleTo; omega
  have e : withGains.run [t, g, st] =
    (let k := min g t; let F := if st = 1 then (9890000 : Int) else if st = 2 then 6620000 else if st = 3 then 4945000 else 4945000
     let G := if st = 1 then (61370000 : Int) else if st = 2 then 57960000 else if st = 3 then 30685000 else 54550000
     let o := max 0 (t - k); let z := max 0 (min t F - o); let m := min (k - z) (max 0 (min t G - (o + z)))
     halfUp.run [max 0 (min (ordinaryScaled.run [t, st]) (ordinaryScaled.run [o, st] + m * 15000 + (k - z - m) * 20000)), 100000]) := rfl
  rw [e]; simp only [hF, hG, ordinaryScaled_eval]
  have ho : max 0 (t - min g t) = t - min g t := by omega
  rw [ho]
  have h1 := (table_bounds t t st ht (Int.le_refl _)).1
  have h2 := (table_bounds (t - min g t) t st (by omega) (by omega)).1
  have hs : gainsSpec t (min g t) st = max 0 (min (tableSpec t st) (tableSpec (t - min g t) st +
      min (min g t - max 0 (min t (gainZeroTo st) - (t - min g t))) (max 0 (min t (gainMiddleTo st) - (t - min g t + max 0 (min t (gainZeroTo st) - (t - min g t))))) * 15000 +
      (min g t - max 0 (min t (gainZeroTo st) - (t - min g t)) - min (min g t - max 0 (min t (gainZeroTo st) - (t - min g t))) (max 0 (min t (gainMiddleTo st) - (t - min g t + max 0 (min t (gainZeroTo st) - (t - min g t)))))) * 20000)) := by
    unfold gainsSpec gainStack
    generalize tableSpec t st = A at *; generalize tableSpec (t - min g t) st = B at *
    generalize gainZeroTo st = F at *; generalize gainMiddleTo st = G at *
    omega
  rw [hs]

/-- **Tax with long-term gains: ordinary income fills the brackets first, gain is stacked on top at 0%, 15% and 20%, and the ordinary tables are the ceiling.**
Law: IRC 1(h)(1): the tax "shall not exceed the sum of" the ordinary tax on the rest and 0, 15 and 20 percent of the gain in each layer; limits from 1(j)(5) and Rev. Proc. 2025-32, sec. 4.03.
Says: for taxable income t with gain g inside it, the tax is the nearest cent to the smaller of (a) the rate tables on t and (b) the rate tables on t - g plus the gain rates on the slice from t - g to t.
Why: the formula here is written as a slice of income; the rule follows the subtraction steps of the statute. Their equality for every income, gain and status catches a wrong stacking order, the
usual error (gain does not get the 0% rate merely because the gain itself is small).
Limits: no gain from depreciated real estate (25%), collectibles or small business stock (28%); no credits. -/
theorem withGains_correct (t g st : Int) (hg : 0 ≤ g) (h : g ≤ t) : Nearest (withGains.run [t, g, st]) (gainsSpec t g st) 100000 := by
  rw [withGains_eval t g st (by omega) hg, show min g t = g by omega]; exact halfUp_nearest _ _ (by decide)

/-- **The gain rates never cost more than the ordinary rates, and without gain the two rules agree.**
Law: IRC 1(h)(1), opening words: "the tax imposed by this section for such taxable year shall not exceed".
Says: for every income, gain and status the tax with gains is at most the ordinary tax on the same income, and equal to it when the gain is zero.
Why: gives a business owner a safe upper estimate, and ties this rule to `IndividualIncomeTax`. -/
theorem withGains_le_ordinary (t g st : Int) (ht : 0 ≤ t) (hg : 0 ≤ g) :
    0 ≤ withGains.run [t, g, st] ∧ withGains.run [t, g, st] ≤ individual.run [t, st] ∧ withGains.run [t, 0, st] = individual.run [t, st] := by
  have b := (table_bounds t t st ht (Int.le_refl _)).1
  have e : individual.run [t, st] = halfUp.run [tableSpec t st, 100000] := by
    show halfUp.run [max 0 (tableSpec t st), 100000] = _; rw [show max 0 (tableSpec t st) = tableSpec t st by omega]
  have hb := (table_bounds (t - min g t) t st (by omega) (by omega)).1
  have hF : 0 ≤ gainZeroTo st ∧ gainZeroTo st ≤ gainMiddleTo st := by unfold gainZeroTo gainMiddleTo; omega
  rw [e, withGains_eval t g st ht hg, withGains_eval t 0 st ht (by omega), show min 0 t = 0 by omega]
  have h0 : gainsSpec t 0 st = tableSpec t st := by unfold gainsSpec; rw [Int.sub_zero]; omega
  refine ⟨?_, halfUp_mono (by decide) (by unfold gainsSpec; omega), by rw [h0]⟩
  show 0 ≤ (gainsSpec t (min g t) st + 100000 / 2) / 100000
  have : 0 ≤ gainsSpec t (min g t) st := by unfold gainsSpec gainStack; omega
  omega

/-- **More gain on top of the same other income never lowers the tax.**
Law: IRC 1(h)(1).
Says: hold ordinary taxable income fixed; if the gain grows, the tax stays equal or grows, for every status.
Why: the sanity property a seller relies on when deciding how much stock to sell this year. The next theorem shows how it fails when total income is held fixed instead. -/
theorem withGains_mono (o g g' st : Int) (ho : 0 ≤ o) (hg : 0 ≤ g) (h : g ≤ g') : withGains.run [o + g, g, st] ≤ withGains.run [o + g', g', st] := by
  rw [withGains_eval _ g st (by omega) hg, withGains_eval _ g' st (by omega) (by omega), show min g (o + g) = g by omega, show min g' (o + g') = g' by omega]
  have b := (table_bounds (o + g) (o + g') st (by omega) (by omega)).2.2
  have hF : 0 ≤ gainZeroTo st ∧ gainZeroTo st ≤ gainMiddleTo st := by unfold gainZeroTo gainMiddleTo; omega
  refine halfUp_mono (by decide) ?_
  unfold gainsSpec gainStack
  rw [show o + g - g = o by omega, show o + g' - g' = o by omega]
  omega

/-- **Counterexample: turning ordinary income into long-term gain can raise the tax.**
Law: IRC 1(j)(5)(B): the 0% rate stops at $98,900 for a joint return in 2026, but the 12% bracket runs to $100,800 (Rev. Proc. 2025-32, secs. 4.01 and 4.03).
Says: a couple with $200,000 of taxable income pays $26,480 when $99,200 of it is gain, and $26,537 when $101,100 is gain: $57 more because $1,900 more of the income is long-term gain.
Why: "gain is always taxed no worse than ordinary income" is false in a band of $1,900 since the 2017 law cut the two limits loose from each other. The 15% rate meets the 12% bracket there. -/
theorem gain_can_cost_more : withGains.run [20000000, 9920000, 1] = 2648000 ∧ withGains.run [20000000, 10110000, 1] = 2653700 := by decide +kernel

/-- **The ceiling at the ordinary tax is not a formality: it binds in the same band.**
Law: IRC 1(h)(1), "shall not exceed".
Says: a couple with $100,800 of taxable income, $1,900 of it gain, would pay 15% ($285) on the gain by the layers alone; the ceiling holds the tax at the 12% result of the tables, $11,600.
Why: software that drops the final comparison (the last line of the Qualified Dividends and Capital Gain Tax Worksheet) overcharges here by $57. -/
theorem gain_ceiling_binds : withGains.run [10080000, 190000, 1] = 1160000 ∧ individual.run [10080000, 1] = 1160000 ∧
    individual.run [9890000, 1] + 28500 = 1165700 := by decide +kernel

/-! ## Theorems: alternative minimum tax -/

def amtExemption (st : Int) : Int := if st = 1 then 14020000 else if st = 3 then 7010000 else 9010000
def amtPhaseFrom (st : Int) : Int := if st = 1 then 100000000 else 50000000

/-- **AMT base: income less an exemption that shrinks by 50 cents per dollar, plus the add-back for separate filers.**
Law: IRC 55(d)(1), (d)(2) and (d)(4)(A)(ii)(IV) ("50 percent" for "25 percent"); Rev. Proc. 2025-32, sec. 4.10.
Says: in half cents, the taxable excess is twice the income less max(0, 2 x exemption - income above the phase-out start), never below zero. For married filing separately, income is first increased by half
of what exceeds the point where the exemption is gone, at most by the exemption.
Why: the published ends of the phase-out ($1,280,400, $680,200, $640,200) are not used in the rule. The next theorem derives them. -/
theorem amtExcess_correct (m st : Int) : amtExcess.run [m, st] =
    max 0 (2 * m + (if st = 3 then min (2 * amtExemption 3) (max 0 (m - 64020000)) else 0) - max 0 (2 * amtExemption st - max 0 (m - amtPhaseFrom st))) := by
  show max 0 (m * 2 + (if st = 3 then min ((if st = 1 then 14020000 else if st = 2 then 9010000 else if st = 3 then 7010000 else 9010000) * 2)
      (max 0 (m - ((if st = 1 then 100000000 else if st = 2 then 50000000 else if st = 3 then 50000000 else 50000000) + (if st = 1 then 14020000 else if st = 2 then 9010000 else if st = 3 then 7010000 else 9010000) * 2)) * (50000 * 2) / 100000) else 0)
    - max 0 ((if st = 1 then 14020000 else if st = 2 then 9010000 else if st = 3 then 7010000 else 9010000) * 2 -
      max 0 (m - (if st = 1 then 100000000 else if st = 2 then 50000000 else if st = 3 then 50000000 else 50000000)) * (50000 * 2) / 100000)) = _
  unfold amtExemption amtPhaseFrom
  by_cases h1 : st = 1
  · subst h1; simp only [reduceIte]; omega
  · by_cases h3 : st = 3
    · subst h3; simp only [reduceIte]; omega
    · simp only [h1, h3, reduceIte]; split <;> omega

/-- **The exemption disappears exactly at the income the IRS publishes.**
Law: Rev. Proc. 2025-32, sec. 4.10, "Complete Phaseout Amount": $1,280,400 joint, $680,200 unmarried, $640,200 separate.
Says: start of the phase-out plus twice the exemption equals the published end for each status.
Why: checks nine published amounts and the new 50% rate against each other. At the old 25% rate the ends would be far higher, so software with last year's rate fails this. -/
theorem amt_phaseout_ends : amtPhaseFrom 1 + 2 * amtExemption 1 = 128040000 ∧ amtPhaseFrom 0 + 2 * amtExemption 0 = 68020000 ∧ amtPhaseFrom 2 + 2 * amtExemption 2 = 68020000 ∧
    amtPhaseFrom 3 + 2 * amtExemption 3 = 64020000 := by decide

def amtHighAt (st : Int) : Int := if st = 3 then 24450000 else 48900000
/-- Tentative minimum tax before credits, times 200,000, from the base in half cents. -/
def amtTentative (m st : Int) : Int := min (amtExcess.run [m, st]) (amtHighAt st) * 26000 + max 0 (amtExcess.run [m, st] - amtHighAt st) * 28000

theorem individualAmt_eval (m r c st : Int) : individualAmt.run [m, r, c, st] = halfUp.run [max 0 (amtTentative m st - (r + c) * 200000), 200000] := by
  show (let H := if st = 3 then (12225000 * 2 : Int) else 24450000 * 2
    halfUp.run [max 0 (min (amtExcess.run [m, st]) H * 26000 + max 0 (amtExcess.run [m, st] - H) * 28000 - (r + c) * 200000), 200000]) = _
  have : (if st = 3 then (12225000 * 2 : Int) else 24450000 * 2) = amtHighAt st := by unfold amtHighAt; omega
  simp only [this]; rfl

/-- **Individual AMT: 26% and 28% of the base, less the regular tax, never below zero.**
Law: IRC 55(a) and (b)(1).
Says: the tax is the nearest cent to 26% of the base up to $244,500 ($122,250 separate) plus 28% of the rest, less the AMT foreign tax credit and the regular tax; it is zero whenever the regular tax is at
least the minimum tax, and it never falls as income rises with the regular tax held fixed.
Why: "zero when the regular tax is higher" is what makes this an alternative tax and not an extra one.
Limits: no long-term gain or qualified dividends (IRC 55(b)(3) keeps their lower rates; with them this rule gives an upper bound). Refundable minimum tax credits are not covered. -/
theorem individualAmt_correct (m m' r c st : Int) (h : m ≤ m') :
    Nearest (individualAmt.run [m, r, c, st]) (max 0 (amtTentative m st - (r + c) * 200000)) 200000 ∧
    (amtTentative m st ≤ (r + c) * 200000 → individualAmt.run [m, r, c, st] = 0) ∧ 0 ≤ individualAmt.run [m, r, c, st] ∧
    individualAmt.run [m, r, c, st] ≤ individualAmt.run [m', r, c, st] := by
  have hx : amtExcess.run [m, st] ≤ amtExcess.run [m', st] := by rw [amtExcess_correct, amtExcess_correct]; omega
  have ht : amtTentative m st ≤ amtTentative m' st := by unfold amtTentative; omega
  rw [individualAmt_eval, individualAmt_eval]
  refine ⟨halfUp_nearest _ _ (by decide), ?_, ?_, halfUp_mono (by decide) (by omega)⟩
  · intro hz; rw [show max 0 (amtTentative m st - (r + c) * 200000) = 0 by omega]; rfl
  · show 0 ≤ (max 0 (amtTentative m st - (r + c) * 200000) + 200000 / 2) / 200000; omega

/-- **A $10,000 increase adds $4,200 of tentative minimum tax in this joint example.**
Law: IRC 55(b)(1)(A)(ii) and 55(d)(4)(A)(ii)(IV): 28% on a base that grows by $1.50 for each extra dollar.
Says: on a 2026 joint return with zero regular tax and foreign tax credit, increasing alternative minimum taxable income from $1,100,000 to $1,110,000 adds $4,200 of tentative minimum tax.
Why: the exemption drops $5,000, so the 28% rate applies to $15,000 of additional base. Actual additional tax also depends on regular tax and credits. -/
theorem amt_marginal_42 : individualAmt.run [111000000, 0, 0, 1] = individualAmt.run [110000000, 0, 0, 1] + 420000 := by decide +kernel

/-! ## Theorems: business income deduction -/

/-- The deduction for one business before the overall limit: `W` phase-in width, `q` income, `w` wages, `p` property, `o` how far taxable income is into the range, `k` part of the width that is kept. -/
def qbiPart (W q w p o k : Int) : Int :=
  let i := halfUp.run [q * k, W]; let a := halfUp.run [w * k, W]; let b := halfUp.run [p * k, W]
  halfUp.run [max 0 (i * 8 * W - o * max 0 (i * 8 - max (a * 20) (a * 10 + b))), max 1 (W * 40)]
/-- 20% of an amount, to the nearest cent. -/
def qbiTwenty (x : Int) : Int := halfUp.run [x * 20000, 100000]
theorem qbiTwenty_nearest (x : Int) : Nearest (qbiTwenty x) x 5 := by show Nearest ((x * 20000 + 100000 / 2) / 100000) _ _; unfold Nearest; omega
/-- The minimum deduction and the business income it needs, 2026 and 2027. -/
def qbiLeast (y : Int) : Int := if y = 1 then 41500 else 40000
def qbiFrom (y : Int) : Int := if y = 1 then 103000 else 100000
theorem qbiFrom_pos (y : Int) : 0 < qbiFrom y := by unfold qbiFrom; omega
theorem qbiLeast_pos (y : Int) : 0 < qbiLeast y := by unfold qbiLeast; omega
/-- The deduction as the statute describes it when taxable income is at or below the threshold: no wage limit, no property limit, no exclusion of service businesses. A second specification, not a rule. -/
def qbiSimple (q t g act r y : Int) : Int :=
  let d := min (qbiTwenty (max 0 q) + qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g)))
  if act = 1 ∧ qbiFrom y ≤ q then max d (qbiLeast y) else d
def qbiW (st : Int) : Int := if st = 1 then 15000000 else 7500000
def qbiOver (t st y : Int) : Int := min (qbiW st) (max 0 (t - qbiThreshold.run [st, y]))
def qbiKept (t st svc y : Int) : Int := if svc = 1 then max 0 (qbiW st - qbiOver t st y) else qbiW st

theorem qbiFull_eval (q w p t g st svc act r y : Int) : qbiFull.run [q, w, p, t, g, st, svc, act, r, y] =
    (let d := min (qbiPart (qbiW st) (max 0 q) w p (qbiOver t st y) (qbiKept t st svc y) + qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g)))
     if act = 1 then (if qbiFrom y ≤ halfUp.run [max 0 q * qbiKept t st svc y, qbiW st] then max d (qbiLeast y) else d) else d) := by kernel_rfl

theorem halfUp_exact (q W : Int) (h : 0 < W) : halfUp.run [q * W, W] = q := by
  show (q * W + W / 2) / W = q
  rw [Int.add_comm, Int.add_mul_ediv_right _ _ (by omega : W ≠ 0), Int.ediv_eq_zero_of_lt (by omega) (by omega), Int.zero_add]
theorem qbiW_pos (st : Int) : 0 < qbiW st := by unfold qbiW; omega
theorem qbiPart_full (W q w p o : Int) (h : 0 < W) :
    qbiPart W q w p o W = halfUp.run [max 0 (q * 8 * W - o * max 0 (q * 8 - max (w * 20) (w * 10 + p))), W * 40] := by
  unfold qbiPart; simp only [halfUp_exact _ _ h]; rw [show max 1 (W * 40) = W * 40 by omega]

/-- **Up to the threshold the deduction is the simple one: wages, property and the kind of business do not matter.**
Law: IRC 199A(a), (b)(1), (b)(2)(A), (i); (b)(3)(A): when taxable income "does not exceed the threshold amount", the deduction is computed "without regard to" the wage and property limit; (d)(3)(A): nor are service businesses excluded; (c)(2): a net loss
counts in the next year.
Says: when taxable income is at or below the threshold for the filing status, `QbiDeduction` equals the simple formula for every amount of wages and property and every kind of business. The formula: 20% of business income plus 20% of real estate
trust and partnership income, a loss in either counting as zero, at most 20% of taxable income less capital gain, and at least $400 ($415 in 2027) if the owner takes part and the business income is $1,000 or more ($1,030 in 2027).
Why: the simple formula used to be an exported rule with the threshold as a sentence beside it. With $200,000 of business income and $300,000 of taxable income it gave $40,000, although without wages and property the law allows $400. It is now
only a specification, and this theorem says exactly where it holds.
Limits: the statute's minimum can exceed taxable income; the caller must not let the deduction create a loss. -/
theorem qbi_at_threshold (q w p t g st svc act r y : Int) (h : t ≤ qbiThreshold.run [st, y]) : qbiFull.run [q, w, p, t, g, st, svc, act, r, y] = qbiSimple q t g act r y := by
  have hW := qbiW_pos st
  have hf := qbiFrom_pos y
  have ho : qbiOver t st y = 0 := by unfold qbiOver; omega
  have hk : qbiKept t st svc y = qbiW st := by unfold qbiKept; rw [ho]; split <;> omega
  rw [qbiFull_eval, hk, ho, qbiPart_full _ _ _ _ _ hW, halfUp_exact _ _ hW, Int.zero_mul]
  have hp : halfUp.run [max 0 (max 0 q * 8 * qbiW st - 0), qbiW st * 40] = qbiTwenty (max 0 q) := by
    show (max 0 (max 0 q * 8 * qbiW st - 0) + qbiW st * 40 / 2) / (qbiW st * 40) = (max 0 q * 20000 + 100000 / 2) / 100000
    unfold qbiW; split <;> omega
  rw [hp]; unfold qbiSimple
  generalize qbiTwenty (max 0 q) = a
  generalize qbiTwenty (max 0 r) = c
  generalize qbiTwenty (max 0 (t - g)) = b
  simp only []
  by_cases k : act = 1
  · subst k; simp only [true_and, ite_true]
    by_cases k2 : qbiFrom y ≤ q
    · rw [ite_eq_left (by omega : qbiFrom y ≤ max 0 q), ite_eq_left k2]
    · rw [ite_eq_right (by omega : ¬ qbiFrom y ≤ max 0 q), ite_eq_right k2]
  · simp only [k, false_and, ite_false]

/-- **Business income deduction at any income, for a business that is not a service business: the statute's formula in one fraction.**
Law: IRC 199A(b)(2)(B) and (b)(3)(B).
Says: let L be the larger of 50% of wages and 25% of wages plus 2.5% of property, and f the fraction of the phase-in range ($150,000 joint, $75,000 other) that taxable income has passed. Before the overall limit of
20% of taxable income less gain and the 20% of real estate trust and partnership income that comes on top, the deduction is the nearest cent to 20% of business income less f times the excess of that 20% over L. All in one rounding.
Why: the statute describes a reduction of a reduction. Rounding f to a few decimals first, as some worksheets do, moves the deduction by up to several dollars.
Limits: one business; several businesses are combined first under 26 CFR 1.199A-1(d)(2). A loss gives nothing this year. -/
theorem qbi_phase_in (q w p t g st r y : Int) :
    ∃ part, Nearest part (max 0 (max 0 q * 8 * qbiW st - qbiOver t st y * max 0 (max 0 q * 8 - max (w * 20) (w * 10 + p)))) (qbiW st * 40) ∧
      qbiFull.run [q, w, p, t, g, st, 0, 0, r, y] = min (part + qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g))) := by
  have hW := qbiW_pos st
  refine ⟨_, halfUp_nearest _ (qbiW st * 40) (by omega), ?_⟩
  rw [qbiFull_eval, show qbiKept t st 0 y = qbiW st from rfl, qbiPart_full _ _ _ _ _ hW]; rfl

/-- **Inside the range a service business counts only the part of its income, wages and property that is left, and then the same formula applies.**
Law: IRC 199A(d)(3)(B); 26 CFR 1.199A-1(d)(2)(i): the "applicable percentage" of each item is used first.
Says: with k the part of the range not yet passed, income, wages and property are each multiplied by k / range and rounded to the cent; the formula of `qbi_phase_in` is then used on the three results.
Why: the reduction works twice for a service business. Applying it only once overstates the deduction of a doctor or consultant inside the range.
Limits: rounding the three items to the cent first follows the order of the regulation, but is a choice of this kernel: neither source fixes the rounding. It can move the result by about one cent. -/
theorem qbi_service (q w p t g st r y : Int) :
    ∃ i a b part, Nearest i (max 0 q * max 0 (qbiW st - qbiOver t st y)) (qbiW st) ∧ Nearest a (w * max 0 (qbiW st - qbiOver t st y)) (qbiW st) ∧ Nearest b (p * max 0 (qbiW st - qbiOver t st y)) (qbiW st) ∧
      Nearest part (max 0 (i * 8 * qbiW st - qbiOver t st y * max 0 (i * 8 - max (a * 20) (a * 10 + b)))) (qbiW st * 40) ∧
      qbiFull.run [q, w, p, t, g, st, 1, 0, r, y] = min (part + qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g))) := by
  have hW := qbiW_pos st
  refine ⟨_, _, _, _, halfUp_nearest _ _ hW, halfUp_nearest _ _ hW, halfUp_nearest _ _ hW, halfUp_nearest _ (qbiW st * 40) (by omega), ?_⟩
  rw [qbiFull_eval, show qbiKept t st 1 y = max 0 (qbiW st - qbiOver t st y) from rfl]
  unfold qbiPart; rw [show max 1 (qbiW st * 40) = qbiW st * 40 by omega]; rfl

/-- **At the top of the range the full wage and property limit applies, and a service business gets nothing.**
Law: IRC 199A(b)(2), (d)(3); Rev. Proc. 2025-32 with the $75,000 and $150,000 range: $553,500 joint, $276,775 separate, $276,750 other in 2026; Rev. Proc. 2026-35 prints $566,600, $283,325 and $283,300 for 2027.
Says: from threshold plus range on, the deduction of an ordinary business is the nearest cent to the smaller of 20% of income and the wage and property limit (before the overall limit); the deduction for a service business is
zero, so that only the part for real estate trust and partnership income is left.
Why: this is the second edge of the phase-in, and agreement there shows that the fraction is not off by one dollar. The range was widened from $50,000 and $100,000 in 2026; the widths are fixed in the statute. -/
theorem qbi_at_top (q w p t g st r y : Int) (hq : 0 ≤ q) (hw : 0 ≤ w) (hp : 0 ≤ p) (h : qbiThreshold.run [st, y] + qbiW st ≤ t) :
    (∃ part, Nearest part (min (q * 8) (max (w * 20) (w * 10 + p))) 40 ∧ qbiFull.run [q, w, p, t, g, st, 0, 0, r, y] = min (part + qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g)))) ∧
    (∀ act, qbiFull.run [q, w, p, t, g, st, 1, act, r, y] = min (qbiTwenty (max 0 r)) (qbiTwenty (max 0 (t - g)))) := by
  have hW := qbiW_pos st
  have hf := qbiFrom_pos y
  have ho : qbiOver t st y = qbiW st := by unfold qbiOver; omega
  have hq0 : max 0 q = q := by omega
  constructor
  · refine ⟨halfUp.run [min (q * 8) (max (w * 20) (w * 10 + p)), 40], halfUp_nearest _ _ (by decide), ?_⟩
    rw [qbiFull_eval, hq0, show qbiKept t st 0 y = qbiW st from rfl, qbiPart_full _ _ _ _ _ hW, ho]
    have : halfUp.run [max 0 (q * 8 * qbiW st - qbiW st * max 0 (q * 8 - max (w * 20) (w * 10 + p))), qbiW st * 40] = halfUp.run [min (q * 8) (max (w * 20) (w * 10 + p)), 40] := by
      show (max 0 (q * 8 * qbiW st - qbiW st * max 0 (q * 8 - max (w * 20) (w * 10 + p))) + qbiW st * 40 / 2) / (qbiW st * 40) = (min (q * 8) (max (w * 20) (w * 10 + p)) + 40 / 2) / 40
      unfold qbiW; split <;> omega
    rw [this]; rfl
  · intro act
    have hk : qbiKept t st 1 y = 0 := by unfold qbiKept; rw [ho]; simp
    have z : ∀ y, halfUp.run [y * 0, qbiW st] = 0 := by
      intro y; show (y * 0 + qbiW st / 2) / qbiW st = 0; rw [Int.mul_zero]; exact Int.ediv_eq_zero_of_lt (by omega) (by omega)
    have hpart : qbiPart (qbiW st) q w p (qbiOver t st y) 0 = 0 := by
      unfold qbiPart; simp only [z, Int.zero_mul]
      show (max 0 (0 - qbiOver t st y * max 0 (0 - max 0 (0 + 0))) + max 1 (qbiW st * 40) / 2) / max 1 (qbiW st * 40) = 0
      rw [show max 0 (0 - max (0:Int) (0 + 0)) = 0 by omega, Int.mul_zero]; exact Int.ediv_eq_zero_of_lt (by omega) (by omega)
    rw [qbiFull_eval, hq0, hk, hpart, z]
    simp only [Int.zero_add]; split
    · rw [ite_eq_right (by omega)]
    · rfl

theorem halfUp_le_part (q k W : Int) (hq : 0 ≤ q) (hW : 0 < W) (hk : k ≤ W) : halfUp.run [q * k, W] ≤ q := by
  have := halfUp_mono (d := W) hW (Int.mul_le_mul_of_nonneg_left hk hq); rwa [halfUp_exact _ _ hW] at this

/-- **The limits only ever reduce the deduction.**
Law: IRC 199A(b)(2), (b)(3), (d)(3).
Says: at any income, for any wages, property and kind of business, the deduction is between zero and the simple formula for the same owner, which ignores the limits.
Why: gives a safe upper estimate, and shows that no combination of inputs turns the phase-in into a bonus. -/
theorem qbi_le_simple (q w p t g st svc act r y : Int) :
    0 ≤ qbiFull.run [q, w, p, t, g, st, svc, act, r, y] ∧ qbiFull.run [q, w, p, t, g, st, svc, act, r, y] ≤ qbiSimple q t g act r y := by
  rw [qbiFull_eval]; unfold qbiSimple
  have hf := qbiFrom_pos y; have hl := qbiLeast_pos y
  have hc : (qbiFrom y ≤ q) ↔ qbiFrom y ≤ max 0 q := by omega
  simp only [hc]
  have hq : 0 ≤ max 0 q := by omega
  generalize max 0 q = q at *
  have hW := qbiW_pos st
  have ho : 0 ≤ qbiOver t st y := by unfold qbiOver; omega
  have hk : qbiKept t st svc y ≤ qbiW st := by unfold qbiKept; split <;> omega
  have hi := halfUp_le_part q _ _ hq hW hk
  have hpart : 0 ≤ qbiPart (qbiW st) q w p (qbiOver t st y) (qbiKept t st svc y) ∧ qbiPart (qbiW st) q w p (qbiOver t st y) (qbiKept t st svc y) ≤ qbiTwenty q := by
    unfold qbiPart
    generalize halfUp.run [q * qbiKept t st svc y, qbiW st] = i at *
    simp only []
    generalize halfUp.run [w * qbiKept t st svc y, qbiW st] = a
    generalize halfUp.run [p * qbiKept t st svc y, qbiW st] = b
    have hm : 0 ≤ qbiOver t st y * max 0 (i * 8 - max (a * 20) (a * 10 + b)) := Int.mul_nonneg ho (by omega)
    generalize qbiOver t st y * max 0 (i * 8 - max (a * 20) (a * 10 + b)) = c at *
    show 0 ≤ (max 0 (i * 8 * qbiW st - c) + max 1 (qbiW st * 40) / 2) / max 1 (qbiW st * 40) ∧ (max 0 (i * 8 * qbiW st - c) + max 1 (qbiW st * 40) / 2) / max 1 (qbiW st * 40) ≤ (q * 20000 + 100000 / 2) / 100000
    rw [show max 1 (qbiW st * 40) = qbiW st * 40 by omega]
    unfold qbiW; split <;> omega
  have hb : 0 ≤ qbiTwenty (max 0 (t - g)) := by show 0 ≤ (max 0 (t - g) * 20000 + 100000 / 2) / 100000; omega
  have hr : 0 ≤ qbiTwenty (max 0 r) := by show 0 ≤ (max 0 r * 20000 + 100000 / 2) / 100000; omega
  generalize halfUp.run [q * qbiKept t st svc y, qbiW st] = i at *
  generalize qbiPart (qbiW st) q w p (qbiOver t st y) (qbiKept t st svc y) = x at *
  generalize qbiTwenty (max 0 (t - g)) = b at *
  generalize qbiTwenty (max 0 r) = c at *
  generalize qbiTwenty q = a at *
  by_cases k : act = 1
  · subst k; simp only [true_and, ite_true]
    by_cases k1 : qbiFrom y ≤ i
    · rw [ite_eq_left k1, ite_eq_left (by omega : qbiFrom y ≤ q)]; omega
    · rw [ite_eq_right k1]; split <;> omega
  · simp only [k, false_and, ite_false]; omega

/-- **Three amounts that a rule of this project had wrong or did not ask about.**
Law: IRC 199A(b)(2)(B), (b)(3) (limits above the threshold); (i)(2) (the minimum needs "active" businesses); (b)(1)(B) (real estate trust dividends) with (c)(2) (a loss waits for the next year).
Says: a single owner with $200,000 of business income, $300,000 of taxable income, no wages and no property gets $400, not $40,000. $1,500 of business income gives $400 if the owner takes part and $300 if not. A business loss of $5,000 beside
$1,000 of real estate trust dividends gives $200.
Why: the first case came from an outside check, the other two from the comparison with the blind lists of facts. -/
theorem qbi_examples : qbiFull.run [20000000, 0, 0, 30000000, 0, 0, 0, 1, 0, 0] = 40000 ∧ qbiSimple 20000000 30000000 0 1 0 0 = 4000000 ∧
    qbiFull.run [150000, 0, 0, 5000000, 0, 0, 0, 1, 0, 0] = 40000 ∧ qbiFull.run [150000, 0, 0, 5000000, 0, 0, 0, 0, 0, 0] = 30000 ∧
    qbiFull.run [-500000, 0, 0, 5000000, 0, 0, 0, 1, 100000, 0] = 20000 := by decide +kernel

/-- **The year decides the threshold: an income that is above it in 2026 is below it in 2027.**
Law: IRC 199A(e)(2), (i)(3); Rev. Proc. 2025-32, sec. 4.26; Rev. Proc. 2026-35, sec. 3.28.
Says: a single owner with $50,000 of business income, $205,000 of taxable income, no wages and no property may deduct $9,566.67 in 2026 ($9,152.11 for a service business) and $10,000 in 2027 for either kind. The smallest deduction of an active
business rises from $400 to $415, and the income it needs from $1,000 to $1,030.
Why: the rule once used the amounts of 2026 for every year without saying so. The third check of theorems against the law found these cases. -/
theorem qbi_year_examples : qbiFull.run [5000000, 0, 0, 20500000, 0, 0, 0, 0, 0, 0] = 956667 ∧ qbiFull.run [5000000, 0, 0, 20500000, 0, 0, 1, 0, 0, 0] = 915211 ∧
    qbiFull.run [5000000, 0, 0, 20500000, 0, 0, 0, 0, 0, 1] = 1000000 ∧ qbiFull.run [5000000, 0, 0, 20500000, 0, 0, 1, 0, 0, 1] = 1000000 ∧
    qbiFull.run [103000, 0, 0, 5000000, 0, 0, 0, 1, 0, 1] = 41500 ∧ qbiFull.run [102900, 0, 0, 5000000, 0, 0, 0, 1, 0, 1] = 20580 := by decide +kernel

/-- **The regulation's own examples come out to the dollar.**
Law: 26 CFR 1.199A-1(c)(3), examples 1 to 3, and 1.199A-1(d)(4), examples 1 to 6.
Says: income below the threshold: $16,200, $13,400 (with $7,000 of gain) and $20,000. Above the range: zero without wages or property, $250,000 from property alone, $150,000 from wages, and $376,000 where the overall limit binds.
Inside the range, 60% of the way: $36,000 for an ordinary business, $14,400 for a service business.
Why: official worked examples, computed with this kernel.
Limits: the examples use thresholds and the $100,000 joint range of earlier years; for examples 5 and 6 taxable income was moved to the point 60% into the 2026 range. The $400 minimum did not exist then and is switched off. -/
theorem qbiFull_examples : qbiFull.run [10000000, 0, 0, 8100000, 0, 0, 0, 0, 0, 0] = 1620000 ∧ qbiFull.run [10000000, 0, 0, 7400000, 700000, 0, 0, 0, 0, 0] = 1340000 ∧
    qbiFull.run [10000000, 15000000, 0, 27000000, 0, 1, 0, 0, 0, 0] = 2000000 ∧ qbiFull.run [100000000, 0, 0, 98000000, 0, 0, 0, 0, 0, 0] = 0 ∧
    qbiFull.run [400000000, 0, 1000000000, 398000000, 0, 0, 0, 0, 0, 0] = 25000000 ∧ qbiFull.run [90000000, 30000000, 3000000, 88000000, 0, 0, 0, 0, 0, 0] = 15000000 ∧
    qbiFull.run [300000000, 100000000, 10000000, 188000000, 0, 0, 0, 0, 0, 0] = 37600000 ∧
    qbiFull.run [30000000, 4000000, 0, 49350000, 0, 1, 0, 0, 0, 0] = 3600000 ∧ qbiFull.run [30000000, 4000000, 0, 49350000, 0, 1, 1, 0, 0, 0] = 1440000 := by decide +kernel

/-! ## Theorems: S corporations that used to be C corporations -/

/-- **Built-in gain is taxed once, never beyond the gain that was built in, and what low income postpones is carried forward.**
Law: IRC 1374(c)(2) and (d)(2)(A), (B); 26 CFR 1.1374-2(a), (c): a carryover arises if the net recognized built-in gain "is equal to its taxable income limitation".
Says: gain taxed so far plus this year's amount never exceeds the gain built in at conversion; the year's amount never exceeds the net gain recognized or the taxable income, and is never negative. If the amount taxed equals
taxable income (zero for a loss), the rest of the gain recognized is carried to next year; if not, nothing is.
Why: the carryforward in (d)(2)(B) is easy to drop, and then gain that should be taxed next year disappears. The statute alone reads as if there were always a carryover; the regulation limits it.
Limits: which gains are built in, and the five-year recognition period, are for the caller. -/
theorem builtIn_correct (u p n t : Int) (hp : p ≤ u) :
    0 ≤ builtInRecognized.run [u, p, n, t] ∧ p + builtInRecognized.run [u, p, n, t] ≤ u ∧ builtInRecognized.run [u, p, n, t] ≤ max 0 n ∧ builtInRecognized.run [u, p, n, t] ≤ max 0 t ∧
    (builtInRecognized.run [u, p, n, t] = max 0 t → builtInRecognized.run [u, p, n, t] + builtInCarry.run [u, p, n, t] = max 0 n) ∧
    (builtInRecognized.run [u, p, n, t] ≠ max 0 t → builtInCarry.run [u, p, n, t] = 0) := by
  have e : builtInRecognized.run [u, p, n, t] = max 0 (min (min n t) (max 0 (u - p))) := rfl
  have c : builtInCarry.run [u, p, n, t] = if max 0 t ≤ max 0 (u - p) then max 0 (n - max 0 t) else 0 := rfl
  rw [e, c]; split <;> omega

/-- **No carryover when the built-in gain itself runs out first.**
Law: 26 CFR 1.1374-2(c).
Says: $10,000 recognized, $7,000 of taxable income and $5,000 of built-in gain left: $5,000 is taxed and nothing is carried forward. With $9,000 left, $7,000 is taxed and $3,000 carried.
Why: this rule once carried $3,000 in the first case. -/
theorem builtInCarry_example : builtInRecognized.run [500000, 0, 1000000, 700000] = 500000 ∧ builtInCarry.run [500000, 0, 1000000, 700000] = 0 ∧
    builtInRecognized.run [900000, 0, 1000000, 700000] = 700000 ∧ builtInCarry.run [900000, 0, 1000000, 700000] = 300000 := by decide +kernel

/-- **Built-in gains tax: 21% after old losses, less old credits.**
Law: IRC 1374(b)(1) to (3), 11(b).
Says: the tax is the nearest cent to 21% of the taxed gain less loss carryforward, reduced by credits but not below zero; it is zero when there is no taxed gain.
Why: losses reduce the base and credits reduce the tax. Mixing the two up changes the answer almost fivefold. -/
theorem builtInTax_correct (u p n t l c : Int) (hl : 0 ≤ l) (hc : 0 ≤ c) :
    ∃ x, Nearest x (max 0 (builtInRecognized.run [u, p, n, t] - l) * 21000) 100000 ∧ builtInTax.run [u, p, n, t, l, c] = max 0 (x - c) ∧
      (n ≤ 0 ∨ t ≤ 0 ∨ u ≤ p → builtInTax.run [u, p, n, t, l, c] = 0) := by
  refine ⟨corporate.run [max 0 (builtInRecognized.run [u, p, n, t] - l)], ?_, rfl, ?_⟩
  · have := (corporate_correct (max 0 (builtInRecognized.run [u, p, n, t] - l))).1
    rwa [show max 0 (max 0 (builtInRecognized.run [u, p, n, t] - l)) = max 0 (builtInRecognized.run [u, p, n, t] - l) by omega] at this
  · intro h
    show max 0 ((max 0 (max 0 (max 0 (min (min n t) (max 0 (u - p))) - l)) * 21000 + 100000 / 2) / 100000 - c) = 0; omega

/-- **Excess passive income: nothing up to 25% of receipts, then the statute's fraction.**
Law: IRC 1375(b)(1)(A): net passive income times (passive income over 25 percent of gross receipts) over passive income; (b)(1)(B): at most taxable income; (b)(4): passive income is determined "by not taking into account any recognized built-in gain or loss".
Says: let P be the passive income less the part that is recognized built-in gain, with P > 0, R the receipts and N the net passive income. The amount before the income limit is the nearest cent to N x (P - R/4) / P, and at most N; it is zero when P is at most a quarter of R.
Why: only the excess share is taxed. Taxing all passive income once the 25% line is crossed is the usual misreading.
Limits: passive amounts up to $10 million, so that the product fits. The fraction is computed exactly; Form 1120-S instructions let it be rounded. -/
theorem excessPassive_correct (r q n t b p : Int) (hb : p = q - b) (hr : 0 ≤ r) (hp : 0 < p) (hn : 0 ≤ n) :
    ∃ x, Nearest x (n * max 0 (4 * p - r)) (4 * p) ∧ 0 ≤ x ∧ x ≤ n ∧ excessPassive.run [r, q, n, t, b] = min (max 0 t) x ∧ (4 * p ≤ r → excessPassive.run [r, q, n, t, b] = 0) := by
  have e : excessPassive.run [r, q, n, t, b] = min (max 0 t) (halfUp.run [n * max 0 (4 * p - r), 4 * p]) := by
    show min (max 0 t) (halfUp.run [n * max 0 (max 0 (q - b) * (100000 / 25000) - r), max 1 (max 0 (q - b) * (100000 / 25000))]) = _
    rw [show max 0 (q - b) * (100000 / 25000) = 4 * p by omega, show max 1 (4 * p) = 4 * p by omega]
  have h0 : 0 ≤ n * max 0 (4 * p - r) := Int.mul_nonneg hn (by omega)
  have h1 : 0 ≤ halfUp.run [n * max 0 (4 * p - r), 4 * p] := by
    show 0 ≤ (n * max 0 (4 * p - r) + 4 * p / 2) / (4 * p); exact Int.ediv_nonneg (by omega) (by omega)
  refine ⟨_, halfUp_nearest _ _ (by omega), h1, halfUp_le_part n _ _ hn (by omega) (by omega), e, ?_⟩
  intro h; rw [e, show max 0 (4 * p - r) = 0 by omega, Int.mul_zero]
  have z : halfUp.run [0, 4 * p] = 0 := by show (0 + 4 * p / 2) / (4 * p) = 0; exact Int.ediv_eq_zero_of_lt (by omega) (by omega)
  rw [z]; omega

/-- **The passive income tax is 21% of the excess, and only for a company with old C corporation earnings.**
Law: IRC 1375(a)(1): the tax applies if the S corporation has "accumulated earnings and profits at the close of such taxable year".
Says: without such earnings the tax is zero whatever the income; with them it is the corporate rate on the excess.
Why: most S corporations never were C corporations and owe nothing; the flag makes that explicit.
Limits: the IRS may waive the tax when the old earnings are paid out soon after the mistake is found (1375(d)), and then nothing is owed. That there is no waiver is a condition of the rule. -/
theorem passiveTax_correct (r p n t b : Int) : passiveTax.run [r, p, n, t, b, 0] = 0 ∧ passiveTax.run [r, p, n, t, b, 1] = corporate.run [excessPassive.run [r, p, n, t, b]] := ⟨rfl, rfl⟩

/-- **Built-in gain is not taxed a second time as passive income.**
Law: IRC 1375(b)(4): passive income is determined "by not taking into account any recognized built-in gain or loss of the S corporation for any taxable year in the recognition period". Gross receipts have no such exception.
Says: receipts of $600,000, passive income of $300,000 without connected deductions, high taxable income. If $100,000 of it is recognized built-in gain, the excess is $50,000 and the tax $10,500. If none of it is, the excess is $150,000 and the tax $31,500.
Why: the rule gave the second answer in both cases. The built-in gain already bears the 21% tax of `BuiltInGainsTax`, so $21,000 would have been charged twice.
Covers: ExcessNetPassiveIncome, ExcessPassiveIncomeTax -/
theorem passive_without_builtIn : excessPassive.run [60000000, 30000000, 20000000, 90000000, 10000000] = 5000000 ∧ passiveTax.run [60000000, 30000000, 20000000, 90000000, 10000000, 1] = 1050000 ∧
    excessPassive.run [60000000, 30000000, 30000000, 90000000, 0] = 15000000 ∧ passiveTax.run [60000000, 30000000, 30000000, 90000000, 0, 1] = 3150000 := by decide +kernel

/-! ## Theorems: minimum taxes of very large corporations -/

/-- **The $1 billion test: "exceeds" for the group, "or more" for the $100 million foreign-parent test.**
Law: IRC 59(k)(1)(B)(i) and (ii).
Says: on three-year totals, a domestic group is in when its income is above $3,000,000,000; a corporation with a foreign parent also needs $300,000,000 or more of its own.
Why: the two thresholds use different words, so exactly $1 billion is out and exactly $100 million is in. Three-year totals avoid rounding an average.
Limits: one test year. A corporation that met the test for any earlier year ending after 2021 stays in (59(k)(1)(A)); short years are not covered. -/
theorem camtTest_iff (g o : Int) : (camtTest.run [g, 0, o] = 1 ↔ 300000000000 < g) ∧ (camtTest.run [g, 1, o] = 1 ↔ 300000000000 < g ∧ 30000000000 ≤ o) := by
  show ((if g ≤ 100000000000 * 3 then (0 : Int) else if (0 : Int) = 1 then (if 10000000000 * 3 ≤ o then 1 else 0) else 1) = 1 ↔ _) ∧
    ((if g ≤ 100000000000 * 3 then (0 : Int) else if (1 : Int) = 1 then (if 10000000000 * 3 ≤ o then 1 else 0) else 1) = 1 ↔ _)
  omega

/-- **Corporate minimum tax: 15% of statement income, less regular tax, never below zero.**
Law: IRC 55(a), (b)(2)(A).
Says: the tax is max(0, X - foreign credit - regular tax - base erosion tax), with X the nearest cent to 15% of positive statement income. It is zero in a loss year.
Why: like the individual tax, it only fills the gap up to a minimum.
Limits: only an "applicable corporation" has a tentative minimum tax at all (55(b)(2)(B)). A corporation that never met the test of `MeetsCorporateAmtIncomeTest` owes nothing; that it met the test is a condition of this rule. -/
theorem camt_correct (a f r b : Int) (hf : 0 ≤ f) (hr : 0 ≤ r) (hb : 0 ≤ b) :
    ∃ x, Nearest x (max 0 a * 15000) 100000 ∧ camt.run [a, f, r, b] = max 0 (x - f - r - b) ∧ (a ≤ 0 → camt.run [a, f, r, b] = 0) := by
  refine ⟨halfUp.run [max 0 a * 15000, 100000], halfUp_nearest _ _ (by decide), rfl, ?_⟩
  intro h; show max 0 ((max 0 a * 15000 + 100000 / 2) / 100000 - f - r - b) = 0; omega

/-- **No corporate minimum tax unless book income is more than 1.4 times taxable income.**
Law: IRC 11(b) and 55(b)(2)(A): 21% against 15%.
Says: if 15 x statement income is at most 21 x taxable income, and no foreign credit is claimed, the minimum tax is zero.
Why: a quick screen for whether the tax can matter, proved including both roundings.
Limits: the regular tax is the tax before general business credits. Those credits are not subtracted first: section 38(c) limits them by the regular tax and the minimum tax together. -/
theorem camt_zero_when (a i : Int) (h : 15 * a ≤ 21 * i) : camt.run [a, 0, corporate.run [i], 0] = 0 := by
  show max 0 ((max 0 a * 15000 + 100000 / 2) / 100000 - 0 - (max 0 i * 21000 + 100000 / 2) / 100000 - 0) = 0; omega

/-- **Base erosion tax tests: receipts of at least $500 million on average and a share of at least 3% (2% with a bank).**
Law: IRC 59A(e)(1)(B), (C): "at least $500,000,000" and "3 percent ... or higher".
Says: the rule answers yes exactly when three-year receipts are at least $1.5 billion and benefits x 100 is at least 3 (or 2) times deductions.
Why: both edges are inclusive. The share is compared by cross-multiplication, so no percentage is rounded.
Limits: stated for a group with some deductions; without any, the answer is no. -/
theorem beatTest_iff (r b d k : Int) (hd : 0 < d) : beatTest.run [r, b, d, k] = 1 ↔ 150000000000 ≤ r ∧ d * (if k = 1 then 2 else 3) ≤ b * 100 := by
  show (if 50000000000 * 3 ≤ r then (if max 1 (d * (if k = 1 then 2000 else 3000)) ≤ b * 100000 then (1 : Int) else 0) else 0) = 1 ↔ _
  by_cases h : k = 1 <;> simp only [h, reduceIte] <;> omega

def beatSpec (floor r c re o : Int) : Int :=
  let regular := fun (kept : Int) => max 0 (r - max 0 (c - (re + kept)))
  max 0 (floor - regular (halfUp.run [min o (max 0 (floor - regular 0)) * 80000, 100000]))
theorem beat_eval (m r c re o k : Int) : beat.run [m, r, c, re, o, k] =
    beatSpec (halfUp.run [max 0 m * (if k = 1 then 10000 + 1500 else 10500), 100000]) r c re o := by
  have e : beat.run [m, r, c, re, o, k] = (let q := if k = 1 then (10500 + 1000 : Int) else 10500; let f := halfUp.run [max 0 m * q, 100000]
    let b := max 0 (f - max 0 (r - max 0 (c - re))); let s := halfUp.run [min o b * 80000, 100000]; max 0 (f - max 0 (r - max 0 (c - (re + s))))) := rfl
  rw [e]; unfold beatSpec; simp only [Int.add_zero]; rfl

/-- **Base erosion tax: between zero and 10.5% of modified income, larger for bank groups, and blind to the research credit.**
Law: IRC 59A(b)(1), (b)(2)(A), (b)(1)(B)(ii).
Says: the tax is never negative and never above the 10.5% (11.5%) floor amount; the bank rate never gives less; if every credit is a research credit the tax is the same as with no credits.
Why: the research credit is added back by the statute, so a company does not lose it through this tax. The other listed credits are protected only at 80%.
Limits: modified taxable income and the credit classes are inputs. The regular tax after credits is held at zero or more, as the statute says ("but not below zero"). -/
theorem beat_bounds (m r c re o k : Int) (hr : 0 ≤ r) (ho : 0 ≤ o) :
    0 ≤ beat.run [m, r, c, re, o, k] ∧ 100000 * beat.run [m, r, c, re, o, k] ≤ max 0 m * 11500 + 50000 ∧ beat.run [m, r, c, re, o, 0] ≤ beat.run [m, r, c, re, o, 1] ∧
    beat.run [m, r, c, c, 0, k] = beat.run [m, r, 0, 0, 0, k] := by
  simp only [beat_eval, beatSpec]
  have hu : ∀ n d : Int, halfUp.run [n, d] = (n + d / 2) / d := fun _ _ => rfl
  simp only [hu]
  by_cases h : k = 1 <;> simp only [h, reduceIte, show ¬ ((0:Int) = 1) by decide] <;> refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- **At the ordinary 10.5% rate, twice taxable income is a zero-tax boundary without credits.**
Law: IRC 59A(b)(1)(A) (10.5 percent) and 11(b) (21 percent).
Says: for a group with no section 581 bank or registered securities dealer, no credits and regular tax of 21%, modified taxable income at most twice taxable income gives zero base erosion tax.
Why: 10.5% is exactly half of 21%. The additional percentage point in section 59A(b)(2) changes that comparison. -/
theorem beat_zero_when (m i : Int) (h : m ≤ 2 * i) : beat.run [m, corporate.run [i], 0, 0, 0, 0] = 0 := by
  rw [beat_eval]; unfold beatSpec
  show max 0 ((max 0 m * 10500 + 100000 / 2) / 100000 - max 0 ((max 0 i * 21000 + 100000 / 2) / 100000 - max 0 (0 - (0 + (min 0 (max 0 ((max 0 m * 10500 + 100000 / 2) / 100000 - max 0 ((max 0 i * 21000 + 100000 / 2) / 100000 - max 0 (0 - (0 + 0))))) * 80000 + 100000 / 2) / 100000)))) = 0
  omega

/-! ## Theorems: deductions and losses -/

/-- **Bonus depreciation at 100%: section 179 and bonus together are exactly the basis.**
Law: IRC 168(k)(1)(A) "100 percent of the adjusted basis of the qualified property" for "the taxable year in which such property is placed in service"; (k)(7); Pub. L. 119-21, sec. 70301(c).
Says: the bonus deduction plus the section 179 part equals the basis placed in service, so nothing is left to depreciate and nothing is deducted twice.
Why: the basis must be reduced by section 179 first. Taking both on the full cost deducts up to twice the price.
Limits: the year in service, the date of the contract, the kind of property and an election out are conditions of the rule. The 40% election for the first year ending after January 19, 2025 cannot apply to calendar 2026 and is left out. -/
theorem bonus_correct (c s : Int) (h : s ≤ c) : bonus.run [c, s] + s = c := by
  show (max 0 (c - s) * 100000 + 100000 / 2) / 100000 + s = c; omega

def lossLimit (joint : Int) : Int := if joint = 1 then 51200000 else 25600000
/-- **Excess business loss: at most $256,000 ($512,000 joint) of business loss offsets other income.**
Law: IRC 461(l)(3); Rev. Proc. 2025-32, sec. 4.31.
Says: the loss allowed plus the loss set aside is the whole loss, the loss allowed never exceeds the yearly amount, and a profitable year or a smaller loss sets nothing aside.
Why: an owner with a bad year who still has salary or investment income owes tax that a plain subtraction would miss. The 2026 amounts are lower than those for 2025. -/
theorem excessLoss_correct (d i j : Int) :
    0 ≤ excessLoss.run [d, i, j] ∧ (i ≤ d → d - i - excessLoss.run [d, i, j] ≤ lossLimit j) ∧ (d - i ≤ lossLimit j → excessLoss.run [d, i, j] = 0) ∧
    (lossLimit j ≤ d - i → excessLoss.run [d, i, j] = d - i - lossLimit j) := by
  have e : excessLoss.run [d, i, j] = max 0 (d - (i + lossLimit j)) := rfl
  rw [e]; unfold lossLimit; omega

/-- **Nonprofit business tax: each business counted separately, one $1,000 deduction, 21%.**
Law: IRC 512(a)(6)(A) (income "computed separately with respect to each such trade or business"), 512(a)(6)(C) (never less than zero for one of them), 512(b)(12), 511(a)(1).
Says: the tax is the nearest cent to 21% of the sum of the positive incomes less $1,000, and zero if that sum is at most $1,000. It is never less than the tax on the combined result.
Why: since 2018 a loss in one unrelated business may not shelter another. Netting them is the old rule and underpays.
Limits: corporations with up to three businesses. A trust pays at trust rates. The $1,000 is taken once, after adding the businesses. -/
theorem ubit_correct (a b c : Int) :
    Nearest (ubit.run [a, b, c]) (max 0 (max 0 a + max 0 b + max 0 c - 100000) * 21000) 100000 ∧ (max 0 a + max 0 b + max 0 c ≤ 100000 → ubit.run [a, b, c] = 0) ∧
    corporate.run [a + b + c - 100000] ≤ ubit.run [a, b, c] := by
  refine ⟨(corporate_correct _).1, (corporate_correct _).2 ∘ (by intro h; show max 0 a + max 0 b + max 0 c - 100000 ≤ 0; omega), ?_⟩
  show (max 0 (a + b + c - 100000) * 21000 + 100000 / 2) / 100000 ≤ (max 0 (max 0 a + max 0 b + max 0 c - 100000) * 21000 + 100000 / 2) / 100000; omega

/-- **Netting a loss against another business is worth real money, and is not allowed.**
Law: IRC 512(a)(6).
Says: a nonprofit with a $50,000 profit in one business and a $50,000 loss in another owes $10,290, not zero.
Why: the concrete size of the error in software written before 2018. -/
theorem ubit_silo : ubit.run [5000000, -5000000, 0] = 1029000 := by decide +kernel

/-! ## Theorems: employer credit, fee and payroll rules -/

/-- Tips above the wage gap, in hundredths of a cent. -/
def creditableTips (t w h s : Int) : Int := max 0 (t * 100 - max 0 ((if s = 0 then 515 else 725) * h - w * 100))
/-- **Tip credit: 1.45% of the tips that were not needed to reach the minimum wage, and 6.2% of the part under the wage base.**
Law: IRC 45B(b)(1): "any tax paid by an employer under section 3111 with respect to tips", "without regard to whether such tips are reported under section 6053", to the extent the tips exceed the shortfall of wages against pay at $5.15 an hour (food and drink)
or the rate in force (beauty: $7.25); IRC 3111(a), (b).
Says: let C be the tips less the shortfall of wages against that hourly rate, not below zero. The credit is the nearest cent to 1.45% of C plus 6.2% of the smaller of C and u, the tips under the wage base. If all tips are under it, this is 7.65% of C. If none
are, it is 1.45% of C. If wages alone reach the hourly rate, C is all the tips.
Why: two rates that look wrong are right: food service uses the 2007 minimum wage by statute, and 7.65% is the line printed on Form 8846. The month in which an employee crosses the wage base needs both rates, which a yes or no question cannot give.
Limits: one employee and one month. If wages are short of the hourly rate in the very month in which the wage base is crossed, the law does not say which tips fill the gap; the rule fills it with tips over the base first, so the credit is the larger of the
possible readings. -/
theorem tipCredit_correct (t w h s u : Int) :
    Nearest (tipCredit.run [t, w, h, s, u]) (creditableTips t w h s * 1450 + min (creditableTips t w h s) (u * 100) * 6200) 10000000 ∧
    (creditableTips t w h s ≤ u * 100 → Nearest (tipCredit.run [t, w, h, s, u]) (creditableTips t w h s * 7650) 10000000) ∧
    Nearest (tipCredit.run [t, w, h, s, 0]) (creditableTips t w h s * 1450) 10000000 ∧
    ((if s = 0 then 515 else 725) * h ≤ w * 100 → 0 ≤ t → creditableTips t w h s = t * 100) := by
  have e : ∀ u, tipCredit.run [t, w, h, s, u] = halfUp.run [creditableTips t w h s * 1450 + min (creditableTips t w h s) (u * 100) * 6200, 10000000] := fun _ => rfl
  have c0 : 0 ≤ creditableTips t w h s := by unfold creditableTips; omega
  refine ⟨by rw [e]; exact halfUp_nearest _ _ (by decide), fun hu => ?_, ?_, fun h1 h2 => by unfold creditableTips; omega⟩
  · rw [e, show creditableTips t w h s * 1450 + min (creditableTips t w h s) (u * 100) * 6200 = creditableTips t w h s * 7650 by omega]; exact halfUp_nearest _ _ (by decide)
  · rw [e, show creditableTips t w h s * 1450 + min (creditableTips t w h s) (0 * 100) * 6200 = creditableTips t w h s * 1450 by omega]; exact halfUp_nearest _ _ (by decide)

/-- **The month in which the wage base is crossed: $3.93 on $100 of tips.**
Law: IRC 45B(b)(1), 3111(a), (b).
Says: an employee with 100 hours at $5.15 and $100 of tips earns the employer $7.65 if all tips are under the wage base, $3.93 if $40 are, and $1.45 if none are. With 100 hours at $2.13 and $500 of tips, $302 of tips fill the gap and the credit is $15.15.
Why: the middle case can only be right if both rates are used, each on its own part. -/
theorem tipCredit_split : tipCredit.run [10000, 51500, 10000, 0, 10000] = 765 ∧ tipCredit.run [10000, 51500, 10000, 0, 4000] = 393 ∧ tipCredit.run [10000, 51500, 10000, 0, 0] = 145 ∧
    tipCredit.run [50000, 21300, 10000, 0, 50000] = 1515 := by decide +kernel

/-- **Health plan fee: average lives times the dollar rate of the plan year's end date.**
Law: IRC 4376; Notice 2025-61 ($3.47, $3.84) and the notice in Internal Revenue Bulletin 2026-48 ($4.05).
Says: the fee is the nearest cent to lives times rate for the chosen period; the rate rises from each period to the next; 100 lives in a plan year ending December 31, 2025 cost $384.
Why: the fee for calendar 2025 plans is due in July 2026, so two rates are in use at any time.
Limits: how the average is counted (three methods in the regulations) is outside the kernel. -/
theorem pcori_correct (x : Int) (n : Nat) (h : n < pcoriFee.items.length) :
    Nearest (pcoriFee.rule.run [x, n]) (x * (pcoriFee.items[n]).value) 1000000 ∧ pcoriFee.items.map Item.value = [3470000, 3840000, 4050000] ∧ pcoriFee.rule.run [10000, 1] = 38400 :=
  ⟨Rated.correct pcoriFee (by decide) x n h, by decide +kernel, by decide +kernel⟩

/-- **Misclassified worker: the rates printed in Publication 15 follow from the statute, and an excused missing form does not raise them.**
Law: IRC 3509(a) and (b) with 3101, 3102(f) and 3111; 3509(b)(1): the higher rates apply "unless such failure is due to reasonable cause and not willful neglect"; IRS Pub. 15 (2026), sec. 2: 7.44%, 1.74% and 0.18%, or 8.68%, 2.03% and 0.36%.
Says: if the Forms 1099 were filed or their absence is excused, the total is the nearest cent to 1.5% of pay, plus 7.44% up to the Social Security wage base, plus 1.74% of all pay, plus 0.18% of pay above $200,000. Otherwise the four rates are
3%, 8.68%, 2.03%, 0.36%. The second total is never lower than the first, and never more than twice the first plus one cent, which rounding can add (at 4 cents of pay the totals are 0 and 1 cent).
Why: the statute gives only fractions of other taxes; deriving the printed rates checks both documents. Filing a Form 1099 on time is worth the difference.
Limits: one worker, one year, pay up to $100 million. -/
theorem misclassified_correct (w f x : Int) (hw : 0 ≤ w) :
    (f = 1 ∨ x = 1 → Nearest (misclassified.run [w, f, x]) (w * 1500 + min w 18450000 * 7440 + w * 1740 + max 0 (w - 20000000) * 180) 100000) ∧
    (¬(f = 1 ∨ x = 1) → Nearest (misclassified.run [w, f, x]) (w * 3000 + min w 18450000 * 8680 + w * 2030 + max 0 (w - 20000000) * 360) 100000) ∧
    misclassified.run [w, 1, 0] ≤ misclassified.run [w, f, x] ∧ misclassified.run [w, f, x] ≤ 2 * misclassified.run [w, 1, 0] + 1 := by
  have e1 : ∀ x, misclassified.run [w, 1, x] = (w * (1500 + 1740) + min w 18450000 * 7440 + max 0 (w - 20000000) * 180 + 100000 / 2) / 100000 := fun _ => rfl
  have e : misclassified.run [w, f, x] = if f = 1 ∨ x = 1 then (w * (1500 + 1740) + min w 18450000 * 7440 + max 0 (w - 20000000) * 180 + 100000 / 2) / 100000
      else (w * (3000 + 2030) + min w 18450000 * 8680 + max 0 (w - 20000000) * 360 + 100000 / 2) / 100000 := by
    by_cases h1 : f = 1
    · subst h1; rw [e1]; simp
    · by_cases h2 : x = 1
      · subst h2
        have t : misclassified.run [w, f, 1] = (let l := if f = 1 then (1 : Int) else 1
          let i := if l = 1 then (1500 : Int) else 3000
          let s := if l = 1 then (20000 : Int) else 40000
          (w * (i + (1450 + 1450 * s / 100000)) + min w 18450000 * (6200 + 6200 * s / 100000) + max 0 (w - 20000000) * (900 * s / 100000) + 100000 / 2) / 100000) := rfl
        rw [t]; simp [h1]
      · have t : misclassified.run [w, f, x] = (let l := if f = 1 then (1 : Int) else x
          let i := if l = 1 then (1500 : Int) else 3000
          let s := if l = 1 then (20000 : Int) else 40000
          (w * (i + (1450 + 1450 * s / 100000)) + min w 18450000 * (6200 + 6200 * s / 100000) + max 0 (w - 20000000) * (900 * s / 100000) + 100000 / 2) / 100000) := rfl
        rw [t]; simp [h1, h2]
  rw [e, e1]; unfold Nearest
  by_cases h : f = 1 ∨ x = 1 <;> simp only [h, true_implies, not_true_eq_false, not_false_eq_true, false_implies, reduceIte, true_and] <;> omega

/-- **A missing Form 1099 with a good excuse: $1,068 on $10,000, not $1,371.**
Law: IRC 3509(b)(1).
Says: for pay of $10,000 the amounts are $1,068 with the forms, $1,068 without them but excused, and $1,371 otherwise.
Why: this rule once raised the rates whenever the forms were missing; a check of its theorem against the law found it. -/
theorem misclassified_excused : misclassified.run [1000000, 1, 0] = 106800 ∧ misclassified.run [1000000, 0, 1] = 106800 ∧ misclassified.run [1000000, 0, 0] = 137100 := by decide +kernel

/-- **The add-on tables are the yearly standard deduction divided by the pay periods, to the nearest ten cents.**
Law: Pub. 15-T (2026), Tables 1 and 2; Rev. Proc. 2025-32, sec. 4.14 ($16,100); Pub. 15-T Worksheet 1A line 1k ($4,300 for one old allowance).
Says: for 52, 26, 24, 12, 4, 2, 1 and 260 periods, all eight amounts of Table 2 are $16,100 / periods, and all eight of Table 1 are ($16,100 - $4,300) / periods, rounded to the nearest $0.10.
Why: sixteen printed amounts are explained by one number published elsewhere, so a typing error in any of them would fail the proof. -/
theorem alien_tables : ([52, 26, 24, 12, 4, 2, 1, 260].map fun n => 10 * halfUp.run [sdSingle.value, 10 * n]) = ([0, 1, 2, 3, 4, 5, 6, 7].map fun p => alienAddOn.run [p, 1, 1]) ∧
    ([52, 26, 24, 12, 4, 2, 1, 260].map fun n => 10 * halfUp.run [sdSingle.value - 430000, 10 * n]) = ([0, 1, 2, 3, 4, 5, 6, 7].map fun p => alienAddOn.run [p, 0, 1]) := by decide +kernel

/-- **What the add-on does: it cancels the standard deduction exactly.**
Law: Pub. 15-T (2026), section 1 schedules and line 1g ($8,600); IRC 63(c)(6)(B): no standard deduction for a nonresident alien.
Says: for an employee paid once a year who is single, the yearly schedule on wages plus the add-on less $8,600 is the income tax on the wages with no deduction at all.
Why: shows that the odd step of adding money that was never paid is the right amount, neither more nor less.
Limits: for shorter pay periods the add-on is rounded to ten cents, so equality holds to within that rounding. -/
theorem alien_cancels_deduction (w : Int) (hw : 0 ≤ w) : whStdSingle.run [w + alienAddOn.run [6, 1, 1] - 860000] = incomeSingle.run [w] := by
  rw [show alienAddOn.run [6, 1, 1] = 1610000 from by decide +kernel, income_single w hw, stdSingle_marginal]; unfold slice; omega

/-- **Only daily pay multiplies the add-on by the number of days.**
Law: Pub. 15-T (2026), Tables 1 and 2, last row: "each day of the payroll period".
Says: for the seven regular periods the days input has no effect; for daily or irregular pay the amount is the daily figure times the days.
Why: a leftover value in an unused field must not change a paycheck. -/
theorem alien_days (p f d d' : Int) : (p ≠ 7 → alienAddOn.run [p, f, d] = alienAddOn.run [p, f, d']) ∧ alienAddOn.run [7, 1, d] = 6190 * d ∧ alienAddOn.run [7, 0, d] = 4540 * d := by
  refine ⟨fun h => ?_, rfl, rfl⟩
  have e : ∀ x, alienAddOn.run [p, f, x] = (let y := if p = 7 then x else 1; let z := eval [p, f, x, y] (.ifEq (v 1) 0 (pickE (v 0) 0 nraOldFirst nraOldRest) (pickE (v 0) 0 nraNewFirst nraNewRest)); z * y) := fun _ => rfl
  have g : ∀ x y, eval [p, f, x, y] (.ifEq (v 1) 0 (pickE (v 0) 0 nraOldFirst nraOldRest) (pickE (v 0) 0 nraNewFirst nraNewRest)) =
      if f = 0 then pickV p 0 nraOldFirst nraOldRest else pickV p 0 nraNewFirst nraNewRest := by
    intro x y
    show (if f = 0 then eval [p, f, x, y] (pickE (v 0) 0 nraOldFirst nraOldRest) else eval [p, f, x, y] (pickE (v 0) 0 nraNewFirst nraNewRest)) = _
    rw [eval_pick, eval_pick]; rfl
  rw [e, e]; simp only [g, h, reduceIte]

/-- **Gambling winnings: 24% of everything once winnings less the bet pass $5,000.**
Law: IRC 3402(q)(1), (q)(3): "proceeds of more than $5,000"; 1(j)(2)(F).
Says: for a lottery ticket, the tax is the nearest cent to 24% of winnings less the bet if that is above $5,000, else zero. Any other bet also needs winnings of at least 300 times the bet.
Why: this is a cliff, not a bracket: one cent above $5,000 costs $1,200 of withholding on the whole amount.
Limits: slot machines, keno, bingo and winners under the withholding tax for foreign persons are conditions of the rule. Whether backup withholding applies instead is not decided here. -/
theorem gambling_correct (w b k : Int) (_ : 0 ≤ b) :
    Nearest (gambling.run [w, b, k]) (if 500000 < w - b ∧ (k = 0 ∨ 300 * b ≤ w - b) then (w - b) * 24000 else 0) 100000 := by
  show Nearest (if max 0 (w - b) ≤ 500000 then 0 else if b * (if k = 0 then 0 else 300) ≤ max 0 (w - b) then (max 0 (w - b) * 24000 + 100000 / 2) / 100000 else 0) _ _
  unfold Nearest
  by_cases h : k = 0
  · subst h; simp only [reduceIte, true_or, and_true]; split <;> (try split) <;> (try split) <;> omega
  · simp only [h, reduceIte, false_or]; split <;> (try split) <;> (try split) <;> omega

/-- **Identical bets are one bet: two tickets for $3,000 each are withheld on, two bets at 100 to 1 are not.**
Law: IRC 3402(q)(3); 26 CFR 31.3402(q)-1(c)(1)(iii)(A) "Amounts paid with respect to identical wagers are treated as paid with respect to a single wager"; example 10 of that regulation.
Says: two identical $10 lottery tickets that pay $3,000.01 each give $1,435.20 of withholding, and none if each is entered alone. The regulation's $15 and $40 bets on one horse, which pay $5,500 together, give none: $5,445 is less than 300 times $55.
Why: the two directions of the same trap. Entering one ticket at a time hides the first case; the second shows that adding bets also raises the odds test. -/
theorem gambling_identical : gambling.run [600002, 2000, 0] = 143520 ∧ gambling.run [300001, 1000, 0] = 0 ∧ gambling.run [550000, 5500, 1] = 0 := by decide +kernel

/-- **The gambling cliff at $5,000, and the bet rate is the fourth lowest rate in the tables.**
Law: IRC 3402(q)(3)(A); 1(j)(2)(F): "the fourth lowest rate of tax" is read into 3402(q)(1) in place of the third.
Says: $5,002 won on a $2 ticket: nothing withheld; one cent more: $1,200. The fourth rate in the 2026 single table is 24%, equal to the rate printed in Publication 505 and to the backup withholding rate.
Why: section 3402(q)(1) itself still says "third lowest", which would be 22%. The archived law and the publication are tied together here. -/
theorem gambling_edges : gambling.run [500200, 200, 0] = 0 ∧ gambling.run [500201, 200, 0] = 120000 ∧
    (inSingle.map (·.rate.value)).reverse[3]? = some gambRate.value ∧ gambRate.value = backupRate.value := by decide +kernel

theorem futaAdjust_eval (w s r p l : Int) : futaAdjust.run [w, s, r, p, l] =
    (let rem := max 0 (w * 5400 - (p * 100000 + s * max 0 (5400 - r))); halfUp.run [max 0 (rem * 10 - min rem (l * 100000) * 9), 1000000]) := rfl

/-- State credit still missing after timely payments, times 100,000 (lines 1 to 4 and 5a of the worksheet). -/
def futaMissing (w s r p : Int) : Int := max 0 (w * 5400 - (p * 100000 + s * max 0 (5400 - r)))
/-- **FUTA line 10: the state credit shrinks by tax not paid, and by only a tenth of tax paid late.**
Law: IRC 3302(a)(1), (a)(3) ("90 percent"), (b), (c)(1).
Says: let R be 5.4% of FUTA wages less state tax paid on time and less the credit for a low state rate, not below zero. The amount added to the tax is the nearest cent to R less 90% of the state tax paid late (counted up to R).
It is never negative, never more than 5.4% of wages, zero when the credit is earned in full, and smaller the more was paid.
Why: paying the state late costs a tenth, not paying at all costs everything; employers often assume the reverse.
Limits: one state; employers in several states add a Schedule A computation that is not covered. A bankruptcy trustee who paid late without fault gets 100% instead of 90% (3302(a)(5)); a condition of the rule excludes that case. -/
theorem futaAdjust_correct (w s r p l : Int) (hw : 0 ≤ w) (hs : 0 ≤ s) (hp : 0 ≤ p) (hl : 0 ≤ l) :
    Nearest (futaAdjust.run [w, s, r, p, l]) (futaMissing w s r p * 10 - min (futaMissing w s r p) (l * 100000) * 9) 1000000 ∧ 0 ≤ futaAdjust.run [w, s, r, p, l] ∧
    futaAdjust.run [w, s, r, p, l] ≤ halfUp.run [w * 5400, 100000] ∧ (futaMissing w s r p = 0 → futaAdjust.run [w, s, r, p, l] = 0) ∧
    futaAdjust.run [w, s, r, p + l, 0] ≤ futaAdjust.run [w, s, r, p, l] ∧ futaAdjust.run [w, s, r, p, l] ≤ futaAdjust.run [w, s, r, p, 0] := by
  have h1 : 0 ≤ s * max 0 (5400 - r) := Int.mul_nonneg hs (by omega)
  simp only [futaAdjust_eval, futaMissing]
  generalize s * max 0 (5400 - r) = c at *
  have hu : ∀ n d : Int, halfUp.run [n, d] = (n + d / 2) / d := fun _ _ => rfl
  simp only [hu]; unfold Nearest
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> omega

/-- **The IRS worksheet example for line 10 comes out to the cent.**
Law: Instructions for Form 940 (2026), Worksheet for line 10, example.
Says: $21,000 of FUTA wages, $8,000 of state wages at a 4.1% rate, $100 paid on time and $78 paid late give an adjustment of $859.80.
Why: official worked example. -/
theorem futa_irs_example : futaAdjust.run [2100000, 800000, 4100, 10000, 7800] = 85980 := by decide +kernel

/-- **Yearly FUTA tax lies between 0.6% and 6% of wages, and one worker at the wage base costs $42.**
Law: IRC 3301, 3302; Form 940 lines 8 to 12.
Says: whatever the state tax history, the tax is at least the nearest cent to 0.6% of FUTA wages and at most 6% (plus a cent of rounding, because the form rounds two lines). When all state tax was paid on time it equals the
paycheck rule `FutaTax` for the first $7,000 of one employee.
Why: gives the range of what a missed state payment can cost: ten times the normal tax.
Limits: no credit reduction state (Florida is none for 2026). -/
theorem futaYear_bounds (w s r p l k : Int) (hw : 0 ≤ w) (hs : 0 ≤ s) (hp : 0 ≤ p) (hl : 0 ≤ l) :
    Nearest (futaYear.run [w, s, r, p, l, 0]) (w * 600) 100000 ∧ futaYear.run [w, s, r, p, l, 0] ≤ futaYear.run [w, s, r, p, l, k] ∧
    100000 * futaYear.run [w, s, r, p, l, k] ≤ w * 6000 + 100000 ∧ (w ≤ 700000 → futaYear.run [w, s, r, p, l, 0] = futa.run [w, 0, 0]) := by
  have h := futaAdjust_correct w s r p l hw hs hp hl
  have e : ∀ k, futaYear.run [w, s, r, p, l, k] = (w * 600 + 100000 / 2) / 100000 + (if k = 0 then 0 else if k = 1 then (w * 5400 + 100000 / 2) / 100000 else futaAdjust.run [w, s, r, p, l]) := fun _ => rfl
  have h1 := h.2.1; have h2 : futaAdjust.run [w, s, r, p, l] ≤ (w * 5400 + 100000 / 2) / 100000 := h.2.2.1
  rw [e, e]; unfold Nearest
  refine ⟨?_, ?_, ?_, fun h7 => ?_⟩
  · simp only [reduceIte]; omega
  · simp only [reduceIte]; omega
  · omega
  · show _ = (min w (max 0 (700000 - 0)) * (6000 - (5400 - 0)) + 100000 / 2) / 100000
    simp only [reduceIte]; omega

/-- **Farm wages: $150 to the worker, or $2,500 for the farm, but not for the owner's child under 18.**
Law: IRC 3121(a)(8)(B)(i) ("$150 or more") and (ii) ("equal or exceed $2,500", with the hand-harvest exception), 3121(b)(3)(A); IRS Pub. 15 (2026), section 9: wages of "a child under 18 working on a farm that is a sole proprietorship or a partnership
in which each partner is a parent".
Says: wages count exactly when the worker is not such a child and either got at least $150, or the farm spent at least $2,500 and the worker is not an excepted hand-harvest worker.
Why: both edges are inclusive, and the hand-harvest exception switches off only the second test.
Limits: the child's wages still belong in the farm's total for the $2,500 test of other workers. -/
theorem farmTest_iff (w f h c : Int) : farmTest.run [w, f, h, c] = 1 ↔ c ≠ 1 ∧ (15000 ≤ w ∨ (h ≠ 1 ∧ 250000 ≤ f)) := by
  show (if c = 1 then (0 : Int) else if 15000 ≤ w then (1 : Int) else if h = 1 then 0 else if 250000 ≤ f then 1 else 0) = 1 ↔ _; omega

/-- **A child paid $200 on its parent's own farm is not covered.**
Law: IRC 3121(b)(3)(A).
Says: the flag is 0 for the child and 1 for anyone else with the same pay.
Why: this rule once answered 1, because it did not ask. -/
theorem farmTest_child : farmTest.run [20000, 20000, 0, 1] = 0 ∧ farmTest.run [20000, 20000, 0, 0] = 1 := by decide +kernel

/-- **Deposit schedule: above $50,000 in the lookback period, or $100,000 on any day.**
Law: 26 CFR 31.6302-1(b)(2), (b)(3), (c)(3); Pub. 15 (2026), sec. 11.
Says: an employer is semiweekly exactly when the lookback tax is above $50,000 or a $100,000 day occurred this year or last. The publication's Rose Co. example: $51,000 is semiweekly, $48,000 is monthly.
Why: $50,000.00 exactly is still monthly, while $100,000.00 exactly already triggers the other rule: the two edges go opposite ways. -/
theorem semiweekly_iff (l d : Int) : (semiweekly.run [l, d] = 1 ↔ 5000000 < l ∨ 10000000 ≤ d) ∧ semiweekly.run [5100000, 0] = 1 ∧ semiweekly.run [4800000, 0] = 0 := by
  refine ⟨?_, by decide +kernel, by decide +kernel⟩
  show (if 10000000 ≤ d then (1 : Int) else if l ≤ 5000000 then 0 else 1) = 1 ↔ _; omega

/-- **Next-day deposits and small quarters.**
Law: 26 CFR 31.6302-1(c)(3) and (d), example 4; (f)(4); IRS Pub. 15 (2026), sec. 11: after a day on which $100,000 is reached, tax will "stop accumulating at the end of that day and begin to accumulate anew on the next day".
Says: a next-day deposit is due exactly from $100,000 of tax built up since the deposit period began or, if later, since the day after the last day on which $100,000 was reached. The regulation's example: $115,000 on Monday is due the next
business day; $30,000 more on Tuesday is not, even if Monday's tax is still unpaid. Tax may be paid with the return exactly when this quarter's or last quarter's tax is under $2,500 and no next-day deposit arose.
Why: the $2,500 test looks at either of two quarters, so one good quarter protects the next. The first input used to ask for all undeposited tax of the period, which made Tuesday's $30,000 due at once; the third check of theorems against the
law found that. -/
theorem deposit_edges (a q p f : Int) : (nextDay.run [a] = 1 ↔ 10000000 ≤ a) ∧ (withReturn.run [q, p, f] = 1 ↔ f ≠ 1 ∧ (q < 250000 ∨ p < 250000)) ∧
    nextDay.run [11500000] = 1 ∧ nextDay.run [3000000] = 0 := by
  refine ⟨?_, ?_, by decide +kernel⟩
  · show (if 10000000 ≤ a then (1 : Int) else 0) = 1 ↔ _; omega
  · show (if f = 1 then (0 : Int) else if 250000 ≤ min q p then 0 else 1) = 1 ↔ _; omega

/-- **Allowed shortfall: $100 up to a $5,000 deposit, 2% above it.**
Law: 26 CFR 31.6302-1(f)(1)(i): "the greater of $100 or 2 percent".
Says: for a non-negative deposit the allowance is the larger of $100 and 2% to the nearest cent, and exactly $100 up to $5,000.
Why: finds the crossover that the regulation does not state. -/
theorem shortfall_correct (d : Int) : (∃ t, Nearest t (d * 2000) 100000 ∧ shortfall.rule.run [d] = max 10000 t) ∧ (d ≤ 500000 → shortfall.rule.run [d] = 10000) := by
  obtain ⟨t, h1, h2, _⟩ := AtLeast.correct shortfall d
  exact ⟨⟨t, h1, h2⟩, fun h => by show max 10000 ((d * 2000 + 100000 / 2) / 100000) = 10000; omega⟩

/-! ## Theorems: payments to foreign persons -/

/-- **Payments abroad: 30%, or the treaty rate if lower, 14% of a scholarship, or 4% for a foreign foundation.**
Law: IRC 1441(a), (b), 1442(a), 1443(b).
Says: the tax is the nearest cent to the payment times the rate that applies, and never more than 30%; a treaty rate typed too high has no effect, and a treaty rate has no effect unless a claim is on file.
Why: the payer is liable for tax not withheld, so the default must be the full 30%.
Limits: the source of the income and the exceptions of 1441(c), such as portfolio interest and income of a U.S. business, are conditions of the rule. Whether a treaty claim is valid is decided outside the kernel.
The 14% for a scholarship depends on who pays it (1441(b)(2)); a business that gives one to a student who is not working for a degree withholds 30%. That is a condition too. -/
theorem fdap_correct (p k r : Int) (hp : 0 ≤ p) :
    Nearest (fdap.run [p, k, r]) (p * (if k = 1 then min r 30000 else if k = 2 then 4000 else if k = 3 then 14000 else 30000)) 100000 ∧ 100000 * fdap.run [p, k, r] ≤ p * 30000 + 50000 := by
  have e : fdap.run [p, k, r] = halfUp.run [p * (if k = 1 then min r 30000 else if k = 2 then 4000 else if k = 3 then 14000 else 30000), 100000] := rfl
  have h := Int.mul_le_mul_of_nonneg_left (show (if k = 1 then min r 30000 else if k = 2 then 4000 else if k = 3 then 14000 else 30000) ≤ (30000 : Int) by omega) hp
  rw [e]; refine ⟨halfUp_nearest _ _ (by decide), ?_⟩
  generalize p * (if k = 1 then min r 30000 else if k = 2 then 4000 else if k = 3 then 14000 else 30000) = x at *
  show 100000 * ((x + 100000 / 2) / 100000) ≤ _; omega

/-- **Real estate bought from a foreign seller: 15%, with two cliffs for a home.**
Law: IRC 1445(a), (b)(5), (c)(4); 26 CFR 1.1445-1(b)(3) (sellers of whom only some are foreign).
Says: in an ordinary sale the tax is the nearest cent to 15% of the price, less the part of sellers who are not foreign; for the buyer's own home it is zero up to $300,000 and 10% up to $1,000,000. One cent above $300,000 costs $30,000, one cent above $1,000,000 raises the tax from
$100,000 to $150,000. Which rate applies depends on the whole price, also when only a part is taxed.
Why: the lower rates apply to the whole price, not to a slice, and the buyer is liable for a shortfall. The theorem once covered every sale, although a foreclosure follows its own rule; see `firpta_foreclosure`. -/
theorem firpta_correct (p h d o : Int) :
    Nearest (firpta.run [p, h, d, 0, o]) (max 0 (p - d) * (if h = 1 then (if p ≤ 30000000 then 0 else if p ≤ 100000000 then 10000 else 15000) else 15000)) 100000 ∧
    firpta.run [30000000, 1, 0, 0, 0] = 0 ∧ firpta.run [30000001, 1, 0, 0, 0] = 3000000 ∧ firpta.run [100000000, 1, 0, 0, 0] = 10000000 ∧ firpta.run [100000001, 1, 0, 0, 0] = 15000000 :=
  ⟨halfUp_nearest _ 100000 (by decide), by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- **In a foreclosure the buyer withholds at most what the former owner gets.**
Law: 26 CFR 1.1445-2(d)(3)(i)(A): "the lesser of" the ordinary amount and "the entire amount, if any, determined by a court or trustee with jurisdiction over the matter, that accrues to the debtor/transferor"; "If the alternative amount is zero, no withholding is required"; (B): a deed in lieu
of foreclosure.
Says: in a foreclosure sale the tax is the smaller of the ordinary tax and the amount for the former owner, and for a deed in lieu of foreclosure it is zero. A property sold for $500,000 in a foreclosure: nothing is withheld if the former owner gets nothing, $20,000 if they get $20,000, and
$75,000 if they get $90,000. The same price in an ordinary sale: $75,000. If a foreign and a domestic seller own half each: $37,500.
Why: the rule gave $75,000 in every one of these cases. After a foreclosure the money goes to the lender, and the buyer would have paid the tax twice, once to the lender and once to the IRS.
Limits: the notices to the court and the IRS, that the lender is the only secured one, that nobody gets money, and that the sale is not a way around the tax are conditions of the rule. -/
theorem firpta_foreclosure (p h d o : Int) :
    firpta.run [p, h, d, 1, o] = min (firpta.run [p, h, d, 0, 0]) o ∧ firpta.run [p, h, d, 2, o] = 0 ∧
    firpta.run [50000000, 0, 0, 1, 0] = 0 ∧ firpta.run [50000000, 0, 0, 1, 2000000] = 2000000 ∧ firpta.run [50000000, 0, 0, 1, 9000000] = 7500000 ∧
    firpta.run [50000000, 0, 0, 0, 0] = 7500000 ∧ firpta.run [50000000, 0, 25000000, 0, 0] = 3750000 :=
  ⟨rfl, rfl, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- **Foreign partners: 37% or 21% of income, 10% of a sale price, and the 37% is the top rate of the tables.**
Law: IRC 1446(b)(2) ("the highest rate of tax specified in section 1" or in section 11), 1446(f)(1); Pub. 515 (2026).
Says: the tax on income is the nearest cent to the partner's share times the rate for the kind of partner, and the tax on a sale the nearest cent to 10% of the amount realized. The published 37% equals the first (highest) row of all four 2026 rate tables, and
the corporate rate is the constant used for corporations themselves.
Why: the statute names a rate only by reference, so the proof connects the publication to the tables. Income and a sale are two rules because different people withhold, on different amounts, under different conditions.
Limits: a lower rate for documented types of income, and the exceptions for a sale (affidavit, no U.S. business gain, reduced amount), are conditions of the two rules. -/
theorem partner_correct (x : Int) (n : Nat) (h : n < partner.items.length) :
    Nearest (partner.rule.run [x, n]) (x * (partner.items[n]).value) 100000 ∧ partner.items.map Item.value = [37000, 21000] ∧ Nearest (interestSale.rule.run [x]) (x * 10000) 100000 ∧
    ([inSingle, inMfj, inHoh, inMfs].all fun t => (t.map (·.rate.value)).foldl max 0 = partnerHigh.value) = true :=
  ⟨Rated.correct partner (by decide) x n h, by decide +kernel, Flat.correct interestSale x, by decide +kernel⟩

def businessRules : List Rule :=
  [additionalMedicareLiability, netInvestment, ordinaryScaled, withGains, amtExcess, individualAmt, qbiFull, builtInRecognized, builtInCarry, builtInTax, excessPassive, passiveTax, camtTest, camt, beatTest, beat,
   bonus, excessLoss, ubit, tipCredit, pcoriFee.rule, misclassified, alienAddOn, gambling, futaAdjust, futaYear, farmTest, semiweekly, nextDay, withReturn, shortfall.rule, fdap, firpta, partner.rule, interestSale.rule]
def businessParams : List Param :=
  [addMedJoint, addMedOther, niitRate, niitJoint, niitOther, niitEstate, gainRate15, gainRate20, zeroMfj, midMfj, zeroMfs, midMfs, zeroHoh, midHoh, zeroSingle, midSingle,
   amtExMfj, amtExSingle, amtExMfs, amtHighMfs, amtHighOther, amtOutMfj, amtOutSingle, amtOutMfs, amtLow, amtHigh, amtPhase, qbiWage50, qbiWage25, qbiProperty, qbiWidth, qbiWidthJoint,
   passiveShare, camtRate, camtFrom, camtForeign, beatRate, beatBank, beatCredits, beatReceipts, beatShare, beatShareBank, bonusRate, eblOther, eblJoint, ubitFree, tipWageFood, tipWageBeauty,
   misIncome, misShare, misIncomeHigh, misShareHigh, gambRate, gambFrom, gambTimes, futaLate, farmWorker, farmGroup, lookback, nextDayFrom, smallQuarter, shortRate, shortLeast, fdapRate, fdapCharity, fdapScholar,
   firptaRate, firptaHome, firptaFree, firptaMid, partnerHigh, partnerSale] ++
  (pcoriFee.items ++ (nraOldFirst :: nraOldRest) ++ (nraNewFirst :: nraNewRest)).flatMap Item.params

example : businessRules.all (·.safe) = true := by decide +kernel

end TaxKernel.Federal
