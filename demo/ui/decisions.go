package ui

import (
	"context"
	"fmt"
	"strconv"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"

	"github.com/monstercameron/provenue/demo/engine"
	"github.com/monstercameron/provenue/tax"
)

// decisions lists what can be decided this month, or the result when the year is closed.
func (g *game) decisions(ctx context.Context) h.Node {
	return h.Section(stackTight, h.Aria("label", "Decisions"), g.live(func(ctx context.Context) h.Node {
		if g.company.Month == engine.Settled {
			return g.result(ctx)
		}
		return g.month(ctx)
	}))
}

func (g *game) month(ctx context.Context) h.Node {
	c := g.company
	name := monthOnly(c.Month)
	items := []h.Item{plainList}
	if c.Month > 0 {
		items = append(items, g.property(ctx))
	}
	if c.Month == engine.Months-1 {
		items = append(items, g.lateReturn(ctx))
	}
	items = append(items, g.hire(ctx), g.job(ctx), g.van(ctx), g.payroll(ctx))

	bills := "Then the month's orders are invoiced, its costs are paid, and so are the taxes that fall due."
	last := g.button(ctx, "Finish "+name, kit.Primary, !c.PayrollDone, func() {
		g.act(engine.Move{Kind: engine.MoveFinish}, func(before, after *engine.Company) string {
			paid := after.Paid[len(before.Paid):]
			var sum engine.Money
			for _, p := range paid {
				sum += p.Amount
			}
			names := make([]string, len(paid))
			for i, p := range paid {
				names[i] = p.Name + " " + p.Amount.String()
			}
			text := fmt.Sprintf("%s is finished. Paid from the money put aside: %s.", name, strings.Join(names, "; "))
			if after.Month == 1 {
				text += " The property tax bill has arrived."
			}
			if after.Month == engine.Settled {
				text = fmt.Sprintf("The year is closed. The last %d taxes were paid, %s in all. Put aside and not needed: %s.", len(paid), sum, after.Aside())
			}
			return text
		})
	})
	if !c.PayrollDone {
		bills = "Run the payroll first. " + bills
	}
	return h.Div(stackTight, h.H2(h2Style, h.T("Your decisions in "+name)),
		h.P(small, h.T("Open one to see what the software recommends and why. Only the payroll is a must.")),
		h.Ul(items...), h.Div(finish, last, h.P(small, h.T(bills))))
}

func monthOnly(i int) string { return strings.Fields(engine.MonthName(i))[0] }

// item is one decision: a heading that opens it, with the software's position under it, and the details.
func (g *game) item(id, title string, a engine.Advice, details ...h.Item) h.Node {
	isOpen := func(t *rx.Track) bool { return g.open.Get(t) == id }
	flag := func(on, off string) rx.Getter[string] {
		return func(t *rx.Track) string {
			if isOpen(t) {
				return on
			}
			return off
		}
	}
	mark, word := "fine", ""
	switch a.Verdict {
	case engine.Warn:
		mark, word = "warn", "Careful. "
	case engine.Block:
		mark, word = "block", "Refused. "
	}
	text := []h.Item{openerText}
	if word != "" {
		text = append(text, h.Span(verdict, h.Data("verdict", mark), h.T(word)))
	}
	items := append([]h.Item{body, h.ID("d-" + id), h.BindAttr("hidden", flag("", "hidden"))}, details...)
	for _, f := range a.Findings {
		items = append(items, h.Div(finding, h.P(para, h.T(f.Text)), g.why.link("What the software asked", "about "+title, f)))
	}
	return h.Li(decision,
		h.H3(heading, h.Button(opener, h.Type("button"), h.BindAttr("aria-expanded", flag("true", "false")), h.Aria("controls", "d-"+id),
			h.OnClick(func(h.Event) {
				if g.open.Peek() == id {
					g.open.Set("")
				} else {
					g.open.Set(id)
				}
			}),
			h.Span(openerTitle, h.T(title)), h.Span(openerMark, h.Aria("hidden", "true"), h.BindAttr("data-open", flag("true", "false"))),
			h.Span(append(text, h.T(a.Headline))...))),
		h.Div(items...))
}

