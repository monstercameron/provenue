package engine

import (
	"errors"
	"fmt"
	"maps"
	"slices"
	"strings"
	"time"

	"github.com/monstercameron/provenue/tax"
)

// Group is a number of employees with the same pay and the same tax form.
type Group struct {
	Name  string
	Count int64
	// Monthly is the pay of one employee for one month.
	Monthly Money
	W4      tax.W4
	// Paid is what one employee has received this year.
	Paid Money
}

// Job is a customer's enquiry that has no price yet.
type Job struct {
	Customer, What string
	Pieces         int64
	// PieceCost is what one piece costs to make, without the staff's normal hours.
	PieceCost Money
	// Wanted is the amount that should be left after all taxes, as a first proposal.
	Wanted Money
}

// Facts are the invented circumstances of the company. None of them comes from a law.
type Facts struct {
	Name, Business, City string
	// Area is the position of the city in the Property Appraiser's chart.
	Area  int64
	Staff []Group
	// NewHire is the person the company thinks about hiring. HireSales and HireMaterials are the extra orders and costs of one month with that person.
	NewHire                  Group
	HireSales, HireMaterials Money
	// FullTime is the number of full-time employees in each finished month of this year; FullTimeLastYear is the sum over last year.
	FullTime         []int64
	FullTimeLastYear int64
	// ReemploymentRate is the rate on the state's notice to this company, per 100,000.
	ReemploymentRate int64
	// PayrollTaxLookback is the payroll tax the company reported in the year that decides how often it must deposit.
	PayrollTaxLookback Money
	// ProfitSoFar is this year's profit up to September before income taxes; IncomeLastYear is last year's taxable income.
	ProfitSoFar, IncomeLastYear Money
	// BuildingLastYear and Building are the taxable values of the workshop.
	BuildingLastYear, Building Money
	// Sales are the orders to be delivered each month, from the September already invoiced to December. Every piece in them costs less than the price at
	// which the county's sales surtax stops.
	Sales     [Months + 1]Money
	Materials [Months]Money
	Overheads Money
	Jobs      [Months]Job
	VanPrice  Money
	FreeCash  Money
}

// Months is how many months the visitor runs.
const Months = 3

// Settled is the month number after the last one, when the remaining bills are paid.
const Settled = Months

// first is the first day of the first month.
var first = time.Date(2026, time.October, 1, 0, 0, 0, 0, time.UTC)

// start is the first day of month i, counted from October 2026. Negative numbers are earlier months.
func start(i int) time.Time { return first.AddDate(0, i, 0) }

// MonthName is the name of month i, for example "October 2026".
func MonthName(i int) string { return start(i).Format("January 2006") }

func short(i int) string { return start(i).Format("January") }

// Example is the company of the demo.
func Example() Facts {
	const city = "Doral"
	return Facts{
		Name: "Mangrove Table Company", Business: "makes tables and benches for restaurants and offices", City: city,
		Area: int64(slices.IndexFunc(tax.Areas(), func(a string) bool { return strings.HasSuffix(a, city) })),
		Staff: []Group{
			{Name: "Table makers", Count: 34, Monthly: 3_900_00, W4: tax.W4{Status: tax.WithholdSingle}},
			{Name: "Senior makers", Count: 12, Monthly: 5_100_00, W4: tax.W4{Status: tax.WithholdJoint}},
			{Name: "Office", Count: 4, Monthly: 7_200_00, W4: tax.W4{Status: tax.WithholdHeadOfHousehold}},
		},
		NewHire:   Group{Name: "New table maker", Count: 1, Monthly: 4_200_00, W4: tax.W4{Status: tax.WithholdSingle}},
		HireSales: 8_600_00, HireMaterials: 1_700_00,
		FullTime: []int64{49, 49, 50, 50, 50, 50, 50, 50, 50}, FullTimeLastYear: 556,
		ReemploymentRate: 1200, PayrollTaxLookback: 571_000_00,
		ProfitSoFar: 312_000_00, IncomeLastYear: 298_000_00,
		BuildingLastYear: 2_150_000_00, Building: 2_300_000_00,
		Sales:     [Months + 1]Money{341_000_00, 338_000_00, 352_000_00, 345_000_00},
		Materials: [Months]Money{60_500_00, 63_000_00, 61_800_00}, Overheads: 14_000_00,
		Jobs: [Months]Job{
			{Customer: "A law office", What: "one long conference table", Pieces: 1, PieceCost: 5_350_00, Wanted: 2_000_00},
			{Customer: "A café", What: "24 small tables", Pieces: 24, PieceCost: 212_00, Wanted: 1_800_00},
			{Customer: "A school", What: "15 benches", Pieces: 15, PieceCost: 318_00, Wanted: 1_500_00},
		},
		VanPrice: 64_000_00, FreeCash: 45_000_00,
	}
}

