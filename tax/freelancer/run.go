package freelancer

import (
	"errors"
	"fmt"
	"maps"
	"slices"

	"github.com/monstercameron/provenue/kernel"
)

// answer values of the plan.
const (
	no int64 = iota
	yes
	notStated
)

// Run works out one return. It always gives a Response: a case that is not supported, incomplete or malformed is refused with every reason found.
func Run(in Request) Response {
	out := Response{Version: Version, TaxYear: TaxYear, Status: Refused, Refusals: append(slices.Clone(in.problems), refusals(in)...)}
	// The plan is asked in every case. It refuses the same answers on its own, which is proved; the list above only finds words for it.
	answer, err := plan(in).Run()
	if err != nil {
		if r, ok := amountRefusal(err, in); ok {
			out.Refusals = append(out.Refusals, r)
		}
	}
	if err != nil || len(out.Refusals) > 0 {
		return out
	}
	out.Status = Calculated
	out.Result = &Result{TotalTax: answer.TotalTax, BalanceDue: answer.BalanceDue, Overpaid: answer.Overpaid}
	out.Assumptions = answer.Assumptions
	for _, l := range answer.Income {
		out.Lines = append(out.Lines, Line{ID: l.ID, Form: l.Form, Label: l.Label, Amount: l.Amount, How: l.Note, From: from[l.ID], Rule: l.Rule, Law: l.Law})
	}
	return out
}

// plan fills in the inputs of the plan. A test checks that every question reaches the field with its name.
func plan(in Request) kernel.FreelancerReturnPlan {
	a := func(id string) int64 { return answer(id, in.Answers) }
	return kernel.FreelancerReturnPlan{
		GrossReceipts:     in.GrossReceipts,
		Expenses:          in.Expenses,
		EstimatedPayments: in.EstimatedPayments,
		OtherPeriod:       a("otherPeriod"),
		NotUsResident:     a("notUsResident"),
		Married:           a("married"),
		SpouseItemizes:    a("spouseItemizes"),
		OtherStatus:       a("otherStatus"),
		Dependent:         a("dependent"),
		OwnDependents:     a("ownDependents"),
		Senior:            a("senior"),
		Blind:             a("blind"),
		NotSoleOwner:      a("notSoleOwner"),
		OtherBusiness:     a("otherBusiness"),
		NotActive:         a("notActive"),
		SpecialWork:       a("specialWork"),
		FormerEmployer:    a("formerEmployer"),
		Cooperative:       a("cooperative"),
		LossesCarried:     a("lossesCarried"),
		Foreign:           a("foreign"),
		Inventory:         a("inventory"),
		SpecialIncome:     a("specialIncome"),
		ReceiptsWrong:     a("receiptsWrong"),
		ExpensesWrong:     a("expensesWrong"),
		PaymentsWrong:     a("paymentsWrong"),
		Wages:             a("wages"),
		Investments:       a("investments"),
		OtherIncome:       a("otherIncome"),
		Itemizes:          a("itemizes"),
		Charity:           a("charity"),
		HealthInsurance:   a("healthInsurance"),
		Marketplace:       a("marketplace"),
		Retirement:        a("retirement"),
		OtherAdjustments:  a("otherAdjustments"),
		Tips:              a("tips"),
		Overtime:          a("overtime"),
		CarLoan:           a("carLoan"),
		Credits:           a("credits"),
		OtherTaxes:        a("otherTaxes"),
		MinimumTaxItems:   a("minimumTaxItems"),
		Withheld:          a("withheld"),
	}
}

func invalid(field, reason string) Refusal {
	return Refusal{Code: "invalid", Question: field, Reason: reason}
}

// refusals finds everything wrong with the request that can be told without a calculation.
func refusals(in Request) []Refusal {
	var out []Refusal
	if in.Version != "" && in.Version != Version {
		out = append(out, invalid("version", fmt.Sprintf("This engine answers version %s, not %q.", Version, in.Version)))
	}
	if in.TaxYear != TaxYear {
		out = append(out, invalid("taxYear", fmt.Sprintf("Only tax year %d is supported.", TaxYear)))
	}
	known := map[string]bool{}
	for _, q := range Questions() {
		known[q.ID] = true
		out = append(out, ask(q, in.Answers)...)
	}
	for _, id := range slices.Sorted(maps.Keys(in.Answers)) {
		if !known[id] {
			out = append(out, invalid(id, "There is no question with this name in this version."))
		}
	}
	return out
}

