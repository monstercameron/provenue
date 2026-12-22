package tax

import (
	"strings"

	"github.com/monstercameron/provenue/kernel"
)

// ComputeSale works out the taxes to add to one sale in Miami-Dade County.
func ComputeSale(in SaleInput) (Sale, error) {
	kind, err := choice("kind of sale", in.Kind, Goods, Service, Room, Food, Boat)
	if err != nil {
		return Sale{}, err
	}
	place, err := in.Place.zone(kernel.SalePlaceNotStated)
	if err != nil {
		return Sale{}, err
	}
	a, err := kernel.SalePlan{Kind: kind, Price: int64(in.Price), Place: place, Exempt: flag(in.Exempt), InHotel: flag(in.InHotel), ServesAlcohol: flag(in.ServesAlcohol),
		RevenueLastYear: int64(in.RevenueLastYear), FoodPeriod: in.FoodPeriod}.Run()
	if err != nil {
		return Sale{}, readable(err)
	}
	return Sale{Price: in.Price, Lines: linesOf(a.Answer), Tax: Money(a.Tax), Total: Money(a.Total), CashTotal: Money(a.CashTotal)}, nil
}

// ComputeClosing works out the taxes when real property in Miami-Dade County changes hands.
func ComputeClosing(in ClosingInput) (Closing, error) {
	a, err := kernel.ClosingPlan{Price: int64(in.Price), Mortgage: int64(in.Mortgage), SingleFamily: flag(in.SingleFamily), ForeignSeller: flag(in.ForeignSeller),
		BuyerWillLiveThere: flag(in.BuyerWillLiveThere)}.Run()
	if err != nil {
		return Closing{}, err
	}
	return Closing{Lines: linesOf(a.Answer), Total: Money(a.Total), Withheld: Money(a.Withheld)}, nil
}

// ComputePropertyBill works out one year's property tax bill for a taxable value in one of the Areas.
func ComputePropertyBill(value Money, area string) (PropertyBill, error) {
	row, err := areaRow(area, kernel.PropertyBillAreaNotStated)
	if err != nil {
		return PropertyBill{}, err
	}
	a, err := kernel.PropertyBillPlan{Value: int64(value), Area: row}.Run()
	if err != nil {
		return PropertyBill{}, readable(err)
	}
	return PropertyBill{Lines: linesOf(a.Answer), Total: Money(a.Total)}, nil
}

// areaRow looks an area up in the kernel's list of places. An empty area is passed on as "not stated"; one that is unknown or has several rates is an
// error.
func areaRow(area string, notStated int64) (int64, error) {
	if area == "" {
		return notStated, nil
	}
	return kernel.PlaceChartRow(area)
}

// Areas lists the rows of the Property Appraiser's 2026 millage chart. These are the labels for YearInput.Area.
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
