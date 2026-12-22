package tax

import (
	"errors"

	"github.com/monstercameron/provenue/kernel"
)

// PayFrequency is the number of pay periods in a year.
type PayFrequency int64

// Common pay frequencies.
const (
	Weekly      PayFrequency = 52
	Biweekly    PayFrequency = 26
	Semimonthly PayFrequency = 24
	Monthly     PayFrequency = 12
)

// WithholdingStatus is the filing status on Form W-4.
type WithholdingStatus int64

// Filing statuses on Form W-4, in the order used by the kernel.
const (
	WithholdSingle WithholdingStatus = iota
	WithholdJoint
	WithholdHeadOfHousehold
)

// W4 holds what an employee entered on a 2020 or later Form W-4.
type W4 struct {
	Status WithholdingStatus `json:"status"`
	// TwoJobs is the box in Step 2(c).
	TwoJobs bool `json:"twoJobs"`
	// Credits is Step 3; OtherIncome and Deductions are Steps 4(a) and 4(b). All are per year. Extra is Step 4(c), per paycheck.
	Credits     Money `json:"credits"`
	OtherIncome Money `json:"otherIncome"`
	Deductions  Money `json:"deductions"`
	Extra       Money `json:"extra"`
}

// PaycheckInput describes one paycheck.
type PaycheckInput struct {
	// Wages is the gross pay.
	Wages Money `json:"wages"`
	// Deferral is the part of it that the employee puts into a 401(k) plan before tax. It lowers the income tax withheld and no other tax.
	Deferral Money `json:"deferral,omitempty"`
	// YTDWages is what this employer, or the previous owner of the business, already paid this employee this year, before this check.
	YTDWages  Money        `json:"ytdWages"`
	Frequency PayFrequency `json:"frequency"`
	W4        W4           `json:"w4"`
	// ClaimsExempt is true when the employee claims exemption from withholding on this year's Form W-4. No income tax is withheld then (IRC 3402(n)). The yearly
	// calculators have no such field; they take income tax from everybody's pay.
	ClaimsExempt bool `json:"claimsExempt,omitempty"`
	// ReemploymentRate is the employer's assigned Florida rate per 100,000; 2700 (2.7%) for a new employer.
	ReemploymentRate int64 `json:"reemploymentRate"`
}

// Paycheck is the answer to "what happens to this gross pay". The amounts withheld are exact. The employer's own taxes are settled on quarterly and
// yearly returns for all employees together, so for one paycheck they are estimates.
type Paycheck struct {
	Gross Money `json:"gross"`
	// Deferral went into the employee's 401(k) plan. Net is what is left of Gross after Deferral and Withheld.
	Deferral    Money  `json:"deferral,omitempty"`
	Lines       []Line `json:"lines"`
	Withheld    Money  `json:"withheld"`
	Net         Money  `json:"net"`
	EmployerTax Money  `json:"employerTax"`
	// EmployerCost is Gross and EmployerTax together. Estimate says that these two are estimates.
	EmployerCost Money `json:"employerCost"`
	Estimate     bool  `json:"employerTaxIsEstimate"`
	// OpenConditions are facts that nobody checked and that must be true for some of these taxes.
	OpenConditions []OpenCondition `json:"openConditions,omitempty"`
}

// ComputePaycheck works out withholding, take-home pay and the employer's cost for one paycheck.
func ComputePaycheck(in PaycheckInput) (Paycheck, error) {
	a, err := kernel.PaycheckPlan{Wages: int64(in.Wages), Periods: int64(in.Frequency), Status: int64(in.W4.Status), Box: flag(in.W4.TwoJobs),
		OtherIncome: int64(in.W4.OtherIncome), Deductions: int64(in.W4.Deductions), Credits: int64(in.W4.Credits), Extra: int64(in.W4.Extra),
		YtdWages: int64(in.YTDWages), Rate: in.ReemploymentRate, Deferral: int64(in.Deferral), ClaimsExempt: flag(in.ClaimsExempt)}.Run()
	if err != nil {
		return Paycheck{}, readable(err)
	}
	return Paycheck{Gross: in.Wages, Deferral: in.Deferral, Lines: linesOf(a.Answer), Withheld: Money(a.Withheld), Net: Money(a.Net), EmployerTax: Money(a.EmployerTax),
		EmployerCost: Money(a.EmployerCost), Estimate: a.Estimated("employerTax"), OpenConditions: openConditions("Paycheck", linesOf(a.Answer))}, nil
}

