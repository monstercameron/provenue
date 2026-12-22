package ui

import (
	"context"
	"strconv"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"

	"github.com/monstercameron/provenue/kernel"
	"github.com/monstercameron/provenue/site/source"
)

func (s *Site) proofs(context.Context) h.Node {
	law, support := s.Repo.Law(), s.Repo.Support()
	s.Repo.Rests(source.Evidence, "For **rate** and **table** rules it says little more than the rule itself")
	s.Repo.Rests("research/reviews/001-owner.md", "For the simple shapes the theorem adds overflow safety, the exact rounding and little else.")
	return h.Div(cls("page"),
		h.Div(cls("lead"), s.md("A proof compares a program with a statement. It cannot compare a program with the law, because the law is English. So “proved” here always means: proved to follow our written reading of the law.")),
		h.Ul(cls("doors"),
			h.Li(h.A(h.Href(s.url("proofs/theorems/")), h.T("All theorems")), h.P(h.T(source.Count(law.Theorems)+" statements in plain words, with the law, the reason and the limits. You can search them."))),
			h.Li(h.A(h.Href(s.url("proofs/rules/")), h.T("All rules")), h.P(h.T(source.Count(law.Rules)+" tax rules, each with the words of the law it rests on and what is proved about it. You can search them.")))),
		section("findings", "Findings in the law",
			s.md("Cliffs, contradictions and small breaks in official tables. We noticed most of them while reading and calculating, and proved them afterwards. They are facts about our reading of the law, not advice."),
			s.findings(false)),
		section("weak", "How much a theorem says",
			s.md("The number of theorems says little. Of %s rules, %s are an amount times a rate and %s take a rate from a table. For those the theorem adds that nothing overflows and how the last cent is rounded, and not much more. "+
				"The theorems worth reading are about edges, about sums over a year, and about two official documents that have to agree. "+
				"[What stands behind the rules](page:evidence/#support), [the review that raised this](page:devlog/reviews/)", source.Count(law.Rules), source.Count(support.Rate), source.Count(support.Table))),
		section("kinds", "Which properties were chosen", s.doc(source.Strategy, s.Repo.Section(source.Strategy, "Why these properties"), "kinds"), s.origin(source.Strategy, s.Repo.Make("notes"))))
}

// found are the devlog entries that list findings in the law, with the line before the list, and the words that pick the ones for the first page.
var found = []struct {
	entry, after string
	picks        []string
}{
	{"What the rule writers found while proving", "Law and official documents that disagree or mislead:", []string{"A late Florida corporate return", "Florida's instalment plan"}},
	{"federal special-case rules merged", "Found by the author while proving:", []string{"A household worker paid"}},
}

// findings lists oddities of the law, in the words of the devlog.
func (s *Site) findings(few bool) h.Node {
	var out []h.Node
	items := []h.Item{cls("findings")}
	for _, f := range found {
		e := s.Repo.Entry(f.entry)
		bullets := s.Repo.Bullets(e, f.after)
		if few {
			var picked []string
			for _, p := range f.picks {
				for _, b := range bullets {
					if strings.HasPrefix(b, p) {
						picked = append(picked, b)
					}
				}
			}
			if len(picked) != len(f.picks) {
				s.Repo.Rests(source.Devlog, "the findings that start with "+both(f.picks))
			}
			bullets = picked
		}
		for _, b := range bullets {
			items = append(items, h.Li(s.note(b)))
		}
		if !few {
			out = append(out, h.Ul(items...), s.md("From the [devlog, entry %s](page:devlog/#entry-%s).", e.Number, e.Number))
			items = []h.Item{cls("findings")}
		}
	}
	if few {
		return h.Ul(items...)
	}
	return h.Div(all(cls("stack"), out)...)
}

// search is a field that filters the list with the given id. Without JavaScript it stays hidden and the whole list is shown.
func search(list, label, example string) h.Node {
	return h.Div(cls("search"), h.Data("search", list), h.Attr("hidden", ""),
		h.Label(h.Attr("for", list+"-query"), h.T(label)), h.Input(h.ID(list+"-query"), h.Type("search"), h.Attr("autocomplete", "off"), h.Attr("aria-describedby", list+"-hint")),
		h.P(h.ID(list+"-hint"), h.T(example)), h.P(cls("count"), h.Role("status")))
}

func anchor(title string) string {
	return strings.Trim(strings.Map(func(r rune) rune {
		switch {
		case r >= 'a' && r <= 'z':
			return r
		case r == ' ' || r == '-':
			return '-'
		}
		return -1
	}, strings.ToLower(title)), "-")
}

