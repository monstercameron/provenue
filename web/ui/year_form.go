package ui

import (
	"context"
	"math"
	"slices"
	"strconv"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"

	"github.com/monstercameron/provenue/tax"
)

// ownerStatuses are the filing statuses of a personal tax return, in the kernel's order.
var ownerStatuses = []string{"Single", "Married filing jointly", "Head of household", "Married filing separately"}

func entityName(e tax.Entity) string {
	switch e {
	case tax.CCorporation:
		return "C corporation"
	case tax.SCorporation:
		return "S corporation"
	}
	return "Sole proprietor"
}

// team is a group of employees with the same pay.
type team struct {
	id     int
	people *numField
	wages  *numField
	payday *rx.Signal[string]
	status *choiceField
	// deferral and earlier are the 401(k) deferral of the year and the pay from a previous owner. more shows them.
	deferral, earlier *numField
	more              *rx.Signal[bool]
}

// yearForm holds the answers of the guided form. It lives as long as the page, so going back a step loses nothing.
type yearForm struct {
	areas []string

	entity            *rx.Signal[string]
	service           *rx.Signal[bool]
	largeGroup        *choiceField
	revenue, expenses *numField
	multiState        *rx.Signal[bool]
	factors           [6]*numField

	hasPeople *rx.Signal[bool]
	teams     *rx.Signal[[]*team]
	nextTeam  int
	rate      *numField
	coverage  *rx.Signal[bool]
	// These three decide the payment for not offering coverage. Empty means "not stated", and then the answer says that the payment is left out.
	subsidyMonths, averageLastYear, fullTime *numField

	goods, rooms, food *numField
	place              *rx.Signal[string]
	inHotel, alcohol   *rx.Signal[bool]
	open               *openFields

	area *choiceField
	// property is the taxable value for all taxes but the schools' and schoolValue the one for the schools.
	property, schoolValue, equipment *numField

	ownerStatus              *choiceField
	ownerIncome, ownerSalary *numField
}

// groupAnswers are the answers to the question about a very large group, in the order shown.
var groupAnswers = []tax.Answer{tax.No, tax.Yes}

// newYearForm fills the form. An area that is not in the list is left unchosen (slices.Index gives -1), so that the reader has to pick one.
func newYearForm(in tax.YearInput, areas []string) *yearForm {
	f := &yearForm{areas: areas, entity: rx.New(string(in.Entity)), service: rx.New(in.ServiceBusiness),
		largeGroup: newChoiceField([]string{"No", "Yes"}, int64(slices.Index(groupAnswers, in.MinimumTaxGroup))),
		revenue:    moneyField(int64(in.Revenue)), expenses: moneyField(int64(in.Expenses)), multiState: rx.New(in.MultiState != nil),
		hasPeople: rx.New(len(in.Payroll) > 0), teams: rx.NewEqual[[]*team](nil, nil), rate: reemploymentField(newEmployerRate), coverage: rx.New(in.OffersCoverage),
		subsidyMonths: newOptionalField(unitCount, in.SubsidyMonths, 12), averageLastYear: newOptionalField(unitCount, in.AverageLastYear, 5_000_000), fullTime: newOptionalField(unitCount, in.FullTimeEmployees, 5_000_000),
		goods: moneyField(int64(in.TaxableGoods)), rooms: moneyField(int64(in.RoomSales)), food: moneyField(int64(in.FoodSales)),
		place: rx.New(string(in.Place)), inHotel: rx.New(in.InHotel), alcohol: rx.New(in.ServesAlcohol),
		open: newOpenFields([]tax.Opened{tax.OpenBefore, tax.OpenNew}, []string{"Since last year or longer", "It opened this year"}, in.Opened, in.RevenueLastYear, in.First45Days, in.First45DaysFood, in.Veterans),
		area: newChoiceField(areaLabels(areas), int64(slices.Index(areas, in.Area))), property: moneyField(int64(in.RealProperty)), schoolValue: newOptionalField(unitMoney, (*int64)(in.RealPropertySchools), math.MaxInt64), equipment: moneyField(int64(in.Equipment)),
		ownerStatus: newChoiceField(ownerStatuses, in.OwnerStatus), ownerIncome: moneyField(int64(in.OwnerOtherIncome)), ownerSalary: moneyField(int64(in.OwnerWages))}
	var m tax.Factors
	if in.MultiState != nil {
		m = *in.MultiState
	}
	for i, v := range []tax.Money{m.SalesFlorida, m.SalesEverywhere, m.PropertyFlorida, m.PropertyEverywhere, m.PayrollFlorida, m.PayrollEverywhere} {
		f.factors[i] = moneyField(int64(v))
	}
	for _, g := range in.Payroll {
		f.rate.set(g.ReemploymentRate)
		f.addTeam(g)
	}
	if len(in.Payroll) == 0 {
		f.addTeam(tax.PayrollYearInput{Employees: 1, Frequency: tax.Biweekly})
	}
	return f
}

