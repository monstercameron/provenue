import Agreement.Florida.Sales
import TaxKernel.Florida.Industry
/-! Florida taxes on particular industries: our own restatement of the statutes, orders and notices, in plain numbers for 2026. Quantities called hundredths are hundredths of the unit. -/
namespace Agreement.FloridaIndustry
open TaxKernel TaxKernel.Florida Spec

/-! ## Pollutants and minerals -/

/-- Tenths of a cent, ss. 206.9935, 376.75, rates in force: petroleum 2 + 5 + 80 cents a barrel (coastal, water quality, inland); pesticides, chlorine 2 + 5; ammonia 2 + 2; solvents 5.9 a gallon;
lubricants 2.5; perchloroethylene 5.9 and $5. s. 206.9941(2), (7): products exported from the first storage, or bunkered into ships, are exempt from the second and third tax, so 2 cents are left. -/
def Own.pollutants (hundredths product : Int) : Int := roundHalfUp (hundredths * line product [870, 70, 40, 59, 25, 5059, 20]) 1000
/-- s. 206.9935(2), in 1/100 cent. Higher rates: solvents 5.9 cents, lubricants 2.5, petroleum and pesticides 5, ammonia 2. (b)1. lower rates: 2.36, 1, 2, 2. Level 2: discontinued. -/
def Own.waterQuality (hundredths product level : Int) : Int :=
  roundHalfUp (hundredths * if level = 0 then line product [590, 250, 500, 200] else if level = 1 then line product [236, 100, 200, 200] else 0) 10000
/-- s. 206.9935(3)(b): "Eighty cents if the unobligated balance of the fund is $50 million or less", "Sixty cents if ... above $50 million, but below $100 million", 30 cents from $100 to $150 million;
3.: above $150 million discontinued "until such time as the unobligated balance of the fund reaches $100 million". -/
def Own.inland (barrelHundredths balance discontinued : Int) : Int :=
  let cents := if balance ≤ 5000000000 then 80
    else if balance < 10000000000 then 60
    else if balance > 15000000000 ∨ (Yes discontinued ∧ balance > 10000000000) then 0
    else 30
  roundHalfUp (barrelHundredths * cents) 100
/-- s. 376.75(1): "$5 per gallon". -/
def Own.perchloroethylene (gallonHundredths : Int) : Int := 5 * gallonHundredths
/-- s. 211.02(1)(c) ordinary oil 8 percent, (a) small well oil 5, s. 211.04(1) escaped oil "an additional amount equal to 12.5 percent". In 1/1000. -/
def Own.oil (value kind : Int) : Int := roundHalfUp (value * line kind [80, 50, 125]) 1000
/-- s. 211.02(1)(b): 1 percent "on the value of oil $60 and below", 7 percent "above $60 and below $80", 9 percent "$80 and above". Rule 12B-7.004(1)(c) and Form DR-145 let the middle step end at
$79.99, so the cent that makes a price reach $80.00 is already in the last step. Barrels in hundredths, price in cents. -/
def Own.tieredOil (barrelHundredths price : Int) : Int := roundHalfUp (barrelHundredths * brackets price [(0, 1), (6000, 7), (7999, 9)]) (100 * 100)
/-- s. 211.025, TIP 26B07-02: $0.203 for each 1,000 cubic feet from July 2026; TIP 25B07-02: $0.171 before. -/
def Own.gas (mcfHundredths period : Int) : Int := roundHalfUp (mcfHundredths * line period [203, 171]) 1000
/-- s. 211.026: $6.31 a ton from July 2026, $6.38 before. -/
def Own.sulfur (tonHundredths period : Int) : Int := roundHalfUp (tonHundredths * line period [631, 638]) 100
/-- s. 211.31(1): "8 percent of the value at the point of severance". -/
def Own.solidMinerals (value : Int) : Int := roundHalfUp (8 * value) 100
/-- s. 211.3103(2): phosphate rock "$1.61 per ton severed"; s. 211.3106, TIP 26B07-01: heavy minerals $3.80. -/
def Own.mineralTons (tonHundredths mineral : Int) : Int := roundHalfUp (tonHundredths * line mineral [161, 380]) 100
/-- s. 373.41492(2): "5 cents per ton". -/
def Own.lakeBelt (tonHundredths : Int) : Int := roundHalfUp (5 * tonHundredths) 100

