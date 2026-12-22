package ui

import (
	"context"
	"fmt"
	"strconv"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"

	"github.com/monstercameron/provenue/site/source"
	"github.com/monstercameron/provenue/tax"
)

func (s *Site) how(context.Context) h.Node {
	return h.Div(cls("page"),
		h.Div(cls("lead"), s.md("A number in a law becomes a number on a screen in six steps. Between the steps something checks the work, but not everywhere, and not every kind of mistake.")),
		section("steps", "From the law to a number", s.chain()),
		section("trace", "One number, all the way",
			s.md("The same six steps for one real rule: the Social Security tax taken out of a paycheck. Every piece below is copied from the repository when this page is built."), s.trace()),
		section("mistakes", "What stops a mistake, and what does not",
			s.md("Each line is one kind of mistake, moving from the left to the page that a reader sees. It ends at the check that stops it. A dashed line means that the check stops only some of them."), s.barriers()),
		section("checks", "How the results are checked",
			s.md("Three comparisons put the proved code beside the work of others. Agreement is evidence and not proof. The ordinary versions were written by the same kind of AI model from the same research notes, so a "+
				"misreading shared by all of them would not show."), s.lanes(),
			s.md("[All results, with files and commands](page:evidence/)")),
		section("change", "What happens when the law changes",
			s.md("This is the case for which proofs should be worth their cost, so we measured it in a small pilot and saw no such benefit. Each step says what has to happen, and what follows if someone gets it wrong."), s.lawChange(),
			s.md("[The pilot and its results](page:evidence/#law-change)")),
		section("trust", "What must be trusted", s.md("The proofs rest on these parts. If one of them is wrong, a proof can be valid and the number still wrong."), s.doc(source.Strategy, s.Repo.Section(source.Strategy, "What is trusted"), "trust"),
			h.H3(h.T("What the project does not decide")), s.doc(source.Strategy, s.Repo.Section(source.Strategy, "What is not covered"), "covered")))
}

// chain is the short form of the six steps: a folder of the repository for each, and the check that leads to the next one.
func (s *Site) chain() h.Node {
	steps := []struct{ folder, name, what, check, kind string }{
		{"law", "Law", "The statute, regulation or official table, saved with its address and a checksum.", "A script finds every quoted passage in the saved file again.", "stopped"},
		{"research", "Notes", "One record for each tax: rate, trigger, rounding, exceptions.", "No machine check. Someone has to read the law correctly here.", "through"},
		{"proofs", "Rule and proof", "Each number with its quote, the rule in Lean, and statements about the rule.", "Lean checks every proof, for all allowed inputs.", "stopped"},
		{"kernel", "Go code", "Printed from the proved rule. Nobody types a tax formula in Go.", "A test reads the printed code back and compares it with the rule.", "stopped"},
		{"tax", "Business year", "Chooses which rules apply to a paycheck, a sale or a year, and adds up. Six plans in Lean decide it; ordinary code reads the request and shows the lines.", "Lean checks the plans. Ordinary tests check the code around them.", "partly"},
		{"web", "Page", "Shows the amount, the words of the law and what is proved.", "", ""},
	}
	items := []h.Item{cls("chain")}
	for _, st := range steps {
		li := []h.Item{h.Div(cls("step"), h.H3(h.T(st.name)), h.P(h.T(st.what)), h.P(cls("where"), h.A(h.Href(s.Repo.Link(st.folder)), h.T(st.folder+"/"))))}
		if st.check != "" {
			li = append(li, h.Div(cls("check"), h.Data("kind", st.kind), h.P(h.T(st.check))))
		}
		items = append(items, h.Li(li...))
	}
	return h.Ol(items...)
}

const (
	payroll    = "proofs/TaxKernel/Federal/Payroll.lean"
	exampleOf  = "web/ui/home.go" // the example of the portal's first page is traced here
	generated  = "kernel/federal_gen.go"
	rateName   = "ssRateEmployee"
	exactProof = "ssEmployee_correct"
)

