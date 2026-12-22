package ui

import (
	"context"
	"strings"
	"testing"
	"time"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/testkit"
	"github.com/monstercameron/GoWebFrameWerks/web/storage"
)

// player is a visitor in front of the page.
type player struct {
	t     *testing.T
	g     *game
	dom   *testkit.TestDOM
	user  *testkit.UserEvent
	clock time.Time
}

// visit opens the page with a browser's storage. Opening it twice with the same storage is a reload.
func visit(t *testing.T, s *storage.Storage) *player {
	t.Helper()
	p := &player{t: t, clock: time.Unix(1_000, 0)}
	p.dom = testkit.Mount(t, func(ctx context.Context) h.Node {
		p.g = newGame(storage.WithStorage(ctx, s))
		p.g.now = func() time.Time { return p.clock }
		return page(ctx, p.g)
	})
	p.user = testkit.NewUser(p.dom.Env())
	p.dom.Flush()
	return p
}

func (p *player) button(label string) *testkit.TestEl {
	p.t.Helper()
	for _, b := range p.dom.QueryAll("button") {
		if strings.HasPrefix(strings.TrimSpace(b.Text()), label) {
			return b
		}
	}
	return nil
}

// click waits a moment, as a person does, and presses a button.
func (p *player) click(label string) {
	p.t.Helper()
	p.clock = p.clock.Add(time.Second)
	b := p.button(label)
	if b == nil {
		p.t.Fatalf("there is no button %q", label)
	}
	b.Click()
	p.dom.Flush()
}

func (p *player) field() *testkit.TestEl {
	return p.dom.ByLabel("What should be left after all taxes?")
}

// enter types a text into the price question and presses Enter.
func (p *player) enter(text string) {
	p.t.Helper()
	p.field().Input(text)
	p.dom.Flush()
	p.dom.QueryAll("form")[0].Submit()
	p.dom.Flush()
}

func (p *player) says(want string, yes bool) {
	p.t.Helper()
	if strings.Contains(p.dom.Text(), want) != yes {
		p.t.Errorf("the page says %q: %t, want %t", want, !yes, yes)
	}
}

// TestBadAmountHidesThePrice is the defect a visitor found: "-500" showed an error above a button that still sent the offer for the amount before.
func TestBadAmountHidesThePrice(t *testing.T) {
	const send, left = "Send the offer for", "Left for the company"
	for _, text := range []string{"-500", "", " ", "abc", "1e3", "2000000", "99999999999999999999", "1.005", "$1,00", "\u2212500"} {
		p := visit(t, storage.NewMemoryStorage())
		old := p.button(send)
		if old == nil {
			t.Fatal("the page offers no price at the start")
		}
		p.enter(text)
		if p.button(send) != nil {
			t.Errorf("%q: the page still offers to send", text)
		}
		p.says(left, false)
		p.says("There is no price and nothing to send", true)
		// The handler refuses too, even when the state of the page is forced back to the old amount.
		p.g.offer.Set(2_000_00)
		p.dom.Flush()
		p.click(send)
		if p.g.company.JobDone || p.g.play.Moves() != 0 {
			t.Errorf("%q: an offer was sent", text)
		}
		// Another decision draws the page again. The bad amount must stay bad.
		p.click("Hire from December")
		if p.button(send) != nil {
			t.Errorf("%q: the page offers to send after another decision", text)
		}
		p.says("The program made an error", false)
		p.enter("$1,000.50")
		if p.button(send) == nil || p.g.offer.Peek() != 1_000_50 {
			t.Errorf("%q: a good amount afterwards gives no price", text)
		}
	}
}

// TestTypingHidesThePrice checks that a price disappears while another amount is typed, and comes back with its own amount.
func TestTypingHidesThePrice(t *testing.T) {
	const send = "Send the offer for"
	p := visit(t, storage.NewMemoryStorage())
	p.field().Input("3000")
	p.dom.Flush()
	if p.button(send) != nil {
		t.Error("the price of 2,000 is offered while the field says 3000")
	}
	p.says("Press Enter or leave the field to see the price", true)
	p.field().Input("2000")
	p.dom.Flush()
	if p.button(send) == nil {
		t.Error("the price does not come back with its amount")
	}
}

func TestLateReturnRefusesNonsense(t *testing.T) {
	p := visit(t, storage.NewMemoryStorage())
	for range 2 {
		p.click("Pay 50 people")
		p.click("Finish ")
	}
	p.g.months.Set("soon")
	p.dom.Flush()
	p.says("On time, there is no penalty.", false)
	p.says("Choose between 0 and 24 months.", true)
}

// TestReload plays, opens the page again with the same storage, and undoes everything.
func TestReload(t *testing.T) {
	s := storage.NewMemoryStorage()
	p := visit(t, s)
	p.click("Hire from October")
	p.enter("1234.56")
	p.click("Send the offer for")
	p.click("Pay 51 people")
	p.click("Finish October")
	p.click("Buy the van")
	want := p.g.company

	raw, _ := s.RawGet(storage.AreaLocal, storageKey)
	if strings.Contains(raw, want.Free().String()) || !strings.Contains(raw, `"wanted":123456`) {
		t.Errorf("saved: %s", raw)
	}
	q := visit(t, s)
	if q.g.company.Free() != want.Free() || q.g.company.Profit() != want.Profit() || q.g.company.Month != 1 || !q.g.company.VanBought {
		t.Error("the game is not the same after a reload")
	}
	q.says("Your saved game is back. It is November. The last thing you did: buying the van.", true)

	for _, label := range []string{"Undo buying the van", "Undo finishing October", "Undo running the October payroll", "Undo sending the offer", "Undo hiring a table maker from October"} {
		q.click(label)
	}
	if fresh := visit(t, storage.NewMemoryStorage()); q.g.company.Free() != fresh.g.company.Free() || q.g.play.Moves() != 0 || q.button("Undo") != nil {
		t.Error("undoing everything does not lead back to the start")
	}
	if q.button("Hire from October") == nil {
		t.Error("hiring is not open again")
	}
}

