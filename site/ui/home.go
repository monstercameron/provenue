package ui

import (
	"context"
	"fmt"
	"strconv"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"

	"github.com/monstercameron/provenue/site/source"
)

// verdict is the sentence of README.md on which the first page rests. When the project knows more, that sentence changes, the build stops, and the first page
// has to be written again.
const verdict = "Benefit: not shown yet for the main question."

func (s *Site) home(context.Context) h.Node {
	r := s.Repo
	r.Rests(source.Readme, verdict)
	c, law, o, support := r.Cost(), r.Law(), r.Ordinary(), r.Support()
	fixes := r.In(r.Entry("Differential test: 15 functions"), `After (\w+) corrections to the kernel`)
	tokens := fmt.Sprintf("%.1f million", float64(c.Tokens)/1e6)
	wrong, again := r.Entry("A proved rule was wrong"), r.Entry("Twenty hard rules written a second time")
	portal, cent, checker := r.Entry("Portal finished"), r.Entry("One cent too much"), r.Entry("The law checker accepted parts of numbers")

	return h.Div(cls("page split"),
		h.Div(cls("lead"), s.md("We do not know yet. AI agents can now write proofs, so we tried it on the taxes that one business in Miami-Dade County owes to the United States, "+
			"to Florida and to the county. This page says what it cost, what it bought so far, and what went wrong.")),

		h.Section(cls("account"), h.Aria("label", "Cost and benefit so far"),
			h.Div(cls("side"), h.H2(h.T("What the first session cost")), h.Dl(
				entry("From the first message to the last measurement", source.Count(c.Minutes)+" minutes"),
				entry("Working time of "+source.Count(len(c.Agents))+" AI agents, added up", source.Count(c.AgentMinutes)+" minutes"),
				entry("Text they wrote, in tokens (pieces of words)", tokens)),
				h.P(cls("cite"), h.T("This covers everything: research, proofs, the portal and the measurements."))),
			h.Div(cls("side"), h.H2(h.T("What it bought")), h.Dl(
				entry("More accurate than ordinary code on the day it was written", "no"),
				entry("Protection against a misread law", "none"),
				entry("Better at noticing mistakes in the code than strong tests", "no"),
				entry("Fewer mistakes when the law changes", s.experiment().short))),
			h.P(cls("total"), h.Span(h.T("Benefit for the main question")), h.Strong(h.T("not shown yet")))),

		section("reading", "Many proved rules were wrong about the law", s.misread(), s.md("[How the rules were checked](page:evidence/#reading)")),

		section("accuracy", "Ordinary code was as accurate",
			s.md("Two AI agents wrote %s of the tax functions as ordinary Go code with ordinary tests, in about %s minutes each, without seeing the proofs. "+
				"We compared the answers on %s points for each function. %s functions gave the same answer at every point. %s",
				words(o.Functions), controlMinutes(c), source.Count(o.Points), capital(words(o.Same)), s.differences(o)),
			s.md("The proved code needed %s corrections to get there. One was a rule that was wrong although its proof was valid: a proof shows that the code matches "+
				"our reading of the law, not that the reading is right. [The comparison](page:evidence/#ordinary)", fixes)),

		section("law-change", "When the law changes: no benefit seen", s.updated(),
			s.md("%s [The experiment](page:evidence/#law-change)", s.experiment().long)),

		section("faults", "Planted faults: good tests did as well", s.faultSummary(),
			s.md("[Results by kind of fault](page:evidence/#faults)")),

		section("errors", "What went wrong",
			s.md("Apart from the conditions that were left out, these mistakes got far enough to matter. No proof stopped any of them. The first was in a proved rule, the others at its edge: a label, the code that picks the rules, and a script."),
			h.Ul(cls("errors"),
				s.mishap(wrong, "A valid proof of a wrong rule",
					"The rule for the self-employment tax rounded an amount before it compared it with %s, and so charged %s of tax to someone who owes none. "+
						"A theorem even confirmed it. The two agents who wrote ordinary code had read the regulation correctly.",
					"$"+r.In(wrong, `then compared it with \$(\d+)`), "$"+r.In(wrong, `returned \$[\d.]+ and \$([\d.]+) of tax`)),
				s.mishap(again, "A label that asked for the wrong amount",
					"One input of the alternative minimum tax had the name of a line on a tax form. That line already contains an amount that our rule adds again. "+
						"Someone who copied it would have been charged up to %s too much. No theorem can notice a label.", r.In(again, `up to (\$[\d,]+) too much`)),
				s.mishap(portal, "The tax rates of the wrong city",
					"The example café in Miami Beach got the property tax rates of the City of Miami, because a name in a table did not match. Its total was $%s and should have been $%s.",
					r.In(portal, `Business total \$([\d,.]+\d), now`), r.In(portal, `Business total \$[\d,.]+\d, now \$([\d,.]+\d)`)),
				s.mishap(cent, "The right rule for the wrong period",
					"A yearly tax was added up from rounded paychecks. The page showed $%s in place of $%s. Every single number came from a proved rule.",
					r.In(cent, `nine workers was \$([\d.]+\d)`), r.In(cent, `so it must be \$([\d.]+\d)`)),
				s.mishap(checker, "A check that was too easy to pass",
					"The script that compares each number with the words of the law found \"%s\" inside \"%s\". No wrong number had slipped through, but one could have.",
					r.In(checker, `so "([^"]+)" was found inside`), r.In(checker, `was found inside "([^"]+)"`)))),

		section("built", "What was built",
			s.md("%s tax rules written in Lean, a language in which a computer can check proofs. Each is printed as Go code from the same object that the theorems are about. "+
				"%s numbers from the law, each with a quote that a script finds in the saved law. "+
				"%s main theorems with an explanation in plain words. An interface for programs and a small tax portal sit on top.",
				source.Count(law.Rules), source.Count(law.Constants), source.Count(law.Theorems)),
			s.md("The number of rules is not a measure of how well they are supported. For %s of them there is neither an outside result nor a second program to compare with. [What stands behind the rules](page:evidence/#support)",
				source.Count(support.Neither)),
			s.md("[Follow one number from the law to the screen](page:how/#trace) or [read what is proved](page:proofs/).")),

		section("found", "Oddities in the law",
			s.md("The proofs document some cliffs in the law and small breaks in official tables. We noticed most of them while reading and calculating, and proved them afterwards."),
			s.findings(true),
			s.md("[All of them](page:proofs/#findings)")))

}

