package engine

import (
	"errors"
	"fmt"
	"go/ast"
	"go/parser"
	"go/token"
	"math/rand/v2"
	"reflect"
	"slices"
	"strings"
	"testing"

	"github.com/monstercameron/provenue/kernel"
	"github.com/monstercameron/provenue/tax"
)

// plan is one way to run the three months.
type plan struct {
	hire     int // first month of the new employee, or NoHire
	jobs     bool
	van      int // month in which to buy the van, or -1
	property int // month in which to pay the property tax, or -1 to wait
}

func (p plan) String() string {
	return fmt.Sprintf("hire=%d jobs=%t van=%d property=%d", p.hire, p.jobs, p.van, p.property)
}

func plans() (ps []plan) {
	for hire := NoHire; hire <= Settled; hire++ {
		for _, jobs := range []bool{false, true} {
			for van := -1; van < Months; van++ {
				for property := -1; property < Months; property++ {
					if property != 0 {
						ps = append(ps, plan{hire, jobs, van, property})
					}
				}
			}
		}
	}
	return ps
}

func newCompany(t *testing.T) *Company {
	t.Helper()
	c, err := New(Example())
	if err != nil {
		t.Fatal(err)
	}
	return c
}

// run plays a plan and calls after following every step. A van that the engine refuses stays unbought.
func run(t *testing.T, p plan, after func(*Company)) *Company {
	t.Helper()
	c := newCompany(t)
	step := func(err error) {
		t.Helper()
		if err != nil {
			t.Fatalf("%v, %s: %v", p, MonthName(c.Month), err)
		}
		after(c)
	}
	after(c)
	for c.Month < Settled {
		if c.Month == p.hire || (p.hire == Settled && c.Month == 0) {
			step(c.Hire(p.hire))
		}
		if p.jobs {
			step(c.TakeJob(c.Facts.Jobs[c.Month].Wanted))
		}
		if c.Month == p.van {
			if v, err := c.ConsiderVan(); err != nil {
				t.Fatal(err)
			} else if v.Verdict != Block {
				step(c.BuyVan())
			} else if err := c.BuyVan(); err == nil {
				t.Fatalf("%v: a refused purchase went through", p)
			}
		}
		step(c.RunPayroll())
		if c.Month == p.property {
			step(c.PayProperty())
		}
		step(c.FinishMonth())
	}
	return c
}

// TestBooks checks, after every step of every plan, that the ledger balances, that the reserve holds exactly what is owed, and that free cash never runs out.
// At the end every bill must have been paid with exactly the money put aside for it.
func TestBooks(t *testing.T) {
	for _, p := range plans() {
		c := run(t, p, func(c *Company) {
			for _, e := range c.Ledger.Entries {
				var sum Money
				for _, x := range e.Postings {
					sum += x.Amount
				}
				if sum != 0 {
					t.Fatalf("%v: %q is out of balance by %s", p, e.Text, sum)
				}
			}
			var all, debts, dues Money
			for _, b := range c.Ledger.balance {
				all += b
			}
			for _, a := range owed {
				debts -= c.Ledger.Balance(a)
			}
			for _, d := range c.Dues {
				if d.Amount <= 0 || d.Date == "" {
					t.Fatalf("%v: strange debt %+v", p, d)
				}
				dues += d.Amount
			}
			if all != 0 || debts != c.Aside() || dues != c.Aside() {
				t.Fatalf("%v, %s: ledger sum %s, reserve %s, debts %s, bills %s", p, MonthName(c.Month), all, c.Aside(), debts, dues)
			}
			if c.Free() < 0 {
				t.Fatalf("%v: free cash is %s", p, c.Free())
			}
		})
		if c.Aside() != 0 || len(c.Dues) != 0 {
			t.Errorf("%v: %s left in the reserve", p, c.Aside())
		}
		var paid Money
		for _, x := range c.Paid {
			if x.Amount != x.Aside {
				t.Errorf("%v: %s cost %s, put aside %s", p, x.Name, x.Amount, x.Aside)
			}
			paid += x.Amount
		}
		// Independently of the list of debts: everything that ever went into the reserve came out as a payment.
		var in Money
		for _, e := range c.Ledger.Entries {
			if strings.HasPrefix(e.Text, "Paid: ") {
				continue
			}
			for _, x := range e.Postings {
				if x.Account == Reserve {
					in += x.Amount
				}
			}
		}
		if in != paid {
			t.Errorf("%v: %s went into the reserve and %s was paid", p, in, paid)
		}
		// The income taxes of the finished books are the kernel's taxes on the year's profit.
		taxes, err := kernel.CorporateIncomeTaxesCombined(int64(c.Profit()), 1_000_000, 0, 0, 0, 0, 0)
		if err != nil {
			t.Fatal(err)
		}
		booked := c.Ledger.Balance(IncomeTaxCost)
		for _, e := range c.Ledger.Entries {
			if e.Month == -1 {
				for _, x := range e.Postings {
					if x.Account == IncomeTaxOwed {
						booked -= x.Amount
					}
				}
			}
		}
		three := Money(0)
		for _, x := range c.incomeTaxes(c.Profit()) {
			three += x.estimates - x.instalment
		}
		if booked+three != Money(taxes) {
			t.Errorf("%v: income taxes booked %s, the rule says %s", p, booked+three, Money(taxes))
		}
	}
}

