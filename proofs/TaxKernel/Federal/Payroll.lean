import TaxKernel.Common
/-!
# Federal payroll taxes, 2026: Social Security, Medicare, Additional Medicare, FUTA, supplemental wages, backup withholding,
self-employment tax

Law: IRC 3101, 3102, 3111, 3121(a)(1) (employee and employer FICA), 3301, 3302, 3306(b)(1) (FUTA), 3402(g) and 3406 (flat-rate withholding),
1401 and 1402 (self-employment). The Social Security wage base is announced each year in the Federal Register.

Every per-paycheck rule takes the wages already paid this year to the same employee by the same employer ("ytd"), because each limit in the
statute is a calendar-year limit per employer.
-/
namespace TaxKernel.Federal
open TaxKernel

def ssRateEmployee : Param := ⟨"ssRateEmployee", 6200, "rate", "6.2 percent", "IRC 3101(a)", "federal/usc/sections/s3101.txt",
  "on the income of every individual a tax equal to 6.2 percent of the wages"⟩
def ssRateEmployer : Param := ⟨"ssRateEmployer", 6200, "rate", "6.2 percent", "IRC 3111(a)", "federal/usc/sections/s3111.txt",
  "with respect to having individuals in his employ, equal to 6.2 percent of the wages"⟩
def ssWageBase : Param := ⟨"ssWageBase", 18450000, "cents", "$184,500", "Social Security Act 230; 90 FR (Nov. 2025), SSA notice for 2026",
  "federal/pubs/fr-2025-19763-ssa-2026.raw.txt",
  "The OASDI contribution and benefit base is $184,500 for remuneration paid in 2026 and self-employment income earned in tax years beginning in 2026."⟩
def medRateEmployee : Param := ⟨"medicareRateEmployee", 1450, "rate", "1.45 percent", "IRC 3101(b)(1)", "federal/usc/sections/s3101.txt",
  "on the income of every individual a tax equal to 1.45 percent of the wages"⟩
def medRateEmployer : Param := ⟨"medicareRateEmployer", 1450, "rate", "1.45 percent", "IRC 3111(b)", "federal/usc/sections/s3111.txt",
  "with respect to having individuals in his employ, equal to 1.45 percent of the wages"⟩
def addMedRate : Param := ⟨"additionalMedicareRate", 900, "rate", "0.9 percent", "IRC 3101(b)(2)", "federal/usc/sections/s3101.txt",
  "a tax equal to 0.9 percent of wages which are received with respect to employment"⟩
def addMedWithholdFrom : Param := ⟨"additionalMedicareWithholdFrom", 20000000, "cents", "$200,000", "IRC 3102(f)(1)", "federal/usc/sections/s3102.txt",
  "shall only apply to the extent to which the taxpayer receives wages from the employer in excess of $200,000"⟩
def futaRate : Param := ⟨"futaRate", 6000, "rate", "6 percent", "IRC 3301", "federal/usc/sections/s3301.txt",
  "equal to 6 percent of the total wages"⟩
def futaWageBase : Param := ⟨"futaWageBase", 700000, "cents", "$7,000", "IRC 3306(b)(1)", "federal/usc/sections/s3306.txt",
  "equal to $7,000 with respect to employment has been paid to an individual by an employer during any calendar year"⟩
def futaCreditRate : Param := ⟨"futaCreditRate", 5400, "rate", "5.4 percent", "IRC 3302(b)", "federal/usc/sections/s3302.txt",
  "or to a rate of 5.4 percent, whichever rate is lower"⟩
def suppRate : Param := ⟨"supplementalRate", 22000, "rate", "22%", "26 CFR 31.3402(g)-1(a)(7); IRS Pub. 15 (2026), sec. 7", "federal/pubs/p15-2026.raw.txt",
  "Withhold a flat 22% (no other percentage allowed)."⟩
def suppHighRate : Param := ⟨"supplementalHighRate", 37000, "rate", "37%", "26 CFR 31.3402(g)-1(a)(2); IRS Pub. 15 (2026), sec. 7", "federal/pubs/p15-2026.raw.txt",
  "exceeds $1 million, the excess is subject to withholding at 37%"⟩
def suppHighFrom : Param := ⟨"supplementalHighFrom", 100000000, "cents", "$1 million", "26 CFR 31.3402(g)-1(a)(2); IRS Pub. 15 (2026), sec. 7", "federal/pubs/p15-2026.raw.txt",
  "exceeds $1 million, the excess is subject to withholding at 37%"⟩
