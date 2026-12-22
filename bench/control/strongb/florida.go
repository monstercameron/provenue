package strongb

import "math/big"

const (
	surtaxItemLimit        = 5_000_00  // s. 212.054(2)(b)1., F.S.
	floridaCorpExemption   = 50_000_00 // s. 220.14(1), F.S.
	reemploymentWageBase   = 7_000_00  // Form RT-89
	noteStampMaximum       = 2_450_00  // s. 201.08(1)(a), F.S.
	stampUnit              = 100_00    // stamp taxes are per $100 or part of it
	million                = 1_000_000
	placeElsewhere         = 0
	placeMiamiBeach        = 1
	deedCentsPerUnit       = 60 // Rule 12B-4.012(1)(b), F.A.C.: Miami-Dade only
	deedSurtaxCentsPerUnit = 45 // Rule 12B-4.012(3), F.A.C.
	noteCentsPerUnit       = 35
)

// FloridaSalesTax is the 6% state tax on the whole price plus the 1% Miami-Dade surtax on the first $5,000 of one item. The two
// are added and rounded once, as GT-300015 does. Cutting at the third decimal and rounding up above 4 (s. 212.12(10)) is the
// same as rounding the exact amount half up. The second argument is not needed for a single item and is ignored.
func FloridaSalesTax(taxable, _ int64) int64 {
	return divHalfUp(taxable*6+min(taxable, surtaxItemLimit), 100)
}

// FloridaCorporateTax is 5.5% of apportioned income above the $50,000 exemption. The fraction is in millionths. The product can
// pass 64 bits, so it is computed with big integers; it is rounded once, at the end.
func FloridaCorporateTax(adjustedFederalIncome, fractionMillionths int64) int64 {
	net := new(big.Int).Mul(big.NewInt(adjustedFederalIncome), big.NewInt(fractionMillionths)) // millionths of a cent
	net.Sub(net, big.NewInt(floridaCorpExemption*million))
	if net.Sign() <= 0 {
		return 0
	}
	const den = 1000 * million
	net.Mul(net, big.NewInt(55))
	net.Add(net, big.NewInt(den/2))
	return net.Quo(net, big.NewInt(den)).Int64()
}

// FloridaApportionment follows Form F-1120, Schedule III-A: each factor is rounded to six decimals, multiplied by its weight,
// rounded again, and the results are added. A factor whose denominator is zero drops out and the weights change as
// s. 220.15(1)(a) to (c), F.S. says. With no usable factor at all the law gives no fraction, and the result is 0.
func FloridaApportionment(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll int64) int64 {
	hasSales, hasProperty, hasPayroll := salesAll != 0, propertyAll != 0, payrollAll != 0
	// Weights in twelfths: 50% = 6, 25% = 3, 33 1/3% = 4, 66 2/3% = 8.
	var sales, property, payroll int64
	switch {
	case hasSales && hasProperty && hasPayroll:
		sales, property, payroll = 6, 3, 3
	case hasProperty && hasPayroll:
		property, payroll = 6, 6
	case hasSales && hasProperty:
		sales, property = 8, 4
	case hasSales && hasPayroll:
		sales, payroll = 8, 4
	case hasSales:
		sales = 12
	case hasProperty:
		property = 12
	case hasPayroll:
		payroll = 12
	}
	return weightedFactor(salesFl, salesAll, sales) + weightedFactor(propertyFl, propertyAll, property) + weightedFactor(payrollFl, payrollAll, payroll)
}

// weightedFactor returns Schedule III-A column (e) in millionths, for a weight in twelfths.
func weightedFactor(florida, everywhere, twelfths int64) int64 {
	if everywhere == 0 {
		return 0
	}
	return divHalfUp(divHalfUp(florida*million, everywhere)*twelfths, 12)
}

// FloridaReemployment is the employer's assigned rate times the first $7,000 paid to the employee in the year.
func FloridaReemployment(wages, ytdWages, ratePerHundredThousand int64) int64 {
	return divHalfUp(underCap(wages, ytdWages, reemploymentWageBase)*ratePerHundredThousand, 100_000)
}

// DeedTaxMiamiDade is 60 cents of state tax per $100 or part, plus a 45-cent county surtax unless the deed conveys only one
// single-family residence.
func DeedTaxMiamiDade(consideration int64, singleFamilyOnly bool) int64 {
	perUnit := int64(deedCentsPerUnit + deedSurtaxCentsPerUnit)
	if singleFamilyOnly {
		perUnit = deedCentsPerUnit
	}
	return divCeil(consideration, stampUnit) * perUnit
}

// FloridaNoteStampTax is 35 cents per $100 or part on an unsecured note, at most $2,450.
func FloridaNoteStampTax(debt int64) int64 {
	return min(divCeil(debt, stampUnit)*noteCentsPerUnit, noteStampMaximum)
}
