package ui

import (
	"context"
	"path"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"

	"github.com/monstercameron/provenue/site/source"
)

func (s *Site) evidence(context.Context) h.Node {
	r := s.Repo
	o, x, out := r.Ordinary(), s.experiment(), s.outside()

	change := []h.Item{
		s.doc(source.Design, r.Section(source.Design, "Question"), "question"),
		h.P(cls("status"), h.Strong(h.T("Status: ")), h.T(x.long)),
		h.H3(h.T("What is compared")), s.doc(source.Design, r.Section(source.Design, "The two arms"), "arms"), s.ruleCounts(),
		s.chapters("The tasks, the judges, the runs and the score", "Tasks", "Judges", "Runs", "Scoring", "Second part: planted update mistakes"),
		s.chapters("Known weaknesses, and changes after the first run", "Known weaknesses", "Changes after the first run")}
	for _, f := range x.results {
		change = append(change, h.H3(h.T("Results")), s.doc(f, r.Text(f), "result"), s.origin(f, ""))
	}
	change = append(change, s.origin(source.Design, ""))
	r.Rests(source.External, "not read `proofs/`, `kernel/` or `tax/`")

	return h.Div(cls("page"),
		h.Div(cls("lead"), s.md("What was measured, how, and what each result does not show. Under each result stands the file it is read from, and the command that repeats it if there is one.")),
		h.Nav(cls("onpage"), h.Aria("label", "On this page"), h.Ul(
			toc("law-change", "When the law changes"), toc("ordinary", "Against ordinary code"), toc("twice", "Rules written twice"), toc("faults", "Planted faults"),
			toc("outside", "Against outside results"), toc("reading", "The reading of the law"), toc("support", "What stands behind the rules"), toc("coverage", "Which taxes are covered"), toc("cost", "Cost"))),

		section("law-change", "When the law changes: the main question", change...),

		section("ordinary", "Against ordinary code",
			s.md("Two agents wrote the same %s functions as ordinary Go code from the same notes on the law. They could not see the proofs or each other. All three were then asked the same questions, %s for each function, half of them close to a limit in the law.",
				words(o.Functions), source.Count(o.Points)),
			s.md("%s functions gave the same answer at every point. %s", capital(words(o.Same)), s.differences(o)),
			s.md("**What this does not show.** All three were written by the same kind of AI model from the same notes, so a misreading shared by all would not appear. The task was also narrow and exactly described."),
			h.Details(h.Summary(h.T("All functions")), raw(tables(s.html(r.Text(source.Differential))))),
			s.origin(source.Differential, r.Command(source.Bench, r.Find(source.Bench, "`(go run ./bench/differential[^`]*)`")))),

		section("twice", "Rules written twice", s.twice()),

		section("faults", "Planted faults",
			s.md("One small fault at a time is put into the code, and then its checks run. A fault counts only if it changes at least one answer that we looked at."),
			s.faultTable(),
			s.md("**These numbers do not rank proofs against tests.** The faults were drawn from different code. The proofs took far longer to write than the tests. And after the first run, theorems were added for the faults that had got through, "+
				"so the later run shows only that these repairs work. The faults are small and of a few kinds; a misread law is not among them."),
			h.H3(h.T("Which faults got through")), s.kindTable(),
			s.md("Theorems speak about a number from the law by its name. So a wrong number in the proved rules is not looked for here but by the script that compares it with its quote:"),
			s.constantTable(),
			s.origin(source.Mutation, r.Command(source.Bench, "python3 bench/mutation/lean.py -j 7 -max 120")+"\n"+r.Command(source.Bench, "python3 bench/mutation/constants.py")+"\n"+r.Command(source.Bench, "python3 bench/mutation/table.py")),
			s.md("The first run is kept in [its own file](repo:%s).", source.MutationOld)),

		section("outside", "Against outside results",
			s.md("The collection has %s cases with an expected amount. %s can be compared with a kernel rule. %s are equal to the cent and %s are within a stated tolerance, mostly for tables printed in whole dollars. "+
				"The source prints only a tax base for %s agreeing rows. The report explains %s differences. In %s rows the two outside calculators disagree.",
				source.Count(out.cases), source.Count(out.compared), source.Count(out.equal), source.Count(out.near), source.Count(out.derived), source.Count(out.differ), source.Count(out.disagree)),
			s.outsideTable(),
			s.outsideCoverage(),
			s.outsideMutation(),
			s.origin(source.Compare, r.Make("compare"))),

		section("reading", "The reading of the law", s.reading()),

		section("support", "What stands behind the rules", s.support()),

		section("coverage", "Which taxes are covered", s.coverage()),

		section("cost", "Cost", s.cost(), s.origin(source.Effort, ""),
			s.md("There is no command for others: the table is counted from the private logs of the agents.")))
}

