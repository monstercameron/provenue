import TaxKernel.Business.Plan
import TaxKernel.Business.Payroll
import TaxKernel.Federal.Business
import TaxKernel.Federal.Return
import TaxKernel.Florida.SalesMore
import TaxKernel.Business.Sales
import TaxKernel.Business.Estimates
/-!
# The period over which each tax is settled

A rule can be right for one paycheck and still be the wrong thing to add up, because the return is quarterly or yearly. Here every rule that the business plans use is listed with the period that one
call covers and the period over which the law, or the form that reports the tax, settles it. The second one is a quotation from the archived source, checked by `tools/lawcheck.py` like every number:
the quoted word ("quarterly", "for each calendar year") has to stand for the period claimed.

If the two periods differ, one call gives an estimate. A plan may show an estimate, marked as one, but `Plan.periodsOk` rejects a plan that adds estimates up to a longer period.
-/
namespace TaxKernel.Business
open TaxKernel TaxKernel.Federal

/-- A quotation that fixes a settlement period. `shown` is the word for the period. -/
def settled (name : String) (p : Period) (shown cite source quote : String) : Param := ⟨name, p.code, "period", shown, cite, source, quote⟩

def usc (n : String) : String := s!"federal/usc/sections/s{n}.txt"
def fla (n : String) : String := s!"florida/statutes/txt/ch{n}.txt"

def perWithholding := settled "settledIncomeTaxWithholding" .paycheck "payment of wages" "IRC 3402(a)(1)" (usc "3402") "every employer making payment of wages shall deduct and withhold upon such wages a tax"
def perFicaWithheld := settled "settledFicaWithheld" .paycheck "as and when paid" "IRC 3102(a)" (usc "3102") "by deducting the amount of the tax from the wages as and when paid"
def per941 := settled "settledForm941" .quarter "quarterly" "Instructions for Form 941 (2026), Who Must File Form 941" i941 "you must file Form 941 quarterly to report the following amounts."
def perRt6 := settled "settledReemployment" .quarter "each calendar quarter" "s. 443.131(1), Fla. Stat. (2026)" Florida.ch443
  "payable by each employer for each calendar quarter he or she is subject to this chapter for wages paid during each calendar quarter for employment"
def perFuta := settled "settledFuta" .year "each calendar year" "IRC 3301" (usc "3301") "for each calendar year an excise tax"
def perAca := settled "settledAca" .month "any month" "IRC 4980H(c)(1)" (usc "4980H") "with respect to all employees of an applicable large employer for any month shall not exceed"
def perSale := settled "settledSalesTax" .sale "each taxable transaction" "s. 212.05, Fla. Stat. (2026)" (fla "212") "a tax is levied on each taxable transaction or incident"
def perBoat := settled "settledBoatTax" .sale "each sale" "s. 212.05(5), Fla. Stat. (2026)" (fla "212") "collected on each sale or use of a boat in this state may not exceed $18,000"
def perRoom := settled "settledRoomTax" .sale "at the time of payment" "ss. 125.0104(3)(f), 212.0305(3)(c), Fla. Stat. (2026)" (fla "125") "at the time of payment of the consideration for such lease or rental"
def perDeed := settled "settledDeed" .document "On deeds" "s. 201.02(1)(a), Fla. Stat. (2026)" (fla "201") "On deeds, instruments, or writings whereby any lands"
def perMortgage := settled "settledMortgage" .document "On mortgages" "s. 201.08(1)(b), Fla. Stat. (2026)" (fla "201")
  "On mortgages, trust deeds, security agreements, or other evidences of indebtedness filed or recorded in this state"