// areaLabels are the names shown for the areas, in the same order. It writes out the one abbreviation in the county's list.
func areaLabels(areas []string) []string {
	out := make([]string, len(areas))
	for i, a := range areas {
		out[i] = strings.Replace(a, "Uninc. County", "Unincorporated county", 1)
	}
	return out
}

func (f *yearForm) addTeam(g tax.PayrollYearInput) {
	f.nextTeam++
	t := &team{id: f.nextTeam, people: newNumField(unitCount, g.Employees, 1, 100_000), wages: moneyField(int64(g.AnnualWages)),
		payday: rx.New(strconv.FormatInt(int64(g.Frequency), 10)), status: newChoiceField(filingStatuses, int64(g.W4.Status)),
		deferral: moneyField(int64(g.Deferral)), earlier: moneyField(int64(g.PredecessorWages)), more: rx.New(g.Deferral != 0 || g.PredecessorWages != 0)}
	f.teams.Set(append(append([]*team{}, f.teams.Peek()...), t))
}

func (f *yearForm) removeTeam(id int) {
	var rest []*team
	for _, t := range f.teams.Peek() {
		if t.id != id {
			rest = append(rest, t)
		}
	}
	f.teams.Set(rest)
}

func (f *yearForm) isEntity(e tax.Entity) rx.Getter[bool] {
	return func(t *rx.Track) bool { return f.entity.Get(t) == string(e) }
}

// typed reports whether an amount field holds something other than zero, so that questions about it can appear.
func typed(f *numField) rx.Getter[bool] {
	return func(t *rx.Track) bool {
		f.text.Get(t)
		v, wrong := f.check()
		return wrong == "" && v != 0
	}
}

func either(a, b rx.Getter[bool]) rx.Getter[bool] {
	return func(t *rx.Track) bool { x, y := a(t), b(t); return x || y }
}

func both(a, b rx.Getter[bool]) rx.Getter[bool] {
	return func(t *rx.Track) bool { x, y := a(t), b(t); return x && y }
}

// The steps of the form, in order.
const (
	stepBusiness = iota
	stepMoney
	stepPeople
	stepSales
	stepProperty
	stepOwner
	stepReview
)

// fields are the number fields of a step that count at the moment. Hidden questions are left out.
func (f *yearForm) fields(step int) []*numField {
	switch step {
	case stepMoney:
		fs := []*numField{f.revenue, f.expenses}
		if f.usesFactors() {
			fs = append(fs, f.factors[:]...)
		}
		return fs
	case stepPeople:
		if !f.hasPeople.Peek() {
			return nil
		}
		var fs []*numField
		for _, t := range f.teams.Peek() {
			fs = append(fs, t.people, t.wages, t.deferral, t.earlier)
		}
		if !f.coverage.Peek() {
			fs = append(fs, f.averageLastYear, f.subsidyMonths, f.fullTime)
		}
		return append(fs, f.rate)
	case stepSales:
		fs := []*numField{f.goods, f.rooms, f.food}
		if f.asksAge() {
			fs = append(fs, f.open.fields(true)...)
		}
		return fs
	case stepProperty:
		if f.property.value() != 0 {
			return []*numField{f.property, f.schoolValue, f.equipment}
		}
		return []*numField{f.property, f.equipment}
	case stepOwner:
		if f.entity.Peek() != string(tax.CCorporation) {
			return []*numField{f.ownerIncome, f.ownerSalary}
		}
	}
	return nil
}