func (s *Site) theorems(context.Context) h.Node {
	ts := s.Repo.Theorems()
	list := []h.Item{h.ID("theorems"), cls("groups")}
	var group []h.Item
	last := ""
	flush := func() {
		if last != "" {
			list = append(list, h.Section(h.Data("group", ""), h.H2(h.ID("group-"+anchor(last)), s.note(last)), h.Ul(append([]h.Item{cls("items")}, group...)...)))
		}
		group = nil
	}
	for _, t := range ts {
		if t.Group != last {
			flush()
			last = t.Group
		}
		more := []h.Item{h.Summary(h.T("Reason, limits and formal statement")), h.Dl(cls("parts"), part("Why this property", s.note(t.Why)), h.WhenItem(t.Limits != "", part("What it leaves open", s.note(t.Limits)))),
			s.code(t.File, "theorem "+t.Name, strings.TrimSpace(t.Lean))}
		group = append(group, h.Li(h.Data("item", ""), h.ID(t.ID), h.H3(s.note(t.Title)), h.P(s.note(capital(t.Says))), h.P(cls("cite"), h.T("Law: "), s.note(t.Law)), h.Details(more...)))
	}
	flush()
	return h.Div(cls("page"),
		h.Div(cls("lead"), s.md("%s statements that Lean has checked for all inputs that meet their conditions. Each says what it means, which law it formalises, why it was chosen, and what it does not show.", source.Count(len(ts)))),
		s.md("Many are short and simple. [How much a theorem says](page:proofs/#weak)"),
		search("theorems", "Search the theorems", "For example: sales tax, rounding, cliff, late"), h.Div(list...), s.origin(source.Notes, s.Repo.Make("proofs")))
}

func part(title string, body h.Node) h.Node { return h.Div(h.Dt(h.T(title)), h.Dd(body)) }

// governments in the order of the kernel.
var governments = []struct{ id, name string }{
	{"federal", "United States"}, {"florida", "State of Florida"}, {"miami-dade", "Miami-Dade County"}, {"combined", "Several governments together"},
}

func (s *Site) rules(context.Context) h.Node {
	rs := s.Repo.Rules()
	list := []h.Item{h.ID("rules"), cls("groups")}
	shown := 0
	for _, g := range governments {
		items := []h.Item{cls("items")}
		for _, r := range rs {
			if r.Jurisdiction == g.id {
				shown++
				items = append(items, h.Li(h.Data("item", ""), h.H3(h.A(h.Href(s.url("proofs/rules/"+r.Name+"/")), h.T(r.Title))), h.P(h.T(capital(r.Doc))), h.P(cls("cite"), h.T("Law: "+r.Law))))
			}
		}
		if len(items) > 1 {
			list = append(list, h.Section(h.Data("group", ""), h.Data("gov", g.id), h.H2(h.ID("group-"+g.id), h.T(g.name)), h.Ul(items...)))
		}
	}
	if shown != len(rs) {
		s.Repo.Rests("kernel/registry_gen.go", "only the governments that the site knows")
	}
	return h.Div(cls("page"),
		h.Div(cls("lead"), s.md("%s rules, each printed as a Go function from the same object that the theorems are about. Open one to read the words of the law behind it.", source.Count(len(rs)))),
		search("rules", "Search the rules", "For example: payroll, hotel, stamp, penalty"), h.Div(list...), s.origin("kernel/registry_gen.go", s.Repo.Make("generate")))
}

// rulePage describes one rule. The problem is what an outside review found, if anything.
func (s *Site) rulePage(r source.Rule, problem string) Page {
	return Page{"proofs/rules/" + r.Name + "/", r.Title, capital(shorten(r.Doc)), func(context.Context) h.Node {
		gov := r.Jurisdiction
		for _, g := range governments {
			if g.id == gov {
				gov = g.name
			}
		}
		laws := []h.Item{cls("sources")}
		for _, c := range r.Why.Constants {
			laws = append(laws, h.Li(h.H3(h.T(c.Shown)), s.quote(c.Quote, c.Cite+".", s.sourceLinks(c.Source)...)))
		}
		proved := []h.Item{cls("items")}
		for _, t := range r.Why.Theorems {
			proved = append(proved, h.Li(h.H3(s.note(t.Title)), h.P(s.note(capital(t.Says))),
				h.Dl(cls("parts"), part("Why this property", s.note(capital(t.Why))), h.WhenItem(t.Limits != "", part("What it leaves open", s.note(capital(t.Limits))))),
				h.P(cls("cite"), h.T("Theorem "), h.Code(h.T(t.Name)), h.T(" in "), h.A(h.Href(s.Repo.Link(t.File)), h.T(t.File)))))
		}
		inputs := []h.Item{cls("inputs")}
		for _, in := range r.Inputs {
			inputs = append(inputs, h.Li(h.T(in.Doc)))
		}
		body := []h.Item{cls("page"), h.P(cls("back"), h.A(h.Href(s.url("proofs/rules/")), h.T("All rules"))),
			h.Div(cls("lead"), h.P(h.T(gov+": "+r.Doc))), h.P(cls("cite"), h.T("Legal basis: "+r.Law))}
		if problem != "" {
			body = append(body, h.P(cls("status"), h.Strong(h.T("An outside review found a problem with this rule. ")), h.T("The finding was: "), s.note(problem), h.T(" "), h.A(h.Href(s.Repo.Link(source.Reading)), h.T("Review, with the case and what we changed"))))
		}
		body = append(body, section("marks", "Which checks this rule has passed", s.marks(r.Name)))
		if len(r.Inputs) > 0 {
			body = append(body, section("inputs", "What the rule needs to know", h.Ul(inputs...)))
		}
		if len(r.Conditions) > 0 {
			conditions := []h.Item{cls("inputs")}
			for _, c := range r.Conditions {
				conditions = append(conditions, h.Li(h.WhenItem(c.Branch != nil, h.P(cls("cite"), h.T(branch(r.Rule, c.Branch)))), h.P(h.T(c.Text)), h.Blockquote(h.T("“"+c.Quote+"”")), h.P(cls("cite"), h.T(c.Cite))))
			}
			body = append(body, section("conditions", "Only if all of this is true", s.md("The rule does not test these conditions, and no theorem speaks about them. They are the exclusions that we have found so far. The law may have more."), h.Ul(conditions...)))
		} else {
			body = append(body, section("conditions", "Conditions", s.md("None are recorded for this rule. That does not mean that the law has none.")))
		}
		if len(r.Why.Constants) > 0 {
			body = append(body, section("law", "The numbers and the words of the law", h.Ul(laws...)))
		}
		body = append(body, section("proved", "What is proved", s.md("These statements hold for all inputs that meet their conditions, not only for examples. They cannot show that the law was read correctly or that no condition is missing. [How often that happens](page:evidence/#reading)"), h.Ul(proved...)),
			s.origin(source.Explain, s.Repo.Make("notes")))
		return h.Div(body...)
	}}
}

