// Command compare runs the kernel on test cases collected from outside this project and reports every agreement and disagreement.
//
// The cases in bench/external were gathered by people (and agents) who had not seen the kernel. An adapter here may only choose the rule and pass its
// inputs. It must not adjust an expected value or widen a tolerance. A case that cannot be run is counted as "not applicable" with a reason, so nothing
// disappears silently.
//
//	go run ./bench/compare            print the report
//	go run ./bench/compare -write     also write bench/compare/REPORT.md
package main

import (
	"bufio"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"math/big"
	"os"
	"path/filepath"
	"slices"
	"sort"
	"strings"
)

type testCase struct {
	ID, Topic, Quantity, Source, Locator string
	Inputs                               map[string]any
	Expected                             string `json:"expected_usd"`
	Tolerance                            string `json:"tolerance_usd"`
	ToleranceWhy                         string `json:"tolerance_why"`
	Disputed                             string
	Year                                 int
	dir                                  string
}

// verdict is what happened to one case.
type verdict struct {
	c        *testCase
	got      *big.Rat // dollars
	diff     *big.Rat // got - expected
	ok       bool
	derived  bool   // the source prints the amount that is taxed, and we multiplied it by the rate
	skip     string // reason when not applicable
	rule     string
	whatever error
}

// explained holds disagreements that were investigated. They still count as disagreements.
// An explanation holds only for the kernel amount it was written for.
var explained = map[string]struct{ kernel, why string }{
	"mdc-example-total": {"2534.75", "The county's own rates, multiplied out, give $2,534.75; it prints $2,533. Possible reason: its lines are whole dollars, and the page says totals may not sum. How it rounded is not stated."},
}

type tally struct{ total, agree, exact, derived, differ, disputed, disputedAgree, skipped int }

func load(root string) ([]*testCase, error) {
	files, err := filepath.Glob(filepath.Join(root, "*", "cases.jsonl"))
	if err != nil {
		return nil, err
	}
	sort.Strings(files)
	var out []*testCase
	for _, f := range files {
		h, err := os.Open(f)
		if err != nil {
			return nil, err
		}
		sc := bufio.NewScanner(h)
		sc.Buffer(nil, 1<<22)
		for sc.Scan() {
			c := &testCase{dir: filepath.Base(filepath.Dir(f))}
			d := json.NewDecoder(strings.NewReader(sc.Text()))
			d.UseNumber()
			if err := d.Decode(c); err != nil {
				return nil, fmt.Errorf("%s: %w", f, err)
			}
			out = append(out, c)
		}
		if err := errors.Join(sc.Err(), h.Close()); err != nil {
			return nil, err
		}
	}
	return out, nil
}

func judge(c *testCase) verdict {
	v := verdict{c: c}
	r := &run{c: c}
	got := r.adapt()
	if u := r.unused(); r.skip == "" && r.err == nil && len(u) > 0 {
		r.skip = "the adapter has no use for the input " + strings.Join(u, ", ")
	}
	switch {
	case r.skip != "":
		v.skip = r.skip
		return v
	case r.err != nil:
		v.whatever, v.skip = r.err, "error: "+r.err.Error()
		return v
	}
	want, tol := rat(c.Expected), rat(c.Tolerance)
	v.rule, v.got = strings.Join(r.rules, " + "), new(big.Rat).SetFrac64(got, 100)
	v.derived = r.expectScale != nil
	if r.expectScale != nil { // the source prints the tax base, the rule returns the tax
		want.Mul(want, r.expectScale)
		tol.Add(tol, big.NewRat(1, 200))
	}
	v.diff = new(big.Rat).Sub(v.got, want)
	v.ok = new(big.Rat).Abs(v.diff).Cmp(tol) <= 0
	return v
}

func rat(s string) *big.Rat {
	r, ok := new(big.Rat).SetString(s)
	if !ok {
		panic("not a number: " + s)
	}
	return r
}

func main() {
	write := flag.Bool("write", false, "write bench/compare/REPORT.md")
	root := flag.String("cases", "bench/external", "folder with the collected cases")
	flag.Parse()
	cases, err := load(*root)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(2)
	}
	vs := make([]verdict, len(cases))
	for i, c := range cases {
		vs[i] = judge(c)
	}
	var out io.Writer = os.Stdout
	if *write {
		f, err := os.Create("bench/compare/REPORT.md")
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(2)
		}
		defer f.Close()
		out = io.MultiWriter(os.Stdout, f)
		if err := errors.Join(writeUses("bench/compare/rules.json", vs), writeOfficial("bench/compare/official.json", vs)); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(2)
		}
	}
	if report(out, vs) > 0 {
		os.Exit(1)
	}
}

// writeUses stores how many cases reached each rule, for tools/evidence.py.
func writeUses(path string, vs []verdict) error {
	uses := map[string]int{}
	for _, v := range vs {
		if v.skip == "" {
			for _, r := range strings.Split(v.rule, " + ") {
				uses[r]++
			}
		}
	}
	data, err := json.MarshalIndent(uses, "", " ")
	if err != nil {
		return err
	}
	return os.WriteFile(path, append(data, '\n'), 0o644)
}

// officialResults are the folders with amounts that an authority worked out and printed. The IRS percentage method tables are left out: the rule was written from the same tables, so agreeing with them says only that they were copied well.
var officialResults = []string{"irs-p15t-wage-bracket", "official-examples"}

