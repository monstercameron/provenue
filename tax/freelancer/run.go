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
		HealthPremiums:    in.HealthPremiums,
		SepContribution:   in.SepContribution,
		OtherPeriod:       a("otherPeriod"),
		NotUsResident:     a("notUsResident"),
		Married:           a("married"),
		OtherStatus:       a("otherStatus"),
		Dependent:         a("dependent"),
		OwnDependents:     a("ownDependents"),
		Relative:          a("relative"),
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
		Refunds:           a("refunds"),
		ExpensesWrong:     a("expensesWrong"),
		OwnCosts:          a("ownCosts"),
		PaymentsWrong:     a("paymentsWrong"),
		ExtensionPayment:  a("extensionPayment"),
		Wages:             a("wages"),
		Investments:       a("investments"),
		OtherIncome:       a("otherIncome"),
		ScheduleK1:        a("scheduleK1"),
		HealthEmployer:    a("healthEmployer"),
		HealthPolicy:      a("healthPolicy"),
		HealthOthers:      a("healthOthers"),
		HealthKind:        a("healthKind"),
		LongTermCare:      a("longTermCare"),
		HealthYear:        a("healthYear"),
		HealthRefund:      a("healthRefund"),
		SepStaff:          a("sepStaff"),
		SepRoth:           a("sepRoth"),
		SepRateBelow:      a("sepRateBelow"),
		SepSpecial:        a("sepSpecial"),
		SepLate:           a("sepLate"),
		SepOtherYear:      a("sepOtherYear"),
		OwnWork:           a("ownWork"),
		Itemizes:          a("itemizes"),
		Charity:           a("charity"),
		Marketplace:       a("marketplace"),
		Retirement:        a("retirement"),
		OtherAdjustments:  a("otherAdjustments"),
		Tips:              a("tips"),
		Overtime:          a("overtime"),
		CarLoan:           a("carLoan"),
		Credits:           a("credits"),
		OtherTaxes:        a("otherTaxes"),
		LatePenalty:       a("latePenalty"),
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
	"earnedIncome": {Reason: "Half of your self-employment tax is more than your profit. This case is not supported.",
		Cite: "Schedule 1 (Form 1040) (2026), line 15", Source: "federal/pubs/f1040s1-2026.txt", Quote: "Deductible part of self-employment tax"},
	"sepAboveLimit": {Reason: "The SEP contribution is above the most you can deduct for 2026: 20% of your net profit less half of your self-employment tax, which is the same as 25% of what is left after the contribution, and never more than $72,000. The part above the limit is not deductible this year and can bear a tax of 10%. Enter an amount within the limit.",
		Cite: "IRC 404(h)(1)(C), 4972(a); Pub. 560 (2026), ch. 5", Source: "federal/usc/sections/s404.txt", Quote: "shall not exceed 25 percent of the compensation"},
	"adjustedIncome": {Reason: "The deductions are more than your income. This case is not supported.",
		Cite: "Form 1040 (2026), line 11a", Source: "federal/pubs/f1040-2026.txt", Quote: "This is your adjusted gross income"},
	"creditPossible": {Reason: "Your income is low enough that you might get the earned income credit. It is not supported yet, and leaving it out could cost you money.",
		Cite: "IRC 32(a)(2)(B); Rev. Proc. 2025-32, sec. 4.06", Source: "federal/pubs/rp-25-32.txt", Quote: "Completed Phaseout $51,593 $58,629 $62,974 $19,540"},
	"simpleForm": {Reason: "Your taxable income is above the limit for the simple business income deduction. Above it, wages, property and the kind of business count, which is not supported yet.",
		Cite: "IRC 199A(e)(2); Rev. Proc. 2025-32, sec. 4.26; Form 8995 (2026)", Source: "federal/pubs/rp-25-32.txt", Quote: "All Other Returns $201,750 $276,750"},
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
	for name, field := range map[string]string{"grossReceipts": "grossReceiptsCents", "expenses": "expensesCents", "estimatedPayments": "estimatedPaymentsCents",
		"healthPremiums": "healthPremiumsCents", "sepContribution": "sepContributionCents"} {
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
	"earnedIncome":       {"netProfit", "halfSelfEmployment"},
	"sepLimit":           {"earnedIncome"},
	"healthLine":         {"premiumsLine", "earnedIncome", "sepLine"},
	"adjustments":        {"halfSelfEmployment", "sepLine", "healthLine"},
	"adjustedIncome":     {"netProfit", "adjustments"},
	"taxableBefore":      {"adjustedIncome", "standardAmount"},
	"businessIncome":     {"netProfit", "halfSelfEmployment", "sepLine", "healthLine"},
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
