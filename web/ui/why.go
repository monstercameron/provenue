package ui

import (
	"context"
	"path"
	"slices"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/app"
	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/tax"
)

// whyKey finds the panel that explains a tax line. There is one for the whole portal.
var whyKey = rx.NewKey[*whyPanel]()

// whyPanel is the drawer behind every "Why this number?".
type whyPanel struct {
	ctx   context.Context
	open  *rx.Signal[bool]
	line  *rx.Signal[tax.Line]
	state *rx.Signal[whyState]
	asked int
}

// whyState is what the panel knows so far about the line it shows.
type whyState struct {
	seq     int
	loading bool
	problem *problem
	why     api.ExplainResponse
	// again is the result of asking the kernel once more with the arguments of the line; repeated is false when the line has none.
	again    api.EvalResponse
	repeated bool
}

func newWhyPanel(ctx context.Context) *whyPanel {
	return &whyPanel{ctx: ctx, open: rx.New(false), line: rx.NewEqual(tax.Line{}, nil), state: rx.NewEqual(whyState{}, nil)}
}

// show opens the panel for a line and fetches its proof and its law.
func (p *whyPanel) show(l tax.Line) {
	p.asked++
	seq := p.asked
	p.line.Set(l)
	p.state.Set(whyState{seq: seq, loading: true})
	p.open.Set(true)
	app.Go(p.ctx, func(ctx context.Context) {
		s := whyState{seq: seq}
		var err error
		if s.why, err = api.ExplainRule.Call(ctx, api.ExplainRequest{Rule: l.Rule}); err == nil && len(l.Args) > 0 {
			s.repeated = true
			req := api.Eval(s.why.Rule, l.Args)
			req.FormulaOnly = true
			s.again, err = api.EvalRule.Call(ctx, req)
		}
		if err != nil {
			s.problem = explainProblem(ctx, err)
		}
		if seq == p.asked {
			p.state.Set(s)
		}
	})
}

// link asks "Why this number?" about a line. It is a real link to the page of the rule, so it also works before the program has started; after that it
// opens the panel in place.
func (p *whyPanel) link(l tax.Line) h.Node {
	return h.A(whyLink, h.Href(rulePath(l.Rule)), h.Aria("label", "Why this number? "+l.Name+", "+l.Amount.String()),
		h.OnClick(func(e h.Event) {
			if e.CtrlKey() || e.MetaKey() || e.ShiftKey() || e.AltKey() || e.Button() != 0 {
				return
			}
			e.PreventDefault()
			p.show(l)
		}), h.T("Why this number?"))
}

func rulePath(name string) string { return "/rules/" + name }

func (p *whyPanel) node(ctx context.Context) h.Node {
	return widgets.Drawer(ctx, widgets.DrawerOpts{
		SurfaceOpts: widgets.SurfaceOpts{
			Open: p.open, Title: kit.Lit("Why this number?"), Width: widgets.WidthLg, Dismissible: true, CloseOnOutside: true,
			Body: func(context.Context) h.Node {
				return h.Div(h.Key(func(t *rx.Track) int {
					s := p.state.Get(t)
					if s.loading {
						return -s.seq
					}
					return s.seq
				}, func(ctx context.Context, _ int) h.Node { return p.body(ctx) }))
			},
		},
		NarrowEdge: widgets.EdgeBottom, Height: widgets.SheetHeightTall,
	})
}

func (p *whyPanel) body(ctx context.Context) h.Node {
	l, s := p.line.Peek(), p.state.Peek()
	top := h.Div(stackTight, h.P(term, h.T(l.Name)), h.P(bigFigure, h.T(l.Amount.String())), h.P(small, h.T(govTitle(string(l.Government))+". "+paidBy(l.PaidBy)+".")))
	switch {
	case s.loading:
		return h.Div(stackWide, widgets.Spinner(ctx, widgets.SpinnerOpts{Label: kit.Lit("Fetching the proof and the law…"), ShowLabel: true}))
	case s.problem != nil:
		return h.Div(stackWide, problemNode(ctx, s.problem))
	}
	var open []api.Condition
	for _, c := range s.why.Rule.Conditions {
		if s.why.Rule.Applies(c, l.Args) {
			open = append(open, c)
		}
	}
	facts := h.Node(h.Fragment())
	if len(open) > 0 {
		facts = section("This rule applies only if", conditionsNode(ctx, open))
	}
	return h.Div(stackWide, top, facts,
		section("How it was computed", howComputed(l, s)),
		reasons(ctx, s.why),
		h.P(term, kit.Link(ctx, kit.LinkOpts{Label: kit.Lit("Open this rule and try other numbers"), Href: rulePath(l.Rule), Standalone: true,
			OnClick: func() { p.open.Set(false) }})))
}

// howComputed lists the arguments of the kernel call and its result.
func howComputed(l tax.Line, s whyState) h.Node {
	r := s.why.Rule
	items := []h.Item{stack, h.P(para, h.T("The rule “"+r.Title+"” computes "+ruleDoc(r)))}
	if len(l.Args) == 0 {
		items = append(items, h.P(para, h.T("This line adds up all employees. The rule gives the amount for one employee and one year; the result was multiplied by the number of people in each group, and the groups were added.")),
			h.Dl(ledger, ledgerItem("Yearly amount it was computed on", tax.Money(l.Base).String(), false), ledgerItem("Sum of the results", l.Amount.String(), true)))
	} else {
		items = append(items, argsNode(r, l.Args, s.again))
		if s.repeated && s.again.Value != int64(l.Amount) {
			items = append(items, h.P(para, h.T("The line shows "+l.Amount.String()+", because it adds up several uses of this rule.")))
		}
	}
	if l.Note != "" {
		items = append(items, h.P(para, h.T(l.Note)))
	}
	return h.Div(items...)
}

