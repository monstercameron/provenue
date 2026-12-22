// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// Shared helpers and totals.

// halfUp computes n/d rounded to the nearest whole number, with halves rounded up.
func halfUp(n, d int64) int64 {
	return (n + d/2) / d
}

// ceilDiv computes n/d rounded up to a whole number.
func ceilDiv(n, d int64) int64 {
	return (n + (d - 1)) / d
}

// paidBefore computes the part of a year's pay paid before the given payday (counted from 0). The
// first paydays carry one cent more until the remainder is used up.
func paidBefore(annualWages, periods, payday int64) int64 {
	each := annualWages / periods
	return max(0, min(annualWages, payday*each+min(payday, annualWages-periods*each)))
}

// payOf computes the pay on the given payday (counted from 0) when a year's pay is split evenly to the
// cent.
func payOf(annualWages, periods, payday int64) int64 {
	each := annualWages / periods
	return min(annualWages, each+min(1, max(0, annualWages-periods*each-payday)))
}

// paydaysBefore computes how many of the year's paydays fall before the given quarter (0 to 4), when
// payday i (counted from 0) falls in quarter floor(4 i / periods).
func paydaysBefore(periods, quarter int64) int64 {
	return ceilDiv(periods*quarter, 4)
}
