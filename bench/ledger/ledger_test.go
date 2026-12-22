// Package ledger runs the cases of research/ledger/ in the kernel.
package ledger

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"testing"

	"github.com/monstercameron/provenue/kernel"
)

type gapCase struct {
	Rule  string  `json:"rule"`
	Args  []int64 `json:"args"`
	Gives string  `json:"gives"`
}

type entry struct {
	Fate string    `json:"fate"`
	What string    `json:"what"`
	Cite string    `json:"cite"`
	Case *gapCase  `json:"case"`
	More []gapCase `json:"more_cases"`
	// Repaired says what was changed. The case of a repaired gap is history and no longer runs.
	Repaired string `json:"repaired"`
}

// TestOpenGaps checks that the rule still gives what the ledger says it gives. When a repair changes the amount, the entry has to say so.
func TestOpenGaps(t *testing.T) {
	files, err := filepath.Glob("../../research/ledger/*.json")
	if err != nil || len(files) == 0 {
		t.Fatalf("no ledgers: %v", err)
	}
	ran := 0
	for _, f := range files {
		raw, err := os.ReadFile(f)
		if err != nil {
			t.Fatal(err)
		}
		var l struct{ Entries, Outside []entry }
		if err := json.Unmarshal(raw, &l); err != nil {
			t.Fatalf("%s: %v", f, err)
		}
		for _, e := range append(l.Entries, l.Outside...) {
			if e.Repaired != "" {
				continue
			}
			cases := e.More
			if e.Case != nil {
				cases = append([]gapCase{*e.Case}, cases...)
			}
			for _, c := range cases {
				name := fmt.Sprintf("%s, %s%s", filepath.Base(f), e.Cite, e.What)
				r, ok := kernel.Lookup(c.Rule)
				if !ok {
					t.Errorf("%s: no rule %s", name, c.Rule)
					continue
				}
				got, err := r.Eval(c.Args...)
				if err != nil {
					t.Errorf("%s: %v", name, err)
				} else if s := dollars(got); s != c.Gives {
					t.Errorf("%s: %s%v gives %s, the ledger says %s", name, c.Rule, c.Args, s, c.Gives)
				}
				ran++
			}
		}
	}
	t.Logf("%d cases", ran)
}

func dollars(cents int64) string {
	s := fmt.Sprint(cents / 100)
	for i := len(s) - 3; i > 0; i -= 3 {
		s = s[:i] + "," + s[i:]
	}
	return fmt.Sprintf("$%s.%02d", s, cents%100)
}
