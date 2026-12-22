import TaxKernel.Federal.Business
import TaxKernel.Federal.Penalties
import TaxKernel.Federal.Return
import TaxKernel.Federal.Special
/-!
# Official examples for rules of other files

Worked examples that the Treasury prints in its regulations, for rules on S corporations, withholding, deposits, estimated tax and retirement plans. The inputs and the result of each are copied from the regulation and never from our program.
An example is used only if the amounts on which its result depends are the same in the law of today. Examples for all other rules stand in the file of the rule.
-/
namespace TaxKernel.OfficialExamples
open TaxKernel Federal

/-- **Official example: of $20,000 built-in gain, $9,600 is taxed now and $10,400 next year.**
Law: 26 CFR 1.1374-2(e) (federal/cfr/t26/part1.txt): "a net unrealized built-in gain of $50,000", "a pre-limitation amount of $20,000", "a taxable income limitation of $9,600"; "X's net recognized built-in gain for 1996 is $9,600, because that is the least of the three amounts"; "a recognized built-in gain
carryover to 1997 of $10,400".
Says: the two rules give $9,600 and $10,400, and together they are the $20,000.
Why: the inputs and both results are copied from the regulation. It is the case in which taxable income is the least of the three limits. -/
theorem builtIn_official :
    builtInRecognized.run [5000000, 0, 2000000, 960000] = 960000 ∧ builtInCarry.run [5000000, 0, 2000000, 960000] = 1040000 := by decide +kernel

/-- **Official example: excess net passive income of $45,000, and of $150 when taxable income is not lower.**
Law: 26 CFR 1.1375-1(f), Examples 1 and 2 (federal/cfr/t26/part1.txt): "total gross receipts of $200,000, passive investment income of $100,000", $10,000 of expenses, "The amount of excess net passive investment income is $45,000 ($90,000 × (50,000 / 100,000))"; "tax-exempt income of $400, its only
passive income, gross receipts of $1,000 and taxable income of $250", "excess net income for the taxable year would total $150".
Says: the first example gives $45,000 for every taxable income of at least $45,000. The second gives $150.
Why: the inputs and results are copied from the regulation. The second example shows that income free of tax still counts as passive income here.
Limits: the first example does not print the taxable income. The law caps the result at taxable income, so the theorem says from which taxable income on the printed amount holds. -/
theorem passive_official (t : Int) (h : 4500000 ≤ t) :
    excessPassive.run [20000000, 10000000, 9000000, t, 0] = 4500000 ∧ excessPassive.run [100000, 40000, 40000, 25000, 0] = 15000 := by
  refine ⟨?_, by decide +kernel⟩
  have e : excessPassive.run [20000000, 10000000, 9000000, t, 0] = min (max 0 t) 4500000 := rfl
  rw [e]; omega

/-- **Official example: 3.8% of $20,000 is $760.**
Law: 26 CFR 1.1411-2(b)(2) (federal/cfr/t26/part1.txt): an unmarried person with income of "$190,000, which includes $50,000 of net investment income" has "a zero tax"; with income of "$220,000, which includes $50,000 of net investment income, then the individual has a section 1411 tax of $760".
Says: the rule gives nothing in the first year and $760 in the second.
Why: the inputs and results are copied from the regulation. In the second year the income above $200,000 is less than the investment income, so the smaller amount is taxed. -/
theorem netInvestment_official : netInvestment.run [5000000, 19000000, 0] = 0 ∧ netInvestment.run [5000000, 22000000, 0] = 76000 := by decide +kernel

/-- **Official example: $4,600,000 for a fuel station is deducted in full.**
Law: 26 CFR 1.168(k)-2(b)(5)(viii)(E), Example 5 (federal/cfr/t26/part1.txt): "total expenditures of $4,600,000 qualify for the 100-percent additional first year depreciation deduction".
Says: with a cost of $3,000,000 + $1,600,000 and nothing deducted under section 179, the rule deducts $4,600,000.
Why: the inputs and the result are copied from the regulation.
Limits: the example is about property placed in service in 2019. The rate of 100 percent went down after 2022 and came back for property acquired after January 19, 2025, which is a condition of the rule. -/
theorem bonus_official : bonus.run [300000000 + 160000000, 0] = 460000000 := by decide +kernel

/-- **Official example: when no tax is withheld from a winning bet.**
Law: 26 CFR 31.3402(q)-1(f), Examples 1, 11, 12 and 13 (federal/cfr/t26/part31.txt): a $1 lottery ticket that wins $5,001: "the proceeds of the wager ($5,001—$1) are not greater than $5,000"; $8,000 won on bets of $2,000 at jai alai: "the proceeds from the wager are not at least 300 times as great as the amount
wagered"; $5,040 won on $120 at the dog track: "which is below the section 3402(q) withholding threshold"; $5,020 won on a $12 bet: "the amount of the proceeds of $5,008 ($5,020 − $12) is greater than $5,000 and is at least 300 times as great as the amount wagered".
Says: nothing is withheld in the first three cases. In the fourth, tax is withheld.
Why: the inputs and the answers are copied from the regulation. Two cases fail the $5,000 test only because the bet is subtracted first, and one fails the test of 300 times.
Limits: the amounts that the regulation prints for the taxed cases use 20 and 25 percent. The rate is 24 percent today, so for the fourth case only the answer is compared and not the amount. -/
theorem gambling_official :
    gambling.run [500100, 100, 0] = 0 ∧ gambling.run [800000, 200000, 1] = 0 ∧ gambling.run [504000, 12000, 1] = 0 ∧ 0 < gambling.run [502000, 1200, 1] := by decide +kernel

