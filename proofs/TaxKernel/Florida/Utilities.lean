import TaxKernel.Tables
/-!
# Florida taxes on communications, utilities, fuel and surplus lines insurance

Law: ss. 202.12, 202.16(3) and 203.01, Fla. Stat. (communications services and gross receipts), TIPs 25B06-01 and 26B06-01 (gas index prices), ch. 206 with the Department of Revenue's fuel rate
charts for 2026 and 2027, and s. 626.932 (surplus lines insurance). The local communications rate is an input; the Miami-Dade table belongs to `MiamiDade/`.
-/
namespace TaxKernel.Florida
open TaxKernel

def ch202 : String := "florida/statutes/txt/ch202.txt"
def ch203 : String := "florida/statutes/txt/ch203.txt"

/-! ## Communications services tax -/

def cstState : Param := ⟨"flCstStateRate", 4920, "rate", "4.92 percent", "s. 202.12(1)(a), Fla. Stat. (2026)", ch202, "at the rate of 4.92 percent applied to the sales price of the communications service"⟩
def cstSatellite : Param := ⟨"flCstSatelliteRate", 9070, "rate", "9.07 percent", "s. 202.12(1)(b), Fla. Stat. (2026)", ch202,
  "At the rate of 9.07 percent applied to the retail sales price of any direct-to-home satellite service received in this state."⟩
def cstGross : Param := ⟨"flCstGrossReceiptsRate", 2370, "rate", "2.37 percent", "s. 203.01(1)(b)2., Fla. Stat. (2026)", ch203, "The rate applied to communications services shall be 2.37 percent."⟩
def cstExtra : Param := ⟨"flCstGrossReceiptsAdditionalRate", 150, "rate", "0.15 percent", "s. 203.01(1)(b)3., Fla. Stat. (2026)", ch203, "An additional rate of 0.15 percent shall be applied to communication services"⟩
def cstPrinted : Param := ⟨"flCstPrintedTotal", 7440, "rate", "7.44%", "GT-300015, Communications Services Tax Rates", "florida/pubs/gt300015.txt",
  "communications services tax rate is 7.44%, which includes the state tax rate and gross receipts tax rate"⟩
def cstSatellitePrinted : Param := ⟨"flCstSatellitePrintedTotal", 11440, "rate", "11.44 percent", "Form DR-700019", "florida/pubs/dr700019.raw.txt", "services are taxed at 11.44 percent (.1144)."⟩

def callerConditions : List Condition :=
  [⟨"The customer is neither the US government nor a federal agency and has presented no federal immunity certificate.", "Fla. Stat. § 202.125(2)", "florida/statutes/txt/ch202.txt", "(2) The sale of communications services provided to the Federal Government, any agency or instrumentality of the Federal Government, or any entity that is exempt from state taxes under federal law is exempt from the taxes imposed or administered pursuant to ss. 202.12 and 202.19."⟩,
   ⟨"No Florida government body pays this bill directly to the provider. A reimbursed employee pays personally.", "Fla. Stat. § 202.125(3)", "florida/statutes/txt/ch202.txt", "(3) The sale of communications services to the state or any county, municipality, or political subdivision of the state when payment is made directly to the dealer by the governmental entity is exempt from the taxes imposed or administered pursuant to ss. 202.12 and 202.19. This exemption does not inure to any transaction otherwise taxable under this chapter when payment is made by a government employee by any means, including, but not limited to, cash, check, or credit card even when that employee is subsequently reimbursed by the governmental entity."⟩,
   ⟨"No section 501(c)(3) home for the aged, school or religious institution is buying, and no such place of worship is selling.", "Fla. Stat. § 202.125(4)", "florida/statutes/txt/ch202.txt", "(4) The sale of communications services to a home for the aged, religious institution or educational institution that is exempt from federal income tax under s. 501(c)(3) of the Internal Revenue Code, or by a religious institution that is exempt from federal income tax under s. 501(c)(3) of the Internal Revenue Code having an established physical place for worship at which nonprofit religious services and activities are regularly conducted and carried on, is exempt from the taxes imposed or administered pursuant to ss. 202.12 and 202.19. As used in this subsection, the term:"⟩]
/-- s. 202.16(3)(d): rounding by item must not bring in less than rounding once. -/
def invoiceRounding : Condition :=
  ⟨"The tax is rounded once, on this charge or on the whole invoice. If the seller rounds item by item, the invoice must show at least the tax on its total", "s. 202.16(3)(d), Fla. Stat. (2026)", "florida/statutes/txt/ch202.txt",
    "The aggregate tax amount for all items on the invoice must equal at least the result that would have been obtained if the rounding algorithm had been applied to the aggregate tax amount computed on all taxable items on the invoice."⟩
