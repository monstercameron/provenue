package ui

import (
	"context"
	"fmt"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"

	"github.com/monstercameron/provenue/tax/freelancer"
)

// amount is one of the five amounts. The text is what the visitor typed; value counts only when known is true.
type amount struct {
	label, help   string
	text, problem *rx.Signal[string]
	ref           *h.ElRef
	value         int64
	known         bool
}

func newAmount(label, help string) *amount {
	return &amount{label: label, help: help, text: rx.New(""), problem: rx.New(""), ref: &h.ElRef{}}
}

// read takes over what was typed, or says beside the field what is wrong with it.
func (a *amount) read() {
	v, err := parseMoney(a.text.Peek())
	a.value, a.known = v, err == nil
	a.problem.Set("")
	if err != nil {
		a.problem.Set(err.Error())
	}
}

func (a *amount) set(cents int64) {
	a.text.Set(plain(cents))
	a.read()
}

func (a *amount) clear() {
	a.text.Set("")
	a.problem.Set("")
	a.value, a.known = 0, false
}

// group is a part of the scope check. It is answered when something in it is ticked or when the visitor confirmed that nothing applies.
type group struct {
	name      string
	questions []freelancer.Question
	ticks     []*rx.Signal[bool]
	none      *rx.Signal[bool]
	ref       *h.ElRef
	// about is the amount that the questions of the group are about, or nil. For an amount of zero the page does not show them and answers no to each.
	about *amount
	// inherited says that the answers were filled in with an example and not given by the visitor.
	inherited bool
}

// aboutAmount names the groups whose questions are about one amount.
var aboutAmount = map[string]func(*form) *amount{
	"Your health insurance": func(f *form) *amount { return f.premiums },
	"Your SEP":              func(f *form) *amount { return f.sep },
}

// shown says whether the questions are put to the visitor.
func (g *group) shown() bool { return g.about == nil || g.about.known && g.about.value != 0 }

// reopen takes back that nothing in the group applies. A tick stays, because it leads to a refusal in any event.
func (g *group) reopen() {
	g.none.Set(false)
	g.inherited = false
}

func (g *group) ticked() int {
	n := 0
	for _, t := range g.ticks {
		if t.Peek() {
			n++
		}
	}
	return n
}

// answered says whether every question of the group has an answer. If the group is about an amount of zero, the answer to each is no. While the amount is
// missing, the amount is what has to be answered first.
func (g *group) answered() bool { return !g.shown() || g.none.Peek() || g.ticked() > 0 }

// form is the case on the page and what the page remembers about it.
type form struct {
	receipts, expenses, payments, premiums, sep *amount
	groups                                      []*group
	// version grows with every change of the case, and everything that shows the result is drawn again.
	version *rx.Signal[int]
	ready   *rx.Signal[bool]
	// open has one signal for each line of the return, by ID, so that a line stays open when an amount changes.
	open      map[string]*rx.Signal[bool]
	lines     map[string]*h.ElRef
	resultRef *h.ElRef
	copied    *rx.Signal[string]
	now       outcome
}

func newForm(context.Context) *form {
	f := &form{
		receipts: newAmount("Gross receipts", "Everything your customers paid you in 2026, before expenses. This is line 1 of Schedule C."),
		expenses: newAmount("Expenses", "The sum of lines 28 and 30 and of the cost of goods on your Schedule C. Every line there is a whole-dollar amount: add the cents inside one line first, round it, then add the lines. Your own health insurance and retirement savings do not belong here. Type 0 if there were none."),
		payments: newAmount("Estimated tax paid", "What you paid for 2026 with Form 1040-ES, and any overpayment from 2025 that was applied to 2026. Type 0 if there was nothing."),
		premiums: newAmount("Health insurance premiums", "What you really paid in 2026 for your own medical, dental and vision insurance. Leave out a month only if you could have joined a health plan that is partly paid by your own employer, or by the employer of your spouse, your dependent or your child under 27. An offer through anybody else, such as a parent, does not matter. Type 0 if there was nothing."),
		sep:      newAmount("SEP contribution", "The money that your business pays into your own SEP IRA for 2026 under a written SEP agreement, until your return is due. Growth and your personal IRA deposits do not count. The law allows at most 20% of your net profit less half of your self-employment tax, and never more than $72,000. Type 0 if you have no SEP."),
		version:  rx.New(0), ready: rx.New(false), open: map[string]*rx.Signal[bool]{}, lines: map[string]*h.ElRef{}, resultRef: &h.ElRef{}, copied: rx.New("")}
	at := map[string]*group{}
	for _, q := range freelancer.Questions() {
		g := at[q.Group]
		if g == nil {
			g = &group{name: q.Group, none: rx.New(false), ref: &h.ElRef{}}
			if about := aboutAmount[q.Group]; about != nil {
				g.about = about(f)
			}
			at[q.Group] = g
			f.groups = append(f.groups, g)
		}
		g.questions = append(g.questions, q)
		g.ticks = append(g.ticks, rx.New(false))
	}
	f.now = f.work()
	return f
}

