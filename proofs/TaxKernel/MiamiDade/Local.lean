import TaxKernel.Tables
import TaxKernel.Florida.Sales
import TaxKernel.Florida.Documents
/-!
# Miami-Dade local taxes and charges, except property tax and the business tax receipt

Room taxes, food and beverage taxes, municipal resort taxes with their credits and penalties, the deed tax, local fuel taxes, utility taxes, the local communications services tax, the
stormwater fee and the water and sewer connection charge.

Three points of law decide most of these numbers:
* s. 125.0104(3)(b) and s. 212.0306(2)(d), Fla. Stat.: the county's tourist and food taxes do not apply in the cities with their own resort tax (Miami Beach, Bal Harbour, Surfside), while the 3%
  convention tax does apply in Miami Beach;
* s. 166.231(2): the 4-cent fuel oil ceiling falls proportionately when the electricity rate is below 10%;
* s. 202.16(3)(b): the local communications tax is rounded on its own.

The county code itself is behind a bot challenge and was not read, except where budget ordinances reprint it. Rates come from the statutes, the adopted 2026-27 budget and state rate tables.
-/
namespace TaxKernel.MiamiDade
open TaxKernel

/-! ## Rate tables

The next definitions were generated from the archived state tables by a script and compared with the research records. A place without a usable rate in the state database is left out of its list.
-/

def cstCite : String := "Fla. Dept. of Revenue, TIP 25A19-02, Local Communications Services Tax Rate Table January 2026"
def cstSrc : String := "miami-dade/pubs/TIP_25A19-02.txt"
def cst (name shown quote : String) (value : Int) : Param := ⟨name, value, "rate", shown, cstCite, cstSrc, quote⟩
def cstConversion : Param := cst "mdcCommSurtaxConversion" "0.500%" "00000 UNINCORPORATED MIAMI-DADE 5.220% 0.500% 5.720%" 500
/-- Place, the municipality's adopted rate, and the total printed at the end of the row. -/
def cstRows : List (String × Param × Param) :=
  [("Unincorporated Miami-Dade", cst "mdcCommUnincorporatedMiamiDade" "5.220%" "00000 UNINCORPORATED MIAMI-DADE 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalUnincorporatedMiamiDade" "5.720%" "00000 UNINCORPORATED MIAMI-DADE 5.220% 0.500% 5.720%" 5720),
   ("Aventura", cst "mdcCommAventura" "5.200%" "02681 AVENTURA 5.200% 0.500% 5.700%" 5200, cst "mdcCommTotalAventura" "5.700%" "02681 AVENTURA 5.200% 0.500% 5.700%" 5700),
   ("Bal Harbour", cst "mdcCommBalHarbour" "5.220%" "03275 BAL HARBOUR 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalBalHarbour" "5.720%" "03275 BAL HARBOUR 5.220% 0.500% 5.720%" 5720),
   ("Bay Harbor Islands", cst "mdcCommBayHarborIslands" "5.220%" "03975 BAY HARBOR ISLANDS 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalBayHarborIslands" "5.720%" "03975 BAY HARBOR ISLANDS 5.220% 0.500% 5.720%" 5720),
   ("Biscayne Park", cst "mdcCommBiscaynePark" "5.220%" "06600 BISCAYNE PARK 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalBiscaynePark" "5.720%" "06600 BISCAYNE PARK 5.220% 0.500% 5.720%" 5720),
   ("Coral Gables", cst "mdcCommCoralGables" "5.220%" "14250 CORAL GABLES 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalCoralGables" "5.720%" "14250 CORAL GABLES 5.220% 0.500% 5.720%" 5720),
   ("Cutler Bay", cst "mdcCommCutlerBay" "5.220%" "15968 CUTLER BAY 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalCutlerBay" "5.720%" "15968 CUTLER BAY 5.220% 0.500% 5.720%" 5720),
   ("Doral", cst "mdcCommDoral" "5.220%" "17935 DORAL 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalDoral" "5.720%" "17935 DORAL 5.220% 0.500% 5.720%" 5720),
   ("El Portal", cst "mdcCommElPortal" "5.600%" "20650 EL PORTAL 5.600% 0.500% 6.100%" 5600, cst "mdcCommTotalElPortal" "6.100%" "20650 EL PORTAL 5.600% 0.500% 6.100%" 6100),
   ("Florida City", cst "mdcCommFloridaCity" "5.420%" "22975 FLORIDA CITY 5.420% 0.500% 5.920%" 5420, cst "mdcCommTotalFloridaCity" "5.920%" "22975 FLORIDA CITY 5.420% 0.500% 5.920%" 5920),
   ("Golden Beach", cst "mdcCommGoldenBeach" "2.120%" "26250 GOLDEN BEACH 2.120% 0.500% 2.620%" 2120, cst "mdcCommTotalGoldenBeach" "2.620%" "26250 GOLDEN BEACH 2.120% 0.500% 2.620%" 2620),
   ("Hialeah", cst "mdcCommHialeah" "5.870%" "30000 HIALEAH 5.870% 0.500% 6.370%" 5870, cst "mdcCommTotalHialeah" "6.370%" "30000 HIALEAH 5.870% 0.500% 6.370%" 6370),
   ("Hialeah Gardens", cst "mdcCommHialeahGardens" "5.220%" "30025 HIALEAH GARDENS 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalHialeahGardens" "5.720%" "30025 HIALEAH GARDENS 5.220% 0.500% 5.720%" 5720),
   ("Homestead", cst "mdcCommHomestead" "5.420%" "32275 HOMESTEAD 5.420% 0.500% 5.920%" 5420, cst "mdcCommTotalHomestead" "5.920%" "32275 HOMESTEAD 5.420% 0.500% 5.920%" 5920),
   ("Indian Creek", cst "mdcCommIndianCreek" "0.700%" "33425 INDIAN CREEK 0.700% 0.500% 1.200%" 700, cst "mdcCommTotalIndianCreek" "1.200%" "33425 INDIAN CREEK 0.700% 0.500% 1.200%" 1200),
   ("Key Biscayne", cst "mdcCommKeyBiscayne" "5.220%" "36300 KEY BISCAYNE 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalKeyBiscayne" "5.720%" "36300 KEY BISCAYNE 5.220% 0.500% 5.720%" 5720),
   ("Medley", cst "mdcCommMedley" "6.220%" "43900 MEDLEY 6.220% 0.500% 6.720%" 6220, cst "mdcCommTotalMedley" "6.720%" "43900 MEDLEY 6.220% 0.500% 6.720%" 6720),
   ("Miami", cst "mdcCommMiami" "5.220%" "45000 MIAMI 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalMiami" "5.720%" "45000 MIAMI 5.220% 0.500% 5.720%" 5720),
   ("Miami Beach", cst "mdcCommMiamiBeach" "5.220%" "45025 MIAMI BEACH 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalMiamiBeach" "5.720%" "45025 MIAMI BEACH 5.220% 0.500% 5.720%" 5720),
   ("Miami Gardens", cst "mdcCommMiamiGardens" "5.220%" "45060 MIAMI GARDENS 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalMiamiGardens" "5.720%" "45060 MIAMI GARDENS 5.220% 0.500% 5.720%" 5720),
   ("Miami Lakes", cst "mdcCommMiamiLakes" "5.220%" "45100 MIAMI LAKES 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalMiamiLakes" "5.720%" "45100 MIAMI LAKES 5.220% 0.500% 5.720%" 5720),
   ("Miami Shores", cst "mdcCommMiamiShores" "5.720%" "45175 MIAMI SHORES 5.720% 0.500% 6.220%" 5720, cst "mdcCommTotalMiamiShores" "6.220%" "45175 MIAMI SHORES 5.720% 0.500% 6.220%" 6220),
   ("Miami Springs", cst "mdcCommMiamiSprings" "5.220%" "45200 MIAMI SPRINGS 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalMiamiSprings" "5.720%" "45200 MIAMI SPRINGS 5.220% 0.500% 5.720%" 5720),
   ("North Bay Village", cst "mdcCommNorthBayVillage" "4.900%" "49225 NORTH BAY VILLAGE 4.900% 0.500% 5.400%" 4900, cst "mdcCommTotalNorthBayVillage" "5.400%" "49225 NORTH BAY VILLAGE 4.900% 0.500% 5.400%" 5400),
   ("North Miami", cst "mdcCommNorthMiami" "5.220%" "49450 NORTH MIAMI 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalNorthMiami" "5.720%" "49450 NORTH MIAMI 5.220% 0.500% 5.720%" 5720),
   ("North Miami Beach", cst "mdcCommNorthMiamiBeach" "5.220%" "49475 NORTH MIAMI BEACH 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalNorthMiamiBeach" "5.720%" "49475 NORTH MIAMI BEACH 5.220% 0.500% 5.720%" 5720),
   ("Opa-Locka", cst "mdcCommOpaLocka" "5.220%" "51650 OPA-LOCKA 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalOpaLocka" "5.720%" "51650 OPA-LOCKA 5.220% 0.500% 5.720%" 5720),
   ("Palmetto Bay", cst "mdcCommPalmettoBay" "5.220%" "54275 PALMETTO BAY 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalPalmettoBay" "5.720%" "54275 PALMETTO BAY 5.220% 0.500% 5.720%" 5720),
   ("Pinecrest", cst "mdcCommPinecrest" "5.520%" "56560 PINECREST 5.520% 0.500% 6.020%" 5520, cst "mdcCommTotalPinecrest" "6.020%" "56560 PINECREST 5.520% 0.500% 6.020%" 6020),
   ("South Miami", cst "mdcCommSouthMiami" "5.220%" "67550 SOUTH MIAMI 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalSouthMiami" "5.720%" "67550 SOUTH MIAMI 5.220% 0.500% 5.720%" 5720),
   ("Sunny Isles Beach", cst "mdcCommSunnyIslesBeach" "5.220%" "69555 SUNNY ISLES BEACH 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalSunnyIslesBeach" "5.720%" "69555 SUNNY ISLES BEACH 5.220% 0.500% 5.720%" 5720),
   ("Surfside", cst "mdcCommSurfside" "5.220%" "70075 SURFSIDE 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalSurfside" "5.720%" "70075 SURFSIDE 5.220% 0.500% 5.720%" 5720),
   ("Sweetwater", cst "mdcCommSweetwater" "5.220%" "70275 SWEETWATER 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalSweetwater" "5.720%" "70275 SWEETWATER 5.220% 0.500% 5.720%" 5720),
   ("Virginia Gardens", cst "mdcCommVirginiaGardens" "5.220%" "74575 VIRGINIA GARDENS 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalVirginiaGardens" "5.720%" "74575 VIRGINIA GARDENS 5.220% 0.500% 5.720%" 5720),
   ("West Miami", cst "mdcCommWestMiami" "5.220%" "76525 WEST MIAMI 5.220% 0.500% 5.720%" 5220, cst "mdcCommTotalWestMiami" "5.720%" "76525 WEST MIAMI 5.220% 0.500% 5.720%" 5720)]
def psCite : String := "Fla. Dept. of Revenue, Municipal Public Service Tax Database as of 11/24/2026"
def psSrc : String := "miami-dade/pubs/dor-mpst-table.txt"
def ps (name shown quote : String) (value : Int) (unit : String := "rate") : Param := ⟨name, value, unit, shown, psCite, psSrc, quote⟩
def electricRows : Item × List Item :=
  (⟨"Unincorporated Miami-Dade", ps "mdcElectricUnincorporated" "0.1" "MIAMI-DADE (UNICORPORATED) | MIAMI-DADE | ELECTRIC | 0.1 | 25842" 10000, []⟩,
   [⟨"Aventura", ps "mdcElectricAventura" "0.1" "AVENTURA | MIAMI-DADE | ELECTRIC | 0.1 | 35010" 10000, []⟩,
    ⟨"Bal Harbour", ps "mdcElectricBalHarbour" "0.1" "BAL HARBOUR VILLAGE | MIAMI-DADE | ELECTRIC | 0.1 | 35886" 10000, []⟩,
    ⟨"Bay Harbor Islands", ps "mdcElectricBayHarborIslands" "0.1" "BAY HARBOR ISLAND | MIAMI-DADE | ELECTRIC | 0.1 | 36161" 10000, []⟩,
    ⟨"Biscayne Park", ps "mdcElectricBiscaynePark" "0.1" "BISCAYNE PARK | MIAMI-DADE | ELECTRIC | 0.1 | 40330" 10000, []⟩,
    ⟨"Coral Gables", ps "mdcElectricCoralGables" "0.1" "CORAL GABLES | MIAMI-DADE | ELECTRIC | 0.1 | 25385" 10000, []⟩,
    ⟨"Doral", ps "mdcElectricDoral" "0.1" "DORAL | MIAMI-DADE | ELECTRIC | 0.1 | 37987" 10000, []⟩,
    ⟨"El Portal", ps "mdcElectricElPortal" "0.1" "EL PORTAL VILLAGE | MIAMI-DADE | ELECTRIC | 0.1 | 35340" 10000, []⟩,
    ⟨"Florida City", ps "mdcElectricFloridaCity" "0.1" "FLORIDA CITY | MIAMI-DADE | ELECTRIC | 0.1 | 31728" 10000, []⟩,
    ⟨"Golden Beach", ps "mdcElectricGoldenBeach" "0.08" "GOLDEN BEACH | MIAMI-DADE | ELECTRIC | 0.08 | 34274" 8000, []⟩,
    ⟨"Hialeah", ps "mdcElectricHialeah" "0.1" "HIALEAH | MIAMI-DADE | ELECTRIC | 0.1 | 29746" 10000, []⟩,
    ⟨"Hialeah Gardens", ps "mdcElectricHialeahGardens" "0.1" "HIALEAH GARDENS | MIAMI-DADE | ELECTRIC | 0.1 | 36161" 10000, []⟩,
    ⟨"Homestead", ps "mdcElectricHomestead" "0.1" "HOMESTEAD | MIAMI-DADE | ELECTRIC | 0.1 | 36342" 10000, []⟩,
    ⟨"Indian Creek", ps "mdcElectricIndianCreek" "0" "INDIAN CREEK VILLAGE | MIAMI-DADE | ELECTRIC | 0" 0, []⟩,
    ⟨"Key Biscayne", ps "mdcElectricKeyBiscayne" "0.1" "KEY BISCAYNE | MIAMI-DADE | ELECTRIC | 0.1 | 33407" 10000, []⟩,
    ⟨"Medley", ps "mdcElectricMedley" "0.1" "MEDLEY | MIAMI-DADE | ELECTRIC | 0.1" 10000, []⟩,
    ⟨"Miami", ps "mdcElectricMiami" "0.1" "MIAMI | MIAMI-DADE | ELECTRIC | 0.1 | 31897" 10000, []⟩,
    ⟨"Miami Beach", ps "mdcElectricMiamiBeach" "0.1" "MIAMI BEACH | MIAMI-DADE | ELECTRIC | 0.1 | 23377" 10000, []⟩,
    ⟨"Miami Gardens", ps "mdcElectricMiamiGardens" "0.1" "MIAMI GARDENS | MIAMI-DADE | ELECTRIC | 0.1 | 37987" 10000, []⟩,
    ⟨"Miami Lakes", ps "mdcElectricMiamiLakes" "0.1" "MIAMI LAKES | MIAMI-DADE | ELECTRIC | 0.1 | 36865" 10000, []⟩,
    ⟨"Miami Shores", ps "mdcElectricMiamiShores" "0.1" "MIAMI SHORES VILLAGE | MIAMI-DADE | ELECTRIC | 0.1 | 31279" 10000, []⟩,
    ⟨"Miami Springs", ps "mdcElectricMiamiSprings" "0.1" "MIAMI SPRINGS | MIAMI-DADE | ELECTRIC | 0.1 | 26481" 10000, []⟩,
    ⟨"North Bay Village", ps "mdcElectricNorthBayVillage" "0.1" "NORTH BAY VILLAGE | MIAMI-DADE | ELECTRIC | 0.1 | 32445" 10000, []⟩,
    ⟨"North Miami", ps "mdcElectricNorthMiami" "0.1" "NORTH MIAMI | MIAMI-DADE | ELECTRIC | 0.1 | 25842" 10000, []⟩,
    ⟨"North Miami Beach", ps "mdcElectricNorthMiamiBeach" "0.1" "NORTH MIAMI BEACH | MIAMI-DADE | ELECTRIC | 0.1 | 27639" 10000, []⟩,
    ⟨"Opa-Locka", ps "mdcElectricOpaLocka" "0.1" "OPA-LOCKA | MIAMI-DADE | ELECTRIC | 0.1 | 30937" 10000, []⟩,
    ⟨"Palmetto Bay", ps "mdcElectricPalmettoBay" "0.1" "PALMETTO BAY | MIAMI-DADE | ELECTRIC | 0.1 | 37622" 10000, []⟩,
    ⟨"Pinecrest", ps "mdcElectricPinecrest" "0.1" "PINECREST | MIAMI-DADE | ELECTRIC | 0.1 | 35213" 10000, []⟩,
    ⟨"South Miami", ps "mdcElectricSouthMiami" "0.1" "SOUTH MIAMI | MIAMI-DADE | ELECTRIC | 0.1 | 17699" 10000, []⟩,
    ⟨"Sunny Isles Beach", ps "mdcElectricSunnyIslesBeach" "0.1" "SUNNY ISLES BEACH | MIAMI-DADE | ELECTRIC | 0.1 | 35704" 10000, []⟩,
    ⟨"Surfside", ps "mdcElectricSurfside" "0.1" "SURFSIDE | MIAMI-DADE | ELECTRIC | 0.1 | 36892" 10000, []⟩,
    ⟨"Sweetwater", ps "mdcElectricSweetwater" "0.1" "SWEETWATER | MIAMI-DADE | ELECTRIC | 0.1 | 31992" 10000, []⟩,
    ⟨"Virginia Gardens", ps "mdcElectricVirginiaGardens" "0.1" "VIRGINIA GARDENS VILLAGE | MIAMI-DADE | ELECTRIC | 0.1" 10000, []⟩,
    ⟨"West Miami", ps "mdcElectricWestMiami" "0.1" "WEST MIAMI | MIAMI-DADE | ELECTRIC | 0.1" 10000, []⟩])
