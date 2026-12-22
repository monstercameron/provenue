import Agreement.Basic
import TaxKernel.Federal.Excise
/-! Federal excise taxes: our own restatement of the Code and the yearly notices, in plain numbers for 2026. Quantities called hundredths are hundredths of a ton or pound. -/
namespace Agreement.FederalExcise
open TaxKernel TaxKernel.Federal Spec

/-! ## Fuel and highway -/

/-- Tenths of a cent a gallon. IRC 4081(a)(2): gasoline 18.3 cents, diesel 24.3, emulsion 19.7 (D), each "increased by 0.1 cent"; dyed fuel 0.1; 4041(a)(1)(C)(iii): intercity buses 7.3. -/
def Own.highwayFuel (gallons fuel : Int) : Int := roundHalfUp (gallons * line fuel [184, 244, 198, 1, 73]) 10
/-- Tenths of a cent a gallon. IRC 4081(a)(2): aviation gasoline 19.3, kerosene put directly into the tank of an aircraft 21.8 or, for a registered airline, 4.3, each and 0.1 more; nontaxable use
0.1; 4043(b): fractional ownership 14.1; (a)(2)(A)(iii): any other kerosene 24.3 and 0.1. -/
def Own.aviationFuel (gallons fuel : Int) : Int := roundHalfUp (gallons * line fuel [194, 219, 44, 1, 141, 244]) 10
/-- IRC 4041(a)(2), (3) and Form 720 instructions: one gallon equivalent is 1.353 gallons or 5.75 pounds of LPG, 123.57 cubic feet or 5.66 pounds of CNG, 1.71 gallons or 6.06 pounds of LNG. -/
def Own.equivalents (quantity measure : Int) : Int := roundHalfUp (1000 * quantity) (line measure [1353, 5750, 123570, 5660, 1710, 6060])
/-- Hundredths of a cent for each equivalent. IRC 4041(a)(2)(B), (3)(A): LPG 18.3 cents, CNG 18.3, LNG 24.3; other fuels at the gasoline rate 18.3 or, for liquids from coal or biomass, 24.3;
(m)(1)(A): alcohol from natural gas 9.15 without and 11.3 with ethanol; the last four with the 0.1 cent of (d)(1), which leaves out LPG, LNG and compressed gas. (d)(5): the exemptions for farms,
off-highway business use, States and schools do not reach that 0.1 cent, but exports and vessels in foreign or possession trade are free of both. Only (a)(3)(B) exempts the bus use here. -/
def Own.alternativeFuel (equivalents fuel use : Int) : Int :=
  roundHalfUp (equivalents * (if use = 3 ∨ (use = 2 ∧ fuel = 1) then 0 else
    if use = 1 then line fuel [0, 0, 0, 10, 10, 10, 10] else line fuel [1830, 1830, 2430, 1840, 2440, 925, 1140])) 100
/-- IRC 4042(b)(2): 29 cents a gallon, and 0.1 cent if the tank fund tax was not yet paid. -/
def Own.waterway (gallons notYetPaid : Int) : Int := roundHalfUp (gallons * line notYetPaid [290, 291]) 10
/-- IRC 4481(a): "At least 55,000 pounds, but not over 75,000 pounds": "$100 per year plus $22 for each 1,000 pounds (or fraction thereof) in excess of 55,000 pounds"; "Over 75,000 pounds": $550. -/
def Own.heavyVehicle (weight : Int) : Int :=
  if weight < 55000 then 0 else if weight > 75000 then 55000 else 10000 + 2200 * roundUp (weight - 55000) 1000
/-- IRC 4481(c)(1): in proportion to the months left "from the first day of the month"; (2): if sold, destroyed or stolen only "to and including the last day of the month" of it. 4483(e): "reduced
by 25 percent" for logging. The table of Form 2290 drops the fraction of a cent there. 4483(d)(1), (2), (5) and 26 CFR 41.4483-3(a): no tax while it is suspended because the vehicle is expected to
be used for "5,000 or fewer miles", 7,500 for a farm vehicle, and is not used for more. 4481(d): what was already paid for these months is not owed again. -/
def Own.heavyVehicleUse (weight months logging expectedMiles actualMiles farm suspended monthsAfterSale paid : Int) : Int :=
  let miles := if Yes farm then 7500 else 5000
  let regular := roundHalfUp (Own.heavyVehicle weight * excess months monthsAfterSale) 12
  let tax := if Yes logging then cutOff (75 * regular) 100 else regular
  if Yes suspended ∧ expectedMiles ≤ miles ∧ actualMiles ≤ miles then 0 else excess tax paid
