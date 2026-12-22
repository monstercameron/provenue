import TaxKernel.Federal.Excise
/-!
# Federal alcohol and tobacco taxes, 2026

Law: IRC 5001 (distilled spirits), 5041 (wine and hard cider), 5051 (beer), 5701 (tobacco products), 5731 and 4901(b) (tobacco occupational tax); regulations 27 CFR parts 19, 24, 25 and 40.

Spirits, beer and the wine credit have rates that depend on how much was already removed in the calendar year. The rules take the whole year's quantity. The tax for one return period is the
rule at the year-to-date quantity after the period minus the rule at the quantity before it, so that the returns of a year add up to the year's tax exactly.
The limits belong to a controlled group as a whole and must be divided among its members. For spirits the member's share is an input. The wine credit has one progression for all wine of the
producer, cider included, so the gallons removed earlier in the year are an input.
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
    doc := "the tax on spirits removed for sale in a calendar year, per proof gallon (gallons × proof ÷ 100). The business that distilled them, or processed them in another way than bottling, pays $2.70 on the first 100,000 proof gallons, $13.34 on the next 22,130,000 and $13.50 above. Businesses under common control share these two quantities. Spirits that the business only bottled bear the full rate, and so do imported spirits, for which the importer may claim the difference back."
    inputs := [hundredths "proofGallons" "Proof gallons removed in the calendar year",
      choice "origin" "What the business did with the spirits" ["Distilled them or processed them other than by bottling", "Only bottled them", "Imported them"],
      ⟨"shareFirst", "count", 0, spiritsLow.value, "Proof gallons at $2.70 that this business may use: 100,000 or its share in a group under common control"⟩,
      ⟨"shareNext", "count", 0, spiritsNext.value, "Proof gallons at $13.34 that this business may use: 22,130,000 or its share in a group under common control"⟩]
    body := .letE "scaled" (.ifEq (v 1) 0
      (.min (v 0) (100 * v 2) * spiritsLowRate + .min (.max 0 (v 0 - 100 * v 2)) (100 * v 3) * spiritsNextRate +
        .max 0 (v 0 - 100 * v 2 - 100 * v 3) * spiritsFull)
      (v 0 * spiritsFull)) <| halfUp.app [v 4, ucentsPerCentHundredths] }

/-- Rate on hundredth-gallon number `k` of the year, in millionths of a dollar per proof gallon, for a business that may use `a` proof gallons at $2.70 and `b` at $13.34. -/
def spiritsRateAt (a b k : Nat) : Int := if k < 100 * a then 2700000 else if k < 100 * (a + b) then 13340000 else 13500000

theorem spirits_eval (q a b : Int) : spirits.run [q, 0, a, b] =
      halfUp.run [min q (100 * a) * 2700000 + min (max 0 (q - 100 * a)) (100 * b) * 13340000 + max 0 (q - 100 * a - 100 * b) * 13500000, 1000000] ∧
    (∀ k, k ≠ 0 → spirits.run [q, k, a, b] = halfUp.run [q * 13500000, 1000000]) := by
  refine ⟨rfl, fun k hk => ?_⟩
  show halfUp.run [if k = 0 then _ else q * 13500000, 1000000] = _
  rw [ite_eq_right hk]
