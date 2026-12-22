import TaxKernel.Federal.Business
/-!
# Lines of a 2026 individual return in whole dollars

The other rules answer to the cent. A filed return is different in two ways. Filers and tax software round every line to whole dollars (Instructions for Form 1040, "Rounding Off to Whole Dollars";
IRC 6102(a)(2)), so an amount that a later line uses is already rounded. And a person who does not itemize and has less than $100,000 of taxable income must take the tax from the official Tax Table (IRC 3(a)),
which taxes the middle of a row, not the exact income.

Every rule here is one such line. Amounts stay in cents, as everywhere in the kernel; the results are multiples of 100. The forms and the Tax Table quoted are final, with one exception: Form 8995 for 2026 exists only as an IRS draft
(November 2026). Pub. 560 and the instructions for Form 1040, from which the SEP worksheet and the notes on rounding come, are drafts as well.
-/
namespace TaxKernel.Federal
open TaxKernel

/-- $100 million, the largest profit for which every product stays inside 64 bits. -/
def maxProfit : Int := 10000000000
def taxTable26 : String := "federal/pubs/i1040tt-2026.raw.txt"

def wholeDollar : Param := ⟨"wholeDollar", 100, "cents", "$1", "IRC 6102(a)(2)", "federal/usc/sections/s6102.txt",
  "in which case the amount (determined without regard to the fractional part of a dollar) shall be increased by $1."⟩
/-- `amount × rate` to the nearest whole dollar, 50 cents up. -/
def atRateWhole (amount rate : Expr) : Expr := halfUp.app [amount * rate, rateScale * wholeDollar] * wholeDollar

def tableRow (name : String) (val : Int) (shown quote : String) : Param := ⟨name, val, "cents", shown, "Tax Table (Pub. 1040, 2026); IRC 3(a)", taxTable26, quote⟩
def row5 := tableRow "taxTableRow5" 500 "5" "0 5 5 15 0 1 0 1 0 1 0 1"
def row15 := tableRow "taxTableRow15" 1500 "15" "15 25 2 2 2 2"
def row25 := tableRow "taxTableRow25" 2500 "25" "25 50 4 4 4 4"
def row50 := tableRow "taxTableRow50" 5000 "50" "25 50 4 4 4 4"
def rowWide := tableRow "taxTableWideRowsFrom" 300000 "3,000" "3,000 3,050 303 303 303 303"
def tableTop : Param := ⟨"taxTableBelow", 10000000, "cents", "$100,000", "Tax Computation Worksheet (Pub. 1040, 2026), line 16; IRC 3(a)(2)", taxTable26,
  "At least $100,000 but not over $105,700"⟩
def eicLimit : Param := ⟨"earnedIncomeCreditNoChildLimit", 1954000, "cents", "$19,540", "Rev. Proc. 2025-32, sec. 4.06; IRC 32(b)", rp2532, "Completed Phaseout $51,593 $58,629 $62,974 $19,540"⟩

def p560 : String := "federal/pubs/p560-2026-draft.raw.txt"
def f7206 : String := "federal/pubs/f7206-2026.txt"
def i7206 : String := "federal/pubs/i7206-2026.raw.txt"
def sepRate : Param := ⟨"sepRate", 25000, "rate", "25 percent", "IRC 404(h)(1)(C)", usc "404",
  "The amount deductible in a taxable year for a simplified employee pension shall not exceed 25 percent of the compensation paid to the employees"⟩
def sepOwnerRate : Param := ⟨"sepOwnerRate", 20000, "rate", "20%", "Pub. 560 (2026), ch. 5; IRC 404(a)(8)(D), 401(c)(2)(A)(v)", p560,
  "can’t be more than 20% of your net earnings (figured without deducting contributions for yourself) from the business that has the plan."⟩
def sepPayLimit : Param := ⟨"sepPayLimit", 36000000, "cents", "$360,000", "Notice 2025-67; IRC 404(l), 408(k)(3)(C)", "federal/pubs/n-25-67.txt",
  "sections 401(a)(17), 404(l), 408(k)(3)(C), and 408(k)(6)(D)(ii) is increased from $350,000 to $360,000."⟩
def sepDollarLimit : Param := ⟨"sepDollarLimit", 7200000, "cents", "$72,000", "Notice 2025-67; IRC 415(c)(1)(A)", "federal/pubs/n-25-67.txt",
  "The limitation for defined contribution plans under section 415(c)(1)(A) is increased in 2026 from $70,000 to $72,000."⟩

def returnRule (fn title cite doc : String) (inputs : List Input) (body : Expr) (records : List String) (unit : String := "cents") (conditions : List Condition := []) : Rule :=
  { fn := fn, title := title, jur := "federal", cat := "income", records := records, cite := cite, doc := doc, conditions := conditions, unit := unit, inputs := inputs, body := body }

/-- The conditions that keep a rule to its year. The amounts of other years are other numbers. -/
def yearOfBase : Condition := ⟨"The year is 2026.", "Social Security Act 230; SSA notice for 2026", "federal/pubs/fr-2025-19763-ssa-2026.raw.txt", "self-employment income earned in tax years beginning in 2026."⟩
def yearOfAmounts (sec quote : String) : Condition := ⟨"The year is 2026.", "Rev. Proc. 2025-32, sec. " ++ sec, "federal/pubs/rp-25-32.raw.txt", quote⟩

