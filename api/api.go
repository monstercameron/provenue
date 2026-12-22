// Package api is the contract between the server and its clients: procedure names and message types, and nothing else. It is shared by the native
// server and the WebAssembly portal. Business answers are the types of package tax.
package api

import (
	"fmt"
	"slices"

	"github.com/monstercameron/GoWebFrameWerks/rpc"
	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/tax"
	"github.com/monstercameron/provenue/tax/freelancer"
)

// RuleInput describes one argument of a kernel rule.
type RuleInput struct {
	Name string `json:"name"`
	// Unit is cents, count, flag, rate (per 100,000), mill4 (1/10,000 mill), qty (hundredths) or choice.
	Unit string `json:"unit"`
	// Choices are the labels of a choice input; the argument is the position.
	Choices []string `json:"choices,omitempty"`
	Min     int64    `json:"min"`
	Max     int64    `json:"max"`
	Doc     string   `json:"doc"`
}

// Branch is the set of choices or flag values that make a question apply.
type Branch struct {
	Input  string  `json:"input"`
	Values []int64 `json:"values"`
}

// Condition is a fact that must be true for the result of a rule to be the tax. The rule does not test it, so the user must be asked.
type Condition struct {
	// ID is the lowercase hexadecimal SHA-256 digest of Text.
	ID   string `json:"id"`
	Text string `json:"text"`
	Cite string `json:"cite"`
	// Source is the archived file and Quote its words.
	Source string  `json:"source"`
	Quote  string  `json:"quote"`
	Branch *Branch `json:"branch,omitempty"`
}

// Rule describes one kernel rule.
type Rule struct {
	Name         string      `json:"name"`
	Title        string      `json:"title"`
	Jurisdiction string      `json:"jurisdiction"`
	Category     string      `json:"category"`
	Unit         string      `json:"unit"`
	Doc          string      `json:"doc"`
	Law          string      `json:"law"`
	Inputs       []RuleInput `json:"inputs"`
	Conditions   []Condition `json:"conditions,omitempty"`
}

// Applies reports whether a question is open. With no arguments (an aggregate
// line in the portal), keep every possibility visible.
func (r Rule) Applies(c Condition, args []int64) bool {
	if c.Branch == nil {
		return true
	}
	for i, in := range r.Inputs {
		if in.Name == c.Branch.Input {
			return i >= len(args) || slices.Contains(c.Branch.Values, args[i])
		}
	}
	return true
}

// AreaList names the rows of the property tax chart: the labels that tax.YearInput.Area accepts.
type AreaList struct {
	Areas []string `json:"areas"`
}

// Empty is the input of procedures that take none.
type Empty struct{}

// RuleList is every rule the kernel exports.
type RuleList struct {
	Rules []Rule `json:"rules"`
}

// EvalRequest asks for one rule at one point.
type EvalRequest struct {
	Rule string  `json:"rule"`
	Args []int64 `json:"args"`
	// Choices repeats every choice input by the label that Args means. The same number can stand for another city in another rule, so a number alone is
	// refused.
	Choices map[string]string `json:"choices,omitempty"`
	// Answers is keyed by condition ID. Every applicable condition needs an answer for ordinary evaluation.
	Answers map[string]bool `json:"answers,omitempty"`
	// FormulaOnly requests arithmetic without an applicability decision.
	FormulaOnly bool `json:"formulaOnly,omitempty"`
}

// Choose returns the number of a label in one choice input of this rule. A program that carries a choice from one rule to another carries the label and asks
// each rule for its own number.
func (r Rule) Choose(input, label string) (int64, error) {
	for _, in := range r.Inputs {
		if in.Name == input && len(in.Choices) > 0 {
			if i := slices.Index(in.Choices, label); i >= 0 {
				return int64(i), nil
			}
			return 0, fmt.Errorf("%s: %s has no choice %q", r.Name, input, label)
		}
	}
	return 0, fmt.Errorf("%s has no choice input %q", r.Name, input)
}

