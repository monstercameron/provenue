package freelancer

import (
	"crypto/sha256"
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"reflect"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"testing"

	"github.com/monstercameron/provenue/kernel"
)

const root = "../../"

func inScope(receipts, expenses, payments int64) Request {
	in := Request{TaxYear: TaxYear, GrossReceipts: receipts, Expenses: expenses, EstimatedPayments: payments, Answers: map[string]bool{}}
	for _, q := range Questions() {
		in.Answers[q.ID] = false
	}
	return in
}

func amounts(r Response) map[string]int64 {
	m := map[string]int64{}
	for _, l := range r.Lines {
		m[l.ID] = l.Amount
	}
	return m
}

func readJSON(t *testing.T, name string, to any) {
	t.Helper()
	data, err := os.ReadFile(root + name)
	if err != nil {
		t.Fatal(err)
	}
	if err := json.Unmarshal(data, to); err != nil {
		t.Fatal(err)
	}
}

// blindLines maps the lines of the calculator in bench/return/blind to ours. Its author worked from the forms alone and saw nothing of this repository.
var blindLines = map[string]string{
	"C.31": "netProfit", "SE.10": "socialSecurityPart", "SE.11": "medicarePart", "SE.12": "selfEmployment", "SE.13": "halfSelfEmployment",
	"8995.5": "fifthOfBusiness", "8995.14": "fifthOfTaxable", "8995.16": "smallestDeduction", "8995.17": "businessDeduction",
	"1040.11a": "adjustedIncome", "1040.12e": "standardAmount", "1040.13b": "businessDeduction", "1040.15": "taxableAmount", "1040.16": "taxLine",
	"1040.23": "otherTaxesLine", "1040.24a": "totalTax", "1040.26": "paymentsLine", "1040.34": "overpaid", "1040.37": "balanceDue",
	"8959.13": "netEarnings", "8959.18": "additionalMedicare", "8995.11": "taxableBefore",
}

// TestBlindCases compares 22 amounts of each of 3,000 returns with the independent calculator. A return that we refuse must be one that might get the earned
// income credit, which the brief for that calculator left out.
func TestBlindCases(t *testing.T) {
	var cases []struct {
		Receipts, Expenses, Payments int64
		Lines                        map[string]int64
	}
	readJSON(t, "bench/return/blind/inscope.json", &cases)
	compared, lines, refused, wrong := 0, 0, 0, 0
	for _, c := range cases {
		out := Run(inScope(c.Receipts*100, c.Expenses*100, c.Payments*100))
		if out.Status != Calculated {
			refused++
			if len(out.Refusals) != 1 || out.Refusals[0].Question != "creditPossible" || c.Lines["1040.11a"] >= 19540 {
				t.Errorf("%+v refused: %+v", c, out.Refusals)
			}
			continue
		}
		compared++
		got := amounts(out)
		for theirs, ours := range blindLines {
			lines++
			if v, ok := got[ours]; !ok || v != c.Lines[theirs]*100 {
				if wrong++; wrong < 20 {
					t.Errorf("receipts %d, expenses %d: %s is %d, the independent calculator has %d dollars", c.Receipts, c.Expenses, ours, v, c.Lines[theirs])
				}
			}
		}
		if want := (Result{c.Lines["1040.24a"] * 100, c.Lines["1040.37"] * 100, c.Lines["1040.34"] * 100}); *out.Result != want {
			t.Errorf("receipts %d, expenses %d: result %+v, the independent calculator has %+v", c.Receipts, c.Expenses, *out.Result, want)
		}
	}
	t.Logf("%d returns and %d lines compared, %d differ, %d returns refused because of the earned income credit", compared, lines, wrong, refused)
	if compared != 2527 || refused != 473 {
		t.Errorf("%d returns compared and %d refused, want 2527 and 473", compared, refused)
	}
}

