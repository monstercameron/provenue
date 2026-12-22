package ui

import (
	"context"
	"strconv"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/router"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/tax"
)

type rulesData = loaded[api.Empty, api.RuleList]

func loadRules(ctx context.Context, _ *router.Context) (rulesData, error) {
	return load(ctx, api.ListRules, api.Empty{}), nil
}

// matches reports whether every word of the query is somewhere in the rule's texts.
func matches(r api.Rule, query string) bool {
	text := strings.ToLower(strings.Join([]string{r.Name, r.Title, r.Doc, r.Law, r.Category, govTitle(r.Jurisdiction)}, " "))
	for _, word := range strings.Fields(strings.ToLower(query)) {
		if !strings.Contains(text, word) {
			return false
		}
	}
	return true
}

func countMatches(rs []api.Rule, query string) int {
	n := 0
	for _, r := range rs {
		if matches(r, query) {
			n++
		}
	}
	return n
}

func rulesPage(ctx context.Context, _ *router.Context, data rx.Read[rulesData]) h.Node {
	const title, intro = "All rules", "Every number in this portal comes from one of these rules. Open a rule to try it, to read the law behind it and to see what has been proved about it."
	d := data.Peek()
	if d.Problem != nil {
		return page(title, intro, problemNode(ctx, d.Problem))
	}
	query := rx.New("")
	items := []h.Item{stackWide}
	for _, g := range []string{"federal", "florida", "miami-dade", "combined"} {
		var rs []api.Rule
		for _, r := range d.Out.Rules {
			if r.Jurisdiction == g {
				rs = append(rs, r)
			}
		}
		if len(rs) == 0 {
			continue
		}
		list := []h.Item{plainList}
		for _, r := range rs {
			list = append(list, h.Li(ruleRow, h.BindBoolAttr("hidden", func(t *rx.Track) bool { return !matches(r, query.Get(t)) }),
				h.P(term, router.Link(rulePath(r.Name), ruleLink, h.T(r.Title))), h.P(small, h.T(capital(ruleDoc(r))))))
		}
		items = append(items, h.Section(government, h.Data("gov", g), h.BindBoolAttr("hidden", func(t *rx.Track) bool { return countMatches(rs, query.Get(t)) == 0 }),
			h.H2(h2Style, govName, h.T(govTitle(g))), h.Ul(list...)))
	}
	return page(title, intro,
		h.Div(searchBox, kit.SearchField(ctx, kit.SearchFieldOpts{Label: kit.Lit("Find a rule"), Value: query, Clearable: true,
			Placeholder: kit.Lit("For example: payroll, rooms, stamp")}),
			h.P(small, h.Role("status"), h.Text(func(t *rx.Track) string {
				switch n := countMatches(d.Out.Rules, query.Get(t)); n {
				case 0:
					return "No rule contains these words. Try a shorter word."
				case 1:
					return "1 rule"
				default:
					return strconv.Itoa(n) + " rules"
				}
			}))),
		h.Div(items...))
}

// ruleData is everything the page of one rule starts with.
type ruleData struct {
	Why api.ExplainResponse `json:"why"`

	Problem *problem `json:"problem,omitempty"`
}

func loadRule(ctx context.Context, rc *router.Context) (ruleData, error) {
	name := rc.PeekPathValue("name")
	why, err := api.ExplainRule.Call(ctx, api.ExplainRequest{Rule: name})
	if err != nil {
		return ruleData{Problem: explainProblem(ctx, err)}, nil
	}
	return ruleData{Why: why}, nil
}

// exampleArgs are small round numbers in the range of each input, for editing before submission. The first amount is $1,000 and the
// others are as near to zero as the rule allows.
func exampleArgs(ins []api.RuleInput) []int64 {
	args := make([]int64, len(ins))
	money := false
	for i, in := range ins {
		var v int64
		switch in.Unit {
		case "cents":
			if !money {
				v, money = 1_000_00, true
			}
		case "count":
			v = 1
			switch {
			case in.Name == "periods":
				v = int64(tax.Biweekly)
			case strings.HasPrefix(in.Name, "share"): // a business that shares a yearly limit with nobody has all of it
				v = in.Max
			}
		case "rate":
			switch {
			case strings.HasSuffix(in.Name, "Reduction"): // none for Florida in 2026
			case in.Name == "surtaxRate":
				v = 1_000 // Miami-Dade's 1%
			default:
				v = newEmployerRate
			}
		case "fraction":
			v = 1_000_000
		case "mill4":
			v = 10_000
		case "qty", "hundredths":
			v = 100
		}
		args[i] = min(max(v, in.Min), in.Max)
	}
	return args
}

