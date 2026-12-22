package source

import (
	"strings"
	"testing"
)

func open(t *testing.T) *Repo {
	t.Helper()
	return Open("../..")
}

func TestResultsAreFound(t *testing.T) {
	r := open(t)
	c, l, o := r.Cost(), r.Law(), r.Ordinary()
	faults, kinds := r.Faults()
	first, _ := r.FirstFaults()
	if c.Minutes == 0 || c.Tokens == 0 || len(c.Agents) == 0 || l.Constants == 0 || o.Functions == 0 || r.Support().Outside == 0 || r.Sample().Checked == 0 || len(first) == 0 || len(faults) == 0 || len(kinds) == 0 {
		t.Errorf("empty results: %+v %+v %+v %v %v", c, l, o, faults, kinds)
	}
	if len(r.Entries()) == 0 || len(r.PublicSources()) == 0 {
		t.Error("no devlog entries or no public sources")
	}
	if err := r.Err(); err != nil {
		t.Error(err)
	}
}

func TestMissingResultsAreProblems(t *testing.T) {
	for name, read := range map[string]func(*Repo){
		"file":     func(r *Repo) { r.Text("no/such/file.md") },
		"link":     func(r *Repo) { r.Link("no/such/file.md") },
		"sentence": func(r *Repo) { r.Find(Readme, `no such sentence (\d+)`) },
		"words":    func(r *Repo) { r.Rests(Readme, "no such words") },
		"table":    func(r *Repo) { r.Table(Mutation, "No such column") },
		"column":   func(r *Repo) { t := r.Table(Mutation, "Code"); t.Col(t.Rows[0], "No such column") },
		"row":      func(r *Repo) { r.Table(Mutation, "Code").Row("No such row") },
		"section":  func(r *Repo) { r.Section(Design, "No such section") },
		"entry":    func(r *Repo) { r.Entry("No such title") },
		"target":   func(r *Repo) { r.Make("no-such-target") },
		"function": func(r *Repo) { r.Go("kernel/kernel.go", "noSuchFunction") },
		"lean":     func(r *Repo) { r.Lean("proofs/TaxKernel/Common.lean", "def noSuch") },
	} {
		t.Run(name, func(t *testing.T) {
			r := open(t)
			read(r)
			if r.Err() == nil {
				t.Error("the build would go on without this result")
			}
		})
	}
}

func TestSectionStopsAtTheNextHeading(t *testing.T) {
	r := open(t)
	if s := r.Section(Design, "Question"); s == "" || strings.Contains(s, "## ") {
		t.Errorf("got %q", s)
	}
}

func TestCount(t *testing.T) {
	for n, want := range map[int]string{0: "0", 999: "999", 1000: "1,000", 2003888: "2,003,888", -1234: "-1,234"} {
		if got := Count(n); got != want {
			t.Errorf("Count(%d) = %s, want %s", n, got, want)
		}
	}
}

func TestComparisonScopeRejectsStaleCount(t *testing.T) {
	r := open(t)
	readme := r.Text(Readme)
	prefix, scope, found := strings.Cut(readme, "**Scope.**")
	if !found {
		t.Fatal("README has no scope paragraph")
	}
	r.texts[Readme] = prefix + "**Scope.**" + strings.Replace(scope, "We compared ", "We compared 0 instead of ", 1)
	r.CheckComparisonScope()
	if err := r.Err(); err == nil || !strings.Contains(err.Error(), "scope must say") {
		t.Fatalf("expected an error about the stale scope count, got %v", err)
	}
}
