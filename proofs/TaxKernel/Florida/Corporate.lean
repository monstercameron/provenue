import TaxKernel.Families
/-!
# Florida corporate income tax

Law: s. 220.11(2)(a) and 220.1105(5) (5.5%), s. 220.14 ($50,000 exemption), s. 220.15 (three-factor apportionment, sales counted twice),
s. 220.13(1)(a)1. (Florida's own tax is added back, so it is not deducted from its own base). Form F-1120 instructions fix the rounding of the fraction: six decimal places.
S corporations, partnerships, LLCs taxed as such and sole proprietors do not owe this tax on ordinary business income.
-/
namespace TaxKernel.Florida
open TaxKernel

def ch220 : String := "florida/statutes/txt/ch220.txt"
def f1120n : String := "florida/pubs/f1120n.txt"
def citRate : Param := ⟨"flCorporateRate", 5500, "rate", "5.5 percent", "s. 220.1105(5), Fla. Stat. (2026)", ch220,
  "are repealed and the tax rate imposed for purposes of s. 220.11(2) and 220.63(2) is 5.5 percent"⟩
def citExemption : Param := ⟨"flCorporateExemption", 5000000, "cents", "$50,000", "s. 220.14(1), Fla. Stat. (2026)", ch220,
  "there shall be exempt from the tax $50,000 of net income"⟩
def salesWeight : Param := ⟨"flSalesWeight", 50, "count", "50 percent", "s. 220.15(1), Fla. Stat. (2026)", ch220,
  "a sales factor representing 50 percent of the fraction"⟩
def propertyWeight : Param := ⟨"flPropertyWeight", 25, "count", "25 percent", "s. 220.15(1), Fla. Stat. (2026)", ch220,
  "a property factor representing 25 percent of the fraction"⟩
def payrollWeight : Param := ⟨"flPayrollWeight", 25, "count", "25 percent", "s. 220.15(1), Fla. Stat. (2026)", ch220,
  "and a payroll factor representing 25 percent of the fraction"⟩

/-- Six decimal places: 1,000,000 means the whole. -/
def fractionOne : Param :=
  { name := "fractionOne", value := 1000000, unit := "scale", shown := "", cite := "", source := "", quote := "" }

/-- One factor: Florida share of an amount, to six decimals. Zero if there is nothing anywhere. -/
def factor : Rule :=
  { fn := "ApportionmentFactor", title := "Apportionment factor", jur := "florida", cat := "helper", unit := "fraction"
    doc := "inside/everywhere to six decimal places (1,000,000 is 100%); zero when everywhere is zero. An inside amount above everywhere counts as 100%."
    inputs := [amt "inside" "", amt "everywhere" ""]
    body := .ifEq (v 1) 0 0 (.min fractionOne (halfUp.app [.min (v 0) (v 1) * fractionOne, .max 1 (v 1)])) }

def apportionment : Rule :=
  { fn := "FloridaApportionmentFraction", title := "Florida apportionment fraction", jur := "florida", cat := "income", unit := "fraction"
    records := ["fl-corporate-apportionment"], cite := "s. 220.15(1), Fla. Stat. (2026); Form F-1120 instructions, Schedule III-A"
    doc := "the share of a multistate corporation's income taxed by Florida, to six decimals (1,000,000 is 100%): sales factor 50%, property 25%, payroll 25%, reweighted when a factor does not exist. 100% when there are no sales, property or payroll anywhere."
    inputs := [amt "salesFl" "Sales in Florida", amt "salesAll" "Sales everywhere", amt "propertyFl" "Average property owned or rented (at 8 times rent) in Florida",
      amt "propertyAll" "Average property everywhere", amt "payrollFl" "Compensation paid in Florida", amt "payrollAll" "Compensation paid everywhere"]
    body :=
      .letE "sales" (factor.app [v 0, v 1]) <|
      .letE "property" (factor.app [v 2, v 3]) <|
      .letE "payroll" (factor.app [v 4, v 5]) <|
      .ifEq (v 1) 0
        (.ifEq (v 3) 0 (.ifEq (v 5) 0 fractionOne (v 8)) (.ifEq (v 5) 0 (v 7) (halfUp.app [v 7, 2] + halfUp.app [v 8, 2])))
        (.ifEq (v 3) 0
          (.ifEq (v 5) 0 (v 6) (halfUp.app [v 6 * 2, 3] + halfUp.app [v 8, 3]))
          (.ifEq (v 5) 0 (halfUp.app [v 6 * 2, 3] + halfUp.app [v 7, 3])
            (halfUp.app [v 6 * salesWeight, 100] + halfUp.app [v 7 * propertyWeight, 100] + halfUp.app [v 8 * payrollWeight, 100]))) }

def corporateTax : Rule :=
  { fn := "FloridaCorporateIncomeTax", title := "Florida corporate income tax", jur := "florida", cat := "income"
    records := ["fl-corporate-income-tax"], cite := "ss. 220.11(2), 220.1105(5), 220.12, 220.14, Fla. Stat. (2026)"
    doc := "the 5.5% Florida corporate income tax on adjusted federal income apportioned to Florida, after the $50,000 exemption. Zero for a loss."
    inputs := [⟨"income", "cents", -maxAmt, maxAmt, "Adjusted federal income: federal taxable income with Florida additions (including Florida tax deducted) and subtractions"⟩,
      ⟨"fraction", "fraction", 0, 1000000, "Apportionment fraction to six decimals; 1,000,000 for a corporation doing business only in Florida"⟩]
    body :=
      .letE "florida" (halfUp.app [.max 0 (v 0) * v 1, fractionOne]) <|
      atRate (.max 0 (v 2 - citExemption)) citRate }

/-! ## Theorems -/

/-- The rule caps the quotient at 100% so that the interval analysis can see the bound; this shows the cap never changes a result. -/
theorem factor_eval (a b : Int) : factor.run [a, b] = if b = 0 then 0 else (min a b * 1000000 + max 1 b / 2) / max 1 b := by
  show (if b = 0 then (0 : Int) else min 1000000 ((min a b * 1000000 + max 1 b / 2) / max 1 b)) = _
  split
  · rfl
  · have hm : 0 < max 1 b := by omega
    have h1 : (min a b * 1000000 + max 1 b / 2) / max 1 b ≤ (max 1 b * 1000000 + max 1 b / 2) / max 1 b := Int.ediv_le_ediv hm (by omega)
    have h2 : (max 1 b * 1000000 + max 1 b / 2) / max 1 b = 1000000 := by
      rw [Int.add_comm, Int.add_mul_ediv_left _ _ (by omega : max 1 b ≠ 0)]
      have : max 1 b / 2 / max 1 b = 0 := Int.ediv_eq_zero_of_lt (by omega) (by omega)
      omega
    omega

/-- **An apportionment factor is a true share: between 0 and 100%.**
Law: s. 220.15(2), (4), (5): numerator in this state, denominator everywhere.
Says: the factor is within half a millionth of inside/everywhere when that is a proper fraction, and always between 0 and 1,000,000.
Why: a factor above 100% would tax income twice. -/
theorem factor_bounds (a b : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ factor.run [a, b] ∧ factor.run [a, b] ≤ 1000000 := by
  rw [factor_eval]
  split
  · omega
  · have e : max 1 b = b := by omega
    rw [e]
    constructor
    · exact Int.ediv_nonneg (by omega) hb
    · have h1 : (min a b * 1000000 + b / 2) / b ≤ (b * 1000000 + b / 2) / b := Int.ediv_le_ediv (by omega) (by omega)
      have h2 : (b * 1000000 + b / 2) / b = 1000000 := by
        rw [Int.add_comm, Int.add_mul_ediv_left _ _ (by omega : b ≠ 0)]
        have : b / 2 / b = 0 := Int.ediv_eq_zero_of_lt (by omega) (by omega)
        omega
      omega

theorem factor_correct (a b : Int) (h : a ≤ b) (hb : 0 < b) : Nearest (factor.run [a, b]) (a * 1000000) b := by
  rw [factor_eval, ite_eq_right (by omega), show max 1 b = b by omega, show min a b = a by omega]
  exact halfUp_nearest (a * 1000000) b hb

theorem factor_whole (a : Int) (h : 0 < a) : factor.run [a, a] = 1000000 := by
  have h1 := factor_correct a a (by omega) h
  exact Nearest.unique h h1 (by unfold Nearest; constructor <;> grind)

/-- The weights in the statute, on whole factors. -/
def fractionSpec (s p q sAll pAll qAll : Int) : Int :=
  if sAll = 0 then (if pAll = 0 then (if qAll = 0 then 1000000 else q) else if qAll = 0 then p else (p + 1) / 2 + (q + 1) / 2)
  else if pAll = 0 then (if qAll = 0 then s else (2 * s + 1) / 3 + (q + 1) / 3)
  else if qAll = 0 then (2 * s + 1) / 3 + (p + 1) / 3
  else (50 * s + 50) / 100 + (25 * p + 50) / 100 + (25 * q + 50) / 100

/-- **The apportionment fraction uses the statutory weights, including the special cases.**
Law: s. 220.15(1): sales 50 percent, property 25, payroll 25; paragraph (a): a single existing factor counts 100 percent; (b): without sales, property and payroll 50 percent each; (c): without
property or payroll, the other counts 33 1/3 percent and sales 66 2/3 percent. Rule 12C-1.015(2): a taxpayer not doing business inside and outside Florida has "all of its adjusted federal income"
taxed; so with no factor at all the fraction is 100%. F-1120 instructions: round each weighted factor to six decimals.
Says: for all eight combinations of missing factors, the rule gives the sum of the weighted factors, each rounded half up.
Why: the reweighting cases are rarely tested in practice because few taxpayers hit them; a proof covers them at no extra cost. The one-third weights are used exactly, not as 0.33. -/
theorem apportionment_correct (a b c d e f : Int) :
    apportionment.run [a, b, c, d, e, f] = fractionSpec (factor.run [a, b]) (factor.run [c, d]) (factor.run [e, f]) b d f := by
  have h : apportionment.run [a, b, c, d, e, f] =
    (let s := factor.run [a, b]; let p := factor.run [c, d]; let q := factor.run [e, f]
     if b = 0 then (if d = 0 then (if f = 0 then 1000000 else q) else if f = 0 then p else (p + 2 / 2) / 2 + (q + 2 / 2) / 2)
     else if d = 0 then (if f = 0 then s else (s * 2 + 3 / 2) / 3 + (q + 3 / 2) / 3)
     else if f = 0 then (s * 2 + 3 / 2) / 3 + (p + 3 / 2) / 3
     else (s * 50 + 100 / 2) / 100 + (p * 25 + 100 / 2) / 100 + (q * 25 + 100 / 2) / 100) := rfl
  rw [h]; unfold fractionSpec; dsimp only
  omega

/-- **The fraction never exceeds 100%, and a business entirely in Florida gets exactly 100%.**
Law: s. 220.15(1).
Says: the fraction is between 0 and 1,000,000 millionths; if every existing factor is wholly in Florida it equals 1,000,000 despite the rounding of each part.
Why: weights of 1/3 and 2/3 with rounding could in principle add up to 999,999 or 1,000,001. They do not. -/
theorem apportionment_bounds (a b c d e f : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) (he : 0 ≤ e) (hf : 0 ≤ f) :
    0 ≤ apportionment.run [a, b, c, d, e, f] ∧ apportionment.run [a, b, c, d, e, f] ≤ 1000000 := by
  rw [apportionment_correct]
  have h1 := factor_bounds a b ha hb; have h2 := factor_bounds c d hc hd; have h3 := factor_bounds e f he hf
  unfold fractionSpec; omega

theorem apportionment_all_florida (b d f : Int) (hb : 0 ≤ b) (hd : 0 ≤ d) (hf : 0 ≤ f) :
    apportionment.run [b, b, d, d, f, f] = 1000000 := by
  rw [apportionment_correct]
  have h1 : b ≠ 0 → factor.run [b, b] = 1000000 := fun hn => factor_whole b (by omega)
  have h2 : d ≠ 0 → factor.run [d, d] = 1000000 := fun hn => factor_whole d (by omega)
  have h3 : f ≠ 0 → factor.run [f, f] = 1000000 := fun hn => factor_whole f (by omega)
  unfold fractionSpec
  by_cases x : b = 0 <;> by_cases y : d = 0 <;> by_cases z : f = 0 <;> simp_all

theorem corporateTax_eval (i a : Int) : corporateTax.run [i, a] =
    (max 0 ((max 0 i * a + 1000000 / 2) / 1000000 - 5000000) * 5500 + 100000 / 2) / 100000 := rfl

/-- **Florida corporate tax: 5.5% of apportioned income above $50,000.**
Law: s. 220.12 (net income is the apportioned share "less the exemption allowed by s. 220.14"), s. 220.14(1) ($50,000), s. 220.1105(5) (5.5 percent).
Says: apportioned income is the nearest cent to income times fraction, and the tax is 5.5% of what exceeds $50,000, to the nearest cent.
Why: the order matters. The exemption comes off after apportionment, so a multistate taxpayer keeps the full $50,000.
Limits: the short-year proration of the exemption and the once-per-controlled-group limit are the caller's responsibility. -/
theorem corporateTax_correct (i a : Int) :
    ∃ fl, Nearest fl (max 0 i * a) 1000000 ∧ Nearest (corporateTax.run [i, a]) (max 0 (fl - 5000000) * 5500) 100000 :=
  ⟨halfUp.run [max 0 i * a, 1000000], halfUp_nearest (max 0 i * a) 1000000 (by decide),
    halfUp_nearest (max 0 (halfUp.run [max 0 i * a, 1000000] - 5000000) * 5500) 100000 (by decide)⟩

/-- **A Florida-only corporation earning $50,000 or less owes nothing; above that, the tax starts from zero.**
Law: s. 220.14(1).
Says: with fraction 100%, tax is zero up to $50,000 (and for losses), and 5.5% of the excess beyond, to the nearest cent. There is no jump at $50,000.
Why: an exemption (first $50,000 free) is often confused with a threshold (everything taxed once you pass it). This settles which one was coded. -/
theorem corporateTax_exemption (i : Int) :
    (i ≤ 5000000 → corporateTax.run [i, 1000000] = 0) ∧
    (5000000 ≤ i → Nearest (corporateTax.run [i, 1000000]) ((i - 5000000) * 5500) 100000) := by
  rw [corporateTax_eval]; unfold Nearest; omega

/-- **Rounding the apportioned income first moves the tax by less than three hundredths of a cent.**
Law: silent on intermediate rounding. Form F-1120 has a line for apportioned income, which is where this rule rounds.
Says: compared with the exact fraction 5.5% x max(0, income x fraction - $50,000), the result is off by at most 0.5275 cent, of which 0.5 is the final rounding.
Why: a program that rounds only once (as both control teams did) can differ by a cent. This bounds the difference and shows neither is drifting.
Limits: a case where the two differ exists only when the exact tax is within 0.0275 cent of a half cent. -/
theorem corporateTax_near_exact (i a : Int) :
    -(52750000000) ≤ 100000000000 * corporateTax.run [i, a] - max 0 (max 0 i * a - 5000000 * 1000000) * 5500 ∧
    100000000000 * corporateTax.run [i, a] - max 0 (max 0 i * a - 5000000 * 1000000) * 5500 ≤ 52750000000 := by
  rw [corporateTax_eval]; omega

def corporateRules : List Rule := [factor, apportionment, corporateTax]
def corporateParams : List Param := [fractionOne, citRate, citExemption, salesWeight, propertyWeight, payrollWeight]
end TaxKernel.Florida
