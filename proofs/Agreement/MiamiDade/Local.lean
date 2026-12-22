import Agreement.Florida.Sales
import TaxKernel.MiamiDade.Local
/-! Local taxes and fees in Miami-Dade County: our own restatement in plain numbers. The tables were copied by a script from the archived tables of the Department of Revenue, not from the rules. -/
namespace Agreement.MiamiDadeLocal
open TaxKernel TaxKernel.Florida TaxKernel.MiamiDade Spec
open FloridaSales (Own.salesTax salesTax_eq)

/-- A whole percentage of an amount, to the nearest cent. -/
def percent (amount rate : Int) : Int := roundHalfUp (amount * rate) 100

/-! Places: 0 elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside. These three cities have resort taxes of their own (chapter 67-930, Laws of Florida). -/

/-- s. 125.0104(3)(c), (b): a tourist development tax of 2 percent, not in a city that levies its own resort tax. -/
def Own.tourist (rent place : Int) : Int := if place = 0 then percent rent 2 else 0
/-- s. 125.0104(3)(l): 1 percent for the professional sports facility, on the same rooms. -/
def Own.sports (rent place : Int) : Int := if place = 0 then percent rent 1 else 0
/-- s. 212.0305(4)(b)1.: "at the rate of 3 percent of the total consideration charged"; not in Bal Harbour and Surfside. -/
def Own.convention (rent place : Int) : Int := if place = 2 ∨ place = 3 then 0 else percent rent 3
/-- Miami Beach, Bal Harbour (s. 18-29) and Surfside (s. 70-109) each levy four percent on rooms and two percent on food and drink. In all three cities the tax "shall not apply to sales which are
less than fifty cents" (Surfside Charter art. 69-A; Miami Beach resort tax notice; Bal Harbour packet, exemption a). -/
def Own.resortRooms (rent : Int) : Int := if rent < 50 then 0 else percent rent 4
def Own.resortFood (sales : Int) : Int := if sales < 50 then 0 else percent sales 2
/-- The county's three taxes and the city's resort tax, each with its own rounding. -/
def Own.localRoomTaxes (rent place : Int) : Int :=
  Own.tourist rent place + Own.sports rent place + Own.convention rent place + (if place = 0 then 0 else Own.resortRooms rent)
/-- s. 212.05(1)(a) and Form DR-15DSS: 6 percent, and 1 percent for Miami-Dade. -/
def Own.salesTaxHere (price singleItem : Int) : Int := Own.salesTax price 1000 singleItem
/-- State tax with the county surtax on the whole rent, and the local taxes. -/
def Own.allRoomTaxes (rent place : Int) : Int := Own.salesTaxHere rent 0 + Own.localRoomTaxes rent place

/-- s. 212.0306(1)(b): "1 percent on the sale of food, beverages, or alcoholic beverages"; (2)(a)1.: an establishment with "gross annual revenues of $400,000 or less in the previous
calendar year" is exempt; 2.: a change of status counts from "the following February 1", so in January the old status holds; 3.: a new establishment "must collect the tax ... for 45 days", then it "may
cease" if the projection is $400,000 or less; (2)(d): sales in resort tax cities are exempt.
Periods: 0 from February, 1 January and exempt before, 2 January and collecting before, 3 the first 45 days, 4 later and exempt by the projection, 5 later and still collecting. -/
def Own.homeless (sales lastYearRevenue place period : Int) : Int :=
  let exempt := (period = 0 ∧ lastYearRevenue ≤ 40000000) ∨ period = 1 ∨ period = 4
  if exempt ∨ place ≠ 0 then 0 else percent sales 1
/-- s. 212.0306(2)(a)3.: the revenue of the first 45 days, divided by 45 and multiplied by 365, is compared with $400,000. No rounding: both sides are multiplied by 45. -/
def Own.mustContinue (first45Days : Int) : Int := if 365 * first45Days ≤ 45 * 40000000 then 0 else 1
/-- s. 212.0306(1)(a): "2 percent on the sale of food, beverages, or alcoholic beverages in hotels and motels only"; (2)(d). -/
def Own.hotelFood (sales place : Int) : Int := if place = 0 then percent sales 2 else 0