def waterRows : Item × List Item :=
  (⟨"Unincorporated Miami-Dade", ps "mdcWaterUnincorporated" "0.1" "MIAMI-DADE (UNICORPORATED) | MIAMI-DADE | WATER | 0.1 | 25842" 10000, []⟩,
   [⟨"Aventura", ps "mdcWaterAventura" "0.1" "AVENTURA | MIAMI-DADE | WATER | 0.1 | 35010" 10000, []⟩,
    ⟨"Bal Harbour", ps "mdcWaterBalHarbour" "0" "BAL HARBOUR VILLAGE | MIAMI-DADE | WATER | 0" 0, []⟩,
    ⟨"Bay Harbor Islands", ps "mdcWaterBayHarborIslands" "0" "BAY HARBOR ISLAND | MIAMI-DADE | WATER | 0" 0, []⟩,
    ⟨"Biscayne Park", ps "mdcWaterBiscaynePark" "0.1" "BISCAYNE PARK | MIAMI-DADE | WATER | 0.1 | 40330" 10000, []⟩,
    ⟨"Coral Gables", ps "mdcWaterCoralGables" "0.1" "CORAL GABLES | MIAMI-DADE | WATER | 0.1 | 25385" 10000, []⟩,
    ⟨"Doral", ps "mdcWaterDoral" "0.1" "DORAL | MIAMI-DADE | WATER | 0.1 | 37987" 10000, []⟩,
    ⟨"El Portal", ps "mdcWaterElPortal" "0.1" "EL PORTAL VILLAGE | MIAMI-DADE | WATER | 0.1 | 35340" 10000, []⟩,
    ⟨"Florida City", ps "mdcWaterFloridaCity" "0" "FLORIDA CITY | MIAMI-DADE | WATER | 0" 0, []⟩,
    ⟨"Golden Beach", ps "mdcWaterGoldenBeach" "0.08" "GOLDEN BEACH | MIAMI-DADE | WATER | 0.08 | 37104" 8000, []⟩,
    ⟨"Hialeah", ps "mdcWaterHialeah" "0.1" "HIALEAH | MIAMI-DADE | WATER | 0.1 | 34239" 10000, []⟩,
    ⟨"Hialeah Gardens", ps "mdcWaterHialeahGardens" "0.1" "HIALEAH GARDENS | MIAMI-DADE | WATER | 0.1 | 36161" 10000, []⟩,
    ⟨"Homestead", ps "mdcWaterHomestead" "0.1" "HOMESTEAD | MIAMI-DADE | WATER | 0.1 | 36342" 10000, []⟩,
    ⟨"Key Biscayne", ps "mdcWaterKeyBiscayne" "0.1" "KEY BISCAYNE | MIAMI-DADE | WATER | 0.1 | 33407" 10000, []⟩,
    ⟨"Miami", ps "mdcWaterMiami" "0.1" "MIAMI | MIAMI-DADE | WATER | 0.1 | 31897" 10000, []⟩,
    ⟨"Miami Beach", ps "mdcWaterMiamiBeach" "0" "MIAMI BEACH | MIAMI-DADE | WATER | 0 | 23377" 0, []⟩,
    ⟨"Miami Gardens", ps "mdcWaterMiamiGardens" "0.1" "MIAMI GARDENS | MIAMI-DADE | WATER | 0.1 | 37987" 10000, []⟩,
    ⟨"Miami Lakes", ps "mdcWaterMiamiLakes" "0.1" "MIAMI LAKES | MIAMI-DADE | WATER | 0.1 | 36865" 10000, []⟩,
    ⟨"Miami Shores", ps "mdcWaterMiamiShores" "0.1" "MIAMI SHORES VILLAGE | MIAMI-DADE | WATER | 0.1 | 33484" 10000, []⟩,
    ⟨"Miami Springs", ps "mdcWaterMiamiSprings" "0.1" "MIAMI SPRINGS | MIAMI-DADE | WATER | 0.1 | 26481" 10000, []⟩,
    ⟨"North Miami", ps "mdcWaterNorthMiami" "0" "NORTH MIAMI | MIAMI-DADE | WATER | 0" 0, []⟩,
    ⟨"North Miami Beach", ps "mdcWaterNorthMiamiBeach" "0.1" "NORTH MIAMI BEACH | MIAMI-DADE | WATER | 0.1 | 34611" 10000, []⟩,
    ⟨"Opa-Locka", ps "mdcWaterOpaLocka" "0.1" "OPA-LOCKA | MIAMI-DADE | WATER | 0.1 | 30937" 10000, []⟩,
    ⟨"Palmetto Bay", ps "mdcWaterPalmettoBay" "0.1" "PALMETTO BAY | MIAMI-DADE | WATER | 0.1 | 37622" 10000, []⟩,
    ⟨"Pinecrest", ps "mdcWaterPinecrest" "0.1" "PINECREST | MIAMI-DADE | WATER | 0.1 | 35213" 10000, []⟩,
    ⟨"South Miami", ps "mdcWaterSouthMiami" "0.1" "SOUTH MIAMI | MIAMI-DADE | WATER | 0.1 | 17699" 10000, []⟩,
    ⟨"Sunny Isles Beach", ps "mdcWaterSunnyIslesBeach" "0.1" "SUNNY ISLES BEACH | MIAMI-DADE | WATER | 0.1 | 35704" 10000, []⟩,
    ⟨"Sweetwater", ps "mdcWaterSweetwater" "0.1" "SWEETWATER | MIAMI-DADE | WATER | 0.1 | 31992" 10000, []⟩,
    ⟨"Virginia Gardens", ps "mdcWaterVirginiaGardens" "0.1" "VIRGINIA GARDENS VILLAGE | MIAMI-DADE | WATER | 0.1" 10000, []⟩])
def naturalGasRows : Item × List Item :=
  (⟨"Unincorporated Miami-Dade", ps "mdcNaturalGasUnincorporated" "0.1" "MIAMI-DADE (UNICORPORATED) | MIAMI-DADE | GAS: NATURAL | 0.1 | 25842" 10000, []⟩,
   [⟨"Aventura", ps "mdcNaturalGasAventura" "0.1" "AVENTURA | MIAMI-DADE | GAS: NATURAL | 0.1 | 35010" 10000, []⟩,
    ⟨"Bal Harbour", ps "mdcNaturalGasBalHarbour" "0.1" "BAL HARBOUR VILLAGE | MIAMI-DADE | GAS: NATURAL | 0.1 | 35886" 10000, []⟩,
    ⟨"Bay Harbor Islands", ps "mdcNaturalGasBayHarborIslands" "0.1" "BAY HARBOR ISLAND | MIAMI-DADE | GAS: NATURAL | 0.1 | 36161" 10000, []⟩,
    ⟨"Biscayne Park", ps "mdcNaturalGasBiscaynePark" "0.1" "BISCAYNE PARK | MIAMI-DADE | GAS: NATURAL | 0.1 | 40330" 10000, []⟩,
    ⟨"Coral Gables", ps "mdcNaturalGasCoralGables" "0.1" "CORAL GABLES | MIAMI-DADE | GAS: NATURAL | 0.1 | 25385" 10000, []⟩,
    ⟨"Doral", ps "mdcNaturalGasDoral" "0.1" "DORAL | MIAMI-DADE | GAS: NATURAL | 0.1 | 37987" 10000, []⟩,
    ⟨"El Portal", ps "mdcNaturalGasElPortal" "0.1" "EL PORTAL VILLAGE | MIAMI-DADE | GAS: NATURAL | 0.1 | 35340" 10000, []⟩,
    ⟨"Florida City", ps "mdcNaturalGasFloridaCity" "0.1" "FLORIDA CITY | MIAMI-DADE | GAS: NATURAL | 0.1 | 31728" 10000, []⟩,
    ⟨"Golden Beach", ps "mdcNaturalGasGoldenBeach" "0.08" "GOLDEN BEACH | MIAMI-DADE | GAS: NATURAL | 0.08 | 37104" 8000, []⟩,
    ⟨"Hialeah", ps "mdcNaturalGasHialeah" "0.1" "HIALEAH | MIAMI-DADE | GAS: NATURAL | 0.1 | 29746" 10000, []⟩,
    ⟨"Hialeah Gardens", ps "mdcNaturalGasHialeahGardens" "0.1" "HIALEAH GARDENS | MIAMI-DADE | GAS: NATURAL | 0.1 | 36161" 10000, []⟩,
    ⟨"Homestead", ps "mdcNaturalGasHomestead" "0.1" "HOMESTEAD | MIAMI-DADE | GAS: NATURAL | 0.1" 10000, []⟩,
    ⟨"Indian Creek", ps "mdcNaturalGasIndianCreek" "0" "INDIAN CREEK VILLAGE | MIAMI-DADE | GAS: NATURAL | 0" 0, []⟩,
    ⟨"Key Biscayne", ps "mdcNaturalGasKeyBiscayne" "0.1" "KEY BISCAYNE | MIAMI-DADE | GAS: NATURAL | 0.1 | 33407" 10000, []⟩,
    ⟨"Medley", ps "mdcNaturalGasMedley" "0.1" "MEDLEY | MIAMI-DADE | GAS: NATURAL | 0.1" 10000, []⟩,
    ⟨"Miami", ps "mdcNaturalGasMiami" "0.1" "MIAMI | MIAMI-DADE | GAS: NATURAL | 0.1 | 31897" 10000, []⟩,
    ⟨"Miami Beach", ps "mdcNaturalGasMiamiBeach" "0.1" "MIAMI BEACH | MIAMI-DADE | GAS: NATURAL | 0.1 | 23377" 10000, []⟩,
    ⟨"Miami Gardens", ps "mdcNaturalGasMiamiGardens" "0.1" "MIAMI GARDENS | MIAMI-DADE | GAS: NATURAL | 0.1 | 37987" 10000, []⟩,
    ⟨"Miami Lakes", ps "mdcNaturalGasMiamiLakes" "0.1" "MIAMI LAKES | MIAMI-DADE | GAS: NATURAL | 0.1 | 36865" 10000, []⟩,
    ⟨"Miami Shores", ps "mdcNaturalGasMiamiShores" "0.1" "MIAMI SHORES VILLAGE | MIAMI-DADE | GAS: NATURAL | 0.1 | 31279" 10000, []⟩,
    ⟨"Miami Springs", ps "mdcNaturalGasMiamiSprings" "0.1" "MIAMI SPRINGS | MIAMI-DADE | GAS: NATURAL | 0.1 | 26481" 10000, []⟩,
    ⟨"North Bay Village", ps "mdcNaturalGasNorthBayVillage" "0.1" "NORTH BAY VILLAGE | MIAMI-DADE | GAS: NATURAL | 0.1 | 32445" 10000, []⟩,
    ⟨"North Miami", ps "mdcNaturalGasNorthMiami" "0.1" "NORTH MIAMI | MIAMI-DADE | GAS: NATURAL | 0.1 | 25842" 10000, []⟩,
    ⟨"North Miami Beach", ps "mdcNaturalGasNorthMiamiBeach" "0.1" "NORTH MIAMI BEACH | MIAMI-DADE | GAS: NATURAL | 0.1 | 27639" 10000, []⟩,
    ⟨"Opa-Locka", ps "mdcNaturalGasOpaLocka" "0.1" "OPA-LOCKA | MIAMI-DADE | GAS: NATURAL | 0.1 | 30937" 10000, []⟩,
    ⟨"Palmetto Bay", ps "mdcNaturalGasPalmettoBay" "0.1" "PALMETTO BAY | MIAMI-DADE | GAS: NATURAL | 0.1 | 37622" 10000, []⟩,
    ⟨"Pinecrest", ps "mdcNaturalGasPinecrest" "0.1" "PINECREST | MIAMI-DADE | GAS: NATURAL | 0.1 | 35213" 10000, []⟩,
    ⟨"South Miami", ps "mdcNaturalGasSouthMiami" "0.1" "SOUTH MIAMI | MIAMI-DADE | GAS: NATURAL | 0.1 | 17699" 10000, []⟩,
    ⟨"Sunny Isles Beach", ps "mdcNaturalGasSunnyIslesBeach" "0.1" "SUNNY ISLES BEACH | MIAMI-DADE | GAS: NATURAL | 0.1 | 35704" 10000, []⟩,
    ⟨"Surfside", ps "mdcNaturalGasSurfside" "0.1" "SURFSIDE | MIAMI-DADE | GAS: NATURAL | 0.1 | 36892" 10000, []⟩,
    ⟨"Sweetwater", ps "mdcNaturalGasSweetwater" "0.1" "SWEETWATER | MIAMI-DADE | GAS: NATURAL | 0.1 | 31992" 10000, []⟩,
    ⟨"Virginia Gardens", ps "mdcNaturalGasVirginiaGardens" "0.1" "VIRGINIA GARDENS VILLAGE | MIAMI-DADE | GAS: NATURAL | 0.1" 10000, []⟩,
    ⟨"West Miami", ps "mdcNaturalGasWestMiami" "0.1" "WEST MIAMI | MIAMI-DADE | GAS: NATURAL | 0.1 | 28753" 10000, []⟩])
def lpGasRows : Item × List Item :=
  (⟨"Unincorporated Miami-Dade", ps "mdcLpGasUnincorporated" "0.1" "MIAMI-DADE (UNICORPORATED) | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 25842" 10000, []⟩,
   [⟨"Aventura", ps "mdcLpGasAventura" "0.1" "AVENTURA | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 35010" 10000, []⟩,
    ⟨"Bal Harbour", ps "mdcLpGasBalHarbour" "0.1" "BAL HARBOUR VILLAGE | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 35886" 10000, []⟩,
    ⟨"Bay Harbor Islands", ps "mdcLpGasBayHarborIslands" "0.1" "BAY HARBOR ISLAND | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 36161" 10000, []⟩,
    ⟨"Biscayne Park", ps "mdcLpGasBiscaynePark" "0.1" "BISCAYNE PARK | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 40330" 10000, []⟩,
    ⟨"Coral Gables", ps "mdcLpGasCoralGables" "0.1" "CORAL GABLES | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 25385" 10000, []⟩,
    ⟨"Doral", ps "mdcLpGasDoral" "0.1" "DORAL | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 37987" 10000, []⟩,
    ⟨"El Portal", ps "mdcLpGasElPortal" "0" "EL PORTAL VILLAGE | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0" 0, []⟩,
    ⟨"Florida City", ps "mdcLpGasFloridaCity" "0.1" "FLORIDA CITY | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 31728" 10000, []⟩,
    ⟨"Golden Beach", ps "mdcLpGasGoldenBeach" "0.08" "GOLDEN BEACH | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.08 | 37104" 8000, []⟩,
    ⟨"Hialeah", ps "mdcLpGasHialeah" "0.1" "HIALEAH | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 29746" 10000, []⟩,
    ⟨"Hialeah Gardens", ps "mdcLpGasHialeahGardens" "0.1" "HIALEAH GARDENS | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 36161" 10000, []⟩,
    ⟨"Homestead", ps "mdcLpGasHomestead" "0.1" "HOMESTEAD | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1" 10000, []⟩,
    ⟨"Indian Creek", ps "mdcLpGasIndianCreek" "0" "INDIAN CREEK VILLAGE | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0" 0, []⟩,
    ⟨"Key Biscayne", ps "mdcLpGasKeyBiscayne" "0.1" "KEY BISCAYNE | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 33407" 10000, []⟩,
    ⟨"Medley", ps "mdcLpGasMedley" "0.1" "MEDLEY | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1" 10000, []⟩,
    ⟨"Miami Beach", ps "mdcLpGasMiamiBeach" "0.1" "MIAMI BEACH | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 23377" 10000, []⟩,
    ⟨"Miami Gardens", ps "mdcLpGasMiamiGardens" "0.1" "MIAMI GARDENS | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 37987" 10000, []⟩,
    ⟨"Miami Lakes", ps "mdcLpGasMiamiLakes" "0.1" "MIAMI LAKES | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 36865" 10000, []⟩,
    ⟨"Miami Shores", ps "mdcLpGasMiamiShores" "0.1" "MIAMI SHORES VILLAGE | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 31279" 10000, []⟩,
    ⟨"Miami Springs", ps "mdcLpGasMiamiSprings" "0.1" "MIAMI SPRINGS | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 26481" 10000, []⟩,
    ⟨"North Bay Village", ps "mdcLpGasNorthBayVillage" "0.1" "NORTH BAY VILLAGE | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 32445" 10000, []⟩,
    ⟨"North Miami", ps "mdcLpGasNorthMiami" "0.1" "NORTH MIAMI | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 25842" 10000, []⟩,
    ⟨"North Miami Beach", ps "mdcLpGasNorthMiamiBeach" "0.1" "NORTH MIAMI BEACH | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 27639" 10000, []⟩,
    ⟨"Opa-Locka", ps "mdcLpGasOpaLocka" "0.1" "OPA-LOCKA | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 30937" 10000, []⟩,
    ⟨"Palmetto Bay", ps "mdcLpGasPalmettoBay" "0.1" "PALMETTO BAY | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 37622" 10000, []⟩,
    ⟨"Pinecrest", ps "mdcLpGasPinecrest" "0.1" "PINECREST | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 35213" 10000, []⟩,
    ⟨"South Miami", ps "mdcLpGasSouthMiami" "0.1" "SOUTH MIAMI | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 17699" 10000, []⟩,
    ⟨"Sunny Isles Beach", ps "mdcLpGasSunnyIslesBeach" "0.1" "SUNNY ISLES BEACH | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 35704" 10000, []⟩,
    ⟨"Surfside", ps "mdcLpGasSurfside" "0.1" "SURFSIDE | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 36892" 10000, []⟩,
    ⟨"Sweetwater", ps "mdcLpGasSweetwater" "0.1" "SWEETWATER | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1 | 31992" 10000, []⟩,
    ⟨"Virginia Gardens", ps "mdcLpGasVirginiaGardens" "0.1" "VIRGINIA GARDENS VILLAGE | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1" 10000, []⟩,
    ⟨"West Miami", ps "mdcLpGasWestMiami" "0.1" "WEST MIAMI | MIAMI-DADE | GAS: LIQUEFIED PETROLEUM | 0.1" 10000, []⟩])
