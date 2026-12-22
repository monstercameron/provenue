import TaxKernel.Families
/-!
# Miami-Dade property tax: the adopted millage charts of 2025 and 2026

Law: the Property Appraiser's "2026 Adopted Millage Rates" and "2025 Adopted Millage Rates" (archived in `law/miami-dade/millage/`), which collect the rates adopted by the county, the
cities, the School Board and the regional districts. A mill is one dollar of tax per $1,000 of taxable value.

Every number printed in the two charts is a constant here, with the row it stands in as its quote. The text of the tables was generated from the archived charts by a script that used the
position of each number on the page to decide its column, so a blank cell cannot shift a rate into the wrong column. The theorem `chart_adds_up` then checks every row against its printed total.

Rounding is an assumption: no rule was found in chapters 192 to 200 of the Florida Statutes. Bills list each authority with its own amount in cents, so each authority is rounded
separately, halves up. `bill_near_total_rate` says how much that choice can matter.

Exemptions, the assessment cap, early-payment discounts and late penalties are state law and belong to `Florida/Filing.lean`. The inputs here are taxable values after exemptions.
-/
namespace TaxKernel.MiamiDade
open TaxKernel

/-- The rows of the chart: millage code and area. The first two digits of the code on a tax bill name the municipality; 30 is the unincorporated county. -/
def areas : List String :=
  ["0100 Miami",
   "0101 Miami (DDA)",
   "0200 Miami Beach",
   "0201 Miami Beach (special district)",
   "0300 Coral Gables",
   "0400 Hialeah",
   "0500 Miami Springs",
   "0600 North Miami",
   "0700 North Miami Beach",
   "0701 North Miami Beach (city debt levy only)",
   "0800 Opa-Locka",
   "0900 South Miami",
   "1000 Homestead",
   "1100 Miami Shores",
   "1200 Bal Harbour",
   "1300 Bay Harbor Island",
   "1400 Surfside",
   "1500 West Miami",
   "1600 Florida City",
   "1700 Biscayne Park",
   "1800 El Portal",
   "1900 Golden Beach",
   "2000 Pinecrest",
   "2100 Indian Creek",
   "2200 Medley",
   "2300 North Bay Village",
   "2400 Key Biscayne",
   "2500 Sweetwater",
   "2600 Virginia Gardens",
   "2700 Hialeah Gardens",
   "2800 Aventura",
   "3000 Uninc. County",
   "3100 Sunny Isles",
   "3200 Miami Lakes",
   "3300 Palmetto Bay",
   "3400 Miami Gardens",
   "3500 Doral",
   "3600 Cutler Bay"]

/-! ### 2025 chart -/
def src25 : String := "miami-dade/millage/2025-adopted-millage-chart.txt"
def cite25 : String := "Miami-Dade Property Appraiser, 2025 Adopted Millage Rates"
/-- A number of the 2025 chart, in ten-thousandths of a mill. -/
def m25 (name shown quote : String) (value : Int) : Param := ⟨name, value, "mill4", shown, cite25, src25, quote⟩
def city25 : List (Nat × Param) :=
  [(0, m25 "mdcMill25City0100" "7.1080" "0100 Miami 7.1080 0.2536 5.4990" 71080),
   (1, m25 "mdcMill25City0101" "7.1080" "0101 Miami (DDA) 7.1080 0.2536 0.3900 5.4990" 71080),
   (2, m25 "mdcMill25City0200" "5.8560" "0200 Miami Beach 5.8560 0.2779 5.4990" 58560),
   (3, m25 "mdcMill25City0201" "5.8560" "0201 Miami Beach 5.8560 0.2779 0.7305 5.4990" 58560),
   (4, m25 "mdcMill25City0300" "5.5590" "0300 Coral Gables 5.5590 5.4990" 55590),
   (5, m25 "mdcMill25City0400" "6.3018" "0400 Hialeah 6.3018 5.4990" 63018),
   (6, m25 "mdcMill25City0500" "6.8100" "0500 Miami Springs 6.8100 5.4990" 68100),
   (7, m25 "mdcMill25City0600" "7.4000" "0600 North Miami 7.4000 5.4990" 74000),
   (8, m25 "mdcMill25City0700" "6.1000" "0700 North Miami Beach 6.1000 0.2000 5.4990" 61000),
   (10, m25 "mdcMill25City0800" "8.9797" "0800 Opa-Locka 8.9797 5.4990" 89797),
   (11, m25 "mdcMill25City0900" "3.9500" "0900 South Miami 3.9500 5.4990" 39500),
   (12, m25 "mdcMill25City1000" "5.9604" "1000 Homestead 5.9604 0.2446 5.4990" 59604),
   (13, m25 "mdcMill25City1100" "7.8000" "1100 Miami Shores 7.8000 0.1331 5.4990" 78000),
   (14, m25 "mdcMill25City1200" "2.1439" "1200 Bal Harbour 2.1439 5.4990" 21439),
   (15, m25 "mdcMill25City1300" "3.4583" "1300 Bay Harbor Island 3.4583 5.4990" 34583),
   (16, m25 "mdcMill25City1400" "3.8830" "1400 Surfside 3.8830 5.4990" 38830),
   (17, m25 "mdcMill25City1500" "5.7700" "1500 West Miami 5.7700 5.4990" 57700),
   (18, m25 "mdcMill25City1600" "6.4304" "1600 Florida City 6.4304 5.4990" 64304),
   (19, m25 "mdcMill25City1700" "9.3000" "1700 Biscayne Park 9.3000 5.4990" 93000),
   (20, m25 "mdcMill25City1800" "8.2000" "1800 El Portal 8.2000 5.4990" 82000),
   (21, m25 "mdcMill25City1900" "7.8000" "1900 Golden Beach 7.8000 0.6000 5.4990" 78000),
   (22, m25 "mdcMill25City2000" "2.5030" "2000 Pinecrest 2.5030 5.4990" 25030),
   (23, m25 "mdcMill25City2100" "5.5000" "2100 Indian Creek 5.5000 5.4990" 55000),
   (24, m25 "mdcMill25City2200" "3.8500" "2200 Medley 3.8500 5.4990" 38500),
   (25, m25 "mdcMill25City2300" "5.7062" "2300 North Bay Village 5.7062 1.1666 5.4990" 57062),
   (26, m25 "mdcMill25City2400" "2.8846" "2400 Key Biscayne 2.8846 5.4990" 28846),
   (27, m25 "mdcMill25City2500" "3.5634" "2500 Sweetwater 3.5634 5.4990" 35634),
   (28, m25 "mdcMill25City2600" "4.8500" "2600 Virginia Gardens 4.8500 5.4990" 48500),
   (29, m25 "mdcMill25City2700" "4.6782" "2700 Hialeah Gardens 4.6782 5.4990" 46782),
   (30, m25 "mdcMill25City2800" "1.7261" "2800 Aventura 1.7261 5.4990" 17261),
   (31, m25 "mdcMill25City3000" "1.9090" "3000 Uninc. County 1.9090 5.4990" 19090),
   (32, m25 "mdcMill25City3100" "1.7000" "3100 Sunny Isles 1.7000 5.4990" 17000),
   (33, m25 "mdcMill25City3200" "2.1577" "3200 Miami Lakes 2.1577 5.4990" 21577),
   (34, m25 "mdcMill25City3300" "2.3018" "3300 Palmetto Bay 2.3018 5.4990" 23018),
   (35, m25 "mdcMill25City3400" "6.9363" "3400 Miami Gardens 6.9363 0.4331 5.4990" 69363),
   (36, m25 "mdcMill25City3500" "1.7166" "3500 Doral 1.7166 0.4810 5.4990" 17166),
   (37, m25 "mdcMill25City3600" "2.8332" "3600 Cutler Bay 2.8332 5.4990" 28332)]
