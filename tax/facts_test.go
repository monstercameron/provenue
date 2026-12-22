package tax

import (
	"encoding/json"
	"errors"
	"slices"
	"strings"
	"testing"

	"github.com/monstercameron/provenue/kernel"
)

// saleCases raise, together, every question about a sale.
var saleCases = map[string]SaleInput{
	"a jacket":                        {Kind: Goods, Price: 80_00},
	"a machine":                       {Kind: Goods, Price: 7_000_00},
	"a service":                       {Kind: Service, Price: 80_00},
	"a room outside the cities":       {Kind: Room, Price: 100_00, Place: Elsewhere},
	"a room in Miami Beach":           {Kind: Room, Price: 100_00, Place: MiamiBeach},
	"a drink":                         {Kind: Food, Price: 100_00, Place: Elsewhere, ServesAlcohol: true, Opened: OpenBefore, RevenueLastYear: 500_000_00},
	"a meal in Miami Beach":           {Kind: Food, Price: 100_00, Place: MiamiBeach},
	"a meal in Bal Harbour":           {Kind: Food, Price: 100_00, Place: BalHarbour},
	"a meal in Surfside":              {Kind: Food, Price: 100_00, Place: Surfside},
	"a boat":                          {Kind: Boat, Price: 90_000_00},
	"an exempt sale asks nothing":     {Kind: Room, Price: 100_00, Place: Elsewhere, Exempt: true},
	"a boat and a machine besides it": {Kind: Boat, Price: 90_000_00, MoreItems: []Item{{1, 9_000_00}}},
}

var closingCases = map[string]ClosingInput{
	"land":             {Price: 500_000_00},
	"a home on credit": {Price: 500_000_00, SingleFamily: true, Mortgage: 300_000_00, UnsecuredNote: 10_000_00},
	"a foreign seller": {Price: 500_000_00, ForeignSeller: true},
}

// checkQuestions answers one case in every way. run gives the questions asked and the total.
func checkQuestions(t *testing.T, name string, qs []Question, seen map[string]bool, run func(map[string]Answer) ([]string, error)) {
	t.Helper()
	asked, err := run(ordinary(qs))
	if err != nil {
		t.Errorf("%s: %v", name, err)
		return
	}
	_, err = run(nil)
	if len(asked) == 0 {
		if err != nil {
			t.Errorf("%s: nothing is asked, but without answers: %v", name, err)
		}
		return
	}
	var qe *QuestionsError
	if !errors.As(err, &qe) || !slices.Equal(qe.Asked, asked) || len(qe.Refusals) != len(asked) {
		t.Errorf("%s: without answers got %v, want a refusal that names %v", name, err, asked)
		return
	}
	for _, r := range qe.Refusals {
		if r.Code != NotAnswered || !slices.Contains(asked, r.Question.ID) {
			t.Errorf("%s: %+v", name, r)
		}
		seen[r.Question.ID] = true
		// One open answer among ordinary ones, and one yes.
		for _, a := range []Answer{"", Yes} {
			given := ordinary(qs)
			given[r.Question.ID] = a
			_, err := run(given)
			if a == Yes && r.Question.Refusal == "" {
				if err != nil {
					t.Errorf("%s, yes to %s: %v", name, r.Question.ID, err)
				}
				continue
			}
			want, text := NotAnswered, r.Question.Question
			if a == Yes {
				want, text = OutOfScope, r.Question.Refusal
			}
			var one *QuestionsError
			if !errors.As(err, &one) || len(one.Refusals) != 1 || one.Refusals[0].Code != want || one.Refusals[0].Question.ID != r.Question.ID || !strings.Contains(err.Error(), text) {
				t.Errorf("%s, %q to %s: got %v, want %s", name, a, r.Question.ID, err, want)
			}
		}
	}
	for _, bad := range []map[string]Answer{{"student": No}, {asked[0]: "maybe"}} {
		if _, err := run(bad); err == nil || errors.As(err, new(*QuestionsError)) {
			t.Errorf("%s: answers %v gave %v", name, bad, err)
		}
	}
}