def backupRate : Param := ⟨"backupWithholdingRate", 24000, "rate", "24%", "IRC 3406(a)(1); IRS Pub. 15 (2026)", "federal/pubs/p15-2026.raw.txt",
  "The backup withholding rate remains 24%"⟩
def seSsRate : Param := ⟨"selfEmploymentSsRate", 12400, "rate", "12.4 percent", "IRC 1401(a)", "federal/usc/sections/s1401.txt",
  "a tax equal to 12.4 percent of the amount of the self-employment income"⟩
def seMedRate : Param := ⟨"selfEmploymentMedicareRate", 2900, "rate", "2.9 percent", "IRC 1401(b)(1)", "federal/usc/sections/s1401.txt",
  "a tax equal to 2.9 percent of the amount of the self-employment income"⟩
def seFloor : Param := ⟨"selfEmploymentFloor", 40000, "cents", "$400", "IRC 1402(b)(2)", "federal/usc/sections/s1402.txt",
  "the net earnings from self-employment, if such net earnings for the taxable year are less than $400."⟩

/-- One paycheck. $100 million is far above any real one and keeps every product inside int64. -/
def checkInputs (w y : String) : List Input :=
  [amt "wages" w 10000000000, amt "ytdWages" y]

/-- `rate` on the part of this payment that falls below a yearly limit. -/
def cappedBody (base rate : Param) : Expr :=
  .letE "covered" (.min (v 0) (.max 0 (base - v 1))) (atRate (v 2) rate)
/-- `rate` on the part of this payment that falls above a yearly limit. -/
def excessBody (from_ rate : Param) : Expr :=
  .letE "over" (.min (v 0) (.max 0 (v 0 + v 1 - from_))) (atRate (v 2) rate)

def ytdFica := "Social Security wages already paid to this employee this year by this employer"

def ssEmployee : Rule :=
  { fn := "SocialSecurityEmployee", title := "Social Security, employee share", jur := "federal", cat := "payroll"
    records := ["fed-social-security-employee", "fed-social-security-employer"], cite := "IRC 3101(a), 3121(a)(1); 26 CFR 31.3102-1(d)"
    doc := "the 6.2% Social Security tax withheld from one paycheck, on wages up to the yearly wage base."
    inputs := checkInputs "Social Security wages in this paycheck" ytdFica, body := cappedBody ssWageBase ssRateEmployee }
def ssEmployer : Rule :=
  { ssEmployee with
    fn := "SocialSecurityEmployer", title := "Social Security, employer share", cite := "IRC 3111(a), 3121(a)(1)"
    doc := "the employer's own 6.2% Social Security tax on one paycheck, on wages up to the yearly wage base."
    body := cappedBody ssWageBase ssRateEmployer }
def medicareEmployee : Rule :=
  { fn := "MedicareEmployee", title := "Medicare, employee share", jur := "federal", cat := "payroll"
    records := ["fed-medicare-employee", "fed-medicare-employer"], cite := "IRC 3101(b)(1); 26 CFR 31.3102-1(d)"
    doc := "the 1.45% Medicare tax withheld from one paycheck. There is no wage limit."
    inputs := [amt "wages" "Medicare wages in this paycheck" 10000000000], body := atRate (v 0) medRateEmployee }
def medicareEmployer : Rule :=
  { medicareEmployee with
    fn := "MedicareEmployer", title := "Medicare, employer share", cite := "IRC 3111(b)"
    doc := "the employer's own 1.45% Medicare tax on one paycheck. There is no wage limit.", body := atRate (v 0) medRateEmployer }
def additionalMedicare : Rule :=
  { fn := "AdditionalMedicareWithheld", title := "Additional Medicare Tax withheld", jur := "federal", cat := "payroll"
    records := ["fed-additional-medicare-withholding"], cite := "IRC 3101(b)(2), 3102(f)(1)"
    doc := "the 0.9% Additional Medicare Tax an employer withholds on wages it has paid this employee above $200,000 this year. The employer pays no matching share."
    inputs := checkInputs "Medicare wages in this paycheck" "Medicare wages already paid to this employee this year by this employer"
    body := excessBody addMedWithholdFrom addMedRate }