def debt25 : List (Nat × Param) :=
  [(0, m25 "mdcMill25CityDebt0100" "0.2536" "0100 Miami 7.1080 0.2536 5.4990" 2536),
   (1, m25 "mdcMill25CityDebt0101" "0.2536" "0101 Miami (DDA) 7.1080 0.2536 0.3900 5.4990" 2536),
   (2, m25 "mdcMill25CityDebt0200" "0.2779" "0200 Miami Beach 5.8560 0.2779 5.4990" 2779),
   (3, m25 "mdcMill25CityDebt0201" "0.2779" "0201 Miami Beach 5.8560 0.2779 0.7305 5.4990" 2779),
   (8, m25 "mdcMill25CityDebt0700" "0.2000" "0700 North Miami Beach 6.1000 0.2000 5.4990" 2000),
   (9, m25 "mdcMill25CityDebt0701" "0.2000" "0701 North Miami Beach 0.2000 5.4990" 2000),
   (12, m25 "mdcMill25CityDebt1000" "0.2446" "1000 Homestead 5.9604 0.2446 5.4990" 2446),
   (13, m25 "mdcMill25CityDebt1100" "0.1331" "1100 Miami Shores 7.8000 0.1331 5.4990" 1331),
   (21, m25 "mdcMill25CityDebt1900" "0.6000" "1900 Golden Beach 7.8000 0.6000 5.4990" 6000),
   (25, m25 "mdcMill25CityDebt2300" "1.1666" "2300 North Bay Village 5.7062 1.1666 5.4990" 11666),
   (35, m25 "mdcMill25CityDebt3400" "0.4331" "3400 Miami Gardens 6.9363 0.4331 5.4990" 4331),
   (36, m25 "mdcMill25CityDebt3500" "0.4810" "3500 Doral 1.7166 0.4810 5.4990" 4810)]
def misc25 : List (Nat × Param) :=
  [(1, m25 "mdcMill25District0101" "0.3900" "0101 Miami (DDA) 7.1080 0.2536 0.3900 5.4990" 3900),
   (3, m25 "mdcMill25District0201" "0.7305" "0201 Miami Beach 5.8560 0.2779 0.7305 5.4990" 7305)]
def schoolOp25 : Param := m25 "mdcMill25SchoolOperating" "5.4990" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 54990
def schoolVoted25 : Param := m25 "mdcMill25SchoolVoted" "1.0000" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 10000
def schoolDebt25 : Param := m25 "mdcMill25SchoolDebt" "0.1340" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 1340
def water25 : Param := m25 "mdcMill25WaterDistrict" "0.0948" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 948
def everglades25 : Param := m25 "mdcMill25Everglades" "0.0327" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 327
def basin25 : Param := m25 "mdcMill25OkeechobeeBasin" "0.1026" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 1026
def find25 : Param := m25 "mdcMill25InlandNavigation" "0.0270" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 270
def county25 : Param := m25 "mdcMill25County" "4.5740" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 45740
def countyDebt25 : Param := m25 "mdcMill25CountyDebt" "0.4171" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 4171
def children25 : Param := m25 "mdcMill25ChildrensTrust" "0.4638" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 4638
def fire25 : Param := m25 "mdcMill25Fire" "2.3965" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 23965
def library25 : Param := m25 "mdcMill25Library" "0.2812" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 2812
def totals25 : List Param :=
  [m25 "mdcMill25Total0100" "19.9878" "0100 Miami 7.1080 0.2536 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 0.2812 0.4638 19.9878" 199878,
   m25 "mdcMill25Total0101" "20.3778" "0101 Miami (DDA) 7.1080 0.2536 0.3900 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 0.2812 0.4638 20.3778" 203778,
   m25 "mdcMill25Total0200" "18.7601" "0200 Miami Beach 5.8560 0.2779 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 0.2812 0.4638 18.7601" 187601,
   m25 "mdcMill25Total0201" "19.4906" "0201 Miami Beach 5.8560 0.2779 0.7305 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 0.2812 0.4638 19.4906" 194906,
   m25 "mdcMill25Total0300" "18.1852" "0300 Coral Gables 5.5590 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 0.2812 0.4638 18.1852" 181852,
   m25 "mdcMill25Total0400" "18.6468" "0400 Hialeah 6.3018 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 0.4638 18.6468" 186468,
   m25 "mdcMill25Total0500" "21.8327" "0500 Miami Springs 6.8100 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 21.8327" 218327,
   m25 "mdcMill25Total0600" "22.1415" "0600 North Miami 7.4000 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.4638 22.1415" 221415,
   m25 "mdcMill25Total0700" "21.0415" "0700 North Miami Beach 6.1000 0.2000 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.4638 21.0415" 210415,
   m25 "mdcMill25Total0701" "14.9415" "0701 North Miami Beach 0.2000 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.4638 14.9415" 149415,
   m25 "mdcMill25Total0800" "24.0024" "0800 Opa-Locka 8.9797 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 24.0024" 240024,
   m25 "mdcMill25Total0900" "18.9727" "0900 South Miami 3.9500 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 18.9727" 189727,
   m25 "mdcMill25Total1000" "20.9465" "1000 Homestead 5.9604 0.2446 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.4638 20.9465" 209465,
   m25 "mdcMill25Total1100" "22.6746" "1100 Miami Shores 7.8000 0.1331 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.4638 22.6746" 226746,
   m25 "mdcMill25Total1200" "16.8854" "1200 Bal Harbour 2.1439 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.4638 16.8854" 168854,
   m25 "mdcMill25Total1300" "18.4810" "1300 Bay Harbor Island 3.4583 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 18.4810" 184810,
   m25 "mdcMill25Total1400" "18.6245" "1400 Surfside 3.8830 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.4638 18.6245" 186245,
   m25 "mdcMill25Total1500" "20.7927" "1500 West Miami 5.7700 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 20.7927" 207927,
   m25 "mdcMill25Total1600" "21.4531" "1600 Florida City 6.4304 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 21.4531" 214531,
   m25 "mdcMill25Total1700" "24.3227" "1700 Biscayne Park 9.3000 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 24.3227" 243227,
   m25 "mdcMill25Total1800" "23.2227" "1800 El Portal 8.2000 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 23.2227" 232227,
   m25 "mdcMill25Total1900" "23.4227" "1900 Golden Beach 7.8000 0.6000 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 23.4227" 234227,
   m25 "mdcMill25Total2000" "17.5257" "2000 Pinecrest 2.5030 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 17.5257" 175257,
   m25 "mdcMill25Total2100" "20.5227" "2100 Indian Creek 5.5000 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 20.5227" 205227,
   m25 "mdcMill25Total2200" "18.8727" "2200 Medley 3.8500 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 18.8727" 188727,
   m25 "mdcMill25Total2300" "21.8955" "2300 North Bay Village 5.7062 1.1666 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 21.8955" 218955,
   m25 "mdcMill25Total2400" "15.5108" "2400 Key Biscayne 2.8846 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 0.2812 0.4638 15.5108" 155108,
   m25 "mdcMill25Total2500" "18.5861" "2500 Sweetwater 3.5634 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 18.5861" 185861,
   m25 "mdcMill25Total2600" "19.8727" "2600 Virginia Gardens 4.8500 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 19.8727" 198727,
   m25 "mdcMill25Total2700" "19.7009" "2700 Hialeah Gardens 4.6782 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 19.7009" 197009,
   m25 "mdcMill25Total2800" "16.7488" "2800 Aventura 1.7261 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.7488" 167488,
   m25 "mdcMill25Total3000" "16.9317" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.9317" 169317,
   m25 "mdcMill25Total3100" "16.7227" "3100 Sunny Isles 1.7000 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 16.7227" 167227,
   m25 "mdcMill25Total3200" "17.1804" "3200 Miami Lakes 2.1577 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 17.1804" 171804,
   m25 "mdcMill25Total3300" "17.3245" "3300 Palmetto Bay 2.3018 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 17.3245" 173245,
   m25 "mdcMill25Total3400" "22.3921" "3400 Miami Gardens 6.9363 0.4331 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 22.3921" 223921,
   m25 "mdcMill25Total3500" "17.2203" "3500 Doral 1.7166 0.4810 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 17.2203" 172203,
   m25 "mdcMill25Total3600" "17.8559" "3600 Cutler Bay 2.8332 5.4990 1.0000 0.1340 0.0948 0.0327 0.1026 0.0270 4.5740 0.4171 2.3965 0.2812 0.4638 17.8559" 178559]