func toc(id, text string) h.Node { return h.Li(h.A(h.Href("#"+id), h.T(text))) }

// chapters folds sections of the design of the experiment.
func (s *Site) chapters(title string, names ...string) h.Node {
	items := []h.Item{h.Summary(h.T(title))}
	for _, n := range names {
		items = append(items, h.H3(h.T(n)), s.doc(source.Design, s.Repo.Section(source.Design, n), anchor(n)))
	}
	return h.Details(items...)
}

// ruleCounts explains why the design names more rules than the other pages.
func (s *Site) ruleCounts() h.Node {
	all, public := s.Repo.Find(source.Devlog, `(\d+) rules, \d+ of them exported`), s.Repo.Find(source.Devlog, `\d+ rules, (\d+) of them exported`)
	s.Repo.Rests(source.Design, "Keeping all "+all+" rules current")
	return s.md("The design counts %s rules. This site counts the %s that are printed as public Go functions; the others are internal helpers.", all, public)
}

// twice shows the rules that somebody else wrote again from the law.
func (s *Site) twice() h.Node {
	r := s.Repo
	t := r.Table(source.Hard, "", "Rules")
	var rows []h.Item
	total := 0
	for _, row := range t.Rows {
		n := t.Num(row, "Rules")
		total += n
		rows = append(rows, h.Tr(h.Th(h.Attr("scope", "row"), s.line("%s", capital(row[0]))), h.Td(h.T(source.Count(n)))))
	}
	if total != r.Support().Second {
		r.Rests(source.Hard, "one line for each rule in the table of results")
	}
	r.Rests(source.Hard, "They can share a mistake")
	r.Rests(source.Hard, "We chose them after seeing the differences")
	return h.Div(cls("stack"),
		s.md("A theorem cannot notice a wrong reading of the law. So an AI model of another company wrote %s of the hardest rules again, from the law and our list of inputs, without our rules or notes. Whoever gets our inputs can miss the same question. A script picked the rules.", words(total)),
		h.Table(cls("plain"), h.Thead(h.Tr(h.Th(h.Attr("scope", "col"), h.T("Second program against ours")), h.Th(h.Attr("scope", "col"), h.T("Rules")))), h.Tbody(rows...)),
		s.md("The defect was in the name of an input, not in a calculation. Someone who followed it could have been charged far too much, and no theorem could notice that."),
		s.md("**What this does not show.** Both readers are AI models with the same documents, so they can share a mistake. Some inputs that cannot occur were left out after the first comparison had shown differences there; the file lists them."),
		s.origin(source.Hard, r.Command(source.Hard, r.Find(source.Hard, "`(python3 bench/hard20/compare.py \\d+)`"))))
}

// faultTable shows all runs. It draws no bars, because the rows do not compare the methods.
func (s *Site) faultTable() h.Node {
	r := s.Repo
	r.Rests(source.Mutation, "The rows do not compare proofs with tests.")
	r.Rests(source.Devlog, "so the second run only shows that the repairs work")
	first, _ := r.FirstFaults()
	latest, _ := r.Faults()
	var rows []h.Item
	add := func(name string, f source.Faults) {
		rows = append(rows, h.Tr(h.Th(h.Attr("scope", "row"), h.T(name)), h.Td(h.T(source.Count(f.Visible))), h.Td(h.T(source.Count(f.Miss))), h.Td(h.T(f.Share))))
	}
	for _, f := range first {
		if f.Proved {
			add("Proved rules, first run", f)
		}
	}
	for _, f := range latest {
		if f.Proved {
			add("Proved rules, after repairs", f)
		} else {
			add(strings.Replace(f.Code, "Conventional", "Ordinary", 1)+", quick tests", f)
		}
	}
	return h.Table(cls("plain"), h.Thead(h.Tr(h.Th(h.Attr("scope", "col"), h.T("Code and its checks")), h.Th(h.Attr("scope", "col"), h.T("Faults")), h.Th(h.Attr("scope", "col"), h.T("Got through")), h.Th(h.Attr("scope", "col"), h.T("Share")))), h.Tbody(rows...))
}