// settledItem is a decision that has been taken.
func (g *game) settledItem(id, title, what string) h.Node {
	return g.item(id, title, engine.Advice{Headline: what}, h.P(para, h.T("Nothing is left to decide here.")))
}

// broken shows a fault of the program instead of hiding the decision.
func (g *game) broken(id, title string, err error) h.Node {
	return g.item(id, title, engine.Advice{Verdict: engine.Block, Headline: "The program made an error: " + err.Error()})
}

func (g *game) hire(ctx context.Context) h.Node {
	const title = "Hire one more table maker"
	c := g.company
	if c.HireMonth != engine.NoHire {
		when := "starts in " + monthOnly(c.HireMonth)
		if c.HireMonth < c.Month || (c.HireMonth == c.Month && c.PayrollDone) {
			when = "has worked here since " + monthOnly(c.HireMonth)
		}
		return g.settledItem(hire, title, "Done. The new table maker "+when+".")
	}
	a, err := c.ConsiderHire()
	if err != nil {
		return g.broken(hire, title, err)
	}
	rows := []h.Item{plainList}
	for _, o := range a.Options {
		size := "not a large employer in 2027"
		if o.Large {
			size = "a large employer in 2027"
		}
		cost := "No cost this year."
		if o.Wages > 0 {
			cost = fmt.Sprintf("Wages %s, employer's taxes %s.", o.Wages, o.EmployerTax)
		}
		next := []h.Item{optionSide, h.Span(figure, h.Strong(h.T(signed(o.Gain)+" this year")))}
		if o.NextYear > 0 {
			next = append(next, h.Span(figure, h.T("up to "+signed(-o.NextYear)+" for 2027")), h.Span(small, h.T("at the 2027 amount")))
		}
		label := []h.Item{h.Strong(h.T("Start in " + o.Label))}
		if o.Best {
			label = append(label, h.T(" "), h.Span(best, h.T("Recommended")))
		}
		variant := kit.Outline
		if o.Best {
			variant = kit.Primary
		}
		rows = append(rows, h.Li(option,
			h.Div(stackTight, h.P(append([]h.Item{term}, label...)...), h.P(small, h.T(fmt.Sprintf("%d full-time months in 2026: %s. %s", o.FullTimeMonths, size, cost)))),
			h.Div(next...),
			g.button(ctx, "Hire from "+o.Label, variant, !o.Possible, func() {
				g.act(engine.Move{Kind: engine.MoveHire, Month: o.Month}, func(_, _ *engine.Company) string {
					text := "A new table maker starts in " + o.Label + "."
					if o.Large {
						text += fmt.Sprintf(" The year will end with %d full-time months, which makes the company a large employer in 2027.", o.FullTimeMonths)
					}
					return text
				})
			})))
	}
	f := c.Facts
	return g.item(hire, title, a.Advice,
		h.P(para, h.T(fmt.Sprintf("The person earns %s a month and brings %s of extra orders a month. The change in profit is after wages, payroll taxes, materials and income taxes.", f.NewHire.Monthly, f.HireSales))),
		h.Ul(rows...))
}

