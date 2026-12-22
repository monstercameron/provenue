package source

import (
	"encoding/json"
	"fmt"
	"regexp"
	"strconv"
	"strings"
	"time"
)

// The files the results come from.
const (
	Readme          = "README.md"
	Effort          = "devlog/EFFORT.md"
	Devlog          = "devlog/DEVLOG.md"
	Mutation        = "bench/mutation/RESULTS.md"
	MutationOld     = "bench/mutation/RESULTS-first-run.md"
	Compare         = "bench/compare/REPORT.md"
	OutsideMutation = "bench/mutation/OUTSIDE.md"
	Differential    = "bench/differential/RESULTS.md"
	Bench           = "bench/README.md"
	External        = "bench/external/README.md"
	Design          = "bench/update2027/DESIGN.md"
	LawChange       = "bench/update2027/RESULTS.md"
	Hard            = "bench/hard20/README.md"
	Evidence        = "research/EVIDENCE.md"
	Reading         = "research/reviews/003-reading-of-the-law.md"
	Coverage        = "research/COVERAGE.md"
	Strategy        = "proofs/STRATEGY.md"
	Notes           = "proofs/PROOF_NOTES.md"
	Explain         = "explain/explain.json"
	Params          = "kernel/testdata/params.json"
	Conditions      = "kernel/testdata/conditions.json"
	Manifest        = "law/MANIFEST.tsv"
	Report          = "docs/REPORT.md"
)

// Command returns a command that a file of the repository gives for a result. The words must stand in that file, so a renamed command stops the build.
func (r *Repo) Command(p, words string) string {
	r.Rests(p, words)
	return words
}

// Make returns "make target" for a target that the Makefile has.
func (r *Repo) Make(target string) string {
	if !regexp.MustCompile(`(?m)^` + regexp.QuoteMeta(target) + `:`).MatchString(r.Text("Makefile")) {
		r.problem("Makefile: has no target %q", target)
	}
	return "make " + target
}

// Cost is what the work took.
type Cost struct {
	Agents []Agent
	// Minutes is the time from start to end; AgentMinutes adds up the working time of all agents.
	Minutes, AgentMinutes int
	Tokens                int
	LeanLines, GoLogic    string
}

// Agent is one line of the table of agents.
type Agent struct {
	Name       string
	Start, End string
	// From and To are minutes after midnight of the first day.
	From, To        int
	Minutes, Tokens int
}

// Cost reads devlog/EFFORT.md.
func (r *Repo) Cost() Cost {
	t := r.Table(Effort, "Agent", "Start", "End")
	var c Cost
	for _, row := range t.Rows {
		name := strings.Trim(row[0], "* ")
		if name == "Sum" {
			c.Tokens, c.AgentMinutes = t.Num(row, "Tokens written"), t.Num(row, "Minutes")
			continue
		}
		a := Agent{Name: name, Start: t.Col(row, "Start"), End: t.Col(row, "End"), Minutes: t.Num(row, "Minutes"), Tokens: t.Num(row, "Tokens written")}
		a.From, a.To = r.clock(a.Start), r.clock(a.End)
		if a.To < a.From {
			a.To += 24 * 60
		}
		c.Agents = append(c.Agents, a)
	}
	if c.Tokens == 0 {
		r.problem("%s: the table of agents has no sum", Effort)
	}
	c.Minutes, _ = strconv.Atoi(r.Find(Effort, `From first message to the last measurement: (\d+) minutes`))
	c.GoLogic = r.Find(Effort, `it is ([\d,]+) lines of formulas and constants`)
	c.LeanLines = r.Find(Effort, `against ([\d,]+) lines of Lean`)
	return c
}

func (r *Repo) clock(s string) int {
	t, err := time.Parse("15:04", s)
	if err != nil {
		r.problem("%s: %q is not a time", Effort, s)
	}
	return t.Hour()*60 + t.Minute()
}

// Faults is one line of a planted-fault table. Visible faults change at least one answer.
type Faults struct {
	Code, Check   string
	Proved        bool
	Visible, Miss int
	Share         string
}

// FaultKind counts missed and visible faults of one kind, in the order of the lines of Faults.
type FaultKind struct {
	Name  string
	Cells []string
}

// Faults reads the two tables of the latest run of the planted faults.
func (r *Repo) Faults() (lines []Faults, kinds []FaultKind) { return r.faults(Mutation, "Visible") }

// FirstFaults reads the first run. Its table called the visible faults "real". For the proved rules it is the only measurement: afterwards theorems were added
// for the faults that it found.
func (r *Repo) FirstFaults() (lines []Faults, kinds []FaultKind) {
	return r.faults(MutationOld, "Real")
}