def lineWhole : Rule := returnRule "WholeDollars" "An amount as a whole-dollar line of a return" "IRC 6102(a)(2); Instructions for Form 1040 (2026), Rounding Off to Whole Dollars"
  "an amount rounded to whole dollars: cents under 50 are dropped, 50 cents or more go up to the next dollar."
  [amt "amount" "Amount with cents, added up before rounding"] (halfUp.app [v 0, wholeDollar] * wholeDollar) ["fed-individual-income-tax"]

def seRecords := ["fed-self-employment-tax"]
/-- The $400 test is made on the exact amount, as section 1402(b)(2) says, and not on the rounded line. -/
def lineSeNet : Rule := returnRule "ScheduleSeNetEarnings" "Net earnings from self-employment, in whole dollars" "IRC 1402(a)(12), (b)(2); Schedule SE (2026), lines 4a to 6"
  "92.35% of the profit of all businesses and farms in whole dollars, or zero if the exact amount is under $400. A profit of $433 gives $399.88 before rounding, so no tax is due, although the rounded line shows $400."
  [amt "profit" "Net profit of all businesses and farms together, Schedule SE, line 3" maxProfit]
  (.letE "scaled" (v 0 * (rateScale * 2 - (seSsRate + seMedRate))) <| .ifLe (seFloor * (rateScale * 2)) (v 1) (halfUp.app [v 1, rateScale * 2 * wholeDollar] * wholeDollar) 0) seRecords "cents"
  [⟨"Every source of self-employment income is in the amount: Schedule C, Schedule F and partnerships, losses included.", "Schedule SE (2026), line 3", "federal/pubs/f1040sse-2026.raw.txt", "Combine lines 1a, 1b, and 2"⟩,
   ⟨"No optional method is used.", "Schedule SE (2026), line 4b", "federal/pubs/f1040sse-2026.raw.txt", "If you elect one or both of the optional methods, enter the total of lines 15 and 17 here"⟩,
   ⟨"There is no church employee income.", "Schedule SE (2026), line 4c", "federal/pubs/f1040sse-2026.raw.txt", "less than $400 and you had church employee income, enter -0- and continue"⟩]
def lineSeSs : Rule := returnRule "ScheduleSeSocialSecurity" "Social Security part of self-employment tax, in whole dollars" "IRC 1401(a), 1402(b)(1); Schedule SE (2026), lines 7 to 10"
  "12.4% of net earnings for 2026 up to $184,500 less wages that already bore Social Security tax, in whole dollars."
  [amt "netEarnings" "Net earnings, Schedule SE, line 6; 0 if line 4c is under $400" maxProfit, amt "ssWages" "Social Security wages received as an employee in 2026"]
  (atRateWhole (.min (v 0) (.max 0 (ssWageBase - v 1))) seSsRate) seRecords "cents" [yearOfBase]
def lineSeMed : Rule := returnRule "ScheduleSeMedicare" "Medicare part of self-employment tax, in whole dollars" "IRC 1401(b)(1); Schedule SE (2026), line 11"
  "2.9% of all net earnings, in whole dollars." [amt "netEarnings" "Net earnings, Schedule SE, line 6; 0 if line 4c is under $400" maxProfit] (atRateWhole (v 0) seMedRate) seRecords
def lineSeHalf : Rule := returnRule "ScheduleSeDeduction" "Deductible half of self-employment tax, in whole dollars" "IRC 164(f)(1); Schedule SE (2026), line 13"
  "one-half of the self-employment tax, in whole dollars; half a dollar goes up." [amt "seTax" "Self-employment tax, Schedule SE, line 12"]
  (halfUp.app [v 0, 2 * wholeDollar] * wholeDollar) seRecords
def lineAddMed : Rule := returnRule "Form8959SelfEmployment" "Additional Medicare Tax on self-employment income, in whole dollars" "IRC 1401(b)(2)(A)(iii); Form 8959 (2026), Part II"
  "0.9% of net earnings above $200,000, in whole dollars, for a person who is not married and has no wages." [amt "netEarnings" "Net earnings, Schedule SE, line 6" maxProfit]
  (atRateWhole (.max 0 (v 0 - addMedOther)) addMedRate) ["fed-additional-medicare-liability"] "cents"
  [ircIf "The person is not married." "1401" "1401(b)(2)(A)" "in the case of a married taxpayer (as defined in section 7703) filing a separate return",
   ircIf "The person has no wages. Wages use up part of the $200,000." "1401" "1401(b)(2)(B)" "shall be reduced (but not below zero) by the amount of wages taken into account in determining the tax imposed under section 3121(b)(2)"]

/-! ### Schedule 1, lines 16 and 17: the owner's SEP and health insurance

The two deductions come after Schedule SE and leave it unchanged (IRC 162(l)(4); Pub. 560: contributions for the owner are no business expense). The SEP comes first, because the limit of the health insurance deduction is earned income
"with regard to the deductions allowed by section 404" (IRC 401(c)(2)(A)(v)); Form 7206 subtracts it on line 9. -/