// TestEstimatesUseLastYear checks the fourth estimated payments against figures worked by hand from last year's $298,000: Florida takes 5.5% of $248,000 and the
// United States 21% of the $284,360 that are left. This year's profit must not change them.
func TestEstimatesUseLastYear(t *testing.T) {
	c := newCompany(t)
	for _, profit := range []Money{0, 100_000_00, 312_000_00, 900_000_00} {
		x := c.incomeTaxes(profit)
		if x[0].instalment != 14_928_90 || x[1].instalment != 3_410_00 || x[0].estimates != 59_715_60 || x[1].estimates != 13_640_00 {
			t.Errorf("profit %v: payments %v and %v, in all %v and %v", profit, x[0].instalment, x[1].instalment, x[0].estimates, x[1].estimates)
		}
	}
}

func TestDeterministic(t *testing.T) {
	for _, p := range plans() {
		a, b := run(t, p, func(*Company) {}), run(t, p, func(*Company) {})
		if !reflect.DeepEqual(a, b) {
			t.Errorf("%v: two runs differ", p)
		}
	}
}

// TestConsiderOnlyLooks checks that no Consider method changes the company.
func TestConsiderOnlyLooks(t *testing.T) {
	c := newCompany(t)
	for ; c.Month < Settled; must(t, c.RunPayroll(), c.FinishMonth()) {
		before := c.Clone()
		consider(t, c)
		if !reflect.DeepEqual(before, c) {
			t.Errorf("%s: looking changed the company", MonthName(c.Month))
		}
	}
}

func must(t *testing.T, errs ...error) {
	t.Helper()
	if err := errors.Join(errs...); err != nil {
		t.Fatal(err)
	}
}

// consider collects the advice on every decision that is open.
func consider(t *testing.T, c *Company) (as []Advice) {
	t.Helper()
	add := func(a Advice, err error) {
		t.Helper()
		if err != nil && !errors.Is(err, ErrNotNow) {
			t.Fatal(err)
		}
		if err == nil {
			as = append(as, a)
		}
	}
	p, err := c.ConsiderPayroll()
	add(p.Advice, err)
	h, err := c.ConsiderHire()
	add(h.Advice, err)
	q, err := c.ConsiderJob(1_000_00)
	add(q.Advice, err)
	v, err := c.ConsiderVan()
	add(v.Advice, err)
	b, err := c.ConsiderProperty()
	add(b.Advice, err)
	l, err := c.ConsiderLateReturn(6)
	add(l.Advice, err)
	return as
}

// TestEvidence repeats every question that is shown with an answer.
func TestEvidence(t *testing.T) {
	c := newCompany(t)
	for ; c.Month < Settled; must(t, c.RunPayroll(), c.FinishMonth()) {
		for _, a := range consider(t, c) {
			if a.Headline == "" {
				t.Error("advice without a headline")
			}
			for _, f := range a.Findings {
				for _, q := range f.Asks {
					r, ok := kernel.Lookup(q.Rule)
					if !ok || q.About == "" {
						t.Fatalf("%q: bad question %+v", f.Text, q)
					}
					if v, err := r.Eval(q.Args...); err != nil || v != q.Value {
						t.Errorf("%s%v = %d, %v; shown was %d", q.Rule, q.Args, v, err, q.Value)
					}
				}
			}
		}
	}
}

