import TaxKernel.Tables
import TaxKernel.MiamiDade.Property
/-!
# Miami-Dade County Local Business Tax receipt

Law: Miami-Dade County Code ch. 8A (not readable, bot challenge); ch. 205, Fla. Stat. for penalties and the transfer fee.

**The only complete fee schedule that could be opened is from 2012**: "Current Business Fees", appendix E of a draft report to the Citizens' Independent Transportation Trust, February 2012.
Search excerpts of the current Tax Collector pages show the same amounts for about ten categories, and the report says the rates had not changed since 1996, but the current schedule itself was not
read. Every amount below must be confirmed before use.

The schedule prints two prices, "City" and "Unincorp.": the first for a business inside a municipality (which needs that municipality's own receipt as well), the second in the unincorporated area.
The printed amounts already contain the 50% additional tax. Six headings have no amount in the archived copy (coin operated machines, communications, entertainment / fitness, finance /
investment / holding companies, liquefied petroleum gas, professionals) and are left out rather than guessed.

The 91 categories use only twelve different tariffs. The tariffs carry the quotes. The table that assigns a tariff to each category was read from the archived text by a script and compared with the
research record, which had been typed in separately; the two agreed on all 91.
-/
namespace TaxKernel.MiamiDade
open TaxKernel

/-- Every category of the schedule with a single amount, in the order printed, and its tariff (position in `tariffs`). -/
def categories : List (String × Nat) :=
  [("Administrative Office/Operation Center", 0),
   ("Adult Day Care Facility", 0),
   ("Advertising Space Rental", 0),
   ("Amusement Facility / Device (non coin)", 3),
   ("Apartments / Hotel / Motel / Boarding Home", 2),
   ("Assisted Living Facility", 8),
   ("Attorney", 6),
   ("Attorney Branch Office", 0),
   ("Auctioneering Service", 0),
   ("Auditorium / Playhouse / Stadium", 10),
   ("Auto / Truck / Van Sales", 0),
   ("Auto / Truck / Van Service", 0),
   ("Auto Tag Branch", 8),
   ("Bail Bonds Business", 8),
   ("Automated Teller Machine", 5),
   ("Bank/Savings/Trust Co.", 9),
   ("Banking Facility", 8),
   ("Barber / Beauty Shop / Service", 0),
   ("Blood Bank", 5),
   ("Body / Paint / Repair Shop", 0),
   ("Cable TV Franchise", 11),
   ("Carnival / Circus (sponsored)", 3),
   ("Carnival / Circus (not sponsored) - per day", 7),
   ("Catering Service", 0),
   ("Cemetery / Crematories", 9),
   ("Child Day Care Facility", 0),
   ("Cleaner / Laundry / Alterations", 0),
   ("Clinic / Medical Center / Dialysis", 8),
   ("Collection / Credit Service", 0),
   ("Contractors / Construction Industry", 1),
   ("Consultant", 5),
   ("Courier Drop Box", 3),
   ("Cruise Line / Dinner Cruise - per ship", 7),
   ("Dealer in Intangible Personal Property (confirmed additional employees only)", 4),
   ("Dealer Used Motor Vehicle Parts", 8),
   ("Educational / Training Institution", 0),
   ("Electrolysis Service", 0),
   ("Employee Leasing Service", 8),
   ("Farmers Market", 9),
   ("Film Industry", 9),
   ("Flea Market", 9),
   ("Fortune Teller", 10),
   ("Funeral Home", 0),
   ("Guard Patrol Agency", 0),
   ("Hall for Hire", 9),
   ("Health / Dental (Prepaid) Maintenance Organization", 9),
   ("Health Testing - Invasive", 0),
   ("Health Testing - Non Invasive", 0),
   ("Home Health Care Agency", 8),
   ("Home Health Care Provider", 5),
   ("Hospital / Emergency Room", 2),
   ("Ice Cream Vendor", 5),
   ("Insurance Adjuster", 5),
   ("Junk Dealer / Junk Yard", 8),
   ("Locksmith Service", 0),
   ("Lunch Wagon / Truck", 5),
   ("Manufacturing", 0),
   ("Massage Establishment", 0),
   ("Mobile Home Park", 2),
   ("Moving / Storage (Local)", 0),
   ("Multiple Service Business", 8),
   ("Nursing / Convalescent Home", 9),
   ("Packing / Processing (Farm Products)", 0),
   ("Pari-Mutuel Wagering", 11),
   ("Passenger Transportation Service", 0),
   ("Pawnbroker", 10),
   ("Peddler", 5),
   ("Permanent Exhibit / Admission Facility", 9),
   ("Pest Control Service", 0),
   ("Pharmacy Retail", 0),
   ("Physical / Occupational Therapy Ctr", 0),
   ("Prescription Drug Wholesaler", 0),
   ("Private Investigative Agency", 0),
   ("Professional Assn./ Branch Office", 0),
   ("Repossessing Service", 0),
   ("Sales (Non-Retail)", 0),
   ("Sales (Retail)", 0),
   ("Satellite TV", 11),
   ("Scrap Metal Processing", 8),
   ("Self Storage", 8),
   ("Service Industry", 0),
   ("Slaughter House", 0),
   ("Tangible Property Dealer", 0),
   ("Tattoo Studio", 0),
   ("Temporary Employment Agency", 8),
   ("Time Share Property", 2),
   ("Title Insurance / Abstract Co.", 8),
   ("Towing Truck", 2),
   ("Traveling Junk Dealer", 5),
   ("Used Motor Vehicle Parts Dealer", 8),
   ("Veterinary Clinic", 5)]

/-! ## Constants -/

def lbtSrc : String := "miami-dade/pubs/citt-reo-2012-lbt-fees.txt"
def lbtCite : String := "Current Business Fees, Appendix E of the February 2012 draft transit study prepared for Miami-Dade County Citizens’ Independent Transportation Trust"
def lbt (name shown quote : String) (value : Int) (unit : String := "cents") : Param := ⟨name, value, unit, shown, lbtCite, lbtSrc, quote⟩

def qStandard : String := "Administrative Office/Operation Center $45.00 $75.00 1 to 10 emp. $4.50 $7.50 Each add'l emp."
def qContractor : String := "Contractors / Construction Industry $45.00 $75.00 1 to 10 emp. $3.00 $5.00 Each add'l emp."
def qRooms : String := "Apartments / Hotel / Motel $60.00 $100.00 5 to 10 units Boarding Home $3.00 $5.00 Each add'l unit"
def qDevice : String := "Amusement Facility / Device (non coin) $37.50 $62.50 1st unit $22.50 $37.50 Each add'l unit"
def qIntangible : String := "Dealer in Intangible Personal Property $150.00 $250.00 $4.50 $7.50 Each add'l emp."

/-- The twelve tariffs, by position: 0 standard, 1 contractors, 2 rooms and trucks, 3 devices, 4 intangible property dealers, 5 to 11 without a size step (7 is per day or per ship). -/
def baseCity : List (Nat × Param) :=
  [(0, lbt "mdcLbtStandardCity" "$45.00" qStandard 4500), (1, lbt "mdcLbtContractorCity" "$45.00" qContractor 4500), (2, lbt "mdcLbtRoomsCity" "$60.00" qRooms 6000),
   (3, lbt "mdcLbtDeviceCity" "$37.50" qDevice 3750), (4, lbt "mdcLbtIntangibleCity" "$150.00" qIntangible 15000),
   (5, lbt "mdcLbtConsultantCity" "$60.00" "Consultant $60.00 $100.00" 6000), (6, lbt "mdcLbtAttorneyCity" "$70.00" "Attorney $70.00 $110.00" 7000),
   (8, lbt "mdcLbtAssistedLivingCity" "$150.00" "Assisted Living Facility $150.00 $250.00" 15000), (9, lbt "mdcLbtBankCity" "$270.00" "Bank/Savings/Trust Co. $270.00 $450.00" 27000),
   (10, lbt "mdcLbtPawnbrokerCity" "$450.00" "Pawnbroker $450.00 $750.00" 45000), (11, lbt "mdcLbtCableCity" "$1,050.00" "Cable TV Franchise $1,050.00 $1,750.00" 105000)]
def baseCounty : List (Nat × Param) :=
  [(0, lbt "mdcLbtStandardCounty" "$75.00" qStandard 7500), (1, lbt "mdcLbtContractorCounty" "$75.00" qContractor 7500), (2, lbt "mdcLbtRoomsCounty" "$100.00" qRooms 10000),
   (3, lbt "mdcLbtDeviceCounty" "$62.50" qDevice 6250), (4, lbt "mdcLbtIntangibleCounty" "$250.00" qIntangible 25000),
   (5, lbt "mdcLbtConsultantCounty" "$100.00" "Consultant $60.00 $100.00" 10000), (6, lbt "mdcLbtAttorneyCounty" "$110.00" "Attorney $70.00 $110.00" 11000),
   (8, lbt "mdcLbtAssistedLivingCounty" "$250.00" "Assisted Living Facility $150.00 $250.00" 25000), (9, lbt "mdcLbtBankCounty" "$450.00" "Bank/Savings/Trust Co. $270.00 $450.00" 45000),
   (10, lbt "mdcLbtPawnbrokerCounty" "$750.00" "Pawnbroker $450.00 $750.00" 75000), (11, lbt "mdcLbtCableCounty" "$1,750.00" "Cable TV Franchise $1,050.00 $1,750.00" 175000)]
def extraCity : List (Nat × Param) :=
  [(0, lbt "mdcLbtStandardExtraCity" "$4.50" qStandard 450), (1, lbt "mdcLbtContractorExtraCity" "$3.00" qContractor 300), (2, lbt "mdcLbtRoomsExtraCity" "$3.00" qRooms 300),
   (3, lbt "mdcLbtDeviceExtraCity" "$22.50" qDevice 2250), (4, lbt "mdcLbtIntangibleExtraCity" "$4.50" qIntangible 450), (7, lbt "mdcLbtShipCity" "$120.00" "Cruise Line / Dinner Cruise $120.00 $200.00 Per ship" 12000)]
def extraCounty : List (Nat × Param) :=
  [(0, lbt "mdcLbtStandardExtraCounty" "$7.50" qStandard 750), (1, lbt "mdcLbtContractorExtraCounty" "$5.00" qContractor 500), (2, lbt "mdcLbtRoomsExtraCounty" "$5.00" qRooms 500),
   (3, lbt "mdcLbtDeviceExtraCounty" "$37.50" qDevice 3750), (4, lbt "mdcLbtIntangibleExtraCounty" "$7.50" qIntangible 750), (7, lbt "mdcLbtShipCounty" "$200.00" "Cruise Line / Dinner Cruise $120.00 $200.00 Per ship" 20000)]
def includedEmployees : Param := lbt "mdcLbtStandardIncluded" "10" qStandard 10 "count"
/-- For tariff 4 the schedule does not print how many employees the base covers. Take only the additional count as input. -/
def includedUnits : List (Nat × Param) :=
  [(0, includedEmployees), (1, lbt "mdcLbtContractorIncluded" "10" qContractor 10 "count"), (2, lbt "mdcLbtRoomsIncluded" "10" qRooms 10 "count"),
   (3, lbt "mdcLbtDeviceIncluded" "1" qDevice 1 "count")]

/-- One size band: it starts at `start` and has two prices. -/
structure Band where
  start : Param
  city : Param
  county : Param
def eatingFirst : Param × Param := (lbt "mdcLbtSeats1City" "$45.00" "Eating Establishment $45.00 $75.00 1 to 30 seats" 4500, lbt "mdcLbtSeats1County" "$75.00" "Eating Establishment $45.00 $75.00 1 to 30 seats" 7500)
/-- Largest band first. -/
def eatingBands : List Band :=
  [⟨lbt "mdcLbtSeats4Start" "150" "$180.00 $300.00 150 & over" 150 "count", lbt "mdcLbtSeats4City" "$180.00" "$180.00 $300.00 150 & over" 18000, lbt "mdcLbtSeats4County" "$300.00" "$180.00 $300.00 150 & over" 30000⟩,
   ⟨lbt "mdcLbtSeats3Start" "75" "$135.00 $225.00 75 to 149 seats" 75 "count", lbt "mdcLbtSeats3City" "$135.00" "$135.00 $225.00 75 to 149 seats" 13500, lbt "mdcLbtSeats3County" "$225.00" "$135.00 $225.00 75 to 149 seats" 22500⟩,
   ⟨lbt "mdcLbtSeats2Start" "31" "$90.00 $150.00 31 to 74 seats" 31 "count", lbt "mdcLbtSeats2City" "$90.00" "$90.00 $150.00 31 to 74 seats" 9000, lbt "mdcLbtSeats2County" "$150.00" "$90.00 $150.00 31 to 74 seats" 15000⟩]
/-- The first parking band is printed "30-Jan", a spreadsheet's rewriting of "1-30"; the rule only needs the next band to start at 31. -/
def parkingFirst : Param × Param := (lbt "mdcLbtSpaces1City" "$45.00" "Parking Facility $45.00 $75.00 30-Jan" 4500, lbt "mdcLbtSpaces1County" "$75.00" "Parking Facility $45.00 $75.00 30-Jan" 7500)
def parkingBands : List Band :=
  [⟨lbt "mdcLbtSpaces4Start" "150" "$180.00 $300.00 150 and up" 150 "count", lbt "mdcLbtSpaces4City" "$180.00" "$180.00 $300.00 150 and up" 18000, lbt "mdcLbtSpaces4County" "$300.00" "$180.00 $300.00 150 and up" 30000⟩,
   ⟨lbt "mdcLbtSpaces3Start" "75" "$135.00 $225.00 75 - 149" 75 "count", lbt "mdcLbtSpaces3City" "$135.00" "$135.00 $225.00 75 - 149" 13500, lbt "mdcLbtSpaces3County" "$225.00" "$135.00 $225.00 75 - 149" 22500⟩,
   ⟨lbt "mdcLbtSpaces2Start" "31" "$90.00 $150.00 31 - 74" 31 "count", lbt "mdcLbtSpaces2City" "$90.00" "$90.00 $150.00 31 - 74" 9000, lbt "mdcLbtSpaces2County" "$150.00" "$90.00 $150.00 31 - 74" 15000⟩]
def officeFirst : Param × Param := (lbt "mdcLbtOffice1City" "$75.00" "Commercial/ Indus/ Office Space $75.00 $125.00" 7500, lbt "mdcLbtOffice1County" "$125.00" "Commercial/ Indus/ Office Space $75.00 $125.00" 12500)
def officeBands : List Band :=
  [⟨lbt "mdcLbtOffice2Start" "250,001" "$225.00 $375.00 250,001 & up" 250001 "count", lbt "mdcLbtOffice2City" "$225.00" "$225.00 $375.00 250,001 & up" 22500, lbt "mdcLbtOffice2County" "$375.00" "$225.00 $375.00 250,001 & up" 37500⟩]

def ch205 : String := "florida/statutes/txt/ch205.txt"
def lateOctober : Param := ⟨"mdcLbtLateOctober", 10000, "rate", "10 percent", "s. 205.053(1), Fla. Stat. (2026)", ch205,
  "delinquency penalty of 10 percent for the month of October, plus an additional 5 percent penalty for each subsequent month of delinquency until paid"⟩
def lateMonthly : Param := ⟨"mdcLbtLateMonthly", 5000, "rate", "5 percent", "s. 205.053(1), Fla. Stat. (2026)", ch205,
  "delinquency penalty of 10 percent for the month of October, plus an additional 5 percent penalty for each subsequent month of delinquency until paid"⟩
def lateCeiling : Param := ⟨"mdcLbtLateCeiling", 25000, "rate", "25 percent", "s. 205.053(1), Fla. Stat. (2026)", ch205,
  "the total delinquency penalty may not exceed 25 percent of the business tax for the delinquent establishment"⟩
def noReceiptRate : Param := ⟨"mdcLbtNoReceiptRate", 25000, "rate", "25 percent", "s. 205.053(2), Fla. Stat. (2026)", ch205, "is subject to a penalty of 25 percent of the tax due"⟩
def qTransfer : String := "upon payment of a transfer fee of up to 10 percent of the annual business tax, but not less than $3 nor more than $25"
def transferRate : Param := ⟨"mdcLbtTransferRate", 10000, "rate", "10 percent", "s. 205.033(2), (3), Fla. Stat. (2026)", ch205, qTransfer⟩
def transferLeast : Param := ⟨"mdcLbtTransferLeast", 300, "cents", "$3", "s. 205.033(2), (3), Fla. Stat. (2026)", ch205, qTransfer⟩
def transferMost : Param := ⟨"mdcLbtTransferMost", 2500, "cents", "$25", "s. 205.033(2), (3), Fla. Stat. (2026)", ch205, qTransfer⟩

/-! ## Rules -/

/-- Tariff of a category: the ones that are not standard, by position. -/
def tariffE (s : Expr) (k : Nat) : List (String × Nat) → Expr
  | [] => 0
  | (_, t) :: r => if t = 0 then tariffE s (k+1) r else .ifEq s (.lit k) (.lit t) (tariffE s (k+1) r)

def lbtTariff : Rule :=
  { fn := "LocalBusinessTaxTariff", title := "Tariff of a business category", jur := "miami-dade", cat := "helper", unit := "count", cite := lbtCite
    doc := "the position of a category's tariff; 0 is the standard one ($45 or $75 for up to 10 employees)."
    inputs := [⟨"category", "count", 0, 90, "Position of the category"⟩], body := tariffE (v 0) 0 categories }
def tariffPart (fn doc : String) (city county : List (Nat × Param)) : Rule :=
  { fn := fn, title := fn, jur := "miami-dade", cat := "helper", cite := lbtCite, doc := doc
    inputs := [⟨"tariff", "count", 0, 11, "Position of the tariff"⟩, ⟨"area", "count", 0, 1, "0 inside a municipality, 1 unincorporated"⟩]
    body := .ifEq (v 1) 0 (cellE (v 0) city) (cellE (v 0) county) }
def lbtBase : Rule := tariffPart "LocalBusinessTaxBase" "the first amount of a tariff, in cents." baseCity baseCounty
def lbtExtra : Rule := tariffPart "LocalBusinessTaxExtra" "the amount for each unit beyond the included ones, in cents." extraCity extraCounty
def lbtIncluded : Rule :=
  { fn := "LocalBusinessTaxIncluded", title := "Units included in a tariff", jur := "miami-dade", cat := "helper", unit := "count", cite := lbtCite
    doc := "the number to subtract from the count before charging supplements. Dealers enter additional employees directly.", inputs := [⟨"tariff", "count", 0, 11, "Position of the tariff"⟩], body := cellE (v 0) includedUnits }

def lbtAreaInput : Input := choice "area" "Where the business is" ["Inside a municipality", "Unincorporated area"]
def lbtWarning : String := "The fees come from Appendix E of a February 2012 draft report for Miami-Dade County Citizens’ Independent Transportation Trust. Confirm the amount with the county."
def receipt : Rule :=
  { fn := "LocalBusinessTax", title := "County Local Business Tax receipt", jur := "miami-dade", cat := "fee", records := ["mdc-local-business-tax-county"], cite := lbtCite ++ "; Miami-Dade County Code ch. 8A"
    doc := "the yearly county business tax, with a supplement for each unit beyond those included. " ++ lbtWarning
    inputs := [choice "category" "One business classification at one Miami-Dade location" (categories.map (·.1)), lbtAreaInput,
      ⟨"units", "count", 1, 1000000, "Peak employees during the tax year, trucks, days or ships. Enter 1 for flat fees, lodging, mobile home parks and dealers in intangible property"⟩,
      ⟨"roomsOrSpaces", "count", 5, 1000000, "Apartments, hotels, motels, boarding homes, mobile home parks or time shares only. The schedule starts at 5 units or spaces. Enter 5 for other categories"⟩,
      ⟨"additionalEmployees", "count", 0, 1000000, "Dealers in intangible property only. How many additional employees did the county confirm are chargeable? The schedule gives no threshold. Enter 0 for other categories"⟩]
    body := .letE "tariff" (lbtTariff.app [v 0]) <|
      .letE "size" (.ifEq (v 0) 33 (v 4) (.ifEq (v 0) 4 (v 3) (.ifEq (v 0) 58 (v 3) (.ifEq (v 0) 85 (v 3) (v 2))))) <|
      lbtBase.app [v 5, v 1] + .max 0 (v 6 - lbtIncluded.app [v 5]) * lbtExtra.app [v 5, v 1] }

def bandE (x : Expr) (price : Band → Param) (first : Param) : List Band → Expr
  | [] => first.e
  | b :: r => .ifLe b.start x (price b) (bandE x price first r)
def bandRule (fn title unit doc : String) (first : Param × Param) (bands : List Band) (hi : Int) : Rule :=
  { fn := fn, title := title, jur := "miami-dade", cat := "fee", records := ["mdc-local-business-tax-county"], cite := lbtCite ++ "; Miami-Dade County Code ch. 8A"
    doc := doc ++ " " ++ lbtWarning, inputs := [⟨unit, "count", 1, hi, "Number of " ++ unit⟩, lbtAreaInput]
    body := .ifEq (v 1) 0 (bandE (v 0) (·.city) first.1 bands) (bandE (v 0) (·.county) first.2 bands) }
def eatingReceipt : Rule := bandRule "LocalBusinessTaxEatingPlace" "County business tax: eating establishment" "seats" "the yearly county business tax of a restaurant or other eating place, by number of seats." eatingFirst eatingBands 1000000
def parkingReceipt : Rule := bandRule "LocalBusinessTaxParking" "County business tax: parking facility" "spaces" "the yearly county business tax of a parking facility, by number of spaces." parkingFirst parkingBands 1000000
def officeReceipt : Rule := bandRule "LocalBusinessTaxOfficeSpace" "County business tax: renting out commercial space" "squareFeet" "the yearly county business tax on commercial, industrial or office space, by total square feet." officeFirst officeBands 1000000000

def lbtLate : Rule :=
  { fn := "LocalBusinessTaxLatePenalty", title := "Local business tax: late renewal penalty", jur := "miami-dade", cat := "penalty", records := ["mdc-local-business-tax-penalties"], cite := "s. 205.053(1), Fla. Stat. (2026)"
    doc := "the penalty for renewing a business tax receipt late: 10% of the tax in October and 5% more for each later month, at most 25%. It applies to county and municipal receipts."
    inputs := [amt "tax" "Business tax due for renewal", ⟨"month", "count", 0, 120, "0 if on time (September 30 or the next working day after a weekend or holiday), otherwise 1 for October, 2 for November and so on"⟩]
    body := .ifEq (v 1) 0 0 (atRate (v 0) (.min (lateOctober + .max 0 (v 1 - 1) * lateMonthly) lateCeiling)) }
def lbtNoReceipt : Flat :=
  { fn := "LocalBusinessTaxNoReceiptPenalty", title := "Local business tax: operating without a receipt", jur := "miami-dade", cat := "penalty", records := ["mdc-local-business-tax-penalties"], cite := "s. 205.053(2), Fla. Stat. (2026)"
    doc := "the 25% penalty for starting business without a receipt.", input := amt "tax" "Business tax due", rate := noReceiptRate }
def lbtTransfer : Rule :=
  { fn := "LocalBusinessTaxTransferFee", title := "Local business tax: transfer fee", jur := "miami-dade", cat := "fee", records := ["mdc-local-business-tax-transfer"], cite := "s. 205.033(2), (3), Fla. Stat. (2026)"
    doc := "the county transfer charge subject to the statutory minimum and maximum."
    inputs := [amt "tax" "Annual business tax on the receipt", amt "localFee" "Locally authorized fee before statutory limits"]
    body := .max transferLeast (.min (v 1) (.min transferMost (atRate (v 0) transferRate))) }

/-! ## Theorems -/

def receiptSize (c u rooms extra : Int) : Int :=
  if c = 33 then extra else if c = 4 then rooms else if c = 58 then rooms else if c = 85 then rooms else u

/-- Price as a function of the count used on the selected row. -/
def receiptAt (c a u : Int) : Int :=
  lbtBase.run [lbtTariff.run [c], a] + max 0 (u - lbtIncluded.run [lbtTariff.run [c]]) * lbtExtra.run [lbtTariff.run [c], a]

theorem receipt_run (c a u rooms extra : Int) :
    receipt.run [c, a, u, rooms, extra] = receiptAt c a (receiptSize c u rooms extra) := rfl

theorem receipt_eval (c a u : Int) : receiptAt c a u =
    lbtBase.run [lbtTariff.run [c], a] + max 0 (u - lbtIncluded.run [lbtTariff.run [c]]) * lbtExtra.run [lbtTariff.run [c], a] := rfl

theorem tariff_facts : ∀ c : Fin 91,
    lbtTariff.run [(c.val : Int)] = ((categories[c.val]?.getD default).2 : Int) ∧ 0 ≤ lbtTariff.run [(c.val : Int)] ∧ lbtTariff.run [(c.val : Int)] ≤ 11 ∧
    (c.val ≠ 6 → 5 * lbtBase.run [lbtTariff.run [(c.val : Int)], 0] = 3 * lbtBase.run [lbtTariff.run [(c.val : Int)], 1]) ∧
    5 * lbtExtra.run [lbtTariff.run [(c.val : Int)], 0] = 3 * lbtExtra.run [lbtTariff.run [(c.val : Int)], 1] ∧
    0 ≤ lbtExtra.run [lbtTariff.run [(c.val : Int)], 0] ∧ 0 ≤ lbtIncluded.run [lbtTariff.run [(c.val : Int)]] ∧
    (3750 ≤ lbtBase.run [lbtTariff.run [(c.val : Int)], 0] ∨ (lbtIncluded.run [lbtTariff.run [(c.val : Int)]] = 0 ∧ lbtBase.run [lbtTariff.run [(c.val : Int)], 0] = 0 ∧
      lbtExtra.run [lbtTariff.run [(c.val : Int)], 0] = 12000)) := by decide +kernel

/-- The size column of the schedule, copied from the print and not from the tariffs above: how many units the first amount covers, and the amount for each further unit in a city and in the unincorporated area, in cents, with all categories that have it.
"Same as above" is written out. "Per day" and "Per ship" count from the first. A category without a size column has zeros. For dealers in intangible property the print does not say how many employees are covered; the rule takes the additional employees directly, so their count starts at the first. -/
def printedSteps : List ((Int × Int × Int) × List String) :=
  [((10, 450, 750),
    ["Administrative Office/Operation Center", "Adult Day Care Facility", "Advertising Space Rental", "Attorney Branch Office", "Auctioneering Service",
     "Auto / Truck / Van Sales", "Auto / Truck / Van Service", "Barber / Beauty Shop / Service", "Body / Paint / Repair Shop", "Catering Service",
     "Child Day Care Facility", "Cleaner / Laundry / Alterations", "Collection / Credit Service",
     "Educational / Training Institution", "Electrolysis Service", "Funeral Home",
     "Guard Patrol Agency", "Health Testing - Invasive", "Health Testing - Non Invasive", "Locksmith Service", "Manufacturing", "Massage Establishment",
     "Moving / Storage (Local)", "Packing / Processing (Farm Products)", "Passenger Transportation Service", "Pest Control Service", "Pharmacy Retail",
     "Physical / Occupational Therapy Ctr", "Prescription Drug Wholesaler", "Private Investigative Agency", "Professional Assn./ Branch Office", "Repossessing Service",
     "Sales (Non-Retail)", "Sales (Retail)", "Service Industry", "Slaughter House", "Tangible Property Dealer", "Tattoo Studio"]),
   ((0, 450, 750),
    ["Dealer in Intangible Personal Property (confirmed additional employees only)"]),
   ((1, 2250, 3750),
    ["Amusement Facility / Device (non coin)", "Carnival / Circus (sponsored)", "Courier Drop Box"]),
   ((10, 300, 500),
    ["Apartments / Hotel / Motel / Boarding Home", "Contractors / Construction Industry", "Hospital / Emergency Room", "Mobile Home Park", "Time Share Property",
     "Towing Truck"]),
   ((0, 0, 0),
    ["Assisted Living Facility", "Attorney", "Auditorium / Playhouse / Stadium", "Auto Tag Branch", "Bail Bonds Business", "Automated Teller Machine",
     "Bank/Savings/Trust Co.", "Banking Facility", "Blood Bank", "Cable TV Franchise", "Cemetery / Crematories", "Clinic / Medical Center / Dialysis", "Consultant",
     "Dealer Used Motor Vehicle Parts", "Employee Leasing Service", "Farmers Market", "Film Industry", "Flea Market", "Fortune Teller", "Hall for Hire",
     "Health / Dental (Prepaid) Maintenance Organization", "Home Health Care Agency", "Home Health Care Provider", "Ice Cream Vendor", "Insurance Adjuster",
     "Junk Dealer / Junk Yard", "Lunch Wagon / Truck", "Multiple Service Business", "Nursing / Convalescent Home", "Pari-Mutuel Wagering", "Pawnbroker", "Peddler",
     "Permanent Exhibit / Admission Facility", "Satellite TV", "Scrap Metal Processing", "Self Storage", "Temporary Employment Agency", "Title Insurance / Abstract Co.",
     "Traveling Junk Dealer", "Used Motor Vehicle Parts Dealer", "Veterinary Clinic"]),
   ((0, 12000, 20000),
    ["Carnival / Circus (not sponsored) - per day", "Cruise Line / Dinner Cruise - per ship"])]

/-- The printed units and steps of a category, found by its name. A name that is not in the print gets numbers that no rule returns. -/
def printedStep (name : String) : Int × Int × Int := ((printedSteps.find? (·.2.contains name)).map (·.1)).getD (-1, -1, -1)
def categoryName (c : Fin 91) : String := (categories[c.val]?.getD default).1

theorem steps_printed : ∀ c : Fin 91, lbtIncluded.run [lbtTariff.run [(c.val : Int)]] = (printedStep (categoryName c)).1 ∧
    lbtExtra.run [lbtTariff.run [(c.val : Int)], 0] = (printedStep (categoryName c)).2.1 ∧ lbtExtra.run [lbtTariff.run [(c.val : Int)], 1] = (printedStep (categoryName c)).2.2 := by decide +kernel

/-- **The receipt costs a fixed amount up to the printed size, then exactly the printed step for each further unit, for all 91 categories.**
Law: 2012 schedule, for example "$45.00 $75.00 1 to 10 emp." and "$4.50 $7.50 Each add'l emp."; for contractors "$3.00 $5.00 Each add'l emp."
Says: the receipt depends on one count, which `receiptSize` picks: rooms or spaces for lodging and mobile home parks, additional employees for dealers in intangible property, and otherwise the general count. `printedSteps` is a copy of the size column of the schedule. For each category one more unit changes nothing while the size is below the printed number. From there on it adds the printed city amount inside a municipality and the printed amount for the unincorporated area elsewhere.
Why: the edge is the tenth employee, not the eleventh or the ninth. The steps are compared with the print by the name of the category: a contractor in a city who hires an eleventh employee pays $3.00 more and not the $4.50 of an office. An earlier form of this theorem took the step from the rule's own table and would
have accepted the office tariff for contractors; a check of theorems against the law found that.
Limits: the amounts are from 2012. The 2012 lodging and mobile home rows start at five. For dealers in intangible property the county must confirm how many employees are chargeable. The first amounts are compared in `receipt_examples` and `receipt_ratio` only; the separate specification in
`Agreement/MiamiDade/BusinessTax.lean` has all of them.
Covers: LocalBusinessTax -/
theorem receipt_steps (c : Fin 91) (u : Int) :
    (∀ a rooms extra, receipt.run [(c.val : Int), a, u, rooms, extra] = receiptAt (c.val : Int) a (receiptSize (c.val : Int) u rooms extra)) ∧
    (u < (printedStep (categoryName c)).1 → ∀ a, receiptAt (c.val : Int) a (u + 1) = receiptAt (c.val : Int) a u) ∧
    ((printedStep (categoryName c)).1 ≤ u →
      receiptAt (c.val : Int) 0 (u + 1) = receiptAt (c.val : Int) 0 u + (printedStep (categoryName c)).2.1 ∧
      receiptAt (c.val : Int) 1 (u + 1) = receiptAt (c.val : Int) 1 u + (printedStep (categoryName c)).2.2) := by
  refine ⟨fun a rooms extra => receipt_run _ a u rooms extra, ?_⟩
  obtain ⟨hi, h0, h1⟩ := steps_printed c
  rw [← hi, ← h0, ← h1]
  simp only [receipt_eval]
  generalize lbtIncluded.run [lbtTariff.run [(c.val : Int)]] = i
  constructor
  · intro h a
    rw [show max 0 (u + 1 - i) = 0 by omega, show max 0 (u - i) = 0 by omega]
  · intro h
    rw [show max 0 (u + 1 - i) = max 0 (u - i) + 1 by omega]
    constructor <;> rw [Int.add_mul, Int.one_mul, Int.add_assoc]

/-- **Four receipts worked out by hand from the schedule.**
Law: 2012 schedule.
Says: a shop with 10 employees pays $45.00 in a city and $75.00 in the unincorporated area; with 11 it pays $49.50 and $82.50. A contractor with 25 employees in the unincorporated area pays
$150.00. A 100-room hotel in a city pays $330.00. A dinner cruise line with 3 ships in a city pays $360.00.
Why: pins the category positions and the area switch to concrete cases a reader can check against the printed page. -/
theorem receipt_examples :
    receipt.run [76, 0, 10, 5, 0] = 4500 ∧ receipt.run [76, 1, 10, 5, 0] = 7500 ∧ receipt.run [76, 0, 11, 5, 0] = 4950 ∧ receipt.run [76, 1, 11, 5, 0] = 8250 ∧ (categories[76]?.getD default).1 = "Sales (Retail)" ∧
    receipt.run [29, 1, 25, 5, 0] = 15000 ∧ (categories[29]?.getD default).1 = "Contractors / Construction Industry" ∧ receipt.run [4, 0, 1, 100, 0] = 33000 ∧ receipt.run [32, 0, 3, 5, 0] = 36000 := by decide +kernel

example : receipt.run [4, 0, 1, 5, 0] = 6000 ∧ receipt.run [58, 1, 1, 11, 0] = 10500 ∧
    receipt.run [85, 0, 1, 11, 0] = 6300 ∧ receipt.run [33, 0, 1, 5, 0] = 15000 ∧
    receipt.run [33, 1, 1, 5, 1] = 25750 := by decide +kernel

/-- **Finding: the city price is exactly three fifths of the unincorporated price for every category except attorneys.**
Law: 2012 schedule, columns "City" and "Unincorp."
Says: for 90 of the 91 categories and every size, five times the city price equals three times the unincorporated price. Attorneys pay $70 and $110, which is not in that ratio ($66 would be).
Why: the relation covers all prices and steps at once, so a mistyped amount would show. The single exception is either a deliberate rate or a misprint in the 2012 report.
Limits: the ratio is an observation about the table, not a rule of law that was found.
Covers: LocalBusinessTax -/
theorem receipt_ratio (c : Fin 91) (u : Int) :
    (c.val ≠ 6 → 5 * receiptAt (c.val : Int) 0 u = 3 * receiptAt (c.val : Int) 1 u) ∧ receiptAt 6 0 u = 7000 ∧ receiptAt 6 1 u = 11000 := by
  obtain ⟨_, _, _, hb, he, _⟩ := tariff_facts c
  refine ⟨fun h => ?_, ?_, ?_⟩
  · have hb := hb h
    rw [receipt_eval, receipt_eval]
    generalize max 0 (u - lbtIncluded.run [lbtTariff.run [(c.val : Int)]]) = k
    generalize lbtExtra.run [lbtTariff.run [(c.val : Int)], 0] = e0 at *
    generalize lbtExtra.run [lbtTariff.run [(c.val : Int)], 1] = e1 at *
    have h1 : 5 * (k * e0) = 3 * (k * e1) := by rw [← Int.mul_assoc, Int.mul_comm 5 k, Int.mul_assoc, he, ← Int.mul_assoc, Int.mul_comm k 3, Int.mul_assoc]
    omega
  · show 7000 + max 0 (u - 0) * 0 = (7000 : Int); omega
  · show 11000 + max 0 (u - 0) * 0 = (11000 : Int); omega

/-- **No receipt costs less than $37.50, and a larger business never pays less.**
Law: none; sanity property of the schedule.
Says: for every category, area and size of at least one unit, the tax is at least $37.50 and does not fall when the size grows; the unincorporated price is never below the city price.
Why: excludes a blank or negative entry in any of the 91 rows.
Covers: LocalBusinessTax -/
theorem receipt_bounds (c : Fin 91) (u w : Int) (hu : 1 ≤ u) (h : u ≤ w) :
    3750 ≤ receiptAt (c.val : Int) 0 u ∧ receiptAt (c.val : Int) 0 u ≤ receiptAt (c.val : Int) 1 u ∧
    receiptAt (c.val : Int) 0 u ≤ receiptAt (c.val : Int) 0 w ∧ receiptAt (c.val : Int) 1 u ≤ receiptAt (c.val : Int) 1 w := by
  obtain ⟨_, _, _, _, he, h0, hi, hm⟩ := tariff_facts c
  have low : 3750 ≤ receiptAt (c.val : Int) 0 u := by
    rw [receipt_eval]
    rcases hm with hm | ⟨i0, b0, e0⟩
    · have := Int.mul_nonneg (show 0 ≤ max 0 (u - lbtIncluded.run [lbtTariff.run [(c.val : Int)]]) by omega) h0
      omega
    · rw [i0, b0, e0]; omega
  have up : receiptAt (c.val : Int) 0 u ≤ receiptAt (c.val : Int) 1 u := by
    by_cases h6 : c.val = 6
    · have := (receipt_ratio c u).2; rw [h6]; show receiptAt 6 0 u ≤ receiptAt 6 1 u; omega
    · have := (receipt_ratio c u).1 h6; omega
  have mono : ∀ e : Int, 0 ≤ e → max 0 (u - lbtIncluded.run [lbtTariff.run [(c.val : Int)]]) * e ≤ max 0 (w - lbtIncluded.run [lbtTariff.run [(c.val : Int)]]) * e :=
    fun e he => Int.mul_le_mul_of_nonneg_right (by omega) he
  refine ⟨low, up, ?_, ?_⟩ <;> rw [receipt_eval, receipt_eval]
  · have := mono _ h0; omega
  · have := mono (lbtExtra.run [lbtTariff.run [(c.val : Int)], 1]) (by omega); omega

theorem eating_eval (s a : Int) : eatingReceipt.run [s, a] =
    if a = 0 then (if 150 ≤ s then 18000 else if 75 ≤ s then 13500 else if 31 ≤ s then 9000 else 4500) else (if 150 ≤ s then 30000 else if 75 ≤ s then 22500 else if 31 ≤ s then 15000 else 7500) := rfl

/-- **Restaurants and parking: one price per size band, with jumps at 31, 75 and 150.**
Law: 2012 schedule: "1 to 30 seats", "31 to 74 seats", "75 to 149 seats", "150 & over"; the same prices for parking spaces.
Says: the city prices are $45, $90, $135 and $180, exactly on those bands; the unincorporated prices are five thirds of them; the price never falls as seats are added; and a parking facility pays the same as a
restaurant with as many seats.
Why: this is a cliff, not a step per seat: the 31st seat doubles the tax. The band, not the number of employees, decides for these two categories.
Limits: the amounts are from 2012. The first parking band is printed as "30-Jan", read as 1 to 30. -/
theorem bands_correct (s t a : Int) (h : s ≤ t) :
    (s ≤ 30 → eatingReceipt.run [s, 0] = 4500) ∧ (31 ≤ s → s ≤ 74 → eatingReceipt.run [s, 0] = 9000) ∧ (75 ≤ s → s ≤ 149 → eatingReceipt.run [s, 0] = 13500) ∧
    (150 ≤ s → eatingReceipt.run [s, 0] = 18000) ∧ 5 * eatingReceipt.run [s, 0] = 3 * eatingReceipt.run [s, 1] ∧ eatingReceipt.run [s, a] ≤ eatingReceipt.run [t, a] ∧
    parkingReceipt.run [s, a] = eatingReceipt.run [s, a] := by
  have e0 : ∀ s, eatingReceipt.run [s, 0] = if 150 ≤ s then 18000 else if 75 ≤ s then 13500 else if 31 ≤ s then 9000 else 4500 := fun _ => rfl
  have e1 : ∀ s, eatingReceipt.run [s, 1] = if 150 ≤ s then 30000 else if 75 ≤ s then 22500 else if 31 ≤ s then 15000 else 7500 := fun _ => rfl
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, rfl⟩
  · rw [e0]; (repeat' split) <;> omega
  · rw [e0]; (repeat' split) <;> omega
  · rw [e0]; (repeat' split) <;> omega
  · rw [e0]; (repeat' split) <;> omega
  · rw [e0, e1]; (repeat' split) <;> omega
  · rw [eating_eval, eating_eval]; (repeat' split) <;> omega

/-- **Commercial space: the price triples above 250,000 square feet.**
Law: 2012 schedule: "1 - 250,000 aggregate sq. ft." and "250,001 & up".
Says: $75 in a city and $125 in the unincorporated area up to and including 250,000 square feet; $225 and $375 above.
Why: the area is the total of all space the owner rents out, so the edge matters when a building is added.
Limits: the amounts are from 2012. -/
theorem office_correct (f : Int) :
    (f ≤ 250000 → officeReceipt.run [f, 0] = 7500 ∧ officeReceipt.run [f, 1] = 12500) ∧ (250000 < f → officeReceipt.run [f, 0] = 22500 ∧ officeReceipt.run [f, 1] = 37500) := by
  have a : officeReceipt.run [f, 0] = if 250001 ≤ f then 22500 else 7500 := rfl
  have b : officeReceipt.run [f, 1] = if 250001 ≤ f then 37500 else 12500 := rfl
  rw [a, b]; constructor <;> intro h <;> split <;> omega

/-- **Late renewal: 10, 15, 20, then 25 percent and no more.**
Law: s. 205.053(1): "10 percent for the month of October, plus an additional 5 percent penalty for each subsequent month of delinquency until paid", at most "25 percent of the business tax".
Says: nothing by September 30; the nearest cent to 10% in October, 15% in November, 20% in December and 25% from January on. From January it equals the penalty for having no receipt at all.
Why: the ceiling is reached in the fourth month. A formula that charges 5% per month from the start, or forgets the ceiling, is wrong in most months.
Limits: rounding to the nearest cent is an assumption; the statute is silent. -/
theorem lbtLate_correct (t m : Int) :
    lbtLate.run [t, 0] = 0 ∧ Nearest (lbtLate.run [t, 1]) (t * 10000) 100000 ∧ Nearest (lbtLate.run [t, 2]) (t * 15000) 100000 ∧ Nearest (lbtLate.run [t, 3]) (t * 20000) 100000 ∧
    (4 ≤ m → Nearest (lbtLate.run [t, m]) (t * 25000) 100000 ∧ lbtLate.run [t, m] = lbtNoReceipt.rule.run [t]) := by
  refine ⟨rfl, halfUp_nearest (t * 10000) 100000 (by decide), halfUp_nearest (t * 15000) 100000 (by decide), halfUp_nearest (t * 20000) 100000 (by decide), fun h => ?_⟩
  have e : lbtLate.run [t, m] = lbtNoReceipt.rule.run [t] := by
    show (if m = 0 then 0 else halfUp.run [t * min (10000 + max 0 (m - 1) * 5000) 25000, 100000]) = halfUp.run [t * 25000, 100000]
    rw [ite_eq_right (by omega), show min (10000 + max 0 (m - 1) * 5000) 25000 = 25000 by omega]
  exact ⟨e ▸ lbtNoReceipt.correct t, e⟩

/-- **A lower local transfer fee applies within the statutory bounds.**
Law: s. 205.033(2)–(3), “up to 10 percent” with a $3 minimum and $25 maximum.
Says: the local charge is bounded below by $3 and above by the greater of $3 and the lesser of $25 and a tenth of the tax rounded to cents.
Why: applying the maximum automatically would overcharge a transfer where the county sets a smaller fee. The next two theorems cover the maximum. -/
theorem transfer_amount (t fee : Int) :
    lbtTransfer.run [t, fee] = max 300 (min fee (min 2500 ((t + 5) / 10))) := by
  show max 300 (min fee (min 2500 ((t * 10000 + 100000 / 2) / 100000))) = _
  omega

/-- **Maximum transfer fee: 10% of the tax, held between $3 and $25.**
Law: s. 205.033(2), (3): "up to 10 percent of the annual business tax, but not less than $3 nor more than $25".
Says: the fee is the nearest cent to 10% of the tax, raised to $3 or cut to $25. The minimum matters only for a tax below $29.95 and the maximum from $249.95 on. A $20 tax still pays $3, which is 15% of it.
Why: the minimum overrides the 10% limit in the same sentence of the statute; the reading matters only for very small municipal receipts.
Limits: the county may charge less than 10%. -/
theorem transfer_correct (t : Int) :
    (∃ k, Nearest k (t * 10000) 100000 ∧ lbtTransfer.run [t, 2500] = min (max k 300) 2500) ∧ 300 ≤ lbtTransfer.run [t, 2500] ∧ (2995 ≤ t → t < 24995 → lbtTransfer.run [t, 2500] = (t + 5) / 10) ∧
    (lbtTransfer.run [t, 2500] = 2500 ↔ 24995 ≤ t) ∧ lbtTransfer.run [2000, 2500] = 300 := by
  have e : lbtTransfer.run [t, 2500] = min (max ((t * 10000 + 100000 / 2) / 100000) 300) 2500 := by rw [transfer_amount]; omega
  exact ⟨⟨_, halfUp_nearest (t * 10000) 100000 (by decide), e⟩, by rw [e]; omega, by rw [e]; omega, by rw [e]; omega, by decide +kernel⟩

/-- **The maximum county transfer fee clears the $3 floor.**
Law: s. 205.033(2) against the county schedule.
Says: for every category, area and size of at least one in the schedule, the maximum transfer fee is the smaller of $25 and 10% of the tax rounded to cents.
Why: the county schedule already puts the maximum charge above the floor. A lower local charge can still trigger the floor.
Limits: relies on the 2012 amounts.
Covers: LocalBusinessTax -/
theorem transfer_county (c : Fin 91) (u : Int) (hu : 1 ≤ u) :
    lbtTransfer.run [receiptAt (c.val : Int) 0 u, 2500] = min ((receiptAt (c.val : Int) 0 u + 5) / 10) 2500 ∧
    lbtTransfer.run [receiptAt (c.val : Int) 1 u, 2500] = min ((receiptAt (c.val : Int) 1 u + 5) / 10) 2500 := by
  obtain ⟨a, b, _⟩ := receipt_bounds c u u hu (Int.le_refl u)
  have e : ∀ t : Int, lbtTransfer.run [t, 2500] = min (max ((t * 10000 + 100000 / 2) / 100000) 300) 2500 := by intro t; rw [transfer_amount]; omega
  rw [e, e]; omega

/-- **Starting business without a receipt costs 25% of the tax.**
Law: s. 205.053(2): "a penalty of 25 percent of the tax due".
Says: a worked amount, written from the words of the law: on $45.00 of tax the penalty is $11.25.
Why: the shared proof holds for any rate; this ties the penalty to its own. -/
theorem noReceipt_rate : lbtNoReceipt.rule.run [4500] = 1125 := by decide +kernel

def businessTaxRules : List Rule :=
  [lbtTariff, lbtBase, lbtExtra, lbtIncluded, receipt, eatingReceipt, parkingReceipt, officeReceipt, lbtLate, lbtNoReceipt.rule, lbtTransfer]
def bandParams (first : Param × Param) (bands : List Band) : List Param := [first.1, first.2] ++ bands.flatMap fun b => [b.start, b.city, b.county]
def businessTaxParams : List Param :=
  (baseCity ++ baseCounty ++ extraCity ++ extraCounty ++ includedUnits).map (·.2) ++ bandParams eatingFirst eatingBands ++ bandParams parkingFirst parkingBands ++ bandParams officeFirst officeBands ++
  [lateOctober, lateMonthly, lateCeiling, noReceiptRate, transferRate, transferLeast, transferMost]
example : businessTaxRules.all (·.safe) = true := by decide +kernel
end TaxKernel.MiamiDade