// trace follows the example of the portal's first page through the files.
func (s *Site) trace() h.Node {
	r := s.Repo
	rule := r.Rule(r.Find(exampleOf, `const homeRule = "(\w+)"`))
	wages, before := s.cents(`args := \[\]int64\{([\d_]+), [\d_]+\}`), s.cents(`args := \[\]int64\{[\d_]+, ([\d_]+)\}`)
	amount, err := rule.Eval(wages, before)
	if err != nil {
		r.Rests(exampleOf, "arguments in the range of "+rule.Name+": "+err.Error())
	}
	items := []h.Item{cls("trace")}
	add := func(title, text string, body ...h.Item) {
		items = append(items, h.Li(append([]h.Item{h.H3(h.T(title)), s.md("%s", text)}, body...)...))
	}
	for _, c := range rule.Why.Constants {
		if c.Name == rateName {
			add("The words of the law", "The rate stands in the statute. The other number of this rule, the yearly limit, comes from a notice of the Social Security Administration.", s.quote(c.Quote, c.Cite, s.sourceLinks(c.Source)...))
		}
	}
	add("A number that carries its quote", "In Lean the rate is not only a number. It keeps the form in which the law prints it, the place and the exact words. A script checks that the words are in the saved file and that the number follows from them. "+
		"Rates are whole numbers for each hundred thousand, so there are no decimal fractions.",
		s.code(payroll, "def "+rateName, r.Lean(payroll, "def "+rateName+" ")))
	add("The rule", "The rule takes the wages of this paycheck and the wages already paid this year. Only the part below the yearly limit is taxed.",
		s.code(payroll, "def cappedBody", r.Lean(payroll, "def cappedBody ")), s.code(payroll, "def ssEmployee ", r.Lean(payroll, "def ssEmployee ")))
	for _, t := range r.Theorems() {
		if t.Name == exactProof {
			add("What is proved", "This statement holds for every paycheck that meets its conditions, not only for tested ones. In plain words: "+t.Says,
				s.code(t.File, "theorem "+t.Name, strings.TrimSpace(t.Lean)))
		}
	}
	inner := strings.ToLower(rule.Name[:1]) + rule.Name[1:]
	add("The printed Go code", "Lean prints this function from the rule. The public function around it refuses input outside the range for which the proof holds.", s.code(generated, "func "+inner, r.Go(generated, inner)))
	add("The amount on the screen", fmt.Sprintf("The employee earned %s before and is now paid %s. The program behind this page has just called the function with these two amounts.", money(before), money(wages)),
		h.Div(cls("ledger"), h.P(cls("total"), h.Span(h.T(rule.Title)), h.Strong(h.T(money(amount))))), s.md("[Everything about this rule](page:proofs/rules/%s/)", rule.Name))
	return h.Ol(items...)
}

func money(cents int64) string { return tax.Money(cents).String() }

// cents reads an amount written in Go, such as 2_000_00.
func (s *Site) cents(pattern string) int64 {
	text := s.Repo.Find(exampleOf, pattern)
	n, err := strconv.ParseInt(strings.ReplaceAll(text, "_", ""), 10, 64)
	if err != nil {
		s.Repo.Rests(exampleOf, "an amount instead of "+text)
	}
	return n
}

// sourceLinks leads to the public page of an archived file and to the saved copy.
func (s *Site) sourceLinks(file string) []h.Item {
	var out []h.Item
	if u := s.sources[file]; u != "" {
		out = append(out, h.A(h.Href(u), h.T("Public source")), h.T(" "))
	}
	return append(out, h.A(h.Href(s.Repo.Link("law/"+file)), h.T("Saved copy")))
}

// gates are the checks between a mistake and the page, in the order in which a mistake meets them.
var gates = []string{"Quotes", "Proofs", "Printing", "Outside checks"}

// mistake is one kind of mistake. Gate is the check that stops it, counted from zero, or none. Part means that the check stops only some.
type mistake struct {
	title, note string
	gate        int
	part        bool
	outcome     string
}

const none = -1