def futa : Rule :=
  { fn := "FutaTax", title := "Federal unemployment tax (FUTA)", jur := "federal", cat := "payroll"
    records := ["fed-futa", "fed-futa-credit-reduction"], cite := "IRC 3301, 3302(a)-(c), 3306(b)(1)"
    doc := "the employer's federal unemployment tax on one paycheck: 6% of the first $7,000 a year, less the 5.4% credit for state unemployment tax paid in full and on time, plus any credit reduction for the state (Florida: none for 2026)."
    inputs := checkInputs "FUTA wages in this paycheck" "FUTA wages already paid to this employee this year by this employer" ++
      [⟨"creditReduction", "rate", 0, 5400, "Credit reduction rate for the state, per 100,000 of wages (0 for Florida in 2026)"⟩]
    body := .letE "covered" (.min (v 0) (.max 0 (futaWageBase - v 1))) (atRate (v 3) (futaRate - (futaCreditRate - v 2))) }
def supplemental : Rule :=
  { fn := "SupplementalWageWithheld", title := "Flat-rate withholding on supplemental wages", jur := "federal", cat := "payroll"
    records := ["fed-withholding-supplemental-wages"], cite := "26 CFR 31.3402(g)-1(a); IRS Pub. 15 (2026), sec. 7"
    doc := "federal income tax withheld from a bonus or other supplemental payment under the flat-rate method: 22%, and 37% on the part above $1 million for the year."
    inputs := [amt "payment" "This supplemental payment" 10000000000, amt "ytdSupplemental" "Supplemental wages already paid to this employee this year",
      ⟨"exempt", "choice:No,Yes", 0, 1, "Did the employee claim on this year's Form W-4 to be exempt from income tax withholding? It stops the 22% but not the 37%"⟩,
      ⟨"highRateOnAll", "choice:No,Yes", 0, 1, "If this payment passes $1 million for the year: does the employer withhold 37% on all of it, as it may?"⟩]
    body :=
      .letE "under" (.min (v 0) (.max 0 (suppHighFrom - v 1))) <|
      .letE "over" (.min (v 0) (.max 0 (v 0 + v 1 - suppHighFrom))) <|
      .letE "lowRate" (.ifEq (v 2) 1 0 suppRate) <|
      .letE "rateUnder" (.ifEq (v 3) 1 (.ifLe 1 (v 5) suppHighRate (v 6)) (v 6)) <|
      halfUp.app [v 4 * v 7 + v 5 * suppHighRate, rateScale] }
def backup : Rule :=
  { fn := "BackupWithholding", title := "Backup withholding", jur := "federal", cat := "withholding"
    records := ["fed-backup-withholding"], cite := "IRC 3406(a)(1)"
    doc := "the 24% withheld from a reportable payment when the payee gave no valid taxpayer number."
    inputs := [amt "payment" "Reportable payment"], body := atRate (v 0) backupRate }

/-! ### Self-employment tax -/

def seNet : Rule :=
  { fn := "SelfEmploymentNetEarnings", title := "Net earnings from self-employment", jur := "federal", cat := "income"
    records := ["fed-self-employment-tax"], cite := "IRC 1402(a)(12), 1402(b)(2); 26 CFR 301.6313-1"
    doc := "net earnings from self-employment: business profit less one-half of the combined 15.3% rate (so 92.35% of profit), or zero if that is under $400 before rounding."
    inputs := [amt "profit" "Net profit from the trade or business"]
    body := .letE "scaled" (v 0 * (rateScale * 2 - (seSsRate + seMedRate))) <|
      .ifLe (seFloor * (rateScale * 2)) (v 1) (halfUp.app [v 1, rateScale * 2]) 0 }
def seSs : Rule :=
  { fn := "SelfEmploymentSocialSecurity", title := "Self-employment tax, Social Security part", jur := "federal", cat := "income"
    records := ["fed-self-employment-tax"], cite := "IRC 1401(a), 1402(b)(1), (2)"
    doc := "the 12.4% part of self-employment tax, on net earnings up to the wage base less wages that already bore Social Security tax. Zero if net earnings are under $400."
    inputs := [amt "netEarnings" "Net earnings from self-employment", amt "ssWages" "Social Security wages and railroad pay under tier 1 received as an employee this year"]
    body := .ifLe seFloor (v 0) (cappedBody ssWageBase seSsRate) 0 }