func (g *game) job(ctx context.Context) h.Node {
	c := g.company
	what := c.Facts.Jobs[c.Month]
	title := "Set a price: " + what.What
	if c.JobDone {
		return g.settledItem(job, title, "Done. "+what.Customer+" accepted the offer and has the invoice.")
	}
	last := g.offer.Peek() // the amount of the last price that was worked out, even when the text has changed since
	if last == noOffer {
		last = int64(what.Wanted)
	}
	a, err := c.ConsiderJob(engine.Money(last))
	if err != nil {
		return g.broken(job, title, err)
	}
	drawn := g.version.Peek()
	read := func() {
		if g.version.Peek() == drawn { // leaving a field that is no longer on the page changes nothing
			g.read()
		}
	}
	// Only the lines below follow the amount while it is typed. The heading keeps the first proposal until the page is drawn again.
	answer := h.Key(g.offer.Get, func(ctx context.Context, wanted int64) h.Node {
		if wanted == noOffer {
			return h.P(para, h.Text(func(t *rx.Track) string {
				if g.wrong.Get(t) != "" {
					return "There is no price and nothing to send until the amount above is corrected."
				}
				return "Press Enter or leave the field to see the price for this amount."
			}))
		}
		q, err := c.ConsiderJob(engine.Money(wanted))
		if err != nil {
			return h.P(para, h.T(err.Error()))
		}
		price := []h.Item{ledger}
		if q.Job.Pieces > 1 {
			price = append(price, ledgerItem("Price of one piece", q.Piece.String(), false))
		}
		price = append(price, ledgerItem("Price of the job", q.Net.String(), false), ledgerItem("Materials and outside work", signed(-q.Cost), false),
			ledgerItem("Florida income tax", signed(-q.FloridaTax), false), ledgerItem("Federal income tax", signed(-q.FederalTax), false),
			ledgerItem("Left for the company", q.Left.String(), true))
		items := []h.Item{stack, h.P(para, h.Strong(h.T(q.Headline))), h.Dl(price...),
			h.P(small, h.T(fmt.Sprintf("The customer pays %s: the price and %s of sales tax, which is put aside at once.", q.Total, q.SalesTax)))}
		for _, f := range q.Findings {
			items = append(items, h.Div(finding, h.P(para, h.T(f.Text)), g.why.link("What the software asked", "about the price", f)))
		}
		return h.Div(append(items, h.Div(row, g.button(ctx, "Send the offer for "+q.Net.String(), kit.Primary, q.Verdict == engine.Block, func() {
			if !g.offered(engine.Money(wanted)) {
				g.read()
				return
			}
			g.act(engine.Move{Kind: engine.MoveJob, Wanted: engine.Money(wanted)}, func(_, _ *engine.Company) string {
				return fmt.Sprintf("%s accepted. The invoice is %s, and the %s of sales tax in it is already put aside. The money comes next month.", q.Job.Customer, q.Total, q.SalesTax)
			})
		})))...)
	})
	advice := engine.Advice{Headline: fmt.Sprintf("%s asks for %s. How much must it cost so that enough is left?", what.Customer, what.What)}
	if a.Verdict == engine.Block {
		advice = engine.Advice{Verdict: a.Verdict, Headline: a.Headline}
	}
	return g.item(job, title, advice,
		h.Form(stack, h.Aria("label", "Price"), h.Submit(read),
			kit.TextField(ctx, kit.TextFieldOpts{Label: kit.Lit("What should be left after all taxes?"), Prefix: kit.Lit("$"), Value: g.wanted, InputMode: "decimal", Autocomplete: "off", NoSpellcheck: true,
				Common: kit.Common{Description: kit.Lit("The price changes when you press Enter or leave the field."),
					Attrs: []h.Item{h.OnBlur(func(h.Event) { read() })}},
				Invalid: func(t *rx.Track) bool { return g.wrong.Get(t) != "" }, Error: kit.Fn(g.wrong.Get), OnInput: func(string) { g.typing(&last) }})),
		answer)
}

func (g *game) van(ctx context.Context) h.Node {
	const title = "Buy a delivery van"
	c := g.company
	if c.VanBought {
		return g.settledItem(van, title, "Done. The van is paid.")
	}
	a, err := c.ConsiderVan()
	if err != nil {
		return g.broken(van, title, err)
	}
	rows := []h.Item{plainList}
	for _, o := range a.Options {
		can := "enough"
		if !o.Possible {
			can = "not enough"
		}
		rows = append(rows, h.Li(optionPlain, h.Span(h.T("Bought in "+o.Label+": "+can)), h.Span(figure, h.T(o.Lowest.String()))))
	}
	return g.item(van, title, a.Advice,
		h.Dl(ledger, ledgerItem("Price", a.Price.String(), false), ledgerItem("Sales tax", a.SalesTax.String(), false), ledgerItem("To pay", a.Total.String(), true)),
		h.Div(stackTight, h.P(small, h.T("Lowest free cash afterwards. The software plays the next months on a copy of the company to find it.")), h.Ul(rows...)),
		h.Div(row, g.button(ctx, "Buy the van for "+a.Total.String(), kit.Primary, a.Verdict == engine.Block, func() {
			g.act(engine.Move{Kind: engine.MoveVan}, func(_, _ *engine.Company) string { return "The van is bought for " + a.Total.String() + "." })
		})))
}

