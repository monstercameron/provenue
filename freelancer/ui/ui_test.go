package ui

import (
	"context"
	"html"
	"net/http/httptest"
	"os"
	"regexp"
	"slices"
	"strings"
	"testing"

	"github.com/monstercameron/provenue/freelancer/reasons"
	"github.com/monstercameron/provenue/tax/freelancer"
)

func TestParseMoney(t *testing.T) {
	good := map[string]int64{"85,000": 85_000_00, "$85,000.50": 85_000_50, "$ 2000": 2000_00, " 7.5 ": 7_50, ".05": 5, "0": 0, "1,000,000": 1_000_000_00, "3.": 3_00}
	for text, want := range good {
		if got, err := parseMoney(text); err != nil || got != want {
			t.Errorf("parseMoney(%q) = %d, %v; want %d", text, got, err, want)
		}
	}
	bad := map[string]error{"": errEmpty, "  ": errEmpty, "$": errAmount, ".": errAmount, "-5": errNegative, "$-5": errNegative, "(5)": errNegative, "1,00": errAmount, "1,0000": errAmount,
		",100": errAmount, "1.234": errAmount, "1.2.3": errAmount, "1e3": errAmount, "abc": errAmount, "85k": errAmount, "1 000": errAmount, "٣": errAmount, "92233720368547758079": errLarge}
	for text, want := range bad {
		if got, err := parseMoney(text); err != want {
			t.Errorf("parseMoney(%q) = %d, %v; want %v", text, got, err, want)
		}
	}
	for _, v := range []int64{0, 5, 2000_00, 8029_01} {
		if got, err := parseMoney(plain(v)); err != nil || got != v {
			t.Errorf("%d written as %q is read as %d, %v", v, plain(v), got, err)
		}
	}
}

// render returns the whole page and the part with the result, after act changed the form.
func render(t *testing.T, act func(*form)) (page, result string) {
	t.Helper()
	w := httptest.NewRecorder()
	build(func(ctx context.Context) *form {
		f := newForm(ctx)
		act(f)
		return f
	}).Handler().ServeHTTP(w, httptest.NewRequest("GET", "/", nil))
	if w.Code != 200 {
		t.Fatalf("status %d", w.Code)
	}
	page = html.UnescapeString(comment.ReplaceAllString(w.Body.String(), ""))
	_, rest, ok := strings.Cut(page, `data-part="result"`)
	result, _, ok2 := strings.Cut(rest, `id="developers"`)
	if !ok || !ok2 {
		t.Fatal("the page has no result section")
	}
	for _, want := range []string{"An engine demo, not tax advice.", "No tax professional has reviewed it.", "Nothing you type leaves this browser.", "does not mean “correct”"} {
		if !strings.Contains(page, want) {
			t.Errorf("%q is missing", want)
		}
	}
	for _, wrong := range []string{"The program made an error", "%!"} {
		if strings.Contains(page, wrong) {
			t.Errorf("the page says %q", wrong)
		}
	}
	return page, result
}

var (
	amountShown = regexp.MustCompile(`\$\d`)
	// comment is a mark of the framework, such as <!--$91-->, which a reader does not see.
	comment = regexp.MustCompile(`(?s)<!--.*?-->`)
)

func TestEveryQuestionIsOnThePage(t *testing.T) {
	page, _ := render(t, func(f *form) { f.fill(examples[1]) })
	groups := map[string]bool{}
	for _, q := range freelancer.Questions() {
		groups[q.Group] = true
		if !strings.Contains(page, q.Question) || !strings.Contains(page, `data-question="`+q.ID+`"`) {
			t.Errorf("the question %s is missing", q.ID)
		}
	}
	for g := range groups {
		if !strings.Contains(page, `data-none="`+g+`"`) {
			t.Errorf("the group %q cannot be confirmed", g)
		}
	}
}

func TestUnanswered(t *testing.T) {
	page, result := render(t, func(*form) {})
	if !strings.Contains(result, "No result yet") || amountShown.MatchString(result) {
		t.Error("an empty form must show that there is no result, and no amount")
	}
	f := newForm(t.Context())
	for _, name := range f.now.missing() {
		if !strings.Contains(result, name) {
			t.Errorf("the result does not say that %q is missing", name)
		}
	}
	// The questions about the premiums and the SEP wait for their amounts, which are missing themselves.
	if len(f.now.missing()) != len(f.groups)-2+5 || !strings.Contains(page, "There is no request yet") {
		t.Error("the empty form is not wholly unanswered")
	}

	// All amounts and all groups but one: only that one is named, and the request leaves its questions out.
	_, result = render(t, func(f *form) {
		f.fill(examples[0])
		f.confirm(f.groups[1], false)
		if got := f.now.missing(); !slices.Equal(got, []string{f.groups[1].name}) {
			t.Errorf("missing: %v", got)
		}
		for _, q := range f.groups[1].questions {
			if _, ok := f.now.request.Answers[q.ID]; ok {
				t.Errorf("%s was not answered but is in the request", q.ID)
			}
		}
	})
	if !strings.Contains(result, "No result yet") || strings.Contains(result, `data-result="refused"`) || amountShown.MatchString(result) {
		t.Error("a missing answer must be shown as missing, without amounts")
	}
}

