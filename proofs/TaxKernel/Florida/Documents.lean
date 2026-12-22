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
    doc := "documentary stamp tax on a mortgage or other recorded lien: 35 cents for each $100 of debt or fraction of it, with no maximum. Only debt on which the tax was not paid before is taxed."
    inputs := [amt "debt" "Amount secured", amt "alreadyTaxed" "Part of it on which stamp tax was already paid, for example on the note or on the debt that this mortgage renews; 0 if none"]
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
      amt "alreadyTaxed" "Unpaid balance and accrued interest of a taxed loan that the same lender refinances with this one while the first borrower stays liable; 0 otherwise",
      amt "floridaValue" "Value of the Florida real property that secures the loan", amt "otherValue" "Value of all other property that secures the loan; 0 if there is none"]
    body := .letE "portion" (halfUp.app [.max 0 (v 0 - v 1) * factor.app [v 2, v 2 + v 3], fractionOne]) <| atRate (.min (v 4) (v 2)) intangibleRate }

/-- **A recorded mortgage: 35 cents per started $100 of debt that was not taxed before, without a maximum.**
Law: s. 201.08(1)(b): the tax is due on the amount that "exceeds the aggregate amount upon which tax was previously paid"; (1)(a): "35 cents on each $100 or fraction thereof".
Says: the tax is 35 cents times the number of started hundreds of the untaxed part, and zero if everything was taxed before. A mortgage of $100,000 that renews $60,000 of taxed debt owes $140.00, not $350.00.
Why: a business that renews or increases a loan would otherwise pay twice on the old part.
Limits: whether the earlier tax counts for this mortgage is decided before calling the rule. -/
theorem mortgage_correct (x t : Int) :
    (∃ k, Ceil k (max 0 (x - t)) 10000 ∧ mortgage.run [x, t] = k * 35) ∧ (x ≤ t → mortgage.run [x, t] = 0) ∧ mortgage.run [10000000, 6000000] = 14000 := by
  have e : mortgage.run [x, t] = (max 0 (x - t) + (10000 - 1)) / 10000 * 35 := rfl
  refine ⟨⟨_, ceilDiv_ceil (max 0 (x - t)) 10000 (by decide), e⟩, fun h => ?_, by decide +kernel⟩
  rw [e]; omega

/-- **The intangible tax follows the Florida share of the security and stops at the value of the Florida property.**
Law: s. 199.133(1) ("2 mills"); (2): the taxed portion has "the same ratio to the entire principal balance ... as the value of the real property situated in this state bears to the value of all of the security", and "In no event" may it
"exceed in value the value of the real property situated in this state which is the security"; s. 199.145(4): on refinancing with the same lender only the excess over the old balance is taxed.
Says: let s be the value of the Florida real property divided by the value of all security, to six decimals, and p the nearest cent to the new debt times s. Without other security s is exactly 1. The tax is the nearest cent to 0.2% of the smaller of p and the value of the Florida property.
Why: the earlier version taxed the whole loan. The first three worked cases are the state's own: $151,250 of debt bears $300.00 if the property is worth $150,000, and $151.25 if half of the security is in Florida; $1,000,000 bears $500.00 if $250,000
of $1,000,000 of security is Florida real property. $100,000 on property worth $80,000
bears $160.00, and $100,000 that refinances $60,000 bears $80.00.
Limits: if all security is Florida real property and personal property, the owner may choose another split. How the value limit works together with an old balance is not said; the rule applies it to the new part. -/
theorem intangible_correct (x t f o : Int) (hf : 0 < f) (ho : 0 ≤ o) :
    (∃ s p, Nearest s (f * 1000000) (f + o) ∧ (o = 0 → s = 1000000) ∧ Nearest p (max 0 (x - t) * s) 1000000 ∧ Nearest (intangible.run [x, t, f, o]) (min p f * 200) 100000) ∧
    intangible.run [15125000, 0, 15000000, 0] = 30000 ∧ intangible.run [15125000, 0, 15125000, 15125000] = 15125 ∧ intangible.run [100000000, 0, 25000000, 75000000] = 50000 ∧
    intangible.run [10000000, 0, 8000000, 0] = 16000 ∧ intangible.run [10000000, 6000000, 20000000, 0] = 8000 := by
  refine ⟨⟨factor.run [f, f + o], halfUp.run [max 0 (x - t) * factor.run [f, f + o], 1000000], factor_correct f (f + o) (by omega) (by omega), fun h => ?_, halfUp_nearest _ _ (by decide),
    halfUp_nearest (min (halfUp.run [max 0 (x - t) * factor.run [f, f + o], 1000000]) f * 200) 100000 (by decide)⟩, by decide +kernel⟩
  rw [h, Int.add_zero]; exact factor_whole f hf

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
