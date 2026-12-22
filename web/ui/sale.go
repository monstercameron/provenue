package ui

import (
	"context"
	"slices"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/router"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/tax"
)

// places are the parts of the county with their own taxes on rooms and food.
func places() []kit.Option {
	return []kit.Option{option(string(tax.Elsewhere), "Anywhere else in Miami-Dade County"), option(string(tax.MiamiBeach), "Miami Beach"),
		option(string(tax.BalHarbour), "Bal Harbour"), option(string(tax.Surfside), "Surfside")}
}

const placeHelp = "These three places have their own taxes on rooms and on food and drink."

// asked is what a page starts with whose procedure asks questions.
type asked[In, Out any] struct {
	loaded[In, Out]
	Questions []tax.Question `json:"questions"`
}

type saleResult = asked[tax.SaleInput, tax.Sale]

func loadSale(ctx context.Context, _ *router.Context) (saleResult, error) {
	return saleResult{load(ctx, api.Sale, tax.SaleInput{Kind: tax.Goods, Price: 1_250_00, Place: tax.Elsewhere}), loadQuestions(ctx, api.SaleQuestions)}, nil
}

func salePage(ctx context.Context, _ *router.Context, data rx.Read[saleResult]) h.Node {
	d := data.Peek()
	in := d.In
	c := newCalc(api.Sale, d.loaded)
	questions := newQuestionList(d.Questions, in.Answers, raisedBy(d.Problem, d.Out.Asked))
	kind, price, place := rx.New(string(in.Kind)), moneyField(int64(in.Price)), rx.New(string(in.Place))
	exempt, inHotel, alcohol := rx.New(in.Exempt), rx.New(in.InHotel), rx.New(in.ServesAlcohol)
	open := newOpenFields([]tax.Opened{tax.OpenBefore, tax.OpenFirst45Days, tax.OpenNew}, []string{"Since last year or longer", "It is in its first 45 days", "It is new, but past its first 45 days"},
		in.Opened, in.RevenueLastYear, in.First45Days, 0, in.Veterans)
	more := newItemList(in.MoreItems)
	isKind := func(ks ...tax.SaleKind) rx.Getter[bool] {
		return func(t *rx.Track) bool {
			now := kind.Get(t)
			for _, k := range ks {
				if now == string(k) {
					return true
				}
			}
			return false
		}
	}
	food := isKind(tax.Food)
	needsAge := func(t *rx.Track) bool {
		f, a, i, p := food(t), alcohol.Get(t), inHotel.Get(t), place.Get(t)
		return f && a && !i && p == string(tax.Elsewhere)
	}

	c.watch(ctx, func(t *rx.Track) { exempt.Get(t); inHotel.Get(t); alcohol.Get(t); questions.watch(t) })
	done := func(ok bool) {
		a := c.last.Peek()
		questions.update(a.Problem, a.Out.Asked)
		c.reveal(ok)
	}
	submit := func() {
		asksAge := kind.Peek() == string(tax.Food) && alcohol.Peek() && !inHotel.Peek() && place.Peek() == string(tax.Elsewhere)
		fields := append([]*numField{price}, more.fields()...)
		if asksAge {
			fields = append(fields, open.fields(false)...)
		}
		if !readAll(fields...) || asksAge && !open.opened.read() {
			return
		}
		ask := tax.SaleInput{Kind: tax.SaleKind(kind.Peek()), Price: tax.Money(price.value()), Place: tax.Place(place.Peek()), Exempt: exempt.Peek(),
			InHotel: inHotel.Peek(), ServesAlcohol: alcohol.Peek(), MoreItems: more.items(), Answers: questions.given()}
		if asksAge {
			ask.Opened, ask.Veterans = open.age(), open.veterans.Peek()
			ask.RevenueLastYear, ask.First45Days = tax.Money(open.lastYear.value()), tax.Money(open.first45.value())
		}
		c.run(ctx, ask, done)
	}
	return page("One sale", "See which taxes to add to a sale in Miami-Dade County, and what to put on the receipt.",
		h.Div(columns,
			c.form("The sale", submit,
				kit.RadioGroup(ctx, kit.RadioGroupOpts{Legend: kit.Lit("What are you selling?"), Value: kind, Options: []kit.Option{
					option(string(tax.Goods), "One item of goods"), option(string(tax.Service), "A taxable service, an admission or parking"),
					option(string(tax.Room), "A hotel room or other stay of six months or less"), option(string(tax.Food), "Prepared food or drinks"),
					option(string(tax.Boat), "A boat")}}),
				price.node(ctx, "Price before tax", "For goods: the price of one item. Things that are normally sold in bulk, or that work only together, count as one item."),
				h.If(isKind(tax.Room, tax.Food), func(ctx context.Context) h.Node {
					return pickOne(ctx, "Where is it sold?", placeHelp, place, places()...)
				}),
				h.If(food, func(ctx context.Context) h.Node {
					return h.Div(formStyle, check(ctx, "It is sold in a hotel or motel", "", inHotel),
						check(ctx, "The place serves alcohol", "It has a state licence for alcohol that is drunk there.", alcohol))
				}),
				h.If(needsAge, func(ctx context.Context) h.Node { return open.node(ctx, false) }),
				more.node(ctx),
				check(ctx, "The sale is exempt", "The buyer gave you a resale or exemption certificate, or the law exempts everything that you sell here.", exempt),
				questions.node(ctx),
				submitButton(ctx, "Work out the tax", c.busy)),
			c.result(ctx, "Result", func(ctx context.Context, in tax.SaleInput, out tax.Sale) h.Node {
				return saleView(ctx, c.heading, in, out)
			})))
}

