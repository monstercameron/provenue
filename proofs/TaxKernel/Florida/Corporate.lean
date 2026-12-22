import TaxKernel.Tables
/-!
# Florida corporate income tax

Law: s. 220.11(2)(a) and 220.1105(5) (5.5%), s. 220.14 ($50,000 exemption), s. 220.15 (three-factor apportionment, sales counted twice),
s. 220.13(1)(a)1. (Florida's own tax is added back, so it is not deducted from its own base). Form F-1120 instructions fix the rounding of the fraction: six decimal places. A group shares one exemption (s. 220.14(3), (4)), a short year has a part of it (s. 220.14(2)), and nonbusiness income allocated to Florida is added (s. 220.12).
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
def fullYearDays : Param := ⟨"flCorporateFullYearDays", 365, "count", "365", "s. 220.14(2), Fla. Stat. (2026)", ch220,
  "the exemption allowed by this section shall be prorated on the basis of the number of days in such year to 365."⟩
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

/-- The question whether the Department has set one factor aside. -/
def setAside (name what : String) : Input :=
  choice name ("Has the Department of Revenue decided that the corporation's " ++ what ++ " everywhere are too small to count?") ["No", "Yes"]

def apportionment : Rule :=
  { fn := "FloridaApportionmentFraction", title := "Florida apportionment fraction", jur := "florida", cat := "income", unit := "fraction"
    records := ["fl-corporate-apportionment"], cite := "s. 220.15(1), Fla. Stat. (2026); Form F-1120 instructions, Schedule III-A"
    doc := "the share of a multistate corporation's income taxed by Florida, to six decimals (1,000,000 is 100%): sales factor 50%, property 25%, payroll 25%, reweighted when a factor does not exist or the Department of Revenue has found it insignificant. 100% when no factor is left."
    inputs := [amt "salesFl" "Sales in Florida", amt "salesAll" "Sales everywhere", amt "propertyFl" "Average property used in Florida: owned property at original cost, rented property at 8 times the yearly rent less rent received from subtenants; without certified sponsored-research property",
      amt "propertyAll" "Average property used everywhere, valued the same way", amt "payrollFl" "Compensation paid in Florida", amt "payrollAll" "Compensation paid everywhere",
      setAside "salesMinor" "sales", setAside "propertyMinor" "property values", setAside "payrollMinor" "payroll amounts"]
    body :=
      .letE "salesBase" (.ifEq (v 6) 0 (v 1) 0) <|
      .letE "propertyBase" (.ifEq (v 7) 0 (v 3) 0) <|
      .letE "payrollBase" (.ifEq (v 8) 0 (v 5) 0) <|
      .letE "sales" (factor.app [v 0, v 1]) <|
      .letE "property" (factor.app [v 2, v 3]) <|
      .letE "payroll" (factor.app [v 4, v 5]) <|
      .ifEq (v 9) 0
        (.ifEq (v 10) 0 (.ifEq (v 11) 0 fractionOne (v 14)) (.ifEq (v 11) 0 (v 13) (halfUp.app [v 13, 2] + halfUp.app [v 14, 2])))
        (.ifEq (v 10) 0
          (.ifEq (v 11) 0 (v 12) (halfUp.app [v 12 * 2, 3] + halfUp.app [v 14, 3]))
          (.ifEq (v 11) 0 (halfUp.app [v 12 * 2, 3] + halfUp.app [v 13, 3])
            (halfUp.app [v 12 * salesWeight, 100] + halfUp.app [v 13 * propertyWeight, 100] + halfUp.app [v 14 * payrollWeight, 100]))) }

def corporateTax : Rule :=
  { fn := "FloridaCorporateIncomeTax", title := "Florida corporate income tax", jur := "florida", cat := "income"
    records := ["fl-corporate-income-tax"], cite := "ss. 220.11(2), 220.1105(5), 220.12, 220.14, Fla. Stat. (2026)"
    doc := "the 5.5% Florida corporate income tax on adjusted federal income apportioned to Florida, plus nonbusiness income allocated to Florida, after the exemption of up to $50,000. Rounded once, after a short year's exemption has been rounded to the cent. Zero for a loss."
    inputs := [⟨"income", "cents", -maxAmt, maxAmt, "Adjusted federal income: federal taxable income with Florida additions (including Florida tax deducted) and subtractions"⟩,
      ⟨"fraction", "fraction", 0, 1000000, "Apportionment fraction to six decimals; 1,000,000 for a corporation doing business only in Florida"⟩,
      amt "exemptionOfOthers" "Part of the $50,000 exemption that belongs to other corporations of the same controlled group: 0 without a group, $25,000 if two members share it. The Florida members share it equally unless they all agree on another split" citExemption.value,
      ⟨"shortYearDays", "count", 0, 365, "Days in the tax year if it has less than 12 months; 0 for a full year"⟩,
      ⟨"nonbusiness", "cents", -maxAmt, maxAmt, "Nonbusiness income allocated to Florida; 0 if there is none, negative for a loss"⟩]
    body :=
      .letE "days" (.ifEq (v 3) 0 fullYearDays (v 3)) <|
      .letE "allowed" (halfUp.app [(citExemption - v 2) * v 5, fullYearDays]) <|
      .letE "scaled" (.max 0 (v 0 * v 1 + v 4 * fractionOne - v 6 * fractionOne)) <|
      .letE "whole" (v 7 / fractionOne) <|
      .letE "part" (.min fractionOne (.max 0 (v 7 - v 8 * fractionOne))) <|
      (v 8 * citRate + (v 9 * citRate + rateScale * fractionOne / 2) / fractionOne) / rateScale }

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

/-- **A Florida apportionment factor rounds to the nearest millionth.**
Law: s. 220.15(2), (4), (5), Florida numerator over the corresponding amount everywhere.
Says: when the denominator is positive and the Florida amount does not exceed it, the result differs from the exact share by at most half a millionth.
Why: one third gives 333,333 millionths. Staying between zero and one alone would also allow zero for that share.
Limits: the separate factor_bounds lemma bounds all nonnegative inputs, including an empty denominator. -/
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
property or payroll, the other counts 33 1/3 percent and sales 66 2/3 percent. A factor is missing if its denominator "is zero or is determined by the department to be insignificant". Rule 12C-1.015(2): a taxpayer not doing business
inside and outside Florida has "all of its adjusted federal income" taxed. F-1120 instructions: round each weighted factor to six decimals.
Says: for all eight combinations of missing factors, the rule gives the sum of the weighted factors, each rounded half up. A factor that the Department has set aside is treated like one that does not exist, whatever its amounts.
Why: the reweighting cases are rarely tested in practice because few taxpayers hit them; a proof covers them at no extra cost. The one-third weights are used exactly, not as 0.33. An earlier version knew only denominators of
zero and was false about the law: with $1 of property that the Department ignores it gave 0.500000 instead of 0.666667.
Limits: with no factor left the rule answers 100%. The law says so only for a business that is not taxed outside Florida; for another one it is silent. -/
theorem apportionment_correct (a b' c d' e f' i j k : Int) :
    apportionment.run [a, b', c, d', e, f', i, j, k] =
      fractionSpec (factor.run [a, b']) (factor.run [c, d']) (factor.run [e, f']) (if i = 0 then b' else 0) (if j = 0 then d' else 0) (if k = 0 then f' else 0) := by
  have h : apportionment.run [a, b', c, d', e, f', i, j, k] =
    (let b := if i = 0 then b' else 0; let d := if j = 0 then d' else 0; let f := if k = 0 then f' else 0
     let s := factor.run [a, b']; let p := factor.run [c, d']; let q := factor.run [e, f']
     if b = 0 then (if d = 0 then (if f = 0 then 1000000 else q) else if f = 0 then p else (p + 2 / 2) / 2 + (q + 2 / 2) / 2)
     else if d = 0 then (if f = 0 then s else (s * 2 + 3 / 2) / 3 + (q + 3 / 2) / 3)
     else if f = 0 then (s * 2 + 3 / 2) / 3 + (p + 3 / 2) / 3
     else (s * 50 + 100 / 2) / 100 + (p * 25 + 100 / 2) / 100 + (q * 25 + 100 / 2) / 100) := rfl
  rw [h]; unfold fractionSpec; dsimp only
  generalize (if i = 0 then b' else 0) = b
  generalize (if j = 0 then d' else 0) = d
  generalize (if k = 0 then f' else 0) = f
  omega

/-- **A property factor that the Department ignores leaves two thirds for sales.**
Law: s. 220.15(1)(c): if the denominator for property "is zero or is insignificant", payroll counts "33 1/3 percent" and sales "66 2/3 percent".
Says: with $1 million of sales, all in Florida, and $1 of property and $100,000 of payroll, all elsewhere, the fraction is 0.666667 if the Department has found the property insignificant, and 0.500000 if it has not.
Why: a worked case from the standing check of theorems against the law. It was wrong in the earlier version. -/
theorem apportionment_set_aside : apportionment.run [100000000, 100000000, 0, 100, 0, 10000000, 0, 1, 0] = 666667 ∧
    apportionment.run [100000000, 100000000, 0, 100, 0, 10000000, 0, 0, 0] = 500000 := by decide +kernel

/-- **The fraction is never below 0 and never above 100%.**
Law: s. 220.15(1).
Says: for amounts that are not negative, the fraction is between 0 and 1,000,000 millionths, whatever the Department has set aside.
Why: weights of 1/3 and 2/3 with rounding could in principle add up to 1,000,001. They do not. The bounds alone do not say that the fraction is right; `apportionment_correct` does, and `apportionment_all_florida` has the upper end. -/
theorem apportionment_bounds (a b c d e f i j k : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (hd : 0 ≤ d) (he : 0 ≤ e) (hf : 0 ≤ f) :
    0 ≤ apportionment.run [a, b, c, d, e, f, i, j, k] ∧ apportionment.run [a, b, c, d, e, f, i, j, k] ≤ 1000000 := by
  rw [apportionment_correct]
  have h1 := factor_bounds a b ha hb; have h2 := factor_bounds c d hc hd; have h3 := factor_bounds e f he hf
  generalize (if i = 0 then b else 0) = b'
  generalize (if j = 0 then d else 0) = d'
  generalize (if k = 0 then f else 0) = f'
  unfold fractionSpec; omega

/-- **A business entirely in Florida gets exactly 100%.**
Law: s. 220.15(1).
Says: if the Florida amount equals the total for sales, for property and for payroll, the fraction is 1,000,000 millionths, despite the rounding of each part, whichever factors exist and whichever the Department has set aside.
Why: weights of 1/3 and 2/3 with rounding could in principle add up to 999,999, and the business would then pay tax on a little less than all its income.
Limits: a business with no sales, property or payroll anywhere also gets 100%. That is our choice, listed in proofs/AMBIGUITIES.md. -/
theorem apportionment_all_florida (b d f i j k : Int) (hb : 0 ≤ b) (hd : 0 ≤ d) (hf : 0 ≤ f) :
    apportionment.run [b, b, d, d, f, f, i, j, k] = 1000000 := by
  rw [apportionment_correct]
  have h1 : b ≠ 0 → factor.run [b, b] = 1000000 := fun hn => factor_whole b (by omega)
  have h2 : d ≠ 0 → factor.run [d, d] = 1000000 := fun hn => factor_whole d (by omega)
  have h3 : f ≠ 0 → factor.run [f, f] = 1000000 := fun hn => factor_whole f (by omega)
  unfold fractionSpec
  by_cases x : b = 0 <;> by_cases y : d = 0 <;> by_cases z : f = 0 <;> by_cases x' : i = 0 <;> by_cases y' : j = 0 <;> by_cases z' : k = 0 <;> simp_all

/-- The rule splits the taxable amount into whole cents and millionths so that the exact product fits in 64 bits. This is the same number as one division. -/
theorem corporateTax_eval (i a o d m : Int) : corporateTax.run [i, a, o, d, m] =
    (max 0 (i * a + m * 1000000 - ((5000000 - o) * (if d = 0 then 365 else d) + 365 / 2) / 365 * 1000000) * 5500 + 100000000000 / 2) / 100000000000 := by
  have r : corporateTax.run [i, a, o, d, m] =
    (let n := max 0 (i * a + m * 1000000 - ((5000000 - o) * (if d = 0 then 365 else d) + 365 / 2) / 365 * 1000000); let q := n / 1000000; let r := min 1000000 (max 0 (n - q * 1000000))
     (q * 5500 + (r * 5500 + 100000 * 1000000 / 2) / 1000000) / 100000) := rfl
  rw [r]; dsimp only; omega

/-- **Florida corporate tax: 5.5% of Florida income above the exemption this corporation may use.**
Law: s. 220.12 (net income is the apportioned share "plus nonbusiness income allocated to this state ... less the exemption allowed by s. 220.14"), s. 220.14(1) ($50,000), (2) (a short year: "prorated on the basis of the number of days in
such year to 365"), (4) (a controlled group: "divided equally among such Florida members of the group, unless all of such members consent" to another split), s. 220.1105(5) (5.5 percent).
Says: if other members of a controlled group have the part o of the $50,000 exemption, there is one allowed exemption E, the nearest cent to ($50,000 - o) x days / 365 (a full year counts as 365 days), and the tax is the nearest cent to 5.5% of (income x fraction + nonbusiness income - E), computed on exact fractions of a cent; zero when that is
negative. A loss on either side reduces the other.
Why: the order matters. The exemption comes off after apportionment, so a multistate taxpayer keeps the full $50,000. An earlier version rounded the apportioned income first; comparison with the
control group showed one-cent differences in about 1 of 700 random cases, so the rule now follows the round-once policy.
An earlier version always took off $50,000 and was false about the law for a group and for a short year.
Limits: the law does not say how to round a short year's exemption; the rule rounds it to the cent. Losses carried forward and credits are not covered. -/
theorem corporateTax_correct (i a o d m : Int) :
    ∃ E, Nearest E ((5000000 - o) * (if d = 0 then 365 else d)) 365 ∧ Nearest (corporateTax.run [i, a, o, d, m]) (max 0 (i * a + m * 1000000 - E * 1000000) * 5500) 100000000000 := by
  refine ⟨halfUp.run [(5000000 - o) * (if d = 0 then 365 else d), 365], halfUp_nearest _ _ (by decide), ?_⟩
  rw [corporateTax_eval]
  show Nearest _ (max 0 (i * a + m * 1000000 - ((5000000 - o) * (if d = 0 then 365 else d) + 365 / 2) / 365 * 1000000) * 5500) _
  generalize ((5000000 - o) * (if d = 0 then 365 else d) + 365 / 2) / 365 = E
  generalize i * a = x
  unfold Nearest; omega

/-- **A group shares one exemption, a short year has part of it, and nonbusiness income is added.**
Law: s. 220.14(2) and (4), s. 220.12.
Says: two members of a controlled group with $50,000 of income each and half of the exemption owe $1,375.00 each, not zero. A tax year of 73 days has an exemption of $10,000, so $50,000 of income owes $2,200.00. A loss of $100,000 of which half belongs to
Florida, with $120,000 of nonbusiness income allocated to Florida, leaves $20,000 after the exemption and owes $1,100.00.
Why: one worked case for each input that the earlier version did not have. The first comes from the standing check of theorems against the law. -/
theorem corporateTax_cases : corporateTax.run [5000000, 1000000, 2500000, 0, 0] = 137500 ∧ corporateTax.run [5000000, 1000000, 0, 73, 0] = 220000 ∧
    corporateTax.run [-10000000, 500000, 0, 0, 12000000] = 110000 := by decide +kernel

/-- **A Florida-only corporation with the whole exemption and $50,000 or less owes nothing; above that, the tax starts from zero.**
Law: s. 220.14(1).
Says: with fraction 100%, the whole exemption, a full year and no nonbusiness income, tax is zero up to $50,000 (and for losses), and 5.5% of the excess beyond, to the nearest cent. There is no jump at $50,000.
Why: an exemption (first $50,000 free) is often confused with a threshold (everything taxed once you pass it). This settles which one was coded. -/
theorem corporateTax_exemption (i : Int) :
    (i ≤ 5000000 → corporateTax.run [i, 1000000, 0, 0, 0] = 0) ∧
    (5000000 ≤ i → Nearest (corporateTax.run [i, 1000000, 0, 0, 0]) ((i - 5000000) * 5500) 100000) := by
  rw [corporateTax_eval]; unfold Nearest; omega

def corporateRules : List Rule := [factor, apportionment, corporateTax]
def corporateParams : List Param := [fractionOne, citRate, citExemption, fullYearDays, salesWeight, propertyWeight, payrollWeight]
end TaxKernel.Florida
