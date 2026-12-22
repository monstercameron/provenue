package server

import (
	"bytes"
	"encoding/json"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"os/exec"
	"reflect"
	"slices"
	"strings"
	"testing"

	"github.com/monstercameron/GoWebFrameWire/wiretest"
	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/kernel"
	"github.com/monstercameron/provenue/tax"
	"github.com/monstercameron/provenue/tax/freelancer"
)

// start serves the real routes. call posts one request the way a client outside Go would.
func start(t *testing.T) (call func(name string, in, out any) (int, string)) {
	t.Helper()
	s := wiretest.New(t, options(slog.New(slog.DiscardHandler))...)
	mux := http.NewServeMux()
	Routes(mux, s)
	srv := httptest.NewServer(s.Wrap(mux))
	t.Cleanup(srv.Close)
	for _, p := range []string{"/healthz", "/readyz"} {
		if res, err := http.Get(srv.URL + p); err != nil || res.StatusCode != http.StatusNoContent {
			t.Fatalf("%s: %v %v", p, res, err)
		}
	}
	return func(name string, in, out any) (int, string) {
		t.Helper()
		body, ok := in.([]byte)
		if !ok {
			body, _ = json.Marshal(in)
		}
		res, err := http.Post(srv.URL+"/_fw/rpc/"+name, "application/json", bytes.NewReader(body))
		if err != nil {
			t.Fatal(err)
		}
		defer res.Body.Close()
		raw, _ := io.ReadAll(res.Body)
		if out != nil && res.StatusCode == http.StatusOK {
			if err := json.Unmarshal(raw, out); err != nil {
				t.Fatalf("%s: %v in %.200s", name, err, raw)
			}
		}
		return res.StatusCode, string(raw)
	}
}

// Every rule answers over HTTP exactly what the kernel answers in process.
func TestEvalEqualsKernel(t *testing.T) {
	call := start(t)
	for _, r := range kernel.Rules {
		args := make([]int64, len(r.Inputs))
		for i, in := range r.Inputs {
			args[i] = in.Min + (in.Max-in.Min)/3
		}
		want, err := r.Eval(args...)
		if err != nil {
			t.Fatal(err)
		}
		var got api.EvalResponse
		rule := describe(r)
		req := api.Eval(rule, args)
		// Exercise the default contract even for rules without individual
		// fixtures. A false answer on a closed branch must have no effect.
		answers := make(map[string]bool)
		open := false
		for _, c := range rule.Conditions {
			answers[c.ID] = rule.Applies(c, args)
			open = open || answers[c.ID]
		}
		if open {
			if code, raw := call("rules.eval", req, nil); code != 422 || !strings.Contains(raw, "condition_missing") || strings.Contains(raw, `"value":`) {
				t.Errorf("%s without answers: got %d %.200s", r.Name, code, raw)
			}
		}
		req.Answers = answers
		state := api.ConditionsSatisfied
		if len(rule.Conditions) == 0 {
			state = api.NoConditionsRecorded
		}
		if code, raw := call("rules.eval", req, &got); code != 200 || got.FormulaOnly || got.ConditionStatus != state || got.Notice == "" || got.Value != want || got.Unit != r.Unit {
			t.Errorf("%s with answers: got %d %.200s, want %d %s", r.Name, code, raw, want, r.Unit)
		}
		req.Answers = nil
		got = api.EvalResponse{}
		req.FormulaOnly = true
		if code, raw := call("rules.eval", req, &got); !got.FormulaOnly || got.ConditionStatus != api.FormulaOnly || got.Notice == "" || code != http.StatusOK || got.Value != want || got.Unit != r.Unit {
			t.Errorf("%s%v: got %d %.200s, want %d %s", r.Name, args, code, raw, want, r.Unit)
		}
	}
}