/-- County Code s. 29-51.4 as printed in the FY 2024-25 budget ordinance: "three (3) percent of the first one thousand dollars", "one percent of all amounts in excess". One rounding. -/
def Own.dealerCredit (taxDue : Int) : Int := roundHalfUp (3 * upTo taxDue 100000 + excess taxDue 100000) 100
/-- Surfside s. 70-115: "two percent of the amount due", "not to exceed $50.00 per monthly remittance". -/
def Own.surfsideCredit (taxDue : Int) : Int := upTo (percent taxDue 2) 5000
/-- Bal Harbour packet, item 5: "two percent (2%) of the amount of tax". -/
def Own.balHarbourCredit (taxDue : Int) : Int := percent taxDue 2

/-- Surfside s. 70-117(a), (b); Bal Harbour s. 18-38 and packet item 7: ten percent of the tax, and "a second delinquency penalty of ten percent of the amount of the tax" after 30 more days. -/
def Own.resortPenalty (tax lateness : Int) : Int :=
  let first := if lateness ≥ 1 then percent tax 10 else 0
  let second := if lateness ≥ 2 then percent tax 10 else 0
  first + second
/-- "one percent per month or fraction thereof, on the amount of the tax, exclusive of penalties". -/
def Own.resortInterest (tax months : Int) : Int := percent tax months
/-- "a penalty of 25 percent of the amount of the tax shall be added". -/
def Own.resortFraud (tax : Int) : Int := percent tax 25

/-- Rule 12B-4.012: "60 cents on each $100, or portion thereof, of the total consideration". -/
def Own.deedTax (consideration : Int) : Int := 60 * roundUp consideration 10000
/-- s. 125.0167(1): "a surtax of 45 cents on each $100, or portion thereof". -/
def Own.deedSurtax (consideration : Int) : Int := 45 * roundUp consideration 10000
/-- s. 201.031(1): the surtax does not apply to a deed for a single-family residence alone. -/
def Own.deed (consideration onlyHome : Int) : Int := Own.deedTax consideration + (if Yes onlyHome then 0 else Own.deedSurtax consideration)

/-- 2026 Fuel Tax Rates, Exhibit B: $0.01, $0.06 and $0.03 on gasoline, together 10 cents a gallon; ss. 336.021(6), 336.025(9): 1 cent and 6 cents on diesel. -/
def Own.localFuel (hundredthGallons fuel : Int) : Int := roundHalfUp (hundredthGallons * line fuel [10, 7]) 100

/-- Municipal Public Service Tax Database, rows for electricity, in percent. Order: Unincorporated Miami-Dade, Aventura, Bal Harbour, Bay Harbor Islands, Biscayne Park, Coral Gables, Doral, El Portal, Florida City, Golden Beach, Hialeah, Hialeah Gardens, Homestead, Indian Creek, Key Biscayne, Medley, Miami, Miami Beach, Miami Gardens, Miami Lakes, Miami Shores, Miami Springs, North Bay Village, North Miami, North Miami Beach, Opa-Locka, Palmetto Bay, Pinecrest, South Miami, Sunny Isles Beach, Surfside, Sweetwater, Virginia Gardens, West Miami. -/
def Own.electric (charges place : Int) : Int := percent charges (line place
   [10, 10, 10, 10, 10, 10, 10, 10, 10, 8, 10, 10, 10, 0, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10])

/-- Municipal Public Service Tax Database, rows for water, in percent. Order: Unincorporated Miami-Dade, Aventura, Bal Harbour, Bay Harbor Islands, Biscayne Park, Coral Gables, Doral, El Portal, Florida City, Golden Beach, Hialeah, Hialeah Gardens, Homestead, Key Biscayne, Miami, Miami Beach, Miami Gardens, Miami Lakes, Miami Shores, Miami Springs, North Miami, North Miami Beach, Opa-Locka, Palmetto Bay, Pinecrest, South Miami, Sunny Isles Beach, Sweetwater, Virginia Gardens. -/
def Own.water (charges place : Int) : Int := percent charges (line place
   [10, 10, 0, 0, 10, 10, 10, 10, 0, 8, 10, 10, 10, 10, 10, 0, 10, 10, 10, 10, 0, 10, 10, 10, 10, 10, 10, 10, 10])