// kindTable shows for each kind of fault how many got through: the first run for the proved rules, the latest one for the ordinary versions.
func (s *Site) kindTable() h.Node {
	first, firstKinds := s.Repo.FirstFaults()
	latest, kinds := s.Repo.Faults()
	head := []h.Item{h.Th(h.Attr("scope", "col"), h.T("Kind of fault")), h.Th(h.Attr("scope", "col"), h.T("Proved, first run"))}
	for _, f := range latest {
		if !f.Proved {
			head = append(head, h.Th(h.Attr("scope", "col"), h.T(strings.Replace(f.Code, "Conventional version", "Ordinary", 1))))
		}
	}
	cell := func(c string) h.Node {
		m, n, ok := source.FaultCell(c)
		text := source.Count(m) + " of " + source.Count(n)
		switch {
		case !ok:
			return h.Td(h.T("see below"))
		case m > 0:
			return h.Td(h.Strong(h.T(text)))
		}
		return h.Td(h.T(text))
	}
	var rows []h.Item
	for i, k := range kinds {
		row := []h.Item{h.Th(h.Attr("scope", "row"), h.T(k.Name))}
		if i >= len(firstKinds) || firstKinds[i].Name != k.Name || len(first) != len(latest) {
			s.Repo.Rests(source.MutationOld, "the same kinds of fault as "+source.Mutation)
			break
		}
		for j, f := range latest {
			if f.Proved {
				row = append(row, cell(firstKinds[i].Cells[j]))
			}
		}
		for j, f := range latest {
			if !f.Proved {
				row = append(row, cell(k.Cells[j]))
			}
		}
		rows = append(rows, h.Tr(row...))
	}
	return h.Table(cls("plain kinds"), h.Caption(h.T("Faults that got through, of all visible faults of that kind")), h.Thead(h.Tr(head...)), h.Tbody(rows...))
}

// reading shows what an outside reader found in a random sample, with the reviewer's own words for each rule.
func (s *Site) reading() h.Node {
	r := s.Repo
	v := r.Sample()
	line := func(name, kind string, n int) h.Node {
		return h.Li(h.Div(cls("name"), h.T(name)), bar(kind, float64(n)/float64(max(v.Checked, 1))), h.Div(cls("value"), h.Strong(h.T(source.Count(n)+" of "+source.Count(v.Checked)))))
	}
	items := []h.Item{cls("findings")}
	for _, x := range r.Rules() {
		if said := v.Findings[x.Name]; said != "" {
			items = append(items, h.Li(h.A(h.Href(s.url("proofs/rules/"+x.Name+"/")), h.T(x.Title)), h.T(": "), s.note(said)))
		}
	}
	e := r.Entry("Outside review of 40 random rules")
	return h.Div(cls("stack"), s.misread(), s.sample(),
		h.Figure(cls("chart"), h.Figcaption(h.T("Rules in the random sample")), h.Ul(cls("bars"),
			line("Right in the cases that were worked out", "proved", v.Right), line("Wrong in some real case, or described so that it misleads", "wrong", v.Wrong), line("Not settled", "other", v.Unclear))),
		s.md("The sample is small and was drawn before the repairs. Among the rules that then had no other evidence (%s today) the share lay between about %s and %s, with %s confidence. The reviewer named no wrong rate and no wrong rounding; what was wrong is when a rule applies.",
			source.Count(r.Support().Neither), r.In(e, `is about (\d+%) to`), r.In(e, `is about \d+% to (\d+%)`), r.In(e, `The (\d+%) interval`)),
		h.Details(h.Summary(h.T("The problem with each rule, in the words of the reviewer")), h.Ul(items...)),
		s.origin(source.Reading, ""))
}

