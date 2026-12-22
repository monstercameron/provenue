package engine

import (
	"fmt"
	"math"

	"github.com/monstercameron/provenue/tax"
)

// Account is a place where the ledger keeps money, debts, income or costs.
type Account string

// The accounts. Money put aside for taxes has an account of its own, apart from the money the company is free to spend.
const (
	Bank        Account = "Free cash"
	Reserve     Account = "Put aside for taxes"
	Receivables Account = "Customers owe us"
	Van         Account = "Delivery van"

	PayrollTaxOwed  Account = "Payroll tax owed"
	JoblessTaxOwed  Account = "Unemployment taxes owed"
	SalesTaxOwed    Account = "Sales tax owed"
	PropertyTaxOwed Account = "Property tax owed"
	IncomeTaxOwed   Account = "Income taxes owed"

	Opening Account = "Owners' money at the start"

	Sales           Account = "Sales"
	Materials       Account = "Materials"
	Overheads       Account = "Rent, power and insurance"
	Wages           Account = "Wages"
	EmployerTaxes   Account = "Employer's payroll taxes"
	PropertyTaxCost Account = "Property tax"
	IncomeTaxCost   Account = "Income taxes"
)

// owed lists the accounts that hold debts to governments.
var owed = []Account{PayrollTaxOwed, JoblessTaxOwed, SalesTaxOwed, PropertyTaxOwed, IncomeTaxOwed}

// Posting is one line of an entry. A positive amount is a debit, a negative one a credit.
type Posting struct {
	Account Account
	Amount  Money
}

// Entry is one event in the ledger. Its postings add up to zero.
type Entry struct {
	Month    int
	Text     string
	Postings []Posting
}

// Ledger is the list of everything that happened.
type Ledger struct {
	Entries []Entry
	balance map[Account]Money
}

// Balance is the sum of all postings to an account.
func (l *Ledger) Balance(a Account) Money { return l.balance[a] }

// post adds an entry and refuses one that does not balance. Postings of zero are left out, and so is an entry without any others.
func (l *Ledger) post(month int, text string, ps ...Posting) error {
	var kept []Posting
	amounts := make([]Money, 0, len(ps))
	for _, p := range ps {
		amounts = append(amounts, p.Amount)
		if p.Amount != 0 {
			kept = append(kept, p)
		}
	}
	sum, err := add(amounts...)
	if err != nil {
		return err
	}
	if sum != 0 {
		return fmt.Errorf("engine: the entry %q is out of balance by %s", text, sum)
	}
	if len(kept) == 0 {
		return nil
	}
	for _, p := range kept {
		l.balance[p.Account] += p.Amount
	}
	l.Entries = append(l.Entries, Entry{Month: month, Text: text, Postings: kept})
	return nil
}

// add adds amounts of the company's books and reports overflow instead of wrapping around. It must not be used to make the tax of a period out of
// the estimates of its parts; tax.AddPeriods refuses that.
func add(ms ...Money) (Money, error) {
	var t Money
	for _, m := range ms {
		if (m > 0 && t > math.MaxInt64-m) || (m < 0 && t < math.MinInt64-m) {
			return 0, tax.ErrOverflow
		}
		t += m
	}
	return t, nil
}