def seMed : Rule :=
  { fn := "SelfEmploymentMedicare", title := "Self-employment tax, Medicare part", jur := "federal", cat := "income"
    records := ["fed-self-employment-tax"], cite := "IRC 1401(b)(1), 1402(b)(2)"
    doc := "the 2.9% part of self-employment tax, on all net earnings. Zero if they are under $400."
    inputs := [amt "netEarnings" "Net earnings from self-employment"], body := .ifLe seFloor (v 0) (atRate (v 0) seMedRate) 0 }

/-! ## What the law says, as formulas -/

/-- The part of year-to-date pay that falls below a yearly limit. -/
def below (limit paid : Int) : Int := min paid limit
/-- The part of year-to-date pay that falls above a yearly limit. -/
def above (limit paid : Int) : Int := max 0 (paid - limit)

/-- **Social Security (employee): correct for each paycheck.**
Law: IRC 3101(a) "6.2 percent of the wages"; 3121(a)(1) excludes pay after the wage base has been paid; 26 CFR 31.3102-1(d) "disregard any fractional part of a cent
of such tax unless it amounts to one-half cent or more, in which case it shall be increased to 1 cent".
Says: the tax is 6.2% of the increase in "year-to-date pay below $184,500" caused by this paycheck, to the nearest cent with halves up.
Why: the specification measures the year before and after the paycheck, as the statute does. The code instead computes `min(wages, max(0, base - ytd))`. Proving the two equal
covers the paycheck that crosses the limit, where payroll code usually breaks.
Limits: "wages" must already exclude items such as section 125 premiums. -/
theorem ssEmployee_correct (w y : Int) (hw : 0 ≤ w) :
    Nearest (ssEmployee.run [w, y]) ((below 18450000 (y + w) - below 18450000 y) * 6200) 100000 := by
  show Nearest ((min w (max 0 (18450000 - y)) * 6200 + 100000 / 2) / 100000) _ _
  unfold Nearest below; omega

/-- **Social Security: on one paycheck the employer's share is computed as the same amount as the employee's.**
Law: IRC 3101(a) and 3111(a), both 6.2 percent on the same wages.
Says: the two rules return the same amount for every single paycheck.
Why: a difference between the two rates or the two wage bases would be a mistake in one of the rules.
Limits: it says nothing about a quarter. The amounts withheld are rounded on each paycheck, and the employer's tax is settled on Form 941 from the wages of the whole quarter, so the two sums can differ by cents. Line 7 of Form 941
(fractions of cents) is there for that difference. The theorem `estimates_listed` calls the employer amount of a paycheck an estimate for the same reason. -/
theorem ss_shares_equal (w y : Int) : ssEmployer.run [w, y] = ssEmployee.run [w, y] := rfl

/-- **Medicare: on one paycheck the employer's share is computed as the same amount as the employee's, before Additional Medicare Tax.**
Law: IRC 3101(b)(1) and 3111(b), both 1.45 percent.
Says: the two rules agree for every single paycheck.
Why: as for Social Security, a difference would be a mistake in one of the rules.
Limits: sums over a quarter can differ by cents, which line 7 of Form 941 (fractions of cents) takes up. -/
theorem medicare_shares_equal (w : Int) : medicareEmployer.run [w] = medicareEmployee.run [w] := rfl

/-- **Medicare: 1.45% of all wages, to the nearest cent.**
Law: IRC 3101(b)(1); 26 CFR 31.3102-1(d) for rounding.
Says: the tax is 1.45% of the paycheck, rounded half up.
Why: correctness statement. -/
theorem medicare_correct (w : Int) : Nearest (medicareEmployee.run [w]) (w * 1450) 100000 := by
  show Nearest ((w * 1450 + 100000 / 2) / 100000) _ _
  unfold Nearest; omega

/-- **Additional Medicare Tax: 0.9% of pay above $200,000 for the year.**
Law: IRC 3101(b)(2) "0.9 percent of wages"; 3102(f)(1) the employer withholds on wages "in excess of $200,000", ignoring filing status and the spouse's wages.
Says: the amount withheld is 0.9% of the increase in "year-to-date pay above $200,000" caused by this paycheck, to the nearest cent.
Why: as for Social Security, the crossing paycheck is the hard case.
Limits: this is what the employer withholds. The employee's own liability depends on filing status and is settled on Form 8959. Tax on tips is withheld only as far as the employer holds money of the employee (3102(c)(1)); that is a condition of the rule. -/
theorem additionalMedicare_correct (w y : Int) (hw : 0 ≤ w) :
    Nearest (additionalMedicare.run [w, y]) ((above 20000000 (y + w) - above 20000000 y) * 900) 100000 := by
  show Nearest ((min w (max 0 (w + y - 20000000)) * 900 + 100000 / 2) / 100000) _ _
  unfold Nearest above; omega

