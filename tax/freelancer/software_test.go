package freelancer

import (
	"bufio"
	"encoding/json"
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
					"taxable": {"taxableAmount", 3}, "additional_medicare": {"additionalMedicare", 2}, "income_tax": {"taxLine", rowError},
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
