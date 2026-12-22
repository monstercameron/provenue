package tax

import (
	"fmt"
	"slices"
)

// ComputeYear works out the 2026 taxes of a business in Miami-Dade County, in the order the law requires: taxes that are deductible come first, then
// the income taxes that deduct them.
func ComputeYear(in YearInput) (Year, error) {
	y := yearRun{in: in}
	place, err := in.Place.index()
	if err != nil {
		return Year{}, err
	}
	for _, m := range []Money{in.Revenue, in.Expenses, in.TaxableGoods, in.RoomSales, in.FoodSales, in.RealProperty, in.Equipment, in.OwnerWages, in.RevenueLastYear} {
		if m < 0 {
			return Year{}, fmt.Errorf("tax: amounts cannot be negative")
		}
	}
	y.payroll()
	y.sales(place)
	y.property()
	profit := y.profit()
	switch in.Entity {
	case CCorporation:
		y.corporation(profit)
	case SCorporation, SoleProprietor:
		y.owner(profit)
	default:
		return Year{}, fmt.Errorf("tax: unknown legal form %q", in.Entity)
	}
	y.finish()
	if y.b.err != nil {
		return Year{}, y.b.err
	}
	return y.out, nil
}

type yearRun struct {
	in  YearInput
	out Year
	b   book
	// wages, employerTax, propertyTax and coverage are the amounts the income tax step needs.
	wages, employerTax, propertyTax Money
}

// sum adds amounts and records an overflow.
func (y *yearRun) sum(ms ...Money) Money {
	t, err := Sum(ms...)
	if err != nil && y.b.err == nil {
		y.b.err = err
	}
	return t
}

func (y *yearRun) step(label string, amount Money, note string) {
	y.out.Income = append(y.out.Income, Step{Label: label, Amount: amount, Note: note})
}

func (y *yearRun) result(label string, amount Money, note string) {
	y.out.Income = append(y.out.Income, Step{Label: label, Amount: amount, Result: true, Note: note})
}

func (y *yearRun) assume(text string) { y.out.Assumptions = append(y.out.Assumptions, text) }

func (y *yearRun) payroll() {
	var people int64
	at := map[string]int{}
	for _, g := range y.in.Payroll {
		if y.b.err != nil {
			return
		}
		p, err := ComputePayrollYear(g)
		if err != nil {
			y.b.err = err
			return
		}
		people += g.Employees
		y.wages, y.employerTax = y.sum(y.wages, p.Wages), y.sum(y.employerTax, p.EmployerTax)
		for _, l := range p.Lines {
			i, seen := at[l.Rule]
			if !seen {
				at[l.Rule] = len(y.b.lines)
				l.Base = int64(p.Wages)
				y.b.lines = append(y.b.lines, l)
				continue
			}
			have := &y.b.lines[i]
			have.Amount, have.Base = y.sum(have.Amount, l.Amount), int64(y.sum(Money(have.Base), p.Wages))
		}
	}
	if people == 0 {
		return
	}
	y.assume("Pay is the same on every payday, and each employee works for you all year. Overtime, tips, benefits and retirement plans are not included.")
	if y.b.call("AcaIsLargeEmployer", people*12, 0) == 1 && !y.in.OffersCoverage {
		y.b.add(entry{name: "Payment for not offering health coverage", gov: Federal, by: Business, form: "Letter 226-J", due: "When the IRS sends a bill",
			note: "Twelve monthly payments. Due only if at least one full-time employee bought subsidised coverage. It cannot be deducted."}, "AcaPaymentNoCoverage", people)
		if n := len(y.b.lines); y.b.err == nil {
			if err := times(&y.b.lines[n-1].Amount, 12); err != nil {
				y.b.err = err
			}
		}
		y.assume("All employees work at least 30 hours a week, and last year's headcount was the same as this year's.")
	}
}

