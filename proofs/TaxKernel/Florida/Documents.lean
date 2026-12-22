import TaxKernel.Florida.Corporate
/-!
# Florida documentary stamp and intangible taxes

Law: s. 201.02(1)(a) (deeds), s. 201.08(1) (notes and mortgages), s. 199.133 (nonrecurring intangible tax on mortgages), s. 199.145(4) (refinancing). The Miami-Dade deed rate and surtax are in
`MiamiDade/Documents.lean`.
-/
namespace TaxKernel.Florida
open TaxKernel

def ch201 : String := "florida/statutes/txt/ch201.txt"
def deedRate : Param := ⟨"flDeedRate", 70, "cents", "70 cents", "s. 201.02(1)(a), Fla. Stat. (2026)", ch201,
  "on each $100 of the consideration therefor the tax shall be 70 cents"⟩
def noteRate : Param := ⟨"flNoteRate", 35, "cents", "35 cents", "s. 201.08(1)(a), Fla. Stat. (2026)", ch201,
  "the tax shall be 35 cents on each $100 or fraction thereof of the indebtedness or obligation evidenced thereby"⟩
def noteCap : Param := ⟨"flNoteCap", 245000, "cents", "$2,450", "s. 201.08(1)(a), Fla. Stat. (2026)", ch201,
  "The tax on any document described in this paragraph [note 1]may not exceed $2,450."⟩
def intangibleRate : Param := ⟨"flIntangibleRate", 200, "rate", "2 mills", "s. 199.133(1), Fla. Stat. (2026)", "florida/statutes/txt/ch199.txt",
  "A one-time nonrecurring tax of 2 mills is hereby imposed on each dollar of the just valuation"⟩

def deedOther : PerHundred :=
  { fn := "FloridaDeedTax", title := "Documentary stamp tax on a deed (outside Miami-Dade)", jur := "florida", cat := "transfer"
    records := ["fl-doc-stamp-deeds"], cite := "s. 201.02(1)(a), Fla. Stat. (2026)"
    doc := "documentary stamp tax on a deed in any county except Miami-Dade: 70 cents for each $100 of consideration or fraction of it."
    input := amt "consideration" "Price paid, including any mortgage on the property; for anything given instead of money, its fair market value or, if unknown, that of the property", rate := deedRate }
def mortgage : Rule :=
  { fn := "FloridaMortgageStampTax", title := "Documentary stamp tax on a recorded mortgage", jur := "florida", cat := "transfer"
    records := ["fl-doc-stamp-mortgages"], cite := "s. 201.08(1)(b), Fla. Stat. (2026)"
    doc := "documentary stamp tax on ordinary debt recorded in Florida, at 35 cents for each started $100 of previously untaxed debt. Special loans, including disaster relief, require separate treatment."
    inputs := [amt "debt" "Debt actually secured now, or the closing principal limit for a reverse mortgage", amt "alreadyTaxed" "Principal already covered by Florida stamps on the same debt, including any earlier note or lien. For an increase on a renewal use the unpaid term balance or original revolving limit. Enter zero if none."]
    body := ceilDiv.app [.max 0 (v 0 - v 1), hundredDollars] * noteRate }
def note : Rule :=
  { fn := "FloridaNoteStampTax", title := "Documentary stamp tax on an unsecured note", jur := "florida", cat := "transfer"
    records := ["fl-doc-stamp-notes"], cite := "s. 201.08(1)(a), Fla. Stat. (2026)"
    doc := "documentary stamp tax on a promissory note not secured by Florida real estate: 35 cents for each $100 or fraction, at most $2,450."
    inputs := [amt "debt" "Face amount of the note"], body := .min (ceilDiv.app [v 0, hundredDollars] * noteRate) noteCap }