def madeGasRows : Item × List Item :=
  (⟨"Unincorporated Miami-Dade", ps "mdcMadeGasUnincorporated" "0.1" "MIAMI-DADE (UNICORPORATED) | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 25842" 10000, []⟩,
   [⟨"Aventura", ps "mdcMadeGasAventura" "0.1" "AVENTURA | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 35010" 10000, []⟩,
    ⟨"Bal Harbour", ps "mdcMadeGasBalHarbour" "0.1" "BAL HARBOUR VILLAGE | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 35886" 10000, []⟩,
    ⟨"Bay Harbor Islands", ps "mdcMadeGasBayHarborIslands" "0.1" "BAY HARBOR ISLAND | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 36161" 10000, []⟩,
    ⟨"Biscayne Park", ps "mdcMadeGasBiscaynePark" "0.1" "BISCAYNE PARK | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 40330" 10000, []⟩,
    ⟨"Coral Gables", ps "mdcMadeGasCoralGables" "0.1" "CORAL GABLES | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 25385" 10000, []⟩,
    ⟨"Doral", ps "mdcMadeGasDoral" "0.1" "DORAL | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 37987" 10000, []⟩,
    ⟨"El Portal", ps "mdcMadeGasElPortal" "0" "EL PORTAL VILLAGE | MIAMI-DADE | GAS: MANUFACTURED | 0" 0, []⟩,
    ⟨"Florida City", ps "mdcMadeGasFloridaCity" "0.1" "FLORIDA CITY | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 31728" 10000, []⟩,
    ⟨"Golden Beach", ps "mdcMadeGasGoldenBeach" "0.08" "GOLDEN BEACH | MIAMI-DADE | GAS: MANUFACTURED | 0.08 | 37104" 8000, []⟩,
    ⟨"Hialeah", ps "mdcMadeGasHialeah" "0.1" "HIALEAH | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 29746" 10000, []⟩,
    ⟨"Hialeah Gardens", ps "mdcMadeGasHialeahGardens" "0.1" "HIALEAH GARDENS | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 36161" 10000, []⟩,
    ⟨"Homestead", ps "mdcMadeGasHomestead" "0.1" "HOMESTEAD | MIAMI-DADE | GAS: MANUFACTURED | 0.1" 10000, []⟩,
    ⟨"Indian Creek", ps "mdcMadeGasIndianCreek" "0" "INDIAN CREEK VILLAGE | MIAMI-DADE | GAS: MANUFACTURED | 0" 0, []⟩,
    ⟨"Key Biscayne", ps "mdcMadeGasKeyBiscayne" "0.1" "KEY BISCAYNE | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 33407" 10000, []⟩,
    ⟨"Miami", ps "mdcMadeGasMiami" "0.1" "MIAMI | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 31897" 10000, []⟩,
    ⟨"Miami Beach", ps "mdcMadeGasMiamiBeach" "0.1" "MIAMI BEACH | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 23377" 10000, []⟩,
    ⟨"Miami Gardens", ps "mdcMadeGasMiamiGardens" "0.1" "MIAMI GARDENS | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 37987" 10000, []⟩,
    ⟨"Miami Lakes", ps "mdcMadeGasMiamiLakes" "0.1" "MIAMI LAKES | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 36865" 10000, []⟩,
    ⟨"Miami Shores", ps "mdcMadeGasMiamiShores" "0.1" "MIAMI SHORES VILLAGE | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 31279" 10000, []⟩,
    ⟨"Miami Springs", ps "mdcMadeGasMiamiSprings" "0.1" "MIAMI SPRINGS | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 26481" 10000, []⟩,
    ⟨"North Miami", ps "mdcMadeGasNorthMiami" "0.1" "NORTH MIAMI | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 25842" 10000, []⟩,
    ⟨"North Miami Beach", ps "mdcMadeGasNorthMiamiBeach" "0" "NORTH MIAMI BEACH | MIAMI-DADE | GAS: MANUFACTURED | 0" 0, []⟩,
    ⟨"Opa-Locka", ps "mdcMadeGasOpaLocka" "0.1" "OPA-LOCKA | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 30937" 10000, []⟩,
    ⟨"Palmetto Bay", ps "mdcMadeGasPalmettoBay" "0.1" "PALMETTO BAY | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 37622" 10000, []⟩,
    ⟨"Pinecrest", ps "mdcMadeGasPinecrest" "0.1" "PINECREST | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 35213" 10000, []⟩,
    ⟨"South Miami", ps "mdcMadeGasSouthMiami" "0.1" "SOUTH MIAMI | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 17699" 10000, []⟩,
    ⟨"Sunny Isles Beach", ps "mdcMadeGasSunnyIslesBeach" "0.1" "SUNNY ISLES BEACH | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 35704" 10000, []⟩,
    ⟨"Surfside", ps "mdcMadeGasSurfside" "0.1" "SURFSIDE | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 36892" 10000, []⟩,
    ⟨"Sweetwater", ps "mdcMadeGasSweetwater" "0.1" "SWEETWATER | MIAMI-DADE | GAS: MANUFACTURED | 0.1 | 31992" 10000, []⟩,
    ⟨"Virginia Gardens", ps "mdcMadeGasVirginiaGardens" "0" "VIRGINIA GARDENS VILLAGE | MIAMI-DADE | GAS: MANUFACTURED | 0" 0, []⟩,
    ⟨"West Miami", ps "mdcMadeGasWestMiami" "0.1" "WEST MIAMI | MIAMI-DADE | GAS: MANUFACTURED | 0.1" 10000, []⟩])
def fuelOilRows : Item × List Item :=
  (⟨"Unincorporated Miami-Dade", ps "mdcFuelOilUnincorporated" "10%" "MIAMI-DADE (UNICORPORATED) | MIAMI-DADE | FUEL OIL\\KEROSENE | 10% not to exceed $ | 25842" 10000, []⟩,
   [⟨"Aventura", ps "mdcFuelOilAventura" "0.1" "AVENTURA | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 35010" 10000, []⟩,
    ⟨"Bal Harbour", ps "mdcFuelOilBalHarbour" "0.1" "BAL HARBOUR VILLAGE | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 35886" 10000, []⟩,
    ⟨"Bay Harbor Islands", ps "mdcFuelOilBayHarborIslands" "0" "BAY HARBOR ISLAND | MIAMI-DADE | FUEL OIL\\KEROSENE | 0" 0, []⟩,
    ⟨"Biscayne Park", ps "mdcFuelOilBiscaynePark" "0.1" "BISCAYNE PARK | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 40330" 10000, []⟩,
    ⟨"Coral Gables", ps "mdcFuelOilCoralGables" "0.1" "CORAL GABLES | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 25385" 10000, []⟩,
    ⟨"El Portal", ps "mdcFuelOilElPortal" "0" "EL PORTAL VILLAGE | MIAMI-DADE | FUEL OIL\\KEROSENE | 0" 0, []⟩,
    ⟨"Florida City", ps "mdcFuelOilFloridaCity" "0" "FLORIDA CITY | MIAMI-DADE | FUEL OIL\\KEROSENE | 0" 0, []⟩,
    ⟨"Golden Beach", ps "mdcFuelOilGoldenBeach" "0" "GOLDEN BEACH | MIAMI-DADE | FUEL OIL\\KEROSENE | 0" 0, []⟩,
    ⟨"Hialeah", ps "mdcFuelOilHialeah" "0.1" "HIALEAH | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 29746" 10000, []⟩,
    ⟨"Homestead", ps "mdcFuelOilHomestead" "10%" "HOMESTEAD | MIAMI-DADE | FUEL OIL\\KEROSENE | 10% $.04 per gal | 36342" 10000, []⟩,
    ⟨"Indian Creek", ps "mdcFuelOilIndianCreek" "0" "INDIAN CREEK VILLAGE | MIAMI-DADE | FUEL OIL\\KEROSENE | 0" 0, []⟩,
    ⟨"Key Biscayne", ps "mdcFuelOilKeyBiscayne" "0.1" "KEY BISCAYNE | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 33407" 10000, []⟩,
    ⟨"Medley", ps "mdcFuelOilMedley" "0.1" "MEDLEY | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 23581" 10000, []⟩,
    ⟨"Miami", ps "mdcFuelOilMiami" "0.1" "MIAMI | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 31897" 10000, []⟩,
    ⟨"Miami Gardens", ps "mdcFuelOilMiamiGardens" "0.1" "MIAMI GARDENS | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 37987" 10000, []⟩,
    ⟨"Miami Shores", ps "mdcFuelOilMiamiShores" "0.1" "MIAMI SHORES VILLAGE | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 31279" 10000, []⟩,
    ⟨"Miami Springs", ps "mdcFuelOilMiamiSprings" "0.1" "MIAMI SPRINGS | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 26481" 10000, []⟩,
    ⟨"North Miami", ps "mdcFuelOilNorthMiami" "0.1" "NORTH MIAMI | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 26573" 10000, []⟩,
    ⟨"North Miami Beach", ps "mdcFuelOilNorthMiamiBeach" "0.1" "NORTH MIAMI BEACH | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 27639" 10000, []⟩,
    ⟨"Palmetto Bay", ps "mdcFuelOilPalmettoBay" "0.1" "PALMETTO BAY | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 37622" 10000, []⟩,
    ⟨"Pinecrest", ps "mdcFuelOilPinecrest" "0.1" "PINECREST | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 35213" 10000, []⟩,
    ⟨"Sunny Isles Beach", ps "mdcFuelOilSunnyIslesBeach" "0.1" "SUNNY ISLES BEACH | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1 | 35704" 10000, []⟩,
    ⟨"Surfside", ps "mdcFuelOilSurfside" "0.05" "SURFSIDE | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.05 | 33875" 5000, []⟩,
    ⟨"Virginia Gardens", ps "mdcFuelOilVirginiaGardens" "0.1" "VIRGINIA GARDENS VILLAGE | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1" 10000, []⟩,
    ⟨"West Miami", ps "mdcFuelOilWestMiami" "0.1" "WEST MIAMI | MIAMI-DADE | FUEL OIL\\KEROSENE | 0.1" 10000, []⟩])
def fuelOilGallonRows : Item × List Item :=
  (⟨"Doral", ps "mdcFuelOilDoral" "$.04" "DORAL | MIAMI-DADE | FUEL OIL\\KEROSENE | $.04/gal | 37987" 40000 "ucents", []⟩,
   [⟨"Hialeah Gardens", ps "mdcFuelOilHialeahGardens" "$.04" "HIALEAH GARDENS | MIAMI-DADE | FUEL OIL\\KEROSENE | $.04/gal | 36161" 40000 "ucents", []⟩,
    ⟨"Miami Beach", ps "mdcFuelOilMiamiBeach" "$.04" "MIAMI BEACH | MIAMI-DADE | FUEL OIL\\KEROSENE | $.04/gal | 23377" 40000 "ucents", []⟩,
    ⟨"Miami Lakes", ps "mdcFuelOilMiamiLakes" "$.04" "MIAMI LAKES | MIAMI-DADE | FUEL OIL\\KEROSENE | $.04/gal | 36865" 40000 "ucents", []⟩,
    ⟨"Opa-Locka", ps "mdcFuelOilOpaLocka" "$.04" "OPA-LOCKA | MIAMI-DADE | FUEL OIL\\KEROSENE | $.04/gal | 30937" 40000 "ucents", []⟩,
    ⟨"Sweetwater", ps "mdcFuelOilSweetwater" "$.04" "SWEETWATER | MIAMI-DADE | FUEL OIL\\KEROSENE | $.04/gal | 31992" 40000 "ucents", []⟩])

/-! ## Constants -/

def ch212 : String := "florida/statutes/txt/ch212.txt"
def appN : String := "miami-dade/pubs/budget-fy2026-27-appendix-n.txt"
def appNcite : String := "Miami-Dade County FY 2026-27 Adopted Budget, Appendix N"
def surfsideCode : String := "miami-dade/ordinances/surfside-charter-69A.txt"
def balFees : String := "miami-dade/pubs/balharbour-fees-fy2027.txt"
def balForm : String := "miami-dade/pubs/balharbour-btr-2023.txt"
def beachPage : String := "miami-dade/pubs/miamibeach-resort-tax-page.txt"
def codeH : String := "miami-dade/ordinances/fy2024-25-agenda-item-h.txt"

def salesSurtax : Param := ⟨"mdcSalesSurtaxRate", 1000, "rate", "1%", "Form DR-15DSS, Discretionary Sales Surtax Information for Calendar Year 2026", "miami-dade/pubs/dr15dss_26.txt",
  "Miami-Dade 1% (.5%) Jan 1, 1992 None"⟩
def touristRate : Param := ⟨"mdcTouristDevelopmentRate", 2000, "rate", "2%", appNcite, appN, "2% Tourist 1978 Convention centers, arenas,"⟩
def sportsRate : Param := ⟨"mdcProfessionalSportsRate", 1000, "rate", "1%", appNcite, appN, "1% Professional 1990 To pay debt service on bonds issued to"⟩
def conventionRate : Param := ⟨"mdcConventionDevelopmentRate", 3000, "rate", "3 percent", "s. 212.0305(4)(b)1., Fla. Stat. (2026)", ch212,
  "at the rate of 3 percent of the total consideration charged therefor"⟩
def homelessRate : Param := ⟨"mdcHomelessTaxRate", 1000, "rate", "1 percent", "s. 212.0306(1)(b), Fla. Stat. (2026)", ch212,
  "At the rate of 1 percent on the sale of food, beverages, or alcoholic beverages in establishments that are licensed by the state to sell alcoholic beverages for consumption on the premises, except for hotels and motels"⟩
def homelessLimit : Param := ⟨"mdcHomelessTaxRevenueLimit", 40000000, "cents", "$400,000", "s. 212.0306(2)(a)1., Fla. Stat. (2026)", ch212,
  "that had gross annual revenues of $400,000 or less in the previous calendar year, are exempt from the tax authorized by paragraph (1)(b)"⟩
def startDays : Param := ⟨"mdcHomelessTaxStartDays", 45, "count", "45", "s. 212.0306(2)(a)3., Fla. Stat. (2026)", ch212,
  "Projected gross annual revenues shall be determined by dividing gross revenues for the first 45 days by 45, and multiplying the resulting quotient by 365."⟩
def yearDays : Param := ⟨"mdcHomelessTaxYearDays", 365, "count", "365", "s. 212.0306(2)(a)3., Fla. Stat. (2026)", ch212,
  "Projected gross annual revenues shall be determined by dividing gross revenues for the first 45 days by 45, and multiplying the resulting quotient by 365."⟩
def hotelFoodRate : Param := ⟨"mdcHotelFoodRate", 2000, "rate", "2 percent", "s. 212.0306(1)(a), Fla. Stat. (2026)", ch212,
  "At the rate of 2 percent on the sale of food, beverages, or alcoholic beverages in hotels and motels only."⟩

/-- All three municipalities use the same transaction minimum. Bal Harbour item 4(a)
writes “less than fifty (.50¢) cents”. Surfside s. 70-110 uses “less than fifty cents ($.50)”. -/
def resortMinimum : Param := ⟨"mdcResortMinimum", 50, "cents", "$0.50",
  "Miami Beach resort tax guide (2024), exemptions; Bal Harbour packet item 4(a); Surfside s. 70-110",
  "miami-dade/pubs/miamibeach-resort-tax-2024.txt", "Any transaction involving rent or sales price of less than $0.50"⟩
