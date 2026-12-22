// Package tax turns the proved kernel into answers to business questions: what does this paycheck cost, what tax goes on this sale, what does this
// company owe for the year.
//
// The package decides nothing about taxes. Which rules apply to a situation, for which period, place and amount, and how the results are added up is
// written in Lean (proofs/TaxKernel/Business), proved there, and printed as the plans of package kernel. This package turns the names used by callers into the
// inputs of a plan, runs it, and formats the answer. Each line of an answer names the rule that produced it, the law behind that rule, the period it
// covers and the amount it was computed on.
package tax

import (
	"errors"
	"fmt"
	"math"

	"github.com/monstercameron/provenue/kernel"
)

// Money is an amount in cents.
type Money int64

// String formats the amount in dollars, for example "-$1,234.50".
func (m Money) String() string {
	sign, u := "", uint64(m)
	if m < 0 {
		sign, u = "-", -u
	}
	whole := fmt.Sprint(u / 100)
	for i := len(whole) - 3; i > 0; i -= 3 {
		whole = whole[:i] + "," + whole[i:]
	}
	return fmt.Sprintf("%s$%s.%02d", sign, whole, u%100)
}

// Government is the level of government a tax is paid to.
type Government string

// The three governments covered.
const (
	Federal   Government = "federal"
	Florida   Government = "florida"
	MiamiDade Government = "miami-dade"
)

// Party says whose money pays a line.
type Party string

// Who bears a tax. Taxes withheld or collected are the business's duty to pay over but not its cost.
const (
	Business Party = "business"
	Employee Party = "employee"
	Customer Party = "customer"
	Owner    Party = "owner"
	// Seller is the other side of a property purchase, when tax is withheld from the price.
	Seller Party = "seller"
)

// Line is one tax in an answer.
type Line struct {
	// Name is what the business would call the tax.
	Name       string     `json:"name"`
	Government Government `json:"government"`
	PaidBy     Party      `json:"paidBy"`
	Amount     Money      `json:"amount"`
	// Period is what the amount covers: paycheck, quarter, year, month, sale, document or bill. Settles is the period over which the law or the return
	// settles the tax. Estimate is true when a tax settled over one period was worked out for another; see AddPeriods.
	Period   string `json:"period,omitempty"`
	Settles  string `json:"settles,omitempty"`
	Estimate bool   `json:"estimate,omitempty"`
	// Base is the amount or quantity the tax was computed on.
	Base int64 `json:"base"`
	// Rule and Args identify the kernel call, so anyone can repeat it. Args is empty for an amount added up over groups of employees.
	Rule string  `json:"rule"`
	Args []int64 `json:"args"`
	Law  string  `json:"law"`
	// Form and Due tell where and when the tax is reported.
	Form string `json:"form,omitempty"`
	Due  string `json:"due,omitempty"`
	Note string `json:"note,omitempty"`
}

// ErrOverflow reports a total that does not fit in 64 bits.
var ErrOverflow = errors.New("tax: total is too large")

// ErrEstimate reports an attempt to add up estimates.
var ErrEstimate = errors.New("tax: estimates do not add up to the tax of a longer period; compute that period instead")

// AddPeriods adds amounts of the same tax for several periods. It is the only way this package offers to add up lines of different answers, and it
// refuses estimates: 26 rounded paychecks do not give the tax of a yearly return. Totals within one answer come with the answer.
func AddPeriods(lines ...Line) (Money, error) {
	var t Money
	for _, l := range lines {
		if l.Rule != lines[0].Rule {
			return 0, fmt.Errorf("tax: %s and %s are different taxes", lines[0].Name, l.Name)
		}
		if l.Estimate {
			return 0, fmt.Errorf("%s: %w", l.Name, ErrEstimate)
		}
		if (l.Amount > 0 && t > math.MaxInt64-l.Amount) || (l.Amount < 0 && t < math.MinInt64-l.Amount) {
			return 0, ErrOverflow
		}
		t += l.Amount
	}
	return t, nil
}

func linesOf(a kernel.Answer) []Line {
	out := make([]Line, 0, len(a.Lines))
	for _, l := range a.Lines {
		out = append(out, Line{Name: l.Label, Government: Government(l.Government), PaidBy: Party(l.PaidBy), Amount: Money(l.Amount), Period: l.Period,
			Settles: l.Settles, Estimate: l.Estimate, Base: l.Base, Rule: l.Rule, Args: l.Args, Law: l.Law, Form: l.Form, Due: l.Due, Note: l.Note})
	}
	return out
}

// missing gives a readable error for the values that a plan refuses because the user did not state something. The key is the name of the step.
var missing = map[string]string{
	"year":                "tax: say for which year; only 2026 is covered",
	"schoolsStated":       "tax: give the taxable value for school taxes too; it is often higher than the one for the other taxes",
	"landSchoolValue":     "tax: give the taxable value of land and buildings for school taxes too; it is often higher than the one for the other taxes",
	"zone":                "tax: say where the sale takes place",
	"zoneRooms":           "tax: say where the rooms are",
	"zoneFood":            "tax: say where the food is sold",
	"row":                 "tax: say where the property is",
	"foodOpened":          "tax: say how long the place that serves alcohol has been open",
	"foodLater":           "tax: the food sales of the first 45 days are more than those of the whole year",
	"minimumTaxCheck":     "tax: say whether the corporation belongs to a group with more than $1,000,000,000 a year of financial statement income. If it does, it may owe the federal corporate minimum tax, which is not computed here, so no total is given",
	"incomeTaxWages":      "tax: the 401(k) deferral is more than the pay",
	"deferredTooMuchEach": "tax: the 401(k) deferral is more than the pay",
	"deferral":            "tax: a 401(k) deferral above $24,500 a year is not covered; catch-up contributions are not included",
	"lastYearCheck":       "tax: estimated payments can rely on last year only if it had 12 months and its returns were filed; this corporation needs an estimate of this year's tax",
	"taxShown":            "tax: last year's federal return showed no tax, so the payments must be based on an estimate of this year's tax",
	"notLarge":            "tax: a corporation with $1,000,000 or more of taxable income in one of the last three years must base its payments on this year's tax",
	"rateUsed":            "tax: give the employer's Florida reemployment tax rate, 100 (0.1%) to 6400 (6.4%)",
}

// readable replaces the error for a missing answer; every other error is passed on.
func readable(err error) error {
	var re *kernel.RangeError
	if errors.As(err, &re) {
		if text, ok := missing[re.Input]; ok {
			return errors.New(text)
		}
	}
	return err
}

// choice finds a name in the list of an input's choices. The position is the number that the plan expects.
func choice[T ~string](what string, name T, names ...T) (int64, error) {
	for i, n := range names {
		if n == name {
			return int64(i), nil
		}
	}
	return 0, fmt.Errorf("tax: unknown %s %q", what, name)
}

// orNotStated is choice for a question that may have been left open; the plan then gets the number that means "not stated".
func orNotStated[T ~string](notStated int64, what string, name T, names ...T) (int64, error) {
	if name == "" {
		return notStated, nil
	}
	return choice(what, name, names...)
}

// zone looks a place up in the kernel's list. An empty place is passed on as "not stated", and an unknown one is an error.
func (p Place) zone(notStated int64) (int64, error) {
	if p == "" {
		return notStated, nil
	}
	return kernel.PlaceZone(string(p))
}

// orMinus gives the number that a plan reads as "not stated" for nil.
func orMinus[T ~int64](v *T) int64 {
	if v == nil {
		return -1
	}
	return int64(*v)
}

func flag(v bool) int64 {
	if v {
		return 1
	}
	return 0
}
