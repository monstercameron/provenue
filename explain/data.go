//go:build !js

package explain

import (
	_ "embed"
	"encoding/json"
	"sync"
)

// The data stays on the server; the portal asks for one rule at a time.
//
//go:embed explain.json
var data []byte

var load = sync.OnceValues(func() (map[string]Rule, error) {
	var m map[string]Rule
	err := json.Unmarshal(data, &m)
	return m, err
})

// For returns the explanation of a kernel rule.
func For(rule string) (Rule, bool) {
	m, err := load()
	if err != nil {
		return Rule{}, false
	}
	r, ok := m[rule]
	return r, ok
}