// Every question is raised by some case, stands in the way of an amount until it is answered, and has a field of the plan behind it.
func TestQuestions(t *testing.T) {
	seen := map[string]bool{}
	for name, in := range saleCases {
		checkQuestions(t, name, SaleQuestions(), seen, func(a map[string]Answer) ([]string, error) {
			in.Answers = a
			s, err := ComputeSale(in)
			if err != nil && s.Total != 0 {
				t.Errorf("%s: an amount beside %v", name, err)
			}
			return s.Asked, err
		})
	}
	for _, q := range SaleQuestions() {
		if !seen[q.ID] {
			t.Errorf("no sale raises the question %s", q.ID)
		}
	}
	seen = map[string]bool{}
	for name, in := range closingCases {
		checkQuestions(t, name, ClosingQuestions(), seen, func(a map[string]Answer) ([]string, error) {
			in.Answers = a
			c, err := ComputeClosing(in)
			return c.Asked, err
		})
	}
	for _, q := range ClosingQuestions() {
		if !seen[q.ID] {
			t.Errorf("no purchase raises the question %s", q.ID)
		}
	}
}

// The answer to a question without a refusal switches one city's tax and leaves the rest of the sale alone. The meal in Bal Harbour is the case of review 005:
// $6 for the state, $1 for the county and $2 for the village, which taxes only places with a state licence.
func TestCityTaxFollowsTheAnswer(t *testing.T) {
	for _, c := range []struct {
		name, question string
		no, yes        Money
	}{
		{"a meal in Bal Harbour", "stateLicence", 7_00, 9_00},
		{"a meal in Surfside", "stateLicence", 7_00, 9_00},
		{"a meal in Miami Beach", "beachRestaurant", 7_00, 9_00},
		{"a room in Miami Beach", "cityLodging", 10_00, 14_00},
	} {
		for a, want := range map[Answer]Money{No: c.no, Yes: c.yes} {
			in := ordinarySale(saleCases[c.name])
			in.Answers[c.question] = a
			if s, err := ComputeSale(in); err != nil || s.Tax != want {
				t.Errorf("%s, %s to %s: %v, %v; want %v", c.name, a, c.question, s.Tax, err, want)
			}
		}
	}
}

// The shop of review 005, finding 3: $300,000 for the schools and $200,000 for all others, in the City of Miami. The amounts are the reviewer's.
func TestTwoTaxableValues(t *testing.T) {
	in := PropertyBillInput{Year: 2026, SchoolValue: new(Money(300_000_00)), Value: 200_000_00, Area: "0100 Miami"}
	b, err := ComputePropertyBill(in)
	if err != nil {
		t.Fatal(err)
	}
	want := map[string]Money{"PropertyTaxSchools2026": 1_986_90, "PropertyTaxCounty2026": 1_142_54, "PropertyTaxCity2026": 1_472_32, "PropertyTaxRegional2026": 51_42}
	for _, l := range b.Lines {
		if l.Amount != want[l.Rule] {
			t.Errorf("%s: %v, want %v", l.Rule, l.Amount, want[l.Rule])
		}
		delete(want, l.Rule)
	}
	if len(want) > 0 || b.Total != 4_653_18 || b.Year != 2026 {
		t.Errorf("missing %v, total %v, year %d", want, b.Total, b.Year)
	}
	y, err := ComputeYear(YearInput{Year: 2026, Entity: CCorporation, MinimumTaxGroup: No, Revenue: 100_000_00, RealProperty: in.Value, RealPropertySchools: in.SchoolValue, Area: in.Area})
	if err != nil {
		t.Fatal(err)
	}
	var land Money
	for _, l := range y.Lines {
		if strings.HasPrefix(l.Rule, "PropertyTax") {
			land += l.Amount
		}
	}
	if land != b.Total {
		t.Errorf("the same land in a business year: %v", land)
	}
	for name, change := range map[string]func(*PropertyBillInput){
		"without a school value": func(p *PropertyBillInput) { p.SchoolValue = nil }, "for 2027": func(p *PropertyBillInput) { p.Year = 2027 }, "without a year": func(p *PropertyBillInput) { p.Year = 0 },
		"without an area": func(p *PropertyBillInput) { p.Area = "" },
	} {
		bad := in
		change(&bad)
		if b, err := ComputePropertyBill(bad); err == nil {
			t.Errorf("%s: got %v", name, b.Total)
		}
	}
}

