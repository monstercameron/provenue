package strongtest

import (
	"math/rand/v2"
	"testing"
)

const rounds = 20_000 // random inputs for each property

// Properties checks laws that hold for every input: relations between results, not amounts. They need no second calculation.
func Properties(t *testing.T, p Package) {
	seed := uint64(0)
	run := func(name string, times int, body func(c *checker, r *rand.Rand)) {
		seed++
		r := random(seed)
		t.Run(name, func(t *testing.T) {
			c := newChecker(t)
			for range times {
				body(c, r)
			}
		})
	}
	payrollEdges := []int64{wageBase, additionalMedicare, supplementalMillion, unemploymentBase}
	pay := func(r *rand.Rand) int64 { return amounts(r, maxAmount, payrollEdges...) }

	// Every tax as a function of one amount, with the other inputs drawn at random. slope is the most one more dollar can add, in ten-thousandths.
	type curve struct {
		name  string
		slope int64
		draw  func(r *rand.Rand) func(x int64) int64
		edges []int64
	}
	var incomeLines, withholdingLines []int64
	for _, table := range incomeSchedules {
		for _, r := range table {
			incomeLines = append(incomeLines, r.from)
		}
	}
	for _, tables := range withholdingTables {
		for _, r := range append(append([]row{}, tables[0]...), tables[1]...) {
			withholdingLines = append(withholdingLines, r.from, r.from+line1gJoint, r.from+line1gOther)
		}
	}
	withYear := func(f func(x, before int64) int64) func(r *rand.Rand) func(x int64) int64 {
		return func(r *rand.Rand) func(x int64) int64 {
			before := pay(r)
			return func(x int64) int64 { return f(x, before) }
		}
	}
	plain := func(f func(x int64) int64) func(r *rand.Rand) func(x int64) int64 {
		return func(*rand.Rand) func(x int64) int64 { return f }
	}
	curves := []curve{
		{"SocialSecurityEmployee", 620, withYear(p.SocialSecurityEmployee), payrollEdges},
		{"MedicareEmployee", 145, plain(p.MedicareEmployee), payrollEdges},
		{"AdditionalMedicareWithheld", 90, withYear(p.AdditionalMedicareWithheld), payrollEdges},
		{"SupplementalWithheld", 3700, withYear(p.SupplementalWithheld), payrollEdges},
		{"FUTAEmployer", 60, withYear(p.FUTAEmployer), payrollEdges},
		{"FloridaReemployment", 540, func(r *rand.Rand) func(x int64) int64 {
			before, rate := pay(r), 100+r.Int64N(5301)
			return func(x int64) int64 { return p.FloridaReemployment(x, before, rate) }
		}, payrollEdges},
		{"CorporateIncomeTax", 2100, plain(p.CorporateIncomeTax), nil},
		{"IndividualIncomeTax", 3700, func(r *rand.Rand) func(x int64) int64 {
			status := r.IntN(4)
			return func(x int64) int64 { return p.IndividualIncomeTax(x, status) }
		}, incomeLines},
		{"FloridaSalesTax", 700, plain(func(x int64) int64 { return p.FloridaSalesTax(x, min(x, surtaxLimit)) }), []int64{surtaxLimit}},
		{"FloridaCorporateTax", 550, func(r *rand.Rand) func(x int64) int64 {
			fraction := r.Int64N(1_000_001)
			return func(x int64) int64 { return p.FloridaCorporateTax(x, fraction) }
		}, []int64{floridaExemption, 2 * floridaExemption}},
		{"MiamiDadeLodgingTaxes", 600, func(r *rand.Rand) func(x int64) int64 {
			place := r.IntN(3)
			return func(x int64) int64 { return p.MiamiDadeLodgingTaxes(x, place) }
		}, nil},
		{"PropertyTaxUnincorporated", 169, plain(p.PropertyTaxUnincorporated), nil},
	}
	for _, k := range curves {
		roundings := int64(1)
		switch k.name {
		case "MiamiDadeLodgingTaxes":
			roundings = 3
		case "PropertyTaxUnincorporated":
			roundings = 13
		}
		run(k.name+" is zero at zero, never falls, has no jump and stays below the base", rounds, func(c *checker, r *rand.Rand) {
			f := k.draw(r)
			x := amounts(r, maxAmount-1000, k.edges...)
			y := x + r.Int64N(1000)
			a, b := f(x), f(y)
			c.eq(f(0), 0, "tax on nothing")
			c.ok(a >= 0 && a <= b, "f(%d) = %d, f(%d) = %d: more income, less tax", x, a, y, b)
			// The tax on a slice is at most the top rate times the slice, and rounding moves each end by half a cent for each tax.
			c.ok((b-a-roundings)*10_000 <= (y-x)*k.slope, "f(%d) = %d, f(%d) = %d: a jump", x, a, y, b)
			c.ok(2*a <= 2*x+roundings && (2*a-roundings)*10_000 <= 2*x*k.slope, "f(%d) = %d: above the top rate", x, a)
		})
	}
	run("SelfEmploymentTax never falls, and jumps only at the $400 minimum", rounds, func(c *checker, r *rand.Rand) {
		x, w := amounts(r, maxAmount-1000, 433_14, wageBase, wageBase*10_000/9235), pay(r)
		y := x + r.Int64N(1000)
		a, b := p.SelfEmploymentTax(x, w), p.SelfEmploymentTax(y, w)
		c.eq(p.SelfEmploymentTax(0, w), 0, "no profit")
		c.ok(a >= 0 && a <= b, "profit %d and %d, wages %d: %d, %d", x, y, w, a, b)
		if x >= 433_14 || y < 433_14 {
			c.ok((b-a-1)*10_000 <= (y-x)*1413, "profit %d and %d, wages %d: a jump from %d to %d", x, y, w, a, b)
		}
		c.ok(a*10_000 <= x*1413+5_000, "profit %d: tax %d above 14.13%%", x, a)
		more := p.SelfEmploymentTax(x, w+r.Int64N(100_000_00))
		c.ok(more <= a, "profit %d: more wages use up more of the wage base", x)
	})

	// The year to date: how a sum is split into payments does not matter, except for one rounding for each payment.
	split := func(name string, f func(x, before int64) int64) {
		run(name+" adds up over the year", rounds, func(c *checker, r *rand.Rand) {
			start, n := amounts(r, maxAmount/4, payrollEdges...), 2+r.Int64N(5)
			var total, sum, exact, exactSum int64
			for range n {
				x := amounts(r, maxAmount/16, payrollEdges...)
				sum += f(x, start+total)
				total += x
			}
			c.near(sum, f(total, start), (n+1)/2+1, "%d in %d payments after %d", total, n, start)
			// With amounts in whole $1,000 no payment is rounded, and the sum is exact.
			start = start / 1000_00 * 1000_00
			for range n {
				x := r.Int64N(300) * 1000_00
				exactSum += f(x, start+exact)
				exact += x
			}
			c.eq(exactSum, f(exact, start), "%d in %d round payments after %d", exact, n, start)
		})
	}
	split("SocialSecurityEmployee", p.SocialSecurityEmployee)
	split("AdditionalMedicareWithheld", p.AdditionalMedicareWithheld)
	split("SupplementalWithheld", p.SupplementalWithheld)
	split("FUTAEmployer", p.FUTAEmployer)
	split("FloridaReemployment", func(x, before int64) int64 { return p.FloridaReemployment(x, before, 2700) })
	split("MedicareEmployee", func(x, _ int64) int64 { return p.MedicareEmployee(x) })

	run("IndividualIncomeTax is the sum of its brackets", rounds, func(c *checker, r *rand.Rand) {
		status := r.IntN(4)
		x := amounts(r, maxAmount/100, incomeLines...) * 100 // whole dollars, so that no slice is rounded
		var sum int64
		table := incomeSchedules[status]
		for i, line := range table {
			to := int64(noLimit)
			if i+1 < len(table) {
				to = table[i+1].from
			}
			sum += yearly(x, 0, line.from, to) / 100 * line.rate
		}
		c.eq(p.IndividualIncomeTax(x, status), sum, "income tax on %d, status %d", x, status)
	})
	run("joint filers never pay more than single ones, nor heads of household", rounds, func(c *checker, r *rand.Rand) {
		x := amounts(r, maxAmount, incomeLines...)
		single, joint := p.IndividualIncomeTax(x, taxSingle), p.IndividualIncomeTax(x, taxJoint)
		head, separate := p.IndividualIncomeTax(x, taxHead), p.IndividualIncomeTax(x, taxSeparately)
		c.ok(joint <= head && head <= single && single <= separate, "income %d: joint %d, head %d, single %d, separate %d", x, joint, head, single, separate)
		// Schedule Y-1 is Schedule Y-2 doubled in every number.
		c.near(p.IndividualIncomeTax(2*(x/2), taxJoint), 2*p.IndividualIncomeTax(x/2, taxSeparately), 1, "joint income %d against two separate halves", x)
	})

	// Withholding.
	type w4 struct {
		status                                    int
		box                                       bool
		periods, dependents, other, deduct, extra int64
	}
	form := func(r *rand.Rand) w4 {
		few := func(top int64) int64 {
			if r.IntN(2) == 0 {
				return 0
			}
			return r.Int64N(top)
		}
		return w4{r.IntN(3), r.IntN(2) == 0, []int64{1, 2, 4, 12, 24, 26, 52, 260}[r.IntN(8)], few(20_000_00), few(100_000_00), few(100_000_00), few(500_00)}
	}
	withhold := func(wages int64, f w4) int64 {
		return p.FederalWithholding(wages, f.periods, f.status, f.box, f.dependents, f.other, f.deduct, f.extra)
	}
	// The IRS rounded two lines of the single Step 2 table up to a whole dollar but kept the exact base amounts. The printed tax therefore falls by 12
	// cents a year at $108,938 (20,512.00 is less than 8,983 + 24% x 48,038) and rises by 18 cents at $328,350 (96,489.63 is more than 29,224 + 35% x
	// 192,187). No other line of the six tables has a gap (test below).
	const printedGap = 18
	t.Run("withholding has no jump at a bracket line, but for the two the IRS printed", func(t *testing.T) {
		c := newChecker(t)
		for status, tables := range withholdingTables {
			for box, table := range tables {
				line1g := [2][3]int64{{w4Single: line1gOther, w4Joint: line1gJoint, w4Head: line1gOther}}[box][status]
				for i, r := range table[1:] {
					at := func(x int64) int64 { return p.FederalWithholding(line1g+x, 1, status, box == 1, 0, 0, 0, 0) }
					// $100 below the line at the lower rate should lead to the printed base amount.
					jump := at(r.from) - (at(r.from-100_00) + table[i].rate*100)
					want := int64(0)
					if status == w4Single && box == 1 {
						want = map[int64]int64{108_938_00: -12, 328_350_00: 18}[r.from]
					}
					c.eq(jump, want, "jump at %d, status %d, box %d", r.from, status, box)
				}
			}
		}
	})
	run("FederalWithholding moves the right way with each input", 2*rounds, func(c *checker, r *rand.Rand) {
		f := form(r)
		x := amounts(r, maxWages-1000, withholdingLines...)
		if r.IntN(2) == 0 {
			x /= f.periods
		}
		base := withhold(x, f)
		gap := printedGap/f.periods + 1
		c.ok(base >= f.extra, "%d, %+v: %d is less than the extra amount", x, f, base)
		more := x + r.Int64N(1000)
		c.ok(withhold(more, f) >= base-gap, "%+v: less tax on %d than on %d", f, more, x)
		c.ok((withhold(more, f)-base-1-gap)*100 <= (more-x)*37, "%+v: a jump from %d to %d", f, x, more)
		g := f
		g.other += r.Int64N(1000_00)
		c.ok(withhold(x, g) >= base-gap, "%d, %+v: other income lowers the tax", x, f)
		g = f
		g.deduct += r.Int64N(1000_00)
		c.ok(withhold(x, g) <= base+gap, "%d, %+v: deductions raise the tax", x, f)
		g = f
		g.dependents += r.Int64N(1000_00)
		c.ok(withhold(x, g) <= base, "%d, %+v: credits raise the tax", x, f)
		g = f
		g.extra += 1_23
		c.eq(withhold(x, g), base+1_23, "%d, %+v: the extra amount is added as it is", x, f)
		// Wages of a year, other income and deductions meet in one line of the worksheet.
		g = f
		g.other += 7_00 * f.periods
		c.eq(withhold(x, g), withhold(x+7_00, f), "%d, %+v: $7 more in every paycheck is $7 x n of other income", x, f)
		g = f
		g.other, g.deduct = g.other+55_00, g.deduct+55_00
		c.eq(withhold(x, g), base, "%d, %+v: income and deductions cancel", x, f)
	})
	// Standard deductions of 2026 (Rev. Proc. 2025-32, section 4.14). Line 1g and the untaxed first line of each table add up to them.
	deduction := [3]int64{w4Single: 16_100_00, w4Joint: 32_200_00, w4Head: 24_150_00}
	run("a year of withholding is the income tax on the wages less the standard deduction", 2*rounds, func(c *checker, r *rand.Rand) {
		status := r.IntN(3)
		edges := make([]int64, 0, 8)
		for _, line := range incomeSchedules[status] {
			edges = append(edges, line.from+deduction[status])
		}
		x := amounts(r, maxWages, edges...)
		tax := p.IndividualIncomeTax(max(0, x-deduction[status]), status) // statuses 0 to 2 mean the same in both functions
		c.eq(p.FederalWithholding(x, 1, status, false, 0, 0, 0, 0), tax, "wages %d, status %d", x, status)
		// The same year in n equal paychecks: n roundings of half a cent.
		n := []int64{2, 4, 12, 24, 26, 52, 260}[r.IntN(7)]
		check := x / n
		year := p.IndividualIncomeTax(max(0, check*n-deduction[status]), status)
		c.near(n*p.FederalWithholding(check, n, status, false, 0, 0, 0, 0), year, n/2+1, "%d paychecks of %d, status %d", n, check, status)
		// With the Step 2 box each of two equal jobs withholds half of the tax on both.
		if 2*x <= maxAmount {
			both := p.IndividualIncomeTax(max(0, 2*x-deduction[status]), status)
			c.near(2*p.FederalWithholding(x, 1, status, true, 0, 0, 0, 0), both, 2*printedGap+2, "two jobs with %d each, status %d", x, status)
		}
	})

	// Functions that must agree with each other.
	run("Florida reemployment tax at 0.6% is the FUTA tax", rounds, func(c *checker, r *rand.Rand) {
		x, before := pay(r), pay(r)
		c.eq(p.FloridaReemployment(x, before, 600), p.FUTAEmployer(x, before), "wages %d after %d", x, before)
	})
	run("Florida reemployment tax grows with the rate", rounds, func(c *checker, r *rand.Rand) {
		x, before, rate := pay(r), pay(r), r.Int64N(6400)
		c.ok(p.FloridaReemployment(x, before, rate) <= p.FloridaReemployment(x, before, rate+1+r.Int64N(100)), "wages %d after %d, rate %d", x, before, rate)
		c.eq(p.FloridaReemployment(x, before, 0), 0, "rate zero")
	})
	run("self-employment tax is both halves of FICA on the net earnings", rounds, func(c *checker, r *rand.Rand) {
		k := 1 + r.Int64N(50_000) // $20 of profit is $18.47 of net earnings
		profit, net := k*20_00, k*18_47
		if net < seMinimum {
			c.eq(p.SelfEmploymentTax(profit, 0), 0, "profit %d", profit)
			return
		}
		wages := pay(r)
		c.near(p.SelfEmploymentTax(profit, wages), 2*(p.SocialSecurityEmployee(net, wages)+p.MedicareEmployee(net)), 2, "profit %d after wages of %d", profit, wages)
	})
	run("Additional Medicare tax starts where 6.2% has long stopped", rounds, func(c *checker, r *rand.Rand) {
		x, before := pay(r), pay(r)
		if p.AdditionalMedicareWithheld(x, before) > 0 {
			c.ok(before+x > additionalMedicare, "wages %d after %d", x, before)
			c.eq(p.SocialSecurityEmployee(x, before+x), 0, "next paycheck")
		}
	})
	run("supplemental withholding lies between 22% and 37%", rounds, func(c *checker, r *rand.Rand) {
		x, before := pay(r), pay(r)
		tax := p.SupplementalWithheld(x, before)
		c.ok(2*100*tax+100 >= 2*22*x && 2*100*tax-100 <= 2*37*x, "payment %d after %d: %d", x, before, tax)
		c.ok(tax <= p.SupplementalWithheld(x, before+1+r.Int64N(100_000_00)), "payment %d: more paid before lowers the tax", x)
	})
	run("4980H(a) payments grow by $278.33 for each employee after 30", rounds, func(c *checker, r *rand.Rand) {
		n, m := r.Int64N(1_000_000), r.Int64N(1000)
		c.eq(p.ACAPaymentA(r.Int64N(31)), 0, "up to 30 employees")
		c.eq(p.ACAPaymentA(30+12*n), n*3_340_00, "twelve times %d employees after 30", n)
		c.near(p.ACAPaymentA(30+n+m), p.ACAPaymentA(30+n)+p.ACAPaymentA(30+m), 1, "%d and %d employees", n, m)
	})
	run("Florida sales tax is 7% up to $5,000 and $50 plus 6% above", rounds, func(c *checker, r *rand.Rand) {
		x := amounts(r, maxAmount/100, surtaxLimit) * 100
		c.eq(p.FloridaSalesTax(x, min(x, surtaxLimit)), min(x/100*7, 50_00+x/100*6), "price %d", x)
		c.eq(p.FloridaSalesTax(x, 0), p.FloridaSalesTax(x, x), "the second argument is ignored, price %d", x)
	})
	run("Florida corporate tax depends on the apportioned income only", rounds, func(c *checker, r *rand.Rand) {
		x, fraction := amounts(r, maxAmount/1_000_000)*1_000_000, r.Int64N(1_000_001)
		apportioned := x / 1_000_000 * fraction
		c.eq(p.FloridaCorporateTax(x, fraction), p.FloridaCorporateTax(apportioned, 1_000_000), "income %d, fraction %d", x, fraction)
		c.eq(p.FloridaCorporateTax(-x, fraction), 0, "loss %d", x)
		c.ok(p.FloridaCorporateTax(x, fraction) <= p.FloridaCorporateTax(x, min(1_000_000, fraction+r.Int64N(1000))), "income %d: more of it in Florida, less tax", x)
	})
	part := func(r *rand.Rand) (florida, everywhere int64) {
		if r.IntN(6) == 0 {
			return 0, 0
		}
		everywhere = 1 + amounts(r, maxAmount-1)
		return r.Int64N(everywhere + 1), everywhere
	}
	run("the apportionment fraction is a weighted average", 2*rounds, func(c *checker, r *rand.Rand) {
		a := p.FloridaApportionment
		s, sAll := part(r)
		q, qAll := part(r)
		w, wAll := part(r)
		if sAll+qAll+wAll == 0 {
			return
		}
		x := a(s, sAll, q, qAll, w, wAll)
		c.ok(x >= 0 && x <= 1_000_001, "%d outside 0 to 1", x)
		c.eq(x, a(s, sAll, w, wAll, q, qAll), "property and payroll have the same weight")
		// What is in Florida and what is not add up to the whole, within the six roundings of each.
		c.near(x+a(sAll-s, sAll, qAll-q, qAll, wAll-w, wAll), 1_000_000, 6, "Florida and elsewhere: %d/%d %d/%d %d/%d", s, sAll, q, qAll, w, wAll)
		// The same share in every factor is the share of the business, whichever factors exist.
		k := func(all int64) (int64, int64) {
			if all == 0 {
				return 0, 0
			}
			return 1 + s%7, 7
		}
		s1, s2 := k(sAll)
		q1, q2 := k(qAll)
		w1, w2 := k(wAll)
		c.near(a(s1, s2, q1, q2, w1, w2), (1+s%7)*1_000_000/7, 3, "%d/7 in every factor", 1+s%7)
		if s < sAll {
			c.ok(a(s+1+r.Int64N(sAll-s), sAll, q, qAll, w, wAll) >= x, "more sales in Florida, smaller fraction")
		}
		if q < qAll {
			c.ok(a(s, sAll, q+1+r.Int64N(qAll-q), qAll, w, wAll) >= x, "more property in Florida, smaller fraction")
		}
	})
	run("stamp taxes count units of $100", rounds, func(c *checker, r *rand.Rand) {
		x := amounts(r, maxAmount-100_00, 100_00, 700_000_00)
		home, other := p.DeedTaxMiamiDade(x, true), p.DeedTaxMiamiDade(x, false)
		c.eq(other*60, home*105, "deed for %d: the surtax is 45 for each 60 cents", x)
		c.ok(home*100_00 >= x*60 && (x == 0 || home*100_00 < (x+100_00)*60), "deed for %d: %d", x, home)
		c.eq(p.DeedTaxMiamiDade(x+100_00, true), home+60, "one more unit after %d", x)
		// A note counts the same units at 35 cents until the maximum.
		c.eq(p.FloridaNoteStampTax(x)*60, min(home*35, noteMaximum*60), "note of %d", x)
	})
	run("lodging taxes are 6%, 3% or nothing", rounds, func(c *checker, r *rand.Rand) {
		x := amounts(r, maxAmount/100) * 100
		c.eq(p.MiamiDadeLodgingTaxes(x, 0), x/100*6, "rent %d", x)
		c.eq(p.MiamiDadeLodgingTaxes(x, 1), x/100*3, "rent %d, Miami Beach", x)
		c.eq(p.MiamiDadeLodgingTaxes(x+r.Int64N(100), 2), 0, "rent %d, Bal Harbour or Surfside", x)
	})
	run("the property tax is 16.8983 mills", rounds, func(c *checker, r *rand.Rand) {
		x := amounts(r, maxAmount)
		c.near(p.PropertyTaxUnincorporated(x), halfUp(percent(x, 168983, 10_000_000)), 7, "value %d", x) // 13 roundings of half a cent
		k := r.Int64N(100_001)
		c.eq(p.PropertyTaxUnincorporated(k*100_000_00), k*1_689_83, "%d times $100,000", k)
	})
}