// TestSameAsVersion2 works out the 3,000 returns without premiums and without a SEP, as version 2 did. The digest was made with version 2 (commit e925d36) over
// each status, each refusal and all 24 lines with their amounts, 60,648 of them. The lines that version 3 added are left out here and must add nothing.
func TestSameAsVersion2(t *testing.T) {
	const version2 = "b276f264ee8da54ed7140d60af2e99ae1ec083e3c069bc1f89fbc06b0aaf67a1"
	var cases []struct{ Receipts, Expenses, Payments int64 }
	readJSON(t, "bench/return/blind/inscope.json", &cases)
	added := []string{"earnedIncome", "sepLimit", "sepLine", "premiumsLine", "healthLine", "adjustments"}
	h, lines := sha256.New(), 0
	for _, c := range cases {
		out := Run(inScope(c.Receipts*100, c.Expenses*100, c.Payments*100))
		fmt.Fprintln(h, out.Status)
		for _, r := range out.Refusals {
			fmt.Fprintln(h, r.Question)
		}
		for _, l := range out.Lines {
			if !slices.Contains(added, l.ID) {
				lines++
				fmt.Fprintln(h, l.ID, l.Amount)
			}
		}
		if got := amounts(out); got["sepLine"] != 0 || got["premiumsLine"] != 0 || got["healthLine"] != 0 || got["adjustments"] != got["halfSelfEmployment"] {
			t.Fatalf("%+v: a deduction that nobody entered: %v", c, got)
		}
	}
	if got := fmt.Sprintf("%x", h.Sum(nil)); got != version2 || lines != 60648 {
		t.Errorf("%d lines with digest %s, version 2 had 60648 with %s", lines, got, version2)
	}
}

var tableRow = regexp.MustCompile(`([\d,]+) +([\d,]+) +([\d,]+) +([\d,]+) +([\d,]+) +([\d,]+)`)

// TestTaxTable compares the rule behind line 16 with every row of the Tax Table that the IRS printed, for all four columns, at both ends of the row.
func TestTaxTable(t *testing.T) {
	data, err := os.ReadFile(root + "law/federal/pubs/i1040tt-2026.raw.txt")
	if err != nil {
		t.Fatal(err)
	}
	text, _, ok := strings.Cut(string(data), "2026 Tax Computation Worksheet—Line 16")
	if !ok {
		t.Fatal("the end of the table was not found")
	}
	num := func(s string) int64 {
		n, _ := strconv.ParseInt(strings.ReplaceAll(s, ",", ""), 10, 64)
		return n
	}
	rows := map[int64]bool{}
	check := func(lo, hi int64, want [4]int64) {
		rows[lo] = true
		// The table prints single, joint, separate, head of household. The kernel numbers the last two the other way round.
		for column, status := range []int64{0, 1, 3, 2} {
			for _, income := range []int64{lo * 100, hi*100 - 100} {
				if got, err := kernel.Form1040Tax(income, status); err != nil || got != want[column]*100 {
					t.Fatalf("income %d, column %d: %d (%v), the table has %d dollars", income, column+1, got, err, want[column])
				}
			}
		}
	}
	// The first three rows are set in another layout. They were read by eye: $0 for 0 to 5, $1 for 5 to 15, $2 for 15 to 25.
	check(0, 5, [4]int64{0, 0, 0, 0})
	check(5, 15, [4]int64{1, 1, 1, 1})
	check(15, 25, [4]int64{2, 2, 2, 2})
	for line := range strings.Lines(text) {
		for _, m := range tableRow.FindAllStringSubmatch(line, -1) {
			lo, hi := num(m[1]), num(m[2])
			if hi-lo != 50 && hi-lo != 25 || lo >= 100000 {
				continue
			}
			check(lo, hi, [4]int64{num(m[3]), num(m[4]), num(m[5]), num(m[6])})
		}
	}
	// The rows are 25 dollars wide up to 3,000 and 50 dollars above. The sample table repeats rows.
	missing := []int64{}
	for lo := int64(25); lo < 100000; {
		if !rows[lo] {
			missing = append(missing, lo)
		}
		if lo < 3000 {
			lo += 25
		} else {
			lo += 50
		}
	}
	t.Logf("%d rows of the official table compared in four columns", len(rows))
	if len(missing) > 0 {
		t.Errorf("%d rows were not found in the text: %v", len(missing), missing[:min(20, len(missing))])
	}
}