func TestStartOver(t *testing.T) {
	s := storage.NewMemoryStorage()
	p := visit(t, s)
	if p.button("Start over") != nil {
		t.Error("there is nothing to start over yet")
	}
	p.click("Hire from December")
	p.click("Start over")
	if id := p.dom.FocusedID(); id != "start-over" {
		t.Errorf("the focus is on %q, not on the question", id)
	}
	if p.g.play.Moves() != 1 {
		t.Fatal("the game was given up without asking")
	}
	p.click("Keep this game")
	if p.g.play.Moves() != 1 || p.button("Start over") == nil {
		t.Fatal("the game was not kept")
	}
	p.click("Start over")
	p.click("Delete it and start over")
	if p.g.play.Moves() != 0 {
		t.Error("the game goes on")
	}
	if raw, _ := s.RawGet(storage.AreaLocal, storageKey); raw != "" {
		t.Errorf("still saved: %s", raw)
	}
}

func TestSavedGameThatDoesNotFit(t *testing.T) {
	for _, raw := range []string{"x", "[]", `{"version":0,"moves":[{"do":"van"}]}`, `{"version":1,"moves":[{"do":"van"}]}`, `{"version":1,"moves":[{"do":"finish"}]}`} {
		s := storage.NewMemoryStorage()
		s.RawSet(storage.AreaLocal, storageKey, raw)
		p := visit(t, s)
		p.says("does not fit this version of the demo, so a new one has started", true)
		if p.g.play.Moves() != 0 {
			t.Errorf("%s was played", raw)
		}
		p.click("Hire from December")
	}
}

func TestBlockedStorage(t *testing.T) {
	s := storage.NewMemoryStorage()
	s.SetError(storage.AreaLocal, storage.ErrSecurity)
	p := visit(t, s)
	p.says("This browser does not let the page save anything", true)
	p.click("Pay 50 people")
	p.click("Finish October")
	p.click("Undo finishing October")
	if p.g.company.Month != 0 || !p.g.company.PayrollDone {
		t.Error("the game does not work without storage")
	}
}

// TestDoubleClick presses every button twice at once: the same button again, and the button that stands on the page afterwards.
func TestDoubleClick(t *testing.T) {
	p := visit(t, storage.NewMemoryStorage())
	pay := p.button("Pay 50 people")
	p.click("Pay 50 people")
	pay.Click()
	p.button("Finish October").Click()
	p.button("Undo").Click()
	p.dom.Flush()
	if p.g.play.Moves() != 1 || strings.Contains(p.g.news.Peek(), "refused") {
		t.Errorf("%d moves, news %q", p.g.play.Moves(), p.g.news.Peek())
	}
	p.clock = p.clock.Add(time.Second)
	if pay.Exists() {
		pay.Click() // a button from before the change
	}
	if p.g.play.Moves() != 1 {
		t.Error("an old button still acts")
	}
}

// TestLowProfitIsExplained checks the sentence beside the profit between the payroll and the end of the month, and only there.
func TestLowProfitIsExplained(t *testing.T) {
	const why = "The profit looks low because"
	p := visit(t, storage.NewMemoryStorage())
	for _, month := range []string{"October", "November", "December"} {
		p.says(why, false)
		p.click("Pay 50 people")
		orders, _ := p.g.company.ToCome()
		p.says(why+" the wages of "+month+" are booked and its orders are not. When you finish "+month+", orders of "+orders.String()+" are invoiced", true)
		p.click("Finish " + month)
	}
	p.says(why, false)
}

// TestYears checks that the page names the year of the amounts that are not of 2026.
func TestYears(t *testing.T) {
	p := visit(t, storage.NewMemoryStorage())
	p.says("at the 2027 amount", true)
	p.says("This is the amount set for 2027", true)
	p.says("uses the amount set for 2027", true)
	p.says("an estimate from the bill of 2025", true)
	p.says("The rules are those of 2026", false)
	p.click("Hire from October")
	p.click("Pay 51 people")
	p.click("Finish October")
	p.says("an estimate from the bill of 2025", false)
	p.click("Pay 51 people")
	p.click("Finish November")
	p.click("Pay 51 people")
	p.click("Finish December")
	p.says("at the amount set for 2027", true)
}

// TestTwoTabs plays in two tabs of one browser. The second must not overwrite what the first did.
func TestTwoTabs(t *testing.T) {
	s := storage.NewMemoryStorage()
	a, b := visit(t, s), visit(t, s)
	tell := func(to *player) { // a browser reports a change to the other tabs only
		raw, ok := s.RawGet(storage.AreaLocal, storageKey)
		s.SimulateStorageEvent(storage.AreaLocal, storageKey, raw, ok)
		to.dom.Flush()
	}
	a.click("Hire from December")
	tell(b)
	b.click("Pay 50 people")
	b.says("changed in another tab", true)
	if b.g.play.Moves() != 1 || b.g.company.PayrollDone || b.g.company.HireMonth != 2 {
		t.Fatal("the second tab did not take over the game of the first")
	}
	b.click("Pay 50 people")
	if b.g.play.Moves() != 2 {
		t.Error("the second tab cannot play on")
	}
	tell(a)
	a.click("Start over")
	a.click("Start over")
	a.click("Delete it and start over")
	tell(b)
	b.click("Finish October")
	if b.g.play.Moves() != 0 {
		t.Error("the game that was deleted in the first tab goes on in the second")
	}
}
