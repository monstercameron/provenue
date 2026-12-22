package tax

import (
	"cmp"
	"slices"
	"strings"
)

const (
	formSales   = "Form DR-15"
	formTourist = "County tourist and convention development tax return"
	formResort  = "City resort tax return"
)

// calendar lists the returns that go with the taxes in lines. Dates come from the research records; a date on a weekend is moved to Monday where the
// record says so.
func calendar(in YearInput, lines []Line) []Deadline {
	// The plan names the form of every line, so a return is on the calendar exactly when the answer has a line that is reported on it.
	has := func(form string) bool { return slices.ContainsFunc(lines, func(l Line) bool { return l.Form == form }) }
	// Surfside's return is due on another day than those of the other two cities.
	surfside := slices.ContainsFunc(lines, func(l Line) bool { return l.Form == formResort && strings.HasPrefix(l.Rule, "Surfside") })
	var out []Deadline
	add := func(g Government, form, what string, dates ...string) {
		for _, d := range dates {
			out = append(out, Deadline{Date: d, What: what, Form: form, Gov: g})
		}
	}
	if has("Form 941") {
		add(Federal, "Form 941", "Quarterly payroll tax return", "2026-04-30", "2026-07-31", "2026-11-02", "2027-02-01")
		add(Federal, "Form 940", "Yearly unemployment tax return", "2027-02-01")
		add(Federal, "Form W-2", "Give employees their wage statements and send copies to the government", "2027-02-01")
		add(Florida, "Form RT-6", "Quarterly reemployment tax report", "2026-04-30", "2026-07-31", "2026-10-31", "2027-01-31")
	}
	if has(formSales) {
		for _, m := range []string{"2026-02", "2026-03", "2026-04", "2026-05", "2026-06", "2026-07", "2026-08", "2026-09", "2026-10", "2026-11", "2026-12", "2027-01"} {
			add(Florida, formSales, "Sales tax return for the month before", m+"-20")
			if has(formTourist) {
				add(MiamiDade, formTourist, "County return for the month before", m+"-20")
			}
			if has(formResort) && !surfside {
				add(MiamiDade, formResort, "City return for the month before", m+"-20")
			}
			if surfside {
				day := "-30"
				if m == "2026-02" {
					day = "-28"
				}
				add(MiamiDade, formResort, "Town return for the month before", m+day)
			}
		}
	}
	if in.Equipment != 0 {
		add(MiamiDade, "Form DR-405", "Report equipment, furniture and tools owned on January 1", "2026-04-01")
	}
	if in.Equipment != 0 || in.RealProperty != 0 {
		add(MiamiDade, "Tax bill", "Property tax bill arrives; 4% discount if paid this month", "2026-11-01")
		add(MiamiDade, "Tax bill", "Property tax becomes late", "2027-04-01")
	}
	add(MiamiDade, "Local business tax receipt", "Renew the local business tax receipt", "2026-09-30")
	switch in.Entity {
	case CCorporation:
		add(Federal, "Estimated tax", "Pay a quarter of the year's estimated income tax", "2026-04-15", "2026-06-15", "2026-09-15", "2026-12-15")
		add(Florida, "Form F-1120ES", "Pay a quarter of the year's estimated income tax", "2026-05-31", "2026-06-30", "2026-09-30", "2026-12-31")
		add(Federal, "Form 1120", "Corporate income tax return", "2027-04-15")
		add(Florida, "Form F-1120", "Florida corporate income tax return", "2027-05-01")
	case SCorporation:
		add(Federal, "Form 1120-S", "S corporation return, with Schedule K-1 for the owner", "2027-03-15")
	}
	if in.Entity != CCorporation {
		add(Federal, "Form 1040-ES", "Owner pays a quarter of the year's estimated tax", "2026-04-15", "2026-06-15", "2026-09-15", "2027-01-15")
		add(Federal, "Form 1040", "Owner's income tax return", "2027-04-15")
	}
	slices.SortStableFunc(out, func(a, b Deadline) int { return cmp.Compare(a.Date, b.Date) })
	return out
}
