import TaxKernel.Tables
import TaxKernel.Florida.Sales
/-!
# Florida taxes that only one industry pays

Law: ch. 206 part IV and s. 376.75 (pollutants), ch. 211 (oil, gas, sulfur, solid minerals), ss. 373.41492 and 373.4592 (Lake Belt mining, Everglades farm land), s. 601.15 (citrus),
ss. 624.509, 624.515, 175.101 and 185.08 (insurers), ss. 440.49 and 440.51 (workers' compensation funds), ch. 210 (cigarettes and tobacco), ss. 563.05, 564.06, 565.12 and 561.50 (beer, wine,
liquor), ss. 551.106 and 849.086 (slot machines and cardrooms), ss. 212.06, 212.0597, 212.0601 and 681.117 (asphalt, shared aircraft, vehicle dealers), s. 202.28 (communications dealers),
s. 376.303 (storage tanks) and s. 166.271, Florida Statutes (city parking surcharge).

What an agency or a court has to decide first is an input: the balance of a trust fund, which credit was approved, how a product is classified. The tobacco and alcohol taxes here are owed on top of
the federal ones in `Federal/Alcohol.lean`. Where the law does not say how to round, the exact amount is rounded once, to the nearest cent, halves up.
-/
namespace TaxKernel.Florida
open TaxKernel

def stat (chapter : String) : String := s!"florida/statutes/txt/ch{chapter}.txt"
def flPub (name : String) : String := s!"florida/pubs/{name}.txt"
def fsa (section_ : String) : String := s!"s. {section_}, Fla. Stat. (2026)"
/-- A quantity that may have a fraction, in hundredths of the unit. -/
def qty100 (name doc : String) (hi : Int := 100000000000) : Input := ⟨name, "qty", 0, hi, doc ++ ", in hundredths"⟩
def number (name doc : String) (hi : Int := 1000000000) (lo : Int := 0) : Input := ⟨name, "count", lo, hi, doc⟩
/-- A quantity in hundredths of a unit times a unit rate in millionths of a dollar, to the nearest cent. -/
def perPart (quantity rate : Expr) : Expr := halfUp.app [quantity * rate, ucentsPerCentHundredths]

/-- Total of a schedule counted one small unit at a time: unit number `k` (from 0) bears `rate k`. -/
def heap (rate : Nat → Int) : Nat → Int
  | 0 => 0
  | n + 1 => heap rate n + rate n
theorem halfUp_def (n d : Int) : halfUp.run [n, d] = (n + d / 2) / d := rfl
theorem near {r n d : Int} (e : r = halfUp.run [n, d]) (h : 0 < d := by decide) : Nearest r n d := e ▸ halfUp_nearest n d h

/-! ## Pollutants -/

def ratesPageCite : String := "s. 206.9935, Fla. Stat. (2026); rates in force per the Department of Revenue rates page"
def polCoastal : Param := ⟨"flPollutantCoastal", 20000, "ucents", "2 cents", ratesPageCite, flPub "page_tax_interest_rates", "Coastal Protection | 2 cents per barrel"⟩
def polInland : Param := ⟨"flPollutantInland80", 800000, "ucents", "80 cents", ratesPageCite, flPub "page_tax_interest_rates", "Inland Protection | 80 cents per barrel"⟩
def polSolvent : Param := ⟨"flPollutantWaterSolvent", 59000, "ucents", "5.9 cents", ratesPageCite, flPub "page_tax_interest_rates", "5.9 cents per gallon of solvents (including perchloroethylene)"⟩
def polMotorOil : Param := ⟨"flPollutantWaterMotorOil", 25000, "ucents", "2.5 cents", ratesPageCite, flPub "page_tax_interest_rates", "2.5 cents per gallon of motor oil and other lubricants"⟩
def polBarrel : Param := ⟨"flPollutantWaterBarrel", 50000, "ucents", "5 cents", ratesPageCite, flPub "page_tax_interest_rates", "5 cents per barrel of petroleum products, pesticides, and chlorine"⟩
def polAmmonia : Param := ⟨"flPollutantWaterAmmonia", 20000, "ucents", "2 cents", ratesPageCite, flPub "page_tax_interest_rates", "2 cents per barrel of ammonia"⟩
def polPerc : Param := ⟨"flPerchloroethyleneRate", 5000000, "ucents", "$5", fsa "376.75(1)", stat "376",
  "a tax of $5 per gallon is levied on the sale of perchloroethylene (tetrachloroethylene) in this state to a drycleaning facility located in this state"⟩

def pollutants : Rated :=
  { fn := "FloridaPollutantsTax", title := "Pollutants taxes", jur := "florida", cat := "excise"
    records := ["fl-pollutants-tax", "fl-perchloroethylene-tax"], cite := "ss. 206.9935, 206.9941 and 376.75, Fla. Stat. (2026); Form DR-904"
    doc := "the coastal protection, water quality and inland protection taxes for one product and one combination of taxes, rounded once on the combined rate. Use coastal only for qualifying first-storage exports and vessel bunkering exempt from both other taxes. Exclude direct producer exports of crude by pipeline, truck or rail without intermediate storage or stops."
    input := qty100 "quantity" "Gallons (solvents and lubricants) or barrels of 42 US gallons at 60°F (everything else) taxed for the first time"
    kind := ("product", "Kind of pollutant")
    first := ⟨"Gasoline or diesel or other petroleum product (barrels)", polCoastal, [polBarrel, polInland]⟩
    rest := [⟨"Pesticide or chlorine or inland-exempt petroleum such as grade 5 or 6 residual oil or asphalt oil (barrels)", polCoastal, [polBarrel]⟩, ⟨"Ammonia (barrels)", polCoastal, [polAmmonia]⟩,
      ⟨"Solvent (gallons)", polSolvent, []⟩, ⟨"Motor oil or other lubricant (gallons)", polMotorOil, []⟩, ⟨"Perchloroethylene for a dry-cleaning facility (gallons)", polSolvent, [polPerc]⟩,
      ⟨"Coastal only including taxable crude and qualifying exports or bunkering (barrels)", polCoastal, []⟩]
    per := ucentsPerCentHundredths }

def perchloroethylene : Rule :=
  { fn := "FloridaPerchloroethyleneTax", title := "Perchloroethylene tax for dry-cleaners", jur := "florida", cat := "excise"
    records := ["fl-perchloroethylene-tax"], cite := fsa "376.75"
    doc := "the $5 a gallon tax on perchloroethylene sold to, or imported by, a dry-cleaning facility in Florida. The water quality tax of 5.9 cents on solvents is due as well."
    inputs := [qty100 "gallons" "Gallons of perchloroethylene"]
    body := perPart (v 0) polPerc }

def waterLowQuote : String := "the tax shall be 2.36 cents per gallon of solvents, 1 cent per gallon of motor oil or other lubricants, and 2 cents per barrel of petroleum products, pesticides, ammonia, and chlorine."
def lowSolvent : Param := ⟨"flPollutantWaterSolventLow", 23600, "ucents", "2.36 cents", fsa "206.9935(2)(b)1.", stat "206", waterLowQuote⟩
def lowMotorOil : Param := ⟨"flPollutantWaterMotorOilLow", 10000, "ucents", "1 cent", fsa "206.9935(2)(b)1.", stat "206", waterLowQuote⟩
def lowBarrel : Param := ⟨"flPollutantWaterBarrelLow", 20000, "ucents", "2 cents", fsa "206.9935(2)(b)1.", stat "206", waterLowQuote⟩
def waterProducts : List String := ["Solvent (gallons)", "Motor oil or other lubricant (gallons)", "Petroleum product or pesticide or chlorine (barrels)", "Ammonia (barrels)"]
def highFirst : Item := ⟨"Solvent (gallons)", polSolvent, []⟩
def highRest : List Item := [⟨"Motor oil", polMotorOil, []⟩, ⟨"Barrels", polBarrel, []⟩, ⟨"Ammonia", polAmmonia, []⟩]
def lowFirst : Item := ⟨"Solvent (gallons)", lowSolvent, []⟩
def lowRest : List Item := [⟨"Motor oil", lowMotorOil, []⟩, ⟨"Barrels", lowBarrel, []⟩, ⟨"Ammonia", lowBarrel, []⟩]

def waterQuality : Rule :=
  { fn := "FloridaWaterQualityTax", title := "Water quality tax at each statutory level", jur := "florida", cat := "excise"
    records := ["fl-pollutants-tax"], cite := fsa "206.9935(2)"
    doc := "the water quality part of the pollutants tax. The Department of Environmental Protection announces which of the three levels applies, from the balance of the Water Quality Assurance Trust Fund; in 2026 it is the higher one."
    inputs := [qty100 "quantity" "Gallons or barrels of 42 US gallons at 60°F taxed for the first time", choice "product" "Kind of pollutant" waterProducts,
      choice "level" "Level in force" ["Higher rates (in force in 2026)", "Lower rates", "Tax discontinued"]]
    body := .letE "higher" (pickE (v 1) 0 highFirst highRest) <| .letE "lower" (pickE (v 1) 0 lowFirst lowRest) <|
      .letE "unitRate" (.ifEq (v 2) 0 (v 3) (.ifEq (v 2) 1 (v 4) 0)) <| perPart (v 0) (v 5) }

def inland30 : Param := ⟨"flPollutantInland30", 300000, "ucents", "30 cents", "s. 206.9935(3)(b)1.a., Fla. Stat. (2026); Florida Tax Handbook 2026", flPub "taxhandbook2026",
  "to 30 cents per barrel of taxable pollutant if the unobligated balance of the trust fund falls between $100 million and $150 million"⟩
def inland60 : Param := ⟨"flPollutantInland60", 600000, "ucents", "60 cents", "s. 206.9935(3)(b)1.b., Fla. Stat. (2026); Florida Tax Handbook 2026", flPub "taxhandbook2026",
  "to 60 cents if the unobligated balance of the trust fund is above $50 million, but below $100 million"⟩
def fund50 : Param := ⟨"flInlandFundLow", 5000000000, "cents", "$50 million", fsa "206.9935(3)(b)1.c.", stat "206", "Eighty cents if the unobligated balance of the fund is $50 million or less."⟩
def fund100 : Param := ⟨"flInlandFundMiddle", 10000000000, "cents", "$100 million", fsa "206.9935(3)(b)1.b.", stat "206",
  "Sixty cents if the unobligated balance of the fund is above $50 million, but below $100 million."⟩
def fund150 : Param := ⟨"flInlandFundHigh", 15000000000, "cents", "$150 million", fsa "206.9935(3)(b)3.", stat "206",
  "If the unobligated balance of the fund exceeds $150 million, the tax shall be discontinued until such time as the unobligated balance of the fund reaches $100 million."⟩

def inland : Rule :=
  { fn := "FloridaInlandProtectionTax", title := "Inland protection tax by fund balance", jur := "florida", cat := "excise"
    records := ["fl-pollutants-tax"], cite := fsa "206.9935(3)(b)"
    doc := "the inland protection part of the pollutants tax. The rate per barrel is 80, 60 or 30 cents or nothing, depending on the unobligated balance of the Inland Protection Trust Fund that the state last announced."
    inputs := [qty100 "barrels" "Barrels of 42 US gallons at 60°F taxed for the first time", amt "fundBalance" "Unobligated balance of the Inland Protection Trust Fund",
      choice "discontinued" "Was the tax discontinued because the fund had passed $150 million" ["No", "Yes"]]
    body := .letE "unitRate" (.ifLe (v 1) fund50 polInland (.ifLe fund100 (v 1) (.ifLe (v 1) fund100 inland30 (.ifLe (v 1) fund150 (.ifEq (v 2) 1 0 inland30) 0)) inland60)) <|
      perPart (v 0) (v 3) }

/-- Statutory inland rate in millionths of a dollar, read off s. 206.9935(3)(b). -/
def inlandRate (balance stopped : Int) : Int :=
  if balance > 15000000000 then 0 else if balance > 10000000000 ∧ stopped = 1 then 0 else if 10000000000 ≤ balance then 300000 else if balance > 5000000000 then 600000 else 800000