// TestQuestions checks that every question alone leads to a refusal, answered yes or left open, in the plan itself and in words.
func TestQuestions(t *testing.T) {
	good := inScope(120_000_00, 20_000_00, 0)
	if out := Run(good); out.Status != Calculated {
		t.Fatalf("the plain case is refused: %+v", out.Refusals)
	}
	for _, q := range Questions() {
		for _, code := range []string{"out_of_scope", "not_answered"} {
			in := inScope(good.GrossReceipts, good.Expenses, 0)
			if in.Answers[q.ID] = true; code == "not_answered" {
				delete(in.Answers, q.ID)
			}
			out := Run(in)
			if out.Status != Refused || len(out.Refusals) != 1 || out.Refusals[0].Code != code || out.Refusals[0].Question != q.ID || out.Refusals[0].Reason == "" {
				t.Errorf("%s, %s: %+v", q.ID, code, out)
			}
			if out.Lines != nil || out.Result != nil {
				t.Errorf("%s: a refusal with amounts", q.ID)
			}
			// The plan refuses on its own, at the step for this question.
			_, err := plan(in).Run()
			if re, ok := err.(*kernel.RangeError); !ok || !strings.EqualFold(re.Input, "ask"+q.ID) {
				t.Errorf("%s: the plan says %v", q.ID, err)
			}
		}
	}
}

func TestAmounts(t *testing.T) {
	for _, c := range []struct {
		name                         string
		receipts, expenses, payments int64
		code, question               string
	}{
		{"loss", 10_000_00, 20_000_00, 0, "amount", "netProfit"},
		{"no profit", 10_000_00, 10_000_00, 0, "amount", "netProfit"},
		{"low income", 15_000_00, 0, 0, "amount", "creditPossible"},
		{"last profit in scope", 232_401_00, 0, 0, "", ""},
		{"first profit above the limit", 232_402_00, 0, 0, "amount", "simpleForm"},
		{"negative receipts", -1, 0, 0, "invalid", "grossReceiptsCents"},
		{"negative expenses", 100_000_00, -1, 0, "invalid", "expensesCents"},
		{"negative payments", 100_000_00, 0, -1, "invalid", "estimatedPaymentsCents"},
		{"huge", 1 << 62, 0, 0, "invalid", "grossReceiptsCents"},
	} {
		out := Run(inScope(c.receipts, c.expenses, c.payments))
		if c.code == "" {
			if out.Status != Calculated {
				t.Errorf("%s: %+v", c.name, out.Refusals)
			}
			continue
		}
		if out.Status != Refused || len(out.Refusals) != 1 || out.Refusals[0].Code != c.code || out.Refusals[0].Question != c.question {
			t.Errorf("%s: %s %+v", c.name, out.Status, out.Refusals)
		}
	}
	in := inScope(100_000_00, 0, 0)
	in.TaxYear, in.Version, in.Answers["hasBoat"] = 2025, "v0", false
	if out := Run(in); out.Status != Refused || len(out.Refusals) != 3 {
		t.Errorf("wrong year, version and name: %+v", out.Refusals)
	}
	if out := Run(Request{}); out.Status != Refused || len(out.Refusals) < len(Questions()) {
		t.Errorf("an empty request: %+v", out)
	}
}