// barriers draws how far each kind of mistake gets.
func (s *Site) barriers() h.Node {
	r := s.Repo
	k := r.Table(source.Mutation, "Fault", "Planted", "Caught", "Missed")
	missed := func(row string) string {
		return source.Count(k.Num(k.Row(row), "Missed")) + " of " + source.Count(k.Num(k.Row(row), "Planted"))
	}
	r.Rests(source.Mutation, "where the quote alone cannot say which column is meant")
	_, kinds := r.FirstFaults()
	var wrongRate string
	miss, visible := 0, 0
	for _, f := range kinds {
		m, n, ok := source.FaultCell(f.Cells[0])
		switch {
		case f.Name == "wrong constant":
			wrongRate = fmt.Sprintf("%s of %s", source.Count(m), source.Count(n))
		case ok:
			miss, visible = miss+m, visible+n
		}
	}
	sample := r.Sample()
	support, again := r.Support(), r.Entry("Twenty hard rules written a second time")
	list := []mistake{
		{"A number is mistyped", fmt.Sprintf("The number no longer matches its quote. Planted numbers with two digits swapped: %s got through.", missed("digits swapped")), 0, false, "Stopped by the quote check"},
		{"The number is taken from the wrong row or column", fmt.Sprintf("Some quotes are table lines with several numbers, and then the words fit the wrong one as well. Planted: %s got through.", missed("wrong row")), 0, true, "Partly stopped by the quote check"},
		{"The formula is wrong: a sign, an order, a limit, the rounding", fmt.Sprintf("Planted: %s of %s got past the theorems in the first run.", source.Count(miss), source.Count(visible)), 1, false, "Stopped by the proofs, with rare exceptions"},
		{"A rule uses the rate of another tax", fmt.Sprintf("Many simple taxes share one theorem, which is true for any rate. Planted: %s got past the theorems in the first run. Theorems with worked amounts were added afterwards.", wrongRate), 1, true, "Partly stopped by the proofs"},
		{"A calculation gets too large for the computer", "Lean checks for every rule that no allowed input overflows or divides by zero.", 1, false, "Stopped by the proofs"},
		{"The Go code is printed differently from the rule", "The printer itself is not proved. A test reads its output back and compares it piece by piece.", 2, false, "Stopped by the printing check"},
		{"The law is misread", fmt.Sprintf("This happens often: %s of %s rules in a random sample had left out a condition or described it badly. The proof is valid all the same. Only someone else's work can show it. Outside cases reach %s of %s rules, and %s were written a second time.",
			source.Count(sample.Wrong), source.Count(sample.Checked), source.Count(support.Outside), source.Count(r.Law().Rules), source.Count(support.Second)), 3, true, "Partly stopped by outside checks"},
		{"A label asks for the wrong amount", fmt.Sprintf("This happened, and could have cost a user up to %s. It was seen because someone else had written the same rule. No theorem can notice a label.", r.In(again, `up to (\$[\d,]+) too much`)), 3, true, "Partly stopped by outside checks"},
		{"The right rule is used for the wrong city or period", "This happened. It was seen by reading a finished page.", none, false, "Nothing stops it"},
		{"Everyone misreads the law in the same way", "The kernel, the ordinary versions and the outside programs can agree and be wrong.", none, false, "Nothing stops it"},
		{"The facts are wrong", "Whether a worker is an employee or an item is exempt is an input. The program believes the answer.", none, false, "Nothing stops it"},
	}
	width := 1 / float64(len(gates)+1)
	at := func(i int) string { return percent(width * (float64(i) + 0.5)) }
	head := []h.Item{cls("gates"), h.Aria("hidden", "true")}
	for _, g := range gates {
		head = append(head, h.Span(h.T(g)))
	}
	rows := []h.Item{cls("rows")}
	for _, m := range list {
		kind, end := "stopped", ""
		if m.gate != none {
			end = at(m.gate)
		}
		switch {
		case m.gate == none:
			kind, end = "through", "100%"
		case m.part:
			kind = "partly"
		}
		svg := []h.Item{h.Aria("hidden", "true"), h.Attr("width", "100%"), h.Attr("height", "28")}
		for i := range gates {
			svg = append(svg, h.Elem("line", cls("gate"), h.Attr("x1", at(i)), h.Attr("x2", at(i)), h.Attr("y1", "0"), h.Attr("y2", "28")))
		}
		if m.part {
			svg = append(svg, h.Elem("line", cls("rest"), h.Attr("x1", end), h.Attr("x2", "100%"), h.Attr("y1", "14"), h.Attr("y2", "14")))
		}
		svg = append(svg, h.Elem("line", cls("way"), h.Attr("x1", "0"), h.Attr("x2", end), h.Attr("y1", "14"), h.Attr("y2", "14")))
		if m.gate != none {
			svg = append(svg, h.Elem("circle", h.Attr("cx", end), h.Attr("cy", "14"), h.Attr("r", "6")))
		}
		rows = append(rows, h.Li(h.Data("kind", kind), h.Div(cls("what"), h.H3(h.T(m.title)), h.P(h.T(m.note))),
			h.Div(cls("way"), h.Svg(svg...), h.P(cls("outcome"), h.T(m.outcome)))))
	}
	return h.Div(cls("barriers"), h.Div(cls("track-head"), h.Div(head...), h.P(h.Aria("hidden", "true"), h.T("Page"))), h.Ul(rows...))
}

