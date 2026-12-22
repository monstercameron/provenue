package ui

import (
	"context"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/head"
	"github.com/monstercameron/GoWebFrameWerks/router"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/tax"
)

// homeRule is the rule shown as an example on the first page: short, well known, and with one number from the law.
const homeRule = "SocialSecurityEmployee"

// homeData is the worked example of the first page.
type homeData struct {
	Why     api.ExplainResponse `json:"why"`
	Line    tax.Line            `json:"line"`
	Problem *problem            `json:"problem,omitempty"`
}

func loadHome(ctx context.Context, _ *router.Context) (homeData, error) {
	args := []int64{2_000_00, 24_000_00}
	why, err := api.ExplainRule.Call(ctx, api.ExplainRequest{Rule: homeRule})
	var out api.EvalResponse
	if err == nil {
		out, err = api.EvalRule.Call(ctx, api.EvalRequest{Rule: homeRule, Args: args})
	}
	if err != nil {
		return homeData{Problem: explainProblem(ctx, err)}, nil
	}
	return homeData{Why: why, Line: tax.Line{Name: why.Rule.Title, Government: tax.Federal, PaidBy: tax.Employee, Amount: tax.Money(out.Value), Base: args[0],
		Rule: homeRule, Args: args, Law: why.Rule.Law}}, nil
}

func homePage(ctx context.Context, _ *router.Context, data rx.Read[homeData]) h.Node {
	return h.Div(pageStyle, homeGap, head.Title("Business taxes in Miami-Dade County, with proofs"),
		h.Div(hero,
			h.Div(stack, h.H1(h1Style, h.T("Business taxes, with the reason for every number")),
				h.P(lead, h.T("Provenue works out the 2026 taxes that a business in Miami-Dade County owes to the United States, to Florida and to the county.")),
				h.P(lead, h.T("Each amount comes from a rule that was written down from the law and then checked by a proof program. You can open any number and see the words of the law, the rule and what was proved.")),
				h.Div(row, kit.Button(ctx, kit.ButtonOpts{Label: kit.Lit("Work out your year"), Href: "/year", Flat: true}),
					kit.Button(ctx, kit.ButtonOpts{Label: kit.Lit("See an example business"), Href: "/year/example/cafe", Variant: kit.Outline, Flat: true}))),
			specimenNode(ctx, data.Peek())),
		h.Section(stack, h.H2(h2Style, h.T("What do you want to work out?")),
			h.Ul(plainList,
				taskNode("/year", "Your business year", "All taxes of one business for 2026: what the business pays, what its owner pays, what it collects for others, and when each return is due."),
				taskNode("/paycheck", "One paycheck", "What to take out of an employee's pay, what they receive, and what the paycheck costs you."),
				taskNode("/sale", "One sale", "The tax to add when you sell goods, a service, a room, a meal or a boat."),
				taskNode("/property", "Buying property", "The taxes on a deed and a mortgage."),
				taskNode("/rules", "All rules", "Every rule by itself, with a calculator, its proof and its sources."))),
		h.Section(stack, h.H2(h2Style, h.T("How a number is made")),
			h.Ol(chain,
				step("The law", "We save the statute, regulation or official table, and quote the words that hold each number."),
				step("The rule", "The words become a rule in Lean 4, a language for exact mathematics."),
				step("The proof", "Lean checks statements about the rule for every allowed input, for example that a tax is never more than the pay."),
				step("The program", "The program that answers you is printed from the proved rule. Nobody types tax formulas into it by hand."))),
		widgets.Callout(ctx, widgets.CalloutOpts{Title: kit.Lit("What a proof cannot do"), Variant: widgets.CalloutQuiet, HideIcon: true,
			Text: kit.Lit("A proof shows that the program follows the written rule. It cannot show that we read the law correctly, or that a rule applies to you. That is why the words of the law are beside every number, and why you should check with a professional.")}))
}

func taskNode(href, title, text string) h.Node {
	return h.Li(taskRow, router.Link(href, ruleLink, taskLink, h.T(title)), h.P(para, h.T(text)))
}

func step(title, text string) h.Node {
	return h.Li(chainOne, h.H3(h3Style, h.T(title)), h.P(small, h.T(text)))
}

// specimenNode shows one real number with its law and its proof, computed when the page is made.
func specimenNode(ctx context.Context, d homeData) h.Node {
	if d.Problem != nil {
		return problemNode(ctx, d.Problem)
	}
	items := []h.Item{specimen, h.Aria("label", "An example"),
		h.Div(stackTight, h.P(small, h.T("An example: you pay an employee $2,000.00")),
			h.Div(ledgerRow, h.Data("total", "true"), h.Data("main", "true"), h.P(term, h.T(d.Line.Name)), h.P(figure, h.T(d.Line.Amount.String()))))}
	if c := rateConstant(d.Why.Why.Constants); c != nil {
		items = append(items, h.Div(stackTight, h.P(small, h.T("The law")), h.Blockquote(quote, h.T("“"+c.Quote+"”")), h.P(cite, h.T(c.Cite))))
	}
	if ts := d.Why.Why.Theorems; len(ts) > 0 {
		items = append(items, h.Div(stackTight, h.P(small, h.T("Proved for every paycheck")), h.P(para, h.T(capital(sentence(ts[0].Says))))))
	}
	return h.Section(append(items, h.P(term, rx.MustUse(ctx, whyKey).link(d.Line)))...)
}

// rateConstant finds the constant that holds a rate.
func rateConstant(cs []explain.Constant) *explain.Constant {
	for i := range cs {
		if len(cs[i].Shown) > 7 && cs[i].Shown[len(cs[i].Shown)-7:] == "percent" {
			return &cs[i]
		}
	}
	return nil
}
