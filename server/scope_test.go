package server

import (
	"encoding/json"
	"net/http"
	"os"
	"strings"
	"testing"

	"github.com/monstercameron/provenue/api"
)

// The fixtures give hand calculations and the fact that changes for the
// excluded customer. Match the fact by words so reordering cannot move a no.
func TestScopeCases(t *testing.T) {
	var cases []struct {
		Rule, Ordinary, No, Excluded string
		Args                         []int64
		Want                         int64
	}
	b, err := os.ReadFile("testdata/scope.json")
	if err != nil {
		t.Fatal(err)
	}
	if err = json.Unmarshal(b, &cases); err != nil {
		t.Fatal(err)
	}
	seen := map[string]bool{}
	call := start(t)
	for _, tc := range cases {
		seen[tc.Rule] = true
		t.Run(tc.Rule, func(t *testing.T) {
			rule, err := find(tc.Rule)
			if err != nil {
				t.Fatal(err)
			}
			r := describe(rule)
			req := api.Eval(r, tc.Args)
			req.Answers = map[string]bool{}
			no := -1
			for i, c := range r.Conditions {
				if r.Applies(c, tc.Args) {
					req.Answers[c.ID] = true
					if strings.Contains(strings.ToLower(c.Text), strings.ToLower(tc.No)) {
						if no >= 0 {
							t.Fatalf("ambiguous refusal %q matches questions %d and %d", tc.No, no, i)
						}
						no = i
					}
				}
			}
			var got api.EvalResponse
			if status, body := call("rules.eval", req, &got); status != http.StatusOK || got.FormulaOnly || got.Value != tc.Want {
				t.Errorf("%s: want %d, got %d %s", tc.Ordinary, tc.Want, status, body)
			}
			if no < 0 {
				t.Fatalf("no question for %s (%s)", tc.No, tc.Excluded)
			}
			reject := func(code, passage string) {
				t.Helper()
				status, body := call("rules.eval", req, nil)
				var msg struct{ Code, Message string }
				if json.Unmarshal([]byte(body), &msg) != nil || status != 422 || msg.Code != code || !strings.Contains(msg.Message, passage) || strings.Contains(body, `"value":`) {
					t.Errorf("%s: got %d %s", tc.Excluded, status, body)
				}
			}
			id := r.Conditions[no].ID
			req.Answers[id] = false
			reject("condition_failed", r.Conditions[no].Quote)
			delete(req.Answers, id)
			reject("condition_missing", r.Conditions[no].Text)
			// A client may stop asking questions at the first exclusion.
			req.Answers = map[string]bool{id: false}
			reject("condition_failed", r.Conditions[no].Quote)
		})
	}
	if len(seen) < 60 {
		t.Fatal("fewer than 60 rules")
	}
}

// These sets come from the statute, independently of Rule.Applies. Changing
// the selector or renumbering the visible subset must break this test.
func TestBranchAnswers(t *testing.T) {
	call := start(t)
	for _, tc := range []struct {
		rule string
		args []int64
		open []int
		want int64
	}{
		{"SmallInsuranceCompanyTax", []int64{50000000, 5000000, 180000000, 0, 0}, []int{0, 1}, 10500000},
		{"SmallInsuranceCompanyTax", []int64{50000000, 5000000, 180000000, 1, 0}, []int{0, 1, 2, 3, 4}, 1050000},
		{"PensionStartupCredit", []int64{100000, 101, 4, 50, 0, 0, 0}, []int{0, 1, 2, 3, 4, 5}, 0},
		{"PensionStartupCredit", []int64{100000, 101, 4, 50, 0, 1, 50}, []int{0, 1, 2, 3, 4, 5, 6}, 100000},
		{"FloridaSalesTaxLatePenalty", []int64{100000, 0}, []int{0, 1, 4}, 10000},
		{"FloridaSalesTaxLatePenalty", []int64{100000, 1}, []int{0, 2, 4}, 10000},
		{"FloridaSalesTaxLatePenalty", []int64{100000, 2}, []int{0, 3, 4}, 10000},
		{"FloridaSalesTaxLatePenalty", []int64{100000, 3}, []int{0, 4}, 10000},
		{"FloridaSalesTaxLatePenalty", []int64{100000, 4}, []int{0, 4}, 10000},
		{"MiamiDadeLocalCommunicationsTax", []int64{10000, 17, 0}, []int{0, 1, 2, 5, 6, 7, 8}, 572},
		{"MiamiDadeLocalCommunicationsTax", []int64{10000, 17, 1}, []int{0, 1, 3, 5, 6, 7, 8}, 572},
		{"MiamiDadeLocalCommunicationsTax", []int64{10000, 17, 2}, []int{0, 1, 2, 4, 5, 6, 7, 8}, 572},
		{"MiamiDadeLocalCommunicationsTax", []int64{10000, 17, 3}, []int{0, 1, 3, 4, 5, 6, 7, 8}, 572},
		{"FloridaRentalCarSurcharge", []int64{120, 0, 0, 0, 0, 0, 0}, []int{0, 1, 2, 3}, 200},
		{"FloridaRentalCarSurcharge", []int64{120, 1, 0, 0, 0, 0, 0}, []int{0, 1, 4, 5}, 100},
		{"FloridaRentalCarSurcharge", []int64{120, 2, 0, 0, 0, 0, 0}, []int{0, 1, 2, 3, 6, 7}, 100},
		{"ShipPassengerTax", []int64{10, 0}, []int{0, 1, 2, 3, 4, 6}, 3000},
		{"ShipPassengerTax", []int64{10, 1}, []int{0, 1, 2, 5}, 3000},
		{"ShipPassengerTax", []int64{10, 2}, []int{0, 1, 2, 5, 6}, 3000},
		{"IsSubstantialUnderstatement", []int64{600000, 3000000, 0, 0, 10000, 0}, []int{0}, 1},
		{"IsSubstantialUnderstatement", []int64{600000, 3000000, 0, 0, 100000, 2}, []int{0, 2, 3, 4, 5}, 0},
	} {
		r, err := find(tc.rule)
		if err != nil {
			t.Fatal(err)
		}
		rule := describe(r)
		req := api.Eval(rule, tc.args)
		req.Answers = map[string]bool{}
		for _, i := range tc.open {
			req.Answers[rule.Conditions[i].ID] = true
		}
		var res api.EvalResponse
		if status, body := call("rules.eval", req, &res); status != 200 || res.Value != tc.want {
			t.Fatalf("%s %v with %v: want %d, got %d %s", tc.rule, tc.args, tc.open, tc.want, status, body)
		}
		for _, i := range tc.open {
			delete(req.Answers, rule.Conditions[i].ID)
			if status, body := call("rules.eval", req, nil); status != 422 || !strings.Contains(body, "condition_missing") {
				t.Fatalf("%s %v missing %d: got %d %s", tc.rule, tc.args, i, status, body)
			}
			req.Answers[rule.Conditions[i].ID] = true
		}
	}
}
