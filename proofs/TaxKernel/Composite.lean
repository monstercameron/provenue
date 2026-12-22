import TaxKernel.Federal.Payroll
import TaxKernel.Federal.Income
import TaxKernel.Florida.Employment
import TaxKernel.Florida.Corporate
/-!
# Results that combine several taxes

A business rarely wants one tax. It wants a paycheck, an employer's cost, a corporate year. These rules only call proved rules and combine their results. Their theorems are about the
combination: nothing is lost or counted twice, and the order in which one government's tax reduces another's base is the legal one.
-/
namespace TaxKernel.Composite
open TaxKernel TaxKernel.Federal

/-- $100 million, the largest single paycheck accepted. -/
def maxWages : Int := 10000000000

/-- Pay that Social Security and Medicare tax cover but income tax withholding does not. -/
def beforeTaxInput : Input := amt "beforeTax" "Part of these wages that is free of income tax withholding only, for example contributions to a 401(k) plan" maxWages

/-- All amounts taken from one paycheck, before the wage limit. -/
def withheld : Rule :=
  { fn := "PaycheckTaxesWithheld", title := "All taxes withheld from a paycheck", jur := "combined", cat := "payroll"
    records := ["fed-income-tax-withholding-automated", "fed-social-security-employee", "fed-medicare-employee", "fed-additional-medicare-withholding"]
    cite := "IRC 3101, 3102, 3402(a)"
    doc := "federal income tax, Social Security, Medicare and Additional Medicare Tax withheld from one paycheck. Florida and Miami-Dade have no wage tax on employees."
    inputs := whInputs ++ [⟨"ytdWages", "cents", 0, maxAmt, "Wages already paid to this employee this year by this employer, or by a former owner whose business it took over this year"⟩, exemptInput, beforeTaxInput]
    body := federalWithholding.app [.max 0 (v 0 - v 10), v 1, v 2, v 3, v 4, v 5, v 6, v 7, v 9] + ssEmployee.app [v 0, v 8] + medicareEmployee.app [v 0] + additionalMedicare.app [v 0, v 8] }

def netPay : Rule :=
  { fn := "NetPay", title := "Take-home pay", jur := "combined", cat := "payroll", records := withheld.records, cite := withheld.cite
    doc := "wages paid in money less all taxes withheld, never below zero. Deductions agreed with the employee, such as insurance and retirement contributions, still have to come off."
    inputs := withheld.inputs ++ [amt "notCash" "Part of these wages that is not paid in money, for example the private use of a company car" maxWages]
    body := .max 0 (v 0 - v 11) - .min (.max 0 (v 0 - v 11)) (withheld.app [v 0, v 1, v 2, v 3, v 4, v 5, v 6, v 7, v 8, v 9, v 10]) }

def employerTaxes : Rule :=
  { fn := "EmployerPayrollTaxes", title := "Employer's own payroll taxes on a paycheck", jur := "combined", cat := "payroll"
    records := ["fed-social-security-employer", "fed-medicare-employer", "fed-futa", "fl-reemployment-tax"], cite := "IRC 3111, 3301; s. 443.131, Fla. Stat. (2026)"
    doc := "Social Security, Medicare, federal unemployment (FUTA) and Florida reemployment tax the employer pays on top of the wages of one paycheck."
    inputs := [⟨"wages", "cents", 0, maxWages, "Taxable wages in this paycheck"⟩, ⟨"ytdWages", "cents", 0, maxAmt, "Wages already paid to this employee this year by this employer, or by a former owner whose business it took over this year"⟩,
      ⟨"futaCreditReduction", "rate", 0, 5400, "FUTA credit reduction per 100,000; zero for Florida in 2026"⟩, ⟨"reemploymentRate", "rate", 100, 6400, "Florida reemployment tax rate per 100,000: 2700 for a new employer"⟩]
    body := ssEmployer.app [v 0, v 1] + medicareEmployer.app [v 0] + futa.app [v 0, v 1, v 2] + Florida.reemployment.app [v 0, v 1, v 3] }