def perNote := settled "settledNote" .document "any document" "s. 201.08(1)(a), Fla. Stat. (2026)" (fla "201") "The tax on any document described in this paragraph"
def perIntangible := settled "settledIntangible" .document "one-time" "s. 199.133(1), Fla. Stat. (2026)" (fla "199") "A one-time nonrecurring tax of 2 mills"
def perFirpta := settled "settledFirpta" .document "any disposition" "IRC 1445(a)" (usc "1445") "in the case of any disposition of a United States real property interest"
def perProperty := settled "settledPropertyTax" .bill "January 1 of each year" "s. 192.042(1), Fla. Stat. (2026)" (fla "192") "Real property, on January 1 of each year."
def perCorporate := settled "settledCorporateTax" .year "each taxable year" "IRC 11(a)" (usc "11") "imposed for each taxable year on the taxable income of every corporation"
def perFlorida := settled "settledFloridaCorporateTax" .year "each taxable year" "s. 220.11(1), Fla. Stat. (2026)" (fla "220") "imposed on every taxpayer for each taxable year"
def perInstallment := settled "settledEstimatedInstallment" .year "each taxable year" "IRC 6655(c)(1)" (usc "6655") "There shall be 4 required installments for each taxable year."
def perFloridaInstallment := settled "settledFloridaInstallment" .year "taxable year" "s. 220.24(1), Fla. Stat. (2026)" (fla "220") "Every taxpayer shall make a declaration of estimated tax for the taxable year"
def perSelfEmployed := settled "settledSelfEmploymentTax" .year "each taxable year" "IRC 1401(a)" (usc "1401") "imposed for each taxable year, on the self-employment income"
def perIncome := settled "settledIncomeTax" .year "taxable year" "IRC 441(a)" (usc "441") "computed on the basis of the taxpayer’s taxable year"

/-- The rule gives the settled amount. -/
def exactly (r : Rule) (p : Period) (law : Param) : Tax := { rule := r, covers := p, settles := p, law := law }
/-- One call covers a paycheck of a tax that is settled later. -/
def perCheck (r : Rule) (p : Period) (law : Param) : Tax := { rule := r, covers := .paycheck, settles := p, law := law }
/-- The rule adds up the settled amounts of a year. -/
def yearOf (r : Rule) (p : Period) (law : Param) : Tax := { rule := r, covers := .year, settles := p, adds := true, law := law }

/-! ### Payroll -/
def tFitw := exactly federalWithholding .paycheck perWithholding
def tSsEmployee := exactly ssEmployee .paycheck perFicaWithheld
def tMedEmployee := exactly medicareEmployee .paycheck perFicaWithheld
def tAddMed := exactly additionalMedicare .paycheck perFicaWithheld
def tSsEmployer := perCheck ssEmployer .quarter per941
def tMedEmployer := perCheck medicareEmployer .quarter per941
def tFuta := perCheck futa .year perFuta
def tRt := perCheck Florida.reemployment .quarter perRt6
def tYearFitw := yearOf yearIncomeTax .paycheck perWithholding
def tYearSs := yearOf yearSs .paycheck perFicaWithheld
def tYearMed := yearOf yearMedicare .paycheck perFicaWithheld
def tYearAddMed := yearOf yearAdditional .paycheck perFicaWithheld
def tSsQuarter := exactly ssQuarter .quarter per941
def tMedQuarter := exactly medicareQuarter .quarter per941
def tRtQuarter := exactly rtQuarter .quarter perRt6
def tSsYear := yearOf ssYear .quarter per941
def tMedYear := yearOf medicareYear .quarter per941
def tRtYear := yearOf rtYear .quarter perRt6
def tFutaYear := exactly futaYear .year perFuta
def tAcaMonth := exactly acaNoOffer .month perAca
def tAcaYear := yearOf acaYear .month perAca