func (r *Repo) faults(file, visible string) (lines []Faults, kinds []FaultKind) {
	t := r.Table(file, "Code", "Faults planted")
	for _, row := range t.Rows {
		code, check, _ := strings.Cut(row[0], ":")
		lines = append(lines, Faults{Code: code, Check: strings.TrimSpace(check), Proved: strings.HasPrefix(code, "Proved"),
			Visible: t.Num(row, visible), Miss: t.Num(row, "Missed"), Share: t.Col(row, "Missed, share")})
	}
	k := r.Table(file, "Fault", "Proved rules")
	if len(k.Head) != len(lines)+1 {
		r.problem("%s: the table by kind of fault and the first table do not have the same columns", file)
	}
	for _, row := range k.Rows {
		kinds = append(kinds, FaultKind{row[0], row[1:]})
	}
	return lines, kinds
}

// FaultCell reads "16 / 190".
func FaultCell(s string) (miss, visible int, ok bool) {
	n, err := fmt.Sscanf(s, "%d / %d", &miss, &visible)
	return miss, visible, n == 2 && err == nil
}

// Ordinary summarises the comparison with conventional code.
type Ordinary struct {
	Functions, Same int
	Points          int
	// Differ names the functions on which a version differs, and Where says which version.
	Differ []Difference
}

// Difference is one function on which a conventional version and the kernel do not agree.
type Difference struct {
	Function, Version string
	Points            int
}

// Ordinary reads bench/differential/RESULTS.md.
func (r *Repo) Ordinary() Ordinary {
	t := r.Table(Differential, "Function", "Points")
	var o Ordinary
	for _, row := range t.Rows {
		o.Functions++
		o.Points = t.Num(row, "Points")
		same := true
		for _, team := range []string{"A", "B"} {
			if n := t.Num(row, "Differs from team "+team); n > 0 {
				same = false
				o.Differ = append(o.Differ, Difference{row[0], team, n})
			}
		}
		if same {
			o.Same++
		}
	}
	return o
}

// Law describes the rules and constants.
type Law struct{ Rules, Constants, Theorems int }

// Law counts the rules, the constants and the headline theorems.
func (r *Repo) Law() Law {
	r.CheckComparisonScope()
	var ps []json.RawMessage
	if err := json.Unmarshal([]byte(r.Text(Params)), &ps); err != nil {
		r.problem("%s: %v", Params, err)
	}
	l := Law{Rules: len(r.Rules()), Constants: len(ps), Theorems: len(r.Theorems())}
	if said := r.Find(Notes, `([\d,]+) shipped rules`); said != Count(l.Rules) {
		r.problem("%s: says %s shipped rules, but the kernel has %d; run `make generate notes`", Notes, said, l.Rules)
	}
	var cs []struct{ Rule string }
	if err := json.Unmarshal([]byte(r.Text(Conditions)), &cs); err != nil {
		r.problem("%s: %v", Conditions, err)
	}
	conditions, bare := 0, map[string]bool{}
	for _, c := range cs {
		// The questions of the freelancer's return are told apart in the README.
		if c.Rule != "FreelancerReturn" {
			conditions, bare[c.Rule] = conditions+1, true
		}
	}
	r.Rests(Readme, fmt.Sprintf("%s tax rules, %s legal constants and %s conditions", Count(l.Rules), Count(l.Constants), Count(conditions)))
	r.Rests("proofs/PROCESS.md", fmt.Sprintf("%s conditions with passages on %d of %d rules", Count(conditions), len(bare), l.Rules))
	r.Rests(Readme, fmt.Sprintf("%d rules have no condition yet", l.Rules-len(bare)))
	r.Rests(Readme, fmt.Sprintf("For %s rules there is neither an outside result nor a second reading", r.Find(Evidence, `\| \*\*All\*\* \| \d+ \| \d+ \| \d+ \| \d+ \| (\d+) \|`)))
	if said := r.Find(Notes, `([\d,]+) headline theorems`); said != Count(l.Theorems) {
		r.problem("%s: says %s headline theorems, but the site found %d in it", Notes, said, l.Theorems)
	}
	return l
}

// LawRead is the day of the last download in the archive of the law, in words. The README has to say the same day.
func (r *Repo) LawRead() string {
	last := ""
	for line := range strings.Lines(r.Text(Manifest)) {
		if f := strings.Split(line, "\t"); f[0] == "OK" {
			last = max(last, f[4][:10])
		}
	}
	t, err := time.Parse(time.DateOnly, last)
	if err != nil {
		r.problem("%s: no day of download: %v", Manifest, err)
	}
	day := t.Format("January 2, 2006")
	r.Rests(Readme, "The law is the law as downloaded on "+day)
	return day
}

// Support counts what stands behind the rules apart from their theorems.
type Support struct {
	// Rate, Table and Compound count the shapes of the rules.
	Rate, Table, Compound int
	// Outside rules are reached by outside cases, Second ones were written again from the law by somebody else, and Neither has neither.
	Outside, Second, Neither int
}