/-- When the Florida tax is deducted, IRC 164(a) and 461. -/
def floridaDeductionInputs : List Input :=
  [bizYesNo "deductedLater" "Is the Florida tax of this year deducted only in a later year, for example because it is paid then and the corporation uses the cash method?",
   amt "otherYearsTax" "Florida corporate income tax of other years that is deducted this year"]
/-- Florida's tax of this year, from the first five answers. -/
def floridaYear : Expr := Florida.corporateTax.app [v 0, v 1, v 2, v 3, v 4]

/-- Florida first, then federal: Florida's tax is deductible for the federal tax and added back for its own. -/
def corporateFederal : Rule :=
  { fn := "FederalCorporateTaxAfterFlorida", title := "Federal corporate tax after deducting Florida tax", jur := "combined", cat := "income"
    records := ["fed-corporate-income-tax", "fl-corporate-income-tax"], cite := "IRC 11(b), 164(a)(3); s. 220.13(1)(a)1., Fla. Stat. (2026)"
    doc := "the 21% federal corporate income tax on income left after the deduction for Florida corporate income tax: the tax of this year unless it is deducted later, and tax of other years that is deducted now."
    inputs := Florida.corporateTax.inputs ++ floridaDeductionInputs
    body := .letE "floridaTax" (.ifEq (v 5) 1 0 floridaYear) (corporate.app [v 0 - v 7 - v 6]) }

def corporateBoth : Rule :=
  { fn := "CorporateIncomeTaxesCombined", title := "Federal and Florida corporate income taxes together", jur := "combined", cat := "income"
    records := corporateFederal.records, cite := corporateFederal.cite
    doc := "Florida corporate income tax plus the federal tax on what remains after it."
    inputs := corporateFederal.inputs
    body := floridaYear + corporateFederal.app [v 0, v 1, v 2, v 3, v 4, v 5, v 6] }

/-- Computed on the exact net earnings and rounded once. The profit limit of $100 million keeps the exact product inside 64 bits. -/
def seTax : Rule :=
  { fn := "SelfEmploymentTax", title := "Self-employment tax", jur := "federal", cat := "income", records := ["fed-self-employment-tax"], cite := "IRC 1401, 1402; 26 CFR 301.6313-1"
    doc := "Social Security (12.4%) and Medicare (2.9%) tax on 92.35% of an owner's business profit, computed exactly and rounded once. The 0.9% Additional Medicare Tax is separate."
    inputs := [amt "profit" "Net profit of one person from all their businesses, with their share from partnerships" maxWages, amt "ssWages" "Wages, tips and railroad pay of this person on which Social Security or railroad tier 1 tax was already paid this year"]
    body := .letE "scaled" (v 0 * (rateScale * 2 - (seSsRate + seMedRate))) <|
      .letE "room" (.max 0 (ssWageBase - v 1) * (rateScale * 2)) <|
      .ifLe (seFloor * (rateScale * 2)) (v 2) (halfUp.app [.min (v 2) (v 3) * seSsRate + v 2 * seMedRate, rateScale * 2 * rateScale]) 0 }

def ownerTaxable : Rule :=
  { fn := "OwnerTaxableIncome", title := "Owner's taxable income", jur := "federal", cat := "income", records := ["fed-individual-income-tax", "fed-self-employment-tax"]
    cite := "IRC 63(b), (c); 164(f)"
    doc := "business and other income, less half the self-employment tax, the standard deduction, the qualified business income deduction and the other deductions that do not need itemizing; never below zero."
    inputs := [signed "income" "Business profit and other ordinary income, less adjustments such as the owner's health insurance and retirement plan but not the self-employment tax; negative for a loss", amt "seTax" "Self-employment tax of the year (half of it is deducted)", amt "qbiDeduction" "Qualified business income deduction, or zero", statusJointSurvivor] ++ deductionInputs ++
      [amt "otherDeductions" "Other deductions allowed without itemizing: for people aged 65 or older, tips, overtime, car loan interest and cash gifts to charity, each after its own limits"]
    body := .max 0 (v 0 - halfUp.app [v 1, 2] - standardDeduction.app [v 3, v 4, v 5, v 6, v 7] - v 2 - v 8) }

