package ui

import "github.com/monstercameron/provenue/tax"

// example is a made-up business that shows what the year page can do.
type example struct {
	id, name, text string
	in             tax.YearInput
}

// examples are invented. The amounts are round on purpose, so that nobody takes them for a real business.
var examples = []example{
	{
		id: "cafe", name: "A café in Miami Beach",
		text: "A corporation with nine employees that sells food, drinks and alcohol, and owns its kitchen equipment.",
		in: tax.YearInput{Year: tax.OnlyYear, Entity: tax.CCorporation, MinimumTaxGroup: tax.No, Revenue: 1_400_000_00, Expenses: 760_000_00,
			Payroll: []tax.PayrollYearInput{
				{Employees: 8, AnnualWages: 39_000_00, Frequency: tax.Biweekly, ReemploymentRate: newEmployerRate},
				{Employees: 1, AnnualWages: 72_000_00, Frequency: tax.Biweekly, W4: tax.W4{Status: tax.WithholdJoint}, ReemploymentRate: newEmployerRate}},
			FoodSales: 1_350_000_00, Place: tax.MiamiBeach, ServesAlcohol: true, Equipment: 180_000_00, Area: "0200 Miami Beach", AverageLastYear: new(int64(9)), SubsidyMonths: new(int64(0)), FullTimeEmployees: new(int64(9))},
	},
	{
		id: "consultant", name: "A consultant who works alone",
		text: "One person without employees or a separate company, who sells advice. No sales tax is due on it.",
		in: tax.YearInput{Year: tax.OnlyYear, Entity: tax.SoleProprietor, Revenue: 165_000_00, Expenses: 38_000_00, Place: tax.Elsewhere, Equipment: 9_000_00, Area: "3000 Uninc. County",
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