func (f *form) amounts() []*amount {
	return []*amount{f.receipts, f.expenses, f.payments, f.premiums, f.sep}
}

// typed takes over what the visitor typed into one field. The answers about an amount belong to that amount: if it changes, they have to be given again.
func (f *form) typed(a *amount) {
	value, known := a.value, a.known
	a.read()
	if a.value == value && a.known == known {
		return
	}
	for _, g := range f.groups {
		if g.about == a {
			g.reopen()
			if value == 0 {
				g.untick()
			}
		}
	}
}

// changed works out the case again and draws the result.
func (f *form) changed() {
	f.now = f.work()
	f.copied.Set("")
	f.version.Set(f.version.Peek() + 1)
}

// tick answers one question. An answer yes takes back "none of these".
func (f *form) tick(g *group, i int, yes bool) {
	g.inherited = false
	g.ticks[i].Set(yes)
	if yes {
		g.none.Set(false)
	}
	f.changed()
}

// confirm says that nothing in the group applies, or takes that back.
func (f *form) confirm(g *group, yes bool) {
	g.none.Set(yes)
	g.inherited = false
	if yes {
		g.untick()
	}
	f.changed()
}

func (g *group) untick() {
	for _, t := range g.ticks {
		t.Set(false)
	}
}

func (f *form) clear() {
	for _, a := range f.amounts() {
		a.clear()
	}
	for _, g := range f.groups {
		g.reopen()
		g.untick()
	}
	for _, o := range f.open {
		o.Set(false)
	}
	f.changed()
}

// example is an invented person. Yes lists the IDs of the questions that apply to them.
type example struct {
	label, who                                  string
	receipts, expenses, payments, premiums, sep int64
	yes                                         []string
}

// examples are invented people: the first two are in scope, the others are refused.
var examples = []example{
	{"Web designer, in scope", "A web designer, single, with no other income.", 90_000_00, 10_000_00, 12_000_00, 0, 0, nil},
	{"With health insurance and a SEP", "A photographer who pays for their own health insurance and puts $10,000 into a SEP.", 90_000_00, 10_000_00, 8_000_00, 7_200_00, 10_000_00, nil},
	{"Married", "A translator who is married and files a separate return.", 72_000_00, 6_500_00, 9_000_00, 0, 0, []string{"married", "otherStatus"}},
	{"Solo 401(k)", "A programmer who saves in a solo 401(k) instead of a SEP.", 64_000_00, 14_000_00, 6_000_00, 0, 0, []string{"retirement"}},
	{"High income", "A consultant with a profit of $380,000.", 400_000_00, 20_000_00, 90_000_00, 0, 0, nil},
}

// fill puts an example into the form.
func (f *form) fill(e example) {
	yes := map[string]bool{}
	for _, id := range e.yes {
		yes[id] = true
	}
	f.receipts.set(e.receipts)
	f.expenses.set(e.expenses)
	f.payments.set(e.payments)
	f.premiums.set(e.premiums)
	f.sep.set(e.sep)
	for _, g := range f.groups {
		for i, q := range g.questions {
			g.ticks[i].Set(yes[q.ID])
		}
		g.none.Set(g.ticked() == 0 && g.shown())
		g.inherited = g.shown()
	}
	f.changed()
}

func (f *form) showResult() {
	f.resultRef.Focus()
	f.resultRef.ScrollIntoView(h.ScrollOpts{Block: "start"})
}

// button does nothing before the program runs in the browser.
func (f *form) button(ctx context.Context, label string, variant kit.Variant, click func()) h.Node {
	return kit.Button(ctx, kit.ButtonOpts{Common: kit.Common{Disabled: func(t *rx.Track) bool { return !f.ready.Get(t) }}, Label: kit.Lit(label), Variant: variant, Flat: true, OnClick: click})
}