/-- The step most estimates skip: the deduction is 20% of profit after the deductible half of the self-employment tax, not of profit. A loss stays a loss, because it counts in the next year. -/
def qbiIncome : Rule :=
  { fn := "QualifiedBusinessIncome", title := "Qualified business income of a sole owner", jur := "federal", cat := "income", records := ["fed-qbi-deduction", "fed-self-employment-tax"]
    cite := "IRC 199A(c)(1) to (4), 164(f); 26 CFR 1.199A-3(b)(1)(vi)"
    doc := "a sole owner's business profit less the deductible half of the self-employment tax, the owner's health insurance and retirement deductions, items that do not count and losses carried over. A negative result gives no deduction this year and counts in the next, unless the loss comes from a service business whose owner has a high income: then it never counts. A partner or an S corporation shareholder starts from the income reported on Schedule K-1 instead."
    inputs := [signed "profit" "Net profit from the business; negative for a loss", amt "seTax" "Self-employment tax of the year on this profit",
      amt "ownerDeductions" "Deductions for the owner's own health insurance and retirement plan that belong to this business",
      amt "notCounted" "Part of the profit that does not count: tips that are deducted under section 224, capital gains, dividends, and interest that does not belong to the business",
      amt "earlierLoss" "Qualified business loss carried over from last year, as a positive amount"]
    body := v 0 - halfUp.app [v 1, 2] - v 2 - v 3 - v 4 }

def tangibleExemption : Param := ⟨"flTangibleExemption", 2500000, "cents", "$25,000", "s. 196.183(1), Fla. Stat. (2026)", "florida/statutes/txt/ch196.txt",
  "Each tangible personal property tax return is eligible for an exemption from ad valorem taxation of up to $25,000 of assessed value."⟩
def tangibleTaxable : Rule :=
  { fn := "FloridaTangibleTaxableValue", title := "Taxable value of business equipment", jur := "florida", cat := "property", records := ["fl-property-tangible-personal"]
    cite := "s. 196.183(1), Fla. Stat. (2026)"
    doc := "the assessed value of furniture, machines and tools at one site after the $25,000 exemption. The return (Form DR-405) must be filed on time to get the exemption."
    inputs := [amt "assessed" "Assessed value of the equipment at one site"]
    body := .max 0 (v 0 - tangibleExemption) }

/-! ## Theorems -/

/-- **A paycheck is conserved: take-home pay plus taxes withheld plus benefits in kind equals the wages.**
Law: IRC 3403 makes the employer liable for exactly what must be withheld; IRC 3401(a): wages include "the cash value of all remuneration (including benefits) paid in any medium other than cash".
Says: take-home pay is between zero and the wages paid in money, and whenever the taxes do not exceed that money, take-home pay, the four taxes and the part not paid in money add up to the wages to the cent.
Why: this is the identity a payroll register is reconciled with. It fails in software that rounds net pay on its own, or that pays out the value of a company car.
Limits: if the employee asks for more extra withholding than the check can bear, take-home pay is zero and the shortfall is not modelled. -/
theorem paycheck_conserved (w p st bx o d c e y x b n : Int) (hn : 0 ≤ n ∧ n ≤ w) (h : 0 ≤ withheld.run [w, p, st, bx, o, d, c, e, y, x, b]) :
    0 ≤ netPay.run [w, p, st, bx, o, d, c, e, y, x, b, n] ∧ netPay.run [w, p, st, bx, o, d, c, e, y, x, b, n] ≤ w - n ∧
    (withheld.run [w, p, st, bx, o, d, c, e, y, x, b] ≤ w - n → netPay.run [w, p, st, bx, o, d, c, e, y, x, b, n] + withheld.run [w, p, st, bx, o, d, c, e, y, x, b] + n = w) := by
  have r : netPay.run [w, p, st, bx, o, d, c, e, y, x, b, n] = max 0 (w - n) - min (max 0 (w - n)) (withheld.run [w, p, st, bx, o, d, c, e, y, x, b]) := rfl
  rw [r]; omega