/-- Municipal Public Service Tax Database, rows for natural gas, in percent. Order: Unincorporated Miami-Dade, Aventura, Bal Harbour, Bay Harbor Islands, Biscayne Park, Coral Gables, Doral, El Portal, Florida City, Golden Beach, Hialeah, Hialeah Gardens, Homestead, Indian Creek, Key Biscayne, Medley, Miami, Miami Beach, Miami Gardens, Miami Lakes, Miami Shores, Miami Springs, North Bay Village, North Miami, North Miami Beach, Opa-Locka, Palmetto Bay, Pinecrest, South Miami, Sunny Isles Beach, Surfside, Sweetwater, Virginia Gardens, West Miami. -/
def Own.naturalGas (charges place : Int) : Int := percent charges (line place
   [10, 10, 10, 10, 10, 10, 10, 10, 10, 8, 10, 10, 10, 0, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10])

/-- Municipal Public Service Tax Database, rows for liquefied petroleum gas, in percent. Order: Unincorporated Miami-Dade, Aventura, Bal Harbour, Bay Harbor Islands, Biscayne Park, Coral Gables, Doral, El Portal, Florida City, Golden Beach, Hialeah, Hialeah Gardens, Homestead, Indian Creek, Key Biscayne, Medley, Miami Beach, Miami Gardens, Miami Lakes, Miami Shores, Miami Springs, North Bay Village, North Miami, North Miami Beach, Opa-Locka, Palmetto Bay, Pinecrest, South Miami, Sunny Isles Beach, Surfside, Sweetwater, Virginia Gardens, West Miami. -/
def Own.propane (charges place : Int) : Int := percent charges (line place
   [10, 10, 10, 10, 10, 10, 10, 0, 10, 8, 10, 10, 10, 0, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10])

/-- Municipal Public Service Tax Database, rows for manufactured gas, in percent. Order: Unincorporated Miami-Dade, Aventura, Bal Harbour, Bay Harbor Islands, Biscayne Park, Coral Gables, Doral, El Portal, Florida City, Golden Beach, Hialeah, Hialeah Gardens, Homestead, Indian Creek, Key Biscayne, Miami, Miami Beach, Miami Gardens, Miami Lakes, Miami Shores, Miami Springs, North Miami, North Miami Beach, Opa-Locka, Palmetto Bay, Pinecrest, South Miami, Sunny Isles Beach, Surfside, Sweetwater, Virginia Gardens, West Miami. -/
def Own.madeGas (charges place : Int) : Int := percent charges (line place
   [10, 10, 10, 10, 10, 10, 10, 0, 10, 8, 10, 10, 10, 0, 10, 10, 10, 10, 10, 10, 10, 10, 0, 10, 10, 10, 10, 10, 10, 10, 0, 10])

/-- Section 166.231(2) scales the 4-cent cap by the electricity rate divided by 10%. Every positive oil row here has 10% electricity (fuelOil_electricity). (4)(a): none on "fuel oil or
kerosene for use as an aircraft engine fuel or propellant or for use in internal combustion engines". Order: Unincorporated Miami-Dade, Aventura, Bal Harbour, Bay Harbor Islands, Biscayne Park, Coral Gables, El Portal, Florida City, Golden Beach, Hialeah, Homestead, Indian Creek, Key Biscayne, Medley, Miami, Miami Gardens, Miami Shores, Miami Springs, North Miami, North Miami Beach, Palmetto Bay, Pinecrest, Sunny Isles Beach, Surfside, Virginia Gardens, West Miami. -/
def Own.fuelOil (charges hundredthGallons place engineUse : Int) : Int :=
  if Yes engineUse then 0
  else upTo (percent charges (line place [10, 10, 10, 0, 10, 10, 0, 0, 0, 10, 10, 0, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 5, 10, 10])) (roundHalfUp (4 * hundredthGallons) 100)
/-- The rows that print "$.04/gal". -/
def Own.fuelOilGallons (hundredthGallons _place : Int) : Int := roundHalfUp (4 * hundredthGallons) 100

/-- TIP 25A19-02, last column (local rate with the 0.500% conversion rate), in thousandths of a percent. Order: Unincorporated Miami-Dade, Aventura, Bal Harbour, Bay Harbor Islands, Biscayne Park, Coral Gables, Cutler Bay, Doral, El Portal, Florida City, Golden Beach, Hialeah, Hialeah Gardens, Homestead, Indian Creek, Key Biscayne, Medley, Miami, Miami Beach, Miami Gardens, Miami Lakes, Miami Shores, Miami Springs, North Bay Village, North Miami, North Miami Beach, Opa-Locka, Palmetto Bay, Pinecrest, South Miami, Sunny Isles Beach, Surfside, Sweetwater, Virginia Gardens, West Miami. -/
def Own.communications (sales place _service : Int) : Int := percentOf sales (line place
   [5720, 5700, 5720, 5720, 5720, 5720, 5720, 5720, 6100, 5920, 2620, 6370, 5720, 5920, 1200, 5720, 6720, 5720,
    5720, 5720, 5720, 6220, 5720, 5400, 5720, 5720, 5720, 5720, 6020, 5720, 5720, 5720, 5720, 5720, 5720])

