package freelancer

import (
	"encoding/json"
	"slices"
	"testing"
)

// blind3Lines maps the lines of the second calculator, bench/return/blind3, to ours. It takes five amounts in cents. Its author saw nothing of this
// repository, and its files were finished and their digests published before this version was delivered.
var blind3Lines = map[string]string{
	"C.1": "receiptsLine", "C.28": "expensesLine", "C.31": "netProfit", "SE.10": "socialSecurityPart", "SE.11": "medicarePart", "SE.12": "selfEmployment",
	"SE.13": "halfSelfEmployment", "SEP.max": "sepLimit", "1.15": "halfSelfEmployment", "1.16": "sepLine", "1.17": "healthLine", "1.26": "adjustments",
	"7206.14": "healthLine", "8995.5": "fifthOfBusiness", "8995.14": "fifthOfTaxable", "8995.16": "smallestDeduction",
	"8995.17": "businessDeduction", "1040.9": "netProfit", "1040.10": "adjustments", "1040.11a": "adjustedIncome", "1040.12e": "standardAmount",
	"1040.13b": "businessDeduction", "1040.15": "taxableAmount", "1040.16": "taxLine", "1040.23": "otherTaxesLine", "1040.24a": "totalTax",
	"1040.26": "paymentsLine", "1040.34": "overpaid", "1040.37": "balanceDue", "8959.18": "additionalMedicare",
}

// reasons reads the field "refuse", which is a word or a list of words.
type reasons []string

func (r *reasons) UnmarshalJSON(b []byte) error {
	var one string
	if json.Unmarshal(b, &one) == nil {
		*r = reasons{one}
		return nil
	}
	return json.Unmarshal(b, (*[]string)(r))
}

// TestBlindDeductions compares 31 amounts of each return that both calculate, and the reasons of each refusal.
func TestBlindDeductions(t *testing.T) {
	var cases []struct {
		Receipts, Expenses, Payments, Premiums, Sep int64
		Refuse                                      reasons
		Lines                                       map[string]int64
	}
	readJSON(t, "bench/return/blind3/cases.json", &cases)
	names := map[string]string{"sepAboveLimit": "sep", "simpleForm": "limit", "creditPossible": "credit"}
	compared, lines, wrong, refused, cents, noProfit := 0, 0, 0, 0, 0, 0
	for _, c := range cases {
		in := inScope(c.Receipts, c.Expenses, c.Payments)
		in.HealthPremiums, in.SepContribution = c.Premiums, c.Sep
		out := Run(in)
		got := amounts(out)
		// Below a dollar the two differ in what they refuse. We compare the contribution with the limit in the whole dollars of the form, they in cents.
		if above := c.Sep - min(got["earnedIncome"]/5, 72_000_00); out.Status == Calculated && slices.Equal(c.Refuse, reasons{"sep"}) && above > 0 && above < 100 {
			cents++
			continue
		}
		// A profit of one cent is a profit of zero on the form. We refuse it, they work it out.
		if len(out.Refusals) == 1 && out.Refusals[0].Question == "netProfit" && len(c.Refuse) == 0 && c.Lines["C.31"] == 0 {
			noProfit++
			continue
		}
		if out.Status != Calculated || len(c.Refuse) > 0 {
			refused++
			if len(out.Refusals) != 1 || !slices.Contains(c.Refuse, names[out.Refusals[0].Question]) {
				t.Errorf("%+v: %s %+v, the independent calculator refuses for %v", in, out.Status, out.Refusals, c.Refuse)
			}
			continue
		}
		compared++
		same := func(id string, want int64) {
			lines++
			if v, ok := got[id]; !ok || v != want*100 {
				if wrong++; wrong < 20 {
					t.Errorf("receipts %d, expenses %d, premiums %d, SEP %d: %s is %d, the independent calculator has %d dollars", c.Receipts, c.Expenses, c.Premiums, c.Sep, id, v, want)
				}
			}
		}
		for theirs, id := range blind3Lines {
			same(id, c.Lines[theirs])
		}
		// Our row is line 13. Line 12 is zero, so it is their line 11 if that is not negative.
		same("taxableBefore", max(0, c.Lines["8995.11"]))
	}
	t.Logf("%d returns and %d amounts compared, %d differ; %d refused by both; %d with a SEP less than a dollar above the limit, %d with a profit of a cent", compared, lines, wrong, refused, cents, noProfit)
	if compared != 2463 || lines != 2463*31 || refused != 525 || cents != 11 || noProfit != 1 {
		t.Error("the counts are not those that bench/return/README.md gives")
	}
}