/-- **An exempt employee still pays Social Security and Medicare.**
Law: IRC 3402(n); IRS Pub. 15-T (2026): with the claim on Form W-4 there is "no federal income tax withheld"; IRC 3101 has no such exception.
Says: of $2,000 every two weeks an exempt single employee has $153.00 withheld and takes home $1,847.00; without the claim $309.15 and $1,690.85. With $200 going to a 401(k) plan, income tax withholding falls by $24.00 and the other taxes stay. If $300 of
the $2,000 is the use of a car, take-home pay falls by exactly $300.
Why: this rule once took $309.15 from the exempt employee as well. -/
theorem paycheck_exempt : withheld.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 1, 0] = 15300 ∧ netPay.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0] = 184700 ∧
    withheld.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0] = 30915 ∧ netPay.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] = 169085 ∧
    withheld.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 0, 20000] = 28515 ∧ netPay.run [200000, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0, 30000] = 139085 := by decide +kernel

/-- **Required taxes never exceed 46% of a paycheck (plus two cents of rounding), so take-home pay is never negative.**
Law: top rates of 37% (IRC 1(j)(2)), 6.2%, 1.45% and 0.9% (IRC 3101).
Says: for an employee with no other income and no extra amount on Form W-4, the four withheld taxes lie between zero and 46% of the wages plus two cents, and never exceed the wages.
Why: a system-wide check over all four rules at once. Sign errors, unit errors or an overlap between the Social Security and Additional Medicare ranges would break it.
Limits: other income (Step 4a) and extra withholding (Step 4c) can exceed a small paycheck; they are excluded here. So is a nonresident alien, for whom Pub. 15-T adds pay that was never earned; that is a condition of the rule. -/
theorem withheld_bounds (w p st bx d c y x b : Int) (hw : 0 ≤ w) (hp : 1 ≤ p) (hd : 0 ≤ d) (hc : 0 ≤ c) (hb : 0 ≤ b) :
    0 ≤ withheld.run [w, p, st, bx, 0, d, c, 0, y, x, b] ∧ 100 * withheld.run [w, p, st, bx, 0, d, c, 0, y, x, b] ≤ 46 * w + 200 ∧
    withheld.run [w, p, st, bx, 0, d, c, 0, y, x, b] ≤ w := by
  have r : withheld.run [w, p, st, bx, 0, d, c, 0, y, x, b] =
    federalWithholding.run [max 0 (w - b), p, st, bx, 0, d, c, 0, x] + ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y] := rfl
  obtain ⟨f0, f1⟩ := withholding_bounds (max 0 (w - b)) p st bx d c x (by omega) hp hd hc
  obtain ⟨a, a', g, h⟩ := fica_bounds w y hw
  have s : ssEmployee.run [w, y] = (min w (max 0 (18450000 - y)) * 6200 + 100000 / 2) / 100000 := rfl
  have m : medicareEmployee.run [w] = (w * 1450 + 100000 / 2) / 100000 := rfl
  have k : additionalMedicare.run [w, y] = (min w (max 0 (w + y - 20000000)) * 900 + 100000 / 2) / 100000 := rfl
  have hm : max 0 (w - b) ≤ w := by omega
  rw [r]
  generalize max 0 (w - b) = u at *
  refine ⟨by omega, by omega, ?_⟩
  by_cases h4 : 4 ≤ w
  · have t1 : 100000 * ssEmployee.run [w, y] ≤ 6200 * w + 50000 := by rw [s]; omega
    have t2 : 100000 * medicareEmployee.run [w] ≤ 1450 * w + 50000 := by rw [m]; omega
    have t3 : 100000 * additionalMedicare.run [w, y] ≤ 900 * w + 50000 := by rw [k]; omega
    omega
  · have t1 : ssEmployee.run [w, y] = 0 := by rw [s]; omega
    have t2 : medicareEmployee.run [w] = 0 := by rw [m]; omega
    have t3 : additionalMedicare.run [w, y] = 0 := by rw [k]; omega
    omega