func (f *form) examples(ctx context.Context) h.Node {
	one := func(e example, v kit.Variant) h.Node {
		return h.Li(stackTight, h.Div(f.button(ctx, e.label, v, func() { f.fill(e); f.showResult() })), h.P(small, h.T(e.who)))
	}
	list := []h.Item{exampleList}
	for i, e := range examples {
		v := kit.Outline
		if i == 0 {
			v = kit.Primary
		}
		list = append(list, one(e, v))
	}
	return h.Section(panel, h.Aria("labelledby", "examples"),
		h.H2(h2Style, h.ID("examples"), h.T("Start with an example")),
		h.P(para, h.T("These people are invented. The first two get a result, the other three are refused. You can change everything afterwards.")),
		h.Ul(list...),
		h.If(func(t *rx.Track) bool { return !f.ready.Get(t) }, func(context.Context) h.Node {
			return h.P(small, h.T("The program is loading. Buttons and fields work in a moment."))
		}))
}

// questions is the case: the amounts and the scope check. Its last part stays at the lower edge of the screen and says where the result stands.
func (f *form) questions(ctx context.Context) h.Node {
	fields := []h.Item{stack, h.Aria("label", "Amounts"), h.Submit(func() {
		for _, a := range f.amounts() {
			f.typed(a)
		}
		f.changed()
	})}
	for _, a := range f.amounts() {
		fields = append(fields, kit.TextField(ctx, kit.TextFieldOpts{Label: kit.Lit(a.label), Prefix: kit.Lit("$"), Value: a.text, InputMode: "decimal", Autocomplete: "off", NoSpellcheck: true,
			Common:  kit.Common{Description: kit.Lit(a.help), Attrs: []h.Item{h.Ref(a.ref)}},
			Invalid: func(t *rx.Track) bool { return a.problem.Get(t) != "" }, Error: kit.Fn(a.problem.Get),
			OnChange: func(string) { f.typed(a); f.changed() }}))
	}
	scope := []h.Item{stackWide}
	for i, g := range f.groups {
		scope = append(scope, f.group(g, i))
	}
	return h.Section(stackWide, h.Aria("label", "Your case"),
		h.Fieldset(bare, h.BindBoolAttr("disabled", func(t *rx.Track) bool { return !f.ready.Get(t) }),
			h.Div(stackWide,
				h.Div(stack, h.H2(h2Style, h.T("1. The amounts")), h.P(small, h.T("Totals for the calendar year 2026, for one business.")), h.Form(fields...)),
				h.Div(stack, h.H2(h2Style, h.T("2. Does any of this apply to you?")),
					h.P(para, h.T("Tick every question that you answer with yes. If nothing in a group applies, say so at its end. Nothing is assumed: without an answer to every group there is no result.")),
					h.Div(scope...)),
				h.Div(f.button(ctx, "Clear everything", kit.Outline, f.clear)))),
		h.Div(standing,
			h.P(standingText, h.Role("status"), h.Text(func(t *rx.Track) string { f.version.Get(t); return f.now.summary() })),
			f.button(ctx, "Go to the result", kit.Primary, f.showResult)))
}

func (f *form) group(g *group, n int) h.Node {
	hint := fmt.Sprintf("g%d-hint", n)
	state := h.P(groupState, h.ID(hint), h.BindAttr("data-state", func(t *rx.Track) string { f.version.Get(t); state, _ := g.state(); return state }),
		h.Text(func(t *rx.Track) string { f.version.Get(t); _, text := g.state(); return text }))
	return h.Fieldset(groupBox, h.Ref(g.ref), h.TabIndex(-1), h.Aria("describedby", hint), h.Legend(legend, h.T(g.name)), state,
		h.If(func(t *rx.Track) bool { f.version.Get(t); return g.shown() }, func(context.Context) h.Node { return f.checks(g) }))
}