def lineSepLimit : Rule := returnRule "SepDeductionLimit" "Largest SEP contribution that the law lets an owner deduct, in whole dollars" "IRC 404(h)(1)(C), 404(a)(8)(D), 401(c)(2)(A)(v), 415(c)(1)(A); Pub. 560 (2026), ch. 5, Deduction Worksheet for Self-Employed; Notice 2025-67"
  "20% of the net profit less half of self-employment tax, at most $72,000 for 2026, in whole dollars. The law says 25% of earned income after the contribution itself, which is the same as 20% before it. An agreement with a lower rate sets a lower limit, which this rule does not know."
  [amt "earnedIncome" "Net profit less the deductible half of self-employment tax, before the contribution" maxProfit]
  (.min (atRateWhole (v 0) sepOwnerRate) (.min (atRateWhole sepPayLimit sepRate) sepDollarLimit)) ["fed-individual-income-tax"] "cents"
  [⟨"The contribution is for 2026.", "Notice 2025-67", "federal/pubs/n-25-67.txt", "The limitation for defined contribution plans under section 415(c)(1)(A) is increased in 2026 from $70,000 to $72,000."⟩,
   ⟨"The SEP is the owner's only retirement plan with this business.", "Pub. 560 (2026), ch. 2, More than one plan", p560, "you must add your contributions to all defined contribution plans maintained by you."⟩,
   ircIf "There is a written SEP agreement, and it allows a contribution of 25% of compensation." "408" "408(k)(5)" "employer contributions to such pension are determined under a definite written allocation formula",
   ircIf "The owner's own work is a material source of the income of the business." "401" "401(c)(2)(A)(i)" "only with respect to a trade or business in which personal services of the taxpayer are a material income-producing factor"]

/-- The rounded limit is a line of a worksheet. What was paid into the SEP is a fact and not a line, so it is measured in cents against the exact limit (IRC 6102(c): the rounding of a return does not reach the items that go into it). -/
def lineSepExcess : Rule := returnRule "SepExcess" "Part of a SEP contribution above the limit of the law" "IRC 404(h)(1)(C), 404(a)(8)(D), 401(c)(2)(A)(v), 415(c)(1)(A), 4972(a); Notice 2025-67"
  "what an owner paid into a SEP for 2026 beyond 20% of net profit less half of self-employment tax or beyond $72,000, to the cent; zero if the contribution keeps to both. Such a part is not deductible this year, is carried to later years and can bear a tax of 10%."
  [amt "contribution" "Contribution to the owner's own SEP, in cents and not rounded", amt "earnedIncome" "Net profit less the deductible half of self-employment tax, before the contribution" maxProfit]
  (.max 0 (v 0 - .min (v 1 * sepOwnerRate / rateScale) sepDollarLimit)) ["fed-individual-income-tax"] "cents"
  [⟨"The contribution is for 2026.", "Notice 2025-67", "federal/pubs/n-25-67.txt", "The limitation for defined contribution plans under section 415(c)(1)(A) is increased in 2026 from $70,000 to $72,000."⟩,
   ⟨"The SEP is the owner's only retirement plan with this business.", "Pub. 560 (2026), ch. 2, More than one plan", p560, "you must add your contributions to all defined contribution plans maintained by you."⟩,
   ircIf "There is a written SEP agreement, and it allows a contribution of 25% of compensation." "408" "408(k)(5)" "employer contributions to such pension are determined under a definite written allocation formula",
   ircIf "The owner's own work is a material source of the income of the business." "401" "401(c)(2)(A)(i)" "only with respect to a trade or business in which personal services of the taxpayer are a material income-producing factor"]

def lineHealth : Rule := returnRule "Form7206Deduction" "Self-employed health insurance deduction" "IRC 162(l)(1), (2)(A), 401(c)(2)(A); Form 7206 (2026), lines 3, 13 and 14; Schedule 1 (2026), line 17"
  "the premiums paid, but not more than the net profit less half of self-employment tax and less the deduction for the owner's SEP."
  [amt "premiums" "Premiums paid for medical, dental and vision insurance, Form 7206, line 3", amt "earnedIncome" "Net profit less the deductible half of self-employment tax, Form 7206, line 8" maxProfit,
   amt "sepDeduction" "Deduction for the owner's SEP, Form 7206, line 9"]
  (.min (v 0) (.max 0 (v 1 - v 2))) ["fed-individual-income-tax"] "cents"
  [ircIf "The premiums leave out every month in which the owner could have joined a health plan that the employer of the owner, of the spouse, of a dependent or of a child under 27 helps to pay for." "162" "162(l)(2)(B)" "eligible to participate in any subsidized health plan maintained by any employer of the taxpayer or of the spouse of",
   ⟨"The policy is in the name of the owner or of the business.", "Instructions for Form 7206 (2026)", i7206, "a policy can be either in the name of the business or in the name of the individual."⟩,
   ircIf "No premium for long-term care insurance is included." "162" "162(l)(2)(C)" "only eligible long-term care premiums (as defined in section 213(d)(10)) shall be taken into account under paragraph (1)",
   ⟨"No premium tax credit was paid in advance or is claimed for the policy.", "Instructions for Form 7206 (2026)", i7206, "payments of the premium tax credit were made or you are claiming the premium tax credit."⟩,
   ircIf "The owner's own work is a material source of the income of the business." "401" "401(c)(2)(A)(i)" "only with respect to a trade or business in which personal services of the taxpayer are a material income-producing factor"]

