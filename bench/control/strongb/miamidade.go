package strongb

// MiamiDadeLodgingTaxes adds the county taxes on short-term rent, each rounded separately: tourist development 2% and
// professional sports 1% (not in Miami Beach, Bal Harbour or Surfside), and convention development 3% (not in Bal Harbour or
// Surfside). place: 0 elsewhere, 1 Miami Beach, 2 Bal Harbour or Surfside. City resort taxes and state tax are not included.
func MiamiDadeLodgingTaxes(rent int64, place int) int64 {
	tourist, sports, convention := divHalfUp(rent*2, 100), divHalfUp(rent, 100), divHalfUp(rent*3, 100)
	switch place {
	case placeElsewhere:
		return tourist + sports + convention
	case placeMiamiBeach:
		return convention
	default:
		return 0
	}
}

// levy is one column of the Property Appraiser's 2026 Adopted Millage Rates chart, in ten-thousandths of a mill.
type levy struct {
	name string
	rate int64
}

// unincorporatedLevies is the row for code 3000 (unincorporated county). The printed total is 16.8983 mills.
var unincorporatedLevies = []levy{
	{"unincorporated municipal service area", 19090},
	{"school operating", 54990},
	{"school voted", 10000},
	{"school debt service", 1240},
	{"South Florida Water Management District", 948},
	{"Everglades project", 327},
	{"Okeechobee Basin", 1026},
	{"Florida Inland Navigation District", 270},
	{"county operating", 45740},
	{"county debt service", 3937},
	{"fire and rescue", 23965},
	{"library", 2812},
	{"Children's Trust", 4638},
}

// PropertyTaxUnincorporated is the 2026 tax for millage code 3000. Each of the 13 levies is rounded to the cent, then added.
func PropertyTaxUnincorporated(taxableValue int64) int64 {
	var total int64
	for _, l := range unincorporatedLevies {
		total += divHalfUp(taxableValue*l.rate, 10_000_000)
	}
	return total
}