func rulePage(ctx context.Context, _ *router.Context, data rx.Read[ruleData]) h.Node {
	d := data.Peek()
	back := h.P(term, router.Link("/rules", ruleLink, h.T("All rules")))
	if d.Problem != nil {
		return page("Rule not found", "We have no page for this rule.", problemNode(ctx, d.Problem), back)
	}
	r := d.Why.Rule
	c := newCalc(api.EvalRule, loaded[api.EvalRequest, api.EvalResponse]{})
	args := exampleArgs(r.Inputs)
	if r.Name == homeRule && len(args) == len(homeArgs()) {
		args = homeArgs()
	}
	in := newRuleInputs(r, args)
	conds := newConditionList(r.Conditions)
	conds.bind(r, in)
	c.watch(ctx, func(t *rx.Track) {
		in.track(t)
		for _, a := range conds.answers {
			a.Get(t)
		}
	})
	submit := func() {
		args, ok := in.read()
		if answered := conds.read(); ok && answered {
			req := api.Eval(r, args)
			req.Answers = conds.responses()
			c.run(ctx, req, c.reveal)
		}
	}
	result := conds.guard(c.heading, func() h.Node {
		return h.Div(stack, c.status(), h.Key(func(t *rx.Track) int {
			if c.busy.Get(t) {
				return -1
			}
			if c.changed.Get(t) {
				return 0
			}
			return c.last.Get(t).Seq
		}, func(ctx context.Context, seq int) h.Node {
			if seq < 0 {
				return h.P(para, h.T("Working it out…"))
			}
			if seq == 0 {
				return h.P(para, h.T("Choose “Work it out” for your result."))
			}
			a := c.last.Peek()
			if a.Problem != nil {
				return problemNode(ctx, a.Problem)
			}
			items := []h.Item{stack, resultHeading(c.heading, "Result: "+formatResult(a.Out.Unit, a.Out.Value))}
			if a.Out.ConditionStatus == api.ConditionsSatisfied {
				items = append(items, h.P(para, h.T(a.Out.Notice)))
			}
			return h.Div(append(items, argsNode(r, a.In.Args, a.Out))...)
		}))
	})
	return page(r.Title, govTitle(r.Jurisdiction)+": "+ruleDoc(r), back,
		h.Div(columns, c.form("Try this rule", submit, h.H2(h2Style, h.T("Try this rule")), in.node(ctx), conds.node(ctx), submitButton(ctx, "Work it out", c.busy)), result),
		h.H2(h2Style, h.T("The law and the proof")), h.Div(readingWidth, reasons(ctx, d.Why)))
}

// ruleInputs is a form made from the description of a rule.
type ruleInputs struct {
	inputs  []api.RuleInput
	numbers map[int]*numField
	picks   map[int]*choiceField
	flags   map[int]*rx.Signal[bool]
}

func newRuleInputs(r api.Rule, args []int64) *ruleInputs {
	f := &ruleInputs{inputs: r.Inputs, numbers: map[int]*numField{}, picks: map[int]*choiceField{}, flags: map[int]*rx.Signal[bool]{}}
	for i, in := range r.Inputs {
		switch in.Unit {
		case "flag":
			f.flags[i] = rx.New(args[i] != 0)
		case "choice":
			f.picks[i] = newChoiceField(in.Choices, args[i])
		default:
			f.numbers[i] = newNumField(inputUnit(in), args[i], in.Min, in.Max)
		}
	}
	return f
}

// track reads every choice and check box of the form.
func (f *ruleInputs) track(t *rx.Track) {
	for _, p := range f.picks {
		p.pick.Get(t)
	}
	for _, b := range f.flags {
		b.Get(t)
	}
}

func (f *ruleInputs) node(ctx context.Context) h.Node {
	items := []h.Item{formStyle}
	if len(f.inputs) == 0 {
		items = append(items, h.P(para, h.T("This rule takes no input.")))
	}
	for i, in := range f.inputs {
		label := inputLabel(in)
		switch in.Unit {
		case "flag":
			items = append(items, check(ctx, label, "", f.flags[i]))
		case "choice":
			items = append(items, f.picks[i].node(ctx, label, ""))
		default:
			help := "From " + formatInput(in, in.Min) + " to " + formatInput(in, in.Max) + "."
			if hint := unitOf(in.Unit).hint; hint != "" {
				help = hint + " " + help
			}
			items = append(items, f.numbers[i].node(ctx, label, help))
		}
	}
	return h.Div(items...)
}

// read returns the arguments in the order of the rule, or shows what is wrong.
func (f *ruleInputs) read() ([]int64, bool) {
	var fields []*numField
	for i := range f.inputs {
		if n := f.numbers[i]; n != nil {
			fields = append(fields, n)
		}
	}
	if !readAll(fields...) {
		return nil, false
	}
	args := make([]int64, len(f.inputs))
	for i := range f.inputs {
		switch {
		case f.numbers[i] != nil:
			args[i] = f.numbers[i].value()
		case f.picks[i] != nil:
			args[i] = f.picks[i].value()
		case f.flags[i].Peek():
			args[i] = 1
		}
	}
	return args, true
}