theorem spirits_pile (q a b : Nat) :
    min (q : Int) (100 * a) * 2700000 + min (max 0 ((q : Int) - 100 * a)) (100 * b) * 13340000 + max 0 ((q : Int) - 100 * a - 100 * b) * 13500000 = pile (spiritsRateAt a b) q := by
  induction q with
  | zero => unfold pile; omega
  | succ n ih => unfold pile; rw [← ih]; unfold spiritsRateAt; (repeat' split) <;> omega

/-- **Spirits: every proof gallon bears the rate of its place in the year, and bottling alone earns no reduced rate.**
Law: IRC 5001(c)(1): "$2.70 per proof gallon on the first 100,000 proof gallons", "$13.34 per proof gallon on the first 22,130,000 of" (the next words are garbled in the Code itself) "proof gallons of distilled spirits to which subparagraph (A) does not apply",
"which have been distilled or processed by such operation"; (c)(2) controlled groups; (c)(4) imports; (c)(5) spirits are not treated as processed "unless a process described in section 5002(a)(5)(A) (other than bottling) is performed".
Says: for a business that may use a proof gallons at $2.70 and b at $13.34, the tax is the nearest cent to the sum over all hundredths of a proof gallon, each charged $2.70, $13.34 or $13.50 a gallon according to its number. For spirits that were only
bottled or were imported it is the nearest cent to $13.50 × quantity, whatever the shares.
Why: the sum is a literal reading of "on the first"; the formula with minimums and maximums in the program is proved equal to it for every quantity and every division of the limits in a group.
Limits: how a group divides the limits, and an importer's refund, are outside the rule. -/
theorem spirits_correct (q a b : Nat) : Nearest (spirits.run [q, 0, a, b]) (pile (spiritsRateAt a b) q) 1000000 ∧
    (∀ k, k ≠ 0 → Nearest (spirits.run [q, k, a, b]) (q * 13500000) 1000000) := by
  rw [(spirits_eval q a b).1, spirits_pile]
  exact ⟨halfUp_nearest _ _ (by decide), fun k hk => by rw [(spirits_eval q a b).2 k hk]; exact halfUp_nearest _ _ (by decide)⟩

/-- **Spirits thresholds: no jump at 100,000 or 22,230,000 proof gallons, only a new rate for the next gallon.**
Law: IRC 5001(c)(1), (2), (5).
Says: with the whole limits, 100,000 proof gallons cost $270,000.00 and the next one $13.34; 22,230,000 cost $295,484,200.00 and the next one $13.50. 10,000 proof gallons cost $27,000 if distilled, $135,000 if only bottled, and $133,400 for a member of a
group that has used up the lowest rate elsewhere.
Why: a program that applies the new rate to the whole quantity would raise the bill by about a million dollars at the first threshold, and one that gives a mere bottler the low rate collects a fifth of the tax. -/
theorem spirits_edges :
    spirits.run [10000000, 0, 100000, 22130000] = 27000000 ∧ spirits.run [10000100, 0, 100000, 22130000] = 27000000 + 1334 ∧ spirits.run [2223000000, 0, 100000, 22130000] = 29548420000 ∧
    spirits.run [2223000100, 0, 100000, 22130000] = 29548420000 + 1350 ∧
    spirits.run [1000000, 0, 100000, 22130000] = 2700000 ∧ spirits.run [1000000, 1, 100000, 22130000] = 13500000 ∧ spirits.run [1000000, 0, 0, 22130000] = 13340000 := by
  decide +kernel

/-- **Spirits: more is never cheaper, and the reduced rates save at most $4,620,800 a year.**
Law: IRC 5001(c); the amount follows from it.
Says: for every permitted share of the limits, the tax is never negative and never falls as quantity grows; the reduced schedule never costs more than the full rate; the saving never exceeds $4,620,800.00 and is exactly that from 22,230,000 proof gallons on
for a business with the whole limits.
Why: the maximum saving is what is at stake when a controlled group divides the limits, or an importer is assigned part of them. -/
theorem spirits_bounds (q r a b : Int) (h0 : 0 ≤ q) (h : q ≤ r) (ha : 0 ≤ a ∧ a ≤ 100000) (hb : 0 ≤ b ∧ b ≤ 22130000) :
    0 ≤ spirits.run [q, 0, a, b] ∧ spirits.run [q, 0, a, b] ≤ spirits.run [r, 0, a, b] ∧ spirits.run [q, 1, a, b] ≤ spirits.run [r, 1, a, b] ∧ spirits.run [q, 0, a, b] ≤ spirits.run [q, 1, a, b] ∧
    spirits.run [q, 1, a, b] - spirits.run [q, 0, a, b] ≤ 462080000 ∧ (2223000000 ≤ q → spirits.run [q, 1, 100000, 22130000] - spirits.run [q, 0, 100000, 22130000] = 462080000) := by
  have e : ∀ n d, halfUp.run [n, d] = (n + d / 2) / d := fun _ _ => rfl
  simp only [(spirits_eval q a b).1, (spirits_eval q a b).2 1 (by decide), (spirits_eval r a b).1, (spirits_eval r a b).2 1 (by decide), (spirits_eval q 100000 22130000).1, (spirits_eval q 100000 22130000).2 1 (by decide), e]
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
    doc := "the tax on wine or hard cider removed for sale, before the producer's credit. The quantity is first rounded to a tenth of a gallon, five hundredths going up, as the law requires."
    inputs := [wineGallons "Wine gallons (231 cubic inches) of this class removed", choice "class" "Tax class" (wineItems.map (·.label))]
    body := .letE "unitRate" (pickE (v 1) 0 wineFirst wineRest) <| halfUp.app [halfUp.app [v 0, 10] * v 2, 10 * ucentsPerCent.e] }
