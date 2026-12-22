// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// State of Florida taxes.

// FloridaSalesTax computes sales tax to collect on one sale: 6% state tax on the whole price plus the
// county surtax, which on a single item of tangible property applies only to the first $5,000. Rounded
// once by the statutory algorithm.
//
// Law: ss. 212.05(1)(a), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)
func FloridaSalesTax(price, surtaxRate, singleItem int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSalesTax", "price", price, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaSalesTax", "surtaxRate", surtaxRate, 0, 2_500}
	}
	if singleItem < 0 || singleItem > 1 {
		return 0, &RangeError{"FloridaSalesTax", "singleItem", singleItem, 0, 1}
	}
	return floridaSalesTax(price, surtaxRate, singleItem), nil
}

func floridaSalesTax(price, surtaxRate, singleItem int64) int64 {
	var surtaxed int64
	if singleItem == 1 {
		surtaxed = min(price, flSurtaxItemLimit)
	} else {
		surtaxed = price
	}
	return halfUp(price*flSalesTaxRate+surtaxed*surtaxRate, rateScale)
}

// FloridaSalesTaxStatePart computes the state's 6% part of the tax on one sale, rounded by the
// statutory algorithm.
//
// Law: ss. 212.05(1)(a), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)
func FloridaSalesTaxStatePart(price int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSalesTaxStatePart", "price", price, 0, 1_000_000_000_000}
	}
	return floridaSalesTaxStatePart(price), nil
}

func floridaSalesTaxStatePart(price int64) int64 {
	return halfUp(price*flSalesTaxRate, rateScale)
}

// FloridaSalesTaxCountyPart computes the county surtax part of the tax on one sale: tax collected less
// the state's part.
//
// Law: ss. 212.05(1)(a), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)
func FloridaSalesTaxCountyPart(price, surtaxRate, singleItem int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSalesTaxCountyPart", "price", price, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaSalesTaxCountyPart", "surtaxRate", surtaxRate, 0, 2_500}
	}
	if singleItem < 0 || singleItem > 1 {
		return 0, &RangeError{"FloridaSalesTaxCountyPart", "singleItem", singleItem, 0, 1}
	}
	return floridaSalesTaxCountyPart(price, surtaxRate, singleItem), nil
}

func floridaSalesTaxCountyPart(price, surtaxRate, singleItem int64) int64 {
	return floridaSalesTax(price, surtaxRate, singleItem) - floridaSalesTaxStatePart(price)
}

// FloridaCollectionAllowance computes the discount a dealer keeps for filing and paying electronically
// and on time: 2.5% of the first $1,200 of tax due in the period.
//
// Law: s. 212.12(1)(a), Fla. Stat. (2026)
func FloridaCollectionAllowance(taxDue int64) (int64, error) {
	if taxDue < 0 || taxDue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCollectionAllowance", "taxDue", taxDue, 0, 1_000_000_000_000}
	}
	return floridaCollectionAllowance(taxDue), nil
}

func floridaCollectionAllowance(taxDue int64) int64 {
	return halfUp(min(taxDue, flCollectionAllowanceLimit)*flCollectionAllowanceRate, rateScale)
}

// apportionmentFactor computes inside/everywhere to six decimal places (1,000,000 is 100%); zero when
// everywhere is zero. An inside amount above everywhere counts as 100%.
func apportionmentFactor(inside, everywhere int64) int64 {
	if everywhere == 0 {
		return 0
	}
	return min(fractionOne, halfUp(min(inside, everywhere)*fractionOne, max(1, everywhere)))
}