// marks shows the five marks of a rule from research/EVIDENCE.md. They are separate facts, and none of them means that the rule is the law.
func (s *Site) marks(name string) h.Node {
	r := s.Repo
	t := r.Table(source.Evidence, "Rule", "Shape")
	row := t.Row("`" + name + "`")
	var rows []h.Item
	for _, m := range []struct{ mark, means string }{
		{"Go matches the rule", "The printed Go computes the rule in Lean."},
		{"Answer fixed", "A theorem allows one answer only. We wrote both sides, so it finds a wrong step and not a misread law."},
		{"Independently specified", "That answer comes from an author who saw only the law."},
		{"Checked against official results", "An amount in an official calculation agrees. Rows of a table used to write the rule do not count."},
		{"Professionally reviewed", "A tax professional has judged cases."},
	} {
		answer := "No"
		if strings.HasPrefix(t.Col(row, m.mark), "yes") {
			answer = "Yes"
		}
		rows = append(rows, h.Tr(h.Th(h.Attr("scope", "row"), h.T(m.mark)), h.Td(h.Strong(h.T(answer))), h.Td(h.T(m.means))))
	}
	items := []h.Item{cls("stack"), h.Table(cls("plain"), h.Thead(h.Tr(h.Th(h.Attr("scope", "col"), h.T("Mark")), h.Th(h.Attr("scope", "col"), h.T("Passed")), h.Th(h.Attr("scope", "col"), h.T("What it means")))), h.Tbody(rows...))}
	if open := t.Col(row, "Open leads"); strings.Contains(open, "wrong") {
		items = append(items, h.P(cls("status"), h.Strong(h.T("A known doubt. ")), h.T("Someone who read the law without seeing this rule named a case in which it may give a wrong amount. It is not repaired yet.")))
	}
	if !strings.HasPrefix(t.Col(row, "Answer fixed"), "yes") {
		items = append(items, s.md("**No theorem fixes the answer**, because we know a case in which this rule and the law differ, or in which the law names no amount. [The case](repo:research/notes-fixing.md)"))
	}
	return h.Div(append(items, s.md("“Proved” does not mean “correct”. [What the marks mean](repo:proofs/PROCESS.md), [all rules](repo:research/EVIDENCE.md)"))...)
}

// shorten cuts a text for a page description at the end of a word.
func shorten(t string) string {
	const most = 155
	if len(t) <= most {
		return t
	}
	return strings.TrimRight(t[:strings.LastIndex(t[:most], " ")], " ,;:") + "…"
}

// branch says for which answers a condition counts.
func branch(r kernel.Rule, b *kernel.Branch) string {
	if b == nil {
		return ""
	}
	for _, in := range r.Inputs {
		if in.Name != b.Input {
			continue
		}
		var values []string
		for _, v := range b.Values {
			switch o := in.Options(); {
			case int(v) < len(o):
				values = append(values, "“"+strings.TrimSpace(o[v])+"”")
			case in.Unit == "flag":
				values = append(values, map[int64]string{0: "no", 1: "yes"}[v])
			default:
				values = append(values, strconv.FormatInt(v, 10))
			}
		}
		return "Counts only if the answer to “" + in.Doc + "” is " + strings.Join(values, " or ") + ":"
	}
	return "Counts only for some values of " + b.Input + ":"
}
