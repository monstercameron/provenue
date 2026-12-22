package ui

import (
	"context"
	"slices"
	"strconv"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/router"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/tax"
)

// yearData is what the year page starts with: a blank form, or an example with its answer.
type yearData struct {
	loaded[tax.YearInput, tax.Year]
	Areas []string `json:"areas"`
	// Example is the name of the example business, or empty for a blank form.
	Example string `json:"example,omitempty"`
}

func loadYear(ctx context.Context, rc *router.Context) (yearData, error) {
	d := yearData{}
	d.In = tax.YearInput{Year: tax.OnlyYear, Entity: tax.SoleProprietor, Place: tax.Elsewhere}
	// Without the list of areas the page still works for a business that owns no property.
	if areas, err := api.ListAreas.Call(ctx, api.Empty{}); err == nil {
		d.Areas = areas.Areas
	}
	if e, ok := findExample(rc.PeekPathValue("id")); ok {
		d.loaded, d.Example = load(ctx, api.BusinessYear, e.in), e.name
	}
	return d, nil
}

func yearPage(ctx context.Context, rc *router.Context, data rx.Read[yearData]) h.Node {
	d := data.Peek()
	if rc.PeekPathValue("id") != "" && d.Example == "" {
		return page("Example not found", "There is no example with this name.", exampleLinks("Try one of these"))
	}
	c := newCalc(api.BusinessYear, d.loaded)
	form := newYearForm(d.In, d.Areas)
	step := rx.New(stepBusiness)
	// asking is true while the form is on the page and false while the answer is.
	asking := rx.New(d.Example == "" || d.Problem != nil)
	formTop := &h.ElRef{}

	finish := func() {
		for s := stepBusiness; s < stepReview; s++ {
			if !form.valid(s) {
				step.Set(s)
				return
			}
		}
		c.run(ctx, form.input(), func(ok bool) {
			asking.Set(!ok)
			if ok {
				c.heading.Focus()
				c.heading.ScrollIntoView(h.ScrollOpts{Block: "start"})
			}
		})
	}
	change := func() {
		step.Set(stepBusiness)
		asking.Set(true)
		formTop.Focus()
	}
	title, intro := "Your business year", "Answer six short steps about 2026. You get every tax, who pays it, and when each return is due."
	if d.Example != "" {
		title, intro = d.Example, "This business is invented. The answer below is computed like any other, and you can change every number."
	}
	return page(title, intro, c.status(),
		h.IfElse(asking.Get,
			func(ctx context.Context) h.Node {
				var examplesNode h.Node
				if d.Example == "" {
					examplesNode = exampleLinks("Or start from an example")
				}
				return h.Div(stackWide, h.Div(wizardStyle, h.Attr("tabindex", "-1"), h.Ref(formTop),
					wizard(ctx, form, step, c.busy, finish),
					h.Key(func(t *rx.Track) int { return c.last.Get(t).Seq }, func(ctx context.Context, _ int) h.Node {
						if p := c.last.Peek().Problem; p != nil {
							return problemNode(ctx, p)
						}
						return h.None()
					})), examplesNode)
			},
			func(ctx context.Context) h.Node {
				a := c.last.Peek()
				return h.Div(stackWide,
					h.Div(row, kit.Button(ctx, kit.ButtonOpts{Label: kit.Lit("Change the answers"), Variant: kit.Outline, Flat: true, OnClick: change})),
					yearView(ctx, c.heading, a.In, a.Out))
			}))
}

func exampleLinks(title string) h.Node {
	items := []h.Item{plainList}
	for _, e := range examples {
		items = append(items, taskNode("/year/example/"+e.id, e.name, e.text))
	}
	return h.Section(stackTight, h.H2(h2Style, h.T(title)), h.Ul(items...))
}

