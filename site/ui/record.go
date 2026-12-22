package ui

import (
	"context"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"

	"github.com/monstercameron/provenue/site/source"
)

// demo frames the two demos, which other parts of the repository build.
func (s *Site) demo(context.Context) h.Node {
	items := []h.Item{cls("page")}
	if s.Built["freelancer"] {
		items = append(items, s.freelancer())
	}
	if s.Built["demo"] {
		items = append(items, section("company", "Run a company for three months",
			s.md("Run an invented company from October to December: hire, set a price, buy a van, pay the property tax. Before each decision the software asks the tax rules of this project, then recommends, warns or refuses. Every amount can show the words of the law and the statement that was proved."),
			h.P(cls("go"), h.A(cls("button"), h.Href(s.url("demo/")), h.T("Run the company"))),
			s.md("It runs in your browser. This site only hands out files, so there is no server that could receive what you do."),
			s.md("The tax rules are proved. The code that chooses which rule to ask, and what follows from the answer, is ordinary tested code. [All mistakes found while building the demo](repo:research/notes-demo.md) were in that part, and no proof could have caught them."),
			s.picture("demo/screenshots/property-tax-desktop-dark.png", "The month of November in dark colours, with the decision about the property tax open.", "November: pay the property tax now, later or in parts?")))
	} else {
		items = append(items, h.P(cls("status"), h.T("The demo is not part of this build of the site. Until it is, you can run the portal on your own computer.")))
	}
	items = append(items, section("look", "The tax portal",
		s.md("The portal is a second program, for one business year or one paycheck. It answers one question about every amount: why this number?"),
		s.picture("web/screenshots/why-this-number.png", "The page for one paycheck. A panel beside it shows two passages of the law and two proved statements for the Social Security tax.", "The answer to “Why this number?” for the Social Security tax of one paycheck."),
		s.picture("web/screenshots/business-year.png", "The result page for one business year, with the taxes grouped by government.", "All taxes of an invented business for one year.")),
		section("limits", "Before you use a number",
			s.md("Do not file or pay from it. The demo is part of a research project, and no tax professional has reviewed it. The amounts depend on the answers you give: the program does not check whether a worker is an employee or an item is exempt.")),
		section("run", "Run the portal yourself", s.md("You need the tools pinned in [mise.toml](repo:mise.toml) and the [source code](%s).", source.GitHub),
			h.Pre(h.Attr("tabindex", "0"), h.Code(h.T(s.Repo.Command(source.Readme, "mise install")+"\n"+s.Repo.Command(source.Readme, s.Repo.Find(source.Readme, `(make portal && bin/provenue -addr \S+)`)))))))
	return h.Div(items...)
}

// freelancer introduces the narrow engine: one kind of taxpayer, row by row, or a refusal.
func (s *Site) freelancer() h.Node {
	r := s.Repo
	const checks = "bench/return/README.md"
	r.Rests(checks, "No tax professional has reviewed the engine.")
	lines, compared := r.Find(checks, `all ([\d,]+) equal`), r.Find(checks, `([\d,]+) returns calculated`)
	return section("freelancer", "A freelancer's federal return",
		h.Div(cls("lead"), s.md("Type five amounts and answer some questions. You get the calculation row by row, with the place on the form and, where a tax rule stands behind a row, the words of the law and what is proved. The program refuses the cases that it asks about and does not cover. A case that no question asks about can still get a wrong amount.")),
		h.P(cls("go"), h.A(cls("button"), h.Href(s.url("freelancer/")), h.T("Work out a return"))),
		s.md("It covers one kind of person: a single US freelancer under sixty-five with one profitable business and nothing else that changes the tax. "+
			"On %s returns all %s compared amounts agreed with a calculator that another AI model wrote from the tax forms alone, and nothing contradicted two open-source tax programs or the printed Tax Table ([how it was checked](repo:bench/return/README.md)). "+
			"**This is a demo of an engine. Do not use it for a real return:** no tax professional has reviewed it.", compared, lines),
		s.picture("freelancer/screenshots/result-desktop-light.png", "The page with five amounts and the questions on the left, and the lines of the return on the right. The line for the net profit is open and shows the two amounts it uses.", "Every row opens and shows where its amount comes from."))
}