def intangible : Rule :=
  { fn := "FloridaIntangibleTax", title := "Nonrecurring intangible tax on a mortgage", jur := "florida", cat := "transfer"
    records := ["fl-nonrecurring-intangible-tax"], cite := "ss. 199.133, 199.145(4), Fla. Stat. (2026)"
    doc := "the one-time 2-mill (0.2%) tax on new debt secured by Florida real estate: on the part of the debt that the Florida real estate secures, and never on more than its value."
    inputs := [amt "debt" "Principal of the new loan",
      amt "alreadyTaxed" "For a previously taxed loan refinanced with the original lender or its assignee, unpaid principal plus accrued unpaid interest. Enter zero if the debt increases and the original borrower is released, or for any other loan",
      amt "floridaValue" "Value of the Florida real property that secures the loan", amt "otherValue" "Value of all other property that secures the loan; 0 if there is none"]
    -- Divide in two parts so no product of two trillion-cent balances is needed.
    -- A million cents of allocated principal yields an integral number of cents of tax.
    body := .letE "newDebt" (.max 0 (v 0 - v 1)) <|
      .letE "total" (.max 1 (v 2 + v 3)) <|
      .ifLe (v 4) (v 2 + v 3)
        (.letE "high" (v 4 / 1000000) <|
         .letE "low" (.min 999999 (.max 0 (v 4 - v 6 * 1000000))) <|
         .letE "whole" (.min (v 6) (v 6 * v 2 / v 5)) <|
         .letE "carry" (.min 2000000000000 (.max 0 (v 6 * v 2 - v 8 * v 5))) <|
         v 8 * (1000000 * intangibleRate.e / rateScale.e) +
           halfUp.app [v 9 * 1000000 + v 7 * v 2, v 5 * .max 1 (rateScale.e / intangibleRate.e)])
        (atRate (v 2) intangibleRate) }

/-- **A recorded mortgage: 35 cents per started $100 of debt that was not taxed before, without a maximum.**
Law: s. 201.08(1)(b): the tax is due on the amount that "exceeds the aggregate amount upon which tax was previously paid"; (1)(a): "35 cents on each $100 or fraction thereof".
Says: the tax is 35 cents times the number of started hundreds of the untaxed part, and zero if everything was taxed before. A mortgage of $100,000 that renews $60,000 of taxed debt owes $140.00, not $350.00.
Why: a business that renews or increases a loan would otherwise pay twice on the old part.
Limits: ordinary recorded loans under section 201.08. The caller supplies the prior stamped principal. The schedule does not settle special modifications, warehouse collateral, international financing, other-state credits or public and disaster loans. -/
theorem mortgage_correct (x t : Int) :
    (∃ k, Ceil k (max 0 (x - t)) 10000 ∧ mortgage.run [x, t] = k * 35) ∧ (x ≤ t → mortgage.run [x, t] = 0) ∧ mortgage.run [10000000, 6000000] = 14000 := by
  have e : mortgage.run [x, t] = (max 0 (x - t) + (10000 - 1)) / 10000 * 35 := rfl
  refine ⟨⟨_, ceilDiv_ceil (max 0 (x - t)) 10000 (by decide), e⟩, fun h => ?_, by decide +kernel⟩
  rw [e]; omega

private theorem apportioned {b f d : Int} (hb : 0 ≤ b) (hd : 0 < d) (hle : f ≤ d) (hm : d ≤ 2000000000000) :
    min (b / 1000000) (b / 1000000 * f / d) * 2000 +
      halfUp.run [min 2000000000000 (max 0 (b / 1000000 * f - min (b / 1000000) (b / 1000000 * f / d) * d)) * 1000000 +
        min 999999 (max 0 (b - b / 1000000 * 1000000)) * f, d * 500] = halfUp.run [b * f, d * 500] := by
  have q : b / 1000000 * f / d ≤ b / 1000000 :=
    Int.ediv_le_of_le_mul hd (Int.mul_le_mul_of_nonneg_left hle (by omega))
  have e1 := Int.emod_add_mul_ediv (b / 1000000 * f) d
  have e2 := Int.emod_nonneg (b / 1000000 * f) (show d ≠ 0 by omega)
  have e3 := Int.emod_lt_of_pos (b / 1000000 * f) hd
  rw [Int.min_eq_right q, show min 999999 (max 0 (b - b / 1000000 * 1000000)) = b - b / 1000000 * 1000000 by omega]
  generalize b / 1000000 = h at *
  generalize h * f / d = w at *
  rw [show min 2000000000000 (max 0 (h * f - w * d)) = h * f - w * d by rw [Int.mul_comm w d]; omega]
  have ev (n : Int) : halfUp.run [n, d * 500] = (n + d * 500 / 2) / (d * 500) := rfl
  rw [ev, ev, show b * f + d * 500 / 2 =
    (h * f - w * d) * 1000000 + (b - h * 1000000) * f + d * 500 / 2 + w * 2000 * (d * 500) by grind,
    Int.add_mul_ediv_right _ _ (by omega), Int.add_comm]

