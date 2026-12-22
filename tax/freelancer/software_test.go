package freelancer

import (
	"bufio"
	"encoding/json"
	"maps"
	"math"
	"os"
	"testing"
)

// TestSoftware compares the returns with two open-source tax models (bench/return/software). The models carry cents and use the rate schedule at every
// income, while a filed return has whole-dollar lines and the Tax Table. The allowed differences follow from that and were fixed before the first run:
// two dollars on lines made of two or three rounded ones, and on the income tax below $100,000 also half a table row (25 dollars) at the 24% rate.
//
// credits counts the returns to which a model gives an earned income credit. Tax-Calculator simulates that some people do not claim it: with the claim made
// certain (eitc_claim_prob_scale), review 006 got 473 there too.
var credits = map[string]int{"tax-calculator": 245, "policyengine-us": 473}

func TestSoftware(t *testing.T) {
	for _, name := range []string{"tax-calculator", "policyengine-us"} {
		t.Run(name, func(t *testing.T) {
			f, err := os.Open(root + "bench/return/software/" + name + ".jsonl")
			if err != nil {
				t.Fatal(err)
			}
			defer f.Close()
			compared, outside, refused, credit := 0, 0, 0, 0
			largest := map[string]float64{}
			s := bufio.NewScanner(f)
			for s.Scan() {
				var c map[string]any
				if err := json.Unmarshal(s.Bytes(), &c); err != nil {
					t.Fatal(err)
				}
				if c["source"] != nil {
					continue
				}
				v := func(k string) float64 { return c[k].(float64) }
				out := Run(inScope(int64(v("profit"))*100, 0, 0))
				if v("eic") > 0 {
					credit++
					if out.Status == Calculated {
						t.Errorf("profit %.0f: the model gives an earned income credit of %.2f and we do not refuse", v("profit"), v("eic"))
					}
				}
				if out.Status != Calculated {
					refused++
					continue
				}
				compared++
				got := amounts(out)
				rowError := 2.0
				if got["taxableAmount"] < 100_000_00 {
					rowError += 25 * 0.24
				}
				for theirs, line := range map[string]struct {
					ours    string
					allowed float64
				}{
					"agi": {"adjustedIncome", 2}, "self_employment": {"selfEmployment", 2}, "business_deduction": {"businessDeduction", 2},
					"taxable": {"taxableAmount", 3}, "additional_medicare": {"additionalMedicare", 2}, "income_tax": {"taxLine", rowError}, "business_income": {"businessIncome", 2},
				} {
					d := math.Abs(float64(got[line.ours])/100 - v(theirs))
					largest[theirs] = max(largest[theirs], d)
					if d > line.allowed {
						if outside++; outside < 15 {
							t.Errorf("profit %.0f: %s is %d, the model has %.2f", v("profit"), line.ours, got[line.ours]/100, v(theirs))
						}
					}
				}
			}
			t.Logf("%d returns compared, %d amounts outside the allowed difference, %d refused, %d with an earned income credit in the model, largest differences %v",
				compared, outside, refused, credit, largest)
			if s.Err() != nil || compared != 2527 || refused != 473 || credit != credits[name] {
				t.Errorf("%d returns compared, %d refused, %d with a credit (%v); want 2527, 473 and %d", compared, refused, credit, s.Err(), credits[name])
			}
		})
	}
}

// TestSoftwareDeductions compares returns with health insurance premiums and a SEP. The allowed differences were written down before the first run: the two
// new lines are typed in as whole dollars, so nothing changes for the lines above, two dollars where a deduction is cut to the limit, and one dollar on the
// SEP limit, a fifth of a line that can be off by two dollars, rounded once more.
//
// PolicyEngine works out both limits itself, so its cases also hold contributions above the limit, which we refuse. Tax-Calculator knows no limits and gets
// only cases that are clearly below them.
func TestSoftwareDeductions(t *testing.T) {
	want := map[string]map[string]int{
		"tax-calculator":  {"compared": 1089, "amounts": 7623, "creditPossible": 99, "simpleForm": 397},
		"policyengine-us": {"compared": 1249, "amounts": 12490, "creditPossible": 126, "simpleForm": 424, "sepAboveLimit": 1201, "premiums cut to earned income": 100},
	}
	for _, name := range []string{"tax-calculator", "policyengine-us"} {
		t.Run(name, func(t *testing.T) {
			f, err := os.Open(root + "bench/return/software/" + name + "-deductions.jsonl")
			if err != nil {
				t.Fatal(err)
			}
			defer f.Close()
			outside, credit := 0, 0
			status, largest := map[string]int{}, map[string]float64{}
			s := bufio.NewScanner(f)
			for s.Scan() {
				var c map[string]any
				if err := json.Unmarshal(s.Bytes(), &c); err != nil {
					t.Fatal(err)
				}
				if c["source"] != nil {
					continue
				}
				v := func(k string) float64 { return c[k].(float64) }
				in := inScope(int64(v("profit"))*100, 0, 0)
				in.HealthPremiums, in.SepContribution = int64(v("premiums"))*100, int64(v("contribution"))*100
				out := Run(in)
				if v("eic") > 0 {
					if credit++; out.Status == Calculated {
						t.Errorf("%v: the model gives an earned income credit of %.2f and we do not refuse", c, v("eic"))
					}
				}
				if limit, ok := c["sep_limit"].(float64); ok {
					// The model has cents. Within a dollar of its limit either answer can be right.
					refused := out.Status == Refused && out.Refusals[0].Question == "sepAboveLimit"
					if d := v("contribution") - limit; math.Abs(d) > 1 && refused != (d > 0) {
						t.Errorf("%v: contribution refused is %t, the model has a limit of %.2f", c, refused, limit)
					}
				}
				if out.Status != Calculated {
					status[out.Refusals[0].Question]++
					continue
				}
				status["compared"]++
				got := amounts(out)
				rowError := 2.0
				if got["taxableAmount"] < 100_000_00 {
					rowError += 25 * 0.24
				}
				if got["healthLine"] < got["premiumsLine"] {
					status["premiums cut to earned income"]++
				}
				for theirs, line := range map[string]struct {
					ours    string
					allowed float64
				}{
					"agi": {"adjustedIncome", 2}, "self_employment": {"selfEmployment", 2}, "business_deduction": {"businessDeduction", 2},
					"taxable": {"taxableAmount", 3}, "additional_medicare": {"additionalMedicare", 2}, "income_tax": {"taxLine", rowError},
					"sep_limit": {"sepLimit", 1}, "sep": {"sepLine", 1}, "health": {"healthLine", 2}, "business_income": {"businessIncome", 2},
				} {
					want, ok := c[theirs].(float64)
					if !ok {
						continue
					}
					status["amounts"]++
					d := math.Abs(float64(got[line.ours])/100 - want)
					largest[theirs] = max(largest[theirs], d)
					if d > line.allowed {
						if outside++; outside < 15 {
							t.Errorf("%v: %s is %d, the model has %.2f", c, line.ours, got[line.ours]/100, want)
						}
					}
				}
			}
			t.Logf("%v, %d amounts outside the allowed difference, %d with an earned income credit in the model, largest differences %v", status, outside, credit, largest)
			if s.Err() != nil || !maps.Equal(status, want[name]) {
				t.Errorf("counted %v (%v), want %v", status, s.Err(), want[name])
			}
		})
	}
}
