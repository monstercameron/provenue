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
    inputs := [amt "payment" "This supplemental payment" 10000000000, amt "ytdSupplemental" "Supplemental wages already paid to this employee this year"]
    body :=
      .letE "under" (.min (v 0) (.max 0 (suppHighFrom - v 1))) <|
      .letE "over" (.min (v 0) (.max 0 (v 0 + v 1 - suppHighFrom))) <|
      halfUp.app [v 2 * suppRate + v 3 * suppHighRate, rateScale] }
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
    records := ["fed-self-employment-tax"], cite := "IRC 1401(a), 1402(b)(1)"
    doc := "the 12.4% part of self-employment tax, on net earnings up to the wage base less wages that already bore Social Security tax."
    inputs := [amt "netEarnings" "Net earnings from self-employment", amt "ssWages" "Social Security wages received as an employee this year"]
    body := cappedBody ssWageBase seSsRate }
def seMed : Rule :=
  { fn := "SelfEmploymentMedicare", title := "Self-employment tax, Medicare part", jur := "federal", cat := "income"
    records := ["fed-self-employment-tax"], cite := "IRC 1401(b)(1)"
    doc := "the 2.9% part of self-employment tax, on all net earnings."
    inputs := [amt "netEarnings" "Net earnings from self-employment"], body := atRate (v 0) seMedRate }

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

/-- **Social Security: the employer pays exactly what the employee pays.**
Law: IRC 3101(a) and 3111(a), both 6.2 percent on the same wages.
Says: the two rules return the same amount for every paycheck.
Why: Form 941 line 5a reports the combined 12.4%; a mismatch between the halves is a common reconciliation error. -/
theorem ss_shares_equal (w y : Int) : ssEmployer.run [w, y] = ssEmployee.run [w, y] := rfl

/-- **Medicare: the employer pays exactly what the employee pays (before Additional Medicare Tax).**
Law: IRC 3101(b)(1) and 3111(b), both 1.45 percent.
Says: the two rules agree for every paycheck.
Why: same reconciliation purpose as for Social Security. -/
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
Limits: this is what the employer withholds. The employee's own liability depends on filing status and is settled on Form 8959. -/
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
Law: 26 CFR 31.3402(g)-1(a)(2) and (7); Pub. 15 (2026), section 7.
Says: withholding is 22% of the part of this payment that keeps the year at or below $1 million plus 37% of the part above, rounded once to the nearest cent.
Why: the payment that crosses $1 million must be split; applying 37% to all of it, or 22% to all of it, is the usual mistake. -/
theorem supplemental_correct (p y : Int) (hp : 0 ≤ p) :
    Nearest (supplemental.run [p, y])
      ((below 100000000 (y + p) - below 100000000 y) * 22000 + (above 100000000 (y + p) - above 100000000 y) * 37000) 100000 := by
  show Nearest ((min p (max 0 (100000000 - y)) * 22000 + min p (max 0 (p + y - 100000000)) * 37000 + 100000 / 2) / 100000) _ _
  unfold Nearest below above; omega

/-- **Backup withholding: 24% to the nearest cent.**
Law: IRC 3406(a)(1): the fourth lowest rate under section 1(c), stated as 24% in Pub. 15 (2026).
Says: exactly that.
Why: correctness statement. -/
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
Limits: optional methods, church employee income and farm income are not covered. -/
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

/-- **Social Security part of self-employment tax: wages use up the base first.**
Law: IRC 1401(a) 12.4 percent; 1402(b)(1) limits self-employment income to the wage base "minus the amount of the wages paid to such individual".
Says: the tax is 12.4% of the part of net earnings that fits under $184,500 after counting wages, to the nearest cent.
Why: owners who also hold a job are the case most often computed wrong. -/
theorem seSs_correct (n w : Int) (hn : 0 ≤ n) :
    Nearest (seSs.run [n, w]) ((below 18450000 (w + n) - below 18450000 w) * 12400) 100000 := by
  show Nearest ((min n (max 0 (18450000 - w)) * 12400 + 100000 / 2) / 100000) _ _
  unfold Nearest below; omega

/-- **Medicare part of self-employment tax: 2.9% of all net earnings.**
Law: IRC 1401(b)(1).
Says: exactly that, to the nearest cent.
Why: correctness statement. -/
theorem seMed_correct (n : Int) : Nearest (seMed.run [n]) (n * 2900) 100000 := by
  show Nearest ((n * 2900 + 100000 / 2) / 100000) _ _
  unfold Nearest; omega

/-- **A self-employed person pays both halves of FICA.**
Law: IRC 1401 compared with 3101 and 3111.
Says: on the same base, the 12.4% and 2.9% taxes equal the employee and employer shares added together, to within one cent.
Why: ties two separate chapters of the Code together; a wrong rate in either would break it. -/
theorem se_equals_both_halves (n y : Int) (hn : 0 ≤ n) :
    let both := ssEmployee.run [n, y] + ssEmployer.run [n, y]
    seSs.run [n, y] - 1 ≤ both ∧ both ≤ seSs.run [n, y] + 1 ∧
    seMed.run [n] - 1 ≤ medicareEmployee.run [n] + medicareEmployer.run [n] ∧
    medicareEmployee.run [n] + medicareEmployer.run [n] ≤ seMed.run [n] + 1 := by
  show _ ∧ _ ∧ (n * 2900 + 100000 / 2) / 100000 - 1 ≤ (n * 1450 + 100000 / 2) / 100000 + (n * 1450 + 100000 / 2) / 100000 ∧ _
  have a := ssEmployee_correct n y hn
  have b := seSs_correct n y hn
  rw [ss_shares_equal]
  have c := medicare_correct n
  have d := seMed_correct n
  have e : medicareEmployer.run [n] = medicareEmployee.run [n] := rfl
  unfold Nearest at a b c d
  rw [e]
  omega

def payrollRules : List Rule :=
  [ssEmployee, ssEmployer, medicareEmployee, medicareEmployer, additionalMedicare, futa, supplemental, backup, seNet, seSs, seMed]
def payrollParams : List Param :=
  [ssRateEmployee, ssRateEmployer, ssWageBase, medRateEmployee, medRateEmployer, addMedRate, addMedWithholdFrom, futaRate, futaWageBase,
   futaCreditRate, suppRate, suppHighRate, suppHighFrom, backupRate, seSsRate, seMedRate, seFloor]
end TaxKernel.Federal