/-! ### One sale -/
def tSalesState := exactly Florida.salesTaxState .sale perSale
def tSalesCounty := exactly invoiceCountyPart .sale perSale
def tSurtaxed := exactly surtaxedPart .sale perSale
def tBoat := exactly MiamiDade.boatHere .sale perBoat
def tCash := exactly Florida.cashTotal .sale perSale
def tTourist := exactly MiamiDade.touristTax .sale perRoom
def tSports := exactly MiamiDade.sportsTax .sale perRoom
def tConvention := exactly MiamiDade.conventionTax .sale perRoom
def tHotelFood := exactly MiamiDade.hotelFoodTax .sale perSale
def tHomeless := exactly homelessSale .sale perSale
def tBeachRooms := exactly MiamiDade.beachRooms.rule .sale perRoom
def tBalRooms := exactly MiamiDade.balRooms.rule .sale perRoom
def tSurfRooms := exactly MiamiDade.surfRooms.rule .sale perRoom
def tBeachFood := exactly MiamiDade.beachFood.rule .sale perSale
def tBalFood := exactly MiamiDade.balFood.rule .sale perSale
def tSurfFood := exactly MiamiDade.surfFood.rule .sale perSale

/-! ### One document -/
def tDeedState := exactly MiamiDade.deedState.rule .document perDeed
def tDeedSurtax := exactly MiamiDade.deedSurtax.rule .document perDeed
def tNote := exactly Florida.note .document perNote
def tMortgage := exactly Florida.mortgage .document perMortgage
def tIntangible := exactly Florida.intangible .document perIntangible
def tFirpta := exactly firpta .document perFirpta

/-! ### One property tax bill -/
def tSchools := exactly MiamiDade.chart26.schoolTax .bill perProperty
def tCounty := exactly MiamiDade.chart26.countyTax .bill perProperty
def tCity := exactly MiamiDade.chart26.cityTax .bill perProperty
def tRegional := exactly MiamiDade.chart26.regionalTax .bill perProperty
def tTangible := exactly Composite.tangibleTaxable .bill perProperty

/-! ### One year's income -/
def tFraction := exactly Florida.apportionment .year perFlorida
def tFloridaCorporate := exactly Florida.corporateTax .year perFlorida
def tFederalCorporate := exactly Composite.corporateFederal .year perCorporate
def tFederalInstallment := exactly safeInstallment .year perInstallment
def tFloridaInstallment := exactly floridaSafeInstallment .year perFloridaInstallment
def tSelfEmployment := exactly Composite.seTax .year perSelfEmployed
def tNetEarnings := exactly seNet .year perSelfEmployed
def tAddMedOwed := exactly additionalMedicareLiability .year perIncome
def tQbiIncome := exactly Composite.qbiIncome .year perIncome
def tExcessLoss := exactly excessLoss .year perIncome
def tTaxable := exactly Composite.ownerTaxable .year perIncome
def tQbi := exactly qbiFull .year perIncome
def tIndividual := exactly individual .year perIncome
def tMinimumTax := exactly individualAmt .year perIncome
def tStandard := exactly standardDeduction .year perIncome

/-! ### The lines of a return, in whole dollars -/
def tWhole := exactly lineWhole .year perIncome
def tSeNet := exactly lineSeNet .year perSelfEmployed
def tSeSs := exactly lineSeSs .year perSelfEmployed
def tSeMed := exactly lineSeMed .year perSelfEmployed
def tSeHalf := exactly lineSeHalf .year perIncome
def tAddMedLine := exactly lineAddMed .year perIncome
def tSepLimit := exactly lineSepLimit .year perIncome
def tSepExcess := exactly lineSepExcess .year perIncome
def tHealth := exactly lineHealth .year perIncome
def tBusinessIncome := exactly lineQbiIncome .year perIncome
def tTwenty := exactly lineTwenty .year perIncome
def tQbiMin := exactly lineQbiMin .year perIncome
def tQbiSimple := exactly lineQbiSimple .year perIncome
def tEic := exactly lineEic .year perIncome
def tTaxLine := exactly lineTax .year perIncome