/-- **Official example: who deposits payroll tax monthly, semiweekly or on the next day.**
Law: 26 CFR 31.6302-1(d), Examples 1 to 4 (federal/cfr/t26/part31.txt): "A reported aggregate employment tax liabilities of $42,000", "A is a monthly depositor for the entire calendar year"; "B reported aggregate employment tax liabilities of $88,000", "B is a semi-weekly depositor"; "Employer C accumulates $110,000 in
employment taxes", "must be satisfied by the next business day" and "C becomes subject to that rule as of January 11"; D owes $115,000 on Monday and "an additional and separate deposit obligation of $30,000" on Tuesday.
Says: $42,000 in the lookback period makes a monthly depositor and $88,000 a semiweekly one. $110,000 on one day is due on the next business day, and makes the employer a semiweekly depositor whatever the lookback period shows. $115,000 is due on the next day; the later $30,000 is not.
Why: the inputs and answers are copied from the regulation. The last case shows that the count starts again after a next-day deposit. -/
theorem deposits_official (lookbackTax : Int) :
    semiweekly.run [4200000, 0] = 0 ∧ semiweekly.run [8800000, 0] = 1 ∧ nextDay.run [11000000] = 1 ∧ semiweekly.run [lookbackTax, 11000000] = 1 ∧
    nextDay.run [11500000] = 1 ∧ nextDay.run [3000000] = 0 := by
  refine ⟨by decide +kernel, by decide +kernel, by decide +kernel, rfl, by decide +kernel, by decide +kernel⟩

/-- **Official example: a corporation's four installments, small and large.**
Law: 26 CFR 1.6655-1(j), Example 2, and 1.6655-3(e) (federal/cfr/t26/part1.txt). Small: tax of $70,000 after $90,000 the year before, "Amount of estimated tax required to be paid on or before each installment date (25% of $70,000) = $17,500". Large: tax of $1,152,600 after $652,800, first installment
"(25% of $652,800) = $163,200", second "(25% of $1,152,600 plus the recapture amount under section 6655(d)(2)(B) of $124,950", "= $413,100", third and fourth "(25% of $1,152,600) = $288,150".
Says: a corporation whose income was always under $1,000,000 owes $17,500 on each of the four dates. A corporation with $1,000,000 or more in one of the last three years owes $163,200, $413,100, $288,150 and $288,150.
Why: the inputs and results are copied from the regulation. In the large case the first installment may use last year's lower tax, and the second makes up for it.
Limits: the regulation says of the first corporation only that it is not large, and prints no income; the theorem covers every income under the limit. For the second it prints monthly incomes that add up to $1,920,000 for 2008. The regulation's own second method, for seasonal income, is not covered by the rule. -/
theorem installments_official (income large : Int) (h : income < 100000000) (hl : 100000000 ≤ large) :
    [1, 2, 3, 4].map (fun n => corpInstallment.run [7000000, 9000000, 1, income, n]) = [1750000, 1750000, 1750000, 1750000] ∧
    [1, 2, 3, 4].map (fun n => corpInstallment.run [115260000, 65280000, 1, large, n]) = [16320000, 41310000, 28815000, 28815000] := by
  have a : ¬ 100000000 ≤ income := by omega
  simp only [List.map, corpInstallment_eval, a, hl, reduceIte]
  exact ⟨by decide +kernel, by decide +kernel⟩

/-- **Official example: $37 for a foreign partner's $100.**
Law: 26 CFR 1.1446-3(e)(4)(i), Example 1 (federal/cfr/t26/part1.txt): "$100 of ECTI allocated to B", a nonresident alien; "$9.25 (.25 × ($100 × .37))" for each of the four installments; "PRS was required to have paid 1446 tax of $37".
Says: the rule gives $37 for the year, which is four times $9.25.
Why: the inputs and the result are copied from the regulation, which states the rate of 37 percent for a person. -/
theorem partner_official : partner.rule.run [10000, 0] = 3700 ∧ partner.rule.run [10000, 0] = 4 * 925 := by decide +kernel

/-- **Official example: a pension contribution that is $85,918 short costs $8,592.**
Law: 26 CFR 54.4971(c)-1(g), Example 5(vi) (federal/cfr/t26/part54.txt): "an unpaid minimum required contribution of $85,918 for 2008. The section 4971(a) excise tax is 10% of the unpaid minimum required contribution, or $8,592."
Says: the rule gives $8,591.80, which is $8,592 in whole dollars.
Why: the inputs and the result are copied from the regulation, which prints whole dollars. The return is filled in with whole dollars too. -/
theorem planExcise_official : planExcise.rule.run [8591800, 2] = 859180 ∧ lineWhole.run [planExcise.rule.run [8591800, 2]] = 859200 := by decide +kernel

end TaxKernel.OfficialExamples
