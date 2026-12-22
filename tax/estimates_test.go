package tax

import "testing"

// The amounts are worked by hand: 5.5% of $248,000 is $13,640.00, and 21% of the $284,360 that are left is $59,715.60.
func TestEstimates(t *testing.T) {
	in := EstimateInput{FederalTaxLastYear: 59_715_60, FloridaIncomeLastYear: 298_000_00, LastYearCounts: true, LargestIncome: 298_000_00}
	e, err := ComputeEstimates(in)
	if err != nil || len(e.Federal) != 4 || len(e.Florida) != 4 || e.FederalTotal != 59_715_60 || e.FloridaTotal != 13_640_00 {
		t.Fatalf("%+v, %v", e, err)
	}
	for i := range 4 {
		if e.Federal[i].Amount != 14_928_90 || e.Florida[i].Amount != 3_410_00 {
			t.Errorf("payment %d: %v and %v", i+1, e.Federal[i].Amount, e.Florida[i].Amount)
		}
	}
	for what, change := range map[string]func(*EstimateInput){
		"short year":  func(in *EstimateInput) { in.LastYearCounts = false },
		"no tax":      func(in *EstimateInput) { in.FederalTaxLastYear = 0 },
		"large":       func(in *EstimateInput) { in.LargestIncome = 1_000_000_00 },
		"nothing yet": func(in *EstimateInput) { *in = EstimateInput{} },
	} {
		x := in
		change(&x)
		if _, err := ComputeEstimates(x); err == nil {
			t.Errorf("%s: last year was accepted as a basis", what)
		}
	}
}
