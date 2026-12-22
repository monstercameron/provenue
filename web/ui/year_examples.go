package ui

import "github.com/monstercameron/provenue/tax"

// example is a made-up business that shows what the year page can do.
type example struct {
	id, name, text string
	in             tax.YearInput
	// area names the row of the county's property tax chart; the position is looked up when the page is made, because the chart belongs to the kernel.
	area string
}

// examples are invented. The amounts are round on purpose, so that nobody takes them for a real business.
var examples = []example{
	{
		id: "cafe", name: "A café in Miami Beach", area: "Miami Beach",
		text: "A corporation with nine employees that sells food, drinks and alcohol, and owns its kitchen equipment.",
		in: tax.YearInput{Entity: tax.CCorporation, Revenue: 1_400_000_00, Expenses: 760_000_00,
			Payroll: []tax.PayrollYearInput{
				{Employees: 8, AnnualWages: 39_000_00, Frequency: tax.Biweekly, ReemploymentRate: newEmployerRate},
				{Employees: 1, AnnualWages: 72_000_00, Frequency: tax.Biweekly, W4: tax.W4{Status: tax.WithholdJoint}, ReemploymentRate: newEmployerRate}},
			FoodSales: 1_350_000_00, Place: tax.MiamiBeach, ServesAlcohol: true, RevenueLastYear: 1_250_000_00, Equipment: 180_000_00},
	},
	{
		id: "consultant", name: "A consultant who works alone", area: "Uninc. County",
		text: "One person without employees or a separate company, who sells advice. No sales tax is due on it.",
		in: tax.YearInput{Entity: tax.SoleProprietor, Revenue: 165_000_00, Expenses: 38_000_00, Place: tax.Elsewhere, Equipment: 9_000_00,
			OwnerStatus: 1, OwnerOtherIncome: 48_000_00, ServiceBusiness: true},
	},
}

func findExample(id string) (example, bool) {
	for _, e := range examples {
		if e.id == id {
			return e, true
		}
	}
	return example{}, false
}