// PayrollYearInput describes a group of employees with the same pay all year.
type PayrollYearInput struct {
	Employees   int64        `json:"employees"`
	AnnualWages Money        `json:"annualWages"`
	Frequency   PayFrequency `json:"frequency"`
	W4          W4           `json:"w4"`
	// Deferral is what one employee puts into a 401(k) plan in the year before tax, the same part of every paycheck.
	Deferral Money `json:"deferral,omitempty"`
	// PredecessorWages is what the previous owner of the business paid each of them earlier this year. It counts against the yearly limits.
	PredecessorWages Money `json:"predecessorWages,omitempty"`
	// ReemploymentRate belongs to the employer, not to the group: all groups of a business must state the same rate.
	ReemploymentRate int64 `json:"reemploymentRate"`
}

// PayrollYear is a year of payroll as the returns settle it: the amounts withheld are added up over the paychecks, and the employer's taxes are
// computed once for each quarterly or yearly return, on the wages of all employees.
type PayrollYear struct {
	Wages       Money  `json:"wages"`
	Deferred    Money  `json:"deferred,omitempty"`
	Withheld    Money  `json:"withheld"`
	Net         Money  `json:"net"`
	EmployerTax Money  `json:"employerTax"`
	Lines       []Line `json:"lines"`
	// OpenConditions are facts that nobody checked and that must be true for some of these taxes.
	OpenConditions []OpenCondition `json:"openConditions,omitempty"`
}

// ErrRates reports groups of employees with different Florida rates.
var ErrRates = errors.New("tax: an employer has one Florida reemployment tax rate; give the same rate for every group of employees")

// employerRate is the one rate that all groups with employees must share. It is 0 for a business without employees, which the plan accepts only then.
func employerRate(groups []PayrollYearInput) (int64, error) {
	var rate int64
	seen := false
	for _, g := range groups {
		if g.Employees == 0 {
			continue
		}
		if seen && g.ReemploymentRate != rate {
			return 0, ErrRates
		}
		rate, seen = g.ReemploymentRate, true
	}
	return rate, nil
}

// ComputePayrollYear works out a year of payroll for all groups of employees of one employer.
func ComputePayrollYear(groups ...PayrollYearInput) (PayrollYear, error) {
	rate, err := employerRate(groups)
	if err != nil {
		return PayrollYear{}, err
	}
	p := kernel.PayrollYearPlan{Rate: rate}
	for _, g := range groups {
		p.Groups = append(p.Groups, kernel.PayrollYearRow(g.row()))
	}
	a, err := p.Run()
	if err != nil {
		return PayrollYear{}, readable(err)
	}
	return PayrollYear{Wages: Money(a.Wages), Deferred: Money(a.Deferred), Withheld: Money(a.Withheld), Net: Money(a.Net), EmployerTax: Money(a.EmployerTax), Lines: linesOf(a.Answer),
		OpenConditions: openConditions("PayrollYear", linesOf(a.Answer))}, nil
}

// row gives the group as the kernel wants it. Both yearly plans take the same rows.
func (g PayrollYearInput) row() kernel.BusinessYearRow {
	return kernel.BusinessYearRow{Employees: g.Employees, AnnualWages: int64(g.AnnualWages), Periods: int64(g.Frequency), Status: int64(g.W4.Status), Box: flag(g.W4.TwoJobs),
		OtherIncome: int64(g.W4.OtherIncome), Deductions: int64(g.W4.Deductions), Credits: int64(g.W4.Credits), Extra: int64(g.W4.Extra),
		Deferral: int64(g.Deferral), PredecessorWages: int64(g.PredecessorWages)}
}