def communications : Rated :=
  { fn := "FloridaCommunicationsTax", title := "Communications services tax, state part", jur := "florida", cat := "excise"
    records := ["fl-communications-services-tax-state", "fl-communications-services-tax-satellite"], cite := "ss. 202.12(1), (3), 202.125, 202.16(3), 203.01(1)(b)2. and 3., Fla. Stat. (2026)"
    doc := "the state's tax on an ordinary bill for phone, mobile, video or satellite service, including the gross receipts tax: 7.44% in general, 2.37% on a landline in a private home, 11.44% on satellite. Hotels and other lodging for guests do not count as a home. The local tax is separate."
    conditions := callerConditions ++ [invoiceRounding, ⟨"The customer does not pay the tax directly to the state with a direct-pay permit for calls from other states, for which the yearly tax is limited", "s. 202.12(3), Fla. Stat. (2026)", ch202,
      "shall not exceed $100,000 per calendar year on charges to any person for interstate communications services that originate outside this state and terminate within this state. This subsection applies only to holders of a direct-pay permit issued under this subsection."⟩]
    input := amt "charge" "Sales price of one charge, or of all taxed charges on the invoice together, without internet access", kind := ("service", "Kind of service")
    first := ⟨"Most services", cstState, [cstExtra, cstGross]⟩, rest := [⟨"Landline phone in a private home", cstGross, []⟩, ⟨"Direct-to-home satellite", cstSatellite, [cstGross]⟩], per := rateScale }

def localCommunications : Rule :=
  { fn := "FloridaLocalCommunicationsTax", title := "Communications services tax, local part", jur := "florida", cat := "excise"
    records := ["fl-communications-services-tax-local"], cite := "ss. 202.19, 202.16(3)(b), Fla. Stat. (2026)"
    doc := "the city or county communications services tax on one charge or on a whole invoice, always rounded separately from the state tax. Satellite service bears no local tax."
    conditions := callerConditions ++ [invoiceRounding]
    inputs := [amt "charge" "Sales price of one charge, or of all taxed charges on the invoice together, with everything sold together with it that is not itemized or shown separately in the seller's records, such as internet access. For a private line that leaves the area: half of a separately billed segment, or the share of its end points in the area",
      ⟨"localRate", "rate", 0, 10000, "Total local rate per 100,000 for the service address on the date of the bill, from the Department of Revenue's address table (5.72% is 5720). Rates change every January"⟩], body := atRate (v 0) (v 1) }

/-- **The published communications rates, 7.44% and 11.44%, are the sums of their statutory parts.**
Law: s. 202.12(1)(a) 4.92 percent, s. 203.01(1)(b)3. 0.15 percent, s. 203.01(1)(b)2. 2.37 percent; s. 202.12(1)(b) 9.07 percent.
Says: 4.92 + 0.15 + 2.37 = 7.44, as printed in guide GT-300015; 9.07 + 2.37 = 11.44, as printed in form DR-700019; and a home landline bears 2.37% only.
Why: the parts sit in two chapters. The 0.15% does not apply to satellite, which is easy to miss because the 2.37% does. -/
theorem communications_rates :
    communications.items.map Item.value = [cstPrinted.value, cstGross.value, cstSatellitePrinted.value] ∧ (∀ i ∈ communications.items, 0 ≤ i.value) := by decide +kernel

/-- **State communications tax: the printed total rate times the charge, to the nearest cent.**
Law: s. 202.12(1), s. 203.01(1)(b); s. 202.16(3)(a) ("rounds up to the next cent whenever the third decimal place is greater than four").
Says: for the three kinds of service the tax is the nearest cent to 7.44%, 2.37% and 11.44% of the charge.
Why: correctness against the published totals. The statute's rounding wording is the sales tax one, already proved equal to half-up rounding (`statutory_rounding`). -/
theorem communications_correct (x : Int) : Nearest (communications.rule.run [x, 0]) (x * 7440) 100000 ∧ Nearest (communications.rule.run [x, 1]) (x * 2370) 100000 ∧
    Nearest (communications.rule.run [x, 2]) (x * 11440) 100000 :=
  ⟨communications.correct (by decide) x 0 (by decide), communications.correct (by decide) x 1 (by decide), communications.correct (by decide) x 2 (by decide)⟩