// TestDeductions looks at both sides of each limit of the two deductions. The amounts were worked out by hand from Pub. 560 and Form 7206: with $100,000 of
// profit, half of self-employment tax is $7,065, so earned income is $92,935 and a fifth of it $18,587. With $28,000, half is $1,978 and earned income $26,022.
func TestDeductions(t *testing.T) {
	for _, c := range []struct {
		name                   string
		profit, premiums, sep  int64
		refused                string
		health, adjusted, qbid int64
	}{
		{"largest SEP", 100_000_00, 0, 18_587_00, "", 0, 74_348_00, 11_650_00},
		{"SEP a cent above the limit", 100_000_00, 0, 18_587_01, "sepAboveLimit", 0, 0, 0},
		{"SEP that rounds down to the limit", 100_000_00, 0, 18_587_49, "sepAboveLimit", 0, 0, 0},
		{"SEP that rounds up to the limit", 100_000_00, 0, 18_586_50, "", 0, 74_348_00, 11_650_00},
		// Earned income is $26,022, and a fifth of it is $5,204.40. The worksheet shows $5,204.
		{"SEP above the rounded limit and within the exact one", 28_000_00, 0, 5_204_40, "", 0, 20_818_00, 944_00},
		{"SEP a cent above the exact limit", 28_000_00, 0, 5_204_41, "sepAboveLimit", 0, 0, 0},
		// Earned income is $24,163, and a fifth of it is $4,832.60. The worksheet shows $4,833, which is 40 cents too much.
		{"SEP at an exact limit below the rounded one", 26_000_00, 0, 4_832_60, "", 0, 19_330_00, 646_00},
		{"SEP at a limit that was rounded up", 26_000_00, 0, 4_833_00, "sepAboveLimit", 0, 0, 0},
		// Review 009: with $400,000 of profit the limit is $72,000, and the premiums bring taxable income under the limit of Form 8995.
		{"the $72,000 limit", 400_000_00, 100_000_00, 72_000_00, "", 100_000_00, 211_204_00, 39_021_00},
		{"49 cents above $72,000", 400_000_00, 100_000_00, 72_000_49, "sepAboveLimit", 0, 0, 0},
		{"a cent above $72,000", 400_000_00, 100_000_00, 72_000_01, "sepAboveLimit", 0, 0, 0},
		{"premiums above $70,000", 100_000_00, 70_001_00, 0, "", 70_001_00, 22_934_00, 1_367_00},
		{"premiums only", 100_000_00, 7_200_00, 0, "", 7_200_00, 85_735_00, 13_927_00},
		{"both", 100_000_00, 7_200_00, 18_000_00, "", 7_200_00, 67_735_00, 10_327_00},
		{"premiums up to earned income", 28_000_00, 26_022_00, 0, "", 26_022_00, 0, 0},
		{"premiums above earned income", 28_000_00, 26_023_00, 0, "", 26_022_00, 0, 0},
		{"premiums above what the SEP leaves", 28_000_00, 26_000_00, 5_000_00, "", 21_022_00, 0, 0},
		// The deductions bring taxable income under the limit of the simple form.
		{"high profit without deductions", 260_000_00, 0, 0, "simpleForm", 0, 0, 0},
		{"low earned income is refused with deductions too", 20_000_00, 5_000_00, 0, "creditPossible", 0, 0, 0},
		{"negative premiums", 100_000_00, -1, 0, "healthPremiumsCents", 0, 0, 0},
		{"negative SEP", 100_000_00, 0, -1, "sepContributionCents", 0, 0, 0},
	} {
		in := inScope(c.profit, 0, 0)
		in.HealthPremiums, in.SepContribution = c.premiums, c.sep
		out := Run(in)
		if c.refused != "" {
			if out.Status != Refused || len(out.Refusals) != 1 || out.Refusals[0].Question != c.refused {
				t.Errorf("%s: %s %+v", c.name, out.Status, out.Refusals)
			}
			continue
		}
		if out.Status != Calculated {
			t.Errorf("%s: %+v", c.name, out.Refusals)
			continue
		}
		got, plain := amounts(out), amounts(Run(inScope(c.profit, 0, 0)))
		if got["healthLine"] != c.health || got["adjustedIncome"] != c.adjusted || got["businessDeduction"] != c.qbid {
			t.Errorf("%s: health insurance %d, adjusted gross income %d, business income deduction %d; want %d, %d, %d", c.name,
				got["healthLine"], got["adjustedIncome"], got["businessDeduction"], c.health, c.adjusted, c.qbid)
		}
		if len(plain) > 0 && got["selfEmployment"] != plain["selfEmployment"] {
			t.Errorf("%s: self-employment tax changed from %d to %d", c.name, plain["selfEmployment"], got["selfEmployment"])
		}
	}
	in := inScope(400_000_00, 0, 0)
	in.HealthPremiums, in.SepContribution = 100_000_00, 72_000_00
	if out := Run(in); out.Result == nil || out.Result.TotalTax != 65_174_00 || amounts(out)["sepLimit"] != 72_000_00 {
		t.Errorf("$72,000 on $400,000 with $100,000 of premiums: %+v", out.Result)
	}
	in.HealthPremiums, in.SepContribution = 60_000_00, 72_000_00
	if out := Run(in); len(out.Refusals) != 1 || out.Refusals[0].Question != "simpleForm" {
		t.Errorf("$72,000 on $400,000: %+v", out.Refusals)
	}
	in.SepContribution = 72_001_00
	if out := Run(in); len(out.Refusals) != 1 || out.Refusals[0].Question != "sepAboveLimit" {
		t.Errorf("$72,001 on $400,000: %+v", out.Refusals)
	}
}

