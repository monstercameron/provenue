import TaxKernel.Federal.Excise
/-!
# Federal alcohol and tobacco taxes, 2026

Law: IRC 5001 (distilled spirits), 5041 (wine and hard cider), 5051 (beer), 5701 (tobacco products), 5731 and 4901(b) (tobacco occupational tax); regulations 27 CFR parts 19, 24, 25 and 40.

Spirits, beer and the wine credit have rates that depend on how much was already removed in the calendar year. The rules take the whole year's quantity. The tax for one return period is the
rule at the year-to-date quantity after the period minus the rule at the quantity before it, so that the returns of a year add up to the year's tax exactly.
The limits belong to a controlled group as a whole and must be divided among its members.
-/
namespace TaxKernel.Federal
open TaxKernel

/-- Total of a rate schedule counted one small unit at a time: unit number `k` (from 0) bears `rate k`. This is what "on the first 100,000 gallons" means, stated without any formula for the bands. -/
def pile (rate : Nat → Int) : Nat → Int
  | 0 => 0
  | n + 1 => pile rate n + rate n

/-! ## Distilled spirits -/

def spiritsFull : Param := ⟨"spiritsRate", 13500000, "ucents", "$13.50", "IRC 5001(a)(1)", irc "5001", "a tax at the rate of $13.50 on each proof gallon and a proportionate tax at the like rate on all fractional parts of a proof gallon"⟩
def spiritsLowRate : Param := ⟨"spiritsFirstRate", 2700000, "ucents", "$2.70", "IRC 5001(c)(1)(A)", irc "5001", "$2.70 per proof gallon on the first 100,000 proof gallons of distilled spirits"⟩
def spiritsLow : Param := ⟨"spiritsFirstGallons", 100000, "count", "100,000", "IRC 5001(c)(1)(A)", irc "5001", "$2.70 per proof gallon on the first 100,000 proof gallons of distilled spirits"⟩
def spiritsNextRate : Param := ⟨"spiritsNextRate", 13340000, "ucents", "$13.34", "IRC 5001(c)(1)(B)", irc "5001", "$13.34 per proof gallon on the first 22,130,000 of"⟩
def spiritsNext : Param := ⟨"spiritsNextGallons", 22130000, "count", "22,130,000", "IRC 5001(c)(1)(B)", irc "5001", "$13.34 per proof gallon on the first 22,130,000 of"⟩

def spirits : Rule :=
  { fn := "DistilledSpiritsTax", title := "Distilled spirits tax", jur := "federal", cat := "excise"
    records := ["fed-distilled-spirits"], cite := "IRC 5001(a)(1), (c)"
    doc := "the tax on spirits removed for sale in a calendar year, per proof gallon (gallons × proof ÷ 100). A distiller or processor pays $2.70 on the first 100,000 proof gallons, $13.34 on the next 22,130,000 and $13.50 above. An importer pays the full rate at entry and claims the difference back."
    inputs := [hundredths "proofGallons" "Proof gallons removed in the calendar year", choice "rates" "Which rates apply" ["Reduced rates (domestic distiller or processor)", "Full rate (importer at entry)"]]
    body := .letE "scaled" (.ifEq (v 1) 0
      (.min (v 0) (100 * spiritsLow.e) * spiritsLowRate + .min (.max 0 (v 0 - 100 * spiritsLow.e)) (100 * spiritsNext.e) * spiritsNextRate +
        .max 0 (v 0 - 100 * spiritsLow.e - 100 * spiritsNext.e) * spiritsFull)
      (v 0 * spiritsFull)) <| halfUp.app [v 2, ucentsPerCentHundredths] }

/-- Rate on hundredth-gallon number `k` of the year, in millionths of a dollar per proof gallon. -/
def spiritsRateAt (k : Nat) : Int := if k < 100 * 100000 then 2700000 else if k < 100 * (100000 + 22130000) then 13340000 else 13500000

theorem spirits_eval (q : Int) : spirits.run [q, 0] =
      halfUp.run [min q 10000000 * 2700000 + min (max 0 (q - 10000000)) 2213000000 * 13340000 + max 0 (q - 10000000 - 2213000000) * 13500000, 1000000] ∧
    spirits.run [q, 1] = halfUp.run [q * 13500000, 1000000] := ⟨rfl, rfl⟩
