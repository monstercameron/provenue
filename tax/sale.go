package tax

import (
	"fmt"
	"strings"

	"github.com/monstercameron/provenue/kernel"
)

const (
	formSales   = "Form DR-15"
	dueSales    = "The 20th of the month after the sale"
	formTourist = "County tourist and convention development tax return"
	formResort  = "City resort tax return"
	dueSurfside = "The 30th of the month after the sale"
)

// index is the position of a place in the kernel's list.
func (p Place) index() (int64, error) {
	switch p {
	case Elsewhere, "":
		return 0, nil
	case MiamiBeach:
		return 1, nil
	case BalHarbour:
		return 2, nil
	case Surfside:
		return 3, nil
	}
	return 0, fmt.Errorf("tax: unknown place %q", p)
}

func collected(name string, gov Government, form, due, note string) entry {
	return entry{name: name, gov: gov, by: Customer, form: form, due: due, note: note}
}

// salesTax adds the state and county parts of the sales tax. The two parts always add up to the tax on the receipt.
func (b *book) salesTax(what string, price Money, oneItem bool) {
	b.add(collected("Florida sales tax"+what, Florida, formSales, dueSales, ""), "FloridaSalesTaxStatePart", int64(price))
	b.add(collected("Miami-Dade sales surtax"+what, MiamiDade, formSales, dueSales, "Collected by the state on the same return."),
		"MiamiDadeSalesTaxCountyPart", int64(price), flag(oneItem))
}

// addNonzero records a line only when tax is due. It is used where a list of taxes of other places would only distract.
func (b *book) addNonzero(e entry, rule string, args ...int64) {
	n := len(b.lines)
	if b.add(e, rule, args...) == 0 && b.err == nil {
		b.lines = b.lines[:n]
	}
}

// roomTaxes adds the county and city taxes on lodging.
func (b *book) roomTaxes(rent Money, place int64) {
	r := int64(rent)
	b.addNonzero(collected("Tourist development tax", MiamiDade, formTourist, dueSales, ""), "TouristDevelopmentTax", r, place)
	b.addNonzero(collected("Professional sports facility tax", MiamiDade, formTourist, dueSales, ""), "ProfessionalSportsTax", r, place)
	b.addNonzero(collected("Convention development tax", MiamiDade, formTourist, dueSales, ""), "ConventionDevelopmentTax", r, place)
	switch place {
	case 1:
		b.add(collected("Miami Beach resort tax on rooms", MiamiDade, formResort, dueSales, ""), "MiamiBeachResortTaxRooms", r)
	case 2:
		b.add(collected("Bal Harbour resort tax on rooms", MiamiDade, formResort, dueSales, ""), "BalHarbourResortTaxRooms", r)
	case 3:
		b.add(collected("Surfside resort tax on rooms", MiamiDade, formResort, dueSurfside, ""), "SurfsideResortTaxRooms", r)
	}
}

// foodTaxes adds the county and city taxes on prepared food and drinks. A hotel pays the hotel tax; any other place that serves alcohol pays the
// homeless and domestic violence tax once its revenue is high enough.
func (b *book) foodTaxes(sales Money, place int64, inHotel, alcohol bool, lastYear Money) {
	s := int64(sales)
	switch {
	case inHotel:
		b.addNonzero(collected("Hotel food and drink tax", MiamiDade, formTourist, dueSales, ""), "HotelFoodBeverageTax", s, place)
	case alcohol:
		b.addNonzero(collected("Homeless and domestic violence tax", MiamiDade, formTourist, dueSales,
			"Due because the place serves alcohol and had more than $400,000 in revenue last year."), "HomelessDomesticViolenceTax", s, int64(lastYear), place)
	}
	switch place {
	case 1:
		b.add(collected("Miami Beach resort tax on food and drink", MiamiDade, formResort, dueSales, ""), "MiamiBeachResortTaxFood", s)
	case 2:
		b.add(collected("Bal Harbour resort tax on food and drink", MiamiDade, formResort, dueSales, ""), "BalHarbourResortTaxFood", s)
	case 3:
		b.add(collected("Surfside resort tax on food and drink", MiamiDade, formResort, dueSurfside, ""), "SurfsideResortTaxFood", s)
	}
}

