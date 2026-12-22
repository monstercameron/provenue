package ui

import (
	"context"
	"path"
	"slices"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"

	"github.com/monstercameron/provenue/demo/engine"
	"github.com/monstercameron/provenue/demo/reasons"
	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/kernel"
)

// whyPanel is the drawer with the questions, the law and the theorems behind a number or a sentence.
type whyPanel struct {
	open  *rx.Signal[bool]
	about *rx.Signal[engine.Finding]
	shown *rx.Signal[int]
}

func newWhyPanel() *whyPanel {
	return &whyPanel{open: rx.New(false), about: rx.NewEqual(engine.Finding{}, nil), shown: rx.New(0)}
}

// link asks for the reasons behind something. Without questions there is nothing to show, and no link.
func (p *whyPanel) link(label, of string, f engine.Finding) h.Node {
	if len(f.Asks) == 0 {
		return h.Fragment()
	}
	return h.Button(whyLink, h.Type("button"), h.Aria("label", label+" "+of), h.OnClick(func(h.Event) {
		p.about.Set(f)
		p.shown.Set(p.shown.Peek() + 1)
		p.open.Set(true)
	}), h.T(label))
}

func (p *whyPanel) node(ctx context.Context) h.Node {
	return widgets.Drawer(ctx, widgets.DrawerOpts{
		SurfaceOpts: widgets.SurfaceOpts{Open: p.open, Title: kit.Lit("What the software asked"), Width: widgets.WidthLg, Dismissible: true, CloseOnOutside: true,
			Body: func(context.Context) h.Node {
				return h.Div(h.Key(p.shown.Get, func(ctx context.Context, _ int) h.Node { return p.body(ctx) }))
			}},
		NarrowEdge: widgets.EdgeBottom, Height: widgets.SheetHeightTall,
	})
}

func (p *whyPanel) body(ctx context.Context) h.Node {
	f := p.about.Peek()
	items := []h.Item{stackWide, h.P(para, h.T(f.Text))}
	var rules []string
	for _, a := range f.Asks {
		if !slices.Contains(rules, a.Rule) {
			rules = append(rules, a.Rule)
		}
	}
	for _, name := range rules {
		items = append(items, ruleNode(ctx, name, slices.DeleteFunc(slices.Clone(f.Asks), func(a engine.Ask) bool { return a.Rule != name })))
	}
	return h.Div(append(items, section("What the proofs do not cover",
		h.Ul(bullets,
			h.Li(h.T("Whether the software asked the right rule with the right numbers. That part is tested, not proved.")),
			h.Li(h.T("Whether a court or a tax office reads the law the same way. People translated the law into the rule.")))))...)
}

// ruleNode shows the questions put to one rule, the theorem the engine relies on, and the words of the law.
func ruleNode(ctx context.Context, name string, asks []engine.Ask) h.Node {
	r, _ := kernel.Lookup(name)
	known, _ := reasons.For(name)
	answers, exact := []h.Item{ledger}, []h.Item{stack}
	for _, a := range asks {
		answers = append(answers, h.Div(ledgerRow, h.Dt(term, h.T(a.About)), h.Dd(figure, h.T(value(r.Unit, a.Value)))))
		args := []h.Item{ledger}
		for i, in := range r.Inputs {
			if i < len(a.Args) {
				look := figure
				if strings.HasPrefix(in.Unit, "choice:") {
					look = words
				}
				args = append(args, h.Div(ledgerRow, h.Dt(term, h.T(inputLabel(in))), h.Dd(look, h.T(value(in.Unit, a.Args[i])))))
			}
		}
		args = append(args, h.Div(ledgerRow, h.Data("total", "true"), h.Dt(term, h.T("Answer")), h.Dd(figure, h.T(value(r.Unit, a.Value)))))
		exact = append(exact, h.Div(stackTight, h.P(small, h.T(a.About)), h.Dl(args...)))
	}
	named, others := []h.Item{plainList}, []h.Item{plainList}
	for _, t := range known.Theorems {
		if slices.ContainsFunc(asks, func(a engine.Ask) bool { return a.Theorem == t.Name }) {
			named = append(named, theoremNode(t))
		} else {
			others = append(others, theoremNode(t))
		}
	}
	items := []h.Item{stack, h.H3(h3Style, h.T(r.Title)), h.Dl(answers...),
		kit.Disclosure(ctx, kit.DisclosureOpts{Summary: kit.Lit("The exact questions"), Quiet: true, Mount: kit.DisclosureLazyOnce, Body: func(context.Context) h.Node { return h.Div(exact...) }})}
	if len(named) > 1 {
		items = append(items, h.H4(h3Style, h.T("Proved for every input")), h.Ul(named...))
	}
	if len(others) > 1 {
		items = append(items, kit.Disclosure(ctx, kit.DisclosureOpts{Summary: kit.Lit("Other theorems about this rule"), Quiet: true, Mount: kit.DisclosureLazyOnce,
			Body: func(context.Context) h.Node { return h.Ul(others...) }}))
	}
	items = append(items, h.H4(h3Style, h.T("The law")), h.P(cite, h.T(sentence(r.Law))))
	qs := quotations(known.Constants)
	if len(qs) > 0 {
		items = append(items, widgets.ShowMore(ctx, widgets.ShowMoreOpts[quotation]{Items: func(*rx.Track) []quotation { return qs }, Key: func(q quotation) string { return q.key },
			Limit: 2, Render: quoteNode}))
	}
	return h.Section(items...)
}

func theoremNode(t explain.Theorem) h.Node {
	items := []h.Item{quoteItem, h.P(term, h.Strong(h.T(t.Title))), h.P(para, h.T(capital(sentence(t.Says))))}
	if t.Limits != "" {
		items = append(items, h.P(para, h.Strong(h.T("Not covered: ")), h.T(sentence(t.Limits))))
	}
	return h.Li(append(items, h.P(cite, h.T("Theorem "), h.A(textLink, h.Href(blob+t.File), h.Code(code, h.T(t.Name)))))...)
}

// quotation is a passage of the law with the numbers that were taken from it.
type quotation struct{ key, numbers, quote, cite, source, url string }

// quotations puts numbers from the same words together, in the order of their first number.
func quotations(cs []reasons.Constant) []quotation {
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
		out = append(out, quotation{key: key, numbers: c.Shown, quote: c.Quote, cite: c.Cite, source: c.Source, url: c.URL})
	}
	return out
}

func quoteNode(_ context.Context, q quotation) h.Node {
	source := h.Node(h.T("Archived copy: " + path.Base(q.source)))
	if q.url != "" {
		source = h.A(textLink, h.Href(q.url), h.T("Read the source"))
	}
	return h.Div(quoteItem, h.P(term, h.Strong(h.T(q.numbers))), h.Blockquote(quote, h.T("“"+q.quote+"”")), h.P(cite, h.T(sentence(q.cite)+" "), source))
}

func section(title string, body ...h.Item) h.Node {
	return h.Section(append([]h.Item{stack, h.H3(h3Style, h.T(title))}, body...)...)
}