/-! ### 2026 chart -/
def src26 : String := "miami-dade/millage/2026-adopted-millage-chart.txt"
def cite26 : String := "Miami-Dade Property Appraiser, 2026 Adopted Millage Rates"
/-- A number of the 2026 chart, in ten-thousandths of a mill. -/
def m26 (name shown quote : String) (value : Int) : Param := ⟨name, value, "mill4", shown, cite26, src26, quote⟩
def city26 : List (Nat × Param) :=
  [(0, m26 "mdcMill26City0100" "7.1080" "0100 Miami 7.1080 0.2536 5.4990" 71080),
   (1, m26 "mdcMill26City0101" "7.1080" "0101 Miami (DDA) 7.1080 0.2536 0.3800 5.4990" 71080),
   (2, m26 "mdcMill26City0200" "5.8060" "0200 Miami Beach 5.8060 0.2693 5.4990" 58060),
   (3, m26 "mdcMill26City0201" "5.8060" "0201 Miami Beach 5.8060 0.2693 0.7364 5.4990" 58060),
   (4, m26 "mdcMill26City0300" "5.5590" "0300 Coral Gables 5.5590 5.4990" 55590),
   (5, m26 "mdcMill26City0400" "6.3018" "0400 Hialeah 6.3018 5.4990" 63018),
   (6, m26 "mdcMill26City0500" "6.8100" "0500 Miami Springs 6.8100 5.4990" 68100),
   (7, m26 "mdcMill26City0600" "7.4000" "0600 North Miami 7.4000 5.4990" 74000),
   (8, m26 "mdcMill26City0700" "6.1000" "0700 North Miami Beach 6.1000 0.1926 5.4990" 61000),
   (10, m26 "mdcMill26City0800" "8.9797" "0800 Opa-Locka 8.9797 5.4990" 89797),
   (11, m26 "mdcMill26City0900" "3.9500" "0900 South Miami 3.9500 5.4990" 39500),
   (12, m26 "mdcMill26City1000" "5.9604" "1000 Homestead 5.9604 0.2316 5.4990" 59604),
   (13, m26 "mdcMill26City1100" "7.8000" "1100 Miami Shores 7.8000 0.1244 5.4990" 78000),
   (14, m26 "mdcMill26City1200" "2.5132" "1200 Bal Harbour 2.5132 5.4990" 25132),
   (15, m26 "mdcMill26City1300" "3.6136" "1300 Bay Harbor Island 3.6136 5.4990" 36136),
   (16, m26 "mdcMill26City1400" "3.7743" "1400 Surfside 3.7743 5.4990" 37743),
   (17, m26 "mdcMill26City1500" "5.7700" "1500 West Miami 5.7700 5.4990" 57700),
   (18, m26 "mdcMill26City1600" "6.4304" "1600 Florida City 6.4304 5.4990" 64304),
   (19, m26 "mdcMill26City1700" "9.2000" "1700 Biscayne Park 9.2000 5.4990" 92000),
   (20, m26 "mdcMill26City1800" "8.0500" "1800 El Portal 8.0500 5.4990" 80500),
   (21, m26 "mdcMill26City1900" "7.5110" "1900 Golden Beach 7.5110 0.4790 5.4990" 75110),
   (22, m26 "mdcMill26City2000" "2.5030" "2000 Pinecrest 2.5030 5.4990" 25030),
   (23, m26 "mdcMill26City2100" "4.9833" "2100 Indian Creek 4.9833 5.4990" 49833),
   (24, m26 "mdcMill26City2200" "3.8500" "2200 Medley 3.8500 5.4990" 38500),
   (25, m26 "mdcMill26City2300" "6.0478" "2300 North Bay Village * 6.0478 2.1659 5.4990" 60478),
   (26, m26 "mdcMill26City2400" "2.8708" "2400 Key Biscayne 2.8708 5.4990" 28708),
   (27, m26 "mdcMill26City2500" "3.5634" "2500 Sweetwater 3.5634 5.4990" 35634),
   (28, m26 "mdcMill26City2600" "5.2131" "2600 Virginia Gardens 5.2131 5.4990" 52131),
   (29, m26 "mdcMill26City2700" "4.6782" "2700 Hialeah Gardens 4.6782 5.4990" 46782),
   (30, m26 "mdcMill26City2800" "1.7261" "2800 Aventura 1.7261 5.4990" 17261),
   (31, m26 "mdcMill26City3000" "1.9090" "3000 Uninc. County 1.9090 5.4990" 19090),
   (32, m26 "mdcMill26City3100" "1.6514" "3100 Sunny Isles 1.6514 5.4990" 16514),
   (33, m26 "mdcMill26City3200" "2.1577" "3200 Miami Lakes 2.1577 5.4990" 21577),
   (34, m26 "mdcMill26City3300" "2.3500" "3300 Palmetto Bay 2.3500 5.4990" 23500),
   (35, m26 "mdcMill26City3400" "6.9363" "3400 Miami Gardens 6.9363 0.4137 5.4990" 69363),
   (36, m26 "mdcMill26City3500" "1.5994" "3500 Doral 1.5994 0.3600 5.4990" 15994),
   (37, m26 "mdcMill26City3600" "2.8332" "3600 Cutler Bay 2.8332 5.4990" 28332)]