theorem intangible_eval (x t f o : Int) (ho : 0 ≤ o) (hm : f + o ≤ 2000000000000) :
    intangible.run [x, t, f, o] = if max 0 (x - t) ≤ f + o then halfUp.run [max 0 (x - t) * f, max 1 (f + o) * 500]
      else halfUp.run [f, 500] := by
  let b := max 0 (x - t)
  let d := max 1 (f + o)
  let h := b / 1000000
  let w := min h (h * f / d)
  change (if b ≤ f + o then w * 2000 + halfUp.run [min 2000000000000 (max 0 (h * f - w * d)) * 1000000 +
    min 999999 (max 0 (b - h * 1000000)) * f, d * 500] else halfUp.run [f * 200, 100000]) = _
  split
  · exact apportioned (by omega) (by omega) (by omega) (by omega)
  · change (f * 200 + 50000) / 100000 = (f + 250) / 500
    omega

/-- **Only the final intangible tax is rounded.**
Law: s. 199.133(1)–(2) taxes at 2 mills in the “same ratio” as the Florida real property bears to all security, up to its value. Section 199.145(4) taxes the excess in a qualifying refinancing.
Says: if new debt is at most all security, multiply it by the Florida value and divide by 500 times all security. Above that point divide the Florida value by 500. Round to the nearest cent, halves up.
Why: the Department’s three examples all have simple fractions. A third of $100 million gives $66,666.67. At half of $4.99 the tax is still below a half cent.
Limits: ordinary apportionment, without the optional first-collateral election. The value limit applies to the new part of the debt. -/
theorem intangible_correct (x t f o : Int) (hf : 0 < f) (ho : 0 ≤ o) (hm : f + o ≤ 2000000000000) :
    (if max 0 (x - t) ≤ f + o then Nearest (intangible.run [x, t, f, o]) (max 0 (x - t) * f) ((f + o) * 500)
      else Nearest (intangible.run [x, t, f, o]) f 500) ∧
    intangible.run [15125000, 0, 15000000, 0] = 30000 ∧ intangible.run [15125000, 0, 15125000, 15125000] = 15125 ∧ intangible.run [100000000, 0, 25000000, 75000000] = 50000 ∧
    intangible.run [10000000, 0, 8000000, 0] = 16000 ∧ intangible.run [10000000, 6000000, 20000000, 0] = 8000 ∧
    intangible.run [10000000000, 0, 100000000000, 200000000000] = 6666667 ∧ intangible.run [499, 0, 500, 500] = 0 ∧
    intangible.run [500, 0, 500, 500] = 1 ∧ intangible.run [1000000000000, 0, 1000000000000, 1000000000000] = 1000000000 := by
  refine ⟨?_, by decide +kernel⟩
  rw [intangible_eval x t f o ho hm, show max 1 (f + o) = f + o by omega]
  split <;> exact halfUp_nearest _ _ (by omega)

/-- **Unsecured notes: 35 cents per started $100, capped at $2,450.**
Law: s. 201.08(1)(a).
Says: the tax is the lesser of $2,450 and 35 cents times the number of started hundreds; the cap is first reached for a debt just over $699,900.
Why: the cap exists only for unsecured notes. The rule for recorded mortgages is separate and has none, so the two cannot be confused by a flag. -/
theorem note_correct (x : Int) :
    (∃ k, Ceil k x 10000 ∧ note.run [x] = min (k * 35) 245000) ∧ note.run [x] ≤ 245000 ∧ (note.run [x] = 245000 ↔ 69990000 < x) := by
  have e : note.run [x] = min ((x + (10000 - 1)) / 10000 * 35) 245000 := rfl
  refine ⟨⟨(x + (10000-1)) / 10000, ceilDiv_ceil x 10000 (by decide), e⟩, ?_, ?_⟩ <;> rw [e] <;> omega