/-- **The employer's payroll taxes are the sum of the four, never more than 20.05% of wages.**
Law: 6.2% + 1.45% (IRC 3111), at most 6% FUTA (IRC 3301), at most 6.4% reemployment tax for an employer without a penalty rate (s. 443.131: 5.4%, plus 1% with a short-time compensation plan).
Says: the total is non-negative and at most 20.05% of the paycheck plus two cents, for every year-to-date position, credit reduction and Florida rate.
Why: gives a business a safe upper limit for budgeting, valid for any employee.
Limits: an employer who is already at the highest rate and broke the rules on moving employees to another employer's record pays 2% more (s. 443.131(3)(g)3.a.). The rule accepts no such rate, and that there is none is a condition. -/
theorem employer_bounds (w y cr r : Int) (hw : 0 ≤ w) (hc : 0 ≤ cr ∧ cr ≤ 5400) (hr : 0 ≤ r ∧ r ≤ 6400) :
    0 ≤ employerTaxes.run [w, y, cr, r] ∧ 10000 * employerTaxes.run [w, y, cr, r] ≤ 2005 * w + 20000 := by
  have e : employerTaxes.run [w, y, cr, r] = ssEmployer.run [w, y] + medicareEmployer.run [w] + futa.run [w, y, cr] + Florida.reemployment.run [w, y, r] := rfl
  have s : ssEmployer.run [w, y] = (min w (max 0 (18450000 - y)) * 6200 + 100000 / 2) / 100000 := rfl
  have m : medicareEmployer.run [w] = (w * 1450 + 100000 / 2) / 100000 := rfl
  have hb : ∀ base rate top : Int, 0 ≤ rate → rate ≤ top → 0 ≤ min w (max 0 (base - y)) * rate ∧ min w (max 0 (base - y)) * rate ≤ w * top := by
    intro base rate top h0 h1
    exact ⟨Int.mul_nonneg (by omega) h0, Int.le_trans (Int.mul_le_mul_of_nonneg_left h1 (by omega)) (Int.mul_le_mul_of_nonneg_right (by omega) (by omega))⟩
  have f : futa.run [w, y, cr] = (min w (max 0 (700000 - y)) * (6000 - (5400 - cr)) + 100000 / 2) / 100000 := rfl
  have g : Florida.reemployment.run [w, y, r] = (min w (max 0 (700000 - y)) * r + 100000 / 2) / 100000 := rfl
  have h1 := hb 700000 (6000 - (5400 - cr)) 6000 (by omega) (by omega)
  have h2 := hb 700000 r 6400 hr.1 hr.2
  rw [e, s, m, f, g]; omega

/-- With no exemption and nothing free of income tax only, the four withholding rules are applied to the same wages. -/
theorem withheld_plain (w p st bx o d c x y : Int) (h : 0 ≤ w) : withheld.run [w, p, st, bx, o, d, c, x, y, 0, 0] =
    federalWithholding.run [w, p, st, bx, o, d, c, x, 0] + ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y] := by
  show federalWithholding.run [max 0 (w - 0), p, st, bx, o, d, c, x, 0] + _ + _ + _ = _
  rw [show max 0 (w - 0) = w by omega]; rfl