// TestHireForecast checks that the advice on hiring is what then happens.
func TestHireForecast(t *testing.T) {
	base := run(t, plan{NoHire, false, -1, -1}, func(*Company) {})
	advice, err := newCompany(t).ConsiderHire()
	must(t, err)
	for _, o := range advice.Options {
		c := run(t, plan{o.Month, false, -1, -1}, func(*Company) {})
		if got := c.afterTax() - base.afterTax(); got != o.Gain {
			t.Errorf("%s: promised %s, happened %s", o.Label, o.Gain, got)
		}
		var months int64
		for _, n := range c.FullTime {
			months += n
		}
		large, err := kernel.AcaIsLargeEmployer(months, 0, 0, 0, 0)
		must(t, err)
		if months != o.FullTimeMonths || (large == 1) != o.Large {
			t.Errorf("%s: promised %d months and large=%t, happened %d and %d", o.Label, o.FullTimeMonths, o.Large, months, large)
		}
	}
}

// TestHireEdge moves the company's past to every place around the edge and checks that the engine finds the edge by asking.
func TestHireEdge(t *testing.T) {
	for _, c := range []struct {
		early        int64 // employees in each of the first two months
		wantRoom     int64
		wantBest     string
		wantVerdict  Verdict
		wantLargeNow bool
	}{
		{40, 19, "October", Fine, false},
		{48, 3, "October", Fine, false}, // three months more is the last that fits
		{49, 1, "December", Warn, true},
		{50, 0, "October", Fine, true}, // large already, so waiting gains nothing
	} {
		f := Example()
		f.FullTime[0], f.FullTime[1] = c.early, c.early
		x, err := New(f)
		must(t, err)
		h, err := x.ConsiderHire()
		must(t, err)
		best := h.Options[slices.IndexFunc(h.Options, func(o HireOption) bool { return o.Best })]
		if h.Room != c.wantRoom || best.Label != c.wantBest || h.Verdict != c.wantVerdict || h.Options[0].Large != c.wantLargeNow {
			t.Errorf("early months with %d: room %d, best %s, verdict %d, large if hired now %t", c.early, h.Room, best.Label, h.Verdict, h.Options[0].Large)
		}
	}
}

// TestJobPrice compares the fast search with the definition: the price leaves enough, and one cent less does not.
func TestJobPrice(t *testing.T) {
	for month := range Months {
		c := newCompany(t)
		must(t, c.play(month))
		base := c.Clone()
		must(t, base.play(Settled))
		left := func(q Quote, piece Money) Money {
			x := base.Profit() + piece*Money(q.Job.Pieces) - q.Cost
			after := func(p Money) Money {
				v, err := kernel.CorporateIncomeTaxesCombined(int64(p), 1_000_000, 0, 0, 0, 0, 0)
				must(t, err)
				return p - Money(v)
			}
			return after(x) - after(base.Profit())
		}
		for _, wanted := range []Money{0, 1, 99, 1_000_00, 2_000_00, 33_333_33, MaxWanted} {
			q, err := c.ConsiderJob(wanted)
			must(t, err)
			if q.Left != left(q, q.Piece) || q.Left < wanted {
				t.Errorf("month %d, wanted %s: %s left at %s", month, wanted, q.Left, q.Piece)
			}
			if q.Piece > q.Job.PieceCost && left(q, q.Piece-1) >= wanted {
				t.Errorf("month %d, wanted %s: a cent less than %s is enough too", month, wanted, q.Piece)
			}
			one, err := tax.ComputeSale(tax.SaleInput{Kind: tax.Goods, Price: q.Piece, Place: tax.Elsewhere,
				Answers: map[string]tax.Answer{"otherRate": tax.No, "elsewhere": tax.No, "itemsWrong": tax.No, "prepaid": tax.No}})
			must(t, err)
			if q.SalesTax != one.Tax*Money(q.Job.Pieces) || q.Total != q.Net+q.SalesTax {
				t.Errorf("month %d, wanted %s: sales tax %s, but one piece bears %s", month, wanted, q.SalesTax, one.Tax)
			}
			if q.Net-q.Cost-q.FloridaTax-q.FederalTax != q.Left {
				t.Errorf("month %d, wanted %s: the parts do not add up", month, wanted)
			}
		}
		for _, wanted := range []Money{-1, MaxWanted + 1} {
			if _, err := c.ConsiderJob(wanted); err == nil {
				t.Errorf("an amount of %s was accepted", wanted)
			}
		}
		// Taking the job changes the year's result by exactly what was promised.
		q, err := c.ConsiderJob(2_000_00)
		must(t, err)
		must(t, c.TakeJob(2_000_00), c.play(Settled))
		if got := c.afterTax() - base.afterTax(); got != q.Left {
			t.Errorf("month %d: promised %s, left %s", month, q.Left, got)
		}
	}
}

