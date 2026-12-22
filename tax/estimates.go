package tax

import "github.com/monstercameron/provenue/kernel"

// EstimateInput describes last year's income taxes of a corporation that does business only in Florida. Nothing here is about this year.
type EstimateInput struct {
	// FederalTaxLastYear is the total tax shown on last year's federal return. FloridaIncomeLastYear is the adjusted federal income on the Florida return.
	FederalTaxLastYear, FloridaIncomeLastYear Money
	// LastYearCounts says that last year had 12 months and that the federal and Florida returns for it were filed.
	LastYearCounts bool
	// LargestIncome is the highest federal taxable income in any of the last three years.
	LargestIncome Money
}

// Estimates holds the estimated income tax payments for 2026, in the order of their dates.
type Estimates struct {
	Federal, Florida           []Line
	FederalTotal, FloridaTotal Money
	Assumptions                []string
	// OpenConditions are facts that nobody checked and that must be true for some of these taxes.
	OpenConditions []OpenCondition
}

// onlyFlorida is the apportionment fraction of a corporation that does business only in Florida, as the rules describe it.
const onlyFlorida = 1_000_000

// ComputeEstimates works out the four estimated payments to each government that are enough whatever this year's profit is, because they are based on
// last year. It returns an error for a corporation that may not rely on last year.
func ComputeEstimates(in EstimateInput) (Estimates, error) {
	a, err := kernel.EstimatedTaxPlan{FederalTaxLastYear: int64(in.FederalTaxLastYear), IncomeLastYear: int64(in.FloridaIncomeLastYear), Fraction: onlyFlorida,
		LastYearCounts: flag(in.LastYearCounts), LargestIncome: int64(in.LargestIncome)}.Run()
	if err != nil {
		return Estimates{}, readable(err)
	}
	out := Estimates{FederalTotal: Money(a.FederalTotal), FloridaTotal: Money(a.FloridaTotal), Assumptions: a.Assumptions, OpenConditions: openConditions("EstimatedTax", linesOf(a.Answer))}
	for _, l := range linesOf(a.Answer) {
		if l.Government == Federal {
			out.Federal = append(out.Federal, l)
		} else {
			out.Florida = append(out.Florida, l)
		}
	}
	return out, nil
}