func TestRejects(t *testing.T) {
	call := start(t)
	for _, c := range []struct {
		name, proc string
		in         any
		code       int
		text       string
	}{
		{"unknown rule", "rules.eval", api.EvalRequest{Rule: "Nothing"}, 404, "unknown_rule"},
		{"below the range", "rules.eval", api.EvalRequest{Rule: "MedicareEmployee", Args: []int64{-1}}, 422, "out_of_range"},
		{"above the range", "rules.eval", api.EvalRequest{Rule: "MedicareEmployee", Args: []int64{1 << 62}}, 422, "out_of_range"},
		{"too few arguments", "rules.eval", api.EvalRequest{Rule: "FutaTax", Args: []int64{1}}, 422, "invalid_input"},
		{"fraction of a cent", "rules.eval", []byte(`{"rule":"MedicareEmployee","args":[1.5]}`), 400, ""},
		{"number too large for int64", "rules.eval", []byte(`{"rule":"MedicareEmployee","args":[9223372036854775808]}`), 400, ""},
		{"not JSON", "rules.eval", []byte(`{`), 400, ""},
		{"negative wages", "tax.paycheck", tax.PaycheckInput{Wages: -5, Frequency: tax.Biweekly}, 422, ""},
		{"a city as a bare number", "rules.eval", api.EvalRequest{Rule: "MiamiDadeUtilityTaxWater", Args: []int64{100_00, 16}}, 422, "choice_missing"},
		{"a number that is another city", "rules.eval", api.EvalRequest{Rule: "MiamiDadeUtilityTaxWater", Args: []int64{100_00, 16}, Choices: map[string]string{"place": "Miami"}}, 422, "choice_mismatch"},
		{"a city without this tax", "rules.eval", api.EvalRequest{Rule: "MiamiDadeUtilityTaxWater", Args: []int64{100_00, 16}, Choices: map[string]string{"place": "Medley"}}, 422, "choice_unknown"},
		{"a sale with an unknown member", "tax.sale", []byte(`{"kind":"goods","price":10000,"exemptt":true}`), 400, ""},
		{"a sale with the old free text for conditions", "tax.sale", []byte(`{"kind":"room","price":10000,"place":"Miami","conditions":[false]}`), 400, ""},
		{"a purchase with an unknown member", "tax.closing", []byte(`{"price":10000,"singlefamilyhome":true}`), 400, ""},
		{"a paycheck with an unknown member", "tax.paycheck", []byte(`{"wages":10000,"frequency":26,"w4":{"credit":5}}`), 400, ""},
		{"a business year without a year", "tax.year", []byte(`{"entity":"s_corporation","revenue":10000000}`), 422, "2026"},
		{"a business year in 2027", "tax.year", []byte(`{"entity":"c_corporation","minimumTaxGroup":"no","revenue":10000000,"year":2027}`), 422, "2026"},
		{"a business year with a misspelled fact", "tax.year", []byte(`{"year":2026,"entity":"s_corporation","offerCoverage":true}`), 400, ""},
		{"an answer to an unknown question", "tax.sale", []byte(`{"kind":"goods","price":10000,"answers":{"student":"no"}}`), 422, "invalid_input"},
		{"unknown procedure", "rules.nothing", api.Empty{}, 404, ""},
	} {
		code, raw := call(c.proc, c.in, nil)
		if code != c.code || !strings.Contains(raw, c.text) {
			t.Errorf("%s: got %d %.200s, want %d %s", c.name, code, raw, c.code, c.text)
		}
	}
}