// The code of a row in the county's chart names one row, although two rows are called Miami Beach. The name alone does not.
func TestRowCodes(t *testing.T) {
	bill := func(area string) (Money, error) {
		b, err := ComputePropertyBill(PropertyBillInput{Year: 2026, SchoolValue: new(Money(200_000_00)), Value: 200_000_00, Area: area})
		return b.Total, err
	}
	for _, label := range Areas() {
		want, err := bill(label)
		if err != nil {
			t.Fatal(err)
		}
		// The chart prints 0201 and 0701 with the name of the city alone. The words behind them are ours.
		if printed, _, ours := strings.Cut(label, " ("); ours && printed != "0101 Miami" {
			if got, err := bill(printed); err != nil || got != want {
				t.Errorf("%q: %v, %v; want %v as for %q", printed, got, err, want, label)
			}
		}
	}
	plain, _ := bill("0200 Miami Beach")
	special, _ := bill("0201 Miami Beach")
	if plain == special {
		t.Error("the two rows of Miami Beach have the same bill")
	}
	for _, area := range []string{"Miami Beach", "9999", "0201 Miami"} {
		if got, err := bill(area); err == nil {
			t.Errorf("%q was accepted: %v", area, got)
		}
	}
}

// The payment for not offering health coverage needs a month with a subsidized employee and last year's average.
func TestCoverageNeedsFacts(t *testing.T) {
	const months, average, count = "in how many months", "last year's average number", "number of full-time employees in the months"
	for _, c := range []struct {
		name                   string
		months, average, count *int64
		offers                 bool
		// $3,340 a year for 2026 is $278.33 1/3 a month; for the 20 employees above 30 that is $5,566.67 (rounded), and 12 months are $66,800.04.
		want Money
		says string
	}{
		{"nothing stated", nil, nil, nil, false, 0, months},
		{"no month with a subsidized employee", new(int64(0)), new(int64(50)), new(int64(50)), false, 0, ""},
		{"no month, the rest unknown", new(int64(0)), nil, nil, false, 0, ""},
		{"twelve months", new(int64(12)), new(int64(50)), new(int64(50)), false, 66_800_04, ""},
		{"one month", new(int64(1)), new(int64(50)), new(int64(50)), false, 5_566_67, ""},
		{"an average of 49", new(int64(12)), new(int64(49)), new(int64(50)), false, 0, ""},
		{"no average", new(int64(12)), nil, new(int64(50)), false, 0, average},
		{"no number for these months", new(int64(12)), new(int64(50)), nil, false, 0, count},
		{"coverage is offered", nil, nil, nil, true, 0, ""},
	} {
		y, err := ComputeYear(YearInput{Year: 2026, Entity: CCorporation, MinimumTaxGroup: No, Revenue: 9_000_000_00, OffersCoverage: c.offers, SubsidyMonths: c.months, AverageLastYear: c.average, FullTimeEmployees: c.count,
			Payroll: []PayrollYearInput{{Employees: 50, AnnualWages: 30_000_00, Frequency: Biweekly, ReemploymentRate: 2700}}})
		if err != nil {
			t.Errorf("%s: %v", c.name, err)
			continue
		}
		var got Money
		for _, l := range y.Lines {
			if l.Rule == "AcaPaymentNoCoverageYear" {
				got = l.Amount
			}
		}
		if got != c.want {
			t.Errorf("%s: %v, want %v", c.name, got, c.want)
		}
		for _, part := range []string{months, average, count} {
			if said := strings.Contains(strings.Join(y.Assumptions, "\n"), part); said != (part == c.says) {
				t.Errorf("%s: the answer says %q: %v", c.name, part, said)
			}
		}
	}
}