def lineQbiIncome : Rule := returnRule "Form8995BusinessIncome" "Qualified business income after the owner's deductions" "26 CFR 1.199A-3(b)(1)(vi); IRC 199A(c)(1); Form 8995 (2026), lines 1 to 4"
  "the net profit less the deductible half of self-employment tax, the deduction for the owner's SEP and the self-employed health insurance deduction, not below zero."
  [amt "profit" "Net profit from Schedule C, line 31" maxProfit, amt "halfSeTax" "Deductible half of self-employment tax, Schedule 1, line 15", amt "sepDeduction" "Deduction for the owner's SEP, Schedule 1, line 16",
   amt "healthDeduction" "Self-employed health insurance deduction, Schedule 1, line 17"]
  (.max 0 (v 0 - v 1 - v 2 - v 3)) ["fed-qbi-deduction"] "cents"
  [⟨"All three deductions belong to this one business.", "26 CFR 1.199A-3(b)(1)(vi)", "federal/cfr/t26/part1.txt",
    "are considered attributable to a trade or business to the extent that the individual's gross income from the trade or business is taken into account in calculating the allowable deduction"⟩]

def lineTwenty : Rule := returnRule "Form8995TwentyPercent" "Twenty percent of a line of Form 8995, in whole dollars" "IRC 199A(a); Form 8995 (2026), lines 5 and 14"
  "20% of an amount, in whole dollars. Form 8995 takes it once of business income and once of taxable income." [amt "amount" "Business income (line 4) or taxable income less net capital gain (line 13)"]
  (atRateWhole (v 0) qbiRate) ["fed-qbi-deduction"]
def lineQbiMin : Rule := returnRule "Form8995Minimum" "Minimum deduction for an active business" "IRC 199A(i); Form 8995 (2026), line 16"
  "$400 when the business income of a person who takes part in the business is at least $1,000, otherwise nothing." [amt "businessIncome" "Qualified business income, Form 8995, line 4"]
  (.ifLe qbiMinFrom (v 0) qbiMin 0) ["fed-qbi-deduction"] "cents"
  [ircIf "The person materially participates in the business. Income of other businesses is left out of the amount." "199A" "199A(i)(2)(B)" "any qualified trade or business of the taxpayer in which the taxpayer materially participates (within the meaning of section 469(h))."]
def lineQbiSimple : Rule := returnRule "Form8995Allowed" "May Form 8995 be used?" "IRC 199A(b)(3)(A), (e)(2); Form 8995 (2026); Rev. Proc. 2025-32, sec. 4.26"
  "1 if taxable income before the business income deduction is at or below the limit up to which wages and property do not matter, otherwise 0."
  [amt "taxableIncome" "Taxable income before this deduction, Form 8995, line 11", statusSingleSurvivor] (.ifLe (v 0) (qbiThreshold.app [v 1, 0]) 1 0) ["fed-qbi-deduction"] "flag"
  [yearOfAmounts "4.26" "For taxable years beginning in 2026, the threshold",
   ⟨"The person is not a patron of an agricultural or horticultural cooperative.", "IRC 199A(b)(7), (g); Form 8995 (2026)", "federal/usc/sections/s199A.txt", "In the case of any qualified trade or business of a patron of a specified agricultural or horticultural cooperative"⟩]
def lineEic : Rule := returnRule "EarnedIncomeCreditPossible" "Could an earned income credit without children be due for 2026?" "IRC 32(a)(2)(B), (b); Rev. Proc. 2025-32, sec. 4.06"
  "1 if, for 2026, both adjusted gross income and earned income are below the amount at which the credit for a person without children ends (not a joint return), otherwise 0. The law looks at the larger of the two. It does not look at age or residence: 1 means that somebody has to check."
  [amt "adjustedIncome" "Adjusted gross income", amt "earnedIncome" "Earned income; for a business owner without wages the net profit less half of self-employment tax"] (.ifLe eicLimit (.max (v 0) (v 1)) 0 1)
  ["fed-individual-income-tax"] "flag"
  [yearOfAmounts "4.06" "For taxable years beginning in 2026, the following amounts are",
   ircIf "The person has no qualifying child. With one, the credit ends at a much higher income." "32" "32(b)(1)" "No qualifying children",
   ircIf "The return is not a joint return." "32" "32(b)(2)(B)" "the phaseout amount determined under subparagraph (A) shall be increased by $5,000."]

/-- The income on which the Tax Table bases the tax: the middle of the row. From $100,000 on, the exact income. -/
def tableMiddle : Rule :=
  { fn := "TaxTableMiddle", title := "Middle of a Tax Table row", jur := "federal", cat := "helper", cite := "IRC 3(a); Tax Table (Pub. 1040, 2026)"
    doc := "the middle of the row of the 2026 Tax Table that contains a taxable income below $100,000; from $100,000 on, the income itself."
    inputs := [amt "taxableIncome" "Taxable income"]
    body := .ifLe tableTop (v 0) (v 0) <| .ifLe rowWide (v 0) (v 0 / row50 * row50 + row50 / 2) <| .ifLe row25 (v 0) (v 0 / row25 * row25 + row25 / 2) <|
      .ifLe row15 (v 0) ((row15 + row25) / 2) <| .ifLe row5 (v 0) ((row5 + row15) / 2) (row5 / 2) }
