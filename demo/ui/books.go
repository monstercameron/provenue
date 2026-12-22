package ui

import (
	"context"
	"fmt"
	"slices"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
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
		}),
		g.live(g.controls))
}

// controls undoes the last decision or starts over. Starting over is asked again in the page, because it cannot be undone.
func (g *game) controls(ctx context.Context) h.Node {
	last, ok := g.play.Last()
	kept := h.P(small, h.Text(func(t *rx.Track) string {
		if g.ready.Get(t) && g.stored.Err(t) != nil {
			return "This browser does not let the page save anything. The game works, but it is lost when you leave or reload the page."
		}
		return "Your decisions are saved in this browser only, so you can leave and come back. They are not sent anywhere, and another browser or device does not have them."
	}))
	if !ok {
		return kept
	}
	name := moveName(last, g.company)
	return h.Div(stackTight,
		h.If(func(t *rx.Track) bool { return !g.asking.Get(t) }, func(ctx context.Context) h.Node {
			return h.Div(row, g.button(ctx, "Undo "+name, kit.Outline, false, g.undo),
				g.button(ctx, "Start over", kit.Ghost, false, func() { g.asking.Set(true) }))
		}),
		h.If(g.asking.Get, func(ctx context.Context) h.Node {
			return h.Div(finding, h.Role("group"), h.Aria("label", "Start over?"),
				h.P(para, h.ID("start-over"), h.TabIndex(-1), h.OnMount(func(_ context.Context, el *h.ElRef) { g.look(el) }), h.T(fmt.Sprintf("Start over in October? This deletes the saved game with your decisions so far (%d). It cannot be undone.", g.play.Moves()))),
				h.Div(row, g.button(ctx, "Keep this game", kit.Primary, false, func() {
					g.asking.Set(false)
					g.look(g.newsRef)
				}), g.button(ctx, "Delete it and start over", kit.Outline, false, g.startOver)))
		}),
		kept)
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
		h.P(small, h.T(fmt.Sprintf("%d employees. %s of profit this year before income taxes.", c.People(), c.Profit()))),
		notYet(c))
}

// notYet explains the low profit between the payroll and the end of the month.
func notYet(c *engine.Company) h.Node {
	if !c.PayrollDone || c.Month >= engine.Settled {
		return h.Fragment()
	}
	orders, costs := c.ToCome()
	month := monthOnly(c.Month)
	return h.P(para, h.T(fmt.Sprintf("The profit looks low because the wages of %s are booked and its orders are not. When you finish %s, orders of %s are invoiced, and %s for materials, rent, power and insurance is taken off.", month, month, orders, costs)))
}

// side lists the bills to come and the ledger.
func (g *game) side(context.Context) h.Node {
	return h.Aside(stackWide, h.Aria("label", "Bills and ledger"), g.live(g.bills), g.live(g.entries))
}

func (g *game) bills(context.Context) h.Node {
	c := g.company
	items := []h.Item{plainList}
	for _, d := range c.Dues {
		about := govTitle(d.Gov) + " · by " + day(d.Date)
		if d.ID == "property" && c.Month == 0 {
			about += " · an estimate from the bill of 2025, because the bill for 2026 comes in November"
		}
		items = append(items, h.Li(billRow, h.Span(term, h.T(d.Name)), h.Span(figure, h.T(d.Amount.String())),
			h.P(billGov, h.T(about)),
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