/-- **The three allowed ways of rounding the state part can differ by one cent, never more.**
Law: s. 202.16(3)(c): a dealer may round (1) the combined taxes, (2) the s. 202.12 tax and the gross receipts taxes separately, or (3) the 5.07% and the 2.37% separately.
Says: methods 2 and 3 are each within one cent of method 1, which the kernel uses. Both directions occur: on a charge of $0.31 the methods
give 2, 3 and 3 cents, on $0.48 they give 4, 3 and 3.
Why: two correct phone bills for the same service can differ by a cent. An auditor comparing a carrier's bill with this kernel must allow for that. -/
theorem communications_methods (x : Int) :
    let m1 := communications.rule.run [x, 0]
    let m2 := halfUp.run [x * 4920, 100000] + halfUp.run [x * (150 + 2370), 100000]
    let m3 := halfUp.run [x * (4920 + 150), 100000] + halfUp.run [x * 2370, 100000]
    (m1 - 1 ≤ m2 ∧ m2 ≤ m1 + 1) ∧ (m1 - 1 ≤ m3 ∧ m3 ≤ m1 + 1) ∧ (x = 31 → m1 = 2 ∧ m2 = 3 ∧ m3 = 3) ∧ (x = 48 → m1 = 4 ∧ m2 = 3 ∧ m3 = 3) := by
  have e : communications.rule.run [x, 0] = (x * 7440 + 100000 / 2) / 100000 := rfl
  have h (n : Int) : halfUp.run [n, 100000] = (n + 100000 / 2) / 100000 := rfl
  dsimp only; rw [e]; simp only [h]; omega

/-- **Local tax: its own rate, its own rounding.**
Law: s. 202.16(3)(b): the algorithm "must be applied to the local communications services tax ... separately".
Says: the local tax is the nearest cent to charge times local rate, never negative. Rounding one combined rate would be wrong: at a local rate of 5.72%, a charge of $0.48 bears 4 cents of state tax and
3 cents of local tax, but one combined rate of 13.16% gives 6 cents.
Why: a single combined percentage is what most invoicing software stores. The law forbids it here.
Limits: a seller may round item by item, but then the invoice must show at least the tax on its total; see `localCommunications_invoice`. -/
theorem localCommunications_correct (x r : Int) (hx : 0 ≤ x) (hr : 0 ≤ r) : Nearest (localCommunications.run [x, r]) (x * r) 100000 ∧ 0 ≤ localCommunications.run [x, r] ∧
    communications.rule.run [48, 0] + localCommunications.run [48, 5720] = 7 ∧ halfUp.run [48 * (7440 + 5720), 100000] = 6 := by
  refine ⟨halfUp_nearest (x * r) 100000 (by decide), ?_, by decide +kernel⟩
  show 0 ≤ (x * r + 100000 / 2) / 100000
  have := Int.mul_nonneg hx hr; omega

/-- **Ten small charges cannot escape the tax by rounding each one down.**
Law: s. 202.16(3)(d): "The aggregate tax amount for all items on the invoice must equal at least the result that would have been obtained if the rounding algorithm had been applied to the aggregate tax amount computed on all taxable items on the invoice."
Says: at a local rate of 5.72%, one charge of $0.08 gives no tax, so ten of them rounded one by one give nothing. The invoice of $0.80 bears 5 cents. Ten charges of $0.10 give 10 cents one by one, and 6 cents on the total of $1.00; there the higher amount is allowed.
Why: the rule spoke of one charge only. A seller who adds up its answers for the items would bill less than the law's minimum.
Covers: FloridaLocalCommunicationsTax -/
theorem localCommunications_invoice : 10 * localCommunications.run [8, 5720] = 0 ∧ localCommunications.run [80, 5720] = 5 ∧ 10 * localCommunications.run [10, 5720] = 10 ∧ localCommunications.run [100, 5720] = 6 := by decide +kernel

/-! ## Gross receipts tax on electricity and gas -/

def grossReceiptsRate : Param := ⟨"flGrossReceiptsRate", 2500, "rate", "2.5 percent", "s. 203.01(1)(b)1., Fla. Stat. (2026)", ch203, "The rate applied to utility services shall be 2.5 percent."⟩
def grossReceipts : Flat :=
  { fn := "FloridaGrossReceiptsTax", title := "Gross receipts tax on utility services", jur := "florida", cat := "excise", records := ["fl-gross-receipts-tax-utilities"]
    cite := "s. 203.01(1)(b)1. and (c), Fla. Stat. (2026)", doc := "the 2.5% tax a distribution company owes on receipts from electricity sold together with its delivery."
    input := amt "receipts" "Gross receipts from utility service to retail customers", rate := grossReceiptsRate }