def debt26 : List (Nat × Param) :=
  [(0, m26 "mdcMill26CityDebt0100" "0.2536" "0100 Miami 7.1080 0.2536 5.4990" 2536),
   (1, m26 "mdcMill26CityDebt0101" "0.2536" "0101 Miami (DDA) 7.1080 0.2536 0.3800 5.4990" 2536),
   (2, m26 "mdcMill26CityDebt0200" "0.2693" "0200 Miami Beach 5.8060 0.2693 5.4990" 2693),
   (3, m26 "mdcMill26CityDebt0201" "0.2693" "0201 Miami Beach 5.8060 0.2693 0.7364 5.4990" 2693),
   (8, m26 "mdcMill26CityDebt0700" "0.1926" "0700 North Miami Beach 6.1000 0.1926 5.4990" 1926),
   (9, m26 "mdcMill26CityDebt0701" "0.1926" "0701 North Miami Beach 0.1926 5.4990" 1926),
   (12, m26 "mdcMill26CityDebt1000" "0.2316" "1000 Homestead 5.9604 0.2316 5.4990" 2316),
   (13, m26 "mdcMill26CityDebt1100" "0.1244" "1100 Miami Shores 7.8000 0.1244 5.4990" 1244),
   (21, m26 "mdcMill26CityDebt1900" "0.4790" "1900 Golden Beach 7.5110 0.4790 5.4990" 4790),
   (25, m26 "mdcMill26CityDebt2300" "2.1659" "2300 North Bay Village * 6.0478 2.1659 5.4990" 21659),
   (35, m26 "mdcMill26CityDebt3400" "0.4137" "3400 Miami Gardens 6.9363 0.4137 5.4990" 4137),
   (36, m26 "mdcMill26CityDebt3500" "0.3600" "3500 Doral 1.5994 0.3600 5.4990" 3600)]
def misc26 : List (Nat × Param) :=
  [(1, m26 "mdcMill26District0101" "0.3800" "0101 Miami (DDA) 7.1080 0.2536 0.3800 5.4990" 3800),
   (3, m26 "mdcMill26District0201" "0.7364" "0201 Miami Beach 5.8060 0.2693 0.7364 5.4990" 7364)]
def schoolOp26 : Param := m26 "mdcMill26SchoolOperating" "5.4990" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 54990
def schoolVoted26 : Param := m26 "mdcMill26SchoolVoted" "1.0000" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 10000
def schoolDebt26 : Param := m26 "mdcMill26SchoolDebt" "0.1240" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 1240
def water26 : Param := m26 "mdcMill26WaterDistrict" "0.0948" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 948
def everglades26 : Param := m26 "mdcMill26Everglades" "0.0327" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 327
def basin26 : Param := m26 "mdcMill26OkeechobeeBasin" "0.1026" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 1026
def find26 : Param := m26 "mdcMill26InlandNavigation" "0.0270" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 270
def county26 : Param := m26 "mdcMill26County" "4.5740" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 45740
def countyDebt26 : Param := m26 "mdcMill26CountyDebt" "0.3937" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 3937
def children26 : Param := m26 "mdcMill26ChildrensTrust" "0.4638" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 4638
def fire26 : Param := m26 "mdcMill26Fire" "2.3965" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 23965
def library26 : Param := m26 "mdcMill26Library" "0.2812" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 2812
def totals26 : List Param :=
  [m26 "mdcMill26Total0100" "19.9544" "0100 Miami 7.1080 0.2536 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 0.2812 0.4638 19.9544" 199544,
   m26 "mdcMill26Total0101" "20.3344" "0101 Miami (DDA) 7.1080 0.2536 0.3800 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 0.2812 0.4638 20.3344" 203344,
   m26 "mdcMill26Total0200" "18.6681" "0200 Miami Beach 5.8060 0.2693 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 0.2812 0.4638 18.6681" 186681,
   m26 "mdcMill26Total0201" "19.4045" "0201 Miami Beach 5.8060 0.2693 0.7364 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 0.2812 0.4638 19.4045" 194045,
   m26 "mdcMill26Total0300" "18.1518" "0300 Coral Gables 5.5590 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 0.2812 0.4638 18.1518" 181518,
   m26 "mdcMill26Total0400" "18.6134" "0400 Hialeah 6.3018 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 0.4638 18.6134" 186134,
   m26 "mdcMill26Total0500" "21.7993" "0500 Miami Springs 6.8100 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 21.7993" 217993,
   m26 "mdcMill26Total0600" "22.1081" "0600 North Miami 7.4000 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.4638 22.1081" 221081,
   m26 "mdcMill26Total0700" "21.0007" "0700 North Miami Beach 6.1000 0.1926 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.4638 21.0007" 210007,
   m26 "mdcMill26Total0701" "14.9007" "0701 North Miami Beach 0.1926 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.4638 14.9007" 149007,
   m26 "mdcMill26Total0800" "23.9690" "0800 Opa-Locka 8.9797 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 23.9690" 239690,
   m26 "mdcMill26Total0900" "18.9393" "0900 South Miami 3.9500 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 18.9393" 189393,
   m26 "mdcMill26Total1000" "20.9001" "1000 Homestead 5.9604 0.2316 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.4638 20.9001" 209001,
   m26 "mdcMill26Total1100" "22.6325" "1100 Miami Shores 7.8000 0.1244 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.4638 22.6325" 226325,
   m26 "mdcMill26Total1200" "17.2213" "1200 Bal Harbour 2.5132 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.4638 17.2213" 172213,
   m26 "mdcMill26Total1300" "18.6029" "1300 Bay Harbor Island 3.6136 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 18.6029" 186029,
   m26 "mdcMill26Total1400" "18.4824" "1400 Surfside 3.7743 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.4638 18.4824" 184824,
   m26 "mdcMill26Total1500" "20.7593" "1500 West Miami 5.7700 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 20.7593" 207593,
   m26 "mdcMill26Total1600" "21.4197" "1600 Florida City 6.4304 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 21.4197" 214197,
   m26 "mdcMill26Total1700" "24.1893" "1700 Biscayne Park 9.2000 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 24.1893" 241893,
   m26 "mdcMill26Total1800" "23.0393" "1800 El Portal 8.0500 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 23.0393" 230393,
   m26 "mdcMill26Total1900" "22.9793" "1900 Golden Beach 7.5110 0.4790 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 22.9793" 229793,
   m26 "mdcMill26Total2000" "17.4923" "2000 Pinecrest 2.5030 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 17.4923" 174923,
   m26 "mdcMill26Total2100" "19.9726" "2100 Indian Creek 4.9833 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 19.9726" 199726,
   m26 "mdcMill26Total2200" "18.8393" "2200 Medley 3.8500 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 18.8393" 188393,
   m26 "mdcMill26Total2300" "23.2030" "2300 North Bay Village * 6.0478 2.1659 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 23.2030" 232030,
   m26 "mdcMill26Total2400" "15.4636" "2400 Key Biscayne 2.8708 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 0.2812 0.4638 15.4636" 154636,
   m26 "mdcMill26Total2500" "18.5527" "2500 Sweetwater 3.5634 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 18.5527" 185527,
   m26 "mdcMill26Total2600" "20.2024" "2600 Virginia Gardens 5.2131 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 20.2024" 202024,
   m26 "mdcMill26Total2700" "19.6675" "2700 Hialeah Gardens 4.6782 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 19.6675" 196675,
   m26 "mdcMill26Total2800" "16.7154" "2800 Aventura 1.7261 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.7154" 167154,
   m26 "mdcMill26Total3000" "16.8983" "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983" 168983,
   m26 "mdcMill26Total3100" "16.6407" "3100 Sunny Isles 1.6514 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.6407" 166407,
   m26 "mdcMill26Total3200" "17.1470" "3200 Miami Lakes 2.1577 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 17.1470" 171470,
   m26 "mdcMill26Total3300" "17.3393" "3300 Palmetto Bay 2.3500 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 17.3393" 173393,
   m26 "mdcMill26Total3400" "22.3393" "3400 Miami Gardens 6.9363 0.4137 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 22.3393" 223393,
   m26 "mdcMill26Total3500" "16.9487" "3500 Doral 1.5994 0.3600 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.9487" 169487,
   m26 "mdcMill26Total3600" "17.8225" "3600 Cutler Bay 2.8332 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 17.8225" 178225]

