package ui

import (
	"context"
	"html"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"reflect"
	"regexp"
	"slices"
	"strings"
	"sync"
	"testing"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/testkit"
	"github.com/monstercameron/GoWebFrameWidgets/ds/dstest"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/kernel"
	"github.com/monstercameron/provenue/server"
	"github.com/monstercameron/provenue/tax"
)

// portal is the app the way the server runs it, with the real procedures behind it. All tests share it: stopping a server waits for a second.
var portal = sync.OnceValue(func() http.Handler {
	s, err := server.New(slog.New(slog.NewTextHandler(io.Discard, nil)))
	if err != nil {
		panic(err)
	}
	return New(s.SSROptions()...).Handler()
})

// get renders a page.
func get(t *testing.T, path string) (int, string) {
	t.Helper()
	w := httptest.NewRecorder()
	portal().ServeHTTP(w, httptest.NewRequest("GET", path, nil))
	return w.Code, w.Body.String()
}

const noticeText = "This is a research project, not tax advice."

func TestPages(t *testing.T) {
	dstest.FailOnWarnings(t)
	for path, wants := range map[string][]string{
		"/":                             {"Business taxes, with the reason for every number", "Try this rule", "6.2 percent"},
		"/paycheck":                     {"One paycheck", "The employee receives $", "The paycheck costs you $", "Pay before taxes", "Medicare"},
		"/sale":                         {"One sale", "What are you selling?", "Add $87.50 of tax", "Florida sales tax", "Why this number?"},
		"/property":                     {"Buying property", "Price of the property", "Taxes at closing: $"},
		"/year":                         {"Your business year", "What is the legal form of the business?", "A café in Miami Beach"},
		"/year/example/cafe":            {"A café in Miami Beach", "Taxes for 2026", "Totals by government", "Florida corporate income tax", "What we assumed", "April 2026"},
		"/year/example/consultant":      {"A consultant who works alone", "Taxes for 2026", "Self-employment tax", "Nothing is owed"},
		"/year/example/none":            {"Example not found"},
		"/rules":                        {"Find a rule", "United States", "Florida", "Social Security, employer share"},
		"/rules/SocialSecurityEmployer": {"What the law says", "What is proved", "What the proof does not cover", "Social Security wages in this paycheck", "Theorem"},
		"/rules/NoSuchRule":             {"Rule not found"},
		"/nowhere":                      {"Page not found"},
	} {
		t.Run(path, func(t *testing.T) {
			_, body := get(t, path)
			for _, want := range append(wants, noticeText, "<h1") {
				if !strings.Contains(body, want) {
					t.Errorf("the page does not contain %q", want)
				}
			}
			if n := strings.Count(body, "<h1"); n != 1 {
				t.Errorf("the page has %d first-level headings, want 1", n)
			}
		})
	}
}

// TestRulePages renders the page of every rule, because its form is made from the rule's description. A rule with conditions first asks about them and
// shows no amount.
func TestRulePages(t *testing.T) {
	dstest.FailOnWarnings(t)
	for _, r := range kernel.Rules {
		code, body := get(t, rulePath(r.Name))
		if code != 200 {
			t.Errorf("%s: status %d", r.Name, code)
		}
		asks := len(r.Conditions) > 0
		for text, want := range map[string]bool{"Result: ": false, `"example":`: false, "Does this rule apply?</h2>": asks, "We have not recorded any condition for this rule. It can still have exceptions that nobody asks about here.": !asks, "Answer the questions first": hasOpen(r)} {
			if strings.Contains(body, text) != want {
				t.Errorf("%s has %d conditions: the page contains %q: %v, want %v", r.Name, len(r.Conditions), text, !want, want)
			}
		}
		for _, c := range r.Conditions {
			if !activeExample(r, c) {
				continue
			}
			for _, text := range []string{sentence(c.Text), c.Quote, sentence(c.Cite)} {
				if !strings.Contains(html.UnescapeString(body), text) {
					t.Errorf("%s: the page does not show %q", r.Name, text)
				}
			}
		}
	}
}