func TestBusinessProcedures(t *testing.T) {
	call := start(t)
	in := tax.PaycheckInput{Wages: 3_000_00, Frequency: tax.Biweekly, ReemploymentRate: 2700}
	want, err := tax.ComputePaycheck(in)
	if err != nil {
		t.Fatal(err)
	}
	var got tax.Paycheck
	if code, raw := call("tax.paycheck", in, &got); code != http.StatusOK || got.Net != want.Net || len(got.Lines) != len(want.Lines) {
		t.Errorf("paycheck: %d %.300s, want net %v", code, raw, want.Net)
	}
	var rules api.RuleList
	if code, _ := call("rules.list", api.Empty{}, &rules); code != http.StatusOK || len(rules.Rules) != len(kernel.Rules) {
		t.Errorf("rules.list: %d with %d rules", code, len(rules.Rules))
	}
	for _, r := range kernel.Rules {
		var why api.ExplainResponse
		if code, raw := call("rules.explain", api.ExplainRequest{Rule: r.Name}, &why); code != http.StatusOK || len(why.Why.Theorems) == 0 {
			t.Errorf("rules.explain %s: %d %.200s: a rule without a theorem", r.Name, code, raw)
		}
		if len(why.Rule.Conditions) != len(r.Conditions) {
			t.Errorf("rules.explain %s: %d conditions, want %d", r.Name, len(why.Rule.Conditions), len(r.Conditions))
			continue
		}
		ids := map[string]bool{}
		for i, c := range r.Conditions {
			got := why.Rule.Conditions[i]
			if got.ID == "" || ids[got.ID] {
				t.Errorf("rules.explain %s: missing or repeated condition ID %q", r.Name, got.ID)
			}
			ids[got.ID] = true
			if got.Text != c.Text || got.Cite != c.Cite || got.Source != c.Source || got.Quote != c.Quote || !reflect.DeepEqual((*kernel.Branch)(got.Branch), c.Branch) {
				t.Errorf("rules.explain %s: condition %+v, want %+v", r.Name, why.Rule.Conditions[i], c)
			}
		}
	}
	var areas api.AreaList
	if code, _ := call("areas.list", api.Empty{}, &areas); code != http.StatusOK || len(areas.Areas) != 38 {
		t.Errorf("areas.list: %d with %d areas", code, len(areas.Areas))
	}
}

// TestQuestionsOfASale makes the journey of a client that starts without answers: the refusal names the questions, the list has their texts, and the answers give
// the amount. The room is the case of review 005, finding 2: $13 were charged without asking whether the guest is a student.
func TestQuestionsOfASale(t *testing.T) {
	call := start(t)
	for proc, in := range map[string]map[string]any{"tax.sale": {"kind": "room", "price": 100_00, "place": "Miami"}, "tax.closing": {"price": 500_000_00}} {
		code, raw := call(proc, in, nil)
		var refusal struct {
			Code   string            `json:"code"`
			Fields map[string]string `json:"fields"`
		}
		if err := json.Unmarshal([]byte(raw), &refusal); err != nil || code != http.StatusUnprocessableEntity || refusal.Code != api.CodeQuestions || len(refusal.Fields) == 0 {
			t.Fatalf("%s without answers: %d %.500s", proc, code, raw)
		}
		var list api.QuestionList
		if code, raw := call(proc+".questions", api.Empty{}, &list); code != http.StatusOK || len(list.Questions) == 0 {
			t.Fatalf("%s.questions: %d %.200s", proc, code, raw)
		}
		answers := map[string]string{}
		last := ""
		for id, state := range refusal.Fields {
			if state != tax.NotAnswered || !slices.ContainsFunc(list.Questions, func(q tax.Question) bool { return q.ID == id && q.Question != "" && q.Refusal != "" }) {
				t.Errorf("%s: question %q is %q or not in the list", proc, id, state)
			}
			answers[id], last = "no", id
		}
		in["answers"] = answers
		var out struct {
			Tax   tax.Money `json:"tax"`
			Total tax.Money `json:"total"`
			Asked []string  `json:"asked"`
		}
		if code, raw := call(proc, in, &out); code != http.StatusOK || out.Total == 0 || len(out.Asked) != len(answers) || proc == "tax.sale" && out.Tax != 13_00 {
			t.Errorf("%s with answers: %d %.500s", proc, code, raw)
		}
		answers[last] = "yes"
		if code, raw := call(proc, in, nil); code != http.StatusUnprocessableEntity || !strings.Contains(raw, tax.OutOfScope) || strings.Contains(raw, "lines") {
			t.Errorf("%s with a yes to %s: %d %.500s", proc, last, code, raw)
		}
	}
}