// TestPlanGetsTheRequest builds the inputs of the plan a second time, by the names of its fields, and compares. The cases are those of the second calculator, so
// an answer that is sent wrongly only for some amounts would show.
func TestPlanGetsTheRequest(t *testing.T) {
	var cases []struct{ Receipts, Expenses, Payments, Premiums, Sep int64 }
	readJSON(t, "bench/return/blind3/cases.json", &cases)
	cases = append(cases, struct{ Receipts, Expenses, Payments, Premiums, Sep int64 }{100_000_00, 0, 0, 70_001_00, 0})
	ids := Questions()
	for n, c := range cases {
		in := inScope(c.Receipts, c.Expenses, c.Payments)
		in.HealthPremiums, in.SepContribution = c.Premiums, c.Sep
		want := map[string]int64{"grossreceipts": c.Receipts, "expenses": c.Expenses, "estimatedpayments": c.Payments, "healthpremiums": c.Premiums, "sepcontribution": c.Sep}
		for i, q := range ids {
			switch (n + i) % 3 {
			case 0:
				delete(in.Answers, q.ID)
				want[strings.ToLower(q.ID)] = 0
			case 1:
				want[strings.ToLower(q.ID)] = 1
			case 2:
				in.Answers[q.ID] = true
				want[strings.ToLower(q.ID)] = 2
			}
		}
		p := reflect.ValueOf(plan(in))
		if p.NumField() != len(want) {
			t.Fatalf("the plan has %d inputs, the request %d", p.NumField(), len(want))
		}
		for i := range p.NumField() {
			if name := strings.ToLower(p.Type().Field(i).Name); p.Field(i).Int() != want[name] {
				t.Fatalf("%+v: the plan gets %d for %s, want %d", c, p.Field(i).Int(), name, want[name])
			}
		}
	}
}

// TestForgottenAnswers checks that the plan itself refuses inputs that nobody filled in: zero is no answer.
func TestForgottenAnswers(t *testing.T) {
	if out, err := (kernel.FreelancerReturnPlan{GrossReceipts: 100_000_00}).Run(); err == nil {
		t.Errorf("a plan without answers gives %d", out.TotalTax)
	}
}

// TestDisagreement gives the plan other inputs than the request has. There must be a refusal, and every refusal must have a reason.
func TestDisagreement(t *testing.T) {
	in := inScope(100_000_00, 0, 0)
	for _, change := range []func(*kernel.FreelancerReturnPlan){
		func(p *kernel.FreelancerReturnPlan) { p.OwnWork = yes },
		func(p *kernel.FreelancerReturnPlan) { p.Withheld = notStated },
		func(p *kernel.FreelancerReturnPlan) { p.Married = 7 },
	} {
		p := plan(in)
		change(&p)
		out := run(in, p)
		if out.Status != Refused || out.Result != nil || out.Lines != nil || len(out.Refusals) != 1 || out.Refusals[0].Code != "internal" || out.Refusals[0].Reason == "" {
			t.Errorf("%+v", out)
		}
	}
	// Another reason does not hide the fault.
	in.Answers["wages"] = true
	p := plan(in)
	p.OwnWork = yes
	if out := run(in, p); len(out.Refusals) != 2 || out.Refusals[0].Question != "wages" || out.Refusals[1].Code != "internal" {
		t.Errorf("%+v", out.Refusals)
	}
}