def earlierWine : Input := hundredths "earlierGallons" "Wine gallons of all classes and cider already counted for the credit this year"
def wineCreditIf : List Condition :=
  [ircIf "The wine was produced in the United States by the business that claims the credit, or that business still owned it when another removed it" "5041" "5041(c)(1)(A), (5), (7)" "which are produced by the producer and removed during the calendar year for consumption or sale",
   ircIf "No other business under common control, or producing wine under the same license or franchise, uses part of the same yearly limits" "5041" "5041(c)(3), 5051(a)(5)" "Rules similar to rules of section 5051(a)(5) shall apply for purposes of this subsection."]
/-- The credit in millionths of a dollar for `t` tenths of a gallon counted from the start of the year, times ten, at the rates `a`, `b` and `c`. -/
def creditE (t a b c : Expr) : Expr :=
  .min t (10 * creditA.e) * a + .min (.max 0 (t - 10 * creditA.e)) (10 * creditB.e) * b + .min (.max 0 (t - 10 * creditA.e - 10 * creditB.e)) (10 * creditC.e) * c
def wineCredit : Rule :=
  { fn := "WineProducerCredit", title := "Wine producer's credit", jur := "federal", cat := "excise"
    records := ["fed-wine"], cite := "IRC 5041(c)(1), (3), (7)"
    doc := "the credit for wine a producer made and removed in the calendar year: $1.00 a gallon on the first 30,000 gallons, 90 cents on the next 100,000 and 53.5 cents on the next 620,000 (hard cider: 6.2, 5.6 and 3.3 cents). All wine and cider of the year counts in one order for these limits, so gallons of any kind that came earlier use them up. The credit for imported wine is a refund and is not computed here."
    conditions := wineCreditIf
    inputs := [wineGallons "Wine gallons of this kind produced and removed now", choice "kind" "Kind of wine" ["Wine other than hard cider", "Hard cider"], earlierWine]
    body := .letE "tenths" (halfUp.app [v 0, 10]) <| .letE "earlier" (halfUp.app [v 2, 10]) <|
      .letE "first" (.ifEq (v 1) 0 creditFirst ciderFirst) <| .letE "second" (.ifEq (v 1) 0 creditSecond ciderSecond) <| .letE "third" (.ifEq (v 1) 0 creditThird ciderThird) <|
      .letE "withThis" (creditE (v 4 + v 3) (v 5) (v 6) (v 7)) <| .letE "before" (creditE (v 4) (v 5) (v 6) (v 7)) <|
      halfUp.app [.max 0 (v 8 - v 9), 10 * ucentsPerCent.e] }
def wineAfter : Rule :=
  { fn := "WineTaxAfterCredit", title := "Wine tax after the producer's credit", jur := "federal", cat := "excise"
    records := ["fed-wine"], cite := "IRC 5041(b), (c), (d)"
    doc := "the tax on wine of one class for the producer, after the credit. A producer with several classes computes them one after the other in the order of removal, and enters for each the gallons of all classes that came before it in the year."
    conditions := wineCreditIf
    inputs := [wineGallons "Wine gallons of this class produced and removed now", choice "class" "Tax class" (wineItems.map (·.label)), earlierWine]
    body := .letE "kind" (.ifEq (v 1) 5 1 0) <| wine.app [v 0, v 1] - wineCredit.app [v 0, v 3, v 2] }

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
/-- The credit for `t` tenths of a gallon that follow `e` earlier ones. -/
def creditPart (e t a b c : Int) : Int := max 0 (creditSum (e + t) a b c - creditSum e a b c)
theorem wineCredit_eval (g e : Int) : wineCredit.run [g, 0, e] = halfUp.run [creditPart (halfUp.run [e, 10]) (halfUp.run [g, 10]) 1000000 900000 535000, 100000] ∧
    wineCredit.run [g, 1, e] = halfUp.run [creditPart (halfUp.run [e, 10]) (halfUp.run [g, 10]) 62000 56000 33000, 100000] := ⟨rfl, rfl⟩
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