// Support reads research/EVIDENCE.md.
func (r *Repo) Support() Support {
	t := r.Table(Evidence, "Shape", "Rules")
	all := t.Row("All")
	return Support{Rate: t.Num(t.Row("rate"), "Rules"), Table: t.Num(t.Row("table"), "Rules"), Compound: t.Num(t.Row("compound"), "Rules"),
		Outside: t.Num(all, "reached by outside cases"), Second: t.Num(all, "second specification from the law"), Neither: t.Num(all, "none of the last two")}
}

// Sample is the outside review of rules drawn at random from those that nothing else had checked.
type Sample struct {
	Checked, Right, Wrong, Unclear int
	// Findings gives the reviewer's sentence for each rule with a problem.
	Findings map[string]string
}

var (
	finding  = regexp.MustCompile(`(?m)^\d+\. \*\*(.+?)\*\*`)
	ruleName = regexp.MustCompile(`[A-Z]\w+`)
)

// Sample reads the review of the reading of the law.
func (r *Repo) Sample() Sample {
	n := func(what string) int {
		v, _ := strconv.Atoi(r.Find(Reading, what))
		return v
	}
	s := Sample{Checked: n(`(\d+) rules checked`), Right: n(`(\d+) right on the cases and stated conditions`), Wrong: n(`(\d+) wrong as calculated or described`), Unclear: n(`(\d+) unclear\.`),
		Findings: map[string]string{}}
	rules := map[string]bool{}
	for _, x := range r.Rules() {
		rules[x.Name] = true
	}
	for _, m := range finding.FindAllStringSubmatch(r.Section(Reading, "Findings in the sample, in order of severity"), -1) {
		for _, w := range ruleName.FindAllString(m[1], -1) {
			if rules[w] {
				s.Findings[w] = m[1]
			}
		}
	}
	if s.Right+s.Wrong+s.Unclear != s.Checked || len(s.Findings) != s.Wrong {
		r.problem("%s: %d right, %d wrong and %d unclear rules do not fit %d checked ones and %d named ones", Reading, s.Right, s.Wrong, s.Unclear, s.Checked, len(s.Findings))
	}
	return s
}

// Judged counts the theorems of one round of checks against the law, and those that the reviewer found false.
func (r *Repo) Judged(p string) (wrong, drawn int) {
	var round []struct{ Theorem, Verdict string }
	if err := json.Unmarshal([]byte(r.Text(p)), &round); err != nil {
		r.problem("%s: %v", p, err)
	}
	for _, t := range round {
		if t.Verdict == "false" {
			wrong++
		}
	}
	if len(round) == 0 {
		r.problem("%s: no theorem was judged", p)
	}
	return wrong, len(round)
}

// CheckComparisonScope ties the comparison figures in the README scope paragraph to the report.
func (r *Repo) CheckComparisonScope() {
	table := r.Table(Compare, "Source", "Cases")
	all := table.Row("All")
	coverage := r.Table(Compare, "Coverage", "Rows", "Rules", "Rules with three rows or fewer")
	outside := coverage.Row("Without a rule’s own source or disputed results")
	mutations := r.Table(OutsideMutation, "Comparison", "Noticed")
	differences := r.Table(Compare, "Case", "Rule", "Expected", "Kernel")
	number := func(t *Table, row []string, col string) string { return Count(t.Num(row, col)) }
	clauses := []string{
		fmt.Sprintf("We compared %s rows across %s rules", number(table, all, "Compared"), number(coverage, coverage.Row("All comparisons"), "Rules")),
		fmt.Sprintf("%s IRS withholding table rows", Count(table.Num(table.Row("irs-p15t-wage-bracket"), "Compared")+table.Num(table.Row("irs-p15t-percentage"), "Compared"))),
		fmt.Sprintf("%s rows are equal to the cent", number(table, all, "Equal to the cent")),
		fmt.Sprintf("Excluding rows from a rule’s own source and %s disputed calculator rows leaves %s rows across %s rules, %s with three rows or fewer.",
			number(table, all, "Sources disagree with each other"), number(coverage, outside, "Rows"), number(coverage, outside, "Rules"), number(coverage, outside, "Rules with three rows or fewer")),
		fmt.Sprintf("Among undisputed rows, %s rows differ", number(table, all, "Differ")),
		fmt.Sprintf("The county’s printed total differs by $%s and Lexifina’s total for special-rate sales differs by $%s",
			differences.Col(differences.Row("mdc-example-total"), "Difference (absolute)"),
			differences.Col(differences.Row("lx-C01006"), "Difference (absolute)")),
		fmt.Sprintf("The current comparison noticed %s planted errors", mutations.Col(mutations.Row("Current comparison with the committed exact-count check"), "Noticed")),
	}
	scope := r.find(Readme, flat(r.Text(Readme)), `\*\*Scope\.\*\* (.*?) ## Try it`)
	for _, clause := range clauses {
		if !strings.Contains(scope, clause) {
			r.problem("%s: scope must say %q to match the comparison results", Readme, clause)
		}
	}
}
