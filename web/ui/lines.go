package ui

import (
	"context"
	"slices"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"

	"github.com/monstercameron/provenue/tax"
)

// ledgerItem is a label with a figure at the end of the row. A total has the bookkeeper's rules above and below.
func ledgerItem(label, figureText string, total bool) h.Node {
	var mark, words h.Item
	if total {
		mark = h.Data("total", "true")
	}
	if !strings.ContainsAny(figureText, "0123456789") {
		words = h.Data("words", "true")
	}
	return h.Div(ledgerRow, mark, h.Dt(term, h.T(label)), h.Dd(figure, words, h.T(figureText)))
}

// mainItem is the one figure of an answer that the reader came for.
func mainItem(label string, amount tax.Money) h.Node {
	return h.Div(ledgerRow, h.Data("total", "true"), h.Data("main", "true"), h.Dt(term, h.T(label)), h.Dd(figure, h.T(amount.String())))
}

// lineNode is one tax: what it is called, how much, where it is reported, and the way to its proof. info is the first words of the second row.
func lineNode(ctx context.Context, l tax.Line, info string) h.Node {
	estimate := ""
	if l.Estimate {
		estimate = "Estimate"
	}
	for _, part := range []string{estimate, l.Form, l.Due} {
		if part != "" {
			if info != "" {
				info += " · "
			}
			info += part
		}
	}
	items := []h.Item{taxLine, h.Span(taxName, h.T(l.Name)), h.Span(figure, h.T(l.Amount.String()))}
	if info != "" {
		items = append(items, h.P(taxInfo, h.T(info)))
	}
	if l.Note != "" {
		items = append(items, h.P(taxInfo, h.T(l.Note)))
	}
	return h.Li(append(items, h.Span(taxWhy, rx.MustUse(ctx, whyKey).link(l)))...)
}

// linesNode lists taxes in the order given.
func linesNode(ctx context.Context, ls []tax.Line, info func(tax.Line) string) h.Node {
	items := []h.Item{plainList}
	for _, l := range ls {
		items = append(items, lineNode(ctx, l, info(l)))
	}
	return h.Ul(items...)
}

// linesOf keeps the lines that satisfy keep.
func linesOf(ls []tax.Line, keep func(tax.Line) bool) []tax.Line {
	var out []tax.Line
	for _, l := range ls {
		if keep(l) {
			out = append(out, l)
		}
	}
	return out
}

// openGroup is a set of taxes and the unchecked facts on which all of them rest.
type openGroup struct {
	taxes string
	facts []tax.OpenCondition
}

// openGroups puts the unchecked facts under the taxes that they can change, each tax with its amount, in the order of the lines. Lines of one name are added up.
func openGroups(ls []tax.Line, open []tax.OpenCondition) []openGroup {
	type group struct {
		openGroup
		lines []int
	}
	var groups []group
	for _, o := range open {
		var names, labels []string
		var on []int
		for i, l := range ls {
			if !slices.Contains(o.Rules, l.Rule) || slices.Contains(names, l.Name) {
				continue
			}
			var sum tax.Money
			for _, same := range ls {
				if same.Name == l.Name && slices.Contains(o.Rules, same.Rule) {
					sum += same.Amount
				}
			}
			names, labels, on = append(names, l.Name), append(labels, l.Name+" "+sum.String()), append(on, i)
		}
		at := slices.IndexFunc(groups, func(g group) bool { return slices.Equal(g.lines, on) })
		if at < 0 {
			at = len(groups)
			groups = append(groups, group{openGroup{taxes: strings.Join(labels, "; ")}, on})
		}
		groups[at].facts = append(groups[at].facts, o)
	}
	slices.SortStableFunc(groups, func(a, b group) int { return slices.Compare(a.lines, b.lines) })
	var out []openGroup
	for _, g := range groups {
		out = append(out, g.openGroup)
	}
	return out
}

// openNode lists the facts that nobody checked, under the taxes that rest on them.
func openNode(ls []tax.Line, open []tax.OpenCondition) h.Node {
	if len(open) == 0 {
		return h.None()
	}
	items := []h.Item{stack, h.H3(h2Style, h.T("What we did not check")),
		h.P(small, h.T("We did not ask you about these facts. Each heading names a tax and the amount we give. If a fact below it is not true for you, that amount can be wrong."))}
	for _, g := range openGroups(ls, open) {
		facts := []h.Item{bullets}
		for _, o := range g.facts {
			facts = append(facts, h.Li(h.T(sentence(o.Text)), h.P(small, h.T(sentence(o.Cite)))))
		}
		items = append(items, h.Section(stackTight, h.H4(h3Style, h.T(g.taxes)), h.Ul(facts...)))
	}
	return h.Section(items...)
}

func byGovernment(l tax.Line) string { return govTitle(string(l.Government)) }

// governmentNode draws one government's part of an answer under its name.
func governmentNode(g tax.Government, body ...h.Item) h.Node {
	return h.Section(append([]h.Item{government, h.Data("gov", string(g)), h.H3(h2Style, govName, h.T(govTitle(string(g))))}, body...)...)
}