def lineTax : Rule := returnRule "Form1040Tax" "Income tax on Form 1040, line 16, in whole dollars" "IRC 1(j)(2), 3(a); Tax Table and Tax Computation Worksheet (Pub. 1040, 2026)"
  "the regular income tax of a person who takes the standard deduction, as the 2026 Tax Table shows it below $100,000 and as the Tax Computation Worksheet gives it from there on, in whole dollars. Ordinary income only."
  [amt "taxableIncome" "Taxable income, Form 1040, line 15", statusInput]
  (.letE "income" (tableMiddle.app [v 0]) <| .letE "scaled" (byStatus (v 1) (incomeSingle.app [v 2]) (incomeMfj.app [v 2]) (incomeHoh.app [v 2]) (incomeMfs.app [v 2])) <|
    halfUp.app [.max 0 (v 3), rateScale * wholeDollar] * wholeDollar) ["fed-individual-income-tax"]

/-! ## Theorems -/

/-- `r` is the whole-dollar amount nearest to `n / d` cents, half a dollar going up. -/
def WholeOf (r n d : Int) : Prop := ∃ k, r = 100 * k ∧ Nearest k n (d * 100)

/-- **A line in whole dollars is the nearest whole dollar, and 50 cents go up.**
Law: IRC 6102(a)(2): the fraction "shall be disregarded unless it amounts to one-half dollar or more"; Instructions for Form 1040: "$1.39 becomes $1 and $2.50 becomes $3."
Says: the result is a multiple of a dollar, at most half a dollar away, with halves going up; the two examples of the instructions come out; and an amount already in whole dollars does not change.
Why: every line of the return passes through this rounding, and a rule that dropped cents would lose up to a dollar on every line. -/
theorem lineWhole_correct (a : Int) : WholeOf (lineWhole.run [a]) a 1 ∧ lineWhole.run [139] = 100 ∧ lineWhole.run [250] = 300 ∧ lineWhole.run [100 * a] = 100 * a := by
  have r : ∀ x, lineWhole.run [x] = (x + 100 / 2) / 100 * 100 := fun _ => rfl
  refine ⟨⟨(a + 100 / 2) / 100, by rw [r]; omega, by unfold Nearest; omega⟩, rfl, rfl, by rw [r]; omega⟩

/-- **Schedule SE in whole dollars: each line is the nearest dollar to what the law says of the line before.**
Law: IRC 1402(a)(12), (b)(1), (b)(2); 1401(a), (b)(1); 164(f)(1); Schedule SE (2026), lines 4a to 13.
Says: for the profit on line 3, which adds all businesses and farms, net earnings are the nearest dollar to 92.35% of it, and zero exactly when 92.35% is less than $400 before rounding; the Social Security part is 12.4% of the smaller of net earnings and $184,500
less wages; the Medicare part is 2.9% of net earnings; the deduction is half of the tax. Each to the nearest dollar, halves up.
Why: this is how a return is filed. It fixes all four results for every input.
Limits: the wage base of $184,500 is that of 2026. The farm and nonfarm optional methods and church employee income are not here. The conditions of the rules say so. At a profit of $433 the printed form, rounded line by line, would call $400 of net earnings taxable; the statute does not. -/
theorem lineSe_correct (p n w t : Int) :
    (40000 * 10000 ≤ p * 9235 → WholeOf (lineSeNet.run [p]) (p * 9235) 10000) ∧ (p * 9235 < 40000 * 10000 → lineSeNet.run [p] = 0) ∧
    WholeOf (lineSeSs.run [n, w]) (min n (max 0 (18450000 - w)) * 124) 1000 ∧ WholeOf (lineSeMed.run [n]) (n * 29) 1000 ∧ WholeOf (lineSeHalf.run [t]) t 2 := by
  have a : lineSeNet.run [p] = if 40000 * 200000 ≤ p * 184700 then (p * 184700 + 20000000 / 2) / 20000000 * 100 else 0 := rfl
  have b : lineSeSs.run [n, w] = (min n (max 0 (18450000 - w)) * 12400 + 10000000 / 2) / 10000000 * 100 := rfl
  have c : lineSeMed.run [n] = (n * 2900 + 10000000 / 2) / 10000000 * 100 := rfl
  have d : lineSeHalf.run [t] = (t + 200 / 2) / 200 * 100 := rfl
  refine ⟨fun h => ⟨(p * 184700 + 20000000 / 2) / 20000000, ?_, by unfold Nearest; omega⟩, fun h => ?_,
    ⟨(min n (max 0 (18450000 - w)) * 12400 + 10000000 / 2) / 10000000, by rw [b]; omega, by unfold Nearest; omega⟩,
    ⟨(n * 2900 + 10000000 / 2) / 10000000, by rw [c]; omega, by unfold Nearest; omega⟩, ⟨(t + 200 / 2) / 200, by rw [d]; omega, by unfold Nearest; omega⟩⟩
  · rw [a, ite_eq_left (by omega)]; omega
  · rw [a, ite_eq_right (by omega)]

/-- **Additional Medicare Tax of a single business owner: 0.9% of net earnings above $200,000, to the nearest dollar.**
Law: IRC 1401(b)(2)(A)(iii); Form 8959 (2026), lines 8 to 13.
Says: exactly that, for every amount; so nothing is due up to $200,000.
Why: an owner whose taxable income is still low enough for the simple business deduction can be above this limit, so the return needs the line.
Limits: not married and no wages. Wages use up part of the $200,000. -/
theorem lineAddMed_correct (n : Int) : WholeOf (lineAddMed.run [n]) (max 0 (n - 20000000) * 9) 1000 ∧ (n ≤ 20000000 → lineAddMed.run [n] = 0) := by
  have a : lineAddMed.run [n] = (max 0 (n - 20000000) * 900 + 10000000 / 2) / 10000000 * 100 := rfl
  exact ⟨⟨(max 0 (n - 20000000) * 900 + 10000000 / 2) / 10000000, by rw [a]; omega, by unfold Nearest; omega⟩, fun h => by rw [a]; omega⟩

