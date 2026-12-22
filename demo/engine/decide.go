package engine

import (
	"fmt"
)

// play runs the company to a month with no further decisions: payroll is run, open jobs are left, and an open property tax bill waits. It is used on
// copies, to see where a decision leads.
func (c *Company) play(until int) error {
	for c.Month < until {
		if !c.PayrollDone {
			if err := c.RunPayroll(); err != nil {
				return err
			}
		}
		if err := c.FinishMonth(); err != nil {
			return err
		}
	}
	return c.err()
}

// lowest plays a copy to the end and returns the lowest point of its free cash from now on. ok is false when the company could not pay its staff or its
// bills on the way.
func (c *Company) lowest() (low Money, month int, ok bool) {
	x := c.Clone()
	x.Lowest, x.LowestMonth = x.Free(), x.Month
	err := x.play(Settled)
	return x.Lowest, x.LowestMonth, err == nil && x.Lowest >= 0
}

// afterTax is this year's profit after both income taxes.
func (c *Company) afterTax() Money {
	p := c.Profit()
	return p - c.desk.money("CorporateIncomeTaxesCombined", int64(p), wholeYear, noGroup, fullYear, 0, sameYear, 0)
}

// HireOption is one possible first month for the new employee.
type HireOption struct {
	// Month is when the person starts; Settled stands for January 2027.
	Month int
	Label string
	// Wages and EmployerTax are what the person costs this year; Gain is the change in this year's profit after all taxes, extra orders included.
	Wages, EmployerTax, Gain Money
	// FullTimeMonths is the sum of full-time employees over the months of 2026. It decides whether the company counts as large in 2027.
	FullTimeMonths int64
	Large          bool
	// NextYear is what the company may owe for 2027 if it offers no health coverage. Result is Gain less NextYear.
	NextYear, Result Money
	// Possible is false when the wages would leave the company short of cash.
	Possible, Best bool
}

// Hire is the advice on hiring one more person.
type Hire struct {
	Advice
	Options []HireOption
	// Room is how many more full-time months this year would hold before the company counts as large, if nobody is hired.
	Room int64
}

// aca2027 picks the amount for 2027 in the health coverage rules: a new employee can only make the company large next year.
const aca2027 = 1

