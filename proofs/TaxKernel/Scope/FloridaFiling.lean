import TaxKernel.Common
/-! Conditions of the rules in `Florida/Filing.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
/-- A condition quoted from another archived Florida document. -/
private def doc (file text cite quote : String) : Condition := ⟨text, cite, "florida/" ++ file, quote⟩

private def declared : Condition := fla "220" "At the start of the tax year the company could expect to owe more than $2,500 of Florida corporate income tax for the year" "s. 220.24(1)"
  "if the amount payable as estimated tax can reasonably be expected to be more than $2,500."
private def unamended : Condition := fla "220" "The company has not changed its declaration of estimated tax during the year" "s. 220.33(6)" "remaining installments, if any, shall be ratably increased or decreased"
private def fullYear : Condition := fla "220" "The tax year has 12 months" "s. 220.34(2)(f)" "taxable years of less than 12 months"
private def noException : Condition :=
  ⟨"The estimated tax worksheet shows payments through this due date below the installment schedule for the smaller of 90% of final tax and prior-year tax recalculated at current rates.", "Fla. Stat. § 220.34(2)(d)", "florida/statutes/txt/ch220.txt", "(d) No penalty or interest for underpayment of any installment of estimated tax may be imposed if the total amount of all such payments made on or before the last date prescribed for the payment of such installment equals or exceeds the amount which would have been required to be paid on or before such date if the estimated tax were the lesser amount of: 1. An amount equal to the tax computed at the rates applicable to the taxable year, but otherwise on the basis of the facts shown on the return for, and the law applicable to, the preceding taxable year; or 2. An amount equal to 90 percent of the tax finally due for the taxable year. (e) For purposes of paragraphs (b) and (d), the term “tax” means the excess of the tax imposed by this code over all amounts properly credited against such tax for the taxable year."⟩
private def corporateReturn : List Condition :=
  [fla "220" "A Florida corporate return, or a notice of a federal change, was filed after its due date, counting any extension" "s. 220.801(1) and (4)"
     "failure to file any tax return required under this chapter on the date prescribed therefor, including any extensions",
   doc "rules/12C-1.022.txt" "The company files its own Florida return. If it files Form 1120-S, that return shows federal income tax due." "Rule 12C-1.022, F.A.C."
     "except for taxable years when they are liable for the federal tax"]
private def equipmentReturn : Condition := fla "193" "The equipment return deadline on the appraiser’s notice has passed, including any extension, with no filing waiver" "ss. 193.062, 196.183(3)"
  "Tangible personal property—April 1"
private def ordinaryBill : List Condition :=
  [fla "197" "The tax is on the county's tax roll, is paid to the county tax collector before it is delinquent, and is not paid by the instalment plan" "s. 197.162(1)"
     "assessed on the county tax rolls and collected by the county tax collector",
   fla "197" "The whole bill is paid at once, not a part of it" "s. 197.374" "partial payment is not eligible"]

def floridaFiling : List (String × List Condition) :=
  [("FloridaInterest",
     [doc "rules/12-3.0015.txt" "This is a late payment to Florida Revenue, not a refund or corporate income tax" "Rule 12-3.0015(1)-(2), F.A.C."
        "except those taxes imposed by chapter 220, F.S. The interest rate provisions of Rule 12C-1.343, F.A.C., apply to the taxes imposed by Chapter 220, F.S. (2)(a) The interest rate will be determined pursuant to Section 213.235, F.S., for tax payment deficiencies",
      doc "rules/12-3.0015.txt" "All days entered fall in the selected rate period" "Rule 12-3.0015(4), F.A.C." "subject to change on January 1st and July 1st of each year",
      whenInput "taxKind" [1] <| fla "443" "The days entered belong to one calendar month of unpaid reemployment contributions or reimbursements" "s. 443.141(1)(a)"
        "Contributions or reimbursements unpaid on the date due bear interest at the rate of 1 percent per month through December 31, 2014. Beginning January 1, 2015, the interest rate shall be calculated in accordance with s. 213.235, except that the rate of interest may not exceed 1 percent per month",
      whenInput "taxKind" [4] <| doc "pubs/TIP_26ADM-06.txt" "The notice names a tax or fee in the TIP 26ADM-06 list below other than reemployment or corporate income tax" "TIP 26ADM-06"
        "Interest applies to the following taxes and fees: • Aviation fuel taxes • Gross receipts tax on dry-cleaning • Communications services tax facilities • Corporate income tax • Gross receipts tax on utility services • Documentary stamp tax (including • Insurance premium tax and related surtaxes) taxes and levies • Estate tax • Intangible personal property taxes • Lead-acid battery and waste tire fees • Local option convention • Motor vehicle warranty fees development taxes • Prepaid wireless fee • Local option food and beverage • Pollutants taxes taxes • Reemployment tax • Local option tourist development and • Rental car surcharge tourist impact taxes • Sales and use tax (including • Miami-Dade County Lake Belt Area discretionary sales surtax) fees • Severance taxes • Motor fuel and diesel fuel taxes"]),
   ("FloridaCollectionFee",
     [fla "213" "The debt comes from a return not filed on time, or from reported or audited tax not paid on time, for a tax the Department of Revenue administers" "s. 213.24(3)(a)" "Timely file a complete return",
      fla "213" "The full amount was not paid within 90 days after the first notice" "s. 213.24(3)(b)" "within 90 days following initial notification of the collection event",
      fla "213" "The department has not waived or reduced the fee because of extraordinary circumstances" "s. 213.24(3)(b)" "may waive or reduce the fee"]),
   ("FloridaCorporateUnderpayment", [declared, unamended, fullYear]),
   ("FloridaEstimatedTaxPenalty", [declared, noException, fullYear]),
   ("FloridaEstimatedTaxInterest", [declared, noException, fullYear]),
   ("FloridaCorporateLatePenaltyOnTax", corporateReturn ++ [fla "220" "Tax is still due with the return after timely payments and credits" "s. 220.801(1)" "amount of tax due with such return"]),
   ("FloridaCorporateLatePenalty", corporateReturn ++
     [fla "220" "Tax is due with the return, or the corporation must also file a federal income tax return for the year" "s. 220.801(2)" "also are required to file a federal income tax return"]),
   ("FloridaReemploymentLatePenalty",
     [fla "443" "A quarterly reemployment tax report was filed after its due date or is still missing; a late payment alone does not count" "s. 443.141(1)(b)1."
        "fails to file any report required by the Department of Commerce or its tax collection service provider",
      fla "443" "The state has not accepted a good reason for the late report" "s. 443.141(1)(b)1." "has good reason for failing to file"]),
   ("FloridaLeasedWorkerReemploymentTax",
     [fla "443" "The employer is an employee leasing company with a valid Florida licence, and the worker is supplied to a client under contract" "s. 443.1216(1)(a)2." "valid and active license under chapter 468",
      fla "443" "The leasing company reports under its own number, or it chose the client method for all clients in writing and on time" "s. 443.1216(1)(a)2." "30 days after the date the license is granted",
      doc "pubs/rt6n.txt" "This is one paycheck. The quarterly RT-6 uses the total on line 4." "Form RT-6N" "Multiply Line 4 by tax rate",
      doc "pubs/rt6n.txt" "My annual wage ledger follows the $7,000 per employee wage base on Form RT-6N." "Form RT-6N, line 12b" "Only the first $7,000 paid to each"]),
   ("FloridaStampTaxLatePenalty",
    [⟨"A return or payment was late, or the audit or recording record shows a stamp tax shortfall.", "Fla. Stat. § 201.17(2)", "florida/statutes/txt/ch201.txt", "(2) If any document, instrument, or paper upon which the tax under this chapter is imposed, upon audit or at time of recordation, does not show the proper amount of tax paid, or if the tax imposed by this chapter on any document, instrument, or paper is not timely reported and paid as required by s. 201.133, the person or persons liable for the tax upon the document, instrument, or paper shall be subject to:"⟩,
     ⟨"The audit or penalty notice does not allege fraud.", "Fla. Stat. § 201.17(2)(b)", "florida/statutes/txt/ch201.txt", "If it is determined by clear and convincing evidence that any part of a deficiency is due to fraud, there shall be added to the tax as a civil penalty, in lieu of the aforementioned penalty under this paragraph, an amount equal to 200 percent of the deficiency."⟩,
     ⟨"There is no settlement or compromise of this penalty on the department notice.", "Fla. Stat. § 201.17(3)", "florida/statutes/txt/ch201.txt", "(3) The department may settle or compromise any interest or penalties pursuant to s. 213.21."⟩]),
   ("FloridaGrossReceiptsLatePenalty",
     [fla "203" "Gross receipts tax on utility services was neither reported nor paid on time" "s. 203.01(2)(a)" "fails to timely report and pay any tax imposed on gross receipts from utility services"]),
   ("FloridaNonHomesteadAssessedValue",
     [⟨"The ownership answer includes all transfers since the last assessment at market value, adding company interests across years.", "Fla. Stat. § 193.1554(5), 193.1555(5)", "florida/statutes/txt/ch193.txt", "(5) Except as provided in this subsection, property assessed under this section shall be assessed at just value as of January 1 of the year following a qualifying improvement or change of ownership or control. Thereafter, the annual changes in the assessed value of the property are subject to the limitations in subsections (3) and (4). For the purpose of this section: (a) A qualifying improvement means any substantially completed improvement that increases the just value of the property by at least 25 percent. (b) A change of ownership or control means any sale, foreclosure, transfer of legal title or beneficial title in equity to any person, or the cumulative transfer of control or of more than 50 percent of the ownership of the legal entity that owned the property when it was most recently assessed at just value, except as provided in this subsection. There is no change of ownership if: 1. The transfer of title is to correct an error. 2. The transfer is between legal and equitable title. 3. For a publicly traded company, the cumulative transfer of more than 50 percent of the ownership of the entity that owns the property occurs through the buying and selling of shares of the company on a public exchange. This exception does not apply to a transfer made through a merger with or acquisition by another company, including acquisition by acquiring outstanding shares of the company."⟩,
      fla "193" "The property is not a homestead, is not valued under another special limit such as for farmland, and was already assessed as property of this kind last year" "ss. 193.1554(1) and (2), 193.1555(1) and (2)"
        "nine or fewer dwelling units, including vacant property zoned and platted for residential use"]),
   ("FloridaTangiblePropertyTax",
     [fla "192" "The value on the property appraiser’s equipment schedule covers only business equipment, without inventory, licensed vehicles, household goods and mobile homes" "ss. 192.001(11)(d), 196.183(6), 196.185" "capable of manual possession and whose chief value is intrinsic",
      fla "196" "The equipment is at one site where the business operates; vending machines, leased equipment and similar items at many places share one exemption" "s. 196.183(1)" "based on the proportion of just value"]),
   ("FloridaTangibleNoReturnPenalty", [equipmentReturn, fla "193" "No return for that year has been filed until now" "s. 193.072(1)(a)" "no return is filed"]),
   ("FloridaTangibleLatePenalty",
     [equipmentReturn, fla "193" "The property appraiser has not waived or reduced the penalty for good cause" "s. 193.072(4)" "not intentional or made with the intent to evade"]),
   ("FloridaPropertyDiscountRate", ordinaryBill),
   ("FloridaPropertyTaxPayment", ordinaryBill),
   ("FloridaPropertyInstallment",
     [fla "197" "The tax on this notice is estimated to be more than $100" "s. 197.222(1)" "taxes estimated to be more than $100",
      fla "197" "The owner applied to the tax collector by April 30, or is still in the plan from an earlier year, and made the first payment by July 31" "s. 197.222(1) and (2)" "on or before April 30"]),
   ("FloridaPropertyDelinquencyInterest",
     [fla "197" "I used the later of April 1 after assessment and the day after 60 days from mailing the original bill" "s. 197.333"
        "on April 1 following the year in which they are assessed or immediately after 60 days have expired from the mailing of the original tax notice, whichever is later",
      fla "197" "For delivery to the designated office, I extended a Saturday, Sunday or legal holiday deadline through the next working day, even at zero discount" "s. 197.162(4)"
        "the discount period, including the zero percent period, extends to the next working day, if payment is delivered to the designated collection office of the tax collector",
      doc "rules/12D-13.002.txt" "Neither the postmark nor the county electronic receipt shows payment before delinquency" "Rule 12D-13.002(1)(a)-(b), F.A.C."
        "postmarked or electronically submitted to the tax collector’s designated system before the date of delinquency are not delinquent",
      whenInput "kind" [0] <| fla "197" "For real property: no tax certificate for this tax has been sold yet" "s. 197.172(1)" "18 percent per year from the date of delinquency until a certificate is sold",
      whenInput "kind" [1] <| fla "197" "The county collector’s current delinquency notice still lists this personal property debt as outstanding" "s. 197.172(3)" "18 percent per year from the date of delinquency until paid or barred"]),
   ("FloridaAnnualReportFee",
     [fla "607" "The business is registered with the Florida Division of Corporations and owes its regular annual report for this year" "s. 607.193(1)" "authorized to transact business in this state and is required to file an annual report",
      fla "607" "The business was not dissolved or revoked for a missing report and is not paying a reinstatement fee" "s. 607.193(2)(b)" "subsequently applied for reinstatement and paid the applicable reinstatement fee"])]
end TaxKernel.Scope