/-- **FUTA: 6% less the state credit, on the first $7,000.**
Law: IRC 3301 "6 percent"; 3306(b)(1) "$7,000"; 3302(b) credit at 5.4 percent; 3302(c)(2) reduces the credit for states with federal loans.
Says: the tax is (6% - 5.4% + reduction) of the increase in "year-to-date pay below $7,000", to the nearest cent.
Why: correctness statement, with the credit reduction as an input because it is set state by state each November.
Limits: assumes state tax was paid in full and on time on all the same wages; otherwise the credit is smaller (Form 940 worksheet). -/
theorem futa_correct (w y r : Int) (hw : 0 ≤ w) :
    Nearest (futa.run [w, y, r]) ((below 700000 (y + w) - below 700000 y) * (6000 - (5400 - r))) 100000 := by
  have e : below 700000 (y + w) - below 700000 y = min w (max 0 (700000 - y)) := by unfold below; omega
  rw [e]
  exact halfUp_nearest (min w (max 0 (700000 - y)) * (6000 - (5400 - r))) 100000 (by decide)

/-- **FUTA: at most $42 per employee per year in a state without credit reduction.**
Law: 0.6% of $7,000 (IRC 3301, 3302, 3306(b)(1)).
Says: no single paycheck can produce more than 4,200 cents, and pay after the first $7,000 produces nothing.
Why: the $42 figure is well known to payroll staff, so it is an easy independent check of three constants at once. -/
theorem futa_max (w y : Int) (hw : 0 ≤ w) (hy : 0 ≤ y) :
    futa.run [w, y, 0] ≤ 4200 ∧ (700000 ≤ y → futa.run [w, y, 0] = 0) := by
  show (min w (max 0 (700000 - y)) * (6000 - (5400 - 0)) + 100000 / 2) / 100000 ≤ 4200 ∧
    (700000 ≤ y → (min w (max 0 (700000 - y)) * (6000 - (5400 - 0)) + 100000 / 2) / 100000 = 0)
  omega

/-- **Supplemental wages: 22% below $1 million for the year, 37% above.**
Law: 26 CFR 31.3402(g)-1(a)(2), (4)(iv) and (7); Pub. 15 (2026), section 7. The flat 22% is figured "without regard to any entries on the Form W-4 other than the entry claiming exempt status". For the payment that passes
$1 million, "an employer may subject the entire amount of such supplemental wage payment" to the 37%.
Says: withholding is 22% of the part of this payment that keeps the year at or below $1 million, or nothing on that part for an exempt employee, plus 37% of the part above, rounded once to the nearest cent.
If the payment passes $1 million and the employer chooses so, it is 37% of the whole payment.
Why: the payment that crosses $1 million must be split unless the employer chooses otherwise; applying 22% to all of it is the usual mistake.
Limits: the flat rate is allowed only under the conditions listed with the rule; otherwise the payment is added to regular wages. -/
theorem supplemental_correct (p y x h : Int) (hp : 0 ≤ p) :
    Nearest (supplemental.run [p, y, x, h])
      (if h = 1 ∧ 100000000 < y + p then p * 37000 else
        (below 100000000 (y + p) - below 100000000 y) * (if x = 1 then 0 else 22000) + (above 100000000 (y + p) - above 100000000 y) * 37000) 100000 := by
  have r : supplemental.run [p, y, x, h] = (min p (max 0 (100000000 - y)) * (if h = 1 then (if 1 ≤ min p (max 0 (p + y - 100000000)) then 37000 else if x = 1 then 0 else 22000) else if x = 1 then 0 else 22000) +
    min p (max 0 (p + y - 100000000)) * 37000 + 100000 / 2) / 100000 := rfl
  rw [r]
  by_cases p0 : p = 0
  · subst p0; unfold Nearest below above; repeat' split
    all_goals omega
  · unfold Nearest below above; repeat' split
    all_goals omega

