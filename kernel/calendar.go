package kernel

// DueDate is one day on which a return or a payment is due. The dates in calendar_gen.go are worked out and proved in Lean
// (proofs/TaxKernel/Business/Calendar.lean). Nothing here moves a date.
type DueDate struct {
	Form, What string
	// Government is federal, florida or miami-dade.
	Government string
	// LawDay is the day the law names. Due is the same day, or the one it moves to because of a weekend or holiday. All days are written 2026-04-15.
	LawDay, Due string
	// PayBy is the last day to start an electronic payment. It is Due, unless the government needs the payment earlier.
	PayBy string
	// Rules, Input and Values say to which business the date applies: one whose answer has a line for one of the Rules, or one for which the named input of
	// BusinessYearPlan has one of the Values (any but zero if there are none). A date without Rules and Input applies to every business.
	Rules  []string
	Input  string
	Values []int64
	// Law and MovedBy cite the passages for the day and for its move. Note says what is uncertain.
	Law, MovedBy, Note string
}