/-- IRC 4051(a)(1): 12 percent of the price; 4052(b)(4) and Pub. 510: a manufacturer who sells at retail adds "the presumed markup percentage", 4 percent for trucks and tractors; 4051(d): the tax
of 4071 on its tires is a credit. -/
def Own.truckSale (price tireTax markup : Int) : Int :=
  excess (roundHalfUp (12 * (price * if Yes markup then 104 else 100)) (100 * 100)) tireTax
/-- IRC 4051(b)(1): 12 percent of parts and installation; (b)(2)(B): not if the total "does not exceed $1,000". -/
def Own.truckParts (total : Int) : Int := if total > 100000 then roundHalfUp (12 * total) 100 else 0
/-- IRC 4071(a): "9.45 cents (4.725 cents in the case of a biasply tire or super single tire) for each 10 pounds" of rated load over 3,500 pounds. In 1/1000 cent. -/
def Own.tires (tires ratedLoad kind : Int) : Int := roundHalfUp (tires * excess ratedLoad 3500 * line kind [9450, 4725]) (10 * 1000)
/-- IRC 4064(a), the table. Fuel economy in tenths of a mile per gallon. -/
def Own.gasGuzzler (mpgTenths : Int) : Int :=
  if mpgTenths ≥ 225 then 0 else if mpgTenths ≥ 215 then 100000 else if mpgTenths ≥ 205 then 130000 else if mpgTenths ≥ 195 then 170000
  else if mpgTenths ≥ 185 then 210000 else if mpgTenths ≥ 175 then 260000 else if mpgTenths ≥ 165 then 300000 else if mpgTenths ≥ 155 then 370000
  else if mpgTenths ≥ 145 then 450000 else if mpgTenths ≥ 135 then 540000 else if mpgTenths ≥ 125 then 640000 else 770000

/-! ## Air travel and services -/

/-- IRC 4261(a): "7.5 percent of the amount so paid"; (b): $5.30 for each domestic segment in 2026, $5.50 in 2027 (Rev. Proc. 2026-35 sec. 3.48). (e)(4)(C): "the beginning of the domestic segment"
decides the year; (D): if the amount is paid "during a calendar year for a domestic segment beginning in a later calendar year", the rate is that of the year of payment. -/
def Own.airTicket (fare segments paidIn beginsIn : Int) : Int :=
  let year := if beginsIn > paidIn then paidIn else beginsIn
  roundHalfUp (75 * fare) 1000 + line year [530, 550] * segments
/-- IRC 4261(c), Rev. Proc. 2025-32 sec. 4.44: $23.40; departures to and from Alaska and Hawaii $11.70. For 2027 Rev. Proc. 2026-35 sec. 3.48: $24.10 and $12.10. -/
def Own.airInternational (trips route year : Int) : Int := trips * if year = 0 then line route [2340, 1170] else line route [2410, 1210]
/-- IRC 4271(a): "6.25 percent". -/
def Own.airCargo (paid : Int) : Int := roundHalfUp paid 16
/-- IRC 4251(b)(2): "3 percent". -/
def Own.telephone (billed : Int) : Int := roundHalfUp (3 * billed) 100
/-- IRC 5000B(a): "10 percent of the amount paid". -/
def Own.tanning (paid : Int) : Int := roundHalfUp paid 10
/-- 26 CFR 49.5000B-1(d)(1): a total without a separate tax includes it, so the price is 10/11 of the total. -/
def Own.tanningIncluded (total : Int) : Int := total - roundHalfUp (10 * total) 11

/-! ## Producers and importers -/