/-- **A $300,000 bonus after $900,000: three answers.**
Law: as above.
Says: of the bonus, $100,000 is still under $1 million for the year and $200,000 is above it. Normally $96,000 is withheld (22% and 37%), for an exempt employee $74,000, and $111,000 if the employer takes 37% of the whole bonus.
Why: small enough to check by hand, and each answer the employer gives changes the amount. -/
theorem supplemental_example : supplemental.run [30000000, 90000000, 0, 0] = 9600000 ∧ supplemental.run [30000000, 90000000, 1, 0] = 7400000 ∧
    supplemental.run [30000000, 90000000, 0, 1] = 11100000 ∧ supplemental.run [1000000, 0, 1, 1] = 0 := by decide +kernel

/-- **Backup withholding: 24% to the nearest cent.**
Law: IRC 3406(a)(1): the fourth lowest rate under section 1(c), stated as 24% in Pub. 15 (2026).
Says: exactly that.
Why: correctness statement.
Limits: whether anything must be withheld is decided by the conditions of the rule: a missing or wrong taxpayer number, a payment that must be reported, a payee that is not exempt, and no payee who has applied for a number and still has time to
give it (26 CFR 31.3406(g)-3). -/
theorem backup_correct (p : Int) : Nearest (backup.run [p]) (p * 24000) 100000 := by
  show Nearest ((p * 24000 + 100000 / 2) / 100000) _ _
  unfold Nearest; omega

/-! ## A whole year of paychecks -/

/-- Tax over a sequence of paychecks, carrying year-to-date wages forward. -/
def overYear (f : Int → Int → Int) (ytd : Int) : List Int → Int
  | [] => 0
  | w :: ws => f w ytd + overYear f (ytd + w) ws

/-- If each paycheck's tax is within half a cent of its exact share, a year of n paychecks is within n half-cents. -/
theorem overYear_drift (f : Int → Int → Int) (g : Int → Int) (ws : List Int) (y : Int)
    (hw : ∀ w ∈ ws, 0 ≤ w)
    (h : ∀ w y, 0 ≤ w → Nearest (f w y) (g (y + w) - g y) 100000) :
    2 * (100000 * overYear f y ws - (g (y + ws.sum) - g y)) ≤ 100000 * ws.length ∧
    -(100000 * ws.length) ≤ 2 * (100000 * overYear f y ws - (g (y + ws.sum) - g y)) := by
  induction ws generalizing y with
  | nil => simp [overYear]
  | cons w ws ih =>
    have h1 := h w y (hw w (by simp))
    have h2 := ih (y + w) (fun x hx => hw x (by simp [hx]))
    unfold Nearest at h1
    simp only [overYear, List.sum_cons, List.length_cons, Int.natCast_add, Int.natCast_one]
    rw [← Int.add_assoc y w]
    omega