/-- Implementing Order 4-87: "$7.50 per month ... per Equivalent Residential Unit". Units in hundredths. -/
def Own.stormwater (hundredthUnits months : Int) : Int := roundHalfUp (750 * hundredthUnits * months) 100

/-- Implementing Order 4-110: $1.39 for water, $5.60 for sewer, $2.80 for sewer with a graywater system, for each gallon a day. Order: water and sewer, water, sewer, sewer with graywater,
water and sewer with graywater. -/
def Own.connection (gallonsPerDay service : Int) : Int := gallonsPerDay * line service [139 + 560, 139, 560, 280, 139 + 280]

theorem percent_of (x r k : Int) (h : r = 1000 * k) : halfUp.run [x * r, 100000] = percent x k := by rw [halfUp_eq (by decide)]; exact finer 1000 (h := h)

theorem touristTax_fixed : Fixes touristTax Own.tourist := by inputs r p; rw [percent_of r 2000 2 rfl]; rfl
theorem sportsTax_fixed : Fixes sportsTax Own.sports := by inputs r p; rw [percent_of r 1000 1 rfl]; rfl
theorem conventionTax_fixed : Fixes conventionTax Own.convention := by
  inputs r p; rw [percent_of r 3000 3 rfl]; unfold Own.convention; each_choice p <;> rfl
theorem not_below (x m y : Int) : (if m ≤ x then y else 0) = if x < m then 0 else y := by split <;> split <;> omega
theorem beachRooms_fixed : Fixes beachRooms.rule Own.resortRooms := by inputs r; rw [percent_of r 4000 4 rfl]; exact not_below _ _ _
theorem beachFood_fixed : Fixes beachFood.rule Own.resortFood := by inputs r; rw [percent_of r 2000 2 rfl]; exact not_below _ _ _
theorem balRooms_fixed : Fixes balRooms.rule Own.resortRooms := by inputs r; rw [percent_of r 4000 4 rfl]; exact not_below _ _ _
theorem balFood_fixed : Fixes balFood.rule Own.resortFood := by inputs r; rw [percent_of r 2000 2 rfl]; exact not_below _ _ _
theorem surfRooms_fixed : Fixes surfRooms.rule Own.resortRooms := by inputs r; rw [percent_of r 4000 4 rfl]; exact not_below _ _ _
theorem surfFood_fixed : Fixes surfFood.rule Own.resortFood := by inputs r; rw [percent_of r 2000 2 rfl]; exact not_below _ _ _
theorem roomTaxesLocal_fixed : Fixes roomTaxesLocal Own.localRoomTaxes := by
  inputs r p keeping touristTax sportsTax conventionTax beachRooms.rule balRooms.rule surfRooms.rule
  known touristTax_fixed sportsTax_fixed conventionTax_fixed beachRooms_fixed balRooms_fixed surfRooms_fixed
  unfold Own.localRoomTaxes; each_choice p <;> rfl
theorem salesTaxHere_fixed : Fixes salesTaxHere Own.salesTaxHere := by inputs p s keeping salesTax; rw [salesTax_eq, Own.salesTaxHere]
theorem roomTaxesAll_fixed : Fixes roomTaxesAll Own.allRoomTaxes := by
  inputs r p keeping salesTaxHere roomTaxesLocal; known salesTaxHere_fixed roomTaxesLocal_fixed; rfl
theorem homelessTax_fixed : Fixes homelessTax Own.homeless := by
  inputs s l p k; rw [percent_of s 1000 1 rfl]; unfold Own.homeless; each_choice k <;> each_choice p <;> settle <;> omega
