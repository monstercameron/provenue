package freelancer

import "testing"

// TestPeople puts the answers that a reader gave for 240 people described in plain words (bench/return/reader/round3) through the engine and compares who
// gets a result with the label of the author. It reports; it does not demand a perfect list of questions, because the answers belong to version 3 of the questions.
// Version 4 asks more, and nobody has answered its questions for these people; the author of version 4 knew them.
func TestPeople(t *testing.T) {
	var people []struct {
		N                                           int
		Description, Line, Why                      string
		Receipts, Expenses, Payments, Premiums, Sep int64
		InScope                                     bool `json:"in_scope"`
	}
	var answers []struct {
		N       int
		Yes     []string
		Notices []int
	}
	readJSON(t, "bench/return/reader/round3/people.json", &people)
	readJSON(t, "bench/return/reader/round3/answers.json", &answers)
	said := map[int]int{}
	for i, a := range answers {
		said[a.N] = i
	}
	count := map[string]int{}
	for _, p := range people {
		a := answers[said[p.N]]
		in := inScope(p.Receipts*100, p.Expenses*100, p.Payments*100)
		in.HealthPremiums, in.SepContribution = p.Premiums*100, p.Sep*100
		for _, id := range a.Yes {
			if id == "sepRateBelow" { // its name in version 3
				id = "sepLowRate"
			}
			if _, ok := in.Answers[id]; ok {
				in.Answers[id] = true
			}
		}
		label := map[bool]string{true: "in scope", false: "out of scope"}[p.InScope]
		out := Run(in)
		status := out.Status
		if len(a.Yes) == 0 && status == Refused {
			status += " because of an amount"
		}
		if !p.InScope && out.Status == Calculated && len(a.Notices) > 0 {
			status += " beside a sentence that is not true"
		}
		count[label+", "+string(status)]++
		if p.InScope == (out.Status == Refused) {
			t.Logf("%d %s, %s: %s | yes %v notices %v | %s: %s", p.N, label, status, p.Description, a.Yes, a.Notices, p.Line, p.Why)
		}
	}
	t.Log(count)
}