// support shows how many rules anybody else's work has touched.
func (s *Site) support() h.Node {
	r := s.Repo
	v, all := r.Support(), r.Law().Rules
	r.Rests("research/professional-review/README.md", "Nobody with a tax licence has checked our reading of the law.")
	line := func(name, kind string, n int) h.Node {
		return h.Li(h.Div(cls("name"), h.T(name)), bar(kind, float64(n)/float64(max(all, 1))), h.Div(cls("value"), h.Strong(h.T(source.Count(n)+" of "+source.Count(all)))))
	}
	return h.Div(cls("stack"),
		s.md("Each rule has theorems and quotes. Neither can show that we read the law correctly. For that, somebody else has to look at the same rule."),
		h.Figure(cls("chart"), h.Figcaption(h.T("Rules checked against the work of somebody else. A rule can be in both of the first two lines.")), h.Ul(cls("bars"),
			line("Reached by outside cases", "proved", v.Outside), line("Written a second time from the law", "proved", v.Second), line("Neither", "other", v.Neither))),
		s.md("A case can reach a rule that gives only one step on the way to the amount, and a right total does not prove each step. No tax professional has checked any rule. The random sample above was read by an AI model and is not counted in this chart. [A questionnaire is ready for one](repo:research/professional-review)."),
		s.origin(source.Evidence, r.Make("compare-write")))
}

func (s *Site) constantTable() h.Node {
	t := s.Repo.Table(source.Mutation, "Fault", "Planted", "Caught", "Missed")
	var rows []h.Item
	for _, row := range t.Rows {
		rows = append(rows, h.Tr(h.Th(h.Attr("scope", "row"), h.T(row[0])), h.Td(h.T(source.Count(t.Num(row, "Planted")))), h.Td(h.T(source.Count(t.Num(row, "Missed"))))))
	}
	return h.Table(cls("plain"), h.Caption(h.T("Wrong numbers planted among the numbers from the law")),
		h.Thead(h.Tr(h.Th(h.Attr("scope", "col"), h.T("Mistake")), h.Th(h.Attr("scope", "col"), h.T("Planted")), h.Th(h.Attr("scope", "col"), h.T("Got through")))), h.Tbody(rows...))
}

// origins of the outside cases, in plain words. An unknown one is shown by its own name.
var origins = map[string]string{
	"irs-p15t-percentage":   "IRS withholding tables, by formula",
	"irs-p15t-wage-bracket": "IRS withholding tables, by wage bracket",
	"lexifina-us-coverage":  "Lexifina test questions",
	"official-examples":     "Worked examples in official publications",
	"policyengine-us":       "PolicyEngine, an open calculator",
	"sara":                  "SARA, cases from research on legal reasoning",
	"tax-calculator":        "Tax-Calculator, an open calculator",
}

// outsideResult sums up bench/compare/REPORT.md.
type outsideResult struct{ cases, compared, equal, near, derived, differ, disagree, not int }

func outsideRow(t *source.Table, row []string) outsideResult {
	return outsideResult{t.Num(row, "Cases"), t.Num(row, "Compared"), t.Num(row, "Equal to the cent"), t.Num(row, "Within tolerance"), t.Num(row, "Source prints the tax base only"),
		t.Num(row, "Differ"), t.Num(row, "Sources disagree with each other"), t.Num(row, "Not comparable")}
}

func (s *Site) outside() outsideResult {
	t := s.Repo.Table(source.Compare, "Source", "Cases")
	return outsideRow(t, t.Row("All"))
}

func (s *Site) outsideCoverage() h.Node {
	t := s.Repo.Table(source.Compare, "Coverage", "Rows", "Rules", "Rules with three rows or fewer")
	row := t.Row("Without a rule’s own source or disputed results")
	return s.md("Excluding cases from a rule’s own source document and the disputed calculator results leaves %s rows across %s rules. %s of those rules have three rows or fewer.",
		source.Count(t.Num(row, "Rows")), source.Count(t.Num(row, "Rules")), source.Count(t.Num(row, "Rules with three rows or fewer")))
}

