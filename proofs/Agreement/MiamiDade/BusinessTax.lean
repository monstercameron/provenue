import Agreement.Basic
import TaxKernel.MiamiDade.BusinessTax
/-! Miami-Dade local business tax: our own restatement of the 2012 schedule ("Current Business Fees") and of ss. 205.033 and 205.053, Fla. Stat. (2026). The table was read from the archived text of
the schedule by a script, row by row; it does not use the twelve tariffs of the rule. -/
namespace Agreement.MiamiDadeBusinessTax
open TaxKernel TaxKernel.MiamiDade Spec

/-- The rows of the schedule with an amount, in the order of the print: city price, price in the unincorporated area, employees (rooms, units) included, city price and other price of each further one.
"Same as above" is written out. A price "Per day" or "Per ship" has nothing included. -/
def Own.schedule : List (List Int) :=
   [[4500, 7500, 10, 450, 750],  -- 0 Administrative Office/Operation Center
    [4500, 7500, 10, 450, 750],  -- 1 Adult Day Care Facility
    [4500, 7500, 10, 450, 750],  -- 2 Advertising Space Rental
    [3750, 6250, 1, 2250, 3750],  -- 3 Amusement Facility / Device (non coin)
    [6000, 10000, 10, 300, 500],  -- 4 Apartments / Hotel / Motel
    [15000, 25000, 0, 0, 0],  -- 5 Assisted Living Facility
    [7000, 11000, 0, 0, 0],  -- 6 Attorney
    [4500, 7500, 10, 450, 750],  -- 7 Attorney Branch Office
    [4500, 7500, 10, 450, 750],  -- 8 Auctioneering Service
    [45000, 75000, 0, 0, 0],  -- 9 Auditorium / Playhouse / Stadium
    [4500, 7500, 10, 450, 750],  -- 10 Auto / Truck / Van Sales
    [4500, 7500, 10, 450, 750],  -- 11 Auto / Truck / Van Service
    [15000, 25000, 0, 0, 0],  -- 12 Auto Tag Branch
    [15000, 25000, 0, 0, 0],  -- 13 Bail Bonds Business
    [6000, 10000, 0, 0, 0],  -- 14 Automated Teller Machine
    [27000, 45000, 0, 0, 0],  -- 15 Bank/Savings/Trust Co.
    [15000, 25000, 0, 0, 0],  -- 16 Banking Facility
    [4500, 7500, 10, 450, 750],  -- 17 Barber / Beauty Shop / Service
    [6000, 10000, 0, 0, 0],  -- 18 Blood Bank
    [4500, 7500, 10, 450, 750],  -- 19 Body / Paint / Repair Shop
    [105000, 175000, 0, 0, 0],  -- 20 Cable TV Franchise
    [3750, 6250, 1, 2250, 3750],  -- 21 Carnival / Circus (sponsored)
    [0, 0, 0, 12000, 20000],  -- 22 Carnival / Circus (not sponsored)
    [4500, 7500, 10, 450, 750],  -- 23 Catering Service
    [27000, 45000, 0, 0, 0],  -- 24 Cemetery / Crematories
    [4500, 7500, 10, 450, 750],  -- 25 Child Day Care Facility
    [4500, 7500, 10, 450, 750],  -- 26 Cleaner / Laundry / Alterations
    [15000, 25000, 0, 0, 0],  -- 27 Clinic / Medical Center / Dialysis
    [4500, 7500, 10, 450, 750],  -- 28 Collection / Credit Service
    [4500, 7500, 10, 300, 500],  -- 29 Contractors / Construction Industry
    [6000, 10000, 0, 0, 0],  -- 30 Consultant
    [3750, 6250, 1, 2250, 3750],  -- 31 Courier Drop Box
    [0, 0, 0, 12000, 20000],  -- 32 Cruise Line / Dinner Cruise
    [15000, 25000, 0, 450, 750],  -- 33 Dealer in Intangible Personal Property
    [15000, 25000, 0, 0, 0],  -- 34 Dealer Used Motor Vehicle Parts
    [4500, 7500, 10, 450, 750],  -- 35 Educational / Training Institution
    [4500, 7500, 10, 450, 750],  -- 36 Electrolysis Service
    [15000, 25000, 0, 0, 0],  -- 37 Employee Leasing Service
    [27000, 45000, 0, 0, 0],  -- 38 Farmers Market
    [27000, 45000, 0, 0, 0],  -- 39 Film Industry
    [27000, 45000, 0, 0, 0],  -- 40 Flea Market
    [45000, 75000, 0, 0, 0],  -- 41 Fortune Teller
    [4500, 7500, 10, 450, 750],  -- 42 Funeral Home
    [4500, 7500, 10, 450, 750],  -- 43 Guard Patrol Agency
    [27000, 45000, 0, 0, 0],  -- 44 Hall for Hire
    [27000, 45000, 0, 0, 0],  -- 45 Health / Dental (Prepaid) Maintenance
    [4500, 7500, 10, 450, 750],  -- 46 Health Testing - Invasive
    [4500, 7500, 10, 450, 750],  -- 47 Health Testing - Non Invasive
    [15000, 25000, 0, 0, 0],  -- 48 Home Health Care Agency
    [6000, 10000, 0, 0, 0],  -- 49 Home Health Care Provider
    [6000, 10000, 10, 300, 500],  -- 50 Hospital / Emergency Room
    [6000, 10000, 0, 0, 0],  -- 51 Ice Cream Vendor
    [6000, 10000, 0, 0, 0],  -- 52 Insurance Adjuster
    [15000, 25000, 0, 0, 0],  -- 53 Junk Dealer / Junk Yard
    [4500, 7500, 10, 450, 750],  -- 54 Locksmith Service
    [6000, 10000, 0, 0, 0],  -- 55 Lunch Wagon / Truck
    [4500, 7500, 10, 450, 750],  -- 56 Manufacturing
    [4500, 7500, 10, 450, 750],  -- 57 Massage Establishment
    [6000, 10000, 10, 300, 500],  -- 58 Mobile Home Park
    [4500, 7500, 10, 450, 750],  -- 59 Moving / Storage (Local)
    [15000, 25000, 0, 0, 0],  -- 60 Multiple Service Business
    [27000, 45000, 0, 0, 0],  -- 61 Nursing / Convalescent Home
    [4500, 7500, 10, 450, 750],  -- 62 Packing / Processing
    [105000, 175000, 0, 0, 0],  -- 63 Pari-Mutuel Wagering
    [4500, 7500, 10, 450, 750],  -- 64 Passenger Transportation Service
    [45000, 75000, 0, 0, 0],  -- 65 Pawnbroker
    [6000, 10000, 0, 0, 0],  -- 66 Peddler
    [27000, 45000, 0, 0, 0],  -- 67 Permanent Exhibit /
    [4500, 7500, 10, 450, 750],  -- 68 Pest Control Service
    [4500, 7500, 10, 450, 750],  -- 69 Pharmacy Retail
    [4500, 7500, 10, 450, 750],  -- 70 Physical / Occupational Therapy Ctr
    [4500, 7500, 10, 450, 750],  -- 71 Prescription Drug Wholesaler
    [4500, 7500, 10, 450, 750],  -- 72 Private Investigative Agency
    [4500, 7500, 10, 450, 750],  -- 73 Professional Assn./ Branch Office
    [4500, 7500, 10, 450, 750],  -- 74 Repossessing Service
    [4500, 7500, 10, 450, 750],  -- 75 Sales (Non-Retail)
    [4500, 7500, 10, 450, 750],  -- 76 Sales (Retail)
    [105000, 175000, 0, 0, 0],  -- 77 Satellite TV
    [15000, 25000, 0, 0, 0],  -- 78 Scrap Metal Processing
    [15000, 25000, 0, 0, 0],  -- 79 Self Storage
    [4500, 7500, 10, 450, 750],  -- 80 Service Industry
    [4500, 7500, 10, 450, 750],  -- 81 Slaughter House
    [4500, 7500, 10, 450, 750],  -- 82 Tangible Property Dealer
    [4500, 7500, 10, 450, 750],  -- 83 Tattoo Studio
    [15000, 25000, 0, 0, 0],  -- 84 Temporary Employment Agency
    [6000, 10000, 10, 300, 500],  -- 85 Time Share Property
    [15000, 25000, 0, 0, 0],  -- 86 Title Insurance / Abstract Co.
    [6000, 10000, 10, 300, 500],  -- 87 Towing Truck
    [6000, 10000, 0, 0, 0],  -- 88 Traveling Junk Dealer
    [15000, 25000, 0, 0, 0],  -- 89 Used Motor Vehicle Parts Dealer
    [6000, 10000, 0, 0, 0]]  -- 90 Veterinary Clinic