def tip25 : String := "florida/pubs/TIP_25B06-01.txt"
def tip26 : String := "florida/pubs/TIP_26B06-01.txt"
def gasBefore : List Item :=
  [⟨"Residential", ⟨"flGasIndexResidential2025", 2602, "cents", "$26.02", "TIP 25B06-01", tip25, "Residential Commercial Industrial $26.02 $11.81 $4.67"⟩, []⟩,
   ⟨"Commercial", ⟨"flGasIndexCommercial2025", 1181, "cents", "$11.81", "TIP 25B06-01", tip25, "Residential Commercial Industrial $26.02 $11.81 $4.67"⟩, []⟩,
   ⟨"Industrial", ⟨"flGasIndexIndustrial2025", 467, "cents", "$4.67", "TIP 25B06-01", tip25, "Residential Commercial Industrial $26.02 $11.81 $4.67"⟩, []⟩]
def gasAfter : List Item :=
  [⟨"Residential", ⟨"flGasIndexResidential2026", 2548, "cents", "$25.48", "TIP 26B06-01R", tip26, "Residential Commercial Industrial $25.48 $12.19 $6.94"⟩, []⟩,
   ⟨"Commercial", ⟨"flGasIndexCommercial2026", 1219, "cents", "$12.19", "TIP 26B06-01R", tip26, "Residential Commercial Industrial $25.48 $12.19 $6.94"⟩, []⟩,
   ⟨"Industrial", ⟨"flGasIndexIndustrial2026", 694, "cents", "$6.94", "TIP 26B06-01R", tip26, "Residential Commercial Industrial $25.48 $12.19 $6.94"⟩, []⟩]
def gasUnit : Param := ⟨"flGasIndexCubicFeet", 1000, "count", "1,000", "s. 203.01(1)(e)1., Fla. Stat. (2026)", ch203,
  "shall be determined by dividing the number of cubic feet delivered by 1,000, multiplying the resulting number by the index price"⟩
/-- First line of a table, for lists written out in this file. -/
def firstLine : List Item → Item
  | [] => ⟨"", rateScale, []⟩
  | i :: _ => i

def gasIndex : Rule :=
  { fn := "FloridaGasIndexTax", title := "Gross receipts tax on natural gas", jur := "florida", cat := "excise", records := ["fl-gross-receipts-tax-gas-index"]
    cite := "s. 203.01(1)(e), Fla. Stat. (2026); TIPs 25B06-01 and 26B06-01R"
    doc := "the tax a gas distribution company owes on gas sold or transported to a retail customer: cubic feet ÷ 1,000, times the state's index price for the customer class, times 2.5%. The price on the bill does not matter."
    inputs := [⟨"cubicFeet", "qty", 0, 1000000000000, "Cubic feet delivered to final customers, without gas that was documented as sold for resale, as fuel to make electricity, for producing or moving gas or oil, or for another exempt use"⟩, choice "class" "Customer class" (gasAfter.map (·.label)),
      choice "period" "Date of the customer's bill" ["July 2025 to June 2026", "July 2026 to June 2027"]]
    body := .letE "indexPrice" (.ifEq (v 2) 0 (pickE (v 1) 0 (firstLine gasBefore) gasBefore.tail) (pickE (v 1) 0 (firstLine gasAfter) gasAfter.tail)) <|
      halfUp.app [v 0 * v 3 * grossReceiptsRate, rateScale * gasUnit] }

theorem gasIndex_eval (q k p : Int) : gasIndex.run [q, k, p] =
    (q * (if p = 0 then (if k = 0 then 2602 else if k = 1 then 1181 else 467) else (if k = 0 then 2548 else if k = 1 then 1219 else 694)) * 2500 + 100000000 / 2) / 100000000 := rfl

/-- **Gas: thousands of cubic feet times index price times 2.5%, rounded once.**
Law: s. 203.01(1)(e)1.: "dividing the number of cubic feet delivered by 1,000, multiplying the resulting number by the index price, and applying the rate"; prices in TIPs 25B06-01 and 26B06-01R.
Says: the tax is the nearest cent to cubic feet × index price × 2.5% ÷ 1,000, with the price of the customer's class and the period of the bill. 250,000 cubic feet for a shop cost $73.81 of tax before
July 1, 2026 and $76.19 from then on.
Why: dividing by 1,000 first in whole numbers would drop up to 999 cubic feet per bill. The law does not say how to round; the kernel rounds once, to the nearest cent.
Limits: covers bills dated July 2025 to June 2027. The first notice for 2026-27 had a mislabelled table and was replaced by the revised one used here. -/
theorem gasIndex_correct (q : Int) :
    Nearest (gasIndex.run [q, 1, 0]) (q * 1181 * 2500) (1000 * 100000) ∧ Nearest (gasIndex.run [q, 1, 1]) (q * 1219 * 2500) (1000 * 100000) ∧
    Nearest (gasIndex.run [q, 0, 1]) (q * 2548 * 2500) (1000 * 100000) ∧ Nearest (gasIndex.run [q, 2, 1]) (q * 694 * 2500) (1000 * 100000) ∧
    gasIndex.run [250000, 1, 0] = 7381 ∧ gasIndex.run [250000, 1, 1] = 7619 :=
  ⟨halfUp_nearest (q * 1181 * 2500) 100000000 (by decide), halfUp_nearest (q * 1219 * 2500) 100000000 (by decide), halfUp_nearest (q * 2548 * 2500) 100000000 (by decide),
    halfUp_nearest (q * 694 * 2500) 100000000 (by decide), by decide +kernel⟩

