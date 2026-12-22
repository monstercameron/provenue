package tax

import (
	"cmp"
	"slices"

	"github.com/monstercameron/provenue/kernel"
)

const (
	formSales   = "Form DR-15"
	formTourist = "County tourist and convention development tax return"
	formResort  = "City resort tax return"
)

// calendar picks the due dates of this business from kernel.DueDates, where the dates and the reasons for them come from Lean. A date applies if the answer
// has a line that is reported on that day, or if the plan's input that it names has one of its values.
func calendar(p kernel.BusinessYearPlan, lines []Line) []Deadline {
	inputs := map[string]int64{"entity": p.Entity, "equipment": p.Equipment}
	applies := func(d kernel.DueDate) bool {
		switch {
		case len(d.Rules) != 0:
			return slices.ContainsFunc(lines, func(l Line) bool { return slices.Contains(d.Rules, l.Rule) })
		case d.Input != "" && len(d.Values) != 0:
			return slices.Contains(d.Values, inputs[d.Input])
		case d.Input != "":
			return inputs[d.Input] != 0
		}
		return true
	}
	var out []Deadline
	for _, d := range kernel.DueDates {
		if applies(d) {
			out = append(out, Deadline{Date: d.Due, PayBy: d.PayBy, What: d.What, Form: d.Form, Gov: Government(d.Government), Note: d.Note})
		}
	}
	slices.SortStableFunc(out, func(a, b Deadline) int { return cmp.Compare(a.Date, b.Date) })
	return out
}