func (y *yearRun) sales(place int64) {
	in := y.in
	if in.TaxableGoods != 0 {
		y.b.salesTax(" on goods and services", in.TaxableGoods, false)
	}
	if in.RoomSales != 0 {
		y.b.salesTax(" on rooms", in.RoomSales, false)
		y.b.roomTaxes(in.RoomSales, place)
	}
	if in.FoodSales != 0 {
		y.b.salesTax(" on food and drink", in.FoodSales, false)
		y.b.foodTaxes(in.FoodSales, place, in.InHotel, in.ServesAlcohol, in.RevenueLastYear)
	}
	if in.TaxableGoods != 0 || in.RoomSales != 0 || in.FoodSales != 0 {
		y.assume("Sales taxes are computed on the year's total. Your returns add up tax charged on each receipt, so they can differ by some cents, and by more if you sell single items for over $5,000 (the county surtax stops there).")
		y.assume("The collection allowance for filing sales tax returns on time is not subtracted.")
	}
}

func (y *yearRun) property() {
	bill := func(what string, value Money) {
		at := entry{gov: MiamiDade, by: Business, form: "Tax bill from the Tax Collector", due: "From November 1; late on April 1"}
		v := int64(value)
		for _, part := range []struct {
			name, rule string
			args       []int64
		}{
			{"schools", "PropertyTaxSchools2026", []int64{v}},
			{"county", "PropertyTaxCounty2026", []int64{v, y.in.Area}},
			{"city or unincorporated area", "PropertyTaxCity2026", []int64{v, y.in.Area}},
			{"regional districts", "PropertyTaxRegional2026", []int64{v}},
		} {
			e := at
			e.name = "Property tax on " + what + ": " + part.name
			y.propertyTax = y.sum(y.propertyTax, y.b.add(e, part.rule, part.args...))
		}
	}
	if y.in.RealProperty != 0 {
		bill("land and buildings", y.in.RealProperty)
	}
	if y.in.Equipment != 0 {
		if taxable := y.b.call("FloridaTangibleTaxableValue", int64(y.in.Equipment)); taxable != 0 {
			bill("equipment", Money(taxable))
		} else if y.b.err == nil {
			y.assume("Equipment worth $25,000 or less is not taxed, if you file Form DR-405 on time.")
		}
	}
	if y.in.RealProperty != 0 || y.in.Equipment != 0 {
		y.assume("Property tax is shown before the discount for paying early (4% in November) and without fees such as waste collection that appear on the same bill.")
	}
}

// profit lists the steps from revenue to income before income taxes.
func (y *yearRun) profit() Money {
	in := y.in
	y.step("Revenue", in.Revenue, "Without the sales taxes collected from customers.")
	y.step("Business expenses", -in.Expenses, "")
	if y.wages != 0 {
		y.step("Wages", -y.wages, "")
		y.step("Employer's payroll taxes", -y.employerTax, "")
	}
	if y.propertyTax != 0 {
		y.step("Property taxes", -y.propertyTax, "")
	}
	p := y.sum(in.Revenue, -in.Expenses, -y.wages, -y.employerTax, -y.propertyTax)
	y.result("Profit before income taxes", p, "")
	y.assume("All expenses you entered are deductible this year. Credits, losses from earlier years and special deductions are not included.")
	return p
}

func (y *yearRun) corporation(profit Money) {
	var f Factors
	if y.in.MultiState != nil {
		f = *y.in.MultiState
	}
	fraction := y.b.call("FloridaApportionmentFraction", int64(f.SalesFlorida), int64(f.SalesEverywhere), int64(f.PropertyFlorida), int64(f.PropertyEverywhere),
		int64(f.PayrollFlorida), int64(f.PayrollEverywhere))
	state := y.b.add(entry{name: "Florida corporate income tax", gov: Florida, by: Business, form: "Form F-1120", due: "May 1, 2027",
		note: "Computed first, because the federal tax allows a deduction for it."}, "FloridaCorporateIncomeTax", int64(profit), fraction)
	y.step("Florida corporate income tax", -state, "Deductible for the federal tax, but not for Florida's own.")
	y.result("Federal taxable income", y.sum(profit, -state), "")
	federal := y.b.add(entry{name: "Federal corporate income tax", gov: Federal, by: Business, form: "Form 1120", due: "April 15, 2027",
		note: "Estimated payments are due on April 15, June 15, September 15 and December 15, 2026."}, "FederalCorporateTaxAfterFlorida", int64(profit), fraction)
	y.step("Federal corporate income tax", -federal, "")
	y.result("Profit after income taxes", y.sum(profit, -state, -federal), "")
	if y.in.MultiState == nil {
		y.assume("The corporation does business only in Florida.")
	}
	y.assume("Dividends are not included. Owners pay their own tax on them.")
}

