package engine

import (
	"fmt"
	"slices"

	"github.com/monstercameron/provenue/tax"
)

// noticeDay is the position of November 1 in the property tax rules, which count the days of the bill from there. The example's bill comes on that day.
const noticeDay = 1

// propertyDay is the position of the last day of month i.
func propertyDay(i int) int64 {
	return int64(start(i+1).Sub(start(1)).Hours()) / 24
}

// openMonth books what happens before the visitor decides anything.
func (c *Company) openMonth() {
	c.PayrollDone, c.JobDone = false, false
	owing := c.Ledger.Balance(Receivables)
	c.post("Customers pay last month's invoices", Posting{Bank, owing}, Posting{Receivables, -owing})
	if c.Month == 1 {
		c.planProperty(c.Month, "The property tax bill arrives")
	}
}

// PropertyBill is the bill for the workshop before any discount.
func (c *Company) PropertyBill() Money {
	v := int64(c.Facts.Building)
	return c.desk.money("PropertyTaxBill2026", v, v, c.Facts.Area)
}

// planProperty makes the reserve for property tax equal to what the bill costs if it is paid at the end of month m.
func (c *Company) planProperty(m int, text string) {
	v := int64(c.Facts.Building)
	bill := c.desk.ask("This year's bill", "bill_near_exact", "PropertyTaxBill2026", v, v, c.Facts.Area)
	need := c.desk.ask("The bill, paid at the end of "+short(m), "discounted_correct", "FloridaPropertyTaxPayment", bill.Value, noticeDay, propertyDay(m), 0)
	have, _ := c.due("property")
	c.owe(c.propertyDue().because(bill, need), PropertyTaxCost, need.Money()-have.Amount, text)
}

// PayrollLine is one tax on a month's payroll, added up over all employees.
type PayrollLine struct {
	Name, Rule string
	PaidBy     tax.Party
	Amount     Money
}

// Payroll is one month's payroll.
type Payroll struct {
	Advice
	People                             int64
	Gross, Net, Withheld, EmployerTax  Money
	Deposit                            Money
	Lines                              []PayrollLine
	groups                             []paidGroup
	unemployment                       []unemployment
	employeeShare, withheldIncomeTaxes Money
}

type paidGroup struct {
	Group
	check tax.Paycheck
}

// unemployment is one of the two unemployment taxes. They are not taxes on a paycheck: one return covers a quarter and the other a year, so the amount put
// aside is the tax on all pay of the period so far, less what is already there.
type unemployment struct {
	due    Due
	amount Money
}

// staffNow is everyone who works in the present month.
func (c *Company) staffNow() []Group {
	if c.HireMonth == c.Month && !c.PayrollDone {
		return append(slices.Clone(c.Staff), c.Facts.NewHire)
	}
	return c.Staff
}

// ConsiderPayroll works out this month's payroll without booking it.
func (c *Company) ConsiderPayroll() (Payroll, error) {
	var p Payroll
	if c.Month >= Settled || c.PayrollDone {
		return p, ErrNotNow
	}
	d := &desk{}
	at := map[string]int{}
	for _, g := range c.staffNow() {
		check, err := tax.ComputePaycheck(tax.PaycheckInput{Wages: g.Monthly, YTDWages: g.Paid, Frequency: tax.Monthly, W4: g.W4, ReemploymentRate: c.Facts.ReemploymentRate})
		if err != nil {
			return p, err
		}
		n := Money(g.Count)
		p.groups = append(p.groups, paidGroup{g, check})
		p.People += g.Count
		p.Gross += g.Monthly * n
		p.Net += check.Net * n
		p.Withheld += check.Withheld * n
		for _, l := range check.Lines {
			i, seen := at[l.Rule]
			if !seen {
				i = len(p.Lines)
				at[l.Rule] = i
				p.Lines = append(p.Lines, PayrollLine{Name: l.Name, Rule: l.Rule, PaidBy: l.PaidBy})
			}
			p.Lines[i].Amount += l.Amount * n
		}
	}
	line := func(rule string) *PayrollLine { return &p.Lines[at[rule]] }
	u := c.unemploymentTaxes(d, p.groups)
	p.unemployment = u[:]
	line("FutaTax").Amount, line("FloridaReemploymentTax").Amount = p.unemployment[0].amount, p.unemployment[1].amount
	p.withheldIncomeTaxes = line("FederalIncomeTaxWithheld").Amount
	p.employeeShare = p.Withheld - p.withheldIncomeTaxes
	p.Deposit = p.Withheld + line("SocialSecurityEmployer").Amount + line("MedicareEmployer").Amount
	p.EmployerTax = p.Gross - p.Net - p.Withheld // zero, unless an employee asked for more tax than the pay can bear
	for _, l := range p.Lines {
		if l.PaidBy == tax.Business {
			p.EmployerTax += l.Amount
		}
	}
	c.advisePayroll(d, &p)
	return p, d.err
}