func (s *Site) picture(file, alt, caption string) h.Node {
	return h.Figure(cls("picture"), h.Img(h.Src(s.media(file)), h.Alt(alt), h.Attr("loading", "lazy"), h.Attr("decoding", "async")), h.Figcaption(h.T(caption)))
}

// kinds of devlog entries in plain words.
var entryKinds = map[string]string{"PHASE": "Start or end", "DECISION": "Decision", "FINDING": "Finding", "PROBLEM": "Problem", "RESULT": "Result"}

func (s *Site) devlog(context.Context) h.Node {
	entries := s.Repo.Entries()
	count := map[string]int{}
	list := []h.Item{h.ID("entries"), cls("timeline")}
	day := ""
	for _, e := range entries {
		count[e.Type]++
		if d := e.At.Format("January 2, 2006"); d != day {
			day = d
			list = append(list, h.Li(cls("day"), h.H3(h.T(d))))
		}
		kind := entryKinds[e.Type]
		if kind == "" {
			kind = capital(strings.ToLower(e.Type))
		}
		list = append(list, h.Li(h.ID("entry-"+e.Number), h.Data("item", ""), h.Data("kind", e.Type), h.Time(h.Attr("datetime", e.At.Format("2006-01-02T15:04:05")), h.T(e.At.Format("15:04"))),
			h.Details(h.Summary(h.Span(cls("kind"), h.T(kind)), h.T(" "), h.Span(h.T(e.Title))), s.doc(source.Devlog, strings.TrimSpace(e.Body), "e"+e.Number))))
	}
	filter := []h.Item{cls("filter"), h.Data("filter", "entries"), h.Attr("hidden", ""), h.Role("group"), h.Aria("label", "Show only"),
		h.Button(h.Type("button"), h.Data("kind", ""), h.Aria("pressed", "true"), h.T("Everything"))}
	for _, k := range []string{"PROBLEM", "DECISION", "FINDING", "RESULT"} {
		if count[k] > 0 {
			filter = append(filter, h.Button(h.Type("button"), h.Data("kind", k), h.Aria("pressed", "false"), h.T(entryKinds[k]+"s "+source.Count(count[k]))))
		}
	}
	c := s.Repo.Cost()
	return h.Div(cls("page"),
		h.Div(cls("lead"), s.md("The project keeps a diary that is never rewritten. A wrong entry stays, and a later one corrects it. %s of %s entries report a problem.", source.Count(count["PROBLEM"]), source.Count(len(entries)))),
		section("agents", "Who worked when",
			s.md("%s AI agents did the work, directed by one person through short messages. The lead agent gave each of the others a narrow task. Together they wrote %s tokens.", source.Count(len(c.Agents)), source.Count(c.Tokens)),
			s.gantt(c, entries), s.origin(source.Effort, "")),
		section("reviews", "Reviews",
			s.md("Reviewers who did not write the work try to refute it. Every point gets an answer: accepted, rejected with evidence, or open. [%s so far, with all answers](page:devlog/reviews/)", capital(words(len(s.reviewFiles()))))),
		section("log", "The diary", h.Div(filter...), h.Ol(list...), s.origin(source.Devlog, "")))
}