/-- **On July 1, 2026 the gas tax rose for business customers and fell for households.**
Law: TIPs 25B06-01 and 26B06-01R.
Says: for the same volume, commercial and industrial customers never bear less tax in the new period, and residential customers never more.
Why: the direction of a yearly update is a cheap check against swapping two columns or two years. The Department itself had to reissue the 2026 notice because of a mislabelled table. -/
theorem gasIndex_change (q : Int) (hq : 0 ≤ q) :
    gasIndex.run [q, 1, 0] ≤ gasIndex.run [q, 1, 1] ∧ gasIndex.run [q, 2, 0] ≤ gasIndex.run [q, 2, 1] ∧ gasIndex.run [q, 0, 1] ≤ gasIndex.run [q, 0, 0] := by
  simp only [gasIndex_eval]
  simp
  omega

/-! ## Motor fuel and diesel -/

def fuel26 : String := "florida/pubs/fuel_2026_chart.txt"
def fuel27 : String := "florida/pubs/TIP_26B05-04.txt"
def gasA26 : String := "All Counties $0.040 $0.180 $0.00 $0.00125 $0.06 $0.099 *$0.38025"
def gasB26 : String := "Miami-Dade $0.220 $0.00125 $0.01 $0.06 $0.03 $0.099 $0.199 $0.159 $0.040 $0.42025"
def dieselA26 : String := "All Counties $0.040 $0.180 $0.01 $0.06 $0.099 $0.389"
def gasA27 : String := "All Counties $0.04 $0.186 $0.00 $0.00125 $0.06 $0.103 *$0.39025"
def gasB27 : String := "Miami-Dade $0.226 $0.00125 $0.01 $0.06 $0.03 $0.103 $0.203 $0.163 $0.04 $0.43025"
def dieselA27 : String := "All Counties $0.04 $0.186 $0.01 $0.06 $0.103 $0.399"
def f26 (name : String) (value : Int) (shown quote exhibit : String) : Param := ⟨name, value, "ucents", shown, "2026 Fuel Tax Rates, Exhibit " ++ exhibit ++ "; ss. 206.41, 206.87, Fla. Stat.", fuel26, quote⟩
def f27 (name : String) (value : Int) (shown quote exhibit : String) : Param := ⟨name, value, "ucents", shown, "TIP 26B05-04, 2027 Fuel Tax Rates, Exhibit " ++ exhibit ++ "; ss. 206.41, 206.87, Fla. Stat.", fuel27, quote⟩

/-- Statutory parts: state excise, state fuel sales tax, inspection fee, ninth-cent, local option, additional local option, SCETS (State Comprehensive Enhanced Transportation System tax). -/
def gasoline26 : Item := ⟨"Gasoline 2026", f26 "flGasolineExcise2026" 40000 "$0.040" gasA26 "A",
  [f26 "flGasolineSalesTax2026" 180000 "$0.180" gasA26 "A", f26 "flGasolineInspection2026" 1250 "$0.00125" gasB26 "B", f26 "flGasolineNinthCent2026" 10000 "$0.01" gasB26 "B",
   f26 "flGasolineLocalOption2026" 60000 "$0.06" gasB26 "B", f26 "flGasolineAdditionalLocal2026" 30000 "$0.03" gasB26 "B", f26 "flGasolineScets2026" 99000 "$0.099" gasB26 "B"]⟩
def diesel26 : Item := ⟨"Diesel 2026", f26 "flDieselExcise2026" 40000 "$0.040" dieselA26 "A",
  [f26 "flDieselSalesTax2026" 180000 "$0.180" dieselA26 "A", f26 "flDieselNinthCent2026" 10000 "$0.01" dieselA26 "A", f26 "flDieselLocalOption2026" 60000 "$0.06" dieselA26 "A",
   f26 "flDieselScets2026" 99000 "$0.099" dieselA26 "A"]⟩
