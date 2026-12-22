package ui

import (
	"context"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"

	"github.com/monstercameron/provenue/demo/engine"
)

// The decisions, by the names under which the page remembers which one is open.
const (
	hire     = "hire"
	job      = "job"
	van      = "van"
	property = "property"
	late     = "late"
	payroll  = "payroll"
)

// game is the company on the page and what the page remembers about it.
type game struct {
	company *engine.Company
	// version grows with every change of the company, and everything that shows the company is drawn again.
	version *rx.Signal[int]
	ready   *rx.Signal[bool]
	open    *rx.Signal[string]
	news    *rx.Signal[string]
	newsRef *h.ElRef
	// wanted is the text of the price question, and offer the amount last read from it.
	wanted, wrong *rx.Signal[string]
	offer         *rx.Signal[int64]
	months        *rx.Signal[string]
	why           *whyPanel
}

func newGame(ctx context.Context) *game {
	g := &game{version: rx.New(0), ready: rx.New(false), open: rx.New(""), news: rx.New(""), newsRef: &h.ElRef{},
		wanted: rx.New(""), wrong: rx.New(""), offer: rx.New(int64(0)), months: rx.New("6"), why: newWhyPanel()}
	g.begin()
	return g
}

// begin starts with a new company. The example is fixed, so an error here is a fault in the program and not something a visitor can cause.
func (g *game) begin() {
	c, err := engine.New(engine.Example())
	if err != nil {
		panic(err)
	}
	g.company = c
	g.newMonth()
	g.news.Set("It is October 1. The customers have paid their September invoices, and " + c.Aside().String() + " of the money in the bank already belongs to governments.")
}

// newMonth opens the decision that matters most this month.
func (g *game) newMonth() {
	c := g.company
	if c.Month < engine.Settled {
		wanted := c.Facts.Jobs[c.Month].Wanted
		g.wanted.Set(plainMoney(wanted))
		g.offer.Set(int64(wanted))
		g.wrong.Set("")
	}
	g.open.Set([]string{hire, property, late, ""}[c.Month])
}

// act carries out a decision and then says what happened. A refusal is said in the same place.
func (g *game) act(do func(*engine.Company) error, done func(before, after *engine.Company) string) {
	before := g.company.Clone()
	next := g.company.Clone()
	if err := do(next); err != nil {
		g.news.Set("The software refused. " + strings.TrimPrefix(err.Error(), "engine: "))
	} else {
		g.company = next
		if next.Month != before.Month {
			g.newMonth()
		}
		g.news.Set(done(before, next))
		g.version.Set(g.version.Peek() + 1)
	}
	g.newsRef.Focus()
	g.newsRef.ScrollIntoView(h.ScrollOpts{Block: "center"})
}

// live draws a part of the page again whenever the company changes.
func (g *game) live(draw func(ctx context.Context) h.Node) h.Node {
	return h.Key(g.version.Get, func(ctx context.Context, _ int) h.Node { return draw(ctx) })
}

// button is a decision. It does nothing before the program runs in the browser.
func (g *game) button(ctx context.Context, label string, variant kit.Variant, blocked bool, click func()) h.Node {
	return kit.Button(ctx, kit.ButtonOpts{Common: kit.Common{Disabled: func(t *rx.Track) bool { return blocked || !g.ready.Get(t) }},
		Label: kit.Lit(label), Variant: variant, Flat: true, OnClick: click})
}