// TestConditions answers the questions of a rule: the amount appears only when every answer is yes, and one no gives the passage of the law instead.
func TestConditions(t *testing.T) {
	cs := []api.Condition{{ID: "first", Text: "the first fact holds", Cite: "section 1", Source: "a.txt", Quote: "words of section 1"},
		{ID: "second", Text: "the second fact holds", Cite: "section 2", Source: "b.txt", Quote: "words of section 2"}}
	l := newConditionList(cs)
	dom := testkit.Mount(t, func(ctx context.Context) h.Node {
		return h.Div(l.node(ctx), h.Div(h.TestID("result"), l.guard(nil, func() h.Node { return h.T("$124.00") })))
	})
	answers := dom.QueryAll("input")
	if len(answers) != 4 {
		t.Fatalf("%d buttons for two questions, want 4", len(answers))
	}
	for _, a := range answers {
		if a.Checked() {
			t.Error("a question is answered at the start")
		}
	}
	if l.read() || l.problems[0].Peek() == "" || l.problems[1].Peek() == "" {
		t.Error("the unanswered questions are not reported")
	}
	const yes1, no1, yes2, no2 = 0, 1, 2, 3
	for _, step := range []struct {
		click      int
		want, hide string
	}{
		{-1, "Answer the questions first", "$124.00"},
		{yes1, "Answer the questions first", "$124.00"},
		{yes2, "$124.00", "Answer the questions first"},
		{no2, "words of section 2", "$124.00"},
		{no2, "This rule does not give the tax", "words of section 1"},
		{no1, "words of section 1", "$124.00"},
		{yes2, "This rule does not give the tax", "words of section 2"},
		{yes1, "$124.00", "This rule does not give the tax"},
	} {
		if step.click >= 0 {
			answers[step.click].Click()
			dom.Flush()
		}
		got := dom.ByTestID("result").Text()
		if !strings.Contains(got, step.want) || strings.Contains(got, step.hide) {
			t.Errorf("after button %d: got %q, want %q and not %q", step.click, got, step.want, step.hide)
		}
	}
	if !l.read() {
		t.Error("every question is answered, but read reports a problem")
	}
	if got := l.responses(); !reflect.DeepEqual(got, map[string]bool{"first": true, "second": true}) {
		t.Errorf("answers by question ID: %v", got)
	}
	if none := newConditionList(nil); !none.read() {
		t.Error("a rule without conditions waits for an answer")
	}
}

// TestSources checks that every quotation can link to its public source.
func TestSources(t *testing.T) {
	for _, r := range kernel.Rules {
		why, _ := explain.For(r.Name)
		for _, c := range why.Constants {
			if !strings.HasPrefix(sources[c.Source], "http") {
				t.Errorf("%s: no address for %s; run go run ./web/gensources", r.Name, c.Source)
			}
		}
		for _, c := range r.Conditions {
			if !strings.HasPrefix(sources[c.Source], "http") {
				t.Errorf("%s: no address for the condition from %s; run go run ./web/gensources", r.Name, c.Source)
			}
		}
	}
}

// TestPlainLabels checks that no text beside a number speaks of the form in which the kernel stores it. A reader who followed such a text would type a
// number that is wrong by a factor of 100 or more.
func TestPlainLabels(t *testing.T) {
	stored := regexp.MustCompile(`hundredths|thousandths|per 100,000|times 100|1,000,000 (for|is)|\b[0-9]{4,}\b`)
	years := regexp.MustCompile(`\b(19|20)[0-9]{2}\b|code 0201`)
	for _, r := range kernel.Rules {
		texts := map[string]string{}
		if r.Unit != "cents" && r.Unit != "count" {
			texts["result"] = ruleDoc(api.Rule{Unit: r.Unit, Doc: r.Doc})
		}
		for _, in := range r.Inputs {
			if in.Unit != "cents" && in.Unit != "count" && !strings.HasPrefix(in.Unit, "choice") {
				texts[in.Name] = inputLabel(api.RuleInput{Name: in.Name, Unit: in.Unit, Doc: in.Doc})
			}
		}
		for name, text := range texts {
			if m := stored.FindString(years.ReplaceAllString(text, "")); m != "" {
				t.Errorf("%s, %s: %q still says %q", r.Name, name, text, m)
			}
		}
	}
}