func (y *yearRun) owner(profit Money) {
	in, st := y.in, y.in.OwnerStatus
	const form, due = "Form 1040", "April 15, 2027"
	at := func(name, form, note string) entry {
		return entry{name: name, gov: Federal, by: Owner, form: form, due: due, note: note}
	}
	var se int64
	business := int64(profit)
	if in.Entity == SoleProprietor {
		gain := int64(max(profit, 0))
		se = int64(y.b.add(at("Self-employment tax", "Schedule SE", "Social Security and Medicare for the owner."), "SelfEmploymentTax", gain, int64(in.OwnerWages)))
		y.b.addNonzero(at("Additional Medicare Tax", "Form 8959", "On the owner's wages and business earnings together. Tax an employer already withheld counts as paid."),
			"AdditionalMedicareLiability", int64(in.OwnerWages), y.b.call("SelfEmploymentNetEarnings", gain), st)
		business = y.b.call("QualifiedBusinessIncome", int64(profit), se)
		y.step("Self-employment tax", -Money(se), "Half of it is deducted from the owner's income.")
	} else {
		y.b.addNonzero(at("Additional Medicare Tax", "Form 8959", "On the owner's wages. Tax an employer already withheld counts as paid."),
			"AdditionalMedicareLiability", int64(in.OwnerWages), 0, st)
		y.assume("The S corporation pays no income tax itself. One owner holds all shares, takes a reasonable salary (included in the payroll) and reports the profit on their own return.")
	}
	loss := y.b.call("ExcessBusinessLoss", int64(max(-profit, 0)), 0, flag(st == 1))
	if loss != 0 {
		y.step("Loss that cannot be used this year", Money(loss), "Carried to later years.")
	}
	income := y.sum(profit, Money(loss), in.OwnerOtherIncome)
	y.step("Owner's other income", in.OwnerOtherIncome, "")
	before := y.b.call("OwnerTaxableIncome", int64(income), se, 0, st)
	y.result("Taxable income before the business income deduction", Money(before), "After the standard deduction.")
	qbi := y.b.call("QbiDeduction", max(business, 0), int64(y.wages), 0, before, 0, st, flag(in.ServiceBusiness), 1)
	y.step("Business income deduction", -Money(qbi), "Up to 20% of qualified business income.")
	taxable := y.b.call("OwnerTaxableIncome", int64(income), se, qbi, st)
	y.result("Owner's taxable income", Money(taxable), "")
	without := y.b.call("IndividualIncomeTax", y.b.call("OwnerTaxableIncome", int64(in.OwnerOtherIncome), 0, 0, st), st)
	tax := y.b.add(at("Owner's income tax", form, "On the owner's whole return, including other income."), "IndividualIncomeTax", taxable, st)
	y.result("Owner's income tax", tax, "")
	y.step("Part caused by this business", y.sum(tax, -Money(without)), "The tax above less the tax the owner would pay without the business.")
	y.assume("Florida has no personal income tax.")
	y.assume("The owner takes part in the business, uses the standard deduction, and has no capital gains, dependents or credits. The alternative minimum tax is not checked.")
	y.assume("The deduction limit for higher incomes counts the wages paid but not the cost of buildings and equipment, which can only raise it.")
}

func (y *yearRun) finish() {
	y.assume("Not included: the local business tax, licence fees, and taxes on particular products such as fuel, alcohol and tobacco. The portal's rule list has calculators for many of them.")
	y.out.Lines = y.b.lines
	for _, g := range []Government{Federal, Florida, MiamiDade} {
		of := func(ps ...Party) Money {
			return y.b.total(func(l Line) bool { return l.Government == g && slices.Contains(ps, l.PaidBy) })
		}
		t := GovernmentTotal{Government: g, Business: of(Business), Owner: of(Owner), Collected: of(Customer, Employee)}
		y.out.Totals = append(y.out.Totals, t)
		y.out.Business, y.out.Owner, y.out.Collected = y.sum(y.out.Business, t.Business), y.sum(y.out.Owner, t.Owner), y.sum(y.out.Collected, t.Collected)
	}
	y.out.Calendar = calendar(y.in, y.b.lines)
}