/-- The two debts inside North Bay Village's 2026 debt rate, from the footnote of the chart. -/
def northBayDebtA : Param := m26 "mdcMill26NorthBayDebtA" "0.9220" "North Bay Village Combined debt Millages (0.9220, 1.2439)" 9220
def northBayDebtB : Param := m26 "mdcMill26NorthBayDebtB" "1.2439" "North Bay Village Combined debt Millages (0.9220, 1.2439)" 12439
/-- The statutory limit, used only to check the chart. -/
def millLimit : Param := ⟨"mdcCityMillageLimit", 100000, "mill4", "10 mills", "s. 200.081, Fla. Stat. (2026)", "florida/statutes/txt/ch200.txt",
  "No municipality shall levy ad valorem taxes against real property and tangible personal property in excess of 10 mills, except for voted levies."⟩

/-! ## Rules -/

/-- The entry of a table for position `s`; a blank cell of the chart is zero. -/
def cellE (s : Expr) : List (Nat × Param) → Expr
  | [] => 0
  | (k, p) :: t => .ifEq s (.lit k) p.e (cellE s t)
def cellV (s : Int) : List (Nat × Param) → Int
  | [] => 0
  | (k, p) :: t => if s = k then p.value else cellV s t
/-- A county-wide levy that some rows of the chart do not pay. -/
def unlessE (s : Expr) (p : Param) : List Nat → Expr
  | [] => p.e
  | k :: t => .ifEq s (.lit k) 0 (unlessE s p t)

/-- One chart: the three municipal columns by row, and the columns that are the same in the whole county. -/
structure Chart where
  year : String
  city : List (Nat × Param)
  debt : List (Nat × Param)
  misc : List (Nat × Param)
  schoolOp : Param
  schoolVoted : Param
  schoolDebt : Param
  water : Param
  everglades : Param
  basin : Param
  find : Param
  county : Param
  countyDebt : Param
  children : Param
  fire : Param
  library : Param
  totals : List Param
  cite : String
  record : String

/-- Rows without the county fire levy (they have their own fire departments) and without the county library levy, by position in `areas`. -/
def noFire : List Nat := [0, 1, 2, 3, 4, 5, 26]
def noLibrary : List Nat := [5, 7, 8, 9, 12, 13, 14, 16]

def chart26 : Chart :=
  { year := "2026", city := city26, debt := debt26, misc := misc26, schoolOp := schoolOp26, schoolVoted := schoolVoted26, schoolDebt := schoolDebt26, water := water26
    everglades := everglades26, basin := basin26, find := find26, county := county26, countyDebt := countyDebt26, children := children26, fire := fire26, library := library26
    totals := totals26, cite := cite26, record := "mdc-property-tax-millage-2026" }
def chart25 : Chart :=
  { year := "2025", city := city25, debt := debt25, misc := misc25, schoolOp := schoolOp25, schoolVoted := schoolVoted25, schoolDebt := schoolDebt25, water := water25
    everglades := everglades25, basin := basin25, find := find25, county := county25, countyDebt := countyDebt25, children := children25, fire := fire25, library := library25
    totals := totals25, cite := cite25, record := "mdc-property-tax-millage-2025" }

def areaInput : Input :=
  ⟨"area", "choice:" ++ ",".intercalate areas, 0, 37, "Millage code printed on the tax bill"⟩
def otherValue : Input := amt "value" "Taxable value for county, city and regional levies"

/-- 100,000 x 100: a value in cents times a rate in ten-thousandths of a mill, divided by this, is cents. -/
def levyScale : Expr := rateScale * 100

/-- One authority's tax. -/
def levy : Rule :=
  { fn := "PropertyLevy", title := "Property tax of one taxing authority", jur := "miami-dade", cat := "property"
    records := ["mdc-property-tax-millage-2026", "mdc-property-tax-millage-2025"], cite := "s. 192.001(6), (10), Fla. Stat. (2026)"
    doc := "one authority's property tax: taxable value times its millage, rounded to the nearest cent. The millage is given in ten-thousandths of a mill, so 4.5740 mills is 45740."
    inputs := [amt "value" "Taxable value for this authority", ⟨"millage", "mill4", 0, 300000, "Millage in ten-thousandths of a mill"⟩]
    body := halfUp.app [v 0 * v 1, levyScale] }

namespace Chart
variable (c : Chart)

def rateRule (fn title doc : String) (body : Expr) : Rule :=
  { fn := fn ++ c.year, title := title ++ ", " ++ c.year, jur := "miami-dade", cat := "property", unit := "mill4", records := [c.record], cite := c.cite
    doc := doc ++ " adopted for " ++ c.year ++ ", in ten-thousandths of a mill; zero where the chart is blank.", inputs := [areaInput], body := body }
