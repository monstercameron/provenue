package engine

import (
	"fmt"

	"github.com/monstercameron/provenue/tax"
)

// Outcome is the result of the finished year.
type Outcome struct {
	Advice
	// Profit is before income taxes, Kept after them.
	Profit, Kept Money
	// PaidTo is what each government received in these months, in the order federal, Florida, Miami-Dade.
	PaidTo [3]Money
	// Compared is the change in Kept against a company that only ran its payroll and finished its months.
	Compared Money
	// Large says whether the company counts as a large employer in 2027, and NextYear what it may then owe.
	Large    bool
	NextYear Money
}

// Governments is the order of Outcome.PaidTo.
var Governments = [3]tax.Government{tax.Federal, tax.Florida, tax.MiamiDade}

// Finish sums up the year after the last bill is paid.
func (c *Company) Finish() (Outcome, error) {
	var out Outcome
	if c.Month != Settled {
		return out, ErrNotNow
	}
	plain, err := New(c.Facts)
	if err != nil {
		return out, err
	}
	if err := plain.play(Settled); err != nil {
		return out, err
	}
	me := c.Clone()
	out.Profit, out.Kept = me.Profit(), me.afterTax()
	out.Compared = out.Kept - plain.afterTax()
	for _, p := range c.Paid {
		for i, g := range Governments {
			if p.Gov == g {
				out.PaidTo[i] += p.Amount
			}
		}
	}
	var months int64
	for _, n := range c.FullTime {
		months += n
	}
	people := c.People()
	if c.HireMonth == Settled {
		people += c.Facts.NewHire.Count
	}
	d := &desk{}
	large := d.ask(fmt.Sprintf("%d full-time months in 2026", months), "aleTest_iff", "AcaIsLargeEmployer", months, 0, 0, 0, 0)
	if out.Large = large.Yes(); out.Large {
		month := d.ask(fmt.Sprintf("One month of 2027 without health coverage, %d full-time employees", people), "aca_correct", "AcaPaymentNoCoverage", people, aca2027)
		out.NextYear = 12 * month.Money()
		out.Verdict = Warn
		out.Headline = "In 2027 the company counts as a large employer."
		out.find(fmt.Sprintf("The year ended with %d full-time months. Without health coverage the company may owe %s for 2027, at the amount set for 2027.", months, out.NextYear), large, month)
	} else {
		out.Headline = "In 2027 the company does not count as a large employer."
		out.find(fmt.Sprintf("The year ended with %d full-time months.", months), large)
	}
	if err := me.err(); err != nil {
		return out, err
	}
	return out, d.err
}