func wizard(ctx context.Context, f *yearForm, step *rx.Signal[int], busy *rx.Signal[bool], finish func()) h.Node {
	// A new step takes the focus at its heading, so that nobody starts reading at the button below it. The first one leaves the page as it is.
	started := false
	heading := func(question string) h.Node {
		return h.H2(h2Style, h.Attr("tabindex", "-1"), h.OnMount(func(_ context.Context, el *h.ElRef) {
			if started {
				el.Focus()
				el.ScrollIntoView(h.ScrollOpts{Block: "nearest"})
			}
			started = true
		}), h.T(question))
	}
	one := func(i int, title, question string, body func(context.Context) h.Node) widgets.Step {
		return widgets.Step{Title: kit.Lit(title), Valid: func() bool { return f.valid(i) },
			Body: func(ctx context.Context) h.Node { return h.Div(stepBody, heading(question), body(ctx)) }}
	}
	return widgets.Stepper(ctx, widgets.StepperOpts{Label: kit.Lit("Steps"), Value: step, Compact: widgets.StepperCompactNarrow, ActionLayout: widgets.StepActionsSplit,
		BackLabel: kit.Lit("Back"), NextLabel: kit.Lit("Continue"), FinishLabel: kit.Fn(func(t *rx.Track) string {
			if busy.Get(t) {
				return "Working it out…"
			}
			return "Work out the year"
		}), AdvanceDisabled: busy.Get, OnFinish: finish,
		Steps: []widgets.Step{
			one(stepBusiness, "Business", "Your business", f.businessStep),
			one(stepMoney, "Money", "Income and expenses", f.moneyStep),
			one(stepPeople, "People", "People you employ", f.peopleStep),
			one(stepSales, "Sales", "Sales with sales tax", f.salesStep),
			one(stepProperty, "Property", "Property you own", f.propertyStep),
			one(stepOwner, "Owner", "The owner's own return", f.ownerStep),
			one(stepReview, "Review", "Check your answers", func(ctx context.Context) h.Node { return reviewNode(ctx, f, step) }),
		}})
}

func reviewNode(ctx context.Context, f *yearForm, step *rx.Signal[int]) h.Node {
	items := []h.Item{reviewGrid}
	for _, p := range f.answers() {
		list := []h.Item{ledger}
		for _, r := range p.rows {
			list = append(list, ledgerItem(r[0], r[1], false))
		}
		items = append(items, h.Section(stackTight,
			h.Div(reviewHead, h.H3(h3Style, h.T(p.title)), kit.Button(ctx, kit.ButtonOpts{Common: kit.Common{Size: kit.SizeSm, AriaLabel: kit.Lit("Change: " + p.title)},
				Label: kit.Lit("Change"), Variant: kit.Ghost, Flat: true, OnClick: func() { step.Set(p.step) }})),
			h.Dl(list...)))
	}
	return h.Div(items...)
}

// yearView is the answer for a whole year.
func yearView(ctx context.Context, heading *h.ElRef, in tax.YearInput, out tax.Year) h.Node {
	total := func(title string, amount tax.Money, estimate bool, text string) h.Node {
		if estimate {
			text = "An estimate. " + text
		}
		return h.Div(headline, h.H3(h3Style, h.T(title)), h.P(bigFigure, h.T(amount.String())), h.P(small, h.T(text)))
	}
	ownerText := "On the owner's own tax return, including tax on the owner's other income."
	if in.Entity == tax.CCorporation {
		ownerText = "Nothing: a C corporation pays its own income tax."
	}
	items := []h.Item{stackWide,
		h.Section(stack, resultHeading(heading, "Taxes for "+strconv.FormatInt(out.Year, 10)),
			h.Div(three, total("The business pays", out.Business, false, "A cost of the business."), total("The owner pays", out.Owner, false, ownerText),
				total("Collected and passed on", out.Collected, out.CollectedIsEstimate, "Money of customers and employees that the business holds for a short time and sends to the government.")),
			totalsTable(ctx, out))}
	for _, g := range governments {
		items = append(items, governmentLines(ctx, g, out))
	}
	items = append(items, h.Section(stackTight, h.H3(h2Style, h.T("From income to taxable income")), h.Div(narrowList, incomeNode(out.Income))),
		h.Section(stack, h.H3(h2Style, h.T("When each return is due")),
			h.P(small, h.T("These dates cover the taxes above. A date on a weekend or a legal holiday is already moved where the law allows it. The government can change a date, for example after a storm.")), calendarNode(out.Calendar)),
		h.Section(stackTight, h.H3(h2Style, h.T("What we assumed")), assumptionsNode(out.Assumptions)), openNode(out.Lines, out.OpenConditions))
	return h.Div(items...)
}

// totalsRow is a row of the table of governments, with the amounts as the service sent them.
type totalsRow struct {
	name                       string
	business, owner, collected tax.Money
	estimate                   bool
}

