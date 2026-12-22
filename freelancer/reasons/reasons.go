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

// passages are the words of the law for rules without a number of their own, so that explain.json has no passage for them: what the rule compares or subtracts.
// A test looks up each of them in law/.
var passages = map[string][]Passage{
	"Form7206Deduction": {
		{"IRC 162(l)(2)(A)", "federal/usc/sections/s162.txt", "No deduction shall be allowed under paragraph (1) to the extent that the amount of such deduction exceeds the taxpayer’s earned income (within the meaning of section 401(c)) derived by the taxpayer from the trade or business with respect to which the plan providing the medical care coverage is established."},
		{"Form 7206 (2026), line 9", "federal/pubs/f7206-2026.txt", "Enter the amount, if any, from Schedule 1 (Form 1040), line 16, self-employed SEP, SIMPLE, and qualified plans, attributable to the same trade or business in which the insurance plan is established"},
		{"Form 7206 (2026), line 14", "federal/pubs/f7206-2026.txt", "Self-employed health insurance deduction. Enter the smaller of line 3 or line 13 here and on Schedule 1 (Form 1040), line 17."},
	},
	"Form8995BusinessIncome": {
		{"26 CFR 1.199A-3(b)(1)(vi)", "federal/cfr/t26/part1.txt", "For purposes of section 199A only, deductions such as the deductible portion of the tax on self-employment income under section 164(f), the self-employed health insurance deduction under section 162(l), and the deduction for contributions to qualified retirement plans under section 404 are considered attributable to a trade or business to the extent that the individual's gross income from the trade or business is taken into account in calculating the allowable deduction, on a proportionate basis to the gross income received from the trade or business."},
	},
}

// Passage is a place in the law, the archived file and its words.
type Passage struct{ Cite, Source, Quote string }

// Passages returns the words of the law for a rule that has no number from the law.
func Passages(rule string) []Passage { return passages[rule] }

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