func (s *Site) outsideMutation() h.Node {
	t := s.Repo.Table(source.OutsideMutation, "Comparison", "Noticed")
	k := s.Repo.Table(source.OutsideMutation, "Kind", "Review 012", "Current comparison")
	return s.md("The original comparison noticed %s planted errors, including %s rounding changes and %s changes to inclusive thresholds. With the added cases and the exact-count check, it noticed %s.",
		t.Col(t.Row("Review 012, original tolerances"), "Noticed"),
		k.Col(k.Row("Rounding direction"), "Review 012"),
		k.Col(k.Row("Inclusive threshold"), "Review 012"),
		t.Col(t.Row("Current comparison with the committed exact-count check"), "Noticed"))
}

func (s *Site) outsideTable() h.Node {
	t := s.Repo.Table(source.Compare, "Source", "Cases")
	heads := []string{"Compared", "Equal to the cent", "Within tolerance", "Source prints tax base", "Outside programs disagree", "Differ", "Not comparable"}
	var rows []h.Item
	for _, row := range t.Rows {
		name := strings.Trim(row[0], "* ")
		var first h.Item = h.T("All")
		class := "total"
		if name != "All" {
			class = ""
			label := origins[name]
			if label == "" {
				label = name
			}
			first = h.A(h.Href(s.Repo.Link(path.Join("bench/external", name))), h.T(label))
		}
		x := outsideRow(t, row)
		cells := []h.Item{cls(class), h.Role("row"), h.Th(h.Role("rowheader"), h.Attr("scope", "row"), first)}
		for i, n := range []int{x.compared, x.equal, x.near, x.derived, x.disagree, x.differ, x.not} {
			cells = append(cells, h.Td(h.Role("cell"), h.Data("label", heads[i]), h.T(source.Count(n))))
		}
		rows = append(rows, h.Tr(cells...))
	}
	head := []h.Item{h.Role("row")}
	for _, x := range append([]string{"Where the cases come from"}, heads...) {
		head = append(head, h.Th(h.Role("columnheader"), h.Attr("scope", "col"), h.T(x)))
	}
	return h.Table(cls("plain pairs"), h.Role("table"), h.Thead(h.Role("rowgroup"), h.Tr(head...)), h.Tbody(append([]h.Item{h.Role("rowgroup")}, rows...)...))
}

func (s *Site) coverage() h.Node {
	t := s.Repo.Table(source.Coverage, "Government", "Records", "With proved rules")
	items := []h.Item{cls("bars")}
	records, with := 0, 0
	for _, row := range t.Rows {
		n, w := t.Num(row, "Records"), t.Num(row, "With proved rules")
		records, with = records+n, with+w
		items = append(items, h.Li(h.Div(cls("name"), h.T(row[0])), bar("proved of", float64(w)/float64(max(n, 1))), h.Div(cls("value"), h.Strong(h.T(source.Count(w)+" of "+source.Count(n))))))
	}
	return h.Div(cls("stack"),
		s.md("The research found %s taxes, fees and penalties that can concern a business in Miami-Dade County. For %s of them at least one proved rule computes something. That does not mean that every exception in the law is covered. "+
			"The list gives a reason for each one that is left out.", source.Count(records), source.Count(with)),
		h.Figure(cls("chart"), h.Figcaption(h.T("Taxes, fees and penalties with at least one proved rule")), h.Ul(items...)),
		s.origin(source.Coverage, s.Repo.Make("notes")))
}

func (s *Site) cost() h.Node {
	c := s.Repo.Cost()
	return h.Div(cls("stack"),
		s.md("The first session took %s minutes from the first message to the last measurement. %s AI agents worked on it, many at the same time: %s minutes if their times are added up. They wrote %s tokens. One person directed them. "+
			"This includes the research, the portal, the ordinary versions and the measurements. Later work is not counted here.",
			source.Count(c.Minutes), source.Count(len(c.Agents)), source.Count(c.AgentMinutes), source.Count(c.Tokens)),
		s.md("There are %s lines of Lean behind %s printed lines of formulas and constants in Go. The two ordinary versions of %s functions took their agents up to %s minutes each. "+
			"Neither figure measures the extra work for proofs, because the proved code covers far more taxes and nobody wrote all of them by hand. [What each agent did](page:devlog/#agents)",
			c.LeanLines, c.GoLogic, words(s.Repo.Ordinary().Functions), controlMinutes(c)))
}