// TestJSONAgain checks what happens to a request that is read, passed on and read again, and to a response that is read over an older one.
func TestJSONAgain(t *testing.T) {
	good, err := json.Marshal(inScope(100_000_00, 0, 20_000_00))
	if err != nil {
		t.Fatal(err)
	}
	var in Request
	if err := json.Unmarshal(good, &in); err != nil {
		t.Fatal(err)
	}
	if again, err := json.Marshal(in); err != nil || string(again) != string(good) {
		t.Errorf("a good request changes on the way: %v", err)
	}
	for _, c := range []struct{ name, old, new string }{
		{"payments null", `"estimatedPaymentsCents":2000000`, `"estimatedPaymentsCents":null`},
		{"an answer twice", `"married":false`, `"married":false,"married":true`},
		{"a decimal", `"sepContributionCents":0`, `"sepContributionCents":0.0`},
		{"an unknown answer without a value", `"married":false`, `"married":false,"extra":null`},
		{"an unknown answer", `"married":false`, `"married":false,"extra":false`},
	} {
		bad := strings.Replace(string(good), c.old, c.new, 1)
		var in Request
		if err := json.Unmarshal([]byte(bad), &in); err != nil || bad == string(good) {
			t.Fatalf("%s: %v", c.name, err)
		}
		if out := Run(in); out.Status != Refused || len(out.Refusals) != 1 || out.Refusals[0].Code != "invalid" {
			t.Errorf("%s: %+v", c.name, out)
		}
		if b, err := json.Marshal(in); err == nil {
			t.Errorf("%s: the faulty request is written again as %.80s", c.name, b)
		}
	}
	answer, _ := json.Marshal(Run(in))
	in.Answers["married"] = true
	refusal, _ := json.Marshal(Run(in))
	var out Response
	for _, b := range [][]byte{answer, refusal} {
		if err := json.Unmarshal(b, &out); err != nil {
			t.Fatal(err)
		}
	}
	if out.Status != Refused || out.Result != nil || out.Lines != nil || out.Assumptions != nil {
		t.Errorf("the refusal kept parts of the earlier answer: %+v", out)
	}
}

// TestCopies changes what the package handed out and checks that the next answer is the same.
func TestCopies(t *testing.T) {
	in := inScope(100_000_00, 0, 0)
	before, _ := json.Marshal(Run(in))
	out := Run(in)
	for _, l := range out.Lines {
		for i := range l.From {
			l.From[i] = "changed"
		}
	}
	for i := range out.Assumptions {
		out.Assumptions[i] = "changed"
	}
	first := Questions()[0]
	slices.Reverse(Questions())
	Questions()[0].Question = "changed"
	if after, _ := json.Marshal(Run(in)); string(after) != string(before) || Questions()[0] != first {
		t.Error("a caller can change later answers")
	}
}

// arguments completes the amounts of From to the arguments of a rule. Status 0 is single, and "active" is 1 because the plan refuses other businesses.
func arguments(r kernel.Rule, from []int64) []int64 {
	args := from
	for _, in := range r.Inputs[len(from):] {
		v := int64(0)
		if in.Name == "active" {
			v = 1
		}
		args = append(args, v)
	}
	return args
}

// TestLinesExplainThemselves works out every line again from the lines it names: with the rule it names, or by the addition its note describes.
func TestLinesExplainThemselves(t *testing.T) {
	sums := map[string]func(v []int64) int64{
		"netProfit":         func(v []int64) int64 { return v[0] - v[1] },
		"selfEmployment":    func(v []int64) int64 { return v[0] + v[1] },
		"earnedIncome":      func(v []int64) int64 { return v[0] - v[1] },
		"adjustments":       func(v []int64) int64 { return v[0] + v[1] + v[2] },
		"adjustedIncome":    func(v []int64) int64 { return v[0] - v[1] },
		"taxableBefore":     func(v []int64) int64 { return max(0, v[0]-v[1]) },
		"businessDeduction": func(v []int64) int64 { return max(min(v[0], v[1]), v[2]) },
		"taxableAmount":     func(v []int64) int64 { return max(0, v[0]-v[1]-v[2]) },
		"otherTaxesLine":    func(v []int64) int64 { return v[0] + v[1] },
		"totalTax":          func(v []int64) int64 { return v[0] + v[1] },
		"overpaid":          func(v []int64) int64 { return max(0, v[0]-v[1]) },
		"balanceDue":        func(v []int64) int64 { return max(0, v[0]-v[1]) },
	}
	inputs := map[string]func(Request) int64{
		"receiptsLine": func(r Request) int64 { return r.GrossReceipts }, "expensesLine": func(r Request) int64 { return r.Expenses },
		"paymentsLine": func(r Request) int64 { return r.EstimatedPayments }, "premiumsLine": func(r Request) int64 { return r.HealthPremiums },
		"sepLine": func(r Request) int64 { return r.SepContribution },
	}
	for receipts := int64(24_000_49); receipts < 230_000_00; receipts += 3_217_51 {
		in := inScope(receipts, receipts/90, receipts/7)
		in.HealthPremiums, in.SepContribution = receipts%30_000_00, receipts%7*receipts/45
		out := Run(in)
		if out.Status != Calculated {
			t.Fatalf("%d: %+v", receipts, out.Refusals)
		}
		got := amounts(out)
		for _, l := range out.Lines {
			var v []int64
			if f := inputs[l.ID]; f != nil {
				v = append(v, f(in))
			}
			for _, id := range l.From {
				a, ok := got[id]
				if !ok {
					t.Fatalf("%s is worked out from %s, which is not a line", l.ID, id)
				}
				v = append(v, a)
			}
			if l.Form == "" || l.Label == "" || l.How == "" || l.Amount%100 != 0 {
				t.Errorf("%s: incomplete line %+v", l.ID, l)
			}
			want := int64(-1)
			if l.Rule == "" {
				if sums[l.ID] == nil {
					t.Fatalf("%s names no rule", l.ID)
				}
				want = sums[l.ID](v)
			} else {
				r, ok := kernel.Lookup(l.Rule)
				if !ok || l.Law == "" {
					t.Fatalf("%s names rule %q, law %q", l.ID, l.Rule, l.Law)
				}
				var err error
				if want, err = r.Eval(arguments(r, v)...); err != nil {
					t.Fatalf("%s: %v", l.ID, err)
				}
			}
			if want != l.Amount {
				t.Errorf("receipts %d: %s shows %d, its own explanation gives %d", receipts, l.ID, l.Amount, want)
			}
		}
	}
}