// ConsiderHire compares every possible first month from now to January.
func (c *Company) ConsiderHire() (Hire, error) {
	var out Hire
	if c.Month >= Settled || c.HireMonth != NoHire {
		return out, ErrNotNow
	}
	d := &desk{}
	months := func(x *Company) (sum int64) {
		for _, n := range x.FullTime {
			sum += n
		}
		return sum
	}
	large := func(about string, m int64) Ask { return d.ask(about, "aleTest_iff", "AcaIsLargeEmployer", m, 0, 0, 0, 0) }

	base := c.Clone()
	if err := base.play(Settled); err != nil {
		return out, err
	}
	var evidence []Ask
	firstMonth := c.Month
	if c.PayrollDone {
		firstMonth++
	}
	payment := d.ask(fmt.Sprintf("One month of 2027 without health coverage, %d full-time employees", c.People()+1), "aca_correct", "AcaPaymentNoCoverage", c.People()+1, aca2027)
	best := 0
	for m := firstMonth; m <= Settled; m++ {
		x := c.Clone()
		x.HireMonth = m
		_, _, possible := x.lowest()
		if err := x.play(Settled); err != nil {
			if possible = false; c.err() != nil {
				return out, err
			}
		}
		o := HireOption{Month: m, Label: short(m), FullTimeMonths: months(x), Possible: possible}
		o.Wages = x.Ledger.Balance(Wages) - base.Ledger.Balance(Wages)
		o.EmployerTax = x.Ledger.Balance(EmployerTaxes) - base.Ledger.Balance(EmployerTaxes)
		o.Gain = x.afterTax() - base.afterTax()
		q := large(fmt.Sprintf("Start in %s: %d full-time months in 2026", short(m), o.FullTimeMonths), o.FullTimeMonths)
		evidence = append(evidence, q)
		if o.Large = q.Yes(); o.Large {
			o.NextYear = 12 * payment.Money()
		}
		o.Result = o.Gain - o.NextYear
		out.Options = append(out.Options, o)
		if o.Possible && (!out.Options[best].Possible || o.Result > out.Options[best].Result) {
			best = len(out.Options) - 1
		}
	}
	out.Options[best].Best = true
	now, then := out.Options[0], out.Options[best]
	switch {
	case !now.Possible:
		out.Verdict = Warn
		out.Headline = fmt.Sprintf("Not in %s: the first wages would leave the company short of cash. %s works.", now.Label, then.Label)
	case best == 0 && now.Month == Settled:
		out.Headline = "The person can start in January."
	case best == 0:
		out.Headline = fmt.Sprintf("Hire now. Starting in %s adds %s to this year's profit after taxes.", now.Label, now.Gain)
	default:
		out.Verdict = Warn
		out.Headline = fmt.Sprintf("Wait until %s. Starting in %s would cost %s more.", then.Label, now.Label, then.Result-now.Result)
		if now.NextYear > then.NextYear {
			out.Headline = fmt.Sprintf("Wait until %s, unless the company offers health coverage. Without it, starting in %s could cost %s more.", then.Label, now.Label, then.Result-now.Result)
		}
	}

	// Look for the edge: how many more full-time months fit into this year?
	quiet := months(base)
	var last, over Ask
	for k := int64(0); k <= 12*c.People() && d.err == nil; k++ {
		a := large(fmt.Sprintf("%d full-time months in 2026", quiet+k), quiet+k)
		if a.Yes() {
			over, out.Room = a, max(k-1, 0)
			break
		}
		last = a
	}
	if last.Rule != "" && over.Rule != "" {
		room := fmt.Sprintf("%d more fit in", out.Room)
		if out.Room == 1 {
			room = "one more fits in"
		}
		text := fmt.Sprintf("With nobody new, this year has %d full-time months. The software raised that number one by one until the answer changed: at %d the company counts as a large employer in 2027. So %s.",
			quiet, over.Args[0], room)
		if flips(evidence) {
			text += " The first month of the new person decides on which side the year ends."
		}
		out.find(text, append([]Ask{last, over}, evidence...)...)
	}
	if flips(evidence) {
		out.find(fmt.Sprintf("A large employer that offers no health coverage may owe %s for each month of 2027, or %s for the year. This is the amount set for 2027; the wages and taxes above are those of 2026. The payment is due only if at least one employee gets subsidised insurance, and it cannot be deducted.",
			payment.Money(), 12*payment.Money()), payment)
	}
	if next := large(fmt.Sprintf("%d full-time employees in every month of 2027", c.People()+1), 12*(c.People()+1)); next.Yes() {
		out.find(fmt.Sprintf("Waiting buys one year, not more. With %d people through all of 2027 the company would count as large in 2028.", c.People()+1), next)
	}
	lastYear := large(fmt.Sprintf("Last year had %d full-time months", c.Facts.FullTimeLastYear), c.Facts.FullTimeLastYear)
	if !lastYear.Yes() {
		out.find(fmt.Sprintf("Having %d employees today does not make the company large this year. The law looks at the average of the year before.", c.People()), lastYear)
	}
	return out, d.err
}

func flips(as []Ask) bool {
	for _, a := range as {
		if a.Value != as[0].Value {
			return true
		}
	}
	return false
}

// Hire plans the new employee's first month.
func (c *Company) Hire(month int) error {
	if c.Month >= Settled || c.HireMonth != NoHire || month < c.Month || month > Settled || (month == c.Month && c.PayrollDone) {
		return ErrNotNow
	}
	x := c.Clone()
	x.HireMonth = month
	if low, _, ok := x.lowest(); !ok {
		return fmt.Errorf("engine: the first wages would leave %s of free cash", low)
	}
	c.HireMonth = month
	return nil
}