def gasoline27 : Item := ⟨"Gasoline 2027", f27 "flGasolineExcise2027" 40000 "$0.04" gasA27 "A",
  [f27 "flGasolineSalesTax2027" 186000 "$0.186" gasA27 "A", f27 "flGasolineInspection2027" 1250 "$0.00125" gasB27 "B", f27 "flGasolineNinthCent2027" 10000 "$0.01" gasB27 "B",
   f27 "flGasolineLocalOption2027" 60000 "$0.06" gasB27 "B", f27 "flGasolineAdditionalLocal2027" 30000 "$0.03" gasB27 "B", f27 "flGasolineScets2027" 103000 "$0.103" gasB27 "B"]⟩
def diesel27 : Item := ⟨"Diesel 2027", f27 "flDieselExcise2027" 40000 "$0.04" dieselA27 "A",
  [f27 "flDieselSalesTax2027" 186000 "$0.186" dieselA27 "A", f27 "flDieselNinthCent2027" 10000 "$0.01" dieselA27 "A", f27 "flDieselLocalOption2027" 60000 "$0.06" dieselA27 "A",
   f27 "flDieselScets2027" 103000 "$0.103" dieselA27 "A"]⟩
def gasolineTotal26 : Param := f26 "flGasolinePrintedTotal2026" 420250 "$0.42025" gasB26 "B"
def dieselTotal26 : Param := f26 "flDieselPrintedTotal2026" 389000 "$0.389" dieselA26 "A"
def gasolineTotal27 : Param := f27 "flGasolinePrintedTotal2027" 430250 "$0.43025" gasB27 "B"
def dieselTotal27 : Param := f27 "flDieselPrintedTotal2027" 399000 "$0.399" dieselA27 "A"

def fuel : Rated :=
  { fn := "FloridaFuelTax", title := "Florida fuel tax (gasoline in Miami-Dade, diesel anywhere)", jur := "florida", cat := "excise", records := ["fl-motor-fuel-tax", "fl-diesel-fuel-tax"]
    cite := "ss. 206.41(1), 206.87(1), Fla. Stat. (2026); Department of Revenue fuel tax rate charts for 2026 and 2027"
    doc := "all state and local fuel taxes per gallon: gasoline and gasohol in Miami-Dade County, or undyed diesel in any county. The federal tax and the state pollutants tax come on top."
    input := ⟨"hundredthGallons", "qty", 0, maxAmt, "Taxable gallons times 100, so 12.5 gallons is 1250. For blended diesel, without the gallons on which the tax was already paid"⟩, kind := ("fuel", "Fuel and calendar year")
    first := gasoline26, rest := [diesel26, gasoline27, diesel27], per := ucentsPerCentHundredths }

/-- **The parts of the fuel tax add up to every printed total.**
Law: Department of Revenue, 2026 Fuel Tax Rates, Exhibits A and B; TIP 26B05-04 for 2027; ss. 206.41 and 206.87.
Says: for gasoline in Miami-Dade the seven parts sum to $0.42025 a gallon in 2026 and $0.43025 in 2027; for diesel the five parts sum to $0.389 and $0.399. The parts are taken from two different
exhibits: the state's 4 and 18 cents from one, the county items from the other.
Why: twenty-four printed components against four printed totals. An error in any one of them, or in the unit (0.125 cents is $0.00125), breaks the sum. -/
theorem fuel_totals : fuel.items.map Item.value = [gasolineTotal26.value, dieselTotal26.value, gasolineTotal27.value, dieselTotal27.value] ∧ (∀ i ∈ fuel.items, 0 ≤ i.value) := by decide +kernel

/-- **Fuel tax: gallons times the printed total rate, to the nearest cent.**
Law: same; the law does not say how to round the final amount.
Says: with gallons counted in hundredths, the tax is the nearest cent to gallons × $0.42025, $0.389, $0.43025 or $0.399. For 1,000 gallons that is $420.25, $389.00, $430.25 and $399.00.
Why: rates with five decimals are the reason for holding unit rates in millionths of a dollar. Rounding the gasoline rate to 42 cents would lose $2.50 on every 10,000 gallons. -/
theorem fuel_correct (g : Int) :
    Nearest (fuel.rule.run [g, 0]) (g * 420250) 1000000 ∧ Nearest (fuel.rule.run [g, 1]) (g * 389000) 1000000 ∧
    Nearest (fuel.rule.run [g, 2]) (g * 430250) 1000000 ∧ Nearest (fuel.rule.run [g, 3]) (g * 399000) 1000000 ∧
    [0, 1, 2, 3].map (fun k => fuel.rule.run [100000, k]) = [42025, 38900, 43025, 39900] :=
  ⟨fuel.correct (by decide) g 0 (by decide), fuel.correct (by decide) g 1 (by decide), fuel.correct (by decide) g 2 (by decide), fuel.correct (by decide) g 3 (by decide), by decide +kernel⟩

