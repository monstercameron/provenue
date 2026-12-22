package engine

import (
	"errors"
	"fmt"
	"hash/fnv"
	"math/rand/v2"
	"reflect"
	"strings"
	"testing"
)

// TestUndoAndLoad plays random games. After every move, the game before it must come back by undoing, and the same game by saving and loading.
func TestUndoAndLoad(t *testing.T) {
	seen := map[MoveKind]int{}
	for seed := range uint64(60) {
		r := rand.New(rand.NewPCG(seed, 2))
		g, err := NewGame()
		must(t, err)
		for g.Company().Month < Settled {
			m := []Move{{Kind: MoveHire, Month: r.IntN(Settled + 1)}, {Kind: MoveJob, Wanted: Money(r.IntN(4_000_00))}, {Kind: MoveVan}, {Kind: MovePayroll}, {Kind: MoveProperty}, {Kind: MoveFinish}}[r.IntN(6)]
			before, moves := g.Company().Clone(), g.Moves()
			if err := g.Do(m); err != nil {
				if !reflect.DeepEqual(before, g.Company()) || g.Moves() != moves {
					t.Fatalf("game %d: the refused move %+v changed something", seed, m)
				}
				continue
			}
			seen[m.Kind]++
			text, err := g.Save()
			must(t, err)
			loaded, err := Load(text)
			must(t, err)
			if !reflect.DeepEqual(loaded.Company(), g.Company()) {
				t.Fatalf("game %d: %s loads as another company", seed, text)
			}
			back, err := loaded.Undo()
			must(t, err)
			if back != m || !reflect.DeepEqual(loaded.Company(), before) {
				t.Fatalf("game %d: undoing %+v does not lead back", seed, m)
			}
		}
	}
	if len(seen) != 6 {
		t.Errorf("some kind of move was never made: %v", seen)
	}
}

func TestUndoNothing(t *testing.T) {
	g, err := NewGame()
	must(t, err)
	if _, err := g.Undo(); !errors.Is(err, ErrNotNow) {
		t.Errorf("undo at the start: %v", err)
	}
}

func TestLoadRefuses(t *testing.T) {
	for name, text := range map[string]string{
		"no text": "", "no game": "null", "no version": `{"moves":[]}`, "a later version": `{"version":999,"moves":[]}`, "a cut text": `{"version":1,"moves":[{"do":"pay`,
		"an unknown move": `{"version":1,"moves":[{"do":"win"}]}`, "a move out of order": `{"version":1,"moves":[{"do":"finish"}]}`,
		"a refused van": `{"version":1,"moves":[{"do":"van"}]}`, "a negative amount": `{"version":1,"moves":[{"do":"job","wanted":-50000}]}`,
		"a huge amount": `{"version":1,"moves":[{"do":"job","wanted":9223372036854775807}]}`, "a month that does not exist": `{"version":1,"moves":[{"do":"hire","month":99}]}`,
		"the same move twice": `{"version":1,"moves":[{"do":"payroll"},{"do":"payroll"}]}`,
	} {
		if g, err := Load(text); !errors.Is(err, ErrSaved) || g != nil {
			t.Errorf("%s: %v", name, err)
		}
	}
}

// TestSaveVersion fails when the example company changes, because old saved games would then tell another story.
func TestSaveVersion(t *testing.T) {
	sum := fnv.New32a()
	fmt.Fprintf(sum, "%+v", Example())
	if got := fmt.Sprintf("version %d, facts %08x", saveVersion, sum.Sum32()); got != "version 1, facts f6e7789e" {
		t.Errorf("%s: raise saveVersion if the example company or the meaning of a move has changed, then write this text into the test", got)
	}
}

// TestToCome checks the promise that explains the low profit after the payroll against what the end of the month then books.
func TestToCome(t *testing.T) {
	for _, hire := range []int{NoHire, 0, 1} {
		c := newCompany(t)
		if hire != NoHire {
			must(t, c.Hire(hire))
		}
		for c.Month < Settled {
			must(t, c.RunPayroll())
			orders, costs := c.ToCome()
			sales, spent := c.Ledger.Balance(Sales), c.Ledger.Balance(Materials)+c.Ledger.Balance(Overheads)
			must(t, c.FinishMonth())
			if got := sales - c.Ledger.Balance(Sales); got != orders {
				t.Errorf("hire %d, month %d: orders of %s announced, %s invoiced", hire, c.Month, orders, got)
			}
			if got := c.Ledger.Balance(Materials) + c.Ledger.Balance(Overheads) - spent; got != costs {
				t.Errorf("hire %d, month %d: costs of %s announced, %s booked", hire, c.Month, costs, got)
			}
		}
		if orders, costs := c.ToCome(); orders != 0 || costs != 0 {
			t.Errorf("the closed year still expects %s and %s", orders, costs)
		}
	}
}

// TestHealthPaymentYear checks that the advice asks for the year in which the payment would be due, and says so.
func TestHealthPaymentYear(t *testing.T) {
	h, err := newCompany(t).ConsiderHire()
	must(t, err)
	found := false
	for _, f := range h.Findings {
		for _, a := range f.Asks {
			if a.Rule == "AcaPaymentNoCoverage" {
				found = true
				if a.Args[1] != aca2027 || !strings.Contains(f.Text, "amount set for 2027") {
					t.Errorf("year %d in %q", a.Args[1], f.Text)
				}
			}
		}
	}
	if !found {
		t.Error("the advice does not mention the payment")
	}
}