/-! ## Farms and citrus -/

/-- s. 373.4592(6)(c)6.: for notices through November 2026 $25 an acre, 2027 to 2029 $20, 2030 to 2035 $15, later $10. A part of an acre is a whole acre. -/
def Own.evergladesFarm (acreHundredths notice : Int) : Int := roundUp acreHundredths 100 * line notice [2500, 2000, 1500, 1000]
/-- s. 373.4592(7)(c)3.: "$1.80 per acre". -/
def Own.basinFarm (acreHundredths : Int) : Int := roundHalfUp (180 * acreHundredths) 100
/-- s. 601.15(3), schedule of rates for 2026-27, cents a box: oranges fresh 5, processed 12; grapefruit, tangerines and hybrids 7 and 7. -/
def Own.citrusRate (fruit use : Int) : Int := if use = 0 then line fruit [5, 7, 7, 7] else line fruit [12, 7, 7, 7]
def Own.citrus (boxHundredths fruit use : Int) : Int := roundHalfUp (boxHundredths * Own.citrusRate fruit use) 100
/-- s. 601.15(3)(b): a box is 90 pounds of oranges, 85 of grapefruit, 95 of tangerines, 90 of hybrids. -/
def Own.citrusWeight (pounds fruit use : Int) : Int := roundHalfUp (pounds * Own.citrusRate fruit use) (line fruit [90, 85, 95, 90])

/-! ## Insurance. Percentages in 1/100 percent. -/

/-- s. 624.509(1): (a) 1.75 percent of premiums, (b) annuities 1 percent, (c) bail bonds 1.75; s. 624.475: self-insurance funds 1.6 percent. -/
def Own.premiumTax (premiums kind : Int) : Int := roundHalfUp (premiums * line kind [175, 100, 175, 160]) 10000
/-- s. 624.509(5)(a)1.: "15 percent of the amount paid by an insurer in salaries", against the net tax, that is, after the taxes of ss. 175.101 and 185.08 and the income tax. -/
def Own.salaryCredit (salaries premiumTax cityTaxes incomeTax : Int) : Int := upTo (roundHalfUp (15 * salaries) 100) (excess premiumTax (cityTaxes + incomeTax))
/-- s. 624.509(4) to (6): the tax less the workers' compensation assessments and the city taxes; the income tax and salary credits together "may not exceed 65 percent" of that.
Form DR-908, Schedule V, line 3: income tax "Taken against Wet Marine and Transportation Insurance Tax" (s. 624.510(3)) is subtracted from the income tax first. -/
def Own.premiumNet (premiumTax compAssessments cityTaxes incomeTax salaryCredit usedOnMarine : Int) : Int :=
  let remaining := excess premiumTax (compAssessments + cityTaxes)
  remaining - upTo (excess incomeTax usedOnMarine + salaryCredit) (roundHalfUp (65 * remaining) 100)