func (g *game) property(ctx context.Context) h.Node {
	const title = "Pay the property tax on the workshop"
	c := g.company
	if c.PropertyPaid {
		return g.settledItem(property, title, "Done. The bill is paid.")
	}
	a, err := c.ConsiderProperty()
	if err != nil {
		return g.broken(property, title, err)
	}
	rows := []h.Item{plainList}
	for _, o := range a.Options {
		label := []h.Item{h.T(o.Label)}
		if o.Best {
			label = append(label, h.T(" "), h.Span(best, h.T("Recommended")))
		}
		var closed h.Item
		if !o.Open {
			label = append(label, h.T(" (closed since April 30)"))
			closed = h.Data("closed", "true")
		}
		rows = append(rows, h.Li(optionPlain, closed, h.Span(label...), h.Span(figure, h.T(o.Amount.String()))))
	}
	now := a.Options[0].Amount
	return g.item(property, title, a.Advice,
		h.P(para, h.T("The bill is "+a.Bill.String()+". What it costs depends on when it is paid.")), h.Ul(rows...),
		h.Div(row, g.button(ctx, "Pay "+now.String()+" now", kit.Primary, false, func() {
			g.act(engine.Move{Kind: engine.MoveProperty}, func(_, _ *engine.Company) string {
				return fmt.Sprintf("The property tax is paid: %s, from the money that was put aside for it since January.", now)
			})
		})),
		h.P(small, h.T("The amounts for January to April 2027 use the law as it stood in 2026. If you leave it, the software puts next month's higher price aside when this month ends, and pays in January at the latest.")))
}

func (g *game) lateReturn(ctx context.Context) h.Node {
	const title = "What if the Florida income tax return is late?"
	months := func(t *rx.Track) int64 {
		v, err := strconv.ParseInt(g.months.Get(t), 10, 64)
		if err != nil {
			return -1 // the engine refuses it; zero would read as "on time"
		}
		return v
	}
	a, err := g.company.ConsiderLateReturn(6)
	if err != nil {
		return g.broken(late, title, err)
	}
	var options []kit.Option
	for _, m := range []string{"0", "1", "3", "6", "9"} {
		label := m + " months"
		switch m {
		case "0":
			label = "On time"
		case "1":
			label = "1 month"
		}
		options = append(options, kit.Option{Value: m, Label: kit.Lit(label)})
	}
	return g.item(late, title, engine.Advice{Headline: "The return is due next May, with " + a.Due.String() + " of tax. See what being late would cost under the law as it stood in 2026."},
		kit.Segmented(ctx, kit.SegmentedOpts{Label: kit.Lit("How late is the return?"), Value: g.months, Options: options, Wrap: true}),
		h.Key(months, func(_ context.Context, m int64) h.Node {
			a, err := g.company.ConsiderLateReturn(m)
			if err != nil {
				return h.P(para, h.T(refusal(err)))
			}
			items := []h.Item{stack, h.P(para, h.Strong(h.T(a.Headline))),
				h.Dl(ledger, ledgerItem("Penalty with "+a.Due.String()+" of tax due", a.Ours.String(), false), ledgerItem("Penalty with $1.00 due", a.Dollar.String(), false),
					ledgerItem("Penalty with nothing due", a.Nothing.String(), false))}
			for _, f := range a.Findings {
				items = append(items, h.Div(finding, h.P(para, h.T(f.Text)), g.why.link("What the software asked", "about a late return", f)))
			}
			return h.Div(items...)
		}))
}