func TestCalculated(t *testing.T) {
	var answer freelancer.Response
	page, result := render(t, func(f *form) {
		f.fill(examples[0])
		answer = f.now.answer
		for _, l := range answer.Lines {
			open, _ := f.state(l.ID)
			open.Set(true)
		}
	})
	if answer.Status != freelancer.Calculated {
		t.Fatalf("the first example is refused: %v", answer.Refusals)
	}
	for _, want := range []string{dollars(answer.Result.TotalTax), "Total tax", "Taken for granted"} {
		if !strings.Contains(result, want) {
			t.Errorf("%q is missing", want)
		}
	}
	for _, l := range answer.Lines {
		if _, ok := reasons.For(l.Rule); ok && !strings.Contains(result, "It does not mean that they read the law correctly") {
			t.Error("the limits of the proofs are missing")
		}
	}
	at := 0
	known := map[string]bool{}
	for _, l := range answer.Lines {
		i := strings.Index(result, `data-line="`+l.ID+`"`)
		if i < at {
			t.Errorf("line %s is missing or not in order", l.ID)
			continue
		}
		at = i
		for _, want := range []string{l.Label, dollars(l.Amount), l.How, l.Law} {
			if !strings.Contains(result[i:], want) {
				t.Errorf("line %s: %q is missing", l.ID, want)
			}
		}
		for _, id := range l.From {
			if !known[id] {
				t.Errorf("line %s uses %s, which is not above it", l.ID, id)
			}
		}
		known[l.ID] = true
	}
	if !strings.Contains(page, `"status": "calculated"`) || !strings.Contains(page, `"grossReceiptsCents": 9000000`) || !strings.Contains(page, Procedure) {
		t.Error("the developers' part does not show the request and the response")
	}
}

// TestRulesHaveReasons checks that no line of any example uses a rule outside the list, and that the page can explain it.
func TestRulesHaveReasons(t *testing.T) {
	var missing []string
	f := newForm(t.Context())
	for _, e := range examples {
		for _, receipts := range []int64{e.receipts, 25_000_00, 240_000_00} {
			e.receipts, e.yes = receipts, nil
			f.fill(e)
			for _, l := range f.now.answer.Lines {
				if l.Rule == "" {
					continue
				}
				if !slices.Contains(reasons.Rules, l.Rule) {
					t.Errorf("line %s uses %s, which is not in reasons.Rules", l.ID, l.Rule)
				} else if _, ok := reasons.For(l.Rule); !ok && !slices.Contains(missing, l.Rule) {
					missing = append(missing, l.Rule)
				}
			}
		}
	}
	if len(missing) > 0 {
		t.Errorf("no theorem yet for %v; run go run ./freelancer/gen after explain.json is renewed", missing)
	}
}

func TestRefused(t *testing.T) {
	{
		f := newForm(t.Context())
		for _, e := range examples[:2] {
			if f.fill(e); !f.now.calculated() {
				t.Errorf("the example %q is refused: %v", e.label, f.now.reasons)
			}
		}
	}
	for _, e := range examples[2:] {
		t.Run(e.label, func(t *testing.T) {
			var o outcome
			_, result := render(t, func(f *form) { f.fill(e); o = f.now })
			if !o.refused() || !strings.Contains(result, `data-result="refused"`) {
				t.Fatalf("not refused: %s", o.summary())
			}
			codes := map[string]string{}
			for _, r := range o.reasons {
				codes[r.Question] = r.Code
				for _, want := range []string{r.Reason, r.Quote, r.Cite} {
					if !strings.Contains(result, want) {
						t.Errorf("%s: %q is missing", r.Question, want)
					}
				}
			}
			for _, id := range e.yes {
				if codes[id] != "out_of_scope" {
					t.Errorf("no reason for the answer yes to %s", id)
				}
			}
			for _, wrong := range []string{`data-result="calculated"`, "Total tax", "Balance due", "Overpaid", "data-line="} {
				if strings.Contains(result, wrong) {
					t.Errorf("a refusal shows %q", wrong)
				}
			}
			// Only the words of a reason or of the law may name an amount, such as a limit.
			for _, r := range o.reasons {
				result = strings.NewReplacer(sentence(r.Reason), "", r.Quote, "").Replace(result)
			}
			if a := amountShown.FindString(result); a != "" {
				i := strings.Index(result, a)
				t.Errorf("there is an amount next to a refusal: %q", result[max(0, i-60):i+20])
			}
			if s := o.summary(); amountShown.MatchString(s) {
				t.Errorf("the summary of a refusal has an amount: %s", s)
			}
		})
	}
}