/-- **The lines of Form 8995: 20% to the nearest dollar, $400 at least from $1,000 of business income, and only up to the income limit.**
Law: IRC 199A(a), (b)(3)(A), (i); Form 8995 (2026): "at or below $201,750 ($201,775 if married filing separately; $403,500 if married filing jointly)".
Says: lines 5 and 14 are the nearest dollar to a fifth; line 16 is $400 exactly when business income is at least $1,000 and zero otherwise; the form may be used exactly when taxable income does not exceed the
limit of the filing status.
Why: one dollar over the limit starts another computation, with wages and property. The answer must change there and nowhere else.
Limits: the theorem fixes the test of the amounts. Two other facts decide as well and are conditions of the rules: a patron of an agricultural or horticultural cooperative may not use Form 8995 at any income, and the
$400 need a business in which the person materially participates. -/
theorem line8995_correct (a s : Int) :
    WholeOf (lineTwenty.run [a]) a 5 ∧ lineQbiMin.run [a] = (if 100000 ≤ a then 40000 else 0) ∧
    (lineQbiSimple.run [a, s] = 1 ↔ a ≤ if s = 1 then 40350000 else if s = 3 then 20177500 else 20175000) ∧ (lineQbiSimple.run [a, s] = 1 ∨ lineQbiSimple.run [a, s] = 0) := by
  have r : lineTwenty.run [a] = (a * 20000 + 10000000 / 2) / 10000000 * 100 := rfl
  have q : lineQbiSimple.run [a, s] = if a ≤ (if s = 1 then 40350000 else if s = 2 then 20175000 else if s = 3 then 20177500 else 20175000) then 1 else 0 := rfl
  refine ⟨⟨(a * 20000 + 10000000 / 2) / 10000000, by rw [r]; omega, by unfold Nearest; omega⟩, rfl, ?_, ?_⟩
  · rw [q]; repeat' split
    all_goals omega
  · rw [q]; by_cases k : a ≤ (if s = 1 then 40350000 else if s = 2 then 20175000 else if s = 3 then 20177500 else 20175000)
    · exact Or.inl (ite_eq_left k)
    · exact Or.inr (ite_eq_right k)

/-- **For 2026 and without children, the earned income credit is phased out completely once adjusted gross income or earned income reaches $19,540.**
Law: IRC 32(a)(2)(B): the credit falls with "the adjusted gross income (or, if greater, the earned income)"; Rev. Proc. 2025-32, sec. 4.06: completed phaseout amount without children, not a joint return, $19,540.
Says: the answer is 1 when both amounts are below $19,540 and 0 as soon as one of them is not.
Why: a calculator that does not compute this credit must notice when it could be due. Below the limit it refuses. Health insurance and a SEP lower adjusted gross income but not earned income, so looking at adjusted gross
income alone would refuse people who cannot get the credit.
Limits: this is the test of the completed phase-out and nothing more. An answer of 1 does not say that a credit is due: a person below 25 or without earned income gets none at any income, and the rule does not ask.
The amount is that of 2026, for a person without a qualifying child who does not file a joint return. The conditions of the rule say so. -/
theorem lineEic_correct (a e : Int) : lineEic.run [a, e] = if a < 1954000 ∧ e < 1954000 then 1 else 0 := by
  have r : lineEic.run [a, e] = if 1954000 ≤ max a e then 0 else 1 := rfl
  rw [r]; split <;> split <;> omega

/-- **The SEP limit is 25% of what is left after the contribution, at most $72,000, to the nearest dollar.**
Law: IRC 404(h)(1)(C): "shall not exceed 25 percent of the compensation"; 404(a)(8)(D) and 401(c)(2)(A)(v): the compensation of an owner is earned income after this very deduction; 415(c)(1)(A) and Notice 2025-67: $72,000;
Pub. 560 (2026), ch. 5: the worksheet, whose example rounds to whole dollars.
Says: for n cents of net profit less half of self-employment tax the limit is n/5 to the nearest dollar, or $72,000 if that is less. Every contribution in whole dollars that keeps to the words of the statute, that is c ≤ 25% of (n - c)
and c ≤ $72,000, is within the limit. In the other direction, a contribution within the limit is at most 62.5 cents above 25% of (n - c), which is the rounding.
Why: the statute defines the limit through itself. The theorem shows that the 20% of the IRS worksheet is that limit and not another one.
Limits: this bounds the rounded line of the worksheet, up to half a dollar beside the exact limit. Whether the money really paid in keeps to the exact limit is `lineSepExcess_correct`. One plan, for the owner only, at the full rate
of 25%; an agreement can set less. The $360,000 of compensation that may be counted is in the rule and never decides, because 25% of it is $90,000. -/
theorem lineSep_correct (n : Int) :
    (∃ m, WholeOf m n 5 ∧ lineSepLimit.run [n] = min m 7200000) ∧
    (∀ k, 100 * (100 * k) ≤ 25 * (n - 100 * k) → 100 * k ≤ 7200000 → 100 * k ≤ lineSepLimit.run [n]) ∧
    (∀ c, c ≤ lineSepLimit.run [n] → 1000 * c ≤ 250 * (n - c) + 62500 ∧ c ≤ 7200000) := by
  have r : lineSepLimit.run [n] = min ((n * 20000 + 10000000 / 2) / 10000000 * 100) (min ((36000000 * 25000 + 10000000 / 2) / 10000000 * 100) 7200000) := rfl
  refine ⟨⟨(n * 20000 + 10000000 / 2) / 10000000 * 100, ⟨(n * 20000 + 10000000 / 2) / 10000000, by omega, by unfold Nearest; omega⟩, by rw [r]; omega⟩, fun k => ?_, fun c => ?_⟩
  · rw [r]; omega
  · rw [r]; omega