/-- Form DR-908, Schedule X, percent of a premium that is fire insurance: fire 93 and 93, commercial multiple peril 15, rental condominiums 25, farmowners 15, crop 0, allied lines 5 and 5,
homeowners 25, ocean marine 10, inland marine 12, earthquake 5. -/
def Own.firePart (premiums kind : Int) : Int := roundHalfUp (premiums * line kind [93, 93, 15, 25, 15, 0, 5, 5, 25, 10, 12, 5]) 100
/-- s. 624.515(1)(a): "1 percent of the gross amount of premiums". -/
def Own.fireMarshal (premiums : Int) : Int := roundHalfUp premiums 100
/-- s. 624.515(2): ".1 percent on the gross direct premium". -/
def Own.fireCommercial (premium : Int) : Int := roundHalfUp premium 1000
/-- s. 175.101(1): 1.85 percent of property premiums; (2): of a combined policy "70 percent of such premium shall be used as the basis". -/
def Own.firefighters (property combined : Int) : Int := roundHalfUp (185 * (100 * property + 70 * combined)) (10000 * 100)
/-- s. 185.08(1): .85 percent of casualty premiums; (2): of a combined policy "30 percent". -/
def Own.police (casualty combined : Int) : Int := roundHalfUp (85 * (100 * casualty + 30 * combined)) (10000 * 100)
/-- s. 440.51, orders DWC-02-2025 and DWC-02-2026: 0.90 percent in 2026 and in 2027. -/
def Own.compAdministration (premiums year : Int) : Int := roundHalfUp (premiums * line year [90, 90]) 10000
/-- s. 440.49(9), orders DWC-01-2025 and DWC-01-2026: 0.30 percent in 2026, 0.25 in 2027. -/
def Own.compDisability (premiums year : Int) : Int := roundHalfUp (premiums * line year [30, 25]) 10000

/-! ## Cigarettes, tobacco, drinks -/

/-- ss. 210.02 and 210.011, tax and surcharge on one cigarette in 1/100 cent: ordinary 1.695 and 5 cents; heavier 3.39 and 10; longer 6.78 and 20; not of standard size 1.41 and 4.2. In 1/1000 cent.
210.02(3) to (5): a package of 10 or less is taxed as 10, one of more than 10 but not more than 20 as 20. -/
def Own.cigarettes (packs perPack kind : Int) : Int :=
  let counted := if kind = 3 then perPack else if perPack ≤ 10 then 10 else if perPack ≤ 20 then 20 else perPack
  roundHalfUp (packs * counted * line kind [1695 + 5000, 3390 + 10000, 6780 + 20000, 1410 + 4200]) 1000
/-- s. 210.05(3)(a): 2 percent "computed on the basis of 24 cents" a pack. -/
def Own.stampDiscount (packs : Int) : Int := roundHalfUp (48 * packs) 100
/-- s. 210.30(1): 25 percent of the wholesale price; s. 210.276(1): a surcharge of 60 percent. -/
def Own.tobaccoProducts (price : Int) : Int := roundHalfUp ((25 + 60) * price) 100
/-- Cents a gallon. s. 564.06(1), (2): wine under 17.259 percent alcohol $2.25, else $3; (3) sparkling $3.50; (4) cider up to 7 percent $.89; s. 565.12: other drinks from 17.259 percent $6.50,
above 55.780 percent $9.53, below 17.259 as wine; s. 563.05: beer in bulk 48 cents. s. 561.50(2): a liter is 0.26417 gallons. Strength in 1/1000 percent. -/
def Own.beverages (hundredths liters kind strength : Int) : Int :=
  let wine := if strength < 17259 then 225 else 300
  let cider := if strength ≤ 7000 then 89 else wine
  let liquor := if strength < 17259 then 225 else if strength ≤ 55780 then 650 else 953
  let perGallon := line kind [wine, 350, cider, liquor, 48]
  roundHalfUp (hundredths * perGallon * if Yes liters then 26417 else 100000) (100 * 100000)
/-- s. 563.05: "6 cents on each pint or fraction thereof in the container". A pint is 16 ounces. Ounces in hundredths. -/
def Own.beerContainers (containers ounceHundredths : Int) : Int := 6 * (containers * roundUp ounceHundredths 1600)
/-- The same for milliliters: 8 pints in a gallon, 0.26417 gallons in a liter. -/
def Own.beerMetric (containers milliliters : Int) : Int := 6 * (containers * roundUp (8 * 26417 * milliliters) (1000 * 100000))
/-- In 1/10 percent: s. 563.07 beer 2.5, s. 564.06(7) wine 1.9, s. 565.13 liquor 1.0, s. 210.55(7) tobacco 1. -/
def Own.distributorAllowance (tax product : Int) : Int := roundHalfUp (tax * line product [25, 19, 10, 10]) 1000
/-- s. 561.1215(1)(a): wine 0.49 percent, liquor 0.15, beer 0.20. -/
def Own.breakage (tax product : Int) : Int := roundHalfUp (tax * line product [49, 15, 20]) 10000