func TestBadAmount(t *testing.T) {
	for text, want := range map[string]error{"eighty": errAmount, "-5": errNegative, "": errEmpty} {
		page, result := render(t, func(f *form) {
			f.fill(examples[0])
			f.receipts.text.Set(text)
			f.receipts.read()
			f.changed()
		})
		if !strings.Contains(page, want.Error()) || !strings.Contains(page, `aria-invalid="true"`) {
			t.Errorf("%q: the field does not say %q", text, want)
		}
		if !strings.Contains(result, "Gross receipts (cannot be read)") || strings.Contains(result, "Total tax") || !strings.Contains(page, "There is no request yet") {
			t.Errorf("%q: there must be no result", text)
		}
	}
}

// TestInvalidInput checks that an amount beyond the engine's limit is refused as an input and not as a case without a rule.
func TestInvalidInput(t *testing.T) {
	_, result := render(t, func(f *form) {
		f.fill(examples[0])
		f.receipts.set(9_000_000_000_000_00)
		f.changed()
	})
	if !strings.Contains(result, "does not accept this input") || strings.Contains(result, "lacks a rule") || strings.Contains(result, "Total tax") {
		t.Error("the refusal of an input is not shown as one")
	}
}

// typeIn types into a field, as a visitor does.
func (f *form) typeIn(a *amount, text string) {
	a.text.Set(text)
	f.typed(a)
	f.changed()
}

// TestQuestionsAboutAnAmount follows the two groups that are about one amount. They are not asked while it is zero, and they are open again after each change.
func TestQuestionsAboutAnAmount(t *testing.T) {
	for name, about := range aboutAmount {
		t.Run(name, func(t *testing.T) {
			f := newForm(t.Context())
			f.fill(examples[0])
			a, g := about(f), f.groups[slices.IndexFunc(f.groups, func(g *group) bool { return g.name == name })]
			if g.shown() || !f.now.calculated() {
				t.Fatalf("with an amount of zero the questions must not be asked: %s", f.now.summary())
			}
			for _, q := range g.questions {
				if yes, ok := f.now.request.Answers[q.ID]; yes || !ok {
					t.Errorf("%s has no explicit answer in the request", q.ID)
				}
			}
			for _, text := range []string{"5,000", "6000"} {
				f.typeIn(a, text)
				if !g.shown() || g.answered() || f.now.calculated() || !slices.Equal(f.now.missing(), []string{name}) {
					t.Fatalf("after %s the questions must be open: %s", text, f.now.summary())
				}
				for _, q := range g.questions {
					if _, ok := f.now.request.Answers[q.ID]; ok {
						t.Errorf("%s was not answered but is in the request", q.ID)
					}
				}
				if f.confirm(g, true); !f.now.calculated() {
					t.Fatalf("answered and not calculated: %v", f.now.reasons)
				}
			}
			if f.typeIn(a, "6,000.00"); !f.now.calculated() {
				t.Error("the same amount, typed in another way, takes back the answers")
			}
			if f.tick(g, 0, true); !f.now.refused() {
				t.Error("a yes does not lead to a refusal")
			}
			if f.typeIn(a, "7000"); !f.now.refused() {
				t.Error("a yes is lost when the amount changes")
			}
			// A yes about money that is no longer entered says nothing about money that is entered later.
			if f.typeIn(a, "0"); !f.now.calculated() {
				t.Errorf("an amount of zero is refused: %v", f.now.reasons)
			}
			if f.typeIn(a, "1"); g.answered() {
				t.Error("an old answer came back with a new amount")
			}
			f.confirm(g, true)
			f.typeIn(a, "x")
			if f.typeIn(a, "1"); g.answered() {
				t.Error("the answers survived an amount that could not be read")
			}
		})
	}
	page, _ := render(t, func(f *form) { f.fill(examples[0]) })
	if strings.Contains(page, `data-question="sepAgreement"`) || strings.Count(page, "Not asked, because you typed 0") != 2 {
		t.Error("the page does not say that it leaves out questions")
	}
}