/-- **A SEP contribution has a part above the limit unless it keeps to the words of the statute, to the cent.**
Law: IRC 404(h)(1)(C): "shall not exceed 25 percent of the compensation", which for an owner is earned income after the contribution (404(a)(8)(D), 401(c)(2)(A)(v)); 415(c)(1)(A) and Notice 2025-67: $72,000.
Says: for a contribution of c cents and n cents of net profit less half of self-employment tax, the part above the limit is zero exactly when c is at most 25% of (n - c) and at most $72,000. Otherwise, taking the part away leaves the
largest number of cents that satisfies both.
Why: a review paid in $72,000.49. The rounded line showed $72,000, and nobody was told that 49 cents were too much.
Limits: n is made of whole-dollar lines of the return, so the percentage is that of the return and not of the unrounded books. One plan, for the owner only, at the full rate of 25%. -/
theorem lineSepExcess_correct (c n : Int) :
    (lineSepExcess.run [c, n] = 0 ↔ 100 * c ≤ 25 * (n - c) ∧ c ≤ 7200000) ∧
    (0 < lineSepExcess.run [c, n] → ∀ k, k ≤ c - lineSepExcess.run [c, n] ↔ 100 * k ≤ 25 * (n - k) ∧ k ≤ 7200000) := by
  have r : lineSepExcess.run [c, n] = max 0 (c - min (n * 20000 / 100000) 7200000) := rfl
  rw [r]
  exact ⟨by omega, fun _ k => by omega⟩

/-- **The health insurance deduction is the largest amount that neither the premiums nor the earned income is below.**
Law: IRC 162(l)(1), (l)(2)(A): no deduction "to the extent that the amount of such deduction exceeds the taxpayer's earned income"; 401(c)(2)(A)(v), (vi); Form 7206 (2026), lines 8 to 14.
Says: if the SEP deduction is at most the net profit less half of self-employment tax, the deduction is at most the premiums and at most what is left after the SEP, and no larger amount has both properties.
If the SEP deduction were more than that, nothing would be deducted.
Why: a deduction above earned income is the usual mistake in a year with a small profit.
Limits: premiums for long-term care and policies with a premium tax credit follow other limits. The conditions of the rule name them. -/
theorem lineHealth_correct (p e s : Int) (hp : 0 ≤ p) :
    (s ≤ e → lineHealth.run [p, e, s] ≤ p ∧ lineHealth.run [p, e, s] ≤ e - s ∧ ∀ c, c ≤ p → c ≤ e - s → c ≤ lineHealth.run [p, e, s]) ∧ (e < s → lineHealth.run [p, e, s] = 0) := by
  have r : lineHealth.run [p, e, s] = min p (max 0 (e - s)) := rfl
  rw [r]
  exact ⟨fun h => ⟨by omega, by omega, fun c _ _ => by omega⟩, fun h => by omega⟩

/-- **Qualified business income falls by each of the three deductions of the owner, dollar for dollar.**
Law: 26 CFR 1.199A-3(b)(1)(vi): the deductible part of self-employment tax, "the self-employed health insurance deduction under section 162(l), and the deduction for contributions to qualified retirement plans under section 404" belong
to the business.
Says: business income plus the three deductions is the net profit, as long as the profit covers them; otherwise business income is zero.
Why: the deduction is a fifth of the smaller of business income and taxable income. Where business income decides, leaving one of the three out makes the deduction too large by a fifth of it. In a return with one business and nothing
else taxable income usually decides, so the mistake would not show in the tax; the line itself would still be wrong.
Limits: one business, so nothing has to be divided. -/
theorem lineQbiIncome_correct (p h s x : Int) :
    (h + s + x ≤ p → lineQbiIncome.run [p, h, s, x] + h + s + x = p) ∧ (p < h + s + x → lineQbiIncome.run [p, h, s, x] = 0) := by
  have r : lineQbiIncome.run [p, h, s, x] = max 0 (p - h - s - x) := rfl
  rw [r]
  exact ⟨fun _ => by omega, fun _ => by omega⟩

/-- The rows of the official Tax Table, written out from the table itself: lower end and upper end in cents. -/
def tableRowOf (t : Int) : Int × Int :=
  if t < 500 then (0, 500) else if t < 1500 then (500, 1500) else if t < 2500 then (1500, 2500)
  else if t < 300000 then (2500 * (t / 2500), 2500 * (t / 2500) + 2500) else (5000 * (t / 5000), 5000 * (t / 5000) + 5000)

