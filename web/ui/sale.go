package ui

import (
	"context"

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

type saleResult = loaded[tax.SaleInput, tax.Sale]

func loadSale(ctx context.Context, _ *router.Context) (saleResult, error) {
	return load(ctx, api.Sale, tax.SaleInput{Kind: tax.Goods, Price: 1_250_00, Place: tax.Elsewhere}), nil
}

func salePage(ctx context.Context, _ *router.Context, data rx.Read[saleResult]) h.Node {
	in := data.Peek().In
	c := newCalc(api.Sale, data.Peek())
	kind, price, place := rx.New(string(in.Kind)), moneyField(int64(in.Price)), rx.New(string(in.Place))
	exempt, inHotel, alcohol, lastYear := rx.New(in.Exempt), rx.New(in.InHotel), rx.New(in.ServesAlcohol), moneyField(int64(in.RevenueLastYear))
	period := newChoiceField([]string{"Annual test from February 1", "January, previously exempt", "January, previously collecting", "First 45 days", "After day 45, exempt under the projection", "After day 45, continuing collection"}, in.FoodPeriod)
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
	needsRevenue := func(t *rx.Track) bool { return food(t) && alcohol.Get(t) && !inHotel.Get(t) }

	c.watch(ctx, func(t *rx.Track) { exempt.Get(t); inHotel.Get(t); alcohol.Get(t); period.pick.Get(t) })
	submit := func() {
		if !readAll(price, lastYear) || !period.read() {
			return
		}
		c.run(ctx, tax.SaleInput{Kind: tax.SaleKind(kind.Peek()), Price: tax.Money(price.value()), Place: tax.Place(place.Peek()), Exempt: exempt.Peek(),
			InHotel: inHotel.Peek(), ServesAlcohol: alcohol.Peek(), RevenueLastYear: tax.Money(lastYear.value()), FoodPeriod: period.value()}, c.reveal)
	}
	return page("One sale", "See which taxes to add to a sale in Miami-Dade County, and what to put on the receipt.",
		h.Div(columns,
			c.form("The sale", submit,
				kit.RadioGroup(ctx, kit.RadioGroupOpts{Legend: kit.Lit("What are you selling?"), Value: kind, Options: []kit.Option{
					option(string(tax.Goods), "One item of goods"), option(string(tax.Service), "A taxable service, an admission or parking"),
					option(string(tax.Room), "A hotel room or other stay of six months or less"), option(string(tax.Food), "Prepared food or drinks"),
					option(string(tax.Boat), "A boat")}}),
				price.node(ctx, "Price before tax", ""),
				h.If(isKind(tax.Room, tax.Food), func(ctx context.Context) h.Node {
					return pickOne(ctx, "Where is it sold?", placeHelp, place, places()...)
				}),
				h.If(food, func(ctx context.Context) h.Node {
					return h.Div(formStyle, check(ctx, "It is sold in a hotel or motel", "", inHotel),
						check(ctx, "The place serves alcohol", "It has a state licence for alcohol that is drunk there.", alcohol))
				}),
				h.If(needsRevenue, func(ctx context.Context) h.Node {
					return h.Div(formStyle,
						period.node(ctx, "Which collection period applies?", "In January keep the previous status. New businesses collect for 45 days, then use the revenue projection. Skip the first year-end review if open fewer than 45 days."),
						lastYear.node(ctx, "The place's revenue last year", "Used only for the annual test from February 1."))
				}),
				check(ctx, "The sale is exempt", "The buyer gave you a resale or exemption certificate, or the law exempts the item.", exempt),
				submitButton(ctx, "Work out the tax", c.busy)),
			c.result(ctx, "Result", func(ctx context.Context, in tax.SaleInput, out tax.Sale) h.Node {
				return saleView(ctx, c.heading, in, out)
			})))
}

func saleView(ctx context.Context, heading *h.ElRef, in tax.SaleInput, out tax.Sale) h.Node {
	lines := linesNode(ctx, out.Lines, byGovernment)
	if len(out.Lines) == 0 {
		lines = h.P(para, h.T("No tax is added, because you marked the sale as exempt. Keep the customer's certificate or the reason with your records."))
	}
	var cash h.Node
	if out.CashTotal != out.Total {
		cash = h.P(small, h.T("If the customer pays in cash, Florida lets you round the total to the nearest five cents: "+out.CashTotal.String()+"."))
	}
	return h.Section(stackTight, resultHeading(heading, "Add "+out.Tax.String()+" of tax"),
		h.Dl(ledger, ledgerItem("Price before tax", in.Price.String(), false)), lines,
		h.Dl(ledger, ledgerItem("Tax in total", out.Tax.String(), false), mainItem("The customer pays", out.Total)), cash,
		h.P(small, h.T("The tax is the customer's money. You collect it and send it to the government with your return.")))
}

type closingResult = loaded[tax.ClosingInput, tax.Closing]

func loadClosing(ctx context.Context, _ *router.Context) (closingResult, error) {
	return load(ctx, api.Closing, tax.ClosingInput{Price: 850_000_00, Mortgage: 600_000_00}), nil
}

func closingPage(ctx context.Context, _ *router.Context, data rx.Read[closingResult]) h.Node {
	in := data.Peek().In
	c := newCalc(api.Closing, data.Peek())
	price, mortgage := moneyField(int64(in.Price)), moneyField(int64(in.Mortgage))
	home, foreign, live := rx.New(in.SingleFamily), rx.New(in.ForeignSeller), rx.New(in.BuyerWillLiveThere)
	c.watch(ctx, func(t *rx.Track) { home.Get(t); foreign.Get(t); live.Get(t) })
	submit := func() {
		if readAll(price, mortgage) {
			c.run(ctx, tax.ClosingInput{Price: tax.Money(price.value()), Mortgage: tax.Money(mortgage.value()), SingleFamily: home.Peek(),
				ForeignSeller: foreign.Peek(), BuyerWillLiveThere: foreign.Peek() && live.Peek()}, c.reveal)
		}
	}
	return page("Buying property", "See the taxes that are due when a deed or a mortgage is recorded in Miami-Dade County.",
		h.Div(columns,
			c.form("The purchase", submit,
				price.node(ctx, "Price of the property", ""),
				mortgage.node(ctx, "Amount of the loan", "The debt secured by the property (the mortgage). Leave it empty if there is no loan."),
				check(ctx, "It is a single-family home and nothing else", "A house, a condominium or a cooperative unit. The county surtax does not apply to these.", home),
				check(ctx, "The seller is a foreign person", "Then you must keep back part of the price and send it to the IRS, the federal tax office.", foreign),
				h.If(foreign.Get, func(ctx context.Context) h.Node {
					return check(ctx, "You or your family will live there", "This can lower the part you keep back for homes up to $1,000,000.", live)
				}),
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
			h.P(small, h.T("The contract decides whether the buyer or the seller pays each of these. Recording fees and title insurance are not included."))),
		withheld)
}