// TestPayroll compares a month's payroll with package tax, employee by employee.
func TestPayroll(t *testing.T) {
	c := newCompany(t)
	must(t, c.Hire(0))
	p, err := c.ConsiderPayroll()
	must(t, err)
	var gross, net, employer Money
	for _, g := range append(slices.Clone(c.Facts.Staff), c.Facts.NewHire) {
		ytd := g.Monthly * 9
		if g.Name == c.Facts.NewHire.Name {
			ytd = 0
		}
		one, err := tax.ComputePaycheck(tax.PaycheckInput{Wages: g.Monthly, YTDWages: ytd, Frequency: tax.Monthly, W4: g.W4, ReemploymentRate: c.Facts.ReemploymentRate})
		must(t, err)
		n := Money(g.Count)
		gross, net, employer = gross+one.Gross*n, net+one.Net*n, employer+one.EmployerTax*n
	}
	if p.People != 51 || p.Gross != gross || p.Net != net || p.EmployerTax != employer {
		t.Errorf("payroll %+v, want gross %s, net %s, employer's tax %s", p, gross, net, employer)
	}
	before := c.InBank()
	must(t, c.RunPayroll())
	var aside Money
	for _, d := range c.Dues {
		if d.Account == JoblessTaxOwed {
			aside += d.Amount
		}
	}
	if spent := before - c.InBank(); spent != p.Net+p.Deposit || p.Deposit+aside != p.Withheld+p.EmployerTax {
		t.Errorf("the bank paid %s for %s of wages and %s of deposits, with %s kept for later", spent, p.Net, p.Deposit, aside)
	}
}

func TestVan(t *testing.T) {
	c := newCompany(t)
	p, err := c.ConsiderVan()
	must(t, err)
	if p.Verdict != Block || !p.Options[1].Possible || c.InBank() < p.Total {
		t.Errorf("the example no longer shows a purchase that the bank balance allows and the engine refuses: %+v", p)
	}
	if c.BuyVan() == nil {
		t.Error("the refused van was bought")
	}
	for _, o := range p.Options[1:] {
		x := run(t, plan{NoHire, false, o.Month, -1}, func(*Company) {})
		if x.VanBought != o.Possible {
			t.Errorf("%s: forecast %t, bought %t", o.Label, o.Possible, x.VanBought)
		}
	}
}

func TestProperty(t *testing.T) {
	c := newCompany(t)
	if _, err := c.ConsiderProperty(); !errors.Is(err, ErrNotNow) {
		t.Errorf("the bill was there before November: %v", err)
	}
	must(t, c.play(1))
	p, err := c.ConsiderProperty()
	must(t, err)
	for _, o := range p.Options {
		if o.Open && o.Amount < p.Options[0].Amount {
			t.Errorf("%s is cheaper than the recommended way", o.Label)
		}
	}
	for i, month := range []int{1, 2, -1} {
		x := run(t, plan{NoHire, false, -1, month}, func(*Company) {})
		at := slices.IndexFunc(x.Paid, func(d Payment) bool { return d.ID == "property" })
		if x.Paid[at].Amount != p.Options[i].Amount {
			t.Errorf("%s: forecast %s, paid %s", p.Options[i].Label, p.Options[i].Amount, x.Paid[at].Amount)
		}
	}
}

func TestLateReturn(t *testing.T) {
	c := newCompany(t)
	must(t, c.play(Months-1))
	for _, x := range []struct {
		months int64
		odd    bool
	}{{0, false}, {1, true}, {6, true}, {24, true}} {
		l, err := c.ConsiderLateReturn(x.months)
		must(t, err)
		if (l.Nothing > l.Dollar) != x.odd {
			t.Errorf("%d months: nothing due %s, one dollar due %s", x.months, l.Nothing, l.Dollar)
		}
	}
	must(t, c.play(Settled))
	last := c.Paid[len(c.Paid)-1]
	d := newCompany(t)
	must(t, d.play(Months-1))
	if l, err := d.ConsiderLateReturn(1); err != nil || l.Due != last.Amount || last.ID != "florida rest" {
		t.Errorf("forecast %s for the return, paid %s for %s (%v)", l.Due, last.Amount, last.Name, err)
	}
}