// valid checks a step and shows what is wrong with it.
func (f *yearForm) valid(step int) bool {
	ok := readAll(f.fields(step)...)
	switch {
	case step == stepProperty && f.asksArea():
		if f.property.value() != 0 && f.schoolValue.stated() == nil {
			f.schoolValue.problem.Set("Enter the value for school taxes. If the notice shows the same value for all taxes, enter it again.")
			ok = false
		}
		return f.area.read() && ok
	case step == stepBusiness && f.entity.Peek() == string(tax.CCorporation):
		return f.largeGroup.read() && ok
	case step == stepSales && f.asksAge():
		return f.open.opened.read() && ok
	}
	return ok
}

func (f *yearForm) asksArea() bool {
	return len(f.areas) > 0 && (f.property.value() != 0 || f.equipment.value() != 0)
}

func (f *yearForm) usesFactors() bool {
	return f.multiState.Peek() && f.entity.Peek() == string(tax.CCorporation)
}

// asksAge reports whether the homeless and domestic violence tax may be due: food, alcohol, no hotel, and none of the three cities with a tax of their own.
func (f *yearForm) asksAge() bool {
	return f.food.value() != 0 && f.alcohol.Peek() && !f.inHotel.Peek() && f.place.Peek() == string(tax.Elsewhere)
}

// input turns the answers into the question for the service. Answers to hidden questions are left out.
func (f *yearForm) input() tax.YearInput {
	money := func(n *numField) tax.Money { return tax.Money(n.value()) }
	in := tax.YearInput{Year: tax.OnlyYear, Entity: tax.Entity(f.entity.Peek()), Revenue: money(f.revenue), Expenses: money(f.expenses),
		TaxableGoods: money(f.goods), RoomSales: money(f.rooms), FoodSales: money(f.food), Place: tax.Place(f.place.Peek()),
		RealProperty: money(f.property), Equipment: money(f.equipment)}
	if in.RealProperty != 0 {
		in.RealPropertySchools = (*tax.Money)(f.schoolValue.stated())
	}
	if f.asksArea() {
		in.Area = f.areas[f.area.value()]
	}
	if f.usesFactors() {
		n := f.factors
		in.MultiState = &tax.Factors{SalesFlorida: money(n[0]), SalesEverywhere: money(n[1]), PropertyFlorida: money(n[2]), PropertyEverywhere: money(n[3]),
			PayrollFlorida: money(n[4]), PayrollEverywhere: money(n[5])}
	}
	if f.hasPeople.Peek() {
		in.OffersCoverage = f.coverage.Peek()
		if !in.OffersCoverage {
			in.AverageLastYear, in.SubsidyMonths, in.FullTimeEmployees = f.averageLastYear.stated(), f.subsidyMonths.stated(), f.fullTime.stated()
		}
		for _, t := range f.teams.Peek() {
			in.Payroll = append(in.Payroll, tax.PayrollYearInput{Employees: t.people.value(), AnnualWages: money(t.wages), Frequency: paydayCount(t.payday.Peek()),
				W4: tax.W4{Status: tax.WithholdingStatus(t.status.value())}, Deferral: money(t.deferral), PredecessorWages: money(t.earlier), ReemploymentRate: f.rate.value()})
		}
	}
	if in.FoodSales != 0 {
		in.InHotel, in.ServesAlcohol = f.inHotel.Peek(), f.alcohol.Peek()
		if f.asksAge() {
			in.Opened, in.Veterans = f.open.age(), f.open.veterans.Peek()
			switch in.Opened {
			case tax.OpenBefore:
				in.RevenueLastYear = money(f.open.lastYear)
			case tax.OpenNew:
				in.First45Days, in.First45DaysFood = money(f.open.first45), money(f.open.firstFood)
			}
		}
	}
	if in.Entity == tax.CCorporation && f.largeGroup.pick.Peek() != "" {
		in.MinimumTaxGroup = groupAnswers[f.largeGroup.value()]
	}
	if in.Entity != tax.CCorporation {
		in.OwnerStatus, in.OwnerOtherIncome, in.OwnerWages, in.ServiceBusiness = f.ownerStatus.value(), money(f.ownerIncome), money(f.ownerSalary), f.service.Peek()
	}
	return in
}