// Due is a tax that is owed, with the day on which it must be paid. Its amount lies in the reserve.
type Due struct {
	ID, Name string
	Gov      tax.Government
	Account  Account
	// Date is the last day to pay, as 2026-10-20.
	Date   string
	Amount Money
	// Why holds the questions behind the amount.
	Why []Ask
}

// Payment is a tax that was paid.
type Payment struct {
	Due
	Month int
	// Aside is what lay in the reserve for this tax when it was paid.
	Aside Money
}

// Company is the state of the game. Its methods change it; the methods that start with Consider only look.
type Company struct {
	Facts Facts
	// Month is 0 for October to 2 for December, and Settled at the end.
	Month  int
	Ledger Ledger
	Dues   []Due
	Paid   []Payment
	// Staff is everyone employed now. FullTime counts the full-time employees of every month this year for which wages were paid.
	Staff    []Group
	FullTime []int64
	// HireMonth is the month in which the new employee starts, or NoHire.
	HireMonth int
	// PayrollDone, JobDone and VanBought are the decisions already taken; the first two start again every month.
	PayrollDone, JobDone, VanBought bool
	PropertyPaid                    bool
	// Lowest is the smallest amount of free cash since the start, and LowestMonth when that was.
	Lowest      Money
	LowestMonth int

	calendar []tax.Deadline
	desk     desk
}

// NoHire says that nobody new is hired.
const NoHire = -1

// New sets the company up at the beginning of October 2026. The debts and reserves of the opening day are computed from the facts by the same rules that
// run the later months.
func New(f Facts) (*Company, error) {
	c := &Company{Facts: f, Staff: slices.Clone(f.Staff), FullTime: slices.Clone(f.FullTime), HireMonth: NoHire}
	c.Ledger.balance = map[Account]Money{}
	for i := range c.Staff {
		c.Staff[i].Paid = c.Staff[i].Monthly * Money(len(f.FullTime))
	}
	// The dates come from the calendar of package tax. The amounts in this question only say which taxes the company has.
	y, err := tax.ComputeYear(tax.YearInput{Year: 2026, Entity: tax.CCorporation, MinimumTaxGroup: tax.No, Payroll: []tax.PayrollYearInput{{Employees: 1, AnnualWages: 12_00, Frequency: tax.Monthly,
		ReemploymentRate: f.ReemploymentRate}}, TaxableGoods: 1_00, RealProperty: 1_00, RealPropertySchools: new(tax.Money(1_00)), Area: tax.Areas()[f.Area]})
	if err != nil {
		return nil, err
	}
	c.calendar = y.Calendar

	c.Month = -1 // the opening entries belong to the time before October
	asked := c.ordersTax(-1, f.Sales[0])
	september := asked.Money()
	invoiced, err := add(f.Sales[0], september)
	if err != nil {
		return nil, err
	}
	c.post("The books on October 1", Posting{Bank, f.FreeCash}, Posting{Receivables, invoiced}, Posting{Opening, -f.FreeCash - invoiced})
	c.owe(c.salesDue(-1).because(asked), Opening, september, "Sales tax on the September invoices")

	estimate := c.propertyEstimate()
	// One tenth a month from January fills the reserve by the end of October, before the bill comes.
	c.owe(c.propertyDue().because(estimate...), Opening, estimate[1].Money()*9/10, "Property tax put aside from January to September")

	// Three of the four estimated payments were made in April, June and September. Each was a quarter of last year's tax.
	for _, t := range c.incomeTaxes(f.ProfitSoFar) {
		quarter := t.instalment
		c.owe(t.fourth, Opening, quarter, t.fourth.Name)
		c.owe(t.rest, Opening, t.year-t.estimates, t.rest.Name)
	}
	c.Month = 0
	c.openMonth()
	c.Lowest, c.LowestMonth = c.Free(), 0
	return c, c.err()
}

func (c *Company) err() error { return c.desk.err }

// fail records the first error.
func (c *Company) fail(err error) {
	if c.desk.err == nil {
		c.desk.err = err
	}
}

// Clone copies the company, so that the engine can try something on the copy.
func (c *Company) Clone() *Company {
	d := *c
	d.Ledger.Entries = slices.Clone(c.Ledger.Entries)
	d.Ledger.balance = maps.Clone(c.Ledger.balance)
	d.Dues, d.Paid = slices.Clone(c.Dues), slices.Clone(c.Paid)
	d.Staff, d.FullTime = slices.Clone(c.Staff), slices.Clone(c.FullTime)
	return &d
}

