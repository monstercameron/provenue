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
	opened, err := orNotStated(kernel.SaleOpenedNotStated, "age of the place", in.Opened, OpenBefore, OpenFirst45Days, OpenNew)
	if err != nil {
		return Sale{}, err
	}
	p := kernel.SalePlan{Kind: kind, Price: int64(in.Price), Place: place, Exempt: flag(in.Exempt), InHotel: flag(in.InHotel), ServesAlcohol: flag(in.ServesAlcohol),
		Opened: opened, RevenueLastYear: int64(in.RevenueLastYear), First45Days: int64(in.First45Days), Veterans: flag(in.Veterans)}
	for _, i := range in.MoreItems {
		p.MoreItems = append(p.MoreItems, kernel.SaleRow{Quantity: i.Quantity, ItemPrice: int64(i.Price)})
	}
	var a *kernel.SaleAnswer
	asked, err := ask(SaleQuestions(), in.Answers, map[string]*int64{
		"otherRate": &p.OtherRate, "elsewhere": &p.Elsewhere, "itemsWrong": &p.ItemsWrong, "prepaid": &p.Prepaid, "exemptGuest": &p.ExemptGuest, "publicBuyer": &p.PublicBuyer,
		"longStay": &p.LongStay, "timeshare": &p.Timeshare, "rentWrong": &p.RentWrong, "packaged": &p.Packaged, "balExempt": &p.BalExempt, "boatLeaves": &p.BoatLeaves,
		"trailer": &p.Trailer, "cityLodging": &p.CityLodging, "beachRestaurant": &p.BeachRestaurant, "stateLicence": &p.StateLicence,
	}, func() (err error) { a, err = p.Run(); return err })
	if err != nil {
		return Sale{}, err
	}
	return Sale{Price: Money(a.BeforeTax), Lines: linesOf(a.Answer), Tax: Money(a.Tax), Total: Money(a.Total), CashTotal: Money(a.CashTotal), Asked: asked, OpenConditions: openConditions("Sale", linesOf(a.Answer))}, nil
}

// ComputeClosing works out the taxes when real property in Miami-Dade County changes hands.
func ComputeClosing(in ClosingInput) (Closing, error) {
	p := kernel.ClosingPlan{Price: int64(in.Price), Mortgage: int64(in.Mortgage), SingleFamily: flag(in.SingleFamily), ForeignSeller: flag(in.ForeignSeller),
		BuyerWillLiveThere: flag(in.BuyerWillLiveThere), UnsecuredNote: int64(in.UnsecuredNote)}
	var a *kernel.ClosingAnswer
	asked, err := ask(ClosingQuestions(), in.Answers, map[string]*int64{
		"elsewhere": &p.Elsewhere, "priceWrong": &p.PriceWrong, "exemptDeed": &p.ExemptDeed, "leasedLand": &p.LeasedLand, "futureAdvances": &p.FutureAdvances,
		"oldLoan": &p.OldLoan, "oldNote": &p.OldNote, "lessWithheld": &p.LessWithheld, "specialLoan": &p.SpecialLoan,
	}, func() (err error) { a, err = p.Run(); return err })
	if err != nil {
		return Closing{}, err
	}
	return Closing{Lines: linesOf(a.Answer), Total: Money(a.Total), Withheld: Money(a.Withheld), Asked: asked, OpenConditions: openConditions("Closing", linesOf(a.Answer))}, nil
}

// ComputePropertyBill works out one year's property tax bill for a property in one of the Areas.
func ComputePropertyBill(in PropertyBillInput) (PropertyBill, error) {
	row, err := areaRow(in.Area, kernel.PropertyBillAreaNotStated)
	if err != nil {
		return PropertyBill{}, err
	}
	a, err := kernel.PropertyBillPlan{SchoolValue: orMinus(in.SchoolValue), Value: int64(in.Value), Area: row, Year: in.Year}.Run()
	if err != nil {
		return PropertyBill{}, readable(err)
	}
	return PropertyBill{Year: in.Year, Lines: linesOf(a.Answer), Total: Money(a.Total), OpenConditions: openConditions("PropertyBill", linesOf(a.Answer))}, nil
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
