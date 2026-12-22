package ui

import (
	"context"
	"math"
	"net/http/httptest"
	"slices"
	"strings"
	"testing"

	"github.com/monstercameron/provenue/demo/engine"
	"github.com/monstercameron/provenue/kernel"
)

func TestParseMoney(t *testing.T) {
	good := map[string]engine.Money{"2000": 2000_00, "$1,250.50": 1250_50, " 7.5 ": 7_50, ".05": 5, "0": 0, "1,000,000": 1_000_000_00, "3.": 3_00}
	for text, want := range good {
		if got, err := parseMoney(text); err != nil || got != want {
			t.Errorf("parseMoney(%q) = %d, %v; want %d", text, got, err, want)
		}
	}
	for _, text := range []string{"", "$", ".", "-5", "1,00", "1,0000", ",100", "1.234", "1e3", "abc", "1 000", "٣", "92233720368547758079"} {
		if got, err := parseMoney(text); err == nil {
			t.Errorf("parseMoney(%q) = %d, want an error", text, got)
		}
	}
	for _, m := range []engine.Money{0, 5, 2000_00, 8029_01, math.MaxInt64 / 100} {
		if got, err := parseMoney(plainMoney(m)); err != nil || got != m {
			t.Errorf("%d written as %q is read as %d, %v", m, plainMoney(m), got, err)
		}
	}
}

func TestValue(t *testing.T) {
	for _, c := range []struct {
		unit string
		v    int64
		want string
	}{
		{"cents", 123456, "$1,234.56"}, {"flag", 1, "Yes"}, {"flag", 0, "No"}, {"rate", 5500, "5.5%"}, {"rate", 21000, "21%"}, {"fraction", 740000, "74%"},
		{"months", 1200, "1,200"}, {"choice:a,b", 1, "b"}, {"choice:a,b", 2, "2"},
	} {
		if got := value(c.unit, c.v); got != c.want {
			t.Errorf("value(%q, %d) = %q, want %q", c.unit, c.v, got, c.want)
		}
	}
}

// TestInputLabels checks that no label tells the reader how the program stores a number.
func TestInputLabels(t *testing.T) {
	for _, r := range kernel.Rules {
		if !slices.Contains(engine.Rules, r.Name) {
			continue
		}
		for _, in := range r.Inputs {
			if l := inputLabel(in); l == "" || strings.Contains(l, "per 100,000") || strings.Contains(l, "decimals") {
				t.Errorf("%s, %s: label %q", r.Name, in.Name, l)
			}
		}
	}
}

// at renders the page after the given number of finished months.
func at(t *testing.T, months int, act func(*engine.Company) error) string {
	t.Helper()
	w := httptest.NewRecorder()
	build(func(ctx context.Context) *game {
		g := newGame(ctx)
		steps := []func(*engine.Company) error{act}
		for range months {
			steps = append(steps, (*engine.Company).RunPayroll, (*engine.Company).FinishMonth)
		}
		for _, s := range steps {
			if err := s(g.company); err != nil {
				t.Fatal(err)
			}
		}
		g.newMonth()
		return g
	}).Handler().ServeHTTP(w, httptest.NewRequest("GET", "/", nil))
	if w.Code != 200 {
		t.Fatalf("month %d: status %d", months, w.Code)
	}
	return w.Body.String()
}

func TestEveryMonth(t *testing.T) {
	nothing := func(*engine.Company) error { return nil }
	all := func(c *engine.Company) error {
		if err := c.TakeJob(2000_00); err != nil {
			return err
		}
		return c.Hire(1)
	}
	for name, act := range map[string]func(*engine.Company) error{"nothing": nothing, "hire and job": all} {
		for months, heading := range []string{"Your decisions in October", "Your decisions in November", "Your decisions in December", "The year is closed"} {
			page := at(t, months, act)
			for _, want := range []string{heading, "Invented company. Research project, not tax advice.", "Tested, not proved", "Whose money is in the bank?"} {
				if !strings.Contains(page, want) {
					t.Errorf("%s, month %d: %q is missing", name, months, want)
				}
			}
			for _, bad := range []string{"The program made an error", "engine: ", "%!"} {
				if strings.Contains(page, bad) {
					t.Errorf("%s, month %d: the page says %q", name, months, bad)
				}
			}
		}
	}
}