func TestQuotations(t *testing.T) {
	c := func(name, shown, quote string) explain.Constant {
		return explain.Constant{Name: name, Shown: shown, Cite: "Table 1", Source: "a.txt", Quote: quote}
	}
	got := quotations([]explain.Constant{c("a", "$10", "$10 and 5%"), c("b", "$20", "$20"), c("d", "5%", "$10 and 5%"), c("e", "$10", "$10 and 5%")})
	if len(got) != 2 || got[0].numbers != "$10; 5%" || got[1].numbers != "$20" {
		t.Errorf("got %+v", got)
	}
}

// TestExamples checks that each example names a place that is in the county's chart, and that it can be computed.
func TestExamples(t *testing.T) {
	for _, e := range examples {
		if !slices.Contains(tax.Areas(), e.in.Area) {
			t.Errorf("%s: no area %q", e.id, e.in.Area)
		}
		if _, err := tax.ComputeYear(e.in); err != nil {
			t.Errorf("%s: %v", e.id, err)
		}
	}
}

// TestAreaIsAsked checks that a reader with property has to choose its place. A silent default would give the rates of the first city in the list.
func TestAreaIsAsked(t *testing.T) {
	f := newYearForm(tax.YearInput{Entity: tax.CCorporation}, tax.Areas())
	if !f.valid(stepProperty) {
		t.Error("without property no place is needed")
	}
	f.equipment.set(50_000_00)
	if f.valid(stepProperty) || f.area.problem.Peek() == "" {
		t.Error("with property a place is needed")
	}
	f.area.pick.Set("2")
	if !f.valid(stepProperty) || f.input().Area != tax.Areas()[2] {
		t.Error("the chosen place is not used")
	}
}

// TestYearForm checks that an example survives the way through the form unchanged, so that what the reader sees is what is sent.
func TestYearForm(t *testing.T) {
	multi := examples[0].in
	multi.MultiState = &tax.Factors{SalesFlorida: 1, SalesEverywhere: 200, PropertyFlorida: 3, PropertyEverywhere: 4, PayrollFlorida: 5, PayrollEverywhere: 6}
	hotel := tax.YearInput{Entity: tax.SCorporation, Revenue: 123_45, RoomSales: 100_00, FoodSales: 50_01, Place: tax.Surfside, InHotel: true, Area: "0200 Miami Beach",
		RealProperty: 9, OwnerStatus: 3, OwnerOtherIncome: 7, OwnerWages: 6}
	for _, in := range []tax.YearInput{examples[0].in, examples[1].in, multi, hotel} {
		if got := newYearForm(in, tax.Areas()).input(); !reflect.DeepEqual(got, in) {
			t.Errorf("got  %+v\nwant %+v", got, in)
		}
	}
}

func activeExample(r kernel.Rule, c kernel.Condition) bool {
	var rule api.Rule
	for _, i := range r.Inputs {
		rule.Inputs = append(rule.Inputs, api.RuleInput{Name: i.Name, Unit: i.Unit, Min: i.Min, Max: i.Max})
	}
	return rule.Applies(api.Condition{Branch: (*api.Branch)(c.Branch)}, exampleArgs(rule.Inputs))
}
func hasOpen(r kernel.Rule) bool {
	for _, c := range r.Conditions {
		if activeExample(r, c) {
			return true
		}
	}
	return false
}