// gantt draws the working time of each agent on one time axis, with a mark for each problem in the devlog.
func (s *Site) gantt(c source.Cost, entries []source.Entry) h.Node {
	if len(c.Agents) == 0 || len(entries) == 0 {
		return h.None()
	}
	const step = 30
	first, last := c.Agents[0].From, c.Agents[0].To
	for _, a := range c.Agents {
		first, last = min(first, a.From), max(last, a.To)
	}
	day := entries[0].At.Format("2006-01-02")
	var problems []int
	for _, e := range entries {
		if e.At.Format("2006-01-02") == day {
			at := e.At.Hour()*60 + e.At.Minute()
			last = max(last, at)
			if e.Type == "PROBLEM" {
				problems = append(problems, at)
			}
		}
	}
	first, last = first/step*step, (last+step-1)/step*step
	x := func(m int) string { return percent(float64(m-first) / float64(last-first)) }
	grid := func(height string, labels bool) []h.Item {
		out := []h.Item{h.Aria("hidden", "true"), h.Attr("width", "100%"), h.Attr("height", height)}
		for m := first; m <= last; m += step {
			out = append(out, h.Elem("line", cls("grid"), h.Attr("x1", x(m)), h.Attr("x2", x(m)), h.Attr("y1", "0"), h.Attr("y2", "100%")))
			if labels && m%60 == 0 {
				place := "middle"
				if m == first {
					place = "start"
				} else if m == last {
					place = "end"
				}
				out = append(out, h.Elem("text", h.Attr("x", x(m)), h.Attr("y", "14"), h.Attr("text-anchor", place), h.T(clock(m))))
			}
		}
		return out
	}
	items := []h.Item{cls("gantt"), h.Li(cls("axis"), h.Div(cls("name"), h.T("Time of day")), h.Svg(grid("20", true)...))}
	marks := grid("20", false)
	for _, m := range problems {
		marks = append(marks, h.Elem("circle", cls("problem"), h.Attr("cx", x(m)), h.Attr("cy", "10"), h.Attr("r", "5")))
	}
	items = append(items, h.Li(h.Div(cls("name"), h.T("Problems in the diary"), h.Span(h.T(source.Count(len(problems))))), h.Svg(marks...)))
	for i, a := range c.Agents {
		class := "work"
		if i == 0 {
			class = "work lead-agent"
		}
		items = append(items, h.Li(h.Div(cls("name"), h.T(a.Name), h.Span(h.T(source.Count(a.Minutes)+" min"))),
			h.Svg(append(grid("20", false), h.SVGRect(cls(class), h.Attr("x", x(a.From)), h.Attr("width", percent(float64(max(a.To-a.From, 1))/float64(last-first))), h.Attr("y", "4"), h.Attr("height", "12"), h.Attr("rx", "3")))...)))
	}
	return h.Figure(cls("chart"), h.Figcaption(h.T("Working time of each agent on the first day. Red marks are problems reported in the diary.")), h.Ul(items...))
}

func clock(m int) string {
	two := func(n int) string {
		if n < 10 {
			return "0" + source.Count(n)
		}
		return source.Count(n)
	}
	return two(m/60%24) + ":" + two(m%60)
}

func (s *Site) reviewFiles() []string {
	return s.Repo.Glob("research/reviews/[0-9]*.md")
}

func (s *Site) reviews(context.Context) h.Node {
	files := s.reviewFiles()
	if len(files) == 0 {
		s.Repo.Text("research/reviews/001-owner.md") // reports that it is missing
	}
	items := []h.Item{cls("page"), h.P(cls("back"), h.A(h.Href(s.url("devlog/")), h.T("Devlog and effort"))),
		h.Div(cls("lead"), s.md("A reviewer who did not write the work gets the repository and the earlier reviews, and tries to refute it. The lead has to answer every point in the same file. Rejecting a point without evidence is not allowed. The answers stand beside the points, or in a table at the end of a review."))}
	for _, f := range files {
		name := strings.TrimSuffix(f[strings.LastIndex(f, "/")+1:], ".md")
		items = append(items, h.Section(cls("review"), s.doc(f, s.Repo.Text(f), name), s.origin(f, "")))
	}
	return h.Div(items...)
}

// report shows docs/REPORT.md as soon as it exists.
func (s *Site) report(context.Context) h.Node {
	if !s.Repo.Has(source.Report) {
		return h.Div(cls("page"), h.Div(cls("lead"), s.md("The report will say what proofs cost and what they bought here, with the method, all results and what speaks against them. "+
			"%s", s.experiment().long)), s.md("Until then, read [the evidence so far](page:evidence/)."))
	}
	return h.Div(cls("page"), s.doc(source.Report, s.Repo.Text(source.Report), ""), s.origin(source.Report, ""))
}