def beachRoomRate : Param := ⟨"mdcMiamiBeachRoomRate", 4000, "rate", "4%", "City of Miami Beach, File/Pay Resort Tax (read December 2026)", beachPage,
  "There is a 4% tax on the rent of a room or rooms in any hotel, motel, rooming house or apartment house"⟩
def beachFoodRate : Param := ⟨"mdcMiamiBeachFoodRate", 2000, "rate", "2%", "City of Miami Beach, File/Pay Resort Tax (read December 2026)", beachPage,
  "a 2% tax levied on the total sales price of all food, beverages, alcoholic beverages (including beer and wine) sold in any restaurant, bar, or nightclub"⟩
def balRoomRate : Param := ⟨"mdcBalHarbourRoomRate", 4000, "rate", "4%", "Bal Harbour Village Fee Schedule FY 2027 (Code s. 18-29)", balFees,
  "Resort Tax on Rent 4% Rent received by the Person renting such Room or Rooms"⟩
def balFoodRate : Param := ⟨"mdcBalHarbourFoodRate", 2000, "rate", "2%", "Bal Harbour Village Fee Schedule FY 2027 (Code s. 18-29)", balFees,
  "Resort Tax on Food & Beverage 2% retail sale price of all items of food or beverages sold at retail"⟩
def surfRoomRate : Param := ⟨"mdcSurfsideRoomRate", 4000, "rate", "four percent", "Surfside Town Code s. 70-109(a)", surfsideCode,
  "a tax of four percent on the rent of every occupancy of a room in any hotel, motel or apartment house in the town"⟩
def surfFoodRate : Param := ⟨"mdcSurfsideFoodRate", 2000, "rate", "two percent", "Surfside Town Code s. 70-109(a)", surfsideCode,
  "also two percent upon the total sales price of all items of food or beverages sold at retail"⟩
def surfCreditRate : Param := ⟨"mdcSurfsideCreditRate", 2000, "rate", "two percent", "Surfside Town Code s. 70-115", surfsideCode,
  "such operator shall be allowed two percent of the amount due and accounted for and remitted to the Town"⟩
def surfCreditCap : Param := ⟨"mdcSurfsideCreditCap", 5000, "cents", "$50.00", "Surfside Town Code s. 70-115", surfsideCode,
  "The amount of compensation is not to exceed $50.00 per monthly remittance per registered business."⟩
def surfLateFirst : Param := ⟨"mdcSurfsideLateFirst", 10000, "rate", "ten percent", "Surfside Town Code s. 70-117(a)", surfsideCode,
  "shall pay a penalty of ten percent of the amount of the tax in addition to the amount of the tax"⟩
def surfLateSecond : Param := ⟨"mdcSurfsideLateSecond", 10000, "rate", "ten percent", "Surfside Town Code s. 70-117(b)", surfsideCode,
  "second delinquency penalty of ten percent of the amount of the tax in addition to the amount of the tax, plus the ten percent penalty first imposed"⟩
def surfFraud : Param := ⟨"mdcSurfsideFraudRate", 25000, "rate", "25 percent", "Surfside Town Code s. 70-117(c)", surfsideCode,
  "a penalty of 25 percent of the amount of the tax shall be added thereto in addition to the penalties stated in subsections (a) and (b)"⟩
def surfInterest : Param := ⟨"mdcSurfsideInterestRate", 1000, "rate", "one percent", "Surfside Town Code s. 70-117(d)", surfsideCode,
  "shall pay interest, at the rate of one percent per month or fraction thereof, on the amount of the tax, exclusive of penalties"⟩
def balCommission : Param := ⟨"mdcBalHarbourCommissionRate", 2000, "rate", "2%", "Bal Harbour Village resort tax packet (2023), item 5", balForm,
  "Each operator shall deduct two percent (2%) of the amount of tax collected and/or due"⟩
def balLateFirst : Param := ⟨"mdcBalHarbourLateFirst", 10000, "rate", "10%", "Bal Harbour Village Fee Schedule FY 2027 (Code s. 18-38)", balFees,
  "Resort Tax Late Fee 10% Of the amount due"⟩
def balLateSecond : Param := ⟨"mdcBalHarbourLateSecond", 10000, "rate", "10%", "Bal Harbour Village resort tax packet (2023), item 7(b), and FY 2027 Fee Schedule, s. 18-38 (ambiguous base)", balForm,
  "shall pay a second delinquency of 10% of the amount of the tax in addition to the full amount of the tax and the 10% penalty first imposed"⟩
def balFraud : Param := ⟨"mdcBalHarbourFraudRate", 25000, "rate", "25%", "Bal Harbour Village resort tax packet (2023), item 7(c)", balForm,
  "a penalty of 25% of the amount of the tax shall be added thereto"⟩
def balInterest : Param := ⟨"mdcBalHarbourInterestRate", 1000, "rate", "1%", "Bal Harbour Village resort tax packet (2023), item 7(d)", balForm,
  "interest at the rate of 1% per month or portion thereof, on the full amount of the tax, exclusive of penalties"⟩

/-- The code prints "three (3) percent"; it is held as the number of percentage points. -/
def dealerFirst : Param := ⟨"mdcDealerCreditFirstPercent", 3, "count", "three", "Miami-Dade County Code s. 29-51.4, as shown in the FY 2024-25 budget ordinance, item H", codeH,
  "dealers shall be allowed three (3) percent of the first one thousand dollars ($1,000.00) of the amount of taxes due"⟩
def dealerLimit : Param := ⟨"mdcDealerCreditLimit", 100000, "cents", "$1,000.00", "Miami-Dade County Code s. 29-51.4, as shown in the FY 2024-25 budget ordinance, item H", codeH,
  "dealers shall be allowed three (3) percent of the first one thousand dollars ($1,000.00) of the amount of taxes due"⟩
def dealerRest : Param := ⟨"mdcDealerCreditSecondRate", 1000, "rate", "one percent", "Miami-Dade County Code s. 29-51.4, as shown in the FY 2024-25 budget ordinance, item H", codeH,
  "and one percent of all amounts in excess of one thousand dollars ($1,000.00) on each"⟩

def deedStateRate : Param := ⟨"mdcDeedStateRate", 60, "cents", "60 cents", "Rule 12B-4.012, Fla. Admin. Code; Dept. of Revenue, Documentary Stamp Tax page", "miami-dade/pubs/dor-docstamp.txt",
  "The tax rate for Miami-Dade County is 60 cents on each $100, or portion thereof, of the total consideration."⟩
def deedSurtaxRate : Param := ⟨"mdcDeedSurtaxRate", 45, "cents", "45 cents", "s. 125.0167(1), Fla. Stat. (2026); Dept. of Revenue, Documentary Stamp Tax page", "miami-dade/pubs/dor-docstamp.txt",
  "Miami-Dade County also has a surtax of 45 cents on each $100, or portion thereof, of the total consideration."⟩

def fuelChart : String := "miami-dade/pubs/fuel-25B05-05-chart-2026.txt"
def fuelCite : String := "Fla. Dept. of Revenue, 2026 Fuel Tax Rates, Exhibit B"
def fuelRow : String := "Miami-Dade $0.220 $0.00125 $0.01 $0.06 $0.03 $0.099 $0.199 $0.159 $0.040 $0.42025"
def gasNinth : Param := ⟨"mdcGasNinthCent", 10000, "ucents", "$0.01", fuelCite, fuelChart, fuelRow⟩
def gasOption : Param := ⟨"mdcGasLocalOption", 60000, "ucents", "$0.06", fuelCite, fuelChart, fuelRow⟩
def gasAdditional : Param := ⟨"mdcGasAdditionalOption", 30000, "ucents", "$0.03", fuelCite, fuelChart, fuelRow⟩
def dieselNinth : Param := ⟨"mdcDieselNinthCent", 10000, "ucents", "1 cent", "s. 336.021(6), Fla. Stat. (2026)", "florida/statutes/txt/ch336.txt",
  "shall be levied in every county at the rate of 1 cent per gallon of diesel fuel"⟩
def dieselOption : Param := ⟨"mdcDieselLocalOption", 60000, "ucents", "6 cents", "s. 336.025(9), Fla. Stat. (2026)", "florida/statutes/txt/ch336.txt",
  "the tax on diesel fuel authorized in this section shall be levied in every county at the rate of 6 cents per net gallon"⟩

def fuelOilCap : Param := ⟨"mdcFuelOilCap", 40000, "ucents", "4 cents", "s. 166.231(2), Fla. Stat. (2026)", "florida/statutes/txt/ch166.txt",
  "fuel oil shall be taxed at a rate not to exceed 4 cents per gallon"⟩
def utilityLimit : Param := ⟨"mdcUtilityTaxLimit", 10000, "rate", "10 percent", "s. 166.231(1)(a), Fla. Stat. (2026)", "florida/statutes/txt/ch166.txt",
  "shall not exceed 10 percent of the payments received by the seller of the taxable item from the purchaser for the purchase of such service"⟩

def stormRate : Param := ⟨"mdcStormwaterRate", 750, "cents", "$7.50", "Miami-Dade County Implementing Order 4-87 (effective October 1, 2025)", "miami-dade/pubs/IO-04-87-stormwater.txt",
  "The Stormwater Utility Fee is $7.50 per month effective October 1, 2025, per Equivalent Residential Unit (ERU)"⟩
def io110 : String := "Miami-Dade County Implementing Order 4-110 (effective October 1, 2026)"
def waterCharge : Param := ⟨"mdcWaterConnectionRate", 1390000, "ucents", "$1.39", io110, "miami-dade/pubs/IO-04-110.txt", "Connection Charge Rate Per average daily gallon $1.39"⟩
def sewerCharge : Param := ⟨"mdcSewerConnectionRate", 5600000, "ucents", "$5.60", io110, "miami-dade/pubs/IO-04-110.txt", "Connection Charge Rate Per average daily gallon $5.60"⟩
def sewerGrayCharge : Param := ⟨"mdcSewerGraywaterConnectionRate", 2800000, "ucents", "$2.80", io110, "miami-dade/pubs/IO-04-110.txt",
  "Per average daily gallon for customers utilizing a graywater disposal system $2.80"⟩

/-! ## Rules: rooms -/

/-- 0 elsewhere, 1 Miami Beach, 2 Bal Harbour, 3 Surfside. -/
def placeInput : Input := choice "place" "Where the property is" ["Elsewhere in the county", "Miami Beach", "Bal Harbour", "Surfside"]
def rentInput : Input := amt "rent" "Guest ledger total for one stay of up to six months before taxes, with mandatory fees, occupancy deposits and fair value of noncash payment, without unused refundable security deposits."

/-- Who is exempt from the state's tax on lodging is exempt from the county's three taxes too: ss. 125.0104(3)(a)1. and 212.0305 refer to chapter 212. -/
def lodgingIf (cite quote text : String) : Condition := ⟨text, s!"s. {cite}, Fla. Stat. (2026)", "florida/statutes/txt/ch212.txt", quote⟩
def lodgingConditions : List Condition :=
  [lodgingIf "212.03(7)(a)" "Full-time students enrolled in an institution offering postsecondary education and military personnel currently on active duty who reside in the facilities described in subsection (1) shall be exempt from the tax imposed by this section."
     "The guest is not a full-time college student or on active duty in the military",
   lodgingIf "212.03(7)(a), (c)" "any person who resides in any building or group of buildings intended primarily for lease or rent to persons as their permanent or principal place of residence."
     "The building mainly serves guests who stay for a short time, and is not meant as a permanent home for its tenants",
   lodgingIf "212.03(4)" "any person who shall have entered into a bona fide written lease for longer than 6 months in duration for continuous residence at any one hotel"
     "The guest has no written lease for more than 6 months and has not already lived there, and paid the tax, for 6 months"]

def touristTax : Rule :=
  { fn := "TouristDevelopmentTax", title := "Tourist development tax on rooms", jur := "miami-dade", cat := "excise"
    records := ["mdc-tourist-development-tax"], cite := "s. 125.0104(3)(c), Fla. Stat. (2026); Miami-Dade County Code s. 29-51"
    conditions := lodgingConditions
    doc := "the county's 2% tax on lodging rented for six months or less. Not due in Miami Beach, Bal Harbour or Surfside, which have their own resort tax."
    inputs := [rentInput, placeInput], body := .ifEq (v 1) 0 (atRate (v 0) touristRate) 0 }
def sportsTax : Rule :=
  { fn := "ProfessionalSportsTax", title := "Professional sports facility tax on rooms", jur := "miami-dade", cat := "excise"
    records := ["mdc-professional-sports-tax"], cite := "s. 125.0104(3)(l), Fla. Stat. (2026); Miami-Dade County Code ss. 29-51, 29-54"
    conditions := lodgingConditions
    doc := "the county's 1% tax on lodging for the professional sports facility. Not due in Miami Beach, Bal Harbour or Surfside."
    inputs := [rentInput, placeInput], body := .ifEq (v 1) 0 (atRate (v 0) sportsRate) 0 }
def conventionTax : Rule :=
  { fn := "ConventionDevelopmentTax", title := "Convention development tax on rooms", jur := "miami-dade", cat := "excise"
    records := ["mdc-convention-development-tax"], cite := "s. 212.0305(4)(b), Fla. Stat. (2026); Miami-Dade County Code s. 29-60"
    conditions := lodgingConditions
    doc := "the county's 3% convention development tax on lodging. It is due in Miami Beach, on top of the city's resort tax, but not in Bal Harbour or Surfside."
    inputs := [rentInput, placeInput], body := .ifLe (v 1) 1 (atRate (v 0) conventionRate) 0 }

structure ResortTax where
  base : Flat

def ResortTax.rule (f : ResortTax) : Rule :=
  { f.base.rule with body := .ifLe resortMinimum (v 0) (atRate (v 0) f.base.rate) 0 }

def resortFlat (fn title city record cite what doc : String) (rate : Param) (conditions : List Condition := []) : ResortTax :=
  ⟨{ fn := fn, title := title, jur := "miami-dade", cat := "excise", records := [record], cite := cite, doc := s!"the {city} resort tax on {doc}", input := amt what (if what = "rent" then rentInput.doc else "Price of one food and drink transaction before taxes"), rate := rate, conditions := conditions }⟩
def beachRooms : ResortTax := resortFlat "MiamiBeachResortTaxRooms" "Miami Beach resort tax: rooms" "City of Miami Beach's 4%" "mdc-miami-beach-resort-tax" "Miami Beach City Code ch. 102, art. IV" "rent" "room rent for six months or less." beachRoomRate
def beachFood : ResortTax := resortFlat "MiamiBeachResortTaxFood" "Miami Beach resort tax: food and drink" "City of Miami Beach's 2%" "mdc-miami-beach-resort-tax" "Miami Beach City Code ch. 102, art. IV" "sales" "food and drink." beachFoodRate
def balRooms : ResortTax := resortFlat "BalHarbourResortTaxRooms" "Bal Harbour resort tax: rooms" "Village of Bal Harbour's 4%" "mdc-bal-harbour-resort-tax" "Bal Harbour Village Code s. 18-29" "rent" "room rent." balRoomRate
def balFood : ResortTax := resortFlat "BalHarbourResortTaxFood" "Bal Harbour resort tax: food and drink" "Village of Bal Harbour's 2%" "mdc-bal-harbour-resort-tax" "Bal Harbour Village Code s. 18-29" "sales" "retail food and drink." balFoodRate
  [⟨"The law requires this place of business to have a license from the Florida Department of Business and Professional Regulation", "Bal Harbour Village Code s. 18-29; Village schedule of fees, fiscal year 2027", "miami-dade/pubs/balharbour-fees-fy2027.txt",
    "Resort Tax on Food & Beverage 2% retail sale price of all items of food or beverages sold at retail, Sec. 18-29 at any place of business in the Village required by law to be licensed by the Florida Department of Business and Professional Regulation"⟩]
def surfRooms : ResortTax := resortFlat "SurfsideResortTaxRooms" "Surfside resort tax: rooms" "Town of Surfside's 4%" "mdc-surfside-resort-tax" "Surfside Town Code s. 70-109" "rent" "room rent." surfRoomRate
def surfFood : ResortTax := resortFlat "SurfsideResortTaxFood" "Surfside resort tax: food and drink" "Town of Surfside's 2%" "mdc-surfside-resort-tax" "Surfside Town Code s. 70-109" "sales" "retail food and drink." surfFoodRate

def lodgingRecords : List String :=
  ["mdc-tourist-development-tax", "mdc-professional-sports-tax", "mdc-convention-development-tax", "mdc-miami-beach-resort-tax", "mdc-bal-harbour-resort-tax", "mdc-surfside-resort-tax"]
def roomTaxesLocal : Rule :=
  { fn := "LocalRoomTaxes", title := "All county and city taxes on a room", jur := "miami-dade", cat := "excise", records := lodgingRecords
    cite := "ss. 125.0104, 212.0305(4)(b), Fla. Stat. (2026); municipal resort tax codes"
    conditions := lodgingConditions
    doc := "the local taxes on an ordinary taxable stay at one place: tourist development, professional sports and convention development taxes or the city resort tax, each rounded to the cent. State sales tax is separate."
    inputs := [rentInput, placeInput]
    body :=
      .letE "resort" (.ifEq (v 1) 1 (beachRooms.rule.app [v 0]) (.ifEq (v 1) 2 (balRooms.rule.app [v 0]) (.ifEq (v 1) 3 (surfRooms.rule.app [v 0]) 0))) <|
      touristTax.app [v 0, v 1] + sportsTax.app [v 0, v 1] + conventionTax.app [v 0, v 1] + v 2 }