// unemploymentTaxes returns the federal and the state tax to add for the groups paid this month.
func (c *Company) unemploymentTaxes(d *desk, groups []paidGroup) [2]unemployment {
	quarterStart := Money(len(c.Facts.FullTime))
	var federal, state Money
	for _, g := range groups {
		before := Money(0) // what one employee had earned when the quarter began
		if g.Name != c.Facts.NewHire.Name {
			before = g.Monthly * quarterStart
		}
		quarter, n := g.Paid-before, Money(g.Count)
		futa := func(paid Money) Money { return d.money("FutaTax", int64(paid), 0, 0) }
		reemployment := func(paid Money) Money {
			return d.money("FloridaReemploymentTax", int64(paid), int64(before), c.Facts.ReemploymentRate)
		}
		federal += n * (futa(g.Paid+g.Monthly) - futa(g.Paid))
		state += n * (reemployment(quarter+g.Monthly) - reemployment(quarter))
	}
	after := iso(start(Months))
	var why [2][]Ask
	if n := c.Facts.NewHire; slices.ContainsFunc(groups, func(g paidGroup) bool { return g.Name == n.Name }) {
		paid := int64(c.newHirePaid() + n.Monthly)
		about := "The new employee's pay so far. Everyone else passed the yearly limit long ago"
		why[0] = []Ask{d.ask(about, "futa_correct", "FutaTax", paid, 0, 0)}
		why[1] = []Ask{d.ask(about, "reemployment_correct", "FloridaReemploymentTax", paid, 0, c.Facts.ReemploymentRate)}
	}
	return [2]unemployment{
		{Due{ID: "futa", Name: "Federal unemployment tax for 2026", Gov: tax.Federal, Account: JoblessTaxOwed, Date: c.date("Form 940", tax.Federal, after), Why: why[0]}, federal},
		{Due{ID: "reemployment", Name: "Florida reemployment tax, last quarter", Gov: tax.Florida, Account: JoblessTaxOwed, Date: c.date("Form RT-6", tax.Florida, after), Why: why[1]}, state},
	}
}

func (c *Company) advisePayroll(d *desk, p *Payroll) {
	cost := p.Gross + p.EmployerTax
	p.Headline = fmt.Sprintf("Pay %d people. The staff receive %s and governments %s.", p.People, p.Net, p.Withheld+p.EmployerTax)
	if cost > c.Free() {
		p.Verdict, p.Headline = Block, fmt.Sprintf("Not enough free cash: payroll costs %s and only %s is free.", cost, c.Free())
	}
	semi := d.ask("The company reported "+c.Facts.PayrollTaxLookback.String()+" of payroll tax in the year that counts", "semiweekly_iff", "IsSemiweeklyDepositor", int64(c.Facts.PayrollTaxLookback), 0)
	next := d.ask("This payroll's tax reaches "+p.Deposit.String(), "deposit_edges", "IsNextDayDepositDue", int64(p.Deposit))
	how := "monthly"
	if semi.Yes() {
		how = "semiweekly"
	}
	if next.Yes() {
		how = "next-day"
	}
	p.find("The deposit follows the "+how+" schedule. The software sends "+p.Deposit.String()+" on the next business day after payday. No schedule asks for it sooner.", semi, next)

	steps := d.steps("LateDepositPenalty", "lateDeposit_correct", []int64{int64(p.Deposit), 0, 0, 0}, 1, 0, 40, func(v int64) string { return fmt.Sprintf("Deposited %d days late", v) })
	if len(steps) > 1 {
		p.find(fmt.Sprintf("One day late could already cost %s. The software asked about 40 days, one by one: the penalty jumps %d times and reaches %s on day %d. The IRS drops such a penalty for a business that has filed and paid on time for three years; the software does not count on that.",
			steps[1].Money(), len(steps)-1, steps[len(steps)-1].Money(), steps[len(steps)-1].Args[1]), steps...)
	}
	person := d.ask("Nothing of the withheld tax is paid over, and the owner is responsible", "trustFund_correct", "TrustFundRecoveryPenalty", int64(p.withheldIncomeTaxes), int64(p.employeeShare), 0, 1)
	p.find(fmt.Sprintf("%s of this money is the employees'. If it were spent on something else, a person who is responsible for paying it over and willfully does not could owe %s in person. That is why it leaves the free cash today.", p.Withheld, person.Money()), person)
}

