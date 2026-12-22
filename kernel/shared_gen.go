// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// Shared helpers and totals.

// halfUp computes n/d rounded to the nearest whole number, with halves rounded up. d must be even.
func halfUp(n, d int64) int64 {
	return (n + d/2) / d
}

// ceilDiv computes n/d rounded up to a whole number.
func ceilDiv(n, d int64) int64 {
	return (n + (d - 1)) / d
}