// Free is the money the company may spend. InBank is what the bank shows: free money and tax money together.
func (c *Company) Free() Money { return c.Ledger.Balance(Bank) }

// Aside is the money put aside for taxes.
func (c *Company) Aside() Money { return c.Ledger.Balance(Reserve) }

// InBank is the balance the bank shows.
func (c *Company) InBank() Money { return c.Free() + c.Aside() }

// People is the number of employees now.
func (c *Company) People() (n int64) {
	for _, g := range c.Staff {
		n += g.Count
	}
	return n
}

// Profit is this year's profit before income taxes.
func (c *Company) Profit() Money {
	p := c.Facts.ProfitSoFar
	for _, a := range []Account{Sales, Materials, Overheads, Wages, EmployerTaxes, PropertyTaxCost} {
		p -= c.Ledger.Balance(a)
	}
	return p
}

func (c *Company) post(text string, ps ...Posting) {
	if c.desk.err != nil {
		return
	}
	c.check(c.Ledger.post(c.Month, text, ps...))
	if free := c.Free(); free < c.Lowest {
		c.Lowest, c.LowestMonth = free, c.Month
	}
}

// check records an error, if there is one.
func (c *Company) check(err error) {
	if err != nil {
		c.fail(err)
	}
}

// owe records a tax as a debt and moves the same amount from free cash into the reserve, in one entry. A negative amount lowers both.
func (c *Company) owe(d Due, cost Account, amount Money, text string) {
	debt := []Posting{{cost, amount}, {d.Account, -amount}, {Reserve, amount}, {Bank, -amount}}
	if cost == Opening {
		// On the opening day the reserve is already full; it is not taken out of the free cash of that day.
		debt = []Posting{{Reserve, amount}, {d.Account, -amount}}
	}
	c.post(text, debt...)
	c.remember(d, amount)
}

// because adds the questions behind an amount.
func (d Due) because(asks ...Ask) Due {
	d.Why = asks
	return d
}

func (c *Company) remember(d Due, amount Money) {
	if amount == 0 || c.desk.err != nil {
		return
	}
	i := slices.IndexFunc(c.Dues, func(x Due) bool { return x.ID == d.ID })
	if i < 0 {
		i = len(c.Dues)
		fresh := d
		fresh.Why = nil
		c.Dues = append(c.Dues, fresh)
	}
	c.Dues[i].Amount += amount
	if len(d.Why) > 0 {
		if d.Account == SalesTaxOwed {
			d.Why = slices.Concat(c.Dues[i].Why, d.Why) // each invoice adds its own tax
		}
		c.Dues[i].Why = d.Why
	}
	if c.Dues[i].Amount < 0 {
		c.fail(fmt.Errorf("engine: %s would be negative", d.Name))
	}
	if c.Dues[i].Amount == 0 {
		c.Dues = slices.Delete(c.Dues, i, i+1)
	}
	slices.SortStableFunc(c.Dues, func(a, b Due) int { return strings.Compare(a.Date, b.Date) })
}

// due finds a debt by its id.
func (c *Company) due(id string) (Due, bool) {
	i := slices.IndexFunc(c.Dues, func(x Due) bool { return x.ID == id })
	if i < 0 {
		return Due{}, false
	}
	return c.Dues[i], true
}

// pay pays a debt from the reserve. bill is the amount on the return or the bill; it must be exactly what was put aside.
func (c *Company) pay(id string, bill Money) {
	d, ok := c.due(id)
	if !ok || c.desk.err != nil {
		if bill != 0 {
			c.fail(fmt.Errorf("engine: nothing was put aside for %s", id))
		}
		return
	}
	if d.Amount != bill {
		c.fail(fmt.Errorf("engine: %s put aside for %s, but the bill is %s", d.Amount, d.Name, bill))
		return
	}
	c.post("Paid: "+d.Name, Posting{d.Account, bill}, Posting{Reserve, -bill})
	c.remember(d, -bill)
	c.Paid = append(c.Paid, Payment{Due: d, Month: c.Month, Aside: d.Amount})
}

// date finds the first deadline of a form on or after a day in the calendar of package tax.
func (c *Company) date(form string, gov tax.Government, from string) string {
	for _, d := range c.calendar {
		if d.Form == form && d.Gov == gov && d.Date >= from {
			return d.Date
		}
	}
	c.fail(fmt.Errorf("engine: the calendar has no date for %s after %s", form, from))
	return ""
}

func iso(t time.Time) string { return t.Format(time.DateOnly) }

func (c *Company) salesDue(month int) Due {
	return Due{ID: "sales " + iso(start(month)), Name: "Sales tax for " + short(month), Gov: tax.Florida, Account: SalesTaxOwed,
		Date: c.date("Form DR-15", tax.Florida, iso(start(month+1)))}
}