/-- **Social Security over a year: right in total, however pay is split.**
Law: IRC 3121(a)(1) sets a yearly limit; Form 941 line 7 exists for "fractions of cents".
Says: for any sequence of paychecks, the sum withheld differs from 6.2% of min(year's wages, $184,500) by at most half a cent per paycheck.
Why: the tax is annual but is collected per paycheck. This shows that carrying year-to-date wages loses nothing, whether pay comes in 12, 26 or 52 parts, and it bounds the
rounding difference that Form 941 line 7 asks employers to report.
Limits: one employer. An employee with two employers can overpay and claims the excess on Form 1040. -/
theorem ss_year (ws : List Int) (hw : ∀ w ∈ ws, 0 ≤ w) :
    2 * (100000 * overYear (fun w y => ssEmployee.run [w, y]) 0 ws - below 18450000 ws.sum * 6200) ≤ 100000 * ws.length ∧
    -(100000 * ws.length) ≤ 2 * (100000 * overYear (fun w y => ssEmployee.run [w, y]) 0 ws - below 18450000 ws.sum * 6200) := by
  have := overYear_drift (fun w y => ssEmployee.run [w, y]) (fun p => below 18450000 p * 6200) ws 0 hw
    (fun w y h => by rw [← Int.sub_mul]; exact ssEmployee_correct w y h)
  simp only [Int.zero_add] at this
  unfold below at *; omega

/-- **Additional Medicare Tax over a year: right in total, however pay is split.**
Law: IRC 3102(f)(1), a yearly $200,000 threshold per employer.
Says: the sum withheld differs from 0.9% of the year's wages above $200,000 by at most half a cent per paycheck.
Why: same reason as Social Security, for a threshold that starts the tax instead of ending it. -/
theorem additionalMedicare_year (ws : List Int) (hw : ∀ w ∈ ws, 0 ≤ w) :
    2 * (100000 * overYear (fun w y => additionalMedicare.run [w, y]) 0 ws - above 20000000 ws.sum * 900) ≤ 100000 * ws.length ∧
    -(100000 * ws.length) ≤ 2 * (100000 * overYear (fun w y => additionalMedicare.run [w, y]) 0 ws - above 20000000 ws.sum * 900) := by
  have := overYear_drift (fun w y => additionalMedicare.run [w, y]) (fun p => above 20000000 p * 900) ws 0 hw
    (fun w y h => by rw [← Int.sub_mul]; exact additionalMedicare_correct w y h)
  simp only [Int.zero_add] at this
  unfold above at *; omega

/-- **FICA taxes are never negative and never exceed the wages.**
Law: rates of 6.2%, 1.45% and 0.9%.
Says: each employee deduction lies between zero and the paycheck, and all three together stay below 9% of it (plus rounding).
Why: rules out sign errors and unit errors (dollars for cents, percent for fraction). -/
theorem fica_bounds (w y : Int) (hw : 0 ≤ w) :
    0 ≤ ssEmployee.run [w, y] ∧ 0 ≤ medicareEmployee.run [w] ∧ 0 ≤ additionalMedicare.run [w, y] ∧
    100 * (ssEmployee.run [w, y] + medicareEmployee.run [w] + additionalMedicare.run [w, y]) ≤ 9 * w + 150 := by
  show 0 ≤ (min w (max 0 (18450000 - y)) * 6200 + 100000 / 2) / 100000 ∧ 0 ≤ (w * 1450 + 100000 / 2) / 100000 ∧
    0 ≤ (min w (max 0 (w + y - 20000000)) * 900 + 100000 / 2) / 100000 ∧
    100 * ((min w (max 0 (18450000 - y)) * 6200 + 100000 / 2) / 100000 + (w * 1450 + 100000 / 2) / 100000 +
      (min w (max 0 (w + y - 20000000)) * 900 + 100000 / 2) / 100000) ≤ 9 * w + 150
  omega

/-! ## Self-employment -/

theorem seNet_eval (p : Int) : seNet.run [p] =
    if 40000 * 200000 ≤ p * 184700 then (p * 184700 + 100000) / 200000 else 0 := rfl

/-- **Net earnings from self-employment are 92.35% of profit, with a $400 floor.**
Law: IRC 1402(a)(12) deducts "one-half of the sum of the rates" (one-half of 15.3%); 1402(b)(2) excludes net earnings that "are less than $400"; 26 CFR 301.6313-1: "Fractional parts of a cent
shall not be disregarded in the computation of taxes."
Says: the result is profit times (1 - 15.3%/2) to the nearest cent, or zero when the exact product, before rounding, is below $400.
Why: 92.35% never appears in the statute. Deriving it from the two rates in section 1401 proves the Schedule SE factor instead of copying it. The proof also fixes where the $400 test
applies: after the 92.35% step and before rounding. An earlier version of this rule tested the rounded amount; the control group's independent reading exposed it (see the devlog).
Limits: optional methods and church employee income are not covered. -/
theorem seNet_correct (p : Int) :
    ∃ n, Nearest n (p * 9235) 10000 ∧ seNet.run [p] = if p * 9235 < 40000 * 10000 then 0 else n := by
  refine ⟨(p * 184700 + 100000) / 200000, ?_, ?_⟩
  · unfold Nearest; omega
  · rw [seNet_eval]; split <;> split <;> omega

/-- **Self-employment tax begins at a profit of $433.14, not $400.**
Law: IRC 1402(a)(12) with 1402(b)(2); 26 CFR 301.6313-1.
Says: a profit of $433.13 gives no net earnings, although 92.35% of it rounds to $400.00 (the exact product is $399.9956); $433.14 gives $400.00.
Why: a concrete consequence that can be checked by hand.
Limits: a filer who enters $400.00 on Schedule SE line 4c would pay $61.20 on a profit of $433.13; the statute does not require it. -/
theorem se_floor_edge : seNet.run [43313] = 0 ∧ halfUp.run [43313 * 9235, 10000] = 40000 ∧ seNet.run [43314] = 40000 := by decide +kernel

/-- **Social Security part of self-employment tax for 2026: wages use up the base first, and nothing is owed on less than $400.**
Law: IRC 1401(a) 12.4 percent; 1402(b)(1) limits self-employment income to the wage base "minus the amount of the wages paid to such individual"; 1402(b)(2) leaves out net earnings that "are less than $400".
Says: for net earnings of $400 or more, the tax is 12.4% of the part of net earnings that fits under $184,500 after counting wages, to the nearest cent; below $400 it is zero.
Why: owners who also hold a job are the case most often computed wrong.
Limits: $184,500 is the base for tax years that begin in 2026, which is a condition of the rule; for 2027 the Social Security Administration has announced $192,300. An earlier version charged $12.40 on earnings of $100; the second check
of theorems against the law found that. -/
theorem seSs_correct (n w : Int) :
    (40000 ≤ n → Nearest (seSs.run [n, w]) ((below 18450000 (w + n) - below 18450000 w) * 12400) 100000) ∧ (n < 40000 → seSs.run [n, w] = 0) := by
  have r : seSs.run [n, w] = if 40000 ≤ n then (min n (max 0 (18450000 - w)) * 12400 + 100000 / 2) / 100000 else 0 := rfl
  rw [r]; unfold Nearest below
  constructor <;> intro h
  · rw [ite_eq_left h]; omega
  · rw [ite_eq_right (by omega)]

/-- **Medicare part of self-employment tax: 2.9% of all net earnings, and nothing on less than $400.**
Law: IRC 1401(b)(1), 1402(b)(2).
Says: exactly that, to the nearest cent.
Why: correctness statement. -/
theorem seMed_correct (n : Int) : (40000 ≤ n → Nearest (seMed.run [n]) (n * 2900) 100000) ∧ (n < 40000 → seMed.run [n] = 0) := by
  have r : seMed.run [n] = if 40000 ≤ n then (n * 2900 + 100000 / 2) / 100000 else 0 := rfl
  rw [r]; unfold Nearest
  constructor <;> intro h
  · rw [ite_eq_left h]; omega
  · rw [ite_eq_right (by omega)]

/-- **Net earnings of $100 bear neither part of the tax; $400 bear both.**
Law: IRC 1402(b)(2).
Says: on $100 both parts are zero. On $400 they are $49.60 and $11.60.
Why: the first version of these two rules tested the $400 only when it computed net earnings, so a user who entered $100 of net earnings got $12.40 and $2.90. -/
theorem se_parts_floor : seSs.run [10000, 0] = 0 ∧ seMed.run [10000] = 0 ∧ seSs.run [40000, 0] = 4960 ∧ seMed.run [40000] = 1160 := by decide +kernel

/-- **A self-employed person pays both halves of FICA.**
Law: IRC 1401 compared with 3101 and 3111.
Says: on the same base of $400 or more, the 12.4% and 2.9% taxes equal the employee and employer shares added together, to within one cent.
Why: ties two separate chapters of the Code together; a wrong rate in either would break it.
Limits: below $400 a self-employed person owes nothing, while an employee and an employer do. -/
theorem se_equals_both_halves (n y : Int) (hn : 40000 ≤ n) :
    let both := ssEmployee.run [n, y] + ssEmployer.run [n, y]
    seSs.run [n, y] - 1 ≤ both ∧ both ≤ seSs.run [n, y] + 1 ∧
    seMed.run [n] - 1 ≤ medicareEmployee.run [n] + medicareEmployer.run [n] ∧
    medicareEmployee.run [n] + medicareEmployer.run [n] ≤ seMed.run [n] + 1 := by
  have a := ssEmployee_correct n y (by omega)
  have b := (seSs_correct n y).1 hn
  have c := medicare_correct n
  have d := (seMed_correct n).1 hn
  have e : medicareEmployer.run [n] = medicareEmployee.run [n] := rfl
  show _ ∧ _ ∧ _ ∧ _
  rw [ss_shares_equal, e]
  unfold Nearest at a b c d
  omega

def payrollRules : List Rule :=
  [ssEmployee, ssEmployer, medicareEmployee, medicareEmployer, additionalMedicare, futa, supplemental, backup, seNet, seSs, seMed]
def payrollParams : List Param :=
  [ssRateEmployee, ssRateEmployer, ssWageBase, medRateEmployee, medRateEmployer, addMedRate, addMedWithholdFrom, futaRate, futaWageBase,
   futaCreditRate, suppRate, suppHighRate, suppHighFrom, backupRate, seSsRate, seMedRate, seFloor]
end TaxKernel.Federal
