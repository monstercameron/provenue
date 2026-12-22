package ui

import (
	"context"
	"strings"
	"time"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWerks/web/storage"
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

// noOffer says that the text in the price question has no price yet, because it is not an amount or has changed since the last one was worked out.
const noOffer = -1

// storageKey is the name under which the browser keeps the game.
const storageKey = "provenue.demo.game"

// pause is how long the page ignores further decisions after one. The page moves under the pointer, so the second click of a double click would otherwise
// land on whatever is there now.
const pause = 400 * time.Millisecond

// game is the company on the page and what the page remembers about it.
type game struct {
	// play holds the moves. company is the state after them.
	play    *engine.Game
	company *engine.Company
	// version grows with every change of the company, and everything that shows the company is drawn again.
	version *rx.Signal[int]
	ready   *rx.Signal[bool]
	open    *rx.Signal[string]
	news    *rx.Signal[string]
	newsRef *h.ElRef
	// wanted is the text of the price question, and offer the amount last read from it, or noOffer.
	wanted, wrong *rx.Signal[string]
	offer         *rx.Signal[int64]
	months        *rx.Signal[string]
	why           *whyPanel
	// stored is the saved game in this browser, as text.
	stored *storage.StoredSignal[string]
	// mine is what this page last read from there or wrote. The browser reports the changes of other tabs, so a difference means that one of them played on.
	mine string
	// asking is true while the page asks whether to give up the present game.
	asking *rx.Signal[bool]
	now    func() time.Time
	acted  time.Time
}

func newGame(ctx context.Context) *game {
	g := &game{version: rx.New(0), ready: rx.New(false), open: rx.New(""), news: rx.New(""), newsRef: &h.ElRef{},
		wanted: rx.New(""), wrong: rx.New(""), offer: rx.New(int64(noOffer)), months: rx.New("6"), why: newWhyPanel(),
		stored: storage.LocalSignal(ctx, storageKey, ""), asking: rx.New(false), now: time.Now}
	g.begin()
	return g
}

// begin starts with a new company. The example is fixed, so an error here is a fault in the program and not something a visitor can cause.
func (g *game) begin() {
	p, err := engine.NewGame()
	if err != nil {
		panic(err)
	}
	g.show(p)
	g.newMonth()
	g.news.Set("It is October 1. The customers have paid their September invoices, and " + g.company.Aside().String() + " of the money in the bank already belongs to governments.")
}

// show puts a game on the page. The caller draws it by raising the version.
func (g *game) show(p *engine.Game) { g.play, g.company = p, p.Company() }

// restore continues the game that this browser kept. It runs once the program is there, because the page was drawn without knowing the reader. The saved
// moves are made again, so every amount comes from the rules and none from the browser's storage.
func (g *game) restore() {
	text := g.stored.Peek()
	g.mine = text
	if text == "" {
		return
	}
	p, err := engine.Load(text)
	if err != nil {
		g.forget()
		g.news.Set("The game saved in this browser does not fit this version of the demo, so a new one has started. " + g.news.Peek())
		return
	}
	if p.Moves() == 0 {
		return
	}
	g.show(p)
	g.newMonth()
	where := "It is " + monthOnly(g.company.Month) + "."
	if g.company.Month == engine.Settled {
		where = "The year is closed."
	}
	last, _ := p.Last()
	g.news.Set("Your saved game is back. " + where + " The last thing you did: " + moveName(last, g.company) + ".")
	g.version.Set(g.version.Peek() + 1)
}

// save keeps the moves in this browser. Where that is not allowed the game goes on without it, and the page says so.
func (g *game) save() {
	text, err := g.play.Save()
	if err != nil {
		return
	}
	g.mine = text
	g.stored.Set(text)
}

// forget deletes the saved game.
func (g *game) forget() {
	g.mine = ""
	g.stored.Remove()
}

// elsewhere takes over the game of another tab if that has changed the saved one since this page last looked. Without it, the next decision here would
// silently replace what was done there.
func (g *game) elsewhere() bool {
	if g.stored.Peek() == g.mine {
		return false
	}
	g.begin()
	g.restore()
	g.asking.Set(false)
	g.version.Set(g.version.Peek() + 1)
	g.news.Set("This game was changed in another tab, and now this page shows it too. What you just pressed was not carried out. " + g.news.Peek())
	g.look(g.newsRef)
	return true
}

// newMonth opens the decision that matters most this month.
func (g *game) newMonth() {
	c := g.company
	if c.Month < engine.Settled {
		g.propose(c.Facts.Jobs[c.Month].Wanted)
	}
	g.open.Set([]string{hire, property, late, ""}[c.Month])
}

// propose writes an amount into the price question.
func (g *game) propose(wanted engine.Money) {
	g.wanted.Set(plainMoney(wanted))
	g.offer.Set(int64(wanted))
	g.wrong.Set("")
}

// typing follows every change of the price question. A price that belongs to another amount disappears at once.
func (g *game) typing(last *int64) {
	m, err := parseMoney(g.wanted.Peek())
	if err == nil {
		g.wrong.Set("")
	}
	if at := g.offer.Peek(); at != noOffer {
		*last = at
	}
	if err == nil && int64(m) == *last {
		g.offer.Set(*last)
	} else {
		g.offer.Set(noOffer)
	}
}

// read takes the amount from the price question when the visitor has finished typing it.
func (g *game) read() {
	m, err := parseMoney(g.wanted.Peek())
	if err == nil {
		_, err = g.company.ConsiderJob(m)
	}
	if err != nil {
		g.offer.Set(noOffer)
		g.wrong.Set(refusal(err))
		return
	}
	g.wrong.Set("")
	g.offer.Set(int64(m))
}

// offered says whether an amount is still the one in the price question.
func (g *game) offered(wanted engine.Money) bool {
	m, err := parseMoney(g.wanted.Peek())
	return err == nil && m == wanted && g.offer.Peek() == int64(wanted) && g.wrong.Peek() == ""
}

// refusal is an error of the engine as a sentence.
func refusal(err error) string { return sentence(capital(strings.TrimPrefix(err.Error(), "engine: "))) }

// act carries out a decision, saves it, and then says what happened. A refusal is said in the same place.
func (g *game) act(m engine.Move, done func(before, after *engine.Company) string) {
	before := g.company
	if err := g.play.Do(m); err != nil {
		g.news.Set("The software refused. " + refusal(err))
	} else {
		g.changed(before.Month)
		g.news.Set(done(before, g.company))
	}
	g.look(g.newsRef)
}

// changed takes over the company after a change, saves the game and draws the page again.
func (g *game) changed(month int) {
	g.company = g.play.Company()
	g.save()
	g.asking.Set(false)
	if g.company.Month != month {
		g.newMonth()
	}
	g.version.Set(g.version.Peek() + 1)
}

// undo takes the last decision back by making all the others again.
func (g *game) undo() {
	before := g.company
	m, err := g.play.Undo()
	if err != nil {
		g.news.Set("Nothing was undone. " + refusal(err))
	} else {
		g.changed(before.Month)
		if m.Kind == engine.MoveJob {
			g.propose(m.Wanted)
		}
		if m.Kind != engine.MoveFinish {
			g.open.Set(string(m.Kind)) // the decisions on the page have the names of the moves
		}
		g.news.Set("Undone: " + moveName(m, before) + ". The company is where it was before that.")
	}
	g.look(g.newsRef)
}

// startOver gives up the present game.
func (g *game) startOver() {
	g.begin()
	g.forget()
	g.asking.Set(false)
	g.version.Set(g.version.Peek() + 1)
	g.look(g.newsRef)
}

func (g *game) look(at *h.ElRef) {
	at.Focus()
	at.ScrollIntoView(h.ScrollOpts{Block: "center"})
}

// moveName names a move in the middle of a sentence. after is the company right after it.
func moveName(m engine.Move, after *engine.Company) string {
	switch m.Kind {
	case engine.MoveHire:
		return "hiring a table maker from " + monthOnly(m.Month)
	case engine.MoveJob:
		return "sending the offer for " + after.Facts.Jobs[after.Month].What
	case engine.MoveVan:
		return "buying the van"
	case engine.MovePayroll:
		return "running the " + monthOnly(after.Month) + " payroll"
	case engine.MoveProperty:
		return "paying the property tax"
	}
	return "finishing " + monthOnly(after.Month-1)
}

// live draws a part of the page again whenever the company changes.
func (g *game) live(draw func(ctx context.Context) h.Node) h.Node {
	return h.Key(g.version.Get, func(ctx context.Context, _ int) h.Node { return draw(ctx) })
}

// button is a decision. It does nothing before the program runs in the browser, when the company has changed since the button was drawn, or right after
// another decision.
func (g *game) button(ctx context.Context, label string, variant kit.Variant, blocked bool, click func()) h.Node {
	drawn := g.version.Peek()
	return kit.Button(ctx, kit.ButtonOpts{Common: kit.Common{Disabled: func(t *rx.Track) bool { return blocked || !g.ready.Get(t) }},
		Label: kit.Lit(label), Variant: variant, Flat: true, OnClick: func() {
			now := g.now()
			if blocked || g.version.Peek() != drawn || now.Sub(g.acted) < pause {
				return
			}
			g.acted = now
			if !g.elsewhere() {
				click()
			}
			g.acted = g.now()
		}})
}