def cityRate : Rule := c.rateRule "CityMillage" "City or unincorporated-area millage" "the operating millage of the municipality, or of the unincorporated area," (cellE (v 0) c.city)
def cityDebtRate : Rule := c.rateRule "CityDebtMillage" "City debt millage" "the millage for the municipality's voted debt," (cellE (v 0) c.debt)
def districtRate : Rule := c.rateRule "DistrictMillage" "Special district millage"
  "the extra millage of a special district inside a city (Miami Downtown Development Authority, Miami Beach code 0201)," (cellE (v 0) c.misc)
def fireRate : Rule := c.rateRule "FireRescueMillage" "County fire and rescue millage" "the county fire and rescue district's millage," (unlessE (v 0) c.fire noFire)
def libraryRate : Rule := c.rateRule "LibraryMillage" "County library millage" "the county library district's millage," (unlessE (v 0) c.library noLibrary)

def groupRule (fn title doc : String) (inputs : List Input) (body : Expr) : Rule :=
  { fn := fn ++ c.year, title := title ++ ", " ++ c.year, jur := "miami-dade", cat := "property", records := [c.record], cite := c.cite, doc := doc, inputs := inputs, body := body }
def cityTax : Rule := c.groupRule "PropertyTaxCity" "Property tax: city"
  "the municipality's property taxes: operating (in the unincorporated area, the county's municipal-services levy), debt and special district, each rounded to the cent."
  [otherValue, areaInput]
  (levy.app [v 0, c.cityRate.app [v 1]] + levy.app [v 0, c.cityDebtRate.app [v 1]] + levy.app [v 0, c.districtRate.app [v 1]])
def schoolTax : Rule := c.groupRule "PropertyTaxSchools" "Property tax: schools"
  "the School Board's three levies (operating, voted operating, debt), each rounded to the cent, on the taxable value for schools."
  [amt "schoolValue" "Taxable value for school levies (the assessment cap and some exemptions do not apply to schools)"]
  (levy.app [v 0, c.schoolOp] + levy.app [v 0, c.schoolVoted] + levy.app [v 0, c.schoolDebt])
def regionalTax : Rule := c.groupRule "PropertyTaxRegional" "Property tax: regional districts"
  "the levies of the South Florida Water Management District (district, Okeechobee Basin, Everglades projects) and the Florida Inland Navigation District, each rounded to the cent."
  [otherValue]
  (levy.app [v 0, c.water] + levy.app [v 0, c.everglades] + levy.app [v 0, c.basin] + levy.app [v 0, c.find])
def countyTax : Rule := c.groupRule "PropertyTaxCounty" "Property tax: county"
  "the county-wide levies: operating, debt, fire and rescue, library and The Children's Trust, each rounded to the cent. Some cities run their own fire department or library and do not pay the county's."
  [otherValue, areaInput]
  (levy.app [v 0, c.county] + levy.app [v 0, c.countyDebt] + levy.app [v 0, c.fireRate.app [v 1]] + levy.app [v 0, c.libraryRate.app [v 1]] + levy.app [v 0, c.children])
def bill : Rule := c.groupRule "PropertyTaxBill" "Property tax bill before discount"
  "the property taxes on one bill: every authority's levy rounded to the cent and added. Non-ad valorem charges, the early-payment discount and penalties are not included."
  [amt "schoolValue" "Taxable value for school levies (the assessment cap and some exemptions do not apply to schools)", otherValue, areaInput]
  (c.schoolTax.app [v 0] + c.cityTax.app [v 1, v 2] + c.regionalTax.app [v 1] + c.countyTax.app [v 1, v 2])

/-- School rates and other rates of one row, added up. -/
def schoolSum : Int := c.schoolOp.value + c.schoolVoted.value + c.schoolDebt.value
def otherSum (n : Int) : Int :=
  c.cityRate.run [n] + c.cityDebtRate.run [n] + c.districtRate.run [n] + (c.water.value + c.everglades.value + c.basin.value + c.find.value) +
  (c.county.value + c.countyDebt.value + c.fireRate.run [n] + c.libraryRate.run [n] + c.children.value)
/-- How many different levies a row has. -/
def levies (n : Int) : Int :=
  10 + ((if c.cityRate.run [n] = 0 then 0 else 1) + (if c.cityDebtRate.run [n] = 0 then 0 else 1) + (if c.districtRate.run [n] = 0 then 0 else 1) +
    (if c.fireRate.run [n] = 0 then 0 else 1) + (if c.libraryRate.run [n] = 0 then 0 else 1))

def rules : List Rule :=
  [c.cityRate, c.cityDebtRate, c.districtRate, c.fireRate, c.libraryRate, c.cityTax, c.schoolTax, c.regionalTax, c.countyTax, c.bill]
def params : List Param :=
  c.city.map (·.2) ++ c.debt.map (·.2) ++ c.misc.map (·.2) ++
  [c.schoolOp, c.schoolVoted, c.schoolDebt, c.water, c.everglades, c.basin, c.find, c.county, c.countyDebt, c.fire, c.library, c.children] ++ c.totals
end Chart

/-! ## Theorems -/

theorem levy_eval (x r : Int) : levy.run [x, r] = (x * r + 100000 * 100 / 2) / (100000 * 100) := rfl

/-- **One authority's tax is value times millage, to the nearest cent.**
Law: s. 192.001(6), Fla. Stat.: "the millage is converted to a decimal number representing one one-thousandth of a dollar and then multiplied by the taxable value of the property".
Says: with the value in cents and the rate in ten-thousandths of a mill, the tax is the unique whole number of cents nearest to value x rate / 10,000,000, halves up; it is never negative
and never falls when the value or the rate rises.
Why: unit mistakes (mills taken as percent, or a factor of ten in the fourth decimal) are the classic property tax error.
Limits: rounding to the nearest cent is an assumption; the law is silent. -/
theorem levy_correct (x y r s : Int) (hx : 0 ≤ x) (hr : 0 ≤ r) (h : x ≤ y) (hs : r ≤ s) :
    Nearest (levy.run [x, r]) (x * r) 10000000 ∧ 0 ≤ levy.run [x, r] ∧ levy.run [x, r] ≤ levy.run [y, s] := by
  refine ⟨halfUp_nearest (x * r) 10000000 (by decide), ?_, ?_⟩
  · rw [levy_eval]; have := Int.mul_nonneg hx hr; omega
  · rw [levy_eval, levy_eval]
    have h1 : x * r ≤ y * r := Int.mul_le_mul_of_nonneg_right h hr
    have h2 : y * r ≤ y * s := Int.mul_le_mul_of_nonneg_left hs (by omega)
    omega

theorem levy_zero (x r : Int) (h : r = 0) : levy.run [x, r] = 0 := by
  rw [levy_eval, h, Int.mul_zero]; rfl
