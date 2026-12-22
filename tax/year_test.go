package tax

import (
	"testing"
)

// restaurant is a made-up business used in several tests.
func restaurant(e Entity) YearInput {
	return YearInput{
		Entity: e, Revenue: 1_200_000_00, Expenses: 520_000_00,
		Payroll: []PayrollYearInput{
			{Employees: 8, AnnualWages: 36_000_00, Frequency: Biweekly, ReemploymentRate: 2700},
			{Employees: 1, AnnualWages: 70_000_00, Frequency: Biweekly, ReemploymentRate: 2700},
		},
		FoodSales: 1_200_000_00, ServesAlcohol: true, RevenueLastYear: 900_000_00, Area: 31, Equipment: 85_000_00,
		OwnerStatus: 1, OwnerOtherIncome: 40_000_00, OwnerWages: 40_000_00,
	}
}

func TestYearAddsUp(t *testing.T) {
	for _, e := range []Entity{SoleProprietor, SCorporation, CCorporation} {
		y, err := ComputeYear(restaurant(e))
		if err != nil {
			t.Fatalf("%s: %v", e, err)
		}
		var lines, totals Money
		for _, l := range y.Lines {
			lines += l.Amount
			if l.Rule == "" || l.Law == "" || l.Form == "" || l.Due == "" {
				t.Errorf("%s: line %q lacks a rule, a citation, a form or a date", e, l.Name)
			}
		}
		for _, g := range y.Totals {
			totals += g.Business + g.Owner + g.Collected
		}
		if lines != totals || totals != y.Business+y.Owner+y.Collected {
			t.Errorf("%s: lines %v, by government %v, by payer %v", e, lines, totals, y.Business+y.Owner+y.Collected)
		}
		t.Logf("%s: business %v owner %v collected %v", e, y.Business, y.Owner, y.Collected)
		for _, l := range y.Lines {
			t.Logf("  %-60s %-10s %-9s %14v", l.Name, l.Government, l.PaidBy, l.Amount)
		}
		for _, s := range y.Income {
			t.Logf("    %-55s %14v", s.Label, s.Amount)
		}
	}
}

func TestAreas(t *testing.T) {
	a := Areas()
	if len(a) != 38 || a[31] != "3000 Uninc. County" {
		t.Fatalf("areas: %d entries", len(a))
	}
}

func TestSale(t *testing.T) {
	for _, c := range []struct {
		name  string
		in    SaleInput
		tax   Money
		lines int
	}{
		{"one item over the surtax limit", SaleInput{Kind: Goods, Price: 7_000_00}, 470_00, 2},
		{"service has no limit", SaleInput{Kind: Service, Price: 7_000_00}, 490_00, 2},
		{"exempt", SaleInput{Kind: Goods, Price: 7_000_00, Exempt: true}, 0, 0},
		{"room outside the resort cities, 13%", SaleInput{Kind: Room, Price: 200_00}, 26_00, 5},
		{"room in Miami Beach, 14%", SaleInput{Kind: Room, Price: 200_00, Place: MiamiBeach}, 28_00, 4},
		{"room in Surfside, 11%", SaleInput{Kind: Room, Price: 200_00, Place: Surfside}, 22_00, 3},
		{"dinner with wine, 8%", SaleInput{Kind: Food, Price: 100_00, ServesAlcohol: true, RevenueLastYear: 400_000_01}, 8_00, 3},
		{"small restaurant, 7%", SaleInput{Kind: Food, Price: 100_00, ServesAlcohol: true, RevenueLastYear: 400_000_00}, 7_00, 2},
		{"hotel restaurant, 9%", SaleInput{Kind: Food, Price: 100_00, InHotel: true}, 9_00, 3},
		{"yacht at the limit", SaleInput{Kind: Boat, Price: 1_000_000_00}, 18_000_00, 1},
	} {
		s, err := ComputeSale(c.in)
		if err != nil {
			t.Errorf("%s: %v", c.name, err)
			continue
		}
		if s.Tax != c.tax || len(s.Lines) != c.lines || s.Total != c.in.Price+s.Tax {
			t.Errorf("%s: tax %v in %d lines, want %v in %d", c.name, s.Tax, len(s.Lines), c.tax, c.lines)
		}
	}
	if _, err := ComputeSale(SaleInput{Kind: "gift", Price: 1}); err == nil {
		t.Error("an unknown kind of sale must be an error")
	}
}

// The deed amounts are the official examples for Miami-Dade: $500,000 of vacant land, and a home bought at foreclosure for $225,132.75.
func TestClosing(t *testing.T) {
	c, err := ComputeClosing(ClosingInput{Price: 500_000_00})
	if err != nil || c.Total != 5_250_00 {
		t.Errorf("land: %v, %v", c.Total, err)
	}
	c, err = ComputeClosing(ClosingInput{Price: 225_132_75, SingleFamily: true})
	if err != nil || c.Total != 1_351_20 {
		t.Errorf("home: %v, %v", c.Total, err)
	}
	c, err = ComputeClosing(ClosingInput{Price: 900_000_00, SingleFamily: true, ForeignSeller: true, BuyerWillLiveThere: true, Mortgage: 600_000_00})
	if err != nil || c.Withheld != 90_000_00 || c.Total != 5_400_00+2_100_00+1_200_00 {
		t.Errorf("foreign seller: withheld %v, total %v, %v", c.Withheld, c.Total, err)
	}
}

// The unemployment taxes follow their return periods, not the paychecks: nine workers above the wage base owe exactly 9 × $42 of FUTA.
func TestUnemploymentTaxesByPeriod(t *testing.T) {
	for _, c := range []struct {
		wages        Money
		periods      PayFrequency
		futa, florid Money
	}{
		{36_000_00, Biweekly, 42_00 * 9, 189_00 * 9},
		{36_000_00, 366, 42_00 * 9, 189_00 * 9},
		{1_000_00, 52, 6_00 * 9, 27_00 * 9},
		{200_000_000_00, 1, 42_00 * 9, 189_00 * 9}, // above the range of one paycheck rule only when paid at once
	} {
		y, err := ComputePayrollYear(PayrollYearInput{Employees: 9, AnnualWages: c.wages, Frequency: c.periods, ReemploymentRate: 2700})
		if c.wages > 100_000_000_00 {
			if err == nil {
				t.Errorf("a paycheck of %v was accepted", c.wages)
			}
			continue
		}
		if err != nil {
			t.Fatal(err)
		}
		var sum Money
		for _, l := range y.Lines {
			if l.PaidBy == Business {
				sum += l.Amount
			}
			if want, ok := map[string]Money{"FutaTax": c.futa, "FloridaReemploymentTax": c.florid}[l.Rule]; ok && l.Amount != want {
				t.Errorf("%v over %d periods, %s: got %v, want %v", c.wages, c.periods, l.Name, l.Amount, want)
			}
		}
		if sum != y.EmployerTax {
			t.Errorf("lines add up to %v, total says %v", sum, y.EmployerTax)
		}
	}
}