theorem homelessStart_fixed : Fixes homelessStart Own.mustContinue := by inputs r; law [Own.mustContinue]
theorem hotelFoodTax_fixed : Fixes hotelFoodTax Own.hotelFood := by inputs s p; rw [percent_of s 2000 2 rfl]; rfl
theorem dealerCredit_fixed : Fixes dealerCredit Own.dealerCredit := by inputs t; law [Own.dealerCredit]
theorem surfCredit_fixed : Fixes surfCredit Own.surfsideCredit := by inputs t; rw [percent_of t 2000 2 rfl, Own.surfsideCredit, upTo_eq]
theorem balCredit_fixed : Fixes balCredit.rule Own.balHarbourCredit := by inputs t; exact percent_of t 2000 2 rfl
theorem surfPenalty_fixed : Fixes surfPenalty Own.resortPenalty := by
  inputs t k; rw [percent_of t 10000 10 rfl]; unfold Own.resortPenalty; each_choice k <;> law []
theorem balPenalty_fixed : Fixes balPenalty Own.resortPenalty := by
  inputs t k; rw [percent_of t 10000 10 rfl]; unfold Own.resortPenalty; each_choice k <;> law []
theorem surfInterestRule_fixed : Fixes surfInterestRule Own.resortInterest := by inputs t m; exact percent_of t _ m (Int.mul_comm _ _)
theorem balInterestRule_fixed : Fixes balInterestRule Own.resortInterest := by inputs t m; exact percent_of t _ m (Int.mul_comm _ _)
theorem surfFraudRule_fixed : Fixes surfFraudRule.rule Own.resortFraud := by inputs t; exact percent_of t 25000 25 rfl
theorem balFraudRule_fixed : Fixes balFraudRule.rule Own.resortFraud := by inputs t; exact percent_of t 25000 25 rfl

theorem deedState_fixed : Fixes deedState.rule Own.deedTax := by inputs c; law [Own.deedTax]
theorem deedSurtax_fixed : Fixes deedSurtax.rule Own.deedSurtax := by inputs c; law [Own.deedSurtax]
theorem deedTotal_fixed : Fixes deedTotal Own.deed := by
  inputs c h keeping deedState.rule deedSurtax.rule; known deedState_fixed deedSurtax_fixed; unfold Own.deed; law []
theorem localFuel_fixed : Fixes localFuel.rule Own.localFuel := by
  inputs g k; rw [halfUp_eq (by decide)]; refine finer 10000 (h := ?_); each_choice k <;> decide

theorem electricTax_fixed : Fixes electricTax.rule Own.electric := by
  inputs c p; rw [halfUp_eq (by decide)]; refine finer 1000 (h := ?_); each_choice p <;> decide
theorem waterTax_fixed : Fixes waterTax.rule Own.water := by
  inputs c p; rw [halfUp_eq (by decide)]; refine finer 1000 (h := ?_); each_choice p <;> decide
theorem naturalGasTax_fixed : Fixes naturalGasTax.rule Own.naturalGas := by
  inputs c p; rw [halfUp_eq (by decide)]; refine finer 1000 (h := ?_); each_choice p <;> decide
theorem lpGasTax_fixed : Fixes lpGasTax.rule Own.propane := by
  inputs c p; rw [halfUp_eq (by decide)]; refine finer 1000 (h := ?_); each_choice p <;> decide
theorem madeGasTax_fixed : Fixes madeGasTax.rule Own.madeGas := by
  inputs c p; rw [halfUp_eq (by decide)]; refine finer 1000 (h := ?_); each_choice p <;> decide
theorem fourCents (g : Int) : halfUp.run [g * 40000, 1000000] = roundHalfUp (4 * g) 100 := by
  rw [halfUp_eq (by decide), Int.mul_comm 4]; exact finer 10000 (h := rfl)
theorem fuelOilTax_fixed : Fixes fuelOilTax Own.fuelOil := by
  inputs c g p e; rw [fourCents, Own.fuelOil, upTo_eq]; unfold Yes; congr 2
  refine percent_of c _ _ ?_; each_choice p <;> decide
theorem fuelOilGallons_fixed : Fixes fuelOilGallons.rule Own.fuelOilGallons := by inputs g p; each_choice p <;> exact fourCents g
theorem communications_fixed : Fixes communicationsBill Own.communications := by
  inputs s p k; rw [halfUp_eq (by decide)]; refine finer 1 (h := ?_); each_choice p <;> decide
theorem stormwater_fixed : Fixes stormwater Own.stormwater := by
  inputs u m; plain [Own.stormwater]; rw [Int.mul_assoc 750, Int.mul_comm 750]
theorem connection_fixed : Fixes connection.rule Own.connection := by
  inputs g k; each_choice k <;> law [Own.connection]

end Agreement.MiamiDadeLocal