/-- **Corporate year: Florida's tax is computed on income before itself, and the federal tax on income after the Florida tax that is deducted this year.**
Law: IRC 164(a)(3) allows a deduction for state income taxes "for the taxable year within which paid or accrued"; s. 220.13(1)(a)1. adds back to Florida's base "the amount of any tax upon or measured by income ... paid or accrued as a liability to
the District of Columbia or any state of the United States which is deductible from gross income" for federal purposes.
Says: federal tax is the nearest cent to 21% of income less the deduction. The deduction is this year's Florida tax, which depends only on the five answers of the Florida rule, or nothing if that tax is deducted in a later year, plus tax of
other years that is deducted now. There is no circular computation.
Why: the two bases refer to each other, and spreadsheets often solve this by iteration or ignore the deduction. The add-back removes the circle. -/
theorem corporate_order (i a g d m l o : Int) :
    Nearest (corporateFederal.run [i, a, g, d, m, l, o]) (max 0 (i - (if l = 1 then 0 else Florida.corporateTax.run [i, a, g, d, m]) - o) * 21000) 100000 ∧
    corporateBoth.run [i, a, g, d, m, l, o] = Florida.corporateTax.run [i, a, g, d, m] + corporateFederal.run [i, a, g, d, m, l, o] :=
  ⟨(corporate_correct (i - (if l = 1 then 0 else Florida.corporateTax.run [i, a, g, d, m]) - o)).1, rfl⟩

/-- **A Florida tax that is deducted next year does not lower this year's federal tax.**
Law: IRC 164(a), 461; 26 CFR 1.461-4(g)(6).
Says: on $100,000 of income, all in Florida, the federal tax is $20,422.50 if the Florida tax of $2,750.00 is deducted this year and $21,000.00 if it is deducted later; both taxes together are $23,172.50 or $23,750.00.
Why: these rules once deducted the tax of the year in every case. -/
theorem corporate_deducted_later : corporateFederal.run [10000000, 1000000, 0, 0, 0, 0, 0] = 2042250 ∧ corporateFederal.run [10000000, 1000000, 0, 0, 0, 1, 0] = 2100000 ∧
    corporateBoth.run [10000000, 1000000, 0, 0, 0, 0, 0] = 2317250 ∧ corporateBoth.run [10000000, 1000000, 0, 0, 0, 1, 0] = 2375000 ∧
    corporateFederal.run [10000000, 1000000, 0, 0, 0, 1, 275000] = 2042250 := by decide +kernel

/-- **For a Florida-only corporation, earning more always leaves at least as much after tax.**
Law: IRC 11(b); ss. 220.11, 220.14.
Says: for a full year with the whole $50,000 exemption and incomes x ≤ y, with the Florida tax deducted in the same year, income after both taxes at y is at least that at x, to the cent. The combined tax never exceeds 25.345% of income (21% + 5.5% x 79%) plus one cent.
Why: rules out a cliff, including at the $50,000 exemption, and gives the true combined top rate; adding 21 and 5.5 to 26.5 overstates it. -/
theorem corporate_no_cliff (x y : Int) (hx : 0 ≤ x) (h : x ≤ y) :
    x - corporateBoth.run [x, 1000000, 0, 0, 0, 0, 0] ≤ y - corporateBoth.run [y, 1000000, 0, 0, 0, 0, 0] ∧
    100000 * corporateBoth.run [x, 1000000, 0, 0, 0, 0, 0] ≤ 25345 * x + 100000 := by
  have e : ∀ z, corporateBoth.run [z, 1000000, 0, 0, 0, 0, 0] = Florida.corporateTax.run [z, 1000000, 0, 0, 0] +
      (max 0 (z - Florida.corporateTax.run [z, 1000000, 0, 0, 0] - 0) * 21000 + 100000 / 2) / 100000 := fun _ => rfl
  rw [e, e, Florida.corporateTax_eval, Florida.corporateTax_eval]; omega

theorem seTax_eval (p w : Int) : seTax.run [p, w] = if 40000 * 200000 ≤ p * 184700 then
    (min (p * 184700) (max 0 (18450000 - w) * 200000) * 12400 + p * 184700 * 2900 + 200000 * 100000 / 2) / (200000 * 100000) else 0 := rfl

