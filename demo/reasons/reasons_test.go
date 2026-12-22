package reasons_test

import (
	"slices"
	"testing"

	"github.com/monstercameron/provenue/demo/engine"
	"github.com/monstercameron/provenue/demo/reasons"
	"github.com/monstercameron/provenue/explain"
)

// TestEveryRuleIsExplained checks that each rule of the engine has its law and its theorems here.
func TestEveryRuleIsExplained(t *testing.T) {
	for _, name := range engine.Rules {
		if r, ok := reasons.For(name); !ok || len(r.Theorems) == 0 {
			t.Errorf("%s has no theorems in reasons.json; run go run ./demo/gen", name)
		}
	}
}

// TestNamedTheoremsExist checks that every theorem the engine relies on is recorded for the rule it asked.
func TestNamedTheoremsExist(t *testing.T) {
	c, err := engine.New(engine.Example())
	if err != nil {
		t.Fatal(err)
	}
	seen := 0
	check := func(as ...engine.Advice) {
		for _, a := range as {
			for _, f := range a.Findings {
				for _, q := range f.Asks {
					seen++
					r, _ := reasons.For(q.Rule)
					if !slices.ContainsFunc(r.Theorems, func(x explain.Theorem) bool { return x.Name == q.Theorem }) {
						t.Errorf("%s: no theorem %q", q.Rule, q.Theorem)
					}
				}
			}
		}
	}
	for c.Month < engine.Settled {
		p, _ := c.ConsiderPayroll()
		h, _ := c.ConsiderHire()
		j, _ := c.ConsiderJob(2_000_00)
		v, _ := c.ConsiderVan()
		b, _ := c.ConsiderProperty()
		l, _ := c.ConsiderLateReturn(6)
		check(p.Advice, h.Advice, j.Advice, v.Advice, b.Advice, l.Advice)
		if err := c.RunPayroll(); err != nil {
			t.Fatal(err)
		}
		if err := c.FinishMonth(); err != nil {
			t.Fatal(err)
		}
	}
	if seen < 50 {
		t.Errorf("only %d questions were checked", seen)
	}
}