func (f *yearForm) businessStep(ctx context.Context) h.Node {
	entity := func(e tax.Entity, label, text string) kit.Option {
		return kit.Option{Value: string(e), Label: kit.Lit(label), Description: kit.Lit(text)}
	}
	return h.Div(formStyle,
		kit.RadioGroup(ctx, kit.RadioGroupOpts{Legend: kit.Lit("What is the legal form of the business?"), Value: f.entity, Layout: kit.RadioCards, Options: []kit.Option{
			entity(tax.SoleProprietor, "Sole proprietor", "You own it alone and have not chosen to be taxed as a corporation. A one-owner limited liability company (LLC) usually counts as this."),
			entity(tax.SCorporation, "S corporation", "The corporation pays no income tax itself. The profit goes on the owner's own return."),
			entity(tax.CCorporation, "C corporation", "The corporation pays its own income tax. This is the ordinary form of a corporation."),
		}}),
		h.If(func(t *rx.Track) bool { return f.entity.Get(t) != string(tax.CCorporation) }, func(ctx context.Context) h.Node {
			return check(ctx, "It works in health, law, accounting, consulting, finance or a similar field", "Owners in these fields lose a deduction when their income is high.", f.service)
		}),
		h.If(f.isEntity(tax.CCorporation), func(ctx context.Context) h.Node {
			return f.largeGroup.node(ctx, "Does it belong to a very large group of companies?",
				"Say yes if all companies under common control ever had together, on average over three years since 2021, more than $1,000,000,000 a year of income in their financial statements. Such a corporation may owe a federal minimum tax that we cannot work out.")
		}))
}

func (f *yearForm) moneyStep(ctx context.Context) h.Node {
	names := []string{"Sales in Florida", "Sales everywhere", "Property in Florida", "Property everywhere", "Payroll in Florida", "Payroll everywhere"}
	return h.Div(formStyle,
		f.revenue.node(ctx, "Income in 2026", "All income of the business, without the sales tax you collect."),
		f.expenses.node(ctx, "Expenses in 2026", "Costs you can deduct, such as rent, supplies and insurance. Leave out wages, payroll taxes, property tax and income tax: we add those."),
		h.If(f.isEntity(tax.CCorporation), func(ctx context.Context) h.Node {
			return check(ctx, "The corporation also pays income tax in another state", "Then Florida taxes only a share of the profit.", f.multiState)
		}),
		h.If(both(f.isEntity(tax.CCorporation), f.multiState.Get), func(ctx context.Context) h.Node {
			items := []h.Item{pair}
			for i, n := range f.factors {
				items = append(items, n.node(ctx, names[i], ""))
			}
			return kit.Fieldset(ctx, kit.FieldsetOpts{Common: kit.Common{Description: kit.Lit("Florida's share is worked out from these six amounts for the year.")},
				Legend: kit.Lit("Florida's share"), Body: func(context.Context) h.Node { return h.Div(items...) }})
		}))
}

func (f *yearForm) peopleStep(ctx context.Context) h.Node {
	return h.Div(formStyle,
		check(ctx, "The business has employees", "An owner who gets a salary from their own corporation counts as an employee.", f.hasPeople),
		h.If(f.hasPeople.Get, func(ctx context.Context) h.Node {
			return h.Div(formStyle,
				h.P(para, h.T("Put people with the same yearly pay in one group.")),
				h.ForValues(f.teams.Get, func(ctx context.Context, t *team) h.Node { return f.teamNode(ctx, t) }),
				h.Div(row, kit.Button(ctx, kit.ButtonOpts{Label: kit.Lit("Add another group"), Variant: kit.Outline, Flat: true, OnClick: func() {
					f.addTeam(tax.PayrollYearInput{Employees: 1, Frequency: tax.Biweekly})
				}})),
				f.rate.node(ctx, "Your Florida reemployment tax rate", reemploymentHelp),
				check(ctx, "We offer health coverage to at least 95% of our full-time employees, or to all but five", "Employers with 50 or more full-time employees can owe a payment if they do not.", f.coverage),
				h.If(func(t *rx.Track) bool { return !f.coverage.Get(t) }, f.coverageNode))
		}))
}

