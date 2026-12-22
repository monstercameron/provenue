// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// Miami-Dade County taxes.

// MiamiParkingSurcharge computes an estimate at the ordinance percentage before any city collection
// brackets, for one vehicle at a public parking facility. Enter the rate the city ordinance sets;
// state law allows at most 15%, and the rule never goes above that.
//
// Law: s. 166.271, Fla. Stat. (2026)
//
// Arguments:
//   - charge: Amount charged for one vehicle (cents)
//   - cityRate: Rate in the city ordinance per 100,000 (15% is 15000) (per 100,000: 1% is 1000)
func MiamiParkingSurcharge(charge, cityRate int64) (int64, error) {
	if charge < 0 || charge > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiParkingSurcharge", "charge", charge, 0, 1_000_000_000_000}
	}
	if cityRate < 0 || cityRate > 100_000 {
		return 0, &RangeError{"MiamiParkingSurcharge", "cityRate", cityRate, 0, 100_000}
	}
	return miamiParkingSurcharge(charge, cityRate), nil
}

func miamiParkingSurcharge(charge, cityRate int64) int64 {
	return halfUp(charge*min(cityRate, flParkingSurchargeCeiling), rateScale)
}

// PropertyLevy computes one authority's property tax: taxable value times its millage, rounded to the
// nearest cent. The millage is given in ten-thousandths of a mill, so 4.5740 mills is 45740.
//
// Law: s. 192.001(6), (10), Fla. Stat. (2026)
//
// Arguments:
//   - value: Taxable value for this authority (cents)
//   - millage: Millage in ten-thousandths of a mill (ten-thousandths of a mill)
func PropertyLevy(value, millage int64) (int64, error) {
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyLevy", "value", value, 0, 1_000_000_000_000}
	}
	if millage < 0 || millage > 300_000 {
		return 0, &RangeError{"PropertyLevy", "millage", millage, 0, 300_000}
	}
	return propertyLevy(value, millage), nil
}

func propertyLevy(value, millage int64) int64 {
	return halfUp(value*millage, rateScale*100)
}

// CityMillage2026 computes the operating millage of the municipality, or of the unincorporated area,
// adopted for 2026, in ten-thousandths of a mill; zero where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func CityMillage2026(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"CityMillage2026", "area", area, 0, 37}
	}
	return cityMillage2026(area), nil
}

func cityMillage2026(area int64) int64 {
	if area == 0 {
		return mdcMill26City0100
	}
	if area == 1 {
		return mdcMill26City0101
	}
	if area == 2 {
		return mdcMill26City0200
	}
	if area == 3 {
		return mdcMill26City0201
	}
	if area == 4 {
		return mdcMill26City0300
	}
	if area == 5 {
		return mdcMill26City0400
	}
	if area == 6 {
		return mdcMill26City0500
	}
	if area == 7 {
		return mdcMill26City0600
	}
	if area == 8 {
		return mdcMill26City0700
	}
	if area == 10 {
		return mdcMill26City0800
	}
	if area == 11 {
		return mdcMill26City0900
	}
	if area == 12 {
		return mdcMill26City1000
	}
	if area == 13 {
		return mdcMill26City1100
	}
	if area == 14 {
		return mdcMill26City1200
	}
	if area == 15 {
		return mdcMill26City1300
	}
	if area == 16 {
		return mdcMill26City1400
	}
	if area == 17 {
		return mdcMill26City1500
	}
	if area == 18 {
		return mdcMill26City1600
	}
	if area == 19 {
		return mdcMill26City1700
	}
	if area == 20 {
		return mdcMill26City1800
	}
	if area == 21 {
		return mdcMill26City1900
	}
	if area == 22 {
		return mdcMill26City2000
	}
	if area == 23 {
		return mdcMill26City2100
	}
	if area == 24 {
		return mdcMill26City2200
	}
	if area == 25 {
		return mdcMill26City2300
	}
	if area == 26 {
		return mdcMill26City2400
	}
	if area == 27 {
		return mdcMill26City2500
	}
	if area == 28 {
		return mdcMill26City2600
	}
	if area == 29 {
		return mdcMill26City2700
	}
	if area == 30 {
		return mdcMill26City2800
	}
	if area == 31 {
		return mdcMill26City3000
	}
	if area == 32 {
		return mdcMill26City3100
	}
	if area == 33 {
		return mdcMill26City3200
	}
	if area == 34 {
		return mdcMill26City3300
	}
	if area == 35 {
		return mdcMill26City3400
	}
	if area == 36 {
		return mdcMill26City3500
	}
	if area == 37 {
		return mdcMill26City3600
	}
	return 0
}

// CityDebtMillage2026 computes the millage for the municipality's voted debt, adopted for 2026, in
// ten-thousandths of a mill; zero where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func CityDebtMillage2026(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"CityDebtMillage2026", "area", area, 0, 37}
	}
	return cityDebtMillage2026(area), nil
}

func cityDebtMillage2026(area int64) int64 {
	if area == 0 {
		return mdcMill26CityDebt0100
	}
	if area == 1 {
		return mdcMill26CityDebt0101
	}
	if area == 2 {
		return mdcMill26CityDebt0200
	}
	if area == 3 {
		return mdcMill26CityDebt0201
	}
	if area == 8 {
		return mdcMill26CityDebt0700
	}
	if area == 9 {
		return mdcMill26CityDebt0701
	}
	if area == 12 {
		return mdcMill26CityDebt1000
	}
	if area == 13 {
		return mdcMill26CityDebt1100
	}
	if area == 21 {
		return mdcMill26CityDebt1900
	}
	if area == 25 {
		return mdcMill26CityDebt2300
	}
	if area == 35 {
		return mdcMill26CityDebt3400
	}
	if area == 36 {
		return mdcMill26CityDebt3500
	}
	return 0
}

// DistrictMillage2026 computes the extra millage of a special district inside a city (Miami Downtown
// Development Authority, Miami Beach code 0201), adopted for 2026, in ten-thousandths of a mill; zero
// where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func DistrictMillage2026(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"DistrictMillage2026", "area", area, 0, 37}
	}
	return districtMillage2026(area), nil
}

func districtMillage2026(area int64) int64 {
	if area == 1 {
		return mdcMill26District0101
	}
	if area == 3 {
		return mdcMill26District0201
	}
	return 0
}

// FireRescueMillage2026 computes the county fire and rescue district's millage, adopted for 2026, in
// ten-thousandths of a mill; zero where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func FireRescueMillage2026(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"FireRescueMillage2026", "area", area, 0, 37}
	}
	return fireRescueMillage2026(area), nil
}

func fireRescueMillage2026(area int64) int64 {
	if area == 0 {
		return 0
	}
	if area == 1 {
		return 0
	}
	if area == 2 {
		return 0
	}
	if area == 3 {
		return 0
	}
	if area == 4 {
		return 0
	}
	if area == 5 {
		return 0
	}
	if area == 26 {
		return 0
	}
	return mdcMill26Fire
}

// LibraryMillage2026 computes the county library district's millage, adopted for 2026, in
// ten-thousandths of a mill; zero where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func LibraryMillage2026(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"LibraryMillage2026", "area", area, 0, 37}
	}
	return libraryMillage2026(area), nil
}

func libraryMillage2026(area int64) int64 {
	if area == 5 {
		return 0
	}
	if area == 7 {
		return 0
	}
	if area == 8 {
		return 0
	}
	if area == 9 {
		return 0
	}
	if area == 12 {
		return 0
	}
	if area == 13 {
		return 0
	}
	if area == 14 {
		return 0
	}
	if area == 16 {
		return 0
	}
	return mdcMill26Library
}

// PropertyTaxCity2026 computes the municipality's property taxes: operating (in the unincorporated
// area, the county's municipal-services levy), debt and special district, each rounded to the cent.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - value: Taxable value for county, city and regional levies (cents)
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func PropertyTaxCity2026(value, area int64) (int64, error) {
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxCity2026", "value", value, 0, 1_000_000_000_000}
	}
	if area < 0 || area > 37 {
		return 0, &RangeError{"PropertyTaxCity2026", "area", area, 0, 37}
	}
	return propertyTaxCity2026(value, area), nil
}

func propertyTaxCity2026(value, area int64) int64 {
	return propertyLevy(value, cityMillage2026(area)) + propertyLevy(value, cityDebtMillage2026(area)) + propertyLevy(value, districtMillage2026(area))
}

// PropertyTaxSchools2026 computes the School Board's three levies (operating, voted operating, debt),
// each rounded to the cent, on the taxable value for schools.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - schoolValue: Taxable value for school levies (the assessment cap and some exemptions do not apply to schools) (cents)
func PropertyTaxSchools2026(schoolValue int64) (int64, error) {
	if schoolValue < 0 || schoolValue > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxSchools2026", "schoolValue", schoolValue, 0, 1_000_000_000_000}
	}
	return propertyTaxSchools2026(schoolValue), nil
}

func propertyTaxSchools2026(schoolValue int64) int64 {
	return propertyLevy(schoolValue, mdcMill26SchoolOperating) + propertyLevy(schoolValue, mdcMill26SchoolVoted) + propertyLevy(schoolValue, mdcMill26SchoolDebt)
}

// PropertyTaxRegional2026 computes the levies of the South Florida Water Management District
// (district, Okeechobee Basin, Everglades projects) and the Florida Inland Navigation District, each
// rounded to the cent.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - value: Taxable value for county, city and regional levies (cents)
func PropertyTaxRegional2026(value int64) (int64, error) {
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxRegional2026", "value", value, 0, 1_000_000_000_000}
	}
	return propertyTaxRegional2026(value), nil
}

func propertyTaxRegional2026(value int64) int64 {
	return propertyLevy(value, mdcMill26WaterDistrict) + propertyLevy(value, mdcMill26Everglades) + propertyLevy(value, mdcMill26OkeechobeeBasin) + propertyLevy(value, mdcMill26InlandNavigation)
}

// PropertyTaxCounty2026 computes the county-wide levies: operating, debt, fire and rescue, library and
// The Children's Trust, each rounded to the cent. Some cities run their own fire department or library
// and do not pay the county's.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - value: Taxable value for county, city and regional levies (cents)
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func PropertyTaxCounty2026(value, area int64) (int64, error) {
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxCounty2026", "value", value, 0, 1_000_000_000_000}
	}
	if area < 0 || area > 37 {
		return 0, &RangeError{"PropertyTaxCounty2026", "area", area, 0, 37}
	}
	return propertyTaxCounty2026(value, area), nil
}

func propertyTaxCounty2026(value, area int64) int64 {
	return propertyLevy(value, mdcMill26County) + propertyLevy(value, mdcMill26CountyDebt) + propertyLevy(value, fireRescueMillage2026(area)) + propertyLevy(value, libraryMillage2026(area)) + propertyLevy(value, mdcMill26ChildrensTrust)
}

// PropertyTaxBill2026 computes the property taxes on one bill: every authority's levy rounded to the
// cent and added. Non-ad valorem charges, the early-payment discount and penalties are not included.
//
// Law: Miami-Dade Property Appraiser, 2026 Adopted Millage Rates
//
// Arguments:
//   - schoolValue: Taxable value for school levies (the assessment cap and some exemptions do not apply to schools) (cents)
//   - value: Taxable value for county, city and regional levies (cents)
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func PropertyTaxBill2026(schoolValue, value, area int64) (int64, error) {
	if schoolValue < 0 || schoolValue > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxBill2026", "schoolValue", schoolValue, 0, 1_000_000_000_000}
	}
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxBill2026", "value", value, 0, 1_000_000_000_000}
	}
	if area < 0 || area > 37 {
		return 0, &RangeError{"PropertyTaxBill2026", "area", area, 0, 37}
	}
	return propertyTaxBill2026(schoolValue, value, area), nil
}

func propertyTaxBill2026(schoolValue, value, area int64) int64 {
	return propertyTaxSchools2026(schoolValue) + propertyTaxCity2026(value, area) + propertyTaxRegional2026(value) + propertyTaxCounty2026(value, area)
}

// CityMillage2025 computes the operating millage of the municipality, or of the unincorporated area,
// adopted for 2025, in ten-thousandths of a mill; zero where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func CityMillage2025(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"CityMillage2025", "area", area, 0, 37}
	}
	return cityMillage2025(area), nil
}

func cityMillage2025(area int64) int64 {
	if area == 0 {
		return mdcMill25City0100
	}
	if area == 1 {
		return mdcMill25City0101
	}
	if area == 2 {
		return mdcMill25City0200
	}
	if area == 3 {
		return mdcMill25City0201
	}
	if area == 4 {
		return mdcMill25City0300
	}
	if area == 5 {
		return mdcMill25City0400
	}
	if area == 6 {
		return mdcMill25City0500
	}
	if area == 7 {
		return mdcMill25City0600
	}
	if area == 8 {
		return mdcMill25City0700
	}
	if area == 10 {
		return mdcMill25City0800
	}
	if area == 11 {
		return mdcMill25City0900
	}
	if area == 12 {
		return mdcMill25City1000
	}
	if area == 13 {
		return mdcMill25City1100
	}
	if area == 14 {
		return mdcMill25City1200
	}
	if area == 15 {
		return mdcMill25City1300
	}
	if area == 16 {
		return mdcMill25City1400
	}
	if area == 17 {
		return mdcMill25City1500
	}
	if area == 18 {
		return mdcMill25City1600
	}
	if area == 19 {
		return mdcMill25City1700
	}
	if area == 20 {
		return mdcMill25City1800
	}
	if area == 21 {
		return mdcMill25City1900
	}
	if area == 22 {
		return mdcMill25City2000
	}
	if area == 23 {
		return mdcMill25City2100
	}
	if area == 24 {
		return mdcMill25City2200
	}
	if area == 25 {
		return mdcMill25City2300
	}
	if area == 26 {
		return mdcMill25City2400
	}
	if area == 27 {
		return mdcMill25City2500
	}
	if area == 28 {
		return mdcMill25City2600
	}
	if area == 29 {
		return mdcMill25City2700
	}
	if area == 30 {
		return mdcMill25City2800
	}
	if area == 31 {
		return mdcMill25City3000
	}
	if area == 32 {
		return mdcMill25City3100
	}
	if area == 33 {
		return mdcMill25City3200
	}
	if area == 34 {
		return mdcMill25City3300
	}
	if area == 35 {
		return mdcMill25City3400
	}
	if area == 36 {
		return mdcMill25City3500
	}
	if area == 37 {
		return mdcMill25City3600
	}
	return 0
}

// CityDebtMillage2025 computes the millage for the municipality's voted debt, adopted for 2025, in
// ten-thousandths of a mill; zero where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func CityDebtMillage2025(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"CityDebtMillage2025", "area", area, 0, 37}
	}
	return cityDebtMillage2025(area), nil
}

func cityDebtMillage2025(area int64) int64 {
	if area == 0 {
		return mdcMill25CityDebt0100
	}
	if area == 1 {
		return mdcMill25CityDebt0101
	}
	if area == 2 {
		return mdcMill25CityDebt0200
	}
	if area == 3 {
		return mdcMill25CityDebt0201
	}
	if area == 8 {
		return mdcMill25CityDebt0700
	}
	if area == 9 {
		return mdcMill25CityDebt0701
	}
	if area == 12 {
		return mdcMill25CityDebt1000
	}
	if area == 13 {
		return mdcMill25CityDebt1100
	}
	if area == 21 {
		return mdcMill25CityDebt1900
	}
	if area == 25 {
		return mdcMill25CityDebt2300
	}
	if area == 35 {
		return mdcMill25CityDebt3400
	}
	if area == 36 {
		return mdcMill25CityDebt3500
	}
	return 0
}