// A year is part of the question and of the answer. Nothing that is left out is filled in, and a misspelled member of a JSON request is refused.
func TestYearIsStated(t *testing.T) {
	read := func(text string) (Year, error) {
		var in YearInput
		if err := json.Unmarshal([]byte(text), &in); err != nil {
			return Year{}, err
		}
		return ComputeYear(in)
	}
	if y, err := read(`{"year":2026,"entity":"s_corporation","revenue":10000000}`); err != nil || y.Year != 2026 {
		t.Errorf("2026: %d, %v", y.Year, err)
	}
	for name, text := range map[string]string{
		"another year":      `{"year":2027,"entity":"s_corporation","revenue":10000000}`,
		"no year":           `{"entity":"s_corporation","revenue":10000000}`,
		"a misspelled fact": `{"year":2026,"entity":"s_corporation","revenue":10000000,"subsidisedMonths":3}`,
		"no school value":   `{"year":2026,"entity":"s_corporation","realProperty":20000000,"area":"0100 Miami"}`,
	} {
		if y, err := read(text); err == nil {
			t.Errorf("%s: accepted with %v", name, y.Business)
		}
	}
	// A program in Go is held to the same.
	for name, in := range map[string]YearInput{
		"no year":         {Entity: SCorporation, Revenue: 100_000_00},
		"no school value": {Year: 2026, Entity: SCorporation, RealProperty: 200_000_00, Area: "0100 Miami"},
	} {
		if y, err := ComputeYear(in); err == nil {
			t.Errorf("%s in Go: accepted with %v", name, y.Business)
		}
	}
}

// A total that contains sales taxes on a year's sales is an estimate and says so. One of wages withheld is not.
func TestTotalsCarryTheEstimateMark(t *testing.T) {
	for _, c := range []struct {
		name string
		in   YearInput
		want map[Government]bool
	}{
		{"goods", YearInput{TaxableGoods: 90_000_00}, map[Government]bool{Florida: true, MiamiDade: true}},
		{"no sales", YearInput{Payroll: []PayrollYearInput{{Employees: 1, AnnualWages: 30_000_00, Frequency: Biweekly, ReemploymentRate: 2700}}}, nil},
	} {
		c.in.Year, c.in.Entity = 2026, SCorporation
		y, err := ComputeYear(c.in)
		if err != nil {
			t.Errorf("%s: %v", c.name, err)
			continue
		}
		if y.CollectedIsEstimate != (len(c.want) > 0) || y.Collected == 0 {
			t.Errorf("%s: %v collected, estimate %v", c.name, y.Collected, y.CollectedIsEstimate)
		}
		for _, g := range y.Totals {
			if g.CollectedIsEstimate != c.want[g.Government] {
				t.Errorf("%s, %s: estimate %v", c.name, g.Government, g.CollectedIsEstimate)
			}
		}
	}
}