// FloridaApportionmentFraction computes the share of a multistate corporation's income taxed by
// Florida, to six decimals (1,000,000 is 100%): sales factor 50%, property 25%, payroll 25%,
// reweighted when a factor does not exist. 100% when there are no sales, property or payroll anywhere.
//
// Law: s. 220.15(1), Fla. Stat. (2026); Form F-1120 instructions, Schedule III-A
func FloridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll int64) (int64, error) {
	if salesFl < 0 || salesFl > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaApportionmentFraction", "salesFl", salesFl, 0, 1_000_000_000_000}
	}
	if salesAll < 0 || salesAll > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaApportionmentFraction", "salesAll", salesAll, 0, 1_000_000_000_000}
	}
	if propertyFl < 0 || propertyFl > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaApportionmentFraction", "propertyFl", propertyFl, 0, 1_000_000_000_000}
	}
	if propertyAll < 0 || propertyAll > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaApportionmentFraction", "propertyAll", propertyAll, 0, 1_000_000_000_000}
	}
	if payrollFl < 0 || payrollFl > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaApportionmentFraction", "payrollFl", payrollFl, 0, 1_000_000_000_000}
	}
	if payrollAll < 0 || payrollAll > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaApportionmentFraction", "payrollAll", payrollAll, 0, 1_000_000_000_000}
	}
	return floridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll), nil
}

func floridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll int64) int64 {
	sales := apportionmentFactor(salesFl, salesAll)
	property := apportionmentFactor(propertyFl, propertyAll)
	payroll := apportionmentFactor(payrollFl, payrollAll)
	if salesAll == 0 {
		if propertyAll == 0 {
			if payrollAll == 0 {
				return fractionOne
			}
			return payroll
		}
		if payrollAll == 0 {
			return property
		}
		return halfUp(property, 2) + halfUp(payroll, 2)
	}
	if propertyAll == 0 {
		if payrollAll == 0 {
			return sales
		}
		return halfUp(sales*2, 3) + halfUp(payroll, 3)
	}
	if payrollAll == 0 {
		return halfUp(sales*2, 3) + halfUp(property, 3)
	}
	return halfUp(sales*flSalesWeight, 100) + halfUp(property*flPropertyWeight, 100) + halfUp(payroll*flPayrollWeight, 100)
}

// FloridaCorporateIncomeTax computes the 5.5% Florida corporate income tax on adjusted federal income
// apportioned to Florida, after the $50,000 exemption. Computed exactly and rounded once. Zero for a
// loss.
//
// Law: ss. 220.11(2), 220.1105(5), 220.12, 220.14, Fla. Stat. (2026)
func FloridaCorporateIncomeTax(income, fraction int64) (int64, error) {
	if income < -1_000_000_000_000 || income > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateIncomeTax", "income", income, -1_000_000_000_000, 1_000_000_000_000}
	}
	if fraction < 0 || fraction > 1_000_000 {
		return 0, &RangeError{"FloridaCorporateIncomeTax", "fraction", fraction, 0, 1_000_000}
	}
	return floridaCorporateIncomeTax(income, fraction), nil
}

func floridaCorporateIncomeTax(income, fraction int64) int64 {
	scaled := max(0, max(0, income)*fraction-flCorporateExemption*fractionOne)
	whole := scaled / fractionOne
	part := min(fractionOne, max(0, scaled-whole*fractionOne))
	return (whole*flCorporateRate + (part*flCorporateRate+rateScale*fractionOne/2)/fractionOne) / rateScale
}

// FloridaReemploymentTax computes the employer's Florida reemployment (unemployment) tax on one
// paycheck: the employer's assigned rate on the first $7,000 paid to each employee in the year.
//
// Law: ss. 443.1217(2), 443.131(1)-(3), Fla. Stat. (2026)
func FloridaReemploymentTax(wages, ytdWages, rate int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"FloridaReemploymentTax", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaReemploymentTax", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	if rate < 100 || rate > 6_400 {
		return 0, &RangeError{"FloridaReemploymentTax", "rate", rate, 100, 6_400}
	}
	return floridaReemploymentTax(wages, ytdWages, rate), nil
}

