package stronga

// Places that decide which county lodging taxes apply.
const (
	placeElsewhere            = 0
	placeMiamiBeach           = 1
	placeBalHarbourOrSurfside = 2
)

// MiamiDadeLodgingTaxes returns the county taxes on a transient rental: tourist
// development 2%, professional sports 1% and convention development 3%, each
// rounded separately. Miami Beach has only the convention tax; Bal Harbour and
// Surfside have none. State tax, the sales surtax and city resort taxes are not
// included.
func MiamiDadeLodgingTaxes(rent int64, place int) int64 {
	tourist := mulDivHalfUp(rent, 2, 100)
	sports := mulDivHalfUp(rent, 1, 100)
	convention := mulDivHalfUp(rent, 3, 100)
	switch place {
	case placeMiamiBeach:
		return convention
	case placeBalHarbourOrSurfside:
		return 0
	default: // placeElsewhere
		return tourist + sports + convention
	}
}

// unincorporatedMillage is the 2026 adopted millage for code 3000, in
// ten-thousandths of a mill (Miami-Dade Property Appraiser, 2026 Adopted Millage
// Rates). The rows add up to the printed total, 16.8983 mills.
var unincorporatedMillage = [...]struct {
	authority string
	rate      int64
}{
	{"unincorporated municipal service area", 1_9090},
	{"school operating", 5_4990},
	{"school voted operating", 1_0000},
	{"school debt", 1240},
	{"South Florida Water Management District", 948},
	{"Everglades construction project", 327},
	{"Okeechobee basin", 1026},
	{"Florida Inland Navigation District", 270},
	{"county operating", 4_5740},
	{"county debt", 3937},
	{"fire rescue", 2_3965},
	{"library", 2812},
	{"Children's Trust", 4638},
}

// PropertyTaxUnincorporated returns the 2026 ad valorem tax on property in
// unincorporated Miami-Dade (millage code 3000), each authority rounded to the
// cent separately and the same taxable value used for all.
func PropertyTaxUnincorporated(taxableValue int64) int64 {
	var total int64
	for _, m := range unincorporatedMillage {
		total += mulDivHalfUp(taxableValue, m.rate, 10_000*1000)
	}
	return total
}
