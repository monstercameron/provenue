package ui

import (
	"context"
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

func byGovernment(l tax.Line) string { return govTitle(string(l.Government)) }

// governmentNode draws one government's part of an answer under its name.
func governmentNode(g tax.Government, body ...h.Item) h.Node {
	return h.Section(append([]h.Item{government, h.Data("gov", string(g)), h.H3(h2Style, govName, h.T(govTitle(string(g))))}, body...)...)
}