// writeOfficial stores how many printed amounts of an authority each rule was compared with, for the mark "checked against official results". A case whose tax was multiplied out by us from a printed base does not count.
func writeOfficial(path string, vs []verdict) error {
	type count struct {
		Agree  int `json:"agree"`
		Differ int `json:"differ"`
		// Alone counts the agreeing cases that only this rule computes. In the others the printed amount is a sum of several rules.
		Alone int `json:"alone"`
	}
	official := map[string]*count{}
	for _, v := range vs {
		if v.skip != "" || v.derived || !slices.Contains(officialResults, v.c.dir) {
			continue
		}
		rules := strings.Split(v.rule, " + ")
		slices.Sort(rules)
		rules = slices.Compact(rules)
		for _, r := range rules {
			c := official[r]
			if c == nil {
				c = &count{}
				official[r] = c
			}
			switch {
			case !v.ok:
				c.Differ++
			case len(rules) == 1:
				c.Alone++
				c.Agree++
			default:
				c.Agree++
			}
		}
	}
	data, err := json.MarshalIndent(official, "", " ")
	if err != nil {
		return err
	}
	return os.WriteFile(path, append(data, '\n'), 0o644)
}

// report prints the tables and returns the number of disagreements without an explanation.
func report(w io.Writer, vs []verdict) int {
	bySource, order := map[string]*tally{}, []string{}
	reasons := map[string]int{}
	rules := map[string]int{}
	var all tally
	var bad, disputes []verdict
	open := 0
	for _, v := range vs {
		t := bySource[v.c.dir]
		if t == nil {
			t = &tally{}
			bySource[v.c.dir] = t
			order = append(order, v.c.dir)
		}
		for _, x := range []*tally{t, &all} {
			x.total++
			switch {
			case v.skip != "":
				x.skipped++
			case v.c.Disputed != "":
				x.disputed++
				if v.ok {
					x.disputedAgree++
				}
			case v.ok:
				x.agree++
				if v.derived {
					x.derived++
				} else if v.diff.Sign() == 0 {
					x.exact++
				}
			default:
				x.differ++
			}
		}
		switch {
		case v.skip != "":
			reasons[v.c.dir+" | "+v.skip]++
		case v.c.Disputed != "":
			disputes = append(disputes, v)
		case !v.ok:
			bad = append(bad, v)
		}
		if v.skip == "" {
			for _, r := range strings.Split(v.rule, " + ") {
				rules[r]++
			}
		}
	}
	fmt.Fprint(w, "<!-- Written by `go run ./bench/compare -write`. Do not edit. -->\n# Kernel against outside results\n\n")
	fmt.Fprint(w, "| Source | Cases | Compared | Equal to the cent | Within the tolerance of the source | Source prints the tax base only | Differ | Sources disagree with each other | Not comparable |\n|---|---:|---:|---:|---:|---:|---:|---:|---:|\n")
	row := func(name string, t *tally) {
		fmt.Fprintf(w, "| %s | %d | %d | %d | %d | %d | %d | %d (kernel agrees with %d) | %d |\n", name, t.total, t.total-t.skipped, t.exact, t.agree-t.exact-t.derived, t.derived, t.differ, t.disputed, t.disputedAgree, t.skipped)
	}
	for _, s := range order {
		row(s, bySource[s])
	}
	row("**All**", &all)
	fmt.Fprintf(w, "\nThe adapters called %d kernel rules. Some of them only gave a step on the way to the compared amount, and a right total does not prove every step right.\n", len(rules))
	fmt.Fprint(w, "\nTolerance: each source states or implies how far its printed amount is rounded (a table in whole dollars: half a dollar). The kernel answers in cents. An amount within half a dollar of a whole-dollar table is counted as agreeing, "+
		"so for an amount near fifty cents either neighbouring dollar would pass. Two thirds of all comparisons come from one such table, the IRS wage brackets.\n")
	fmt.Fprint(w, "\n## Disagreements\n\n")
	if len(bad) == 0 {
		fmt.Fprintln(w, "None.")
	} else {
		fmt.Fprint(w, "| Case | Rule | Expected | Kernel | Tolerance | Explanation |\n|---|---|---:|---:|---:|---|\n")
		for i, v := range bad {
			if i == 40 {
				fmt.Fprintf(w, "\n%d more.\n", len(bad)-i)
				open += len(bad) - i
				break
			}
			why := explained[v.c.ID].why
			if why == "" || explained[v.c.ID].kernel != v.got.FloatString(2) {
				why = "NOT EXPLAINED"
				open++
			}
			fmt.Fprintf(w, "| %s | %s | %s | %s | %s | %s |\n", v.c.ID, v.rule, v.c.Expected, v.got.FloatString(2), v.c.Tolerance, why)
		}
	}
	fmt.Fprint(w, "\n## Cases on which the outside programs disagree with each other\n\nThe same 28 households in both programs, three amounts each. Which program is right was not settled by us; we only note which one the kernel matches.\n\n")
	groups := map[string]int{}
	for _, v := range disputes {
		how := "differs"
		if v.ok {
			how = "agrees"
		}
		groups[fmt.Sprintf("%s, %s: the kernel %s", v.c.dir, v.c.Quantity, how)]++
	}
	list(w, groups)
	fmt.Fprint(w, "\n## Not comparable, with the reason\n\n")
	list(w, reasons)
	return open
}

func list(w io.Writer, m map[string]int) {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	slices.Sort(keys)
	for _, k := range keys {
		fmt.Fprintf(w, "- %d: %s\n", m[k], k)
	}
}