/-- Every rule that a plan may call, with its period. -/
def Taxes : List Tax :=
  [tFitw, tSsEmployee, tMedEmployee, tAddMed, tSsEmployer, tMedEmployer, tFuta, tRt, tYearFitw, tYearSs, tYearMed, tYearAddMed, tSsQuarter, tMedQuarter, tRtQuarter, tSsYear, tMedYear, tRtYear,
   tFutaYear, tAcaMonth, tAcaYear, tSalesState, tSalesCounty, tSurtaxed, tBoat, tCash, tTourist, tSports, tConvention, tHotelFood, tHomeless, tBeachRooms, tBalRooms, tSurfRooms, tBeachFood, tBalFood, tSurfFood,
   tDeedState, tDeedSurtax, tNote, tMortgage, tIntangible, tFirpta, tSchools, tCounty, tCity, tRegional, tTangible, tFraction, tFloridaCorporate, tFederalCorporate, tFederalInstallment, tFloridaInstallment, tSelfEmployment, tNetEarnings, tAddMedOwed,
   tQbiIncome, tExcessLoss, tTaxable, tQbi, tIndividual, tMinimumTax, tStandard, tWhole, tSeNet, tSeSs, tSeMed, tSeHalf, tAddMedLine, tSepLimit, tSepExcess, tHealth, tBusinessIncome, tTwenty, tQbiMin, tQbiSimple, tEic, tTaxLine]
/-- Rules that only measure one employee's wages for a period. They round nothing, so their results may be added up (`quarters_add_up`). -/
def Measures : List Rule := [quarterWages, quarterSsWages, quarterRtWages, futaWages]

def periodParams : List Param :=
  [perWithholding, perFicaWithheld, per941, perRt6, perFuta, perAca, perSale, perBoat, perRoom, perDeed, perMortgage, perNote, perIntangible, perFirpta, perProperty, perCorporate, perFlorida, perInstallment, perFloridaInstallment, perSelfEmployed, perIncome]

/-- The quoted word stands for the period claimed, and a rule that adds up a year calls only rules that give settled amounts for the parts. -/
def Tax.consistent (ts : List Tax) (t : Tax) : Bool :=
  decide (t.law.value = t.settles.code) && (!t.adds || t.rule.body.calls.all fun c => match findTax ts (key c.1) with
    | some q => decide (q.covers = t.settles) && !q.estimate
    | none => true)

/-- **Every tax used in a plan has one settlement period, taken from the law, and a yearly sum is a sum of settled amounts.**
Law: the passages quoted in this file, among them IRC 3102(a) ("as and when paid"), the Instructions for Form 941 ("quarterly"), IRC 3301 ("for each calendar year") and s. 443.131(1), Fla. Stat. ("for each
calendar quarter").
Says: no rule is listed twice; for each, the quoted word stands for the period claimed; and a rule that adds up a year (for example SocialSecurityEmployerYear) calls only listed rules that are settled for exactly the
part it adds, a quarter or a paycheck.
Why: FutaTax on one paycheck is correct and must still not be added up. This makes "may be added up" a property that is checked for each rule instead of a thing to remember.
Limits: that the quoted passage is the one that governs the tax is a reading of the law, not a theorem. -/
theorem taxes_have_periods : (Taxes.map (·.rule.fn)).Nodup ∧ ∀ t ∈ Taxes, t.consistent Taxes = true :=
  ⟨nodup_of_keys 4 (by decide +kernel), fun t h => List.all_eq_true.1 (by decide +kernel : Taxes.all (·.consistent Taxes) = true) t h⟩

/-- **On a paycheck, the four taxes withheld are final and the employer's four are estimates.**
Law: IRC 3102(a), 3402(a)(1) for the money withheld; Forms 941 and RT-6 (quarter) and Form 940 (year) for the employer's taxes.
Says: exactly SocialSecurityEmployer, MedicareEmployer, FutaTax and FloridaReemploymentTax are marked as estimates among all rules the plans use.
Why: spelled out, so that a change in the table cannot silently turn an estimate into a settled amount. -/
theorem estimates_are : Taxes.filter (·.estimate) = [tSsEmployer, tMedEmployer, tFuta, tRt] := rfl

end TaxKernel.Business
