// Package engine runs a small invented company for the last three months of 2026. It decides, recommends, warns and blocks, and it books every step in a
// ledger.
//
// The package holds no tax formula and no number from the law. Whenever the law matters it asks a proved rule: through package tax, or through package
// kernel by the name of the rule. A cliff in the law is found by asking the same rule about the neighbouring case, never by a limit written down here.
//
// The rules are proved. This package is not: it is ordinary Go with tests.
package engine

import (
	"fmt"
	"slices"

	"github.com/monstercameron/provenue/kernel"
	"github.com/monstercameron/provenue/tax"
)

// Money is an amount in cents.
type Money = tax.Money

// Rules lists every kernel rule the engine may use, so that the pages can carry the law and the theorems for each of them. Asking any other rule is an
// error.
var Rules = []string{
	"AcaIsLargeEmployer", "AcaPaymentNoCoverage",
	"FederalIncomeTaxWithheld", "SocialSecurityEmployee", "MedicareEmployee", "AdditionalMedicareWithheld", "SocialSecurityEmployer", "MedicareEmployer",
	"FutaTax", "FloridaReemploymentTax",
	"IsSemiweeklyDepositor", "IsNextDayDepositDue", "LateDepositPenalty", "TrustFundRecoveryPenalty",
	"MiamiDadeSalesTax",
	"FloridaCorporateIncomeTax", "FederalCorporateTaxAfterFlorida", "CorporateIncomeTaxesCombined", "FederalInstallmentFromLastYear",
	"FloridaInstallmentFromLastYear", "FloridaCorporateLatePenalty",
	"PropertyTaxBill2025", "PropertyTaxBill2026", "FloridaPropertyTaxPayment", "FloridaPropertyInstallment", "FloridaPropertyDelinquencyInterest",
}

// Ask is one question to a proved rule and its answer.
type Ask struct {
	// About says in plain words which case was asked.
	About string
	Rule  string
	Args  []int64
	Value int64
	// Theorem is the proved statement the engine relies on here; it may be empty.
	Theorem string
}

// Money is the answer as an amount.
func (a Ask) Money() Money { return Money(a.Value) }

// Yes is the answer as a yes or no.
func (a Ask) Yes() bool { return a.Value == 1 }

// desk puts questions to the kernel and stops at the first error.
type desk struct{ err error }

func (d *desk) ask(about, theorem, rule string, args ...int64) Ask {
	a := Ask{About: about, Rule: rule, Args: args, Theorem: theorem}
	if d.err != nil {
		return a
	}
	r, ok := kernel.Lookup(rule)
	if !ok || !slices.Contains(Rules, rule) {
		d.err = fmt.Errorf("engine: %s is not a rule this engine may use", rule)
		return a
	}
	a.Value, d.err = r.Eval(args...)
	return a
}

// money asks a question of which only the amount matters.
func (d *desk) money(rule string, args ...int64) Money { return d.ask("", "", rule, args...).Money() }

// Finding is something the engine noticed, with the questions that show it.
type Finding struct {
	Text string
	Asks []Ask
}

// Verdict is the engine's position on a decision.
type Verdict int

// The verdicts, from harmless to refused.
const (
	Fine Verdict = iota
	Warn
	Block
)

// Advice is what every decision has in common.
type Advice struct {
	Verdict Verdict
	// Headline is the recommendation in one sentence.
	Headline string
	Findings []Finding
}

func (a *Advice) find(text string, asks ...Ask) { a.Findings = append(a.Findings, Finding{text, asks}) }
