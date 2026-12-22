package strongtest

import "math/big"

// A second calculation of every tax, in exact fractions, written from the text of the law and not from the code under test. It is slow and plain on
// purpose. Where it can, it takes another road than a production function would: taxes on a year to date are differences of yearly amounts, and the
// income tax is added up bracket by bracket from the rates alone, without the printed base amounts.
//
// It is a test aid by one reader of the law. It catches slips in arithmetic, limits, rounding and overflow, but a misreading of the law that is also
// in the code would pass. The outside cases and the official examples are there for that.

// Amounts and rates of the law. The table in constants.go gives the source of each.
const (
	wageBase            = 184_500_00
	additionalMedicare  = 200_000_00
	supplementalMillion = 1_000_000_00
	unemploymentBase    = 7_000_00
	seMinimum           = 400_00
	line1gJoint         = 12_900_00
	line1gOther         = 8_600_00
	surtaxLimit         = 5_000_00
	floridaExemption    = 50_000_00
	noteMaximum         = 2_450_00
	acaAmount           = 3_340_00
	acaFree             = 30
)

// yearly is the part of a payment that falls between two yearly totals, when before was paid earlier in the year.
func yearly(payment, before, from, to int64) int64 {
	clamp := func(x int64) int64 { return min(max(x, from), to) }
	return clamp(before+payment) - clamp(before)
}

const noLimit = 1 << 62

func exactSocialSecurity(wages, before int64) *big.Rat {
	return percent(yearly(wages, before, 0, wageBase), 62, 1000)
}
func exactMedicare(wages int64) *big.Rat { return percent(wages, 145, 10_000) }
func exactAdditionalMedicare(wages, before int64) *big.Rat {
	return percent(yearly(wages, before, additionalMedicare, noLimit), 9, 1000)
}
func exactSupplemental(payment, before int64) *big.Rat {
	return plus(percent(yearly(payment, before, 0, supplementalMillion), 22, 100), percent(yearly(payment, before, supplementalMillion, noLimit), 37, 100))
}

// exactFUTA is the 6% tax less the credit of 5.4% for state tax paid (26 U.S.C. 3301, 3302).
func exactFUTA(wages, before int64) *big.Rat {
	base := yearly(wages, before, 0, unemploymentBase)
	return minus(percent(base, 60, 1000), percent(base, 54, 1000))
}

func exactSelfEmployment(profit, wages int64) *big.Rat {
	net := percent(profit, 9235, 10_000)
	if net.Cmp(rat(seMinimum, 1)) < 0 {
		return new(big.Rat)
	}
	social := atLeastZero(rat(wageBase-wages, 1))
	if net.Cmp(social) < 0 {
		social = net
	}
	return plus(times(social, 124, 1000), times(net, 29, 1000))
}

func exactCorporate(income int64) *big.Rat { return atLeastZero(percent(income, 21, 100)) }

// exactIncome adds up the brackets: each rate applies to the income between its line and the next.
func exactIncome(income int64, status int) *big.Rat {
	total := new(big.Rat)
	table := incomeSchedules[status]
	for i, r := range table {
		to := int64(noLimit)
		if i+1 < len(table) {
			to = table[i+1].from
		}
		total = plus(total, percent(yearly(income, 0, r.from, to), r.rate, 100))
	}
	return total
}

// exactWithholding follows Worksheet 1A of Pub. 15-T line by line. The printed base amounts are used, because the IRS rounded some of them.
func exactWithholding(wages, periods int64, status int, step2 bool, dependents, other, deductions, extra int64) *big.Rat {
	line1e := wages*periods + other
	line1g, box := int64(line1gOther), 0
	if status == w4Joint {
		line1g = line1gJoint
	}
	if step2 {
		line1g, box = 0, 1
	}
	line1i := max(0, line1e-(deductions+line1g))
	var line2g *big.Rat
	for _, r := range withholdingTables[status][box] {
		if line1i >= r.from { // "at least the amount in column A"
			line2g = plus(rat(r.base, 1), percent(line1i-r.from, r.rate, 100))
		}
	}
	line2h := times(line2g, 1, periods)
	line3c := atLeastZero(minus(line2h, rat(dependents, periods)))
	return plus(line3c, rat(extra, 1))
}

func exactACA(employees int64) *big.Rat {
	return times(rat(max(0, employees-acaFree), 1), acaAmount, 12)
}

func exactSalesTax(price int64) *big.Rat {
	return plus(percent(price, 6, 100), percent(yearly(price, 0, 0, surtaxLimit), 1, 100))
}

func exactFloridaCorporate(income, millionths int64) *big.Rat {
	apportioned := percent(income, millionths, 1_000_000)
	return times(atLeastZero(minus(apportioned, rat(floridaExemption, 1))), 55, 1000)
}

// apportionment follows Form F-1120, Schedule III-A: each factor to six decimals, times its weight, again to six decimals, then added. The weights are
// those of s. 220.15(1), F.S.; at least one denominator must not be zero.
func apportionment(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll int64) int64 {
	sales, property, payroll := rat(50, 100), rat(25, 100), rat(25, 100)
	zero := new(big.Rat)
	switch s, p, w := salesAll == 0, propertyAll == 0, payrollAll == 0; {
	case s && p:
		sales, property, payroll = zero, zero, rat(1, 1) // (a)
	case s && w:
		sales, property, payroll = zero, rat(1, 1), zero
	case p && w:
		sales, property, payroll = rat(1, 1), zero, zero
	case s:
		sales, property, payroll = zero, rat(50, 100), rat(50, 100) // (b)
	case p:
		sales, property, payroll = rat(2, 3), zero, rat(1, 3) // (c)
	case w:
		sales, property, payroll = rat(2, 3), rat(1, 3), zero
	}
	columnE := func(florida, everywhere int64, weight *big.Rat) int64 {
		if everywhere == 0 {
			return 0
		}
		columnC := halfUp(times(rat(florida, everywhere), 1_000_000, 1))
		return halfUp(new(big.Rat).Mul(rat(columnC, 1), weight))
	}
	return columnE(salesFl, salesAll, sales) + columnE(propertyFl, propertyAll, property) + columnE(payrollFl, payrollAll, payroll)
}

func exactReemployment(wages, before, rate int64) *big.Rat {
	return percent(yearly(wages, before, 0, unemploymentBase), rate, 100_000)
}

// units counts "each $100 or fractional part thereof".
func units(amount int64) int64 {
	n := int64(0)
	if amount%100_00 > 0 {
		n = 1
	}
	return n + amount/100_00
}

func exactDeed(consideration int64, single bool) int64 {
	state, surtax := units(consideration)*60, units(consideration)*45
	if single {
		surtax = 0
	}
	return state + surtax
}

func exactNote(debt int64) int64 { return min(units(debt)*35, noteMaximum) }

func exactLodging(rent int64, place int) int64 {
	var total int64
	if place == 0 { // "except Miami Beach, Bal Harbour and Surfside"
		total += halfUp(percent(rent, 2, 100)) + halfUp(percent(rent, 1, 100))
	}
	if place != 2 { // "except Bal Harbour and Surfside"
		total += halfUp(percent(rent, 3, 100))
	}
	return total
}

func exactProperty(value int64) int64 {
	var total int64
	for _, m := range levies {
		total += halfUp(percent(value, m, 10_000_000)) // ten-thousandths of a dollar per $1,000
	}
	return total
}