/-- **Self-employment tax: 12.4% up to the wage base plus 2.9%, on exactly 92.35% of profit, rounded once.**
Law: IRC 1401(a), (b)(1); 1402(a)(12), (b); 26 CFR 301.6313-1 (fractions of a cent count until the end).
Says: for a profit whose net earnings reach $400, the tax is the nearest cent to 12.4% of min(0.9235 profit, $184,500 - wages) plus 2.9% of 0.9235 profit; below that it is zero.
Why: this is the owner's largest payroll-type tax. Rounding net earnings first can move the result by a cent. -/
theorem seTax_correct (p w : Int) :
    (40000 * 10000 ≤ p * 9235 → Nearest (seTax.run [p, w]) (min (p * 9235) (max 0 (18450000 - w) * 10000) * 124 + p * 9235 * 29) 10000000) ∧
    (p * 9235 < 40000 * 10000 → seTax.run [p, w] = 0) := by
  rw [seTax_eval]; unfold Nearest; omega

/-- **Filling in Schedule SE line by line gives the same tax to within one cent.**
Law: Schedule SE (Form 1040) computes net earnings, the Social Security part and the Medicare part on separate lines.
Says: rounding each of the three lines to the cent and adding differs from the exact tax by at most one cent, for every profit and any wages.
Why: two correct programs may disagree by this cent. The theorem says how far apart they can be, so a larger difference is a bug. -/
theorem seTax_lines (p w : Int) :
    seTax.run [p, w] - 1 ≤ seSs.run [seNet.run [p], w] + seMed.run [seNet.run [p]] ∧
    seSs.run [seNet.run [p], w] + seMed.run [seNet.run [p]] ≤ seTax.run [p, w] + 1 := by
  have s : ∀ n, seSs.run [n, w] = if 40000 ≤ n then (min n (max 0 (18450000 - w)) * 12400 + 100000 / 2) / 100000 else 0 := fun _ => rfl
  have m : ∀ n, seMed.run [n] = if 40000 ≤ n then (n * 2900 + 100000 / 2) / 100000 else 0 := fun _ => rfl
  rw [seTax_eval, s, m, seNet_eval]
  repeat' split
  all_goals omega

/-- **Owner's taxable income: deductions come off once each, and never push it below zero.**
Law: IRC 164(f)(1) ("one-half of the taxes imposed by section 1401"), IRC 63(b), (c), (f).
Says: the result is the larger of zero and income - (half the self-employment tax, to the nearest cent) - standard deduction - business income deduction - the other deductions of people who do not itemize. The standard deduction is that of the rule
`StandardDeduction` for the same answers, whatever they are.
Why: deducting the whole self-employment tax, or forgetting the half, is a common error in owner estimates. -/
theorem ownerTaxable_correct (i s q st sp n dep e o : Int) :
    ∃ h, Nearest h s 2 ∧ ownerTaxable.run [i, s, q, st, sp, n, dep, e, o] = max 0 (i - h - standardDeduction.run [st, sp, n, dep, e] - q - o) :=
  ⟨halfUp.run [s, 2], halfUp_nearest s 2 (by decide), rfl⟩

/-- **A separate return next to a spouse who itemizes: no standard deduction.**
Law: IRC 63(c)(6)(A).
Says: $50,000 of income stays $50,000 of taxable income, and is $33,900 if neither spouse itemizes.
Why: this rule once gave $33,900 in both cases. -/
theorem ownerTaxable_spouse_itemizes : ownerTaxable.run [5000000, 0, 0, 3, 1, 0, 0, 0, 0] = 5000000 ∧ ownerTaxable.run [5000000, 0, 0, 3, 0, 0, 0, 0, 0] = 3390000 := by decide +kernel