// TestFreelancerReturn makes the whole journey of a client: read the questions, answer them, get amounts; then change one answer and get a refusal.
func TestFreelancerReturn(t *testing.T) {
	call := start(t)
	var list api.QuestionList
	if code, raw := call("freelancer.questions.v4", api.Empty{}, &list); code != http.StatusOK || len(list.Questions) == 0 {
		t.Fatalf("questions: %d %.200s", code, raw)
	}
	in := freelancer.Request{Version: list.Version, TaxYear: 2026, GrossReceipts: 12_000_000, Expenses: 2_000_000, Answers: map[string]bool{}}
	for _, q := range list.Questions {
		in.Answers[q.ID] = false
	}
	var out freelancer.Response
	code, first := call("freelancer.return.v4", in, &out)
	if code != http.StatusOK || out.Status != freelancer.Calculated || *out.Result != *freelancer.Run(in).Result || len(out.Lines) == 0 {
		t.Errorf("%d %.300s", code, first)
	}
	if _, again := call("freelancer.return.v4", in, nil); again != first {
		t.Error("the same request gave two answers")
	}
	in.Answers["spouseItemizes"] = true
	out = freelancer.Response{}
	if code, raw := call("freelancer.return.v4", in, &out); code != http.StatusOK || out.Status != freelancer.Refused || out.Lines != nil || out.Result != nil || len(out.Refusals) != 1 {
		t.Errorf("a refusal: %d %.300s", code, raw)
	}
}

// TestFreelancerJSON sends what a careless client could send. Nothing that is missing, null, repeated or misspelled may become a zero or a no.
func TestFreelancerJSON(t *testing.T) {
	call := start(t)
	var answers []string
	for _, q := range freelancer.Questions() {
		answers = append(answers, `"`+q.ID+`":false`)
	}
	good := `{"version":"` + freelancer.Version + `","taxYear":2026,"grossReceiptsCents":12000000,"expensesCents":2000000,"estimatedPaymentsCents":2300000,"healthPremiumsCents":0,"sepContributionCents":0,"answers":{` + strings.Join(answers, ",") + `}}`
	var out freelancer.Response
	if code, raw := call("freelancer.return.v4", []byte(good), &out); code != http.StatusOK || out.Result == nil || *out.Result != (freelancer.Result{TotalTax: 22_366_00, Overpaid: 634_00}) {
		t.Fatalf("the whole request: %d %.300s", code, raw)
	}
	for _, c := range []struct{ name, old, new, about, code string }{
		{"payments missing", `,"estimatedPaymentsCents":2300000`, ``, "estimatedPaymentsCents", "invalid"},
		{"payments null", `2300000`, `null`, "estimatedPaymentsCents", "invalid"},
		{"expenses missing", `,"expensesCents":2000000`, ``, "expensesCents", "invalid"},
		{"receipts null", `12000000`, `null`, "grossReceiptsCents", "invalid"},
		{"a fraction of a cent", `12000000`, `12000000.5`, "grossReceiptsCents", "invalid"},
		{"an amount as text", `"expensesCents":2000000`, `"expensesCents":"2000000"`, "expensesCents", "invalid"},
		{"an amount twice", `"expensesCents":2000000`, `"expensesCents":2000000,"expensesCents":0`, "expensesCents", "invalid"},
		{"a misspelled amount", `"expensesCents":2000000`, `"expensesCents":2000000,"expenseCents":5`, "expenseCents", "invalid"},
		{"other capitals", `"expensesCents":2000000`, `"expensescents":2000000`, "expensesCents", "invalid"},
		{"premiums missing", `,"healthPremiumsCents":0`, ``, "healthPremiumsCents", "invalid"},
		{"premiums null", `"healthPremiumsCents":0`, `"healthPremiumsCents":null`, "healthPremiumsCents", "invalid"},
		{"SEP missing", `,"sepContributionCents":0`, ``, "sepContributionCents", "invalid"},
		{"SEP as text", `"sepContributionCents":0`, `"sepContributionCents":"0"`, "sepContributionCents", "invalid"},
		{"SEP above the limit", `"sepContributionCents":0`, `"sepContributionCents":1858800`, "sepAboveLimit", "amount"},
		{"an answer null", `"wages":false`, `"wages":null`, "wages", "not_answered"},
		{"an unknown answer null", `"wages":false`, `"wages":false,"extra":null`, "extra", "invalid"},
		{"SEP a cent above the limit", `"sepContributionCents":0`, `"sepContributionCents":1858701`, "sepAboveLimit", "amount"},
		{"an answer missing", `"wages":false,`, ``, "wages", "not_answered"},
		{"an answer twice", `"wages":false`, `"wages":true,"wages":false`, "wages", "invalid"},
		{"an answer as a number", `"wages":false`, `"wages":0`, "wages", "invalid"},
	} {
		t.Run(c.name, func(t *testing.T) {
			if strings.Count(good, c.old) != 1 {
				t.Fatalf("%q is not in the request once", c.old)
			}
			var out freelancer.Response
			code, raw := call("freelancer.return.v4", []byte(strings.Replace(good, c.old, c.new, 1)), &out)
			if code != http.StatusOK || out.Status != freelancer.Refused || out.Result != nil || out.Lines != nil {
				t.Fatalf("%d %.300s", code, raw)
			}
			if !slices.ContainsFunc(out.Refusals, func(r freelancer.Refusal) bool { return r.Question == c.about && r.Code == c.code }) {
				t.Errorf("no refusal %s about %s: %+v", c.code, c.about, out.Refusals)
			}
		})
	}
	for name, body := range map[string]string{"cut off": good[:len(good)-1], "a list": `[]`, "null": `null`} {
		if code, raw := call("freelancer.return.v4", []byte(body), nil); code == http.StatusOK && strings.Contains(raw, `"calculated"`) {
			t.Errorf("%s: %d %.300s", name, code, raw)
		}
	}
}

