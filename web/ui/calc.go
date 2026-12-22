package ui

import (
	"context"
	"errors"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/app"
	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rpc"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/tax"
)

// problem says in plain words why there is no answer.
type problem struct {
	Title string `json:"title"`
	Text  string `json:"text"`
	// Questions is set when answers stand between the reader and an amount. It holds the state of every question that the case raises.
	Questions map[string]string `json:"questions,omitempty"`
}

// onlyOpen reports whether nothing is wrong except that questions are open.
func (p *problem) onlyOpen() bool {
	for _, state := range p.Questions {
		if state == tax.OutOfScope {
			return false
		}
	}
	return len(p.Questions) > 0
}

// explainProblem turns an error of the service into words for the reader. For a number outside the range covered by the proofs it asks the service
// what the input means, so that the message can name it.
func explainProblem(ctx context.Context, err error) *problem {
	var se *rpc.StatusError
	if !errors.As(err, &se) || se.HTTPStatus() >= 500 {
		return &problem{Title: "We could not reach the calculator", Text: "Check your connection, then try again. Nothing you typed has been lost."}
	}
	switch se.Code {
	case "out_of_range":
		return rangeProblem(ctx, se)
	case api.CodeQuestions:
		p := &problem{Title: "We cannot work this out", Text: strings.TrimPrefix(se.Message, "tax: "), Questions: se.FieldErrors()}
		if p.onlyOpen() {
			p.Title, p.Text = "Answer the questions first", "The law makes the tax depend on facts that we cannot see. The amount appears when you have answered the questions about this case."
		}
		return p
	case "invalid_input":
		return &problem{Title: "This cannot be computed", Text: se.Message}
	}
	return &problem{Title: "The calculator refused this request", Text: se.Message}
}

func rangeProblem(ctx context.Context, se *rpc.StatusError) *problem {
	const title = "One of the numbers is outside the range we have proved"
	rule, input := se.FieldErrors()["rule"], se.FieldErrors()["input"]
	out, err := api.ExplainRule.Call(ctx, api.ExplainRequest{Rule: rule})
	if err == nil {
		for _, in := range out.Rule.Inputs {
			if in.Name == input {
				return &problem{Title: title, Text: "The rule “" + out.Rule.Title + "” takes this input: " + sentence(inputLabel(in)) + " " + rangeText(in) +
					" Outside that range we give no answer, because the proof does not cover it."}
			}
		}
	}
	return &problem{Title: title, Text: se.Message}
}

// rangeText says which values an input may have.
func rangeText(in api.RuleInput) string {
	return "It must be between " + formatInput(in, in.Min) + " and " + formatInput(in, in.Max) + "."
}

// loaded is what a page starts with: an input and its answer, computed before the page is sent. A failed computation is data too, so that the page
// still appears and can say what is wrong.
type loaded[In, Out any] struct {
	In      In       `json:"in"`
	Out     Out      `json:"out"`
	Problem *problem `json:"problem,omitempty"`
}

func load[In, Out any](ctx context.Context, q *rpc.QueryDef[In, Out], in In) loaded[In, Out] {
	out, err := q.Call(ctx, in)
	l := loaded[In, Out]{In: in, Out: out}
	if err != nil {
		l.Problem = explainProblem(ctx, err)
	}
	return l
}

// answer is a finished computation. Seq grows with every one, so that a page can tell two equal answers apart.
type answer[In, Out any] struct {
	Seq int
	loaded[In, Out]
}

// calc runs one procedure for a form and holds its latest answer.
type calc[In, Out any] struct {
	query *rpc.QueryDef[In, Out]
	busy  *rx.Signal[bool]
	// changed is true while the form says something else than the answer beside it.
	changed *rx.Signal[bool]
	last    *rx.Signal[answer[In, Out]]
	heading *h.ElRef
	started int
}

func newCalc[In, Out any](q *rpc.QueryDef[In, Out], first loaded[In, Out]) *calc[In, Out] {
	return &calc[In, Out]{query: q, busy: rx.New(false), changed: rx.New(false), last: rx.NewEqual(answer[In, Out]{loaded: first}, nil), heading: &h.ElRef{}}
}