def Own.cell (category column : Int) : Int := line column (Own.schedule.getD category.toNat [])

/-- The printed price, and the printed step for each unit beyond those included. -/
def Own.receipt (category area units rooms extra : Int) : Int :=
  let count := if category ∈ [4, 58, 85] then rooms else if category = 33 then extra else units
  Own.cell category area + excess count (Own.cell category 2) * Own.cell category (3 + area)

/-- "1 to 30 seats", "31 to 74 seats", "75 to 149 seats", "150 & over": $45, $90, $135, $180 in a city and $75, $150, $225, $300 elsewhere. The schedule has the same steps for parking spaces. -/
def Own.seats (n area : Int) : Int :=
  let step := if n ≤ 30 then 1 else if n ≤ 74 then 2 else if n ≤ 149 then 3 else 4
  if area = 0 then 4500 * step else 7500 * step

/-- "1 - 250,000 aggregate sq. ft." $75 and $125, "250,001 & up" $225 and $375. -/
def Own.office (squareFeet area : Int) : Int :=
  if squareFeet ≤ 250000 then line area [7500, 12500] else line area [22500, 37500]

/-- s. 205.053(1): "10 percent for the month of October, plus an additional 5 percent penalty for each subsequent month"; "may not exceed 25 percent of the business tax". -/
def Own.latePenalty (tax month : Int) : Int := if month = 0 then 0 else percentOf tax (upTo (10000 + 5000 * (month - 1)) 25000)
/-- s. 205.053(2): "a penalty of 25 percent of the tax due". -/
def Own.noReceipt (tax : Int) : Int := percentOf tax 25000
/-- s. 205.033(2), (3): "a transfer fee of up to 10 percent of the annual business tax, but not less than $3 nor more than $25". The county sets the fee within these limits. -/
def Own.transferFee (tax localFee : Int) : Int := atLeast (upTo localFee (upTo (percentOf tax 10000) 2500)) 300