// TestExamples checks the examples as they are loaded. The totals of the first two were worked out as in TestHeadline.
func TestExamples(t *testing.T) {
	want := []struct {
		amounts [5]int64
		summary string
	}{
		{[5]int64{90_000_00, 10_000_00, 12_000_00, 0, 0}, "Demo only, not for filing. Total tax $16,645. Balance due $4,645."},
		{[5]int64{90_000_00, 10_000_00, 8_000_00, 7_200_00, 10_000_00}, "Demo only, not for filing. Total tax $14,995. Balance due $6,995."},
		{[5]int64{72_000_00, 6_500_00, 9_000_00, 0, 0}, "Refused, for 2 reasons."},
		{[5]int64{64_000_00, 14_000_00, 6_000_00, 0, 0}, "Refused, for one reason."},
		{[5]int64{400_000_00, 20_000_00, 90_000_00, 0, 0}, "Refused, for one reason."},
	}
	if len(want) != len(examples) {
		t.Fatalf("%d examples", len(examples))
	}
	f := newForm(t.Context())
	for i, e := range examples {
		f.fill(e)
		r := f.now.request
		if got := [5]int64{r.GrossReceipts, r.Expenses, r.EstimatedPayments, r.HealthPremiums, r.SepContribution}; got != want[i].amounts || f.now.summary() != want[i].summary {
			t.Errorf("%s: %v %q", e.label, got, f.now.summary())
		}
	}
}

// TestInherited checks that the answers of an example are marked until the visitor gives their own.
func TestInherited(t *testing.T) {
	mark := `data-inherited="true"`
	page, result := render(t, func(f *form) { f.fill(examples[1]) })
	if !strings.Contains(result, mark) || !strings.Contains(page, "Answered by the example, not by you") {
		t.Error("the answers of an example are not marked")
	}
	page, result = render(t, func(f *form) {
		f.fill(examples[1])
		for _, g := range f.groups {
			f.confirm(g, true)
		}
	})
	if strings.Contains(result, mark) || strings.Contains(page, "Answered by the example") {
		t.Error("the visitor's own answers are marked as those of the example")
	}
}

// TestPassages checks that the page shows words of the law for every line with a rule, and that they are in the archive.
func TestPassages(t *testing.T) {
	var lines []freelancer.Line
	_, result := render(t, func(f *form) {
		f.fill(examples[1])
		lines = f.now.answer.Lines
		for _, l := range lines {
			open, _ := f.state(l.ID)
			open.Set(true)
		}
	})
	for i, l := range lines {
		if l.Rule == "" {
			continue
		}
		part := result[strings.Index(result, `data-line="`+l.ID+`"`):]
		if i+1 < len(lines) {
			part = part[:strings.Index(part, `data-line="`+lines[i+1].ID+`"`)]
		}
		if !strings.Contains(part, "<blockquote") || !strings.Contains(part, "Read the ") {
			t.Errorf("%s: no words of the law behind %s", l.ID, l.Rule)
		}
	}
	squeeze := func(s string) string { return strings.Join(strings.Fields(s), " ") }
	for _, rule := range reasons.Rules {
		for _, p := range reasons.Passages(rule) {
			data, err := os.ReadFile("../../law/" + p.Source)
			if err != nil || !strings.Contains(squeeze(string(data)), p.Quote) {
				t.Errorf("%s: %q is not in %s (%v)", rule, p.Quote, p.Source, err)
			}
		}
	}
}

// TestInternalFault checks that a disagreement inside the program is shown as a fault of the program.
func TestInternalFault(t *testing.T) {
	_, result := render(t, func(f *form) {
		f.fill(examples[0])
		f.now.answer = freelancer.Response{Status: freelancer.Refused, Refusals: []freelancer.Refusal{{Code: "internal", Question: "askWages", Reason: "The program has a fault."}}}
		f.now.reasons = f.now.answer.Refusals
	})
	if !strings.Contains(result, "Refused: the program has a fault") || strings.Contains(result, "Total tax") {
		t.Error("a fault of the program is not shown as one")
	}
}

