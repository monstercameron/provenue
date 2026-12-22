// Package stronga computes a selection of 2026 United States, Florida and
// Miami-Dade County business taxes in conventional Go. It is a control
// implementation for an experiment, not tax advice.
//
// All money is int64 cents. Each tax is computed exactly and rounded once, half
// up, to the cent unless a function says otherwise. NOTES.md lists the sources
// and the choices made where the law is unclear.
package stronga

import "math/bits"

// mulDivHalfUp returns a*b/d rounded half up. The product is held in 128 bits,
// so only the result has to fit in an int64. a and b must not be negative and d
// must be positive.
func mulDivHalfUp(a, b, d int64) int64 {
	hi, lo := bits.Mul64(uint64(a), uint64(b))
	q, r := bits.Div64(hi, lo, uint64(d)) // panics if the quotient overflows
	if r >= uint64(d)-r {
		q++
	}
	return int64(q)
}

// hundreds returns the number of $100 units in amount, counting a part of a unit
// as a whole one.
func hundreds(amount int64) int64 {
	const unit = 100_00
	n := amount / unit
	if amount%unit > 0 {
		n++
	}
	return n
}

// roomUnder returns the part of amount that still fits under limit when used has
// already been counted against it.
func roomUnder(limit, used, amount int64) int64 {
	return max(0, min(amount, limit-used))
}

// bracket is one row of a graduated rate table: tax = base + percent% of the
// amount above from.
type bracket struct {
	from    int64 // cents
	base    int64 // cents
	percent int64
}

// rowFor returns the last row that starts at or below amount. Rows are in
// ascending order and the first starts at zero.
func rowFor(table []bracket, amount int64) bracket {
	row := table[0]
	for _, b := range table[1:] {
		if amount < b.from {
			break
		}
		row = b
	}
	return row
}