// Quote is the advice on the price of a job.
type Quote struct {
	Advice
	Job Job
	// Piece is the lowest price of one piece that leaves the wanted amount. Net, SalesTax and Total are for the whole job.
	Piece, Net, SalesTax, Total Money
	Cost                        Money
	perPiece                    Ask
	FloridaTax, FederalTax      Money
	// Left is what remains after the costs and both income taxes. NaiveLeft is what would remain if the wanted amount were simply added to the cost.
	Left, NaiveLeft Money
	Tries           int
}

// MaxWanted is the largest amount a job may be asked to leave. It keeps the search far inside the range of the rules.
const MaxWanted = 1_000_000_00

// ConsiderJob finds the lowest price per piece that leaves at least the wanted amount after all taxes.
//
// The search halves an interval, which is only right if a higher price never leaves less. For the two income taxes of a Florida-only corporation that is
// the theorem corporate_no_cliff. A proof about the rule is what allows the fast algorithm here.
func (c *Company) ConsiderJob(wanted Money) (Quote, error) {
	if c.Month >= Settled || c.JobDone {
		return Quote{}, ErrNotNow
	}
	job := c.Facts.Jobs[c.Month]
	q := Quote{Job: job, Cost: job.PieceCost * Money(job.Pieces)}
	if wanted < 0 || wanted > MaxWanted {
		return q, fmt.Errorf("engine: choose an amount between $0 and %s", Money(MaxWanted))
	}
	// The job comes on top of everything else this year, so its tax is the tax of the year with the job less the tax without it.
	base := c.Clone()
	if err := base.play(Settled); err != nil {
		return q, err
	}
	profit, d := base.Profit(), &desk{}
	combined := func(about string, p Money) Ask {
		return d.ask(about, "corporate_no_cliff", "CorporateIncomeTaxesCombined", int64(p), wholeYear, noGroup, fullYear, 0, sameYear, 0)
	}
	without := combined("The year without this job", profit)
	left := func(piece Money) (Money, Ask) {
		q.Tries++
		more := piece*Money(job.Pieces) - q.Cost
		a := combined(fmt.Sprintf("The year with this job at %s apiece", piece), profit+more)
		return more - (a.Money() - without.Money()), a
	}
	low, high := job.PieceCost, 2*job.PieceCost+wanted
	for {
		if v, _ := left(high); v >= wanted || d.err != nil {
			break
		}
		low, high = high, 2*high
	}
	for low < high && d.err == nil {
		mid := low + (high-low)/2
		if v, _ := left(mid); v >= wanted {
			high = mid
		} else {
			low = mid + 1
		}
	}
	q.Piece, q.Net = high, high*Money(job.Pieces)
	var at Ask
	q.Left, at = left(q.Piece)
	more := q.Net - q.Cost
	q.FloridaTax = d.money("FloridaCorporateIncomeTax", int64(profit+more), wholeYear, noGroup, fullYear, 0) - d.money("FloridaCorporateIncomeTax", int64(profit), wholeYear, noGroup, fullYear, 0)
	q.FederalTax = d.money("FederalCorporateTaxAfterFlorida", int64(profit+more), wholeYear, noGroup, fullYear, 0, sameYear, 0) - d.money("FederalCorporateTaxAfterFlorida", int64(profit), wholeYear, noGroup, fullYear, 0, sameYear, 0)

	// Sales tax is worked out for each piece, because the county's part stops at a price per item. Asking about the whole job as one item would charge too
	// little on an order of many pieces, and no proof would notice.
	perPiece := d.ask(fmt.Sprintf("One piece of the job at %s, sold as a single item. The job has %d", q.Piece, job.Pieces), "salesTaxHere_correct", "MiamiDadeSalesTax", int64(q.Piece), 1)
	q.perPiece = perPiece
	q.SalesTax = perPiece.Money() * Money(job.Pieces)
	total, err := add(q.Net, q.SalesTax)
	if err != nil {
		return q, err
	}
	q.Total = total

	q.Headline = fmt.Sprintf("Ask %s for the job, plus %s of sales tax.", q.Net, q.SalesTax)
	if job.Pieces > 1 {
		q.Headline = fmt.Sprintf("Ask %s apiece, %s for the job, plus %s of sales tax.", q.Piece, q.Net, q.SalesTax)
	}
	if q.Piece > job.PieceCost {
		less, before := left(q.Piece - 1)
		cent := "One cent less"
		if job.Pieces > 1 {
			cent += " apiece"
		}
		q.find(fmt.Sprintf("This is the lowest price that works. %s leaves %s instead of %s.", cent, less, q.Left), at, before)
	}
	q.find(fmt.Sprintf("The software tried %d prices, not all of them. It may skip the others because it is proved that earning more never leaves this company with less after both income taxes.", q.Tries), without, at)
	naive := (q.Cost + wanted + Money(job.Pieces) - 1) / Money(job.Pieces)
	if v, a := left(naive); v < wanted {
		q.NaiveLeft = v
		q.find(fmt.Sprintf("Adding %s to the cost is not enough: after income taxes only %s of it would be left.", wanted, v), a)
	} else {
		q.NaiveLeft = v
	}
	plain := d.ask(fmt.Sprintf("The same %s, not sold as a single item", q.Piece), "salesTaxHere_correct", "MiamiDadeSalesTax", int64(q.Piece), 0)
	if plain.Value != perPiece.Value {
		q.find(fmt.Sprintf("The customer pays %s less sales tax than the usual rate would give, because the county's part stops growing for one expensive item. The software asked both ways and saw the difference.",
			plain.Money()-perPiece.Money()), perPiece, plain)
	}
	// The materials are paid this month and the customer pays next month.
	x := c.Clone()
	x.book(q)
	if low, month, ok := x.lowest(); !ok {
		q.Verdict = Block
		q.Headline = fmt.Sprintf("The company cannot take this job now. The materials are paid before the customer pays, and in %s free cash would be %s.", short(month), low)
	}
	return q, d.err
}

