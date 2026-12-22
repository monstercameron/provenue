// Command gen writes freelancer/reasons/reasons.json: the part of explain/explain.json that belongs to the rules behind the lines of the return, and a public
// address for each archived file that the page quotes. Run it from the root of the repository, after explain.json was written:
//
//	go run ./freelancer/gen
//
// It fails, and writes nothing, when a rule has no theorem in explain.json. With -partial it writes what there is and only prints the names of the missing
// rules; that is for work on the page before the rules are finished, and not for publishing.
package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"os"
	"path"
	"regexp"
	"strings"

	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/freelancer/reasons"
	"github.com/monstercameron/provenue/tax/freelancer"
)

func main() {
	partial := flag.Bool("partial", false, "write the file even if rules are missing")
	flag.Parse()
	manifest, err := os.ReadFile("law/MANIFEST.tsv")
	if err != nil {
		log.Fatal(err)
	}
	find := addresses(string(manifest))
	out := reasons.Data{Rules: map[string]explain.Rule{}, Pages: map[string]string{}}
	var unknown []string
	page := func(source string) {
		if url := find(source); url != "" {
			out.Pages[source] = url
		} else if source != "" {
			unknown = append(unknown, source)
		}
	}
	var missing []string
	for _, name := range reasons.Rules {
		r, ok := explain.For(name)
		if !ok || len(r.Theorems) == 0 {
			missing = append(missing, name)
			continue
		}
		out.Rules[name] = r
		for _, p := range reasons.Passages(name) {
			page(p.Source)
		}
		for _, c := range r.Constants {
			page(c.Source)
		}
	}
	for _, q := range freelancer.Questions() {
		page(q.Source)
	}
	// A refusal because of the amounts can quote other files. These calculations go through the known limits: no profit, low income, high income
	// and a SEP contribution that is too large.
	no := map[string]bool{}
	for _, q := range freelancer.Questions() {
		no[q.ID] = false
	}
	for _, receipts := range []int64{0, 10_000_00, 90_000_00, 300_000_00, 600_000_00, 5_000_000_00} {
		for _, r := range freelancer.Run(freelancer.Request{TaxYear: freelancer.TaxYear, GrossReceipts: receipts, Answers: no}).Refusals {
			page(r.Source)
		}
	}
	for _, r := range freelancer.Run(freelancer.Request{TaxYear: freelancer.TaxYear, GrossReceipts: 90_000_00, SepContribution: 80_000_00, Answers: no}).Refusals {
		page(r.Source)
	}
	if len(missing) > 0 {
		text := "explain/explain.json has no theorem for: " + strings.Join(missing, ", ") + ". Renew it, or correct the list in freelancer/reasons/reasons.go."
		if !*partial {
			log.Fatal(text)
		}
		log.Print(text)
	}
	for _, s := range unknown {
		log.Printf("no public address for %s; the page links to the archived copy", s)
	}
	b, err := json.Marshal(out)
	if err != nil {
		log.Fatal(err)
	}
	if err := os.WriteFile("freelancer/reasons/reasons.json", append(b, '\n'), 0o644); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("%d of %d rules, %d addresses, %d bytes\n", len(out.Rules), len(reasons.Rules), len(out.Pages), len(b))
}

var section = regexp.MustCompile(`^federal/usc/sections(29)?/s([0-9]+[A-Za-z]*(?:-[0-9]+)?)\.txt$`)

// addresses returns a function that finds the public address of an archived file. Quoted text files were extracted from an archived PDF or page, so files are
// also matched without their extension. Single sections of the United States Code come from one archive of a whole title; the same site shows each as a page.
// The same matching writes web/ui/sources_gen.go.
func addresses(manifest string) func(string) string {
	exact, stems := map[string]string{}, map[string]string{}
	for line := range strings.Lines(manifest) {
		if f := strings.Split(strings.TrimSpace(line), "\t"); len(f) >= 6 && f[0] == "OK" {
			exact[f[1]], stems[stem(f[1])] = f[5], f[5]
		}
	}
	return func(source string) string {
		if m := section.FindStringSubmatch(source); m != nil {
			title := "26"
			if m[1] != "" {
				title = m[1]
			}
			return "https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title" + title + "-section" + m[2] + "&num=0&edition=prelim"
		}
		if url := exact[source]; url != "" {
			return url
		}
		return stems[stem(source)]
	}
}

func stem(p string) string {
	base := path.Base(p)
	for _, ext := range []string{".raw.txt", ".txt", ".pdf", ".doc", ".html", ".htm", ".xlsx", ".xml"} {
		if s, ok := strings.CutSuffix(base, ext); ok {
			base = s
			break
		}
	}
	return strings.TrimSuffix(path.Dir(p), "/txt") + "/" + strings.TrimSuffix(base, "-table")
}