// TestAnyOrder takes the decisions in random orders, accepting every refusal, and checks that no order leaves the company short of cash.
func TestAnyOrder(t *testing.T) {
	refused := 0
	for seed := range uint64(400) {
		r := rand.New(rand.NewPCG(seed, 1))
		c := newCompany(t)
		for c.Month < Settled {
			for _, k := range r.Perm(5) {
				var err error
				switch k {
				case 0:
					err = c.Hire(c.Month + r.IntN(Settled-c.Month+1))
				case 1:
					err = c.TakeJob(Money(r.IntN(4_000_00)))
				case 2:
					err = c.BuyVan()
				case 3:
					err = c.PayProperty()
				case 4:
					must(t, c.RunPayroll())
				}
				if err != nil && !errors.Is(err, ErrNotNow) {
					refused++
				}
				if c.err() != nil || c.Free() < 0 {
					t.Fatalf("order %d, %s: free cash %s, %v", seed, MonthName(c.Month), c.Free(), c.err())
				}
			}
			must(t, c.FinishMonth())
			if c.Lowest < 0 {
				t.Fatalf("order %d: free cash fell to %s in %s", seed, c.Lowest, MonthName(c.LowestMonth))
			}
		}
		if c.Aside() != 0 {
			t.Errorf("order %d: %s left in the reserve", seed, c.Aside())
		}
	}
	if refused == 0 {
		t.Error("no order was refused, so this test shows nothing")
	}
}

func TestClosedDecisions(t *testing.T) {
	c := newCompany(t)
	for name, err := range map[string]error{"finish before payroll": c.FinishMonth(), "hire in the past": c.Hire(-1), "property tax in October": c.PayProperty()} {
		if !errors.Is(err, ErrNotNow) {
			t.Errorf("%s: %v", name, err)
		}
	}
	must(t, c.RunPayroll())
	for name, err := range map[string]error{"second payroll": c.RunPayroll(), "hire after payday": c.Hire(0)} {
		if !errors.Is(err, ErrNotNow) {
			t.Errorf("%s: %v", name, err)
		}
	}
	must(t, c.Hire(1))
	if err := c.Hire(2); !errors.Is(err, ErrNotNow) {
		t.Errorf("second hire: %v", err)
	}
}

func TestLedgerRefusesUnbalancedEntry(t *testing.T) {
	l := Ledger{balance: map[Account]Money{}}
	if err := l.post(0, "wrong", Posting{Bank, 5}, Posting{Sales, -4}); err == nil || len(l.Entries) != 0 {
		t.Errorf("an entry that does not balance was accepted: %v", err)
	}
}

// TestNoLegalNumbers looks for whole numbers in the source of the engine. Outside Example, which holds the invented facts, only the numbers below are
// allowed, and none of them comes from a law.
func TestNoLegalNumbers(t *testing.T) {
	allowed := map[string]string{
		"24": "hours in a day; months offered for a late return", "40": "days tried", "50": "smallest percentage tried", "100": "percent",
		"1_00": "one dollar", "12_00": "wages that only ask for the calendar", "1_000_000": "all of a fraction, as the rules define it",
		"1_000_000_00": "largest amount accepted", "2026": "the year", "10": "months until the property tax reserve is full", "12": "months in a year",
	}
	files := token.NewFileSet()
	pkgs, err := parser.ParseDir(files, ".", nil, 0)
	must(t, err)
	for name, f := range pkgs["engine"].Files {
		if strings.HasSuffix(name, "_test.go") {
			continue
		}
		for _, d := range f.Decls {
			if fn, ok := d.(*ast.FuncDecl); ok && fn.Name.Name == "Example" {
				continue
			}
			ast.Inspect(d, func(n ast.Node) bool {
				if l, ok := n.(*ast.BasicLit); ok && l.Kind != token.STRING && len(l.Value) > 1 && allowed[l.Value] == "" {
					t.Errorf("%s: the number %s has no explanation", files.Position(l.Pos()), l.Value)
				}
				return true
			})
		}
	}
}