// The branch selector and the answer sent to the server must change together.
// The hidden no must neither veto a new branch nor change question IDs.
func TestBranchQuestions(t *testing.T) {
	r := api.Rule{Inputs: []api.RuleInput{
		{Name: "provider", Unit: "choice", Choices: []string{"Company", "Member"}},
		{Name: "ticket", Unit: "flag"},
	}, Conditions: []api.Condition{
		{ID: "company", Text: "Company only", Branch: &api.Branch{Input: "provider", Values: []int64{0}}},
		{ID: "member", Text: "Member only", Branch: &api.Branch{Input: "provider", Values: []int64{1}}},
		{ID: "ticket", Text: "Ticket only", Branch: &api.Branch{Input: "ticket", Values: []int64{1}}},
	}}
	f := newRuleInputs(r, []int64{0, 0})
	l := newConditionList(r.Conditions)
	l.bind(r, f)
	dom := testkit.Mount(t, func(ctx context.Context) h.Node {
		return h.Div(h.Div(h.TestID("questions"), l.node(ctx)), h.Div(h.TestID("result"), l.guard(nil, func() h.Node { return h.T("$124.00") })))
	})
	check := func(show, hide string, ok bool, answers map[string]bool) {
		t.Helper()
		dom.Flush()
		q := dom.ByTestID("questions").Text()
		if !strings.Contains(q, show) || strings.Contains(q, hide) || l.read() != ok || strings.Contains(dom.ByTestID("result").Text(), "$124.00") != ok || !reflect.DeepEqual(l.responses(), answers) {
			t.Fatalf("questions %q result %q answers %v, want %q without %q, ready %v, answers %v", q, dom.ByTestID("result").Text(), l.responses(), show, hide, ok, answers)
		}
	}
	l.answers[0].Set(answerNo)
	check("Company only", "Member only", false, map[string]bool{"company": false})
	f.picks[0].pick.Set("1")
	check("Member only", "Company only", false, map[string]bool{})
	l.answers[1].Set(answerYes)
	check("Member only", "Ticket only", true, map[string]bool{"member": true})
	f.flags[1].Set(true)
	check("Ticket only", "Company only", false, map[string]bool{"member": true})
	l.answers[2].Set(answerYes)
	check("Ticket only", "Company only", true, map[string]bool{"member": true, "ticket": true})
}

func TestNoExampleResultInHTML(t *testing.T) {
	for _, path := range []string{"/", rulePath(homeRule)} {
		status, body := get(t, path)
		if status != http.StatusOK {
			t.Fatalf("%s: status %d", path, status)
		}
		// 6.2% of the $2,000 specimen. Check both the rendered number and the
		// loader's serialized cents, which could otherwise survive CSS hiding.
		body = html.UnescapeString(body)
		if path == "/" && strings.Contains(body, `"line":`) {
			t.Error("home precomputed a result")
		}
		for _, s := range []string{"$124.00", `"value":12400,`, `"value":12400}`, `"example":`} {
			if strings.Contains(body, s) {
				t.Errorf("%s leaked example result %q", path, s)
			}
		}
	}
}

func TestWhyPutsOpenFactsBesideAmount(t *testing.T) {
	r := api.Rule{Title: "Sample", Inputs: []api.RuleInput{{Name: "provider", Unit: "choice", Choices: []string{"Company", "Member"}}}, Conditions: []api.Condition{
		{Text: "Company fact", Branch: &api.Branch{Input: "provider", Values: []int64{0}}},
		{Text: "Member fact", Branch: &api.Branch{Input: "provider", Values: []int64{1}}},
	}}
	dom := testkit.Mount(t, func(ctx context.Context) h.Node {
		p := newWhyPanel(ctx)
		p.line.Set(tax.Line{Name: "Rental", Amount: 200, Args: []int64{1}})
		p.state.Set(whyState{why: api.ExplainResponse{Rule: r}, repeated: true, again: api.EvalResponse{Unit: "cents", Value: 200, FormulaOnly: true, Notice: "Formula value only. This does not establish the tax."}})
		return h.Div(h.TestID("drawer"), p.body(ctx))
	})
	body := dom.ByTestID("drawer").Text()
	if strings.Contains(body, "Company fact") {
		t.Fatal("inactive branch in drawer")
	}
	for _, piece := range []string{"$2.00", "Member fact", "How it was computed", "Formula value only", "$2.00", "What the law says"} {
		_, rest, ok := strings.Cut(body, piece)
		if !ok {
			t.Fatalf("expected %q next in %q", piece, body)
		}
		body = rest
	}
}
