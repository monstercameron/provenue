package reasons_test

import (
	"testing"

	"github.com/monstercameron/provenue/freelancer/reasons"
	"github.com/monstercameron/provenue/tax/freelancer"
)

// TestEveryRuleIsExplained checks that each rule of the list has its theorems here.
func TestEveryRuleIsExplained(t *testing.T) {
	var missing []string
	for _, name := range reasons.Rules {
		if _, ok := reasons.For(name); !ok {
			missing = append(missing, name)
		}
	}
	if len(missing) > 0 {
		t.Errorf("no theorem for %v; renew explain/explain.json and run go run ./freelancer/gen", missing)
	}
}

// TestEverySourceHasAPage checks that a reader can open every passage that a refusal quotes.
func TestEverySourceHasAPage(t *testing.T) {
	for _, q := range freelancer.Questions() {
		if q.Source != "" && reasons.Page(q.Source) == "" {
			t.Errorf("%s: no public address for %s; run go run ./freelancer/gen", q.ID, q.Source)
		}
	}
}