// ordersTax is the sales tax on a month's regular orders.
func (c *Company) ordersTax(month int, sales Money) Ask {
	return c.desk.ask(short(month)+"'s regular orders, many small items", "salesTaxHere_correct", "MiamiDadeSalesTax", int64(sales), 0)
}

// propertyEstimate is last year's property tax bill and its price in November. It stands in for this year's bill until that arrives.
func (c *Company) propertyEstimate() []Ask {
	v := int64(c.Facts.BuildingLastYear)
	bill := c.desk.ask("Last year's bill, because this year's comes in November", "bill_near_exact", "PropertyTaxBill2025", v, v, c.Facts.Area)
	return []Ask{bill, c.desk.ask("The same bill, paid in November. One tenth is put aside each month until October", "discounted_correct", "FloridaPropertyTaxPayment", bill.Value, noticeDay, propertyDay(1), 0)}
}

func (c *Company) propertyDue() Due {
	// The first date of the bill in the new year is the last day to pay.
	return Due{ID: "property", Name: "Property tax for 2026", Gov: tax.MiamiDade, Account: PropertyTaxOwed, Date: c.date("Tax bill", tax.MiamiDade, iso(start(Months)))}
}

// wholeYear is the apportionment fraction of a corporation that does business only in Florida, as the rules' descriptions define it.
const wholeYear = 1_000_000

// The example belongs to no group and has a full tax year.
const noGroup, fullYear = 0, 0

// The Florida tax of a year is deducted from the federal income of the same year.
const sameYear = 0

// incomeTax is one of the two income taxes: the tax on the year so far, the size of one estimated payment, and the two debts that are left.
type incomeTax struct {
	// year is the tax on the profit so far, instalment the fourth estimated payment, and estimates all four together.
	year, instalment, estimates Money
	fourth, rest                Due
}

// incomeTaxes works out both income taxes on a profit.
func (c *Company) incomeTaxes(profit Money) [2]incomeTax {
	d, last := &c.desk, int64(c.Facts.IncomeLastYear)
	december := iso(start(2))
	year := "This year's profit up to the last finished month"
	fed := d.ask(year, "corporate_order", "FederalCorporateTaxAfterFlorida", int64(profit), wholeYear, noGroup, fullYear, 0, sameYear, 0)
	fl := d.ask(year, "corporateTax_correct", "FloridaCorporateIncomeTax", int64(profit), wholeYear, noGroup, fullYear, 0)
	fedLast := d.ask("Last year's income", "corporate_order", "FederalCorporateTaxAfterFlorida", last, wholeYear, noGroup, fullYear, 0, sameYear, 0)
	flLast := d.ask("Last year's income", "corporateTax_correct", "FloridaCorporateIncomeTax", last, wholeYear, noGroup, fullYear, 0)
	// The plan takes last year's figures only, and it is proved that its payments are enough whatever this year brings. Last year was the best of three.
	plan, err := tax.ComputeEstimates(tax.EstimateInput{FederalTaxLastYear: fedLast.Money(), FloridaIncomeLastYear: Money(last), LastYearCounts: true, LargestIncome: Money(last)})
	if err != nil {
		c.check(err)
		return [2]incomeTax{}
	}
	part := func(theorem string, l tax.Line) Ask {
		return d.ask("The fourth estimated payment", theorem, l.Rule, l.Args...)
	}
	fedPart, flPart := part("safeInstallment_enough", plan.Federal[3]), part("floridaSafe_enough", plan.Florida[3])
	at := func(id, name string, g tax.Government, form string, why ...Ask) Due {
		return Due{ID: id, Name: name, Gov: g, Account: IncomeTaxOwed, Date: c.date(form, g, december), Why: why}
	}
	return [2]incomeTax{
		{fed.Money(), fedPart.Money(), plan.FederalTotal,
			at("federal estimate", "Federal income tax, fourth estimated payment", tax.Federal, "Estimated tax", fedLast, fedPart),
			at("federal rest", "Federal income tax, rest of the year's tax", tax.Federal, "Form 1120", fed, fedPart)},
		{fl.Money(), flPart.Money(), plan.FloridaTotal,
			at("florida estimate", "Florida income tax, fourth estimated payment", tax.Florida, "Form F-1120ES", flLast, flPart),
			at("florida rest", "Florida income tax, rest of the year's tax", tax.Florida, "Form F-1120", fl, flPart)},
	}
}

// ErrNotNow reports a decision that is not open at this moment.
var ErrNotNow = errors.New("engine: this decision is not open now")
