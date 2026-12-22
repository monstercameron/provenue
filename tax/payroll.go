package tax

import "fmt"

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
	Wages Money `json:"wages"`
	// YTDWages is what this employer already paid this employee this year, before this check.
	YTDWages  Money        `json:"ytdWages"`
	Frequency PayFrequency `json:"frequency"`
	W4        W4           `json:"w4"`
	// ReemploymentRate is the employer's assigned Florida rate per 100,000; 2700 (2.7%) for a new employer.
	ReemploymentRate int64 `json:"reemploymentRate"`
}

// Paycheck is the answer to "what happens to this gross pay".
type Paycheck struct {
	Gross        Money  `json:"gross"`
	Lines        []Line `json:"lines"`
	Withheld     Money  `json:"withheld"`
	Net          Money  `json:"net"`
	EmployerTax  Money  `json:"employerTax"`
	EmployerCost Money  `json:"employerCost"`
}

const (
	form941 = "Form 941"
	due941  = "Deposits monthly or semiweekly; return by the end of the month after each quarter"
)

// ComputePaycheck works out withholding, take-home pay and the employer's cost for one paycheck.
//
// Two identities hold for every accepted input: Net + Withheld = Gross (unless the employee asked for more extra withholding than the check can
// bear), and EmployerCost = Gross + EmployerTax. The first is the theorem paycheck_conserved; both are also checked here.
func ComputePaycheck(in PaycheckInput) (Paycheck, error) {
	var b book
	w, ytd := int64(in.Wages), int64(in.YTDWages)
	w4 := []int64{w, int64(in.Frequency), int64(in.W4.Status), flag(in.W4.TwoJobs), int64(in.W4.OtherIncome), int64(in.W4.Deductions),
		int64(in.W4.Credits), int64(in.W4.Extra)}
	fromPay := func(name string) entry {
		return entry{name: name, gov: Federal, by: Employee, form: form941, due: due941}
	}
	onTop := func(name string) entry {
		return entry{name: name, gov: Federal, by: Business, form: form941, due: due941}
	}

	b.add(fromPay("Federal income tax"), "FederalIncomeTaxWithheld", w4...)
	b.add(fromPay("Social Security"), "SocialSecurityEmployee", w, ytd)
	b.add(fromPay("Medicare"), "MedicareEmployee", w)
	b.add(fromPay("Additional Medicare Tax"), "AdditionalMedicareWithheld", w, ytd)
	b.add(onTop("Social Security, employer share"), "SocialSecurityEmployer", w, ytd)
	b.add(onTop("Medicare, employer share"), "MedicareEmployer", w)
	b.add(entry{name: "Federal unemployment tax (FUTA)", gov: Federal, by: Business, form: "Form 940",
		due: "January 31; deposit quarterly once more than $500 is owed", note: "Assumes Florida reemployment tax is paid on time, which gives the full credit."},
		"FutaTax", w, ytd, 0)
	b.add(entry{name: "Florida reemployment tax", gov: Florida, by: Business, form: "Form RT-6", due: "The last day of the month after each quarter"},
		"FloridaReemploymentTax", w, ytd, in.ReemploymentRate)

	out := Paycheck{Gross: in.Wages, Lines: b.lines}
	out.Withheld = Money(b.call("PaycheckTaxesWithheld", append(w4, ytd)...))
	out.Net = Money(b.call("NetPay", append(w4, ytd)...))
	out.EmployerTax = Money(b.call("EmployerPayrollTaxes", w, ytd, 0, in.ReemploymentRate))
	if b.total(func(l Line) bool { return l.PaidBy == Employee }) != out.Withheld || b.total(func(l Line) bool { return l.PaidBy == Business }) != out.EmployerTax {
		if b.err == nil {
			b.err = fmt.Errorf("tax: paycheck lines do not add up to the proved totals")
		}
	}
	if b.err != nil {
		return Paycheck{}, b.err
	}
	var err error
	out.EmployerCost, err = Sum(out.Gross, out.EmployerTax)
	return out, err
}

