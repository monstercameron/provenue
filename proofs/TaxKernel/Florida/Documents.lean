import TaxKernel.Families
/-!
# Florida documentary stamp and intangible taxes

Law: s. 201.02(1)(a) (deeds), s. 201.08(1) (notes and mortgages), s. 199.133(1) (nonrecurring intangible tax on mortgages). The Miami-Dade deed rate and surtax are in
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
    input := amt "consideration" "Price paid, including any mortgage on the property", rate := deedRate }
def mortgage : PerHundred :=
  { fn := "FloridaMortgageStampTax", title := "Documentary stamp tax on a recorded mortgage", jur := "florida", cat := "transfer"
    records := ["fl-doc-stamp-mortgages"], cite := "s. 201.08(1)(b), Fla. Stat. (2026)"
    doc := "documentary stamp tax on a mortgage or other recorded lien: 35 cents for each $100 of debt or fraction of it, with no maximum."
    input := amt "debt" "Amount secured", rate := noteRate }
def note : Rule :=
  { fn := "FloridaNoteStampTax", title := "Documentary stamp tax on an unsecured note", jur := "florida", cat := "transfer"
    records := ["fl-doc-stamp-notes"], cite := "s. 201.08(1)(a), Fla. Stat. (2026)"
    doc := "documentary stamp tax on a promissory note not secured by Florida real estate: 35 cents for each $100 or fraction, at most $2,450."
    inputs := [amt "debt" "Face amount of the note"], body := .min (mortgage.rule.app [v 0]) noteCap }
def intangible : Flat :=
  { fn := "FloridaIntangibleTax", title := "Nonrecurring intangible tax on a mortgage", jur := "florida", cat := "transfer"
    records := ["fl-nonrecurring-intangible-tax"], cite := "s. 199.133(1), Fla. Stat. (2026)"
    doc := "the one-time 2-mill (0.2%) tax on new debt secured by Florida real estate."
    input := amt "debt" "Amount secured by Florida real property", rate := intangibleRate }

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
theorem note_le_mortgage (x : Int) : note.run [x] ≤ mortgage.rule.run [x] ∧ (x ≤ 70000000 → note.run [x] = mortgage.rule.run [x]) := by
  show min ((x + (10000 - 1)) / 10000 * 35) 245000 ≤ (x + (10000 - 1)) / 10000 * 35 ∧
    (x ≤ 70000000 → min ((x + (10000 - 1)) / 10000 * 35) 245000 = (x + (10000 - 1)) / 10000 * 35)
  omega

/-- **Each document tax uses the rate of its own law.**
Law: ss. 201.02(1)(a) (70 cents per $100 on deeds), 201.08(1)(b) (35 cents per $100 on mortgages), 199.133(1) (2 mills on secured debt), quoted at the constants.
Says: worked amounts, written from the words of the law and not from the constants: a $100,000.00 deed owes $700.00, and one cent more of price owes $700.70; a $100,000.00 mortgage owes $350.00 stamp tax and $200.00 intangible tax.
Why: deed and mortgage share a proof that holds for any rate per $100. It would accept a deed taxed at the mortgage rate, half of what is owed. The need was found by planting that fault (bench/mutation). -/
theorem document_rates :
    deedOther.rule.run [10000000] = 70000 ∧ deedOther.rule.run [10000001] = 70070 ∧ mortgage.rule.run [10000000] = 35000 ∧ intangible.rule.run [10000000] = 20000 := by decide +kernel

def documentRules : List Rule := [deedOther.rule, mortgage.rule, note, intangible.rule]
def documentParams : List Param := [deedRate, noteRate, noteCap, intangibleRate]
end TaxKernel.Florida