// DistrictMillage2025 computes the extra millage of a special district inside a city (Miami Downtown
// Development Authority, Miami Beach code 0201), adopted for 2025, in ten-thousandths of a mill; zero
// where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func DistrictMillage2025(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"DistrictMillage2025", "area", area, 0, 37}
	}
	return districtMillage2025(area), nil
}

func districtMillage2025(area int64) int64 {
	if area == 1 {
		return mdcMill25District0101
	}
	if area == 3 {
		return mdcMill25District0201
	}
	return 0
}

// FireRescueMillage2025 computes the county fire and rescue district's millage, adopted for 2025, in
// ten-thousandths of a mill; zero where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func FireRescueMillage2025(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"FireRescueMillage2025", "area", area, 0, 37}
	}
	return fireRescueMillage2025(area), nil
}

func fireRescueMillage2025(area int64) int64 {
	if area == 0 {
		return 0
	}
	if area == 1 {
		return 0
	}
	if area == 2 {
		return 0
	}
	if area == 3 {
		return 0
	}
	if area == 4 {
		return 0
	}
	if area == 5 {
		return 0
	}
	if area == 26 {
		return 0
	}
	return mdcMill25Fire
}

// LibraryMillage2025 computes the county library district's millage, adopted for 2025, in
// ten-thousandths of a mill; zero where the chart is blank.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func LibraryMillage2025(area int64) (int64, error) {
	if area < 0 || area > 37 {
		return 0, &RangeError{"LibraryMillage2025", "area", area, 0, 37}
	}
	return libraryMillage2025(area), nil
}

func libraryMillage2025(area int64) int64 {
	if area == 5 {
		return 0
	}
	if area == 7 {
		return 0
	}
	if area == 8 {
		return 0
	}
	if area == 9 {
		return 0
	}
	if area == 12 {
		return 0
	}
	if area == 13 {
		return 0
	}
	if area == 14 {
		return 0
	}
	if area == 16 {
		return 0
	}
	return mdcMill25Library
}

// PropertyTaxCity2025 computes the municipality's property taxes: operating (in the unincorporated
// area, the county's municipal-services levy), debt and special district, each rounded to the cent.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - value: Taxable value for county, city and regional levies (cents)
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func PropertyTaxCity2025(value, area int64) (int64, error) {
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxCity2025", "value", value, 0, 1_000_000_000_000}
	}
	if area < 0 || area > 37 {
		return 0, &RangeError{"PropertyTaxCity2025", "area", area, 0, 37}
	}
	return propertyTaxCity2025(value, area), nil
}

func propertyTaxCity2025(value, area int64) int64 {
	return propertyLevy(value, cityMillage2025(area)) + propertyLevy(value, cityDebtMillage2025(area)) + propertyLevy(value, districtMillage2025(area))
}

// PropertyTaxSchools2025 computes the School Board's three levies (operating, voted operating, debt),
// each rounded to the cent, on the taxable value for schools.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - schoolValue: Taxable value for school levies (the assessment cap and some exemptions do not apply to schools) (cents)
func PropertyTaxSchools2025(schoolValue int64) (int64, error) {
	if schoolValue < 0 || schoolValue > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxSchools2025", "schoolValue", schoolValue, 0, 1_000_000_000_000}
	}
	return propertyTaxSchools2025(schoolValue), nil
}

func propertyTaxSchools2025(schoolValue int64) int64 {
	return propertyLevy(schoolValue, mdcMill25SchoolOperating) + propertyLevy(schoolValue, mdcMill25SchoolVoted) + propertyLevy(schoolValue, mdcMill25SchoolDebt)
}

// PropertyTaxRegional2025 computes the levies of the South Florida Water Management District
// (district, Okeechobee Basin, Everglades projects) and the Florida Inland Navigation District, each
// rounded to the cent.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - value: Taxable value for county, city and regional levies (cents)
func PropertyTaxRegional2025(value int64) (int64, error) {
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxRegional2025", "value", value, 0, 1_000_000_000_000}
	}
	return propertyTaxRegional2025(value), nil
}

func propertyTaxRegional2025(value int64) int64 {
	return propertyLevy(value, mdcMill25WaterDistrict) + propertyLevy(value, mdcMill25Everglades) + propertyLevy(value, mdcMill25OkeechobeeBasin) + propertyLevy(value, mdcMill25InlandNavigation)
}

// PropertyTaxCounty2025 computes the county-wide levies: operating, debt, fire and rescue, library and
// The Children's Trust, each rounded to the cent. Some cities run their own fire department or library
// and do not pay the county's.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - value: Taxable value for county, city and regional levies (cents)
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func PropertyTaxCounty2025(value, area int64) (int64, error) {
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxCounty2025", "value", value, 0, 1_000_000_000_000}
	}
	if area < 0 || area > 37 {
		return 0, &RangeError{"PropertyTaxCounty2025", "area", area, 0, 37}
	}
	return propertyTaxCounty2025(value, area), nil
}

func propertyTaxCounty2025(value, area int64) int64 {
	return propertyLevy(value, mdcMill25County) + propertyLevy(value, mdcMill25CountyDebt) + propertyLevy(value, fireRescueMillage2025(area)) + propertyLevy(value, libraryMillage2025(area)) + propertyLevy(value, mdcMill25ChildrensTrust)
}

// PropertyTaxBill2025 computes the property taxes on one bill: every authority's levy rounded to the
// cent and added. Non-ad valorem charges, the early-payment discount and penalties are not included.
//
// Law: Miami-Dade Property Appraiser, 2025 Adopted Millage Rates
//
// Arguments:
//   - schoolValue: Taxable value for school levies (the assessment cap and some exemptions do not apply to schools) (cents)
//   - value: Taxable value for county, city and regional levies (cents)
//   - area: Millage code printed on the tax bill (0 0100 Miami, 1 0101 Miami (DDA), 2 0200 Miami Beach, 3 0201 Miami Beach (special district), 4 0300 Coral Gables, 5 0400 Hialeah, 6 0500 Miami Springs, 7 0600 North Miami, 8 0700 North Miami Beach, 9 0701 North Miami Beach (city debt levy only), 10 0800 Opa-Locka, 11 0900 South Miami, 12 1000 Homestead, 13 1100 Miami Shores, 14 1200 Bal Harbour, 15 1300 Bay Harbor Island, 16 1400 Surfside, 17 1500 West Miami, 18 1600 Florida City, 19 1700 Biscayne Park, 20 1800 El Portal, 21 1900 Golden Beach, 22 2000 Pinecrest, 23 2100 Indian Creek, 24 2200 Medley, 25 2300 North Bay Village, 26 2400 Key Biscayne, 27 2500 Sweetwater, 28 2600 Virginia Gardens, 29 2700 Hialeah Gardens, 30 2800 Aventura, 31 3000 Uninc. County, 32 3100 Sunny Isles, 33 3200 Miami Lakes, 34 3300 Palmetto Bay, 35 3400 Miami Gardens, 36 3500 Doral, 37 3600 Cutler Bay)
func PropertyTaxBill2025(schoolValue, value, area int64) (int64, error) {
	if schoolValue < 0 || schoolValue > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxBill2025", "schoolValue", schoolValue, 0, 1_000_000_000_000}
	}
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"PropertyTaxBill2025", "value", value, 0, 1_000_000_000_000}
	}
	if area < 0 || area > 37 {
		return 0, &RangeError{"PropertyTaxBill2025", "area", area, 0, 37}
	}
	return propertyTaxBill2025(schoolValue, value, area), nil
}

func propertyTaxBill2025(schoolValue, value, area int64) int64 {
	return propertyTaxSchools2025(schoolValue) + propertyTaxCity2025(value, area) + propertyTaxRegional2025(value) + propertyTaxCounty2025(value, area)
}

