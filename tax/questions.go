package tax

import (
	"errors"
	"fmt"
	"maps"
	"slices"
	"strings"

	"github.com/monstercameron/provenue/kernel"
)

// Question is a fact that a rule cannot see. Where Refusal is empty, the answer decides whether one tax is due, and yes and no are both fine. Otherwise a yes puts
// the case outside this calculator, and Refusal says why.
type Question = kernel.ScopeQuestion

// SaleQuestions lists everything that ComputeSale may ask. One sale raises only a few of them.
func SaleQuestions() []Question { return kernel.SaleScope }

// ClosingQuestions lists everything that ComputeClosing may ask.
func ClosingQuestions() []Question { return kernel.ClosingScope }

// Refusal is one answer that stands between a question and an amount.
type Refusal struct {
	// Code is not_answered or out_of_scope (the answer was yes).
	Code     string   `json:"code"`
	Question Question `json:"question"`
}

// The codes of a Refusal.
const (
	NotAnswered = "not_answered"
	OutOfScope  = "out_of_scope"
)

// QuestionsError says which answers are missing or put the case outside the calculator. There is no amount then.
type QuestionsError struct {
	Refusals []Refusal
	// Asked lists all questions that this case raises, answered or not.
	Asked []string
}

func (e *QuestionsError) Error() string {
	var out, open []string
	for _, r := range e.Refusals {
		if r.Code == OutOfScope {
			out = append(out, r.Question.Refusal)
		} else {
			open = append(open, r.Question.Question)
		}
	}
	if len(out) > 0 {
		return "tax: " + strings.Join(out, " ")
	}
	return "tax: answer yes or no first: " + strings.Join(open, " ")
}

// The numbers that a plan takes for an answer.
const (
	answerNo int64 = iota
	answerYes
	answerOpen = kernel.SaleOtherRateNotStated
)

// ask runs a plan that asks questions. fields says where each answer goes. The plan itself refuses an answer that is missing or puts the case outside, which is
// proved. ask only finds out which questions this case raises, by giving no answer and replacing each refused one by a no, and puts words to the refusals.
func ask(questions []Question, given map[string]Answer, fields map[string]*int64, run func() error) (asked []string, err error) {
	for _, id := range slices.Sorted(maps.Keys(given)) {
		if fields[id] == nil {
			return nil, fmt.Errorf("tax: there is no question %q", id)
		}
		if a := given[id]; a != No && a != Yes && a != "" {
			return nil, fmt.Errorf("tax: the answer to %q must be yes or no, not %q", id, a)
		}
	}
	for _, f := range fields {
		*f = answerOpen
	}
	raised := map[string]bool{}
	for {
		err := run()
		if id := refusedQuestion(questions, err); id != "" && !raised[id] {
			raised[id], *fields[id] = true, answerNo
			continue
		}
		if err != nil {
			return nil, readable(err)
		}
		break
	}
	var refusals []Refusal
	for _, q := range questions {
		if !raised[q.ID] {
			continue
		}
		asked = append(asked, q.ID)
		switch a := given[q.ID]; {
		case a == "":
			refusals = append(refusals, Refusal{NotAnswered, q})
		case a == Yes && q.Refusal != "":
			refusals = append(refusals, Refusal{OutOfScope, q})
		case a == Yes:
			*fields[q.ID] = answerYes
		}
	}
	if len(refusals) > 0 {
		return asked, &QuestionsError{Refusals: refusals, Asked: asked}
	}
	return asked, readable(run())
}

// refusedQuestion is the question whose answer a plan refused, or empty. The step that asks has the name of the question with "ask" in front.
func refusedQuestion(questions []Question, err error) string {
	var re *kernel.RangeError
	if !errors.As(err, &re) {
		return ""
	}
	for _, q := range questions {
		if re.Input == "ask"+strings.ToUpper(q.ID[:1])+q.ID[1:] {
			return q.ID
		}
	}
	return ""
}

// OpenCondition is a fact on which some of the taxes in an answer rest, and which nobody checked: it was neither asked nor decided by the input. The tax is right
// only if it is true. Rules names the lines by their rule.
type OpenCondition struct {
	Text   string   `json:"text"`
	Cite   string   `json:"cite"`
	Source string   `json:"source"`
	Quote  string   `json:"quote"`
	Rules  []string `json:"rules"`
}

// openConditions are the open conditions of a plan, for the lines that are in the answer.
func openConditions(plan string, lines []Line) []OpenCondition {
	var out []OpenCondition
	for _, o := range kernel.OpenConditions[plan] {
		rules := slices.DeleteFunc(slices.Clone(o.Rules), func(r string) bool { return !slices.ContainsFunc(lines, func(l Line) bool { return l.Rule == r }) })
		if len(rules) > 0 {
			c := o.Condition
			out = append(out, OpenCondition{c.Text, c.Cite, c.Source, c.Quote, rules})
		}
	}
	return out
}