/-- **Both fuels go up by exactly one cent a gallon on January 1, 2027.**
Law: TIP 26B05-04: state rate "from 22 cents per gallon to 22.6 cents", SCETS "from 9.9 cents per gallon to 10.3 cents", diesel total "from 38.9 cents per gallon to 39.9 cents".
Says: the 2027 rate is the 2026 rate plus $0.01 for gasoline and for diesel, and gasoline in Miami-Dade costs 3.125 cents a gallon more in tax than diesel in both years.
Why: compares two yearly charts through the text of the notice between them. The 3.125 cents are the county's extra 3 cents and the inspection fee, neither of which applies to diesel. -/
theorem fuel_change : gasoline27.value = gasoline26.value + 10000 ∧ diesel27.value = diesel26.value + 10000 ∧
    gasoline26.value - diesel26.value = 31250 ∧ gasoline27.value - diesel27.value = 31250 := by decide +kernel

/-! ## Surplus lines insurance -/

def surplusRate : Param := ⟨"flSurplusLinesRate", 4940, "rate", "4.94 percent", "s. 626.932(1), Fla. Stat. (2026)", "florida/statutes/txt/ch626.txt",
  "subject to a premium receipts tax of 4.94 percent of all gross premiums charged for such insurance."⟩
def surplusFeeMax : Param := ⟨"flSurplusLinesFeeMaximum", 300, "rate", "0.3 percent", "s. 626.921(3)(f), Fla. Stat. (2026)", "florida/statutes/txt/ch626.txt",
  "a service fee of up to 0.3 percent, as determined by the office, of the total gross premium"⟩
def surplusPremium : Input :=
  amt "premium" "Gross premium for the whole policy, including assessments and policy, membership, survey, inspection or service charges for the insurance, but not the service fee of the Surplus Lines Service Office"
def surplusLines : Flat :=
  { fn := "FloridaSurplusLinesTax", title := "Surplus lines insurance tax", jur := "florida", cat := "excise", records := ["fl-surplus-lines-tax"], cite := "s. 626.932(1), Fla. Stat. (2026)"
    doc := "the 4.94% tax the insured pays on insurance bought from a surplus lines (non-admitted) insurer."
    input := surplusPremium, rate := surplusRate }
def surplusFee : Rule :=
  { fn := "FloridaSurplusLinesServiceFee", title := "Surplus lines service fee", jur := "florida", cat := "fee", records := ["fl-surplus-lines-tax"], cite := "s. 626.921(3)(f), Fla. Stat. (2026)"
    doc := "the service fee on a surplus lines policy, at the rate set by the insurance regulator. A rate above the statutory maximum of 0.3% is cut to the maximum."
    inputs := [surplusPremium, ⟨"feeRate", "rate", 0, 5000, "Fee rate per 100,000 shown on the policy (0.06% is 60)"⟩], body := atRate (v 0) (.min (v 1) surplusFeeMax) }

/-- **The surplus lines service fee follows the set rate and stops at 0.3%.**
Law: s. 626.921(3)(f): "a service fee of up to 0.3 percent, as determined by the office, of the total gross premium".
Says: up to 0.3% the fee is the nearest cent to premium times rate; above that it is the fee at 0.3%. Tax and fee together never exceed 5.24% of the premium by more than a cent.
Why: gives a business a ceiling to check its broker's invoice against. On a $50,000 policy the two charges cannot exceed $2,620.00.
Limits: the fee rate in force in 2026 was not confirmed from an official source, so it is an input. -/
theorem surplusFee_correct (x r : Int) (hx : 0 ≤ x) :
    (r ≤ 300 → Nearest (surplusFee.run [x, r]) (x * r) 100000) ∧ (300 ≤ r → surplusFee.run [x, r] = surplusFee.run [x, 300]) ∧
    100000 * (surplusLines.rule.run [x] + surplusFee.run [x, r]) ≤ x * 5240 + 100000 ∧ surplusLines.rule.run [5000000] + surplusFee.run [5000000, 300] = 262000 := by
  have e (r : Int) : surplusFee.run [x, r] = (x * min r 300 + 100000 / 2) / 100000 := rfl
  have e2 : surplusLines.rule.run [x] = (x * 4940 + 100000 / 2) / 100000 := rfl
  refine ⟨fun h => ?_, fun h => ?_, ?_, by decide +kernel⟩
  · rw [e, show min r 300 = r by omega]; exact halfUp_nearest (x * r) 100000 (by decide)
  · rw [e, e, show min r 300 = 300 by omega, show min (300 : Int) 300 = 300 by decide]
  · rw [e, e2]
    have : x * min r 300 ≤ x * 300 := Int.mul_le_mul_of_nonneg_left (by omega) hx
    omega