// steps asks a rule about every value of one argument from lo to hi and keeps the first answer and each answer that differs from the one before. This is how
// the engine finds the cliffs in a rule without knowing where they are.
func (d *desk) steps(rule, theorem string, args []int64, arg int, lo, hi int64, about func(int64) string) []Ask {
	var out []Ask
	for v := lo; v <= hi && d.err == nil; v++ {
		at := slices.Clone(args)
		at[arg] = v
		a := d.ask(about(v), theorem, rule, at...)
		if len(out) == 0 || a.Value != out[len(out)-1].Value {
			out = append(out, a)
		}
	}
	return out
}

// RunPayroll pays this month's wages, deposits the payroll taxes and puts the unemployment taxes aside.
func (c *Company) RunPayroll() error {
	p, err := c.ConsiderPayroll()
	if err != nil {
		return err
	}
	if p.Verdict == Block {
		return fmt.Errorf("engine: %s", p.Headline)
	}
	c.Staff = c.staffNow()
	employerShare := p.Deposit - p.Withheld
	month := short(c.Month)
	deposit := Due{ID: "payroll " + iso(start(c.Month)), Name: "Payroll tax for " + month, Gov: tax.Federal, Account: PayrollTaxOwed, Date: iso(start(c.Month+1).AddDate(0, 0, -1))}
	c.post(month+" wages", Posting{Wages, p.Gross}, Posting{Bank, -p.Net - p.Withheld}, Posting{Reserve, p.Withheld}, Posting{PayrollTaxOwed, -p.Withheld})
	c.remember(deposit, p.Withheld)
	c.owe(deposit, EmployerTaxes, employerShare, "Employer's share of Social Security and Medicare")
	for _, u := range p.unemployment {
		c.owe(u.due, EmployerTaxes, u.amount, u.due.Name)
	}
	c.pay(deposit.ID, p.Deposit)
	for i := range c.Staff {
		c.Staff[i].Paid += c.Staff[i].Monthly
	}
	c.FullTime = append(c.FullTime, c.People())
	c.PayrollDone = true
	return c.err()
}

// regular is what the present month's regular orders bring and what their materials cost.
func (c *Company) regular() (sales, materials Money) {
	sales, materials = c.Facts.Sales[c.Month+1], c.Facts.Materials[c.Month]
	if c.HireMonth != NoHire && c.HireMonth <= c.Month {
		sales, materials = sales+c.Facts.HireSales, materials+c.Facts.HireMaterials
	}
	return sales, materials
}

// ToCome is what the end of this month will still book: the orders to be invoiced, without sales tax, and the materials, rent, power and insurance to be
// paid. Both are zero when the year is closed. Until then the profit lacks them, and after the payroll it looks much too low.
func (c *Company) ToCome() (orders, costs Money) {
	if c.Month >= Settled {
		return 0, 0
	}
	orders, materials := c.regular()
	return orders, materials + c.Facts.Overheads
}

