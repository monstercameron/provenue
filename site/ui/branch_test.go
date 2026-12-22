package ui

import (
	"testing"

	"github.com/monstercameron/provenue/kernel"
)

// TestBranches asks for words for every condition that counts only for some answers.
func TestBranches(t *testing.T) {
	r := kernel.Rule{Inputs: []kernel.Input{{Name: "use", Unit: "choice:sale,rental, long lease", Doc: "What is it?"}, {Name: "new", Unit: "flag", Doc: "Is it new?"}}}
	for want, b := range map[string]*kernel.Branch{
		"Counts only if the answer to “What is it?” is “rental” or “long lease”:": {Input: "use", Values: []int64{1, 2}},
		"Counts only if the answer to “Is it new?” is yes:":                       {Input: "new", Values: []int64{1}},
		"": nil,
	} {
		if got := branch(r, b); got != want {
			t.Errorf("%q, want %q", got, want)
		}
	}
	n := 0
	for _, r := range kernel.Rules {
		for _, c := range r.Conditions {
			if c.Branch != nil {
				n++
				if s := branch(r, c.Branch); s == "Counts only for some values of "+c.Branch.Input+":" {
					t.Errorf("%s: no input %s", r.Name, c.Branch.Input)
				}
			}
		}
	}
	if n < 100 {
		t.Errorf("only %d conditions with a branch", n)
	}
}