// TestCityKeepsItsName carries Miami Beach from the electricity tax to the water tax, where the lists of places differ.
func TestCityKeepsItsName(t *testing.T) {
	call := start(t)
	rule := func(name string) api.Rule {
		r, err := find(name)
		if err != nil {
			t.Fatal(err)
		}
		return describe(r)
	}
	electricity, water := rule("MiamiDadeUtilityTaxElectricity"), rule("MiamiDadeUtilityTaxWater")
	there, err1 := electricity.Choose("place", "Miami Beach")
	here, err2 := water.Choose("place", "Miami Beach")
	if err1 != nil || err2 != nil || there == here {
		t.Fatalf("numbers %d and %d, errors %v and %v", there, here, err1, err2)
	}
	in := api.Eval(water, []int64{100_00, here})
	in.FormulaOnly = true
	if code, raw := call("rules.eval", in, nil); code != http.StatusOK || in.Choices["place"] != "Miami Beach" {
		t.Errorf("by its name: %d %s", code, raw)
	}
	in.Args[1] = there
	if code, raw := call("rules.eval", in, nil); code != http.StatusUnprocessableEntity {
		t.Errorf("with the number from the other list: %d %s", code, raw)
	}
	if _, err := water.Choose("place", "Medley"); err == nil {
		t.Error("a city that is not in the list has a number")
	}
}

// The layers of AGENTS.md rule 5: the kernel knows only the standard library, and the business layer knows no server, framework or page.
func TestLayers(t *testing.T) {
	const mod = "github.com/monstercameron/"
	for pkg, allowed := range map[string][]string{"kernel": {"provenue/kernel"}, "tax": {"provenue/kernel", "provenue/tax"}} {
		out, err := exec.Command("go", "list", "-deps", mod+"provenue/"+pkg).Output()
		if err != nil {
			t.Fatal(err)
		}
	deps:
		for d := range strings.Lines(string(out)) {
			d = strings.TrimSpace(d)
			if first, _, _ := strings.Cut(d, "/"); !strings.Contains(first, ".") || strings.HasPrefix(d, "vendor/") {
				if strings.HasPrefix(d, "net/http") {
					t.Errorf("%s depends on %s", pkg, d)
				}
				continue
			}
			for _, a := range allowed {
				if d == mod+a {
					continue deps
				}
			}
			t.Errorf("%s depends on %s", pkg, d)
		}
	}
}