func saleView(ctx context.Context, heading *h.ElRef, _ tax.SaleInput, out tax.Sale) h.Node {
	lines := linesNode(ctx, out.Lines, byGovernment)
	if len(out.Lines) == 0 {
		lines = h.P(para, h.T("No tax is added, because you marked the sale as exempt. Keep the customer's certificate or the reason with your records."))
	}
	var cash h.Node
	if out.CashTotal != out.Total {
		cash = h.P(small, h.T("If the customer pays in cash, Florida lets you round the total to the nearest five cents: "+out.CashTotal.String()+"."))
	}
	return h.Section(stackTight, resultHeading(heading, "Add "+out.Tax.String()+" of tax"),
		h.Dl(ledger, ledgerItem("Price before tax", out.Price.String(), false)), lines,
		h.Dl(ledger, ledgerItem("Tax in total", out.Tax.String(), false), mainItem("The customer pays", out.Total)), cash,
		h.P(small, h.T("The tax is the customer's money. You collect it and send it to the government with your return.")), openNode(out.Lines, out.OpenConditions))
}

// itemList holds the further items of an invoice.
type itemList struct {
	next int
	rows *rx.Signal[[]*itemRow]
}

type itemRow struct {
	id              int
	quantity, price *numField
}

func newItemList(items []tax.Item) *itemList {
	l := &itemList{rows: rx.NewEqual[[]*itemRow](nil, nil)}
	for _, i := range items {
		l.add(i)
	}
	return l
}

func (l *itemList) add(i tax.Item) {
	l.next++
	l.rows.Set(append(append([]*itemRow{}, l.rows.Peek()...), &itemRow{id: l.next, quantity: newNumField(unitCount, i.Quantity, 1, 100_000), price: moneyField(int64(i.Price))}))
}

func (l *itemList) remove(id int) {
	l.rows.Set(slices.DeleteFunc(slices.Clone(l.rows.Peek()), func(r *itemRow) bool { return r.id == id }))
}

func (l *itemList) fields() (fs []*numField) {
	for _, r := range l.rows.Peek() {
		fs = append(fs, r.quantity, r.price)
	}
	return fs
}

func (l *itemList) items() (out []tax.Item) {
	for _, r := range l.rows.Peek() {
		out = append(out, tax.Item{Quantity: r.quantity.value(), Price: tax.Money(r.price.value())})
	}
	return out
}

func (l *itemList) node(ctx context.Context) h.Node {
	return h.Div(formStyle,
		h.ForValues(l.rows.Get, func(ctx context.Context, r *itemRow) h.Node {
			return kit.Fieldset(ctx, kit.FieldsetOpts{Legend: kit.Lit("Another item"), Body: func(ctx context.Context) h.Node {
				return h.Div(formStyle, h.Div(pair, r.quantity.node(ctx, "How many", ""), r.price.node(ctx, "Price of one", "Before tax.")),
					h.Div(row, kit.Button(ctx, kit.ButtonOpts{Label: kit.Lit("Remove this item"), Variant: kit.Ghost, Flat: true, OnClick: func() { l.remove(r.id) }})))
			}})
		}),
		h.Div(row, kit.Button(ctx, kit.ButtonOpts{Label: kit.Lit("Add other goods on the same invoice"), Variant: kit.Outline, Flat: true, OnClick: func() { l.add(tax.Item{Quantity: 1}) }})),
		h.P(small, h.T("List each item by itself, because the county's surtax stops at $5,000 of each.")))
}

