package ui

import (
	"context"
	"fmt"
	"path"
	"slices"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"

	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/freelancer/reasons"
	"github.com/monstercameron/provenue/kernel"
	"github.com/monstercameron/provenue/tax/freelancer"
)

// result shows where the case stands. Its heading is outside the part that is drawn again, so that the page can move the reader to it.
func (f *form) result(context.Context) h.Node {
	return h.Section(stack, h.Aria("labelledby", "result"), h.Data("part", "result"),
		h.H2(h2Style, resultHeading, h.ID("result"), h.Ref(f.resultRef), h.TabIndex(-1), h.T("3. The result")),
		h.Key(f.version.Get, func(ctx context.Context, _ int) h.Node {
			switch o := f.now; {
			case o.calculated():
				return f.calculated(ctx, o.answer)
			case o.refused():
				return f.refused(o)
			default:
				return f.unanswered(o)
			}
		}))
}

// unanswered lists what is missing, each with a link to its place.
func (f *form) unanswered(o outcome) h.Node {
	return h.Div(panel, h.P(verdict, h.T("No result yet")),
		h.P(para, h.T("The engine does not guess. It still needs an answer to these:")), f.missing(o))
}

func (f *form) missing(o outcome) h.Node {
	items := []h.Item{bullets}
	jump := func(to *h.ElRef, block string) h.Item {
		return h.OnClick(func(h.Event) { to.Focus(); to.ScrollIntoView(h.ScrollOpts{Block: block}) })
	}
	for _, a := range o.amounts {
		text := a.label
		if a.problem.Peek() != "" {
			text += " (cannot be read)"
		}
		items = append(items, h.Li(h.Button(linkButton, h.Type("button"), jump(a.ref, "center"), h.T(text))))
	}
	for _, g := range o.groups {
		items = append(items, h.Li(h.Button(linkButton, h.Type("button"), jump(g.ref, "start"), h.T("Questions: "+g.name))))
	}
	return h.Ul(items...)
}

// refused shows every reason with its passage. It shows no amount of the return.
func (f *form) refused(o outcome) h.Node {
	asked := map[string]string{}
	for _, q := range freelancer.Questions() {
		asked[q.ID] = q.Question
	}
	list := []h.Item{plainList}
	for _, r := range o.reasons {
		about := "Because of the amounts"
		switch r.Code {
		case "invalid":
			about = "Because of what was entered"
		case "internal":
			about = "Because of a fault in this program"
		}
		if q := asked[r.Question]; q != "" {
			about = "You answered yes to: " + q
		}
		items := []h.Item{quoteItem, h.P(small, h.T(about)), h.P(term, h.Strong(h.T(sentence(r.Reason))))}
		if r.Quote != "" {
			items = append(items, h.Blockquote(quote, h.T("“"+r.Quote+"”")))
		}
		if r.Cite != "" || r.Source != "" {
			items = append(items, h.P(cite, h.T(sentence(r.Cite)+" "), sourceLink(r.Source)))
		}
		list = append(list, h.Li(items...))
	}
	title, why := "Refused: this case is not supported", "This is an answer, not an error. The engine lacks a rule that this case needs, so it gives no amounts instead of amounts that may be wrong."
	if !slices.ContainsFunc(o.reasons, func(r freelancer.Refusal) bool { return r.Code != "invalid" }) {
		title, why = "Refused: the engine does not accept this input", "Change what is named here, and the engine will try again."
	}
	if slices.ContainsFunc(o.reasons, func(r freelancer.Refusal) bool { return r.Code == "internal" }) {
		title, why = "Refused: the program has a fault", "This is not about your case. Please report it with the request below, under “For developers”."
	}
	items := []h.Item{panel, h.Data("result", "refused"), h.P(verdict, h.Data("verdict", "refused"), h.T(title)), h.P(para, h.T(why)),
		h.Ul(list...)}
	if len(o.groups) > 0 {
		items = append(items, h.P(para, h.T("Not answered yet, so there may be more reasons:")), f.missing(o))
	}
	return h.Div(items...)
}

// sourceLink leads to the public page of a passage, or to the archived copy in the repository.
func sourceLink(source string) h.Node {
	if source == "" {
		return h.Fragment()
	}
	note := ""
	if strings.Contains(path.Base(source), "-draft") {
		note = " (a draft of the IRS)"
	}
	if url := reasons.Page(source); url != "" {
		return h.A(textLink, h.Href(url), h.T("Read the source"+note))
	}
	return h.A(textLink, h.Href(blob+"law/"+source), h.T("Read the archived copy"+note))
}