theorem spirits_pile (q : Nat) :
    min (q : Int) 10000000 * 2700000 + min (max 0 ((q : Int) - 10000000)) 2213000000 * 13340000 + max 0 ((q : Int) - 10000000 - 2213000000) * 13500000 = pile spiritsRateAt q := by
  induction q with
  | zero => unfold pile; omega
  | succ n ih => unfold pile; rw [← ih]; unfold spiritsRateAt; (repeat' split) <;> omega

/-- **Spirits: every proof gallon bears the rate of its place in the year.**
Law: IRC 5001(c)(1): "$2.70 per proof gallon on the first 100,000 proof gallons", "$13.34 per proof gallon on the first 22,130,000 of" (the next words are garbled in the Code itself) "proof gallons of distilled spirits to which subparagraph (A) does not apply".
Says: the tax is the nearest cent to the sum over all hundredths of a proof gallon, each charged $2.70, $13.34 or $13.50 a gallon according to its number; at the full rate it is the nearest cent to $13.50 × quantity.
Why: the sum is a literal reading of "on the first"; the formula with minimums and maximums in the program is proved equal to it for every quantity. -/
theorem spirits_correct (q : Nat) : Nearest (spirits.run [q, 0]) (pile spiritsRateAt q) 1000000 ∧ Nearest (spirits.run [q, 1]) (q * 13500000) 1000000 := by
  rw [(spirits_eval q).1, (spirits_eval q).2, spirits_pile]
  exact ⟨halfUp_nearest _ _ (by decide), halfUp_nearest _ _ (by decide)⟩

/-- **Spirits thresholds: no jump at 100,000 or 22,230,000 proof gallons, only a new rate for the next gallon.**
Law: IRC 5001(c)(1).
Says: 100,000 proof gallons cost $270,000.00 and the next one $13.34; 22,230,000 cost $295,484,200.00 and the next one $13.50.
Why: a program that applies the new rate to the whole quantity would raise the bill by about a million dollars at the first threshold. -/
theorem spirits_edges :
    spirits.run [10000000, 0] = 27000000 ∧ spirits.run [10000100, 0] = 27000000 + 1334 ∧ spirits.run [2223000000, 0] = 29548420000 ∧ spirits.run [2223000100, 0] = 29548420000 + 1350 := by
  decide +kernel

/-- **Spirits: more is never cheaper, and the reduced rates save at most $4,620,800 a year.**
Law: IRC 5001(c); the amount follows from it.
Says: the tax is never negative and never falls as quantity grows; the reduced schedule never costs more than the full rate; the saving never exceeds $4,620,800.00 and is exactly that from 22,230,000 proof gallons on.
Why: the maximum saving is what is at stake when a controlled group divides the limits, or an importer is assigned part of them. -/
theorem spirits_bounds (q r : Int) (h0 : 0 ≤ q) (h : q ≤ r) :
    0 ≤ spirits.run [q, 0] ∧ spirits.run [q, 0] ≤ spirits.run [r, 0] ∧ spirits.run [q, 1] ≤ spirits.run [r, 1] ∧ spirits.run [q, 0] ≤ spirits.run [q, 1] ∧
    spirits.run [q, 1] - spirits.run [q, 0] ≤ 462080000 ∧ (2223000000 ≤ q → spirits.run [q, 1] - spirits.run [q, 0] = 462080000) := by
  have e : ∀ n d, halfUp.run [n, d] = (n + d / 2) / d := fun _ _ => rfl
  simp only [(spirits_eval q).1, (spirits_eval q).2, (spirits_eval r).1, (spirits_eval r).2, e]
  refine ⟨?_, ?_, ?_, ?_, ?_, fun h' => ?_⟩ <;> omega

/-! ## Wine -/

def wineParam (go shown : String) (value : Int) (cite quote : String) : Param := ⟨go, value, "ucents", shown, cite, irc "5041", quote⟩
def wineCider : Item := ⟨"Hard cider", wineParam "wineCiderRate" "22.6 cents" 226000 "IRC 5041(b)(6)" "On hard cider, 22.6 cents per wine gallon.", []⟩
def wineFirst : Item := ⟨"Still wine up to 16% alcohol", wineParam "wineRate16" "$1.07" 1070000 "IRC 5041(b)(1)" "On still wines containing not more than 16 percent of alcohol by volume, $1.07 per wine gallon", []⟩
def wineRest : List Item :=
  [⟨"Still wine over 16% up to 21%", wineParam "wineRate21" "$1.57" 1570000 "IRC 5041(b)(2)" "On still wines containing more than 16 percent and not exceeding 21 percent of alcohol by volume, $1.57 per wine gallon", []⟩,
   ⟨"Still wine over 21% up to 24%", wineParam "wineRate24" "$3.15" 3150000 "IRC 5041(b)(3)" "On still wines containing more than 21 percent and not exceeding 24 percent of alcohol by volume, $3.15 per wine gallon", []⟩,
   ⟨"Champagne and other sparkling wine", wineParam "wineSparklingRate" "$3.40" 3400000 "IRC 5041(b)(4)" "On champagne and other sparkling wines, $3.40 per wine gallon", []⟩,
   ⟨"Artificially carbonated wine", wineParam "wineCarbonatedRate" "$3.30" 3300000 "IRC 5041(b)(5)" "On artificially carbonated wines, $3.30 per wine gallon", []⟩, wineCider]
def wineItems : List Item := wineFirst :: wineRest

def creditFirst : Param := wineParam "wineCreditFirstRate" "$1" 1000000 "IRC 5041(c)(1)(A)(i)" "$1 per wine gallon on the first 30,000 wine gallons of wine"
def creditSecond : Param := wineParam "wineCreditSecondRate" "90 cents" 900000 "IRC 5041(c)(1)(A)(ii)" "90 cents per wine gallon on the first 100,000 wine gallons of wine to which clause (i) does not apply"
def creditThird : Param := wineParam "wineCreditThirdRate" "53.5 cents" 535000 "IRC 5041(c)(1)(A)(iii)" "53.5 cents per wine gallon on the first 620,000 wine gallons of wine to which clauses (i) and (ii) do not apply"
def ciderFirst : Param := wineParam "ciderCreditFirstRate" "6.2 cents" 62000 "IRC 5041(c)(1)(B)(i)" "by substituting “6.2 cents” for “$1”"
def ciderSecond : Param := wineParam "ciderCreditSecondRate" "5.6 cents" 56000 "IRC 5041(c)(1)(B)(ii)" "by substituting “5.6 cents” for “90 cents”"
def ciderThird : Param := wineParam "ciderCreditThirdRate" "3.3 cents" 33000 "IRC 5041(c)(1)(B)(iii)" "by substituting “3.3 cents” for “53.5 cents”"
def creditA : Param := ⟨"wineCreditFirstGallons", 30000, "count", "30,000", "IRC 5041(c)(1)(A)(i)", irc "5041", "$1 per wine gallon on the first 30,000 wine gallons of wine"⟩
def creditB : Param := ⟨"wineCreditSecondGallons", 100000, "count", "100,000", "IRC 5041(c)(1)(A)(ii)", irc "5041", "90 cents per wine gallon on the first 100,000 wine gallons of wine to which clause (i) does not apply"⟩
def creditC : Param := ⟨"wineCreditThirdGallons", 620000, "count", "620,000", "IRC 5041(c)(1)(A)(iii)", irc "5041", "53.5 cents per wine gallon on the first 620,000 wine gallons of wine to which clauses (i) and (ii) do not apply"⟩

def wineGallons (doc : String) : Input := hundredths "gallons" doc
def wine : Rule :=
  { fn := "WineTax", title := "Wine tax before credit", jur := "federal", cat := "excise"
    records := ["fed-wine"], cite := "IRC 5041(b), (d); 27 CFR 24.270"
    doc := "the tax on wine or hard cider removed for sale, before the producer's credit. The quantity is first rounded to a tenth of a gallon, five hundredths going up, as the law requires. Wine over 24% alcohol is taxed as spirits."
    inputs := [wineGallons "Wine gallons (231 cubic inches) of this class removed", choice "class" "Tax class" (wineItems.map (·.label))]
    body := .letE "unitRate" (pickE (v 1) 0 wineFirst wineRest) <| halfUp.app [halfUp.app [v 0, 10] * v 2, 10 * ucentsPerCent.e] }
def wineCredit : Rule :=
  { fn := "WineProducerCredit", title := "Wine producer's credit", jur := "federal", cat := "excise"
    records := ["fed-wine"], cite := "IRC 5041(c)(1)"
    doc := "the credit for wine a producer made and removed in the calendar year: $1.00 a gallon on the first 30,000 gallons, 90 cents on the next 100,000 and 53.5 cents on the next 620,000 (hard cider: 6.2, 5.6 and 3.3 cents). An importer claims it as a refund."
    inputs := [wineGallons "Wine gallons produced and removed in the calendar year", choice "kind" "Kind of wine" ["Wine other than hard cider", "Hard cider"]]
    body := .letE "tenths" (halfUp.app [v 0, 10]) <|
      .letE "first" (.ifEq (v 1) 0 creditFirst ciderFirst) <| .letE "second" (.ifEq (v 1) 0 creditSecond ciderSecond) <| .letE "third" (.ifEq (v 1) 0 creditThird ciderThird) <|
      halfUp.app [.min (v 2) (10 * creditA.e) * v 3 + .min (.max 0 (v 2 - 10 * creditA.e)) (10 * creditB.e) * v 4 +
      .min (.max 0 (v 2 - 10 * creditA.e - 10 * creditB.e)) (10 * creditC.e) * v 5, 10 * ucentsPerCent.e] }
def wineAfter : Rule :=
  { fn := "WineTaxAfterCredit", title := "Wine tax after the producer's credit", jur := "federal", cat := "excise"
    records := ["fed-wine"], cite := "IRC 5041(b), (c), (d)"
    doc := "the year's tax on wine of one class for a producer who makes only that class, after the credit. With several classes, compute the tax of each class and the credit on the year's gallons separately."
    inputs := [wineGallons "Wine gallons produced and removed in the calendar year", choice "class" "Tax class" (wineItems.map (·.label))]
    body := .letE "kind" (.ifEq (v 1) 5 1 0) <| wine.app [v 0, v 1] - wineCredit.app [v 0, v 2] }

/-- Credit on tenth-gallon number `k` of the year, in millionths of a dollar per gallon. -/
def wineCreditAt (k : Nat) : Int := if k < 10 * 30000 then 1000000 else if k < 10 * (30000 + 100000) then 900000 else if k < 10 * (30000 + 100000 + 620000) then 535000 else 0
def ciderCreditAt (k : Nat) : Int := if k < 10 * 30000 then 62000 else if k < 10 * (30000 + 100000) then 56000 else if k < 10 * (30000 + 100000 + 620000) then 33000 else 0

theorem wine_eval (g : Int) (n : Nat) (h : n < wineItems.length) : wine.run [g, n] = halfUp.run [halfUp.run [g, 10] * (wineItems[n]).value, 100000] := by
  have e := eval_pick [g, (n : Int)] (v 1) wineRest 0 wineFirst
  show halfUp.run [halfUp.run [g, 10] * TaxKernel.eval [g, (n : Int)] (pickE (v 1) 0 wineFirst wineRest), 100000] = _
  rw [e]; show halfUp.run [halfUp.run [g, 10] * pickV n 0 wineFirst wineRest, 100000] = _
  rw [pick_line _ _ n h]; rfl
/-- The credit in millionths of a dollar for `t` tenths of a gallon, times ten. -/
def creditSum (t a b c : Int) : Int := min t 300000 * a + min (max 0 (t - 300000)) 1000000 * b + min (max 0 (t - 300000 - 1000000)) 6200000 * c
theorem wineCredit_eval (g : Int) : wineCredit.run [g, 0] = halfUp.run [creditSum (halfUp.run [g, 10]) 1000000 900000 535000, 100000] ∧
    wineCredit.run [g, 1] = halfUp.run [creditSum (halfUp.run [g, 10]) 62000 56000 33000, 100000] := ⟨rfl, rfl⟩
theorem wineCredit_pile (t : Nat) : creditSum t 1000000 900000 535000 = pile wineCreditAt t ∧ creditSum t 62000 56000 33000 = pile ciderCreditAt t := by
  unfold creditSum
  induction t with
  | zero => unfold pile; omega
  | succ n ih =>
    unfold pile; rw [← ih.1, ← ih.2]; unfold wineCreditAt ciderCreditAt
    constructor <;> (repeat' split) <;> omega

/-- **Wine: gallons to the nearest tenth first, then the class rate, then the nearest cent.**
Law: IRC 5041(b); 5041(d): "fractions of less than one-tenth gallon being converted to the nearest one-tenth gallon, and five-hundredths gallon being converted to the next full one-tenth gallon".
Says: with T the quantity in tenths rounded that way, the tax for each of the six classes is the nearest cent to T/10 × the rate of the class; 100.05 gallons are taxed as 100.1.
Why: the Code itself fixes how the quantity is rounded here; skipping that step changes the tax by up to 17 cents a removal. -/
theorem wine_correct (g : Int) (n : Nat) (h : n < wineItems.length) :
    (∃ T, Nearest T g 10 ∧ Nearest (wine.run [g, n]) (T * (wineItems[n]).value) 100000) ∧ wine.run [10005, n] = wine.run [10010, n] ∧ wine.run [10004, n] = wine.run [10000, n] := by
  refine ⟨⟨halfUp.run [g, 10], halfUp_nearest _ _ (by decide), ?_⟩, ?_, ?_⟩
  · rw [wine_eval g n h]; exact halfUp_nearest _ _ (by decide)
  · rw [wine_eval _ n h, wine_eval _ n h]; rfl
  · rw [wine_eval _ n h, wine_eval _ n h]; rfl

/-- **Wine credit: every tenth of a gallon earns the credit of its place in the year.**
Law: IRC 5041(c)(1)(A) and, for hard cider, (B).
Says: the credit is the nearest cent to the sum over all tenths of a gallon, each earning $1.00, 90 cents, 53.5 cents or nothing (cider: 6.2, 5.6, 3.3 cents or nothing) according to its number.
Why: the literal reading of "on the first", proved equal to the program's formula for every quantity. -/
theorem wineCredit_correct (g : Nat) :
    ∃ T : Nat, Nearest T g 10 ∧ Nearest (wineCredit.run [g, 0]) (pile wineCreditAt T) 100000 ∧ Nearest (wineCredit.run [g, 1]) (pile ciderCreditAt T) 100000 := by
  have e : halfUp.run [(g : Int), 10] = (((g + 5) / 10 : Nat) : Int) := by show ((g : Int) + 10 / 2) / 10 = _; omega
  refine ⟨(g + 5) / 10, ?_, ?_, ?_⟩
  · rw [← e]; exact halfUp_nearest _ _ (by decide)
  · rw [(wineCredit_eval g).1, e, (wineCredit_pile _).1]; exact halfUp_nearest _ _ (by decide)
  · rw [(wineCredit_eval g).2, e, (wineCredit_pile _).2]; exact halfUp_nearest _ _ (by decide)

/-- **Wine credit thresholds: $30,000, $120,000, and a maximum of $451,700 a year.**
Law: IRC 5041(c)(1); the totals follow from it.
Says: the credit is $30,000 at 30,000 gallons, $120,000 at 130,000, $451,700 at 750,000 and stays there; for hard cider $1,860, $7,460 and $27,920. It never falls as quantity grows.
Why: these are the largest amounts a winery can claim, so they catch a credit that keeps growing. -/
theorem wineCredit_edges :
    wineCredit.run [3000000, 0] = 3000000 ∧ wineCredit.run [13000000, 0] = 12000000 ∧ wineCredit.run [3000000, 1] = 186000 ∧ wineCredit.run [13000000, 1] = 746000 ∧
    (∀ g : Int, 75000000 ≤ g → wineCredit.run [g, 0] = 45170000 ∧ wineCredit.run [g, 1] = 2792000) ∧
    (∀ g j : Int, 0 ≤ g → g ≤ j → 0 ≤ wineCredit.run [g, 0] ∧ wineCredit.run [g, 0] ≤ wineCredit.run [j, 0] ∧ 0 ≤ wineCredit.run [g, 1] ∧ wineCredit.run [g, 1] ≤ wineCredit.run [j, 1]) := by
  have e : ∀ n d, halfUp.run [n, d] = (n + d / 2) / d := fun _ _ => rfl
  refine ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, fun g h => ?_, fun g j h0 h => ?_⟩
  · simp only [(wineCredit_eval g).1, (wineCredit_eval g).2, e, creditSum]; omega
  · simp only [(wineCredit_eval g).1, (wineCredit_eval g).2, (wineCredit_eval j).1, (wineCredit_eval j).2, e, creditSum]; omega

/-- Tax minus credit, each rounded, for `t` tenths of a gallon at rate `r` and credit rates `a`, `b`, `c`. -/
def netWine (t r a b c : Int) : Int := halfUp.run [t * r, 100000] - halfUp.run [creditSum t a b c, 100000]
theorem round_bounds (n : Int) : 2 * n - 100000 < 200000 * halfUp.run [n, 100000] ∧ 200000 * halfUp.run [n, 100000] ≤ 2 * n + 100000 := by
  show _ < 200000 * ((n + 100000 / 2) / 100000) ∧ 200000 * ((n + 100000 / 2) / 100000) ≤ _; omega
/-- The credit grows by at most `a`, hence at most the rate, per unit. -/
theorem creditSum_step (t u r a b c : Int) (ht : 0 ≤ t) (hu : t ≤ u) (h1 : a ≤ r) (h2 : b ≤ a) (h3 : c ≤ b) (h4 : 0 ≤ c) :
    creditSum u a b c - creditSum t a b c ≤ u * r - t * r := by
  unfold creditSum
  generalize hx : min u 300000 - min t 300000 = x
  generalize hy : min (max 0 (u - 300000)) 1000000 - min (max 0 (t - 300000)) 1000000 = y
  generalize hw : min (max 0 (u - 300000 - 1000000)) 6200000 - min (max 0 (t - 300000 - 1000000)) 6200000 = w
  have x0 : 0 ≤ x := by omega
  have y0 : 0 ≤ y := by omega
  have w0 : 0 ≤ w := by omega
  have s : x + y + w ≤ u - t := by omega
  have e : (min u 300000 * a + min (max 0 (u - 300000)) 1000000 * b + min (max 0 (u - 300000 - 1000000)) 6200000 * c) -
      (min t 300000 * a + min (max 0 (t - 300000)) 1000000 * b + min (max 0 (t - 300000 - 1000000)) 6200000 * c) = x * a + y * b + w * c := by
    rw [← hx, ← hy, ← hw, Int.sub_mul, Int.sub_mul, Int.sub_mul]; omega
  rw [e, ← Int.sub_mul]
  have p1 := Int.mul_le_mul_of_nonneg_left h1 x0
  have p2 := Int.mul_le_mul_of_nonneg_left (show b ≤ r by omega) y0
  have p3 := Int.mul_le_mul_of_nonneg_left (show c ≤ r by omega) w0
  have p4 := Int.mul_le_mul_of_nonneg_right s (show 0 ≤ r by omega)
  rw [Int.add_mul, Int.add_mul] at p4; omega
theorem netWine_bounds (t u r a b c : Int) (ht : 0 ≤ t) (hu : t ≤ u) (h1 : a ≤ r) (h2 : b ≤ a) (h3 : c ≤ b) (h4 : 0 ≤ c) :
    0 ≤ netWine t r a b c ∧ netWine t r a b c ≤ netWine u r a b c + 1 ∧
    t * r - creditSum t a b c - 100000 ≤ 100000 * netWine t r a b c ∧ 100000 * netWine t r a b c ≤ t * r - creditSum t a b c + 100000 := by
  have k0 := creditSum_step 0 t r a b c (by omega) ht h1 h2 h3 h4
  have z : creditSum 0 a b c = 0 := by
    unfold creditSum
    rw [show min (0 : Int) 300000 = 0 by decide, show min (max 0 ((0 : Int) - 300000)) 1000000 = 0 by decide, show min (max 0 ((0 : Int) - 300000 - 1000000)) 6200000 = 0 by decide]
    omega
  have k := creditSum_step t u r a b c ht hu h1 h2 h3 h4
  have b1 := round_bounds (t * r); have b2 := round_bounds (creditSum t a b c)
  have b3 := round_bounds (u * r); have b4 := round_bounds (creditSum u a b c)
  unfold netWine
  rw [z, Int.zero_mul] at k0
  have o : halfUp.run [creditSum t a b c, 100000] ≤ halfUp.run [t * r, 100000] := by
    show (creditSum t a b c + 100000 / 2) / 100000 ≤ (t * r + 100000 / 2) / 100000; omega
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- **Wine after credit is never negative, never falls with quantity by more than a cent, and rounding twice costs at most a cent.**
Law: IRC 5041(c)(2)(B): the credit works "as if the credit allowable by this subsection constituted a reduction in the rate of such tax".
Says: for every class, the credit is at most the tax; the net amount is within one cent of the exact net (tax minus credit before rounding); a larger quantity costs at least as much, less one cent.
Why: the tax and the credit are separate entries on the return, each rounded. This shows that the two roundings cannot turn a small tax into a refund and cannot drift. -/
theorem wineAfter_bounds (g j : Int) (n : Nat) (h : n < wineItems.length) (h0 : 0 ≤ g) (hj : g ≤ j) :
    0 ≤ wineAfter.run [g, n] ∧ wineAfter.run [g, n] ≤ wineAfter.run [j, n] + 1 ∧
    ∃ a b c : Int, (n < 5 → (a, b, c) = (1000000, 900000, 535000)) ∧ (n = 5 → (a, b, c) = (62000, 56000, 33000)) ∧
      let exact := halfUp.run [g, 10] * (wineItems[n]).value - creditSum (halfUp.run [g, 10]) a b c
      exact - 100000 ≤ 100000 * wineAfter.run [g, n] ∧ 100000 * wineAfter.run [g, n] ≤ exact + 100000 := by
  have st : ∀ k, k < 5 → (hk : k < wineItems.length) → ∀ x : Int, wineAfter.run [x, k] = netWine (halfUp.run [x, 10]) (wineItems[k]).value 1000000 900000 535000 := by
    intro k k5 hk x
    have a : wineAfter.run [x, k] = wine.run [x, k] - wineCredit.run [x, if (k : Int) = 5 then 1 else 0] := rfl
    rw [a, ite_eq_right (by omega), wine_eval x k hk, (wineCredit_eval x).1]; rfl
  have ci : ∀ x : Int, wineAfter.run [x, (5 : Nat)] = netWine (halfUp.run [x, 10]) 226000 62000 56000 33000 := by
    intro x
    have a : wineAfter.run [x, (5 : Nat)] = wine.run [x, (5 : Nat)] - wineCredit.run [x, 1] := rfl
    rw [a, wine_eval x 5 (by decide), (wineCredit_eval x).2]; rfl
  have z : 0 ≤ halfUp.run [g, 10] := by show 0 ≤ (g + 10 / 2) / 10; omega
  have m : halfUp.run [g, 10] ≤ halfUp.run [j, 10] := by show (g + 10 / 2) / 10 ≤ (j + 10 / 2) / 10; omega
  by_cases k5 : n < 5
  · have r : 1000000 ≤ (wineItems[n]).value :=
      (by decide : ∀ k : Fin 5, 1000000 ≤ (wineItems[k.val]'(Nat.lt_trans k.isLt (by decide))).value) ⟨n, k5⟩
    rw [st n k5 h, st n k5 h]
    have b := netWine_bounds _ _ (wineItems[n]).value 1000000 900000 535000 z m r (by omega) (by omega) (by omega)
    exact ⟨b.1, b.2.1, 1000000, 900000, 535000, fun _ => rfl, fun h => absurd h (by omega), b.2.2⟩
  · have n5 : n = 5 := by have : wineItems.length = 6 := rfl; omega
    subst n5
    rw [ci, ci]
    have b := netWine_bounds _ _ 226000 62000 56000 33000 z m (by omega) (by omega) (by omega) (by omega)
    exact ⟨b.1, b.2.1, 62000, 56000, 33000, fun h => absurd h (by omega), fun _ => rfl, b.2.2⟩

/-- **What a small winery really pays: 7 cents a gallon on ordinary table wine.**
Law: IRC 5041(b)(1), (6) and (c)(1).
Says: 30,000 gallons of still wine up to 16% cost $2,100.00 after the credit (7 cents a gallon), 30,000 gallons of hard cider $4,920.00 (16.4 cents); without the credit they cost $32,100 and $6,780.
Why: a sense check of size. The credit is 93% of the tax on table wine, so forgetting it is by far the largest possible error here. -/
theorem wineAfter_small : wineAfter.run [3000000, 0] = 210000 ∧ wineAfter.run [3000000, 5] = 492000 ∧ wine.run [3000000, 0] = 3210000 ∧ wine.run [3000000, 5] = 678000 := by decide +kernel

/-! ## Beer -/

def beerQuote : String := "In the case of a brewer who produces not more than 2,000,000 barrels of beer during the calendar year, the per barrel rate of the tax imposed by this section shall be $3.50 on the first 60,000 barrels of beer"
def beerSmallRate : Param := ⟨"beerSmallBrewerRate", 3500000, "ucents", "$3.50", "IRC 5051(a)(2)(A)", irc "5051", beerQuote⟩
def beerSmall : Param := ⟨"beerSmallBrewerBarrels", 60000, "count", "60,000", "IRC 5051(a)(2)(A)", irc "5051", beerQuote⟩
def beerFirstRate : Param := ⟨"beerFirstRate", 16000000, "ucents", "$16", "IRC 5051(a)(1)(A)(i)", irc "5051", "$16 on the first 6,000,000 barrels of beer"⟩
def beerFirst : Param := ⟨"beerFirstBarrels", 6000000, "count", "6,000,000", "IRC 5051(a)(1)(A)(i)", irc "5051", "$16 on the first 6,000,000 barrels of beer"⟩
def beerFull : Param := ⟨"beerRate", 18000000, "ucents", "$18", "IRC 5051(a)(1)(A)(ii)", irc "5051", "$18 on any barrels of beer to which clause (i) does not apply."⟩

def beer : Rule :=
  { fn := "BeerTax", title := "Beer tax", jur := "federal", cat := "excise"
    records := ["fed-beer"], cite := "IRC 5051(a)(1), (2), (6); 27 CFR 25.156, 25.157, 25.163"
    doc := "the tax on beer removed for sale in a calendar year, per barrel of 31 gallons. A brewer pays $16 on the first 6,000,000 barrels and $18 above; one who produces 2,000,000 barrels or less pays only $3.50 on the first 60,000. An importer pays $18 at entry and claims the difference back. Each day's removals are rounded to hundredths of a barrel."
    inputs := [hundredths "barrels" "Barrels of 31 gallons removed in the calendar year", choice "brewer" "Who pays" ["Domestic brewer producing 2000000 barrels or less", "Larger domestic brewer", "Importer at entry"]]
    body := .letE "scaled" (.ifEq (v 1) 0
      (.min (v 0) (100 * beerSmall.e) * beerSmallRate + .min (.max 0 (v 0 - 100 * beerSmall.e)) (100 * (beerFirst.e - beerSmall.e)) * beerFirstRate + .max 0 (v 0 - 100 * beerFirst.e) * beerFull)
      (.ifEq (v 1) 1 (.min (v 0) (100 * beerFirst.e) * beerFirstRate + .max 0 (v 0 - 100 * beerFirst.e) * beerFull) (v 0 * beerFull))) <| halfUp.app [v 2, ucentsPerCentHundredths] }

/-- Rate on hundredth-barrel number `k` of the year, in millionths of a dollar per barrel. -/
def beerSmallAt (k : Nat) : Int := if k < 100 * 60000 then 3500000 else if k < 100 * 6000000 then 16000000 else 18000000
def beerLargeAt (k : Nat) : Int := if k < 100 * 6000000 then 16000000 else 18000000

theorem beer_eval (q : Int) :
    beer.run [q, 0] = halfUp.run [min q 6000000 * 3500000 + min (max 0 (q - 6000000)) 594000000 * 16000000 + max 0 (q - 600000000) * 18000000, 1000000] ∧
    beer.run [q, 1] = halfUp.run [min q 600000000 * 16000000 + max 0 (q - 600000000) * 18000000, 1000000] ∧ beer.run [q, 2] = halfUp.run [q * 18000000, 1000000] := ⟨rfl, rfl, rfl⟩
theorem beer_pile (q : Nat) :
    min (q : Int) 6000000 * 3500000 + min (max 0 ((q : Int) - 6000000)) 594000000 * 16000000 + max 0 ((q : Int) - 600000000) * 18000000 = pile beerSmallAt q ∧
    min (q : Int) 600000000 * 16000000 + max 0 ((q : Int) - 600000000) * 18000000 = pile beerLargeAt q := by
  induction q with
  | zero => unfold pile; omega
  | succ n ih => unfold pile; rw [← ih.1, ← ih.2]; unfold beerSmallAt beerLargeAt; constructor <;> (repeat' split) <;> omega

/-- **Beer: every barrel bears the rate of its place in the year.**
Law: IRC 5051(a)(1)(A) and (2)(A); 27 CFR 25.163: "a fractional part of a cent will be disregarded unless it amounts to one-half cent or more".
Says: the tax is the nearest cent, halves up, to the sum over all hundredths of a barrel, each charged at $3.50, $16 or $18 a barrel according to its number and the size of the brewer; an importer pays $18 throughout.
Why: hundredths of a barrel are the unit in which 27 CFR 25.156(c) and 25.157 require the quantity, so no rounding of quantity is hidden here.
Limits: the first 60,000 barrels of a small brewer are read as part of the first 6,000,000. A brewer below 2,000,000 barrels cannot normally reach the point where this matters. -/
theorem beer_correct (q : Nat) : Nearest (beer.run [q, 0]) (pile beerSmallAt q) 1000000 ∧ Nearest (beer.run [q, 1]) (pile beerLargeAt q) 1000000 ∧
    Nearest (beer.run [q, 2]) (q * 18000000) 1000000 := by
  rw [(beer_eval q).1, (beer_eval q).2.1, (beer_eval q).2.2, (beer_pile q).1, (beer_pile q).2]
  exact ⟨halfUp_nearest _ _ (by decide), halfUp_nearest _ _ (by decide), halfUp_nearest _ _ (by decide)⟩

/-- **Beer thresholds: $210,000 at 60,000 barrels for a small brewer, $96,000,000 at 6,000,000 for a large one, and no jump at either.**
Law: IRC 5051(a).
Says: the tax at each limit, and the price of the next barrel: $16 after 60,000, $18 after 6,000,000. The tax is never negative and never falls as quantity grows; small ≤ large ≤ importer.
Why: checks that a new rate applies only to barrels beyond the limit. -/
theorem beer_edges :
    beer.run [6000000, 0] = 21000000 ∧ beer.run [6000100, 0] = 21000000 + 1600 ∧ beer.run [600000000, 1] = 9600000000 ∧ beer.run [600000100, 1] = 9600000000 + 1800 ∧
    ∀ q r : Int, 0 ≤ q → q ≤ r → 0 ≤ beer.run [q, 0] ∧ beer.run [q, 0] ≤ beer.run [r, 0] ∧ beer.run [q, 1] ≤ beer.run [r, 1] ∧ beer.run [q, 2] ≤ beer.run [r, 2] ∧
      beer.run [q, 0] ≤ beer.run [q, 1] ∧ beer.run [q, 1] ≤ beer.run [q, 2] := by
  have e : ∀ n d, halfUp.run [n, d] = (n + d / 2) / d := fun _ _ => rfl
  refine ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, fun q r h0 h => ?_⟩
  simp only [(beer_eval q).1, (beer_eval q).2.1, (beer_eval q).2.2, (beer_eval r).1, (beer_eval r).2.1, (beer_eval r).2.2, e]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> omega

/-- **Brewing the 2,000,001st barrel costs $750,000.**
Law: IRC 5051(a)(2)(A): the $3.50 rate is only for "a brewer who produces not more than 2,000,000 barrels of beer during the calendar year".
Says: for any quantity removed of 60,000 barrels or more, the tax of a brewer above the production limit is exactly $750,000.00 higher than that of a brewer at or below it.
Why: this is a true cliff in the law: the limit is on production for the whole year, and passing it takes the low rate away from barrels already taxed. A brewery near the limit needs to know the amount. -/
theorem beer_cliff (q : Int) (h : 6000000 ≤ q) : beer.run [q, 1] - beer.run [q, 0] = 75000000 := by
  have e : ∀ n d, halfUp.run [n, d] = (n + d / 2) / d := fun _ _ => rfl
  simp only [(beer_eval q).1, (beer_eval q).2.1, e]; omega

/-! ## Tobacco -/

def tob (go shown : String) (value : Int) (cite quote : String) (source : String := irc "5701") (unit : String := "ucents") : Param := ⟨go, value, unit, shown, cite, source, quote⟩
def stickFirst : Item := ⟨"Small cigars (up to 3 pounds per thousand)", tob "smallCigarRate" "$50.33" 50330000 "IRC 5701(a)(1)" "On cigars, weighing not more than 3 pounds per thousand, $50.33 per thousand", []⟩
def stickRest : List Item :=
  [⟨"Small cigarettes (up to 3 pounds per thousand)", tob "smallCigaretteRate" "$50.33" 50330000 "IRC 5701(b)(1)" "On cigarettes, weighing not more than 3 pounds per thousand, $50.33 per thousand", []⟩,
   ⟨"Large cigarettes (over 3 pounds per thousand)", tob "largeCigaretteRate" "$105.69" 105690000 "IRC 5701(b)(2)" "On cigarettes, weighing more than 3 pounds per thousand, $105.69 per thousand", []⟩]
def sticks : Rule :=
  { fn := "SmallCigarCigaretteTax", title := "Cigarette and small cigar tax", jur := "federal", cat := "excise"
    records := ["fed-tobacco"], cite := "IRC 5701(a)(1), (b)"
    doc := "the tax per thousand on cigarettes and small cigars. A large cigarette longer than 6 1/2 inches counts as one small cigarette for each started 2 3/4 inches of its length."
    inputs := [whole "sticks" "Number of cigars or cigarettes removed" 50000000000, choice "kind" "Kind" ((stickFirst :: stickRest).map (·.label))]
    body := .letE "unitRate" (pickE (v 1) 0 stickFirst stickRest) <| halfUp.app [v 0 * v 2, 1000 * ucentsPerCent.e] }

/-- **Cigarettes and small cigars: the rate per thousand, prorated to the single piece.**
Law: IRC 5701(a)(1), (b).
Says: the tax is the nearest cent to pieces × rate ÷ 1,000; exactly $50.33 for a thousand small cigarettes, $105.69 for a thousand large ones, and $10.07 for a carton of 200.
Why: a pack of 20 bears $1.0066. Rounding per pack and multiplying would overcharge a truckload of 500,000 packs by $1,700, so the rule takes the total count. -/
theorem sticks_correct (x : Int) (n : Nat) (h : n < (stickFirst :: stickRest).length) :
    Nearest (sticks.run [x, n]) (x * ((stickFirst :: stickRest)[n]).value) 10000000 ∧ sticks.run [1000, 1] = 5033 ∧ sticks.run [1000, 2] = 10569 ∧ sticks.run [200, 1] = 1007 ∧
    500000 * sticks.run [20, 1] - sticks.run [500000 * 20, 1] = 170000 := by
  refine ⟨?_, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  have e := eval_pick [x, (n : Int)] (v 1) stickRest 0 stickFirst
  show Nearest (halfUp.run [x * TaxKernel.eval [x, (n : Int)] (pickE (v 1) 0 stickFirst stickRest), 10000000]) _ _
  rw [e]; show Nearest (halfUp.run [x * pickV n 0 stickFirst stickRest, 10000000]) _ _
  rw [pick_line _ _ n h]; exact halfUp_nearest _ _ (by decide)

def cigarQuote : String := "a tax equal to 52.75 percent of the price for which sold but not more than 40.26 cents per cigar."
def cigarRate : Param := tob "largeCigarRate" "52.75 percent" 52750 "IRC 5701(a)(2)" cigarQuote (unit := "rate")
def cigarCap : Param := tob "largeCigarMaxTax" "40.26 cents" 402600 "IRC 5701(a)(2)" cigarQuote
def cigars : Rule :=
  { fn := "LargeCigarTax", title := "Large cigar tax", jur := "federal", cat := "excise"
    records := ["fed-tobacco"], cite := "IRC 5701(a)(2); 27 CFR 40.21, 40.22"
    doc := "the tax on cigars weighing more than 3 pounds per thousand: 52.75% of the manufacturer's or importer's sale price, at most 40.26 cents a cigar."
    inputs := [whole "cigars" "Number of cigars sold at this price" 1000000000, amt "pricePerThousand" "Sale price of 1,000 of these cigars" 100000000000]
    body := halfUp.app [v 0 * .min (v 1 * cigarRate) (cigarCap.e * (1000 * rateScale.e / ucentsPerCent.e)), 1000 * rateScale.e] }

/-- **Large cigars: 52.75% of the price, capped per cigar; the cap starts just above $763.222 per thousand.**
Law: IRC 5701(a)(2); 27 CFR 40.21: "the percentage tax rate applies when the sale price is $763.222 or less per thousand cigars, and the flat tax rate applies when the sale price is more than $763.222".
Says: the tax is the nearest cent to cigars × the smaller of 52.75% of one cigar's price and 40.26 cents; at a price of $763.22 per thousand the percentage is the smaller, from $763.23 on the cap; a thousand expensive cigars bear $402.60.
Why: the regulation prints the break-even price, the statute does not. Deriving it checks the rate, the cap and the units at once. -/
theorem cigars_correct (n p : Int) :
    Nearest (cigars.run [n, p]) (n * min (p * 52750) (402600 * 10000)) 100000000 ∧ (p * 52750 ≤ 402600 * 10000 ↔ p ≤ 76322) ∧ cigars.run [1000, 100000] = 40260 := by
  refine ⟨halfUp_nearest (n * min (p * 52750) (402600 * 10000)) 100000000 (by decide), by omega, by decide +kernel⟩

def paperQuote : String := "a tax of 3.15 cents for each 50 papers or fractional part thereof"
def tubeQuote : String := "a tax of 6.30 cents for each 50 tubes or fractional part thereof"
def paperRate : Param := tob "cigarettePaperRate" "3.15 cents" 31500 "IRC 5701(c)" paperQuote
def paperStep : Param := tob "cigarettePaperStep" "50 papers" 50 "IRC 5701(c)" paperQuote (unit := "count")
def tubeRate : Param := tob "cigaretteTubeRate" "6.30 cents" 63000 "IRC 5701(d)" tubeQuote
def tubeStep : Param := tob "cigaretteTubeStep" "50 tubes" 50 "IRC 5701(d)" tubeQuote (unit := "count")
def papers : Rule :=
  { fn := "CigarettePaperTubeTax", title := "Cigarette paper and tube tax", jur := "federal", cat := "excise"
    records := ["fed-tobacco"], cite := "IRC 5701(c), (d); 27 CFR 40.351, 40.352"
    doc := "the tax on cigarette papers (3.15 cents) or tubes (6.30 cents) for each 50 or part of 50. Pieces longer than 6 1/2 inches count once for each started 2 3/4 inches."
    inputs := [whole "pieces" "Number of papers or tubes" 100000000000, choice "kind" "Papers or tubes" ["Papers", "Tubes"]]
    body := .letE "scaled" (.ifEq (v 1) 0 (ceilDiv.app [v 0, paperStep] * paperRate) (ceilDiv.app [v 0, tubeStep] * tubeRate)) <| halfUp.app [v 2, ucentsPerCent] }

/-- **Papers and tubes: a started fifty counts in full.**
Law: IRC 5701(c), (d): "for each 50 papers or fractional part thereof"; 27 CFR 40.351: "Tax rate for less than 50 papers is the same. The tax is not prorated."
Says: the tax is the nearest cent to k × 3.15 cents (tubes 6.30), where k is the number of pieces divided by 50, rounded up; one paper costs as much as fifty.
Why: the other tobacco taxes are prorated, this one is not. -/
theorem papers_correct (x : Int) :
    ∃ k, Ceil k x 50 ∧ Nearest (papers.run [x, 0]) (k * 31500) 10000 ∧ Nearest (papers.run [x, 1]) (k * 63000) 10000 ∧ papers.run [1, 0] = papers.run [50, 0] :=
  ⟨ceilDiv.run [x, 50], ceilDiv_ceil x 50 (by decide), halfUp_nearest (ceilDiv.run [x, 50] * 31500) 10000 (by decide), halfUp_nearest (ceilDiv.run [x, 50] * 63000) 10000 (by decide), by decide +kernel⟩

def tobaccoWeight : Rated :=
  { fn := "TobaccoByWeightTax", title := "Snuff, chewing, pipe and roll-your-own tobacco tax", jur := "federal", cat := "excise"
    records := ["fed-tobacco"], cite := "IRC 5701(e), (f), (g); 27 CFR 40.25, 40.25a"
    doc := "the tax on tobacco sold by weight, part pounds in proportion."
    input := hundredths "pounds" "Pounds removed"
    kind := ("kind", "Kind of tobacco")
    first := ⟨"Snuff", tob "snuffRate" "$1.51" 1510000 "IRC 5701(e)(1)" "On snuff, $1.51 per pound", []⟩
    rest := [⟨"Chewing tobacco", tob "chewingTobaccoRate" "50.33 cents" 503300 "IRC 5701(e)(2)" "On chewing tobacco, 50.33 cents per pound", []⟩,
      ⟨"Pipe tobacco", tob "pipeTobaccoRate" "$ 2.8311" 2831100 "27 CFR 40.25a(a); IRC 5701(f)" "Pipe tobacco | $ 1.0969 | $ 2.8311" "federal/cfr/t27/part40.txt", []⟩,
      ⟨"Roll-your-own tobacco", tob "rollYourOwnRate" "$24.78" 24780000 "IRC 5701(g)" "there shall be imposed a tax of $24.78 per pound", []⟩]
    per := ucentsPerCentHundredths }

def tobaccoYearFull : Param := ⟨"tobaccoOccupationalRate", 100000, "cents", "$1,000", "IRC 5731(a)", irc "5731", "shall pay a tax of $1,000 per year in respect of each premises at which such business is carried on."⟩
def tobaccoYearSmall : Param := ⟨"tobaccoOccupationalSmallTax", 50000, "cents", "$500", "IRC 5731(b)(1)", irc "5731", "Subsection (a) shall be applied by substituting “$500” for “$1,000”"⟩
def tobaccoYear : Rule :=
  { fn := "TobaccoOccupationalTax", title := "Tobacco occupational tax", jur := "federal", cat := "excise"
    records := ["fed-tobacco-occupational"], cite := "IRC 5731, 4901(b); 27 CFR 40.31, 40.32"
    doc := "the yearly tax (July to June) on each premises of a tobacco manufacturer or export warehouse: $1,000, or $500 if last year's gross receipts were under $500,000. In the first year only the months from the start of business through June count."
    inputs := [whole "premises" "Number of premises" 1000000, ⟨"months", "count", 1, 12, "Months from the month of starting through June: 12 for July or a renewal, 1 for June"⟩,
      choice "size" "Gross receipts in the last tax year" ["$500000 or more", "Under $500000"]]
    body := .letE "yearly" (.ifEq (v 2) 0 tobaccoYearFull tobaccoYearSmall) <| halfUp.app [v 0 * v 3 * v 1, 12] }

/-- **Tobacco occupational tax: per premises, prorated by the month in the first year.**
Law: IRC 5731(a); IRC 4901(b): "it shall be reckoned proportionately, from the first day of the month in which the liability to a special tax commenced"; 27 CFR 40.31(a).
Says: the tax is the nearest cent to premises × annual amount × months ÷ 12; a full year is exactly $1,000 (or $500) per premises.
Why: the firearms occupational tax in the same family of special taxes is not prorated (27 CFR 479.31), so the difference has to be explicit.
Limits: no official table shows how a fraction of a cent is treated here. The rule uses the general rule of IRC 6313. Form 11-C, for wagers, drops the fraction instead. -/
theorem tobaccoYear_correct (n m : Int) :
    Nearest (tobaccoYear.run [n, m, 0]) (n * 100000 * m) 12 ∧ Nearest (tobaccoYear.run [n, m, 1]) (n * 50000 * m) 12 ∧
    tobaccoYear.run [n, 12, 0] = 100000 * n ∧ tobaccoYear.run [n, 12, 1] = 50000 * n := by
  have e : ∀ m, tobaccoYear.run [n, m, 0] = (n * 100000 * m + 12 / 2) / 12 ∧ tobaccoYear.run [n, m, 1] = (n * 50000 * m + 12 / 2) / 12 := fun _ => ⟨rfl, rfl⟩
  refine ⟨halfUp_nearest _ 12 (by decide), halfUp_nearest _ 12 (by decide), ?_, ?_⟩
  · rw [(e 12).1]; omega
  · rw [(e 12).2]; omega

/-! ## Lists for the library -/

def alcoholTobaccoRules : List Rule := [spirits, wine, wineCredit, wineAfter, beer, sticks, cigars, papers, tobaccoWeight.rule, tobaccoYear]
def alcoholTobaccoParams : List Param :=
  [spiritsFull, spiritsLowRate, spiritsLow, spiritsNextRate, spiritsNext] ++ wineItems.map (·.first) ++ [creditFirst, creditSecond, creditThird, ciderFirst, ciderSecond, ciderThird, creditA, creditB, creditC,
   beerSmallRate, beerSmall, beerFirstRate, beerFirst, beerFull] ++ (stickFirst :: stickRest).map (·.first) ++ [cigarRate, cigarCap, paperRate, paperStep, tubeRate, tubeStep] ++ tobaccoWeight.params ++
  [tobaccoYearFull, tobaccoYearSmall]

example : alcoholTobaccoRules.all (·.safe) = true := by decide +kernel
end TaxKernel.Federal