theorem inland_eval (q b s : Int) : inland.run [q, b, s] = halfUp.run [q * inlandRate b s, 1000000] := by
  show halfUp.run [q * (if b ≤ 5000000000 then 800000 else if 10000000000 ≤ b then (if b ≤ 10000000000 then 300000 else if b ≤ 15000000000 then (if s = 1 then 0 else 300000) else 0) else 600000), 1000000] = _
  congr 2; congr 1; unfold inlandRate
  (repeat' split) <;> omega

/-- **Pollutants: the parts add up to 87 cents a barrel of petroleum and $5.059 a gallon of dry-cleaning fluid.**
Law: s. 206.9935(1)(b), (2)(b)2., (3)(b)1.c.; s. 206.9941(1), (5): solvents, motor oil and lubricants "are exempt from the taxes imposed by s. 206.9935(1) and (3)"; s. 376.75(1); Form DR-904, Schedules A to E.
Says: the rates of the seven product lines are 87, 7 and 4 cents a barrel and 5.9 cents, 2.5 cents and $5.059 a gallon, plus a coastal-only category at 2 cents per barrel for qualifying exports and bunkering under s. 206.9941(2), (6), (7). The tax is the nearest cent to quantity times that rate.
Why: which of the four taxes a product bears is the hard part of the return. Adding the wrong ones is the error this rules out: solvents do not bear the barrel taxes, and dry-cleaning fluid is taxed twice.
Limits: the rates are those the Department of Revenue lists as in force; they move with the balances of three trust funds. Form DR-904 lines 33–34 add separate columns without specifying their precision. Rounding each first can change the result. -/
theorem pollutants_correct (q : Int) :
    pollutants.items.map Item.value = [870000, 70000, 40000, 59000, 25000, 5059000, 20000] ∧
    Nearest (pollutants.rule.run [q, 0]) (q * 870000) 1000000 ∧ Nearest (pollutants.rule.run [q, 1]) (q * 70000) 1000000 ∧ Nearest (pollutants.rule.run [q, 2]) (q * 40000) 1000000 ∧
    Nearest (pollutants.rule.run [q, 3]) (q * 59000) 1000000 ∧ Nearest (pollutants.rule.run [q, 4]) (q * 25000) 1000000 ∧ Nearest (pollutants.rule.run [q, 5]) (q * 5059000) 1000000 ∧
    pollutants.rule.run [q, 6] = (q * 2 + 50) / 100 := by
  refine ⟨by decide +kernel, near rfl, near rfl, near rfl, near rfl, near rfl, near rfl, ?_⟩
  show (q * 20000 + 1000000 / 2) / 1000000 = _
  omega

/-- **Dry-cleaning fluid: exactly five cents for each hundredth of a gallon, and the return's two columns agree with one calculation to a cent.**
Law: s. 376.75(1): "a tax of $5 per gallon"; Form DR-904: "Perchloroethylene sold to or imported into Florida by a dry-cleaning business is taxed at 5.9¢ per gallon for water quality tax as a solvent" and $5.00.
Says: the $5 tax is never rounded; adding it to the separately rounded 5.9 cent tax gives exactly the amount for both taxes together.
Why: the return keeps the two taxes in separate columns; this shows that nothing is lost between the columns and the total. -/
theorem perchloroethylene_correct (q : Int) :
    perchloroethylene.run [q] = 5 * q ∧ perchloroethylene.run [q] + waterQuality.run [q, 0, 0] = pollutants.rule.run [q, 5] := by
  have a : perchloroethylene.run [q] = (q * 5000000 + 1000000 / 2) / 1000000 := rfl
  have b : waterQuality.run [q, 0, 0] = (q * 59000 + 1000000 / 2) / 1000000 := rfl
  have c : pollutants.rule.run [q, 5] = (q * 5059000 + 1000000 / 2) / 1000000 := rfl
  rw [a, b, c]; omega

/-- **Water quality tax: three levels, and the higher one is exactly two and a half times the lower, except for ammonia.**
Law: s. 206.9935(2)(b): the rates of "subparagraph 1." and "subparagraph 2.", and "the levy of the tax shall be discontinued" above $12 million.
Says: at the higher level the rates are 5.9 and 2.5 cents a gallon, 5 and 2 cents a barrel; at the lower level 2.36, 1, 2 and 2 cents; when discontinued the tax is zero. For the first three products 2 × higher = 5 × lower;
ammonia pays the same at both levels.
Why: the constant ratio is a check on six numbers copied from the statute, and the exception for ammonia looks like a misprint until one sees it in both subparagraphs. -/
theorem waterQuality_levels (q : Int) :
    (highFirst :: highRest).map Item.value = [59000, 25000, 50000, 20000] ∧ (lowFirst :: lowRest).map Item.value = [23600, 10000, 20000, 20000] ∧
    Nearest (waterQuality.run [q, 0, 1]) (q * 23600) 1000000 ∧ Nearest (waterQuality.run [q, 1, 1]) (q * 10000) 1000000 ∧ Nearest (waterQuality.run [q, 2, 0]) (q * 50000) 1000000 ∧
    Nearest (waterQuality.run [q, 2, 1]) (q * 20000) 1000000 ∧ waterQuality.run [q, 3, 0] = waterQuality.run [q, 3, 1] ∧ (∀ p, waterQuality.run [q, p, 2] = 0) ∧
    (∀ i : Fin 3, 2 * ((highFirst :: highRest)[i.val]'(Nat.lt_trans i.isLt (by decide))).value = 5 * ((lowFirst :: lowRest)[i.val]'(Nat.lt_trans i.isLt (by decide))).value) := by
  refine ⟨by decide +kernel, by decide +kernel, near rfl, near rfl, near rfl, near rfl, rfl, fun p => ?_, by decide +kernel⟩
  show (q * 0 + 1000000 / 2) / 1000000 = 0
  omega

/-- **Inland protection tax: 80, 60, 30 cents or nothing, with the edges where the statute puts them.**
Law: s. 206.9935(3)(b)1.: "Thirty cents if the unobligated balance of the fund is between $100 million and $150 million", "Sixty cents if the unobligated balance of the fund is above $50 million, but below $100 million",
"Eighty cents if the unobligated balance of the fund is $50 million or less"; 3.: above $150 million "the tax shall be discontinued until such time as the unobligated balance of the fund reaches $100 million".
Says: the tax is the nearest cent to barrels times the statutory rate for the balance; at $50,000,000.00 it is still 80 cents and one cent above it 60; at exactly $100,000,000 it is 30 cents, even after a pause.
Why: after a pause the tax stays off between $100 and $150 million although the same balance on the way up is taxed at 30 cents, so the balance alone does not determine the tax. That is why the pause is an input.
Limits: subparagraph 2. (a new rate lasts at least 6 months) is not modelled; the state announces the level. -/
theorem inland_correct (q b s : Int) :
    Nearest (inland.run [q, b, s]) (q * inlandRate b s) 1000000 ∧
    inland.run [100, 5000000000, 0] = 80 ∧ inland.run [100, 5000000001, 0] = 60 ∧ inland.run [100, 9999999999, 0] = 60 ∧ inland.run [100, 10000000000, 1] = 30 ∧
    inland.run [100, 15000000000, 0] = 30 ∧ inland.run [100, 15000000000, 1] = 0 ∧ inland.run [100, 15000000001, 0] = 0 := by
  refine ⟨?_, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  rw [inland_eval]; exact near rfl

/-- **A richer fund never means a higher inland tax, and the three fund columns add up to the combined tax within a cent.**
Law: s. 206.9935(1), (2), (3); Form DR-904, line 33 (one total per column) and line 34 (their sum).
Says: for the same barrels the inland tax does not rise when the fund balance rises; with the fund at $50 million or less, coastal, water and inland tax on petroleum, each rounded, differ from the combined tax by at most one cent.
Why: the kernel rounds the sum once, the return rounds each column; this bounds the difference. -/
theorem inland_monotone_and_columns (q b c s : Int) (hq : 0 ≤ q) (hb : b ≤ c) :
    inland.run [q, c, s] ≤ inland.run [q, b, s] ∧
    (b ≤ 5000000000 → pollutants.rule.run [q, 0] - 1 ≤ halfUp.run [q * 20000, 1000000] + waterQuality.run [q, 2, 0] + inland.run [q, b, s] ∧
      halfUp.run [q * 20000, 1000000] + waterQuality.run [q, 2, 0] + inland.run [q, b, s] ≤ pollutants.rule.run [q, 0] + 1) := by
  constructor
  · rw [inland_eval, inland_eval]
    refine halfUp_mono (by decide) (Int.mul_le_mul_of_nonneg_left ?_ hq)
    unfold inlandRate; (repeat' split) <;> omega
  · intro h
    have r : inlandRate b s = 800000 := by unfold inlandRate; (repeat' split) <;> omega
    have w : waterQuality.run [q, 2, 0] = (q * 50000 + 1000000 / 2) / 1000000 := rfl
    have p : pollutants.rule.run [q, 0] = (q * 870000 + 1000000 / 2) / 1000000 := rfl
    rw [inland_eval, r, w, p]; simp only [halfUp_def]; omega

/-! ## Oil, gas and sulfur -/

def oilOrdinary : Param := ⟨"flOilOrdinaryRate", 8000, "rate", "8 percent", fsa "211.02(1)(c)", stat "211", "All other oil, 8 percent of gross value."⟩
def oilSmall : Param := ⟨"flOilSmallWellRate", 5000, "rate", "5 percent", fsa "211.02(1)(a)", stat "211", "Small well oil, 5 percent of gross value."⟩
def oilEscaped : Param := ⟨"flOilEscapedRate", 12500, "rate", "12.5 percent", fsa "211.04(1)", stat "211", "an additional amount equal to 12.5 percent of the gross value of such escaped oil"⟩
def oilValue : Rated :=
  { fn := "FloridaOilTax", title := "Oil production tax", jur := "florida", cat := "excise"
    records := ["fl-oil-severance-tax"], cite := "ss. 211.02(1)(a), (c) and 211.04, Fla. Stat. (2026); Form DR-145, Schedules I, II and IV"
    doc := "the monthly tax on oil taken from Florida wells, as a percentage of its gross value at the well."
    input := amt "grossValue" "Taxable barrels times the price per barrel at the well"
    kind := ("oil", "Kind of oil"), first := ⟨"Ordinary oil", oilOrdinary, []⟩
    rest := [⟨"Small well oil (under 100 barrels per producing day this month)", oilSmall, []⟩, ⟨"Recovered escaped oil with actual source undisclosed on the monthly report (additional tax)", oilEscaped, []⟩], per := rateScale }

def tierRule : String := "florida/rules/12B-7.004.txt"
def tierOne : Param := ⟨"flOilTierOneRate", 1000, "rate", "1 percent", "Rule 12B-7.004(1)(c)1., F.A.C.; s. 211.02(1)(b)1., Fla. Stat. (2026)", tierRule, "1 percent of the gross value of oil $60 and below"⟩
def tierTwo : Param := ⟨"flOilTierTwoRate", 7000, "rate", "7 percent", "Rule 12B-7.004(1)(c)2., F.A.C.; s. 211.02(1)(b)2., Fla. Stat. (2026)", tierRule, "7 percent of the gross value of oil above $60 and below $80"⟩
def tierThree : Param := ⟨"flOilTierThreeRate", 9000, "rate", "9 percent", "Rule 12B-7.004(1)(c)3., F.A.C.; s. 211.02(1)(b)3., Fla. Stat. (2026)", tierRule, "9 percent of the gross value of oil $80 and above."⟩
def tierLow : Param := ⟨"flOilTierLow", 6000, "cents", "$60", fsa "211.02(1)(b)1.", stat "211", "One percent of the gross value of oil on the value of oil $60 and below"⟩
def tierHigh : Param := ⟨"flOilTierHigh", 8000, "cents", "$80", fsa "211.02(1)(b)3.", stat "211", "Nine percent of the gross value of oil on the value of oil $80 and above."⟩
def tieredOil : Rule :=
  { fn := "FloridaTieredOilTax", title := "Tax on tertiary and mature field oil", jur := "florida", cat := "excise"
    records := ["fl-oil-severance-tax"], cite := "s. 211.02(1)(b), Fla. Stat. (2026); Rule 12B-7.004(1)(c), F.A.C.; Form DR-145, Schedule III"
    doc := "the monthly tax on qualifying recovery oil at 1% of the first $60 of the price of a barrel, 7% of the part above $60 and below $80 (at most $19.99) and 9% of the rest."
    inputs := [qty100 "barrels" "Taxable barrels" 100000000, amt "price" "Price of one barrel at the well" 1000000]
    body := halfUp.app [v 0 * (.min (v 1) tierLow * tierOne + .min (.max 0 (v 1 - tierLow)) (tierHigh.e - 1 - tierLow.e) * tierTwo + .max 0 (v 1 - (tierHigh.e - 1)) * tierThree), 100 * rateScale.e] }

/-- Rate on the cent that lifts the price of a barrel from `k` to `k + 1` cents. -/
def oilRateAt (k : Nat) : Int := if k + 1 ≤ 6000 then 1000 else if k + 1 < 8000 then 7000 else 9000
/-- Tax on one barrel at price `p` in cents, times 100,000. -/
def oilSum (p : Int) : Int := min p 6000 * 1000 + min (max 0 (p - 6000)) 1999 * 7000 + max 0 (p - 7999) * 9000
theorem tieredOil_eval (b p : Int) : tieredOil.run [b, p] = halfUp.run [b * oilSum p, 10000000] := rfl
theorem oilSum_heap (p : Nat) : oilSum p = heap oilRateAt p := by
  unfold oilSum
  induction p with
  | zero => unfold heap; omega
  | succ n ih => unfold heap; rw [← ih]; unfold oilRateAt; (repeat' split) <;> omega

/-- **Tiered oil: every cent of the price bears the rate of its place, and the official example comes out at $580.04.**
Law: s. 211.02(1)(b): "One percent ... on the value of oil $60 and below", "Seven percent ... above $60 and below $80", "Nine percent ... $80 and above"; Rule 12B-7.004(1)(c)4. and Form DR-145, Examples 1 and 2.
Says: the tax is the nearest cent to barrels times the sum over the cents of the price, each charged 1%, 7% or 9% by its number. 200 barrels at $90 cost $120.00 + $279.86 + $180.18 = $580.04, and at $50 they cost $100.
Why: "below $80" makes the second tier end at $79.99. The usual split 60 + 20 + 10 gives $580.00 for the same oil, which is not what the Department computes.
Limits: the price is in whole cents, as Form DR-145 requires. -/
theorem tieredOil_correct (b : Int) (p : Nat) :
    Nearest (tieredOil.run [b, p]) (b * heap oilRateAt p) 10000000 ∧ tieredOil.run [20000, 9000] = 58004 ∧ 12000 + 27986 + 18018 = (58004 : Int) ∧ tieredOil.run [20000, 5000] = 10000 ∧
    200 * (6000 * 1000 + 2000 * 7000 + 1000 * 9000) = (58000 : Int) * 100000 := by
  refine ⟨?_, by decide +kernel, by decide, by decide +kernel, by decide⟩
  rw [tieredOil_eval, oilSum_heap]; exact near rfl

/-- **Tiered oil never gets cheaper with more barrels or a higher price, and no tier edge makes a jump.**
Law: s. 211.02(1)(b).
Says: the tax is never negative and never falls when quantity or price rises; 1,000 barrels bear $600.00 at $60.00, $1,999.30 at $79.99 and $2,000.20 at $80.00.
Why: a program that applies the new rate to the whole price would jump from $1,999.30 to $7,200.00 at $80. -/
theorem tieredOil_monotone (b c p r : Int) (hb : 0 ≤ b) (hc : b ≤ c) (hp : 0 ≤ p) (hr : p ≤ r) :
    0 ≤ tieredOil.run [b, p] ∧ tieredOil.run [b, p] ≤ tieredOil.run [c, r] ∧ tieredOil.run [100000, 6000] = 60000 ∧ tieredOil.run [100000, 7999] = 199930 ∧ tieredOil.run [100000, 8000] = 200020 := by
  have h0 : 0 ≤ oilSum p := by unfold oilSum; omega
  have h1 : oilSum p ≤ oilSum r := by unfold oilSum; omega
  have h2 : b * oilSum p ≤ c * oilSum r := Int.le_trans (Int.mul_le_mul_of_nonneg_left h1 hb) (Int.mul_le_mul_of_nonneg_right hc (by omega))
  have h3 := Int.mul_nonneg hb h0
  refine ⟨?_, ?_, by decide +kernel, by decide +kernel, by decide +kernel⟩
  · rw [tieredOil_eval, halfUp_def]; omega
  · rw [tieredOil_eval, tieredOil_eval]; exact halfUp_mono (by decide) h2

/-- **Being classed as tertiary oil helps up to $519.98 a barrel against ordinary oil, but only up to $129.99 against small well oil.**
Law: s. 211.02(1); the break-even prices follow from it.
Says: per barrel, the tiered tax before rounding is at most 8% of the price exactly when the price is at most $519.98, and at most 5% of it exactly when the price is at most $129.99; the rounded tax on one barrel follows the first comparison.
Why: oil from a small well in a mature field meets both descriptions, and the statute does not say which rate wins. The theorem gives the price at which the question changes sign. -/
theorem tieredOil_versus (p : Int) (hp : 0 ≤ p) :
    (oilSum p ≤ p * 8000 ↔ p ≤ 51998) ∧ (oilSum p ≤ p * 5000 ↔ p ≤ 12999) ∧ (p ≤ 51998 → tieredOil.run [100, p] ≤ oilValue.rule.run [p, 0]) := by
  have o : oilValue.rule.run [p, 0] = (p * 8000 + 100000 / 2) / 100000 := rfl
  rw [o, tieredOil_eval, halfUp_def]; unfold oilSum
  refine ⟨?_, ?_, ?_⟩ <;> omega

/-- **Oil by value: 8%, 5% for small wells, 12.5% on top for escaped oil; the hundredth barrel a day costs 62% more tax.**
Law: s. 211.02(1)(a), (c); s. 211.01: a small well is one "from which less than 100 barrels of oil per day are severed"; s. 211.04(1).
Says: the tax is the nearest cent to value times 8%, 5% or 12.5%. Thirty days at 99 barrels and $70 cost $10,395; at 100 barrels, $16,800.
Why: the limit works on the whole production of the well, not on the barrels above it: about 1% more oil brings 62% more tax. -/
theorem oilValue_correct (x : Int) :
    Nearest (oilValue.rule.run [x, 0]) (x * 8000) 100000 ∧ Nearest (oilValue.rule.run [x, 1]) (x * 5000) 100000 ∧ Nearest (oilValue.rule.run [x, 2]) (x * 12500) 100000 ∧
    oilValue.rule.run [30 * 99 * 7000, 1] = 1039500 ∧ oilValue.rule.run [30 * 100 * 7000, 0] = 1680000 :=
  ⟨near rfl, near rfl, near rfl, by decide +kernel, by decide +kernel⟩

def tipGas26 : String := flPub "TIP_26B07-02"
def tipGas25 : String := flPub "TIP_25B07-02"
def gasRate26 : Param := ⟨"flGasProductionRate2026", 203000, "ucents", "$0.203", "s. 211.025, Fla. Stat. (2026); TIP 26B07-02", tipGas26, "Effective July 1, 2026 $0.203 per MCF"⟩
def gasRate25 : Param := ⟨"flGasProductionRate2025", 171000, "ucents", "$0.171", "s. 211.025, Fla. Stat. (2026); TIP 25B07-02", tipGas25, "Effective July 1, 2025 $0.171 per MCF"⟩
def sulfurRate26 : Param := ⟨"flSulfurProductionRate2026", 6310000, "ucents", "$6.31", "s. 211.026, Fla. Stat. (2026); TIP 26B07-02", tipGas26, "Effective July 1, 2026 $6.31 per ton"⟩
def sulfurRate25 : Param := ⟨"flSulfurProductionRate2025", 6380000, "ucents", "$6.38", "s. 211.026, Fla. Stat. (2026); TIP 25B07-02", tipGas25, "Effective July 1, 2025 $6.38 per ton"⟩
def gasYears : String × String := ("period", "When the product was taken from the ground")
def gasProduction : Rated :=
  { fn := "FloridaGasProductionTax", title := "Gas production tax", jur := "florida", cat := "excise"
    records := ["fl-gas-sulfur-severance-tax"], cite := "s. 211.025, Fla. Stat. (2026); TIPs 25B07-02 and 26B07-02", doc := "the tax on natural gas taken from Florida wells, per 1,000 cubic feet, at the rate set each July 1."
    input := qty100 "mcf" "Taxable gas in thousands of cubic feet at 60°F and 14.65 pounds per square inch absolute", kind := gasYears, first := ⟨"July 2026 to June 2027", gasRate26, []⟩, rest := [⟨"July 2025 to June 2026", gasRate25, []⟩], per := ucentsPerCentHundredths }
def sulfurProduction : Rated :=
  { fn := "FloridaSulfurProductionTax", title := "Sulfur production tax", jur := "florida", cat := "excise"
    records := ["fl-gas-sulfur-severance-tax"], cite := "s. 211.026, Fla. Stat. (2026); TIPs 25B07-02 and 26B07-02", doc := "the tax on sulfur recovered from Florida oil and gas wells, per long ton at the Department of Revenue’s published July 1 rate."
    input := qty100 "tons" "Long tons of sulfur (2,240 pounds each) under s. 211.01(9)", kind := gasYears, first := ⟨"July 2026 to June 2027", sulfurRate26, []⟩, rest := [⟨"July 2025 to June 2026", sulfurRate25, []⟩], per := ucentsPerCentHundredths }

/-- **Gas and sulfur: quantity times the published rate, and each published rate follows from the base and index printed beside it.**
Law: ss. 211.025(1), 211.026(1): the base rate "times" the adjustment; TIP 26B07-02: "$0.171 (Base Rate)" x "1.18627", "$2.43 (Base Rate)" x "2.59475"; TIP 25B07-02: "1.00247" and "2.62712".
Says: the tax is the nearest cent to quantity times the rate; $0.203 and $0.171 are the base times the adjustment to a tenth of a cent, $6.31 and $6.38 to the nearest cent.
Why: recomputing the four rates catches a misread digit, and shows that gas is rounded to a tenth of a cent and sulfur to a whole one.
Limits: the published sulfur base of $2.43 differs from the $2.71 in s. 211.026(2). Section 211.026(4) and the Florida Tax Handbook (2026), pp. 196–197, use long tons. -/
theorem gas_sulfur_correct (q : Int) :
    Nearest (gasProduction.rule.run [q, 0]) (q * 203000) 1000000 ∧ Nearest (gasProduction.rule.run [q, 1]) (q * 171000) 1000000 ∧
    Nearest (sulfurProduction.rule.run [q, 0]) (q * 6310000) 1000000 ∧ Nearest (sulfurProduction.rule.run [q, 1]) (q * 6380000) 1000000 ∧
    Nearest 203 (171 * 118627) 100000 ∧ Nearest 171 (171 * 100247) 100000 ∧ Nearest 631 (243 * 259475) 100000 ∧ Nearest 638 (243 * 262712) 100000 := by
  refine ⟨near rfl, near rfl, near rfl, near rfl, ?_, ?_, ?_, ?_⟩ <;> unfold Nearest <;> omega

/-- **The published sulfur rate differs from the indexed statutory base by 72 cents per long ton.**
Law: s. 211.026(2): "The sulfur base rate shall be $2.71 per long ton."; TIP 26B07-02 starts from "$2.43 (Base Rate)" and publishes $6.31 per ton.
Says: with the 2026 index, $2.71 gives $7.03 per long ton, or $6.28 per ton of 2,000 pounds; the base $2.71 per long ton is $2.42 per 2,000 pounds, not $2.43. None of these is the published figure.
Why: the Florida Tax Handbook (2026) identifies $6.31 as a rate per long ton. Even a hypothetical conversion to short tons would not explain the different bases. The rule uses the published rate. -/
theorem sulfur_base_conflict :
    Nearest 703 (271 * 259475) 100000 ∧ Nearest 628 (271 * 259475 * 2000) (100000 * 2240) ∧ Nearest 242 (271 * 2000) 2240 ∧ sulfurProduction.rule.run [100, 0] = 631 := by
  refine ⟨?_, ?_, ?_, by decide +kernel⟩ <;> unfold Nearest <;> omega

/-! ## Mining -/

def tipMinerals : String := flPub "TIP_26B07-01"
def mineralValue : Param := ⟨"flSolidMineralsRate", 8000, "rate", "8 percent", fsa "211.31(1)", stat "211", "Such tax shall be 8 percent of the value at the point of severance of the identifiable solid minerals severed."⟩
def phosphateRate : Param := ⟨"flPhosphateRate", 1610000, "ucents", "$1.61", "s. 211.3103(2), Fla. Stat. (2026)", stat "211", "The tax rate shall be $1.61 per ton severed, except for the time period beginning January 1, 2015, until December 31, 2022"⟩
def heavyRate : Param := ⟨"flHeavyMineralsRate", 3800000, "ucents", "$3.80", "s. 211.3106, Fla. Stat. (2026); TIP 26B07-01", tipMinerals, "$3.80 per ton (2026 Tax Rate)"⟩
def solidMinerals : Flat :=
  { fn := "FloridaSolidMineralsTax", title := "Solid minerals severance tax", jur := "florida", cat := "excise"
    records := ["fl-solid-minerals-severance-tax"], cite := "ss. 211.31(1) and 211.3108, Fla. Stat. (2026); Form DR-142, Schedule III"
    doc := "the yearly tax on limestone, sand, clay and other solid minerals taken for commercial use, 8% of their value where they leave the ground."
    input := amt "value" "Sales price or true market price at the point of severance, before further processing", rate := mineralValue }
def mineralTons : Rated :=
  { fn := "FloridaMineralTonnageTax", title := "Phosphate and heavy minerals tax", jur := "florida", cat := "excise"
    records := ["fl-solid-minerals-severance-tax"], cite := "ss. 211.3103 and 211.3106, Fla. Stat. (2026); TIP 26B07-01", doc := "the 2026 tax on phosphate rock and heavy minerals, per ton measured bone-dry."
    input := qty100 "tons" "Bone-dry 2,000-pound tons at the wet rock bin for phosphate or dredge discharge pump for heavy minerals", kind := ("mineral", "Mineral"), first := ⟨"Phosphate rock", phosphateRate, []⟩, rest := [⟨"Heavy minerals", heavyRate, []⟩], per := ucentsPerCentHundredths }
def lakeBeltRate : Param := ⟨"flLakeBeltRate", 50000, "ucents", "5 cents", fsa "373.41492(2)", stat "373", "and 5 cents per ton beginning on January 1, 2018, and thereafter."⟩
def lakeBelt : Rule :=
  { fn := "MiamiDadeLakeBeltFee", title := "Lake Belt mitigation fee", jur := "florida", cat := "fee"
    records := ["fl-lake-belt-mitigation-fee"], cite := "s. 373.41492(2), Fla. Stat. (2026); Form DR-146"
    doc := "the fee on limerock and sand mined in the Miami-Dade County Lake Belt area and sold, 5 cents a ton."
    inputs := [qty100 "tons" "Tons of limerock and sand sold raw, processed or manufactured"], body := perPart (v 0) lakeBeltRate }

/-- **Mining: value or tons times the rate in force, to the nearest cent, and the heavy minerals rate follows from its index.**
Law: s. 211.31(1): "8 percent of the value at the point of severance"; s. 211.3103(2): "$1.61 per ton severed"; TIP 26B07-01: "$1.34 per ton (Base Rate)" times "2.83490"; s. 373.41492(2): "5 cents per ton".
Says: each of the four amounts is the nearest cent to quantity times rate; $3.80 is $1.34 × 2.83490 to the cent; 20 tons of limerock carry exactly $1.00 of Lake Belt fee.
Why: a quarry in the Lake Belt owes both the 8% tax on value and the fee per ton, on two returns with two bases; each must be right by itself.
Limits: whether sales tax was paid on the stone, which removes the 8% tax, is for the business to determine. -/
theorem mining_correct (x : Int) :
    Nearest (solidMinerals.rule.run [x]) (x * 8000) 100000 ∧ Nearest (mineralTons.rule.run [x, 0]) (x * 1610000) 1000000 ∧ Nearest (mineralTons.rule.run [x, 1]) (x * 3800000) 1000000 ∧
    Nearest (lakeBelt.run [x]) (x * 50000) 1000000 ∧ lakeBelt.run [2000 * x] = 100 * x ∧ Nearest 380 (134 * 283490) 100000 := by
  have e : lakeBelt.run [2000 * x] = (2000 * x * 50000 + 1000000 / 2) / 1000000 := rfl
  refine ⟨near rfl, near rfl, near rfl, near rfl, by rw [e]; omega, by unfold Nearest; omega⟩

/-! ## Farm land and citrus -/

def farmQuote : String := "for the tax notices mailed in November 2014 through November 2026, $25 per acre; for the tax notices mailed in November 2027 through 2029, $20 per acre; for the tax notices mailed in November 2030 through 2035, $15 per acre"
def farm26 : Param := ⟨"flEvergladesFarm2026", 2500, "cents", "$25", fsa "373.4592(6)(c)6.", stat "373", farmQuote⟩
def farm27 : Param := ⟨"flEvergladesFarm2027", 2000, "cents", "$20", fsa "373.4592(6)(c)6.", stat "373", farmQuote⟩
def farm30 : Param := ⟨"flEvergladesFarm2030", 1500, "cents", "$15", fsa "373.4592(6)(c)6.", stat "373", farmQuote⟩
def farm36 : Param := ⟨"flEvergladesFarm2036", 1000, "cents", "$10", fsa "373.4592(6)(c)6.", stat "373", "and for the tax notices mailed in November 2036 and thereafter, $10 per acre."⟩
def farmFirst : Item := ⟨"November 2026 or earlier", farm26, []⟩
def farmRest : List Item := [⟨"November 2027 to 2029", farm27, []⟩, ⟨"November 2030 to 2035", farm30, []⟩, ⟨"November 2036 or later", farm36, []⟩]
def farmBasin : Param := ⟨"flC139FarmRate", 1800000, "ucents", "$1.80", fsa "373.4592(7)(c)3.", stat "373",
  "The C-139 agricultural privilege taxes for the tax notices mailed in November 2014 and thereafter shall be $1.80 per acre."⟩
def acresInput : Input := qty100 "acres" "Acres in agricultural use" 100000000
def evergladesFarm : Rule :=
  { fn := "FloridaEvergladesFarmTax", title := "Everglades agricultural privilege tax", jur := "florida", cat := "property"
    records := ["fl-everglades-agricultural-privilege-tax"], cite := fsa "373.4592(6)"
    doc := "the gross yearly schedule per acre in the Everglades Agricultural Area before incentive credits, relief or deferral. A part of an acre counts as a whole one. It is on the property tax notice mailed in November."
    inputs := [acresInput, choice "notice" "When the tax notice is mailed" ((farmFirst :: farmRest).map (·.label))]
    body := .letE "perAcre" (pickE (v 1) 0 farmFirst farmRest) <| ceilDiv.app [v 0, 100] * v 2 }
def basinFarm : Rule :=
  { fn := "FloridaBasinFarmTax", title := "C-139 agricultural privilege tax", jur := "florida", cat := "property"
    records := ["fl-everglades-agricultural-privilege-tax"], cite := fsa "373.4592(7)", doc := "the yearly tax on farming land in the C-139 Basin west of the Everglades Agricultural Area, $1.80 an acre."
    inputs := [acresInput], body := perPart (v 0) farmBasin }

/-- **Everglades farm tax: a started acre counts in full, and the rate steps down from $25 to $10.**
Law: s. 373.4592(6)(c)1.: the tax is charged "on each acre of real property or portion thereof"; (c)6.: "$25 per acre", "$20", "$15" and "$10"; (7)(c)3.: "$1.80 per acre".
Says: the tax is the number of started acres times $25, $20, $15 or $10; 40.01 acres cost as much as 41 ($1,025.00) and not $1,000.25. The C-139 tax, whose text has no such words, is the nearest cent to acres times $1.80.
Why: multiplying the surveyed area by the rate undercharges every parcel that is not a whole number of acres. The words that decide this are far from the rate in the statute.
Limits: "or portion thereof" was written for the first schedule of the tax; it is read as applying to the later one, which has no rule of its own. -/
theorem evergladesFarm_correct (x : Int) :
    (∃ k, Ceil k x 100 ∧ evergladesFarm.run [x, 0] = k * 2500 ∧ evergladesFarm.run [x, 1] = k * 2000 ∧ evergladesFarm.run [x, 2] = k * 1500 ∧ evergladesFarm.run [x, 3] = k * 1000) ∧
    evergladesFarm.run [4001, 0] = evergladesFarm.run [4100, 0] ∧ evergladesFarm.run [4001, 0] = 102500 ∧ Nearest (basinFarm.run [x]) (x * 1800000) 1000000 :=
  ⟨⟨ceilDiv.run [x, 100], ceilDiv_ceil x 100 (by decide), rfl, rfl, rfl, rfl⟩, by decide +kernel, by decide +kernel, near rfl⟩

def citrusBudget : String := flPub "citrus_budget_2026-27"
def citrusCite : String := "s. 601.15(3), Fla. Stat. (2026); Department of Citrus, 2026-27 operating budget, Schedule of Tax Rates"
def citrusParam (go shown : String) (value : Int) (quote : String) : Param := ⟨go, value, "count", shown, citrusCite, citrusBudget, quote⟩
def orangeFresh : Param := citrusParam "flCitrusOrangeFresh" "5.0" 5 "Orange Fresh 5.0 5.0 5.0 5.0 5.0 5.0 7.0"
def orangeProcessed : Param := citrusParam "flCitrusOrangeProcessed" "12.0" 12 "Processed 12.0 12.0 12.0 12.0 12.0 12.0 25.0"
def grapefruitFresh : Param := citrusParam "flCitrusGrapefruitFresh" "7.0" 7 "Grapefruit Fresh 7.0 7.0 7.0 7.0 7.0 7.0 36.0"
def grapefruitProcessed : Param := citrusParam "flCitrusGrapefruitProcessed" "7.0" 7 "Processed 7.0 7.0 7.0 7.0 7.0 7.0 36.0"
def specialtyFresh : Param := citrusParam "flCitrusSpecialtyFresh" "7.0" 7 "Specialty Fresh 7.0 7.0 7.0 7.0 7.0 7.0 16.0"
def specialtyProcessed : Param := citrusParam "flCitrusSpecialtyProcessed" "7.0" 7 "Processed 7.0 7.0 7.0 7.0 7.0 7.0 25.0"
def boxWeight (go shown : String) (value : Int) (quote : String) : Param := ⟨go, value, "count", shown, fsa "601.15(3)(b)", stat "601", quote⟩
def orangeBox : Param := boxWeight "flCitrusOrangeBoxPounds" "90 pounds" 90 "Oranges, 90 pounds."
def grapefruitBox : Param := boxWeight "flCitrusGrapefruitBoxPounds" "85 pounds" 85 "Grapefruit, 85 pounds."
def tangerineBox : Param := boxWeight "flCitrusTangerineBoxPounds" "95 pounds" 95 "Tangerines, 95 pounds."
def hybridBox : Param := boxWeight "flCitrusHybridBoxPounds" "90 pounds" 90 "Citrus hybrids, 90 pounds."
def freshFirst : Item := ⟨"Oranges", orangeFresh, []⟩
def freshRest : List Item := [⟨"Grapefruit", grapefruitFresh, []⟩, ⟨"Tangerines", specialtyFresh, []⟩, ⟨"Citrus hybrids", specialtyFresh, []⟩]
def processedFirst : Item := ⟨"Oranges", orangeProcessed, []⟩
def processedRest : List Item := [⟨"Grapefruit", grapefruitProcessed, []⟩, ⟨"Tangerines", specialtyProcessed, []⟩, ⟨"Citrus hybrids", specialtyProcessed, []⟩]
def boxFirst : Item := ⟨"Oranges", orangeBox, []⟩
def boxRest : List Item := [⟨"Grapefruit", grapefruitBox, []⟩, ⟨"Tangerines", tangerineBox, []⟩, ⟨"Citrus hybrids", hybridBox, []⟩]
def fruitInput : Input := choice "fruit" "Kind of fruit" ((freshFirst :: freshRest).map (·.label))
def fruitUse : Input := choice "use" "How the fruit enters the trade" ["Fresh", "Processed"]

def citrusIf : List Condition :=
  [⟨"The Florida Citrus Commission has set the 2026-27 assessment at the rates proposed in its budget, or has set none, so that the equal rates of 2025-26 continue", fsa "601.15(3)(e)", stat "601",
    "If the commission cannot agree on a box assessment, the assessment for the previous year shall remain in effect until the commission approves a new assessment."⟩]
def citrus : Rule :=
  { fn := "FloridaCitrusAssessment", title := "Citrus box assessment", jur := "florida", cat := "excise"
    records := ["fl-citrus-assessments"], cite := citrusCite
    doc := "the assessment on Florida citrus fruit first handled in the season from August 2026 to July 2027, per standard box of 1 3/5 bushels. The rates are those that the Department of Citrus proposed in its approved preliminary budget; the order of the Citrus Commission that sets them was not found. The rates of the season before were the same."
    conditions := citrusIf
    inputs := [qty100 "boxes" "Standard-packed boxes", fruitInput, fruitUse]
    body := .letE "fresh" (pickE (v 1) 0 freshFirst freshRest) <| .letE "processed" (pickE (v 1) 0 processedFirst processedRest) <| .letE "perBox" (.ifEq (v 2) 0 (v 3) (v 4)) <| halfUp.app [v 0 * v 5, 100] }
def citrusWeight : Rule :=
  { fn := "FloridaCitrusAssessmentByWeight", title := "Citrus assessment on fruit bought by weight", jur := "florida", cat := "excise"
    records := ["fl-citrus-assessments"], cite := citrusCite
    doc := "the citrus assessment when fruit is bought or handled by weight. The law counts 90 pounds of oranges or hybrids, 85 of grapefruit and 95 of tangerines as one box. The rates per box are those proposed in the 2026-27 budget of the Department of Citrus, equal to the rates of the season before."
    conditions := citrusIf
    inputs := [number "pounds" "Pounds of fruit" 100000000000, fruitInput, fruitUse]
    body := .letE "fresh" (pickE (v 1) 0 freshFirst freshRest) <| .letE "processed" (pickE (v 1) 0 processedFirst processedRest) <| .letE "perBox" (.ifEq (v 2) 0 (v 3) (v 4)) <|
      .letE "poundsPerBox" (pickE (v 1) 0 boxFirst boxRest) <| halfUp.app [v 0 * v 5, v 6] }

/-- **Citrus: whole boxes cost whole cents, by box or by weight, and no rate passes the statutory maximum.**
Law: s. 601.15(3)(a): "may not exceed 36 cents per box" (grapefruit), "7 cents" and "25 cents" (oranges, fresh and processed), "16 cents" and "25 cents" (tangerines and hybrids, fresh and processed); (3)(b): the weights "deemed the equivalent of
one standard-packed box".
Says: n boxes of processed oranges cost 12n cents, fresh ones 5n, and grapefruit, tangerines and hybrids 7n, fresh or processed; the same fruit by weight (90, 85, 95 or 90 pounds a box) costs the same. Both rules are checked for all eight combinations of fruit and use. Each set rate is at or below its maximum.
Why: a packer may count boxes and a processor weighs trucks; the two routes must agree. The comparison with the maximum checks figures that come from a budget table against the statute.
Limits: the 2026-27 column is headed "Proposed"; the order that sets the rates was not found, so the rates are a condition of both rules. Under s. 601.15(3)(e) last year's equal rates continue if none is made. Imported citrus products (s. 601.155) are not covered. -/
theorem citrus_correct (n : Int) :
    citrus.run [100 * n, 0, 0] = 5 * n ∧ citrus.run [100 * n, 0, 1] = 12 * n ∧ (∀ use, use = 0 ∨ use = 1 → citrus.run [100 * n, 1, use] = 7 * n ∧ citrus.run [100 * n, 2, use] = 7 * n ∧ citrus.run [100 * n, 3, use] = 7 * n) ∧
    citrusWeight.run [90 * n, 0, 0] = 5 * n ∧ citrusWeight.run [90 * n, 0, 1] = 12 * n ∧
    (∀ use, use = 0 ∨ use = 1 → citrusWeight.run [85 * n, 1, use] = 7 * n ∧ citrusWeight.run [95 * n, 2, use] = 7 * n ∧ citrusWeight.run [90 * n, 3, use] = 7 * n) ∧
    orangeFresh.value ≤ 7 ∧ orangeProcessed.value ≤ 25 ∧ grapefruitFresh.value ≤ 36 ∧ grapefruitProcessed.value ≤ 36 ∧ specialtyFresh.value ≤ 16 ∧ specialtyProcessed.value ≤ 25 := by
  have boxes : ∀ r : Int, (100 * n * r + 100 / 2) / 100 = r * n := fun r => by rw [Int.mul_assoc, Int.mul_comm n r]; omega
  have pounds : ∀ r w : Int, (w = 90 ∨ w = 85 ∨ w = 95) → (w * n * r + w / 2) / w = r * n := fun r w h => by
    rw [Int.mul_assoc, Int.mul_comm n r]; rcases h with h | h | h <;> subst h <;> omega
  refine ⟨boxes 5, boxes 12, ?_, pounds 5 90 (by decide), pounds 12 90 (by decide), ?_, by decide, by decide, by decide, by decide, by decide, by decide⟩
  · rintro use (h | h) <;> subst h <;> exact ⟨boxes 7, boxes 7, boxes 7⟩
  · rintro use (h | h) <;> subst h <;> exact ⟨pounds 7 85 (by decide), pounds 7 95 (by decide), pounds 7 90 (by decide)⟩

/-! ## Insurers -/

def premiumGeneral : Param := ⟨"flPremiumTaxRate", 1750, "rate", "1.75 percent", fsa "624.509(1)(a)", stat "624", "An amount equal to 1.75 percent of the gross amount of such receipts on account of life and health insurance policies"⟩
def premiumAnnuity : Param := ⟨"flPremiumTaxAnnuityRate", 1000, "rate", "1 percent", fsa "624.509(1)(b)", stat "624", "An amount equal to 1 percent of the gross receipts on annuity policies or contracts paid by holders thereof in this state"⟩
def premiumBail : Param := ⟨"flPremiumTaxBailRate", 1750, "rate", "1.75 percent", fsa "624.509(1)(c)", stat "624", "An amount equal to 1.75 percent of the direct written premiums for bail bonds"⟩
def premiumSelf : Param := ⟨"flPremiumTaxSelfInsuranceRate", 1600, "rate", "1.6 percent", "s. 624.475, Fla. Stat. (2026); Form DR-908 (R. 01/26), Schedule I, lines 5 to 7", stat "624",
  "except that the tax rate shall be 1.6 percent of the gross amount of such premiums, contributions, and assessments."⟩
def premiumTax : Rated :=
  { fn := "FloridaInsurancePremiumTax", title := "Insurance premium tax", jur := "florida", cat := "excise"
    records := ["fl-insurance-premium-tax"], cite := "s. 624.509(1), Fla. Stat. (2026); Form DR-908, Schedules I and II"
    doc := "the yearly tax an insurer pays on premiums for Florida persons and property, before credits."
    input := amt "premiums" "Annual premiums including policy and membership fees and subscriber deposits, less returns and accepted reinsurance. For bail use direct written premiums. Exclude eligible agent retentions on bail and title policies.", kind := ("line", "Kind of premium")
    first := ⟨"Life or health or property or casualty or other insurance", premiumGeneral, []⟩
    rest := [⟨"Annuities", premiumAnnuity, []⟩, ⟨"Bail bonds", premiumBail, []⟩, ⟨"Self-insurance fund or assessable mutual insurer", premiumSelf, []⟩], per := rateScale }

def salaryRate : Param := ⟨"flPremiumTaxSalaryCreditRate", 15000, "rate", "15 percent", fsa "624.509(5)(a)1.", stat "624", "a credit against the net tax imposed by this section equal to 15 percent of the amount paid by an insurer in salaries to employees"⟩
def creditCeiling : Param := ⟨"flPremiumTaxCreditCeiling", 65000, "rate", "65 percent", fsa "624.509(6)(a)", stat "624",
  "may not exceed 65 percent of the tax due under subsection (1) after deducting therefrom the taxes paid by the insurer under ss. 175.101 and 185.08 and any assessments pursuant to s. 440.51."⟩
def salaryCredit : Rule :=
  { fn := "FloridaInsurerSalaryCredit", title := "Insurer's salary credit", jur := "florida", cat := "excise"
    records := ["fl-insurance-premium-tax"], cite := "s. 624.509(5), Fla. Stat. (2026); Form DR-908, Schedule IV"
    doc := "15% of the salaries of an insurer's Florida employees, at most the premium tax left after the city fire and police premium taxes and the Florida corporate income tax. A further limit applies when the credit is used."
    inputs := [amt "salaries" "Salaries of Florida employees reported for Florida reemployment tax, without commissions and without pay of licensed agents and contractors", amt "premiumTax" "Premium tax before credits", amt "cityTaxes" "City and fire district premium taxes paid", amt "incomeTax" "Florida corporate income tax paid this year, counting estimates on the earlier of annual filing or its due date"]
    body := .min (atRate (v 0) salaryRate) (.max 0 (v 1 - v 2 - v 3)) }
def premiumNet : Rule :=
  { fn := "FloridaPremiumTaxAfterCredits", title := "Insurance premium tax after the main credits", jur := "florida", cat := "excise"
    records := ["fl-insurance-premium-tax"], cite := "ss. 624.509(4) to (7), 624.510(3), Fla. Stat. (2026); Form DR-908, Schedules III and V"
    doc := "the premium tax left after workers' compensation assessments, city fire and police premium taxes, corporate income tax and the salary credit. Income tax already credited against the wet marine and transportation tax does not count again. The last two together may take at most 65% of what remains after the first two. Other credits, and the retaliatory tax, come afterwards."
    inputs := [amt "premiumTax" "Premium tax before credits", amt "compAssessments" "Workers' compensation assessment credit from DR-908 Schedule III line 1, limited to the lesser of the two amounts on the assessment schedule", amt "cityTaxes" "City and fire district premium taxes paid, less any part already credited against the wet marine and transportation tax",
      amt "incomeTax" "Florida corporate income tax paid this year (Form F-1120, line 13), counting estimates on the earlier of annual filing or its due date. In a consolidated return only this insurer's share", amt "salaryCredit" "Salary credit (Form DR-908, Schedule IV, line 8)",
      amt "usedOnMarine" "Part of that income tax already credited against the wet marine and transportation tax (Form DR-908, Schedule XI, line 5). Usually 0: the insurer writes no such insurance"]
    body := .letE "remaining" (.max 0 (v 0 - v 1 - v 2)) <| .letE "ceiling" (atRate (v 6) creditCeiling) <| v 6 - .min (v 7) (.max 0 (v 3 - v 5) + v 4) }

/-- **Premium tax: 1.75%, 1% on annuities, 1.6% for self-insurance funds, to the nearest cent.**
Law: s. 624.509(1): "1.75 percent of the gross amount of such receipts", "1 percent of the gross receipts on annuity policies", "1.75 percent of the direct written premiums for bail bonds"; Form DR-908, Schedule I, lines 5 to 10: "1.60%".
Says: the tax on each kind of premium is the nearest cent to premiums times its rate; $1,000,000 of premiums cost $17,500, $10,000, $17,500 and $16,000.
Why: the four kinds are separate lines of the return, each with its own rate.
Limits: the annuity tax is not due where the saving is passed on to the holders (s. 624.509(8)(b)); that this is not so is a condition of the rule. -/
theorem premiumTax_correct (x : Int) :
    Nearest (premiumTax.rule.run [x, 0]) (x * 1750) 100000 ∧ Nearest (premiumTax.rule.run [x, 1]) (x * 1000) 100000 ∧ Nearest (premiumTax.rule.run [x, 2]) (x * 1750) 100000 ∧ Nearest (premiumTax.rule.run [x, 3]) (x * 1600) 100000 ∧
    premiumTax.rule.run [100000000, 0] = 1750000 ∧ premiumTax.rule.run [100000000, 1] = 1000000 ∧ premiumTax.rule.run [100000000, 3] = 1600000 :=
  ⟨near rfl, near rfl, near rfl, near rfl, by decide +kernel, by decide +kernel, by decide +kernel⟩

theorem premiumNet_eval (t w m c s u : Int) : premiumNet.run [t, w, m, c, s, u] = max 0 (t - w - m) - min ((max 0 (t - w - m) * 65000 + 100000 / 2) / 100000) (max 0 (c - u) + s) := rfl

/-- **Income tax and salary credits can never take more than 65% of the premium tax that remains.**
Law: s. 624.509(6)(a): the two credits together "may not exceed 65 percent of the tax due under subsection (1) after deducting therefrom the taxes paid by the insurer under ss. 175.101 and 185.08 and any assessments pursuant to s. 440.51"; s. 624.510(3): income tax also counts against the wet marine and transportation tax; Form DR-908, Schedule V, lines 1 to 3: "Less: Corporate Income Tax Credit Taken against Wet Marine and Transportation Insurance Tax".
Says: let C be the income tax paid less the part already used against the wet marine tax. With R the tax left after assessments and city taxes, the result is between 35% of R (to half a cent) and R, and is never negative; when the credits fit under the limit they count in full; the result is the same as on
Form DR-908, Schedule V, which takes the income tax credit first (line 11) and gives the salary credit what is left (line 12).
Why: the limit applies to the sum of two credits and to the reduced tax. Applying 65% to each credit, or to the tax before deductions, gives away money the insurer owes. -/
theorem premiumNet_correct (t w m c s u : Int) (hs : 0 ≤ s) :
    let line3 := max 0 (c - u)
    let remaining := max 0 (t - w - m)
    let line10 := halfUp.run [remaining * 65000, 100000]
    let line11 := min line3 line10
    let line12 := min s (line10 - line11)
    premiumNet.run [t, w, m, c, s, u] = remaining - line11 - line12 ∧ 0 ≤ premiumNet.run [t, w, m, c, s, u] ∧ premiumNet.run [t, w, m, c, s, u] ≤ remaining ∧
    remaining * 35000 - 50000 ≤ 100000 * premiumNet.run [t, w, m, c, s, u] ∧ (100000 * (line3 + s) ≤ remaining * 65000 → premiumNet.run [t, w, m, c, s, u] = remaining - line3 - s) := by
  simp only [premiumNet_eval, halfUp_def]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> omega

/-- **Income tax counts once, against the wet marine tax or against the premium tax.**
Law: s. 624.510(3), Fla. Stat.; Form DR-908, Schedule V, lines 1 to 3; Form DR-908N, Schedule XI: "Total excise tax credits available for the insurance premium tax levied under s. 624.509, F.S., must be reduced by credits that are applied against the wet marine and transportation tax."
Says: premium tax of $10,000 and income tax paid of $3,000. If $1,000 of the income tax was already used against the wet marine tax, $8,000 is left. If none was, $7,000.
Why: the rule gave $7,000 in both cases, so the same $1,000 was credited twice.
Covers: FloridaPremiumTaxAfterCredits -/
theorem premiumNet_marine : premiumNet.run [1000000, 0, 0, 300000, 0, 100000] = 800000 ∧ premiumNet.run [1000000, 0, 0, 300000, 0, 0] = 700000 := by decide +kernel

/-- **The salary credit is 15% of salaries but never more than the tax it is set against.**
Law: s. 624.509(5)(a)1.: "a credit against the net tax imposed by this section equal to 15 percent of the amount paid by an insurer in salaries"; (5)(b)3.: "net tax" is the tax after the credits of subsection (4); Form DR-908, Schedule IV, line 8.
Says: the credit is the smaller of the nearest cent to 15% of salaries and the tax left after city taxes and income tax, and never negative.
Why: the 65% limit is a second, separate limit. An insurer with many employees and little premium meets this one first.
Limits: an election under s. 624.509(5)(a)2. can reduce the credit further; it is not modelled, and that there is none is a condition of the rule. -/
theorem salaryCredit_correct (x t m c : Int) (hx : 0 ≤ x) :
    ∃ a, Nearest a (x * 15000) 100000 ∧ salaryCredit.run [x, t, m, c] = min a (max 0 (t - m - c)) ∧ 0 ≤ salaryCredit.run [x, t, m, c] := by
  refine ⟨halfUp.run [x * 15000, 100000], near rfl, rfl, ?_⟩
  show 0 ≤ min ((x * 15000 + 100000 / 2) / 100000) (max 0 (t - m - c))
  omega

def fireRate : Param := ⟨"flFireMarshalRate", 1000, "rate", "1 percent", fsa "624.515(1)(a)", stat "624", "a regulatory assessment in an amount equal to 1 percent of the gross amount of premiums collected by each such insurer on policies of fire insurance"⟩
def fireSurcharge : Param := ⟨"flFireSurchargeRate", 100, "rate", ".1 percent", fsa "624.515(2)", stat "624", "The surcharge shall be imposed at a rate of .1 percent on the gross direct premium written on commercial property located in this state."⟩
def fireLine (label go shown : String) (value : Int) (quote : String) : Item := ⟨label, ⟨go, value, "rate", shown, "s. 624.515(1)(b), Fla. Stat. (2026); Form DR-908 (R. 01/26), Schedule X", flPub "dr908", quote⟩, []⟩
def firePart : Rated :=
  { fn := "FloridaFirePremiumPart", title := "Fire part of a premium", jur := "florida", cat := "excise"
    records := ["fl-insurance-fire-marshal"], cite := "s. 624.515(1)(b), Fla. Stat. (2026); Form DR-908, Schedule X"
    doc := "the part of a premium that counts as fire insurance for the State Fire Marshal assessment, by the percentages the Department of Revenue prints for each line of business."
    input := amt "premiums" "Premiums collected in this line of business", kind := ("line", "Line of business")
    first := fireLine "Fire: residential" "flFireShareResidential" "93%" 93000 "Fire - Residential 93%"
    rest := [fireLine "Fire: commercial" "flFireShareCommercial" "93%" 93000 "*Fire - Commercial * 93%", fireLine "Commercial multiple peril" "flFireShareCommercialPeril" "15%" 15000 "*Commercial Multiple Peril (1) * 15%",
      fireLine "Commercial multiple peril: rental condominium units" "flFireShareRentalCondo" "25%" 25000 "Rental Condo Units (1) * 25%", fireLine "Farmowners multiple peril" "flFireShareFarmowners" "15%" 15000 "*Farmowners Multiple Peril * 15%",
      fireLine "Crop" "flFireShareCrop" "0%" 0 "*Crop * 0%", fireLine "Residential allied lines" "flFireShareResidentialAllied" "5%" 5000 "Residential Allied Lines 5%",
      fireLine "Commercial allied lines" "flFireShareCommercialAllied" "5%" 5000 "*Commercial Allied Lines * 5%", fireLine "Homeowners multiple peril" "flFireShareHomeowners" "25%" 25000 "Homeowners Multiple Peril 25%",
      fireLine "Ocean marine" "flFireShareOceanMarine" "10%" 10000 "Ocean Marine 10%", fireLine "Inland marine" "flFireShareInlandMarine" "12%" 12000 "Inland Marine 12%", fireLine "Earthquake" "flFireShareEarthquake" "5%" 5000 "Earthquake 5%"]
    per := rateScale }
def fireMarshal : Flat :=
  { fn := "FloridaFireMarshalAssessment", title := "State Fire Marshal assessment", jur := "florida", cat := "excise"
    records := ["fl-insurance-fire-marshal"], cite := fsa "624.515(1)", doc := "the assessment an insurer pays on fire insurance of Florida property, 1% of the fire part of its premiums."
    input := amt "firePremiums" "Fire shares from DR-908 Schedule X by line after section 624.509(1) deductions, added together", rate := fireRate }
def fireCommercial : Flat :=
  { fn := "FloridaCommercialFireSurcharge", title := "Surcharge on commercial property policies", jur := "florida", cat := "excise"
    records := ["fl-insurance-fire-marshal"], cite := fsa "624.515(2)", doc := "the surcharge an insurer collects from the holder of a fire, allied lines or multiperil policy on commercial property, 0.1% of the whole premium."
    input := amt "premium" "Gross direct premium of the policy", rate := fireSurcharge }

/-- **Fire Marshal: 1% of the fire part of a premium, 0.1% of the whole premium on commercial property.**
Law: s. 624.515(1)(a): "1 percent of the gross amount of premiums collected ... on policies of fire insurance"; (1)(b): the Department "may establish by rule such percentages for the industry"; (2): ".1 percent on the gross direct premium".
Says: the fire part is the nearest cent to premium times the printed percentage and never exceeds the premium; assessment and surcharge are the nearest cent to 1% and 0.1%. $10,000 of commercial multiperil premium has a fire part of $1,500, an
assessment of $15.00 and a surcharge of $10.00.
Why: the two charges have different bases. Taking 1% of the full multiperil premium would charge $100 instead of $15.
Limits: the percentages are those of the form for calendar year 2025, the latest archived. -/
theorem fireMarshal_correct (x : Int) (n : Nat) (h : n < firePart.items.length) (hx : 0 ≤ x) :
    Nearest (firePart.rule.run [x, n]) (x * (firePart.items[n]).value) 100000 ∧ firePart.rule.run [x, n] ≤ x ∧ Nearest (fireMarshal.rule.run [x]) (x * 1000) 100000 ∧ Nearest (fireCommercial.rule.run [x]) (x * 100) 100000 ∧
    firePart.rule.run [1000000, 2] = 150000 ∧ fireMarshal.rule.run [150000] = 1500 ∧ fireCommercial.rule.run [1000000] = 1000 := by
  have c := firePart.correct (by decide) x n h
  have b : (firePart.items[n]).value ≤ 100000 := (by decide +kernel : ∀ i ∈ firePart.items, i.value ≤ 100000) _ (List.getElem_mem h)
  have m := Int.mul_le_mul_of_nonneg_left b hx
  refine ⟨c, ?_, near rfl, near rfl, by decide +kernel, by decide +kernel, by decide +kernel⟩
  have c1 := c.1
  have p : firePart.per.value = 100000 := rfl
  rw [p] at c1; omega

def cityFire : Param := ⟨"flCityFirePremiumRate", 1850, "rate", "1.85 percent", fsa "175.101(1)", stat "175", "amounting to 1.85 percent of the gross amount of receipts of premiums from policyholders on all premiums collected on property insurance policies"⟩
def cityFireShare : Param := ⟨"flCityFirePerilShare", 70000, "rate", "70 percent", fsa "175.101(2)", stat "175", "70 percent of such premium shall be used as the basis for the 1.85-percent tax."⟩
def cityPolice : Param := ⟨"flCityPolicePremiumRate", 850, "rate", ".85 percent", fsa "185.08(1)(a)", stat "185", "amounting to .85 percent of the gross amount of receipts of premiums from policyholders on all premiums collected on casualty insurance policies"⟩
def cityPoliceShare : Param := ⟨"flCityPolicePerilShare", 30000, "rate", "30 percent", fsa "185.08(2)", stat "185", "30 percent of such premium shall be used as the basis for the .85-percent tax above."⟩
def perilInput : Input := amt "multiPeril" "Single premiums of policies that cover both property and casualty risks there"
def cityFireTax : Rule :=
  { fn := "FloridaFirefighterPremiumTax", title := "City tax on property insurance premiums", jur := "florida", cat := "excise"
    records := ["fl-insurance-municipal-premium-taxes"], cite := fsa "175.101"
    doc := "the tax an insurer pays for the firefighters' pension fund of a participating city or fire district: 1.85% of property insurance premiums and of 70% of combined premiums. It is credited against the state premium tax."
    inputs := [amt "property" "Property insurance premiums for property inside the city or district", perilInput]
    body := halfUp.app [v 0 * cityFire + v 1 * (cityFire.e * cityFireShare.e / rateScale.e), rateScale] }
def cityPoliceTax : Rule :=
  { fn := "FloridaPolicePremiumTax", title := "City tax on casualty insurance premiums", jur := "florida", cat := "excise"
    records := ["fl-insurance-municipal-premium-taxes"], cite := fsa "185.08"
    doc := "the tax an insurer pays for the police officers' pension fund of a participating city: 0.85% of casualty insurance premiums and of 30% of combined premiums. It is credited against the state premium tax."
    inputs := [amt "casualty" "Casualty insurance premiums for property inside the city", perilInput]
    body := halfUp.app [v 0 * cityPolice + v 1 * (cityPolice.e * cityPoliceShare.e / rateScale.e), rateScale] }

/-- **City premium taxes: a combined policy is split 70 to 30, so it costs 1.55% in all, less than the 1.75% state tax it is credited against.**
Law: s. 175.101(1), (2): "1.85 percent", "70 percent of such premium shall be used as the basis for the 1.85-percent tax"; s. 185.08(1)(a), (2): ".85 percent", "30 percent of such premium".
Says: each tax is the nearest cent to the exact sum of its parts (70% of 1.85% is 1.295%, 30% of 0.85% is 0.255%); together a combined premium bears 1.55%, to within a cent. On property premium alone the city tax, 1.85%, is higher than the state tax.
Why: the split is an exact share, so nothing of the premium is taxed twice or left out. The last fact is a finding: for a pure property insurer in participating cities the credit exceeds the state tax on the same premium. -/
theorem cityPremium_correct (p m : Int) (hm : 0 ≤ m) :
    Nearest (cityFireTax.run [p, m]) (p * 1850 + m * 1295) 100000 ∧ Nearest (cityPoliceTax.run [p, m]) (p * 850 + m * 255) 100000 ∧
    halfUp.run [m * 1550, 100000] - 1 ≤ cityFireTax.run [0, m] + cityPoliceTax.run [0, m] ∧ cityFireTax.run [0, m] + cityPoliceTax.run [0, m] ≤ halfUp.run [m * 1550, 100000] + 1 ∧
    premiumTax.rule.run [m, 0] ≤ cityFireTax.run [m, 0] := by
  have a : ∀ p m, cityFireTax.run [p, m] = (p * 1850 + m * 1295 + 100000 / 2) / 100000 := fun _ _ => rfl
  have b : ∀ p m, cityPoliceTax.run [p, m] = (p * 850 + m * 255 + 100000 / 2) / 100000 := fun _ _ => rfl
  have c : premiumTax.rule.run [m, 0] = (m * 1750 + 100000 / 2) / 100000 := rfl
  refine ⟨near rfl, near rfl, ?_, ?_, ?_⟩ <;> simp only [a, b, c, halfUp_def] <;> omega

/-! ## Workers' compensation funds -/

def compAdmin26 : Param := ⟨"flCompAdministration2026", 900, "rate", "0.90%", "s. 440.51, Fla. Stat.; order DWC-02-2025", flPub "dwc-02-2025", "the assessment rate for the Workers' Compensation Administration Trust Fund is 0.90%."⟩
def compAdmin27 : Param := ⟨"flCompAdministration2027", 900, "rate", "0.90%", "s. 440.51, Fla. Stat.; order DWC-02-2026", flPub "dwc-02-2026", "for calendar year 2027 requires an assessment rate of 0.90%."⟩
def compDisability26 : Param := ⟨"flCompSpecialDisability2026", 300, "rate", "0.30%", "s. 440.49(9), Fla. Stat.; order DWC-01-2025", flPub "dwc-01-2025", "Fund for the calendar year 2026 requires an assessment rate of 0.30%."⟩
def compDisability27 : Param := ⟨"flCompSpecialDisability2027", 250, "rate", "0.25%", "s. 440.49(9), Fla. Stat.; order DWC-01-2026", flPub "dwc-01-2026", "Fund for the calendar year 2027 requires an assessment rate of 0.25%."⟩
def compYear : String × String := ("year", "Calendar year (a self-insured employer changes over on its anniversary date)")
def compAdministration : Rated :=
  { fn := "FloridaCompAdministrationAssessment", title := "Workers' compensation administration assessment", jur := "florida", cat := "payroll"
    records := ["fl-workers-comp-assessments"], cite := "s. 440.51, Fla. Stat. (2026); orders DWC-02-2025 and DWC-02-2026"
    doc := "the quarterly assessment for the Workers' Compensation Administration Trust Fund, paid by insurers and self-insured employers. Premiums count before deductible discounts are taken off."
    input := amt "premiums" "Net premiums collected (or computed by the state for a self-insured employer) with deductible credits added back", kind := compYear
    first := ⟨"2026", compAdmin26, []⟩, rest := [⟨"2027", compAdmin27, []⟩], per := rateScale }
def compDisability : Rated :=
  { fn := "FloridaSpecialDisabilityAssessment", title := "Special Disability Trust Fund assessment", jur := "florida", cat := "payroll"
    records := ["fl-workers-comp-assessments"], cite := "s. 440.49(9), Fla. Stat. (2026); orders DWC-01-2025 and DWC-01-2026"
    doc := "the quarterly assessment for the Special Disability Trust Fund, paid by workers' compensation insurers and self-insured employers."
    input := amt "premiums" "Net workers' compensation premiums written (or computed by the state for a self-insured employer)", kind := compYear
    first := ⟨"2026", compDisability26, []⟩, rest := [⟨"2027", compDisability27, []⟩], per := rateScale }

/-- **Workers' compensation funds: 1.20% of premium in 2026 and 1.15% in 2027 where both bases are the same.**
Law: orders DWC-02-2025 and DWC-02-2026 ("0.90%"), DWC-01-2025 ("0.30%") and DWC-01-2026 ("0.25%"); s. 440.51(1)(b): "shall not exceed 2.75 percent"; s. 440.49(9)(c): "may not exceed 2.50 percent".
Says: each assessment is the nearest cent to premium times its rate; on equal bases the two together are within a cent of 1.20% (2026) and 1.15% (2027); all four rates are below their statutory ceilings.
Why: the two funds have different bases (premiums collected with deductible credits added back, and premiums written), so one combined rate would be wrong for deductible policies. The kernel keeps them apart. -/
theorem comp_correct (x : Int) :
    Nearest (compAdministration.rule.run [x, 0]) (x * 900) 100000 ∧ Nearest (compAdministration.rule.run [x, 1]) (x * 900) 100000 ∧
    Nearest (compDisability.rule.run [x, 0]) (x * 300) 100000 ∧ Nearest (compDisability.rule.run [x, 1]) (x * 250) 100000 ∧
    halfUp.run [x * 1200, 100000] - 1 ≤ compAdministration.rule.run [x, 0] + compDisability.rule.run [x, 0] ∧ compAdministration.rule.run [x, 0] + compDisability.rule.run [x, 0] ≤ halfUp.run [x * 1200, 100000] + 1 ∧
    halfUp.run [x * 1150, 100000] - 1 ≤ compAdministration.rule.run [x, 1] + compDisability.rule.run [x, 1] ∧ compAdministration.rule.run [x, 1] + compDisability.rule.run [x, 1] ≤ halfUp.run [x * 1150, 100000] + 1 ∧
    (∀ i ∈ compAdministration.items, i.value ≤ 2750) ∧ (∀ i ∈ compDisability.items, i.value ≤ 2500) := by
  have a : compAdministration.rule.run [x, 0] = (x * 900 + 100000 / 2) / 100000 ∧ compAdministration.rule.run [x, 1] = (x * 900 + 100000 / 2) / 100000 ∧
      compDisability.rule.run [x, 0] = (x * 300 + 100000 / 2) / 100000 ∧ compDisability.rule.run [x, 1] = (x * 250 + 100000 / 2) / 100000 := ⟨rfl, rfl, rfl, rfl⟩
  refine ⟨near rfl, near rfl, near rfl, near rfl, ?_, ?_, ?_, ?_, by decide +kernel, by decide +kernel⟩ <;>
    simp only [a.1, a.2.1, a.2.2.1, a.2.2.2, halfUp_def] <;> omega

/-! ## Cigarettes and tobacco -/

def cigTax (go shown : String) (value : Int) (cite quote : String) (unit : String := "mill4") : Param := ⟨go, value, unit, shown, fsa cite, stat "210", quote⟩
def cigSmall : Param := cigTax "flCigaretteTaxSmall" "16.95 mills" 169500 "210.02(1)(a)" "Upon all cigarettes weighing not more than 3 pounds per thousand, 16.95 mills on each cigarette."
def cigLarge : Param := cigTax "flCigaretteTaxLarge" "33.9 mills" 339000 "210.02(1)(b)" "Upon all cigarettes weighing more than 3 pounds per thousand and not more than 6 inches long, 33.9 mills on each cigarette."
def cigLong : Param := cigTax "flCigaretteTaxLong" "67.8 mills" 678000 "210.02(1)(c)" "Upon all cigarettes weighing more than 3 pounds per thousand and more than 6 inches long, 67.8 mills on each cigarette."
def cigOther : Param := cigTax "flCigaretteTaxOther" "1.41 cents" 14100 "210.02(2)" "the same shall be taxed at the rate of 1.41 cents on each such cigarette." "ucents"
def surSmall : Param := cigTax "flCigaretteSurchargeSmall" "5 cents" 50000 "210.011(1)(a)" "Upon all cigarettes weighing not more than 3 pounds per thousand, 5 cents on each cigarette." "ucents"
def surLarge : Param := cigTax "flCigaretteSurchargeLarge" "10 cents" 100000 "210.011(1)(b)" "Upon all cigarettes weighing more than 3 pounds per thousand and not more than 6 inches long, 10 cents on each cigarette." "ucents"
def surLong : Param := cigTax "flCigaretteSurchargeLong" "20 cents" 200000 "210.011(1)(c)" "Upon all cigarettes weighing more than 3 pounds per thousand and more than 6 inches long, 20 cents on each cigarette." "ucents"
def surOther : Param := cigTax "flCigaretteSurchargeOther" "4.2 cents" 42000 "210.011(2)" "the cigarette is subject to a surcharge at the rate of 4.2 cents on each cigarette." "ucents"
def packHalf : Param := cigTax "flCigarettePackSmall" "10 cigarettes" 10 "210.02(3)(a)" "Packages containing 10 cigarettes or less require a 16.95-cent tax." "count"
def packFull : Param := cigTax "flCigarettePackFull" "20 cigarettes" 20 "210.02(3)(b)" "Packages containing more than 10 but not more than 20 cigarettes require a 33.9-cent tax." "count"
def surFirst : Item := ⟨"Small", surSmall, []⟩
def surRest : List Item := [⟨"Large", surLarge, []⟩, ⟨"Long", surLong, []⟩, ⟨"Other", surOther, []⟩]
def cigKinds : List String := ["Up to 3 pounds per thousand (ordinary cigarettes)", "Over 3 pounds per thousand and up to 6 inches long", "Over 3 pounds per thousand and over 6 inches long", "Classed by the division as not of standard dimensions"]

def cigarettes : Rule :=
  { fn := "FloridaCigaretteTax", title := "Florida cigarette tax and surcharge", jur := "florida", cat := "excise"
    records := ["fl-cigarette-tax"], cite := "ss. 210.011 and 210.02, Fla. Stat. (2026)"
    doc := "the Florida tax and surcharge on cigarettes, paid with stamps. For an ordinary pack of 20 it is 33.9 cents plus $1. A pack of 11 to 19 is taxed as 20, a smaller one as 10. The federal tax is separate."
    inputs := [number "packs" "Number of packs of this size", number "perPack" "Cigarettes in each pack" 1000 1, choice "kind" "Weight and length" cigKinds]
    body := .letE "counted" (.ifEq (v 2) 3 (v 1) (.ifLe (v 1) packHalf packHalf (.ifLe (v 1) packFull packFull (v 1)))) <|
      .letE "tax" (.ifEq (v 2) 0 cigSmall (.ifEq (v 2) 1 cigLarge (.ifEq (v 2) 2 cigLong (cigOther.e * 10)))) <| .letE "surcharge" (pickE (v 2) 0 surFirst surRest) <|
      halfUp.app [v 0 * v 3 * (v 4 + v 5 * 10), rateScale] }

/-- Cigarettes a pack of `n` is taxed for, read off s. 210.02(3) to (5). -/
def countedAs (n : Int) : Int := if n ≤ 10 then 10 else if n ≤ 20 then 20 else n
theorem cigarettes_eval (p n : Int) :
    cigarettes.run [p, n, 0] = halfUp.run [p * countedAs n * 669500, 100000] ∧ cigarettes.run [p, n, 1] = halfUp.run [p * countedAs n * 1339000, 100000] ∧
    cigarettes.run [p, n, 2] = halfUp.run [p * countedAs n * 2678000, 100000] ∧ cigarettes.run [p, n, 3] = halfUp.run [p * n * 561000, 100000] := ⟨rfl, rfl, rfl, rfl⟩

/-- **Cigarettes: $1.339 for an ordinary pack of 20, and the statute's rates per cigarette agree with its rates per pack.**
Law: s. 210.02(1), (3) to (5): "16.95 mills on each cigarette", "Packages containing more than 10 but not more than 20 cigarettes require a 33.9-cent tax", up to "a 135.6-cent tax"; s. 210.011(1), (3) to (5): "5 cents on each cigarette", "require a surcharge
of $1", up to "a surcharge of $4".
Says: for each class the total is the nearest cent to packs × cigarettes counted × (tax + surcharge); a carton of ten ordinary packs costs $13.39; ten and twenty times the rate per cigarette are exactly the twelve amounts the statute prints per pack
(in hundred-thousandths of a cent).
Why: the statute states every rate twice. Agreement of the two versions is a check on all the constants, and rounding on the total avoids losing a tenth of a cent on every pack. -/
theorem cigarettes_correct (p n : Int) :
    Nearest (cigarettes.run [p, n, 0]) (p * countedAs n * 669500) 100000 ∧ Nearest (cigarettes.run [p, n, 1]) (p * countedAs n * 1339000) 100000 ∧
    Nearest (cigarettes.run [p, n, 2]) (p * countedAs n * 2678000) 100000 ∧ Nearest (cigarettes.run [p, n, 3]) (p * n * 561000) 100000 ∧ cigarettes.run [10, 20, 0] = 1339 ∧
    [10 * cigSmall.value, 20 * cigSmall.value, 10 * cigLarge.value, 20 * cigLarge.value, 10 * cigLong.value, 20 * cigLong.value] = [1695000, 3390000, 3390000, 6780000, 6780000, 13560000] ∧
    [10 * surSmall.value, 20 * surSmall.value, 10 * surLarge.value, 20 * surLarge.value, 10 * surLong.value, 20 * surLong.value] = [500000, 1000000, 1000000, 2000000, 2000000, 4000000] := by
  have e := cigarettes_eval p n
  rw [e.1, e.2.1, e.2.2.1, e.2.2.2]
  exact ⟨near rfl, near rfl, near rfl, near rfl, by decide +kernel, by decide +kernel, by decide +kernel⟩

/-- **A pack of 11 is taxed like a pack of 20, and "other" sizes are taxed less than ordinary ones.**
Law: s. 210.02(3): "more than 10 but not more than 20 cigarettes require a 33.9-cent tax"; s. 210.02(2): "1.41 cents on each such cigarette"; s. 210.011(2): "4.2 cents on each cigarette".
Says: 100 packs of 11 cost $133.90, the same as 100 packs of 20 and twice as much as 100 packs of 10; adding cigarettes to a pack never lowers the tax; 100 packs of 20 in the "other" class cost $112.20.
Why: tax per cigarette is therefore not constant and not even falling with pack size: it doubles between 10 and 11. The lower rate for non-standard sizes is a finding: the three standard classes already cover every weight and length, so read
literally the last class is empty, and claiming it to save 21.7 cents a pack would be a mistake. -/
theorem cigarettes_packs (p n m : Int) (hp : 0 ≤ p) (h : n ≤ m) :
    cigarettes.run [p, n, 0] ≤ cigarettes.run [p, m, 0] ∧ cigarettes.run [100, 11, 0] = 13390 ∧ cigarettes.run [100, 20, 0] = 13390 ∧ cigarettes.run [100, 10, 0] = 6695 ∧ cigarettes.run [100, 21, 0] = 14060 ∧
    cigarettes.run [100, 20, 3] = 11220 := by
  refine ⟨?_, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  rw [(cigarettes_eval p n).1, (cigarettes_eval p m).1]
  have c : countedAs n ≤ countedAs m := by unfold countedAs; (repeat' split) <;> omega
  exact halfUp_mono (by decide) (Int.mul_le_mul_of_nonneg_right (Int.mul_le_mul_of_nonneg_left c hp) (by decide))

def stampDiscountQuote : String := "a discount of 2 percent of the par value of any amount of stamps purchased during any fiscal year from July 1 through June 30 of the following year, provided the discount shall be computed on the basis of 24 cents per pack."
def stampRate : Param := cigTax "flCigaretteStampDiscountRate" "2 percent" 2000 "210.05(3)(a)" stampDiscountQuote "rate"
def stampBasis : Param := cigTax "flCigaretteStampDiscountBasis" "24 cents" 24 "210.05(3)(a)" stampDiscountQuote "cents"
def stampDiscount : Rule :=
  { fn := "FloridaCigaretteStampDiscount", title := "Discount on cigarette tax stamps", jur := "florida", cat := "excise"
    records := ["fl-cigarette-tax"], cite := fsa "210.05(3)(a)"
    doc := "what an agent or wholesaler keeps for affixing Florida cigarette stamps: 2% of 24 cents for each pack, whatever the stamp costs."
    inputs := [number "packs" "Packs stamped"], body := halfUp.app [v 0 * stampBasis * stampRate, rateScale] }

/-- **The stamp discount is 0.48 cents a pack, not 2% of the stamp.**
Law: s. 210.05(3)(a): "2 percent of the par value", "provided the discount shall be computed on the basis of 24 cents per pack".
Says: the discount is the nearest cent to packs × 0.48 cents. On 100,000 packs it is $480.00, where 2% of the full $133,900 would be $2,678.00.
Why: the basis is an old tax rate that stayed in the law when the tax rose. Using the present rate overstates the discount more than five times. -/
theorem stampDiscount_correct (p : Int) :
    Nearest (stampDiscount.run [p]) (p * 48) 100 ∧ stampDiscount.run [100000] = 48000 ∧ cigarettes.run [100000, 20, 0] = 13390000 ∧ halfUp.run [13390000 * 2000, 100000] = 267800 := by
  have e : stampDiscount.run [p] = (p * 24 * 2000 + 100000 / 2) / 100000 := rfl
  refine ⟨?_, by decide +kernel, by decide +kernel, by decide +kernel⟩
  rw [e]; unfold Nearest; omega

def tobTax : Param := ⟨"flTobaccoProductsRate", 25000, "rate", "25 percent", fsa "210.30(1)", stat "210", "at the rate of 25 percent of the wholesale sales price of such tobacco products."⟩
def tobSurcharge : Param := ⟨"flTobaccoProductsSurcharge", 60000, "rate", "60 percent", fsa "210.276(1)", stat "210", "upon any person engaged in business as a distributor of tobacco products at the rate of 60 percent of the wholesale sales price."⟩
def tobaccoProducts : Rule :=
  { fn := "FloridaTobaccoProductsTax", title := "Tax and surcharge on other tobacco products", jur := "florida", cat := "excise"
    records := ["fl-other-tobacco-tax"], cite := "ss. 210.25, 210.276 and 210.30, Fla. Stat. (2026)"
    doc := "the Florida tax (25%) and surcharge (60%) a distributor pays on snuff, chewing, pipe and loose tobacco. Cigarettes and cigars are not included. The wholesale price contains the federal tax."
    inputs := [amt "wholesalePrice" "Wholesale price first subject to both levies, before discounts and including federal excise tax"], body := halfUp.app [v 0 * (tobTax.e + tobSurcharge.e), rateScale] }

/-- **Other tobacco: 85% of the wholesale price, whether tax and surcharge are rounded together or apart, to a cent.**
Law: ss. 210.30(3) and 210.276(3) prohibit repeat charges. Section 210.30(1): "25 percent of the wholesale sales price"; s. 210.276(1): "60 percent of the wholesale sales price"; s. 210.25: that price includes "the federal excise tax".
Says: on first taxable distribution the total is the nearest cent to 85% of the price; tax and surcharge rounded separately differ from it by at most one cent; it never falls as the price rises.
Why: the federal tax is part of the base, so a rise of $1 in federal tax raises the Florida bill by 85 cents. Leaving it out of the price is the expensive mistake here. -/
theorem tobaccoProducts_correct (x y : Int) (h : x ≤ y) :
    Nearest (tobaccoProducts.run [x]) (x * 85000) 100000 ∧ tobaccoProducts.run [x] - 1 ≤ halfUp.run [x * 25000, 100000] + halfUp.run [x * 60000, 100000] ∧
    halfUp.run [x * 25000, 100000] + halfUp.run [x * 60000, 100000] ≤ tobaccoProducts.run [x] + 1 ∧ tobaccoProducts.run [x] ≤ tobaccoProducts.run [y] ∧ tobaccoProducts.run [x + 100] = tobaccoProducts.run [x] + 85 := by
  have e : ∀ x, tobaccoProducts.run [x] = (x * 85000 + 100000 / 2) / 100000 := fun _ => rfl
  refine ⟨near rfl, ?_, ?_, ?_, ?_⟩ <;> simp only [e, halfUp_def] <;> omega

/-! ## Beer, wine and liquor -/

def alc (go shown : String) (value : Int) (cite chapter quote : String) (unit : String := "cents") : Param := ⟨go, value, unit, shown, fsa cite, stat chapter, quote⟩
def wineStill : Param := alc "flWineRate" "$2.25" 225 "564.06(1)" "564" "less than 17.259 percent alcohol by volume, there shall be paid by all manufacturers and distributors a tax at the rate of $2.25 per gallon."
def wineStrong : Param := alc "flWineStrongRate" "$3.00" 300 "564.06(2)" "564" "containing 17.259 percent or more alcohol by volume, there shall be paid by manufacturers and distributors a tax at the rate of $3.00 per gallon."
def wineSparkling : Param := alc "flWineSparklingRate" "$3.50" 350 "564.06(3)" "564" "As to natural sparkling wines, there shall be paid by all manufacturers and distributors a tax at the rate of $3.50 per gallon."
def ciderRate : Param := alc "flCiderRate" "$.89" 89 "564.06(4)" "564" "there shall be paid by all manufacturers and distributors a tax at the rate of $.89 per gallon."
def liquorRate : Param := alc "flLiquorRate" "$6.50" 650 "565.12(1)" "565" "except wines, there shall be paid by every manufacturer and distributor a tax at the rate of $6.50 per gallon."
def liquorStrong : Param := alc "flLiquorStrongRate" "$9.53" 953 "565.12(2)" "565" "there shall be paid by every manufacturer and distributor a tax at the rate of $9.53 per gallon."
def strengthWine : Param := alc "flStrengthFortified" "17.259 percent" 17259 "564.06(2)" "564" "As to all wines, except natural sparkling wines, containing 17.259 percent or more alcohol by volume" "rate"
def strengthLiquor : Param := alc "flStrengthHighProof" "55.780 percent" 55780 "565.12(2)" "565" "As to beverages containing more than 55.780 percent of alcohol by volume" "rate"
def strengthCider : Param := alc "flStrengthCider" "7 percent" 7000 "564.06(4)" "564" "not less than one-half of 1 percent of alcohol by volume and not more than 7 percent of alcohol by volume" "rate"
def litreGallons : Param := alc "flGallonsPerLitre" "0.26417" 26417 "561.50(2)" "561" "the conversion factor of 1 liter being the equivalent of 0.26417 gallons shall be used in determining the applicable tax." "rate"
def beerBulk : Param := alc "flBeerBulkRate" "48 cents" 48 "563.05" "563" "a tax of 48 cents per gallon upon all such beverages in bulk or in kegs or barrels"
def beerPint : Param := alc "flBeerPintRate" "6 cents" 6 "563.05" "563" "the tax will be 6 cents on each pint or fraction thereof in the container."

def beverages : Rule :=
  { fn := "FloridaBeverageTax", title := "Florida wine, liquor and bulk beer tax", jur := "florida", cat := "excise"
    records := ["fl-alcohol-excise"], cite := "ss. 561.50(2), 563.05, 564.06 and 565.12, Fla. Stat. (2026)"
    doc := "the Florida tax a distributor pays per gallon on wine, cider, liquor and beer in kegs. Litres are turned into gallons with the factor the statute fixes. The federal tax is separate."
    inputs := [qty100 "quantity" "Taxable gallons or litres sold including in-state losses, theft and unexplained shortages" 10000000000, choice "measure" "Unit of the quantity" ["Gallons", "Litres"],
      choice "kind" "Kind of drink" ["Wine or wine cooler", "Natural sparkling wine", "Apple or pear cider", "Liquor or other drink that is not wine or beer", "Beer in bulk or kegs or barrels"],
      ⟨"strength", "rate", 500, 100000, "Alcohol by volume, per 100,000 (40% is 40000)"⟩]
    body := .letE "wine" (.ifLe strengthWine (v 3) wineStrong wineStill) <| .letE "cider" (.ifLe (v 3) strengthCider ciderRate (v 4)) <|
      .letE "liquor" (.ifLe strengthWine (v 3) (.ifLe (v 3) strengthLiquor liquorRate liquorStrong) wineStill) <|
      .letE "perGallon" (.ifEq (v 2) 0 (v 4) (.ifEq (v 2) 1 wineSparkling (.ifEq (v 2) 2 (v 5) (.ifEq (v 2) 3 (v 6) beerBulk)))) <|
      .letE "gallonFactor" (.ifEq (v 1) 1 litreGallons rateScale) <| halfUp.app [v 0 * v 7 * v 8, 100 * rateScale.e] }

/-- Cents per gallon by kind and strength, read off ss. 563.05, 564.06 and 565.12. -/
def drinkRate (kind strength : Int) : Int :=
  if kind = 0 then (if 17259 ≤ strength then 300 else 225) else if kind = 1 then 350
  else if kind = 2 then (if strength ≤ 7000 then 89 else if 17259 ≤ strength then 300 else 225)
  else if kind = 3 then (if strength < 17259 then 225 else if strength ≤ 55780 then 650 else 953) else 48
theorem beverages_eval (q m k s : Int) : beverages.run [q, m, k, s] = halfUp.run [q * drinkRate k s * (if m = 1 then 26417 else 100000), 10000000] := by
  show halfUp.run [q * (if k = 0 then (if 17259 ≤ s then 300 else 225) else if k = 1 then 350 else if k = 2 then (if s ≤ 7000 then 89 else if 17259 ≤ s then 300 else 225)
    else if k = 3 then (if 17259 ≤ s then (if s ≤ 55780 then 650 else 953) else 225) else 48) * (if m = 1 then 26417 else 100000), 10000000] = _
  congr 2; congr 2; unfold drinkRate
  (repeat' split) <;> omega

/-- **Florida drinks tax: gallons times the rate for kind and strength, with each strength limit on the side the statute puts it.**
Law: s. 563.05 sets 48 cents per gallon on bulk beer. Section 564.06(1) to (4): "$2.25", "17.259 percent or more" "$3.00", "$3.50", cider "not more than 7 percent" "$.89"; s. 565.12: "$6.50", and "more than 55.780 percent" "$9.53"; s. 561.50(2): "1 liter being the equivalent of 0.26417 gallons".
Says: the tax is the nearest cent to quantity × rate, in gallons or in litres × 0.26417. 100 gallons of liquor cost $225.00 at 17.258%, $650.00 at 17.259%, still $650.00 at 55.780% and $953.00 at 55.781%. A nine-litre case of 40% liquor costs
$15.45 and a case of table wine $5.35.
Why: three limits, two of them inclusive on opposite sides. The Florida Tax Handbook prints the last one as "55.780% or more", which the statute does not say; the theorem follows the statute.
Limits: rounding happens once on taxable volume. Section 565.12(3) excludes qualifying military exchange sales, so those gallons do not enter the calculation. -/
theorem beverages_correct (q k s : Int) :
    Nearest (beverages.run [q, 0, k, s]) (q * drinkRate k s * 100000) 10000000 ∧ Nearest (beverages.run [q, 1, k, s]) (q * drinkRate k s * 26417) 10000000 ∧
    beverages.run [10000, 0, 3, 17258] = 22500 ∧ beverages.run [10000, 0, 3, 17259] = 65000 ∧ beverages.run [10000, 0, 3, 55780] = 65000 ∧ beverages.run [10000, 0, 3, 55781] = 95300 ∧
    beverages.run [10000, 0, 2, 7000] = 8900 ∧ beverages.run [10000, 0, 2, 7001] = 22500 ∧ beverages.run [900, 1, 3, 40000] = 1545 ∧ beverages.run [900, 1, 0, 13000] = 535 := by
  refine ⟨?_, ?_, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  · rw [beverages_eval, ite_eq_right (by decide)]; exact near rfl
  · rw [beverages_eval, ite_eq_left rfl]; exact near rfl

/-- **A stronger drink of the same kind, or more of it, never costs less Florida tax.**
Law: ss. 564.06 and 565.12.
Says: for each kind, in gallons or litres, the tax does not fall when quantity or strength rises.
Why: a limit coded the wrong way round, or two rates exchanged, would show up as a drop. -/
theorem beverages_monotone (q r m k s t : Int) (hq : 0 ≤ q) (hr : q ≤ r) (hs : s ≤ t) : beverages.run [q, m, k, s] ≤ beverages.run [r, m, k, t] := by
  rw [beverages_eval, beverages_eval]
  have a : drinkRate k s ≤ drinkRate k t := by unfold drinkRate; (repeat' split) <;> omega
  have b : 0 ≤ drinkRate k t := by unfold drinkRate; (repeat' split) <;> omega
  have c : q * drinkRate k s ≤ r * drinkRate k t := Int.le_trans (Int.mul_le_mul_of_nonneg_left a hq) (Int.mul_le_mul_of_nonneg_right hr b)
  exact halfUp_mono (by decide) (Int.mul_le_mul_of_nonneg_right c (by split <;> decide))

def containers : Input := number "containers" "Bottles or cans of this size sold"
def beerContainer : Rule :=
  { fn := "FloridaBeerContainerTax", title := "Florida beer tax on bottles and cans", jur := "florida", cat := "excise"
    records := ["fl-alcohol-excise"], cite := fsa "563.05", doc := "the Florida tax on beer in containers of less than one gallon: 6 cents for each pint or part of a pint in each container."
    inputs := [containers, qty100 "ounces" "Fluid ounces in one container" 12799], body := v 0 * ceilDiv.app [v 1, 1600] * beerPint }
def beerMetric : Rule :=
  { fn := "FloridaBeerMetricContainerTax", title := "Florida beer tax on bottles and cans measured in millilitres", jur := "florida", cat := "excise"
    records := ["fl-alcohol-excise"], cite := "ss. 561.50(2) and 563.05, Fla. Stat. (2026)"
    doc := "the Florida tax on beer in metric containers of less than one gallon: 6 cents for each pint or part of a pint, with a litre counted as 0.26417 gallons."
    inputs := [containers, number "millilitres" "Millilitres in one container" 3785], body := v 0 * ceilDiv.app [v 1 * 8 * litreGallons, 1000 * rateScale.e] * beerPint }

/-- **Beer in cans and bottles: every started pint of every container counts, so a case of 24 twelve-ounce cans costs $1.44, not $1.08.**
Law: s. 563.05: "48 cents per gallon" in bulk; in containers of less than one gallon "6 cents on each pint or fraction thereof in the container".
Says: the tax is containers × started pints × 6 cents. It is never below the bulk rate for the same beer and equals it when every container holds whole pints. A half-litre bottle has 1.06 pints and pays for two.
Why: 6 cents a pint is 48 cents a gallon, so the two rates look like one. They differ by a third for the most common can size, because a part of a pint is charged in full.
Limits: the federal beer tax works on barrels and has no such rounding; it is a separate rule. -/
theorem beerContainer_correct (n oz k ml : Int) (hn : 0 ≤ n) :
    (∃ p, Ceil p oz 1600 ∧ beerContainer.run [n, oz] = n * p * 6) ∧ (∃ p, Ceil p (ml * 8 * 26417) 100000000 ∧ beerMetric.run [n, ml] = n * p * 6) ∧
    n * oz * 48 ≤ 12800 * beerContainer.run [n, oz] ∧ 12800 * beerContainer.run [n, 1600 * k] = n * (1600 * k) * 48 ∧
    beerContainer.run [24, 1200] = 144 ∧ halfUp.run [24 * 1200 * 48, 12800] = 108 ∧ beerMetric.run [24, 355] = 144 ∧ beerMetric.run [1, 473] = 6 ∧ beerMetric.run [1, 500] = 12 := by
  have c := ceilDiv_ceil oz 1600 (by decide)
  have d := ceilDiv_ceil (1600 * k) 1600 (by decide)
  refine ⟨⟨_, c, rfl⟩, ⟨_, ceilDiv_ceil _ _ (by decide), rfl⟩, ?_, ?_, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩
  · have e : beerContainer.run [n, oz] = n * ceilDiv.run [oz, 1600] * 6 := rfl
    have g : oz ≤ ceilDiv.run [oz, 1600] * 1600 := by have := c; unfold Ceil at this; omega
    have m := Int.mul_le_mul_of_nonneg_left g hn
    rw [← Int.mul_assoc] at m; rw [e]; omega
  · have e : beerContainer.run [n, 1600 * k] = n * ceilDiv.run [1600 * k, 1600] * 6 := rfl
    have g : ceilDiv.run [1600 * k, 1600] = k := by have := d; unfold Ceil at this; omega
    have a : n * (1600 * k) = 1600 * (n * k) := by rw [Int.mul_left_comm]
    rw [e, g, a]; omega

def allowBeer : Param := alc "flBeerAllowanceRate" "2.5 percent" 2500 "563.07" "563" "such licensed distributors shall be allowed 2.5 percent of the amount of the tax due, accounted for, and remitted to the division" "rate"
def allowWine : Param := alc "flWineAllowanceRate" "1.9 percent" 1900 "564.06(7)" "564" "less 1.9 percent of the tax due, which shall be withheld by the distributor for keeping prescribed records" "rate"
def allowLiquor : Param := alc "flLiquorAllowanceRate" "1.0 percent" 1000 "565.13" "565" "less 1.0 percent of the tax due, which shall be withheld by the distributor for keeping prescribed records" "rate"
def allowTobacco : Param := alc "flTobaccoAllowanceRate" "1 percent" 1000 "210.55(7)" "210" "the distributor shall be allowed 1 percent of the amount of the tax due and accounted for and remitted to the division" "rate"
def distributorAllowance : Rated :=
  { fn := "FloridaDistributorAllowance", title := "Distributor's allowance for collecting drinks and tobacco tax", jur := "florida", cat := "excise"
    records := ["fl-alcohol-excise", "fl-other-tobacco-tax"], cite := "ss. 210.55(7), 563.07, 564.06(7) and 565.13, Fla. Stat. (2026)"
    doc := "the amount before any reduction for an incomplete report that a distributor keeps for keeping records and paying on time. The allowance is calculated on the eligible tax only."
    input := amt "taxDue" "Tax due and paid on time", kind := ("product", "Kind of product"), first := ⟨"Beer", allowBeer, []⟩
    rest := [⟨"Wine", allowWine, []⟩, ⟨"Liquor", allowLiquor, []⟩, ⟨"Tobacco products other than cigarettes and cigars", allowTobacco, []⟩], per := rateScale }
def breakWine : Param := alc "flWineBreakageRate" "0.49 percent" 490 "561.1215(1)(a)1." "561" "For vinous beverage sales, 0.49 percent of gross tax." "rate"
def breakLiquor : Param := alc "flLiquorBreakageRate" "0.15 percent" 150 "561.1215(1)(a)2." "561" "For spirituous beverage sales, 0.15 percent of gross tax." "rate"
def breakBeer : Param := alc "flBeerBreakageRate" "0.20 percent" 200 "561.1215(1)(a)3." "561" "For malt beverage sales, 0.20 percent of gross tax or the actual breakage or spoliation." "rate"
def breakage : Rated :=
  { fn := "FloridaBreakageDeduction", title := "Deduction for broken and spoiled drinks", jur := "florida", cat := "excise"
    records := ["fl-alcohol-excise"], cite := fsa "561.1215"
    doc := "the flat deduction from a distributor's monthly drinks tax for breakage, spoilage, evaporation and expiry."
    input := amt "grossTax" "Gross tax of the month on this kind of drink", kind := ("product", "Kind of drink"), first := ⟨"Wine", breakWine, []⟩
    rest := [⟨"Liquor", breakLiquor, []⟩, ⟨"Beer", breakBeer, []⟩], per := rateScale }

theorem half_at_most (t k : Int) (ht : 0 ≤ t) (hk : k ≤ 20000) : 2 * ((t * k + 100000 / 2) / 100000) ≤ t := by
  have m := Int.mul_le_mul_of_nonneg_left hk ht
  omega

/-- **What a distributor may keep: a small percentage by product, never more than the tax itself.**
Law: s. 563.07 "2.5 percent", s. 564.06(7) "1.9 percent", s. 565.13 "1.0 percent", s. 210.55(7) "1 percent" of the tax due; s. 561.1215(1)(a): "0.49 percent", "0.15 percent" and "0.20 percent" of gross tax.
Says: each amount is the nearest cent to tax × rate for its product, and allowance and breakage deduction together never exceed the tax.
Why: seven percentages that differ by product are easily exchanged, and the rates run in the opposite order to the tax: liquor, taxed most, earns least.
Limits: whether the allowance is computed on the tax before or after the breakage deduction is not stated in the text read; the caller chooses the amount. -/
theorem distributor_correct (t : Int) (ht : 0 ≤ t) :
    Nearest (distributorAllowance.rule.run [t, 0]) (t * 2500) 100000 ∧ Nearest (distributorAllowance.rule.run [t, 1]) (t * 1900) 100000 ∧ Nearest (distributorAllowance.rule.run [t, 2]) (t * 1000) 100000 ∧
    Nearest (distributorAllowance.rule.run [t, 3]) (t * 1000) 100000 ∧ Nearest (breakage.rule.run [t, 0]) (t * 490) 100000 ∧ Nearest (breakage.rule.run [t, 1]) (t * 150) 100000 ∧ Nearest (breakage.rule.run [t, 2]) (t * 200) 100000 ∧
    distributorAllowance.rule.run [t, 1] + breakage.rule.run [t, 0] ≤ t ∧ distributorAllowance.rule.run [t, 2] + breakage.rule.run [t, 1] ≤ t ∧ distributorAllowance.rule.run [t, 0] + breakage.rule.run [t, 2] ≤ t := by
  have a : distributorAllowance.rule.run [t, 1] = (t * 1900 + 100000 / 2) / 100000 ∧ distributorAllowance.rule.run [t, 2] = (t * 1000 + 100000 / 2) / 100000 ∧ distributorAllowance.rule.run [t, 0] = (t * 2500 + 100000 / 2) / 100000 :=
    ⟨rfl, rfl, rfl⟩
  have b : breakage.rule.run [t, 0] = (t * 490 + 100000 / 2) / 100000 ∧ breakage.rule.run [t, 1] = (t * 150 + 100000 / 2) / 100000 ∧ breakage.rule.run [t, 2] = (t * 200 + 100000 / 2) / 100000 := ⟨rfl, rfl, rfl⟩
  -- Each part is at most half of the tax, so two parts never exceed it.
  have h1 := half_at_most t 1900 ht (by decide)
  have h2 := half_at_most t 1000 ht (by decide)
  have h3 := half_at_most t 2500 ht (by decide)
  have h4 := half_at_most t 490 ht (by decide)
  have h5 := half_at_most t 150 ht (by decide)
  have h6 := half_at_most t 200 ht (by decide)
  exact ⟨near rfl, near rfl, near rfl, near rfl, near rfl, near rfl, near rfl, by rw [a.1, b.1]; omega, by rw [a.2.1, b.2.1]; omega, by rw [a.2.2, b.2.2]; omega⟩

/-! ## Slot machines and cardrooms -/

def gamingAct : String := "florida/sessionlaws/ch2026-239.txt"
def slotNow : Param := ⟨"flSlotRate", 34000, "rate", "34 percent", fsa "551.106(2)(a)", stat "551", "The tax rate on slot machine revenues at each facility shall be 34 percent."⟩
def slotBefore : Param := ⟨"flSlotRateBeforeJuly2026", 35000, "rate", "35 percent", "s. 551.106(2)(a), Fla. Stat. (2025); ch. 2026-239, s. 36, Laws of Fla. (35 struck out)", gamingAct,
  "The tax rate on slot machine revenues at each facility shall be 34 35 percent."⟩
def cardNow : Param := ⟨"flCardroomRate", 5000, "rate", "5 percent", fsa "849.086(13)(a)", stat "849", "shall pay a tax to the state of 5 percent of the cardroom operation’s monthly gross receipts."⟩
def cardBefore : Param := ⟨"flCardroomRateBeforeJuly2026", 8000, "rate", "8 percent", "s. 849.086(13)(a), Fla. Stat. (2025); ch. 2026-239, s. 40, Laws of Fla. (8 struck out)", gamingAct,
  "Each cardroom operator shall pay a tax to the state of 5 8 percent of the cardroom operation’s monthly gross receipts."⟩
def gamingPeriod : String × String := ("period", "When the revenue was earned")
def slotTax : Rated :=
  { fn := "FloridaSlotMachineTax", title := "Slot machine revenue tax", jur := "florida", cat := "excise"
    records := ["fl-slot-machine-tax"], cite := "s. 551.106(2)(a), Fla. Stat. (2026); ch. 2026-239, s. 36, Laws of Fla."
    doc := "the monthly tax a licensed pari-mutuel facility in Miami-Dade or Broward pays on slot machine revenue: 34% from July 1, 2026 and 35% before."
    input := amt "revenue" "Cash and property received excluding nonredeemable credits, less cash, cash equivalents, credits and prizes paid to winners", kind := gamingPeriod, first := ⟨"From July 1 2026", slotNow, []⟩, rest := [⟨"Before July 1 2026", slotBefore, []⟩], per := rateScale }
def cardroomTax : Rated :=
  { fn := "FloridaCardroomTax", title := "Cardroom gross receipts tax", jur := "florida", cat := "excise"
    records := ["fl-cardroom-tax"], cite := "s. 849.086(13)(a), Fla. Stat. (2026); ch. 2026-239, s. 40, Laws of Fla."
    doc := "the monthly tax a cardroom operator pays on gross receipts: 5% from July 1, 2026 and 8% before."
    input := amt "receipts" "Monthly receipts for participation in authorized games only", kind := gamingPeriod, first := ⟨"From July 1 2026", cardNow, []⟩, rest := [⟨"Before July 1 2026", cardBefore, []⟩], per := rateScale }

/-- **Slot machines 34% and cardrooms 5% since July 1, 2026, down from 35% and 8%.**
Law: s. 551.106(2)(a): "shall be 34 percent"; s. 849.086(13)(a): "a tax to the state of 5 percent of the cardroom operation’s monthly gross receipts"; ch. 2026-239, ss. 36, 40 and 45.
Says: each tax is the nearest cent to the month's amount times the rate of its period, and the new rates never give a higher tax. On $1,000,000 the slot tax fell from $350,000 to $340,000 and the cardroom tax from $80,000 to $50,000.
Why: in the plain text of the act the new and the struck number stand side by side, "34 35 percent" and "5 8 percent", without marks. Read as a rise, the rates would be exchanged. The act's title ("revising downward"), the codified text and
the Florida Tax Handbook settle the direction. -/
theorem gaming_correct (x : Int) (hx : 0 ≤ x) :
    Nearest (slotTax.rule.run [x, 0]) (x * 34000) 100000 ∧ Nearest (slotTax.rule.run [x, 1]) (x * 35000) 100000 ∧ Nearest (cardroomTax.rule.run [x, 0]) (x * 5000) 100000 ∧ Nearest (cardroomTax.rule.run [x, 1]) (x * 8000) 100000 ∧
    slotTax.rule.run [x, 0] ≤ slotTax.rule.run [x, 1] ∧ cardroomTax.rule.run [x, 0] ≤ cardroomTax.rule.run [x, 1] ∧
    slotTax.rule.run [100000000, 0] = 34000000 ∧ slotTax.rule.run [100000000, 1] = 35000000 ∧ cardroomTax.rule.run [100000000, 0] = 5000000 ∧ cardroomTax.rule.run [100000000, 1] = 8000000 := by
  have a : slotTax.rule.run [x, 0] = (x * 34000 + 100000 / 2) / 100000 ∧ slotTax.rule.run [x, 1] = (x * 35000 + 100000 / 2) / 100000 := ⟨rfl, rfl⟩
  have b : cardroomTax.rule.run [x, 0] = (x * 5000 + 100000 / 2) / 100000 ∧ cardroomTax.rule.run [x, 1] = (x * 8000 + 100000 / 2) / 100000 := ⟨rfl, rfl⟩
  refine ⟨near rfl, near rfl, near rfl, near rfl, ?_, ?_, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel⟩ <;> simp only [a.1, a.2, b.1, b.2] <;> omega

def slotLicence : Param := ⟨"flSlotLicenceFee", 200000000, "cents", "$2 million", fsa "551.106(1)(a)", stat "551", "The licensee must pay the commission a nonrefundable license fee of $2 million for the succeeding 12 months of licensure."⟩
def slotProgramme : Param := ⟨"flSlotGamblingProgrammeFee", 25000000, "cents", "$250,000", fsa "551.118(3)", stat "551", "shall be funded from an annual nonrefundable regulatory fee of $250,000 paid by the licensee to the commission."⟩
def tableFee : Param := ⟨"flCardroomTableFee", 100000, "cents", "$1,000", fsa "849.086(5)(e)", stat "849", "The annual cardroom license fee for each facility shall be $1,000 for each table to be operated at the cardroom."⟩
def slotFees : Rule :=
  { fn := "FloridaSlotMachineYearlyFees", title := "Yearly fees of a slot machine licence", jur := "florida", cat := "fee"
    records := ["fl-slot-machine-tax"], cite := "ss. 551.106(1)(a) and 551.118(3), Fla. Stat. (2026)"
    doc := "the annual slot licence renewal fee plus the $250,000 compulsive gambling programme fee."
    inputs := [choice "exempt" "Does the commission’s renewal notice waive the yearly licence fee" ["No", "Yes"]]
    body := .letE "licence" (.ifEq (v 0) 1 0 slotLicence) <| v 1 + slotProgramme }
def slotShare : Rule :=
  { fn := "FloridaSlotShortfallShare", title := "Slot machine shortfall surcharge", jur := "florida", cat := "excise"
    records := ["fl-slot-machine-tax"], cite := fsa "551.106(2)(a)"
    doc := "the surcharge each slot machine licensee owes when all licensees together paid less tax in a state fiscal year than in 2008-2009: the shortfall divided by the number of licensed facilities."
    inputs := [amt "baseTax" "Tax all licensees paid for state fiscal year 2008-2009", amt "yearTax" "Tax all Broward and Miami-Dade licensees paid for the fiscal year", number "facilities" "Facilities licensed to operate slot machines in the year" 100 1]
    body := halfUp.app [.max 0 (v 0 - v 1), v 2] }
def cardroomTables : Rule :=
  { fn := "FloridaCardroomTableFee", title := "Yearly cardroom licence fee", jur := "florida", cat := "fee"
    records := ["fl-cardroom-tax"], cite := fsa "849.086(5)(e)", doc := "the yearly licence fee of a cardroom, $1,000 for each table."
    inputs := [number "tables" "Tables to be operated" 10000], body := v 0 * tableFee }

/-- **Gaming fees: $2,250,000 a year for slots, $1,000 a card table, and equal shares of any shortfall.**
Law: s. 551.106(1)(a): "a nonrefundable license fee of $2 million"; s. 551.118(3): "an annual nonrefundable regulatory fee of $250,000"; s. 849.086(5)(e); s. 551.106(2)(a): the share is found "by dividing the number 1 by the number of facilities".
Says: the yearly slot fees are $2,250,000, or $250,000 when the licence fee is waived. The shortfall share is the nearest cent to shortfall ÷ facilities and zero when there is no shortfall; all shares together differ from the shortfall by at most
half a cent per facility.
Why: a share is by head and not by revenue, so a small casino pays as much of the surcharge as a large one.
Limits: the statute also prints "$3 million" in the preceding sentence about both initial applications and renewals; the $2 million follows the Florida Tax Handbook. The amount for 2008-2009 is not in the archive and is an input. -/
theorem gamingFees_correct (b y n : Int) (hn : 0 < n) :
    slotFees.run [0] = 225000000 ∧ slotFees.run [1] = 25000000 ∧ cardroomTables.run [n] = 100000 * n ∧ Nearest (slotShare.run [b, y, n]) (max 0 (b - y)) n ∧ (b ≤ y → slotShare.run [b, y, n] = 0) ∧
    2 * (slotShare.run [b, y, n] * n) ≤ 2 * max 0 (b - y) + n ∧ 2 * max 0 (b - y) ≤ 2 * (slotShare.run [b, y, n] * n) + n := by
  have c : Nearest (slotShare.run [b, y, n]) (max 0 (b - y)) n := near rfl hn
  have d := c
  unfold Nearest at d
  refine ⟨by decide +kernel, by decide +kernel, Int.mul_comm _ _, c, fun h => ?_, ?_, ?_⟩
  · show (max 0 (b - y) + n / 2) / n = 0
    rw [show max 0 (b - y) = 0 by omega, Int.zero_add]
    exact Int.ediv_eq_zero_of_lt (by omega) (by omega)
  all_goals
    have m : 2 * n * slotShare.run [b, y, n] = 2 * (slotShare.run [b, y, n] * n) := by rw [Int.mul_assoc, Int.mul_comm n]
    rw [m] at d
    omega

def admissionRate : Param := ⟨"flCardroomAdmissionRate", 15000, "rate", "15 percent", fsa "849.086(13)(b)", stat "849", "An admission tax equal to 15 percent of the admission charge for entrance to the licensee’s cardroom facility, or 10 cents, whichever is greater"⟩
def admissionLeast : Param := ⟨"flCardroomAdmissionLeast", 10, "cents", "10 cents", fsa "849.086(13)(b)", stat "849", "An admission tax equal to 15 percent of the admission charge for entrance to the licensee’s cardroom facility, or 10 cents, whichever is greater"⟩
def cardroomAdmission : Rule :=
  { fn := "FloridaCardroomAdmissionTax", title := "Cardroom admission tax", jur := "florida", cat := "excise"
    records := ["fl-cardroom-tax"], cite := fsa "849.086(13)(b)–(c)"
    doc := "the monthly admission tax for a cardroom with a separate entrance charge. Apply the 10-cent minimum to each admission before rounding the total once."
    inputs := [number "people" "Taxable admissions this month at one price, including complimentary guests at the usual charge and excluding authorized tax-free passes" 100000000,
      amt "charge" "Separate cardroom admission charge per person, using the regular charge for complimentary guests" 10000000]
    -- Work in hundredths of a cent. The rate is an exact whole percent and the full product fits in Int64.
    body := .ifEq (v 1) 0 0 <|
      halfUp.app [v 0 * .max (v 1 * (admissionRate.e * 100 / rateScale)) (admissionLeast.e * 100), 100] }

/-- **Cardroom admission tax has a 10-cent minimum per taxable admission.**
Law: s. 849.086(13)(b) imposes "15 percent of the admission charge ... or 10 cents, whichever is greater" per entrant. Paragraph (c) requires monthly remittance.
Says: zero charge gives zero. For a positive charge, multiply the greater of 15% and a dime by the number of admissions, then round once to cents. At 66 cents the minimum applies. At 67 cents the exact tax is 10.05 cents each.
Why: two 70-cent admissions total 21 cents of tax. Rounding each to 11 cents would add a cent.
Limits: one price for the group. The statute leaves the precision of collections open. This calculates a monthly amount, without rounding each collection separately. A joint ticket falls under chapter 550. -/
theorem cardroomAdmission_correct (n c : Int) :
    cardroomAdmission.run [n, 0] = 0 ∧
    (0 < c → Nearest (cardroomAdmission.run [n, c]) (n * max (c * 15) 1000) 100) ∧
    (0 < c → c ≤ 66 → cardroomAdmission.run [n, c] = n * 10) ∧
    cardroomAdmission.run [1, 70] = 11 ∧ cardroomAdmission.run [2, 70] = 21 := by
  have e (h : 0 < c) : cardroomAdmission.run [n, c] = halfUp.run [n * max (c * 15) 1000, 100] := by
    show (if c = 0 then 0 else halfUp.run [n * max (c * 15) 1000, 100]) = _
    rw [ite_eq_right (by omega)]
  refine ⟨rfl, fun h => near (e h), fun h k => ?_, rfl, rfl⟩
  rw [e h, show max (c * 15) 1000 = 1000 by omega, halfUp_def]
  omega

theorem cardroomAdmission_examples :
    cardroomAdmission.run [20, 67] = 201 ∧ cardroomAdmission.run [0, 100] = 0 ∧
    cardroomAdmission.run [100000000, 10000000] = 150000000000000 := by decide +kernel

/-! ## Vehicle dealers, aircraft, asphalt, communications, tanks and parking -/

def warrantyFee : Param := ⟨"flVehicleWarrantyFee", 200, "cents", "$2", fsa "681.117(1)", stat "681", "A $2 fee shall be collected by a motor vehicle dealer, or by a person engaged in the business of leasing motor vehicles"⟩
def plateTax : Param := ⟨"flDealerPlateTax", 2700, "cents", "$27", fsa "212.0601(1)", ch212, "shall pay an annual use tax of $27 for each dealer license plate purchased under that subsection"⟩
def vehicleWarranty : Rule :=
  { fn := "FloridaVehicleWarrantyFee", title := "Motor vehicle warranty (lemon law) fee", jur := "florida", cat := "fee"
    records := ["fl-lemon-law-fee"], cite := fsa "681.102(4), (10), (14), 681.117(1)", doc := "the $2 fee a dealer or leasing company collects from the consumer on each new motor vehicle sold or leased."
    inputs := [number "vehicles" "Covered new vehicles sold or leased to qualifying consumers, excluding trucks over 10,000 pounds gross vehicle weight"], body := v 0 * warrantyFee }
def dealerPlates : Rule :=
  { fn := "FloridaDealerPlateTax", title := "Use tax on dealer licence plates", jur := "florida", cat := "sales"
    records := ["fl-sales-dealer-plates"], cite := fsa "212.0601(1)", doc := "the yearly $27 use tax a motor vehicle dealer pays for each dealer licence plate, on top of the licence tax."
    inputs := [number "plates" "Dealer licence plates purchased under section 320.08(12), excluding repeat uses"], body := v 0 * plateTax }

/-- **Vehicle dealers: $2 a vehicle and $27 a plate, exactly.**
Law: s. 681.102(4), (10) defines consumers and qualifying lessees. Section 681.117(1): "A $2 fee shall be collected by a motor vehicle dealer"; s. 681.102(14): "a new vehicle ... but does not include vehicles run only upon tracks, off-road vehicles, trucks over 10,000 pounds gross vehicle weight, motorcycles, mopeds,
electric bicycles, or the living facilities of recreational vehicles"; s. 212.0601(1): "an annual use tax of $27 for each dealer license plate purchased".
Says: 500 vehicles cost $1,000 and 10 plates $270; counts of two periods can be added before or after the calculation.
Why: both are plain counts, so what matters is the unit and that returns for parts of a year add up.
Limits: the counts include only covered consumers and dealer plates purchased under s. 320.08(12). An ordinary six-month lease with repair liability alone does not qualify. A lease-purchase agreement qualifies without the one-year test. -/
theorem vehicleDealer_correct (n m : Int) :
    vehicleWarranty.run [n] = 200 * n ∧ dealerPlates.run [n] = 2700 * n ∧ vehicleWarranty.run [500] = 100000 ∧ dealerPlates.run [10] = 27000 ∧
    vehicleWarranty.run [n + m] = vehicleWarranty.run [n] + vehicleWarranty.run [m] ∧ dealerPlates.run [n + m] = dealerPlates.run [n] + dealerPlates.run [m] :=
  ⟨Int.mul_comm _ _, Int.mul_comm _ _, by decide +kernel, by decide +kernel, Int.add_mul _ _ _, Int.add_mul _ _ _⟩

def aircraftCap : Param := ⟨"flFractionalAircraftCap", 30000, "cents", "$300", fsa "212.0597", ch212, "is limited to $300 on the sale or use in this state of a fractional ownership interest in aircraft pursuant to a fractional aircraft ownership program."⟩
def fractionalAircraft : Rule :=
  { fn := "FloridaFractionalAircraftTax", title := "Sales tax on a share in an aircraft", jur := "florida", cat := "sales"
    records := ["fl-sales-fractional-aircraft"], cite := fsa "212.0597"
    doc := "sales or use tax, with county surtax, on a share in an aircraft under a fractional ownership programme. It is never more than $300."
    inputs := [amt "price" "Total paid for the share, with monthly management or maintenance fees", ⟨"surtaxRate", "rate", 0, 2500, "County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%)"⟩]
    body := .min (salesTax.app [v 0, v 1, 0]) aircraftCap }

/-- **A share in an aircraft never bears more than $300, and the $5,000 surtax limit cannot matter.**
Law: s. 212.0597: the tax "including any discretionary sales surtax under s. 212.055, is limited to $300".
Says: the tax is the smaller of $300 and the ordinary sales tax. It is the same whether or not the county surtax stops at $5,000, because 6% of $5,000 is already $300. From $5,000 on it is exactly $300.
Why: it is not clear whether a share in an aircraft is a single item of tangible property, on which the surtax limit depends. The theorem shows that the question has no effect, so the rule does not ask it. -/
theorem fractionalAircraft_correct (p r : Int) (hp : 0 ≤ p) (hr : 0 ≤ r) :
    fractionalAircraft.run [p, r] ≤ 30000 ∧ fractionalAircraft.run [p, r] = min (salesTax.run [p, r, 0]) 30000 ∧ fractionalAircraft.run [p, r] = min (salesTax.run [p, r, 1]) 30000 ∧
    (500000 ≤ p → fractionalAircraft.run [p, r] = 30000) := by
  have e : fractionalAircraft.run [p, r] = min ((p * 6000 + p * r + 100000 / 2) / 100000) 30000 := rfl
  have f : salesTax.run [p, r, 1] = (p * 6000 + min p 500000 * r + 100000 / 2) / 100000 := rfl
  have a := Int.mul_nonneg hp hr
  have b : 0 ≤ min p 500000 * r := Int.mul_nonneg (by omega) hr
  refine ⟨by rw [e]; omega, rfl, ?_, fun h => by rw [e]; omega⟩
  rw [e, f]
  by_cases h : p ≤ 500000
  · rw [Int.min_eq_left h]
  · omega

def asphaltNow : Param := ⟨"flAsphaltIndex2026", 119, "cents", "$1.19", "s. 212.06(1)(c)1., Fla. Stat. (2026); TIP 26A01-02", flPub "TIP_26A01-02", "will increase from $1.16 per ton to $1.19 per ton."⟩
def asphaltBefore : Param := ⟨"flAsphaltIndex2025", 116, "cents", "$1.16", "s. 212.06(1)(c)1., Fla. Stat. (2026); TIP 26A01-02", flPub "TIP_26A01-02", "will increase from $1.16 per ton to $1.19 per ton."⟩
def asphalt : Rule :=
  { fn := "FloridaAsphaltTax", title := "Use tax on asphalt a contractor makes", jur := "florida", cat := "sales"
    records := ["fl-sales-asphalt"], cite := "s. 212.06(1)(c), Fla. Stat. (2026); TIP 26A01-02"
    doc := "use tax on asphalt a contractor makes for its own jobs: 6% and the county surtax on ingredients and their transport to the plant, plus an indexed amount per ton. Public works for a government do not bear the indexed amount."
    inputs := [amt "ingredients" "Cost of ingredients on which no tax was paid", amt "transport" "Cost of bringing them to the plant on which no tax was paid",
      ⟨"surtaxRate", "rate", 0, 2500, "County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%)"⟩, qty100 "tons" "Tons of asphalt made" 1000000000,
      choice "period" "Month in which the asphalt is made" ["July 2026 to June 2027", "July 2025 to June 2026"], choice "publicWorks" "Made for a federal or state or local government public works project" ["No", "Yes"]]
    body := .letE "index" (.ifEq (v 4) 0 asphaltNow asphaltBefore) <| .letE "perTon" (.ifEq (v 5) 1 0 (v 6)) <|
      halfUp.app [(v 0 + v 1) * (salesRate.e + v 2) + v 3 * v 7 * 1000, rateScale] }

/-- **Asphalt: 6% and surtax on what goes in, $1.19 a ton on what comes out, rounded once.**
Law: s. 212.06(1)(c)1.: "an indexed tax of 38 cents per ton", adjusted each July 1 and "rounded to the nearest cent"; 2.: public works are "exempt from the indexed tax"; TIP 26A01-02: "from $1.16 per ton to $1.19 per ton".
Says: the tax is the nearest cent to (ingredients + transport) × (6% + surtax) + tons × $1.19, or × $1.16 before July 2026, without the last part for public works. In Miami-Dade, $20,000 of ingredients, $1,000 of transport and 500 tons cost
$1,470 + $595 = $2,065.
Why: the exemption for public works covers only the amount per ton. Treating the whole tax as exempt is the natural misreading.
Limits: no $5,000 surtax limit is applied, because the Department's instruction applies the surtax to the whole cost. -/
theorem asphalt_correct (a b r t : Int) :
    Nearest (asphalt.run [a, b, r, t, 0, 0]) ((a + b) * (6000 + r) + t * 119 * 1000) 100000 ∧ Nearest (asphalt.run [a, b, r, t, 1, 0]) ((a + b) * (6000 + r) + t * 116 * 1000) 100000 ∧
    Nearest (asphalt.run [a, b, r, t, 0, 1]) ((a + b) * (6000 + r)) 100000 ∧ asphalt.run [2000000, 100000, 1000, 50000, 0, 0] = 206500 ∧ asphalt.run [2000000, 100000, 1000, 50000, 0, 1] = 147000 := by
  refine ⟨near rfl, near rfl, ?_, by decide +kernel, by decide +kernel⟩
  have e : asphalt.run [a, b, r, t, 0, 1] = halfUp.run [(a + b) * (6000 + r) + t * 0 * 1000, 100000] := rfl
  rw [Int.mul_zero, Int.zero_mul, Int.add_zero] at e
  exact near e

def commAllowance : Param := ⟨"flCommunicationsAllowance", 750, "rate", "0.75 percent", fsa "202.28(1)", stat "202", "shall be allowed to deduct 0.75 percent of the amount of the tax due and accounted for and remitted to the department."⟩
def commReduced : Param := ⟨"flCommunicationsAllowanceReduced", 250, "rate", "0.25 percent", fsa "202.22(6)(b)1.", stat "202", "shall be 0.25 percent of that portion of the tax due and accounted for and remitted to the department"⟩
def dealerAllowance : Rated :=
  { fn := "FloridaCommunicationsAllowance", title := "Communications dealer's collection allowance", jur := "florida", cat := "sales"
    records := ["fl-communications-dealer-allowance"], cite := "ss. 202.22(6)(b) and 202.28(1), Fla. Stat. (2026)"
    doc := "the part of the communications services tax a dealer keeps when it files and pays on time. The full allowance needs one of the address databases the statute approves."
    input := amt "taxDue" "Tax due on the part of the return with this method", kind := ("method", "How customer addresses are assigned to local governments")
    first := ⟨"By an approved database or method", commAllowance, []⟩, rest := [⟨"By another method", commReduced, []⟩], per := rateScale }

/-- **Communications dealers keep 0.75% of the tax, or a third of that without an approved address method.**
Law: s. 202.28(1): "0.75 percent of the amount of the tax due"; s. 202.22(6)(b)1.: "0.25 percent of that portion of the tax due" attributable to another method.
Says: each allowance is the nearest cent to tax × rate, and the full rate is exactly three times the reduced one. On $100,000 of tax they are $750 and $250.
Why: a dealer who uses both methods applies each rate to its part, so the rule takes one part at a time.
Limits: unlike the sales tax allowance it has no $30 ceiling; a late or incomplete return can lose it. -/
theorem dealerAllowance_correct (t : Int) :
    Nearest (dealerAllowance.rule.run [t, 0]) (t * 750) 100000 ∧ Nearest (dealerAllowance.rule.run [t, 1]) (t * 250) 100000 ∧ commAllowance.value = 3 * commReduced.value ∧
    dealerAllowance.rule.run [10000000, 0] = 75000 ∧ dealerAllowance.rule.run [10000000, 1] = 25000 := ⟨near rfl, near rfl, by decide, by decide +kernel, by decide +kernel⟩

def tankParam (go shown : String) (value : Int) (item quote : String) : Param := ⟨go, value, "cents", shown, fsa ("376.303(1)(b)2." ++ item), stat "376", quote⟩
def tankNew : Param := tankParam "flTankRegistrationFee" "$50" 5000 "a." "For new facilities, an initial registration fee of $50 per tank is due and payable within 30 days after receipt of notification by the department."
def tankReplaced : Param := tankParam "flTankReplacementFee" "$25" 2500 "b." "a tank replacement fee of $25 per tank is due and payable within 30 days after receipt of notification by the department."
def tankYearly : Param := tankParam "flTankRenewalFee" "$25" 2500 "c." "An annual renewal fee of $25 per tank is due and payable by July 1 of each year"
def tankLate : Param := tankParam "flTankLateFee" "$20" 2000 "d." "the registrant must pay an additional fee of $20 for each tank with respect to which any payment is delinquent."
def tankInput (name doc : String) : Input := number name doc 1000000
def storageTanks : Rule :=
  { fn := "FloridaStorageTankFee", title := "Petroleum storage tank registration fees", jur := "florida", cat := "fee"
    records := ["fl-storage-tank-fees"], cite := fsa "376.303(1)(b)2."
    doc := "state registration fees for petroleum storage tanks. Aboveground hazardous substance tanks and mineral acid tanks have separate schedules with a $2,500 annual facility limit."
    inputs := [tankInput "newTanks" "Tanks registered at a new facility", tankInput "replacedTanks" "Tanks replaced", tankInput "renewedTanks" "Tanks renewed on July 1", tankInput "lateTanks" "Tanks with a payment more than 30 days late"]
    body := v 0 * tankNew + v 1 * tankReplaced + v 2 * tankYearly + v 3 * tankLate }

/-- **Petroleum storage tanks: $50 new, $25 replaced, $25 a year and $20 more when late.**
Law: s. 376.303(1)(b)2.: "$50 per tank", "$25 per tank", "An annual renewal fee of $25 per tank", "an additional fee of $20 for each tank with respect to which any payment is delinquent".
Says: the total is the exact sum of the four; a station with four tanks pays $200 to register and $100 a year, or $180 if the renewal is late.
Why: being late costs 80% of the yearly fee, a flat sum per tank and not interest.
Limits: petroleum only. The facility ceilings in ss. 376.303(1)(c) and 376.323 concern separate schedules. -/
theorem storageTanks_correct (a b c d : Int) :
    storageTanks.run [a, b, c, d] = 5000 * a + 2500 * b + 2500 * c + 2000 * d ∧ storageTanks.run [4, 0, 0, 0] = 20000 ∧ storageTanks.run [0, 0, 4, 0] = 10000 ∧ storageTanks.run [0, 0, 4, 4] = 18000 := by
  have e : storageTanks.run [a, b, c, d] = a * 5000 + b * 2500 + c * 2500 + d * 2000 := rfl
  refine ⟨by rw [e]; omega, by decide +kernel, by decide +kernel, by decide +kernel⟩

def parkingCeiling : Param := ⟨"flParkingSurchargeCeiling", 15000, "rate", "15 percent", fsa "166.271(1)", stat "166", "a discretionary per vehicle surcharge of up to 15 percent of the amount charged for the sale, lease, or rental of space at parking facilities within the municipality"⟩
def miamiParking : Rule :=
  { fn := "MiamiParkingSurcharge", title := "City of Miami parking surcharge estimate", jur := "miami-dade", cat := "sales"
    records := ["mdc-miami-parking-surcharge"], cite := fsa "166.271"
    doc := "an estimate at the ordinance percentage before any city collection brackets, for one vehicle at a public parking facility. Enter the rate the city ordinance sets; state law allows at most 15%, and the rule never goes above that."
    inputs := [amt "charge" "Amount charged for one vehicle", ⟨"cityRate", "rate", 0, 100000, "Rate in the city ordinance per 100,000 (15% is 15000)"⟩]
    body := atRate (v 0) (.min (v 1) parkingCeiling) }

/-- **City parking surcharge: the city's rate, but never more than the state's 15%.**
Law: s. 166.271(1): "a discretionary per vehicle surcharge of up to 15 percent of the amount charged".
Says: up to 15% the surcharge is the nearest cent to charge × city rate; above, it is what 15% gives. A $20 space at 15% bears $3.00.
Why: the archive holds the state ceiling but not the city ordinance, so the rate is an input and only the ceiling is a constant. A wrong entry cannot produce an unlawful surcharge.
Limits: that Miami levies the surcharge, and at which rate, must be read in the city code; airports, seaports and county buildings are outside it. -/
theorem miamiParking_correct (x r : Int) (hx : 0 ≤ x) :
    (r ≤ 15000 → Nearest (miamiParking.run [x, r]) (x * r) 100000) ∧ (15000 ≤ r → miamiParking.run [x, r] = miamiParking.run [x, 15000]) ∧ miamiParking.run [x, r] ≤ miamiParking.run [x, 15000] ∧ miamiParking.run [2000, 15000] = 300 := by
  have e : ∀ r, miamiParking.run [x, r] = halfUp.run [x * min r 15000, 100000] := fun _ => rfl
  refine ⟨fun h => ?_, fun h => ?_, ?_, by decide +kernel⟩
  · exact near (by rw [e, Int.min_eq_left h])
  · rw [e, e, Int.min_eq_right h]; rfl
  · rw [e, e]; exact halfUp_mono (by decide) (Int.mul_le_mul_of_nonneg_left (by omega) hx)

/-! ## The lists -/

def industryParams : List Param :=
  [polCoastal, polInland, polSolvent, polMotorOil, polBarrel, polAmmonia, polPerc, lowSolvent, lowMotorOil, lowBarrel, inland30, inland60, fund50, fund100, fund150,
   tierOne, tierTwo, tierThree, tierLow, tierHigh, mineralValue, lakeBeltRate, farm26, farm27, farm30, farm36, farmBasin,
   orangeFresh, orangeProcessed, grapefruitFresh, grapefruitProcessed, specialtyFresh, specialtyProcessed, orangeBox, grapefruitBox, tangerineBox, hybridBox,
   salaryRate, creditCeiling, fireRate, fireSurcharge, cityFire, cityFireShare, cityPolice, cityPoliceShare,
   cigSmall, cigLarge, cigLong, cigOther, surSmall, surLarge, surLong, surOther, packHalf, packFull, stampRate, stampBasis, tobTax, tobSurcharge,
   wineStill, wineStrong, wineSparkling, ciderRate, liquorRate, liquorStrong, strengthWine, strengthLiquor, strengthCider, litreGallons, beerBulk, beerPint,
   slotLicence, slotProgramme, tableFee, admissionRate, admissionLeast, warrantyFee, plateTax, aircraftCap, asphaltNow, asphaltBefore, tankNew, tankReplaced, tankYearly, tankLate, parkingCeiling] ++
  oilValue.params ++ gasProduction.params ++ sulfurProduction.params ++ mineralTons.params ++ premiumTax.params ++ firePart.params ++ compAdministration.params ++ compDisability.params ++
  distributorAllowance.params ++ breakage.params ++ slotTax.params ++ cardroomTax.params ++ dealerAllowance.params

def industryRules : List Rule :=
  [pollutants.rule, waterQuality, inland, perchloroethylene, oilValue.rule, tieredOil, gasProduction.rule, sulfurProduction.rule, solidMinerals.rule, mineralTons.rule, lakeBelt,
   evergladesFarm, basinFarm, citrus, citrusWeight, premiumTax.rule, salaryCredit, premiumNet, firePart.rule, fireMarshal.rule, fireCommercial.rule, cityFireTax, cityPoliceTax,
   compAdministration.rule, compDisability.rule, cigarettes, stampDiscount, tobaccoProducts, beverages, beerContainer, beerMetric, distributorAllowance.rule, breakage.rule,
   slotTax.rule, slotFees, slotShare, cardroomTax.rule, cardroomAdmission, cardroomTables, vehicleWarranty, dealerPlates, fractionalAircraft, asphalt, dealerAllowance.rule, storageTanks, miamiParking]

/-- Within the stated input ranges no rule of this file can overflow 64 bits, divide by zero or divide a negative number. -/
theorem industry_safe : industryRules.all (·.safe) = true := by decide +kernel

end TaxKernel.Florida
