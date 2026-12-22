package tax

import (
	"slices"

	"github.com/monstercameron/provenue/kernel"
)

// OnlyYear is the calendar year that ComputeYear and ComputePropertyBill cover.
const OnlyYear = 2026

// ComputeYear works out the taxes of a business in Miami-Dade County for one calendar year. The order (deductible taxes first, then Florida's income tax, then the
// federal one) is part of the plan.
func ComputeYear(in YearInput) (Year, error) {
	entity, err := choice("legal form", in.Entity, SoleProprietor, SCorporation, CCorporation)
	if err != nil {
		return Year{}, err
	}
	place, err := in.Place.zone(kernel.BusinessYearPlaceNotStated)
	if err != nil {
		return Year{}, err
	}
	area, err := areaRow(in.Area, kernel.BusinessYearAreaNotStated)
	if err != nil {
		return Year{}, err
	}
	opened, err := orNotStated(kernel.BusinessYearOpenedNotStated, "age of the place", in.Opened, OpenBefore, OpenNew)
	if err != nil {
		return Year{}, err
	}
	large, err := orNotStated(kernel.BusinessYearMinimumTaxGroupNotStated, "answer", in.MinimumTaxGroup, No, Yes)
	if err != nil {
		return Year{}, err
	}
	rate, err := employerRate(in.Payroll)
	if err != nil {
		return Year{}, err
	}
	p := kernel.BusinessYearPlan{Entity: entity, Revenue: int64(in.Revenue), Expenses: int64(in.Expenses), Rate: rate, OffersCoverage: flag(in.OffersCoverage),
		TaxableGoods: int64(in.TaxableGoods), RoomSales: int64(in.RoomSales), FoodSales: int64(in.FoodSales), Place: place, InHotel: flag(in.InHotel),
		ServesAlcohol: flag(in.ServesAlcohol), Opened: opened, RevenueLastYear: int64(in.RevenueLastYear), First45Days: int64(in.First45Days),
		First45DaysFood: int64(in.First45DaysFood), Veterans: flag(in.Veterans), MinimumTaxGroup: large, Area: area, RealProperty: int64(in.RealProperty), RealPropertySchools: orMinus(in.RealPropertySchools), Year: in.Year,
		SubsidyMonths: orMinus(in.SubsidyMonths), AverageLastYear: orMinus(in.AverageLastYear), FullTimeEmployees: orMinus(in.FullTimeEmployees),
		Equipment: int64(in.Equipment), OwnerStatus: in.OwnerStatus, OwnerOtherIncome: int64(in.OwnerOtherIncome), OwnerWages: int64(in.OwnerWages),
		ServiceBusiness: flag(in.ServiceBusiness), MultiState: flag(in.MultiState != nil)}
	if f := in.MultiState; f != nil {
		p.SalesFl, p.SalesAll = int64(f.SalesFlorida), int64(f.SalesEverywhere)
		p.PropertyFl, p.PropertyAll = int64(f.PropertyFlorida), int64(f.PropertyEverywhere)
		p.PayrollFl, p.PayrollAll = int64(f.PayrollFlorida), int64(f.PayrollEverywhere)
	}
	for _, g := range in.Payroll {
		p.Groups = append(p.Groups, g.row())
	}
	a, err := p.Run()
	if err != nil {
		return Year{}, readable(err)
	}
	lines := linesOf(a.Answer)
	// The plan marks a total as an estimate when it can contain one. It is one here if such a line is there.
	estimated := func(id string, govs ...Government) bool {
		return a.Estimated(id) && slices.ContainsFunc(lines, func(l Line) bool {
			return l.Estimate && (l.PaidBy == Customer || l.PaidBy == Employee) && slices.Contains(govs, l.Government)
		})
	}
	out := Year{Year: in.Year, Lines: lines, CollectedIsEstimate: estimated("allCollected", Federal, Florida, MiamiDade), Business: Money(a.Business), Owner: Money(a.Owner), Collected: Money(a.Collected), Assumptions: a.Assumptions, OpenConditions: openConditions("BusinessYear", lines),
		Totals: []GovernmentTotal{
			{Federal, Money(a.FederalBusiness), Money(a.FederalOwner), Money(a.FederalCollected), estimated("federalCollected", Federal)},
			{Florida, Money(a.FloridaBusiness), Money(a.FloridaOwner), Money(a.FloridaCollected), estimated("floridaCollected", Florida)},
			{MiamiDade, Money(a.CountyBusiness), Money(a.CountyOwner), Money(a.CountyCollected), estimated("countyCollected", MiamiDade)},
		}}
	for _, s := range a.Income {
		out.Income = append(out.Income, Step{Label: s.Label, Amount: Money(s.Amount), Result: s.Result, Note: s.Note})
	}
	out.Calendar = calendar(p, out.Lines)
	return out, nil
}
