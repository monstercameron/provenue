// Package kernel computes individual taxes.
//
// Every function in the *_gen.go files is printed from a rule that was proved in Lean (see proofs/). This file holds the only
// hand-written code in the package: the error type and the rule registry's types. It contains no tax arithmetic.
//
// Money is int64 cents. Rates are whole numbers per 100,000. Each exported function rejects input outside the range for which its
// proof holds; inside that range, the proof says no operation overflows and the result equals the specification.
package kernel

import (
	"fmt"
	"slices"
	"strings"
)

// RangeError reports an input outside the range covered by a rule's proof.
type RangeError struct {
	Rule, Input   string
	Got, Min, Max int64
}

func (e *RangeError) Error() string {
	return fmt.Sprintf("%s: %s is %d, outside the proved range %d to %d", e.Rule, e.Input, e.Got, e.Min, e.Max)
}

// Input describes one argument of a rule.
type Input struct {
	Name string
	// Unit is cents, count, flag, rate, mill4 or choice:a,b,c.
	Unit     string
	Min, Max int64
	Doc      string
}

// Options returns the labels of a choice input. The position of a label is its number. It returns nil for other inputs.
func (in Input) Options() []string {
	labels, ok := strings.CutPrefix(in.Unit, "choice:")
	if !ok {
		return nil
	}
	return strings.Split(labels, ",")
}

// Option returns the number of a label. Look it up for every rule: the numbers belong to the list of that rule. Place 16 is Miami for the utility tax on
// electricity and Miami Gardens for the one on water, because the lists hold only the places that have the tax.
func (in Input) Option(label string) (int64, error) {
	if i := slices.Index(in.Options(), label); i >= 0 {
		return int64(i), nil
	}
	return 0, fmt.Errorf("%s: %q is not one of its choices", in.Name, label)
}

// Branch lists the argument values on which a condition applies.
type Branch struct {
	Input  string  `json:"input"`
	Values []int64 `json:"values"`
}

// Condition is a fact that decides whether a rule applies at all and that the rule does not test.
type Condition struct {
	// Text is a statement that is true when the rule applies.
	Text string
	// Cite names the passage, Source the archived file that holds it, and Quote gives its words.
	Cite, Source, Quote string
	Branch              *Branch
}

// Rule describes one exported rule so that callers can list and evaluate rules by name.
type Rule struct {
	Name, Title, Jurisdiction, Category string
	// Unit is the unit of the result.
	Unit, Doc, Law string
	// Records are the ids of the research records behind the rule.
	Records []string
	Inputs  []Input
	// Conditions must all be true for the result to be the tax. Eval does not check them.
	Conditions []Condition
	call       func([]int64) (int64, error)
}

// Eval applies the rule to arguments in the order of Inputs.
func (r Rule) Eval(args ...int64) (int64, error) {
	if len(args) != len(r.Inputs) {
		return 0, fmt.Errorf("%s: got %d arguments, want %d", r.Name, len(args), len(r.Inputs))
	}
	return r.call(args)
}

// Lookup finds a rule by name.
func Lookup(name string) (Rule, bool) {
	for _, r := range Rules {
		if r.Name == name {
			return r, true
		}
	}
	return Rule{}, false
}