/-- **Qualified business income is profit after the deductible half of the self-employment tax and the owner's other business deductions, and a loss stays a loss.**
Law: IRC 164(f)(1); 199A(c)(2): a net amount "less than zero ... shall be treated as a loss from a qualified trade or business in the succeeding taxable year"; (c)(3)(B), (c)(4)(D); 26 CFR 1.199A-3(b)(1)(vi) counts "the deductible portion of the tax on
self-employment income under section 164(f), the self-employed health insurance deduction under section 162(l), and the deduction for contributions to qualified retirement plans" as deductions of the business.
Says: the result is profit - (half the self-employment tax, to the nearest cent) - owner's deductions - items that do not count - loss carried over, using the same half as the owner's taxable income. A loss of $1,000 gives -$1,000.
Why: taking 20% of the full profit overstates the deduction. Using one shared half keeps the two places on the return consistent. A floor at zero, which this rule once had, loses the amount to carry forward.
Limits: how much of the owner's deductions belongs to which business is for the caller. The loss of a service business of an owner above the income threshold is not carried, or only in part (26 CFR 1.199A-5(a)(2)); the conditions of the rule exclude it, see `qbiIncome_service_loss`. -/
theorem qbiIncome_correct (p s d x l : Int) :
    (∃ h, Nearest h s 2 ∧ qbiIncome.run [p, s, d, x, l] = p - h - d - x - l ∧ ∀ q st sp n dep e o, ownerTaxable.run [p, s, q, st, sp, n, dep, e, o] = max 0 (p - h - standardDeduction.run [st, sp, n, dep, e] - q - o)) ∧
    qbiIncome.run [-100000, 0, 0, 0, 0] = -100000 :=
  ⟨⟨halfUp.run [s, 2], halfUp_nearest s 2 (by decide), rfl, fun _ _ _ _ _ _ _ => rfl⟩, by decide +kernel⟩

/-- **What a carried loss does in the next year, and when it must stay out.**
Law: IRC 199A(c)(2) (a loss counts in the next year); 26 CFR 1.199A-5(a)(2): of a specified service business "no qualified business income (QBI) ... may be taken into account by any individual whose taxable income exceeds the phase-in range".
Says: a loss of $1,000 gives -$1,000. Entered next year beside a profit of $100,000, it leaves $99,000; without it, $100,000.
Why: a baker's loss is carried, so the next year starts from $99,000. A consultant with $400,000 of taxable income had a loss that never counts, so the next year starts from $100,000. The rule gave -$1,000 to both and called it carried. A condition now asks whether the owner may use the result.
Covers: QualifiedBusinessIncome -/
theorem qbiIncome_service_loss : qbiIncome.run [-100000, 0, 0, 0, 0] = -100000 ∧ qbiIncome.run [10000000, 0, 0, 0, 100000] = 9900000 ∧ qbiIncome.run [10000000, 0, 0, 0, 0] = 10000000 := by decide +kernel

/-- **Equipment worth up to $25,000 is not taxed, and above that only the excess is.**
Law: s. 196.183(1), Fla. Stat.
Says: the taxable value is zero for assessed values up to $25,000 and exactly $25,000 less than the assessed value above it.
Why: the exemption is an amount taken off, not a cliff: one dollar over the limit adds one dollar of taxable value.
Limits: one return per site; the assessed value is set by the Property Appraiser and is an input. -/
theorem tangibleTaxable_correct (a : Int) :
    (a ≤ 2500000 → tangibleTaxable.run [a] = 0) ∧ (2500000 ≤ a → tangibleTaxable.run [a] = a - 2500000) := by
  have r : tangibleTaxable.run [a] = max 0 (a - 2500000) := rfl
  rw [r]; omega

def compositeRules : List Rule := [withheld, netPay, employerTaxes, corporateFederal, corporateBoth, seTax, ownerTaxable, qbiIncome, tangibleTaxable]
def compositeParams : List Param := [tangibleExemption]
example : compositeRules.all (·.safe) = true := by decide +kernel
end TaxKernel.Composite