// TestTicks checks that "none of these" and the questions of a group exclude each other, and that nothing counts as an answer by itself.
func TestTicks(t *testing.T) {
	f := newForm(t.Context())
	g := f.groups[0]
	if g.answered() {
		t.Error("a new group is answered")
	}
	f.confirm(g, true)
	f.tick(g, 0, true)
	if g.none.Peek() || g.ticked() != 1 || !g.answered() {
		t.Error("a tick must take back that nothing applies")
	}
	f.confirm(g, true)
	if g.ticked() != 0 || !g.answered() {
		t.Error("to confirm that nothing applies must take back the ticks")
	}
	f.confirm(g, false)
	if g.answered() {
		t.Error("the group is answered without an answer")
	}
}

// headline finds the two figures at the top of a result with their names.
var headline = regexp.MustCompile(`(?s)<dt[^>]*>([^<]*)</dt><dd[^>]*>([^<]*)</dd>`)

// TestHeadline types two cases into the fields and looks for the figures where a reader looks for them. The expected amounts are written here by hand from the
// blind calculator in bench/return/blind, which shares nothing with this program. That calculator does not know the two deductions; the third case was worked
// out by hand on the forms, with the printed Tax Table ($3,691 for $32,838).
func TestHeadline(t *testing.T) {
	const warning = "Demo only. Do not use it for filing. A penalty for paying too little during the year is not included."
	for _, c := range []struct {
		typed   [5]string
		request [5]int64
		figures [][2]string
		summary string
	}{
		{[5]string{"90,000", "10,000", "12,000", "0", "0"}, [5]int64{90_000_00, 10_000_00, 12_000_00, 0, 0}, [][2]string{{"Total tax", "$16,645"}, {"Balance due", "$4,645"}},
			"Demo only, not for filing. Total tax $16,645. Balance due $4,645."},
		{[5]string{"120000", "$20,000", "23,000.00", "0", "0"}, [5]int64{120_000_00, 20_000_00, 23_000_00, 0, 0}, [][2]string{{"Total tax", "$22,366"}, {"Overpaid", "$634"}},
			"Demo only, not for filing. Total tax $22,366. Overpaid $634."},
		{[5]string{"90,000", "10,000", "8,000", "7,200", "10,000"}, [5]int64{90_000_00, 10_000_00, 8_000_00, 7_200_00, 10_000_00}, [][2]string{{"Total tax", "$14,995"}, {"Balance due", "$6,995"}},
			"Demo only, not for filing. Total tax $14,995. Balance due $6,995."},
	} {
		var o outcome
		page, result := render(t, func(f *form) {
			f.fill(examples[0])
			for i, text := range c.typed {
				f.typeIn(f.amounts()[i], text)
			}
			for _, g := range f.groups {
				f.confirm(g, true)
			}
			o = f.now
		})
		if got := [5]int64{o.request.GrossReceipts, o.request.Expenses, o.request.EstimatedPayments, o.request.HealthPremiums, o.request.SepContribution}; got != c.request {
			t.Errorf("the request has %v, want %v", got, c.request)
		}
		top, _, _ := strings.Cut(result, "Open a line to see")
		var figures [][2]string
		for _, m := range headline.FindAllStringSubmatch(top, -1) {
			figures = append(figures, [2]string{m[1], m[2]})
		}
		if !slices.Equal(figures, c.figures) {
			t.Errorf("the figures are %v, want %v", figures, c.figures)
		}
		if !strings.Contains(top, warning) {
			t.Error("the warning beside the figures is missing")
		}
		if o.summary() != c.summary || !strings.Contains(page, c.summary) {
			t.Errorf("the summary is %q, want %q", o.summary(), c.summary)
		}
	}
}

// TestEveryTick ticks each box alone. The request must hold a yes for that question and a no for all others, and the engine must see it.
func TestEveryTick(t *testing.T) {
	f := newForm(t.Context())
	for _, g := range f.groups {
		for i, q := range g.questions {
			f.fill(examples[1])
			f.tick(g, i, true)
			for id, yes := range f.now.request.Answers {
				if yes != (id == q.ID) {
					t.Errorf("only %s is ticked, and the request says %t to %s", q.ID, yes, id)
				}
			}
			if len(f.now.request.Answers) != len(freelancer.Questions()) {
				t.Errorf("%d answers in the request", len(f.now.request.Answers))
			}
			request := f.now.request
			request.Answers = map[string]bool{}
			for _, other := range freelancer.Questions() {
				request.Answers[other.ID] = other.ID == q.ID
			}
			if want := freelancer.Run(request); f.now.refused() != (want.Status == freelancer.Refused) {
				t.Errorf("%s: the page and the engine disagree about a refusal", q.ID)
			} else if f.now.calculated() {
				t.Errorf("%s is ticked and there is still a result", q.ID)
			}
		}
	}
}