/-- **Wine credit: every tenth of a gallon earns the credit of its place in the year, whatever kind of wine came before it.**
Law: IRC 5041(c)(1)(A): "on the first 30,000 wine gallons of wine", which are all "produced by the producer and removed during the calendar year"; (B) replaces only the three amounts for hard cider, not the quantities.
Says: let E be the tenths of a gallon already counted this year and T the tenths now, both rounded as the law requires. The credit is the nearest cent to the sum over the tenths number E to E + T - 1, each earning $1.00, 90 cents, 53.5 cents or nothing (cider:
6.2, 5.6, 3.3 cents or nothing) according to its number.
Why: the literal reading of "on the first", proved equal to the program's formula for every quantity. A producer of wine and cider has one set of limits, not two. -/
theorem wineCredit_correct (g y : Nat) :
    ∃ T E : Nat, Nearest T g 10 ∧ Nearest E y 10 ∧ Nearest (wineCredit.run [g, 0, y]) (pile wineCreditAt (E + T) - pile wineCreditAt E) 100000 ∧
      Nearest (wineCredit.run [g, 1, y]) (pile ciderCreditAt (E + T) - pile ciderCreditAt E) 100000 := by
  have e : ∀ x : Nat, halfUp.run [(x : Int), 10] = (((x + 5) / 10 : Nat) : Int) := by intro x; show ((x : Int) + 10 / 2) / 10 = _; omega
  have p : ∀ E T : Nat, creditPart E T 1000000 900000 535000 = pile wineCreditAt (E + T) - pile wineCreditAt E ∧ creditPart E T 62000 56000 33000 = pile ciderCreditAt (E + T) - pile ciderCreditAt E := by
    intro E T
    rw [← (wineCredit_pile (E + T)).1, ← (wineCredit_pile (E + T)).2, ← (wineCredit_pile E).1, ← (wineCredit_pile E).2, Int.natCast_add]
    unfold creditPart creditSum; omega
  refine ⟨(g + 5) / 10, (y + 5) / 10, ?_, ?_, ?_, ?_⟩
  · rw [← e]; exact halfUp_nearest _ _ (by decide)
  · rw [← e]; exact halfUp_nearest _ _ (by decide)
  · rw [(wineCredit_eval g y).1, e, e, (p _ _).1]; exact halfUp_nearest _ _ (by decide)
  · rw [(wineCredit_eval g y).2, e, e, (p _ _).2]; exact halfUp_nearest _ _ (by decide)

/-- The credit written with the ends of the three bands counted from the start of the year. -/
theorem creditSum_caps (t : Int) (h : 0 ≤ t) :
    creditSum t 1000000 900000 535000 = min t 300000 * 100000 + min t 1300000 * 365000 + min t 7500000 * 535000 ∧
    creditSum t 62000 56000 33000 = min t 300000 * 6000 + min t 1300000 * 23000 + min t 7500000 * 33000 := by unfold creditSum; omega
