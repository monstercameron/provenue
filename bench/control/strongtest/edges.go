package strongtest

import (
	"math/big"
	"testing"
)

// steps are the distances at which every threshold is tested: at it, just below and just above, and a little further.
var steps = []int64{-100_00, -100, -51, -50, -10, -3, -2, -1, 0, 1, 2, 3, 10, 50, 51, 100, 100_00}

// around returns the thresholds with all their neighbours, zero, one cent and the largest amount.
func around(top int64, thresholds ...int64) []int64 {
	out := []int64{0, 1, top - 1, top}
	for _, x := range thresholds {
		for _, d := range steps {
			if x+d >= 0 && x+d <= top {
				out = append(out, x+d)
			}
		}
	}
	return out
}

// Edges tests every threshold at, just below and just above, and every pair of edge values for functions with two amounts. The largest amounts of the
// specification are among them, where a product could overflow 64 bits.
func Edges(t *testing.T, p Package) {
	pairs := func(name string, as, bs []int64, got func(a, b int64) int64, want func(a, b int64) *big.Rat) {
		t.Run(name, func(t *testing.T) {
			c := newChecker(t)
			for _, a := range as {
				for _, b := range bs {
					c.eq(got(a, b), halfUp(want(a, b)), "%s(%d, %d)", name, a, b)
				}
			}
		})
	}
	single := func(name string, as []int64, got func(a int64) int64, want func(a int64) *big.Rat) {
		pairs(name, as, []int64{0}, func(a, _ int64) int64 { return got(a) }, func(a, _ int64) *big.Rat { return want(a) })
	}
	payroll := around(maxAmount, wageBase, additionalMedicare, supplementalMillion, unemploymentBase)
	pairs("SocialSecurityEmployee", payroll, payroll, p.SocialSecurityEmployee, exactSocialSecurity)
	pairs("AdditionalMedicareWithheld", payroll, payroll, p.AdditionalMedicareWithheld, exactAdditionalMedicare)
	pairs("SupplementalWithheld", payroll, payroll, p.SupplementalWithheld, exactSupplemental)
	pairs("FUTAEmployer", payroll, payroll, p.FUTAEmployer, exactFUTA)
	single("MedicareEmployee", payroll, p.MedicareEmployee, exactMedicare)
	for _, rate := range []int64{0, 1, 100, 2700, 5400, 6400, 100_000} {
		pairs("FloridaReemployment", payroll, payroll, func(a, b int64) int64 { return p.FloridaReemployment(a, b, rate) },
			func(a, b int64) *big.Rat { return exactReemployment(a, b, rate) })
	}
	// $433.14 is the first taxed profit; $199,783.44 is the first with net earnings above the wage base.
	pairs("SelfEmploymentTax", around(maxAmount, 433_14, wageBase*10_000/9235, additionalMedicare), around(maxAmount, wageBase, wageBase-400_00, 100_000_00),
		p.SelfEmploymentTax, exactSelfEmployment)
	single("CorporateIncomeTax", append(around(maxAmount, 1_000_00), -1, -2, -3, -100, -maxAmount), p.CorporateIncomeTax, exactCorporate)
	single("ACAPaymentA", []int64{0, 1, 29, 30, 31, 32, 33, 49, 50, 51, 99, 1_000, 100_000, 30_000_000}, p.ACAPaymentA, exactACA)
	single("FloridaSalesTax", around(maxAmount, surtaxLimit), func(a int64) int64 { return p.FloridaSalesTax(a, min(a, surtaxLimit)) }, exactSalesTax)
	pairs("FloridaCorporateTax", append(around(maxAmount, floridaExemption, 2*floridaExemption, 20*floridaExemption), -1, -maxAmount),
		[]int64{0, 1, 49_999, 50_000, 50_001, 333_333, 499_999, 500_000, 500_001, 999_999, 1_000_000}, p.FloridaCorporateTax, exactFloridaCorporate)

	t.Run("IndividualIncomeTax", func(t *testing.T) {
		c := newChecker(t)
		for status, table := range incomeSchedules {
			var lines []int64
			for _, r := range table {
				lines = append(lines, r.from)
			}
			for _, x := range around(maxAmount, lines...) {
				c.eq(p.IndividualIncomeTax(x, status), halfUp(exactIncome(x, status)), "income tax on %d, status %d", x, status)
			}
			for _, x := range lines { // every cent near a line: a line that is off by one cent moves some of these results
				for d := max(-120, -x); d <= 120; d++ {
					c.eq(p.IndividualIncomeTax(x+d, status), halfUp(exactIncome(x+d, status)), "income tax on %d, status %d", x+d, status)
				}
			}
		}
	})
	t.Run("FederalWithholding", func(t *testing.T) {
		c := newChecker(t)
		check := func(wages, n int64, status int, box bool, dependents, other, deductions, extra int64) {
			t.Helper()
			c.eq(p.FederalWithholding(wages, n, status, box, dependents, other, deductions, extra),
				halfUp(exactWithholding(wages, n, status, box, dependents, other, deductions, extra)),
				"withholding(%d, %d, %d, %t, %d, %d, %d, %d)", wages, n, status, box, dependents, other, deductions, extra)
		}
		for status, tables := range withholdingTables {
			for box, table := range tables {
				line1g := int64(line1gOther)
				if status == w4Joint {
					line1g = line1gJoint
				}
				if box == 1 {
					line1g = 0
				}
				for _, r := range table {
					for d := int64(-120); d <= 120; d++ { // by the cent, with one pay period
						if x := line1g + r.from + d; x >= 0 {
							check(x, 1, status, box == 1, 0, 0, 0, 0)
						}
					}
					for _, n := range []int64{1, 2, 4, 12, 24, 26, 52, 260} { // every pay period of Worksheet 1A, Table 3
						for d := int64(-3); d <= 3; d++ {
							if x := (line1g+r.from)/n + d; x >= 0 {
								check(x, n, status, box == 1, 0, 0, 0, 0)
								check(x, n, status, box == 1, 2_000_00, 1_234_56, 1_234_56, 7_00)
							}
						}
					}
				}
				for _, big := range []int64{0, 1, maxAmount} {
					check(maxWages, 260, status, box == 1, big, 0, 0, 0)
					check(maxWages, 260, status, box == 1, 0, big, 0, 0)
					check(maxWages, 260, status, box == 1, 0, 0, big, 0)
					check(maxWages, 260, status, box == 1, 0, 0, 0, big)
					check(0, 52, status, box == 1, big, big, 0, big)
					check(0, 52, status, box == 1, 0, big, big, 0)
				}
			}
		}
		// Credits at, just below and just above the tax: $43,400 of adjusted wages gives $4,060 (Examples).
		for d := int64(-30); d <= 30; d++ {
			check(52_000_00, 1, w4Single, false, 4_060_00+d, 0, 0, 0)
			check(2_000_00, 26, w4Single, false, 4_060_00+d, 0, 0, 0)
			check(2_000_00, 26, w4Single, false, 4_060_00+d, 0, 0, 5_00)
		}
	})
	t.Run("stamp-taxes", func(t *testing.T) {
		c := newChecker(t)
		for _, x := range around(maxAmount, 0, 100_00, 200_00, 700_000_00, 699_900_00, 123_456_00, 999_999_900_00) {
			c.eq(p.DeedTaxMiamiDade(x, true), exactDeed(x, true), "deed of a home for %d", x)
			c.eq(p.DeedTaxMiamiDade(x, false), exactDeed(x, false), "deed for %d", x)
			c.eq(p.FloridaNoteStampTax(x), exactNote(x), "note of %d", x)
		}
	})
	t.Run("local-taxes", func(t *testing.T) {
		c := newChecker(t)
		for _, x := range around(maxAmount, 50, 100_00, 5_000_00, 100_000_00, 1_000_000_00) {
			for place := range 3 {
				c.eq(p.MiamiDadeLodgingTaxes(x, place), exactLodging(x, place), "lodging taxes on %d, place %d", x, place)
			}
			c.eq(p.PropertyTaxUnincorporated(x), exactProperty(x), "property tax on %d", x)
		}
	})
	t.Run("FloridaApportionment", func(t *testing.T) {
		c := newChecker(t)
		// Every combination of a missing, empty, small, rounded and full factor, up to the largest amounts.
		factors := [][2]int64{{0, 0}, {0, 1}, {1, 1}, {0, maxAmount}, {1, maxAmount}, {maxAmount, maxAmount}, {maxAmount - 1, maxAmount},
			{1, 3}, {2, 3}, {1, 2_000_000}, {1, 2_000_001}, {3, 2_000_000}, {1, 400_000}, {1, 7}, {500_000, 999_999}}
		for _, s := range factors {
			for _, r := range factors {
				for _, w := range factors {
					if s[1]+r[1]+w[1] == 0 {
						c.eq(p.FloridaApportionment(0, 0, 0, 0, 0, 0), p.NoFactors, "no factor at all")
						continue
					}
					c.eq(p.FloridaApportionment(s[0], s[1], r[0], r[1], w[0], w[1]), apportionment(s[0], s[1], r[0], r[1], w[0], w[1]),
						"apportionment, sales %v, property %v, payroll %v", s, r, w)
				}
			}
		}
	})
}
