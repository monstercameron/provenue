// Command reviewpack writes research/professional-review/: a random sample of rules as a questionnaire for a tax professional, and the kernel's answers in a
// separate file. Run it from the root of the repository.
package main

import (
	"crypto/sha256"
	"encoding/json"
	"fmt"
	"math/big"
	"os"
	"slices"
	"strings"

	"github.com/monstercameron/provenue/kernel"
)

const (
	size = 20
	// seed was fixed before the sample was looked at. The sample is the size rules with the smallest SHA-256 of seed + name.
	seed = "provenue professional review 1: "
	dir  = "research/professional-review/"
)

type explained struct {
	Constants []struct{ Shown, Cite, Source, Quote string }
	Theorems  []struct{ Title, Says, Limits string }
}

// show writes a stored number the way a person reads it.
func show(unit string, v int64) string {
	per := func(d int64, places int) string {
		s := new(big.Rat).SetFrac64(v, d).FloatString(places)
		return s
	}
	switch {
	case unit == "cents":
		return "$" + commas(per(100, 2))
	case unit == "rate":
		return strings.TrimRight(strings.TrimRight(per(1000, 3), "0"), ".") + "%"
	case unit == "ucents":
		return "$" + per(1_000_000, 6)
	case unit == "mill4":
		return per(10_000, 4) + " mills"
	case unit == "qty":
		return per(100, 2)
	case unit == "flag":
		return map[int64]string{0: "no", 1: "yes"}[v]
	case strings.HasPrefix(unit, "choice:"):
		return strings.Split(strings.TrimPrefix(unit, "choice:"), ",")[v]
	}
	return fmt.Sprint(v)
}

func commas(s string) string {
	whole, frac, _ := strings.Cut(s, ".")
	for i := len(whole) - 3; i > 0 && whole[i-1] != '-'; i -= 3 {
		whole = whole[:i] + "," + whole[i:]
	}
	return whole + "." + frac
}

// example gives the arguments of worked case n: small, medium and large.
func example(r kernel.Rule, n int) []int64 {
	var x []int64
	for i, in := range r.Inputs {
		v := int64(n)
		switch {
		case in.Unit == "cents":
			v = []int64{1_250_00, 87_654_32, 2_400_000_00}[(n+i)%3]
			if n == 2 {
				v = 2_400_000_00
			}
		case in.Unit == "rate":
			v = []int64{1_000, 2_700, 5_000}[n]
		case in.Unit == "qty", in.Unit == "ucents", in.Unit == "mill4":
			v = []int64{100_00, 2_345_67, 90_000_00}[n]
		case in.Unit == "count":
			v = []int64{1, 12, 60}[n]
		case strings.HasPrefix(in.Unit, "choice:"):
			v = int64(n) * int64(strings.Count(in.Unit, ",")) / 2
		case in.Unit == "flag":
			v = int64(n % 2)
		}
		x = append(x, max(in.Min, min(in.Max, v)))
	}
	return x
}

func check(err error) {
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func main() {
	data, err := os.ReadFile("explain/explain.json")
	check(err)
	var why map[string]explained
	check(json.Unmarshal(data, &why))
	rules := slices.Clone(kernel.Rules)
	key := func(r kernel.Rule) string { h := sha256.Sum256([]byte(seed + r.Name)); return string(h[:]) }
	slices.SortFunc(rules, func(a, b kernel.Rule) int { return strings.Compare(key(a), key(b)) })
	rules = rules[:size]

	var q, a strings.Builder
	fmt.Fprintf(&q, "<!-- Written by `go run ./tools/reviewpack`. Copy this file before you fill it in. -->\n# Questionnaire: %d rules chosen at random\n\n", size)
	fmt.Fprintf(&q, "Please work out the amounts yourself before you open [ANSWERS.md](ANSWERS.md). Tax year 2026 unless the title says otherwise.\n")
	fmt.Fprintf(&a, "<!-- Written by `go run ./tools/reviewpack`. Do not edit. -->\n# What the kernel answers, and what is proved about it\n")
	for i, r := range rules {
		e := why[r.Name]
		fmt.Fprintf(&q, "\n## %d. %s\n\nOur description: %s\n\nLaw we rely on: %s\n\n", i+1, r.Title, r.Doc, r.Law)
		seen := map[string]bool{}
		for _, c := range e.Constants {
			if !seen[c.Quote] && len(seen) < 8 {
				seen[c.Quote] = true
				fmt.Fprintf(&q, "- %s: \"%s\" (%s)\n", c.Shown, c.Quote, c.Cite)
			}
		}
		if len(r.Conditions) > 0 {
			fmt.Fprintf(&q, "\nThe rule does not test these facts. Its result is the tax only if all of them are true:\n\n")
		}
		for _, c := range r.Conditions {
			fmt.Fprintf(&q, "- %s: \"%s\" (%s)\n", c.Text, c.Quote, c.Cite)
		}
		fmt.Fprintf(&q, "\n| Input |")
		for n := range 3 {
			fmt.Fprintf(&q, " Case %c |", 'a'+n)
		}
		fmt.Fprintf(&q, "\n|---|---:|---:|---:|\n")
		var results []string
		for n := range 3 {
			v, err := r.Eval(example(r, n)...)
			if err != nil {
				results = append(results, "refused: "+err.Error())
				continue
			}
			results = append(results, show(r.Unit, v))
		}
		for j, in := range r.Inputs {
			fmt.Fprintf(&q, "| %s |", in.Doc)
			for n := range 3 {
				fmt.Fprintf(&q, " %s |", show(in.Unit, example(r, n)[j]))
			}
			fmt.Fprintln(&q)
		}
		fmt.Fprintf(&q, "| **Your result** | | | |\n\n")
		fmt.Fprintf(&q, "1. Is the description right for an ordinary business? \n2. What would you have to ask the client that this rule does not ask? \n3. Is a rate, threshold, order of steps or rounding wrong? \n4. How sure are you (certain, fairly, not my field)? \n")
		fmt.Fprintf(&a, "\n## %d. %s (`%s`)\n\n| Case a | Case b | Case c |\n|---:|---:|---:|\n| %s |\n\n", i+1, r.Title, r.Name, strings.Join(results, " | "))
		for _, t := range e.Theorems[:min(3, len(e.Theorems))] {
			fmt.Fprintf(&a, "- Proved: %s.%s\n", strings.TrimSuffix(t.Title, "."), map[bool]string{true: "", false: " Limits: " + t.Limits}[t.Limits == ""])
		}
	}
	check(os.WriteFile(dir+"QUESTIONNAIRE.md", []byte(q.String()), 0o644))
	check(os.WriteFile(dir+"ANSWERS.md", []byte(a.String()), 0o644))
	for _, r := range rules {
		fmt.Println(r.Jurisdiction, r.Name)
	}
}
