package ui

import (
	"context"
	"path"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"

	"github.com/monstercameron/provenue/api"
)

// The answers to a condition. An empty answer means that the reader has not said yet.
const (
	answerYes = "yes"
	answerNo  = "no"
)

// conditionList asks the reader about every fact that a rule needs and cannot test. Nothing is answered at the start, because a silent yes would show
// an amount as the tax when it is not.
type conditionList struct {
	conditions []api.Condition
	answers    []*rx.Signal[string]
	problems   []*rx.Signal[string]
}

func newConditionList(cs []api.Condition) *conditionList {
	l := &conditionList{conditions: cs}
	for range cs {
		l.answers, l.problems = append(l.answers, rx.New("")), append(l.problems, rx.New(""))
	}
	return l
}

// node is the list of questions. It stands outside the form of the numbers: an answer changes what the result means, not the numbers sent.
func (l *conditionList) node(ctx context.Context) h.Node {
	if len(l.conditions) == 0 {
		return h.Fragment()
	}
	items := []h.Item{formStyle, h.Aria("label", "Does this rule apply?"), h.H2(h2Style, h.T("Does this rule apply?")),
		h.P(small, h.T("The rule cannot check these facts. Its result is the tax only if every answer is yes."))}
	for i, c := range l.conditions {
		answer, wrong := l.answers[i], l.problems[i]
		items = append(items, kit.RadioGroup(ctx, kit.RadioGroupOpts{Common: kit.Common{Description: kit.Lit(sentence(c.Cite))}, Legend: kit.Lit(sentence(c.Text)),
			Value: answer, Layout: kit.RadioInline, Options: []kit.Option{option(answerYes, "Yes"), option(answerNo, "No")},
			Invalid: func(t *rx.Track) bool { return wrong.Get(t) != "" }, Error: kit.Fn(wrong.Get), OnChange: func(string) { wrong.Set("") }}))
	}
	return h.Section(items...)
}

// read reports whether every question is answered, and says so beside each one that is not.
func (l *conditionList) read() bool {
	ok := true
	for i, a := range l.answers {
		wrong := ""
		if a.Peek() == "" {
			wrong, ok = "Answer yes or no.", false
		}
		l.problems[i].Set(wrong)
	}
	return ok
}

// guard shows the amount only when every answer is yes. One no is enough to say that this rule does not give the tax.
func (l *conditionList) guard(heading *h.ElRef, amount func() h.Node) h.Node {
	if len(l.conditions) == 0 {
		return amount()
	}
	return h.Div(h.Role("status"), h.Key(func(t *rx.Track) string {
		var all []string
		for _, a := range l.answers {
			all = append(all, a.Get(t))
		}
		return strings.Join(all, ",")
	}, func(_ context.Context, all string) h.Node {
		var no []h.Item
		waits := false
		for i, a := range strings.Split(all, ",") {
			switch a {
			case answerYes:
			case answerNo:
				no = append(no, h.Div(quoteItem, h.P(para, h.T("You said no to: "+sentence(l.conditions[i].Text))), conditionQuote(l.conditions[i])))
			default:
				waits = true
			}
		}
		switch {
		case len(no) > 0:
			return h.Div(stack, resultHeading(heading, "This rule does not give the tax"),
				h.P(para, h.T("The law makes it depend on a fact that you say is not true. We show no amount, because it would not be the tax.")), h.Div(no...))
		case waits:
			return h.Div(stack, resultHeading(heading, "Answer the questions first"),
				h.P(para, h.T("The amount appears here when you have answered yes to every question under “Does this rule apply?”.")))
		}
		return amount()
	}))
}

// conditionQuote is the passage that sets a condition.
func conditionQuote(c api.Condition) h.Node {
	return h.Div(stackTight, h.Blockquote(quote, h.T("“"+c.Quote+"”")), h.P(cite, h.T(sentence(c.Cite)+" Archived copy: "+path.Base(c.Source))))
}

// conditionsNode lists the conditions of a rule with the words of the law and a link to them.
func conditionsNode(ctx context.Context, cs []api.Condition) h.Node {
	items := []h.Item{stackTight, h.P(small, h.T("The rule does not test these facts. Its result is the tax only when all of them are true."))}
	for _, c := range cs {
		items = append(items, quoteNode(ctx, quotation{numbers: sentence(c.Text), quote: c.Quote, cite: c.Cite, source: c.Source}))
	}
	return h.Div(items...)
}