/-! ## Gaming -/

/-- s. 551.106(2)(a): 34 percent; before July 1, 2026 35 percent. -/
def Own.slotTax (revenue period : Int) : Int := roundHalfUp (revenue * line period [34, 35]) 100
/-- s. 551.106(1)(a): $2 million a year, unless exempt; s. 551.118(3): $250,000. -/
def Own.slotFees (exempt : Int) : Int := (if Yes exempt then 0 else 200000000) + 25000000
/-- s. 551.106(2)(a): the shortfall against 2008-2009 "divided by the number of licensed" facilities. -/
def Own.slotShare (baseTax yearTax facilities : Int) : Int := roundHalfUp (excess baseTax yearTax) facilities
/-- s. 849.086(13)(a): 5 percent; before July 1, 2026 8 percent. -/
def Own.cardroomTax (receipts period : Int) : Int := roundHalfUp (receipts * line period [5, 8]) 100
/-- s. 849.086(13)(b): "15 percent of the admission charge ... or 10 cents, whichever is greater, is imposed on each person"; "only if a separate admission fee is charged". The law rounds nothing, so the
month is rounded once. In 1/100 cent. -/
def Own.cardroomAdmission (people charge : Int) : Int := if charge = 0 then 0 else roundHalfUp (people * atLeast (15 * charge) (10 * 100)) 100
/-- s. 849.086(5)(e): "$1,000 for each table". -/
def Own.cardroomTables (tables : Int) : Int := 100000 * tables

/-! ## Vehicles, aircraft, asphalt, tanks, parking -/

/-- s. 681.117(1): "A $2 fee". -/
def Own.vehicleWarranty (vehicles : Int) : Int := 200 * vehicles
/-- s. 212.0601(1): "$27 for each dealer license plate". -/
def Own.dealerPlates (plates : Int) : Int := 2700 * plates
/-- s. 212.0597: the sales tax and surtax, "limited to $300". A share in an aircraft is not one item for the $5,000 limit here; the $300 are reached before it matters. -/
def Own.fractionalAircraft (price surtaxRate : Int) : Int := upTo (FloridaSales.Own.salesTax price surtaxRate 0) 30000
/-- s. 212.06(1)(c): 6 percent and the surtax on ingredients and transport; 1.: an indexed $1.19 a ton from July 2026, $1.16 before (TIP 26A01-02), not for public works. -/
def Own.asphalt (ingredients transport surtaxRate tonHundredths period publicWorks : Int) : Int :=
  let perTon := if Yes publicWorks then 0 else line period [119, 116]
  roundHalfUp ((ingredients + transport) * (6000 + surtaxRate) + 1000 * (tonHundredths * perTon)) 100000
/-- s. 202.28(1): 0.75 percent of the tax; s. 202.22(6)(b)1.: 0.25 percent without an approved database. -/
def Own.dealerAllowance (tax method : Int) : Int := roundHalfUp (tax * line method [75, 25]) 10000
/-- s. 376.303(1)(b)2.: $50 for a new tank, $25 for a replaced one, $25 yearly renewal, $20 more for a late payment. -/
def Own.storageTanks (new replaced renewed late : Int) : Int := 5000 * new + 2500 * replaced + 2500 * renewed + 2000 * late
/-- s. 166.271(1): "a discretionary per vehicle surcharge of up to 15 percent of the amount charged". Rate in 1/1000 percent. -/
def Own.parkingSurcharge (charge cityRate : Int) : Int := percentOf charge (upTo cityRate 15000)