// TouristDevelopmentTax computes the county's 2% tax on lodging rented for six months or less. Not due
// in Miami Beach, Bal Harbour or Surfside, which have their own resort tax.
//
// Law: s. 125.0104(3)(c), Fla. Stat. (2026); Miami-Dade County Code s. 29-51
//
// Arguments:
//   - rent: Guest ledger total for one stay of up to six months before taxes, with mandatory fees, occupancy deposits and fair value of noncash payment, without unused refundable security deposits. (cents)
//   - place: Where the property is (0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside)
//
// Applies only if:
//   - The guest is not a full-time college student or on active duty in the military (s. 212.03(7)(a), Fla. Stat. (2026))
//   - The building mainly serves guests who stay for a short time, and is not meant as a permanent home for its tenants (s. 212.03(7)(a), (c), Fla. Stat. (2026))
//   - The guest has no written lease for more than 6 months and has not already lived there, and paid the tax, for 6 months (s. 212.03(4), Fla. Stat. (2026))
func TouristDevelopmentTax(rent, place int64) (int64, error) {
	if rent < 0 || rent > 1_000_000_000_000 {
		return 0, &RangeError{"TouristDevelopmentTax", "rent", rent, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 3 {
		return 0, &RangeError{"TouristDevelopmentTax", "place", place, 0, 3}
	}
	return touristDevelopmentTax(rent, place), nil
}

func touristDevelopmentTax(rent, place int64) int64 {
	if place == 0 {
		return halfUp(rent*mdcTouristDevelopmentRate, rateScale)
	}
	return 0
}

// ProfessionalSportsTax computes the county's 1% tax on lodging for the professional sports facility.
// Not due in Miami Beach, Bal Harbour or Surfside.
//
// Law: s. 125.0104(3)(l), Fla. Stat. (2026); Miami-Dade County Code ss. 29-51, 29-54
//
// Arguments:
//   - rent: Guest ledger total for one stay of up to six months before taxes, with mandatory fees, occupancy deposits and fair value of noncash payment, without unused refundable security deposits. (cents)
//   - place: Where the property is (0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside)
//
// Applies only if:
//   - The guest is not a full-time college student or on active duty in the military (s. 212.03(7)(a), Fla. Stat. (2026))
//   - The building mainly serves guests who stay for a short time, and is not meant as a permanent home for its tenants (s. 212.03(7)(a), (c), Fla. Stat. (2026))
//   - The guest has no written lease for more than 6 months and has not already lived there, and paid the tax, for 6 months (s. 212.03(4), Fla. Stat. (2026))
func ProfessionalSportsTax(rent, place int64) (int64, error) {
	if rent < 0 || rent > 1_000_000_000_000 {
		return 0, &RangeError{"ProfessionalSportsTax", "rent", rent, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 3 {
		return 0, &RangeError{"ProfessionalSportsTax", "place", place, 0, 3}
	}
	return professionalSportsTax(rent, place), nil
}

func professionalSportsTax(rent, place int64) int64 {
	if place == 0 {
		return halfUp(rent*mdcProfessionalSportsRate, rateScale)
	}
	return 0
}

// ConventionDevelopmentTax computes the county's 3% convention development tax on lodging. It is due
// in Miami Beach, on top of the city's resort tax, but not in Bal Harbour or Surfside.
//
// Law: s. 212.0305(4)(b), Fla. Stat. (2026); Miami-Dade County Code s. 29-60
//
// Arguments:
//   - rent: Guest ledger total for one stay of up to six months before taxes, with mandatory fees, occupancy deposits and fair value of noncash payment, without unused refundable security deposits. (cents)
//   - place: Where the property is (0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside)
//
// Applies only if:
//   - The guest is not a full-time college student or on active duty in the military (s. 212.03(7)(a), Fla. Stat. (2026))
//   - The building mainly serves guests who stay for a short time, and is not meant as a permanent home for its tenants (s. 212.03(7)(a), (c), Fla. Stat. (2026))
//   - The guest has no written lease for more than 6 months and has not already lived there, and paid the tax, for 6 months (s. 212.03(4), Fla. Stat. (2026))
func ConventionDevelopmentTax(rent, place int64) (int64, error) {
	if rent < 0 || rent > 1_000_000_000_000 {
		return 0, &RangeError{"ConventionDevelopmentTax", "rent", rent, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 3 {
		return 0, &RangeError{"ConventionDevelopmentTax", "place", place, 0, 3}
	}
	return conventionDevelopmentTax(rent, place), nil
}

func conventionDevelopmentTax(rent, place int64) int64 {
	if place <= 1 {
		return halfUp(rent*mdcConventionDevelopmentRate, rateScale)
	}
	return 0
}

// MiamiBeachResortTaxRooms computes the City of Miami Beach's 4% resort tax on room rent for six
// months or less.
//
// Law: Miami Beach City Code ch. 102, art. IV
//
// Arguments:
//   - rent: Guest ledger total for one stay of up to six months before taxes, with mandatory fees, occupancy deposits and fair value of noncash payment, without unused refundable security deposits. (cents)
func MiamiBeachResortTaxRooms(rent int64) (int64, error) {
	if rent < 0 || rent > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiBeachResortTaxRooms", "rent", rent, 0, 1_000_000_000_000}
	}
	return miamiBeachResortTaxRooms(rent), nil
}

func miamiBeachResortTaxRooms(rent int64) int64 {
	if mdcResortMinimum <= rent {
		return halfUp(rent*mdcMiamiBeachRoomRate, rateScale)
	}
	return 0
}

// MiamiBeachResortTaxFood computes the City of Miami Beach's 2% resort tax on food and drink.
//
// Law: Miami Beach City Code ch. 102, art. IV
//
// Arguments:
//   - sales: Price of one food and drink transaction before taxes (cents)
func MiamiBeachResortTaxFood(sales int64) (int64, error) {
	if sales < 0 || sales > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiBeachResortTaxFood", "sales", sales, 0, 1_000_000_000_000}
	}
	return miamiBeachResortTaxFood(sales), nil
}

func miamiBeachResortTaxFood(sales int64) int64 {
	if mdcResortMinimum <= sales {
		return halfUp(sales*mdcMiamiBeachFoodRate, rateScale)
	}
	return 0
}

// BalHarbourResortTaxRooms computes the Village of Bal Harbour's 4% resort tax on room rent.
//
// Law: Bal Harbour Village Code s. 18-29
//
// Arguments:
//   - rent: Guest ledger total for one stay of up to six months before taxes, with mandatory fees, occupancy deposits and fair value of noncash payment, without unused refundable security deposits. (cents)
func BalHarbourResortTaxRooms(rent int64) (int64, error) {
	if rent < 0 || rent > 1_000_000_000_000 {
		return 0, &RangeError{"BalHarbourResortTaxRooms", "rent", rent, 0, 1_000_000_000_000}
	}
	return balHarbourResortTaxRooms(rent), nil
}

func balHarbourResortTaxRooms(rent int64) int64 {
	if mdcResortMinimum <= rent {
		return halfUp(rent*mdcBalHarbourRoomRate, rateScale)
	}
	return 0
}

// BalHarbourResortTaxFood computes the Village of Bal Harbour's 2% resort tax on retail food and
// drink.
//
// Law: Bal Harbour Village Code s. 18-29
//
// Arguments:
//   - sales: Price of one food and drink transaction before taxes (cents)
//
// Applies only if:
//   - The law requires this place of business to have a license from the Florida Department of Business and Professional Regulation (Bal Harbour Village Code s. 18-29; Village schedule of fees, fiscal year 2027)
func BalHarbourResortTaxFood(sales int64) (int64, error) {
	if sales < 0 || sales > 1_000_000_000_000 {
		return 0, &RangeError{"BalHarbourResortTaxFood", "sales", sales, 0, 1_000_000_000_000}
	}
	return balHarbourResortTaxFood(sales), nil
}

func balHarbourResortTaxFood(sales int64) int64 {
	if mdcResortMinimum <= sales {
		return halfUp(sales*mdcBalHarbourFoodRate, rateScale)
	}
	return 0
}

// SurfsideResortTaxRooms computes the Town of Surfside's 4% resort tax on room rent.
//
// Law: Surfside Town Code s. 70-109
//
// Arguments:
//   - rent: Guest ledger total for one stay of up to six months before taxes, with mandatory fees, occupancy deposits and fair value of noncash payment, without unused refundable security deposits. (cents)
func SurfsideResortTaxRooms(rent int64) (int64, error) {
	if rent < 0 || rent > 1_000_000_000_000 {
		return 0, &RangeError{"SurfsideResortTaxRooms", "rent", rent, 0, 1_000_000_000_000}
	}
	return surfsideResortTaxRooms(rent), nil
}

func surfsideResortTaxRooms(rent int64) int64 {
	if mdcResortMinimum <= rent {
		return halfUp(rent*mdcSurfsideRoomRate, rateScale)
	}
	return 0
}

// SurfsideResortTaxFood computes the Town of Surfside's 2% resort tax on retail food and drink.
//
// Law: Surfside Town Code s. 70-109
//
// Arguments:
//   - sales: Price of one food and drink transaction before taxes (cents)
func SurfsideResortTaxFood(sales int64) (int64, error) {
	if sales < 0 || sales > 1_000_000_000_000 {
		return 0, &RangeError{"SurfsideResortTaxFood", "sales", sales, 0, 1_000_000_000_000}
	}
	return surfsideResortTaxFood(sales), nil
}

func surfsideResortTaxFood(sales int64) int64 {
	if mdcResortMinimum <= sales {
		return halfUp(sales*mdcSurfsideFoodRate, rateScale)
	}
	return 0
}

// LocalRoomTaxes computes the local taxes on an ordinary taxable stay at one place: tourist
// development, professional sports and convention development taxes or the city resort tax, each
// rounded to the cent. State sales tax is separate.
//
// Law: ss. 125.0104, 212.0305(4)(b), Fla. Stat. (2026); municipal resort tax codes
//
// Arguments:
//   - rent: Guest ledger total for one stay of up to six months before taxes, with mandatory fees, occupancy deposits and fair value of noncash payment, without unused refundable security deposits. (cents)
//   - place: Where the property is (0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside)
//
// Applies only if:
//   - The guest is not a full-time college student or on active duty in the military (s. 212.03(7)(a), Fla. Stat. (2026))
//   - The building mainly serves guests who stay for a short time, and is not meant as a permanent home for its tenants (s. 212.03(7)(a), (c), Fla. Stat. (2026))
//   - The guest has no written lease for more than 6 months and has not already lived there, and paid the tax, for 6 months (s. 212.03(4), Fla. Stat. (2026))
func LocalRoomTaxes(rent, place int64) (int64, error) {
	if rent < 0 || rent > 1_000_000_000_000 {
		return 0, &RangeError{"LocalRoomTaxes", "rent", rent, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 3 {
		return 0, &RangeError{"LocalRoomTaxes", "place", place, 0, 3}
	}
	return localRoomTaxes(rent, place), nil
}

func localRoomTaxes(rent, place int64) int64 {
	var resort int64
	if place == 1 {
		resort = miamiBeachResortTaxRooms(rent)
	} else {
		if place == 2 {
			resort = balHarbourResortTaxRooms(rent)
		} else {
			if place == 3 {
				resort = surfsideResortTaxRooms(rent)
			} else {
				resort = 0
			}
		}
	}
	return touristDevelopmentTax(rent, place) + professionalSportsTax(rent, place) + conventionDevelopmentTax(rent, place) + resort
}

// MiamiDadeSalesTax computes state sales tax of 6% plus Miami-Dade's 1% surtax on one sale that is
// taxed at the general rate. On a single item of tangible property the surtax stops at $5,000. A boat
// has a rule of its own.
//
// Law: ss. 212.05, 212.054, 212.055, 212.12(10), Fla. Stat. (2026); Form DR-15DSS (2026)
//
// Arguments:
//   - price: Taxable sales price of the item, service or rental (cents)
//   - singleItem: Is this a single item of tangible property, or items sold together that are normally sold in bulk or form one working unit? (0 No, 1 Yes)
//
// Applies only if:
//   - The sales record is for a general-rate retail sale, outside electricity, new mobile homes and coin-operated amusement machines. (Fla. Stat. § 212.05(1)(a)1.a.)
func MiamiDadeSalesTax(price, singleItem int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeSalesTax", "price", price, 0, 1_000_000_000_000}
	}
	if singleItem < 0 || singleItem > 1 {
		return 0, &RangeError{"MiamiDadeSalesTax", "singleItem", singleItem, 0, 1}
	}
	return miamiDadeSalesTax(price, singleItem), nil
}

func miamiDadeSalesTax(price, singleItem int64) int64 {
	return floridaSalesTax(price, mdcSalesSurtaxRate, singleItem)
}

// AllRoomTaxes computes the taxes on an ordinary taxable stay: state sales tax with the county surtax
// (rounded together), plus each local lodging tax rounded separately. No tax is charged on another
// tax.
//
// Law: ss. 125.0104, 212.03, 212.0305, 212.054, Fla. Stat. (2026); municipal resort tax codes
//
// Arguments:
//   - rent: Guest ledger total for one stay of up to six months before taxes, with mandatory fees, occupancy deposits and fair value of noncash payment, without unused refundable security deposits. (cents)
//   - place: Where the property is (0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside)
//
// Applies only if:
//   - The guest is not a full-time college student or on active duty in the military (s. 212.03(7)(a), Fla. Stat. (2026))
//   - The building mainly serves guests who stay for a short time, and is not meant as a permanent home for its tenants (s. 212.03(7)(a), (c), Fla. Stat. (2026))
//   - The guest has no written lease for more than 6 months and has not already lived there, and paid the tax, for 6 months (s. 212.03(4), Fla. Stat. (2026))
func AllRoomTaxes(rent, place int64) (int64, error) {
	if rent < 0 || rent > 1_000_000_000_000 {
		return 0, &RangeError{"AllRoomTaxes", "rent", rent, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 3 {
		return 0, &RangeError{"AllRoomTaxes", "place", place, 0, 3}
	}
	return allRoomTaxes(rent, place), nil
}

func allRoomTaxes(rent, place int64) int64 {
	return miamiDadeSalesTax(rent, 0) + localRoomTaxes(rent, place)
}

// HomelessDomesticViolenceTax computes the county’s 1% food and drink tax. For the period after day 45
// and before the first annual review, use the new business projection test.
//
// Law: s. 212.0306(1)(b), (2), Fla. Stat. (2026)
//
// Arguments:
//   - sales: Taxable food and drink sales excluding packaged alcohol for off-premises consumption and sales exempt from state tax (cents)
//   - lastYearRevenue: Previous calendar year gross revenue for the annual test (cents)
//   - place: Where the property is (0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside)
//   - foodPeriod: Which collection period applies to this sale? Annual changes take effect February 1. Skip the first review if open fewer than 45 days at year-end. (0 Annual test in force from February 1, 1 January with prior exemption, 2 January with prior collection, 3 First 45 days of business, 4 After day 45 and exempt under the projection, 5 After day 45 and continuing collection)
func HomelessDomesticViolenceTax(sales, lastYearRevenue, place, foodPeriod int64) (int64, error) {
	if sales < 0 || sales > 1_000_000_000_000 {
		return 0, &RangeError{"HomelessDomesticViolenceTax", "sales", sales, 0, 1_000_000_000_000}
	}
	if lastYearRevenue < 0 || lastYearRevenue > 1_000_000_000_000 {
		return 0, &RangeError{"HomelessDomesticViolenceTax", "lastYearRevenue", lastYearRevenue, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 3 {
		return 0, &RangeError{"HomelessDomesticViolenceTax", "place", place, 0, 3}
	}
	if foodPeriod < 0 || foodPeriod > 5 {
		return 0, &RangeError{"HomelessDomesticViolenceTax", "foodPeriod", foodPeriod, 0, 5}
	}
	return homelessDomesticViolenceTax(sales, lastYearRevenue, place, foodPeriod), nil
}

func homelessDomesticViolenceTax(sales, lastYearRevenue, place, foodPeriod int64) int64 {
	if place == 0 {
		tax := halfUp(sales*mdcHomelessTaxRate, rateScale)
		if foodPeriod == 0 {
			if lastYearRevenue <= mdcHomelessTaxRevenueLimit {
				return 0
			}
			return tax
		}
		if foodPeriod == 1 {
			return 0
		}
		if foodPeriod == 4 {
			return 0
		}
		return tax
	}
	return 0
}

// HomelessTaxNewBusinessMustContinue computes the 1% startup projection. A result of 1 means continue
// collecting and 0 means collection may stop.
//
// Law: s. 212.0306(2)(a)3., Fla. Stat. (2026)
//
// Arguments:
//   - first45Days: Gross revenue of the first 45 days of business (cents)
func HomelessTaxNewBusinessMustContinue(first45Days int64) (int64, error) {
	if first45Days < 0 || first45Days > 1_000_000_000_000 {
		return 0, &RangeError{"HomelessTaxNewBusinessMustContinue", "first45Days", first45Days, 0, 1_000_000_000_000}
	}
	return homelessTaxNewBusinessMustContinue(first45Days), nil
}

func homelessTaxNewBusinessMustContinue(first45Days int64) int64 {
	if first45Days*mdcHomelessTaxYearDays <= mdcHomelessTaxRevenueLimit*mdcHomelessTaxStartDays {
		return 0
	}
	return 1
}

// HotelFoodBeverageTax computes the county’s 2% hotel food tax with no revenue threshold.
//
// Law: s. 212.0306(1)(a), (2)(d), Fla. Stat. (2026)
//
// Arguments:
//   - sales: Taxable sales of food and drink, before taxes (cents)
//   - place: Where the property is (0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside)
func HotelFoodBeverageTax(sales, place int64) (int64, error) {
	if sales < 0 || sales > 1_000_000_000_000 {
		return 0, &RangeError{"HotelFoodBeverageTax", "sales", sales, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 3 {
		return 0, &RangeError{"HotelFoodBeverageTax", "place", place, 0, 3}
	}
	return hotelFoodBeverageTax(sales, place), nil
}

func hotelFoodBeverageTax(sales, place int64) int64 {
	if place == 0 {
		return halfUp(sales*mdcHotelFoodRate, rateScale)
	}
	return 0
}

// CountyTouristTaxDealerCredit computes the county dealer allowance of 3% of the first $1,000 of tax
// and 1% of the rest. LOW CONFIDENCE: this is the code text printed in a 2024 ordinance; a county page
// that could not be opened is reported to apply the state rule instead (2.5% of the first $1,200).
// Confirm before relying on it.
//
// Law: Miami-Dade County Code s. 29-51.4, as shown in the FY 2024-25 budget ordinance, item H
//
// Arguments:
//   - taxDue: County tax due on the return (cents)
func CountyTouristTaxDealerCredit(taxDue int64) (int64, error) {
	if taxDue < 0 || taxDue > 1_000_000_000_000 {
		return 0, &RangeError{"CountyTouristTaxDealerCredit", "taxDue", taxDue, 0, 1_000_000_000_000}
	}
	return countyTouristTaxDealerCredit(taxDue), nil
}

func countyTouristTaxDealerCredit(taxDue int64) int64 {
	return halfUp(min(taxDue, mdcDealerCreditLimit)*(mdcDealerCreditFirstPercent*(rateScale/100))+max(0, taxDue-mdcDealerCreditLimit)*mdcDealerCreditSecondRate, rateScale)
}

// SurfsideResortTaxCredit computes the part of the resort tax a Surfside operator may keep for
// collecting, recording and paying it on time: 2% of the tax, at most $50 a month for each registered
// business.
//
// Law: Surfside Town Code s. 70-115
//
// Arguments:
//   - taxDue: Resort tax due for the month (cents)
//
// Applies only if:
//   - The tax for the month is filed and paid on time (Surfside Town Code ss. 70-115, 70-116)
//   - The business keeps the records and files the reports that the town requires (Surfside Town Code s. 70-115)
func SurfsideResortTaxCredit(taxDue int64) (int64, error) {
	if taxDue < 0 || taxDue > 1_000_000_000_000 {
		return 0, &RangeError{"SurfsideResortTaxCredit", "taxDue", taxDue, 0, 1_000_000_000_000}
	}
	return surfsideResortTaxCredit(taxDue), nil
}

func surfsideResortTaxCredit(taxDue int64) int64 {
	return min(halfUp(taxDue*mdcSurfsideCreditRate, rateScale), mdcSurfsideCreditCap)
}

// BalHarbourResortTaxCommission computes the Bal Harbour commission of 2% per tax column, with no
// maximum. Only the 2023 packet supports this rate.
//
// Law: Bal Harbour Village resort tax packet (2023), item 5
//
// Arguments:
//   - taxDue: Monthly tax from one Line D column only, rooms or food and drink (cents)
func BalHarbourResortTaxCommission(taxDue int64) (int64, error) {
	if taxDue < 0 || taxDue > 1_000_000_000_000 {
		return 0, &RangeError{"BalHarbourResortTaxCommission", "taxDue", taxDue, 0, 1_000_000_000_000}
	}
	return balHarbourResortTaxCommission(taxDue), nil
}

func balHarbourResortTaxCommission(taxDue int64) int64 {
	return halfUp(taxDue*mdcBalHarbourCommissionRate, rateScale)
}

// SurfsideResortTaxLatePenalty computes the Surfside penalty for paying resort tax late: 10% of the
// tax, and a second 10% of the tax if it is still unpaid after the 30th day following the date it
// became delinquent. Each penalty is rounded to the cent. Interest is separate.
//
// Law: Surfside Town Code s. 70-117(a), (b)
//
// Arguments:
//   - tax: Resort tax that was not paid on time (cents)
//   - lateness: When the tax was paid; the second penalty starts after the 30th day following the date it became delinquent (0 On time, 1 Up to 30 days delinquent, 2 More than 30 days delinquent)
func SurfsideResortTaxLatePenalty(tax, lateness int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"SurfsideResortTaxLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if lateness < 0 || lateness > 2 {
		return 0, &RangeError{"SurfsideResortTaxLatePenalty", "lateness", lateness, 0, 2}
	}
	return surfsideResortTaxLatePenalty(tax, lateness), nil
}

func surfsideResortTaxLatePenalty(tax, lateness int64) int64 {
	if lateness == 0 {
		return 0
	}
	if lateness == 1 {
		return halfUp(tax*mdcSurfsideLateFirst, rateScale)
	}
	return halfUp(tax*mdcSurfsideLateFirst, rateScale) + halfUp(tax*mdcSurfsideLateSecond, rateScale)
}

// BalHarbourResortTaxLatePenalty computes the Bal Harbour penalty for paying resort tax late: 10% of
// the tax, and a second 10% of the tax if it is still unpaid after the 30th day following the date it
// became delinquent. Each penalty is rounded to the cent. Interest is separate. The 2023 packet bases
// both penalties on tax alone ($200 total on $1,000). The FY 2027 fee schedule could include the first
// penalty in the second base ($210 total). Confirm with the village.
//
// Law: Bal Harbour Village resort tax packet (2023), item 7(a)–(b), and FY 2027 Fee Schedule, s. 18-38
//
// Arguments:
//   - tax: Resort tax that was not paid on time (cents)
//   - lateness: When the tax was paid; the second penalty starts after the 30th day following the date it became delinquent (0 On time, 1 Up to 30 days delinquent, 2 More than 30 days delinquent)
func BalHarbourResortTaxLatePenalty(tax, lateness int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"BalHarbourResortTaxLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if lateness < 0 || lateness > 2 {
		return 0, &RangeError{"BalHarbourResortTaxLatePenalty", "lateness", lateness, 0, 2}
	}
	return balHarbourResortTaxLatePenalty(tax, lateness), nil
}

func balHarbourResortTaxLatePenalty(tax, lateness int64) int64 {
	if lateness == 0 {
		return 0
	}
	if lateness == 1 {
		return halfUp(tax*mdcBalHarbourLateFirst, rateScale)
	}
	return halfUp(tax*mdcBalHarbourLateFirst, rateScale) + halfUp(tax*mdcBalHarbourLateSecond, rateScale)
}

// SurfsideResortTaxInterest computes Surfside interest on late resort tax: 1% of the tax for each
// month or part of a month since it became delinquent. Rounded once.
//
// Law: Surfside Town Code s. 70-117(d)
//
// Arguments:
//   - tax: Unpaid resort tax excluding penalties (cents)
//   - months: Months of delinquency; a started month counts in full (whole number)
func SurfsideResortTaxInterest(tax, months int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"SurfsideResortTaxInterest", "tax", tax, 0, 1_000_000_000_000}
	}
	if months < 0 || months > 600 {
		return 0, &RangeError{"SurfsideResortTaxInterest", "months", months, 0, 600}
	}
	return surfsideResortTaxInterest(tax, months), nil
}

func surfsideResortTaxInterest(tax, months int64) int64 {
	return halfUp(tax*(months*mdcSurfsideInterestRate), rateScale)
}

// BalHarbourResortTaxInterest computes Bal Harbour interest on late resort tax: 1% of the tax for each
// month or part of a month since it became delinquent. Rounded once. Only the 2023 packet supports
// this rate.
//
// Law: Bal Harbour Village resort tax packet (2023), item 7(d)
//
// Arguments:
//   - tax: Unpaid resort tax excluding penalties (cents)
//   - months: Months of delinquency; a started month counts in full (whole number)
func BalHarbourResortTaxInterest(tax, months int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"BalHarbourResortTaxInterest", "tax", tax, 0, 1_000_000_000_000}
	}
	if months < 0 || months > 600 {
		return 0, &RangeError{"BalHarbourResortTaxInterest", "months", months, 0, 600}
	}
	return balHarbourResortTaxInterest(tax, months), nil
}

func balHarbourResortTaxInterest(tax, months int64) int64 {
	return halfUp(tax*(months*mdcBalHarbourInterestRate), rateScale)
}

// SurfsideResortTaxFraudPenalty computes the extra 25% of the tax charged in Surfside when nonpayment
// is due to fraud, on top of the late penalties.
//
// Law: Surfside Town Code s. 70-117(c)
//
// Arguments:
//   - tax: Resort tax not paid because of fraud (cents)
func SurfsideResortTaxFraudPenalty(tax int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"SurfsideResortTaxFraudPenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	return surfsideResortTaxFraudPenalty(tax), nil
}

func surfsideResortTaxFraudPenalty(tax int64) int64 {
	return halfUp(tax*mdcSurfsideFraudRate, rateScale)
}

// BalHarbourResortTaxFraudPenalty computes the extra 25% of the tax charged in Bal Harbour when
// nonpayment is due to fraud, on top of the late penalties. Only the 2023 packet supports this rate.
//
// Law: Bal Harbour Village resort tax packet (2023), item 7(c)
//
// Arguments:
//   - tax: Resort tax not paid because of fraud (cents)
func BalHarbourResortTaxFraudPenalty(tax int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"BalHarbourResortTaxFraudPenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	return balHarbourResortTaxFraudPenalty(tax), nil
}

func balHarbourResortTaxFraudPenalty(tax int64) int64 {
	return halfUp(tax*mdcBalHarbourFraudRate, rateScale)
}

// MiamiDadeDeedStateTax computes the state documentary stamp tax on a deed to Miami-Dade property: 60
// cents for each $100 of consideration or fraction of it (70 cents in every other county).
//
// Law: s. 201.02, Fla. Stat. (2026); Rule 12B-4.012, Fla. Admin. Code
//
// Arguments:
//   - consideration: Closing statement total including promises, debt discharged or assumed and fair market value for exchanges, counting each once. For a judicial foreclosure certificate, the winning bid alone. (cents)
func MiamiDadeDeedStateTax(consideration int64) (int64, error) {
	if consideration < 0 || consideration > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeDeedStateTax", "consideration", consideration, 0, 1_000_000_000_000}
	}
	return miamiDadeDeedStateTax(consideration), nil
}

func miamiDadeDeedStateTax(consideration int64) int64 {
	return ceilDiv(consideration, hundredDollars) * mdcDeedStateRate
}

// MiamiDadeDeedSurtax computes the county surtax of 45 cents per $100 of consideration or fraction
// thereof.
//
// Law: ss. 125.0167(1), 201.031(1), Fla. Stat. (2026)
//
// Arguments:
//   - consideration: Closing statement total including promises, debt discharged or assumed and fair market value for exchanges, counting each once. For a judicial foreclosure certificate, the winning bid alone. (cents)
func MiamiDadeDeedSurtax(consideration int64) (int64, error) {
	if consideration < 0 || consideration > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeDeedSurtax", "consideration", consideration, 0, 1_000_000_000_000}
	}
	return miamiDadeDeedSurtax(consideration), nil
}

func miamiDadeDeedSurtax(consideration int64) int64 {
	return ceilDiv(consideration, hundredDollars) * mdcDeedSurtaxRate
}

// MiamiDadeDeedTax computes state stamp tax plus county surtax on a deed to Miami-Dade property: $1.05
// for each $100 or fraction, or 60 cents if the deed transfers only a single-family residence (house,
// condominium or co-op unit).
//
// Law: ss. 125.0167(1), 201.02, 201.031(1), Fla. Stat. (2026); Rule 12B-4.012, Fla. Admin. Code
//
// Arguments:
//   - consideration: Closing statement total including promises, debt discharged or assumed and fair market value for exchanges, counting each once. For a judicial foreclosure certificate, the winning bid alone. (cents)
//   - onlyHome: Does the deed transfer only a single-family residence? (0 No, 1 Yes)
func MiamiDadeDeedTax(consideration, onlyHome int64) (int64, error) {
	if consideration < 0 || consideration > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeDeedTax", "consideration", consideration, 0, 1_000_000_000_000}
	}
	if onlyHome < 0 || onlyHome > 1 {
		return 0, &RangeError{"MiamiDadeDeedTax", "onlyHome", onlyHome, 0, 1}
	}
	return miamiDadeDeedTax(consideration, onlyHome), nil
}

func miamiDadeDeedTax(consideration, onlyHome int64) int64 {
	if onlyHome == 1 {
		return miamiDadeDeedStateTax(consideration)
	}
	return miamiDadeDeedStateTax(consideration) + miamiDadeDeedSurtax(consideration)
}

// MiamiDadeLocalFuelTax computes the county's local option taxes inside the pump price: 10 cents a
// gallon on gasoline (1 + 6 + 3) and 7 cents on undyed diesel (1 + 6). The county budget prints 5
// cents for the last gasoline part; that is the legal maximum, and 3 cents is levied.
//
// Law: ss. 206.41, 206.87, 336.021, 336.025, Fla. Stat. (2026); Dept. of Revenue, 2026 Fuel Tax Rates
//
// Arguments:
//   - gallons: Net gallons for Miami-Dade delivery in hundredths of a gallon (in hundredths: 12.5 is 1250)
//   - fuel: Kind of fuel (0 Gasoline, 1 Undyed diesel)
func MiamiDadeLocalFuelTax(gallons, fuel int64) (int64, error) {
	if gallons < 0 || gallons > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeLocalFuelTax", "gallons", gallons, 0, 1_000_000_000_000}
	}
	if fuel < 0 || fuel > 1 {
		return 0, &RangeError{"MiamiDadeLocalFuelTax", "fuel", fuel, 0, 1}
	}
	return miamiDadeLocalFuelTax(gallons, fuel), nil
}

func miamiDadeLocalFuelTax(gallons, fuel int64) int64 {
	var unitRate int64
	if fuel == 0 {
		unitRate = mdcGasNinthCent + mdcGasLocalOption + mdcGasAdditionalOption
	} else {
		unitRate = mdcDieselNinthCent + mdcDieselLocalOption
	}
	return halfUp(gallons*unitRate, microsPerCentHundredths)
}

// MiamiDadeUtilityTaxElectricity computes the public service tax on electricity at the rate the
// municipality, or the county for the unincorporated area, reported to the state. Cutler Bay is not in
// the database.
//
// Law: s. 166.231(1), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database
// (November 24, 2026)
//
// Arguments:
//   - charges: Taxable payments received by the seller, excluding separately stated fuel adjustment charges (cents)
//   - place: Municipality where the service is used (0 Unincorporated Miami-Dade, 1 Aventura, 2 Bal Harbour, 3 Bay Harbor Islands, 4 Biscayne Park, 5 Coral Gables, 6 Doral, 7 El Portal, 8 Florida City, 9 Golden Beach, 10 Hialeah, 11 Hialeah Gardens, 12 Homestead, 13 Indian Creek, 14 Key Biscayne, 15 Medley, 16 Miami, 17 Miami Beach, 18 Miami Gardens, 19 Miami Lakes, 20 Miami Shores, 21 Miami Springs, 22 North Bay Village, 23 North Miami, 24 North Miami Beach, 25 Opa-Locka, 26 Palmetto Bay, 27 Pinecrest, 28 South Miami, 29 Sunny Isles Beach, 30 Surfside, 31 Sweetwater, 32 Virginia Gardens, 33 West Miami)
func MiamiDadeUtilityTaxElectricity(charges, place int64) (int64, error) {
	if charges < 0 || charges > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeUtilityTaxElectricity", "charges", charges, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 33 {
		return 0, &RangeError{"MiamiDadeUtilityTaxElectricity", "place", place, 0, 33}
	}
	return miamiDadeUtilityTaxElectricity(charges, place), nil
}

