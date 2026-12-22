package ui

import (
	"context"
	"slices"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rpc"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/tax"
)

// questionList asks the questions that the service says a case raises. Nothing is answered at the start, because a silent no would show an amount for a case
// that the law treats in another way.
type questionList struct {
	questions []tax.Question
	answers   map[string]*rx.Signal[string]
	problems  map[string]*rx.Signal[string]
	asked     *rx.Signal[[]string]
}

// loadQuestions fetches the texts. Without them the page still works and says what is missing in one sentence.
func loadQuestions(ctx context.Context, q *rpc.QueryDef[api.Empty, api.QuestionList]) []tax.Question {
	out, err := q.Call(ctx, api.Empty{})
	if err != nil {
		return nil
	}
	return out.Questions
}

func newQuestionList(qs []tax.Question, given map[string]tax.Answer, asked []string) *questionList {
	l := &questionList{questions: qs, answers: map[string]*rx.Signal[string]{}, problems: map[string]*rx.Signal[string]{}, asked: rx.NewEqual(asked, slices.Equal[[]string])}
	for _, q := range qs {
		l.answers[q.ID], l.problems[q.ID] = rx.New(string(given[q.ID])), rx.New("")
	}
	return l
}

// raisedBy lists the questions that an answer or a refusal rests on.
func raisedBy(p *problem, asked []string) []string {
	if p == nil {
		return asked
	}
	var out []string
	for id := range p.Questions {
		out = append(out, id)
	}
	slices.Sort(out)
	return out
}

// given are the answers to the questions on the page.
func (l *questionList) given() map[string]tax.Answer {
	out := map[string]tax.Answer{}
	for _, id := range l.asked.Peek() {
		if a := l.answers[id]; a != nil && a.Peek() != "" {
			out[id] = tax.Answer(a.Peek())
		}
	}
	return out
}

// update shows the questions that the latest answer or refusal names. A question that was on the page already and is still open is marked. When the service gave
// another refusal, the questions stay as they are.
func (l *questionList) update(p *problem, asked []string) {
	if p != nil && len(p.Questions) == 0 {
		return
	}
	before := l.asked.Peek()
	for _, id := range before {
		wrong := ""
		if p != nil && p.Questions[id] == tax.NotAnswered {
			wrong = "Answer yes or no."
		}
		if s := l.problems[id]; s != nil {
			s.Set(wrong)
		}
	}
	l.asked.Set(raisedBy(p, asked))
}

// watch reads every answer, so that a changed one marks the result as out of date.
func (l *questionList) watch(t *rx.Track) {
	for _, a := range l.answers {
		a.Get(t)
	}
}

func (l *questionList) node(ctx context.Context) h.Node {
	shown := func(t *rx.Track) []string {
		asked := l.asked.Get(t)
		var out []string
		for _, q := range l.questions {
			if slices.Contains(asked, q.ID) {
				out = append(out, q.ID)
			}
		}
		return out
	}
	return h.If(func(t *rx.Track) bool { return len(shown(t)) > 0 }, func(ctx context.Context) h.Node {
		return kit.Fieldset(ctx, kit.FieldsetOpts{Common: kit.Common{Description: kit.Lit("The tax depends on these facts, and only you can know them.")}, Legend: kit.Lit("Questions about this case"),
			Body: func(ctx context.Context) h.Node { return h.Div(formStyle, h.ForValues(shown, l.question)) }})
	})
}

func (l *questionList) question(ctx context.Context, id string) h.Node {
	q := l.questions[slices.IndexFunc(l.questions, func(q tax.Question) bool { return q.ID == id })]
	wrong := l.problems[id]
	return kit.RadioGroup(ctx, kit.RadioGroupOpts{Common: kit.Common{Description: kit.Lit(sentence(q.Cite))}, Legend: kit.Lit(q.Question),
		Value: l.answers[id], Layout: kit.RadioInline, Options: []kit.Option{option(answerYes, "Yes"), option(answerNo, "No")},
		Invalid: func(t *rx.Track) bool { return wrong.Get(t) != "" }, Error: kit.Fn(wrong.Get), OnChange: func(string) { wrong.Set("") }})
}
