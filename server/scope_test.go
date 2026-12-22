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
			req.Answers = map[int]bool{}
			no := -1
			for i, c := range r.Conditions {
				if r.Applies(c, tc.Args) {
					req.Answers[i] = true
					if strings.Contains(strings.ToLower(c.Text), strings.ToLower(tc.No)) {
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
			req.Answers[no] = false
			reject("condition_failed", r.Conditions[no].Quote)
			delete(req.Answers, no)
			reject("condition_missing", r.Conditions[no].Text)
		})
	}
	if len(seen) < 60 {
		t.Fatal("fewer than 60 rules")
	}
}
