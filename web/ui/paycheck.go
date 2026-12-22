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

// filingStatuses are the three boxes in step 1(c) of Form W-4, in the kernel's order.
var filingStatuses = []string{"Single, or married filing separately", "Married filing jointly", "Head of household"}

// newEmployerRate is Florida's reemployment tax rate for an employer without a rate of its own yet, per 100,000.
const newEmployerRate = 2700

// paydays are the pay periods in a year that the withholding tables know.
func paydays() []kit.Option {
	return []kit.Option{option("52", "Every week"), option("26", "Every two weeks"), option("24", "Twice a month"), option("12", "Once a month")}
}

func paydayCount(s string) tax.PayFrequency {
	switch s {
	case "52":
		return tax.Weekly
	case "24":
		return tax.Semimonthly
	case "12":
		return tax.Monthly
	}
	return tax.Biweekly
}

func reemploymentField(v int64) *numField { return newNumField(units["rate"], v, 100, 6400) }

const reemploymentHelp = "Florida calls its unemployment insurance reemployment tax. New employers pay 2.7%. Later the state sends you your own rate."

type paycheckResult = loaded[tax.PaycheckInput, tax.Paycheck]

func loadPaycheck(ctx context.Context, _ *router.Context) (paycheckResult, error) {
	return load(ctx, api.Paycheck, tax.PaycheckInput{Wages: 2_000_00, YTDWages: 24_000_00, Frequency: tax.Biweekly, ReemploymentRate: newEmployerRate}), nil
}

func paycheckPage(ctx context.Context, _ *router.Context, data rx.Read[paycheckResult]) h.Node {
	first := data.Peek()
	in := first.In
	c := newCalc(api.Paycheck, first)
	wages, ytd, deferral := moneyField(int64(in.Wages)), moneyField(int64(in.YTDWages)), moneyField(int64(in.Deferral))
	payday, status := rx.New("26"), newChoiceField(filingStatuses, int64(in.W4.Status))
	twoJobs, exempt := rx.New(in.W4.TwoJobs), rx.New(in.ClaimsExempt)
	credits, other, deductions, extra := moneyField(0), moneyField(0), moneyField(0), moneyField(0)
	rate := reemploymentField(in.ReemploymentRate)
	more := rx.New(false)
	c.watch(ctx, func(t *rx.Track) { twoJobs.Get(t); exempt.Get(t) })

	submit := func() {
		if !readAll(wages, deferral, ytd, credits, other, deductions, extra, rate) {
			if !readAll(credits, other, deductions, extra) {
				more.Set(true)
			}
			return
		}
		c.run(ctx, tax.PaycheckInput{Wages: tax.Money(wages.value()), Deferral: tax.Money(deferral.value()), YTDWages: tax.Money(ytd.value()), Frequency: paydayCount(payday.Peek()),
			W4: tax.W4{Status: tax.WithholdingStatus(status.value()), TwoJobs: twoJobs.Peek(), Credits: tax.Money(credits.value()), OtherIncome: tax.Money(other.value()),
				Deductions: tax.Money(deductions.value()), Extra: tax.Money(extra.value())}, ClaimsExempt: exempt.Peek(), ReemploymentRate: rate.value()}, c.reveal)
	}
	return page("One paycheck", "See what is taken out of an employee's pay, what the employee receives, and what the paycheck costs you.",
		h.Div(columns,
			c.form("The paycheck", submit,
				wages.node(ctx, "Pay before taxes", "Everything earned in this paycheck, also the part that goes into a retirement plan."),
				deferral.node(ctx, "Part that goes into a 401(k) plan", "Only what the employee puts in before tax. It lowers the income tax taken out, but not the other taxes. Leave out Roth and catch-up contributions."),
				ytd.node(ctx, "Already paid this year", "What you, or the previous owner of the business, paid this employee earlier this year, before taxes. Some taxes stop once a yearly limit is reached."),
				pickOne(ctx, "How often you pay", "", payday, paydays()...),
				status.node(ctx, "Filing status", "From the employee's Form W-4, step 1(c). Form W-4 tells you how much income tax to take out."),
				kit.Disclosure(ctx, kit.DisclosureOpts{Summary: kit.Lit("The rest of Form W-4"), State: more, Quiet: true, Body: func(ctx context.Context) h.Node {
					return h.Div(formStyle,
						check(ctx, "Two jobs, or a spouse who works", "Step 2(c) is ticked.", twoJobs),
						credits.node(ctx, "Credits for children and other dependents", "Step 3, for the whole year."),
						other.node(ctx, "Other income", "Step 4(a), for the whole year."),
						deductions.node(ctx, "Deductions", "Step 4(b), for the whole year."),
						extra.node(ctx, "Extra tax to take out", "Step 4(c), for each paycheck."),
						check(ctx, "Exempt from withholding", "The employee claims exemption for this year. No income tax is taken out then.", exempt))
				}}),
				rate.node(ctx, "Your Florida reemployment tax rate", reemploymentHelp),
				submitButton(ctx, "Work out this paycheck", c.busy)),
			c.result(ctx, "Result", func(ctx context.Context, in tax.PaycheckInput, out tax.Paycheck) h.Node {
				return paycheckView(ctx, c.heading, in, out)
			})))
}

func paycheckView(ctx context.Context, heading *h.ElRef, _ tax.PaycheckInput, out tax.Paycheck) h.Node {
	of := func(p tax.Party) []tax.Line {
		return linesOf(out.Lines, func(l tax.Line) bool { return l.PaidBy == p })
	}
	var saved h.Node
	if out.Deferral != 0 {
		saved = h.Dl(ledger, ledgerItem("Goes into the 401(k) plan", out.Deferral.String(), false))
	}
	return h.Div(stackWide,
		h.Section(stackTight, resultHeading(heading, "The employee receives "+out.Net.String()),
			h.Dl(ledger, ledgerItem("Pay before taxes", out.Gross.String(), false)),
			saved, linesNode(ctx, of(tax.Employee), byGovernment),
			h.Dl(ledger, ledgerItem("Taxes taken out in total", out.Withheld.String(), false), mainItem("Pay after taxes", out.Net)),
			h.P(small, h.T("You send the amounts taken out to the government. They are the employee's money, not a cost of yours."))),
		h.Section(stackTight, h.H3(h2Style, h.T("The paycheck costs you "+out.EmployerCost.String())),
			h.Dl(ledger, ledgerItem("Pay before taxes", out.Gross.String(), false)),
			linesNode(ctx, of(tax.Business), byGovernment),
			h.Dl(ledger, ledgerItem("Your own payroll taxes", out.EmployerTax.String(), false), mainItem("Total cost", out.EmployerCost))),
		openNode(out.Lines, out.OpenConditions))
}