// Each field of Form W-4 changes the tax withheld in its own way, so two swapped fields cannot pass. Pay is $1,000 a week, $52,000 a year. The amounts follow
// Worksheet 1A of Pub. 15-T (2026): for a single person $52,000 - $8,600 = $43,400, on which the table gives $1,240 + 12% x $23,500 = $4,060, or $78.08 a week.
func TestEachFieldOfFormW4(t *testing.T) {
	for _, c := range []struct {
		name string
		w4   W4
		want Money
	}{
		{"nothing", W4{}, 78_08},
		// $52,000 - $12,900 = $39,100: 10% x $19,800 = $1,980.
		{"Step 1(c), jointly", W4{Status: WithholdJoint}, 38_08},
		// $43,400: $1,770 + 12% x $10,150 = $2,988.
		{"Step 1(c), head of household", W4{Status: WithholdHeadOfHousehold}, 57_46},
		// $52,000 in the other table: $2,900 + 22% x $18,750 = $7,025.
		{"Step 2(c)", W4{TwoJobs: true}, 135_10},
		// $1,040 / 52 = $20 less.
		{"Step 3", W4{Credits: 1_040_00}, 58_08},
		// $48,600: $1,240 + 12% x $28,700 = $4,684.
		{"Step 4(a)", W4{OtherIncome: 5_200_00}, 90_08},
		// $38,200: $1,240 + 12% x $18,300 = $3,436.
		{"Step 4(b)", W4{Deductions: 5_200_00}, 66_08},
		{"Step 4(c)", W4{Extra: 7_00}, 85_08},
	} {
		p, err := ComputePaycheck(PaycheckInput{Wages: 1_000_00, Frequency: Weekly, W4: c.w4, ReemploymentRate: 2700})
		if err != nil {
			t.Errorf("%s: %v", c.name, err)
			continue
		}
		y, err := ComputePayrollYear(PayrollYearInput{Employees: 1, AnnualWages: 52_000_00, Frequency: Weekly, W4: c.w4, ReemploymentRate: 2700})
		if err != nil {
			t.Errorf("%s: %v", c.name, err)
			continue
		}
		if got := p.Lines[0]; got.Rule != "FederalIncomeTaxWithheld" || got.Amount != c.want {
			t.Errorf("%s: %s %v, want %v", c.name, got.Rule, got.Amount, c.want)
		}
		if i := slices.IndexFunc(y.Lines, func(l Line) bool { return l.Rule == "YearIncomeTaxWithheld" }); i < 0 || y.Lines[i].Amount != 52*c.want {
			t.Errorf("%s, for a year: line %d, want %v", c.name, i, 52*c.want)
		}
	}
	// An employee who claims exemption (IRC 3402(n)): only $62.00 and $14.50 are taken out of $1,000, no matter what else the form says (round 7 of the theorem checks).
	x, err := ComputePaycheck(PaycheckInput{Wages: 1_000_00, Frequency: Weekly, W4: W4{Extra: 7_00}, ClaimsExempt: true, ReemploymentRate: 2700})
	if err != nil || x.Withheld != 76_50 || x.Net != 923_50 || slices.ContainsFunc(x.Lines, func(l Line) bool { return l.Rule == "FederalIncomeTaxWithheld" }) {
		t.Errorf("exempt: %v withheld, %v paid out, %v", x.Withheld, x.Net, err)
	}
	// The case that a planted swap of credits and other income passed (round 2 of the theorem checks): $200 a day, credits of $1,000.
	p, err := ComputePaycheck(PaycheckInput{Wages: 200_00, Frequency: 260, W4: W4{Credits: 1_000_00}, ReemploymentRate: 2700})
	if err != nil || p.Lines[0].Amount != 11_77 {
		t.Errorf("a day's pay with credits: %v, %v; want $11.77", p.Lines[0].Amount, err)
	}
}

// Every condition of a rule behind a line is asked, decided by an input, or in the answer. The lodging and licence conditions of the resort cities are asked for one
// sale and open in a business year.
func TestOpenConditions(t *testing.T) {
	open := func(cs []OpenCondition, rule, words string) bool {
		return slices.ContainsFunc(cs, func(c OpenCondition) bool {
			return slices.Contains(c.Rules, rule) && strings.Contains(c.Text+c.Quote, words)
		})
	}
	y, err := ComputeYear(YearInput{Year: 2026, Entity: SCorporation, RoomSales: 90_000_00, FoodSales: 50_000_00, Place: BalHarbour})
	if err != nil {
		t.Fatal(err)
	}
	s, err := ComputeSale(ordinarySale(saleCases["a meal in Bal Harbour"]))
	if err != nil {
		t.Fatal(err)
	}
	p, err := ComputePaycheck(PaycheckInput{Wages: 1_000_00, Frequency: Weekly, ReemploymentRate: 2700})
	if err != nil {
		t.Fatal(err)
	}
	staff := PayrollYearInput{Employees: 1, AnnualWages: 52_000_00, Frequency: Weekly, ReemploymentRate: 2700}
	payroll, err := ComputePayrollYear(staff)
	if err != nil {
		t.Fatal(err)
	}
	withStaff, err := ComputeYear(YearInput{Year: 2026, Entity: SCorporation, Revenue: 90_000_00, OffersCoverage: true, Payroll: []PayrollYearInput{staff}})
	if err != nil {
		t.Fatal(err)
	}
	// The question of theorem round 8: a veterans' organization owes no homeless and domestic violence tax on a meal of $100.
	if s, err := ComputeSale(ordinarySale(SaleInput{Kind: Food, Price: 100_00, Place: Elsewhere, ServesAlcohol: true, Veterans: true, Opened: OpenBefore, RevenueLastYear: 900_000_00})); err != nil || s.Tax != 7_00 {
		t.Errorf("a veterans' organization: %v %v, want $7.00", s.Tax, err)
	}
	for _, c := range []struct {
		name  string
		in    []OpenCondition
		rule  string
		words string
		want  bool
	}{
		{"rooms of a year", y.OpenConditions, "BalHarbourResortTaxRooms", "hotel, motel, or apartment house", true},
		{"food of a year", y.OpenConditions, "BalHarbourResortTaxFood", "to have a license", true},
		{"an employee of a business year who claims exemption", withStaff.OpenConditions, "YearIncomeTaxWithheld", "claimed to be exempt from income tax withholding", true},
		{"an employee of a payroll year who claims exemption", payroll.OpenConditions, "YearIncomeTaxWithheld", "claimed to be exempt from income tax withholding", true},
		{"a city that is not in the answer", y.OpenConditions, "SurfsideResortTaxFood", "", false},
		{"one meal, where the licence was asked", s.OpenConditions, "BalHarbourResortTaxFood", "to have a license", false},
		{"a paycheck", p.OpenConditions, "FloridaReemploymentTax", "At least one quarterly payroll", true},
	} {
		if got := open(c.in, c.rule, c.words); got != c.want {
			t.Errorf("%s: %s with %q is open: %v, want %v", c.name, c.rule, c.words, got, c.want)
		}
	}
	for plan, list := range kernel.OpenConditions {
		for _, o := range list {
			if len(o.Rules) == 0 || o.Condition.Text == "" || o.Condition.Quote == "" {
				t.Errorf("%s: %+v", plan, o)
			}
			for _, r := range o.Rules {
				if _, ok := kernel.Lookup(r); !ok {
					t.Errorf("%s: no rule %s", plan, r)
				}
			}
		}
	}
}

