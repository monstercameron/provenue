import TaxKernel.Families
/-!
# Florida reemployment tax

Law: s. 443.1217(2)(b)2. ($7,000 wage base), s. 443.131(2)(a) (2.7% initial rate), s. 443.131(1) (fractions of a cent), s. 443.131(3) (experience rates up to 5.4%).
Florida has no tax on wages paid by the employee and no personal income tax withholding.
-/
namespace TaxKernel.Florida
open TaxKernel

def ch443 : String := "florida/statutes/txt/ch443.txt"
def rtWageBase : Param := ⟨"flReemploymentWageBase", 700000, "cents", "$7,000", "s. 443.1217(2)(b)2., Fla. Stat. (2026)", ch443,
  "during a calendar year in excess of the first $7,000 of remuneration paid to the individual by an employer or his or her predecessor during that calendar year"⟩
def rtInitialRate : Param := ⟨"flReemploymentInitialRate", 2700, "rate", "2.7 percent", "s. 443.131(2)(a), Fla. Stat. (2026)", ch443,
  "shall pay contributions at the initial rate of 2.7 percent"⟩

def taxableWages : String := "Wages in this paycheck, without payments that the law leaves out, such as workers' compensation and some insurance, sickness and death benefits"
def earlierWages : String := "Such wages already paid to this employee this year by this employer, or by the previous owner of a business that it took over"

def reemployment : Rule :=
  { fn := "FloridaReemploymentTax", title := "Florida reemployment tax", jur := "florida", cat := "payroll"
    records := ["fl-reemployment-tax"], cite := "ss. 443.1217(2), 443.131(1)-(3), Fla. Stat. (2026)"
    doc := "the employer's Florida reemployment (unemployment) tax on one paycheck: the employer's assigned rate on the first $7,000 paid to each employee in the year."
    inputs := [amt "wages" taxableWages 10000000000, amt "ytdWages" earlierWages,
      ⟨"rate", "rate", 100, 6400, "Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan)"⟩]
    body := .letE "covered" (.min (v 0) (.max 0 (rtWageBase - v 1))) (atRate (v 3) (v 2)) }
def reemploymentNew : Rule :=
  { reemployment with
    fn := "FloridaReemploymentTaxNewEmployer", title := "Florida reemployment tax, new employer"
    doc := "Florida reemployment tax on one paycheck at the 2.7% initial rate that applies until an employer has enough history for an experience rate."
    inputs := [amt "wages" taxableWages 10000000000, amt "ytdWages" earlierWages]
    body := reemployment.app [v 0, v 1, rtInitialRate] }

/-- **Reemployment tax: the assigned rate on the first $7,000 per employee.**
Law: s. 443.1217(2)(b)2. ("in excess of the first $7,000"), s. 443.131(1) ("A fractional part of a cent less than one-half cent shall be disregarded ... at least one-half cent shall be increased to 1 cent").
Says: the tax is the rate times the increase in "year-to-date pay below $7,000", rounded half up.
Why: same shape as FUTA, with the statute itself supplying the rounding rule. The rate is an input because it is assigned to each employer.
Limits: the state return is quarterly; computing per paycheck can differ from the quarterly return by rounding only, at most half a cent per paycheck. -/
theorem reemployment_correct (w y r : Int) (hw : 0 ≤ w) :
    Nearest (reemployment.run [w, y, r]) ((min (y + w) 700000 - min y 700000) * r) 100000 := by
  have e : min (y + w) 700000 - min y 700000 = min w (max 0 (700000 - y)) := by omega
  rw [e]; exact halfUp_nearest (min w (max 0 (700000 - y)) * r) 100000 (by decide)

/-- **The official yearly maximums per employee: $7 at the lowest rate, $189 for a new employer, $378 at the highest standard rate.**
Law: Department of Revenue rate page for 2026: "$7 per employee" and "$378 per employee".
Says: pay of $7,000 or more in one go produces exactly 700, 18,900 and 37,800 cents.
Why: these are published by the state, so they check wage base, rate scale and units against an outside number. -/
theorem reemployment_official (w : Int) (h : 700000 ≤ w) :
    reemployment.run [w, 0, 100] = 700 ∧ reemploymentNew.run [w, 0] = 18900 ∧ reemployment.run [w, 0, 5400] = 37800 := by
  show (min w (max 0 (700000 - 0)) * 100 + 100000 / 2) / 100000 = 700 ∧
    (min w (max 0 (700000 - 0)) * 2700 + 100000 / 2) / 100000 = 18900 ∧ (min w (max 0 (700000 - 0)) * 5400 + 100000 / 2) / 100000 = 37800
  omega

/-- **Official example: $5,000 paid before the business changed hands leaves $2,000 to tax.**
Law: Department of Revenue, Reemployment Tax Employer Handbook, RT-800002 (florida/pubs/rt800002.txt): "One of the employees has been paid $5,000 in the first quarter and will earn $5,000 in the second quarter", "the successor will only have to pay reemployment tax on $2,000 for the second quarter"; and for an
employee who moved from New York and "earns $4,000 in the second quarter": "the tax payment to Florida would be based on wages of $2,000".
Says: at every rate, the tax on $5,000 after $5,000, and the tax on $4,000 after $5,000, is the tax on $2,000 with nothing before.
Why: the handbook prints the taxable wages and not the tax, so the statement compares two runs of the rule and holds for every assigned rate.
Limits: that wages paid by the previous owner or reported to another state count as earlier wages is a matter for the caller; the input asks for wages of this employer and of the previous owner only. -/
theorem reemployment_handbook (r : Int) :
    reemployment.run [500000, 500000, r] = reemployment.run [200000, 0, r] ∧ reemployment.run [400000, 500000, r] = reemployment.run [200000, 0, r] := ⟨rfl, rfl⟩

def employmentRules : List Rule := [reemployment, reemploymentNew]
def employmentParams : List Param := [rtWageBase, rtInitialRate]
end TaxKernel.Florida
