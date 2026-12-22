import TaxKernel.Common
/-! Conditions of the rules in `Federal/Penalties.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel

private def noExcuse (sec cite quote : String) : Condition :=
  ircIf "The IRS has not accepted a reasonable cause for the failure" sec cite quote
private def lateExcuse : Condition :=
  noExcuse "6651" "6651(a)" "unless it is shown that such failure is due to reasonable cause and not due to willful neglect"
private def corporateOrdinary : Condition :=
  ircIf "The corporation does not use the method for income that comes unevenly over the year, which can lower an installment" "6655" "6655(e)"
    "the annualized income installment (or, if lesser, the adjusted seasonal installment)"
private def notFarmer : Condition :=
  ircIf "The owner is not a farmer or fisherman, that is, less than two thirds of gross income of this and last year comes from farming or fishing" "6654" "6654(i)" "by substituting “66⅔ percent” for “90 percent”"

def federalPenalties : List (String × List Condition) :=
  [("LateReturnPenalty",
    [lateExcuse,
     ircIf "The return was not left unfiled in order to cheat; for fraud the penalty is three times as high" "6651" "6651(f)" "If any failure to file any return is fraudulent",
     ircIf "In the first five months late, the late payment penalty ran at its normal rate of 0.5% a month" "6651" "6651(c)(1), (d), (h)" "shall be reduced by the amount of the addition under paragraph (2) of subsection (a)"]),
   ("LatePaymentPenalty",
    [lateExcuse,
     ircIf "The unpaid tax is the amount after credits, and it stayed the same in all months entered. If part was paid in between, compute each part by itself" "6651" "6651(b)(2), (c)(2)"
       "paid on or before the beginning of such month",
     ircIf "Months at the higher rate begin 10 days after the IRS notice of intent to levy, or on the day of a demand for immediate payment" "6651" "6651(d)(2)"
       "the day on which notice and demand for immediate payment is given under the last sentence of section 6331(a).",
     ircIf "The tax is not an estimated tax installment, which has a penalty of its own" "6651" "6651(e)" "This section shall not apply to any failure to pay any estimated tax"]),
   ("CorporateEstimatedInstallment",
    [corporateOrdinary,
     ircIf "The tax of each year is the income tax, minimum tax and base erosion tax together, less the credits" "6655" "6655(g)(1)" "the credits against tax provided by part IV of subchapter A of chapter 1.",
     ircIf "The answer about $1,000,000 of income counts a predecessor, looks at each of the last three years without losses carried from other years, and shares the $1,000,000 among companies under common control" "6655" "6655(g)(2)"
       "had taxable income of $1,000,000 or more for any taxable year during the testing period"]),
   ("OwnerEstimatedTaxRequired", [notFarmer]),
   ("OwnerEstimatedInstallment",
    [notFarmer,
     ircIf "The owner does not use the method for income that comes unevenly over the year, which can lower an installment" "6654" "6654(d)(2)" "the amount of such required installment shall be the annualized income installment",
     ircIf "The owner is not a nonresident alien without wages subject to withholding, who pays in three installments" "6654" "6654(j)" "There shall be 3 required installments for the taxable year."]),
   ("IrsInterestRate",
    [ircIf "The rate for a large corporate underpayment is chosen only for a C corporation that owes more than $100,000 for one period, and only from the 30th day after the first IRS letter or notice that proposes the tax" "6621"
       "6621(c)(2), (3)" "if the amount of such underpayment for such period exceeds $100,000"]),
   ("LatePassThroughReturn",
    [noExcuse "6698" "6698(a), 6699(a)" "unless it is shown that such failure is due to reasonable cause",
     ircIf "The return was required, and it came after the due date with any extension, or lacked required information" "6698" "6698(a)(1), (2)"
       "(determined with regard to any extension of time for filing), or (2) files a return or a report which fails to show the information required"]),
   ("InformationReturnPenalty",
    [noExcuse "6724" "6724(a)" "such failure is due to reasonable cause and not to willful neglect",
     ircIf "The counts are for one kind of failure only: either returns to the government, or copies for the payees. Compute the other kind by itself" "6722" "6722(a)"
       "any failure to include all of the information required to be shown on a payee statement or the inclusion of incorrect information",
     ircIf "The counts leave out returns whose only errors are amounts wrong by $100 or less, or by $25 or less for tax withheld, unless the payee asked for a correction" "6721" "6721(c)(3), 6722(c)(3)"
       "no single amount in error differs from the correct amount by more than $100"]),
   ("IntentionalInformationReturnPenalty",
    [ircIf "The failure was on purpose: the business knew of the duty, or did not care, and did not file or gave wrong information" "6721" "6721(e)"
       "due to intentional disregard of the filing requirement (or the correct information reporting requirement)"])]

end TaxKernel.Scope