/-! ## Proofs -/

theorem pollutants_fixed : Fixes pollutants.rule Own.pollutants := by inputs q p; each_choice p <;> law [Own.pollutants]
theorem waterQuality_fixed : Fixes waterQuality Own.waterQuality := by inputs q p l; each_choice p <;> each_choice l <;> law [Own.waterQuality]
theorem inland_fixed : Fixes inland Own.inland := by
  inputs b f d; unfold Own.inland; dsimp only
  rw [halfUp_eq (by decide)]; refine finer 10000 (h := ?_); each_choice d <;> settle <;> omega
theorem perchloroethylene_fixed : Fixes perchloroethylene Own.perchloroethylene := by inputs g; law [Own.perchloroethylene]
theorem oilValue_fixed : Fixes oilValue.rule Own.oil := by inputs v k; each_choice k <;> law [Own.oil]
theorem tieredOil_fixed : Fixes tieredOil Own.tieredOil := by
  inputs b p; plain [Own.tieredOil]; refine finer 1000 (h := ?_); omega
theorem gasProduction_fixed : Fixes gasProduction.rule Own.gas := by inputs q p; each_choice p <;> law [Own.gas]
theorem sulfurProduction_fixed : Fixes sulfurProduction.rule Own.sulfur := by inputs q p; each_choice p <;> law [Own.sulfur]
theorem solidMinerals_fixed : Fixes solidMinerals.rule Own.solidMinerals := by inputs v; law [Own.solidMinerals]
theorem mineralTons_fixed : Fixes mineralTons.rule Own.mineralTons := by inputs q m; each_choice m <;> law [Own.mineralTons]
theorem lakeBelt_fixed : Fixes lakeBelt Own.lakeBelt := by inputs q; law [Own.lakeBelt]

theorem evergladesFarm_fixed : Fixes evergladesFarm Own.evergladesFarm := by inputs a n; each_choice n <;> law [Own.evergladesFarm]
theorem basinFarm_fixed : Fixes basinFarm Own.basinFarm := by inputs a; law [Own.basinFarm]
theorem citrus_fixed : Fixes citrus Own.citrus := by inputs b f u; each_choice f <;> each_choice u <;> law [Own.citrus, Own.citrusRate]
theorem citrusWeight_fixed : Fixes citrusWeight Own.citrusWeight := by inputs p f u; each_choice f <;> each_choice u <;> law [Own.citrusWeight, Own.citrusRate]

theorem premiumTax_fixed : Fixes premiumTax.rule Own.premiumTax := by inputs p k; each_choice k <;> law [Own.premiumTax]
theorem salaryCredit_fixed : Fixes salaryCredit Own.salaryCredit := by inputs s p c i; law [Own.salaryCredit]
theorem premiumNet_fixed : Fixes premiumNet Own.premiumNet := by inputs p a c i s u; law [Own.premiumNet]
theorem firePart_fixed : Fixes firePart.rule Own.firePart := by
  inputs p k; rw [halfUp_eq (by decide)]; refine finer 1000 (h := ?_); each_choice k <;> decide
theorem fireMarshal_fixed : Fixes fireMarshal.rule Own.fireMarshal := by inputs p; law [Own.fireMarshal]
theorem fireCommercial_fixed : Fixes fireCommercial.rule Own.fireCommercial := by inputs p; law [Own.fireCommercial]
theorem cityFireTax_fixed : Fixes cityFireTax Own.firefighters := by inputs p c; law [Own.firefighters]
theorem cityPoliceTax_fixed : Fixes cityPoliceTax Own.police := by inputs p c; law [Own.police]
theorem compAdministration_fixed : Fixes compAdministration.rule Own.compAdministration := by inputs p y; each_choice y <;> law [Own.compAdministration]
theorem compDisability_fixed : Fixes compDisability.rule Own.compDisability := by inputs p y; each_choice y <;> law [Own.compDisability]