// SecondCalculation compares every function with the exact calculation in exact.go on random inputs.
func SecondCalculation(t *testing.T, p Package) {
	seed := uint64(1000)
	run := func(name string, times int, body func(c *checker, r *rand.Rand)) {
		seed++
		r := random(seed)
		t.Run(name, func(t *testing.T) {
			c := newChecker(t)
			for range times {
				body(c, r)
			}
		})
	}
	edges := []int64{wageBase, additionalMedicare, supplementalMillion, unemploymentBase}
	run("payroll", rounds, func(c *checker, r *rand.Rand) {
		x, before, rate := amounts(r, maxAmount, edges...), amounts(r, maxAmount, edges...), r.Int64N(10_000)
		c.eq(p.SocialSecurityEmployee(x, before), halfUp(exactSocialSecurity(x, before)), "Social Security on %d after %d", x, before)
		c.eq(p.MedicareEmployee(x), halfUp(exactMedicare(x)), "Medicare on %d", x)
		c.eq(p.AdditionalMedicareWithheld(x, before), halfUp(exactAdditionalMedicare(x, before)), "Additional Medicare on %d after %d", x, before)
		c.eq(p.SupplementalWithheld(x, before), halfUp(exactSupplemental(x, before)), "supplemental %d after %d", x, before)
		c.eq(p.FUTAEmployer(x, before), halfUp(exactFUTA(x, before)), "FUTA on %d after %d", x, before)
		c.eq(p.FloridaReemployment(x, before, rate), halfUp(exactReemployment(x, before, rate)), "reemployment tax on %d after %d at %d", x, before, rate)
	})
	run("income", rounds, func(c *checker, r *rand.Rand) {
		x, before, status := amounts(r, maxAmount, edges...), amounts(r, maxAmount, edges...), r.IntN(4)
		c.eq(p.SelfEmploymentTax(x, before), halfUp(exactSelfEmployment(x, before)), "self-employment tax on %d after wages of %d", x, before)
		c.eq(p.CorporateIncomeTax(x), halfUp(exactCorporate(x)), "corporate tax on %d", x)
		c.eq(p.IndividualIncomeTax(x, status), halfUp(exactIncome(x, status)), "income tax on %d, status %d", x, status)
		c.eq(p.ACAPaymentA(before/1000_00), halfUp(exactACA(before/1000_00)), "4980H(a) with %d employees", before/1000_00)
	})
	run("withholding", 2*rounds, func(c *checker, r *rand.Rand) {
		n := []int64{1, 2, 4, 12, 24, 26, 52, 260}[r.IntN(8)]
		x := amounts(r, maxWages)
		if r.IntN(2) == 0 {
			x /= n
		}
		status, box := r.IntN(3), r.IntN(2) == 0
		dependents, other, deductions, extra := amounts(r, 20_000_00), amounts(r, 1_000_000_00), amounts(r, 1_000_000_00), amounts(r, 1_000_00)
		c.eq(p.FederalWithholding(x, n, status, box, dependents, other, deductions, extra),
			halfUp(exactWithholding(x, n, status, box, dependents, other, deductions, extra)),
			"withholding(%d, %d, %d, %t, %d, %d, %d, %d)", x, n, status, box, dependents, other, deductions, extra)
	})
	run("Florida and Miami-Dade", rounds, func(c *checker, r *rand.Rand) {
		x, fraction := amounts(r, maxAmount, surtaxLimit, floridaExemption, 700_000_00), r.Int64N(1_000_001)
		c.eq(p.FloridaSalesTax(x, min(x, surtaxLimit)), halfUp(exactSalesTax(x)), "sales tax on %d", x)
		c.eq(p.FloridaCorporateTax(x, fraction), halfUp(exactFloridaCorporate(x, fraction)), "corporate tax on %d x %d", x, fraction)
		c.eq(p.DeedTaxMiamiDade(x, fraction%2 == 0), exactDeed(x, fraction%2 == 0), "deed for %d", x)
		c.eq(p.FloridaNoteStampTax(x), exactNote(x), "note of %d", x)
		c.eq(p.MiamiDadeLodgingTaxes(x, int(fraction%3)), exactLodging(x, int(fraction%3)), "lodging taxes on %d, place %d", x, fraction%3)
		c.eq(p.PropertyTaxUnincorporated(x), exactProperty(x), "property tax on %d", x)
	})
	run("apportionment", rounds, func(c *checker, r *rand.Rand) {
		var x [6]int64
		for i := 0; i < 6; i += 2 {
			if r.IntN(5) > 0 {
				x[i+1] = 1 + amounts(r, maxAmount-1)
				x[i] = r.Int64N(x[i+1] + 1)
			}
		}
		if x[1]+x[3]+x[5] > 0 {
			c.eq(p.FloridaApportionment(x[0], x[1], x[2], x[3], x[4], x[5]), apportionment(x[0], x[1], x[2], x[3], x[4], x[5]), "apportionment of %v", x)
		}
	})
}