// TakeJob invoices the job at the price that ConsiderJob found, unless its materials would leave the company short.
func (c *Company) TakeJob(wanted Money) error {
	q, err := c.ConsiderJob(wanted)
	if err != nil {
		return err
	}
	if q.Verdict == Block {
		return fmt.Errorf("engine: %s", q.Headline)
	}
	c.book(q)
	return c.err()
}

func (c *Company) book(q Quote) {
	c.post("Materials for the job: "+q.Job.What, Posting{Materials, q.Cost}, Posting{Bank, -q.Cost})
	c.invoice(q.Job.What, q.Net, q.perPiece, q.Job.Pieces)
	c.JobDone = true
}

// VanOption is one month in which the van could be bought.
type VanOption struct {
	Month int
	Label string
	// Lowest is the smallest amount of free cash that would follow, and LowestMonth when.
	Lowest      Money
	LowestLabel string
	Possible    bool
}

// Purchase is the advice on buying the van.
type Purchase struct {
	Advice
	Price, SalesTax, Total Money
	Options                []VanOption
}

// ConsiderVan buys the van on a copy of the company, once for every month left, and looks for the lowest point of the free cash that follows.
func (c *Company) ConsiderVan() (Purchase, error) {
	if c.Month >= Settled || c.VanBought {
		return Purchase{}, ErrNotNow
	}
	d := &desk{}
	one := d.ask("One van, sold as a single item", "salesTaxHere_correct", "MiamiDadeSalesTax", int64(c.Facts.VanPrice), 1)
	p := Purchase{Price: c.Facts.VanPrice, SalesTax: one.Money(), Total: c.Facts.VanPrice + one.Money()}
	for m := c.Month; m < Settled; m++ {
		x := c.Clone()
		if err := x.play(m); err != nil {
			return p, err
		}
		x.payVan(p)
		low, when, ok := x.lowest()
		p.Options = append(p.Options, VanOption{Month: m, Label: short(m), Lowest: low, LowestLabel: short(when), Possible: ok})
	}
	now := p.Options[0]
	if now.Possible {
		p.Headline = fmt.Sprintf("You can buy it now. Free cash stays at %s or more.", now.Lowest)
	} else {
		p.Verdict = Block
		p.Headline = fmt.Sprintf("Not now. By the end of %s free cash would be %s.", now.LowestLabel, now.Lowest)
		for _, o := range p.Options[1:] {
			if o.Possible {
				p.Headline = fmt.Sprintf("Not now, but in %s. Bought today, it would leave %s of free cash in %s.", o.Label, now.Lowest, now.LowestLabel)
				break
			}
		}
		if c.InBank() >= p.Total {
			p.find(fmt.Sprintf("The bank shows %s, which looks like enough. But %s of that is tax money, and the rest is needed for wages before customers pay.", c.InBank(), c.Aside()))
		}
	}
	p.find(fmt.Sprintf("The van costs %s with sales tax. The price without tax is not the price.", p.Total), one)
	return p, d.err
}

