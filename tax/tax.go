// Package tax turns the proved kernel into answers to business questions: what does this paycheck cost, what tax goes on this sale, what does this
// company owe for the year.
//
// The package contains no tax formulas. Every tax amount comes from a function in package kernel. This package decides which functions apply to a
// situation, passes them their inputs, and adds the results. Each line of an answer names the kernel rule that produced it, the law behind that rule
// and the amount it was computed on, so that every number can be traced to a statute.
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
	// Base is the amount or quantity the tax was computed on, in the unit of the rule's first input.
	Base int64 `json:"base"`
	// Rule and Args identify the kernel call, so anyone can repeat it.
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

// Sum adds amounts and reports overflow instead of wrapping around.
func Sum(ms ...Money) (Money, error) {
	var t Money
	for _, m := range ms {
		if (m > 0 && t > math.MaxInt64-m) || (m < 0 && t < math.MinInt64-m) {
			return 0, ErrOverflow
		}
		t += m
	}
	return t, nil
}

// book collects the lines of one answer and stops at the first error.
type book struct {
	lines []Line
	err   error
}

// call evaluates a kernel rule by name.
func (b *book) call(rule string, args ...int64) int64 {
	if b.err != nil {
		return 0
	}
	r, ok := kernel.Lookup(rule)
	if !ok {
		b.err = fmt.Errorf("tax: no kernel rule named %s", rule)
		return 0
	}
	v, err := r.Eval(args...)
	if err != nil {
		b.err = err
		return 0
	}
	return v
}

// entry describes a line apart from its amount.
type entry struct {
	name            string
	gov             Government
	by              Party
	form, due, note string
}

// add evaluates a rule and records it as a line. Zero amounts are recorded too: "nothing due" is an answer.
func (b *book) add(e entry, rule string, args ...int64) Money {
	v := Money(b.call(rule, args...))
	if b.err != nil {
		return 0
	}
	r, _ := kernel.Lookup(rule)
	b.lines = append(b.lines, Line{Name: e.name, Government: e.gov, PaidBy: e.by, Amount: v, Base: args[0], Rule: rule, Args: args,
		Law: r.Law, Form: e.form, Due: e.due, Note: e.note})
	return v
}

// total adds the lines that satisfy keep.
func (b *book) total(keep func(Line) bool) Money {
	ms := make([]Money, 0, len(b.lines))
	for _, l := range b.lines {
		if keep(l) {
			ms = append(ms, l.Amount)
		}
	}
	t, err := Sum(ms...)
	if err != nil && b.err == nil {
		b.err = err
	}
	return t
}

func flag(v bool) int64 {
	if v {
		return 1
	}
	return 0
}