/-- IRC 4121(b): $1.10 a ton underground, $.55 surface, not more than "4.4 percent" of the price. -/
def Own.coal (tonHundredths price mine : Int) : Int := upTo (roundHalfUp (tonHundredths * line mine [110, 55]) 100) (roundHalfUp (44 * price) 1000)
/-- IRC 4131(b)(1): "75 cents per dose of any taxable vaccine"; (2): for a combination the sum. -/
def Own.vaccine (doses vaccines : Int) : Int := 75 * (doses * vaccines)
/-- IRC 4611(c)(2)(A) for 2026 and 2027: 18 cents a barrel; 4612(a)(8), (9): 42 gallons, a part of a barrel in proportion; (b): not if "a prior tax imposed by such section has been imposed". -/
def Own.petroleum (barrels gallons taxedBefore year : Int) : Int := if Yes taxedBefore then 0 else roundHalfUp (line year [18,18] * (42 * barrels + gallons)) 42
/-- IRC 4662(b)(1)–(10), (c)(2) and (e)(1). Each use names the rows it can exempt.
The export, coal and inventory exceptions do not specify a list of chemicals. -/
def Own.exempt (c u : Int) : Bool :=
  decide (u ∈ [4,6,7] ∨ (u ∈ [1,11] ∧ c ∈ [0,1,2,3,4,5,6,7,8,9,10]) ∨
    (u ∈ [2,3] ∧ c ∈ [41,40,11,6]) ∨ (u = 5 ∧ c ∈ [20,24,32]) ∨ (u = 8 ∧ c = 40) ∨
    (u = 9 ∧ c ∈ [16,25,26,27,30,36,37]) ∨ (u = 10 ∧ c = 10) ∨ (u = 12 ∧ c ∈ [6,2]))

/-- IRC 4661(b) in cents per ton. -/
def Own.chemicalAmount (tonHundredths chemical : Int) : Int :=
  roundHalfUp (tonHundredths * line chemical [974, 974, 974, 974, 974, 974, 688, 974, 974, 974, 974, 528, 890, 750, 890, 682, 460, 890, 890, 540, 890, 304, 338, 374, 890, 374, 718, 794, 58, 846, 828,
    890, 890, 890, 570, 424, 444, 380, 44, 56, 52, 48]) 100
def Own.chemicals (tonHundredths chemical use : Int) : Int :=
  if Own.exempt chemical use then 0 else Own.chemicalAmount tonHundredths chemical
/-- IRC 4681(b)(1)(B): "$5.35 increased by 45 cents for each year after 1995", times the ozone-depletion factor of 4682(b), here in tenths. -/
def Own.ozone (poundHundredths chemical year : Int) : Int :=
  roundHalfUp (poundHundredths * (535 + 45 * (year - 1995)) * line chemical [10, 10, 8, 10, 6, 30, 100, 60, 11, 1, 10]) (100 * 10)
/-- Form 6627 instructions, Part V: 1 percent of the entry value. -/
def Own.ozoneProduct (value : Int) : Int := roundHalfUp value 100
/-- IRC 4161(a)(1) fishing equipment 10 percent, (a)(2) electric motors 3, (a)(3) tackle boxes 3, (b)(1) bows, their parts, quivers and points 11. -/
def Own.sport (price article : Int) : Int := roundHalfUp (price * line article [10, 3, 3, 11, 11]) 100
/-- IRC 4161(a)(1)(B): on one rod or pole the 10 percent "shall not exceed $10". 26 CFR 301.6313-1: "Fractional parts of a cent shall not be disregarded in the computation of taxes", so the sale is
rounded once. -/
def Own.fishingRods (price rods : Int) : Int := roundHalfUp (rods * upTo price 10000) 10
/-- Rev. Proc. 2025-32 sec. 4.43: "$0.65 per shaft" for 2026; Rev. Proc. 2026-35 sec. 3.47: "$0.67 per shaft" for 2027. -/
def Own.arrowShafts (shafts year : Int) : Int := line year [65, 67] * shafts
/-- IRC 4181: pistols and revolvers 10 percent; other firearms, shells and cartridges 11 percent. 4182(b): none if "purchased with funds appropriated for the military department"; (c): none on a
"pistol, revolver, or firearm" of a person who makes and imports "less than an aggregate of 50 of such articles during the calendar year". Ammunition is not such an article. -/
def Own.guns (price article madeThisYear military : Int) : Int :=
  if Yes military ∨ (article ≠ 2 ∧ madeThisYear < 50) then 0 else roundHalfUp (price * line article [10, 11, 11]) 100
/-- IRC 5811(a), 5821(a): $200 for each machinegun or destructive device transferred or made, $0 for any other firearm. -/
def Own.nfa (count event : Int) : Int := count * line event [20000, 0, 20000, 0]
/-- IRC 5801(a): importers and manufacturers $1,000 a year, (b) small ones $500, dealers $500. -/
def Own.nfaYear (places business : Int) : Int := places * line business [100000, 50000, 50000]

/-! ## Transport, insurance, money, wagers -/

