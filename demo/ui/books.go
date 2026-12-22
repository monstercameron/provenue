package ui

import (
	"context"
	"fmt"
	"slices"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"

	"github.com/monstercameron/provenue/demo/engine"
)

// books shows whose money lies in the bank, and the news of the last decision.
func (g *game) books(context.Context) h.Node {
	return h.Section(booksPanel, h.Aria("label", "The company now"),
		g.live(g.balance),
		h.P(newsBox, h.Ref(g.newsRef), h.TabIndex(-1), h.Role("status"), h.Text(g.news.Get)),
		h.If(func(t *rx.Track) bool { return !g.ready.Get(t) }, func(context.Context) h.Node {
			return h.P(small, h.T("The program is loading. The buttons work in a moment."))
		}))
}

func (g *game) balance(context.Context) h.Node {
	c := g.company
	months := []h.Item{monthList, h.Aria("label", "Months")}
	for i := range engine.Settled + 1 {
		label := engine.MonthName(i)
		if i == engine.Settled {
			label = "Closed"
		}
		var now h.Item
		if i == c.Month {
			now = h.Aria("current", "step")
		}
		months = append(months, h.Li(monthOne, now, h.T(label)))
	}
	one := func(label string, m engine.Money) h.Node {
		return h.Div(figureOne, h.Dt(small, h.T(label)), h.Dd(bigFigure, h.T(m.String())))
	}
	parts := []h.Item{bar, h.Aria("hidden", "true")}
	keys := []h.Item{keyList}
	add := func(of, label string, m engine.Money) {
		if m <= 0 {
			return
		}
		parts = append(parts, h.Div(barPart, h.Data("of", of), share(int64(m), int64(c.InBank()))))
		keys = append(keys, h.Li(keyOne, h.Span(barPart, keyDot, h.Data("of", of), h.Aria("hidden", "true")), h.T(label+" "+m.String())))
	}
	add("free", "The company", c.Free())
	for _, gov := range engine.Governments {
		var sum engine.Money
		for _, d := range c.Dues {
			if d.Gov == gov {
				sum += d.Amount
			}
		}
		add(string(gov), govTitle(gov), sum)
	}
	return h.Div(stack,
		h.Div(booksHead, h.H2(h2Style, h.T("Whose money is in the bank?")), h.Ol(months...)),
		h.Dl(figures, one("In the bank", c.InBank()), one("Put aside for taxes", c.Aside()), one("Free to spend", c.Free())),
		h.Div(parts...), h.Ul(keys...),
		h.P(small, h.T(fmt.Sprintf("%d employees. %s of profit this year before income taxes.", c.People(), c.Profit()))))
}

// side lists the bills to come and the ledger.
func (g *game) side(context.Context) h.Node {
	return h.Aside(stackWide, h.Aria("label", "Bills and ledger"), g.live(g.bills), g.live(g.entries))
}

func (g *game) bills(context.Context) h.Node {
	c := g.company
	items := []h.Item{plainList}
	for _, d := range c.Dues {
		items = append(items, h.Li(billRow, h.Span(term, h.T(d.Name)), h.Span(figure, h.T(d.Amount.String())),
			h.P(billGov, h.T(govTitle(d.Gov)+" · by "+day(d.Date))),
			h.Span(style("grid-column: 1"), g.why.link("Why this number?", d.Name+", "+d.Amount.String(), engine.Finding{Text: d.Name + ": " + d.Amount.String() + " put aside.", Asks: d.Why}))))
	}
	if len(c.Dues) == 0 {
		return h.Section(stackTight, h.H2(h2Style, h.T("Bills to come")), h.P(para, h.T("None. Every tax of these months is paid.")))
	}
	return h.Section(stackTight, h.H2(h2Style, h.T("Bills to come")),
		h.P(small, h.T("The money for each of them is already put aside.")), h.Ul(items...),
		h.Dl(ledger, ledgerItem("Put aside", c.Aside().String(), true)))
}

func (g *game) entries(ctx context.Context) h.Node {
	all := slices.Clone(g.company.Ledger.Entries)
	slices.Reverse(all)
	type numbered struct {
		n int
		engine.Entry
	}
	rows := make([]numbered, len(all))
	for i, e := range all {
		rows[i] = numbered{len(all) - i, e}
	}
	return h.Section(stackTight, h.H2(h2Style, h.T("Ledger")),
		h.P(small, h.T(fmt.Sprintf("%d entries, the newest first. Each adds up to zero.", len(all)))),
		widgets.ShowMore(ctx, widgets.ShowMoreOpts[numbered]{Items: func(*rx.Track) []numbered { return rows }, Key: func(e numbered) string { return fmt.Sprint(e.n) }, Limit: 5,
			Render: func(_ context.Context, e numbered) h.Node {
				items := []h.Item{entryRow, h.P(term, h.Strong(h.T(e.Text)))}
				for _, p := range e.Postings {
					side, amount := "debit", p.Amount
					if amount < 0 {
						side = "credit"
					}
					items = append(items, h.Div(posting, h.Data("side", side), h.Span(h.T(string(p.Account))), h.Span(figure, h.T(signed(amount)))))
				}
				return h.Div(items...)
			}}))
}

// ledgerItem is a label with a figure at the end of the row. A total has the bookkeeper's rules above and below.
func ledgerItem(label, amount string, total bool) h.Node {
	var mark h.Item
	if total {
		mark = h.Data("total", "true")
	}
	return h.Div(ledgerRow, mark, h.Dt(term, h.T(label)), h.Dd(figure, h.T(amount)))
}