def salesTaxHere : Rule :=
  { fn := "MiamiDadeSalesTax", title := "Sales tax on a sale in Miami-Dade", jur := "miami-dade", cat := "sales", records := ["mdc-discretionary-sales-surtax", "fl-sales-tax-general", "fl-discretionary-surtax"]
    cite := "ss. 212.05, 212.054, 212.055, 212.12(10), Fla. Stat. (2026); Form DR-15DSS (2026)"
    doc := "state sales tax of 6% plus Miami-Dade's 1% surtax on one sale that is taxed at the general rate. On a single item of tangible property the surtax stops at $5,000. A boat has a rule of its own."
    conditions := [⟨"The sales record is for a general-rate retail sale, outside electricity, new mobile homes and coin-operated amusement machines.", "Fla. Stat. § 212.05(1)(a)1.a.", "florida/statutes/txt/ch212.txt", "[note 1](a)1.a. At the rate of 6 percent of the sales price of each item or article of tangible personal property when sold at retail in this state, computed on each taxable sale for the purpose of remitting the amount of tax due the state, and including each and every retail sale."⟩]
    inputs := [amt "price" "Taxable sales price of the item, service or rental", ⟨"singleItem", "choice:No,Yes", 0, 1, "Is this a single item of tangible property, or items sold together that are normally sold in bulk or form one working unit?"⟩]
    body := Florida.salesTax.app [v 0, salesSurtax, v 1] }
def roomTaxesAll : Rule :=
  { fn := "AllRoomTaxes", title := "State, county and city taxes on a room", jur := "miami-dade", cat := "excise", records := lodgingRecords ++ ["mdc-discretionary-sales-surtax", "fl-sales-tax-general"]
    cite := "ss. 125.0104, 212.03, 212.0305, 212.054, Fla. Stat. (2026); municipal resort tax codes"
    doc := "the taxes on an ordinary taxable stay: state sales tax with the county surtax (rounded together), plus each local lodging tax rounded separately. No tax is charged on another tax."
    conditions := lodgingConditions
    inputs := [rentInput, placeInput], body := salesTaxHere.app [v 0, 0] + roomTaxesLocal.app [v 0, v 1] }

/-! ## Rules: food and drink -/

def foodInput : Input := amt "sales" "Taxable sales of food and drink, before taxes"
def foodPeriod : Input := choice "foodPeriod" "Which collection period applies to this sale? Annual changes take effect February 1. Skip the first review if open fewer than 45 days at year-end."
  ["Annual test in force from February 1", "January with prior exemption", "January with prior collection",
   "First 45 days of business", "After day 45 and exempt under the projection", "After day 45 and continuing collection"]

def homelessTax : Rule :=
  { fn := "HomelessDomesticViolenceTax", title := "Homeless and domestic violence tax on food and drink", jur := "miami-dade", cat := "excise"
    records := ["mdc-food-beverage-homeless-tax"], cite := "s. 212.0306(1)(b), (2), Fla. Stat. (2026)"
    doc := "the county’s 1% food and drink tax. For the period after day 45 and before the first annual review, use the new business projection test."
    inputs := [{ foodInput with doc := "Taxable food and drink sales excluding packaged alcohol for off-premises consumption and sales exempt from state tax" },
      amt "lastYearRevenue" "Previous calendar year gross revenue for the annual test", placeInput, foodPeriod]
    body := .ifEq (v 2) 0
      (.letE "tax" (atRate (v 0) homelessRate) <|
        .ifEq (v 3) 0 (.ifLe (v 1) homelessLimit 0 (v 4))
          (.ifEq (v 3) 1 0 (.ifEq (v 3) 4 0 (v 4)))) 0 }
def homelessStart : Rule :=
  { fn := "HomelessTaxNewBusinessMustContinue", title := "New restaurant: must it keep collecting the 1% tax?", jur := "miami-dade", cat := "excise", unit := "flag"
    records := ["mdc-food-beverage-homeless-tax"], cite := "s. 212.0306(2)(a)3., Fla. Stat. (2026)"
    doc := "the 1% startup projection. A result of 1 means continue collecting and 0 means collection may stop."
    inputs := [amt "first45Days" "Gross revenue of the first 45 days of business"]
    body := .ifLe (v 0 * yearDays) (homelessLimit * startDays) 0 1 }
def hotelFoodTax : Rule :=
  { fn := "HotelFoodBeverageTax", title := "Tourist development surtax on hotel food and drink", jur := "miami-dade", cat := "excise"
    records := ["mdc-food-beverage-hotel-tax"], cite := "s. 212.0306(1)(a), (2)(d), Fla. Stat. (2026)"
    doc := "the county’s 2% hotel food tax with no revenue threshold."
    inputs := [foodInput, placeInput], body := .ifEq (v 1) 0 (atRate (v 0) hotelFoodRate) 0 }

/-! ## Rules: credits and penalties of collectors -/

def dealerCredit : Rule :=
  { fn := "CountyTouristTaxDealerCredit", title := "Dealer's credit on county tourist and food taxes (low confidence)", jur := "miami-dade", cat := "excise"
    records := ["mdc-lodging-dealer-credit"], cite := "Miami-Dade County Code s. 29-51.4, as shown in the FY 2024-25 budget ordinance, item H"
    doc := "the county dealer allowance of 3% of the first $1,000 of tax and 1% of the rest. LOW CONFIDENCE: this is the code text printed in a 2024 ordinance; a county page that could not be opened is reported to apply the state rule instead (2.5% of the first $1,200). Confirm before relying on it."
    inputs := [amt "taxDue" "County tax due on the return"]
    body := halfUp.app [.min (v 0) dealerLimit * (dealerFirst * (rateScale / 100)) + .max 0 (v 0 - dealerLimit) * dealerRest, rateScale] }
def surfCredit : Rule :=
  { fn := "SurfsideResortTaxCredit", title := "Surfside resort tax: operator's credit", jur := "miami-dade", cat := "excise", records := ["mdc-surfside-resort-tax"], cite := "Surfside Town Code s. 70-115"
    doc := "the part of the resort tax a Surfside operator may keep for collecting, recording and paying it on time: 2% of the tax, at most $50 a month for each registered business."
    conditions :=
      [⟨"The tax for the month is filed and paid on time", "Surfside Town Code ss. 70-115, 70-116", "miami-dade/ordinances/surfside-charter-69A.txt", "The two-percent allowance shall not be granted, nor shall any deduction be permitted, where the tax is delinquent at the time of payment"⟩,
       ⟨"The business keeps the records and files the reports that the town requires", "Surfside Town Code s. 70-115", "miami-dade/ordinances/surfside-charter-69A.txt", "or where there is a manifest failure to maintain proper records or make proper prescribed reports."⟩]
    inputs := [amt "taxDue" "Resort tax due for the month"], body := .min (atRate (v 0) surfCreditRate) surfCreditCap }
def balCredit : Flat :=
  { fn := "BalHarbourResortTaxCommission", title := "Bal Harbour resort tax: operator's commission", jur := "miami-dade", cat := "excise", records := ["mdc-bal-harbour-resort-tax"]
    cite := "Bal Harbour Village resort tax packet (2023), item 5", doc := "the Bal Harbour commission of 2% per tax column, with no maximum. Only the 2023 packet supports this rate."
    input := amt "taxDue" "Monthly tax from one Line D column only, rooms or food and drink", rate := balCommission }

/-- 0 on time, 1 late, 2 later than the 30th day after the tax became delinquent. -/
def latenessInput : Input := choice "lateness" "When the tax was paid; the second penalty starts after the 30th day following the date it became delinquent" ["On time", "Up to 30 days delinquent", "More than 30 days delinquent"]
def resortPenalty (fn city record cite : String) (first second : Param) : Rule :=
  { fn := fn, title := city ++ " resort tax: late penalty", jur := "miami-dade", cat := "penalty", records := [record], cite := cite
    doc := s!"the {city} penalty for paying resort tax late: 10% of the tax, and a second 10% of the tax if it is still unpaid after the 30th day following the date it became delinquent. Each penalty is rounded to the cent. Interest is separate."
    inputs := [amt "tax" "Resort tax that was not paid on time", latenessInput]
    body := .ifEq (v 1) 0 0 (.ifEq (v 1) 1 (atRate (v 0) first) (atRate (v 0) first + atRate (v 0) second)) }
def surfPenalty : Rule := resortPenalty "SurfsideResortTaxLatePenalty" "Surfside" "mdc-surfside-resort-tax" "Surfside Town Code s. 70-117(a), (b)" surfLateFirst surfLateSecond
def balPenalty : Rule :=
  let r := resortPenalty "BalHarbourResortTaxLatePenalty" "Bal Harbour" "mdc-bal-harbour-resort-tax"
    "Bal Harbour Village resort tax packet (2023), item 7(a)–(b), and FY 2027 Fee Schedule, s. 18-38" balLateFirst balLateSecond
  { r with doc := r.doc ++ " The 2023 packet bases both penalties on tax alone ($200 total on $1,000). The FY 2027 fee schedule could include the first penalty in the second base ($210 total). Confirm with the village." }
def resortInterest (fn city record cite : String) (rate : Param) : Rule :=
  { fn := fn, title := city ++ " resort tax: interest", jur := "miami-dade", cat := "penalty", records := [record], cite := cite
    doc := s!"{city} interest on late resort tax: 1% of the tax for each month or part of a month since it became delinquent. Rounded once."
    inputs := [amt "tax" "Unpaid resort tax excluding penalties", ⟨"months", "count", 0, 600, "Months of delinquency; a started month counts in full"⟩]
    body := atRate (v 0) (v 1 * rate) }
def surfInterestRule : Rule := resortInterest "SurfsideResortTaxInterest" "Surfside" "mdc-surfside-resort-tax" "Surfside Town Code s. 70-117(d)" surfInterest
def balInterestRule : Rule :=
  let r := resortInterest "BalHarbourResortTaxInterest" "Bal Harbour" "mdc-bal-harbour-resort-tax" "Bal Harbour Village resort tax packet (2023), item 7(d)" balInterest
  { r with doc := r.doc ++ " Only the 2023 packet supports this rate." }
def surfFraudRule : Flat :=
  { fn := "SurfsideResortTaxFraudPenalty", title := "Surfside resort tax: fraud penalty", jur := "miami-dade", cat := "penalty", records := ["mdc-surfside-resort-tax"], cite := "Surfside Town Code s. 70-117(c)"
    doc := "the extra 25% of the tax charged in Surfside when nonpayment is due to fraud, on top of the late penalties.", input := amt "tax" "Resort tax not paid because of fraud", rate := surfFraud }
def balFraudRule : Flat :=
  { fn := "BalHarbourResortTaxFraudPenalty", title := "Bal Harbour resort tax: fraud penalty", jur := "miami-dade", cat := "penalty", records := ["mdc-bal-harbour-resort-tax"], cite := "Bal Harbour Village resort tax packet (2023), item 7(c)"
    doc := "the extra 25% of the tax charged in Bal Harbour when nonpayment is due to fraud, on top of the late penalties. Only the 2023 packet supports this rate.", input := amt "tax" "Resort tax not paid because of fraud", rate := balFraud }

/-! ## Rules: deeds, fuel, utilities, communications, fees -/

-- The base belongs to the closing statement, not the eligibility questionnaire.
-- Rule 12B-4.013(1), (3) and s. 201.02(9), Fla. Stat.
private def considerationInput := amt "consideration" "Closing statement total including promises, debt discharged or assumed and fair market value for exchanges, counting each once. For a judicial foreclosure certificate, the winning bid alone."

def deedState : PerHundred :=
  { fn := "MiamiDadeDeedStateTax", title := "Miami-Dade deed: state documentary stamp tax", jur := "miami-dade", cat := "transfer", records := ["mdc-documentary-surtax"], cite := "s. 201.02, Fla. Stat. (2026); Rule 12B-4.012, Fla. Admin. Code"
    doc := "the state documentary stamp tax on a deed to Miami-Dade property: 60 cents for each $100 of consideration or fraction of it (70 cents in every other county)."
    input := considerationInput, rate := deedStateRate }
def deedSurtax : PerHundred :=
  { fn := "MiamiDadeDeedSurtax", title := "Miami-Dade deed: county surtax", jur := "miami-dade", cat := "transfer", records := ["mdc-documentary-surtax", "fl-doc-stamp-miami-dade-surtax"], cite := "ss. 125.0167(1), 201.031(1), Fla. Stat. (2026)"
    doc := "the county surtax of 45 cents per $100 of consideration or fraction thereof."
    input := considerationInput, rate := deedSurtaxRate }
def deedTotal : Rule :=
  { fn := "MiamiDadeDeedTax", title := "All stamp taxes on a Miami-Dade deed", jur := "miami-dade", cat := "transfer", records := ["mdc-documentary-surtax", "fl-doc-stamp-miami-dade-surtax"], cite := "ss. 125.0167(1), 201.02, 201.031(1), Fla. Stat. (2026); Rule 12B-4.012, Fla. Admin. Code"
    doc := "state stamp tax plus county surtax on a deed to Miami-Dade property: $1.05 for each $100 or fraction, or 60 cents if the deed transfers only a single-family residence (house, condominium or co-op unit)."
    inputs := [considerationInput, ⟨"onlyHome", "choice:No,Yes", 0, 1, "Does the deed transfer only a single-family residence?"⟩]
    body := .ifEq (v 1) 1 (deedState.rule.app [v 0]) (deedState.rule.app [v 0] + deedSurtax.rule.app [v 0]) }

def localFuel : Rated :=
  { fn := "MiamiDadeLocalFuelTax", title := "Miami-Dade local option fuel taxes", jur := "miami-dade", cat := "excise", records := ["mdc-local-option-gasoline-tax", "mdc-local-option-diesel-tax"]
    cite := "ss. 206.41, 206.87, 336.021, 336.025, Fla. Stat. (2026); Dept. of Revenue, 2026 Fuel Tax Rates"
    doc := "the county's local option taxes inside the pump price: 10 cents a gallon on gasoline (1 + 6 + 3) and 7 cents on undyed diesel (1 + 6). The county budget prints 5 cents for the last gasoline part; that is the legal maximum, and 3 cents is levied."
    input := ⟨"gallons", "qty", 0, 1000000000000, "Net gallons for Miami-Dade delivery in hundredths of a gallon"⟩, kind := ("fuel", "Kind of fuel")
    first := ⟨"Gasoline", gasNinth, [gasOption, gasAdditional]⟩, rest := [⟨"Undyed diesel", dieselNinth, [dieselOption]⟩], per := ucentsPerCentHundredths }

def chargesInput : Input := amt "charges" "Taxable payments received by the seller, excluding separately stated fuel adjustment charges"
def utility (fn what : String) (rows : Item × List Item) (missing : String) : Rated :=
  { fn := fn, title := "Utility tax on " ++ what, jur := "miami-dade", cat := "excise", records := ["mdc-public-service-tax-unincorporated", "mdc-public-service-tax-municipal"]
    cite := "s. 166.231(1), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database (November 24, 2026)"
    doc := s!"the public service tax on {what} at the rate the municipality, or the county for the unincorporated area, reported to the state. {missing}"
    input := chargesInput, kind := ("place", "Municipality where the service is used"), first := rows.1, rest := rows.2, per := rateScale }
def electricTax : Rated := utility "MiamiDadeUtilityTaxElectricity" "electricity" electricRows "Cutler Bay is not in the database."
def waterTax : Rated := utility "MiamiDadeUtilityTaxWater" "water service" waterRows "Cutler Bay, Indian Creek, Medley, North Bay Village, Surfside and West Miami have no usable entry and are left out."
def naturalGasTax : Rated := utility "MiamiDadeUtilityTaxNaturalGas" "metered natural gas" naturalGasRows "Cutler Bay is not in the database."
def lpGasTax : Rated := utility "MiamiDadeUtilityTaxPropane" "liquefied petroleum gas" lpGasRows "Cutler Bay and the City of Miami have no usable entry and are left out."
def madeGasTax : Rated := utility "MiamiDadeUtilityTaxManufacturedGas" "manufactured gas" madeGasRows "Cutler Bay, Medley and North Bay Village have no usable entry and are left out."

def fuelOilTax : Rule :=
  { fn := "MiamiDadeUtilityTaxFuelOil", title := "Utility tax on fuel oil (places with a percentage rate)", jur := "miami-dade", cat := "excise", records := ["mdc-public-service-tax-unincorporated", "mdc-public-service-tax-municipal"]
    cite := "s. 166.231(2), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database (November 24, 2026)"
    doc := "the public service tax on fuel oil or kerosene where the reported rate is a percentage: that percentage of the price, but never more than 4 cents a gallon. North Bay Village and South Miami have no entry and are left out."
    inputs := [amt "charges" "Taxable payments received for fuel oil or kerosene", ⟨"gallons", "qty", 0, 1000000000000, "Gallons bought, in hundredths of a gallon"⟩,
      choice "place" "Municipality where the fuel oil is used" ((fuelOilRows.1 :: fuelOilRows.2).map (·.label)),
      choice "engineUse" "Is this fuel oil or kerosene for an aircraft engine, aircraft propulsion or an internal combustion engine?" ["No", "Yes"]]
    body := .ifEq (v 3) 1 0 <| .letE "unitRate" (pickE (v 2) 0 fuelOilRows.1 fuelOilRows.2) (.min (atRate (v 0) (v 4)) (halfUp.app [v 1 * fuelOilCap, ucentsPerCentHundredths])) }