func ask(q Question, answers map[string]bool) []Refusal {
	r := Refusal{Question: q.ID, Cite: q.Cite, Source: q.Source, Quote: q.Quote}
	switch answer(q.ID, answers) {
	case no:
		return nil
	case yes:
		r.Code, r.Reason = "out_of_scope", q.Refusal
	default:
		r.Code, r.Reason = "not_answered", "This question has no answer yet: "+q.Question
	}
	return []Refusal{r}
}

func answer(id string, answers map[string]bool) int64 {
	switch v, ok := answers[id]; {
	case !ok:
		return notStated
	case v:
		return yes
	}
	return no
}

// limits holds the sentence for each amount that leads out of scope. The key is the step of the plan that refuses, and the passage is the one behind
// that limit.
var limits = map[string]Refusal{
	"netProfit": {Reason: "There is no profit. A loss follows other rules, which are not supported.",
		Cite: "Schedule C (Form 1040) (2026), line 31", Source: "federal/pubs/f1040sc-2026.txt", Quote: "Net profit or (loss)."},
	"creditPossible": {Reason: "Your income is low enough that you might get the earned income credit. It is not supported yet, and leaving it out could cost you money.",
		Cite: "IRC 32; Rev. Proc. 2025-32, sec. 4.06", Source: "federal/pubs/rp-25-32.txt", Quote: "Completed Phaseout $51,593 $58,629 $62,974 $19,540"},
	"simpleForm": {Reason: "Your taxable income is above the limit for the simple business income deduction. Above it, wages, property and the kind of business count, which is not supported yet.",
		Cite: "IRC 199A(e)(2); Form 8995 (2026)", Source: "federal/pubs/f8995-2026-draft.txt", Quote: "is at or below $201,750 ($201,775 if married"},
	"minimumTax": {Reason: "The alternative minimum tax would be due. It is not supported.",
		Cite: "IRC 55; Schedule 2 (2026), line 2", Source: "federal/pubs/f1040s2-2026.txt", Quote: "Alternative minimum tax. Attach Form 6251"},
}

// amountRefusal gives the reason why the plan refused amounts. It reports false when the plan refused an answer, which refusals already explains.
func amountRefusal(err error, in Request) (Refusal, bool) {
	var re *kernel.RangeError
	if !errors.As(err, &re) {
		return invalid("request", err.Error()), true
	}
	if r, ok := limits[re.Input]; ok {
		r.Code, r.Question = "amount", re.Input
		return r, true
	}
	for name, field := range map[string]string{"grossReceipts": "grossReceiptsCents", "expenses": "expensesCents", "estimatedPayments": "estimatedPaymentsCents"} {
		if re.Input == name {
			return invalid(field, fmt.Sprintf("The amount must be between $0 and $%d million.", re.Max/100_000_000)), true
		}
	}
	return Refusal{}, false
}

// from names the lines that an amount is worked out from. It is for the reader; the test repeats every rule with exactly these lines.
var from = map[string][]string{
	"netProfit":          {"receiptsLine", "expensesLine"},
	"netEarnings":        {"netProfit"},
	"socialSecurityPart": {"netEarnings"},
	"medicarePart":       {"netEarnings"},
	"selfEmployment":     {"socialSecurityPart", "medicarePart"},
	"halfSelfEmployment": {"selfEmployment"},
	"adjustedIncome":     {"netProfit", "halfSelfEmployment"},
	"taxableBefore":      {"adjustedIncome", "standardAmount"},
	"businessIncome":     {"netProfit", "halfSelfEmployment"},
	"fifthOfBusiness":    {"businessIncome"},
	"fifthOfTaxable":     {"taxableBefore"},
	"smallestDeduction":  {"businessIncome"},
	"businessDeduction":  {"fifthOfBusiness", "fifthOfTaxable", "smallestDeduction"},
	"taxableAmount":      {"adjustedIncome", "standardAmount", "businessDeduction"},
	"taxLine":            {"taxableAmount"},
	"additionalMedicare": {"netEarnings"},
	"otherTaxesLine":     {"selfEmployment", "additionalMedicare"},
	"totalTax":           {"taxLine", "otherTaxesLine"},
	"overpaid":           {"paymentsLine", "totalTax"},
	"balanceDue":         {"totalTax", "paymentsLine"},
}