// coverageNode asks for the facts behind the payment for not offering health coverage.
func (f *yearForm) coverageNode(ctx context.Context) h.Node {
	return h.Div(formStyle,
		h.P(small, h.T("Leave a field empty if you do not know the number. The answer then says that this payment is not included.")),
		f.averageLastYear.node(ctx, "Average number of full-time employees last year", "Full-time is 30 hours a week or more. Count part-time hours as full-time employees too: 120 hours a month are one. A new business enters what it expects for this year."),
		f.subsidyMonths.node(ctx, "Months with a subsidized plan", "In how many months of 2026 did a full-time employee have a subsidized plan from the health insurance Marketplace? You get a notice about it. Enter zero if there was none."),
		f.fullTime.node(ctx, "Full-time employees in each of these months", "Only people who work 30 hours a week or more."))
}

func (f *yearForm) teamNode(ctx context.Context, t *team) h.Node {
	var remove h.Node
	if len(f.teams.Peek()) > 1 {
		remove = h.Div(row, kit.Button(ctx, kit.ButtonOpts{Label: kit.Lit("Remove this group"), Variant: kit.Ghost, Flat: true, OnClick: func() { f.removeTeam(t.id) }}))
	}
	return kit.Fieldset(ctx, kit.FieldsetOpts{Legend: kit.Lit("Group of employees"), Body: func(ctx context.Context) h.Node {
		return h.Div(formStyle, h.Div(pair,
			t.people.node(ctx, "Number of people", ""),
			t.wages.node(ctx, "Yearly pay of each", "Before taxes."),
			pickOne(ctx, "How often you pay them", "", t.payday, paydays()...),
			t.status.node(ctx, "Filing status on Form W-4", "")),
			kit.Disclosure(ctx, kit.DisclosureOpts{Summary: kit.Lit("A 401(k) plan, or a business you took over"), State: t.more, Quiet: true, Body: func(ctx context.Context) h.Node {
				return h.Div(formStyle,
					t.deferral.node(ctx, "Each puts into a 401(k) plan in the year", "Only from their pay and before tax, at most $24,500. Leave out Roth and catch-up contributions."),
					t.earlier.node(ctx, "Paid to each this year by the previous owner", "Only if you took over a business this year and these people came with it. It counts against yearly limits."))
			}}), remove)
	}})
}

func (f *yearForm) salesStep(ctx context.Context) h.Node {
	return h.Div(formStyle,
		h.P(para, h.T("Enter only sales on which you must charge sales tax, for the whole year and without the tax. Leave a field at zero if it does not apply.")),
		f.goods.node(ctx, "Goods and taxable services", "Most services are not taxed in Florida. Examples of taxed ones are commercial cleaning, security and parking."),
		f.rooms.node(ctx, "Rooms", "Hotel rooms and other stays of six months or less."),
		f.food.node(ctx, "Prepared food and drinks", ""),
		h.If(either(typed(f.rooms), typed(f.food)), func(ctx context.Context) h.Node {
			return pickOne(ctx, "Where are they sold?", placeHelp, f.place, places()...)
		}),
		h.If(typed(f.food), func(ctx context.Context) h.Node {
			return h.Div(formStyle, check(ctx, "The food is sold in a hotel or motel", "", f.inHotel),
				check(ctx, "The place serves alcohol", "It has a state licence for alcohol that is drunk there.", f.alcohol))
		}),
		h.If(both(typed(f.food), func(t *rx.Track) bool {
			a, b, p := f.alcohol.Get(t), f.inHotel.Get(t), f.place.Get(t)
			return a && !b && p == string(tax.Elsewhere)
		}), func(ctx context.Context) h.Node { return f.open.node(ctx, true) }))
}

func (f *yearForm) propertyStep(ctx context.Context) h.Node {
	area := h.Node(h.P(small, h.T("The list of places is not available, so property tax cannot be computed now.")))
	if len(f.areas) > 0 {
		area = f.area.node(ctx, "Where is the property?", "Tax rates differ between cities. Areas outside any city are called unincorporated. The number is the code printed on the tax bill.")
	}
	return h.Div(formStyle,
		f.property.node(ctx, "Taxable value of land and buildings the business owns", "It is on the yearly notice from the Property Appraiser, the county office that values property. Take the value for the county, the city and the other taxes that are not for schools. Enter zero if you rent."),
		h.If(typed(f.property), func(ctx context.Context) h.Node {
			return f.schoolValue.node(ctx, "Taxable value for school taxes", "The notice shows it apart. It is often higher, because the limit of 10% on yearly increases does not count for school taxes.")
		}),
		f.equipment.node(ctx, "Value of furniture, machines and tools", "What they are worth now, not what you paid. Do not count goods you hold for sale."),
		h.If(either(typed(f.property), typed(f.equipment)), func(context.Context) h.Node { return area }))
}