theorem cigarettes_fixed : Fixes cigarettes Own.cigarettes := by
  inputs p n k; unfold Own.cigarettes; dsimp only
  rw [halfUp_eq (by decide)]
  have e : (if k = 3 then n else if n ≤ 10 then 10 else if n ≤ 20 then 20 else n) = (if k = 3 then n else if n ≤ 10 then 10 else if n ≤ 20 then 20 else n) := rfl
  refine finer 100 (h := ?_); each_choice k <;> decide
theorem stampDiscount_fixed : Fixes stampDiscount Own.stampDiscount := by inputs p; law [Own.stampDiscount]
theorem tobaccoProducts_fixed : Fixes tobaccoProducts Own.tobaccoProducts := by inputs p; law [Own.tobaccoProducts]
theorem beverages_fixed : Fixes beverages Own.beverages := by
  inputs q m k s; unfold Own.beverages; dsimp only
  rw [halfUp_eq (by decide)]; congr 1
  · congr 2
    each_choice k <;> settle <;> omega
theorem beerContainer_fixed : Fixes beerContainer Own.beerContainers := by inputs n o; law [Own.beerContainers]
theorem beerMetric_fixed : Fixes beerMetric Own.beerMetric := by
  inputs n m; plain [Own.beerMetric]; rw [show m * 8 * 26417 = 8 * 26417 * m by omega, Int.mul_comm 6]
theorem distributorAllowance_fixed : Fixes distributorAllowance.rule Own.distributorAllowance := by inputs t p; each_choice p <;> law [Own.distributorAllowance]
theorem breakage_fixed : Fixes breakage.rule Own.breakage := by inputs t p; each_choice p <;> law [Own.breakage]

theorem slotTax_fixed : Fixes slotTax.rule Own.slotTax := by inputs r p; each_choice p <;> law [Own.slotTax]
theorem slotFees_fixed : Fixes slotFees Own.slotFees := by inputs e; law [Own.slotFees]
theorem slotShare_fixed : Fixes slotShare Own.slotShare := by
  inputs b y n; rw [halfUp_eq (by omega), Own.slotShare, excess_eq]
theorem cardroomTax_fixed : Fixes cardroomTax.rule Own.cardroomTax := by inputs r p; each_choice p <;> law [Own.cardroomTax]
theorem cardroomAdmission_fixed : Fixes cardroomAdmission Own.cardroomAdmission := by
  inputs n c; plain [Own.cardroomAdmission]
  rw [show c * (15000 * 100 / 100000) = 15 * c by omega]
theorem cardroomTables_fixed : Fixes cardroomTables Own.cardroomTables := by inputs n; law [Own.cardroomTables]

theorem vehicleWarranty_fixed : Fixes vehicleWarranty Own.vehicleWarranty := by inputs n; law [Own.vehicleWarranty]
theorem dealerPlates_fixed : Fixes dealerPlates Own.dealerPlates := by inputs n; law [Own.dealerPlates]
theorem fractionalAircraft_fixed : Fixes fractionalAircraft Own.fractionalAircraft := by
  inputs p r keeping salesTax; known FloridaSales.salesTax_fixed; plain [Own.fractionalAircraft]
theorem asphalt_fixed : Fixes asphalt Own.asphalt := by
  inputs i t r n p w; each_choice p <;> each_choice w <;> law [Own.asphalt]
theorem dealerAllowance_fixed : Fixes dealerAllowance.rule Own.dealerAllowance := by inputs t m; each_choice m <;> law [Own.dealerAllowance]
theorem storageTanks_fixed : Fixes storageTanks Own.storageTanks := by inputs a b c d; law [Own.storageTanks]
theorem miamiParking_fixed : Fixes miamiParking Own.parkingSurcharge := by inputs c r; plain [Own.parkingSurcharge]

end Agreement.FloridaIndustry
