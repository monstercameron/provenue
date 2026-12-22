package tax

import (
	"errors"
	"reflect"
	"testing"
)

// restaurant is a made-up business used in several tests.
func restaurant(e Entity) YearInput {
	return YearInput{
		Year: 2026, Entity: e, Revenue: 1_200_000_00, Expenses: 520_000_00,
		Payroll: []PayrollYearInput{
			{Employees: 8, AnnualWages: 36_000_00, Frequency: Biweekly, ReemploymentRate: 2700},
			{Employees: 1, AnnualWages: 70_000_00, Frequency: Biweekly, ReemploymentRate: 2700},
		},
		MinimumTaxGroup: No, FoodSales: 1_200_000_00, ServesAlcohol: true, Opened: OpenBefore, RevenueLastYear: 900_000_00, Area: "3000 Uninc. County", Place: Elsewhere, Equipment: 85_000_00,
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

// ordinary answers every question as for an everyday case: no where a yes would put it outside the calculator, and yes where the answer decides whether a tax is due.
func ordinary(qs []Question) map[string]Answer {
	out := map[string]Answer{}
	for _, q := range qs {
		out[q.ID] = No
		if q.Refusal == "" {
			out[q.ID] = Yes
		}
	}
	return out
}

func ordinarySale(in SaleInput) SaleInput { in.Answers = ordinary(SaleQuestions()); return in }

func ordinaryClosing(in ClosingInput) ClosingInput {
	in.Answers = ordinary(ClosingQuestions())
	return in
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
		{"room outside the resort cities, 13%", SaleInput{Kind: Room, Price: 200_00, Place: Elsewhere}, 26_00, 5},
		{"room in Miami Beach, 14%", SaleInput{Kind: Room, Price: 200_00, Place: MiamiBeach}, 28_00, 4},
		{"room in Surfside, 11%", SaleInput{Kind: Room, Price: 200_00, Place: Surfside}, 22_00, 3},
		{"dinner with wine, 8%", SaleInput{Kind: Food, Price: 100_00, Place: Elsewhere, ServesAlcohol: true, Opened: OpenBefore, RevenueLastYear: 400_000_01}, 8_00, 3},
		{"small restaurant, 7%", SaleInput{Kind: Food, Price: 100_00, Place: Elsewhere, ServesAlcohol: true, Opened: OpenBefore, RevenueLastYear: 400_000_00}, 7_00, 2},
		{"hotel restaurant, 9%", SaleInput{Kind: Food, Price: 100_00, Place: Elsewhere, InHotel: true}, 9_00, 3},
		{"new restaurant in its first 45 days, 8%", SaleInput{Kind: Food, Price: 100_00, Place: Elsewhere, ServesAlcohol: true, Opened: OpenFirst45Days}, 8_00, 3},
		{"new restaurant, $49,315.07 in 45 days", SaleInput{Kind: Food, Price: 100_00, Place: Elsewhere, ServesAlcohol: true, Opened: OpenNew, First45Days: 49_315_07}, 8_00, 3},
		{"new restaurant, $49,315.06 in 45 days", SaleInput{Kind: Food, Price: 100_00, Place: Elsewhere, ServesAlcohol: true, Opened: OpenNew, First45Days: 49_315_06}, 7_00, 2},
		{"veterans' club", SaleInput{Kind: Food, Price: 100_00, Place: Elsewhere, ServesAlcohol: true, Opened: OpenFirst45Days, Veterans: true}, 7_00, 2},
		{"two items of $3,000", SaleInput{Kind: Goods, Price: 3_000_00, MoreItems: []Item{{1, 3_000_00}}}, 420_00, 2},
		{"one item of $6,000", SaleInput{Kind: Goods, Price: 6_000_00}, 410_00, 2},
		// $20,000 in all: 6% is $1,200, and the surtax reaches $5,000 of the first and all of the three others, $11,000: $110.
		{"a machine and three tools", SaleInput{Kind: Goods, Price: 14_000_00, MoreItems: []Item{{3, 2_000_00}}}, 1_310_00, 2},
		{"a boat and a jacket", SaleInput{Kind: Boat, Price: 1_000_000_00, MoreItems: []Item{{1, 100_00}}}, 18_007_00, 3},
		{"yacht at the limit", SaleInput{Kind: Boat, Price: 1_000_000_00}, 18_000_00, 1},
	} {
		s, err := ComputeSale(ordinarySale(c.in))
		if err != nil {
			t.Errorf("%s: %v", c.name, err)
			continue
		}
		if s.Tax != c.tax || len(s.Lines) != c.lines || s.Total != s.Price+s.Tax {
			t.Errorf("%s: tax %v in %d lines, want %v in %d", c.name, s.Tax, len(s.Lines), c.tax, c.lines)
		}
	}
	if _, err := ComputeSale(ordinarySale(SaleInput{Kind: Food, Price: 100_00, Place: Elsewhere, ServesAlcohol: true})); err == nil {
		t.Error("the age of a place that serves alcohol must be asked for")
	}
	if _, err := ComputeSale(SaleInput{Kind: "gift", Price: 1}); err == nil {
		t.Error("an unknown kind of sale must be an error")
	}
}

// A place that is missing or unknown is an error where a tax depends on it, never a default. An earlier version read a missing place as "elsewhere" and a
// missing area as the first row of the chart, the City of Miami.
func TestPlacesAreNeverGuessed(t *testing.T) {
	for _, k := range []SaleKind{Room, Food} {
		for _, p := range []Place{"", "Miami Bech", "miami beach"} {
			if s, err := ComputeSale(ordinarySale(SaleInput{Kind: k, Price: 100_00, Place: p})); err == nil {
				t.Errorf("%s at place %q: got %v, want an error", k, p, s.Tax)
			}
		}
	}
	if _, err := ComputeSale(ordinarySale(SaleInput{Kind: Goods, Price: 100_00})); err != nil {
		t.Errorf("goods need no place: %v", err)
	}
	for _, area := range []string{"", "Miami Bech", "Miami"} {
		if y, err := ComputeYear(YearInput{Year: 2026, Entity: CCorporation, MinimumTaxGroup: No, RealProperty: 1_000_000_00, Area: area}); err == nil {
			t.Errorf("property in area %q: got %v, want an error", area, y.Business)
		}
	}
	if _, err := ComputeYear(YearInput{Year: 2026, Entity: CCorporation, MinimumTaxGroup: No, Revenue: 1}); err != nil {
		t.Errorf("a business without property or room and food sales needs no place: %v", err)
	}
	if _, err := ComputeYear(YearInput{Year: 2026, Entity: CCorporation, MinimumTaxGroup: No, FoodSales: 100_00}); err == nil {
		t.Error("food sales without a place were accepted")
	}
	// Every label of the list that is offered to the user is accepted, and the bill is the one of that row.
	for i, a := range Areas() {
		b, err := ComputePropertyBill(PropertyBillInput{Year: 2026, SchoolValue: new(Money(1_000_000_00)), Value: 1_000_000_00, Area: a})
		if err != nil {
			t.Fatalf("%s: %v", a, err)
		}
		for _, l := range b.Lines {
			if len(l.Args) == 2 && l.Args[1] != int64(i) {
				t.Errorf("%s: %s uses row %d, want %d", a, l.Name, l.Args[1], i)
			}
		}
	}
}

// The deed amounts are the official examples for Miami-Dade: $500,000 of vacant land, and a home bought at foreclosure for $225,132.75.
func TestClosing(t *testing.T) {
	c, err := ComputeClosing(ordinaryClosing(ClosingInput{Price: 500_000_00}))
	if err != nil || c.Total != 5_250_00 {
		t.Errorf("land: %v, %v", c.Total, err)
	}
	c, err = ComputeClosing(ordinaryClosing(ClosingInput{Price: 225_132_75, SingleFamily: true}))
	if err != nil || c.Total != 1_351_20 {
		t.Errorf("home: %v, %v", c.Total, err)
	}
	// $6,000 on the deed, $4,500 county surtax, $2,100 and $1,200 on the mortgage. The separate note adds 35 cents for each $100, at most $2,450.
	for note, want := range map[Money]Money{0: 13_800_00, 100_000_00: 14_150_00, 800_000_00: 16_250_00} {
		c, err = ComputeClosing(ordinaryClosing(ClosingInput{Price: 1_000_000_00, Mortgage: 600_000_00, UnsecuredNote: note}))
		if err != nil || c.Total != want {
			t.Errorf("warehouse with a note of %v: %v, %v; want %v", note, c.Total, err, want)
		}
	}
	c, err = ComputeClosing(ordinaryClosing(ClosingInput{Price: 900_000_00, SingleFamily: true, ForeignSeller: true, BuyerWillLiveThere: true, Mortgage: 600_000_00}))
	if err != nil || c.Withheld != 90_000_00 || c.Total != 5_400_00+2_100_00+1_200_00 {
		t.Errorf("foreign seller: withheld %v, total %v, %v", c.Withheld, c.Total, err)
	}
}

// The employer's taxes follow their returns, not the paychecks and not the single employee. The expected amounts are worked out by hand from the forms: 6.2% and
// 1.45% of all wages for each quarter (Form 941, lines 5a and 5c), 0.6% of the FUTA wages of the year (Form 940, line 8) and the Florida rate on the taxable wages
// of each quarter (Form RT-6).
func TestEmployerTaxesFollowTheReturns(t *testing.T) {
	type amounts map[string]Money
	group := func(n int64, wages Money, f PayFrequency) PayrollYearInput {
		return PayrollYearInput{Employees: n, AnnualWages: wages, Frequency: f, ReemploymentRate: 2700}
	}
	for _, c := range []struct {
		name   string
		groups []PayrollYearInput
		want   amounts
	}{
		{"nine workers above the wage base", []PayrollYearInput{group(9, 36_000_00, Biweekly)}, amounts{"FutaTaxYear": 378_00, "FloridaReemploymentTaxYear": 1_701_00}},
		{"the same, paid every day", []PayrollYearInput{group(9, 36_000_00, 366)}, amounts{"FutaTaxYear": 378_00, "FloridaReemploymentTaxYear": 1_701_00}},
		// Nine people with 7, 6, 7 and 6 paydays of $1,923.08 (the last eight $1,923.07) earn $121,154.04, $103,846.32, $121,153.86 and $103,845.78 in the four
		// quarters. 1.45% of each is $1,756.73, $1,505.77, $1,756.73 and $1,505.76. Rounded paychecks gave $27,899.82 and $6,523.92.
		{"wages that do not divide evenly", []PayrollYearInput{group(9, 50_000_00, Biweekly)}, amounts{"SocialSecurityEmployerYear": 27_900_00, "MedicareEmployerYear": 6_524_99}},
		// 9 x $1,000.90 = $9,008.10. Rounding for each employee gave FUTA of $54.09, and rounded paychecks gave Social Security of $559.26.
		{"small wages", []PayrollYearInput{group(9, 1_000_90, Biweekly)}, amounts{"FutaTaxYear": 54_05, "SocialSecurityEmployerYear": 558_50}},
		// $384,000 in all: 6.2% is $23,808 and 1.45% is $5,568.
		{"a restaurant", []PayrollYearInput{group(8, 39_000_00, Biweekly), group(1, 72_000_00, Biweekly)},
			amounts{"SocialSecurityEmployerYear": 23_808_00, "MedicareEmployerYear": 5_568_00, "FutaTaxYear": 378_00, "FloridaReemploymentTaxYear": 1_701_00}},
	} {
		y, err := ComputePayrollYear(c.groups...)
		if err != nil {
			t.Fatalf("%s: %v", c.name, err)
		}
		var sum Money
		for _, l := range y.Lines {
			if l.PaidBy == Business {
				sum += l.Amount
			}
			if l.Estimate {
				t.Errorf("%s: %s is marked as an estimate", c.name, l.Name)
			}
			if want, ok := c.want[l.Rule]; ok && l.Amount != want {
				t.Errorf("%s, %s: got %v, want %v", c.name, l.Name, l.Amount, want)
			}
		}
		if sum != y.EmployerTax {
			t.Errorf("%s: lines add up to %v, total says %v", c.name, sum, y.EmployerTax)
		}
	}
	// How a business groups equal employees makes no difference.
	one, err1 := ComputePayrollYear(group(9, 1_000_90, Weekly))
	two, err2 := ComputePayrollYear(group(4, 1_000_90, Weekly), group(5, 1_000_90, Weekly))
	if err1 != nil || err2 != nil || !reflect.DeepEqual(one, two) {
		t.Errorf("one group of nine: %+v, %v; groups of four and five: %+v, %v", one, err1, two, err2)
	}
	for _, rate := range []int64{0, 1000} {
		other := group(1, 50_000_00, Weekly)
		other.ReemploymentRate = rate
		if _, err := ComputePayrollYear(other, group(1, 50_000_00, Weekly)); !errors.Is(err, ErrRates) {
			t.Errorf("rates of %d and 2700 for one employer: %v", rate, err)
		}
	}
	if _, err := ComputePayrollYear(PayrollYearInput{Employees: 1, AnnualWages: 50_000_00, Frequency: Weekly}); err == nil {
		t.Error("an employer without a rate was accepted")
	}
	if _, err := ComputePayrollYear(group(1, 100_000_001_00, Weekly)); err == nil {
		t.Error("pay above the proved range was accepted")
	}
}

// Estimates cannot be added up. The amounts withheld from paychecks can, and give the yearly line.
func TestEstimatesDoNotAddUp(t *testing.T) {
	var futa, medicare []Line
	for i := range 26 {
		p, err := ComputePaycheck(PaycheckInput{Wages: 1_500_00, YTDWages: Money(i) * 1_500_00, Frequency: Biweekly, ReemploymentRate: 2700})
		if err != nil {
			t.Fatal(err)
		}
		if !p.Estimate {
			t.Error("the employer's cost of one paycheck is an estimate")
		}
		for _, l := range p.Lines {
			if l.Estimate != (l.PaidBy == Business) || l.Estimate != (l.Period != l.Settles) {
				t.Errorf("%s: estimate %v, covers a %s, settled by %s", l.Name, l.Estimate, l.Period, l.Settles)
			}
			switch l.Rule {
			case "FutaTax":
				futa = append(futa, l)
			case "MedicareEmployee":
				medicare = append(medicare, l)
			}
		}
	}
	if m, err := AddPeriods(futa...); !errors.Is(err, ErrEstimate) {
		t.Errorf("FUTA of 26 paychecks added up to %v, %v", m, err)
	}
	y, err := ComputePayrollYear(PayrollYearInput{Employees: 1, AnnualWages: 39_000_00, Frequency: Biweekly, ReemploymentRate: 2700})
	if err != nil {
		t.Fatal(err)
	}
	m, err := AddPeriods(medicare...)
	for _, l := range y.Lines {
		if l.Rule == "YearMedicareWithheld" && (err != nil || l.Amount != m) {
			t.Errorf("Medicare withheld: paychecks %v, %v; year %v", m, err, l.Amount)
		}
	}
	if _, err := AddPeriods(medicare[0], futa[0]); err == nil {
		t.Error("two different taxes were added up")
	}
}

// The calendar has a return for each form that the answer mentions. Its dates are written in Go and are not proved.
func TestCalendar(t *testing.T) {
	for _, c := range []struct {
		place          Place
		resort, county string // a date of the city's and of the county's return for February, empty if there is none
	}{{Elsewhere, "", "2026-03-20"}, {MiamiBeach, "2026-03-20", ""}, {BalHarbour, "2026-03-20", ""}, {Surfside, "2026-03-30", ""}} {
		in := restaurant(CCorporation)
		in.Place = c.place
		y, err := ComputeYear(in)
		if err != nil {
			t.Fatal(err)
		}
		dates := map[string][]string{}
		for _, d := range y.Calendar {
			dates[d.Form] = append(dates[d.Form], d.Date)
		}
		for form, n := range map[string]int{"Form 941": 4, "Form 940": 1, "Form RT-6": 4, formSales: 12, "Form 1120": 1, "Form F-1120": 1, "Form 1040": 0} {
			if len(dates[form]) != n {
				t.Errorf("%s, %s: %d dates, want %d", c.place, form, len(dates[form]), n)
			}
		}
		for form, want := range map[string]string{formResort: c.resort, formTourist: c.county} {
			if want == "" && len(dates[form]) != 0 || want != "" && (len(dates[form]) != 12 || dates[form][1] != want) {
				t.Errorf("%s, %s: got %v, want 12 dates with %s, or none", c.place, form, dates[form], want)
			}
		}
	}
}

// TestCalendarOfOwners checks the returns that depend on the legal form, and dates that move because of a weekend.
func TestCalendarOfOwners(t *testing.T) {
	of := func(in YearInput) map[string][]string {
		y, err := ComputeYear(in)
		if err != nil {
			t.Fatal(err)
		}
		dates := map[string][]string{}
		for _, d := range y.Calendar {
			dates[d.Form] = append(dates[d.Form], d.Date+"/"+d.PayBy)
		}
		return dates
	}
	corp := of(YearInput{Year: 2026, Entity: CCorporation, MinimumTaxGroup: No, Revenue: 1})
	small := of(YearInput{Year: 2026, Entity: SCorporation, Revenue: 1, Equipment: 30_000_00, Area: Areas()[0]})
	owner := of(YearInput{Year: 2026, Entity: SoleProprietor, Revenue: 1})
	// Equipment below the $25,000 exemption is reported, but no bill comes.
	exempt := of(YearInput{Year: 2026, Entity: SoleProprietor, Revenue: 1, Equipment: 1, Area: Areas()[0]})
	for _, c := range []struct {
		dates map[string][]string
		form  string
		want  []string
	}{
		// May 31, 2026 is a Sunday and May 1, 2027 a Saturday. Florida wants electronic payments a business day earlier.
		{corp, "Form F-1120ES", []string{"2026-06-01/2026-05-29", "2026-06-30/2026-06-29", "2026-09-30/2026-09-29", "2026-12-31/2026-12-30"}},
		{corp, "Form F-1120", []string{"2027-05-03/2027-04-30"}},
		{corp, "Estimated tax", []string{"2026-04-15/2026-04-15", "2026-06-15/2026-06-15", "2026-09-15/2026-09-15", "2026-12-15/2026-12-15"}},
		{corp, "Form 1120-S", nil}, {corp, "Form 1040", nil}, {corp, "Form 941", nil}, {corp, "Form DR-405", nil}, {corp, "Tax bill", nil},
		{corp, "Local business tax receipt", []string{"2026-09-30/2026-09-30"}},
		{small, "Form 1120-S", []string{"2027-03-15/2027-03-15"}},
		{small, "Form DR-405", []string{"2026-04-01/2026-04-01"}},
		{small, "Tax bill", []string{"2026-11-01/2026-11-01", "2027-03-31/2027-03-31"}},
		{exempt, "Form DR-405", []string{"2026-04-01/2026-04-01"}}, {exempt, "Tax bill", nil},
		{owner, "Form 1040-ES", []string{"2026-04-15/2026-04-15", "2026-06-15/2026-06-15", "2026-09-15/2026-09-15", "2027-01-15/2027-01-15"}},
		{owner, "Form 1040", []string{"2027-04-15/2027-04-15"}},
		{owner, "Form 1120-S", nil}, {owner, "Form 1120", nil},
	} {
		if !reflect.DeepEqual(c.dates[c.form], c.want) {
			t.Errorf("%s: %v, want %v", c.form, c.dates[c.form], c.want)
		}
	}
}

// A 401(k) deferral lowers the income tax withheld and nothing else. The amounts were worked out by a reviewer from Pub. 15 and Pub. 15-T (2026).
func TestDeferral(t *testing.T) {
	in := PaycheckInput{Wages: 1_000_00, Deferral: 100_00, Frequency: Weekly, ReemploymentRate: 2700}
	p, err := ComputePaycheck(in)
	if err != nil {
		t.Fatal(err)
	}
	var got []Money
	for _, l := range p.Lines {
		got = append(got, l.Amount)
	}
	if want := []Money{66_08, 62_00, 14_50, 0, 62_00, 14_50, 6_00, 27_00}; !reflect.DeepEqual(got, want) || p.Gross != 1_000_00 || p.Net != 757_42 || p.Gross != p.Deferral+p.Withheld+p.Net {
		t.Errorf("lines %v, want %v; %+v", got, want, p)
	}
	in.Deferral = 1_000_01
	if _, err := ComputePaycheck(in); err == nil {
		t.Error("a deferral above the pay was accepted")
	}
	// The same employee for a year: 52 of these paychecks.
	y, err := ComputePayrollYear(PayrollYearInput{Employees: 1, AnnualWages: 52_000_00, Deferral: 5_200_00, Frequency: Weekly, ReemploymentRate: 2700})
	if err != nil || y.Withheld != 52*(66_08+62_00+14_50) || y.Net != 52*757_42 || y.Deferred != 5_200_00 {
		t.Errorf("year: %+v, %v", y, err)
	}
	for _, d := range []Money{24_500_01, 52_000_01} {
		if _, err := ComputePayrollYear(PayrollYearInput{Employees: 1, AnnualWages: 52_000_00, Deferral: d, Frequency: Weekly, ReemploymentRate: 2700}); err == nil {
			t.Errorf("a deferral of %v was accepted", d)
		}
	}
}

// Wages from the previous owner of a business use up the yearly limits. The seller paid $184,500, the buyer pays $10,000.
func TestPredecessor(t *testing.T) {
	y, err := ComputePayrollYear(PayrollYearInput{Employees: 1, AnnualWages: 10_000_00, PredecessorWages: 184_500_00, Frequency: Monthly, ReemploymentRate: 2700})
	if err != nil {
		t.Fatal(err)
	}
	// Only Medicare is left (1.45%), and nothing for FUTA, Florida or Social Security.
	if y.EmployerTax != 145_00 {
		t.Errorf("employer's tax %v, want $145.00", y.EmployerTax)
	}
	for _, l := range y.Lines {
		if l.Rule == "YearSocialSecurityWithheld" && l.Amount != 0 {
			t.Errorf("Social Security withheld above the wage base: %v", l.Amount)
		}
	}
}

// A C corporation is asked about the corporate minimum tax, and gets no total when it may owe it.
func TestMinimumTax(t *testing.T) {
	for _, a := range []Answer{"", Yes, "maybe"} {
		if y, err := ComputeYear(YearInput{Year: 2026, Entity: CCorporation, Revenue: 10_000_000_00, MinimumTaxGroup: a}); err == nil {
			t.Errorf("answer %q: got a total of %v", a, y.Business)
		}
	}
	y, err := ComputeYear(YearInput{Year: 2026, Entity: CCorporation, Revenue: 10_000_000_00, MinimumTaxGroup: No})
	if err != nil || y.Business != 547_250_00+1_985_077_50 {
		t.Errorf("small group: %v, %v", y.Business, err)
	}
	if _, err := ComputeYear(YearInput{Year: 2026, Entity: SCorporation, Revenue: 1}); err != nil {
		t.Errorf("an S corporation need not answer: %v", err)
	}
}