/-! ## Library lists -/

/-- **The gross receipts tax is 2.5% and the surplus lines tax 4.94%.**
Law: s. 203.01(1)(b)1. ("2.5 percent"); s. 626.932(1) ("4.94 percent"), quoted at the constants.
Says: worked amounts, written from the words of the law and not from the constants: on $1,000.00 the taxes are $25.00 and $49.40.
Why: both rules share a proof that holds for any rate. It would accept the electricity tax at 9.07%, the state rate for satellite television. The need was found by planting that fault (bench/mutation). -/
theorem utility_flat_rates : grossReceipts.rule.run [100000] = 2500 ∧ surplusLines.rule.run [100000] = 4940 := by decide +kernel

/-- **Fuel tax on 50,000 gallons in 2026 and 2027: printed state amount plus county parts we added.**
Law: Department of Revenue, 2026 Fuel Tax Rates, Exhibit I (florida/pubs/fuel_2026_chart.txt), and the same exhibit for 2027 in TIP 26B05-04 (florida/pubs/TIP_26B05-04.txt): "Gallons 50,000 50,000", "State Fuel Tax Rate $0.38025 $0.220", "Fuel Tax Paid $19,012.50 $11,000.00"; for 2027 "$0.39025 $0.226" and "$19,512.50 $11,300.00".
Says: for 50,000 gallons our tax is the printed amount plus exactly the parts that the printed rate leaves out. For gasoline in Miami-Dade those are the ninth cent and the additional local option tax, 1 + 3 cents a gallon. For diesel they are the ninth cent, the local option tax and
the enhanced transportation tax: 16.9 cents in 2026 and 17.3 cents in 2027.
Why: the state prints the product of gallons and rate for a large delivery, so this checks the unit (hundredths of a gallon, millionths of a dollar) against an outside amount.
Limits: the example is about the state's part and says so ("Total does not include local option taxes above the statewide minimum"). The county parts come from Exhibits A and B. The published example checks the state amount. A shared error in the rule’s county rate and the added county amount would pass. -/
theorem fuel_official :
    fuel.rule.run [5000000, 0] = 1901250 + 50000 * (1 + 3) ∧ fuel.rule.run [5000000, 1] = 1100000 + 50000 * (10 + 60 + 99) / 10 ∧
    fuel.rule.run [5000000, 2] = 1951250 + 50000 * (1 + 3) ∧ fuel.rule.run [5000000, 3] = 1130000 + 50000 * (10 + 60 + 103) / 10 := by decide +kernel

/-- **Official example: $1,113.09 of local communications tax at 1.10% and at 2.10%.**
Law: Instructions for Form DR-700016 (miami-dade/pubs/DR-700016N_2027.txt), Examples 1 and 2: "$1,113.09 divided by 0.0110 = $101,190.00" and "$1,113.09 divided by 0.0210 = $53,004.29".
Says: the rule gives $1,113.09 on sales of $101,190.00 at 1.10%, and the same $1,113.09 on sales of $53,004.29 at 2.10%.
Why: the state computes the sales from the tax. Running the rule on these sales must lead back to the tax, to the cent. -/
theorem localCommunications_official : localCommunications.run [10119000, 1100] = 111309 ∧ localCommunications.run [5300429, 2100] = 111309 := by decide +kernel

def utilityRules : List Rule := [communications.rule, localCommunications, grossReceipts.rule, gasIndex, fuel.rule, surplusLines.rule, surplusFee]
def utilityParams : List Param :=
  [cstState, cstExtra, cstGross, cstSatellite, cstPrinted, cstSatellitePrinted, grossReceiptsRate, gasUnit] ++ (gasBefore ++ gasAfter).flatMap Item.params ++ fuel.params ++
  [gasolineTotal26, dieselTotal26, gasolineTotal27, dieselTotal27, surplusRate, surplusFeeMax]

example : utilityRules.all (·.safe) = true := by decide +kernel
end TaxKernel.Florida
