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
	skip     string // reason when not applicable
	rule     string
	whatever error
}

// explained holds disagreements that were investigated. They still count as disagreements.
var explained = map[string]string{
	"mdc-example-total": "The county's example adds lines that were already rounded or cut to whole dollars; its own rates give $2,534.75. The page says totals may not sum.",
}

type tally struct{ total, agree, exact, differ, disputed, disputedAgree, skipped int }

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
		if err := writeUses("bench/compare/rules.json", vs); err != nil {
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
				if v.diff.Sign() == 0 {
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
	fmt.Fprint(w, "| Source | Cases | Compared | Agree | of these, equal to the cent | Differ | Sources disagree with each other | Not applicable |\n|---|---:|---:|---:|---:|---:|---:|---:|\n")
	row := func(name string, t *tally) {
		fmt.Fprintf(w, "| %s | %d | %d | %d | %d | %d | %d (kernel agrees with %d) | %d |\n", name, t.total, t.total-t.skipped, t.agree, t.exact, t.differ, t.disputed, t.disputedAgree, t.skipped)
	}
	for _, s := range order {
		row(s, bySource[s])
	}
	row("**All**", &all)
	fmt.Fprintf(w, "\nThe comparison used %d kernel rules directly.\n", len(rules))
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
			why := explained[v.c.ID]
			if why == "" {
				why = "NOT EXPLAINED"
				open++
			}
			fmt.Fprintf(w, "| %s | %s | %s | %s | %s | %s |\n", v.c.ID, v.rule, v.c.Expected, v.got.FloatString(2), v.c.Tolerance, why)
		}
	}
	fmt.Fprint(w, "\n## Cases on which the outside programs disagree with each other\n\n")
	groups := map[string]int{}
	for _, v := range disputes {
		how := "differs"
		if v.ok {
			how = "agrees"
		}
		groups[fmt.Sprintf("%s, %s: the kernel %s", v.c.dir, v.c.Quantity, how)]++
	}
	list(w, groups)
	fmt.Fprint(w, "\n## Not applicable, with the reason\n\n")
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