// The cases of review 010: a rule refuses them, and the answer for a whole sale or purchase must not give an amount for them either.
func TestExcludedCases(t *testing.T) {
	sale := func(id string, in SaleInput) error {
		in = ordinarySale(in)
		if in.Answers[id] != No {
			t.Errorf("%s is not among the answers", id)
		}
		in.Answers[id] = Yes
		_, err := ComputeSale(in)
		return err
	}
	closing := func(id string, in ClosingInput) error {
		in = ordinaryClosing(in)
		if in.Answers[id] != No {
			t.Errorf("%s is not among the answers", id)
		}
		in.Answers[id] = Yes
		_, err := ComputeClosing(in)
		return err
	}
	for _, c := range []struct {
		name, id string
		err      error
	}{
		{"a construction loan of $300,000 with $200,000 not yet drawn", "futureAdvances", closing("futureAdvances", ClosingInput{Price: 300_000_00, Mortgage: 300_000_00})},
		{"a marital home in a divorce", "exemptDeed", closing("exemptDeed", ClosingInput{Price: 500_000_00, SingleFamily: true})},
		{"a boat delivered in Collier County", "elsewhere", sale("elsewhere", SaleInput{Kind: Boat, Price: 10_000_00})},
		{"a boat that a nonresident takes away", "boatLeaves", sale("boatLeaves", SaleInput{Kind: Boat, Price: 100_000_00})},
		{"prepaid minutes", "prepaid", sale("prepaid", SaleInput{Kind: Goods, Price: 6_000_00})},
		{"goods delivered in Collier County", "elsewhere", sale("elsewhere", SaleInput{Kind: Goods, Price: 6_000_00})},
		{"a room for a soldier on active duty", "exemptGuest", sale("exemptGuest", SaleInput{Kind: Room, Price: 100_00, Place: Elsewhere})},
	} {
		var q *QuestionsError
		if !errors.As(c.err, &q) || len(q.Refusals) != 1 || q.Refusals[0].Code != OutOfScope || q.Refusals[0].Question.ID != c.id {
			t.Errorf("%s: %v, want a refusal by %s", c.name, c.err, c.id)
		}
	}
	// An employer that pays the state back for benefits owes no reemployment tax. A paycheck does not ask, so the answer says that nobody checked it.
	p, err := ComputePaycheck(PaycheckInput{Wages: 1_000_00, Frequency: Weekly, ReemploymentRate: 2700})
	if err != nil || !slices.ContainsFunc(p.OpenConditions, func(c OpenCondition) bool {
		return slices.Contains(c.Rules, "FloridaReemploymentTax") && strings.Contains(c.Quote, "reimbursing employer")
	}) {
		t.Errorf("a reimbursing employer: %v, %v", p.OpenConditions, err)
	}
}