/-- **A note never costs more than a mortgage for the same amount.**
Law: s. 201.08(1)(a) and (b).
Says: capped tax is at most uncapped tax, and equal up to $700,000.
Why: relates the two rules, which share a rate but differ in the cap. -/
theorem note_le_mortgage (x : Int) (hx : 0 ≤ x) : note.run [x] ≤ mortgage.run [x, 0] ∧ (x ≤ 70000000 → note.run [x] = mortgage.run [x, 0]) := by
  show min ((x + (10000 - 1)) / 10000 * 35) 245000 ≤ (max 0 (x - 0) + (10000 - 1)) / 10000 * 35 ∧
    (x ≤ 70000000 → min ((x + (10000 - 1)) / 10000 * 35) 245000 = (max 0 (x - 0) + (10000 - 1)) / 10000 * 35)
  omega

/-- **Each document tax uses the rate of its own law.**
Law: ss. 201.02(1)(a) (70 cents per $100 on deeds), 201.08(1)(b) (35 cents per $100 on mortgages), 199.133(1) (2 mills on secured debt), quoted at the constants.
Says: worked amounts, written from the words of the law and not from the constants: a $100,000.00 deed owes $700.00, and one cent more of price owes $700.70; a new $100,000.00 mortgage owes $350.00 stamp tax, and $200.00 intangible tax if it
is secured only by Florida real property worth at least as much. If that property is worth $80,000, the intangible tax is $160.00.
Why: deed and mortgage share a proof that holds for any rate per $100. It would accept a deed taxed at the mortgage rate, half of what is owed. The need was found by planting that fault (bench/mutation).
Limits: the whole price is taxable consideration, and the debt was not taxed before. -/
theorem document_rates :
    deedOther.rule.run [10000000] = 70000 ∧ deedOther.rule.run [10000001] = 70070 ∧ mortgage.run [10000000, 0] = 35000 ∧
    intangible.run [10000000, 0, 10000000, 0] = 20000 ∧ intangible.run [10000000, 0, 8000000, 0] = 16000 := by decide +kernel

/-- **Official example: the note, the bond and the deeds of Form DR-228.**
Law: worksheet of Form DR-228 (florida/pubs/dr228.txt): "A note of $252,150 is executed" with "2,522 (taxable $100 units) x $.35 = $882.70"; "A corporate bond in the amount of $100,000" with "1,000 (taxable $100 units) x $.35 = $350.00"; a deed to property in any other
county than Miami-Dade "is delivered for consideration of $404,105" with "4,042 (taxable $100 units) x $.70 = $2,829.40"; a transfer for "$535,750" with "5,358 (taxable $100 units) x $.70 = $3,750.60".
Says: the rules give $882.70, $350.00, $2,829.40 and $3,750.60.
Why: all inputs and results are copied from the form. Three of the four amounts are not whole hundreds, so they test that a started $100 counts in full.
Limits: the last amount is the form's example for the sale of an interest in a conduit entity, a company that received the real property without full payment. Such a sale is taxed at 70 cents also in Miami-Dade (s. 201.02(1)(b)2., Fla. Stat.). Our Miami-Dade deed rules are about deeds and do not cover it. -/
theorem documents_official :
    note.run [25215000] = 88270 ∧ note.run [10000000] = 35000 ∧ deedOther.rule.run [40410500] = 282940 ∧ deedOther.rule.run [53575000] = 375060 := by decide +kernel

def documentRules : List Rule := [deedOther.rule, mortgage, note, intangible]
def documentParams : List Param := [deedRate, noteRate, noteCap, intangibleRate]
end TaxKernel.Florida
