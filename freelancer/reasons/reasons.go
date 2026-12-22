// Package reasons holds what the page says about each proved rule behind a line of the return: the words of the law and the theorems. The data is an extract
// of explain/explain.json, small enough to travel with the program. Run `go run ./freelancer/gen` to renew it.
package reasons

import (
	_ "embed"
	"encoding/json"
	"sync"

	"github.com/monstercameron/provenue/explain"
)

// Rules are the rules that can stand behind a line of the return. The generator fails when explain.json does not know one of them, and a test fails when a
// calculation uses a rule that is not in this list.
var Rules = []string{
	"WholeDollars",
	"ScheduleSeNetEarnings",
	"ScheduleSeSocialSecurity",
	"ScheduleSeMedicare",
	"ScheduleSeDeduction",
	"SepDeductionLimit",
	"Form7206Deduction",
	"Form8995BusinessIncome",
	"StandardDeduction",
	"Form8995TwentyPercent",
	"Form8995Minimum",
	"Form1040Tax",
	"Form8959SelfEmployment",
}

// Data is the content of reasons.json.
type Data struct {
	Rules map[string]explain.Rule `json:"rules"`
	// Pages maps an archived file in law/ to the public page it was taken from.
	Pages map[string]string `json:"pages"`
}

//go:embed reasons.json
var data []byte

var load = sync.OnceValues(func() (Data, error) {
	var d Data
	err := json.Unmarshal(data, &d)
	return d, err
})

// For returns what is known about a rule.
func For(rule string) (explain.Rule, bool) {
	d, err := load()
	if err != nil {
		return explain.Rule{}, false
	}
	r, ok := d.Rules[rule]
	return r, ok && len(r.Theorems) > 0
}

// Page returns the public address of an archived file, or nothing.
func Page(source string) string {
	d, err := load()
	if err != nil {
		return ""
	}
	return d.Pages[source]
}