/-- IRC 4471(a): "$3 per passenger". -/
def Own.shipPassengers (passengers _voyage : Int) : Int := 300 * passengers
/-- IRC 4461(b): "0.125 percent of the value". -/
def Own.harbor (value : Int) : Int := roundHalfUp value 800
/-- IRC 4371: 4 cents (casualty), 1 cent (life, sickness, accident, annuity), 1 cent (reinsurance) "on each dollar, or fractional part thereof, of the premium". -/
def Own.foreignInsurance (premium kind : Int) : Int := roundUp premium 100 * line kind [4, 1, 1]
/-- IRC 4701(a): 1 percent of the principal "multiplied by" the calendar years, or parts of one, to maturity. -/
def Own.bearerBond (principal years : Int) : Int := roundHalfUp (principal * years) 100
/-- IRC 4475(a): "1 percent of the amount of such transfer"; (c): "only" if the sender provides "cash, a money order, a cashier's check, or any other similar physical instrument". -/
def Own.remittance (amount funding : Int) : Int := if funding = 0 then roundHalfUp amount 100 else 0
/-- IRC 4401(a): 0.25 percent of a wager authorized by the State, 2 percent of any other. -/
def Own.wagers (wagers legality : Int) : Int := roundHalfUp (wagers * line legality [25, 200]) 10000
/-- IRC 4411: $500 a year for each person, $50 if all wagers are authorized; 4901(b): in the first year in proportion to the months. The table of Form 11-C drops fractions of a cent. -/
def Own.wagerPersons (persons months legality : Int) : Int := persons * cutOff (months * line legality [5000, 50000]) 12

/-! ## Proofs -/

theorem highwayFuel_fixed : Fixes highwayFuel.rule Own.highwayFuel := by inputs g f; each_choice f <;> law [Own.highwayFuel]
theorem aviationFuel_fixed : Fixes aviationFuel.rule Own.aviationFuel := by inputs g f; each_choice f <;> law [Own.aviationFuel]
theorem equivalents_fixed : Fixes equivalents Own.equivalents := by inputs q m; each_choice m <;> law [Own.equivalents]
theorem alternativeFuel_fixed : Fixes alternativeTax Own.alternativeFuel := by
  inputs g f u
  rw [Own.alternativeFuel, halfUp_eq (by decide)]
  refine finer 100 (h := ?_)
  each_choice u <;> each_choice f <;> decide
theorem waterway_fixed : Fixes waterway.rule Own.waterway := by inputs g t; each_choice t <;> law [Own.waterway]
theorem heavyAnnual_fixed : Fixes heavyAnnual Own.heavyVehicle := by inputs w; law [Own.heavyVehicle]
theorem heavyUse_fixed : Fixes heavyUse Own.heavyVehicleUse := by
  inputs w m l e a g s x p keeping heavyAnnual
  known heavyAnnual_fixed
  unfold Own.heavyVehicleUse; rounding
  rw [show (if x = 0 then m else max 0 (m - x)) = excess m x by unfold excess; split <;> omega]
  have h1 : 0 ≤ Own.heavyVehicle w := by unfold Own.heavyVehicle roundUp; repeat' split
                                         all_goals omega
  have h2 : 0 ≤ Own.heavyVehicle w * excess m x := Int.mul_nonneg h1 (by unfold excess; split <;> omega)
  have h3 : 0 ≤ roundHalfUp (Own.heavyVehicle w * excess m x) 12 := by unfold roundHalfUp; omega
  generalize roundHalfUp (Own.heavyVehicle w * excess m x) 12 = r at *
  clear h1 h2
  each_choice l <;> each_choice g <;> each_choice s <;> law
theorem truckSale_fixed : Fixes truckSale Own.truckSale := by 
  inputs p t m
  plain [Own.truckSale]
  each_choice m <;> settle
  · rw [round_scale (n := p * 12000) (d := 100000) (n' := 12 * (p * 100)) (d' := 100 * 100) (by decide) (by decide) (by omega)]
  · rw [show (12000 * (100000 + 4000) / 100000 : Int) = 12480 from rfl, round_scale (n := p * 12480) (d := 100000) (n' := 12 * (p * 104)) (d' := 100 * 100) (by decide) (by decide) (by omega)]
theorem truckParts_fixed : Fixes truckParts Own.truckParts := by inputs t; law [Own.truckParts]
theorem tires_fixed : Fixes tires Own.tires := by inputs n r k; each_choice k <;> fraction [Own.tires]
theorem guzzler_fixed : Fixes guzzler Own.gasGuzzler := by inputs m; law [Own.gasGuzzler]