func (c *Company) payVan(p Purchase) {
	c.post("Bought a delivery van", Posting{Van, p.Total}, Posting{Bank, -p.Total})
	c.VanBought = true
}

// BuyVan buys the van, unless that would leave the company short.
func (c *Company) BuyVan() error {
	p, err := c.ConsiderVan()
	if err != nil {
		return err
	}
	if p.Verdict == Block {
		return fmt.Errorf("engine: %s", p.Headline)
	}
	c.payVan(p)
	return c.err()
}

// PropertyOption is one way to pay the property tax bill.
type PropertyOption struct {
	Label  string
	Amount Money
	// Open is false for a way that cannot be chosen any more. Late marks a payment after the last day.
	Open, Late, Best bool
}

// Property is the advice on paying the property tax bill.
type Property struct {
	Advice
	Bill    Money
	Options []PropertyOption
}

// ConsiderProperty compares paying at the end of every month, paying late, and the instalment plan.
func (c *Company) ConsiderProperty() (Property, error) {
	var out Property
	if c.Month < 1 || c.Month >= Settled || c.PropertyPaid {
		return out, ErrNotNow
	}
	d := &desk{}
	bill := c.PropertyBill()
	out.Bill = bill
	pay := func(m int, amount Money) Ask {
		return d.ask("Paid in "+short(m), "discounted_correct", "FloridaPropertyTaxPayment", int64(amount), noticeDay, propertyDay(m), 0)
	}
	var asks []Ask
	const march = 5
	for m := c.Month; m <= march; m++ {
		a := pay(m, bill)
		asks = append(asks, a)
		out.Options = append(out.Options, PropertyOption{Label: "In " + short(m), Amount: a.Money(), Open: true, Best: m == c.Month})
	}
	now, end := out.Options[0], out.Options[len(out.Options)-1]
	if now.Amount < end.Amount {
		out.Headline = fmt.Sprintf("Pay now. Waiting until March costs %s more.", end.Amount-now.Amount)
	} else {
		out.Headline = "Pay when it suits you. The price stays the same until March."
	}
	out.find("Every month of waiting raises the price. It is proved that waiting never makes the bill smaller, so no later day in this list can be cheaper.", asks...)

	late := d.ask("Still unpaid in "+short(march+1), "delinquency_correct", "FloridaPropertyDelinquencyInterest", int64(bill), 1, 0)
	out.Options = append(out.Options, PropertyOption{Label: "In " + short(march+1) + ", too late", Amount: bill + late.Money(), Open: true, Late: true})
	if late.Value > 0 {
		out.find(fmt.Sprintf("One month too late adds %s of interest at once.", late.Money()), late)
	}

	v := int64(c.Facts.BuildingLastYear)
	lastYear := d.money("PropertyTaxBill2025", v, v, c.Facts.Area)
	plan, parts := d.plan(lastYear, bill)
	out.Options = append(out.Options, PropertyOption{Label: "In four instalments", Amount: plan})
	november := pay(1, bill)
	if plan > november.Money() {
		out.find(fmt.Sprintf("Applications for the instalment plan closed on April 30, so it is not open for this bill. It would have cost %s, which is %s more than one payment in November.", plan, plan-november.Money()), append(parts, november)...)
	} else {
		out.find(fmt.Sprintf("Applications for the instalment plan closed on April 30, so it is not open for this bill. It would have cost %s.", plan), append(parts, november)...)
	}
	// Would the plan be right next year? Only if the tax falls. Ask for smaller and smaller bills until the answer changes.
	for percent := Money(100); percent >= 50 && d.err == nil; percent-- {
		next := bill * percent / 100
		total, asked := d.plan(bill, next)
		if once := pay(1, next); total < once.Money() {
			out.find(fmt.Sprintf("For next year the software lowered the bill percent by percent. The plan first wins when the tax falls to %d%% of this year's. The choice must be made by April 30, months before that bill is known.", percent), append(asked, once)...)
			break
		}
	}
	return out, d.err
}

