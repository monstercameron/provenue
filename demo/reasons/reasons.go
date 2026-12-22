// Package reasons holds what the pages say about each proved rule the demo uses: the words of the law and the theorems. The data is an extract of
// explain/explain.json, small enough to travel with the program. Run `go run ./demo/gen` to renew it.
package reasons

import (
	_ "embed"
	"encoding/json"
	"sync"

	"github.com/monstercameron/provenue/explain"
)

// Constant is a number from the law with the public page it was taken from.
type Constant struct {
	explain.Constant
	URL string `json:"url,omitempty"`
}

// Rule is everything the demo says about one rule.
type Rule struct {
	Theorems  []explain.Theorem `json:"theorems"`
	Constants []Constant        `json:"constants"`
}

//go:embed reasons.json
var data []byte

var load = sync.OnceValues(func() (map[string]Rule, error) {
	var m map[string]Rule
	err := json.Unmarshal(data, &m)
	return m, err
})

// For returns what is known about a rule.
func For(rule string) (Rule, bool) {
	m, err := load()
	if err != nil {
		return Rule{}, false
	}
	r, ok := m[rule]
	return r, ok
}
