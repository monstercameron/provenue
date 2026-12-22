package strongtest

import (
	"math/big"
	"testing"
)

// Kinds of exact amounts, by the part after the whole cent. Each kind gives away another wrong way to round.
const (
	belowHalf   = 1 << iota // 0 < x < 1/2: rounding up always is wrong
	aboveHalf               // x > 1/2: cutting off is wrong
	halfEven                // exactly half a cent above an even cent: half-to-even and half-down are wrong
	halfOdd                 // exactly half a cent above an odd cent: half-down is wrong
	twiceTenths             // 0.45 <= x < 1/2: rounding to tenths of a cent first, then to cents, is wrong
	allKinds    = belowHalf | aboveHalf | halfEven | halfOdd | twiceTenths
)

func kindOf(x *big.Rat) (kind int) {
	cent := floor(x)
	part := minus(x, whole(cent))
	switch part.Cmp(rat(1, 2)) {
	case 1:
		return aboveHalf
	case 0:
		if cent%2 == 0 {
			return halfEven
		}
		return halfOdd
	}
	if part.Sign() > 0 {
		kind = belowHalf
	}
	if part.Cmp(rat(45, 100)) >= 0 {
		kind |= twiceTenths
	}
	return kind
}

// Rounding checks that every tax is rounded once, half up. For each function it first makes sure that the inputs contain all the kinds of amounts that
// tell the ways of rounding apart; a set of inputs without them would prove nothing.
func Rounding(t *testing.T, p Package) {
	sweep := func(name string, kinds int, inputs []int64, got func(x int64) int64, want func(x int64) *big.Rat) {
		t.Run(name, func(t *testing.T) {
			c := newChecker(t)
			seen := 0
			for _, x := range inputs {
				exact := want(x)
				seen |= kindOf(exact)
				c.eq(got(x), halfUp(exact), "%s of %d, exactly %s cents", name, x, exact.FloatString(6))
			}
			if seen&kinds != kinds {
				t.Errorf("the inputs do not contain every kind of fraction: have %05b, need %05b", seen, kinds)
			}
		})
	}
	first := make([]int64, 5001) // $0 to $50 by the cent
	for i := range first {
		first[i] = int64(i)
	}
	from := func(start int64) []int64 {
		out := make([]int64, 0, 2001)
		for d := int64(0); d <= 2000; d++ {
			out = append(out, start+d)
		}
		return out
	}

	sweep("SocialSecurityEmployee", allKinds, first, func(x int64) int64 { return p.SocialSecurityEmployee(x, 0) }, func(x int64) *big.Rat { return exactSocialSecurity(x, 0) })
	sweep("MedicareEmployee", allKinds, first, p.MedicareEmployee, exactMedicare)
	sweep("AdditionalMedicareWithheld", allKinds, first, func(x int64) int64 { return p.AdditionalMedicareWithheld(x, additionalMedicare) },
		func(x int64) *big.Rat { return exactAdditionalMedicare(x, additionalMedicare) })
	sweep("SupplementalWithheld at 22%", allKinds, first, func(x int64) int64 { return p.SupplementalWithheld(x, 0) }, func(x int64) *big.Rat { return exactSupplemental(x, 0) })
	sweep("SupplementalWithheld at 37%", allKinds, first, func(x int64) int64 { return p.SupplementalWithheld(x, supplementalMillion) },
		func(x int64) *big.Rat { return exactSupplemental(x, supplementalMillion) })
	sweep("FUTAEmployer", allKinds, first, func(x int64) int64 { return p.FUTAEmployer(x, 0) }, func(x int64) *big.Rat { return exactFUTA(x, 0) })
	sweep("FloridaReemployment", allKinds, first, func(x int64) int64 { return p.FloridaReemployment(x, 0, 2700) }, func(x int64) *big.Rat { return exactReemployment(x, 0, 2700) })
	sweep("CorporateIncomeTax", allKinds, first, p.CorporateIncomeTax, exactCorporate)
	sweep("FloridaSalesTax", allKinds, first, func(x int64) int64 { return p.FloridaSalesTax(x, x) }, exactSalesTax)
	sweep("FloridaSalesTax above the limit", allKinds, from(surtaxLimit), func(x int64) int64 { return p.FloridaSalesTax(x, surtaxLimit) }, exactSalesTax)
	sweep("FloridaCorporateTax", allKinds, from(floridaExemption), func(x int64) int64 { return p.FloridaCorporateTax(x, 1_000_000) },
		func(x int64) *big.Rat { return exactFloridaCorporate(x, 1_000_000) })
	// Below $20,000 of profit an exact half cent needs an odd number of $10,000: 0.9235 x 0.153 x $10,000 = $1,412.955.
	sweep("SelfEmploymentTax", allKinds, append(from(433_14), 10_000_00, 30_000_00, 50_000_00, 70_000_00, 90_000_00, 110_000_00),
		func(x int64) int64 { return p.SelfEmploymentTax(x, 0) }, func(x int64) *big.Rat { return exactSelfEmployment(x, 0) })
	// A twelfth of whole employees gives thirds of a cent only.
	sweep("ACAPaymentA", belowHalf|aboveHalf, first[:1000], p.ACAPaymentA, exactACA)
	for status, table := range incomeSchedules {
		for _, r := range table {
			kinds := allKinds
			if r.rate == 10 { // tenths of a cent only
				kinds &^= twiceTenths
			}
			if r.rate == 12 || r.rate == 22 || r.rate == 24 || r.rate == 32 { // an even rate gives a half with 25 cents: 3, 5.5, 6 or 8
				kinds &^= halfEven | halfOdd
			}
			sweep("IndividualIncomeTax", kinds, from(r.from)[:401], func(x int64) int64 { return p.IndividualIncomeTax(x, status) },
				func(x int64) *big.Rat { return exactIncome(x, status) })
		}
	}
	for _, n := range []int64{1, 12, 24, 26, 52, 260} {
		kinds := belowHalf | aboveHalf | twiceTenths
		if n == 1 {
			kinds = belowHalf | aboveHalf
		}
		sweep("FederalWithholding", kinds, from(80_000_00 / n)[:801], func(x int64) int64 { return p.FederalWithholding(x, n, w4Single, false, 0, 0, 0, 0) },
			func(x int64) *big.Rat { return exactWithholding(x, n, w4Single, false, 0, 0, 0, 0) })
	}
	// Credits of a few cents walk the result through every 26th of a cent, exact halves among them.
	sweep("FederalWithholding with credits", halfEven|halfOdd|belowHalf|aboveHalf|twiceTenths, first[:2000],
		func(x int64) int64 { return p.FederalWithholding(2_000_00, 26, w4Single, false, x, 0, 0, 0) },
		func(x int64) *big.Rat { return exactWithholding(2_000_00, 26, w4Single, false, x, 0, 0, 0) })

	// One rounding of the whole tax, not one for each part. Each line counts inputs on which the two ways differ and holds the function to the first.
	once := func(name string, inputs []int64, got func(x int64) int64, parts func(x int64) []*big.Rat) {
		t.Run("one rounding, "+name, func(t *testing.T) {
			c := newChecker(t)
			differ := 0
			for _, x := range inputs {
				total, separately := new(big.Rat), int64(0)
				for _, part := range parts(x) {
					total, separately = plus(total, part), separately+halfUp(part)
				}
				if halfUp(total) != separately {
					differ++
				}
				c.eq(got(x), halfUp(total), "%s of %d", name, x)
			}
			if differ == 0 {
				t.Error("no input tells one rounding from several")
			}
		})
	}
	once("FloridaSalesTax", first, func(x int64) int64 { return p.FloridaSalesTax(x, x) },
		func(x int64) []*big.Rat { return []*big.Rat{percent(x, 6, 100), percent(x, 1, 100)} })
	once("SupplementalWithheld", first, func(x int64) int64 { return p.SupplementalWithheld(2*x, supplementalMillion-x) },
		func(x int64) []*big.Rat { return []*big.Rat{percent(x, 22, 100), percent(x, 37, 100)} })
	once("SelfEmploymentTax", from(500_00), func(x int64) int64 { return p.SelfEmploymentTax(x, 0) }, func(x int64) []*big.Rat {
		return []*big.Rat{percent(x*9235, 124, 10_000_000), percent(x*9235, 29, 10_000_000)}
	})
	// The local taxes are the other way round: the specification asks for one rounding for each tax.
	t.Run("separate roundings", func(t *testing.T) {
		c := newChecker(t)
		lodging, property := 0, 0
		for _, x := range first {
			if halfUp(percent(x, 6, 100)) != exactLodging(x, 0) {
				lodging++
			}
			if halfUp(percent(x, 168983, 10_000_000)) != exactProperty(x) {
				property++
			}
			for place := range 3 {
				c.eq(p.MiamiDadeLodgingTaxes(x, place), exactLodging(x, place), "lodging taxes on %d, place %d", x, place)
			}
			c.eq(p.PropertyTaxUnincorporated(x*100), exactProperty(x*100), "property tax on %d", x*100)
		}
		c.ok(lodging > 0 && property > 0, "no input tells separate roundings from one")
	})
	// Apportionment rounds each quotient to millionths and then each weighted factor.
	t.Run("FloridaApportionment", func(t *testing.T) {
		c := newChecker(t)
		quotient, weighted := 0, 0
		for a := int64(0); a <= 60; a++ {
			for b := max(a, 1); b <= 60; b++ {
				exact := percent(a*1_000_000, 1, b)
				quotient |= kindOf(exact)
				weighted |= kindOf(percent(halfUp(exact), 1, 4))
				c.eq(p.FloridaApportionment(a, b, a, b, b-a, b), apportionment(a, b, a, b, b-a, b), "apportionment %d of %d", a, b)
				c.eq(p.FloridaApportionment(0, 0, a, b, b-a, b), apportionment(0, 0, a, b, b-a, b), "apportionment %d of %d, no sales", a, b)
				c.eq(p.FloridaApportionment(a, b, 0, 0, b-a, b), apportionment(a, b, 0, 0, b-a, b), "apportionment %d of %d, no property", a, b)
				c.eq(p.FloridaApportionment(a, b, a, b, 0, 0), apportionment(a, b, a, b, 0, 0), "apportionment %d of %d, no payroll", a, b)
			}
		}
		c.ok(quotient&(belowHalf|aboveHalf) == belowHalf|aboveHalf && weighted&(belowHalf|aboveHalf|halfEven|halfOdd) == belowHalf|aboveHalf|halfEven|halfOdd,
			"the fractions do not contain every kind: %05b, %05b", quotient, weighted)
	})
}