// Eval builds the request for a rule at one point, with the labels of its choices. The numbers in args must come from this rule's own lists, as those of a form
// built from r do, or from Choose: a number taken from another rule would get this rule's label and pass the check of the server.
func Eval(r Rule, args []int64) EvalRequest {
	in := EvalRequest{Rule: r.Name, Args: args}
	for i, ri := range r.Inputs {
		if i < len(args) && len(ri.Choices) > 0 && args[i] >= 0 && args[i] < int64(len(ri.Choices)) {
			if in.Choices == nil {
				in.Choices = map[string]string{}
			}
			in.Choices[ri.Name] = ri.Choices[args[i]]
		}
	}
	return in
}

// ConditionStatus states what was checked for a successful rule evaluation.
type ConditionStatus string

const (
	// FormulaOnly skips condition checks.
	FormulaOnly ConditionStatus = "formula_only"
	// NoConditionsRecorded means the rule's list of conditions is empty.
	NoConditionsRecorded ConditionStatus = "no_conditions_recorded"
	// ConditionsSatisfied means every applicable recorded condition was answered yes.
	ConditionsSatisfied ConditionStatus = "conditions_satisfied"
)

// EvalResponse is the exact result, in the rule's unit.
type EvalResponse struct {
	Value           int64           `json:"value"`
	FormulaOnly     bool            `json:"formulaOnly"`
	ConditionStatus ConditionStatus `json:"conditionStatus"`
	Notice          string          `json:"notice"`
	Unit            string          `json:"unit"`
}

// QuestionList is the questions of one calculation in the order in which they should be asked. Version is set where the procedure has one.
type QuestionList struct {
	Version   string                `json:"version,omitempty"`
	Questions []freelancer.Question `json:"questions"`
}

// ExplainRequest asks why a rule is right.
type ExplainRequest struct {
	Rule string `json:"rule"`
}

// ExplainResponse carries the rule, its theorems and the constants it takes from the law.
type ExplainResponse struct {
	Rule Rule         `json:"rule"`
	Why  explain.Rule `json:"why"`
}

// CodeQuestions is the error code of a request that needs answers first. The fields of the error name every question that the case raises: tax.NotAnswered where
// the answer is missing, tax.OutOfScope where it puts the case outside the calculator, and Answered otherwise.
const (
	CodeQuestions = "questions"
	Answered      = "answered"
)

// Registry lists all procedures.
var Registry = rpc.NewRegistry()

// The procedures. All are queries: the service computes and stores nothing.
var (
	ListAreas   = rpc.Query[Empty, AreaList](Registry, "areas.list")
	ListRules   = rpc.Query[Empty, RuleList](Registry, "rules.list")
	EvalRule    = rpc.Query[EvalRequest, EvalResponse](Registry, "rules.eval")
	ExplainRule = rpc.Query[ExplainRequest, ExplainResponse](Registry, "rules.explain")
	Paycheck    = rpc.Query[tax.PaycheckInput, tax.Paycheck](Registry, "tax.paycheck")
	Sale        = rpc.Query[tax.SaleInput, tax.Sale](Registry, "tax.sale")
	Closing     = rpc.Query[tax.ClosingInput, tax.Closing](Registry, "tax.closing")
	// SaleQuestions and ClosingQuestions list everything that Sale and Closing may ask. A request that leaves out an answer which its case needs is refused with
	// the code CodeQuestions.
	SaleQuestions    = rpc.Query[Empty, QuestionList](Registry, "tax.sale.questions")
	ClosingQuestions = rpc.Query[Empty, QuestionList](Registry, "tax.closing.questions")
	BusinessYear     = rpc.Query[tax.YearInput, tax.Year](Registry, "tax.year")
	// FreelancerReturn answers for one kind of taxpayer and refuses everyone else with reasons. A new version gets a new procedure name.
	FreelancerReturn = rpc.Query[freelancer.Request, freelancer.Response](Registry, "freelancer.return.v3")
	// FreelancerQuestions lists what FreelancerReturn must be told.
	FreelancerQuestions = rpc.Query[Empty, QuestionList](Registry, "freelancer.questions.v3")
)