// PayrollYearInput describes a group of employees with the same pay all year.
type PayrollYearInput struct {
	Employees        int64        `json:"employees"`
	AnnualWages      Money        `json:"annualWages"`
	Frequency        PayFrequency `json:"frequency"`
	W4               W4           `json:"w4"`
	ReemploymentRate int64        `json:"reemploymentRate"`
}

// PayrollYear is a year of paychecks added up.
type PayrollYear struct {
	Wages       Money  `json:"wages"`
	Withheld    Money  `json:"withheld"`
	EmployerTax Money  `json:"employerTax"`
	Lines       []Line `json:"lines"`
}

// inRange cuts one employee's pay to the largest amount the paycheck rules accept, $100 million. Both unemployment taxes stop growing at the yearly
// wage base, far below that, so the cut does not change them.
func inRange(wages int64) int64 { return min(wages, 100_000_000_00) }

// ComputePayrollYear runs every paycheck of the year for one employee and multiplies by the number of employees. It divides the annual wage over the
// pay periods without losing a cent: early checks carry the remainder.
func ComputePayrollYear(in PayrollYearInput) (PayrollYear, error) {
	if in.Employees < 0 || in.Employees > 100_000 {
		return PayrollYear{}, fmt.Errorf("tax: employees must be between 0 and 100,000")
	}
	n := int64(in.Frequency)
	if n < 1 || n > 366 {
		return PayrollYear{}, fmt.Errorf("tax: pay periods must be between 1 and 366")
	}
	if in.AnnualWages < 0 || in.AnnualWages > 1_000_000_000_000 {
		return PayrollYear{}, fmt.Errorf("tax: annual wages must be between $0 and $10 billion")
	}
	var year PayrollYear
	each, rest := int64(in.AnnualWages)/n, int64(in.AnnualWages)%n
	var ytd Money
	var quarters [4]int64
	for i := range n {
		pay := each
		if i < rest {
			pay++
		}
		quarters[i*4/n] += pay
		c, err := ComputePaycheck(PaycheckInput{Wages: Money(pay), YTDWages: ytd, Frequency: in.Frequency, W4: in.W4, ReemploymentRate: in.ReemploymentRate})
		if err != nil {
			return PayrollYear{}, err
		}
		ytd += Money(pay)
		if year.Lines == nil {
			year.Lines = c.Lines
		} else {
			for j := range year.Lines {
				year.Lines[j].Amount += c.Lines[j].Amount
			}
		}
		year.Withheld += c.Withheld
	}
	// The two unemployment taxes are not worked out on paychecks: Form 940 covers a year and Form RT-6 a quarter. Adding rounded paychecks could be a
	// few cents off, so they are computed again on each employee's pay for the period.
	var b book
	var state, before int64
	for _, q := range quarters {
		state += b.call("FloridaReemploymentTax", inRange(q), before, in.ReemploymentRate)
		before += q
	}
	type total struct {
		amount int64
		note   string
	}
	period := map[string]total{
		"FutaTax":                {b.call("FutaTax", inRange(int64(in.AnnualWages)), 0, 0), "Computed on each employee's pay for the year, as on Form 940."},
		"FloridaReemploymentTax": {state, "Computed on each employee's pay for each quarter, as on Form RT-6."},
	}
	if b.err != nil {
		return PayrollYear{}, b.err
	}
	for j := range year.Lines {
		l := &year.Lines[j]
		l.Note = "Sum over every paycheck of the year for all employees."
		if p, ok := period[l.Rule]; ok {
			l.Amount, l.Note = Money(p.amount), p.note
		}
		if l.PaidBy == Business {
			year.EmployerTax += l.Amount
		}
		if err := times(&l.Amount, in.Employees); err != nil {
			return PayrollYear{}, err
		}
		l.Base, l.Args = int64(in.AnnualWages), nil
	}
	year.Wages = in.AnnualWages
	for _, m := range []*Money{&year.Wages, &year.Withheld, &year.EmployerTax} {
		if err := times(m, in.Employees); err != nil {
			return PayrollYear{}, err
		}
	}
	return year, nil
}

// times multiplies an amount by a count and reports overflow.
func times(m *Money, n int64) error {
	if n != 0 && (int64(*m)*n)/n != int64(*m) {
		return ErrOverflow
	}
	*m *= Money(n)
	return nil
}