// checks is the list of questions of a group.
func (f *form) checks(g *group) h.Node {
	rows := []h.Item{plainList}
	for i, q := range g.questions {
		rows = append(rows, h.Li(h.Label(checkRow, h.Input(checkBox, h.Type("checkbox"), h.Data("question", q.ID), h.BindCheckedFn(g.ticks[i].Get, func(yes bool) { f.tick(g, i, yes) })), h.Span(h.T(q.Question)))))
	}
	rows = append(rows, h.Li(h.Label(checkRow, noneRow, h.Input(checkBox, h.Type("checkbox"), h.Data("none", g.name), h.BindCheckedFn(g.none.Get, func(yes bool) { f.confirm(g, yes) })),
		h.Span(h.T("None of these apply to me"), h.Span(srOnly, h.T(" ("+g.name+")"))))))
	return h.Ul(rows...)
}

// state says in words whether the group is answered.
func (g *group) state() (mark, text string) {
	switch n := g.ticked(); {
	case !g.shown() && g.about.known:
		return "none", "Not asked, because you typed 0 under “" + g.about.label + "”. If you change that amount, the questions appear here."
	case !g.shown():
		return "open", "These questions are about the amount under “" + g.about.label + "”. They appear here if you type more than 0."
	case g.inherited && n > 0:
		return "yes", fmt.Sprintf("Answered by the example, not by you: %d of %d apply. Check this for your own case.", n, len(g.questions))
	case g.inherited:
		return "example", "Answered by the example, not by you: none of these apply. Check this for your own case."
	case g.none.Peek():
		return "none", "Answered: none of these apply."
	case n > 0:
		return "yes", fmt.Sprintf("Answered: %d of %d apply. The others count as no.", n, len(g.questions))
	}
	return "open", "Not answered yet."
}

// outcome is where the case stands: what is missing, and the request and the response if all amounts are there.
type outcome struct {
	amounts []*amount
	groups  []*group
	asked   bool
	request freelancer.Request
	answer  freelancer.Response
	// reasons are the refusals that say more than that an answer is missing.
	reasons []freelancer.Refusal
}

// work calls the engine as soon as all five amounts can be read. A group without an answer is left out of the request.
func (f *form) work() outcome {
	var o outcome
	for _, a := range f.amounts() {
		if !a.known {
			o.amounts = append(o.amounts, a)
		}
	}
	answers := map[string]bool{}
	for _, g := range f.groups {
		if !g.answered() {
			o.groups = append(o.groups, g)
			continue
		}
		for i, q := range g.questions {
			answers[q.ID] = g.shown() && g.ticks[i].Peek()
		}
	}
	if len(o.amounts) > 0 {
		return o
	}
	o.asked = true
	o.request = freelancer.Request{Version: freelancer.Version, TaxYear: freelancer.TaxYear, GrossReceipts: f.receipts.value, Expenses: f.expenses.value, EstimatedPayments: f.payments.value,
		HealthPremiums: f.premiums.value, SepContribution: f.sep.value, Answers: answers}
	o.answer = freelancer.Run(o.request)
	for _, r := range o.answer.Refusals {
		if r.Code != "not_answered" {
			o.reasons = append(o.reasons, r)
		}
	}
	return o
}

func (o outcome) calculated() bool { return o.asked && o.answer.Status == freelancer.Calculated }
func (o outcome) refused() bool    { return o.asked && !o.calculated() && len(o.reasons) > 0 }

// missing names what has to be answered before there can be a result.
func (o outcome) missing() []string {
	var names []string
	for _, a := range o.amounts {
		names = append(names, a.label)
	}
	for _, g := range o.groups {
		names = append(names, g.name)
	}
	return names
}

// summary is the result in one sentence. Screen readers read it out after every change.
func (o outcome) summary() string {
	switch {
	case o.calculated():
		return "Demo only, not for filing. Total tax " + dollars(o.answer.Result.TotalTax) + ". " + balance(*o.answer.Result) + "."
	case o.refused():
		if len(o.reasons) == 1 {
			return "Refused, for one reason."
		}
		return fmt.Sprintf("Refused, for %d reasons.", len(o.reasons))
	}
	names := o.missing()
	if len(names) > 2 {
		return fmt.Sprintf("No result yet. %d parts are not answered.", len(names))
	}
	return "No result yet. Not answered: " + strings.Join(names, " and ") + "."
}

func balance(r freelancer.Result) string {
	switch {
	case r.BalanceDue > 0:
		return "Balance due " + dollars(r.BalanceDue)
	case r.Overpaid > 0:
		return "Overpaid " + dollars(r.Overpaid)
	}
	return "Nothing is due and nothing is overpaid"
}