// misread gives the strongest finding of the project: how often a proved rule was false as a statement about the law.
func (s *Site) misread() h.Node {
	r := s.Repo
	facts := r.Entry("All 322 blind fact lists compared")
	number := func(p, pattern string) int {
		n, err := strconv.Atoi(r.Find(p, pattern))
		if err != nil {
			return 0
		}
		return n
	}
	const first = "research/theorem-checks/round-01.md"
	wrong, drawn := number(first, `(\d+) of \d+ randomly drawn theorems force`), number(first, `\d+ of (\d+) randomly drawn theorems force`)
	each := []string{strconv.Itoa(wrong)}
	for _, p := range r.Glob("research/theorem-checks/round-*.md") {
		if p == first {
			continue
		}
		n := number(p, `\*\*(\d+) false`)
		wrong, drawn, each = wrong+n, drawn+number(p, `Reviewed (?:the )?(\d+) statements`), append(each, strconv.Itoa(n))
	}
	return s.md("**At least %s of %s proved rules gave a wrong amount for some real case, without a warning.** Other AI agents had listed the facts in the law that matter for each rule, without seeing the rule. The comparison found the gaps.\n\n"+
		"Then we drew theorems at random and tried to refute each one with a case from the statute. **%s of %s are false as statements about the law** (round by round: %s). Example: one gives every company of a group the whole tax exemption that the group must share.\n\n"+
		"The proofs of all these theorems are valid. A proof shows that the code does what was written down. In these cases, what was written down was not the law. Nearly always an exception or a condition was missing. The repairs are in progress.",
		r.In(facts, `So at least (\d+) of`), r.In(facts, `So at least \d+ of (\d+) rules`), source.Count(wrong), source.Count(drawn), strings.Join(each, ", "))
}

// sample tells what an outside reader of the law found.
func (s *Site) sample() h.Node {
	r := s.Repo
	r.Rests(source.Readme, "almost always because our rule or its description leaves out a condition")
	r.Rests(source.Readme, "All of these rules have valid proofs.")
	r.Rests(source.Readme, "The 20 rules were changed afterwards; what is still open is listed there.")
	v := r.Sample()
	return s.md("An outside reviewer, also an AI model, drew %s rules at random from those that nothing else had checked, and worked them by hand from the law. **%s were right. %s are wrong or misleading in some real case**, almost always because the rule or its description leaves out a condition. %s could not be settled.\n\n"+
		"All of these rules have valid proofs. A theorem says nothing about a condition that nobody wrote down. These rules were changed afterwards; the review lists what is still open. It says nothing about rules outside its sample.",
		source.Count(v.Checked), source.Count(v.Right), source.Count(v.Wrong), capital(words(v.Unclear)))
}