/-- Row by row, the rule's tariffs give the numbers of the print. -/
theorem schedule_rows : ∀ k ∈ List.range 91, ∀ a ∈ [(0 : Int), 1],
    lbtBase.run [lbtTariff.run [Int.ofNat k], a] = Own.cell (Int.ofNat k) a ∧ lbtIncluded.run [lbtTariff.run [Int.ofNat k]] = Own.cell (Int.ofNat k) 2 ∧
    lbtExtra.run [lbtTariff.run [Int.ofNat k], a] = Own.cell (Int.ofNat k) (3 + a) := by decide +kernel

/-- The rooms and spaces input starts at five. For row 33 the count is already the number of
chargeable additional employees, so there is no allowance left to subtract. -/
theorem receipt_fixed : Fixes receipt Own.receipt := by
  apply fixes
  intro c hc hc' a ha ha' u _ _ rooms _ _ extra _ _
  change receipt.run [c, a, u, rooms, extra] = Own.receipt c a u rooms extra
  change 0 ≤ c at hc
  change c ≤ 90 at hc'
  change 0 ≤ a at ha
  change a ≤ 1 at ha'
  obtain ⟨b, i, e⟩ := schedule_rows c.toNat (List.mem_range.2 (by omega)) a (by
    have h : a = 0 ∨ a = 1 := by omega
    rcases h with h | h <;> rw [h] <;> decide)
  rw [show Int.ofNat c.toNat = c by simp; omega] at b i e
  have size : receiptSize c u rooms extra = if c ∈ [4, 58, 85] then rooms else if c = 33 then extra else u := by
    simp only [receiptSize, List.mem_cons, List.not_mem_nil, or_false]
    grind
  rw [receipt_run, receipt_eval, b, i, e, size]
  simp only [Own.receipt, excess_eq]

theorem eatingReceipt_fixed : Fixes eatingReceipt Own.seats := by inputs n a; each_choice a <;> law [Own.seats]
theorem parkingReceipt_fixed : Fixes parkingReceipt Own.seats := by inputs n a; each_choice a <;> law [Own.seats]
theorem officeReceipt_fixed : Fixes officeReceipt Own.office := by inputs n a; each_choice a <;> law [Own.office]
theorem lbtLate_fixed : Fixes lbtLate Own.latePenalty := by
  inputs t m; unfold Own.latePenalty percentOf; rw [halfUp_eq (by decide), upTo_eq]
  split
  · rfl
  · rw [show max 0 (m - 1) * 5000 = 5000 * (m - 1) by omega]
theorem lbtNoReceipt_fixed : Fixes lbtNoReceipt.rule Own.noReceipt := by inputs t; law [Own.noReceipt]
theorem lbtTransfer_fixed : Fixes lbtTransfer Own.transferFee := by inputs t f; law [Own.transferFee]

end Agreement.MiamiDadeBusinessTax