func miamiDadeUtilityTaxElectricity(charges, place int64) int64 {
	var unitRate int64
	if place == 0 {
		unitRate = mdcElectricUnincorporated
	} else {
		if place == 1 {
			unitRate = mdcElectricAventura
		} else {
			if place == 2 {
				unitRate = mdcElectricBalHarbour
			} else {
				if place == 3 {
					unitRate = mdcElectricBayHarborIslands
				} else {
					if place == 4 {
						unitRate = mdcElectricBiscaynePark
					} else {
						if place == 5 {
							unitRate = mdcElectricCoralGables
						} else {
							if place == 6 {
								unitRate = mdcElectricDoral
							} else {
								if place == 7 {
									unitRate = mdcElectricElPortal
								} else {
									if place == 8 {
										unitRate = mdcElectricFloridaCity
									} else {
										if place == 9 {
											unitRate = mdcElectricGoldenBeach
										} else {
											if place == 10 {
												unitRate = mdcElectricHialeah
											} else {
												if place == 11 {
													unitRate = mdcElectricHialeahGardens
												} else {
													if place == 12 {
														unitRate = mdcElectricHomestead
													} else {
														if place == 13 {
															unitRate = mdcElectricIndianCreek
														} else {
															if place == 14 {
																unitRate = mdcElectricKeyBiscayne
															} else {
																if place == 15 {
																	unitRate = mdcElectricMedley
																} else {
																	if place == 16 {
																		unitRate = mdcElectricMiami
																	} else {
																		if place == 17 {
																			unitRate = mdcElectricMiamiBeach
																		} else {
																			if place == 18 {
																				unitRate = mdcElectricMiamiGardens
																			} else {
																				if place == 19 {
																					unitRate = mdcElectricMiamiLakes
																				} else {
																					if place == 20 {
																						unitRate = mdcElectricMiamiShores
																					} else {
																						if place == 21 {
																							unitRate = mdcElectricMiamiSprings
																						} else {
																							if place == 22 {
																								unitRate = mdcElectricNorthBayVillage
																							} else {
																								if place == 23 {
																									unitRate = mdcElectricNorthMiami
																								} else {
																									if place == 24 {
																										unitRate = mdcElectricNorthMiamiBeach
																									} else {
																										if place == 25 {
																											unitRate = mdcElectricOpaLocka
																										} else {
																											if place == 26 {
																												unitRate = mdcElectricPalmettoBay
																											} else {
																												if place == 27 {
																													unitRate = mdcElectricPinecrest
																												} else {
																													if place == 28 {
																														unitRate = mdcElectricSouthMiami
																													} else {
																														if place == 29 {
																															unitRate = mdcElectricSunnyIslesBeach
																														} else {
																															if place == 30 {
																																unitRate = mdcElectricSurfside
																															} else {
																																if place == 31 {
																																	unitRate = mdcElectricSweetwater
																																} else {
																																	if place == 32 {
																																		unitRate = mdcElectricVirginiaGardens
																																	} else {
																																		unitRate = mdcElectricWestMiami
																																	}
																																}
																															}
																														}
																													}
																												}
																											}
																										}
																									}
																								}
																							}
																						}
																					}
																				}
																			}
																		}
																	}
																}
															}
														}
													}
												}
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(charges*unitRate, rateScale)
}

// MiamiDadeUtilityTaxWater computes the public service tax on water service at the rate the
// municipality, or the county for the unincorporated area, reported to the state. Cutler Bay, Indian
// Creek, Medley, North Bay Village, Surfside and West Miami have no usable entry and are left out.
//
// Law: s. 166.231(1), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database
// (November 24, 2026)
//
// Arguments:
//   - charges: Taxable payments received by the seller, excluding separately stated fuel adjustment charges (cents)
//   - place: Municipality where the service is used (0 Unincorporated Miami-Dade, 1 Aventura, 2 Bal Harbour, 3 Bay Harbor Islands, 4 Biscayne Park, 5 Coral Gables, 6 Doral, 7 El Portal, 8 Florida City, 9 Golden Beach, 10 Hialeah, 11 Hialeah Gardens, 12 Homestead, 13 Key Biscayne, 14 Miami, 15 Miami Beach, 16 Miami Gardens, 17 Miami Lakes, 18 Miami Shores, 19 Miami Springs, 20 North Miami, 21 North Miami Beach, 22 Opa-Locka, 23 Palmetto Bay, 24 Pinecrest, 25 South Miami, 26 Sunny Isles Beach, 27 Sweetwater, 28 Virginia Gardens)
func MiamiDadeUtilityTaxWater(charges, place int64) (int64, error) {
	if charges < 0 || charges > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeUtilityTaxWater", "charges", charges, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 28 {
		return 0, &RangeError{"MiamiDadeUtilityTaxWater", "place", place, 0, 28}
	}
	return miamiDadeUtilityTaxWater(charges, place), nil
}

func miamiDadeUtilityTaxWater(charges, place int64) int64 {
	var unitRate int64
	if place == 0 {
		unitRate = mdcWaterUnincorporated
	} else {
		if place == 1 {
			unitRate = mdcWaterAventura
		} else {
			if place == 2 {
				unitRate = mdcWaterBalHarbour
			} else {
				if place == 3 {
					unitRate = mdcWaterBayHarborIslands
				} else {
					if place == 4 {
						unitRate = mdcWaterBiscaynePark
					} else {
						if place == 5 {
							unitRate = mdcWaterCoralGables
						} else {
							if place == 6 {
								unitRate = mdcWaterDoral
							} else {
								if place == 7 {
									unitRate = mdcWaterElPortal
								} else {
									if place == 8 {
										unitRate = mdcWaterFloridaCity
									} else {
										if place == 9 {
											unitRate = mdcWaterGoldenBeach
										} else {
											if place == 10 {
												unitRate = mdcWaterHialeah
											} else {
												if place == 11 {
													unitRate = mdcWaterHialeahGardens
												} else {
													if place == 12 {
														unitRate = mdcWaterHomestead
													} else {
														if place == 13 {
															unitRate = mdcWaterKeyBiscayne
														} else {
															if place == 14 {
																unitRate = mdcWaterMiami
															} else {
																if place == 15 {
																	unitRate = mdcWaterMiamiBeach
																} else {
																	if place == 16 {
																		unitRate = mdcWaterMiamiGardens
																	} else {
																		if place == 17 {
																			unitRate = mdcWaterMiamiLakes
																		} else {
																			if place == 18 {
																				unitRate = mdcWaterMiamiShores
																			} else {
																				if place == 19 {
																					unitRate = mdcWaterMiamiSprings
																				} else {
																					if place == 20 {
																						unitRate = mdcWaterNorthMiami
																					} else {
																						if place == 21 {
																							unitRate = mdcWaterNorthMiamiBeach
																						} else {
																							if place == 22 {
																								unitRate = mdcWaterOpaLocka
																							} else {
																								if place == 23 {
																									unitRate = mdcWaterPalmettoBay
																								} else {
																									if place == 24 {
																										unitRate = mdcWaterPinecrest
																									} else {
																										if place == 25 {
																											unitRate = mdcWaterSouthMiami
																										} else {
																											if place == 26 {
																												unitRate = mdcWaterSunnyIslesBeach
																											} else {
																												if place == 27 {
																													unitRate = mdcWaterSweetwater
																												} else {
																													unitRate = mdcWaterVirginiaGardens
																												}
																											}
																										}
																									}
																								}
																							}
																						}
																					}
																				}
																			}
																		}
																	}
																}
															}
														}
													}
												}
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(charges*unitRate, rateScale)
}

// MiamiDadeUtilityTaxNaturalGas computes the public service tax on metered natural gas at the rate the
// municipality, or the county for the unincorporated area, reported to the state. Cutler Bay is not in
// the database.
//
// Law: s. 166.231(1), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database
// (November 24, 2026)
//
// Arguments:
//   - charges: Taxable payments received by the seller, excluding separately stated fuel adjustment charges (cents)
//   - place: Municipality where the service is used (0 Unincorporated Miami-Dade, 1 Aventura, 2 Bal Harbour, 3 Bay Harbor Islands, 4 Biscayne Park, 5 Coral Gables, 6 Doral, 7 El Portal, 8 Florida City, 9 Golden Beach, 10 Hialeah, 11 Hialeah Gardens, 12 Homestead, 13 Indian Creek, 14 Key Biscayne, 15 Medley, 16 Miami, 17 Miami Beach, 18 Miami Gardens, 19 Miami Lakes, 20 Miami Shores, 21 Miami Springs, 22 North Bay Village, 23 North Miami, 24 North Miami Beach, 25 Opa-Locka, 26 Palmetto Bay, 27 Pinecrest, 28 South Miami, 29 Sunny Isles Beach, 30 Surfside, 31 Sweetwater, 32 Virginia Gardens, 33 West Miami)
func MiamiDadeUtilityTaxNaturalGas(charges, place int64) (int64, error) {
	if charges < 0 || charges > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeUtilityTaxNaturalGas", "charges", charges, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 33 {
		return 0, &RangeError{"MiamiDadeUtilityTaxNaturalGas", "place", place, 0, 33}
	}
	return miamiDadeUtilityTaxNaturalGas(charges, place), nil
}

func miamiDadeUtilityTaxNaturalGas(charges, place int64) int64 {
	var unitRate int64
	if place == 0 {
		unitRate = mdcNaturalGasUnincorporated
	} else {
		if place == 1 {
			unitRate = mdcNaturalGasAventura
		} else {
			if place == 2 {
				unitRate = mdcNaturalGasBalHarbour
			} else {
				if place == 3 {
					unitRate = mdcNaturalGasBayHarborIslands
				} else {
					if place == 4 {
						unitRate = mdcNaturalGasBiscaynePark
					} else {
						if place == 5 {
							unitRate = mdcNaturalGasCoralGables
						} else {
							if place == 6 {
								unitRate = mdcNaturalGasDoral
							} else {
								if place == 7 {
									unitRate = mdcNaturalGasElPortal
								} else {
									if place == 8 {
										unitRate = mdcNaturalGasFloridaCity
									} else {
										if place == 9 {
											unitRate = mdcNaturalGasGoldenBeach
										} else {
											if place == 10 {
												unitRate = mdcNaturalGasHialeah
											} else {
												if place == 11 {
													unitRate = mdcNaturalGasHialeahGardens
												} else {
													if place == 12 {
														unitRate = mdcNaturalGasHomestead
													} else {
														if place == 13 {
															unitRate = mdcNaturalGasIndianCreek
														} else {
															if place == 14 {
																unitRate = mdcNaturalGasKeyBiscayne
															} else {
																if place == 15 {
																	unitRate = mdcNaturalGasMedley
																} else {
																	if place == 16 {
																		unitRate = mdcNaturalGasMiami
																	} else {
																		if place == 17 {
																			unitRate = mdcNaturalGasMiamiBeach
																		} else {
																			if place == 18 {
																				unitRate = mdcNaturalGasMiamiGardens
																			} else {
																				if place == 19 {
																					unitRate = mdcNaturalGasMiamiLakes
																				} else {
																					if place == 20 {
																						unitRate = mdcNaturalGasMiamiShores
																					} else {
																						if place == 21 {
																							unitRate = mdcNaturalGasMiamiSprings
																						} else {
																							if place == 22 {
																								unitRate = mdcNaturalGasNorthBayVillage
																							} else {
																								if place == 23 {
																									unitRate = mdcNaturalGasNorthMiami
																								} else {
																									if place == 24 {
																										unitRate = mdcNaturalGasNorthMiamiBeach
																									} else {
																										if place == 25 {
																											unitRate = mdcNaturalGasOpaLocka
																										} else {
																											if place == 26 {
																												unitRate = mdcNaturalGasPalmettoBay
																											} else {
																												if place == 27 {
																													unitRate = mdcNaturalGasPinecrest
																												} else {
																													if place == 28 {
																														unitRate = mdcNaturalGasSouthMiami
																													} else {
																														if place == 29 {
																															unitRate = mdcNaturalGasSunnyIslesBeach
																														} else {
																															if place == 30 {
																																unitRate = mdcNaturalGasSurfside
																															} else {
																																if place == 31 {
																																	unitRate = mdcNaturalGasSweetwater
																																} else {
																																	if place == 32 {
																																		unitRate = mdcNaturalGasVirginiaGardens
																																	} else {
																																		unitRate = mdcNaturalGasWestMiami
																																	}
																																}
																															}
																														}
																													}
																												}
																											}
																										}
																									}
																								}
																							}
																						}
																					}
																				}
																			}
																		}
																	}
																}
															}
														}
													}
												}
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(charges*unitRate, rateScale)
}

// MiamiDadeUtilityTaxPropane computes the public service tax on liquefied petroleum gas at the rate
// the municipality, or the county for the unincorporated area, reported to the state. Cutler Bay and
// the City of Miami have no usable entry and are left out.
//
// Law: s. 166.231(1), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database
// (November 24, 2026)
//
// Arguments:
//   - charges: Taxable payments received by the seller, excluding separately stated fuel adjustment charges (cents)
//   - place: Municipality where the service is used (0 Unincorporated Miami-Dade, 1 Aventura, 2 Bal Harbour, 3 Bay Harbor Islands, 4 Biscayne Park, 5 Coral Gables, 6 Doral, 7 El Portal, 8 Florida City, 9 Golden Beach, 10 Hialeah, 11 Hialeah Gardens, 12 Homestead, 13 Indian Creek, 14 Key Biscayne, 15 Medley, 16 Miami Beach, 17 Miami Gardens, 18 Miami Lakes, 19 Miami Shores, 20 Miami Springs, 21 North Bay Village, 22 North Miami, 23 North Miami Beach, 24 Opa-Locka, 25 Palmetto Bay, 26 Pinecrest, 27 South Miami, 28 Sunny Isles Beach, 29 Surfside, 30 Sweetwater, 31 Virginia Gardens, 32 West Miami)
func MiamiDadeUtilityTaxPropane(charges, place int64) (int64, error) {
	if charges < 0 || charges > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeUtilityTaxPropane", "charges", charges, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 32 {
		return 0, &RangeError{"MiamiDadeUtilityTaxPropane", "place", place, 0, 32}
	}
	return miamiDadeUtilityTaxPropane(charges, place), nil
}

func miamiDadeUtilityTaxPropane(charges, place int64) int64 {
	var unitRate int64
	if place == 0 {
		unitRate = mdcLpGasUnincorporated
	} else {
		if place == 1 {
			unitRate = mdcLpGasAventura
		} else {
			if place == 2 {
				unitRate = mdcLpGasBalHarbour
			} else {
				if place == 3 {
					unitRate = mdcLpGasBayHarborIslands
				} else {
					if place == 4 {
						unitRate = mdcLpGasBiscaynePark
					} else {
						if place == 5 {
							unitRate = mdcLpGasCoralGables
						} else {
							if place == 6 {
								unitRate = mdcLpGasDoral
							} else {
								if place == 7 {
									unitRate = mdcLpGasElPortal
								} else {
									if place == 8 {
										unitRate = mdcLpGasFloridaCity
									} else {
										if place == 9 {
											unitRate = mdcLpGasGoldenBeach
										} else {
											if place == 10 {
												unitRate = mdcLpGasHialeah
											} else {
												if place == 11 {
													unitRate = mdcLpGasHialeahGardens
												} else {
													if place == 12 {
														unitRate = mdcLpGasHomestead
													} else {
														if place == 13 {
															unitRate = mdcLpGasIndianCreek
														} else {
															if place == 14 {
																unitRate = mdcLpGasKeyBiscayne
															} else {
																if place == 15 {
																	unitRate = mdcLpGasMedley
																} else {
																	if place == 16 {
																		unitRate = mdcLpGasMiamiBeach
																	} else {
																		if place == 17 {
																			unitRate = mdcLpGasMiamiGardens
																		} else {
																			if place == 18 {
																				unitRate = mdcLpGasMiamiLakes
																			} else {
																				if place == 19 {
																					unitRate = mdcLpGasMiamiShores
																				} else {
																					if place == 20 {
																						unitRate = mdcLpGasMiamiSprings
																					} else {
																						if place == 21 {
																							unitRate = mdcLpGasNorthBayVillage
																						} else {
																							if place == 22 {
																								unitRate = mdcLpGasNorthMiami
																							} else {
																								if place == 23 {
																									unitRate = mdcLpGasNorthMiamiBeach
																								} else {
																									if place == 24 {
																										unitRate = mdcLpGasOpaLocka
																									} else {
																										if place == 25 {
																											unitRate = mdcLpGasPalmettoBay
																										} else {
																											if place == 26 {
																												unitRate = mdcLpGasPinecrest
																											} else {
																												if place == 27 {
																													unitRate = mdcLpGasSouthMiami
																												} else {
																													if place == 28 {
																														unitRate = mdcLpGasSunnyIslesBeach
																													} else {
																														if place == 29 {
																															unitRate = mdcLpGasSurfside
																														} else {
																															if place == 30 {
																																unitRate = mdcLpGasSweetwater
																															} else {
																																if place == 31 {
																																	unitRate = mdcLpGasVirginiaGardens
																																} else {
																																	unitRate = mdcLpGasWestMiami
																																}
																															}
																														}
																													}
																												}
																											}
																										}
																									}
																								}
																							}
																						}
																					}
																				}
																			}
																		}
																	}
																}
															}
														}
													}
												}
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(charges*unitRate, rateScale)
}

// MiamiDadeUtilityTaxManufacturedGas computes the public service tax on manufactured gas at the rate
// the municipality, or the county for the unincorporated area, reported to the state. Cutler Bay,
// Medley and North Bay Village have no usable entry and are left out.
//
// Law: s. 166.231(1), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database
// (November 24, 2026)
//
// Arguments:
//   - charges: Taxable payments received by the seller, excluding separately stated fuel adjustment charges (cents)
//   - place: Municipality where the service is used (0 Unincorporated Miami-Dade, 1 Aventura, 2 Bal Harbour, 3 Bay Harbor Islands, 4 Biscayne Park, 5 Coral Gables, 6 Doral, 7 El Portal, 8 Florida City, 9 Golden Beach, 10 Hialeah, 11 Hialeah Gardens, 12 Homestead, 13 Indian Creek, 14 Key Biscayne, 15 Miami, 16 Miami Beach, 17 Miami Gardens, 18 Miami Lakes, 19 Miami Shores, 20 Miami Springs, 21 North Miami, 22 North Miami Beach, 23 Opa-Locka, 24 Palmetto Bay, 25 Pinecrest, 26 South Miami, 27 Sunny Isles Beach, 28 Surfside, 29 Sweetwater, 30 Virginia Gardens, 31 West Miami)
func MiamiDadeUtilityTaxManufacturedGas(charges, place int64) (int64, error) {
	if charges < 0 || charges > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeUtilityTaxManufacturedGas", "charges", charges, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 31 {
		return 0, &RangeError{"MiamiDadeUtilityTaxManufacturedGas", "place", place, 0, 31}
	}
	return miamiDadeUtilityTaxManufacturedGas(charges, place), nil
}

func miamiDadeUtilityTaxManufacturedGas(charges, place int64) int64 {
	var unitRate int64
	if place == 0 {
		unitRate = mdcMadeGasUnincorporated
	} else {
		if place == 1 {
			unitRate = mdcMadeGasAventura
		} else {
			if place == 2 {
				unitRate = mdcMadeGasBalHarbour
			} else {
				if place == 3 {
					unitRate = mdcMadeGasBayHarborIslands
				} else {
					if place == 4 {
						unitRate = mdcMadeGasBiscaynePark
					} else {
						if place == 5 {
							unitRate = mdcMadeGasCoralGables
						} else {
							if place == 6 {
								unitRate = mdcMadeGasDoral
							} else {
								if place == 7 {
									unitRate = mdcMadeGasElPortal
								} else {
									if place == 8 {
										unitRate = mdcMadeGasFloridaCity
									} else {
										if place == 9 {
											unitRate = mdcMadeGasGoldenBeach
										} else {
											if place == 10 {
												unitRate = mdcMadeGasHialeah
											} else {
												if place == 11 {
													unitRate = mdcMadeGasHialeahGardens
												} else {
													if place == 12 {
														unitRate = mdcMadeGasHomestead
													} else {
														if place == 13 {
															unitRate = mdcMadeGasIndianCreek
														} else {
															if place == 14 {
																unitRate = mdcMadeGasKeyBiscayne
															} else {
																if place == 15 {
																	unitRate = mdcMadeGasMiami
																} else {
																	if place == 16 {
																		unitRate = mdcMadeGasMiamiBeach
																	} else {
																		if place == 17 {
																			unitRate = mdcMadeGasMiamiGardens
																		} else {
																			if place == 18 {
																				unitRate = mdcMadeGasMiamiLakes
																			} else {
																				if place == 19 {
																					unitRate = mdcMadeGasMiamiShores
																				} else {
																					if place == 20 {
																						unitRate = mdcMadeGasMiamiSprings
																					} else {
																						if place == 21 {
																							unitRate = mdcMadeGasNorthMiami
																						} else {
																							if place == 22 {
																								unitRate = mdcMadeGasNorthMiamiBeach
																							} else {
																								if place == 23 {
																									unitRate = mdcMadeGasOpaLocka
																								} else {
																									if place == 24 {
																										unitRate = mdcMadeGasPalmettoBay
																									} else {
																										if place == 25 {
																											unitRate = mdcMadeGasPinecrest
																										} else {
																											if place == 26 {
																												unitRate = mdcMadeGasSouthMiami
																											} else {
																												if place == 27 {
																													unitRate = mdcMadeGasSunnyIslesBeach
																												} else {
																													if place == 28 {
																														unitRate = mdcMadeGasSurfside
																													} else {
																														if place == 29 {
																															unitRate = mdcMadeGasSweetwater
																														} else {
																															if place == 30 {
																																unitRate = mdcMadeGasVirginiaGardens
																															} else {
																																unitRate = mdcMadeGasWestMiami
																															}
																														}
																													}
																												}
																											}
																										}
																									}
																								}
																							}
																						}
																					}
																				}
																			}
																		}
																	}
																}
															}
														}
													}
												}
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(charges*unitRate, rateScale)
}

// MiamiDadeUtilityTaxFuelOil computes the public service tax on fuel oil or kerosene where the
// reported rate is a percentage: that percentage of the price, but never more than 4 cents a gallon.
// North Bay Village and South Miami have no entry and are left out.
//
// Law: s. 166.231(2), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database
// (November 24, 2026)
//
// Arguments:
//   - charges: Taxable payments received for fuel oil or kerosene (cents)
//   - gallons: Gallons bought, in hundredths of a gallon (in hundredths: 12.5 is 1250)
//   - place: Municipality where the fuel oil is used (0 Unincorporated Miami-Dade, 1 Aventura, 2 Bal Harbour, 3 Bay Harbor Islands, 4 Biscayne Park, 5 Coral Gables, 6 El Portal, 7 Florida City, 8 Golden Beach, 9 Hialeah, 10 Homestead, 11 Indian Creek, 12 Key Biscayne, 13 Medley, 14 Miami, 15 Miami Gardens, 16 Miami Shores, 17 Miami Springs, 18 North Miami, 19 North Miami Beach, 20 Palmetto Bay, 21 Pinecrest, 22 Sunny Isles Beach, 23 Surfside, 24 Virginia Gardens, 25 West Miami)
//   - engineUse: Is this fuel oil or kerosene for an aircraft engine, aircraft propulsion or an internal combustion engine? (0 No, 1 Yes)
func MiamiDadeUtilityTaxFuelOil(charges, gallons, place, engineUse int64) (int64, error) {
	if charges < 0 || charges > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeUtilityTaxFuelOil", "charges", charges, 0, 1_000_000_000_000}
	}
	if gallons < 0 || gallons > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeUtilityTaxFuelOil", "gallons", gallons, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 25 {
		return 0, &RangeError{"MiamiDadeUtilityTaxFuelOil", "place", place, 0, 25}
	}
	if engineUse < 0 || engineUse > 1 {
		return 0, &RangeError{"MiamiDadeUtilityTaxFuelOil", "engineUse", engineUse, 0, 1}
	}
	return miamiDadeUtilityTaxFuelOil(charges, gallons, place, engineUse), nil
}

func miamiDadeUtilityTaxFuelOil(charges, gallons, place, engineUse int64) int64 {
	if engineUse == 1 {
		return 0
	}
	var unitRate int64
	if place == 0 {
		unitRate = mdcFuelOilUnincorporated
	} else {
		if place == 1 {
			unitRate = mdcFuelOilAventura
		} else {
			if place == 2 {
				unitRate = mdcFuelOilBalHarbour
			} else {
				if place == 3 {
					unitRate = mdcFuelOilBayHarborIslands
				} else {
					if place == 4 {
						unitRate = mdcFuelOilBiscaynePark
					} else {
						if place == 5 {
							unitRate = mdcFuelOilCoralGables
						} else {
							if place == 6 {
								unitRate = mdcFuelOilElPortal
							} else {
								if place == 7 {
									unitRate = mdcFuelOilFloridaCity
								} else {
									if place == 8 {
										unitRate = mdcFuelOilGoldenBeach
									} else {
										if place == 9 {
											unitRate = mdcFuelOilHialeah
										} else {
											if place == 10 {
												unitRate = mdcFuelOilHomestead
											} else {
												if place == 11 {
													unitRate = mdcFuelOilIndianCreek
												} else {
													if place == 12 {
														unitRate = mdcFuelOilKeyBiscayne
													} else {
														if place == 13 {
															unitRate = mdcFuelOilMedley
														} else {
															if place == 14 {
																unitRate = mdcFuelOilMiami
															} else {
																if place == 15 {
																	unitRate = mdcFuelOilMiamiGardens
																} else {
																	if place == 16 {
																		unitRate = mdcFuelOilMiamiShores
																	} else {
																		if place == 17 {
																			unitRate = mdcFuelOilMiamiSprings
																		} else {
																			if place == 18 {
																				unitRate = mdcFuelOilNorthMiami
																			} else {
																				if place == 19 {
																					unitRate = mdcFuelOilNorthMiamiBeach
																				} else {
																					if place == 20 {
																						unitRate = mdcFuelOilPalmettoBay
																					} else {
																						if place == 21 {
																							unitRate = mdcFuelOilPinecrest
																						} else {
																							if place == 22 {
																								unitRate = mdcFuelOilSunnyIslesBeach
																							} else {
																								if place == 23 {
																									unitRate = mdcFuelOilSurfside
																								} else {
																									if place == 24 {
																										unitRate = mdcFuelOilVirginiaGardens
																									} else {
																										unitRate = mdcFuelOilWestMiami
																									}
																								}
																							}
																						}
																					}
																				}
																			}
																		}
																	}
																}
															}
														}
													}
												}
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return min(halfUp(charges*unitRate, rateScale), halfUp(gallons*mdcFuelOilCap, microsPerCentHundredths))
}

// MiamiDadeUtilityTaxFuelOilPerGallon computes the public service tax on fuel oil or kerosene in the
// municipalities that reported 4 cents a gallon.
//
// Law: s. 166.231(2), Fla. Stat. (2026); Dept. of Revenue, Municipal Public Service Tax Database
// (November 24, 2026)
//
// Arguments:
//   - gallons: Gallons bought, in hundredths of a gallon (in hundredths: 12.5 is 1250)
//   - place: Municipality where the fuel oil is used (0 Doral, 1 Hialeah Gardens, 2 Miami Beach, 3 Miami Lakes, 4 Opa-Locka, 5 Sweetwater)
func MiamiDadeUtilityTaxFuelOilPerGallon(gallons, place int64) (int64, error) {
	if gallons < 0 || gallons > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeUtilityTaxFuelOilPerGallon", "gallons", gallons, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 5 {
		return 0, &RangeError{"MiamiDadeUtilityTaxFuelOilPerGallon", "place", place, 0, 5}
	}
	return miamiDadeUtilityTaxFuelOilPerGallon(gallons, place), nil
}

func miamiDadeUtilityTaxFuelOilPerGallon(gallons, place int64) int64 {
	var unitRate int64
	if place == 0 {
		unitRate = mdcFuelOilDoral
	} else {
		if place == 1 {
			unitRate = mdcFuelOilHialeahGardens
		} else {
			if place == 2 {
				unitRate = mdcFuelOilMiamiBeach
			} else {
				if place == 3 {
					unitRate = mdcFuelOilMiamiLakes
				} else {
					if place == 4 {
						unitRate = mdcFuelOilOpaLocka
					} else {
						unitRate = mdcFuelOilSweetwater
					}
				}
			}
		}
	}
	return halfUp(gallons*unitRate, microsPerCentHundredths)
}

// MiamiDadeLocalCommunicationsTax computes the local part of the tax on telephone, cable and streaming
// video service for a service address in the county: the municipality's rate plus the 0.5% that
// replaces the sales surtax. It is rounded separately from the state communications tax.
//
// Law: ss. 202.16(3), 202.19, Fla. Stat. (2026); Dept. of Revenue, TIP 25A19-02
//
// Arguments:
//   - sales: Communications charges assigned to the service address, before tax: one charge or the whole invoice (cents)
//   - place: Municipality of the service address (0 Unincorporated Miami-Dade, 1 Aventura, 2 Bal Harbour, 3 Bay Harbor Islands, 4 Biscayne Park, 5 Coral Gables, 6 Cutler Bay, 7 Doral, 8 El Portal, 9 Florida City, 10 Golden Beach, 11 Hialeah, 12 Hialeah Gardens, 13 Homestead, 14 Indian Creek, 15 Key Biscayne, 16 Medley, 17 Miami, 18 Miami Beach, 19 Miami Gardens, 20 Miami Lakes, 21 Miami Shores, 22 Miami Springs, 23 North Bay Village, 24 North Miami, 25 North Miami Beach, 26 Opa-Locka, 27 Palmetto Bay, 28 Pinecrest, 29 South Miami, 30 Sunny Isles Beach, 31 Surfside, 32 Sweetwater, 33 Virginia Gardens, 34 West Miami)
//   - service: Cross-boundary private circuit or inbound interstate calls at an address listed on a direct-pay permit? (0 Neither, 1 Private circuit, 2 Inbound calls on permit, 3 Both)
func MiamiDadeLocalCommunicationsTax(sales, place, service int64) (int64, error) {
	if sales < 0 || sales > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeLocalCommunicationsTax", "sales", sales, 0, 1_000_000_000_000}
	}
	if place < 0 || place > 34 {
		return 0, &RangeError{"MiamiDadeLocalCommunicationsTax", "place", place, 0, 34}
	}
	if service < 0 || service > 3 {
		return 0, &RangeError{"MiamiDadeLocalCommunicationsTax", "service", service, 0, 3}
	}
	return miamiDadeLocalCommunicationsTax(sales, place, service), nil
}

func miamiDadeLocalCommunicationsTax(sales, place, service int64) int64 {
	var unitRate int64
	if place == 0 {
		unitRate = mdcCommUnincorporatedMiamiDade + mdcCommSurtaxConversion
	} else {
		if place == 1 {
			unitRate = mdcCommAventura + mdcCommSurtaxConversion
		} else {
			if place == 2 {
				unitRate = mdcCommBalHarbour + mdcCommSurtaxConversion
			} else {
				if place == 3 {
					unitRate = mdcCommBayHarborIslands + mdcCommSurtaxConversion
				} else {
					if place == 4 {
						unitRate = mdcCommBiscaynePark + mdcCommSurtaxConversion
					} else {
						if place == 5 {
							unitRate = mdcCommCoralGables + mdcCommSurtaxConversion
						} else {
							if place == 6 {
								unitRate = mdcCommCutlerBay + mdcCommSurtaxConversion
							} else {
								if place == 7 {
									unitRate = mdcCommDoral + mdcCommSurtaxConversion
								} else {
									if place == 8 {
										unitRate = mdcCommElPortal + mdcCommSurtaxConversion
									} else {
										if place == 9 {
											unitRate = mdcCommFloridaCity + mdcCommSurtaxConversion
										} else {
											if place == 10 {
												unitRate = mdcCommGoldenBeach + mdcCommSurtaxConversion
											} else {
												if place == 11 {
													unitRate = mdcCommHialeah + mdcCommSurtaxConversion
												} else {
													if place == 12 {
														unitRate = mdcCommHialeahGardens + mdcCommSurtaxConversion
													} else {
														if place == 13 {
															unitRate = mdcCommHomestead + mdcCommSurtaxConversion
														} else {
															if place == 14 {
																unitRate = mdcCommIndianCreek + mdcCommSurtaxConversion
															} else {
																if place == 15 {
																	unitRate = mdcCommKeyBiscayne + mdcCommSurtaxConversion
																} else {
																	if place == 16 {
																		unitRate = mdcCommMedley + mdcCommSurtaxConversion
																	} else {
																		if place == 17 {
																			unitRate = mdcCommMiami + mdcCommSurtaxConversion
																		} else {
																			if place == 18 {
																				unitRate = mdcCommMiamiBeach + mdcCommSurtaxConversion
																			} else {
																				if place == 19 {
																					unitRate = mdcCommMiamiGardens + mdcCommSurtaxConversion
																				} else {
																					if place == 20 {
																						unitRate = mdcCommMiamiLakes + mdcCommSurtaxConversion
																					} else {
																						if place == 21 {
																							unitRate = mdcCommMiamiShores + mdcCommSurtaxConversion
																						} else {
																							if place == 22 {
																								unitRate = mdcCommMiamiSprings + mdcCommSurtaxConversion
																							} else {
																								if place == 23 {
																									unitRate = mdcCommNorthBayVillage + mdcCommSurtaxConversion
																								} else {
																									if place == 24 {
																										unitRate = mdcCommNorthMiami + mdcCommSurtaxConversion
																									} else {
																										if place == 25 {
																											unitRate = mdcCommNorthMiamiBeach + mdcCommSurtaxConversion
																										} else {
																											if place == 26 {
																												unitRate = mdcCommOpaLocka + mdcCommSurtaxConversion
																											} else {
																												if place == 27 {
																													unitRate = mdcCommPalmettoBay + mdcCommSurtaxConversion
																												} else {
																													if place == 28 {
																														unitRate = mdcCommPinecrest + mdcCommSurtaxConversion
																													} else {
																														if place == 29 {
																															unitRate = mdcCommSouthMiami + mdcCommSurtaxConversion
																														} else {
																															if place == 30 {
																																unitRate = mdcCommSunnyIslesBeach + mdcCommSurtaxConversion
																															} else {
																																if place == 31 {
																																	unitRate = mdcCommSurfside + mdcCommSurtaxConversion
																																} else {
																																	if place == 32 {
																																		unitRate = mdcCommSweetwater + mdcCommSurtaxConversion
																																	} else {
																																		if place == 33 {
																																			unitRate = mdcCommVirginiaGardens + mdcCommSurtaxConversion
																																		} else {
																																			unitRate = mdcCommWestMiami + mdcCommSurtaxConversion
																																		}
																																	}
																																}
																															}
																														}
																													}
																												}
																											}
																										}
																									}
																								}
																							}
																						}
																					}
																				}
																			}
																		}
																	}
																}
															}
														}
													}
												}
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(sales*unitRate, rateScale)
}

// MiamiDadeStormwaterFee computes the county stormwater fee of $7.50 a month for each equivalent
// residential unit (ERU). Take the number of units from the bill; the county's rule for fractions
// could not be read.
//
// Law: Miami-Dade County Implementing Order 4-87 (effective October 1, 2025)
//
// Arguments:
//   - units: Equivalent residential units on the bill, in hundredths of a unit (in hundredths: 12.5 is 1250)
//   - months: Number of months (whole number)
func MiamiDadeStormwaterFee(units, months int64) (int64, error) {
	if units < 0 || units > 1_000_000_000 {
		return 0, &RangeError{"MiamiDadeStormwaterFee", "units", units, 0, 1_000_000_000}
	}
	if months < 0 || months > 12 {
		return 0, &RangeError{"MiamiDadeStormwaterFee", "months", months, 0, 12}
	}
	return miamiDadeStormwaterFee(units, months), nil
}

func miamiDadeStormwaterFee(units, months int64) int64 {
	return halfUp(units*months*mdcStormwaterRate, 100)
}

// MiamiDadeWaterSewerConnectionCharge computes the one-time charge for new or increased water and
// sewer use, for each gallon of average daily use added. The county's table of gallons per day for
// each kind of building is not included.
//
// Law: Miami-Dade County Implementing Order 4-110 (effective October 1, 2026)
//
// Arguments:
//   - gallonsPerDay: Average daily gallons added (whole number)
//   - service: What is being connected (0 Water and sewer, 1 Water only, 2 Sewer only, 3 Sewer with a graywater system, 4 Water and sewer with a graywater system)
func MiamiDadeWaterSewerConnectionCharge(gallonsPerDay, service int64) (int64, error) {
	if gallonsPerDay < 0 || gallonsPerDay > 1_000_000_000 {
		return 0, &RangeError{"MiamiDadeWaterSewerConnectionCharge", "gallonsPerDay", gallonsPerDay, 0, 1_000_000_000}
	}
	if service < 0 || service > 4 {
		return 0, &RangeError{"MiamiDadeWaterSewerConnectionCharge", "service", service, 0, 4}
	}
	return miamiDadeWaterSewerConnectionCharge(gallonsPerDay, service), nil
}

func miamiDadeWaterSewerConnectionCharge(gallonsPerDay, service int64) int64 {
	var unitRate int64
	if service == 0 {
		unitRate = mdcWaterConnectionRate + mdcSewerConnectionRate
	} else {
		if service == 1 {
			unitRate = mdcWaterConnectionRate
		} else {
			if service == 2 {
				unitRate = mdcSewerConnectionRate
			} else {
				if service == 3 {
					unitRate = mdcSewerGraywaterConnectionRate
				} else {
					unitRate = mdcWaterConnectionRate + mdcSewerGraywaterConnectionRate
				}
			}
		}
	}
	return halfUp(gallonsPerDay*unitRate, microsPerCent)
}

// localBusinessTaxTariff computes the position of a category's tariff; 0 is the standard one ($45 or
// $75 for up to 10 employees).
func localBusinessTaxTariff(category int64) int64 {
	if category == 3 {
		return 3
	}
	if category == 4 {
		return 2
	}
	if category == 5 {
		return 8
	}
	if category == 6 {
		return 6
	}
	if category == 9 {
		return 10
	}
	if category == 12 {
		return 8
	}
	if category == 13 {
		return 8
	}
	if category == 14 {
		return 5
	}
	if category == 15 {
		return 9
	}
	if category == 16 {
		return 8
	}
	if category == 18 {
		return 5
	}
	if category == 20 {
		return 11
	}
	if category == 21 {
		return 3
	}
	if category == 22 {
		return 7
	}
	if category == 24 {
		return 9
	}
	if category == 27 {
		return 8
	}
	if category == 29 {
		return 1
	}
	if category == 30 {
		return 5
	}
	if category == 31 {
		return 3
	}
	if category == 32 {
		return 7
	}
	if category == 33 {
		return 4
	}
	if category == 34 {
		return 8
	}
	if category == 37 {
		return 8
	}
	if category == 38 {
		return 9
	}
	if category == 39 {
		return 9
	}
	if category == 40 {
		return 9
	}
	if category == 41 {
		return 10
	}
	if category == 44 {
		return 9
	}
	if category == 45 {
		return 9
	}
	if category == 48 {
		return 8
	}
	if category == 49 {
		return 5
	}
	if category == 50 {
		return 2
	}
	if category == 51 {
		return 5
	}
	if category == 52 {
		return 5
	}
	if category == 53 {
		return 8
	}
	if category == 55 {
		return 5
	}
	if category == 58 {
		return 2
	}
	if category == 60 {
		return 8
	}
	if category == 61 {
		return 9
	}
	if category == 63 {
		return 11
	}
	if category == 65 {
		return 10
	}
	if category == 66 {
		return 5
	}
	if category == 67 {
		return 9
	}
	if category == 77 {
		return 11
	}
	if category == 78 {
		return 8
	}
	if category == 79 {
		return 8
	}
	if category == 84 {
		return 8
	}
	if category == 85 {
		return 2
	}
	if category == 86 {
		return 8
	}
	if category == 87 {
		return 2
	}
	if category == 88 {
		return 5
	}
	if category == 89 {
		return 8
	}
	if category == 90 {
		return 5
	}
	return 0
}

// localBusinessTaxBase computes the first amount of a tariff, in cents.
func localBusinessTaxBase(tariff, area int64) int64 {
	if area == 0 {
		if tariff == 0 {
			return mdcLbtStandardCity
		}
		if tariff == 1 {
			return mdcLbtContractorCity
		}
		if tariff == 2 {
			return mdcLbtRoomsCity
		}
		if tariff == 3 {
			return mdcLbtDeviceCity
		}
		if tariff == 4 {
			return mdcLbtIntangibleCity
		}
		if tariff == 5 {
			return mdcLbtConsultantCity
		}
		if tariff == 6 {
			return mdcLbtAttorneyCity
		}
		if tariff == 8 {
			return mdcLbtAssistedLivingCity
		}
		if tariff == 9 {
			return mdcLbtBankCity
		}
		if tariff == 10 {
			return mdcLbtPawnbrokerCity
		}
		if tariff == 11 {
			return mdcLbtCableCity
		}
		return 0
	}
	if tariff == 0 {
		return mdcLbtStandardCounty
	}
	if tariff == 1 {
		return mdcLbtContractorCounty
	}
	if tariff == 2 {
		return mdcLbtRoomsCounty
	}
	if tariff == 3 {
		return mdcLbtDeviceCounty
	}
	if tariff == 4 {
		return mdcLbtIntangibleCounty
	}
	if tariff == 5 {
		return mdcLbtConsultantCounty
	}
	if tariff == 6 {
		return mdcLbtAttorneyCounty
	}
	if tariff == 8 {
		return mdcLbtAssistedLivingCounty
	}
	if tariff == 9 {
		return mdcLbtBankCounty
	}
	if tariff == 10 {
		return mdcLbtPawnbrokerCounty
	}
	if tariff == 11 {
		return mdcLbtCableCounty
	}
	return 0
}

// localBusinessTaxExtra computes the amount for each unit beyond the included ones, in cents.
func localBusinessTaxExtra(tariff, area int64) int64 {
	if area == 0 {
		if tariff == 0 {
			return mdcLbtStandardExtraCity
		}
		if tariff == 1 {
			return mdcLbtContractorExtraCity
		}
		if tariff == 2 {
			return mdcLbtRoomsExtraCity
		}
		if tariff == 3 {
			return mdcLbtDeviceExtraCity
		}
		if tariff == 4 {
			return mdcLbtIntangibleExtraCity
		}
		if tariff == 7 {
			return mdcLbtShipCity
		}
		return 0
	}
	if tariff == 0 {
		return mdcLbtStandardExtraCounty
	}
	if tariff == 1 {
		return mdcLbtContractorExtraCounty
	}
	if tariff == 2 {
		return mdcLbtRoomsExtraCounty
	}
	if tariff == 3 {
		return mdcLbtDeviceExtraCounty
	}
	if tariff == 4 {
		return mdcLbtIntangibleExtraCounty
	}
	if tariff == 7 {
		return mdcLbtShipCounty
	}
	return 0
}

// localBusinessTaxIncluded computes the number to subtract from the count before charging supplements.
// Dealers enter additional employees directly.
func localBusinessTaxIncluded(tariff int64) int64 {
	if tariff == 0 {
		return mdcLbtStandardIncluded
	}
	if tariff == 1 {
		return mdcLbtContractorIncluded
	}
	if tariff == 2 {
		return mdcLbtRoomsIncluded
	}
	if tariff == 3 {
		return mdcLbtDeviceIncluded
	}
	return 0
}

// LocalBusinessTax computes the yearly county business tax, with a supplement for each unit beyond
// those included. The fees come from Appendix E of a February 2012 draft report for Miami-Dade County
// Citizens’ Independent Transportation Trust. Confirm the amount with the county.
//
// Law: Current Business Fees, Appendix E of the February 2012 draft transit study prepared for
// Miami-Dade County Citizens’ Independent Transportation Trust; Miami-Dade County Code ch. 8A
//
// Arguments:
//   - category: One business classification at one Miami-Dade location (0 Administrative Office/Operation Center, 1 Adult Day Care Facility, 2 Advertising Space Rental, 3 Amusement Facility / Device (non coin), 4 Apartments / Hotel / Motel / Boarding Home, 5 Assisted Living Facility, 6 Attorney, 7 Attorney Branch Office, 8 Auctioneering Service, 9 Auditorium / Playhouse / Stadium, 10 Auto / Truck / Van Sales, 11 Auto / Truck / Van Service, 12 Auto Tag Branch, 13 Bail Bonds Business, 14 Automated Teller Machine, 15 Bank/Savings/Trust Co., 16 Banking Facility, 17 Barber / Beauty Shop / Service, 18 Blood Bank, 19 Body / Paint / Repair Shop, 20 Cable TV Franchise, 21 Carnival / Circus (sponsored), 22 Carnival / Circus (not sponsored) - per day, 23 Catering Service, 24 Cemetery / Crematories, 25 Child Day Care Facility, 26 Cleaner / Laundry / Alterations, 27 Clinic / Medical Center / Dialysis, 28 Collection / Credit Service, 29 Contractors / Construction Industry, 30 Consultant, 31 Courier Drop Box, 32 Cruise Line / Dinner Cruise - per ship, 33 Dealer in Intangible Personal Property (confirmed additional employees only), 34 Dealer Used Motor Vehicle Parts, 35 Educational / Training Institution, 36 Electrolysis Service, 37 Employee Leasing Service, 38 Farmers Market, 39 Film Industry, 40 Flea Market, 41 Fortune Teller, 42 Funeral Home, 43 Guard Patrol Agency, 44 Hall for Hire, 45 Health / Dental (Prepaid) Maintenance Organization, 46 Health Testing - Invasive, 47 Health Testing - Non Invasive, 48 Home Health Care Agency, 49 Home Health Care Provider, 50 Hospital / Emergency Room, 51 Ice Cream Vendor, 52 Insurance Adjuster, 53 Junk Dealer / Junk Yard, 54 Locksmith Service, 55 Lunch Wagon / Truck, 56 Manufacturing, 57 Massage Establishment, 58 Mobile Home Park, 59 Moving / Storage (Local), 60 Multiple Service Business, 61 Nursing / Convalescent Home, 62 Packing / Processing (Farm Products), 63 Pari-Mutuel Wagering, 64 Passenger Transportation Service, 65 Pawnbroker, 66 Peddler, 67 Permanent Exhibit / Admission Facility, 68 Pest Control Service, 69 Pharmacy Retail, 70 Physical / Occupational Therapy Ctr, 71 Prescription Drug Wholesaler, 72 Private Investigative Agency, 73 Professional Assn./ Branch Office, 74 Repossessing Service, 75 Sales (Non-Retail), 76 Sales (Retail), 77 Satellite TV, 78 Scrap Metal Processing, 79 Self Storage, 80 Service Industry, 81 Slaughter House, 82 Tangible Property Dealer, 83 Tattoo Studio, 84 Temporary Employment Agency, 85 Time Share Property, 86 Title Insurance / Abstract Co., 87 Towing Truck, 88 Traveling Junk Dealer, 89 Used Motor Vehicle Parts Dealer, 90 Veterinary Clinic)
//   - area: Where the business is (0 Inside a municipality, 1 Unincorporated area)
//   - units: Peak employees during the tax year, trucks, days or ships. Enter 1 for flat fees, lodging, mobile home parks and dealers in intangible property (whole number)
//   - roomsOrSpaces: Apartments, hotels, motels, boarding homes, mobile home parks or time shares only. The schedule starts at 5 units or spaces. Enter 5 for other categories (whole number)
//   - additionalEmployees: Dealers in intangible property only. How many additional employees did the county confirm are chargeable? The schedule gives no threshold. Enter 0 for other categories (whole number)
func LocalBusinessTax(category, area, units, roomsOrSpaces, additionalEmployees int64) (int64, error) {
	if category < 0 || category > 90 {
		return 0, &RangeError{"LocalBusinessTax", "category", category, 0, 90}
	}
	if area < 0 || area > 1 {
		return 0, &RangeError{"LocalBusinessTax", "area", area, 0, 1}
	}
	if units < 1 || units > 1_000_000 {
		return 0, &RangeError{"LocalBusinessTax", "units", units, 1, 1_000_000}
	}
	if roomsOrSpaces < 5 || roomsOrSpaces > 1_000_000 {
		return 0, &RangeError{"LocalBusinessTax", "roomsOrSpaces", roomsOrSpaces, 5, 1_000_000}
	}
	if additionalEmployees < 0 || additionalEmployees > 1_000_000 {
		return 0, &RangeError{"LocalBusinessTax", "additionalEmployees", additionalEmployees, 0, 1_000_000}
	}
	return localBusinessTax(category, area, units, roomsOrSpaces, additionalEmployees), nil
}

func localBusinessTax(category, area, units, roomsOrSpaces, additionalEmployees int64) int64 {
	tariff := localBusinessTaxTariff(category)
	var size int64
	if category == 33 {
		size = additionalEmployees
	} else {
		if category == 4 {
			size = roomsOrSpaces
		} else {
			if category == 58 {
				size = roomsOrSpaces
			} else {
				if category == 85 {
					size = roomsOrSpaces
				} else {
					size = units
				}
			}
		}
	}
	return localBusinessTaxBase(tariff, area) + max(0, size-localBusinessTaxIncluded(tariff))*localBusinessTaxExtra(tariff, area)
}

// LocalBusinessTaxEatingPlace computes the yearly county business tax of a restaurant or other eating
// place, by number of seats. The fees come from Appendix E of a February 2012 draft report for
// Miami-Dade County Citizens’ Independent Transportation Trust. Confirm the amount with the county.
//
// Law: Current Business Fees, Appendix E of the February 2012 draft transit study prepared for
// Miami-Dade County Citizens’ Independent Transportation Trust; Miami-Dade County Code ch. 8A
//
// Arguments:
//   - seats: Number of seats (whole number)
//   - area: Where the business is (0 Inside a municipality, 1 Unincorporated area)
func LocalBusinessTaxEatingPlace(seats, area int64) (int64, error) {
	if seats < 1 || seats > 1_000_000 {
		return 0, &RangeError{"LocalBusinessTaxEatingPlace", "seats", seats, 1, 1_000_000}
	}
	if area < 0 || area > 1 {
		return 0, &RangeError{"LocalBusinessTaxEatingPlace", "area", area, 0, 1}
	}
	return localBusinessTaxEatingPlace(seats, area), nil
}

func localBusinessTaxEatingPlace(seats, area int64) int64 {
	if area == 0 {
		if mdcLbtSeats4Start <= seats {
			return mdcLbtSeats4City
		}
		if mdcLbtSeats3Start <= seats {
			return mdcLbtSeats3City
		}
		if mdcLbtSeats2Start <= seats {
			return mdcLbtSeats2City
		}
		return mdcLbtSeats1City
	}
	if mdcLbtSeats4Start <= seats {
		return mdcLbtSeats4County
	}
	if mdcLbtSeats3Start <= seats {
		return mdcLbtSeats3County
	}
	if mdcLbtSeats2Start <= seats {
		return mdcLbtSeats2County
	}
	return mdcLbtSeats1County
}

// LocalBusinessTaxParking computes the yearly county business tax of a parking facility, by number of
// spaces. The fees come from Appendix E of a February 2012 draft report for Miami-Dade County
// Citizens’ Independent Transportation Trust. Confirm the amount with the county.
//
// Law: Current Business Fees, Appendix E of the February 2012 draft transit study prepared for
// Miami-Dade County Citizens’ Independent Transportation Trust; Miami-Dade County Code ch. 8A
//
// Arguments:
//   - spaces: Number of spaces (whole number)
//   - area: Where the business is (0 Inside a municipality, 1 Unincorporated area)
func LocalBusinessTaxParking(spaces, area int64) (int64, error) {
	if spaces < 1 || spaces > 1_000_000 {
		return 0, &RangeError{"LocalBusinessTaxParking", "spaces", spaces, 1, 1_000_000}
	}
	if area < 0 || area > 1 {
		return 0, &RangeError{"LocalBusinessTaxParking", "area", area, 0, 1}
	}
	return localBusinessTaxParking(spaces, area), nil
}

func localBusinessTaxParking(spaces, area int64) int64 {
	if area == 0 {
		if mdcLbtSpaces4Start <= spaces {
			return mdcLbtSpaces4City
		}
		if mdcLbtSpaces3Start <= spaces {
			return mdcLbtSpaces3City
		}
		if mdcLbtSpaces2Start <= spaces {
			return mdcLbtSpaces2City
		}
		return mdcLbtSpaces1City
	}
	if mdcLbtSpaces4Start <= spaces {
		return mdcLbtSpaces4County
	}
	if mdcLbtSpaces3Start <= spaces {
		return mdcLbtSpaces3County
	}
	if mdcLbtSpaces2Start <= spaces {
		return mdcLbtSpaces2County
	}
	return mdcLbtSpaces1County
}

// LocalBusinessTaxOfficeSpace computes the yearly county business tax on commercial, industrial or
// office space, by total square feet. The fees come from Appendix E of a February 2012 draft report
// for Miami-Dade County Citizens’ Independent Transportation Trust. Confirm the amount with the
// county.
//
// Law: Current Business Fees, Appendix E of the February 2012 draft transit study prepared for
// Miami-Dade County Citizens’ Independent Transportation Trust; Miami-Dade County Code ch. 8A
//
// Arguments:
//   - squareFeet: Number of squareFeet (whole number)
//   - area: Where the business is (0 Inside a municipality, 1 Unincorporated area)
func LocalBusinessTaxOfficeSpace(squareFeet, area int64) (int64, error) {
	if squareFeet < 1 || squareFeet > 1_000_000_000 {
		return 0, &RangeError{"LocalBusinessTaxOfficeSpace", "squareFeet", squareFeet, 1, 1_000_000_000}
	}
	if area < 0 || area > 1 {
		return 0, &RangeError{"LocalBusinessTaxOfficeSpace", "area", area, 0, 1}
	}
	return localBusinessTaxOfficeSpace(squareFeet, area), nil
}

func localBusinessTaxOfficeSpace(squareFeet, area int64) int64 {
	if area == 0 {
		if mdcLbtOffice2Start <= squareFeet {
			return mdcLbtOffice2City
		}
		return mdcLbtOffice1City
	}
	if mdcLbtOffice2Start <= squareFeet {
		return mdcLbtOffice2County
	}
	return mdcLbtOffice1County
}

// LocalBusinessTaxLatePenalty computes the penalty for renewing a business tax receipt late: 10% of
// the tax in October and 5% more for each later month, at most 25%. It applies to county and municipal
// receipts.
//
// Law: s. 205.053(1), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Business tax due for renewal (cents)
//   - month: 0 if on time (September 30 or the next working day after a weekend or holiday), otherwise 1 for October, 2 for November and so on (whole number)
func LocalBusinessTaxLatePenalty(tax, month int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"LocalBusinessTaxLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if month < 0 || month > 120 {
		return 0, &RangeError{"LocalBusinessTaxLatePenalty", "month", month, 0, 120}
	}
	return localBusinessTaxLatePenalty(tax, month), nil
}

func localBusinessTaxLatePenalty(tax, month int64) int64 {
	if month == 0 {
		return 0
	}
	return halfUp(tax*min(mdcLbtLateOctober+max(0, month-1)*mdcLbtLateMonthly, mdcLbtLateCeiling), rateScale)
}

// LocalBusinessTaxNoReceiptPenalty computes the 25% penalty for starting business without a receipt.
//
// Law: s. 205.053(2), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Business tax due (cents)
func LocalBusinessTaxNoReceiptPenalty(tax int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"LocalBusinessTaxNoReceiptPenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	return localBusinessTaxNoReceiptPenalty(tax), nil
}

func localBusinessTaxNoReceiptPenalty(tax int64) int64 {
	return halfUp(tax*mdcLbtNoReceiptRate, rateScale)
}

// LocalBusinessTaxTransferFee computes the county transfer charge subject to the statutory minimum and
// maximum.
//
// Law: s. 205.033(2), (3), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Annual business tax on the receipt (cents)
//   - localFee: Locally authorized fee before statutory limits (cents)
func LocalBusinessTaxTransferFee(tax, localFee int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"LocalBusinessTaxTransferFee", "tax", tax, 0, 1_000_000_000_000}
	}
	if localFee < 0 || localFee > 1_000_000_000_000 {
		return 0, &RangeError{"LocalBusinessTaxTransferFee", "localFee", localFee, 0, 1_000_000_000_000}
	}
	return localBusinessTaxTransferFee(tax, localFee), nil
}

func localBusinessTaxTransferFee(tax, localFee int64) int64 {
	return max(mdcLbtTransferLeast, min(localFee, min(mdcLbtTransferMost, halfUp(tax*mdcLbtTransferRate, rateScale))))
}

// MiamiDadeSalesTaxCountyPart computes the county's 1% surtax in the tax on one sale: tax collected
// less the state's 6% part. The single-item limit caps the surtax base at $5,000.
//
// Law: ss. 212.05, 212.054, 212.055, 212.12(10), Fla. Stat. (2026); Form DR-15DSS (2026)
//
// Arguments:
//   - price: Taxable sales price of the item, service or rental (cents)
//   - singleItem: Is this a single item of tangible property, or items sold together that are normally sold in bulk or form one working unit? (0 No, 1 Yes)
//
// Applies only if:
//   - The sales record is for a general-rate retail sale, outside electricity, new mobile homes and coin-operated amusement machines. (Fla. Stat. § 212.05(1)(a)1.a.)
func MiamiDadeSalesTaxCountyPart(price, singleItem int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeSalesTaxCountyPart", "price", price, 0, 1_000_000_000_000}
	}
	if singleItem < 0 || singleItem > 1 {
		return 0, &RangeError{"MiamiDadeSalesTaxCountyPart", "singleItem", singleItem, 0, 1}
	}
	return miamiDadeSalesTaxCountyPart(price, singleItem), nil
}

func miamiDadeSalesTaxCountyPart(price, singleItem int64) int64 {
	return miamiDadeSalesTax(price, singleItem) - floridaSalesTaxStatePart(price)
}

// MiamiDadeBoatTax computes state sales tax and the county's 1% surtax on one boat sold in Miami-Dade.
// The surtax stops at $5,000 of the price and the whole tax at $18,000.
//
// Law: ss. 212.05(5), 212.05(1)(a), 212.054(2)(b)1., Fla. Stat. (2026)
//
// Arguments:
//   - price: Taxable price including any qualifying trailer (cents)
func MiamiDadeBoatTax(price int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeBoatTax", "price", price, 0, 1_000_000_000_000}
	}
	return miamiDadeBoatTax(price), nil
}

func miamiDadeBoatTax(price int64) int64 {
	return floridaBoatTax(price, mdcSalesSurtaxRate, 0)
}

// HomelessTaxOnSale computes the county's 1% tax on a sale of food and drink by a place licensed to
// serve alcohol on the premises, other than a hotel or motel. An older place owes it if last calendar
// year's gross revenue was above $400,000, a new one always in its first 45 days, and after that if
// its projected yearly revenue is above $400,000. Never due from a veterans' organization or in a
// resort-tax city.
//
// Law: s. 212.0306(1)(b), (2), Fla. Stat. (2026)
//
// Arguments:
//   - sales: Taxable sales of food and drink, before taxes (cents)
//   - opened: How long the place has been open on the day of the sale. Choose "New" also if it opened fewer than 45 days before the end of last year (0 Open since last year or longer, 1 In its first 45 days, 2 New and past its first 45 days)
//   - lastYearRevenue: Gross revenue of the establishment in the previous calendar year, for a place open since then (cents)
//   - first45Days: Gross revenue of the first 45 days of business, for a new place that is past them (cents)
//   - veterans: Is the seller a veterans' organization? (0 No, 1 Yes)
//   - place: Where the property is (0 Elsewhere in the county, 1 Miami Beach, 2 Bal Harbour, 3 Surfside)
//
// Applies only if:
//   - The food or drink is not alcohol sold by the package to be drunk elsewhere (s. 212.0306(1)(b), Fla. Stat. (2026))
//   - In January, the revenue entered is that of the year before last, because a new status starts on February 1 (s. 212.0306(2)(a)2., Fla. Stat. (2026))
func HomelessTaxOnSale(sales, opened, lastYearRevenue, first45Days, veterans, place int64) (int64, error) {
	if sales < 0 || sales > 1_000_000_000_000 {
		return 0, &RangeError{"HomelessTaxOnSale", "sales", sales, 0, 1_000_000_000_000}
	}
	if opened < 0 || opened > 2 {
		return 0, &RangeError{"HomelessTaxOnSale", "opened", opened, 0, 2}
	}
	if lastYearRevenue < 0 || lastYearRevenue > 1_000_000_000_000 {
		return 0, &RangeError{"HomelessTaxOnSale", "lastYearRevenue", lastYearRevenue, 0, 1_000_000_000_000}
	}
	if first45Days < 0 || first45Days > 1_000_000_000_000 {
		return 0, &RangeError{"HomelessTaxOnSale", "first45Days", first45Days, 0, 1_000_000_000_000}
	}
	if veterans < 0 || veterans > 1 {
		return 0, &RangeError{"HomelessTaxOnSale", "veterans", veterans, 0, 1}
	}
	if place < 0 || place > 3 {
		return 0, &RangeError{"HomelessTaxOnSale", "place", place, 0, 3}
	}
	return homelessTaxOnSale(sales, opened, lastYearRevenue, first45Days, veterans, place), nil
}

func homelessTaxOnSale(sales, opened, lastYearRevenue, first45Days, veterans, place int64) int64 {
	if veterans == 1 {
		return 0
	}
	if opened == 0 {
		return homelessDomesticViolenceTax(sales, lastYearRevenue, place, 0)
	}
	if place == 0 {
		if opened == 1 {
			return halfUp(sales*mdcHomelessTaxRate, rateScale)
		}
		if homelessTaxNewBusinessMustContinue(first45Days) == 1 {
			return halfUp(sales*mdcHomelessTaxRate, rateScale)
		}
		return 0
	}
	return 0
}

// SurtaxedPartOfItem computes the first $5,000 of the price of one item of tangible property. The
// county surtax does not reach the rest.
//
// Law: s. 212.054(2)(b)1., Fla. Stat. (2026)
//
// Arguments:
//   - price: Taxable price of one item (cents)
//
// Applies only if:
//   - Things that are normally sold in bulk, or that form one working unit, and are sold together to one buyer were entered as one item (s. 212.054(2)(b)1.a., Fla. Stat. (2026))
func SurtaxedPartOfItem(price int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"SurtaxedPartOfItem", "price", price, 0, 1_000_000_000_000}
	}
	return surtaxedPartOfItem(price), nil
}

func surtaxedPartOfItem(price int64) int64 {
	return min(price, flSurtaxItemLimit)
}

// MiamiDadeSalesTaxInvoice computes state sales tax of 6% on everything on one invoice plus
// Miami-Dade's 1% surtax on the part that the surtax reaches, rounded once. The $5,000 limit counts
// for each item, so the surtaxed parts are added up item by item (SurtaxedPartOfItem).
//
// Law: ss. 212.05, 212.054, 212.055, 212.12(10), Fla. Stat. (2026); Form DR-15DSS (2026)
//
// Arguments:
//   - price: Taxable price of everything on the invoice (cents)
//   - surtaxed: The part of it that the surtax reaches: at most $5,000 of each item, and services, rentals and admissions in full (cents)
//
// Applies only if:
//   - The sales record is for a general-rate retail sale, outside electricity, new mobile homes and coin-operated amusement machines. (Fla. Stat. § 212.05(1)(a)1.a.)
func MiamiDadeSalesTaxInvoice(price, surtaxed int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeSalesTaxInvoice", "price", price, 0, 1_000_000_000_000}
	}
	if surtaxed < 0 || surtaxed > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeSalesTaxInvoice", "surtaxed", surtaxed, 0, 1_000_000_000_000}
	}
	return miamiDadeSalesTaxInvoice(price, surtaxed), nil
}

func miamiDadeSalesTaxInvoice(price, surtaxed int64) int64 {
	return halfUp(price*flSalesTaxRate+min(surtaxed, price)*mdcSalesSurtaxRate, rateScale)
}

// MiamiDadeSalesTaxInvoiceCountyPart computes the county's 1% surtax in the tax on one invoice: tax
// collected less the state's 6% part. It reaches at most $5,000 of each item of tangible property.
//
// Law: ss. 212.05, 212.054, 212.055, 212.12(10), Fla. Stat. (2026); Form DR-15DSS (2026)
//
// Arguments:
//   - price: Taxable price of everything on the invoice (cents)
//   - surtaxed: The part of it that the surtax reaches: at most $5,000 of each item, and services, rentals and admissions in full (cents)
//
// Applies only if:
//   - The sales record is for a general-rate retail sale, outside electricity, new mobile homes and coin-operated amusement machines. (Fla. Stat. § 212.05(1)(a)1.a.)
func MiamiDadeSalesTaxInvoiceCountyPart(price, surtaxed int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeSalesTaxInvoiceCountyPart", "price", price, 0, 1_000_000_000_000}
	}
	if surtaxed < 0 || surtaxed > 1_000_000_000_000 {
		return 0, &RangeError{"MiamiDadeSalesTaxInvoiceCountyPart", "surtaxed", surtaxed, 0, 1_000_000_000_000}
	}
	return miamiDadeSalesTaxInvoiceCountyPart(price, surtaxed), nil
}

func miamiDadeSalesTaxInvoiceCountyPart(price, surtaxed int64) int64 {
	return miamiDadeSalesTaxInvoice(price, surtaxed) - floridaSalesTaxStatePart(price)
}
