package freelancer

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"reflect"
	"regexp"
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
		"adjustedIncome":    func(v []int64) int64 { return v[0] - v[1] },
		"taxableBefore":     func(v []int64) int64 { return max(0, v[0]-v[1]) },
		"businessIncome":    func(v []int64) int64 { return v[0] - v[1] },
		"businessDeduction": func(v []int64) int64 { return max(min(v[0], v[1]), v[2]) },
		"taxableAmount":     func(v []int64) int64 { return max(0, v[0]-v[1]-v[2]) },
		"otherTaxesLine":    func(v []int64) int64 { return v[0] + v[1] },
		"totalTax":          func(v []int64) int64 { return v[0] + v[1] },
		"overpaid":          func(v []int64) int64 { return max(0, v[0]-v[1]) },
		"balanceDue":        func(v []int64) int64 { return max(0, v[0]-v[1]) },
	}
	inputs := map[string]func(Request) int64{
		"receiptsLine": func(r Request) int64 { return r.GrossReceipts }, "expensesLine": func(r Request) int64 { return r.Expenses },
		"paymentsLine": func(r Request) int64 { return r.EstimatedPayments },
	}
	for receipts := int64(24_000_49); receipts < 230_000_00; receipts += 3_217_51 {
		in := inScope(receipts, receipts/90, receipts/7)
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
	in.Answers["spouseItemizes"] = true
	out = Run(in)
	fmt.Println(out.Status, out.Refusals[0].Reason)
	// Output:
	// calculated 22366 2366 0
	// refused Your spouse itemizes, so you cannot take the standard deduction. This engine has no itemized deductions.
}
