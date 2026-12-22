package ui

import (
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
		"/":                             {"Business taxes, with the reason for every number", "$124.00", "6.2 percent", "Why this number?"},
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

// TestRulePages renders the page of every rule, because its form is made from the rule's description.
func TestRulePages(t *testing.T) {
	dstest.FailOnWarnings(t)
	for _, r := range kernel.Rules {
		code, body := get(t, rulePath(r.Name))
		if code != 200 || !strings.Contains(body, "Result: ") {
			t.Errorf("%s: status %d, and no result on the page", r.Name, code)
		}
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