theorem levy_none (r : Int) : levy.run [0, r] = 0 := by
  rw [levy_eval, Int.zero_mul]; rfl
/-- Distance from the exact tax: half a cent at most, and nothing for a levy that does not exist. -/
theorem levy_err (x r : Int) :
    2 * (x * r) - 10000000 * (if r = 0 then 0 else 1) ≤ 20000000 * levy.run [x, r] ∧
    20000000 * levy.run [x, r] ≤ 2 * (x * r) + 10000000 * (if r = 0 then 0 else 1) := by
  by_cases h : r = 0
  · rw [levy_zero x r h, h, Int.mul_zero]; decide
  · rw [ite_eq_right h, levy_eval]; omega

/-- **Every row of both charts adds up to its printed total.**
Law: Property Appraiser, 2025 and 2026 Adopted Millage Rates.
Says: for each of the 38 areas and both years, the rates the rules use (municipal, school, regional and county) sum to the "Total Millage" printed at the end of that row, exactly, to the
fourth decimal of a mill.
Why: this checks about 1,000 printed numbers at once. A misread digit, a rate in the wrong row, or a city wrongly given the county fire or library levy would break the sum.
Limits: two mistakes that cancel, or two columns exchanged, would not be seen by the sum. The column of each number was decided by its position on the page.
Covers: CityMillage2026, CityDebtMillage2026, DistrictMillage2026, FireRescueMillage2026, LibraryMillage2026, CityMillage2025, CityDebtMillage2025, DistrictMillage2025, FireRescueMillage2025, LibraryMillage2025 -/
theorem chart_adds_up : ∀ n : Fin 38,
    chart26.schoolSum + chart26.otherSum n.val = (chart26.totals[n.val]?.getD default).value ∧
    chart25.schoolSum + chart25.otherSum n.val = (chart25.totals[n.val]?.getD default).value := by decide +kernel

theorem rates_nonneg : ∀ n : Fin 38, ∀ c ∈ [chart26, chart25],
    0 ≤ c.cityRate.run [(n.val : Int)] ∧ 0 ≤ c.cityDebtRate.run [(n.val : Int)] ∧ 0 ≤ c.districtRate.run [(n.val : Int)] ∧
    0 ≤ c.fireRate.run [(n.val : Int)] ∧ 0 ≤ c.libraryRate.run [(n.val : Int)] := by decide +kernel

theorem Chart.bill_eval (c : Chart) (s x n : Int) : c.bill.run [s, x, n] =
    (levy.run [s, c.schoolOp.value] + levy.run [s, c.schoolVoted.value] + levy.run [s, c.schoolDebt.value]) +
    (levy.run [x, c.cityRate.run [n]] + levy.run [x, c.cityDebtRate.run [n]] + levy.run [x, c.districtRate.run [n]]) +
    (levy.run [x, c.water.value] + levy.run [x, c.everglades.value] + levy.run [x, c.basin.value] + levy.run [x, c.find.value]) +
    (levy.run [x, c.county.value] + levy.run [x, c.countyDebt.value] + levy.run [x, c.fireRate.run [n]] + levy.run [x, c.libraryRate.run [n]] + levy.run [x, c.children.value]) := rfl

theorem one_le (r : Int) : (if r = 0 then 0 else 1 : Int) ≤ 1 := by split <;> omega

/-- **The bill is within half a cent per levy of the exact tax.**
Law: the adopted charts; rounding by authority is an assumption (the statutes searched are silent).
Says: for any chart, any school value, any other value and any area, the sum of separately rounded levies differs from (school value x school rates + other value x other rates) by at most half a cent
for each levy that exists in that area.
Why: thirteen separate roundings allow up to 6.5 cents of error against the unrounded chart total. This tolerance alone cannot detect a missing or duplicated small levy.
Limits: city and county levies share one taxable value here. That is right for ordinary business property; a few exemptions differ between city and county.
Covers: PropertyTaxCity2026, PropertyTaxSchools2026, PropertyTaxRegional2026, PropertyTaxCounty2026, PropertyTaxBill2026, PropertyTaxCity2025, PropertyTaxSchools2025, PropertyTaxRegional2025, PropertyTaxCounty2025, PropertyTaxBill2025 -/
theorem bill_near_exact (c : Chart) (s x n : Int) :
    2 * (s * c.schoolSum + x * c.otherSum n) - 10000000 * c.levies n ≤ 20000000 * c.bill.run [s, x, n] ∧
    20000000 * c.bill.run [s, x, n] ≤ 2 * (s * c.schoolSum + x * c.otherSum n) + 10000000 * c.levies n := by
  have a1 := levy_err s c.schoolOp.value
  have a2 := levy_err s c.schoolVoted.value
  have a3 := levy_err s c.schoolDebt.value
  have b1 := levy_err x (c.cityRate.run [n])
  have b2 := levy_err x (c.cityDebtRate.run [n])
  have b3 := levy_err x (c.districtRate.run [n])
  have d1 := levy_err x c.water.value
  have d2 := levy_err x c.everglades.value
  have d3 := levy_err x c.basin.value
  have d4 := levy_err x c.find.value
  have e1 := levy_err x c.county.value
  have e2 := levy_err x c.countyDebt.value
  have e3 := levy_err x (c.fireRate.run [n])
  have e4 := levy_err x (c.libraryRate.run [n])
  have e5 := levy_err x c.children.value
  have z1 := one_le c.schoolOp.value
  have z2 := one_le c.schoolVoted.value
  have z3 := one_le c.schoolDebt.value
  have z4 := one_le c.water.value
  have z5 := one_le c.everglades.value
  have z6 := one_le c.basin.value
  have z7 := one_le c.find.value
  have z8 := one_le c.county.value
  have z9 := one_le c.countyDebt.value
  have z10 := one_le c.children.value
  rw [Chart.bill_eval]
  unfold Chart.schoolSum Chart.otherSum Chart.levies
  simp only [Int.mul_add]
  omega

/-- **With one taxable value, the bill is the printed total millage within half a cent per levy.**
Law: the "Total Millage" column of the two charts.
Says: when the school value equals the other value, the bill for each of the 38 areas is within half a cent per levy (11 to 14 levies, so at most seven cents) of value x printed total millage.
Why: many calculators multiply by the total millage. This says exactly how good that shortcut is, and that it is only valid when both values are equal.
Limits: none beyond the rounding assumption. -/
theorem bill_near_total_rate (n : Fin 38) (x : Int) :
    (2 * (x * (totals26[n.val]?.getD default).value) - 10000000 * 14 ≤ 20000000 * chart26.bill.run [x, x, n.val] ∧
     20000000 * chart26.bill.run [x, x, n.val] ≤ 2 * (x * (totals26[n.val]?.getD default).value) + 10000000 * 14) ∧
    (2 * (x * (totals25[n.val]?.getD default).value) - 10000000 * 14 ≤ 20000000 * chart25.bill.run [x, x, n.val] ∧
     20000000 * chart25.bill.run [x, x, n.val] ≤ 2 * (x * (totals25[n.val]?.getD default).value) + 10000000 * 14) := by
  have l : ∀ n : Fin 38, chart26.levies n.val ≤ 14 ∧ chart25.levies n.val ≤ 14 := by decide +kernel
  have t := chart_adds_up n
  have h6 := bill_near_exact chart26 x x n.val
  have h5 := bill_near_exact chart25 x x n.val
  have ln := l n
  rw [← Int.mul_add] at h6 h5
  rw [t.1] at h6; rw [t.2] at h5
  have r6 : chart26.totals = totals26 := rfl
  have r5 : chart25.totals = totals25 := rfl
  rw [r6] at h6; rw [r5] at h5
  omega