def fuelOilGallons : Rated :=
  { fn := "MiamiDadeUtilityTaxFuelOilPerGallon", title := "Utility tax on fuel oil (places with a rate per gallon)", jur := "miami-dade", cat := "excise", records := ["mdc-public-service-tax-municipal"]
    cite := "s. 166.231(2), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database (November 24, 2026)", doc := "the public service tax on fuel oil or kerosene in the municipalities that reported 4 cents a gallon."
    input := ⟨"gallons", "qty", 0, 1000000000000, "Gallons bought, in hundredths of a gallon"⟩, kind := ("place", "Municipality where the fuel oil is used"), first := fuelOilGallonRows.1, rest := fuelOilGallonRows.2, per := ucentsPerCentHundredths }

def cstItem (r : String × Param × Param) : Item := ⟨r.1, r.2.1, [cstConversion]⟩
def communications : Rated :=
  { fn := "MiamiDadeLocalCommunicationsTax", title := "Local communications services tax", jur := "miami-dade", cat := "excise", records := ["mdc-local-communications-services-tax"]
    cite := "ss. 202.16(3), 202.19, Fla. Stat. (2026); Dept. of Revenue, TIP 25A19-02"
    doc := "the local part of the tax on telephone, cable and streaming video service for a service address in the county: the municipality's rate plus the 0.5% that replaces the sales surtax. It is rounded separately from the state communications tax."
    input := amt "sales" "Communications charges assigned to the service address, before tax: one charge or the whole invoice", kind := ("place", "Municipality of the service address"), first := cstItem (cstRows.headD ("", cstConversion, cstConversion)), rest := cstRows.tail.map cstItem, per := rateScale }

def communicationsBill : Rule :=
  { communications.rule with
    inputs := communications.rule.inputs ++ [choice "service" "Cross-boundary private circuit or inbound interstate calls at an address listed on a direct-pay permit?"
      ["Neither", "Private circuit", "Inbound calls on permit", "Both"]]
    body := .letE "unitRate" (pickE (v 1) 0 communications.first communications.rest) (halfUp.app [v 0 * v 3, rateScale]) }

def stormwater : Rule :=
  { fn := "MiamiDadeStormwaterFee", title := "Stormwater utility fee", jur := "miami-dade", cat := "fee", records := ["mdc-stormwater-utility-fee"], cite := "Miami-Dade County Implementing Order 4-87 (effective October 1, 2025)"
    doc := "the county stormwater fee of $7.50 a month for each equivalent residential unit (ERU). Take the number of units from the bill; the county's rule for fractions could not be read."
    inputs := [⟨"units", "qty", 0, 1000000000, "Equivalent residential units on the bill, in hundredths of a unit"⟩, ⟨"months", "count", 0, 12, "Number of months"⟩]
    body := halfUp.app [v 0 * v 1 * stormRate, 100] }
def connection : Rated :=
  { fn := "MiamiDadeWaterSewerConnectionCharge", title := "Water and sewer connection charge", jur := "miami-dade", cat := "fee", records := ["mdc-water-sewer-connection-charge"], cite := io110
    doc := "the one-time charge for new or increased water and sewer use, for each gallon of average daily use added. The county's table of gallons per day for each kind of building is not included."
    input := ⟨"gallonsPerDay", "count", 0, 1000000000, "Average daily gallons added"⟩, kind := ("service", "What is being connected")
    first := ⟨"Water and sewer", waterCharge, [sewerCharge]⟩
    rest := [⟨"Water only", waterCharge, []⟩, ⟨"Sewer only", sewerCharge, []⟩, ⟨"Sewer with a graywater system", sewerGrayCharge, []⟩, ⟨"Water and sewer with a graywater system", waterCharge, [sewerGrayCharge]⟩]
    per := ucentsPerCent }

/-! ## Theorems: rooms -/

theorem touristTax_eval (x p : Int) : touristTax.run [x, p] = if p = 0 then (x * 2000 + 100000 / 2) / 100000 else 0 := rfl
theorem sportsTax_eval (x p : Int) : sportsTax.run [x, p] = if p = 0 then (x * 1000 + 100000 / 2) / 100000 else 0 := rfl
theorem conventionTax_eval (x p : Int) : conventionTax.run [x, p] = if p ≤ 1 then (x * 3000 + 100000 / 2) / 100000 else 0 := rfl
/-- **The minimum applies to each transaction before cent rounding.**
Law: Miami Beach resort tax exemptions, Bal Harbour packet item 4(a), Surfside Code s. 70-110.
Says: each of the three cities charges zero below 50 cents, then 4% on rent or 2% on food rounded to the nearest cent.
Why: at 49 cents the old rules charged two cents or one cent. The tests also guard the first taxable price.
Covers: MiamiBeachResortTaxRooms, MiamiBeachResortTaxFood, BalHarbourResortTaxRooms, BalHarbourResortTaxFood, SurfsideResortTaxRooms, SurfsideResortTaxFood -/
theorem resort_amount (x : Int) :
    let rooms := if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0
    let food := if 50 ≤ x then (x * 2000 + 100000 / 2) / 100000 else 0
    beachRooms.rule.run [x] = rooms ∧ balRooms.rule.run [x] = rooms ∧ surfRooms.rule.run [x] = rooms ∧
    beachFood.rule.run [x] = food ∧ balFood.rule.run [x] = food ∧ surfFood.rule.run [x] = food := by
  exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem resort_edges :
    beachRooms.rule.run [49] = 0 ∧ beachFood.rule.run [49] = 0 ∧ balRooms.rule.run [49] = 0 ∧
    balFood.rule.run [49] = 0 ∧ surfRooms.rule.run [49] = 0 ∧ surfFood.rule.run [49] = 0 ∧
    beachRooms.rule.run [50] = 2 ∧ surfFood.rule.run [50] = 1 := by decide +kernel

theorem roomTaxesLocal_eval (x p : Int) : roomTaxesLocal.run [x, p] = touristTax.run [x, p] + sportsTax.run [x, p] + conventionTax.run [x, p] +
    (if p = 1 then (if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0) else if p = 2 then (if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0) else if p = 3 then (if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0) else 0) := by
  have e : roomTaxesLocal.run [x, p] = touristTax.run [x, p] + sportsTax.run [x, p] + conventionTax.run [x, p] +
      eval [x, p] (.ifEq (v 1) 1 (beachRooms.rule.app [v 0]) (.ifEq (v 1) 2 (balRooms.rule.app [v 0]) (.ifEq (v 1) 3 (surfRooms.rule.app [v 0]) 0))) := rfl
  rw [e]; rfl
theorem roomTaxesAll_eval (x p : Int) : roomTaxesAll.run [x, p] = (x * 6000 + x * 1000 + 100000 / 2) / 100000 + roomTaxesLocal.run [x, p] := rfl

/-- **Each county room tax applies exactly where the law puts it.**
Law: s. 125.0104(3)(b) (no county tourist levy in cities that impose a chapter 67-930 resort tax); Appendix N of the 2026-27 budget: "Geographic area includes Miami-Dade County except Miami Beach, Bal
Harbour and Surfside" for the 2% and 1% taxes and "except Bal Harbour and Surfside" for the 3% tax.
Says: outside the three cities the taxes are the nearest cent to 2%, 1% and 3% of the rent; in Miami Beach only the 3% tax is due; in Bal Harbour and Surfside none is.
Why: Miami Beach is the trap: it is outside two of the taxes and inside the third.
Limits: whether a rental is exempt, or longer than six months, is decided before calling the rule. -/
theorem room_tax_areas (x : Int) :
    (Nearest (touristTax.run [x, 0]) (x * 2000) 100000 ∧ Nearest (sportsTax.run [x, 0]) (x * 1000) 100000 ∧ Nearest (conventionTax.run [x, 0]) (x * 3000) 100000) ∧
    (touristTax.run [x, 1] = 0 ∧ sportsTax.run [x, 1] = 0 ∧ Nearest (conventionTax.run [x, 1]) (x * 3000) 100000) ∧
    (∀ p, 2 ≤ p → touristTax.run [x, p] = 0 ∧ sportsTax.run [x, p] = 0 ∧ conventionTax.run [x, p] = 0) := by
  refine ⟨⟨halfUp_nearest (x * 2000) 100000 (by decide), halfUp_nearest (x * 1000) 100000 (by decide), halfUp_nearest (x * 3000) 100000 (by decide)⟩,
    ⟨rfl, rfl, halfUp_nearest (x * 3000) 100000 (by decide)⟩, fun p hp => ?_⟩
  rw [touristTax_eval, sportsTax_eval, conventionTax_eval, ite_eq_right (by omega), ite_eq_right (by omega), ite_eq_right (by omega)]
  exact ⟨rfl, rfl, rfl⟩

/-- **All taxes on a room: 13% in most of the county, 14% in Miami Beach, 11% in Bal Harbour and Surfside.**
Law: 6% state tax (s. 212.03), 1% surtax (s. 212.054), and the local taxes above.
Says: the sum of the separately rounded taxes is within two cents of 13% of the rent in most of the county, one and a half cents of 14% in Miami Beach and one cent of 11% in Bal Harbour and Surfside. Below 50 cents the city rates drop out, leaving 10% and 7% respectively.
Why: these are the rates a hotel quotes. Two of the three differ from the usual 13%.
Limits: the state tax and surtax are rounded together here, as in the state's rule for one sale. -/
theorem room_total_rates (x : Int) :
    (100 * roomTaxesAll.run [x, 0] ≤ 13 * x + 200 ∧ 13 * x ≤ 100 * roomTaxesAll.run [x, 0] + 200) ∧
    (100 * roomTaxesAll.run [x, 1] ≤ (10 * x + (if 50 ≤ x then 4 * x else 0)) + 150 ∧ (10 * x + (if 50 ≤ x then 4 * x else 0)) ≤ 100 * roomTaxesAll.run [x, 1] + 150) ∧
    (100 * roomTaxesAll.run [x, 2] ≤ (7 * x + (if 50 ≤ x then 4 * x else 0)) + 100 ∧ (7 * x + (if 50 ≤ x then 4 * x else 0)) ≤ 100 * roomTaxesAll.run [x, 2] + 100) ∧ roomTaxesAll.run [x, 3] = roomTaxesAll.run [x, 2] := by
  have e0 : roomTaxesAll.run [x, 0] = (x * 6000 + x * 1000 + 100000 / 2) / 100000 +
      ((x * 2000 + 100000 / 2) / 100000 + (x * 1000 + 100000 / 2) / 100000 + (x * 3000 + 100000 / 2) / 100000 + 0) := rfl
  have e1 : roomTaxesAll.run [x, 1] = (x * 6000 + x * 1000 + 100000 / 2) / 100000 + (0 + 0 + (x * 3000 + 100000 / 2) / 100000 + (if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0)) := rfl
  have e2 : roomTaxesAll.run [x, 2] = (x * 6000 + x * 1000 + 100000 / 2) / 100000 + (0 + 0 + 0 + (if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0)) := rfl
  have e3 : roomTaxesAll.run [x, 3] = (x * 6000 + x * 1000 + 100000 / 2) / 100000 + (0 + 0 + 0 + (if 50 ≤ x then (x * 4000 + 100000 / 2) / 100000 else 0)) := rfl
  rw [e0, e1, e2, e3]
  split <;> omega

/-- **Finding: three county taxes rounded separately are not one 6% tax. They differ by up to a cent, both ways.**
Law: three separate levies (ss. 125.0104(3)(c), 125.0104(3)(l), 212.0305(4)(b)); no text found on rounding them together.
Says: outside the three cities, the 2%, 1% and 3% taxes rounded one by one differ from 6% rounded once by at most one cent. Both directions occur: a $100.50 room pays $6.04 separately and $6.03 combined; a
$100.16 room pays $6.00 separately and $6.01 combined.
Why: a hotel system that uses one 6% rate will not reconcile with a county return that lists the taxes separately. The size of the gap is exact.
Limits: which method the county expects could not be confirmed. -/
theorem county_room_rounding (x : Int) :
    halfUp.run [x * 6000, 100000] - 1 ≤ roomTaxesLocal.run [x, 0] ∧ roomTaxesLocal.run [x, 0] ≤ halfUp.run [x * 6000, 100000] + 1 ∧
    roomTaxesLocal.run [10050, 0] = 604 ∧ halfUp.run [10050 * 6000, 100000] = 603 ∧ roomTaxesLocal.run [10016, 0] = 600 ∧ halfUp.run [10016 * 6000, 100000] = 601 := by
  have e : roomTaxesLocal.run [x, 0] = (x * 2000 + 100000 / 2) / 100000 + (x * 1000 + 100000 / 2) / 100000 + (x * 3000 + 100000 / 2) / 100000 + 0 := rfl
  have h : halfUp.run [x * 6000, 100000] = (x * 6000 + 100000 / 2) / 100000 := rfl
  refine ⟨by rw [e, h]; omega, by rw [e, h]; omega, ?_⟩
  decide +kernel

/-- **Finding: the "major fraction of each dollar" wording changes the 2% tax by at most one cent.**
Law: s. 125.0104(3)(c): "at a rate of 1 percent or 2 percent of each dollar and major fraction of each dollar of the total consideration charged".
Says: the rule taxes the exact charge. Read literally, the statute first rounds the charge to whole dollars (more than 50 cents goes up). For every charge the two readings of the 2% tax are at most one
cent apart; for a $100.60 room they give $2.01 and $2.02. For the 1% tax they differ only when the charge ends in exactly 50 cents, and then by one cent.
Why: the question is unsettled. The theorem shows what is at stake: one cent per charge, never more.
Limits: which reading the county applies could not be confirmed. -/
theorem major_fraction (x : Int) :
    touristTax.run [x, 0] - 1 ≤ (x + 49) / 100 * 2 ∧ (x + 49) / 100 * 2 ≤ touristTax.run [x, 0] + 1 ∧
    touristTax.run [10060, 0] = 201 ∧ ((10060 + 49) / 100 * 2 : Int) = 202 ∧
    (sportsTax.run [x, 0] ≠ (x + 49) / 100 ↔ x % 100 = 50) ∧ (x % 100 = 50 → sportsTax.run [x, 0] = (x + 49) / 100 + 1) := by
  have a : touristTax.run [x, 0] = (x * 2000 + 100000 / 2) / 100000 := rfl
  have b : sportsTax.run [x, 0] = (x * 1000 + 100000 / 2) / 100000 := rfl
  refine ⟨by rw [a]; omega, by rw [a]; omega, by decide +kernel, by decide, by rw [b]; omega, by rw [b]; omega⟩