func (g *game) payroll(ctx context.Context) h.Node {
	c := g.company
	title := "Run the " + monthOnly(c.Month) + " payroll"
	if c.PayrollDone {
		return g.settledItem(payroll, title, "Done. Everyone is paid and the payroll tax is deposited.")
	}
	a, err := c.ConsiderPayroll()
	if err != nil {
		return g.broken(payroll, title, err)
	}
	part := func(head string, who tax.Party, first, last h.Node) h.Node {
		rows := []h.Item{ledger, first}
		for _, l := range a.Lines {
			if l.PaidBy == who && l.Amount != 0 {
				rows = append(rows, ledgerItem(l.Name, l.Amount.String(), false))
			}
		}
		return h.Div(stackTight, h.H4(h3Style, h.T(head)), h.Dl(append(rows, last)...))
	}
	cost := a.Gross + a.EmployerTax
	return g.item(payroll, title, a.Advice,
		part("Taken out of the employees' pay", tax.Employee, ledgerItem("Pay before taxes", a.Gross.String(), false), ledgerItem("The staff receive", a.Net.String(), true)),
		part("What it costs the company", tax.Business, ledgerItem("Pay before taxes", a.Gross.String(), false), ledgerItem("Total cost", cost.String(), true)),
		h.Div(row, g.button(ctx, fmt.Sprintf("Pay %d people", a.People), kit.Primary, a.Verdict == engine.Block, func() {
			g.act(engine.Move{Kind: engine.MovePayroll}, func(before, after *engine.Company) string {
				return fmt.Sprintf("The staff received %s. %s of payroll tax went to the United States on the next business day. This year's profit shows %s after %s before, because %s's orders are invoiced only when you finish the month.",
					a.Net, a.Deposit, after.Profit(), before.Profit(), monthOnly(before.Month))
			})
		})))
}

// result is the end of the game.
func (g *game) result(ctx context.Context) h.Node {
	c := g.company
	out, err := c.Finish()
	if err != nil {
		return h.P(para, h.T(err.Error()))
	}
	paid := []h.Item{plainList}
	for _, p := range c.Paid {
		paid = append(paid, h.Li(billRow, h.Span(term, h.T(p.Name)), h.Span(figure, h.T(p.Amount.String())), h.P(billGov, h.T(govTitle(p.Gov)+" · put aside: "+p.Aside.String()))))
	}
	to := []h.Item{ledger}
	var sum engine.Money
	for i, gov := range engine.Governments {
		to = append(to, ledgerItem(govTitle(gov), out.PaidTo[i].String(), false))
		sum += out.PaidTo[i]
	}
	choices := "Your decisions added " + out.Compared.String() + " to the year's profit after taxes, compared with a company that only pays its staff and its bills."
	switch {
	case out.Compared < 0:
		choices = "Your decisions lowered the year's profit after taxes by " + (-out.Compared).String() + ", compared with a company that only pays its staff and its bills."
	case out.Compared == 0:
		choices = "Your decisions did not change the year's profit after taxes."
	}
	if out.Large {
		choices += " The possible payment for 2027 below is not part of this."
	}
	items := []h.Item{stackWide,
		h.Div(stackTight, h.H2(h2Style, h.T("The year is closed")), h.P(para, h.T(choices)),
			h.Dl(ledger, ledgerItem("Profit before income taxes", out.Profit.String(), false), ledgerItem("Profit after income taxes", out.Kept.String(), true))),
		h.Div(stackTight, h.H3(h3Style, h.T(out.Headline)))}
	for _, f := range out.Findings {
		items = append(items, h.Div(finding, h.P(para, h.T(f.Text)), g.why.link("What the software asked", "about 2027", f)))
	}
	items = append(items,
		h.Div(row, g.button(ctx, "Start again", kit.Primary, false, func() { g.asking.Set(true) })),
		h.Div(stackTight, h.H3(h3Style, h.T("Paid to governments since October")), h.Dl(append(to, ledgerItem("Together", sum.String(), true))...)),
		h.Div(stackTight, h.H3(h3Style, h.T("Every bill was paid from its own reserve")), h.Ul(paid...)))
	return h.Div(items...)
}