theorem cap_less (k y z t : Int) (ht : 0 ≤ t) (h : y ≤ z) : min (z + t) k - min z k ≤ min (y + t) k - min y k := by omega
theorem cap_mono (k y t u : Int) (h : t ≤ u) : min (y + t) k ≤ min (y + u) k := by omega
/-- The credit never falls with the gallons now, and never grows with the gallons before. -/
theorem creditPart_order (y z t u : Int) (hy : 0 ≤ y) (hz : y ≤ z) (ht : 0 ≤ t) (hu : t ≤ u) :
    creditPart y t 1000000 900000 535000 ≤ creditPart y u 1000000 900000 535000 ∧ creditPart y t 62000 56000 33000 ≤ creditPart y u 62000 56000 33000 ∧
    creditPart z t 1000000 900000 535000 ≤ creditPart y t 1000000 900000 535000 ∧ creditPart z t 62000 56000 33000 ≤ creditPart y t 62000 56000 33000 := by
  have a := creditSum_caps y hy; have b := creditSum_caps z (by omega); have c := creditSum_caps (y + t) (by omega)
  have d := creditSum_caps (y + u) (by omega); have e := creditSum_caps (z + t) (by omega)
  have m1 := cap_mono 300000 y t u hu; have m2 := cap_mono 1300000 y t u hu; have m3 := cap_mono 7500000 y t u hu
  have l1 := cap_less 300000 y z t ht hz; have l2 := cap_less 1300000 y z t ht hz; have l3 := cap_less 7500000 y z t ht hz
  unfold creditPart
  rw [a.1, a.2, b.1, b.2, c.1, c.2, d.1, d.2, e.1, e.2]
  clear a b c d e
  generalize min (y + t) 300000 = p1 at *; generalize min (y + t) 1300000 = p2 at *; generalize min (y + t) 7500000 = p3 at *
  generalize min (y + u) 300000 = q1 at *; generalize min (y + u) 1300000 = q2 at *; generalize min (y + u) 7500000 = q3 at *
  generalize min (z + t) 300000 = r1 at *; generalize min (z + t) 1300000 = r2 at *; generalize min (z + t) 7500000 = r3 at *
  generalize min y 300000 = s1 at *; generalize min y 1300000 = s2 at *; generalize min y 7500000 = s3 at *
  generalize min z 300000 = t1 at *; generalize min z 1300000 = t2 at *; generalize min z 7500000 = t3 at *
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- **Wine credit thresholds: $30,000, $120,000, and a maximum of $451,700 a year.**
Law: IRC 5041(c)(1); the totals follow from it.
Says: at the start of the year the credit is $30,000 at 30,000 gallons, $120,000 at 130,000, $451,700 at 750,000 and stays there; for hard cider $1,860, $7,460 and $27,920. It never falls as quantity grows, never grows with the gallons that came before, and
is zero once 750,000 gallons came before.
Why: these are the largest amounts a winery can claim, so they catch a credit that keeps growing, or one that starts again for each class of wine. -/
theorem wineCredit_edges :
    wineCredit.run [3000000, 0, 0] = 3000000 ∧ wineCredit.run [13000000, 0, 0] = 12000000 ∧ wineCredit.run [3000000, 1, 0] = 186000 ∧ wineCredit.run [13000000, 1, 0] = 746000 ∧
    (∀ g : Int, 75000000 ≤ g → wineCredit.run [g, 0, 0] = 45170000 ∧ wineCredit.run [g, 1, 0] = 2792000) ∧
    (∀ g y : Int, 0 ≤ g → 75000000 ≤ y → wineCredit.run [g, 0, y] = 0 ∧ wineCredit.run [g, 1, y] = 0) ∧
    (∀ g j y : Int, 0 ≤ g → g ≤ j → 0 ≤ y → 0 ≤ wineCredit.run [g, 0, y] ∧ wineCredit.run [g, 0, y] ≤ wineCredit.run [j, 0, y] ∧ 0 ≤ wineCredit.run [g, 1, y] ∧ wineCredit.run [g, 1, y] ≤ wineCredit.run [j, 1, y]) ∧
    (∀ g y z : Int, 0 ≤ g → 0 ≤ y → y ≤ z → wineCredit.run [g, 0, z] ≤ wineCredit.run [g, 0, y] ∧ wineCredit.run [g, 1, z] ≤ wineCredit.run [g, 1, y]) := by
  have e : ∀ n d, halfUp.run [n, d] = (n + d / 2) / d := fun _ _ => rfl
  have t0 : ∀ g : Int, 0 ≤ g → 0 ≤ halfUp.run [g, 10] := fun g h => by rw [e]; omega
  have p0 : ∀ y t a b c, 0 ≤ halfUp.run [creditPart y t a b c, 100000] := fun y t a b c => by rw [e]; unfold creditPart; omega
  refine ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, fun g h => ?_, fun g y h h' => ?_, fun g j y h0 h h' => ?_, fun g y z h0 h h' => ?_⟩ <;>
    simp only [(wineCredit_eval _ _).1, (wineCredit_eval _ _).2]
  · simp only [e, creditPart, creditSum]; omega
  · simp only [e, creditPart, creditSum]; omega
  · have o := creditPart_order (halfUp.run [y, 10]) _ _ _ (t0 y h') (Int.le_refl _) (t0 g h0) (halfUp_mono (d := 10) (by decide) h)
    exact ⟨p0 _ _ _ _ _, halfUp_mono (by decide) o.1, p0 _ _ _ _ _, halfUp_mono (by decide) o.2.1⟩
  · have o := creditPart_order _ _ _ _ (t0 y h) (halfUp_mono (d := 10) (by decide) h') (t0 g h0) (Int.le_refl _)
    exact ⟨halfUp_mono (by decide) o.2.2.1, halfUp_mono (by decide) o.2.2.2⟩

/-- Tax minus credit, each rounded, for `t` tenths of a gallon after `e` earlier ones, at rate `r` and credit rates `a`, `b`, `c`. -/
def netWine (e t r a b c : Int) : Int := halfUp.run [t * r, 100000] - halfUp.run [creditPart e t a b c, 100000]
theorem round_bounds (n : Int) : 2 * n - 100000 < 200000 * halfUp.run [n, 100000] ∧ 200000 * halfUp.run [n, 100000] ≤ 2 * n + 100000 := by
  show _ < 200000 * ((n + 100000 / 2) / 100000) ∧ 200000 * ((n + 100000 / 2) / 100000) ≤ _; omega
/-- The credit never falls, and grows by at most `a`, hence at most the rate, per unit. -/
theorem creditSum_step (t u r a b c : Int) (ht : 0 ≤ t) (hu : t ≤ u) (h1 : a ≤ r) (h2 : b ≤ a) (h3 : c ≤ b) (h4 : 0 ≤ c) :
    0 ≤ creditSum u a b c - creditSum t a b c ∧ creditSum u a b c - creditSum t a b c ≤ u * r - t * r := by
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
  have q1 := Int.mul_nonneg x0 (show 0 ≤ a by omega)
  have q2 := Int.mul_nonneg y0 (show 0 ≤ b by omega)
  have q3 := Int.mul_nonneg w0 h4
  rw [Int.add_mul, Int.add_mul] at p4; omega
theorem netWine_bounds (e t u r a b c : Int) (he : 0 ≤ e) (ht : 0 ≤ t) (hu : t ≤ u) (h1 : a ≤ r) (h2 : b ≤ a) (h3 : c ≤ b) (h4 : 0 ≤ c) :
    0 ≤ netWine e t r a b c ∧ netWine e t r a b c ≤ netWine e u r a b c + 1 ∧
    t * r - creditPart e t a b c - 100000 ≤ 100000 * netWine e t r a b c ∧ 100000 * netWine e t r a b c ≤ t * r - creditPart e t a b c + 100000 := by
  have k0 := creditSum_step e (e + t) r a b c he (by omega) h1 h2 h3 h4
  have k := creditSum_step (e + t) (e + u) r a b c (by omega) (by omega) h1 h2 h3 h4
  rw [Int.add_mul] at k0; rw [Int.add_mul, Int.add_mul] at k
  have b1 := round_bounds (t * r); have b2 := round_bounds (creditPart e t a b c)
  have b3 := round_bounds (u * r); have b4 := round_bounds (creditPart e u a b c)
  have p1 : creditPart e t a b c = creditSum (e + t) a b c - creditSum e a b c := by unfold creditPart; omega
  have p2 : creditPart e u a b c = creditSum (e + u) a b c - creditSum e a b c := by unfold creditPart; omega
  have o : halfUp.run [creditPart e t a b c, 100000] ≤ halfUp.run [t * r, 100000] := by
    show (creditPart e t a b c + 100000 / 2) / 100000 ≤ (t * r + 100000 / 2) / 100000; omega
  unfold netWine
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- **Wine after credit is never negative, never falls with quantity by more than a cent, and rounding twice costs at most a cent.**
Law: IRC 5041(c)(2)(B): the credit works "as if the credit allowable by this subsection constituted a reduction in the rate of such tax".
Says: for every class, the credit is at most the tax; the net amount is within one cent of the exact net (tax minus credit before rounding); a larger quantity costs at least as much, less one cent.
Why: the tax and the credit are separate entries on the return, each rounded. This shows that the two roundings cannot turn a small tax into a refund and cannot drift. -/
theorem wineAfter_bounds (g j y : Int) (n : Nat) (h : n < wineItems.length) (h0 : 0 ≤ g) (hj : g ≤ j) (hy : 0 ≤ y) :
    0 ≤ wineAfter.run [g, n, y] ∧ wineAfter.run [g, n, y] ≤ wineAfter.run [j, n, y] + 1 ∧
    ∃ a b c : Int, (n < 5 → (a, b, c) = (1000000, 900000, 535000)) ∧ (n = 5 → (a, b, c) = (62000, 56000, 33000)) ∧
      let exact := halfUp.run [g, 10] * (wineItems[n]).value - creditPart (halfUp.run [y, 10]) (halfUp.run [g, 10]) a b c
      exact - 100000 ≤ 100000 * wineAfter.run [g, n, y] ∧ 100000 * wineAfter.run [g, n, y] ≤ exact + 100000 := by
  have st : ∀ k, k < 5 → (hk : k < wineItems.length) → ∀ x : Int, wineAfter.run [x, k, y] = netWine (halfUp.run [y, 10]) (halfUp.run [x, 10]) (wineItems[k]).value 1000000 900000 535000 := by
    intro k k5 hk x
    have a : wineAfter.run [x, k, y] = wine.run [x, k] - wineCredit.run [x, if (k : Int) = 5 then 1 else 0, y] := rfl
    rw [a, ite_eq_right (by omega), wine_eval x k hk, (wineCredit_eval x y).1]; rfl
  have ci : ∀ x : Int, wineAfter.run [x, (5 : Nat), y] = netWine (halfUp.run [y, 10]) (halfUp.run [x, 10]) 226000 62000 56000 33000 := by
    intro x
    have a : wineAfter.run [x, (5 : Nat), y] = wine.run [x, (5 : Nat)] - wineCredit.run [x, 1, y] := rfl
    rw [a, wine_eval x 5 (by decide), (wineCredit_eval x y).2]; rfl
  have z0 : 0 ≤ halfUp.run [y, 10] := by show 0 ≤ (y + 10 / 2) / 10; omega
  have z : 0 ≤ halfUp.run [g, 10] := by show 0 ≤ (g + 10 / 2) / 10; omega
  have m : halfUp.run [g, 10] ≤ halfUp.run [j, 10] := by show (g + 10 / 2) / 10 ≤ (j + 10 / 2) / 10; omega
  by_cases k5 : n < 5
  · have r : 1000000 ≤ (wineItems[n]).value :=
      (by decide : ∀ k : Fin 5, 1000000 ≤ (wineItems[k.val]'(Nat.lt_trans k.isLt (by decide))).value) ⟨n, k5⟩
    rw [st n k5 h, st n k5 h]
    have b := netWine_bounds _ _ _ (wineItems[n]).value 1000000 900000 535000 z0 z m r (by omega) (by omega) (by omega)
    exact ⟨b.1, b.2.1, 1000000, 900000, 535000, fun _ => rfl, fun h => absurd h (by omega), b.2.2⟩
  · have n5 : n = 5 := by have : wineItems.length = 6 := rfl; omega
    subst n5
    rw [ci, ci]
    have b := netWine_bounds _ _ _ 226000 62000 56000 33000 z0 z m (by omega) (by omega) (by omega) (by omega)
    exact ⟨b.1, b.2.1, 62000, 56000, 33000, fun h => absurd h (by omega), fun _ => rfl, b.2.2⟩

/-- **What a small winery really pays: 7 cents a gallon on ordinary table wine, but only once for all its wine.**
Law: IRC 5041(b)(1), (6) and (c)(1).
Says: 30,000 gallons of still wine up to 16% cost $2,100.00 after the credit (7 cents a gallon), 30,000 gallons of hard cider $4,920.00 (16.4 cents); without the credit they cost $32,100 and $6,780. A producer that removed the cider first pays $5,100 on the
still wine, because the cider has used up the first 30,000 gallons.
Why: a sense check of size. The credit is 93% of the tax on table wine, so forgetting it is by far the largest possible error here. The last case shows what is lost if each class is given its own limits: $3,000. -/
theorem wineAfter_small : wineAfter.run [3000000, 0, 0] = 210000 ∧ wineAfter.run [3000000, 5, 0] = 492000 ∧ wine.run [3000000, 0] = 3210000 ∧ wine.run [3000000, 5] = 678000 ∧
    wineAfter.run [3000000, 0, 3000000] = 510000 := by decide +kernel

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
/-- As in the fuel conversion factors, store the printed fractions at scale 100,000.
Dividing by 1,000 converts both exactly to hundredths of an inch. -/
def tobaccoLength := tob "tobaccoLengthLimit" "6½" 650000 "IRC 5701(b)(2), (c), (d)" "if more than 6½ inches in length, they shall be taxable" (unit := "rate")
def tobaccoPiece := tob "tobaccoLengthPiece" "2¾" 275000 "IRC 5701(b)(2), (c), (d)" "counting each 2¾ inches, or fraction thereof, of the length of each as one cigarette" (unit := "rate")
def lengthInput := hundredths "length" "Length of each item in inches" 10000
def lengthCount : Expr := v 0 * ceilDiv.app [v 2, .max 1 (tobaccoPiece.e / 1000)]
def sticks : Rule :=
  { fn := "SmallCigarCigaretteTax", title := "Cigarette and small cigar tax", jur := "federal", cat := "excise"
    records := ["fed-tobacco"], cite := "IRC 5701(a)(1), (b)"
    doc := "the tax per thousand on cigarettes and small cigars. Enter one length per batch."
    inputs := [whole "sticks" "Number of cigars or cigarettes removed" 50000000000, choice "kind" "Kind" ((stickFirst :: stickRest).map (·.label)), lengthInput]
    body := .letE "unitRate" (pickE (v 1) 0 stickFirst stickRest) <|
      .letE "regular" (halfUp.app [v 0 * v 3, 1000 * ucentsPerCent.e]) <|
      .ifLe (v 2) (tobaccoLength.e / 1000) (v 4)
        (.ifEq (v 1) 2 (halfUp.app [lengthCount * ((stickRest[0]).first.e / ucentsPerCent.e), 1000]) (v 4)) }

/-- **Cigarettes and small cigars: the rate per thousand, prorated to the single piece.**
Law: IRC 5701(a)(1), (b).
Says: for ordinary lengths the tax is the nearest cent to pieces × rate ÷ 1,000; exactly $50.33 for a thousand small cigarettes, $105.69 for a thousand large ones, and $10.07 for a carton of 200.
Why: a pack of 20 bears $1.0066. Rounding per pack and multiplying would overcharge a truckload of 500,000 packs by $1,700, so the rule takes the total count. -/
theorem sticks_correct (x : Int) (n : Nat) (h : n < (stickFirst :: stickRest).length) :
    Nearest (sticks.run [x, n, 0]) (x * ((stickFirst :: stickRest)[n]).value) 10000000 ∧ sticks.run [1000, 1, 0] = 5033 ∧ sticks.run [1000, 2, 0] = 10569 ∧ sticks.run [200, 1, 0] = 1007 ∧
    500000 * sticks.run [20, 1, 0] - sticks.run [500000 * 20, 1, 0] = 170000 := by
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
    doc := "the tax on large cigars at 52.75% of the manufacturer's or importer's sale price, at most 40.26 cents a cigar."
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
    doc := "the tax on cigarette papers (3.15 cents) or tubes (6.30 cents) for each 50 or part of 50. Enter one length per batch."
    inputs := [whole "pieces" "Number of papers or tubes" 100000000000, choice "kind" "Papers or tubes" ["Papers", "Tubes"], lengthInput]
    body := .letE "units" (.ifLe (v 2) (tobaccoLength.e / 1000) (v 0) lengthCount) <|
      .letE "scaled" (.ifEq (v 1) 0 (ceilDiv.app [v 3, paperStep] * paperRate) (ceilDiv.app [v 3, tubeStep] * tubeRate)) <|
      halfUp.app [v 4, ucentsPerCent] }

/-- **Papers and tubes: a started fifty counts in full.**
Law: IRC 5701(c), (d): "for each 50 papers or fractional part thereof"; 27 CFR 40.351: "Tax rate for less than 50 papers is the same. The tax is not prorated."
Says: the tax is the nearest cent to k × 3.15 cents (tubes 6.30), where k is the number of ordinary-length pieces divided by 50, rounded up; one paper costs as much as fifty.
Why: the other tobacco taxes are prorated, this one is not. -/
theorem papers_correct (x : Int) :
    ∃ k, Ceil k x 50 ∧ Nearest (papers.run [x, 0, 0]) (k * 31500) 10000 ∧ Nearest (papers.run [x, 1, 0]) (k * 63000) 10000 ∧ papers.run [1, 0, 0] = papers.run [50, 0, 0] :=
  ⟨ceilDiv.run [x, 50], ceilDiv_ceil x 50 (by decide), halfUp_nearest (ceilDiv.run [x, 50] * 31500) 10000 (by decide), halfUp_nearest (ceilDiv.run [x, 50] * 63000) 10000 (by decide), by decide +kernel⟩

/-- **Long cigarettes, papers and tubes count by started lengths.**
Law: IRC 5701(b)(2), (c), (d). Above 6½ inches count “each 2¾ inches, or fraction thereof” of the full length.
Says: long large cigarettes use the small rate on the expanded count. Expand papers and tubes before rounding to packs of fifty.
Why: crossing 6½ inches triples the count. Only large cigarettes change rate.
Limits: each entry contains pieces of one length measured in hundredths of an inch. The guarded divisor is 275. The long cigarette rate converts exactly to 5033 cents per thousand. -/
theorem length_tax (q k length : Int) :
    sticks.run [q,k,length] =
      (let regular := (q * (if k = 0 then 50330000 else if k = 1 then 50330000 else 105690000) + 5000000) / 10000000
       if length ≤ 650 then regular else if k = 2 then (q * ((length + 274) / 275) * 5033 + 500) / 1000 else regular) ∧
    papers.run [q,k,length] =
      (let pieces := if length ≤ 650 then q else q * ((length + 274) / 275)
       ((if k = 0 then (pieces + 49) / 50 * 31500 else (pieces + 49) / 50 * 63000) + 5000) / 10000) := ⟨rfl,rfl⟩

theorem length_examples :
    sticks.run [1000,2,650] = 10569 ∧ sticks.run [1000,2,651] = 15099 ∧
    papers.run [50,0,825] = 9 ∧ papers.run [50,0,826] = 13 := by decide +kernel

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
      choice "size" "Gross receipts in the last tax year (new qualifying businesses select the lower bracket)" ["$500000 or more", "Under $500000"]]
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
  [tobaccoLength, tobaccoPiece, spiritsFull, spiritsLowRate, spiritsLow, spiritsNextRate, spiritsNext] ++ wineItems.map (·.first) ++ [creditFirst, creditSecond, creditThird, ciderFirst, ciderSecond, ciderThird, creditA, creditB, creditC,
   beerSmallRate, beerSmall, beerFirstRate, beerFirst, beerFull] ++ (stickFirst :: stickRest).map (·.first) ++ [cigarRate, cigarCap, paperRate, paperStep, tubeRate, tubeStep] ++ tobaccoWeight.params ++
  [tobaccoYearFull, tobaccoYearSmall]

example : alcoholTobaccoRules.all (·.safe) = true := by decide +kernel
end TaxKernel.Federal