type closingResult = asked[tax.ClosingInput, tax.Closing]

func loadClosing(ctx context.Context, _ *router.Context) (closingResult, error) {
	return closingResult{load(ctx, api.Closing, tax.ClosingInput{Price: 850_000_00, Mortgage: 600_000_00}), loadQuestions(ctx, api.ClosingQuestions)}, nil
}

func closingPage(ctx context.Context, _ *router.Context, data rx.Read[closingResult]) h.Node {
	d := data.Peek()
	in := d.In
	c := newCalc(api.Closing, d.loaded)
	questions := newQuestionList(d.Questions, in.Answers, raisedBy(d.Problem, d.Out.Asked))
	price, mortgage, note := moneyField(int64(in.Price)), moneyField(int64(in.Mortgage)), moneyField(int64(in.UnsecuredNote))
	home, foreign, live := rx.New(in.SingleFamily), rx.New(in.ForeignSeller), rx.New(in.BuyerWillLiveThere)
	c.watch(ctx, func(t *rx.Track) { home.Get(t); foreign.Get(t); live.Get(t); questions.watch(t) })
	done := func(ok bool) {
		a := c.last.Peek()
		questions.update(a.Problem, a.Out.Asked)
		c.reveal(ok)
	}
	submit := func() {
		if readAll(price, mortgage, note) {
			c.run(ctx, tax.ClosingInput{Price: tax.Money(price.value()), Mortgage: tax.Money(mortgage.value()), SingleFamily: home.Peek(),
				ForeignSeller: foreign.Peek(), BuyerWillLiveThere: foreign.Peek() && live.Peek(), UnsecuredNote: tax.Money(note.value()), Answers: questions.given()}, done)
		}
	}
	return page("Buying property", "See the taxes that are due when a deed or a mortgage is recorded in Miami-Dade County.",
		h.Div(columns,
			c.form("The purchase", submit,
				price.node(ctx, "Price of the property", ""),
				mortgage.node(ctx, "Amount of the loan", "The debt secured by the property (the mortgage). Leave it empty if there is no loan."),
				note.node(ctx, "Amount of a separate note", "A promissory note for part of the price that the property does not secure, for example a promise to the seller. Leave it empty if there is none."),
				check(ctx, "It is a single-family home and nothing else", "A house, a condominium or a cooperative unit. The county surtax does not apply to these.", home),
				check(ctx, "The seller is a foreign person", "Then you must keep back part of the price and send it to the IRS, the federal tax office.", foreign),
				h.If(foreign.Get, func(ctx context.Context) h.Node {
					return check(ctx, "You or your family will live there", "This can lower the part you keep back for homes up to $1,000,000.", live)
				}),
				questions.node(ctx),
				submitButton(ctx, "Work out the taxes", c.busy)),
			c.result(ctx, "Result", func(ctx context.Context, in tax.ClosingInput, out tax.Closing) h.Node {
				return closingView(ctx, c.heading, in, out)
			})))
}

func closingView(ctx context.Context, heading *h.ElRef, _ tax.ClosingInput, out tax.Closing) h.Node {
	isWithheld := func(l tax.Line) bool { return l.PaidBy == tax.Seller }
	var withheld h.Node
	if ls := linesOf(out.Lines, isWithheld); len(ls) > 0 {
		withheld = h.Section(stackTight, h.H3(h2Style, h.T("Keep back "+out.Withheld.String()+" for the IRS")),
			linesNode(ctx, ls, byGovernment), h.P(small, h.T("This is part of the price, not an extra cost. The seller gets that much less from you.")))
	}
	return h.Div(stackWide,
		h.Section(stackTight, resultHeading(heading, "Taxes at closing: "+out.Total.String()),
			linesNode(ctx, linesOf(out.Lines, func(l tax.Line) bool { return !isWithheld(l) }), byGovernment),
			h.Dl(ledger, mainItem("Taxes in total", out.Total)),
			h.P(small, h.T("The contract decides whether the buyer or the seller pays each of these. The state can ask either of them for the stamp taxes. Recording fees and title insurance are not included."))),
		withheld, openNode(out.Lines, out.OpenConditions))
}