// calculated shows the totals and then every line, in the order in which the engine worked them out.
func (f *form) calculated(ctx context.Context, r freelancer.Response) h.Node {
	last := []h.Item{figureOne, h.Dt(small, h.T("Balance")), h.Dd(bigFigure, h.T("$0"))}
	if r.Result.BalanceDue > 0 {
		last = []h.Item{figureOne, h.Dt(small, h.T("Balance due")), h.Dd(bigFigure, h.T(dollars(r.Result.BalanceDue)))}
	} else if r.Result.Overpaid > 0 {
		last = []h.Item{figureOne, h.Dt(small, h.T("Overpaid")), h.Dd(bigFigure, h.T(dollars(r.Result.Overpaid)))}
	}
	items := []h.Item{stackWide, h.Data("result", "calculated"),
		h.Div(panel, h.Dl(figures, h.Div(figureOne, h.Dt(small, h.T("Total tax")), h.Dd(bigFigure, h.T(dollars(r.Result.TotalTax)))), h.Div(last...)),
			h.P(small, h.T("Demo only. Do not use it for filing. A penalty for paying too little during the year is not included.")))}
	if n := f.inherited(); n > 0 {
		items = append(items, h.P(para, h.Data("inherited", "true"), h.Strong(h.T("These are the answers of the example. ")),
			h.T(fmt.Sprintf("In %d groups of questions the answers still belong to the invented person. If you put in your own amounts, go through the questions again.", n))))
	}
	lines := []h.Item{stackWide, h.P(small, h.T("Open a line to see where its amount comes from. A line uses only lines above it."))}
	byID := map[string]freelancer.Line{}
	for _, l := range r.Lines {
		byID[l.ID] = l
	}
	seen := map[string]bool{}
	for i := 0; i < len(r.Lines); {
		form, _ := place(r.Lines[i].Form)
		title := form
		if seen[form] {
			title += ", continued"
		}
		seen[form] = true
		rows := []h.Item{plainList}
		for ; i < len(r.Lines); i++ {
			if next, _ := place(r.Lines[i].Form); next != form {
				break
			}
			rows = append(rows, f.line(ctx, r.Lines[i], byID))
		}
		lines = append(lines, h.Section(formBox, h.H3(formTitle, h.T(title)), h.Ul(rows...)))
	}
	items = append(items, h.Div(lines...))
	if len(r.Assumptions) > 0 {
		list := []h.Item{bullets}
		for _, a := range r.Assumptions {
			list = append(list, h.Li(h.T(sentence(a))))
		}
		items = append(items, h.Section(stackTight, h.H3(h3Style, h.T("Taken for granted")), h.P(small, h.T("Nobody asked you about these. The amounts are right only if they hold.")), h.Ul(list...)))
	}
	return h.Div(items...)
}

// inherited counts the groups whose answers come from an example.
func (f *form) inherited() int {
	n := 0
	for _, g := range f.groups {
		if g.inherited {
			n++
		}
	}
	return n
}

// place divides "Schedule SE, line 10" into the form and the line.
func place(form string) (name, line string) {
	name, line, _ = strings.Cut(form, ", ")
	return name, line
}

// state returns what the page remembers about a line.
func (f *form) state(id string) (*rx.Signal[bool], *h.ElRef) {
	if f.open[id] == nil {
		f.open[id], f.lines[id] = rx.New(false), &h.ElRef{}
	}
	return f.open[id], f.lines[id]
}

// line is one row of the return, a button that opens the reasons under it.
func (f *form) line(ctx context.Context, l freelancer.Line, byID map[string]freelancer.Line) h.Node {
	open, ref := f.state(l.ID)
	flag := func(t *rx.Track) string {
		if open.Get(t) {
			return "true"
		}
		return "false"
	}
	_, number := place(l.Form)
	return h.Li(lineItem, h.Data("line", l.ID),
		h.Button(opener, h.Type("button"), h.Ref(ref), h.BindAttr("aria-expanded", flag), h.Aria("controls", "why-"+l.ID), h.OnClick(func(h.Event) { open.Set(!open.Peek()) }),
			h.Span(lineNumber, h.T(capital(number))), h.Span(lineLabel, h.T(l.Label)), h.Span(figure, lineAmount, h.T(dollars(l.Amount))), h.Span(openerMark, h.Aria("hidden", "true"), h.BindAttr("data-open", flag))),
		h.Div(h.ID("why-"+l.ID), h.If(open.Get, func(ctx context.Context) h.Node { return f.reason(ctx, l, byID) })))
}