func (f *yearForm) ownerStep(ctx context.Context) h.Node {
	return h.Div(h.IfElse(f.isEntity(tax.CCorporation),
		func(context.Context) h.Node {
			return h.P(para, h.T("There is nothing to fill in here. A C corporation pays its own income tax, so the owner's return is not needed."))
		},
		func(ctx context.Context) h.Node {
			return h.Div(formStyle,
				f.ownerStatus.node(ctx, "Filing status of the owner", "The status on the owner's own tax return, Form 1040."),
				f.ownerIncome.node(ctx, "Other income of the owner", "Income besides the profit of this business. For a joint return, count both people. If your S corporation pays you a salary, include it."),
				f.ownerSalary.node(ctx, "Part of that income that is wages", "Pay from an employer, including a salary from your own S corporation."))
		}))
}

// answers lists what the reader has said, for the last look before computing.
func (f *yearForm) answers() []reviewPart {
	in := f.input()
	yes := func(b bool) string { return formatArg("flag", nil, boolArg(b)) }
	parts := []reviewPart{{step: stepBusiness, title: "Business", rows: [][2]string{{"Legal form", entityName(in.Entity)}}},
		{step: stepMoney, title: "Income and expenses", rows: [][2]string{{"Income", in.Revenue.String()}, {"Expenses", in.Expenses.String()}}}}
	if in.MultiState != nil {
		parts[1].rows = append(parts[1].rows, [2]string{"Also taxed in another state", yes(true)})
	}
	people := reviewPart{step: stepPeople, title: "People"}
	for _, g := range in.Payroll {
		people.rows = append(people.rows, [2]string{unitCount.format(g.Employees) + " at", g.AnnualWages.String() + " a year"})
	}
	if len(in.Payroll) == 0 {
		people.rows = [][2]string{{"Employees", "None"}}
	} else {
		people.rows = append(people.rows, [2]string{"Reemployment tax rate", units["rate"].format(f.rate.value())}, [2]string{"Offers health coverage", yes(in.OffersCoverage)})
		if !in.OffersCoverage {
			count := func(v *int64) string {
				if v == nil {
					return "Not stated"
				}
				return unitCount.format(*v)
			}
			people.rows = append(people.rows, [2]string{"Full-time employees last year", count(in.AverageLastYear)}, [2]string{"Months with a subsidized plan", count(in.SubsidyMonths)},
				[2]string{"Full-time employees in these months", count(in.FullTimeEmployees)})
		}
	}
	sales := reviewPart{step: stepSales, title: "Taxable sales", rows: [][2]string{{"Goods and services", in.TaxableGoods.String()}, {"Rooms", in.RoomSales.String()}, {"Food and drinks", in.FoodSales.String()}}}
	if in.RoomSales != 0 || in.FoodSales != 0 {
		for _, o := range places() {
			if o.Value == string(in.Place) {
				name, _ := o.Label.Literal()
				sales.rows = append(sales.rows, [2]string{"Place", name})
			}
		}
	}
	property := reviewPart{step: stepProperty, title: "Property", rows: [][2]string{{"Land and buildings", in.RealProperty.String()}, {"Equipment", in.Equipment.String()}}}
	if v := in.RealPropertySchools; v != nil {
		property.rows = slices.Insert(property.rows, 1, [2]string{"The same for school taxes", v.String()})
	}
	if in.RealProperty != 0 || in.Equipment != 0 {
		property.rows = append(property.rows, [2]string{"Area", f.area.label()})
	}
	parts = append(parts, people, sales, property)
	if in.Entity != tax.CCorporation {
		parts = append(parts, reviewPart{step: stepOwner, title: "Owner", rows: [][2]string{{"Filing status", f.ownerStatus.label()},
			{"Other income", in.OwnerOtherIncome.String()}, {"Of that, wages", in.OwnerWages.String()}}})
	}
	return parts
}

// reviewPart is one step's answers.
type reviewPart struct {
	step  int
	title string
	rows  [][2]string
}

func boolArg(b bool) int64 {
	if b {
		return 1
	}
	return 0
}