// updated tells how the law-change experiment came out, in the words that its results allow.
func (s *Site) updated() h.Node {
	r := s.Repo
	r.Rests(source.LawChange, "all ten runs got all 18 functions right, with proofs and with tests.")
	r.Rests(source.LawChange, "all four runs with strong tests got everything right.")
	r.Rests(source.LawChange, "**The failed runs had the tax rules right.**")
	pairs := strings.ToLower(r.Find(source.LawChange, `A pilot of (\w+) pairs names no winner`))
	failed := r.Find(source.LawChange, `the weaker model failed in (\d+) of \d+ counted runs`)
	of := r.Find(source.LawChange, `the weaker model failed in \d+ of (\d+) counted runs`)
	return s.md("Tax law changes every year. This is where proofs should pay off. We let %s pairs of AI agents bring the same functions up to a changed law, one with proofs and one with strong tests.\n\n"+
		"- **The real new law**, mostly new numbers: every run got everything right.\n"+
		"- **An invented act** that changes how taxes are computed: every run with strong tests got everything right. With proofs the stronger model did too, but the weaker one did not finish in %s of %s runs. Its rules were almost all right: one run did not finish its proofs, the other was refused by an overflow check of ours that is too strict.\n\n"+
		"So few pairs name no winner. They do show no sign of the benefit we had hoped for.", pairs, failed, of)
}

// faultSummary gives the shares of missed faults with the reasons why they do not rank the methods.
func (s *Site) faultSummary() h.Node {
	r := s.Repo
	r.Rests(source.Mutation, "The rows do not compare proofs with tests.")
	r.Rests(source.Readme, "On this measure proofs show no advantage over good tests.")
	r.Rests(source.Mutation, "It misses none of the faults in versions A and B that change an answer")
	more := func(pattern string) string { return r.Find(source.Mutation, pattern) }
	first, _ := r.FirstFaults()
	latest, _ := r.Faults()
	proved, _ := split(first)
	_, ordinary := split(latest)
	return s.md("We put one small fault at a time into the code, for example a plus sign in place of a minus sign, and looked whether a check noticed. In the first run the theorems missed %s of the faults that change an answer. "+
		"The quick tests of the two ordinary versions missed %s.\n\n"+
		"Both sides were then improved. The repaired theorems and [a strong set of tests](repo:bench/control/STRONG.md) for the ordinary versions miss **no** planted fault that changes an answer. "+
		"The author of the strong tests had seen the faults that the quick tests missed, as we had for the theorems.\n\n"+
		"A reviewer then tried %s faults of other kinds. %s of them passed the strong tests. The %s that can be written in our rule language all broke the proofs, but so did %s edits that change nothing ([review](repo:research/reviews/004-additions.md)).",
		shares(proved), shares(ordinary), more(`then planted (\d+) faults`), more(`(\d+) passed the strong tests`), more(`the (\d+) that can be written`), more(`so did (\d+ of \d+) harmless`))
}

// entry is a line of the account: a description and a figure.
func entry(what, figure string) h.Node { return h.Div(h.Dt(h.T(what)), h.Dd(h.T(figure))) }

func split(faults []source.Faults) (proved, ordinary []source.Faults) {
	for _, f := range faults {
		if f.Proved {
			proved = append(proved, f)
		} else {
			ordinary = append(ordinary, f)
		}
	}
	return proved, ordinary
}

func shares(faults []source.Faults) string {
	var out []string
	for _, f := range faults {
		out = append(out, f.Share)
	}
	return both(out)
}

// controlMinutes is the time of the slower of the agents who wrote conventional code.
func controlMinutes(c source.Cost) string {
	most := 0
	for _, a := range c.Agents {
		if a.Name == "Control group (conventional code)" {
			most = max(most, a.Minutes)
		}
	}
	return words(most)
}

// differences says in words where a conventional version and the kernel disagree.
func (s *Site) differences(o source.Ordinary) string {
	if len(o.Differ) == 0 {
		return "There was no exception."
	}
	s.Repo.Rests(source.Devlog, "The law gives no rule for that case")
	if len(o.Differ) != 1 || o.Differ[0].Function != "FloridaApportionment" {
		s.Repo.Rests(source.Differential, "only the known difference in FloridaApportionment")
	}
	return "The one exception is a Florida corporation without any sales, property or payroll, on which the law is silent."
}

// mishap is something that went wrong, with the devlog entry that reports it.
func (s *Site) mishap(e source.Entry, title, text string, args ...any) h.Node {
	return h.Li(h.H3(h.T(title)), s.md(text+" [Devlog, entry "+e.Number+"](page:devlog/#entry-"+e.Number+")", args...))
}