// reason explains one amount: the lines it uses, how it follows from them, the law, and what is proved about the rule.
func (f *form) reason(ctx context.Context, l freelancer.Line, byID map[string]freelancer.Line) h.Node {
	items := []h.Item{reasonBox, h.Section(stackTight, h.H4(h4Style, h.T("How it is worked out")), h.P(para, h.T(sentence(l.How))))}
	if len(l.From) > 0 {
		rows := []h.Item{ledger}
		for _, id := range l.From {
			from, ok := byID[id]
			if !ok {
				continue
			}
			open, ref := f.state(id)
			_, number := place(from.Form)
			rows = append(rows, h.Div(ledgerRow, h.Dt(term, h.Button(linkButton, h.Type("button"), h.Aria("label", "Go to "+from.Label+", "+from.Form), h.OnClick(func(h.Event) {
				open.Set(true)
				ref.Focus()
				ref.ScrollIntoView(h.ScrollOpts{Block: "center"})
			}), h.T(from.Label)), h.Span(small, h.T(" "+number))), h.Dd(figure, h.T(dollars(from.Amount)))))
		}
		rows = append(rows, h.Div(ledgerRow, h.Data("total", "true"), h.Dt(term, h.T(l.Label)), h.Dd(figure, h.T(dollars(l.Amount)))))
		items = append(items, h.Section(stackTight, h.H4(h4Style, h.T("The amounts it uses")), h.Dl(rows...)))
	}
	if l.Rule == "" {
		return h.Div(append(items, h.P(small, h.T("This step only adds, subtracts or compares lines. No tax rule of its own stands behind it.")))...)
	}
	rule, _ := kernel.Lookup(l.Rule)
	known, ok := reasons.For(l.Rule)
	law := []h.Item{stackTight, h.H4(h4Style, h.T("The law")), h.P(cite, h.T(sentence(l.Law)))}
	if qs := quotations(known.Constants); len(qs) > 0 {
		// A passage with the very amount of this line comes first, such as the standard deduction for a single person.
		shown := dollars(l.Amount)
		slices.SortStableFunc(qs, func(a, b quotation) int { return rank(b, shown) - rank(a, shown) })
		law = append(law, widgets.ShowMore(ctx, widgets.ShowMoreOpts[quotation]{Items: func(*rx.Track) []quotation { return qs }, Key: func(q quotation) string { return q.key }, Limit: 2, Render: quoteNode}))
	}
	for _, p := range reasons.Passages(l.Rule) {
		law = append(law, h.Div(quoteItem, h.Blockquote(quote, h.T("“"+p.Quote+"”")), h.P(cite, h.T(sentence(p.Cite)+" "), sourceLink(p.Source))))
	}
	items = append(items, h.Section(law...))
	if !ok {
		return h.Div(append(items, h.P(para, h.T("The explanation of the rule “"+l.Rule+"” is missing from this page.")))...)
	}
	proofs := []h.Item{plainList}
	for _, t := range known.Theorems {
		proofs = append(proofs, theoremNode(t))
	}
	name := rule.Title
	if name == "" {
		name = l.Rule
	}
	return h.Div(append(items, h.Section(stackTight, h.H4(h4Style, h.T("What is proved")), h.P(small, h.T("Theorems in which the rule “"+name+"” occurs.")), h.Ul(proofs...),
		h.P(small, h.T("Proved means: the code does what these sentences say, for every amount it accepts. It does not mean that they read the law correctly. No tax professional has checked that. The proofs are about the part that works out the lines, which was printed from the proved rules. This page, which shows them, was written by hand and tested."))))...)
}

func theoremNode(t explain.Theorem) h.Node {
	items := []h.Item{quoteItem, h.P(term, h.Strong(h.T(sentence(t.Title)))), h.P(para, h.T(capital(sentence(t.Says))))}
	if t.Limits != "" {
		items = append(items, h.P(para, h.Strong(h.T("Not covered: ")), h.T(sentence(t.Limits))))
	}
	return h.Li(append(items, h.P(cite, h.T("Theorem "), h.A(textLink, h.Href(blob+t.File), h.Code(code, h.T(t.Name)))))...)
}

// quotation is a passage of the law with the numbers that were taken from it.
type quotation struct {
	key     string
	numbers []string
	explain.Constant
}

// quotations puts numbers from the same words together, in the order of their first number.
func quotations(cs []explain.Constant) []quotation {
	var out []quotation
	for _, c := range cs {
		key := c.Source + "|" + c.Cite + "|" + c.Quote
		i := slices.IndexFunc(out, func(q quotation) bool { return q.key == key })
		if i < 0 {
			out = append(out, quotation{key: key, numbers: []string{c.Shown}, Constant: c})
		} else if !slices.Contains(out[i].numbers, c.Shown) {
			out[i].numbers = append(out[i].numbers, c.Shown)
		}
	}
	return out
}

func rank(q quotation, amount string) int {
	if slices.Contains(q.numbers, amount) {
		return 1
	}
	return 0
}

func quoteNode(_ context.Context, q quotation) h.Node {
	return h.Div(quoteItem, h.P(term, h.Strong(h.T(strings.Join(q.numbers, "; ")))), h.Blockquote(quote, h.T("“"+q.Quote+"”")), h.P(cite, h.T(sentence(q.Cite)+" "), sourceLink(q.Source)))
}
