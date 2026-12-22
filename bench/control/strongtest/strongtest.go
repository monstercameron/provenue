// Package strongtest holds one conventional test suite for the 18 tax functions of bench/control/SPEC.md. The packages stronga and strongb run it
// on their own functions, so both are held to the same tests.
//
// Expected values come from the archived law, from official worked examples and from two open-source calculators, never from the code under test.
// See bench/control/STRONG.md. This is a research project, not tax advice.
package strongtest

import (
	"math/big"
	"math/rand/v2"
	"testing"
)

// Package is a set of functions to test. The fields are named and typed as in bench/control/SPEC.md.
type Package struct {
	FederalWithholding         func(wages, periodsPerYear int64, status int, step2 bool, dependents, otherIncome, deductions, extra int64) int64
	SocialSecurityEmployee     func(wages, ytdWages int64) int64
	MedicareEmployee           func(wages int64) int64
	AdditionalMedicareWithheld func(wages, ytdWages int64) int64
	SupplementalWithheld       func(payment, ytdSupplemental int64) int64
	FUTAEmployer               func(wages, ytdWages int64) int64
	SelfEmploymentTax          func(netProfit, socialSecurityWages int64) int64
	CorporateIncomeTax         func(taxableIncome int64) int64
	IndividualIncomeTax        func(taxableIncome int64, status int) int64
	ACAPaymentA                func(fullTimeEmployees int64) int64
	FloridaSalesTax            func(taxable, items5000Base int64) int64
	FloridaCorporateTax        func(adjustedFederalIncome, fractionMillionths int64) int64
	FloridaApportionment       func(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll int64) int64
	FloridaReemployment        func(wages, ytdWages, ratePerHundredThousand int64) int64
	DeedTaxMiamiDade           func(consideration int64, singleFamilyOnly bool) int64
	FloridaNoteStampTax        func(debt int64) int64
	MiamiDadeLodgingTaxes      func(rent int64, place int) int64
	PropertyTaxUnincorporated  func(taxableValue int64) int64

	// NoFactors is the apportionment fraction the package documents for a business with no sales, property or payroll anywhere. The law gives no
	// answer for that case, so the suite only holds each package to its own notes.
	NoFactors int64
}

// Run runs the whole suite.
func Run(t *testing.T, p Package) {
	t.Run("LawText", LawText)
	t.Run("Constants", func(t *testing.T) { Constants(t, p) })
	t.Run("Examples", func(t *testing.T) { Examples(t, p) })
	t.Run("Outside", func(t *testing.T) { Outside(t, p) })
	t.Run("Edges", func(t *testing.T) { Edges(t, p) })
	t.Run("Rounding", func(t *testing.T) { Rounding(t, p) })
	t.Run("Properties", func(t *testing.T) { Properties(t, p) })
	t.Run("SecondCalculation", func(t *testing.T) { SecondCalculation(t, p) })
}

// Spec limits, in cents.
const (
	maxAmount = 1_000_000_000_000
	maxWages  = 100_000_000 // one paycheck, for FederalWithholding
)

// checker counts comparisons and stops printing after a few failures.
type checker struct {
	*testing.T
	done, failed int
}

func newChecker(t *testing.T) *checker {
	c := &checker{T: t}
	t.Cleanup(func() { t.Logf("%d comparisons, %d failed", c.done, c.failed) })
	return c
}

func (c *checker) fail(format string, args ...any) {
	c.Helper()
	if c.failed++; c.failed <= 5 {
		c.Errorf(format, args...)
	} else {
		c.Fail()
	}
}

// eq compares two whole numbers.
func (c *checker) eq(got, want int64, format string, args ...any) {
	c.Helper()
	if c.done++; got != want {
		c.fail(format+": got %d, want %d", append(args, got, want)...)
	}
}

// near compares within a tolerance.
func (c *checker) near(got, want, tolerance int64, format string, args ...any) {
	c.Helper()
	if c.done++; got < want-tolerance || got > want+tolerance {
		c.fail(format+": got %d, want %d within %d", append(args, got, want, tolerance)...)
	}
}

func (c *checker) ok(good bool, format string, args ...any) {
	c.Helper()
	if c.done++; !good {
		c.fail(format, args...)
	}
}

// rat is n/d; times is x*n/d.
func rat(n, d int64) *big.Rat                    { return big.NewRat(n, d) }
func times(x *big.Rat, n, d int64) *big.Rat      { return new(big.Rat).Mul(x, big.NewRat(n, d)) }
func plus(x, y *big.Rat) *big.Rat                { return new(big.Rat).Add(x, y) }
func minus(x, y *big.Rat) *big.Rat               { return new(big.Rat).Sub(x, y) }
func percent(amount, rate, scale int64) *big.Rat { return times(rat(amount, 1), rate, scale) }

// atLeastZero replaces a negative number by zero.
func atLeastZero(x *big.Rat) *big.Rat {
	if x.Sign() < 0 {
		return new(big.Rat)
	}
	return x
}

// floor returns the whole part of a number that is not negative.
func floor(x *big.Rat) int64 { return new(big.Int).Quo(x.Num(), x.Denom()).Int64() }

// halfUp rounds a number that is not negative: "a fractional part of a cent shall be disregarded unless it amounts to one-half cent or more, in which
// case it shall be increased to 1 cent" (26 U.S.C. 6313).
func halfUp(x *big.Rat) int64 { return floor(plus(x, rat(1, 2))) }

// amounts makes test amounts: small ones, round ones, amounts of every size up to top, and amounts close to the given edges.
func amounts(r *rand.Rand, top int64, edges ...int64) int64 {
	switch r.IntN(5) {
	case 0:
		return r.Int64N(min(top, 50_000) + 1)
	case 1:
		return r.Int64N(top/100_00+1) * 100_00
	case 2, 3:
		if len(edges) > 0 {
			return min(top, max(0, edges[r.IntN(len(edges))]+r.Int64N(401)-200))
		}
	}
	size := int64(10)
	for size < top && r.IntN(12) > 0 {
		size = min(top, size*10)
	}
	return r.Int64N(size + 1)
}

// random returns the generator of a test. The seeds are fixed, so a failure repeats.
func random(seed uint64) *rand.Rand { return rand.New(rand.NewPCG(20261222, seed)) }
