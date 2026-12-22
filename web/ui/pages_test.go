package ui

import (
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"testing"

	"github.com/monstercameron/GoWebFrameWidgets/ds/dstest"

	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/kernel"
	"github.com/monstercameron/provenue/server"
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
		"/rules/SocialSecurityEmployer": {"What the law says", "What is proved", "What the proof does not cover", "Social Security wages in this paycheck"},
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
