package strongb

// All helpers here work on non-negative numbers. Amounts are exact until the single final rounding (26 CFR 301.6313-1).

// divHalfUp returns num/den rounded to the nearest integer, halves up. It needs num >= 0 and den > 0, and does not double num, so it cannot overflow.
func divHalfUp(num, den int64) int64 {
	q, r := num/den, num%den
	if r >= den-r {
		q++
	}
	return q
}

// divCeil returns num/den rounded up, for the "each $100 or fraction thereof" taxes. It needs num >= 0 and den > 0.
func divCeil(num, den int64) int64 {
	q := num / den
	if num%den != 0 {
		q++
	}
	return q
}

// underCap returns the part of amount that fits below limit when already has been used.
func underCap(amount, already, limit int64) int64 {
	return max(0, min(amount, limit-already))
}

// overThreshold returns the part of amount that lies above limit when already came before it.
func overThreshold(amount, already, limit int64) int64 {
	return max(0, min(amount, already+amount-limit))
}

// bracket is one row of a rate schedule: base cents of tax, plus percent of the excess over the floor (cents).
type bracket struct {
	floor, base, percent int64
}

// scheduleTax returns the tax on amount in hundredths of a cent, exactly. Rows are in ascending order and the first floor is 0.
// At a boundary the two neighbouring rows agree, apart from the IRS's own rounding of the printed Step 2 tables.
func scheduleTax(rows []bracket, amount int64) int64 {
	row := rows[0]
	for _, r := range rows[1:] {
		if amount < r.floor {
			break
		}
		row = r
	}
	return row.base*100 + (amount-row.floor)*row.percent
}