func floridaReemploymentTax(wages, ytdWages, rate int64) int64 {
	covered := min(wages, max(0, flReemploymentWageBase-ytdWages))
	return halfUp(covered*rate, rateScale)
}

// FloridaReemploymentTaxNewEmployer computes Florida reemployment tax on one paycheck at the 2.7%
// initial rate that applies until an employer has enough history for an experience rate.
//
// Law: ss. 443.1217(2), 443.131(1)-(3), Fla. Stat. (2026)
func FloridaReemploymentTaxNewEmployer(wages, ytdWages int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"FloridaReemploymentTaxNewEmployer", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaReemploymentTaxNewEmployer", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	return floridaReemploymentTaxNewEmployer(wages, ytdWages), nil
}

func floridaReemploymentTaxNewEmployer(wages, ytdWages int64) int64 {
	return floridaReemploymentTax(wages, ytdWages, flReemploymentInitialRate)
}

// FloridaDeedTax computes documentary stamp tax on a deed in any county except Miami-Dade: 70 cents
// for each $100 of consideration or fraction of it.
//
// Law: s. 201.02(1)(a), Fla. Stat. (2026)
func FloridaDeedTax(consideration int64) (int64, error) {
	if consideration < 0 || consideration > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaDeedTax", "consideration", consideration, 0, 1_000_000_000_000}
	}
	return floridaDeedTax(consideration), nil
}

func floridaDeedTax(consideration int64) int64 {
	return ceilDiv(consideration, hundredDollars) * flDeedRate
}

// FloridaMortgageStampTax computes documentary stamp tax on a mortgage or other recorded lien: 35
// cents for each $100 of debt or fraction of it, with no maximum.
//
// Law: s. 201.08(1)(b), Fla. Stat. (2026)
func FloridaMortgageStampTax(debt int64) (int64, error) {
	if debt < 0 || debt > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaMortgageStampTax", "debt", debt, 0, 1_000_000_000_000}
	}
	return floridaMortgageStampTax(debt), nil
}

func floridaMortgageStampTax(debt int64) int64 {
	return ceilDiv(debt, hundredDollars) * flNoteRate
}

// FloridaNoteStampTax computes documentary stamp tax on a promissory note not secured by Florida real
// estate: 35 cents for each $100 or fraction, at most $2,450.
//
// Law: s. 201.08(1)(a), Fla. Stat. (2026)
func FloridaNoteStampTax(debt int64) (int64, error) {
	if debt < 0 || debt > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaNoteStampTax", "debt", debt, 0, 1_000_000_000_000}
	}
	return floridaNoteStampTax(debt), nil
}

func floridaNoteStampTax(debt int64) int64 {
	return min(floridaMortgageStampTax(debt), flNoteCap)
}

// FloridaIntangibleTax computes the one-time 2-mill (0.2%) tax on new debt secured by Florida real
// estate.
//
// Law: s. 199.133(1), Fla. Stat. (2026)
func FloridaIntangibleTax(debt int64) (int64, error) {
	if debt < 0 || debt > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaIntangibleTax", "debt", debt, 0, 1_000_000_000_000}
	}
	return floridaIntangibleTax(debt), nil
}

func floridaIntangibleTax(debt int64) int64 {
	return halfUp(debt*flIntangibleRate, rateScale)
}

// FloridaTangibleTaxableValue computes the assessed value of furniture, machines and tools at one site
// after the $25,000 exemption. The return (Form DR-405) must be filed on time to get the exemption.
//
// Law: s. 196.183(1), Fla. Stat. (2026)
func FloridaTangibleTaxableValue(assessed int64) (int64, error) {
	if assessed < 0 || assessed > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaTangibleTaxableValue", "assessed", assessed, 0, 1_000_000_000_000}
	}
	return floridaTangibleTaxableValue(assessed), nil
}

func floridaTangibleTaxableValue(assessed int64) int64 {
	return max(0, assessed-flTangibleExemption)
}
