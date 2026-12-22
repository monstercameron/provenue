package server

import (
	"crypto/sha256"
	"fmt"
	"net/http"
	"slices"
	"strings"
	"testing"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/kernel"
)

const boatEval = `{"rule":"FloridaBoatTax","args":[10000000,1000,0],"choices":{"kind":"Sale or use"}`

func TestReviewConditionAnswers(t *testing.T) {
	call := start(t)
	for _, tc := range []struct {
		name, answers string
		status        int
		want          string
	}{
		{"old positions", `,"answers":{"0":true,"1":true,"2":true,"3":true}`, 422, "condition_unknown"},
		{"surplus 99", `,"answers":{"0":true,"1":true,"2":true,"3":true,"99":false}`, 422, "99"},
		{"surplus minus one", `,"answers":{"0":true,"1":true,"2":true,"3":true,"-1":false}`, 422, "-1"},
		{"no then yes", `,"answers":{"0":true,"1":true,"2":false,"2":true,"3":true}`, 400, ""},
		{"yes then no", `,"answers":{"0":true,"1":true,"2":true,"2":false,"3":true}`, 400, ""},
		{"split answers", `,"answers":{"0":true,"1":true},"answers":{"2":true,"3":true}`, 400, ""},
		{"duplicate choice", `,"choices":{"kind":"Repair"},"formulaOnly":true`, 400, ""},
		{"misspelled field", `,"answer":{}`, 400, ""},
		{"unknown on formula request", `,"answers":{"removed":false},"formulaOnly":true`, 422, "removed"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			code, raw := call("rules.eval", []byte(boatEval+tc.answers+`}`), nil)
			if code != tc.status || !strings.Contains(raw, tc.want) || strings.Contains(raw, `"value":`) {
				t.Errorf("got %d %s, want %d %q and no value", code, raw, tc.status, tc.want)
			}
		})
	}

	// Reverse the current questions when building the request. One reworded
	// question gives the ID of a question the server no longer has.
	r, err := find("FloridaBoatTax")
	if err != nil {
		t.Fatal(err)
	}
	var answers []string
	for i := len(r.Conditions) - 1; i >= 0; i-- {
		answers = append(answers, fmt.Sprintf(`"%x":true`, sha256.Sum256([]byte(r.Conditions[i].Text))))
	}
	send := func(members []string) (int, string) {
		return call("rules.eval", []byte(boatEval+`,"answers":{`+strings.Join(members, ",")+`}}`), nil)
	}
	if code, raw := send(answers); code != 200 || !strings.Contains(raw, `"value":605000`) || !strings.Contains(raw, "All applicable recorded conditions were satisfied.") {
		t.Errorf("current answers in reverse order: %d %s", code, raw)
	}
	if code, raw := send(answers[1:]); code != 422 || !strings.Contains(raw, "condition_missing") {
		t.Errorf("one answer missing: %d %s", code, raw)
	}
	if code, raw := send(append(answers, strings.Replace(answers[0], "true", "false", 1))); code != http.StatusBadRequest {
		t.Errorf("duplicate current ID: %d %s", code, raw)
	}
	nullAnswer := slices.Clone(answers)
	nullAnswer[0] = strings.Replace(nullAnswer[0], "true", "null", 1)
	if code, raw := send(nullAnswer); code != 422 || !strings.Contains(raw, "condition_failed") {
		t.Errorf("null answer: %d %s", code, raw)
	}
	stale := fmt.Sprintf("%x", sha256.Sum256([]byte("Earlier wording. "+r.Conditions[len(r.Conditions)-1].Text)))
	answers[0] = fmt.Sprintf(`"%s":true`, stale)
	if code, raw := send(answers); code != 422 || !strings.Contains(raw, "condition_unknown") || !strings.Contains(raw, stale) {
		t.Errorf("reworded question: %d %s", code, raw)
	}
}

func TestConditionIDsAcrossRegistryEdits(t *testing.T) {
	r, err := find("FloridaBoatTax")
	if err != nil {
		t.Fatal(err)
	}
	before := describe(r)
	r.Conditions = slices.Clone(r.Conditions)
	slices.Reverse(r.Conditions)
	r.Conditions = append([]kernel.Condition{{Text: "New question."}}, r.Conditions...)
	after := describe(r)
	for i, c := range before.Conditions {
		if got := after.Conditions[len(after.Conditions)-1-i].ID; got != c.ID {
			t.Errorf("moving question %q changed its ID from %q to %q", c.Text, c.ID, got)
		}
	}
	r.Conditions[1].Text += " Updated wording."
	if got := describe(r).Conditions[1].ID; got == after.Conditions[1].ID {
		t.Errorf("rewording a question kept its ID %q", got)
	}
}

func TestReviewNoConditionsRecorded(t *testing.T) {
	call := start(t)
	in := api.EvalRequest{Rule: "FederalCorporateIncomeTax", Args: []int64{100_000}}
	if code, raw := call("rules.eval", in, nil); code != 200 || !strings.Contains(raw, "We have not recorded any condition for this rule. It can still have exceptions that nobody asks about here.") {
		t.Errorf("got %d %s, want a result with no recorded conditions", code, raw)
	}
}

func TestReviewDuplicateRequestFields(t *testing.T) {
	call := start(t)
	for _, tc := range []struct{ proc, body string }{
		{"rules.eval", `{"rule":"FutaTaxYear","args":[100000,0],"choices":{"kind":"Repair","kind":"Sale or use"}}`},
		{"rules.explain", `{"rule":"FloridaBoatTax","r\u0075le":"FutaTaxYear"}`},
		{"rules.explain", `{"rule":"FloridaBoatTax","Rule":"FutaTaxYear"}`},
		{"rules.list", `{"extra":1,"extra":2}`},
		{"areas.list", `{"extra":1,"extra":2}`},
		{"freelancer.questions.v4", `{"extra":1,"extra":2}`},
	} {
		t.Run(tc.proc+"/"+tc.body, func(t *testing.T) {
			if code, raw := call(tc.proc, []byte(tc.body), nil); code != 400 {
				t.Errorf("got %d %.100s, want 400", code, raw)
			}
		})
	}
}