/-- **Income tax on Form 1040, line 16: below $100,000 the tax on the middle of the table row, from there on the exact tax, to the nearest dollar.**
Law: IRC 3(a)(1) ("In lieu of the tax imposed by section 1 ... a tax determined under tables"); Tax Table and Tax Computation Worksheet (Pub. 1040, 2026).
Says: a taxable income below $100,000 lies in its row, and the tax is the rate schedule applied to the middle of that row, to the nearest dollar with halves up; from $100,000 on it is the schedule applied to the
income itself. The example printed in the table comes out: $2,543 for a couple with $25,300, and $2,791 for a single person.
Why: a filer without itemized deductions must use the table, so an exact computation gives a wrong line 16, by up to $6 at 24%.
Limits: that the official table is computed this way is confirmed by comparing the first and the last whole dollar of every row and status (bench/return), not by the statute, which leaves the form of the table to the Secretary. Ordinary income only, and no foreign income excluded on Form 2555: these are conditions of the rule, see `lineTax_foreign_income`. -/
theorem lineTax_correct (t s : Int) (h : 0 ≤ t) :
    (t < 10000000 → (tableRowOf t).1 ≤ t ∧ t < (tableRowOf t).2 ∧ WholeOf (lineTax.run [t, s]) (tableSpec (((tableRowOf t).1 + (tableRowOf t).2) / 2) s) 100000) ∧
    (10000000 ≤ t → WholeOf (lineTax.run [t, s]) (tableSpec t s) 100000) ∧ lineTax.run [2530000, 1] = 254300 ∧ lineTax.run [2530000, 0] = 279100 := by
  have m : tableMiddle.run [t] = if 10000000 ≤ t then t else if 300000 ≤ t then t / 5000 * 5000 + 5000 / 2 else if 2500 ≤ t then t / 2500 * 2500 + 2500 / 2 else
      if 1500 ≤ t then (1500 + 2500) / 2 else if 500 ≤ t then (500 + 1500) / 2 else 500 / 2 := rfl
  have r : lineTax.run [t, s] = (max 0 (tableSpec (tableMiddle.run [t]) s) + 10000000 / 2) / 10000000 * 100 := rfl
  have w : ∀ x, 0 ≤ x → tableMiddle.run [t] = x → WholeOf (lineTax.run [t, s]) (tableSpec x s) 100000 := by
    intro x hx e
    have := (table_bounds x x s hx (Int.le_refl _)).1
    rw [e] at r
    exact ⟨(max 0 (tableSpec x s) + 10000000 / 2) / 10000000, by rw [r]; omega, by unfold Nearest; omega⟩
  refine ⟨fun k => ?_, fun k => w t h (by rw [m, ite_eq_left k]), by decide +kernel, by decide +kernel⟩
  rw [ite_eq_right (by omega)] at m
  unfold tableRowOf
  by_cases a : t < 500
  · rw [ite_eq_left a]; exact ⟨h, a, w _ (by decide) (by rw [m, ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_right (by omega)]; rfl)⟩
  by_cases b : t < 1500
  · rw [ite_eq_right a, ite_eq_left b]
    exact ⟨by simp only; omega, b, w _ (by decide) (by rw [m, ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_left (by omega)])⟩
  by_cases c : t < 2500
  · rw [ite_eq_right a, ite_eq_right b, ite_eq_left c]
    exact ⟨by simp only; omega, c, w _ (by decide) (by rw [m, ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_left (by omega)])⟩
  by_cases d : t < 300000
  · rw [ite_eq_right a, ite_eq_right b, ite_eq_right c, ite_eq_left d]
    exact ⟨by simp only; omega, by simp only; omega, w _ (by simp only; omega) (by rw [m, ite_eq_right (by omega), ite_eq_left (by omega)]; show _ = (2500 * (t / 2500) + (2500 * (t / 2500) + 2500)) / 2; omega)⟩
  · rw [ite_eq_right a, ite_eq_right b, ite_eq_right c, ite_eq_right d]
    exact ⟨by simp only; omega, by simp only; omega, w _ (by simp only; omega) (by rw [m, ite_eq_left (by omega)]; show _ = (5000 * (t / 5000) + (5000 * (t / 5000) + 5000)) / 2; omega)⟩

/-- **With excluded foreign income the table alone gives too little.**
Law: IRC 911(f); Instructions for Form 1040 (2026 draft), line 16, Foreign Earned Income Tax Worksheet: the tax on taxable income plus the excluded amount, less the tax on the excluded amount.
Says: a single person with $25,300 of taxable income pays $2,791. If that person had also excluded $100,000 of foreign earned income, the worksheet gives the tax on $125,300 less the tax on $100,000, which is $5,958.
Why: the rule gave $2,791 in both cases. It does not compute the worksheet; a condition now asks about Form 2555.
Covers: Form1040Tax -/
theorem lineTax_foreign_income : lineTax.run [2530000, 0] = 279100 ∧ lineTax.run [2530000 + 10000000, 0] - lineTax.run [10000000, 0] = 595800 := by decide +kernel

def returnRules : List Rule := [lineWhole, lineSeNet, lineSeSs, lineSeMed, lineSeHalf, lineAddMed, lineSepLimit, lineSepExcess, lineHealth, lineQbiIncome, lineTwenty, lineQbiMin, lineQbiSimple, lineEic, tableMiddle, lineTax]
def returnParams : List Param := [wholeDollar, row5, row15, row25, row50, rowWide, tableTop, eicLimit, sepRate, sepOwnerRate, sepPayLimit, sepDollarLimit]

end TaxKernel.Federal