// FinishMonth delivers the month's orders, pays the ordinary costs and every tax that falls due, and brings the reserve for income tax up to date. After
// December it also pays what is left.
func (c *Company) FinishMonth() error {
	if c.Month >= Settled || !c.PayrollDone {
		return ErrNotNow
	}
	m := c.Month
	sales, materials := c.regular()
	c.post("Materials, rent, power and insurance", Posting{Materials, materials}, Posting{Overheads, c.Facts.Overheads}, Posting{Bank, -materials - c.Facts.Overheads})
	c.invoice(short(m)+" orders", sales, c.ordersTax(m, sales), 1)
	if m == 0 {
		// The last tenth of the estimate, before the bill comes in November.
		estimate := c.propertyEstimate()
		have, _ := c.due("property")
		c.owe(c.propertyDue().because(estimate...), PropertyTaxCost, estimate[1].Money()-have.Amount, "Property tax put aside for October")
	} else if !c.PropertyPaid {
		// This month's discount is gone, so the reserve must hold next month's price.
		c.planProperty(m+1, "Discount lost on the property tax")
	}
	c.reserveIncomeTax()
	c.payUntil(iso(start(m + 1)))
	c.Month++
	if c.Month < Settled {
		c.openMonth()
		return c.err()
	}
	return c.settle()
}

// invoice books a sale of some pieces with the same sales tax each. The customer pays next month.
func (c *Company) invoice(what string, net Money, perPiece Ask, pieces int64) {
	salesTax := perPiece.Money() * Money(pieces)
	total, err := add(net, salesTax)
	c.check(err)
	c.post("Invoiced: "+what, Posting{Receivables, total}, Posting{Sales, -net}, Posting{SalesTaxOwed, -salesTax}, Posting{Reserve, salesTax}, Posting{Bank, -salesTax})
	c.remember(c.salesDue(c.Month).because(perPiece), salesTax)
}

// reserveIncomeTax makes the reserve for the two income taxes equal to the tax on this year's profit so far, less what was paid.
func (c *Company) reserveIncomeTax() {
	for _, t := range c.incomeTaxes(c.Profit()) {
		left := t.year - 4*t.instalment
		have, _ := c.due(t.rest.ID)
		c.owe(t.rest, IncomeTaxCost, left-have.Amount, "Put aside: "+t.rest.Name)
	}
}

// payUntil pays everything that must be paid before a day. Each bill is worked out again, and it must equal the money put aside.
func (c *Company) payUntil(day string) {
	for _, d := range slices.Clone(c.Dues) {
		if d.Date < day {
			c.pay(d.ID, c.bill(d))
		}
	}
}

// bill works out a tax again from the books, without looking at the reserve.
func (c *Company) bill(d Due) Money {
	switch d.ID {
	case "property":
		return c.desk.money("FloridaPropertyTaxPayment", int64(c.PropertyBill()), noticeDay, propertyDay(c.Month), 0)
	case "futa":
		var sum Money
		if c.HireMonth < Months && c.HireMonth != NoHire {
			sum = c.desk.money("FutaTax", int64(c.newHirePaid()), 0, 0)
		}
		return sum
	case "reemployment":
		return c.desk.money("FloridaReemploymentTax", int64(c.newHirePaid()), 0, c.Facts.ReemploymentRate)
	}
	for _, t := range c.incomeTaxes(c.Profit()) {
		switch d.ID {
		case t.fourth.ID:
			return t.instalment
		case t.rest.ID:
			return t.year - 4*t.instalment
		}
	}
	return c.salesBill(d)
}

// salesBill adds up the sales tax charged on the invoices of the month that a debt belongs to.
func (c *Company) salesBill(d Due) Money {
	var sum Money
	for m := -1; m < Months; m++ {
		if c.salesDue(m).ID != d.ID {
			continue
		}
		if m < 0 {
			return c.desk.money("MiamiDadeSalesTax", int64(c.Facts.Sales[0]), 0)
		}
		for _, e := range c.Ledger.Entries {
			for _, p := range e.Postings {
				if e.Month == m && p.Account == SalesTaxOwed && p.Amount < 0 {
					sum -= p.Amount
				}
			}
		}
	}
	return sum
}

// newHirePaid is what the new employee earned this year.
func (c *Company) newHirePaid() Money {
	for _, g := range c.Staff {
		if g.Name == c.Facts.NewHire.Name {
			return g.Paid
		}
	}
	return 0
}

// settle pays every remaining bill of the year, each on its date in 2027.
func (c *Company) settle() error {
	owing := c.Ledger.Balance(Receivables)
	c.post("Customers pay the December invoices", Posting{Bank, owing}, Posting{Receivables, -owing})
	// A property tax bill that is still open is paid in January. Its price for January went into the reserve when December ended.
	c.payUntil("9999")
	return c.err()
}
