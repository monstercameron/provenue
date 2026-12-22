// Package freelancer is one versioned question to the proved kernel: the 2026 federal return of a US freelancer with one business, line by line in
// whole dollars, or a refusal that says why the case is not supported.
//
// The package decides nothing about taxes. The questions, the order of the lines, the limits at which it refuses and every amount come from the
// plan FreelancerReturn, written and proved in Lean (proofs/TaxKernel/Business). It turns names into the numbers that the plan expects and formats
// the answer. It reads no clock, no file and no network, so the same request always gives the same answer.
package freelancer

import (
	"slices"

	"github.com/monstercameron/provenue/kernel"
)

// Version names the meaning of requests and answers. It changes when a question is added or an amount can come out differently.
const Version = "us-freelancer-2026.v4"

// TaxYear is the only year supported.
const TaxYear = 2026

// Request is one return. Amounts are in cents.
type Request struct {
	// Version may be empty. If given, it must be the Version of this package.
	Version string `json:"version,omitempty"`
	TaxYear int    `json:"taxYear"`
	// GrossReceipts is Schedule C, line 1. Expenses is the sum of lines 28 and 30 and cost of goods as they stand on the form: the cents inside one line are
	// added first, then each line is rounded to whole dollars, then the lines are added. EstimatedPayments is what was paid for 2026 on Form 1040-ES and what was left with
	// the IRS from 2025.
	GrossReceipts     int64 `json:"grossReceiptsCents"`
	Expenses          int64 `json:"expensesCents"`
	EstimatedPayments int64 `json:"estimatedPaymentsCents"`
	// HealthPremiums is what the owner really paid for their own medical, dental and vision insurance. SepContribution is the money that the business pays into
	// the owner's own SEP IRA for 2026 under a written SEP agreement: no growth, no transfers, no personal IRA deposits. Neither belongs in Expenses.
	HealthPremiums  int64 `json:"healthPremiumsCents"`
	SepContribution int64 `json:"sepContributionCents"`
	// Answers holds yes or no for every question of Questions, by its ID. A question without an answer is a reason to refuse, never a guess. The questions of the
	// groups "Your health insurance" and "Your SEP" are about the amount in HealthPremiums and SepContribution. If that amount is zero, the true answer to them
	// is no, and it must be given like any other.
	Answers map[string]bool `json:"answers"`

	// problems is what was wrong with the JSON. MarshalJSON fails when there is any. A request built in Go has none, so there an amount that was not set is zero.
	problems []Refusal
}

// Status says whether there is a result.
type Status string

// The two outcomes. A refused case has reasons and no amounts.
const (
	Calculated Status = "calculated"
	Refused    Status = "refused"
)

// Response is the answer to a Request.
type Response struct {
	Version string `json:"version"`
	TaxYear int    `json:"taxYear"`
	Status  Status `json:"status"`
	// Lines are the lines of the return in the order in which they are worked out. Every amount is a whole-dollar amount in cents.
	Lines []Line `json:"lines,omitempty"`
	// Result is nil in a refusal, so that nobody can read a refusal as a tax of zero.
	Result *Result `json:"result,omitempty"`
	// Refusals are all reasons found in the answers. The limits on the amounts are looked at once every answer is no.
	Refusals []Refusal `json:"refusals,omitempty"`
	// Assumptions are sentences that must be true for the amounts to be right and that nobody asked about.
	Assumptions []string `json:"assumptions,omitempty"`
}

// Result holds the three amounts most callers want. They are also among the Lines.
type Result struct {
	// TotalTax is Form 1040, line 24a. One of BalanceDue (line 37) and Overpaid (line 34) is zero.
	TotalTax   int64 `json:"totalTaxCents"`
	BalanceDue int64 `json:"balanceDueCents"`
	Overpaid   int64 `json:"overpaidCents"`
}

// Line is one line of the return.
type Line struct {
	// ID is stable within a Version.
	ID string `json:"id"`
	// Form is the place on the 2026 forms, for example "Schedule SE, line 10".
	Form   string `json:"form"`
	Label  string `json:"label"`
	Amount int64  `json:"amountCents"`
	// How says in a few words how the amount follows from the lines in From.
	How  string   `json:"how"`
	From []string `json:"from,omitempty"`
	// Rule is the proved rule behind the line and Law its citation. Both are empty when lines are only added, subtracted or compared.
	Rule string `json:"rule,omitempty"`
	Law  string `json:"law,omitempty"`
}

// Refusal is one reason why there is no result.
type Refusal struct {
	// Code is out_of_scope (an answer was yes), not_answered, amount (the amounts themselves lead out of scope), invalid, or internal (the parts of the program
	// disagree, which is a fault to report).
	Code string `json:"code"`
	// Question is the ID of the question, or the ID of the line or input that led to the refusal.
	Question string `json:"question"`
	Reason   string `json:"reason"`
	// Cite, Source and Quote name the passage: the citation, the file in law/ and its words.
	Cite   string `json:"cite,omitempty"`
	Source string `json:"source,omitempty"`
	Quote  string `json:"quote,omitempty"`
}

// Question is one yes-or-no question. Yes means that the case is not supported.
type Question = kernel.ScopeQuestion

// Questions returns the questions in the order in which they should be asked. The caller may change the list; it is a copy.
func Questions() []Question { return slices.Clone(kernel.FreelancerReturnScope) }
