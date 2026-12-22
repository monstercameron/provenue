package stronga

const million = 1_000_000

// FloridaSalesTax returns the 6% state tax plus the 1% Miami-Dade surtax on one
// item of tangible personal property. The surtax applies to the first $5,000 of
// the item only. The two taxes are added, carried to the third decimal place of
// a dollar and rounded once (s. 212.12(10)(a), F.S.). items5000Base is not
// needed for a single item and is ignored.
func FloridaSalesTax(taxable, items5000Base int64) int64 {
	surtaxBase := min(taxable, 5_000_00)
	mills := (taxable*6 + surtaxBase*1) / 10
	return (mills + 5) / 10
}

// FloridaCorporateTax returns 5.5% of apportioned income above the $50,000
// exemption, for a full tax year. The apportioned income is not rounded.
func FloridaCorporateTax(adjustedFederalIncome, fractionMillionths int64) int64 {
	if adjustedFederalIncome <= 0 {
		return 0
	}
	net := adjustedFederalIncome*fractionMillionths - 50_000_00*million // millionths of a cent
	return mulDivHalfUp(max(0, net), 55, 1000*million)
}

// FloridaApportionment returns the apportionment fraction of s. 220.15, F.S., in
// millionths. Sales weigh 50%, property and payroll 25% each. A factor whose
// everywhere amount is zero drops out and the others are reweighted. As on Form
// F-1120 Schedule III-A, each factor and then each weighted factor is rounded to
// six decimals. With no everywhere amounts at all the result is 1: such a
// taxpayer is not doing business outside Florida.
func FloridaApportionment(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll int64) int64 {
	factors := [3]struct{ florida, everywhere, weight int64 }{
		{salesFl, salesAll, 2},
		{propertyFl, propertyAll, 1},
		{payrollFl, payrollAll, 1},
	}
	// Dividing each 2:1:1 weight by the sum of those that remain gives every case
	// in the statute: 50/25/25, 66 2/3 with 33 1/3, 50/50 and 100.
	var totalWeight int64
	for _, f := range factors {
		if f.everywhere > 0 {
			totalWeight += f.weight
		}
	}
	if totalWeight == 0 {
		return million
	}
	var fraction int64
	for _, f := range factors {
		if f.everywhere > 0 {
			ratio := mulDivHalfUp(f.florida, million, f.everywhere)
			fraction += mulDivHalfUp(ratio, f.weight, totalWeight)
		}
	}
	return fraction
}

// FloridaReemployment returns the state reemployment tax on one payment to one
// employee. The rate is the employer's assigned rate; 2.7% is 2700.
func FloridaReemployment(wages, ytdWages, ratePerHundredThousand int64) int64 {
	return mulDivHalfUp(roomUnder(unemploymentWageBase, ytdWages, wages), ratePerHundredThousand, 100_000)
}

// DeedTaxMiamiDade returns the documentary stamp tax on a Miami-Dade deed: 60
// cents for each $100 or part of it, plus the 45-cent county surtax unless the
// deed conveys only a single-family residence.
func DeedTaxMiamiDade(consideration int64, singleFamilyOnly bool) int64 {
	rate := int64(60 + 45)
	if singleFamilyOnly {
		rate = 60
	}
	return hundreds(consideration) * rate
}

// FloridaNoteStampTax returns the documentary stamp tax on an unsecured note: 35
// cents for each $100 or part of it, at most $2,450.
func FloridaNoteStampTax(debt int64) int64 {
	return min(hundreds(debt)*35, 2_450_00)
}