// TestSameAnswer runs the same requests twice and compares the JSON.
func TestSameAnswer(t *testing.T) {
	for _, in := range []Request{inScope(90_000_00, 1, 2), inScope(1, 2, 3), {}, {TaxYear: 2026, Answers: map[string]bool{"b": true, "a": false, "married": true}}} {
		a, b := Run(in), Run(in)
		x, _ := json.Marshal(a)
		y, _ := json.Marshal(b)
		if !reflect.DeepEqual(a, b) || string(x) != string(y) {
			t.Errorf("two answers to %+v", in)
		}
	}
}

// TestQuotes looks up the words of every refusal in the archived law.
func TestQuotes(t *testing.T) {
	quotes := map[string]Refusal{}
	for id, r := range limits {
		quotes[id] = r
	}
	for _, q := range Questions() {
		quotes[q.ID] = Refusal{Cite: q.Cite, Source: q.Source, Quote: q.Quote, Reason: q.Refusal}
	}
	squeeze := func(s string) string { return strings.Join(strings.Fields(s), " ") }
	texts := map[string]string{}
	for id, r := range quotes {
		if texts[r.Source] == "" {
			data, err := os.ReadFile(filepath.Join(root, "law", r.Source))
			if err != nil {
				t.Errorf("%s: %v", id, err)
				continue
			}
			texts[r.Source] = squeeze(string(data))
		}
		if r.Quote == "" || r.Cite == "" || r.Reason == "" || !strings.Contains(texts[r.Source], squeeze(r.Quote)) {
			t.Errorf("%s: %q is not in %s", id, r.Quote, r.Source)
		}
	}
}

func ExampleRun() {
	in := Request{TaxYear: 2026, GrossReceipts: 12_000_000, Expenses: 2_000_000, EstimatedPayments: 2_000_000, Answers: map[string]bool{}}
	for _, q := range Questions() {
		in.Answers[q.ID] = false
	}
	out := Run(in)
	fmt.Println(out.Status, out.Result.TotalTax/100, out.Result.BalanceDue/100, out.Result.Overpaid/100)
	in.HealthPremiums, in.SepContribution = 720_000, 1_500_000
	out = Run(in)
	fmt.Println(out.Status, out.Result.TotalTax/100, out.Result.BalanceDue/100, out.Result.Overpaid/100)
	in.Answers["marketplace"] = true
	out = Run(in)
	fmt.Println(out.Status, out.Refusals[0].Reason)
	// Output:
	// calculated 22366 2366 0
	// calculated 19128 0 872
	// refused The premium tax credit has to be settled on Form 8962. It depends on your income, and your income depends on the premiums that the credit leaves for you to deduct. This circular calculation is not supported.
}
