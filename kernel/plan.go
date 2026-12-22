package kernel

import (
	"fmt"
	"slices"
)

// This file holds the types behind plan_gen.go and places_gen.go. A plan answers one business question by calling rules; which rules, for which
// period, place and amount is decided in Lean (proofs/TaxKernel/Business) and printed as the Run methods. Nothing here computes a tax.

// Line is one tax in the answer of a plan.
type Line struct {
	// Label is what the business would call the tax.
	Label string
	// Government is federal, florida or miami-dade. PaidBy is business, employee, customer, owner or seller.
	Government, PaidBy string
	Amount             int64
	// Base is the amount or quantity the tax was computed on.
	Base int64
	// Rule and Args identify the kernel call, so anyone can repeat it. Args is empty for an amount added up over groups of employees.
	Rule string
	Args []int64
	Law  string
	// Period is what the amount covers. Settles is the period over which the law or the return settles the tax, and PeriodLaw is the passage that
	// says so: paycheck, quarter, year, month, sale, document or bill.
	Period, Settles, PeriodLaw string
	// Estimate is true when the amount covers another period than the one the law settles. Adding up estimates does not give the tax of the longer
	// period.
	Estimate        bool
	Form, Due, Note string
}

// IncomeLine is one line of an income computation.
type IncomeLine struct {
	Label  string
	Amount int64
	// Result marks a subtotal.
	Result bool
	Note   string
	// ID is the name of the step. Form is the line of a form, and Rule and Law the proved rule behind the amount; they may be empty.
	ID, Form, Rule, Law string
}

// ScopeQuestion is a yes-or-no question whose answer yes puts a case outside a plan. Refusal is the sentence for that case. Cite, Source and Quote name
// the passage that makes the fact matter.
type ScopeQuestion struct {
	ID       string `json:"id"`
	Group    string `json:"group"`
	Question string `json:"question"`
	Refusal  string `json:"refusal"`
	Cite     string `json:"cite"`
	Source   string `json:"source"`
	Quote    string `json:"quote"`
}

// OpenCondition is a fact on which some lines of a plan rest and which the plan neither asks nor decides. Rules names these lines by their rule.
type OpenCondition struct {
	Rules     []string
	Condition Condition
}

// Answer is what every plan returns: the lines to show and all values the plan computed.
type Answer struct {
	Lines       []Line
	Income      []IncomeLine
	Assumptions []string
	// Values holds the inputs, the totals over the rows and the value of every step, in the order of the plan.
	Values []int64

	plan []planStep
}

// planStep describes one step of a plan to the reader. The tables in plan_gen.go are printed from the proved plans.
type planStep struct {
	ID, Shown, Label, Government, PaidBy string
	Form, Due, Note                      string
	Rule, Period, Settles, PeriodLaw     string
	Estimate                             bool
}

// Estimated tells whether the value of a step is an estimate, like Line.Estimate does for lines. It panics on a name that is not a step.
func (a *Answer) Estimated(id string) bool {
	return a.plan[slices.IndexFunc(a.plan, func(s planStep) bool { return s.ID == id })].Estimate
}

func (a *Answer) tax(step int, amount, base int64, args ...int64) {
	s := a.plan[step]
	if s.Shown == "taxIfDue" && amount == 0 {
		return
	}
	r, _ := Lookup(s.Rule)
	a.Lines = append(a.Lines, Line{Label: s.Label, Government: s.Government, PaidBy: s.PaidBy, Amount: amount, Base: base, Rule: s.Rule, Args: args, Law: r.Law,
		Period: s.Period, Settles: s.Settles, PeriodLaw: s.PeriodLaw, Estimate: s.Estimate, Form: s.Form, Due: s.Due, Note: s.Note})
}

func (a *Answer) income(step int, amount int64) {
	s := a.plan[step]
	if s.Shown == "incomeIfAny" && amount == 0 {
		return
	}
	r, _ := Lookup(s.Rule)
	a.Income = append(a.Income, IncomeLine{Label: s.Label, Amount: amount, Result: s.Shown == "result", Note: s.Note, ID: s.ID, Form: s.Form, Rule: s.Rule, Law: r.Law})
}

func (a *Answer) assume(step int) { a.Assumptions = append(a.Assumptions, a.plan[step].Label) }

// foundPlace is what is known about a label.
type foundPlace struct {
	label       string
	zone, chart int64
}

func findPlace(label string) (foundPlace, error) {
	i := slices.IndexFunc(placeTable, func(p foundPlace) bool { return p.label == label })
	if i < 0 {
		return foundPlace{}, fmt.Errorf("kernel: no place in Miami-Dade County is called %q", label)
	}
	return placeTable[i], nil
}

// PlaceZone gives the number of a place in the room and food tax rules: 1 Miami Beach, 2 Bal Harbour, 3 Surfside, 0 anywhere else in the county. An
// unknown label is an error, never a default.
func PlaceZone(label string) (int64, error) {
	p, err := findPlace(label)
	return p.zone, err
}

// PlaceChartRow gives the row of a place in the Property Appraiser's millage chart. A label that is unknown, or that stands for several rows, is an
// error.
func PlaceChartRow(label string) (int64, error) {
	p, err := findPlace(label)
	if err != nil {
		return 0, err
	}
	if p.chart < 0 {
		return 0, fmt.Errorf("kernel: %q has more than one tax rate; use the label of one row of the chart", label)
	}
	return p.chart, nil
}