// run asks the service and calls done, if given, when the answer is on the page. An answer that arrives after a newer question is dropped.
func (c *calc[In, Out]) run(ctx context.Context, in In, done func(ok bool)) {
	c.started++
	seq := c.started
	c.busy.Set(true)
	c.changed.Set(false)
	app.Go(ctx, func(ctx context.Context) {
		l := load(ctx, c.query, in)
		if seq != c.started {
			return
		}
		c.last.Set(answer[In, Out]{Seq: seq, loaded: l})
		c.busy.Set(false)
		if done != nil {
			done(l.Problem == nil)
		}
	})
}

// form is the form whose answer c holds. Typing or choosing marks the answer as out of date until the form is sent again.
func (c *calc[In, Out]) form(label string, submit func(), body ...h.Item) h.Node {
	mark := func(h.Event) { c.changed.Set(true) }
	return h.Form(append([]h.Item{formStyle, h.Aria("label", label), h.Submit(submit), h.On("input", mark), h.On("change", mark)}, body...)...)
}

// watch marks the answer as out of date when a signal that read uses changes. It is for the check boxes and searchable lists, which are not native
// fields and send no input event.
func (c *calc[In, Out]) watch(ctx context.Context, read func(t *rx.Track)) {
	first := true
	rx.Effect(ctx, func(_ context.Context, t *rx.Track) {
		read(t)
		if !first {
			c.changed.Set(true)
		}
		first = false
	})
}

// result draws the latest answer, or what went wrong, and says out loud when it changes.
func (c *calc[In, Out]) result(ctx context.Context, title string, draw func(ctx context.Context, in In, out Out) h.Node) h.Node {
	return h.Section(stack, waiting, h.Aria("label", title), h.BindAttr("data-busy", func(t *rx.Track) string {
		if c.busy.Get(t) {
			return "true"
		}
		return ""
	}),
		c.status(),
		h.If(c.changed.Get, func(context.Context) h.Node {
			return h.P(outOfDate, h.T("You changed the form. This result is for the earlier answers. Send the form to update it."))
		}),
		h.Key(func(t *rx.Track) int { return c.last.Get(t).Seq }, func(ctx context.Context, _ int) h.Node {
			a := c.last.Peek()
			if a.Problem != nil {
				return problemNode(ctx, a.Problem)
			}
			return draw(ctx, a.In, a.Out)
		}))
}

// status is a line for screen readers that follows the computation.
func (c *calc[In, Out]) status() h.Node {
	return h.P(srOnly, h.Role("status"), h.Text(func(t *rx.Track) string {
		a := c.last.Get(t)
		switch {
		case c.busy.Get(t):
			return "Working it out."
		case a.Seq == 0:
			return ""
		case a.Problem != nil:
			return "No answer. " + a.Problem.Title + "."
		}
		return "The answer has been updated."
	}))
}

func problemNode(ctx context.Context, p *problem) h.Node {
	tone := widgets.ToneDanger
	if p.onlyOpen() {
		tone = widgets.ToneInfo
	}
	return widgets.Alert(ctx, widgets.AlertOpts{Tone: tone, Variant: widgets.AlertAccent, Title: kit.Lit(p.Title), Text: kit.Lit(p.Text)})
}

// submitButton is the main button of a form. Before the program has started in the browser it says so and does nothing.
func submitButton(ctx context.Context, label string, busy *rx.Signal[bool]) h.Node {
	ready := rx.New(false)
	return h.Div(row, h.OnMount(func(context.Context, *h.ElRef) { ready.Set(true) }),
		kit.Button(ctx, kit.ButtonOpts{Label: kit.Lit(label), Type: kit.TypeSubmit, Flat: true,
			Busy: func(t *rx.Track) bool { return busy.Get(t) || !ready.Get(t) },
			BusyLabel: kit.Fn(func(t *rx.Track) string {
				if ready.Get(t) {
					return "Working it out…"
				}
				return "Starting the calculator…"
			})}),
		h.P(small, noScripts, h.T("The form needs scripts, which are turned off in your browser. Everything else on this page works without them.")))
}

// reveal moves to the answer after a computation. On a phone the answer is below the form.
func (c *calc[In, Out]) reveal(ok bool) {
	if ok {
		c.heading.Focus()
		c.heading.ScrollIntoView(h.ScrollOpts{Block: "nearest"})
	}
}

// resultHeading is the first line of an answer. It can take the focus, so that a screen reader starts reading there.
func resultHeading(ref *h.ElRef, text string) h.Node {
	return h.H2(h2Style, h.Attr("tabindex", "-1"), h.Ref(ref), h.T(text))
}