func totalsTable(ctx context.Context, out tax.Year) h.Node {
	var rows []totalsRow
	for _, t := range out.Totals {
		rows = append(rows, totalsRow{govTitle(string(t.Government)), t.Business, t.Owner, t.Collected, t.CollectedIsEstimate})
	}
	rows = append(rows, totalsRow{"All three together", out.Business, out.Owner, out.Collected, out.CollectedIsEstimate})
	amount := func(id, title string, get func(totalsRow) tax.Money) widgets.Column[totalsRow] {
		return widgets.Column[totalsRow]{ID: id, Title: kit.Lit(title), Numeric: true, Value: func(r totalsRow) string { return get(r).String() }}
	}
	return widgets.Table(ctx, widgets.TableOpts[totalsRow]{Title: kit.Lit("Totals by government"), Stack: true, Rows: rx.NewEqual(rows, nil),
		Key: func(r totalsRow) string { return r.name },
		Columns: []widgets.Column[totalsRow]{
			{ID: "government", Title: kit.Lit("Government"), RowHeader: true, Value: func(r totalsRow) string { return r.name }},
			amount("business", "The business pays", func(r totalsRow) tax.Money { return r.business }),
			amount("owner", "The owner pays", func(r totalsRow) tax.Money { return r.owner }),
			{ID: "collected", Title: kit.Lit("Collected and passed on"), Numeric: true, Value: func(r totalsRow) string { return orEstimate(r.collected, r.estimate) }}}})
}

// orEstimate is an amount, with a word behind it when it contains an estimate.
func orEstimate(amount tax.Money, estimate bool) string {
	if estimate {
		return amount.String() + " (estimate)"
	}
	return amount.String()
}

func governmentLines(ctx context.Context, g tax.Government, out tax.Year) h.Node {
	var t tax.GovernmentTotal
	for _, x := range out.Totals {
		if x.Government == g {
			t = x
		}
	}
	items := []h.Item{}
	for _, part := range []struct {
		title    string
		amount   tax.Money
		estimate bool
		who      []tax.Party
	}{
		{"The business pays", t.Business, false, []tax.Party{tax.Business}},
		{"The owner pays", t.Owner, false, []tax.Party{tax.Owner}},
		{"Collected and passed on", t.Collected, t.CollectedIsEstimate, []tax.Party{tax.Customer, tax.Employee}},
	} {
		ls := linesOf(out.Lines, func(l tax.Line) bool { return l.Government == g && slices.Contains(part.who, l.PaidBy) })
		if len(ls) == 0 {
			continue
		}
		items = append(items, h.Section(partStyle, h.H4(h3Style, h.T(part.title)),
			linesNode(ctx, ls, func(l tax.Line) string {
				if len(part.who) > 1 {
					return paidBy(l.PaidBy)
				}
				return ""
			}),
			h.Dl(ledger, ledgerItem("Together", orEstimate(part.amount, part.estimate), true))))
	}
	if len(items) == 0 {
		items = append(items, h.P(para, h.T("Nothing is owed to this government.")))
	}
	return governmentNode(g, h.Div(append([]h.Item{governmentParts}, items...)...))
}

func incomeNode(steps []tax.Step) h.Node {
	items := []h.Item{ledger}
	for _, s := range steps {
		label := []h.Item{term, h.T(s.Label)}
		if s.Note != "" {
			label = append(label, h.Span(stepNote, h.T(s.Note)))
		}
		mark := h.Item(nil)
		if s.Result {
			mark = h.Data("total", "true")
		}
		items = append(items, h.Div(ledgerRow, mark, h.Dt(label...), h.Dd(figure, h.T(s.Amount.String()))))
	}
	return h.Dl(items...)
}

// calendarNode lists the filing dates under the name of their month.
func calendarNode(ds []tax.Deadline) h.Node {
	months := []h.Item{calendarGrid}
	for i := 0; i < len(ds); {
		month := monthOf(ds[i].Date)
		list := []h.Item{plainList}
		for ; i < len(ds) && monthOf(ds[i].Date) == month; i++ {
			d := ds[i]
			list = append(list, h.Li(calendarRow, h.Span(calendarDay, h.T(dayOf(d.Date))), h.Div(h.P(term, h.T(d.What)), h.P(small, h.T(deadlineNote(d))))))
		}
		months = append(months, h.Section(stackTight, h.H4(h3Style, h.T(month)), h.Ul(list...)))
	}
	return h.Div(months...)
}

// deadlineNote says where a return goes, and what else to know about its date.
func deadlineNote(d tax.Deadline) string {
	s := d.Form + " · " + govTitle(string(d.Gov))
	if d.PayBy != d.Date {
		s += ". If you pay online, start the payment by " + formatDate(d.PayBy) + "."
	} else if d.Note != "" {
		s += ". " + d.Note
	}
	return s
}

func assumptionsNode(as []string) h.Node {
	items := []h.Item{bullets}
	for _, a := range as {
		items = append(items, h.Li(h.T(a)))
	}
	return h.Ul(items...)
}