theorem airTicket_fixed : Fixes airTicket Own.airTicket := by inputs f s y z; each_choice y <;> each_choice z <;> law [Own.airTicket]
theorem airInternational_fixed : Fixes airInternational Own.airInternational := by inputs t r y; each_choice y <;> each_choice r <;> law [Own.airInternational]
theorem airCargo_fixed : Fixes airCargo.rule Own.airCargo := by inputs x; law [Own.airCargo]
theorem phone_fixed : Fixes phone.rule Own.telephone := by inputs x; law [Own.telephone]
theorem tanning_fixed : Fixes tanning.rule Own.tanning := by inputs x; law [Own.tanning]
theorem tanningIncluded_fixed : Fixes tanningIncluded Own.tanningIncluded := by inputs x; law [Own.tanningIncluded]

theorem coal_fixed : Fixes coal Own.coal := by inputs t p m; each_choice m <;> law [Own.coal]
theorem vaccine_fixed : Fixes vaccine Own.vaccine := by inputs d v; law [Own.vaccine]
theorem petroleum_fixed : Fixes petroleum Own.petroleum := by inputs b g t y; each_choice y <;> each_choice t <;> law [Own.petroleum]
private theorem uses : ∀ c ∈ List.range 42, ∀ u ∈ List.range 13,
    chemicalRelief c u = 1 ↔ Own.exempt c u = true := by decide +kernel

theorem chemicals_fixed : Fixes chemicalTax Own.chemicals := by
  have chemical_amount : Fixes chemicals.rule Own.chemicalAmount := by
    inputs t c
    rw [Own.chemicalAmount, halfUp_eq (by decide)]
    refine finer 10000 (h := ?_)
    each_choice c <;> decide
  apply fixes
  intro t ht ht' c hc hc' u hu hu'
  change chemicalTax.run [t,c,u] = Own.chemicals t c u
  change 0 ≤ c at hc
  change c ≤ 41 at hc'
  change 0 ≤ u at hu
  change u ≤ 12 at hu'
  have h := uses c.toNat (List.mem_range.2 (by omega)) u.toNat (List.mem_range.2 (by omega))
  rw [show (c.toNat : Int) = c by omega, show (u.toNat : Int) = u by omega] at h
  simp only [chemicalTax_eval, Own.chemicals, h]
  split
  · rfl
  · exact chemical_amount.at t ht ht' c hc hc'
theorem ozone_fixed : Fixes ozone Own.ozone := by inputs p c y; each_choice c <;> fraction [Own.ozone]
theorem ozoneProduct_fixed : Fixes ozoneProduct.rule Own.ozoneProduct := by inputs x; law [Own.ozoneProduct]
theorem sport_fixed : Fixes sport.rule Own.sport := by inputs p a; each_choice a <;> law [Own.sport]
theorem rod_fixed : Fixes rod Own.fishingRods := by
  inputs p n; rounding; refine round_scale (by decide) (by decide) ?_
  rw [show min (p * 10000) (1000 * 100000) = 10000 * upTo p 10000 by unfold upTo; omega]; grind
theorem arrowShaft_fixed : Fixes arrowShaft Own.arrowShafts := by inputs n y; each_choice y <;> law [Own.arrowShafts]
theorem guns_fixed : Fixes guns Own.guns := by inputs p a n m; each_choice m <;> each_choice a <;> law [Own.guns]
theorem nfa_fixed : Fixes nfa.rule Own.nfa := by inputs n e; each_choice e <;> law [Own.nfa]
theorem nfaYear_fixed : Fixes nfaYear.rule Own.nfaYear := by inputs n b; each_choice b <;> law [Own.nfaYear]

theorem ship_fixed : Fixes ship Own.shipPassengers := by inputs n v; law [Own.shipPassengers]
theorem harbor_fixed : Fixes harbor.rule Own.harbor := by inputs x; law [Own.harbor]
theorem foreignInsurance_fixed : Fixes foreignInsurance Own.foreignInsurance := by inputs p k; each_choice k <;> law [Own.foreignInsurance]
theorem bearer_fixed : Fixes bearer Own.bearerBond := by inputs p y; law [Own.bearerBond]
theorem remittance_fixed : Fixes remittance Own.remittance := by inputs x k; each_choice k <;> law [Own.remittance]
theorem wager_fixed : Fixes wager.rule Own.wagers := by inputs w l; each_choice l <;> law [Own.wagers]
theorem betting_fixed : Fixes betting Own.wagerPersons := by
  inputs p m l; each_choice l <;> settle <;> simp only [Own.wagerPersons, cutOff] <;> settle <;> grind

end Agreement.FederalExcise