/-- **Room taxes are never negative and never fall when the rent rises.**
Law: none; sanity property.
Says: at every place, a higher rent never gives a lower total, and the total is at least zero.
Why: covers all four area branches and all five taxes at once. -/
theorem room_total_mono (x y p : Int) (hx : 0 ≤ x) (h : x ≤ y) : 0 ≤ roomTaxesAll.run [x, p] ∧ roomTaxesAll.run [x, p] ≤ roomTaxesAll.run [y, p] := by
  have h7 : (x * 6000 + x * 1000 + 100000 / 2) / 100000 ≤ (y * 6000 + y * 1000 + 100000 / 2) / 100000 := by omega
  have h1 : (x * 1000 + 100000 / 2) / 100000 ≤ (y * 1000 + 100000 / 2) / 100000 := by omega
  have h2 : (x * 2000 + 100000 / 2) / 100000 ≤ (y * 2000 + 100000 / 2) / 100000 := by omega
  have h3 : (x * 3000 + 100000 / 2) / 100000 ≤ (y * 3000 + 100000 / 2) / 100000 := by omega
  have h4 : (x * 4000 + 100000 / 2) / 100000 ≤ (y * 4000 + 100000 / 2) / 100000 := by omega
  have l7 : 0 ≤ (x * 6000 + x * 1000 + 100000 / 2) / 100000 := by omega
  have l1 : 0 ≤ (x * 1000 + 100000 / 2) / 100000 := by omega
  have l2 : 0 ≤ (x * 2000 + 100000 / 2) / 100000 := by omega
  have l3 : 0 ≤ (x * 3000 + 100000 / 2) / 100000 := by omega
  have l4 : 0 ≤ (x * 4000 + 100000 / 2) / 100000 := by omega
  simp only [roomTaxesAll_eval, roomTaxesLocal_eval, touristTax_eval, sportsTax_eval, conventionTax_eval]
  constructor <;> (repeat' split) <;> omega

/-- **Miami-Dade sales tax: 7% up to $5,000 for one item, 6% above; always 7% otherwise.**
Law: s. 212.05(1)(a)1.a. (6 percent); Form DR-15DSS 2026 (Miami-Dade 1%); s. 212.054(2)(b)1.
Says: the tax is the nearest cent to 6% of the price plus 1% of the price, where the 1% stops at $5,000 for a single item of tangible property. A $12,000 machine pays $770, not $840.
Why: it fixes the county rate inside the general Florida rule, so a Miami-Dade business cannot enter the wrong one. -/
theorem salesTaxHere_correct (p s : Int) :
    Nearest (salesTaxHere.run [p, s]) (p * 6000 + (if s = 1 then min p 500000 else p) * 1000) 100000 ∧ salesTaxHere.run [1200000, 1] = 77000 :=
  ⟨Florida.salesTax_correct p 1000 s, by decide +kernel⟩

/-! ## Theorems: food and drink -/

/-- **Which food sales bear the one percent tax.**
Law: s. 212.0306(2)(a)1.–3., (d). Annual changes start February 1. New businesses collect for 45 days.
Says: the annual branch tests last year's revenue. January uses the prior status. Startups collect through day 45 and then use the projection result. Resort cities remain excluded in all periods.
Why: a formerly exempt restaurant with $500,000 last year owes zero on a $100 January sale, then $1 in February. -/
theorem homeless_period (x r p period : Int) :
    homelessTax.run [x, r, p, period] =
      if p = 0 then
        if period = 0 then (if r ≤ 40000000 then 0 else (x * 1000 + 50000) / 100000)
        else if period = 1 then 0 else if period = 4 then 0 else (x * 1000 + 50000) / 100000
      else 0 := rfl

theorem homeless_change :
    homelessTax.run [10000, 50000000, 0, 1] = 0 ∧ homelessTax.run [10000, 50000000, 0, 0] = 100 ∧
    homelessTax.run [10000, 0, 0, 2] = 100 ∧ homelessTax.run [10000, 0, 0, 3] = 100 := by decide +kernel

theorem homelessTax_eval (x r p : Int) : homelessTax.run [x, r, p, 0] = if p = 0 then (if r ≤ 40000000 then 0 else (x * 1000 + 100000 / 2) / 100000) else 0 := rfl

/-- **The 1% tax starts one cent above $400,000 of last year's revenue, and only outside the resort-tax cities.**
Law: s. 212.0306(2)(a)1.: "gross annual revenues of $400,000 or less in the previous calendar year, are exempt"; (2)(d) for the cities.
Says: at $400,000.00 or less nothing is due; at $400,000.01 the tax is the nearest cent to 1% of the sales; in Miami Beach, Bal Harbour and Surfside it is always zero.
Why: the threshold is a cliff on revenue, not on taxable sales: crossing it by a cent makes every later sale taxable. "Less than" instead of "or less" would be wrong at the edge.
Limits: this is the annual branch effective February 1. January and startup periods are covered by homeless_period. -/
theorem homelessTax_correct (x r : Int) :
    (r ≤ 40000000 → homelessTax.run [x, r, 0, 0] = 0) ∧ (40000001 ≤ r → Nearest (homelessTax.run [x, r, 0, 0]) (x * 1000) 100000) ∧ (∀ p, p ≠ 0 → homelessTax.run [x, r, p, 0] = 0) := by
  refine ⟨fun h => ?_, fun h => ?_, fun p h => ?_⟩
  · rw [homelessTax_eval, ite_eq_left rfl, ite_eq_left h]
  · rw [homelessTax_eval, ite_eq_left rfl, ite_eq_right (by omega)]
    exact halfUp_nearest (x * 1000) 100000 (by decide)
  · rw [homelessTax_eval, ite_eq_right h]

/-- **A new restaurant may stop collecting if its first 45 days brought in $49,315.06 or less.**
Law: s. 212.0306(2)(a)3.: "dividing gross revenues for the first 45 days by 45, and multiplying the resulting quotient by 365"; may cease if projected revenue is "$400,000 or less".
Says: the rule answers "must continue" exactly when (revenue / 45) x 365, computed without any rounding, exceeds $400,000; that happens from $49,315.07 up.
Why: rounding the daily average to cents first, as a calculator would, can flip the answer near the edge. The rule multiplies both sides out, and the theorem turns the test into one number an owner can use. -/
theorem homelessStart_correct (g : Int) :
    (homelessStart.run [g] = 1 ↔ 40000000 * 45 < g * 365) ∧ (homelessStart.run [g] = 1 ↔ 4931507 ≤ g) ∧ (homelessStart.run [g] = 0 ↔ g ≤ 4931506) := by
  have e : homelessStart.run [g] = if g * 365 ≤ 40000000 * 45 then 0 else 1 := rfl
  rw [e]; split <;> omega

/-- **The county’s 2% hotel and motel food and beverage tax and 1% food and beverage tax both exclude the three resort-tax cities in 2026.**
Law: s. 212.0306(2)(d): "Sales in cities or towns presently imposing a municipal resort tax ... are exempt from the taxes authorized by subsection (1)".
Says: in the three cities both county food taxes are zero, whatever the sales and revenue. Elsewhere the hotel tax is the nearest cent to 2%.
Why: charging both is an overcharge of up to 2% on every meal in those cities.
Limits: a city may opt in to the 1% tax by ordinance and referendum. None was found for 2026. The separate county discretionary sales surtax under s. 212.054(2)(a) can still apply. -/
theorem food_tax_exclusive (x r p period : Int) :
    (p ≠ 0 → homelessTax.run [x, r, p, period] = 0 ∧ hotelFoodTax.run [x, p] = 0) ∧ Nearest (hotelFoodTax.run [x, 0]) (x * 2000) 100000 := by
  refine ⟨fun h => ⟨by rw [homeless_period, ite_eq_right h], ?_⟩, halfUp_nearest (x * 2000) 100000 (by decide)⟩
  show (if p = 0 then _ else (0 : Int)) = 0
  exact ite_eq_right h

/-! ## Theorems: credits and penalties -/

theorem dealerCredit_eval (t : Int) : dealerCredit.run [t] = (min t 100000 * (3 * (100000 / 100)) + max 0 (t - 100000) * 1000 + 100000 / 2) / 100000 := rfl

/-- **County dealer's credit: 3% of the first $1,000 of tax and 1% of the rest, and how far the state rule is from it.**
Law: Miami-Dade County Code s. 29-51.4, as printed in a 2024 budget ordinance; s. 212.12(1)(a), Fla. Stat. for the state rule.
Says: the credit is the nearest cent to 3% of min(tax, $1,000) plus 1% of the rest; $30 at $1,000 and $45 at $2,500. The state's allowance (2.5% of the first $1,200) is never larger: $30 at $2,500. Above
$1,200 of tax the gap is at least $2 and grows by 1% of each further dollar.
Why: two sources disagree about which rule the county uses today. The theorem says which one is safe to assume: a business that deducts the state amount never deducts too much under either reading.
Limits: low confidence. Whether one return gets one credit or two (articles V and VI of the code) is not known. -/
theorem dealerCredit_correct (t : Int) (ht : 0 ≤ t) :
    Nearest (dealerCredit.run [t]) (min t 100000 * 3000 + max 0 (t - 100000) * 1000) 100000 ∧ dealerCredit.run [100000] = 3000 ∧ dealerCredit.run [250000] = 4500 ∧
    Florida.collectionAllowance.run [250000] = 3000 ∧ Florida.collectionAllowance.run [t] ≤ dealerCredit.run [t] ∧
    (120000 ≤ t → dealerCredit.run [t] - Florida.collectionAllowance.run [t] = (t - 100000 + 50) / 100) := by
  have s : Florida.collectionAllowance.run [t] = (min t 120000 * 2500 + 100000 / 2) / 100000 := rfl
  refine ⟨?_, by decide +kernel, by decide +kernel, by decide +kernel, ?_, ?_⟩
  · unfold Nearest; rw [dealerCredit_eval]; omega
  · rw [s, dealerCredit_eval]; omega
  · intro h; rw [s, dealerCredit_eval]; omega

/-- **Surfside caps the operator's 2% at $50 a month; Bal Harbour does not.**
Law: Surfside Town Code s. 70-115 ("not to exceed $50.00 per monthly remittance per registered business"); Bal Harbour resort tax packet, item 5 (no maximum).
Says: Surfside's credit is the smaller of $50 and the nearest cent to 2% of the tax, and is $50 from $2,499.75 of monthly tax on. Bal Harbour's is the same 2% without the cap. It is larger than Surfside's exactly from $2,500.25 on; up to $2,500.24 both round to the same amount.
Why: the two codes share most of their wording. Copying one city's rule to the other gives a wrong credit to every operator with at least $2,500.25 of tax a month.
Limits: the return is filed and paid on time, and the credit is computed on one amount for the month. -/
theorem operator_credits (t : Int) :
    (∃ k, Nearest k (t * 2000) 100000 ∧ surfCredit.run [t] = min k 5000 ∧ balCredit.rule.run [t] = k) ∧ (surfCredit.run [t] = 5000 ↔ 249975 ≤ t) ∧
    (surfCredit.run [t] < balCredit.rule.run [t] ↔ 250025 ≤ t) ∧ surfCredit.run [t] ≤ balCredit.rule.run [t] := by
  have a : surfCredit.run [t] = min ((t * 2000 + 100000 / 2) / 100000) 5000 := rfl
  have b : balCredit.rule.run [t] = (t * 2000 + 100000 / 2) / 100000 := rfl
  exact ⟨⟨_, halfUp_nearest (t * 2000) 100000 (by decide), a, b⟩, by rw [a]; omega, by rw [a, b]; omega, by rw [a, b]; omega⟩

/-- **Late resort tax: 10%, then another 10% of the tax itself.**
Law: Surfside Town Code s. 70-117(a), (b): the second penalty applies to an operator who fails to pay "on or before the 30th day following the date on which the tax first became delinquent"; Bal Harbour packet, item
7(a), (b), in nearly the same words.
Says: nothing on time; the nearest cent to 10% when late; exactly twice that amount after the 30th day. Both municipalities give the same result.
Why: the second 10% is on the tax, not on tax plus the first penalty, and paying on the 30th day itself still avoids it.
Limits: rounding each penalty separately is an assumption (the codes are silent). Interest and the fraud penalty are separate rules.
Covers: BalHarbourResortTaxLatePenalty -/
theorem resort_penalty_correct (t : Int) :
    surfPenalty.run [t, 0] = 0 ∧ Nearest (surfPenalty.run [t, 1]) (t * 10000) 100000 ∧ surfPenalty.run [t, 2] = 2 * surfPenalty.run [t, 1] ∧ ∀ l, balPenalty.run [t, l] = surfPenalty.run [t, l] := by
  refine ⟨rfl, halfUp_nearest (t * 10000) 100000 (by decide), ?_, fun _ => rfl⟩
  have a : surfPenalty.run [t, 2] = (t * 10000 + 100000 / 2) / 100000 + (t * 10000 + 100000 / 2) / 100000 := rfl
  have b : surfPenalty.run [t, 1] = (t * 10000 + 100000 / 2) / 100000 := rfl
  omega

/-- **Finding: Bal Harbour's 2027 fee schedule can be read as charging 1% of the tax more.**
Law: Bal Harbour Fee Schedule FY 2027: "10% Of amount due plus the first 10% Penalty imposed"; the 2023 packet: "10% of the amount of the tax in addition to the full amount of the tax and the 10% penalty first imposed".
Says: if the second fee were 10% of (tax + first penalty), it would exceed the amount used here by 1% of the tax, to within one cent; on $10,000 of tax, $1,100 instead of $1,000.
Why: puts a price on an ambiguous line. The rule follows the longer 2023 text, which matches Surfside's code.
Limits: the village code itself could not be read.
Covers: BalHarbourResortTaxLatePenalty -/
theorem balHarbour_second_fee (t : Int) :
    let first := balPenalty.run [t, 1]
    let second := balPenalty.run [t, 2] - first
    let other := halfUp.run [(t + first) * 10000, 100000]
    100 * (other - second) ≤ t + 100 ∧ t ≤ 100 * (other - second) + 100 ∧ halfUp.run [(1000000 + balPenalty.run [1000000, 1]) * 10000, 100000] = 110000 := by
  have a : balPenalty.run [t, 1] = (t * 10000 + 100000 / 2) / 100000 := rfl
  have b : balPenalty.run [t, 2] = (t * 10000 + 100000 / 2) / 100000 + (t * 10000 + 100000 / 2) / 100000 := rfl
  have c : ∀ n : Int, halfUp.run [n, 100000] = (n + 100000 / 2) / 100000 := fun _ => rfl
  refine ⟨?_, ?_, by decide +kernel⟩ <;> simp only [a, b, c] <;> omega

/-- **Resort tax interest: 1% of the tax for each started month, not compounded.**
Law: Surfside Town Code s. 70-117(d): "one percent per month or fraction thereof, on the amount of the tax, exclusive of penalties"; Bal Harbour packet, item 7(d): "1% per month or portion thereof".
Says: interest is the nearest cent to tax x months / 100, zero for no months, never falls with time, and is the same in both municipalities.
Why: charging interest on penalties, or compounding it, overstates the debt.
Limits: the number of started months is counted by the caller.
Covers: BalHarbourResortTaxInterest -/
theorem resort_interest_correct (t m k : Int) (ht : 0 ≤ t) (h : m ≤ k) :
    Nearest (surfInterestRule.run [t, m]) (t * m) 100 ∧ surfInterestRule.run [t, 0] = 0 ∧ surfInterestRule.run [t, m] ≤ surfInterestRule.run [t, k] ∧
    ∀ n, balInterestRule.run [t, n] = surfInterestRule.run [t, n] := by
  have e : ∀ n, surfInterestRule.run [t, n] = (t * (n * 1000) + 100000 / 2) / 100000 := fun _ => rfl
  have a : ∀ n, t * (n * 1000) = t * n * 1000 := fun n => (Int.mul_assoc t n 1000).symm
  have b : t * m ≤ t * k := Int.mul_le_mul_of_nonneg_left h ht
  refine ⟨?_, ?_, ?_, fun _ => rfl⟩
  · unfold Nearest; rw [e, a]; omega
  · rw [e, Int.zero_mul, Int.mul_zero]; rfl
  · rw [e, e, a, a]; omega

/-! ## Theorems: deeds, fuel, utilities, communications, fees -/

/-- **Miami-Dade deeds: $1.05 per started $100, or 60 cents for a single-family home.**
Law: Rule 12B-4.012 (60 cents); s. 125.0167(1) ("45 cents for each $100 or fractional part thereof"); s. 201.031(1) (single-family residence).
Says: with k the consideration in hundreds of dollars rounded up, the tax is 60k cents when only a home is transferred and 105k cents otherwise.
Why: the statute that everyone quotes, s. 201.02, prints 70 cents. Using it in Miami-Dade is wrong for every deed.
Limits: whether a deed transfers "only" a single-family residence is a legal question for the caller. -/
theorem deed_correct (x : Int) :
    ∃ k, Ceil k x 10000 ∧ deedTotal.run [x, 1] = k * 60 ∧ deedTotal.run [x, 0] = k * 105 ∧ deedTotal.run [x, 0] = deedState.rule.run [x] + deedSurtax.rule.run [x] := by
  refine ⟨(x + (10000 - 1)) / 10000, ceilDiv_ceil x 10000 (by decide), rfl, ?_, rfl⟩
  show (x + (10000 - 1)) / 10000 * 60 + (x + (10000 - 1)) / 10000 * 45 = _
  omega

/-- **The two official Miami-Dade deed examples.**
Law: Fla. Dept. of Revenue, Documentary Stamp Tax page: a $500,000 vacant lot ("The total tax due is $5,250") and a home transferred in lieu of foreclosure for $225,132.75 ("$1,351.20 tax due").
Says: the rules give $3,000.00 + $2,250.00 = $5,250.00 for the lot, and $1,351.20 for the home.
Why: the only worked examples the state publishes for this county. -/
theorem deed_examples :
    deedState.rule.run [50000000] = 300000 ∧ deedSurtax.rule.run [50000000] = 225000 ∧ deedTotal.run [50000000, 0] = 525000 ∧ deedTotal.run [22513275, 1] = 135120 := by decide +kernel

/-- **A business deed costs exactly half as much again in Miami-Dade as elsewhere in Florida; a home costs one seventh less.**
Law: s. 201.02(1)(a) (70 cents) against the Miami-Dade rates.
Says: for every price, twice the Miami-Dade tax on other property is three times the tax in any other county, and seven times the tax on a home is six times it.
Why: relates two rules with different sources, and gives the figure to use when comparing locations. -/
theorem deed_compared (x : Int) :
    2 * deedTotal.run [x, 0] = 3 * Florida.deedOther.rule.run [x] ∧ 7 * deedTotal.run [x, 1] = 6 * Florida.deedOther.rule.run [x] := by
  have a : deedTotal.run [x, 0] = (x + (10000 - 1)) / 10000 * 60 + (x + (10000 - 1)) / 10000 * 45 := rfl
  have b : deedTotal.run [x, 1] = (x + (10000 - 1)) / 10000 * 60 := rfl
  have c : Florida.deedOther.rule.run [x] = (x + (10000 - 1)) / 10000 * 70 := rfl
  omega

/-- **Local fuel taxes: exactly 10 cents a gallon on gasoline and 7 cents on diesel.**
Law: Dept. of Revenue, 2026 Fuel Tax Rates, Exhibit B ($0.01, $0.06, $0.03); ss. 336.021(6) and 336.025(9) for diesel (1 cent and 6 cents).
Says: for g whole gallons the tax is exactly 10g cents and 7g cents, with no rounding.
Why: the county budget prints 5 cents for the third gasoline part, which would give 12. The state chart, which suppliers file by, has 3.
Limits: state fuel taxes are separate. -/
theorem localFuel_exact (g : Int) : localFuel.rule.run [100 * g, 0] = 10 * g ∧ localFuel.rule.run [100 * g, 1] = 7 * g := by
  have a : localFuel.rule.run [100 * g, 0] = (100 * g * 100000 + 1000000 / 2) / 1000000 := rfl
  have b : localFuel.rule.run [100 * g, 1] = (100 * g * 70000 + 1000000 / 2) / 1000000 := rfl
  omega

/-- **No utility tax rate in the state database is above the legal maximum.**
Law: s. 166.231(1)(a): the tax "shall not exceed 10 percent of the payments received by the seller"; (2): fuel oil "not to exceed 4 cents per gallon".
Says: every rate used for electricity, water, natural, liquefied and manufactured gas and percentage-rated fuel oil is between 0 and 10%, and every per-gallon rate is at most 4 cents.
Why: the database is self-reported and old; this compares it with the statute, line by line.
Limits: places whose entry is blank or unusable are not in the tables. A blank is not proof that no tax is due. -/
theorem utility_rates_legal :
    (∀ f ∈ [electricTax, waterTax, naturalGasTax, lpGasTax, madeGasTax], ∀ i ∈ f.items, 0 ≤ i.value ∧ i.value ≤ utilityLimit.value) ∧
    (∀ i ∈ fuelOilRows.1 :: fuelOilRows.2, 0 ≤ i.value ∧ i.value ≤ utilityLimit.value) ∧ (∀ i ∈ fuelOilGallons.items, 0 ≤ i.value ∧ i.value ≤ fuelOilCap.value) := by decide +kernel

/-- **The full four-cent ceiling applies wherever the table charges for fuel oil.**
Law: s. 166.231(1)(a) and (2) scale the ceiling by the ratio of the local electricity rate to 10 percent.
Says: every nonzero fuel oil entry in either table has an electricity entry for that place at the statutory maximum.
Why: a future cut in electricity tax must trigger review of the ceiling. Surfside’s 5% is its fuel oil rate.
Covers: MiamiDadeUtilityTaxFuelOil MiamiDadeUtilityTaxFuelOilPerGallon -/
theorem fuelOil_electricity :
    ((fuelOilRows.1 :: fuelOilRows.2) ++ fuelOilGallons.items).all (fun oil =>
      oil.value == 0 || electricTax.items.any (fun power => power.label == oil.label && power.value == 10000)) = true := by decide +kernel

theorem fuelOil_eval (c g s : Int) : fuelOilTax.run [c, g, s, 0] =
    min (halfUp.run [c * pickV s 0 fuelOilRows.1 fuelOilRows.2, 100000]) (halfUp.run [g * 40000, 1000000]) := by
  have h := eval_pick [c, g, s, 0] (v 2) fuelOilRows.2 0 fuelOilRows.1
  show min (halfUp.run [c * TaxKernel.eval [c, g, s, 0] (pickE (v 2) 0 fuelOilRows.1 fuelOilRows.2), 100000]) _ = _
  rw [h]; rfl

/-- **In the unincorporated area the fuel oil ceiling binds at 40 cents a gallon.**
Law: s. 166.231(2): "fuel oil shall be taxed at a rate not to exceed 4 cents per gallon".
Says: for non-engine use the tax is the smaller of the reported percentage of the price and 4 cents a gallon, each to the nearest cent. In the unincorporated area (10%), once the price is at least 40 cents a gallon, it equals the 4-cent amount, the
same as in the cities that reported "$.04/gal".
Why: taking the database's "10%" at face value would overcharge fuel oil about tenfold at current prices. -/
theorem fuelOil_correct (c g : Int) (n : Nat) (h : n < (fuelOilRows.1 :: fuelOilRows.2).length) :
    (∃ a b, Nearest a (c * ((fuelOilRows.1 :: fuelOilRows.2)[n]).value) 100000 ∧ Nearest b (g * 40000) 1000000 ∧ fuelOilTax.run [c, g, n, 0] = min a b) ∧
    (40 * g ≤ 100 * c → fuelOilTax.run [c, g, 0, 0] = fuelOilGallons.rule.run [g, 0]) := by
  have hg := pickV_get fuelOilRows.2 0 fuelOilRows.1 n h
  rw [Int.zero_add] at hg
  refine ⟨⟨_, _, halfUp_nearest _ _ (by decide), halfUp_nearest _ _ (by decide), by rw [fuelOil_eval, hg]⟩, fun hc => ?_⟩
  have a : fuelOilTax.run [c, g, 0, 0] = min ((c * 10000 + 100000 / 2) / 100000) ((g * 40000 + 1000000 / 2) / 1000000) := rfl
  have b : fuelOilGallons.rule.run [g, 0] = (g * 40000 + 1000000 / 2) / 1000000 := rfl
  rw [a, b]; omega

/-- **Engine fuel is exempt before applying the gallon cap.**
Law: s. 166.231(4)(a), aircraft engine fuel, propellant and internal combustion engine use.
Says: every engine purchase owes zero. Otherwise the table percentage and four-cent cap apply.
Why: 100 gallons of kerosene costing $300 for a Miami engine formerly incurred $4. -/
theorem fuelOil_amount (c g s engine : Int) :
    fuelOilTax.run [c, g, s, engine] =
      if engine = 1 then 0 else
        min ((c * pickV s 0 fuelOilRows.1 fuelOilRows.2 + 50000) / 100000) ((g * 40000 + 500000) / 1000000) := by
  have h := eval_pick [c, g, s, engine] (v 2) fuelOilRows.2 0 fuelOilRows.1
  show (if engine = 1 then 0 else min (halfUp.run [c * TaxKernel.eval [c, g, s, engine] (pickE (v 2) 0 fuelOilRows.1 fuelOilRows.2), 100000]) _) = _
  rw [h]; rfl

/-- **Fuel oil across all 26 percentage locations.**
Law: Florida municipal public service tax table, November 24, 2026, and s. 166.231(2), (4)(a).
Says: engine fuel is free, five places charge zero, Surfside charges 5% and all others charge 10%, subject to the gallon ceiling.
Why: fixes the result without using the implementation’s rate table in the statement. -/
theorem fuelOil_by_place (c g engine : Int) (n : Fin 26) :
    fuelOilTax.run [c, g, n.val, engine] =
      if engine = 1 then 0 else
        let rate : Int := if n.val ∈ [3, 6, 7, 8, 11] then 0 else if n.val = 23 then 5000 else 10000
        min ((c * rate + 50000) / 100000) ((g * 40000 + 500000) / 1000000) := by
  have table : ∀ i : Fin 26, pickV i.val 0 fuelOilRows.1 fuelOilRows.2 =
      (if i.val ∈ [3, 6, 7, 8, 11] then 0 else if i.val = 23 then 5000 else 10000) := by decide +kernel
  rw [fuelOil_amount, table n]

theorem fuelOil_engine_example : fuelOilTax.run [30000, 10000, 14, 1] = 0 := by decide +kernel

/-- **Every row of the communications tax table adds up, and the rates run from 1.2% to 6.72%.**
Law: Dept. of Revenue, TIP 25A19-02, Local Communications Services Tax Rate Table January 2026.
Says: for each of the 35 places, the rate the rule uses (municipal rate + 0.500% surtax conversion) equals the total printed in the same row; the lowest is Indian Creek, 1.200%, the highest Medley, 6.720%.
Why: the conversion rate already contains the county sales surtax. Adding the 1% surtax again is a common mistake, and the printed totals rule it out. -/
theorem communications_rows :
    communications.items.length = 35 ∧ (communications.items.map (·.value)) = cstRows.map (·.2.2.value) ∧ (∀ i ∈ communications.items, 1200 ≤ i.value ∧ i.value ≤ 6720) ∧
    (communications.items.filter (·.value = 1200)).map (·.label) = ["Indian Creek"] ∧ (communications.items.filter (·.value = 6720)).map (·.label) = ["Medley"] := by decide +kernel

/-- **Stormwater: $7.50 per unit and month, exact for whole units.**
Law: Implementing Order 4-87: "$7.50 per month effective October 1, 2025, per Equivalent Residential Unit (ERU)".
Says: for u whole units and m months the fee is exactly 750 x u x m cents; for fractional units it is rounded once to the nearest cent.
Why: rounding a fractional unit each month instead of once can move a year's bill by up to six cents.
Limits: how the county rounds the number of units is in a code section that could not be read. -/
theorem stormwater_correct (u m : Int) : stormwater.run [100 * u, m] = 750 * (u * m) ∧ Nearest (stormwater.run [u, m]) (u * m * 750) 100 := by
  refine ⟨?_, halfUp_nearest (u * m * 750) 100 (by decide)⟩
  have a : stormwater.run [100 * u, m] = (100 * u * m * 750 + 100 / 2) / 100 := rfl
  rw [a, Int.mul_assoc 100 u m]; omega

/-- **Connection charges are exact, and water plus sewer is the sum of the two.**
Law: Implementing Order 4-110 ("Per average daily gallon $1.39"; "$5.60"; "$2.80" with a graywater system).
Says: g gallons a day cost exactly $1.39g for water, $5.60g for sewer, $6.99g for both, and half the sewer charge with a graywater system.
Why: no rounding ever happens, so any difference from an invoice is a difference in gallons, not in arithmetic. -/
theorem connection_exact (g : Int) :
    connection.rule.run [g, 1] = 139 * g ∧ connection.rule.run [g, 2] = 560 * g ∧ connection.rule.run [g, 0] = connection.rule.run [g, 1] + connection.rule.run [g, 2] ∧
    2 * connection.rule.run [g, 3] = connection.rule.run [g, 2] ∧ connection.rule.run [g, 4] = connection.rule.run [g, 1] + connection.rule.run [g, 3] := by
  have a : connection.rule.run [g, 0] = (g * 6990000 + 10000 / 2) / 10000 := rfl
  have b : connection.rule.run [g, 1] = (g * 1390000 + 10000 / 2) / 10000 := rfl
  have c : connection.rule.run [g, 2] = (g * 5600000 + 10000 / 2) / 10000 := rfl
  have d : connection.rule.run [g, 3] = (g * 2800000 + 10000 / 2) / 10000 := rfl
  have e : connection.rule.run [g, 4] = (g * 4190000 + 10000 / 2) / 10000 := rfl
  omega

/-- **Each city's resort tax, credit and fraud penalty uses the rate of its own code.**
Law: City of Miami Beach, File/Pay Resort Tax; Bal Harbour Village Code s. 18-29 and resort tax packet; Surfside Town Code ss. 70-109 and 70-117; Rule 12B-4.012 and s. 125.0167(1) for deeds; all quoted at the constants.
Says: worked amounts on $1,000.00, written from the words of the codes and not from the constants: $40.00 on rooms and $20.00 on food and drink in each of the three cities; $20.00 kept by a Bal Harbour operator who pays on time; $250.00 for fraud
in Surfside and in Bal Harbour. A deed for $1,000.00 owes $6.00 state tax and $4.50 surtax.
Why: these rules share proofs that hold for any rate. They would accept 4% on a restaurant meal, twice the tax. The need was found by planting such faults (bench/mutation). -/
theorem city_rates :
    ([beachRooms, balRooms, surfRooms].map fun f => f.rule.run [100000]) = [4000, 4000, 4000] ∧ ([beachFood, balFood, surfFood].map fun f => f.rule.run [100000]) = [2000, 2000, 2000] ∧
    balCredit.rule.run [100000] = 2000 ∧ surfFraudRule.rule.run [100000] = 25000 ∧ balFraudRule.rule.run [100000] = 25000 ∧
    deedState.rule.run [100000] = 600 ∧ deedSurtax.rule.run [100000] = 450 := by decide +kernel

/-- **Each utility tax reads its own table, for the county and for a city.**
Law: s. 166.231(1)(a); the rows of the Department of Revenue's Municipal Public Service Tax Database, quoted at the constants.
Says: how many places each table has and which of them report a rate other than 10%, read from the state's file by hand. Golden Beach reports 8% for everything except fuel oil, Indian Creek 0% except water (no entry). Water is also at 0% in Bal
Harbour, Bay Harbor Islands, Florida City, Miami Beach and North Miami; propane in El Portal; manufactured gas in El Portal, North Miami Beach and Virginia Gardens. On $1,000.00 in Golden Beach the tax is $80.00, in the unincorporated area $100.00.
Why: five rules share one proof that holds for any table. It would accept water taxed from the table of electricity.
Limits: the tables of electricity and natural gas report the same rates for the same places, so exchanging those two changes no amount. -/
theorem utility_tables :
    ([electricTax, waterTax, naturalGasTax, lpGasTax, madeGasTax].map fun f => (f.items.length, (f.items.filter fun i => i.value ≠ 10000).map fun i => (i.label, i.value))) =
      [(34, [("Golden Beach", 8000), ("Indian Creek", 0)]),
       (29, [("Bal Harbour", 0), ("Bay Harbor Islands", 0), ("Florida City", 0), ("Golden Beach", 8000), ("Miami Beach", 0), ("North Miami", 0)]),
       (34, [("Golden Beach", 8000), ("Indian Creek", 0)]),
       (33, [("El Portal", 0), ("Golden Beach", 8000), ("Indian Creek", 0)]),
       (32, [("El Portal", 0), ("Golden Beach", 8000), ("Indian Creek", 0), ("North Miami Beach", 0), ("Virginia Gardens", 0)])] ∧
    ([electricTax, waterTax, naturalGasTax, lpGasTax, madeGasTax].map fun f => [f.rule.run [100000, 0], f.rule.run [100000, 9]]) =
      [[10000, 8000], [10000, 8000], [10000, 8000], [10000, 8000], [10000, 8000]] := by decide +kernel

/-- **Official example: the Miami-Dade deed of Form DR-228, $3,214.80 of state tax and $2,411.10 of surtax.**
Law: worksheet of Form DR-228 (florida/pubs/dr228.txt): "Miami-Dade County is delivered for consideration of $535,750", "5,358 (taxable $100 units) x $.60 = $3,214.80"; for land that is not a single-family dwelling "5,358 (taxable $100 units) x $.45 = $2,411.10".
Says: the state rule gives $3,214.80, the surtax rule $2,411.10, and the rule for the whole deed their sum, or the first alone for a home.
Why: the price is not a whole number of hundreds, unlike the $500,000 lot of the department's web page, so the rounding up to 5,358 units is tested for both parts.
Limits: the form taxes the sale of an interest in a conduit entity (s. 201.02(1)(b), Fla. Stat.) at 70 cents and not 60 cents in this county too. These rules are for deeds and do not cover such a sale. -/
theorem deed_form_official :
    deedState.rule.run [53575000] = 321480 ∧ deedSurtax.rule.run [53575000] = 241110 ∧
    deedTotal.run [53575000, 0] = 321480 + 241110 ∧ deedTotal.run [53575000, 1] = 321480 := by decide +kernel

def localRules : List Rule :=
  [touristTax, sportsTax, conventionTax, beachRooms.rule, beachFood.rule, balRooms.rule, balFood.rule, surfRooms.rule, surfFood.rule, roomTaxesLocal, salesTaxHere, roomTaxesAll,
   homelessTax, homelessStart, hotelFoodTax, dealerCredit, surfCredit, balCredit.rule, surfPenalty, balPenalty, surfInterestRule, balInterestRule, surfFraudRule.rule, balFraudRule.rule,
   deedState.rule, deedSurtax.rule, deedTotal, localFuel.rule, electricTax.rule, waterTax.rule, naturalGasTax.rule, lpGasTax.rule, madeGasTax.rule, fuelOilTax, fuelOilGallons.rule,
   communicationsBill, stormwater, connection.rule]
def localParams : List Param :=
  [resortMinimum, salesSurtax, touristRate, sportsRate, conventionRate, homelessRate, homelessLimit, startDays, yearDays, hotelFoodRate, beachRoomRate, beachFoodRate, balRoomRate, balFoodRate, surfRoomRate, surfFoodRate,
   surfCreditRate, surfCreditCap, surfLateFirst, surfLateSecond, surfFraud, surfInterest, balCommission, balLateFirst, balLateSecond, balFraud, balInterest, dealerFirst, dealerLimit, dealerRest,
   deedStateRate, deedSurtaxRate, gasNinth, gasOption, gasAdditional, dieselNinth, dieselOption, fuelOilCap, utilityLimit, stormRate, waterCharge, sewerCharge, sewerGrayCharge, cstConversion] ++
  cstRows.map (·.2.1) ++ cstRows.map (·.2.2) ++ electricTax.params ++ waterTax.params ++ naturalGasTax.params ++ lpGasTax.params ++ madeGasTax.params ++
  (fuelOilRows.1 :: fuelOilRows.2).flatMap Item.params ++ fuelOilGallons.params
example : localRules.all (·.safe) = true := by decide +kernel
end TaxKernel.MiamiDade