// lanes shows the three comparisons as input, question and outcome.
func (s *Site) lanes() h.Node {
	r := s.Repo
	x, o, t := s.outside(), r.Ordinary(), r.Table(source.Hard, "", "Rules")
	hard := func(row string) string { return words(t.Num(t.Row(row), "Rules")) }
	r.Rests(source.Strategy, "collected by an agent that reports not having read our code")
	list := []struct{ from, middle, result string }{
		{fmt.Sprintf("%s cases from others: tables of the tax authority, official worked examples and two open calculators, collected by an agent that reports not having read our code.", source.Count(x.cases)),
			"Does the proved code give the same amount?",
			fmt.Sprintf("Of %s that can be compared, %s are equal to the cent and %s lie within a stated tolerance, mostly the rounding of a table printed in whole dollars. In %s rows the outside programs disagree. %s rows differ.",
				source.Count(x.compared), source.Count(x.equal), source.Count(x.near), source.Count(x.disagree), source.Count(x.differ))},
		{fmt.Sprintf("Two ordinary versions of %s functions, written by agents that could not see the proofs or each other.", source.Count(o.Functions)),
			fmt.Sprintf("Same answer on %s points for each function?", source.Count(o.Points)),
			fmt.Sprintf("%s of %s functions agree at every point. %s", source.Count(o.Same), source.Count(o.Functions), s.differences(o))},
		{fmt.Sprintf("%s of the hardest rules, written again from the law by an AI model of another company, without our rules or notes.", capital(words(r.Support().Second))),
			"Does the second program give the same amount?",
			fmt.Sprintf("%s agree at every point. In %s of the others our own text had asked for the wrong amount. Our calculation was wrong in %s.", capital(hard("same result at every point")), hard("our description of an input was ambiguous (**a defect of ours, fixed**)"), strings.Replace(hard("wrong calculation in the kernel"), "no", "none", 1))},
	}
	items := []h.Item{cls("lanes")}
	for _, l := range list {
		items = append(items, h.Li(h.P(cls("from"), h.T(l.from)), h.P(cls("middle"), h.T(l.middle)), h.P(cls("result"), h.T(l.result))))
	}
	return h.Ol(items...)
}

// lawChange sets what has to happen beside what happens if it goes wrong.
func (s *Site) lawChange() h.Node {
	s.Repo.Rests(source.Design, "the 2026 value left in place")
	s.Repo.Rests(source.Devlog, `The step "the committed kernel is exactly what the proofs print" caught it.`)
	steps := []struct {
		kind, do, wrong string
	}{
		{"through", "Someone learns that the law changed and saves the new document.", "Nothing notices a change that nobody looked for."},
		{"through", "The number in Lean and its quote are replaced.", "If the old number stays, its old quote is still genuine, so the quote check is satisfied."},
		{"stopped", "The new number is compared with the new quote.", "A mistyped number stops the build."},
		{"partly", "Lean checks every theorem again. Theorems that name an amount have to be stated again.", "A wrong structure can break a theorem. But the person who misread the law may write the same mistake into the theorem."},
		{"stopped", "The Go code is printed again.", "If this is forgotten, the public build stops. That has happened once."},
		{"partly", fmt.Sprintf("Outside cases for the new year are run when they have been collected. The report has %s comparable cases for %s.", s.Repo.Find(source.Compare, `Comparable cases dated \d+: (\d+)\.`), s.Repo.Find(source.Compare, `Comparable cases dated (\d+):`)), "A case can expose a misreading if it reaches the part of the rule that was misread."},
		{"through", "The business layer picks the rules of the right year.", "No proof covers this step."},
	}
	items := []h.Item{cls("change")}
	for _, st := range steps {
		items = append(items, h.Li(h.Data("kind", st.kind), h.P(cls("do"), h.T(st.do)), h.P(cls("wrong"), h.Strong(h.T("If it goes wrong: ")), h.T(st.wrong))))
	}
	return h.Ol(items...)
}