// argsNode shows what went into a rule and what came out.
func argsNode(r api.Rule, args []int64, out api.EvalResponse) h.Node {
	items := []h.Item{ledger}
	for i, in := range r.Inputs {
		if i < len(args) {
			items = append(items, ledgerItem(inputLabel(in), formatInput(in, args[i]), false))
		}
	}
	label := "Result"
	if out.FormulaOnly {
		label = out.Notice
	}
	return h.Dl(append(items, ledgerItem(label, formatResult(out.Unit, out.Value), true))...)
}

// unitChoices splits "choice:a,b" into its name and labels.
func unitChoices(u string) (string, []string) {
	if labels, ok := strings.CutPrefix(u, "choice:"); ok {
		return "choice", strings.Split(labels, ",")
	}
	return u, nil
}

func capital(s string) string {
	if s == "" {
		return s
	}
	return strings.ToUpper(s[:1]) + s[1:]
}

// sentence ends a text with a full stop.
func sentence(s string) string {
	if s == "" || strings.HasSuffix(s, ".") {
		return s
	}
	return s + "."
}

// reasons is the part of an explanation that belongs to the rule and not to one number: what is proved, what is not, and the words of the law.
func reasons(ctx context.Context, e api.ExplainResponse) h.Node {
	items := []h.Item{stackWide}
	return h.Div(append(items,
		section("What the law says", lawNode(ctx, e.Rule.Law, e.Why.Constants)),
		section("What is proved", theoremsNode(e.Why.Theorems)),
		section("What the proof does not cover", h.Ul(bullets,
			h.Li(h.T("Whether this tax applies to you. The proof program also checked how the portal chooses the rules, but the portal relies on your answers. If you open a rule yourself, the choice is yours.")),
			h.Li(h.T("Whether a court or a tax office reads the law the same way. The proof shows that the program does what the written rule says. People translated the law into that rule.")),
			h.Li(h.T("The tools that must be trusted: the Lean proof checker, the program that prints Go code from the proved rule, the Go compiler, and the web pages around the kernel.")))))...)
}

func theoremsNode(ts []explain.Theorem) h.Node {
	if len(ts) == 0 {
		return h.P(para, h.T("No theorem is recorded for this rule beyond the general one: the Go code computes the same whole number as the rule written in Lean, for every input in its range."))
	}
	items := []h.Item{plainList}
	for _, t := range ts {
		li := []h.Item{quoteItem, h.H4(h3Style, h.T(t.Title)), h.P(para, h.T(capital(sentence(t.Says))))}
		if t.Why != "" {
			li = append(li, h.P(para, h.Strong(h.T("Why this was proved: ")), h.T(sentence(t.Why))))
		}
		if t.Limits != "" {
			li = append(li, h.P(para, h.Strong(h.T("Not covered: ")), h.T(sentence(t.Limits))))
		}
		items = append(items, h.Li(append(li, h.P(cite, h.T("Theorem "), h.Code(code, h.T(t.Name)), h.T(" in "), h.Code(code, h.T(t.File))))...))
	}
	return h.Div(stackTight, h.P(small, h.T("Each statement below was checked by the Lean proof checker for every allowed input, not only for examples.")), h.Ul(items...))
}

// quotesShown is how many quotations a reader sees before asking for the rest.
const quotesShown = 4

func lawNode(ctx context.Context, law string, cs []explain.Constant) h.Node {
	items := []h.Item{stackTight, h.P(para, h.T("Legal basis: "+sentence(law)))}
	switch {
	case len(cs) == 0:
		items = append(items, h.P(para, h.T("This rule takes no number of its own from the law.")))
	default:
		qs := quotations(cs)
		if len(qs) > quotesShown {
			items = append(items, widgets.ShowMore(ctx, widgets.ShowMoreOpts[quotation]{Items: func(*rx.Track) []quotation { return qs },
				Key: func(q quotation) string { return q.key }, Limit: quotesShown, Render: quoteNode}))
			break
		}
		for _, q := range qs {
			items = append(items, quoteNode(ctx, q))
		}
	}
	return h.Div(items...)
}

// quotation is a passage of the law with the numbers that were taken from it.
type quotation struct {
	key, numbers, quote, cite, source string
}

// quotations puts numbers from the same words together, in the order of their first number. A row of a tax table holds several.
func quotations(cs []explain.Constant) []quotation {
	var out []quotation
	at := map[string]int{}
	for _, c := range cs {
		key := c.Source + "|" + c.Cite + "|" + c.Quote
		if i, ok := at[key]; ok {
			if !slices.Contains(strings.Split(out[i].numbers, "; "), c.Shown) {
				out[i].numbers += "; " + c.Shown
			}
			continue
		}
		at[key] = len(out)
		out = append(out, quotation{key: key, numbers: c.Shown, quote: c.Quote, cite: c.Cite, source: c.Source})
	}
	return out
}

// quoteNode shows numbers from the law with the words they were taken from.
func quoteNode(ctx context.Context, q quotation) h.Node {
	source := h.Node(h.T("Archived copy: " + path.Base(q.source)))
	if url := sources[q.source]; url != "" {
		source = kit.Link(ctx, kit.LinkOpts{Label: kit.Lit("Read the source"), Href: url, External: true, Inherit: true})
	}
	return h.Div(quoteItem, h.P(term, h.Strong(h.T(q.numbers))), h.Blockquote(quote, h.T("“"+q.quote+"”")),
		h.P(cite, h.T(sentence(q.cite)+" "), source))
}

// section is a heading with its content.
func section(title string, body ...h.Item) h.Node {
	return h.Section(append([]h.Item{stack, h.H3(sectionHead, h.T(title))}, body...)...)
}