// ComputeSale works out the taxes to add to one sale in Miami-Dade County.
func ComputeSale(in SaleInput) (Sale, error) {
	place, err := in.Place.index()
	if err != nil {
		return Sale{}, err
	}
	if in.Price < 0 {
		return Sale{}, fmt.Errorf("tax: the price cannot be negative")
	}
	var b book
	if !in.Exempt {
		switch in.Kind {
		case Goods, Service:
			b.salesTax("", in.Price, in.Kind == Goods)
		case Boat:
			b.add(collected("Florida and Miami-Dade tax on a boat", Florida, formSales, dueSales, "The tax on one boat, with the county surtax, stops at $18,000."),
				"MiamiDadeBoatTax", int64(in.Price))
		case Room:
			b.salesTax("", in.Price, false)
			b.roomTaxes(in.Price, place)
		case Food:
			b.salesTax("", in.Price, false)
			b.foodTaxes(in.Price, place, in.InHotel, in.ServesAlcohol, in.RevenueLastYear)
		default:
			return Sale{}, fmt.Errorf("tax: unknown kind of sale %q", in.Kind)
		}
	}
	out := Sale{Price: in.Price, Lines: b.lines, Tax: b.total(func(Line) bool { return true })}
	if b.err == nil {
		out.Total, b.err = Sum(out.Price, out.Tax)
	}
	out.CashTotal = Money(b.call("FloridaCashTotal", int64(out.Total)))
	if b.err != nil {
		return Sale{}, b.err
	}
	return out, nil
}

// ComputeClosing works out the taxes when real property in Miami-Dade County changes hands.
func ComputeClosing(in ClosingInput) (Closing, error) {
	var b book
	at := func(name string, gov Government, by Party, form string) entry {
		return entry{name: name, gov: gov, by: by, form: form, due: "When the document is recorded"}
	}
	b.add(at("State stamp tax on the deed", Florida, Business, "Form DR-219"), "MiamiDadeDeedStateTax", int64(in.Price))
	if !in.SingleFamily {
		b.add(at("County surtax on the deed", MiamiDade, Business, "Form DR-219"), "MiamiDadeDeedSurtax", int64(in.Price))
	}
	if in.Mortgage != 0 {
		b.add(at("Stamp tax on the mortgage", Florida, Business, "None; the county clerk collects it"), "FloridaMortgageStampTax", int64(in.Mortgage))
		b.add(at("Intangible tax on the mortgage", Florida, Business, "None; the county clerk collects it"), "FloridaIntangibleTax", int64(in.Mortgage))
	}
	if in.ForeignSeller {
		b.add(entry{name: "Withheld from the foreign seller", gov: Federal, by: Seller, form: "Forms 8288 and 8288-A", due: "The 20th day after the transfer",
			note: "The buyer keeps this part of the price and pays it to the IRS. It is an advance on the seller's own tax."},
			"ForeignSellerWithholding", int64(in.Price), flag(in.BuyerWillLiveThere))
	}
	out := Closing{Lines: b.lines}
	out.Withheld = b.total(func(l Line) bool { return l.PaidBy == Seller })
	out.Total = b.total(func(l Line) bool { return l.PaidBy != Seller })
	if b.err != nil {
		return Closing{}, b.err
	}
	return out, nil
}

// Areas lists the rows of the Property Appraiser's 2026 millage chart, in the order used by YearInput.Area.
func Areas() []string {
	r, ok := kernel.Lookup("PropertyTaxCity2026")
	if !ok {
		return nil
	}
	for _, in := range r.Inputs {
		if labels, ok := strings.CutPrefix(in.Unit, "choice:"); ok {
			return strings.Split(labels, ",")
		}
	}
	return nil
}