/-- **A higher taxable value never lowers the bill, and no value means no tax.**
Law: none; sanity property.
Says: for each area and both years, the bill does not fall when either taxable value rises, is never negative, and is zero when both values are zero.
Why: a table error such as a negative or misplaced rate would show up here. -/
theorem bill_mono (n : Fin 38) (c : Chart) (hc : c ∈ [chart26, chart25]) (s t x y : Int) (hs : 0 ≤ s) (hx : 0 ≤ x) (h1 : s ≤ t) (h2 : x ≤ y) :
    c.bill.run [0, 0, n.val] = 0 ∧ 0 ≤ c.bill.run [s, x, n.val] ∧ c.bill.run [s, x, n.val] ≤ c.bill.run [t, y, n.val] := by
  obtain ⟨p1, p2, p3, p4, p5⟩ := rates_nonneg n c hc
  have q : ∀ c ∈ [chart26, chart25], 0 ≤ c.schoolOp.value ∧ 0 ≤ c.schoolVoted.value ∧ 0 ≤ c.schoolDebt.value ∧ 0 ≤ c.water.value ∧ 0 ≤ c.everglades.value ∧
      0 ≤ c.basin.value ∧ 0 ≤ c.find.value ∧ 0 ≤ c.county.value ∧ 0 ≤ c.countyDebt.value ∧ 0 ≤ c.children.value := by decide +kernel
  obtain ⟨q1, q2, q3, q4, q5, q6, q7, q8, q9, q10⟩ := q c hc
  have m := fun (r : Int) (hr : 0 ≤ r) => (levy_correct s t r r hs hr h1 (Int.le_refl r)).2
  have w := fun (r : Int) (hr : 0 ≤ r) => (levy_correct x y r r hx hr h2 (Int.le_refl r)).2
  refine ⟨by rw [Chart.bill_eval]; simp only [levy_none]; rfl, ?_, ?_⟩ <;> rw [Chart.bill_eval] <;> try rw [Chart.bill_eval]
  all_goals
    have := m _ q1; have := m _ q2; have := m _ q3; have := w _ p1; have := w _ p2; have := w _ p3; have := w _ q4; have := w _ q5; have := w _ q6; have := w _ q7
    have := w _ q8; have := w _ q9; have := w _ p4; have := w _ p5; have := w _ q10
    omega

/-- **Counterexample: value times total millage is not the bill.**
Law: the 2026 chart, code 0101 (Miami, Downtown Development Authority), total 20.3344 mills.
Says: on a taxable value of $1,616,800 the separately rounded levies add up to $32,876.62 while value x total millage gives $32,876.66; on $1,395,015 they give $28,366.83 against $28,366.79.
The shortcut is four cents too high in one case and four cents too low in the other.
Why: a program that multiplies once by the total rate will not reconcile with the lines of a tax bill, although it is within the bound of `bill_near_total_rate`.
Limits: which of the two the Tax Collector's system does was not confirmed; the bill prints one amount per authority. -/
theorem total_rate_is_not_the_bill :
    chart26.bill.run [161680000, 161680000, 1] = 3287662 ∧ levy.run [161680000, 203344] = 3287666 ∧
    chart26.bill.run [139501500, 139501500, 1] = 2836683 ∧ levy.run [139501500, 203344] = 2836679 := by decide +kernel

/-- **No adopted operating rate breaks the 10-mill limit.**
Law: s. 200.081, Fla. Stat.: "No municipality shall levy ad valorem taxes ... in excess of 10 mills, except for voted levies"; s. 200.071(1) sets the same limit for counties.
Says: in both years every municipal operating rate and the county operating rate are at most 10 mills. The highest is Biscayne Park, 9.3000 in 2025 and 9.2000 in 2026.
Why: compares the chart with a statute written independently of it; a digit in the wrong place would usually break the limit.
Limits: voted debt levies are outside the limit and are not included. -/
theorem ten_mill_limit : ∀ n : Fin 38, ∀ c ∈ [chart26, chart25],
    c.cityRate.run [(n.val : Int)] ≤ millLimit.value ∧ c.county.value ≤ millLimit.value ∧ c.cityRate.run [(n.val : Int)] ≤ (if c.year = "2025" then 93000 else 92000) := by
  decide +kernel

/-- **North Bay Village's debt rate is two debts added together.**
Law: footnote of the 2026 chart, "North Bay Village Combined debt Millages (0.9220, 1.2439)".
Says: the two printed debt rates sum to the 2.1659 mills in the table.
Why: the bill may show two lines where the rule rounds once, so this one row can differ by a cent more than the others.
Limits: whether the bill prints one line or two was not confirmed. -/
theorem northBay_debt : northBayDebtA.value + northBayDebtB.value = chart26.cityDebtRate.run [25] := by decide +kernel

/-- **From 2025 to 2026 only two county-wide rates changed: both debt levies fell.**
Law: the two charts.
Says: school operating and voted, all four regional rates, county operating, fire, library and Children's Trust are equal in both years; the school debt rate fell by 0.0100 mill and the county debt rate by
0.0234 mill.
Why: a year-to-year comparison of two separate documents. It explains the change of 0.0334 mill seen in every area whose own city rates did not move. -/
theorem countywide_change :
    chart26.schoolOp.value = chart25.schoolOp.value ∧ chart26.schoolVoted.value = chart25.schoolVoted.value ∧ chart26.water.value = chart25.water.value ∧
    chart26.everglades.value = chart25.everglades.value ∧ chart26.basin.value = chart25.basin.value ∧ chart26.find.value = chart25.find.value ∧
    chart26.county.value = chart25.county.value ∧ chart26.fire.value = chart25.fire.value ∧ chart26.library.value = chart25.library.value ∧
    chart26.children.value = chart25.children.value ∧ chart25.schoolDebt.value - chart26.schoolDebt.value = 100 ∧
    chart25.countyDebt.value - chart26.countyDebt.value = 234 := by decide

def propertyRules : List Rule := [levy] ++ chart26.rules ++ chart25.rules
def propertyParams : List Param := chart26.params ++ [northBayDebtA, northBayDebtB, millLimit] ++ chart25.params
example : propertyRules.all (·.safe) = true := by decide +kernel
end TaxKernel.MiamiDade