// plan adds up the four payments of the instalment plan.
func (d *desk) plan(lastYear, bill Money) (total Money, asks []Ask) {
	for n := int64(1); n <= 4; n++ {
		actual := bill
		if n <= 2 {
			actual = lastYear // the first two payments come before the bill
		}
		a := d.ask(fmt.Sprintf("Instalment %d of 4", n), "plan_total", "FloridaPropertyInstallment", int64(lastYear), int64(actual), n, 0)
		asks = append(asks, a)
		total += a.Money()
	}
	return total, asks
}

// PayProperty pays the property tax bill at the end of this month.
func (c *Company) PayProperty() error {
	if c.Month < 1 || c.Month >= Settled || c.PropertyPaid {
		return ErrNotNow
	}
	d := c.propertyDue()
	c.pay(d.ID, c.bill(d))
	c.PropertyPaid = true
	return c.err()
}

// LateReturn compares the penalty for a late Florida corporate return for three amounts of tax due.
type LateReturn struct {
	Advice
	Months int64
	// Due is what the company will owe with the return. Ours, Dollar and Nothing are the penalties if that much, one dollar or nothing is due.
	Due, Ours, Dollar, Nothing Money
}

// ConsiderLateReturn asks what happens if the Florida income tax return is some months late.
func (c *Company) ConsiderLateReturn(months int64) (LateReturn, error) {
	out := LateReturn{Months: months}
	if c.Month != Months-1 {
		return out, ErrNotNow
	}
	if months < 0 || months > 24 {
		return out, fmt.Errorf("engine: choose between 0 and 24 months")
	}
	x := c.Clone()
	if !x.PayrollDone {
		if err := x.RunPayroll(); err != nil {
			return out, err
		}
	}
	if err := x.FinishMonth(); err != nil {
		return out, err
	}
	d := &desk{}
	taxes := x.incomeTaxes(x.Profit())
	out.Due = taxes[1].year - 4*taxes[1].instalment
	ask := func(about string, due Money) Ask {
		return d.ask(about, "corpLate_not_monotone", "FloridaCorporateLatePenalty", int64(due), months)
	}
	const dollar = 1_00
	ours, one, none := ask("Our tax due, "+out.Due.String(), out.Due), ask("One dollar due", dollar), ask("Nothing due", 0)
	out.Ours, out.Dollar, out.Nothing = ours.Money(), one.Money(), none.Money()
	if months == 0 {
		out.Headline = "On time, there is no penalty."
		return out, d.err
	}
	out.Verdict = Warn
	out.Headline = fmt.Sprintf("File on time. %d months late costs %s.", months, out.Ours)
	if months == 1 {
		out.Headline = fmt.Sprintf("File on time. One month late costs %s.", out.Ours)
	}
	if none.Value > one.Value {
		out.find(fmt.Sprintf("Paying the whole tax early does not make a late return free. With nothing due the penalty is %s, and with one dollar due it is %s. The software asked about both neighbours and found the odd step.", out.Nothing, out.Dollar), none, one, ours)
	} else {
		out.find("The penalty grows with the tax that is due.", none, one, ours)
	}
	return out, d.err
}
