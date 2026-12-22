// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// State of Florida taxes.

// FloridaSalesTax computes sales tax to collect on one sale: 6% state tax on the whole price plus the
// county surtax, which on a single item of tangible property applies only to the first $5,000. Rounded
// once by the statutory algorithm.
//
// Law: ss. 212.05(1)(a), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)
//
// Arguments:
//   - price: Taxable sales price of the item, service or rental (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
//   - singleItem: 1 if this is a single item of tangible personal property, or items normally sold in bulk or as one working unit, so the surtax stops at $5,000; 0 for services, rentals and admissions (0 no, 1 yes)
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
//
// Arguments:
//   - price: Taxable sales price of the item, service or rental (cents)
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
//
// Arguments:
//   - price: Taxable sales price of the item, service or rental (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
//   - singleItem: 1 if this is a single item of tangible personal property, or items normally sold in bulk or as one working unit, so the surtax stops at $5,000; 0 for services, rentals and admissions (0 no, 1 yes)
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
//
// Arguments:
//   - taxDue: Sales tax due for the reporting period (cents)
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
// reweighted when a factor does not exist or the Department of Revenue has found it insignificant.
// 100% when no factor is left.
//
// Law: s. 220.15(1), Fla. Stat. (2026); Form F-1120 instructions, Schedule III-A
//
// Arguments:
//   - salesFl: Sales in Florida (cents)
//   - salesAll: Sales everywhere (cents)
//   - propertyFl: Average property used in Florida: owned property at original cost, rented property at 8 times the yearly rent less rent received from subtenants; without certified sponsored-research property (cents)
//   - propertyAll: Average property used everywhere, valued the same way (cents)
//   - payrollFl: Compensation paid in Florida (cents)
//   - payrollAll: Compensation paid everywhere (cents)
//   - salesMinor: Has the Department of Revenue decided that the corporation's sales everywhere are too small to count? (0 No, 1 Yes)
//   - propertyMinor: Has the Department of Revenue decided that the corporation's property values everywhere are too small to count? (0 No, 1 Yes)
//   - payrollMinor: Has the Department of Revenue decided that the corporation's payroll amounts everywhere are too small to count? (0 No, 1 Yes)
func FloridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll, salesMinor, propertyMinor, payrollMinor int64) (int64, error) {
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
	if salesMinor < 0 || salesMinor > 1 {
		return 0, &RangeError{"FloridaApportionmentFraction", "salesMinor", salesMinor, 0, 1}
	}
	if propertyMinor < 0 || propertyMinor > 1 {
		return 0, &RangeError{"FloridaApportionmentFraction", "propertyMinor", propertyMinor, 0, 1}
	}
	if payrollMinor < 0 || payrollMinor > 1 {
		return 0, &RangeError{"FloridaApportionmentFraction", "payrollMinor", payrollMinor, 0, 1}
	}
	return floridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll, salesMinor, propertyMinor, payrollMinor), nil
}

func floridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll, payrollFl, payrollAll, salesMinor, propertyMinor, payrollMinor int64) int64 {
	var salesBase int64
	if salesMinor == 0 {
		salesBase = salesAll
	} else {
		salesBase = 0
	}
	var propertyBase int64
	if propertyMinor == 0 {
		propertyBase = propertyAll
	} else {
		propertyBase = 0
	}
	var payrollBase int64
	if payrollMinor == 0 {
		payrollBase = payrollAll
	} else {
		payrollBase = 0
	}
	sales := apportionmentFactor(salesFl, salesAll)
	property := apportionmentFactor(propertyFl, propertyAll)
	payroll := apportionmentFactor(payrollFl, payrollAll)
	if salesBase == 0 {
		if propertyBase == 0 {
			if payrollBase == 0 {
				return fractionOne
			}
			return payroll
		}
		if payrollBase == 0 {
			return property
		}
		return halfUp(property, 2) + halfUp(payroll, 2)
	}
	if propertyBase == 0 {
		if payrollBase == 0 {
			return sales
		}
		return halfUp(sales*2, 3) + halfUp(payroll, 3)
	}
	if payrollBase == 0 {
		return halfUp(sales*2, 3) + halfUp(property, 3)
	}
	return halfUp(sales*flSalesWeight, 100) + halfUp(property*flPropertyWeight, 100) + halfUp(payroll*flPayrollWeight, 100)
}

// FloridaCorporateIncomeTax computes the 5.5% Florida corporate income tax on adjusted federal income
// apportioned to Florida, plus nonbusiness income allocated to Florida, after the exemption of up to
// $50,000. Rounded once, after a short year's exemption has been rounded to the cent. Zero for a loss.
//
// Law: ss. 220.11(2), 220.1105(5), 220.12, 220.14, Fla. Stat. (2026)
//
// Arguments:
//   - income: Adjusted federal income: federal taxable income with Florida additions (including Florida tax deducted) and subtractions (cents)
//   - fraction: Apportionment fraction to six decimals; 1,000,000 for a corporation doing business only in Florida (millionths: 1,000,000 is all)
//   - exemptionOfOthers: Part of the $50,000 exemption that belongs to other corporations of the same controlled group: 0 without a group, $25,000 if two members share it. The Florida members share it equally unless they all agree on another split (cents)
//   - shortYearDays: Days in the tax year if it has less than 12 months; 0 for a full year (whole number)
//   - nonbusiness: Nonbusiness income allocated to Florida; 0 if there is none, negative for a loss (cents)
func FloridaCorporateIncomeTax(income, fraction, exemptionOfOthers, shortYearDays, nonbusiness int64) (int64, error) {
	if income < -1_000_000_000_000 || income > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateIncomeTax", "income", income, -1_000_000_000_000, 1_000_000_000_000}
	}
	if fraction < 0 || fraction > 1_000_000 {
		return 0, &RangeError{"FloridaCorporateIncomeTax", "fraction", fraction, 0, 1_000_000}
	}
	if exemptionOfOthers < 0 || exemptionOfOthers > 5_000_000 {
		return 0, &RangeError{"FloridaCorporateIncomeTax", "exemptionOfOthers", exemptionOfOthers, 0, 5_000_000}
	}
	if shortYearDays < 0 || shortYearDays > 365 {
		return 0, &RangeError{"FloridaCorporateIncomeTax", "shortYearDays", shortYearDays, 0, 365}
	}
	if nonbusiness < -1_000_000_000_000 || nonbusiness > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateIncomeTax", "nonbusiness", nonbusiness, -1_000_000_000_000, 1_000_000_000_000}
	}
	return floridaCorporateIncomeTax(income, fraction, exemptionOfOthers, shortYearDays, nonbusiness), nil
}

func floridaCorporateIncomeTax(income, fraction, exemptionOfOthers, shortYearDays, nonbusiness int64) int64 {
	var days int64
	if shortYearDays == 0 {
		days = flCorporateFullYearDays
	} else {
		days = shortYearDays
	}
	allowed := halfUp((flCorporateExemption-exemptionOfOthers)*days, flCorporateFullYearDays)
	scaled := max(0, income*fraction+nonbusiness*fractionOne-allowed*fractionOne)
	whole := scaled / fractionOne
	part := min(fractionOne, max(0, scaled-whole*fractionOne))
	return (whole*flCorporateRate + (part*flCorporateRate+rateScale*fractionOne/2)/fractionOne) / rateScale
}

// FloridaReemploymentTax computes the employer's Florida reemployment (unemployment) tax on one
// paycheck: the employer's assigned rate on the first $7,000 paid to each employee in the year.
//
// Law: ss. 443.1217(2), 443.131(1)-(3), Fla. Stat. (2026)
//
// Arguments:
//   - wages: Wages in this paycheck, without payments that the law leaves out, such as workers' compensation and some insurance, sickness and death benefits (cents)
//   - ytdWages: Such wages already paid to this employee this year by this employer, or by the previous owner of a business that it took over (cents)
//   - rate: Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan) (per 100,000: 1% is 1000)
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
//
// Arguments:
//   - wages: Wages in this paycheck, without payments that the law leaves out, such as workers' compensation and some insurance, sickness and death benefits (cents)
//   - ytdWages: Such wages already paid to this employee this year by this employer, or by the previous owner of a business that it took over (cents)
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
//
// Arguments:
//   - consideration: Price paid, including any mortgage on the property; for anything given instead of money, its fair market value or, if unknown, that of the property (cents)
func FloridaDeedTax(consideration int64) (int64, error) {
	if consideration < 0 || consideration > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaDeedTax", "consideration", consideration, 0, 1_000_000_000_000}
	}
	return floridaDeedTax(consideration), nil
}

func floridaDeedTax(consideration int64) int64 {
	return ceilDiv(consideration, hundredDollars) * flDeedRate
}

// FloridaMortgageStampTax computes documentary stamp tax on ordinary debt recorded in Florida, at 35
// cents for each started $100 of previously untaxed debt. Special loans, including disaster relief,
// require separate treatment.
//
// Law: s. 201.08(1)(b), Fla. Stat. (2026)
//
// Arguments:
//   - debt: Debt actually secured now, or the closing principal limit for a reverse mortgage (cents)
//   - alreadyTaxed: Principal already covered by Florida stamps on the same debt, including any earlier note or lien. For an increase on a renewal use the unpaid term balance or original revolving limit. Enter zero if none. (cents)
func FloridaMortgageStampTax(debt, alreadyTaxed int64) (int64, error) {
	if debt < 0 || debt > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaMortgageStampTax", "debt", debt, 0, 1_000_000_000_000}
	}
	if alreadyTaxed < 0 || alreadyTaxed > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaMortgageStampTax", "alreadyTaxed", alreadyTaxed, 0, 1_000_000_000_000}
	}
	return floridaMortgageStampTax(debt, alreadyTaxed), nil
}

func floridaMortgageStampTax(debt, alreadyTaxed int64) int64 {
	return ceilDiv(max(0, debt-alreadyTaxed), hundredDollars) * flNoteRate
}

// FloridaNoteStampTax computes documentary stamp tax on a promissory note not secured by Florida real
// estate: 35 cents for each $100 or fraction, at most $2,450.
//
// Law: s. 201.08(1)(a), Fla. Stat. (2026)
//
// Arguments:
//   - debt: Face amount of the note (cents)
func FloridaNoteStampTax(debt int64) (int64, error) {
	if debt < 0 || debt > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaNoteStampTax", "debt", debt, 0, 1_000_000_000_000}
	}
	return floridaNoteStampTax(debt), nil
}

func floridaNoteStampTax(debt int64) int64 {
	return min(ceilDiv(debt, hundredDollars)*flNoteRate, flNoteCap)
}

// FloridaIntangibleTax computes the one-time 2-mill (0.2%) tax on new debt secured by Florida real
// estate: on the part of the debt that the Florida real estate secures, and never on more than its
// value.
//
// Law: ss. 199.133, 199.145(4), Fla. Stat. (2026)
//
// Arguments:
//   - debt: Principal of the new loan (cents)
//   - alreadyTaxed: For a previously taxed loan refinanced with the original lender or its assignee, unpaid principal plus accrued unpaid interest. Enter zero if the debt increases and the original borrower is released, or for any other loan (cents)
//   - floridaValue: Value of the Florida real property that secures the loan (cents)
//   - otherValue: Value of all other property that secures the loan; 0 if there is none (cents)
func FloridaIntangibleTax(debt, alreadyTaxed, floridaValue, otherValue int64) (int64, error) {
	if debt < 0 || debt > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaIntangibleTax", "debt", debt, 0, 1_000_000_000_000}
	}
	if alreadyTaxed < 0 || alreadyTaxed > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaIntangibleTax", "alreadyTaxed", alreadyTaxed, 0, 1_000_000_000_000}
	}
	if floridaValue < 0 || floridaValue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaIntangibleTax", "floridaValue", floridaValue, 0, 1_000_000_000_000}
	}
	if otherValue < 0 || otherValue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaIntangibleTax", "otherValue", otherValue, 0, 1_000_000_000_000}
	}
	return floridaIntangibleTax(debt, alreadyTaxed, floridaValue, otherValue), nil
}

func floridaIntangibleTax(debt, alreadyTaxed, floridaValue, otherValue int64) int64 {
	newDebt := max(0, debt-alreadyTaxed)
	total := max(1, floridaValue+otherValue)
	if newDebt <= floridaValue+otherValue {
		high := newDebt / 1_000_000
		low := min(999_999, max(0, newDebt-high*1_000_000))
		whole := min(high, high*floridaValue/total)
		carry := min(2_000_000_000_000, max(0, high*floridaValue-whole*total))
		return whole*(1_000_000*flIntangibleRate/rateScale) + halfUp(carry*1_000_000+low*floridaValue, total*max(1, rateScale/flIntangibleRate))
	}
	return halfUp(floridaValue*flIntangibleRate, rateScale)
}

// FloridaTangibleTaxableValue computes the assessed value of furniture, machines and tools at one site
// after the $25,000 exemption. The return (Form DR-405) must be filed on time to get the exemption.
//
// Law: s. 196.183(1), Fla. Stat. (2026)
//
// Arguments:
//   - assessed: Assessed value of the equipment at one site (cents)
func FloridaTangibleTaxableValue(assessed int64) (int64, error) {
	if assessed < 0 || assessed > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaTangibleTaxableValue", "assessed", assessed, 0, 1_000_000_000_000}
	}
	return floridaTangibleTaxableValue(assessed), nil
}

func floridaTangibleTaxableValue(assessed int64) int64 {
	return max(0, assessed-flTangibleExemption)
}

// FloridaUseTax computes use tax a business owes on a purchase on which no Florida tax was charged:
// the tax a Florida sale would have borne, less like tax lawfully paid to another state, never below
// zero.
//
// Law: ss. 212.05(1)(b), 212.06(7), 212.12(10), Fla. Stat. (2026)
//
// Arguments:
//   - cost: Cost price of the item (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
//   - singleItem: 1 if this is a single item of tangible personal property, or items normally sold in bulk or as one working unit, so the surtax stops at $5,000; 0 for services (0 no, 1 yes)
//   - paidElsewhere: Like tax lawfully imposed by and paid to another state, a territory or the District of Columbia (cents)
func FloridaUseTax(cost, surtaxRate, singleItem, paidElsewhere int64) (int64, error) {
	if cost < 0 || cost > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaUseTax", "cost", cost, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaUseTax", "surtaxRate", surtaxRate, 0, 2_500}
	}
	if singleItem < 0 || singleItem > 1 {
		return 0, &RangeError{"FloridaUseTax", "singleItem", singleItem, 0, 1}
	}
	if paidElsewhere < 0 || paidElsewhere > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaUseTax", "paidElsewhere", paidElsewhere, 0, 1_000_000_000_000}
	}
	return floridaUseTax(cost, surtaxRate, singleItem, paidElsewhere), nil
}

func floridaUseTax(cost, surtaxRate, singleItem, paidElsewhere int64) int64 {
	return max(0, floridaSalesTax(cost, surtaxRate, singleItem)-paidElsewhere)
}

// FloridaServiceAndRentalTax computes state sales tax and county surtax on a taxable service, service
// warranty, short-term lodging, parking or docking charge, or admission. The $5,000 surtax limit does
// not apply. Local room taxes are separate.
//
// Law: ss. 212.03(1)(a), 212.03(6)(a), 212.04(1)(b), 212.05(1)(i), 212.0506(2), Fla. Stat. (2026);
// Rule 12A-15.004(2)(a), F.A.C.
//
// Arguments:
//   - charge: Taxable charge (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
//   - kind: What is being sold (0 Service warranty, 1 Security / detective / commercial cleaning or pest control service, 2 Lodging for six months or less, 3 Parking / boat dock or aircraft tie-down, 4 Admission or club dues)
func FloridaServiceAndRentalTax(charge, surtaxRate, kind int64) (int64, error) {
	if charge < 0 || charge > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaServiceAndRentalTax", "charge", charge, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaServiceAndRentalTax", "surtaxRate", surtaxRate, 0, 2_500}
	}
	if kind < 0 || kind > 4 {
		return 0, &RangeError{"FloridaServiceAndRentalTax", "kind", kind, 0, 4}
	}
	return floridaServiceAndRentalTax(charge, surtaxRate, kind), nil
}

func floridaServiceAndRentalTax(charge, surtaxRate, kind int64) int64 {
	var stateRate int64
	if kind == 0 {
		stateRate = flServiceWarrantyRate
	} else {
		if kind == 1 {
			stateRate = flTaxableServicesRate
		} else {
			if kind == 2 {
				stateRate = flTransientRentalRate
			} else {
				if kind == 3 {
					stateRate = flParkingRate
				} else {
					stateRate = flAdmissionsRate
				}
			}
		}
	}
	return halfUp(charge*(stateRate+surtaxRate), rateScale)
}

// FloridaCashTotal computes the amount to collect in an in-person cash sale when the seller rounds to
// the nickel, as Florida allows since the penny is no longer made. The tax owed to the state does not
// change.
//
// Law: s. 212.12(10)(c), Fla. Stat. (2026)
//
// Arguments:
//   - total: Price plus tax, before rounding (cents)
func FloridaCashTotal(total int64) (int64, error) {
	if total < 0 || total > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCashTotal", "total", total, 0, 1_000_000_000_000}
	}
	return floridaCashTotal(total), nil
}

func floridaCashTotal(total int64) int64 {
	return halfUp(total, flNickel) * flNickel
}

// FloridaCashChange computes the change to hand back when the seller rounds the change, not the total,
// to the nickel.
//
// Law: s. 212.12(10)(c)5., Fla. Stat. (2026)
//
// Arguments:
//   - total: Price plus tax, before rounding (cents)
//   - tendered: Cash handed over by the customer, at least the total (cents)
func FloridaCashChange(total, tendered int64) (int64, error) {
	if total < 0 || total > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCashChange", "total", total, 0, 1_000_000_000_000}
	}
	if tendered < 0 || tendered > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCashChange", "tendered", tendered, 0, 1_000_000_000_000}
	}
	return floridaCashChange(total, tendered), nil
}

func floridaCashChange(total, tendered int64) int64 {
	return floridaCashTotal(max(0, tendered-total))
}

// FloridaSalesTaxLatePenalty computes the single penalty for filing or paying a sales tax return late
// when the return shows the tax: 10% of the tax, at least $50, even if no tax is due. Interest is
// separate.
//
// Law: s. 212.12(2)(a), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Tax shown on the late return, or paid late (cents)
//   - history: Sales and tourist tax returns in the preceding 12 months. Count late payments and late, incomplete or inaccurate returns. (0 Monthly or quarterly with none, 1 Monthly with one, 2 Monthly with two or more, 3 Quarterly with one or more, 4 Other filing frequency)
func FloridaSalesTaxLatePenalty(tax, history int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSalesTaxLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if history < 0 || history > 4 {
		return 0, &RangeError{"FloridaSalesTaxLatePenalty", "history", history, 0, 4}
	}
	return floridaSalesTaxLatePenalty(tax, history), nil
}

func floridaSalesTaxLatePenalty(tax, history int64) int64 {
	return max(flSalesLatePenaltyMinimum, halfUp(tax*flSalesLatePenaltyRate, rateScale))
}

// FloridaUndisclosedSalesTaxPenalty computes the penalty on sales tax that was left off the return:
// 10% for each 30 days or part of 30 days, at most 50%. Interest is separate.
//
// Law: s. 212.12(2)(b), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Tax that was due and not paid on time (cents)
//   - periods: Number of 30-day periods late, counting a started period as a whole one (whole number)
func FloridaUndisclosedSalesTaxPenalty(tax, periods int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaUndisclosedSalesTaxPenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if periods < 0 || periods > 1_200 {
		return 0, &RangeError{"FloridaUndisclosedSalesTaxPenalty", "periods", periods, 0, 1_200}
	}
	return floridaUndisclosedSalesTaxPenalty(tax, periods), nil
}

func floridaUndisclosedSalesTaxPenalty(tax, periods int64) int64 {
	return halfUp(tax*min(periods*flSalesUndisclosedPenaltyRate, flSalesUndisclosedPenaltyCeiling), rateScale)
}

// FloridaAmusementMachineTax computes sales tax and surtax contained in the coin receipts of amusement
// machines (4% state rate): receipts less receipts divided by the published divisor.
//
// Law: s. 212.05(1)(h)1., Fla. Stat. (2026); Rule 12A-15.011(1), F.A.C.
//
// Arguments:
//   - receipts: Total coin receipts of the machines in the county for the period, before any rent or share for the owner of the place is taken off (cents)
//   - surtax: County surtax rate (Miami-Dade: 1%) (0 No surtax, 1 1/4%, 2 1/2%, 3 3/4%, 4 1%, 5 1 1/4%, 6 1 1/2%, 7 1 3/4%, 8 2%)
func FloridaAmusementMachineTax(receipts, surtax int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaAmusementMachineTax", "receipts", receipts, 0, 1_000_000_000_000}
	}
	if surtax < 0 || surtax > 8 {
		return 0, &RangeError{"FloridaAmusementMachineTax", "surtax", surtax, 0, 8}
	}
	return floridaAmusementMachineTax(receipts, surtax), nil
}

func floridaAmusementMachineTax(receipts, surtax int64) int64 {
	var divisor int64
	if surtax == 0 {
		divisor = flAmusementDivisor0
	} else {
		if surtax == 1 {
			divisor = flAmusementDivisor025
		} else {
			if surtax == 2 {
				divisor = flAmusementDivisor050
			} else {
				if surtax == 3 {
					divisor = flAmusementDivisor075
				} else {
					if surtax == 4 {
						divisor = flAmusementDivisor100
					} else {
						if surtax == 5 {
							divisor = flAmusementDivisor125
						} else {
							if surtax == 6 {
								divisor = flAmusementDivisor150
							} else {
								if surtax == 7 {
									divisor = flAmusementDivisor175
								} else {
									divisor = flAmusementDivisor200
								}
							}
						}
					}
				}
			}
		}
	}
	return receipts - min(receipts, halfUp(receipts*rateScale, divisor))
}

// FloridaVendingFoodTax computes sales tax and surtax contained in vending machine receipts from food
// and beverages: receipts less receipts divided by the published divisor.
//
// Law: Rule 12A-15.011(2), F.A.C.
//
// Arguments:
//   - receipts: Receipts from food and beverages, less receipts from exempt items such as bottled water (cents)
//   - surtax: County surtax rate (Miami-Dade: 1%) (0 No surtax, 1 1/4%, 2 1/2%, 3 3/4%, 4 1%, 5 1 1/4%, 6 1 1/2%, 7 1 3/4%, 8 2%)
func FloridaVendingFoodTax(receipts, surtax int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaVendingFoodTax", "receipts", receipts, 0, 1_000_000_000_000}
	}
	if surtax < 0 || surtax > 8 {
		return 0, &RangeError{"FloridaVendingFoodTax", "surtax", surtax, 0, 8}
	}
	return floridaVendingFoodTax(receipts, surtax), nil
}

func floridaVendingFoodTax(receipts, surtax int64) int64 {
	var divisor int64
	if surtax == 0 {
		divisor = flVendingFoodDivisor0
	} else {
		if surtax == 1 {
			divisor = flVendingFoodDivisor025
		} else {
			if surtax == 2 {
				divisor = flVendingFoodDivisor050
			} else {
				if surtax == 3 {
					divisor = flVendingFoodDivisor075
				} else {
					if surtax == 4 {
						divisor = flVendingFoodDivisor100
					} else {
						if surtax == 5 {
							divisor = flVendingFoodDivisor125
						} else {
							if surtax == 6 {
								divisor = flVendingFoodDivisor150
							} else {
								if surtax == 7 {
									divisor = flVendingFoodDivisor175
								} else {
									divisor = flVendingFoodDivisor200
								}
							}
						}
					}
				}
			}
		}
	}
	return receipts - min(receipts, halfUp(receipts*rateScale, divisor))
}

// FloridaVendingOtherTax computes sales tax and surtax contained in vending machine receipts from
// goods other than food and beverages. Also required for a machine whose sales cannot be told apart by
// type.
//
// Law: Rule 12A-15.011(2), F.A.C.
//
// Arguments:
//   - receipts: Receipts from other goods, less receipts from exempt items (cents)
//   - surtax: County surtax rate (Miami-Dade: 1%) (0 No surtax, 1 1/4%, 2 1/2%, 3 3/4%, 4 1%, 5 1 1/4%, 6 1 1/2%, 7 1 3/4%, 8 2%)
func FloridaVendingOtherTax(receipts, surtax int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaVendingOtherTax", "receipts", receipts, 0, 1_000_000_000_000}
	}
	if surtax < 0 || surtax > 8 {
		return 0, &RangeError{"FloridaVendingOtherTax", "surtax", surtax, 0, 8}
	}
	return floridaVendingOtherTax(receipts, surtax), nil
}

func floridaVendingOtherTax(receipts, surtax int64) int64 {
	var divisor int64
	if surtax == 0 {
		divisor = flVendingOtherDivisor0
	} else {
		if surtax == 1 {
			divisor = flVendingOtherDivisor025
		} else {
			if surtax == 2 {
				divisor = flVendingOtherDivisor050
			} else {
				if surtax == 3 {
					divisor = flVendingOtherDivisor075
				} else {
					if surtax == 4 {
						divisor = flVendingOtherDivisor100
					} else {
						if surtax == 5 {
							divisor = flVendingOtherDivisor125
						} else {
							if surtax == 6 {
								divisor = flVendingOtherDivisor150
							} else {
								if surtax == 7 {
									divisor = flVendingOtherDivisor175
								} else {
									divisor = flVendingOtherDivisor200
								}
							}
						}
					}
				}
			}
		}
	}
	return receipts - min(receipts, halfUp(receipts*rateScale, divisor))
}

// FloridaConcessionStandTax computes sales tax and surtax contained in the receipts of a concession
// stand at an arena, theater, fair or similar place where tax cannot practically be stated on each
// sale.
//
// Law: Rule 12A-15.010(1), F.A.C.
//
// Arguments:
//   - receipts: Total gross receipts for the period, tax included (cents)
//   - surtax: County surtax rate (Miami-Dade: 1%) (0 No surtax, 1 1/4%, 2 1/2%, 3 3/4%, 4 1%, 5 1 1/4%, 6 1 1/2%, 7 1 3/4%, 8 2%)
func FloridaConcessionStandTax(receipts, surtax int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaConcessionStandTax", "receipts", receipts, 0, 1_000_000_000_000}
	}
	if surtax < 0 || surtax > 8 {
		return 0, &RangeError{"FloridaConcessionStandTax", "surtax", surtax, 0, 8}
	}
	return floridaConcessionStandTax(receipts, surtax), nil
}

func floridaConcessionStandTax(receipts, surtax int64) int64 {
	var divisor int64
	if surtax == 0 {
		divisor = flConcessionDivisor0
	} else {
		if surtax == 1 {
			divisor = flConcessionDivisor025
		} else {
			if surtax == 2 {
				divisor = flConcessionDivisor050
			} else {
				if surtax == 3 {
					divisor = flConcessionDivisor075
				} else {
					if surtax == 4 {
						divisor = flConcessionDivisor100
					} else {
						if surtax == 5 {
							divisor = flConcessionDivisor125
						} else {
							if surtax == 6 {
								divisor = flConcessionDivisor150
							} else {
								if surtax == 7 {
									divisor = flConcessionDivisor175
								} else {
									divisor = flConcessionDivisor200
								}
							}
						}
					}
				}
			}
		}
	}
	return receipts - min(receipts, halfUp(receipts*rateScale, divisor))
}

// FloridaPackageStoreTaxIncluded computes sales tax and surtax contained in the receipts of a store
// that sells packaged alcohol but no mixed drinks and posts notice that prices include tax.
//
// Law: Rule 12A-15.012(2)(b), F.A.C.
//
// Arguments:
//   - receipts: Total gross receipts for the period, tax included (cents)
//   - surtax: County surtax rate (Miami-Dade: 1%) (0 No surtax, 1 1/4%, 2 1/2%, 3 3/4%, 4 1%, 5 1 1/4%, 6 1 1/2%, 7 1 3/4%, 8 2%)
func FloridaPackageStoreTaxIncluded(receipts, surtax int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPackageStoreTaxIncluded", "receipts", receipts, 0, 1_000_000_000_000}
	}
	if surtax < 0 || surtax > 8 {
		return 0, &RangeError{"FloridaPackageStoreTaxIncluded", "surtax", surtax, 0, 8}
	}
	return floridaPackageStoreTaxIncluded(receipts, surtax), nil
}

func floridaPackageStoreTaxIncluded(receipts, surtax int64) int64 {
	var divisor int64
	if surtax == 0 {
		divisor = flPackageStoreDivisor0
	} else {
		if surtax == 1 {
			divisor = flPackageStoreDivisor025
		} else {
			if surtax == 2 {
				divisor = flPackageStoreDivisor050
			} else {
				if surtax == 3 {
					divisor = flPackageStoreDivisor075
				} else {
					if surtax == 4 {
						divisor = flPackageStoreDivisor100
					} else {
						if surtax == 5 {
							divisor = flPackageStoreDivisor125
						} else {
							if surtax == 6 {
								divisor = flPackageStoreDivisor150
							} else {
								if surtax == 7 {
									divisor = flPackageStoreDivisor175
								} else {
									divisor = flPackageStoreDivisor200
								}
							}
						}
					}
				}
			}
		}
	}
	return receipts - min(receipts, halfUp(receipts*rateScale, divisor))
}

// FloridaMixedDrinksTaxIncluded computes sales tax and surtax contained in the receipts of a dealer
// that sells mixed drinks and posts notice that prices include tax.
//
// Law: Rule 12A-15.012(3)(b), F.A.C.
//
// Arguments:
//   - receipts: Total gross receipts for the period, tax included (cents)
//   - surtax: County surtax rate (Miami-Dade: 1%) (0 No surtax, 1 1/4%, 2 1/2%, 3 3/4%, 4 1%, 5 1 1/4%, 6 1 1/2%, 7 1 3/4%, 8 2%)
func FloridaMixedDrinksTaxIncluded(receipts, surtax int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaMixedDrinksTaxIncluded", "receipts", receipts, 0, 1_000_000_000_000}
	}
	if surtax < 0 || surtax > 8 {
		return 0, &RangeError{"FloridaMixedDrinksTaxIncluded", "surtax", surtax, 0, 8}
	}
	return floridaMixedDrinksTaxIncluded(receipts, surtax), nil
}

func floridaMixedDrinksTaxIncluded(receipts, surtax int64) int64 {
	var divisor int64
	if surtax == 0 {
		divisor = flMixedDrinksDivisor0
	} else {
		if surtax == 1 {
			divisor = flMixedDrinksDivisor025
		} else {
			if surtax == 2 {
				divisor = flMixedDrinksDivisor050
			} else {
				if surtax == 3 {
					divisor = flMixedDrinksDivisor075
				} else {
					if surtax == 4 {
						divisor = flMixedDrinksDivisor100
					} else {
						if surtax == 5 {
							divisor = flMixedDrinksDivisor125
						} else {
							if surtax == 6 {
								divisor = flMixedDrinksDivisor150
							} else {
								if surtax == 7 {
									divisor = flMixedDrinksDivisor175
								} else {
									divisor = flMixedDrinksDivisor200
								}
							}
						}
					}
				}
			}
		}
	}
	return receipts - min(receipts, halfUp(receipts*rateScale, divisor))
}

// FloridaPackageStoreTax computes sales tax and surtax, at the published effective rate, on the
// receipts of a store that sells packaged alcohol but no mixed drinks and does not tell the public
// that tax is included.
//
// Law: Rule 12A-15.012(2)(a), F.A.C.
//
// Arguments:
//   - receipts: Total gross receipts from package goods (cents)
//   - surtax: County surtax rate (Miami-Dade: 1%) (0 No surtax, 1 1/4%, 2 1/2%, 3 3/4%, 4 1%, 5 1 1/4%, 6 1 1/2%, 7 1 3/4%, 8 2%)
func FloridaPackageStoreTax(receipts, surtax int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPackageStoreTax", "receipts", receipts, 0, 1_000_000_000_000}
	}
	if surtax < 0 || surtax > 8 {
		return 0, &RangeError{"FloridaPackageStoreTax", "surtax", surtax, 0, 8}
	}
	return floridaPackageStoreTax(receipts, surtax), nil
}

func floridaPackageStoreTax(receipts, surtax int64) int64 {
	var unitRate int64
	if surtax == 0 {
		unitRate = flPackageStoreRate0
	} else {
		if surtax == 1 {
			unitRate = flPackageStoreRate025
		} else {
			if surtax == 2 {
				unitRate = flPackageStoreRate050
			} else {
				if surtax == 3 {
					unitRate = flPackageStoreRate075
				} else {
					if surtax == 4 {
						unitRate = flPackageStoreRate100
					} else {
						if surtax == 5 {
							unitRate = flPackageStoreRate125
						} else {
							if surtax == 6 {
								unitRate = flPackageStoreRate150
							} else {
								if surtax == 7 {
									unitRate = flPackageStoreRate175
								} else {
									unitRate = flPackageStoreRate200
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(receipts*unitRate, rateScale)
}

// FloridaMixedDrinksTax computes sales tax and surtax, at the published effective rate, on the
// receipts of a dealer that sells mixed drinks and does not tell the public that tax is included.
//
// Law: Rule 12A-15.012(3)(a), F.A.C.
//
// Arguments:
//   - receipts: Total gross receipts from mixed drinks and package goods (cents)
//   - surtax: County surtax rate (Miami-Dade: 1%) (0 No surtax, 1 1/4%, 2 1/2%, 3 3/4%, 4 1%, 5 1 1/4%, 6 1 1/2%, 7 1 3/4%, 8 2%)
func FloridaMixedDrinksTax(receipts, surtax int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaMixedDrinksTax", "receipts", receipts, 0, 1_000_000_000_000}
	}
	if surtax < 0 || surtax > 8 {
		return 0, &RangeError{"FloridaMixedDrinksTax", "surtax", surtax, 0, 8}
	}
	return floridaMixedDrinksTax(receipts, surtax), nil
}

func floridaMixedDrinksTax(receipts, surtax int64) int64 {
	var unitRate int64
	if surtax == 0 {
		unitRate = flMixedDrinksRate0
	} else {
		if surtax == 1 {
			unitRate = flMixedDrinksRate025
		} else {
			if surtax == 2 {
				unitRate = flMixedDrinksRate050
			} else {
				if surtax == 3 {
					unitRate = flMixedDrinksRate075
				} else {
					if surtax == 4 {
						unitRate = flMixedDrinksRate100
					} else {
						if surtax == 5 {
							unitRate = flMixedDrinksRate125
						} else {
							if surtax == 6 {
								unitRate = flMixedDrinksRate150
							} else {
								if surtax == 7 {
									unitRate = flMixedDrinksRate175
								} else {
									unitRate = flMixedDrinksRate200
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(receipts*unitRate, rateScale)
}

// FloridaCommercialElectricityTax computes sales tax on a business's electricity bill: 4.35% plus
// 2.6%, together 6.95%, plus the county surtax. The utility's own 2.5% gross receipts tax and any
// municipal utility tax are separate.
//
// Law: ss. 212.05(1)(e)1.c., 203.01(1)(b)4., 203.0011, 212.054(2)(b), Fla. Stat. (2026); Rule
// 12A-15.004(2), F.A.C.
//
// Arguments:
//   - charge: Taxable electricity charge on the bill (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
//   - surtaxBase: Which reading to follow: the rule limits the surtax to the first $5,000 of a bill; the statute speaks of the entire charge (0 First $5000 (Rule 12A-15.004), 1 Entire charge (s. 212.054(2)(b)2.))
func FloridaCommercialElectricityTax(charge, surtaxRate, surtaxBase int64) (int64, error) {
	if charge < 0 || charge > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCommercialElectricityTax", "charge", charge, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaCommercialElectricityTax", "surtaxRate", surtaxRate, 0, 2_500}
	}
	if surtaxBase < 0 || surtaxBase > 1 {
		return 0, &RangeError{"FloridaCommercialElectricityTax", "surtaxBase", surtaxBase, 0, 1}
	}
	return floridaCommercialElectricityTax(charge, surtaxRate, surtaxBase), nil
}

func floridaCommercialElectricityTax(charge, surtaxRate, surtaxBase int64) int64 {
	var surtaxed int64
	if surtaxBase == 0 {
		surtaxed = min(charge, flSurtaxItemLimit)
	} else {
		surtaxed = charge
	}
	return halfUp(charge*(flElectricitySalesRate+flElectricityGrossReceiptsRate)+surtaxed*surtaxRate, rateScale)
}

// FloridaNewMobileHomeTax computes sales tax on the retail sale of a new mobile home: 3% of the price
// plus the county surtax on the first $5,000.
//
// Law: ss. 212.05(1)(n), 212.054(2)(b)1., 212.12(10), Fla. Stat. (2026)
//
// Arguments:
//   - price: Sales price (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
func FloridaNewMobileHomeTax(price, surtaxRate int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaNewMobileHomeTax", "price", price, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaNewMobileHomeTax", "surtaxRate", surtaxRate, 0, 2_500}
	}
	return floridaNewMobileHomeTax(price, surtaxRate), nil
}

func floridaNewMobileHomeTax(price, surtaxRate int64) int64 {
	return halfUp(price*flNewMobileHomeRate+min(price, flSurtaxItemLimit)*surtaxRate, rateScale)
}

// FloridaBoatTax computes sales or use tax on one boat without carrier mileage proration or credit for
// prior sales or use tax paid elsewhere, or on one boat repair, with the county surtax on the first
// $5,000. The total is limited to $18,000 for a sale or use and to $60,000 for a repair.
//
// Law: ss. 212.05(5), 212.05(1)(a), 212.054(2)(b)1., Fla. Stat. (2026)
//
// Arguments:
//   - price: Price of the boat (with a trailer on the same invoice) or of the repair (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
//   - kind: Sale or use of a boat, or repair (0 Sale or use, 1 Repair)
func FloridaBoatTax(price, surtaxRate, kind int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaBoatTax", "price", price, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaBoatTax", "surtaxRate", surtaxRate, 0, 2_500}
	}
	if kind < 0 || kind > 1 {
		return 0, &RangeError{"FloridaBoatTax", "kind", kind, 0, 1}
	}
	return floridaBoatTax(price, surtaxRate, kind), nil
}

func floridaBoatTax(price, surtaxRate, kind int64) int64 {
	var limit int64
	if kind == 0 {
		limit = flBoatSaleCap
	} else {
		limit = flBoatRepairCap
	}
	return min(floridaSalesTax(price, surtaxRate, 1), limit)
}

// FloridaCommercialRentTax computes sales tax on rent for commercial real property: zero for occupancy
// from October 1, 2025. Rent for July to September 2025 still bears 2% plus surtax, even if it is paid
// later.
//
// Law: ch. 2025-208, Laws of Florida; TIP 25A01-04
//
// Arguments:
//   - rent: Rent or licence fee for the occupancy period (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
//   - occupancy: When the tenant occupied the space, not when the rent was paid (0 From October 1 2025, 1 July to September 2025)
func FloridaCommercialRentTax(rent, surtaxRate, occupancy int64) (int64, error) {
	if rent < 0 || rent > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCommercialRentTax", "rent", rent, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaCommercialRentTax", "surtaxRate", surtaxRate, 0, 2_500}
	}
	if occupancy < 0 || occupancy > 1 {
		return 0, &RangeError{"FloridaCommercialRentTax", "occupancy", occupancy, 0, 1}
	}
	return floridaCommercialRentTax(rent, surtaxRate, occupancy), nil
}

func floridaCommercialRentTax(rent, surtaxRate, occupancy int64) int64 {
	if occupancy == 0 {
		return 0
	}
	return halfUp(rent*(flOldCommercialRentRate+surtaxRate), rateScale)
}

// FloridaRemoteSellerMustRegister computes whether an out-of-state seller must register in Florida.
// Physical presence or more than $100,000 in qualifying remote sales gives 1. Otherwise the answer is
// 0. Collection on a particular marketplace sale is a separate question.
//
// Law: ss. 212.02(16), 212.0596(1)-(2), 212.05965(1), (3)-(4), Fla. Stat. (2026)
//
// Arguments:
//   - remoteSales: Previous calendar year's taxable remote sales into Florida. Exclude sales through a marketplace under your agreement with a provider that is a Florida dealer, even if it failed to collect. Use s. 212.02(16) sales prices including related services, payment in kind and full coupon value if manufacturer reimbursement is partial, full or uncertain. Exclude discounts and trade-ins taken at sale (cents)
//   - presence: Does the seller have a physical presence in Florida, such as an office, employees or stock in a warehouse? (0 No, 1 Yes)
func FloridaRemoteSellerMustRegister(remoteSales, presence int64) (int64, error) {
	if remoteSales < 0 || remoteSales > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaRemoteSellerMustRegister", "remoteSales", remoteSales, 0, 1_000_000_000_000}
	}
	if presence < 0 || presence > 1 {
		return 0, &RangeError{"FloridaRemoteSellerMustRegister", "presence", presence, 0, 1}
	}
	return floridaRemoteSellerMustRegister(remoteSales, presence), nil
}

func floridaRemoteSellerMustRegister(remoteSales, presence int64) int64 {
	if presence == 1 {
		return 1
	}
	if remoteSales <= flRemoteSellerThreshold {
		return 0
	}
	return 1
}

// FloridaRentalCarSurcharge computes the daily surcharge on renting a passenger car: $2 a day from a
// rental company and $1 a day through a peer-to-peer program, for at most 30 days; $1 per use for a
// car-sharing member under 24 hours, otherwise $2 a day, but nothing for a member's car from an
// airport location. A day is 24 consecutive hours and a started day counts. The surcharge is itself
// subject to sales tax.
//
// Law: s. 212.0606(2)-(4), Fla. Stat. (2026); Rule 12A-16.002, F.A.C.
//
// Arguments:
//   - minutes: Length of the rental in minutes, up to ten years. An extension counts as part of the same rental unless it needs a new contract or some action by the rental company (whole number)
//   - kind: Who provides the car (0 Rental company, 1 Peer-to-peer car-sharing program, 2 Car-sharing service member)
//   - airport: For a car-sharing member: is the car taken from a place that an airport owns, operates or leases, including for its benefit? (0 No, 1 Yes)
//   - outside: Was the car rented outside Florida? (0 No, 1 Yes)
//   - fullYear: For an outside rental, does the contract run for at least 12 months? (0 No, 1 Yes)
//   - flTitle: For a long outside rental, is the car registered, licensed or titled in Florida? (0 No, 1 Yes)
//   - outsideProof: Do documents show continuous use outside Florida for the first 30 days before entry? (0 No, 1 Yes)
func FloridaRentalCarSurcharge(minutes, kind, airport, outside, fullYear, flTitle, outsideProof int64) (int64, error) {
	if minutes < 1 || minutes > 5_270_400 {
		return 0, &RangeError{"FloridaRentalCarSurcharge", "minutes", minutes, 1, 5_270_400}
	}
	if kind < 0 || kind > 2 {
		return 0, &RangeError{"FloridaRentalCarSurcharge", "kind", kind, 0, 2}
	}
	if airport < 0 || airport > 1 {
		return 0, &RangeError{"FloridaRentalCarSurcharge", "airport", airport, 0, 1}
	}
	if outside < 0 || outside > 1 {
		return 0, &RangeError{"FloridaRentalCarSurcharge", "outside", outside, 0, 1}
	}
	if fullYear < 0 || fullYear > 1 {
		return 0, &RangeError{"FloridaRentalCarSurcharge", "fullYear", fullYear, 0, 1}
	}
	if flTitle < 0 || flTitle > 1 {
		return 0, &RangeError{"FloridaRentalCarSurcharge", "flTitle", flTitle, 0, 1}
	}
	if outsideProof < 0 || outsideProof > 1 {
		return 0, &RangeError{"FloridaRentalCarSurcharge", "outsideProof", outsideProof, 0, 1}
	}
	return floridaRentalCarSurcharge(minutes, kind, airport, outside, fullYear, flTitle, outsideProof), nil
}

func floridaRentalCarSurcharge(minutes, kind, airport, outside, fullYear, flTitle, outsideProof int64) int64 {
	var collect int64
	if outside == 1 {
		if fullYear == 1 {
			if flTitle == 1 {
				if outsideProof == 1 {
					collect = 0
				} else {
					collect = 1
				}
			} else {
				collect = 0
			}
		} else {
			collect = 0
		}
	} else {
		collect = 1
	}
	if collect == 0 {
		return 0
	}
	days := ceilDiv(minutes, flRentalCarDayHours*60)
	if kind == 0 {
		return flRentalCarPerDay * min(days, flRentalCarMaxDays)
	}
	if kind == 1 {
		return flPeerCarPerDay * min(days, flRentalCarMaxDays)
	}
	if airport == 1 {
		return 0
	}
	if flRentalCarDayHours*60 <= minutes {
		return flCarSharePerDay * days
	}
	return flCarSharePerUse
}

// FloridaNewTireFee computes the $1 state fee on each new motor vehicle tire sold at retail, including
// tires on a new vehicle. The fee is part of the price for sales tax.
//
// Law: s. 403.718(1), Fla. Stat. (2026)
//
// Arguments:
//   - count: New motor vehicle tires sold at retail, including those on a vehicle that is sold and the spare (whole number)
func FloridaNewTireFee(count int64) (int64, error) {
	if count < 0 || count > 1_000_000_000 {
		return 0, &RangeError{"FloridaNewTireFee", "count", count, 0, 1_000_000_000}
	}
	return floridaNewTireFee(count), nil
}

func floridaNewTireFee(count int64) int64 {
	return halfUp(count*flNewTireFee, microsPerCent)
}

// FloridaBatteryFee computes the $1.50 state fee on each new or remanufactured lead-acid battery sold
// at retail, unless the state's tax on pollutants was already paid on it.
//
// Law: s. 403.7185(1), Fla. Stat. (2026)
//
// Arguments:
//   - count: New or remanufactured lead-acid batteries sold at retail, also to governments, plus those a dealer took from stock for its own use or to put into a vehicle for sale. Leave out sales refunded in full and free exchanges (whole number)
//   - alreadyTaxed: How many of them bore the pollutants tax of s. 206.9935(2) before, with proof of payment; 0 if none (whole number)
func FloridaBatteryFee(count, alreadyTaxed int64) (int64, error) {
	if count < 0 || count > 1_000_000_000 {
		return 0, &RangeError{"FloridaBatteryFee", "count", count, 0, 1_000_000_000}
	}
	if alreadyTaxed < 0 || alreadyTaxed > 1_000_000_000 {
		return 0, &RangeError{"FloridaBatteryFee", "alreadyTaxed", alreadyTaxed, 0, 1_000_000_000}
	}
	return floridaBatteryFee(count, alreadyTaxed), nil
}

func floridaBatteryFee(count, alreadyTaxed int64) int64 {
	return halfUp(max(0, count-alreadyTaxed)*flBatteryFee, microsPerCent)
}

// FloridaPrepaidWirelessFee computes the 40-cent emergency-call fee on each retail sale of prepaid
// wireless service.
//
// Law: s. 365.172(8)(f) and (9)(a), Fla. Stat. (2026)
//
// Arguments:
//   - count: Prepaid wireless services sold at retail; each service in one purchase counts. Leave out sales to the state and local governments, and small plans (10 minutes or $5 at most) sold with a phone for one price if you choose not to charge the fee (whole number)
func FloridaPrepaidWirelessFee(count int64) (int64, error) {
	if count < 0 || count > 1_000_000_000 {
		return 0, &RangeError{"FloridaPrepaidWirelessFee", "count", count, 0, 1_000_000_000}
	}
	return floridaPrepaidWirelessFee(count), nil
}

func floridaPrepaidWirelessFee(count int64) int64 {
	return halfUp(count*flPrepaidWirelessFee, microsPerCent)
}

// FloridaDryCleaningTax computes the 2% tax on what a dry-cleaning plant or drop-off shop charges for
// dry-cleaning or laundering. Coin laundry and wash-dry-fold are not taxed.
//
// Law: s. 376.70(1), Fla. Stat. (2026)
//
// Arguments:
//   - charges: Dry-cleaning and laundering charges (cents)
func FloridaDryCleaningTax(charges int64) (int64, error) {
	if charges < 0 || charges > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaDryCleaningTax", "charges", charges, 0, 1_000_000_000_000}
	}
	return floridaDryCleaningTax(charges), nil
}

func floridaDryCleaningTax(charges int64) int64 {
	return halfUp(charges*flDryCleaningRate, rateScale)
}

// floridaLeaseFactor2026 computes the published 2026 factor for a lease of government property with
// the given number of years left, per 100,000.
func floridaLeaseFactor2026(years int64) int64 {
	if years == 1 {
		return flLeaseFactor2026Y1
	}
	if years == 2 {
		return flLeaseFactor2026Y2
	}
	if years == 3 {
		return flLeaseFactor2026Y3
	}
	if years == 4 {
		return flLeaseFactor2026Y4
	}
	if years == 5 {
		return flLeaseFactor2026Y5
	}
	if years == 6 {
		return flLeaseFactor2026Y6
	}
	if years == 7 {
		return flLeaseFactor2026Y7
	}
	if years == 8 {
		return flLeaseFactor2026Y8
	}
	if years == 9 {
		return flLeaseFactor2026Y9
	}
	if years == 10 {
		return flLeaseFactor2026Y10
	}
	if years == 11 {
		return flLeaseFactor2026Y11
	}
	if years == 12 {
		return flLeaseFactor2026Y12
	}
	if years == 13 {
		return flLeaseFactor2026Y13
	}
	if years == 14 {
		return flLeaseFactor2026Y14
	}
	if years == 15 {
		return flLeaseFactor2026Y15
	}
	if years == 16 {
		return flLeaseFactor2026Y16
	}
	if years == 17 {
		return flLeaseFactor2026Y17
	}
	if years == 18 {
		return flLeaseFactor2026Y18
	}
	if years == 19 {
		return flLeaseFactor2026Y19
	}
	if years == 20 {
		return flLeaseFactor2026Y20
	}
	if years == 21 {
		return flLeaseFactor2026Y21
	}
	if years == 22 {
		return flLeaseFactor2026Y22
	}
	if years == 23 {
		return flLeaseFactor2026Y23
	}
	if years == 24 {
		return flLeaseFactor2026Y24
	}
	if years == 25 {
		return flLeaseFactor2026Y25
	}
	if years == 26 {
		return flLeaseFactor2026Y26
	}
	if years == 27 {
		return flLeaseFactor2026Y27
	}
	if years == 28 {
		return flLeaseFactor2026Y28
	}
	if years == 29 {
		return flLeaseFactor2026Y29
	}
	if years == 30 {
		return flLeaseFactor2026Y30
	}
	if years == 31 {
		return flLeaseFactor2026Y31
	}
	if years == 32 {
		return flLeaseFactor2026Y32
	}
	if years == 33 {
		return flLeaseFactor2026Y33
	}
	if years == 34 {
		return flLeaseFactor2026Y34
	}
	if years == 35 {
		return flLeaseFactor2026Y35
	}
	if years == 36 {
		return flLeaseFactor2026Y36
	}
	if years == 37 {
		return flLeaseFactor2026Y37
	}
	if years == 38 {
		return flLeaseFactor2026Y38
	}
	if years == 39 {
		return flLeaseFactor2026Y39
	}
	if years == 40 {
		return flLeaseFactor2026Y40
	}
	if years == 41 {
		return flLeaseFactor2026Y41
	}
	if years == 42 {
		return flLeaseFactor2026Y42
	}
	if years == 43 {
		return flLeaseFactor2026Y43
	}
	if years == 44 {
		return flLeaseFactor2026Y44
	}
	if years == 45 {
		return flLeaseFactor2026Y45
	}
	if years == 46 {
		return flLeaseFactor2026Y46
	}
	if years == 47 {
		return flLeaseFactor2026Y47
	}
	if years == 48 {
		return flLeaseFactor2026Y48
	}
	if years == 49 {
		return flLeaseFactor2026Y49
	}
	if years == 50 {
		return flLeaseFactor2026Y50
	}
	if years == 51 {
		return flLeaseFactor2026Y51
	}
	if years == 52 {
		return flLeaseFactor2026Y52
	}
	if years == 53 {
		return flLeaseFactor2026Y53
	}
	if years == 54 {
		return flLeaseFactor2026Y54
	}
	if years == 55 {
		return flLeaseFactor2026Y55
	}
	if years == 56 {
		return flLeaseFactor2026Y56
	}
	if years == 57 {
		return flLeaseFactor2026Y57
	}
	if years == 58 {
		return flLeaseFactor2026Y58
	}
	if years == 59 {
		return flLeaseFactor2026Y59
	}
	if years == 60 {
		return flLeaseFactor2026Y60
	}
	if years == 61 {
		return flLeaseFactor2026Y61
	}
	if years == 62 {
		return flLeaseFactor2026Y62
	}
	if years == 63 {
		return flLeaseFactor2026Y63
	}
	if years == 64 {
		return flLeaseFactor2026Y64
	}
	if years == 65 {
		return flLeaseFactor2026Y65
	}
	if years == 66 {
		return flLeaseFactor2026Y66
	}
	if years == 67 {
		return flLeaseFactor2026Y67
	}
	if years == 68 {
		return flLeaseFactor2026Y68
	}
	if years == 69 {
		return flLeaseFactor2026Y69
	}
	if years == 70 {
		return flLeaseFactor2026Y70
	}
	if years == 71 {
		return flLeaseFactor2026Y71
	}
	if years == 72 {
		return flLeaseFactor2026Y72
	}
	if years == 73 {
		return flLeaseFactor2026Y73
	}
	if years == 74 {
		return flLeaseFactor2026Y74
	}
	if years == 75 {
		return flLeaseFactor2026Y75
	}
	if years == 76 {
		return flLeaseFactor2026Y76
	}
	if years == 77 {
		return flLeaseFactor2026Y77
	}
	if years == 78 {
		return flLeaseFactor2026Y78
	}
	if years == 79 {
		return flLeaseFactor2026Y79
	}
	if years == 80 {
		return flLeaseFactor2026Y80
	}
	if years == 81 {
		return flLeaseFactor2026Y81
	}
	if years == 82 {
		return flLeaseFactor2026Y82
	}
	if years == 83 {
		return flLeaseFactor2026Y83
	}
	if years == 84 {
		return flLeaseFactor2026Y84
	}
	if years == 85 {
		return flLeaseFactor2026Y85
	}
	if years == 86 {
		return flLeaseFactor2026Y86
	}
	if years == 87 {
		return flLeaseFactor2026Y87
	}
	if years == 88 {
		return flLeaseFactor2026Y88
	}
	if years == 89 {
		return flLeaseFactor2026Y89
	}
	if years == 90 {
		return flLeaseFactor2026Y90
	}
	if years == 91 {
		return flLeaseFactor2026Y91
	}
	if years == 92 {
		return flLeaseFactor2026Y92
	}
	if years == 93 {
		return flLeaseFactor2026Y93
	}
	if years == 94 {
		return flLeaseFactor2026Y94
	}
	if years == 95 {
		return flLeaseFactor2026Y95
	}
	if years == 96 {
		return flLeaseFactor2026Y96
	}
	if years == 97 {
		return flLeaseFactor2026Y97
	}
	if years == 98 {
		return flLeaseFactor2026Y98
	}
	if years == 99 {
		return flLeaseFactor2026Y99
	}
	return flLeaseFactor2026Y100
}

// FloridaLeaseholdValue computes the 2026 taxable value of a tenant's lease of government-owned
// property: yearly rent times the Department of Revenue's factor for the years left on the lease on
// January 1.
//
// Law: Rule 12C-2.010(1)(a), F.A.C.; TIP 26C02-01
//
// Arguments:
//   - yearlyRent: Rent for one year for the government's property alone, without taxes, interest, insurance, repairs, utilities, franchise or concession fees and the tenant's own improvements. For rent that depends on sales, the average of up to five earlier years; for a rent far below the market, the market rent (cents)
//   - years: Years left on January 1, without renewal options; the last, partial year counts as one (whole number)
func FloridaLeaseholdValue(yearlyRent, years int64) (int64, error) {
	if yearlyRent < 0 || yearlyRent > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaLeaseholdValue", "yearlyRent", yearlyRent, 0, 1_000_000_000_000}
	}
	if years < 1 || years > 100 {
		return 0, &RangeError{"FloridaLeaseholdValue", "years", years, 1, 100}
	}
	return floridaLeaseholdValue(yearlyRent, years), nil
}

func floridaLeaseholdValue(yearlyRent, years int64) int64 {
	return halfUp(yearlyRent*floridaLeaseFactor2026(years), rateScale)
}

// FloridaLeaseholdIntangibleTax computes the annual 0.5-mill tax on the value of a business's lease of
// government-owned property, before the early payment discount. In the last year of a lease only the
// months in which it runs count. Nothing is due if the tax is under $60.
//
// Law: Rules 12C-2.005(1), 12C-2.010(1), F.A.C.; TIP 26C02-01; 2026 Florida Tax Handbook
//
// Arguments:
//   - yearlyRent: Rent for one year for the government's property alone, without taxes, interest, insurance, repairs, utilities, franchise or concession fees and the tenant's own improvements. For rent that depends on sales, the average of up to five earlier years; for a rent far below the market, the market rent (cents)
//   - years: Years left on January 1, without renewal options; the last, partial year counts as one (whole number)
//   - months: If the lease ends this year, with 1 year left: the number of months it runs in the year. Otherwise 12 (whole number)
func FloridaLeaseholdIntangibleTax(yearlyRent, years, months int64) (int64, error) {
	if yearlyRent < 0 || yearlyRent > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaLeaseholdIntangibleTax", "yearlyRent", yearlyRent, 0, 1_000_000_000_000}
	}
	if years < 1 || years > 100 {
		return 0, &RangeError{"FloridaLeaseholdIntangibleTax", "years", years, 1, 100}
	}
	if months < 1 || months > 12 {
		return 0, &RangeError{"FloridaLeaseholdIntangibleTax", "months", months, 1, 12}
	}
	return floridaLeaseholdIntangibleTax(yearlyRent, years, months), nil
}

func floridaLeaseholdIntangibleTax(yearlyRent, years, months int64) int64 {
	var taxedMonths int64
	if years == 1 {
		taxedMonths = months
	} else {
		taxedMonths = 12
	}
	tax := halfUp(floridaLeaseholdValue(yearlyRent, years)*taxedMonths*flLeaseholdIntangibleRate, 12*rateScale)
	if flLeaseholdMinimumTax <= tax {
		return tax
	}
	return 0
}

// FloridaLeaseholdTaxPayment computes what to pay for the annual intangible tax on a lease of
// government property: the tax less 4% in January or February, 3% in March, 2% in April, 1% in May and
// nothing in June. The discount is that of the month in which both the return and the payment have
// been made.
//
// Law: Rule 12C-2.005(1)(a)3., F.A.C.
//
// Arguments:
//   - tax: Annual tax before discount (cents)
//   - month: Month of payment; for mail the postmark counts, or without one the date beside the signature or the day of delivery (0 January or February, 1 March, 2 April, 3 May, 4 June)
//   - returnMonth: Month in which the return was filed, counted the same way (0 January or February, 1 March, 2 April, 3 May, 4 June)
func FloridaLeaseholdTaxPayment(tax, month, returnMonth int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaLeaseholdTaxPayment", "tax", tax, 0, 1_000_000_000_000}
	}
	if month < 0 || month > 4 {
		return 0, &RangeError{"FloridaLeaseholdTaxPayment", "month", month, 0, 4}
	}
	if returnMonth < 0 || returnMonth > 4 {
		return 0, &RangeError{"FloridaLeaseholdTaxPayment", "returnMonth", returnMonth, 0, 4}
	}
	return floridaLeaseholdTaxPayment(tax, month, returnMonth), nil
}

func floridaLeaseholdTaxPayment(tax, month, returnMonth int64) int64 {
	later := max(month, returnMonth)
	var discount int64
	if later == 4 {
		discount = 0
	} else {
		if later == 0 {
			discount = flLeaseholdDiscountFebruary
		} else {
			if later == 1 {
				discount = flLeaseholdDiscountMarch
			} else {
				if later == 2 {
					discount = flLeaseholdDiscountApril
				} else {
					discount = flLeaseholdDiscountMay
				}
			}
		}
	}
	return tax - halfUp(tax*discount, rateScale)
}

// FloridaCommunicationsTax computes the state's tax on an ordinary bill for phone, mobile, video or
// satellite service, including the gross receipts tax: 7.44% in general, 2.37% on a landline in a
// private home, 11.44% on satellite. Hotels and other lodging for guests do not count as a home. The
// local tax is separate.
//
// Law: ss. 202.12(1), (3), 202.125, 202.16(3), 203.01(1)(b)2. and 3., Fla. Stat. (2026)
//
// Arguments:
//   - charge: Sales price of one charge, or of all taxed charges on the invoice together, without internet access (cents)
//   - service: Kind of service (0 Most services, 1 Landline phone in a private home, 2 Direct-to-home satellite)
//
// Applies only if:
//   - The customer is neither the US government nor a federal agency and has presented no federal immunity certificate. (Fla. Stat. § 202.125(2))
//   - No Florida government body pays this bill directly to the provider. A reimbursed employee pays personally. (Fla. Stat. § 202.125(3))
//   - No section 501(c)(3) home for the aged, school or religious institution is buying, and no such place of worship is selling. (Fla. Stat. § 202.125(4))
//   - The tax is rounded once, on this charge or on the whole invoice. If the seller rounds item by item, the invoice must show at least the tax on its total (s. 202.16(3)(d), Fla. Stat. (2026))
//   - The customer does not pay the tax directly to the state with a direct-pay permit for calls from other states, for which the yearly tax is limited (s. 202.12(3), Fla. Stat. (2026))
func FloridaCommunicationsTax(charge, service int64) (int64, error) {
	if charge < 0 || charge > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCommunicationsTax", "charge", charge, 0, 1_000_000_000_000}
	}
	if service < 0 || service > 2 {
		return 0, &RangeError{"FloridaCommunicationsTax", "service", service, 0, 2}
	}
	return floridaCommunicationsTax(charge, service), nil
}

func floridaCommunicationsTax(charge, service int64) int64 {
	var unitRate int64
	if service == 0 {
		unitRate = flCstStateRate + flCstGrossReceiptsAdditionalRate + flCstGrossReceiptsRate
	} else {
		if service == 1 {
			unitRate = flCstGrossReceiptsRate
		} else {
			unitRate = flCstSatelliteRate + flCstGrossReceiptsRate
		}
	}
	return halfUp(charge*unitRate, rateScale)
}

// FloridaLocalCommunicationsTax computes the city or county communications services tax on one charge
// or on a whole invoice, always rounded separately from the state tax. Satellite service bears no
// local tax.
//
// Law: ss. 202.19, 202.16(3)(b), Fla. Stat. (2026)
//
// Arguments:
//   - charge: Sales price of one charge, or of all taxed charges on the invoice together, with everything sold together with it that is not itemized or shown separately in the seller's records, such as internet access. For a private line that leaves the area: half of a separately billed segment, or the share of its end points in the area (cents)
//   - localRate: Total local rate per 100,000 for the service address on the date of the bill, from the Department of Revenue's address table (5.72% is 5720). Rates change every January (per 100,000: 1% is 1000)
//
// Applies only if:
//   - The customer is neither the US government nor a federal agency and has presented no federal immunity certificate. (Fla. Stat. § 202.125(2))
//   - No Florida government body pays this bill directly to the provider. A reimbursed employee pays personally. (Fla. Stat. § 202.125(3))
//   - No section 501(c)(3) home for the aged, school or religious institution is buying, and no such place of worship is selling. (Fla. Stat. § 202.125(4))
//   - The tax is rounded once, on this charge or on the whole invoice. If the seller rounds item by item, the invoice must show at least the tax on its total (s. 202.16(3)(d), Fla. Stat. (2026))
func FloridaLocalCommunicationsTax(charge, localRate int64) (int64, error) {
	if charge < 0 || charge > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaLocalCommunicationsTax", "charge", charge, 0, 1_000_000_000_000}
	}
	if localRate < 0 || localRate > 10_000 {
		return 0, &RangeError{"FloridaLocalCommunicationsTax", "localRate", localRate, 0, 10_000}
	}
	return floridaLocalCommunicationsTax(charge, localRate), nil
}

func floridaLocalCommunicationsTax(charge, localRate int64) int64 {
	return halfUp(charge*localRate, rateScale)
}

// FloridaGrossReceiptsTax computes the 2.5% tax a distribution company owes on receipts from
// electricity sold together with its delivery.
//
// Law: s. 203.01(1)(b)1. and (c), Fla. Stat. (2026)
//
// Arguments:
//   - receipts: Gross receipts from utility service to retail customers (cents)
func FloridaGrossReceiptsTax(receipts int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaGrossReceiptsTax", "receipts", receipts, 0, 1_000_000_000_000}
	}
	return floridaGrossReceiptsTax(receipts), nil
}

func floridaGrossReceiptsTax(receipts int64) int64 {
	return halfUp(receipts*flGrossReceiptsRate, rateScale)
}

// FloridaGasIndexTax computes the tax a gas distribution company owes on gas sold or transported to a
// retail customer: cubic feet ÷ 1,000, times the state's index price for the customer class, times
// 2.5%. The price on the bill does not matter.
//
// Law: s. 203.01(1)(e), Fla. Stat. (2026); TIPs 25B06-01 and 26B06-01R
//
// Arguments:
//   - cubicFeet: Cubic feet delivered to final customers, without gas that was documented as sold for resale, as fuel to make electricity, for producing or moving gas or oil, or for another exempt use (in hundredths: 12.5 is 1250)
//   - class: Customer class (0 Residential, 1 Commercial, 2 Industrial)
//   - period: Date of the customer's bill (0 July 2025 to June 2026, 1 July 2026 to June 2027)
func FloridaGasIndexTax(cubicFeet, class, period int64) (int64, error) {
	if cubicFeet < 0 || cubicFeet > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaGasIndexTax", "cubicFeet", cubicFeet, 0, 1_000_000_000_000}
	}
	if class < 0 || class > 2 {
		return 0, &RangeError{"FloridaGasIndexTax", "class", class, 0, 2}
	}
	if period < 0 || period > 1 {
		return 0, &RangeError{"FloridaGasIndexTax", "period", period, 0, 1}
	}
	return floridaGasIndexTax(cubicFeet, class, period), nil
}

func floridaGasIndexTax(cubicFeet, class, period int64) int64 {
	var indexPrice int64
	if period == 0 {
		if class == 0 {
			indexPrice = flGasIndexResidential2025
		} else {
			if class == 1 {
				indexPrice = flGasIndexCommercial2025
			} else {
				indexPrice = flGasIndexIndustrial2025
			}
		}
	} else {
		if class == 0 {
			indexPrice = flGasIndexResidential2026
		} else {
			if class == 1 {
				indexPrice = flGasIndexCommercial2026
			} else {
				indexPrice = flGasIndexIndustrial2026
			}
		}
	}
	return halfUp(cubicFeet*indexPrice*flGrossReceiptsRate, rateScale*flGasIndexCubicFeet)
}

// FloridaFuelTax computes all state and local fuel taxes per gallon: gasoline and gasohol in
// Miami-Dade County, or undyed diesel in any county. The federal tax and the state pollutants tax come
// on top.
//
// Law: ss. 206.41(1), 206.87(1), Fla. Stat. (2026); Department of Revenue fuel tax rate charts for
// 2026 and 2027
//
// Arguments:
//   - hundredthGallons: Taxable gallons times 100, so 12.5 gallons is 1250. For blended diesel, without the gallons on which the tax was already paid (in hundredths: 12.5 is 1250)
//   - fuel: Fuel and calendar year (0 Gasoline 2026, 1 Diesel 2026, 2 Gasoline 2027, 3 Diesel 2027)
func FloridaFuelTax(hundredthGallons, fuel int64) (int64, error) {
	if hundredthGallons < 0 || hundredthGallons > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaFuelTax", "hundredthGallons", hundredthGallons, 0, 1_000_000_000_000}
	}
	if fuel < 0 || fuel > 3 {
		return 0, &RangeError{"FloridaFuelTax", "fuel", fuel, 0, 3}
	}
	return floridaFuelTax(hundredthGallons, fuel), nil
}

func floridaFuelTax(hundredthGallons, fuel int64) int64 {
	var unitRate int64
	if fuel == 0 {
		unitRate = flGasolineExcise2026 + flGasolineSalesTax2026 + flGasolineInspection2026 + flGasolineNinthCent2026 + flGasolineLocalOption2026 + flGasolineAdditionalLocal2026 + flGasolineScets2026
	} else {
		if fuel == 1 {
			unitRate = flDieselExcise2026 + flDieselSalesTax2026 + flDieselNinthCent2026 + flDieselLocalOption2026 + flDieselScets2026
		} else {
			if fuel == 2 {
				unitRate = flGasolineExcise2027 + flGasolineSalesTax2027 + flGasolineInspection2027 + flGasolineNinthCent2027 + flGasolineLocalOption2027 + flGasolineAdditionalLocal2027 + flGasolineScets2027
			} else {
				unitRate = flDieselExcise2027 + flDieselSalesTax2027 + flDieselNinthCent2027 + flDieselLocalOption2027 + flDieselScets2027
			}
		}
	}
	return halfUp(hundredthGallons*unitRate, microsPerCentHundredths)
}

// FloridaSurplusLinesTax computes the 4.94% tax the insured pays on insurance bought from a surplus
// lines (non-admitted) insurer.
//
// Law: s. 626.932(1), Fla. Stat. (2026)
//
// Arguments:
//   - premium: Gross premium for the whole policy, including assessments and policy, membership, survey, inspection or service charges for the insurance, but not the service fee of the Surplus Lines Service Office (cents)
func FloridaSurplusLinesTax(premium int64) (int64, error) {
	if premium < 0 || premium > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSurplusLinesTax", "premium", premium, 0, 1_000_000_000_000}
	}
	return floridaSurplusLinesTax(premium), nil
}

func floridaSurplusLinesTax(premium int64) int64 {
	return halfUp(premium*flSurplusLinesRate, rateScale)
}

// FloridaSurplusLinesServiceFee computes the service fee on a surplus lines policy, at the rate set by
// the insurance regulator. A rate above the statutory maximum of 0.3% is cut to the maximum.
//
// Law: s. 626.921(3)(f), Fla. Stat. (2026)
//
// Arguments:
//   - premium: Gross premium for the whole policy, including assessments and policy, membership, survey, inspection or service charges for the insurance, but not the service fee of the Surplus Lines Service Office (cents)
//   - feeRate: Fee rate per 100,000 shown on the policy (0.06% is 60) (per 100,000: 1% is 1000)
func FloridaSurplusLinesServiceFee(premium, feeRate int64) (int64, error) {
	if premium < 0 || premium > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSurplusLinesServiceFee", "premium", premium, 0, 1_000_000_000_000}
	}
	if feeRate < 0 || feeRate > 5_000 {
		return 0, &RangeError{"FloridaSurplusLinesServiceFee", "feeRate", feeRate, 0, 5_000}
	}
	return floridaSurplusLinesServiceFee(premium, feeRate), nil
}

func floridaSurplusLinesServiceFee(premium, feeRate int64) int64 {
	return halfUp(premium*min(feeRate, flSurplusLinesFeeMaximum), rateScale)
}

// FloridaDailyInterestFactor computes the daily interest factor the Department of Revenue publishes
// for a yearly rate: rate ÷ days in the year, to nine decimal places (0.000301370 is 301370).
//
// Law: Rule 12-3.0015(3), F.A.C.
//
// Arguments:
//   - annualRate: Yearly rate per 100,000 (11% is 11000) (per 100,000: 1% is 1000)
//   - daysInYear: 365, or 366 in a leap year (whole number)
func FloridaDailyInterestFactor(annualRate, daysInYear int64) (int64, error) {
	if annualRate < 0 || annualRate > 18_000 {
		return 0, &RangeError{"FloridaDailyInterestFactor", "annualRate", annualRate, 0, 18_000}
	}
	if daysInYear < 365 || daysInYear > 366 {
		return 0, &RangeError{"FloridaDailyInterestFactor", "daysInYear", daysInYear, 365, 366}
	}
	return floridaDailyInterestFactor(annualRate, daysInYear), nil
}

func floridaDailyInterestFactor(annualRate, daysInYear int64) int64 {
	return halfUp(annualRate*flNineDecimals, rateScale*daysInYear)
}

// FloridaInterest computes interest the Department of Revenue charges on late tax within one rate
// period: tax times days late times the daily factor, to the nearest cent. For reemployment, calculate
// each calendar month separately with its 1% ceiling. Split other debts at rate changes.
//
// Law: s. 213.235, Fla. Stat. (2026); Rule 12-3.0015, F.A.C.; TIP 26ADM-06
//
// Arguments:
//   - tax: Tax paid late (at most $100 million) (cents)
//   - days: Days late inside the period: from the day after the late-after date to the day of payment, both included. If the Department sent a bill and it is paid within 30 days of its date, count only to the date of the bill (whole number)
//   - period: When those days fall (0 January to December 2025, 1 January to June 2026, 2 July to December 2026, 3 January to June 2027)
//   - taxKind: Tax on the late return or notice (0 Sales or use, 1 Reemployment, 2 Documentary stamp, 3 Fuel, 4 Other tax or fee listed in TIP 26ADM-06)
func FloridaInterest(tax, days, period, taxKind int64) (int64, error) {
	if tax < 0 || tax > 10_000_000_000 {
		return 0, &RangeError{"FloridaInterest", "tax", tax, 0, 10_000_000_000}
	}
	if days < 0 || days > 366 {
		return 0, &RangeError{"FloridaInterest", "days", days, 0, 366}
	}
	if period < 0 || period > 3 {
		return 0, &RangeError{"FloridaInterest", "period", period, 0, 3}
	}
	if taxKind < 0 || taxKind > 4 {
		return 0, &RangeError{"FloridaInterest", "taxKind", taxKind, 0, 4}
	}
	return floridaInterest(tax, days, period, taxKind), nil
}

func floridaInterest(tax, days, period, taxKind int64) int64 {
	var annualRate int64
	if period == 0 {
		annualRate = flInterestRate2025
	} else {
		if period == 1 {
			annualRate = flInterestRate2026H1
		} else {
			if period == 2 {
				annualRate = flInterestRate2026H2
			} else {
				annualRate = flInterestRate2027H1
			}
		}
	}
	factor := days * floridaDailyInterestFactor(annualRate, flInterestYearDays)
	var limited int64
	if taxKind == 1 {
		limited = min(factor, flReemploymentMonthlyCap*flNineDecimals/rateScale)
	} else {
		limited = factor
	}
	return halfUp(tax*limited, flNineDecimals)
}

// FloridaCollectionFee computes the fee added when a tax bill is still unpaid 90 days after the first
// notice: 10% of the tax, penalty and interest still owed, at least $10.
//
// Law: s. 213.24(3), Fla. Stat. (2026)
//
// Arguments:
//   - unpaid: Tax, penalty and interest of one unpaid return, payment or audit result, as still unpaid after 90 days; each one has its own fee (cents)
func FloridaCollectionFee(unpaid int64) (int64, error) {
	if unpaid < 0 || unpaid > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCollectionFee", "unpaid", unpaid, 0, 1_000_000_000_000}
	}
	return floridaCollectionFee(unpaid), nil
}

func floridaCollectionFee(unpaid int64) int64 {
	return max(flCollectionFeeMinimum, halfUp(unpaid*flCollectionFeeRate, rateScale))
}

// FloridaCorporateInstallment computes one of the equal instalments of estimated Florida corporate
// income tax: four if the company could expect to owe more than $2,500 in the first three months of
// its tax year, three if first in month 4 or 5, two if first in month 6 to 8, and one if later. Zero
// if the estimate is $2,500 or less, and for an instalment that does not exist. Odd cents are spread
// so that the instalments add up to the estimate.
//
// Law: ss. 220.24(1), 220.241(1), 220.33(1) to (4), Fla. Stat. (2026)
//
// Arguments:
//   - estimate: Estimated Florida tax for the year (cents)
//   - number: Which instalment, 1 to 4 (whole number)
//   - firstExpected: Month of the tax year in which the company could first expect to owe more than $2,500 (0 Month 1 to 3, 1 Month 4 or 5, 2 Month 6 to 8, 3 Month 9 to 11)
//
// Applies only if:
//   - The company has not changed its declaration of estimated tax during the year (s. 220.33(6), Fla. Stat. (2026))
//   - The tax year has 12 months (s. 220.33(8), Fla. Stat. (2026))
func FloridaCorporateInstallment(estimate, number, firstExpected int64) (int64, error) {
	if estimate < 0 || estimate > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateInstallment", "estimate", estimate, 0, 1_000_000_000_000}
	}
	if number < 1 || number > 4 {
		return 0, &RangeError{"FloridaCorporateInstallment", "number", number, 1, 4}
	}
	if firstExpected < 0 || firstExpected > 3 {
		return 0, &RangeError{"FloridaCorporateInstallment", "firstExpected", firstExpected, 0, 3}
	}
	return floridaCorporateInstallment(estimate, number, firstExpected), nil
}

func floridaCorporateInstallment(estimate, number, firstExpected int64) int64 {
	var parts int64
	if firstExpected == 0 {
		parts = flEstimatedTaxInstallments
	} else {
		if firstExpected == 1 {
			parts = flEstimatedTaxInstallmentsMonth4
		} else {
			if firstExpected == 2 {
				parts = flEstimatedTaxInstallmentsMonth6
			} else {
				parts = 1
			}
		}
	}
	if estimate <= flEstimatedTaxThreshold {
		return 0
	}
	if number <= parts {
		return halfUp(estimate*number, parts) - halfUp(estimate*(number-1), parts)
	}
	return 0
}

// FloridaCorporateUnderpayment computes how much one instalment fell short: an equal part of 90% of
// the tax for the year, less what was paid by the due date. The parts are four, three, two or one,
// depending on when the company could first expect to owe more than $2,500.
//
// Law: s. 220.34(2)(b), Fla. Stat. (2026)
//
// Arguments:
//   - finalTax: Tax for the year after credits: as shown on the return, or the tax actually owed if no return was filed (cents)
//   - paid: Paid on time for this instalment, with any overpayment carried forward. If the last day of June is a Saturday or Sunday, a June instalment is on time only by the last Friday (cents)
//   - firstExpected: Month of the tax year in which the company could first expect to owe more than $2,500 (0 Month 1 to 3, 1 Month 4 or 5, 2 Month 6 to 8, 3 Month 9 to 11)
func FloridaCorporateUnderpayment(finalTax, paid, firstExpected int64) (int64, error) {
	if finalTax < 0 || finalTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateUnderpayment", "finalTax", finalTax, 0, 1_000_000_000_000}
	}
	if paid < 0 || paid > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateUnderpayment", "paid", paid, 0, 1_000_000_000_000}
	}
	if firstExpected < 0 || firstExpected > 3 {
		return 0, &RangeError{"FloridaCorporateUnderpayment", "firstExpected", firstExpected, 0, 3}
	}
	return floridaCorporateUnderpayment(finalTax, paid, firstExpected), nil
}

func floridaCorporateUnderpayment(finalTax, paid, firstExpected int64) int64 {
	var parts int64
	if firstExpected == 0 {
		parts = flEstimatedTaxInstallments
	} else {
		if firstExpected == 1 {
			parts = flEstimatedTaxInstallmentsMonth4
		} else {
			if firstExpected == 2 {
				parts = flEstimatedTaxInstallmentsMonth6
			} else {
				parts = 1
			}
		}
	}
	return max(0, halfUp(finalTax*flEstimatedTaxRequiredShare, parts*rateScale)-paid)
}

// FloridaEstimatedTaxPenalty computes the penalty on an underpaid instalment of Florida corporate
// income tax: 12% a year for the days it was short. Interest comes on top.
//
// Law: s. 220.34(2)(a), Fla. Stat. (2026)
//
// Arguments:
//   - underpayment: Amount underpaid during these days. A later payment first covers its own instalment; only the rest of it reduces this amount, and then the days before and after it are calculated separately (cents)
//   - days: Days from the instalment date to payment or to the 1st day of the 5th month after the year, whichever is earlier. For a year that ends on June 30 and began before 2026, it is the 4th month (whole number)
func FloridaEstimatedTaxPenalty(underpayment, days int64) (int64, error) {
	if underpayment < 0 || underpayment > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaEstimatedTaxPenalty", "underpayment", underpayment, 0, 1_000_000_000_000}
	}
	if days < 0 || days > 500 {
		return 0, &RangeError{"FloridaEstimatedTaxPenalty", "days", days, 0, 500}
	}
	return floridaEstimatedTaxPenalty(underpayment, days), nil
}

func floridaEstimatedTaxPenalty(underpayment, days int64) int64 {
	return halfUp(underpayment*days*flEstimatedTaxPenaltyRate, rateScale*flInterestYearDays)
}

// FloridaEstimatedTaxInterest computes interest for one rate period on an underpaid instalment.
// Multiply by days in the period and the published daily factor. Calculate each period separately.
//
// Law: s. 220.807, Fla. Stat. (2026), Rules 12C-1.034(9)(i), 12C-1.343(5)–(6), TIP 26ADM-06
//
// Arguments:
//   - underpayment: Amount underpaid during these days. A later payment first covers its own instalment; only the rest of it reduces this amount, and then the days before and after it are calculated separately (cents)
//   - days: Days from the instalment date to payment or to the 1st day of the 5th month after the year, whichever is earlier. For a year that ends on June 30 and began before 2026, it is the 4th month (whole number)
//   - period: When the days of underpayment fall (0 January to December 2025, 1 January to June 2026, 2 July to December 2026, 3 January to June 2027)
func FloridaEstimatedTaxInterest(underpayment, days, period int64) (int64, error) {
	if underpayment < 0 || underpayment > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaEstimatedTaxInterest", "underpayment", underpayment, 0, 1_000_000_000_000}
	}
	if days < 0 || days > 500 {
		return 0, &RangeError{"FloridaEstimatedTaxInterest", "days", days, 0, 500}
	}
	if period < 0 || period > 3 {
		return 0, &RangeError{"FloridaEstimatedTaxInterest", "period", period, 0, 3}
	}
	return floridaEstimatedTaxInterest(underpayment, days, period), nil
}

func floridaEstimatedTaxInterest(underpayment, days, period int64) int64 {
	var annualRate int64
	if period == 0 {
		annualRate = flInterestRate2025
	} else {
		if period == 1 {
			annualRate = flInterestRate2026H1
		} else {
			if period == 2 {
				annualRate = flInterestRate2026H2
			} else {
				annualRate = flInterestRate2027H1
			}
		}
	}
	factor := floridaDailyInterestFactor(annualRate, flInterestYearDays)
	amountDays := underpayment * days
	blocks := amountDays / flNineDecimals
	return blocks*factor + halfUp(min(flNineDecimals-1, max(0, amountDays-blocks*flNineDecimals))*factor, flNineDecimals)
}

// FloridaCorporateLatePenaltyOnTax computes the penalty for a late Florida corporate return on which
// tax is due: 10% of the unpaid tax for each month or part of a month, at most 50%.
//
// Law: s. 220.801(1), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Tax due with the return, less payments made by the original due date and less credits that could be claimed on the date the return was due; 0 if none is left (cents)
//   - months: Months late, counting a started month as a whole one (whole number)
func FloridaCorporateLatePenaltyOnTax(tax, months int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateLatePenaltyOnTax", "tax", tax, 0, 1_000_000_000_000}
	}
	if months < 0 || months > 1_200 {
		return 0, &RangeError{"FloridaCorporateLatePenaltyOnTax", "months", months, 0, 1_200}
	}
	return floridaCorporateLatePenaltyOnTax(tax, months), nil
}

func floridaCorporateLatePenaltyOnTax(tax, months int64) int64 {
	return halfUp(tax*min(months*flCorporateLateRate, flCorporateLateCeiling), rateScale)
}

// FloridaCorporateLatePenalty computes the penalty for filing a Florida corporate income tax return
// late: 10% of the unpaid tax per started month up to 50%, or, if no tax is due, $50 per started month
// up to $300.
//
// Law: s. 220.801(1)-(3), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Tax due with the return, less payments made by the original due date and less credits that could be claimed on the date the return was due; 0 if none is left (cents)
//   - months: Months late, counting a started month as a whole one (whole number)
func FloridaCorporateLatePenalty(tax, months int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if months < 0 || months > 1_200 {
		return 0, &RangeError{"FloridaCorporateLatePenalty", "months", months, 0, 1_200}
	}
	return floridaCorporateLatePenalty(tax, months), nil
}

func floridaCorporateLatePenalty(tax, months int64) int64 {
	if tax == 0 {
		return min(months*flCorporateNoTaxLateMonthly, flCorporateNoTaxLateCeiling)
	}
	return floridaCorporateLatePenaltyOnTax(tax, months)
}

// FloridaReemploymentLatePenalty computes the penalty for a late quarterly reemployment tax report:
// $25 for each 30 days or part of 30 days, whatever the tax. Interest on unpaid tax is separate.
//
// Law: s. 443.141(1)(b)1., Fla. Stat. (2026)
//
// Arguments:
//   - days: Days from the due date to the day the report was filed. If it is still missing when the state issues its final assessment, count to that day; filing it later adds the rest (whole number)
func FloridaReemploymentLatePenalty(days int64) (int64, error) {
	if days < 0 || days > 36_500 {
		return 0, &RangeError{"FloridaReemploymentLatePenalty", "days", days, 0, 36_500}
	}
	return floridaReemploymentLatePenalty(days), nil
}

func floridaReemploymentLatePenalty(days int64) int64 {
	return ceilDiv(days, flReemploymentLateDays) * flReemploymentLateAmount
}

// FloridaLeasedWorkerReemploymentTax computes the reemployment tax an employee leasing company owes on
// one paycheck of a leased worker: at its own rate, or at the client's rate if it made the one-time
// election to report by client.
//
// Law: ss. 443.1216(1)(a)2., 443.1217(2), 443.131, Fla. Stat. (2026)
//
// Arguments:
//   - wages: Wages in this paycheck, without payments that the law leaves out, such as workers' compensation and some insurance, sickness and death benefits (cents)
//   - ytdWages: Such wages already paid to this worker this year by the same reporting employer or its predecessor (cents)
//   - ownRate: The leasing company's own rate per 100,000 (per 100,000: 1% is 1000)
//   - clientRate: The client's rate per 100,000; 2700 for a client without history (per 100,000: 1% is 1000)
//   - method: Reporting method (0 Leasing company's rate, 1 Client method)
func FloridaLeasedWorkerReemploymentTax(wages, ytdWages, ownRate, clientRate, method int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"FloridaLeasedWorkerReemploymentTax", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaLeasedWorkerReemploymentTax", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	if ownRate < 100 || ownRate > 6_400 {
		return 0, &RangeError{"FloridaLeasedWorkerReemploymentTax", "ownRate", ownRate, 100, 6_400}
	}
	if clientRate < 100 || clientRate > 6_400 {
		return 0, &RangeError{"FloridaLeasedWorkerReemploymentTax", "clientRate", clientRate, 100, 6_400}
	}
	if method < 0 || method > 1 {
		return 0, &RangeError{"FloridaLeasedWorkerReemploymentTax", "method", method, 0, 1}
	}
	return floridaLeasedWorkerReemploymentTax(wages, ytdWages, ownRate, clientRate, method), nil
}

func floridaLeasedWorkerReemploymentTax(wages, ytdWages, ownRate, clientRate, method int64) int64 {
	var rate int64
	if method == 0 {
		rate = ownRate
	} else {
		rate = clientRate
	}
	return floridaReemploymentTax(wages, ytdWages, rate)
}

// FloridaStampTaxLatePenalty computes the penalty on documentary stamp tax paid late: 10% for each 30
// days or part of 30 days, at most 50%, and at least $10 only for a late required return. Interest is
// separate.
//
// Law: s. 201.17(2)(b), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Tax not paid on time (cents)
//   - days: Days late (whole number)
//   - lateReturn: Was a required stamp tax return late or still missing after its due date? (0 No, 1 Yes)
func FloridaStampTaxLatePenalty(tax, days, lateReturn int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaStampTaxLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if days < 0 || days > 36_500 {
		return 0, &RangeError{"FloridaStampTaxLatePenalty", "days", days, 0, 36_500}
	}
	if lateReturn < 0 || lateReturn > 1 {
		return 0, &RangeError{"FloridaStampTaxLatePenalty", "lateReturn", lateReturn, 0, 1}
	}
	return floridaStampTaxLatePenalty(tax, days, lateReturn), nil
}

func floridaStampTaxLatePenalty(tax, days, lateReturn int64) int64 {
	if days <= 0 {
		return 0
	}
	var minimum int64
	if lateReturn == 1 {
		minimum = flStampLateMinimum
	} else {
		minimum = 0
	}
	return max(minimum, halfUp(tax*min(ceilDiv(days, max(1, flStampLateDays))*flStampLateRate, flStampLateCeiling), rateScale))
}

// FloridaGrossReceiptsLatePenalty computes the penalty on utility gross receipts tax reported and paid
// late: 10% for each 30 days or part of 30 days, at most 50%, and at least $10.
//
// Law: s. 203.01(2)(a), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Tax not paid on time (cents)
//   - days: Days late (whole number)
func FloridaGrossReceiptsLatePenalty(tax, days int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaGrossReceiptsLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if days < 0 || days > 36_500 {
		return 0, &RangeError{"FloridaGrossReceiptsLatePenalty", "days", days, 0, 36_500}
	}
	return floridaGrossReceiptsLatePenalty(tax, days), nil
}

func floridaGrossReceiptsLatePenalty(tax, days int64) int64 {
	if days <= 0 {
		return 0
	}
	return max(flGrossReceiptsLateMinimum, halfUp(tax*min(ceilDiv(days, max(1, flGrossReceiptsLateDays))*flGrossReceiptsLateRate, flGrossReceiptsLateCeiling), rateScale))
}

// FloridaPropertyLevy computes the property tax one taxing authority levies on one property: taxable
// value times its millage rate (tax per $1,000 of value), to the nearest cent. A tax bill is the sum
// over all authorities.
//
// Law: s. 192.001(6), Fla. Stat. (2026)
//
// Arguments:
//   - taxableValue: Assessed value for this authority less the exemptions that apply to it (cents)
//   - millage: Millage in ten-thousandths of a mill (4.5740 mills is 45740) (ten-thousandths of a mill)
func FloridaPropertyLevy(taxableValue, millage int64) (int64, error) {
	if taxableValue < 0 || taxableValue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPropertyLevy", "taxableValue", taxableValue, 0, 1_000_000_000_000}
	}
	if millage < 0 || millage > 1_000_000 {
		return 0, &RangeError{"FloridaPropertyLevy", "millage", millage, 0, 1_000_000}
	}
	return floridaPropertyLevy(taxableValue, millage), nil
}

func floridaPropertyLevy(taxableValue, millage int64) int64 {
	return halfUp(taxableValue*millage, flMillageScale)
}

// FloridaNonHomesteadAssessedValue computes the assessed value, for all levies except school levies,
// of real property that is not a homestead: market value, but at most last year's assessed value plus
// 10% (2026 roll) or 5% (2027 roll), plus the full value of what was added. After a change of
// ownership or, for larger and commercial property, a major improvement it is the market value.
//
// Law: ss. 193.1554, 193.1555, Fla. Stat. (2026); art. VII, s. 4(g) and (h), Fla. Const. (as amended
// November 3, 2026)
//
// Arguments:
//   - justValue: Just (market) value on January 1 (cents)
//   - priorAssessed: Last year's assessed value for non-school levies, less the part for anything removed or destroyed since (cents)
//   - roll: Tax roll (0 2026, 1 2027)
//   - added: Market value of additions and improvements completed last year, and of the gain from splitting or joining parcels. Leave out rebuilding after a disaster within the size limit of the law (cents)
//   - reset: Since the last assessment at market value, was there a sale, foreclosure, transfer of title or control, or a transfer of more than 50% of the owning entity in total across all years? Also yes for a completed improvement raising the value of commercial property or ten or more homes by at least 25%. Title corrections, legal-to-equitable transfers and public exchange trading outside a merger or acquisition do not count. Neither do spousal transfers of property with up to nine homes. (0 No, 1 Yes)
func FloridaNonHomesteadAssessedValue(justValue, priorAssessed, roll, added, reset int64) (int64, error) {
	if justValue < 0 || justValue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaNonHomesteadAssessedValue", "justValue", justValue, 0, 1_000_000_000_000}
	}
	if priorAssessed < 0 || priorAssessed > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaNonHomesteadAssessedValue", "priorAssessed", priorAssessed, 0, 1_000_000_000_000}
	}
	if roll < 0 || roll > 1 {
		return 0, &RangeError{"FloridaNonHomesteadAssessedValue", "roll", roll, 0, 1}
	}
	if added < 0 || added > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaNonHomesteadAssessedValue", "added", added, 0, 1_000_000_000_000}
	}
	if reset < 0 || reset > 1 {
		return 0, &RangeError{"FloridaNonHomesteadAssessedValue", "reset", reset, 0, 1}
	}
	return floridaNonHomesteadAssessedValue(justValue, priorAssessed, roll, added, reset), nil
}

func floridaNonHomesteadAssessedValue(justValue, priorAssessed, roll, added, reset int64) int64 {
	var cap int64
	if roll == 0 {
		cap = flNonHomesteadCap2026
	} else {
		cap = flNonHomesteadCap2027
	}
	if reset == 1 {
		return justValue
	}
	return min(justValue, priorAssessed+halfUp(priorAssessed*cap, rateScale)+added)
}

// FloridaTangiblePropertyTax computes the property tax one authority levies on the business equipment
// at one site, after the $25,000 exemption if the return was filed on time or waived.
//
// Law: ss. 192.001(6), 196.183(1), Fla. Stat. (2026)
//
// Arguments:
//   - assessedValue: Value set by the property appraiser for one owner's equipment at the site; separate owners who file separate returns are calculated separately (cents)
//   - millage: Millage in ten-thousandths of a mill (ten-thousandths of a mill)
//   - exempt: Was this year's return filed on time, or did it not have to be filed because an earlier return claimed the exemption and the value has stayed at $25,000 or less, or because the appraiser waived it? (0 No, 1 Yes)
func FloridaTangiblePropertyTax(assessedValue, millage, exempt int64) (int64, error) {
	if assessedValue < 0 || assessedValue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaTangiblePropertyTax", "assessedValue", assessedValue, 0, 1_000_000_000_000}
	}
	if millage < 0 || millage > 1_000_000 {
		return 0, &RangeError{"FloridaTangiblePropertyTax", "millage", millage, 0, 1_000_000}
	}
	if exempt < 0 || exempt > 1 {
		return 0, &RangeError{"FloridaTangiblePropertyTax", "exempt", exempt, 0, 1}
	}
	return floridaTangiblePropertyTax(assessedValue, millage, exempt), nil
}

func floridaTangiblePropertyTax(assessedValue, millage, exempt int64) int64 {
	var taxable int64
	if exempt == 1 {
		taxable = floridaTangibleTaxableValue(assessedValue)
	} else {
		taxable = assessedValue
	}
	return floridaPropertyLevy(taxable, millage)
}

// FloridaTangibleNoReturnPenalty computes the penalty for filing no tangible personal property return
// for a year: 25% of that year's tax.
//
// Law: s. 193.072(1)(a), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Total property tax on the equipment for the year, with penalties and interest already charged on it (cents)
func FloridaTangibleNoReturnPenalty(tax int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaTangibleNoReturnPenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	return floridaTangibleNoReturnPenalty(tax), nil
}

func floridaTangibleNoReturnPenalty(tax int64) int64 {
	return halfUp(tax*flTangibleNoReturnRate, rateScale)
}

// FloridaTangibleLatePenalty computes the penalty for filing a tangible personal property return late:
// 5% of the year's tax for each month or part of a month, at most 25%.
//
// Law: s. 193.072(1)(b), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Total property tax on the equipment for the year, with penalties and interest already charged on it (cents)
//   - months: Months late, counting a started month as a whole one (whole number)
func FloridaTangibleLatePenalty(tax, months int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaTangibleLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if months < 0 || months > 1_200 {
		return 0, &RangeError{"FloridaTangibleLatePenalty", "months", months, 0, 1_200}
	}
	return floridaTangibleLatePenalty(tax, months), nil
}

func floridaTangibleLatePenalty(tax, months int64) int64 {
	return halfUp(tax*min(months*flTangibleLateRate, flTangibleLateCeiling), rateScale)
}

// FloridaTangibleOmittedPenalty computes the penalty for leaving property off a tangible personal
// property return: 15% of the tax on what was left off.
//
// Law: s. 193.072(1)(c), Fla. Stat. (2026)
//
// Arguments:
//   - tax: Tax on the omitted property (cents)
func FloridaTangibleOmittedPenalty(tax int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaTangibleOmittedPenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	return floridaTangibleOmittedPenalty(tax), nil
}

func floridaTangibleOmittedPenalty(tax int64) int64 {
	return halfUp(tax*flTangibleOmittedRate, rateScale)
}

// FloridaPropertyDiscountRate computes the discount rate for paying a property tax bill on a given day
// before delinquency: 4% in November or within 30 days of the notice, then 3% in December, 2% in
// January, 1% in February and none in March. A period that ends on a weekend or holiday runs to the
// next working day for payment at the office. For a February of 28 days.
//
// Law: s. 197.162(1), Fla. Stat. (2026); Rule 12D-13.002(4), F.A.C.
//
// Arguments:
//   - noticeDay: Day the tax notice was sent, counted from November 1 as day 1 (use 1 for an earlier day). After a decision of the value adjustment board, the day the corrected notice was sent (whole number)
//   - payDay: Day of payment, counted the same way: December 1 is 31, January 1 is 62, February 1 is 93, March 1 is 121, March 31 is 151. For mail the postmark counts, online the day of submission. If you asked for a correction of the notice and pay within 30 days after the corrected one, the day you asked (whole number)
//   - daysClosed: If the last day of a discount period was a Saturday, Sunday or legal holiday and you pay at the collector's office on the next working day: the days from that last day to the payment. Otherwise 0 (whole number)
func FloridaPropertyDiscountRate(noticeDay, payDay, daysClosed int64) (int64, error) {
	if noticeDay < 1 || noticeDay > 121 {
		return 0, &RangeError{"FloridaPropertyDiscountRate", "noticeDay", noticeDay, 1, 121}
	}
	if payDay < 1 || payDay > 156 {
		return 0, &RangeError{"FloridaPropertyDiscountRate", "payDay", payDay, 1, 156}
	}
	if daysClosed < 0 || daysClosed > 5 {
		return 0, &RangeError{"FloridaPropertyDiscountRate", "daysClosed", daysClosed, 0, 5}
	}
	return floridaPropertyDiscountRate(noticeDay, payDay, daysClosed), nil
}

func floridaPropertyDiscountRate(noticeDay, payDay, daysClosed int64) int64 {
	day := payDay - daysClosed
	if day <= max(30, noticeDay+(flPropertyDiscountNoticeDays-1)) {
		return flPropertyDiscountNovember
	}
	if day <= 61 {
		return flPropertyDiscountDecember
	}
	if day <= 92 {
		return flPropertyDiscountJanuary
	}
	if day <= 120 {
		return flPropertyDiscountFebruary
	}
	return flPropertyDiscountMarch
}

// FloridaPropertyTaxPayment computes what to pay on a property tax bill on a given day from November
// to March: the tax less the discount for that day, the discount being rounded to the nearest cent.
//
// Law: s. 197.162(1), Fla. Stat. (2026); Rule 12D-13.002(4), F.A.C.
//
// Arguments:
//   - tax: Total of the tax notice (cents)
//   - noticeDay: Day the tax notice was sent, counted from November 1 as day 1 (use 1 for an earlier day). After a decision of the value adjustment board, the day the corrected notice was sent (whole number)
//   - payDay: Day of payment, counted the same way: December 1 is 31, January 1 is 62, February 1 is 93, March 1 is 121, March 31 is 151. For mail the postmark counts, online the day of submission. If you asked for a correction of the notice and pay within 30 days after the corrected one, the day you asked (whole number)
//   - daysClosed: If the last day of a discount period was a Saturday, Sunday or legal holiday and you pay at the collector's office on the next working day: the days from that last day to the payment. Otherwise 0 (whole number)
func FloridaPropertyTaxPayment(tax, noticeDay, payDay, daysClosed int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPropertyTaxPayment", "tax", tax, 0, 1_000_000_000_000}
	}
	if noticeDay < 1 || noticeDay > 121 {
		return 0, &RangeError{"FloridaPropertyTaxPayment", "noticeDay", noticeDay, 1, 121}
	}
	if payDay < 1 || payDay > 156 {
		return 0, &RangeError{"FloridaPropertyTaxPayment", "payDay", payDay, 1, 156}
	}
	if daysClosed < 0 || daysClosed > 5 {
		return 0, &RangeError{"FloridaPropertyTaxPayment", "daysClosed", daysClosed, 0, 5}
	}
	return floridaPropertyTaxPayment(tax, noticeDay, payDay, daysClosed), nil
}

func floridaPropertyTaxPayment(tax, noticeDay, payDay, daysClosed int64) int64 {
	return tax - halfUp(tax*floridaPropertyDiscountRate(noticeDay, payDay, daysClosed), rateScale)
}

// FloridaPropertyInstallment computes one payment of the property tax instalment plan: a quarter of
// last year's tax less 6% in June and 4.5% in September; a quarter plus half of the change in tax,
// less 3% in December and without discount in March, plus instalments missed before.
//
// Law: s. 197.222(1), Fla. Stat. (2026)
//
// Arguments:
//   - priorTax: Actual tax on the property last year (cents)
//   - actualTax: Actual tax this year, known from November (use last year's for payments 1 and 2) (cents)
//   - number: 1 for June 30, 2 for September 30, 3 for December 31, 4 for March 31. If that day is a Saturday, Sunday or legal holiday, payment at the office on the next working day is on time (whole number)
//   - arrears: Earlier instalments that were not paid, each at its full amount without discount; 0 if none (cents)
func FloridaPropertyInstallment(priorTax, actualTax, number, arrears int64) (int64, error) {
	if priorTax < 0 || priorTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPropertyInstallment", "priorTax", priorTax, 0, 1_000_000_000_000}
	}
	if actualTax < 0 || actualTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPropertyInstallment", "actualTax", actualTax, 0, 1_000_000_000_000}
	}
	if number < 1 || number > 4 {
		return 0, &RangeError{"FloridaPropertyInstallment", "number", number, 1, 4}
	}
	if arrears < 0 || arrears > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPropertyInstallment", "arrears", arrears, 0, 1_000_000_000_000}
	}
	return floridaPropertyInstallment(priorTax, actualTax, number, arrears), nil
}

func floridaPropertyInstallment(priorTax, actualTax, number, arrears int64) int64 {
	var current int64
	if number == 1 {
		current = halfUp(priorTax*(rateScale-flInstallmentDiscountJune), 4*rateScale)
	} else {
		if number == 2 {
			current = halfUp(priorTax*(rateScale-flInstallmentDiscountSeptember), 4*rateScale)
		} else {
			if number == 3 {
				current = halfUp(max(0, 2*actualTax-priorTax)*(rateScale-flInstallmentDiscountDecember), 4*rateScale)
			} else {
				current = halfUp(max(0, 2*actualTax-priorTax), 4)
			}
		}
	}
	return arrears + current
}

// FloridaPropertyDelinquencyInterest computes interest on delinquent property tax at 18% a year.
// Before a certificate sale, the minimum for delinquent real property is 3%. A timely postmark or
// electronic submission counts even if payment arrives later.
//
// Law: ss. 197.162(4), 197.172, 197.333, 197.402(3), Fla. Stat. (2026) and Rule 12D-13.002, F.A.C.
//
// Arguments:
//   - tax: Unpaid property tax (cents)
//   - months: Calendar months of delinquency. Enter 0 for payment through the last interest-free day, including any extension for office delivery or late mailing of the original bill. Otherwise count every calendar month from the first delinquent day through payment, including both partial months (whole number)
//   - kind: Kind of property (0 Real property, 1 Tangible personal property)
func FloridaPropertyDelinquencyInterest(tax, months, kind int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPropertyDelinquencyInterest", "tax", tax, 0, 1_000_000_000_000}
	}
	if months < 0 || months > 240 {
		return 0, &RangeError{"FloridaPropertyDelinquencyInterest", "months", months, 0, 240}
	}
	if kind < 0 || kind > 1 {
		return 0, &RangeError{"FloridaPropertyDelinquencyInterest", "kind", kind, 0, 1}
	}
	return floridaPropertyDelinquencyInterest(tax, months, kind), nil
}

func floridaPropertyDelinquencyInterest(tax, months, kind int64) int64 {
	if months == 0 {
		return 0
	}
	if kind == 0 {
		return max(halfUp(tax*months*flPropertyInterestRate, 12*rateScale), halfUp(tax*flPropertyInterestMinimum, rateScale))
	}
	return halfUp(tax*months*flTangibleInterestRate, 12*rateScale)
}

// FloridaAnnualReportFee computes the yearly fee a registered business pays the Division of
// Corporations with its annual report, including the supplemental fee, and the $400 late charge after
// May 1. A check that arrives counts from its postmark. Nonprofit corporations owe neither of the last
// two.
//
// Law: ss. 605.0213(5), 607.0122(17), 607.193, 617.0122(17), 620.1109(7), Fla. Stat. (2026)
//
// Arguments:
//   - entity: Kind of business (0 Limited liability company, 1 Profit corporation, 2 Limited partnership, 3 Nonprofit corporation)
//   - late: When the report and fee are received (0 By May 1, 1 After May 1, 2 A check that arrived after May 1 in an envelope postmarked by May 1)
func FloridaAnnualReportFee(entity, late int64) (int64, error) {
	if entity < 0 || entity > 3 {
		return 0, &RangeError{"FloridaAnnualReportFee", "entity", entity, 0, 3}
	}
	if late < 0 || late > 2 {
		return 0, &RangeError{"FloridaAnnualReportFee", "late", late, 0, 2}
	}
	return floridaAnnualReportFee(entity, late), nil
}

func floridaAnnualReportFee(entity, late int64) int64 {
	var filing int64
	if entity == 0 {
		filing = flAnnualReportLlc
	} else {
		if entity == 1 {
			filing = flAnnualReportCorporation
		} else {
			if entity == 2 {
				filing = flAnnualReportLimitedPartnership
			} else {
				filing = flAnnualReportNonprofit
			}
		}
	}
	var lateCharge int64
	if late == 1 {
		lateCharge = flAnnualReportLateCharge
	} else {
		lateCharge = 0
	}
	if entity == 3 {
		return filing
	}
	return filing + flAnnualReportSupplement + lateCharge
}

// FloridaPollutantsTax computes the coastal protection, water quality and inland protection taxes for
// one product and one combination of taxes, rounded once on the combined rate. Use coastal only for
// qualifying first-storage exports and vessel bunkering exempt from both other taxes. Exclude direct
// producer exports of crude by pipeline, truck or rail without intermediate storage or stops.
//
// Law: ss. 206.9935, 206.9941 and 376.75, Fla. Stat. (2026); Form DR-904
//
// Arguments:
//   - quantity: Gallons (solvents and lubricants) or barrels of 42 US gallons at 60°F (everything else) taxed for the first time, in hundredths (in hundredths: 12.5 is 1250)
//   - product: Kind of pollutant (0 Gasoline or diesel or other petroleum product (barrels), 1 Pesticide or chlorine or inland-exempt petroleum such as grade 5 or 6 residual oil or asphalt oil (barrels), 2 Ammonia (barrels), 3 Solvent (gallons), 4 Motor oil or other lubricant (gallons), 5 Perchloroethylene for a dry-cleaning facility (gallons), 6 Coastal only including taxable crude and qualifying exports or bunkering (barrels))
func FloridaPollutantsTax(quantity, product int64) (int64, error) {
	if quantity < 0 || quantity > 100_000_000_000 {
		return 0, &RangeError{"FloridaPollutantsTax", "quantity", quantity, 0, 100_000_000_000}
	}
	if product < 0 || product > 6 {
		return 0, &RangeError{"FloridaPollutantsTax", "product", product, 0, 6}
	}
	return floridaPollutantsTax(quantity, product), nil
}

func floridaPollutantsTax(quantity, product int64) int64 {
	var unitRate int64
	if product == 0 {
		unitRate = flPollutantCoastal + flPollutantWaterBarrel + flPollutantInland80
	} else {
		if product == 1 {
			unitRate = flPollutantCoastal + flPollutantWaterBarrel
		} else {
			if product == 2 {
				unitRate = flPollutantCoastal + flPollutantWaterAmmonia
			} else {
				if product == 3 {
					unitRate = flPollutantWaterSolvent
				} else {
					if product == 4 {
						unitRate = flPollutantWaterMotorOil
					} else {
						if product == 5 {
							unitRate = flPollutantWaterSolvent + flPerchloroethyleneRate
						} else {
							unitRate = flPollutantCoastal
						}
					}
				}
			}
		}
	}
	return halfUp(quantity*unitRate, microsPerCentHundredths)
}

// FloridaWaterQualityTax computes the water quality part of the pollutants tax. The Department of
// Environmental Protection announces which of the three levels applies, from the balance of the Water
// Quality Assurance Trust Fund; in 2026 it is the higher one.
//
// Law: s. 206.9935(2), Fla. Stat. (2026)
//
// Arguments:
//   - quantity: Gallons or barrels of 42 US gallons at 60°F taxed for the first time, in hundredths (in hundredths: 12.5 is 1250)
//   - product: Kind of pollutant (0 Solvent (gallons), 1 Motor oil or other lubricant (gallons), 2 Petroleum product or pesticide or chlorine (barrels), 3 Ammonia (barrels))
//   - level: Level in force (0 Higher rates (in force in 2026), 1 Lower rates, 2 Tax discontinued)
func FloridaWaterQualityTax(quantity, product, level int64) (int64, error) {
	if quantity < 0 || quantity > 100_000_000_000 {
		return 0, &RangeError{"FloridaWaterQualityTax", "quantity", quantity, 0, 100_000_000_000}
	}
	if product < 0 || product > 3 {
		return 0, &RangeError{"FloridaWaterQualityTax", "product", product, 0, 3}
	}
	if level < 0 || level > 2 {
		return 0, &RangeError{"FloridaWaterQualityTax", "level", level, 0, 2}
	}
	return floridaWaterQualityTax(quantity, product, level), nil
}

func floridaWaterQualityTax(quantity, product, level int64) int64 {
	var higher int64
	if product == 0 {
		higher = flPollutantWaterSolvent
	} else {
		if product == 1 {
			higher = flPollutantWaterMotorOil
		} else {
			if product == 2 {
				higher = flPollutantWaterBarrel
			} else {
				higher = flPollutantWaterAmmonia
			}
		}
	}
	var lower int64
	if product == 0 {
		lower = flPollutantWaterSolventLow
	} else {
		if product == 1 {
			lower = flPollutantWaterMotorOilLow
		} else {
			if product == 2 {
				lower = flPollutantWaterBarrelLow
			} else {
				lower = flPollutantWaterBarrelLow
			}
		}
	}
	var unitRate int64
	if level == 0 {
		unitRate = higher
	} else {
		if level == 1 {
			unitRate = lower
		} else {
			unitRate = 0
		}
	}
	return halfUp(quantity*unitRate, microsPerCentHundredths)
}

// FloridaInlandProtectionTax computes the inland protection part of the pollutants tax. The rate per
// barrel is 80, 60 or 30 cents or nothing, depending on the unobligated balance of the Inland
// Protection Trust Fund that the state last announced.
//
// Law: s. 206.9935(3)(b), Fla. Stat. (2026)
//
// Arguments:
//   - barrels: Barrels of 42 US gallons at 60°F taxed for the first time, in hundredths (in hundredths: 12.5 is 1250)
//   - fundBalance: Unobligated balance of the Inland Protection Trust Fund (cents)
//   - discontinued: Was the tax discontinued because the fund had passed $150 million (0 No, 1 Yes)
func FloridaInlandProtectionTax(barrels, fundBalance, discontinued int64) (int64, error) {
	if barrels < 0 || barrels > 100_000_000_000 {
		return 0, &RangeError{"FloridaInlandProtectionTax", "barrels", barrels, 0, 100_000_000_000}
	}
	if fundBalance < 0 || fundBalance > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaInlandProtectionTax", "fundBalance", fundBalance, 0, 1_000_000_000_000}
	}
	if discontinued < 0 || discontinued > 1 {
		return 0, &RangeError{"FloridaInlandProtectionTax", "discontinued", discontinued, 0, 1}
	}
	return floridaInlandProtectionTax(barrels, fundBalance, discontinued), nil
}

func floridaInlandProtectionTax(barrels, fundBalance, discontinued int64) int64 {
	var unitRate int64
	if fundBalance <= flInlandFundLow {
		unitRate = flPollutantInland80
	} else {
		if flInlandFundMiddle <= fundBalance {
			if fundBalance <= flInlandFundMiddle {
				unitRate = flPollutantInland30
			} else {
				if fundBalance <= flInlandFundHigh {
					if discontinued == 1 {
						unitRate = 0
					} else {
						unitRate = flPollutantInland30
					}
				} else {
					unitRate = 0
				}
			}
		} else {
			unitRate = flPollutantInland60
		}
	}
	return halfUp(barrels*unitRate, microsPerCentHundredths)
}

// FloridaPerchloroethyleneTax computes the $5 a gallon tax on perchloroethylene sold to, or imported
// by, a dry-cleaning facility in Florida. The water quality tax of 5.9 cents on solvents is due as
// well.
//
// Law: s. 376.75, Fla. Stat. (2026)
//
// Arguments:
//   - gallons: Gallons of perchloroethylene, in hundredths (in hundredths: 12.5 is 1250)
func FloridaPerchloroethyleneTax(gallons int64) (int64, error) {
	if gallons < 0 || gallons > 100_000_000_000 {
		return 0, &RangeError{"FloridaPerchloroethyleneTax", "gallons", gallons, 0, 100_000_000_000}
	}
	return floridaPerchloroethyleneTax(gallons), nil
}

func floridaPerchloroethyleneTax(gallons int64) int64 {
	return halfUp(gallons*flPerchloroethyleneRate, microsPerCentHundredths)
}

// FloridaOilTax computes the monthly tax on oil taken from Florida wells, as a percentage of its gross
// value at the well.
//
// Law: ss. 211.02(1)(a), (c) and 211.04, Fla. Stat. (2026); Form DR-145, Schedules I, II and IV
//
// Arguments:
//   - grossValue: Taxable barrels times the price per barrel at the well (cents)
//   - oil: Kind of oil (0 Ordinary oil, 1 Small well oil (under 100 barrels per producing day this month), 2 Recovered escaped oil with actual source undisclosed on the monthly report (additional tax))
func FloridaOilTax(grossValue, oil int64) (int64, error) {
	if grossValue < 0 || grossValue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaOilTax", "grossValue", grossValue, 0, 1_000_000_000_000}
	}
	if oil < 0 || oil > 2 {
		return 0, &RangeError{"FloridaOilTax", "oil", oil, 0, 2}
	}
	return floridaOilTax(grossValue, oil), nil
}

func floridaOilTax(grossValue, oil int64) int64 {
	var unitRate int64
	if oil == 0 {
		unitRate = flOilOrdinaryRate
	} else {
		if oil == 1 {
			unitRate = flOilSmallWellRate
		} else {
			unitRate = flOilEscapedRate
		}
	}
	return halfUp(grossValue*unitRate, rateScale)
}

// FloridaTieredOilTax computes the monthly tax on qualifying recovery oil at 1% of the first $60 of
// the price of a barrel, 7% of the part above $60 and below $80 (at most $19.99) and 9% of the rest.
//
// Law: s. 211.02(1)(b), Fla. Stat. (2026); Rule 12B-7.004(1)(c), F.A.C.; Form DR-145, Schedule III
//
// Arguments:
//   - barrels: Taxable barrels, in hundredths (in hundredths: 12.5 is 1250)
//   - price: Price of one barrel at the well (cents)
func FloridaTieredOilTax(barrels, price int64) (int64, error) {
	if barrels < 0 || barrels > 100_000_000 {
		return 0, &RangeError{"FloridaTieredOilTax", "barrels", barrels, 0, 100_000_000}
	}
	if price < 0 || price > 1_000_000 {
		return 0, &RangeError{"FloridaTieredOilTax", "price", price, 0, 1_000_000}
	}
	return floridaTieredOilTax(barrels, price), nil
}

func floridaTieredOilTax(barrels, price int64) int64 {
	return halfUp(barrels*(min(price, flOilTierLow)*flOilTierOneRate+min(max(0, price-flOilTierLow), flOilTierHigh-1-flOilTierLow)*flOilTierTwoRate+max(0, price-(flOilTierHigh-1))*flOilTierThreeRate), 100*rateScale)
}

// FloridaGasProductionTax computes the tax on natural gas taken from Florida wells, per 1,000 cubic
// feet, at the rate set each July 1.
//
// Law: s. 211.025, Fla. Stat. (2026); TIPs 25B07-02 and 26B07-02
//
// Arguments:
//   - mcf: Taxable gas in thousands of cubic feet at 60°F and 14.65 pounds per square inch absolute, in hundredths (in hundredths: 12.5 is 1250)
//   - period: When the product was taken from the ground (0 July 2026 to June 2027, 1 July 2025 to June 2026)
func FloridaGasProductionTax(mcf, period int64) (int64, error) {
	if mcf < 0 || mcf > 100_000_000_000 {
		return 0, &RangeError{"FloridaGasProductionTax", "mcf", mcf, 0, 100_000_000_000}
	}
	if period < 0 || period > 1 {
		return 0, &RangeError{"FloridaGasProductionTax", "period", period, 0, 1}
	}
	return floridaGasProductionTax(mcf, period), nil
}

func floridaGasProductionTax(mcf, period int64) int64 {
	var unitRate int64
	if period == 0 {
		unitRate = flGasProductionRate2026
	} else {
		unitRate = flGasProductionRate2025
	}
	return halfUp(mcf*unitRate, microsPerCentHundredths)
}

// FloridaSulfurProductionTax computes the tax on sulfur recovered from Florida oil and gas wells, per
// long ton at the Department of Revenue’s published July 1 rate.
//
// Law: s. 211.026, Fla. Stat. (2026); TIPs 25B07-02 and 26B07-02
//
// Arguments:
//   - tons: Long tons of sulfur (2,240 pounds each) under s. 211.01(9), in hundredths (in hundredths: 12.5 is 1250)
//   - period: When the product was taken from the ground (0 July 2026 to June 2027, 1 July 2025 to June 2026)
func FloridaSulfurProductionTax(tons, period int64) (int64, error) {
	if tons < 0 || tons > 100_000_000_000 {
		return 0, &RangeError{"FloridaSulfurProductionTax", "tons", tons, 0, 100_000_000_000}
	}
	if period < 0 || period > 1 {
		return 0, &RangeError{"FloridaSulfurProductionTax", "period", period, 0, 1}
	}
	return floridaSulfurProductionTax(tons, period), nil
}

func floridaSulfurProductionTax(tons, period int64) int64 {
	var unitRate int64
	if period == 0 {
		unitRate = flSulfurProductionRate2026
	} else {
		unitRate = flSulfurProductionRate2025
	}
	return halfUp(tons*unitRate, microsPerCentHundredths)
}

// FloridaSolidMineralsTax computes the yearly tax on limestone, sand, clay and other solid minerals
// taken for commercial use, 8% of their value where they leave the ground.
//
// Law: ss. 211.31(1) and 211.3108, Fla. Stat. (2026); Form DR-142, Schedule III
//
// Arguments:
//   - value: Sales price or true market price at the point of severance, before further processing (cents)
func FloridaSolidMineralsTax(value int64) (int64, error) {
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSolidMineralsTax", "value", value, 0, 1_000_000_000_000}
	}
	return floridaSolidMineralsTax(value), nil
}

func floridaSolidMineralsTax(value int64) int64 {
	return halfUp(value*flSolidMineralsRate, rateScale)
}

// FloridaMineralTonnageTax computes the 2026 tax on phosphate rock and heavy minerals, per ton
// measured bone-dry.
//
// Law: ss. 211.3103 and 211.3106, Fla. Stat. (2026); TIP 26B07-01
//
// Arguments:
//   - tons: Bone-dry 2,000-pound tons at the wet rock bin for phosphate or dredge discharge pump for heavy minerals, in hundredths (in hundredths: 12.5 is 1250)
//   - mineral: Mineral (0 Phosphate rock, 1 Heavy minerals)
func FloridaMineralTonnageTax(tons, mineral int64) (int64, error) {
	if tons < 0 || tons > 100_000_000_000 {
		return 0, &RangeError{"FloridaMineralTonnageTax", "tons", tons, 0, 100_000_000_000}
	}
	if mineral < 0 || mineral > 1 {
		return 0, &RangeError{"FloridaMineralTonnageTax", "mineral", mineral, 0, 1}
	}
	return floridaMineralTonnageTax(tons, mineral), nil
}

func floridaMineralTonnageTax(tons, mineral int64) int64 {
	var unitRate int64
	if mineral == 0 {
		unitRate = flPhosphateRate
	} else {
		unitRate = flHeavyMineralsRate
	}
	return halfUp(tons*unitRate, microsPerCentHundredths)
}

// MiamiDadeLakeBeltFee computes the fee on limerock and sand mined in the Miami-Dade County Lake Belt
// area and sold, 5 cents a ton.
//
// Law: s. 373.41492(2), Fla. Stat. (2026); Form DR-146
//
// Arguments:
//   - tons: Tons of limerock and sand sold raw, processed or manufactured, in hundredths (in hundredths: 12.5 is 1250)
func MiamiDadeLakeBeltFee(tons int64) (int64, error) {
	if tons < 0 || tons > 100_000_000_000 {
		return 0, &RangeError{"MiamiDadeLakeBeltFee", "tons", tons, 0, 100_000_000_000}
	}
	return miamiDadeLakeBeltFee(tons), nil
}

func miamiDadeLakeBeltFee(tons int64) int64 {
	return halfUp(tons*flLakeBeltRate, microsPerCentHundredths)
}

// FloridaEvergladesFarmTax computes the gross yearly schedule per acre in the Everglades Agricultural
// Area before incentive credits, relief or deferral. A part of an acre counts as a whole one. It is on
// the property tax notice mailed in November.
//
// Law: s. 373.4592(6), Fla. Stat. (2026)
//
// Arguments:
//   - acres: Acres in agricultural use, in hundredths (in hundredths: 12.5 is 1250)
//   - notice: When the tax notice is mailed (0 November 2026 or earlier, 1 November 2027 to 2029, 2 November 2030 to 2035, 3 November 2036 or later)
func FloridaEvergladesFarmTax(acres, notice int64) (int64, error) {
	if acres < 0 || acres > 100_000_000 {
		return 0, &RangeError{"FloridaEvergladesFarmTax", "acres", acres, 0, 100_000_000}
	}
	if notice < 0 || notice > 3 {
		return 0, &RangeError{"FloridaEvergladesFarmTax", "notice", notice, 0, 3}
	}
	return floridaEvergladesFarmTax(acres, notice), nil
}

func floridaEvergladesFarmTax(acres, notice int64) int64 {
	var perAcre int64
	if notice == 0 {
		perAcre = flEvergladesFarm2026
	} else {
		if notice == 1 {
			perAcre = flEvergladesFarm2027
		} else {
			if notice == 2 {
				perAcre = flEvergladesFarm2030
			} else {
				perAcre = flEvergladesFarm2036
			}
		}
	}
	return ceilDiv(acres, 100) * perAcre
}

// FloridaBasinFarmTax computes the yearly tax on farming land in the C-139 Basin west of the
// Everglades Agricultural Area, $1.80 an acre.
//
// Law: s. 373.4592(7), Fla. Stat. (2026)
//
// Arguments:
//   - acres: Acres in agricultural use, in hundredths (in hundredths: 12.5 is 1250)
func FloridaBasinFarmTax(acres int64) (int64, error) {
	if acres < 0 || acres > 100_000_000 {
		return 0, &RangeError{"FloridaBasinFarmTax", "acres", acres, 0, 100_000_000}
	}
	return floridaBasinFarmTax(acres), nil
}

func floridaBasinFarmTax(acres int64) int64 {
	return halfUp(acres*flC139FarmRate, microsPerCentHundredths)
}

// FloridaCitrusAssessment computes the assessment on Florida citrus fruit first handled in the season
// from August 2026 to July 2027, per standard box of 1 3/5 bushels. The rates are those that the
// Department of Citrus proposed in its approved preliminary budget; the order of the Citrus Commission
// that sets them was not found. The rates of the season before were the same.
//
// Law: s. 601.15(3), Fla. Stat. (2026); Department of Citrus, 2026-27 operating budget, Schedule of
// Tax Rates
//
// Arguments:
//   - boxes: Standard-packed boxes, in hundredths (in hundredths: 12.5 is 1250)
//   - fruit: Kind of fruit (0 Oranges, 1 Grapefruit, 2 Tangerines, 3 Citrus hybrids)
//   - use: How the fruit enters the trade (0 Fresh, 1 Processed)
//
// Applies only if:
//   - The Florida Citrus Commission has set the 2026-27 assessment at the rates proposed in its budget, or has set none, so that the equal rates of 2025-26 continue (s. 601.15(3)(e), Fla. Stat. (2026))
func FloridaCitrusAssessment(boxes, fruit, use int64) (int64, error) {
	if boxes < 0 || boxes > 100_000_000_000 {
		return 0, &RangeError{"FloridaCitrusAssessment", "boxes", boxes, 0, 100_000_000_000}
	}
	if fruit < 0 || fruit > 3 {
		return 0, &RangeError{"FloridaCitrusAssessment", "fruit", fruit, 0, 3}
	}
	if use < 0 || use > 1 {
		return 0, &RangeError{"FloridaCitrusAssessment", "use", use, 0, 1}
	}
	return floridaCitrusAssessment(boxes, fruit, use), nil
}

func floridaCitrusAssessment(boxes, fruit, use int64) int64 {
	var fresh int64
	if fruit == 0 {
		fresh = flCitrusOrangeFresh
	} else {
		if fruit == 1 {
			fresh = flCitrusGrapefruitFresh
		} else {
			if fruit == 2 {
				fresh = flCitrusSpecialtyFresh
			} else {
				fresh = flCitrusSpecialtyFresh
			}
		}
	}
	var processed int64
	if fruit == 0 {
		processed = flCitrusOrangeProcessed
	} else {
		if fruit == 1 {
			processed = flCitrusGrapefruitProcessed
		} else {
			if fruit == 2 {
				processed = flCitrusSpecialtyProcessed
			} else {
				processed = flCitrusSpecialtyProcessed
			}
		}
	}
	var perBox int64
	if use == 0 {
		perBox = fresh
	} else {
		perBox = processed
	}
	return halfUp(boxes*perBox, 100)
}

// FloridaCitrusAssessmentByWeight computes the citrus assessment when fruit is bought or handled by
// weight. The law counts 90 pounds of oranges or hybrids, 85 of grapefruit and 95 of tangerines as one
// box. The rates per box are those proposed in the 2026-27 budget of the Department of Citrus, equal
// to the rates of the season before.
//
// Law: s. 601.15(3), Fla. Stat. (2026); Department of Citrus, 2026-27 operating budget, Schedule of
// Tax Rates
//
// Arguments:
//   - pounds: Pounds of fruit (whole number)
//   - fruit: Kind of fruit (0 Oranges, 1 Grapefruit, 2 Tangerines, 3 Citrus hybrids)
//   - use: How the fruit enters the trade (0 Fresh, 1 Processed)
//
// Applies only if:
//   - The Florida Citrus Commission has set the 2026-27 assessment at the rates proposed in its budget, or has set none, so that the equal rates of 2025-26 continue (s. 601.15(3)(e), Fla. Stat. (2026))
func FloridaCitrusAssessmentByWeight(pounds, fruit, use int64) (int64, error) {
	if pounds < 0 || pounds > 100_000_000_000 {
		return 0, &RangeError{"FloridaCitrusAssessmentByWeight", "pounds", pounds, 0, 100_000_000_000}
	}
	if fruit < 0 || fruit > 3 {
		return 0, &RangeError{"FloridaCitrusAssessmentByWeight", "fruit", fruit, 0, 3}
	}
	if use < 0 || use > 1 {
		return 0, &RangeError{"FloridaCitrusAssessmentByWeight", "use", use, 0, 1}
	}
	return floridaCitrusAssessmentByWeight(pounds, fruit, use), nil
}

func floridaCitrusAssessmentByWeight(pounds, fruit, use int64) int64 {
	var fresh int64
	if fruit == 0 {
		fresh = flCitrusOrangeFresh
	} else {
		if fruit == 1 {
			fresh = flCitrusGrapefruitFresh
		} else {
			if fruit == 2 {
				fresh = flCitrusSpecialtyFresh
			} else {
				fresh = flCitrusSpecialtyFresh
			}
		}
	}
	var processed int64
	if fruit == 0 {
		processed = flCitrusOrangeProcessed
	} else {
		if fruit == 1 {
			processed = flCitrusGrapefruitProcessed
		} else {
			if fruit == 2 {
				processed = flCitrusSpecialtyProcessed
			} else {
				processed = flCitrusSpecialtyProcessed
			}
		}
	}
	var perBox int64
	if use == 0 {
		perBox = fresh
	} else {
		perBox = processed
	}
	var poundsPerBox int64
	if fruit == 0 {
		poundsPerBox = flCitrusOrangeBoxPounds
	} else {
		if fruit == 1 {
			poundsPerBox = flCitrusGrapefruitBoxPounds
		} else {
			if fruit == 2 {
				poundsPerBox = flCitrusTangerineBoxPounds
			} else {
				poundsPerBox = flCitrusHybridBoxPounds
			}
		}
	}
	return halfUp(pounds*perBox, poundsPerBox)
}

// FloridaInsurancePremiumTax computes the yearly tax an insurer pays on premiums for Florida persons
// and property, before credits.
//
// Law: s. 624.509(1), Fla. Stat. (2026); Form DR-908, Schedules I and II
//
// Arguments:
//   - premiums: Annual premiums including policy and membership fees and subscriber deposits, less returns and accepted reinsurance. For bail use direct written premiums. Exclude eligible agent retentions on bail and title policies. (cents)
//   - line: Kind of premium (0 Life or health or property or casualty or other insurance, 1 Annuities, 2 Bail bonds, 3 Self-insurance fund or assessable mutual insurer)
func FloridaInsurancePremiumTax(premiums, line int64) (int64, error) {
	if premiums < 0 || premiums > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaInsurancePremiumTax", "premiums", premiums, 0, 1_000_000_000_000}
	}
	if line < 0 || line > 3 {
		return 0, &RangeError{"FloridaInsurancePremiumTax", "line", line, 0, 3}
	}
	return floridaInsurancePremiumTax(premiums, line), nil
}

func floridaInsurancePremiumTax(premiums, line int64) int64 {
	var unitRate int64
	if line == 0 {
		unitRate = flPremiumTaxRate
	} else {
		if line == 1 {
			unitRate = flPremiumTaxAnnuityRate
		} else {
			if line == 2 {
				unitRate = flPremiumTaxBailRate
			} else {
				unitRate = flPremiumTaxSelfInsuranceRate
			}
		}
	}
	return halfUp(premiums*unitRate, rateScale)
}

// FloridaInsurerSalaryCredit computes 15% of the salaries of an insurer's Florida employees, at most
// the premium tax left after the city fire and police premium taxes and the Florida corporate income
// tax. A further limit applies when the credit is used.
//
// Law: s. 624.509(5), Fla. Stat. (2026); Form DR-908, Schedule IV
//
// Arguments:
//   - salaries: Salaries of Florida employees reported for Florida reemployment tax, without commissions and without pay of licensed agents and contractors (cents)
//   - premiumTax: Premium tax before credits (cents)
//   - cityTaxes: City and fire district premium taxes paid (cents)
//   - incomeTax: Florida corporate income tax paid this year, counting estimates on the earlier of annual filing or its due date (cents)
func FloridaInsurerSalaryCredit(salaries, premiumTax, cityTaxes, incomeTax int64) (int64, error) {
	if salaries < 0 || salaries > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaInsurerSalaryCredit", "salaries", salaries, 0, 1_000_000_000_000}
	}
	if premiumTax < 0 || premiumTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaInsurerSalaryCredit", "premiumTax", premiumTax, 0, 1_000_000_000_000}
	}
	if cityTaxes < 0 || cityTaxes > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaInsurerSalaryCredit", "cityTaxes", cityTaxes, 0, 1_000_000_000_000}
	}
	if incomeTax < 0 || incomeTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaInsurerSalaryCredit", "incomeTax", incomeTax, 0, 1_000_000_000_000}
	}
	return floridaInsurerSalaryCredit(salaries, premiumTax, cityTaxes, incomeTax), nil
}

func floridaInsurerSalaryCredit(salaries, premiumTax, cityTaxes, incomeTax int64) int64 {
	return min(halfUp(salaries*flPremiumTaxSalaryCreditRate, rateScale), max(0, premiumTax-cityTaxes-incomeTax))
}

// FloridaPremiumTaxAfterCredits computes the premium tax left after workers' compensation assessments,
// city fire and police premium taxes, corporate income tax and the salary credit. Income tax already
// credited against the wet marine and transportation tax does not count again. The last two together
// may take at most 65% of what remains after the first two. Other credits, and the retaliatory tax,
// come afterwards.
//
// Law: ss. 624.509(4) to (7), 624.510(3), Fla. Stat. (2026); Form DR-908, Schedules III and V
//
// Arguments:
//   - premiumTax: Premium tax before credits (cents)
//   - compAssessments: Workers' compensation assessment credit from DR-908 Schedule III line 1, limited to the lesser of the two amounts on the assessment schedule (cents)
//   - cityTaxes: City and fire district premium taxes paid, less any part already credited against the wet marine and transportation tax (cents)
//   - incomeTax: Florida corporate income tax paid this year (Form F-1120, line 13), counting estimates on the earlier of annual filing or its due date. In a consolidated return only this insurer's share (cents)
//   - salaryCredit: Salary credit (Form DR-908, Schedule IV, line 8) (cents)
//   - usedOnMarine: Part of that income tax already credited against the wet marine and transportation tax (Form DR-908, Schedule XI, line 5). Usually 0: the insurer writes no such insurance (cents)
func FloridaPremiumTaxAfterCredits(premiumTax, compAssessments, cityTaxes, incomeTax, salaryCredit, usedOnMarine int64) (int64, error) {
	if premiumTax < 0 || premiumTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPremiumTaxAfterCredits", "premiumTax", premiumTax, 0, 1_000_000_000_000}
	}
	if compAssessments < 0 || compAssessments > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPremiumTaxAfterCredits", "compAssessments", compAssessments, 0, 1_000_000_000_000}
	}
	if cityTaxes < 0 || cityTaxes > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPremiumTaxAfterCredits", "cityTaxes", cityTaxes, 0, 1_000_000_000_000}
	}
	if incomeTax < 0 || incomeTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPremiumTaxAfterCredits", "incomeTax", incomeTax, 0, 1_000_000_000_000}
	}
	if salaryCredit < 0 || salaryCredit > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPremiumTaxAfterCredits", "salaryCredit", salaryCredit, 0, 1_000_000_000_000}
	}
	if usedOnMarine < 0 || usedOnMarine > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPremiumTaxAfterCredits", "usedOnMarine", usedOnMarine, 0, 1_000_000_000_000}
	}
	return floridaPremiumTaxAfterCredits(premiumTax, compAssessments, cityTaxes, incomeTax, salaryCredit, usedOnMarine), nil
}

func floridaPremiumTaxAfterCredits(premiumTax, compAssessments, cityTaxes, incomeTax, salaryCredit, usedOnMarine int64) int64 {
	remaining := max(0, premiumTax-compAssessments-cityTaxes)
	ceiling := halfUp(remaining*flPremiumTaxCreditCeiling, rateScale)
	return remaining - min(ceiling, max(0, incomeTax-usedOnMarine)+salaryCredit)
}

// FloridaFirePremiumPart computes the part of a premium that counts as fire insurance for the State
// Fire Marshal assessment, by the percentages the Department of Revenue prints for each line of
// business.
//
// Law: s. 624.515(1)(b), Fla. Stat. (2026); Form DR-908, Schedule X
//
// Arguments:
//   - premiums: Premiums collected in this line of business (cents)
//   - line: Line of business (0 Fire: residential, 1 Fire: commercial, 2 Commercial multiple peril, 3 Commercial multiple peril: rental condominium units, 4 Farmowners multiple peril, 5 Crop, 6 Residential allied lines, 7 Commercial allied lines, 8 Homeowners multiple peril, 9 Ocean marine, 10 Inland marine, 11 Earthquake)
func FloridaFirePremiumPart(premiums, line int64) (int64, error) {
	if premiums < 0 || premiums > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaFirePremiumPart", "premiums", premiums, 0, 1_000_000_000_000}
	}
	if line < 0 || line > 11 {
		return 0, &RangeError{"FloridaFirePremiumPart", "line", line, 0, 11}
	}
	return floridaFirePremiumPart(premiums, line), nil
}

func floridaFirePremiumPart(premiums, line int64) int64 {
	var unitRate int64
	if line == 0 {
		unitRate = flFireShareResidential
	} else {
		if line == 1 {
			unitRate = flFireShareCommercial
		} else {
			if line == 2 {
				unitRate = flFireShareCommercialPeril
			} else {
				if line == 3 {
					unitRate = flFireShareRentalCondo
				} else {
					if line == 4 {
						unitRate = flFireShareFarmowners
					} else {
						if line == 5 {
							unitRate = flFireShareCrop
						} else {
							if line == 6 {
								unitRate = flFireShareResidentialAllied
							} else {
								if line == 7 {
									unitRate = flFireShareCommercialAllied
								} else {
									if line == 8 {
										unitRate = flFireShareHomeowners
									} else {
										if line == 9 {
											unitRate = flFireShareOceanMarine
										} else {
											if line == 10 {
												unitRate = flFireShareInlandMarine
											} else {
												unitRate = flFireShareEarthquake
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(premiums*unitRate, rateScale)
}

// FloridaFireMarshalAssessment computes the assessment an insurer pays on fire insurance of Florida
// property, 1% of the fire part of its premiums.
//
// Law: s. 624.515(1), Fla. Stat. (2026)
//
// Arguments:
//   - firePremiums: Fire shares from DR-908 Schedule X by line after section 624.509(1) deductions, added together (cents)
func FloridaFireMarshalAssessment(firePremiums int64) (int64, error) {
	if firePremiums < 0 || firePremiums > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaFireMarshalAssessment", "firePremiums", firePremiums, 0, 1_000_000_000_000}
	}
	return floridaFireMarshalAssessment(firePremiums), nil
}

func floridaFireMarshalAssessment(firePremiums int64) int64 {
	return halfUp(firePremiums*flFireMarshalRate, rateScale)
}

// FloridaCommercialFireSurcharge computes the surcharge an insurer collects from the holder of a fire,
// allied lines or multiperil policy on commercial property, 0.1% of the whole premium.
//
// Law: s. 624.515(2), Fla. Stat. (2026)
//
// Arguments:
//   - premium: Gross direct premium of the policy (cents)
func FloridaCommercialFireSurcharge(premium int64) (int64, error) {
	if premium < 0 || premium > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCommercialFireSurcharge", "premium", premium, 0, 1_000_000_000_000}
	}
	return floridaCommercialFireSurcharge(premium), nil
}

func floridaCommercialFireSurcharge(premium int64) int64 {
	return halfUp(premium*flFireSurchargeRate, rateScale)
}

// FloridaFirefighterPremiumTax computes the tax an insurer pays for the firefighters' pension fund of
// a participating city or fire district: 1.85% of property insurance premiums and of 70% of combined
// premiums. It is credited against the state premium tax.
//
// Law: s. 175.101, Fla. Stat. (2026)
//
// Arguments:
//   - property: Property insurance premiums for property inside the city or district (cents)
//   - multiPeril: Single premiums of policies that cover both property and casualty risks there (cents)
func FloridaFirefighterPremiumTax(property, multiPeril int64) (int64, error) {
	if property < 0 || property > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaFirefighterPremiumTax", "property", property, 0, 1_000_000_000_000}
	}
	if multiPeril < 0 || multiPeril > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaFirefighterPremiumTax", "multiPeril", multiPeril, 0, 1_000_000_000_000}
	}
	return floridaFirefighterPremiumTax(property, multiPeril), nil
}

func floridaFirefighterPremiumTax(property, multiPeril int64) int64 {
	return halfUp(property*flCityFirePremiumRate+multiPeril*(flCityFirePremiumRate*flCityFirePerilShare/rateScale), rateScale)
}

// FloridaPolicePremiumTax computes the tax an insurer pays for the police officers' pension fund of a
// participating city: 0.85% of casualty insurance premiums and of 30% of combined premiums. It is
// credited against the state premium tax.
//
// Law: s. 185.08, Fla. Stat. (2026)
//
// Arguments:
//   - casualty: Casualty insurance premiums for property inside the city (cents)
//   - multiPeril: Single premiums of policies that cover both property and casualty risks there (cents)
func FloridaPolicePremiumTax(casualty, multiPeril int64) (int64, error) {
	if casualty < 0 || casualty > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPolicePremiumTax", "casualty", casualty, 0, 1_000_000_000_000}
	}
	if multiPeril < 0 || multiPeril > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPolicePremiumTax", "multiPeril", multiPeril, 0, 1_000_000_000_000}
	}
	return floridaPolicePremiumTax(casualty, multiPeril), nil
}

func floridaPolicePremiumTax(casualty, multiPeril int64) int64 {
	return halfUp(casualty*flCityPolicePremiumRate+multiPeril*(flCityPolicePremiumRate*flCityPolicePerilShare/rateScale), rateScale)
}

// FloridaCompAdministrationAssessment computes the quarterly assessment for the Workers' Compensation
// Administration Trust Fund, paid by insurers and self-insured employers. Premiums count before
// deductible discounts are taken off.
//
// Law: s. 440.51, Fla. Stat. (2026); orders DWC-02-2025 and DWC-02-2026
//
// Arguments:
//   - premiums: Net premiums collected (or computed by the state for a self-insured employer) with deductible credits added back (cents)
//   - year: Calendar year (a self-insured employer changes over on its anniversary date) (0 2026, 1 2027)
func FloridaCompAdministrationAssessment(premiums, year int64) (int64, error) {
	if premiums < 0 || premiums > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCompAdministrationAssessment", "premiums", premiums, 0, 1_000_000_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"FloridaCompAdministrationAssessment", "year", year, 0, 1}
	}
	return floridaCompAdministrationAssessment(premiums, year), nil
}

func floridaCompAdministrationAssessment(premiums, year int64) int64 {
	var unitRate int64
	if year == 0 {
		unitRate = flCompAdministration2026
	} else {
		unitRate = flCompAdministration2027
	}
	return halfUp(premiums*unitRate, rateScale)
}

// FloridaSpecialDisabilityAssessment computes the quarterly assessment for the Special Disability
// Trust Fund, paid by workers' compensation insurers and self-insured employers.
//
// Law: s. 440.49(9), Fla. Stat. (2026); orders DWC-01-2025 and DWC-01-2026
//
// Arguments:
//   - premiums: Net workers' compensation premiums written (or computed by the state for a self-insured employer) (cents)
//   - year: Calendar year (a self-insured employer changes over on its anniversary date) (0 2026, 1 2027)
func FloridaSpecialDisabilityAssessment(premiums, year int64) (int64, error) {
	if premiums < 0 || premiums > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSpecialDisabilityAssessment", "premiums", premiums, 0, 1_000_000_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"FloridaSpecialDisabilityAssessment", "year", year, 0, 1}
	}
	return floridaSpecialDisabilityAssessment(premiums, year), nil
}

func floridaSpecialDisabilityAssessment(premiums, year int64) int64 {
	var unitRate int64
	if year == 0 {
		unitRate = flCompSpecialDisability2026
	} else {
		unitRate = flCompSpecialDisability2027
	}
	return halfUp(premiums*unitRate, rateScale)
}

// FloridaCigaretteTax computes the Florida tax and surcharge on cigarettes, paid with stamps. For an
// ordinary pack of 20 it is 33.9 cents plus $1. A pack of 11 to 19 is taxed as 20, a smaller one as
// 10. The federal tax is separate.
//
// Law: ss. 210.011 and 210.02, Fla. Stat. (2026)
//
// Arguments:
//   - packs: Number of packs of this size (whole number)
//   - perPack: Cigarettes in each pack (whole number)
//   - kind: Weight and length (0 Up to 3 pounds per thousand (ordinary cigarettes), 1 Over 3 pounds per thousand and up to 6 inches long, 2 Over 3 pounds per thousand and over 6 inches long, 3 Classed by the division as not of standard dimensions)
func FloridaCigaretteTax(packs, perPack, kind int64) (int64, error) {
	if packs < 0 || packs > 1_000_000_000 {
		return 0, &RangeError{"FloridaCigaretteTax", "packs", packs, 0, 1_000_000_000}
	}
	if perPack < 1 || perPack > 1_000 {
		return 0, &RangeError{"FloridaCigaretteTax", "perPack", perPack, 1, 1_000}
	}
	if kind < 0 || kind > 3 {
		return 0, &RangeError{"FloridaCigaretteTax", "kind", kind, 0, 3}
	}
	return floridaCigaretteTax(packs, perPack, kind), nil
}

func floridaCigaretteTax(packs, perPack, kind int64) int64 {
	var counted int64
	if kind == 3 {
		counted = perPack
	} else {
		if perPack <= flCigarettePackSmall {
			counted = flCigarettePackSmall
		} else {
			if perPack <= flCigarettePackFull {
				counted = flCigarettePackFull
			} else {
				counted = perPack
			}
		}
	}
	var tax int64
	if kind == 0 {
		tax = flCigaretteTaxSmall
	} else {
		if kind == 1 {
			tax = flCigaretteTaxLarge
		} else {
			if kind == 2 {
				tax = flCigaretteTaxLong
			} else {
				tax = flCigaretteTaxOther * 10
			}
		}
	}
	var surcharge int64
	if kind == 0 {
		surcharge = flCigaretteSurchargeSmall
	} else {
		if kind == 1 {
			surcharge = flCigaretteSurchargeLarge
		} else {
			if kind == 2 {
				surcharge = flCigaretteSurchargeLong
			} else {
				surcharge = flCigaretteSurchargeOther
			}
		}
	}
	return halfUp(packs*counted*(tax+surcharge*10), rateScale)
}

// FloridaCigaretteStampDiscount computes what an agent or wholesaler keeps for affixing Florida
// cigarette stamps: 2% of 24 cents for each pack, whatever the stamp costs.
//
// Law: s. 210.05(3)(a), Fla. Stat. (2026)
//
// Arguments:
//   - packs: Packs stamped (whole number)
func FloridaCigaretteStampDiscount(packs int64) (int64, error) {
	if packs < 0 || packs > 1_000_000_000 {
		return 0, &RangeError{"FloridaCigaretteStampDiscount", "packs", packs, 0, 1_000_000_000}
	}
	return floridaCigaretteStampDiscount(packs), nil
}

func floridaCigaretteStampDiscount(packs int64) int64 {
	return halfUp(packs*flCigaretteStampDiscountBasis*flCigaretteStampDiscountRate, rateScale)
}

// FloridaTobaccoProductsTax computes the Florida tax (25%) and surcharge (60%) a distributor pays on
// snuff, chewing, pipe and loose tobacco. Cigarettes and cigars are not included. The wholesale price
// contains the federal tax.
//
// Law: ss. 210.25, 210.276 and 210.30, Fla. Stat. (2026)
//
// Arguments:
//   - wholesalePrice: Wholesale price first subject to both levies, before discounts and including federal excise tax (cents)
func FloridaTobaccoProductsTax(wholesalePrice int64) (int64, error) {
	if wholesalePrice < 0 || wholesalePrice > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaTobaccoProductsTax", "wholesalePrice", wholesalePrice, 0, 1_000_000_000_000}
	}
	return floridaTobaccoProductsTax(wholesalePrice), nil
}

func floridaTobaccoProductsTax(wholesalePrice int64) int64 {
	return halfUp(wholesalePrice*(flTobaccoProductsRate+flTobaccoProductsSurcharge), rateScale)
}

// FloridaBeverageTax computes the Florida tax a distributor pays per gallon on wine, cider, liquor and
// beer in kegs. Litres are turned into gallons with the factor the statute fixes. The federal tax is
// separate.
//
// Law: ss. 561.50(2), 563.05, 564.06 and 565.12, Fla. Stat. (2026)
//
// Arguments:
//   - quantity: Taxable gallons or litres sold including in-state losses, theft and unexplained shortages, in hundredths (in hundredths: 12.5 is 1250)
//   - measure: Unit of the quantity (0 Gallons, 1 Litres)
//   - kind: Kind of drink (0 Wine or wine cooler, 1 Natural sparkling wine, 2 Apple or pear cider, 3 Liquor or other drink that is not wine or beer, 4 Beer in bulk or kegs or barrels)
//   - strength: Alcohol by volume, per 100,000 (40% is 40000) (per 100,000: 1% is 1000)
func FloridaBeverageTax(quantity, measure, kind, strength int64) (int64, error) {
	if quantity < 0 || quantity > 10_000_000_000 {
		return 0, &RangeError{"FloridaBeverageTax", "quantity", quantity, 0, 10_000_000_000}
	}
	if measure < 0 || measure > 1 {
		return 0, &RangeError{"FloridaBeverageTax", "measure", measure, 0, 1}
	}
	if kind < 0 || kind > 4 {
		return 0, &RangeError{"FloridaBeverageTax", "kind", kind, 0, 4}
	}
	if strength < 500 || strength > 100_000 {
		return 0, &RangeError{"FloridaBeverageTax", "strength", strength, 500, 100_000}
	}
	return floridaBeverageTax(quantity, measure, kind, strength), nil
}

func floridaBeverageTax(quantity, measure, kind, strength int64) int64 {
	var wine int64
	if flStrengthFortified <= strength {
		wine = flWineStrongRate
	} else {
		wine = flWineRate
	}
	var cider int64
	if strength <= flStrengthCider {
		cider = flCiderRate
	} else {
		cider = wine
	}
	var liquor int64
	if flStrengthFortified <= strength {
		if strength <= flStrengthHighProof {
			liquor = flLiquorRate
		} else {
			liquor = flLiquorStrongRate
		}
	} else {
		liquor = flWineRate
	}
	var perGallon int64
	if kind == 0 {
		perGallon = wine
	} else {
		if kind == 1 {
			perGallon = flWineSparklingRate
		} else {
			if kind == 2 {
				perGallon = cider
			} else {
				if kind == 3 {
					perGallon = liquor
				} else {
					perGallon = flBeerBulkRate
				}
			}
		}
	}
	var gallonFactor int64
	if measure == 1 {
		gallonFactor = flGallonsPerLitre
	} else {
		gallonFactor = rateScale
	}
	return halfUp(quantity*perGallon*gallonFactor, 100*rateScale)
}

// FloridaBeerContainerTax computes the Florida tax on beer in containers of less than one gallon: 6
// cents for each pint or part of a pint in each container.
//
// Law: s. 563.05, Fla. Stat. (2026)
//
// Arguments:
//   - containers: Bottles or cans of this size sold (whole number)
//   - ounces: Fluid ounces in one container, in hundredths (in hundredths: 12.5 is 1250)
func FloridaBeerContainerTax(containers, ounces int64) (int64, error) {
	if containers < 0 || containers > 1_000_000_000 {
		return 0, &RangeError{"FloridaBeerContainerTax", "containers", containers, 0, 1_000_000_000}
	}
	if ounces < 0 || ounces > 12_799 {
		return 0, &RangeError{"FloridaBeerContainerTax", "ounces", ounces, 0, 12_799}
	}
	return floridaBeerContainerTax(containers, ounces), nil
}

func floridaBeerContainerTax(containers, ounces int64) int64 {
	return containers * ceilDiv(ounces, 1_600) * flBeerPintRate
}

// FloridaBeerMetricContainerTax computes the Florida tax on beer in metric containers of less than one
// gallon: 6 cents for each pint or part of a pint, with a litre counted as 0.26417 gallons.
//
// Law: ss. 561.50(2) and 563.05, Fla. Stat. (2026)
//
// Arguments:
//   - containers: Bottles or cans of this size sold (whole number)
//   - millilitres: Millilitres in one container (whole number)
func FloridaBeerMetricContainerTax(containers, millilitres int64) (int64, error) {
	if containers < 0 || containers > 1_000_000_000 {
		return 0, &RangeError{"FloridaBeerMetricContainerTax", "containers", containers, 0, 1_000_000_000}
	}
	if millilitres < 0 || millilitres > 3_785 {
		return 0, &RangeError{"FloridaBeerMetricContainerTax", "millilitres", millilitres, 0, 3_785}
	}
	return floridaBeerMetricContainerTax(containers, millilitres), nil
}

func floridaBeerMetricContainerTax(containers, millilitres int64) int64 {
	return containers * ceilDiv(millilitres*8*flGallonsPerLitre, 1_000*rateScale) * flBeerPintRate
}

// FloridaDistributorAllowance computes the amount before any reduction for an incomplete report that a
// distributor keeps for keeping records and paying on time. The allowance is calculated on the
// eligible tax only.
//
// Law: ss. 210.55(7), 563.07, 564.06(7) and 565.13, Fla. Stat. (2026)
//
// Arguments:
//   - taxDue: Tax due and paid on time (cents)
//   - product: Kind of product (0 Beer, 1 Wine, 2 Liquor, 3 Tobacco products other than cigarettes and cigars)
func FloridaDistributorAllowance(taxDue, product int64) (int64, error) {
	if taxDue < 0 || taxDue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaDistributorAllowance", "taxDue", taxDue, 0, 1_000_000_000_000}
	}
	if product < 0 || product > 3 {
		return 0, &RangeError{"FloridaDistributorAllowance", "product", product, 0, 3}
	}
	return floridaDistributorAllowance(taxDue, product), nil
}

func floridaDistributorAllowance(taxDue, product int64) int64 {
	var unitRate int64
	if product == 0 {
		unitRate = flBeerAllowanceRate
	} else {
		if product == 1 {
			unitRate = flWineAllowanceRate
		} else {
			if product == 2 {
				unitRate = flLiquorAllowanceRate
			} else {
				unitRate = flTobaccoAllowanceRate
			}
		}
	}
	return halfUp(taxDue*unitRate, rateScale)
}

// FloridaBreakageDeduction computes the flat deduction from a distributor's monthly drinks tax for
// breakage, spoilage, evaporation and expiry.
//
// Law: s. 561.1215, Fla. Stat. (2026)
//
// Arguments:
//   - grossTax: Gross tax of the month on this kind of drink (cents)
//   - product: Kind of drink (0 Wine, 1 Liquor, 2 Beer)
func FloridaBreakageDeduction(grossTax, product int64) (int64, error) {
	if grossTax < 0 || grossTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaBreakageDeduction", "grossTax", grossTax, 0, 1_000_000_000_000}
	}
	if product < 0 || product > 2 {
		return 0, &RangeError{"FloridaBreakageDeduction", "product", product, 0, 2}
	}
	return floridaBreakageDeduction(grossTax, product), nil
}

func floridaBreakageDeduction(grossTax, product int64) int64 {
	var unitRate int64
	if product == 0 {
		unitRate = flWineBreakageRate
	} else {
		if product == 1 {
			unitRate = flLiquorBreakageRate
		} else {
			unitRate = flBeerBreakageRate
		}
	}
	return halfUp(grossTax*unitRate, rateScale)
}

// FloridaSlotMachineTax computes the monthly tax a licensed pari-mutuel facility in Miami-Dade or
// Broward pays on slot machine revenue: 34% from July 1, 2026 and 35% before.
//
// Law: s. 551.106(2)(a), Fla. Stat. (2026); ch. 2026-239, s. 36, Laws of Fla.
//
// Arguments:
//   - revenue: Cash and property received excluding nonredeemable credits, less cash, cash equivalents, credits and prizes paid to winners (cents)
//   - period: When the revenue was earned (0 From July 1 2026, 1 Before July 1 2026)
func FloridaSlotMachineTax(revenue, period int64) (int64, error) {
	if revenue < 0 || revenue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSlotMachineTax", "revenue", revenue, 0, 1_000_000_000_000}
	}
	if period < 0 || period > 1 {
		return 0, &RangeError{"FloridaSlotMachineTax", "period", period, 0, 1}
	}
	return floridaSlotMachineTax(revenue, period), nil
}

func floridaSlotMachineTax(revenue, period int64) int64 {
	var unitRate int64
	if period == 0 {
		unitRate = flSlotRate
	} else {
		unitRate = flSlotRateBeforeJuly2026
	}
	return halfUp(revenue*unitRate, rateScale)
}

// FloridaSlotMachineYearlyFees computes the annual slot licence renewal fee plus the $250,000
// compulsive gambling programme fee.
//
// Law: ss. 551.106(1)(a) and 551.118(3), Fla. Stat. (2026)
//
// Arguments:
//   - exempt: Does the commission’s renewal notice waive the yearly licence fee (0 No, 1 Yes)
func FloridaSlotMachineYearlyFees(exempt int64) (int64, error) {
	if exempt < 0 || exempt > 1 {
		return 0, &RangeError{"FloridaSlotMachineYearlyFees", "exempt", exempt, 0, 1}
	}
	return floridaSlotMachineYearlyFees(exempt), nil
}

func floridaSlotMachineYearlyFees(exempt int64) int64 {
	var licence int64
	if exempt == 1 {
		licence = 0
	} else {
		licence = flSlotLicenceFee
	}
	return licence + flSlotGamblingProgrammeFee
}

// FloridaSlotShortfallShare computes the surcharge each slot machine licensee owes when all licensees
// together paid less tax in a state fiscal year than in 2008-2009: the shortfall divided by the number
// of licensed facilities.
//
// Law: s. 551.106(2)(a), Fla. Stat. (2026)
//
// Arguments:
//   - baseTax: Tax all licensees paid for state fiscal year 2008-2009 (cents)
//   - yearTax: Tax all Broward and Miami-Dade licensees paid for the fiscal year (cents)
//   - facilities: Facilities licensed to operate slot machines in the year (whole number)
func FloridaSlotShortfallShare(baseTax, yearTax, facilities int64) (int64, error) {
	if baseTax < 0 || baseTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSlotShortfallShare", "baseTax", baseTax, 0, 1_000_000_000_000}
	}
	if yearTax < 0 || yearTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSlotShortfallShare", "yearTax", yearTax, 0, 1_000_000_000_000}
	}
	if facilities < 1 || facilities > 100 {
		return 0, &RangeError{"FloridaSlotShortfallShare", "facilities", facilities, 1, 100}
	}
	return floridaSlotShortfallShare(baseTax, yearTax, facilities), nil
}

func floridaSlotShortfallShare(baseTax, yearTax, facilities int64) int64 {
	return halfUp(max(0, baseTax-yearTax), facilities)
}

// FloridaCardroomTax computes the monthly tax a cardroom operator pays on gross receipts: 5% from July
// 1, 2026 and 8% before.
//
// Law: s. 849.086(13)(a), Fla. Stat. (2026); ch. 2026-239, s. 40, Laws of Fla.
//
// Arguments:
//   - receipts: Monthly receipts for participation in authorized games only (cents)
//   - period: When the revenue was earned (0 From July 1 2026, 1 Before July 1 2026)
func FloridaCardroomTax(receipts, period int64) (int64, error) {
	if receipts < 0 || receipts > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCardroomTax", "receipts", receipts, 0, 1_000_000_000_000}
	}
	if period < 0 || period > 1 {
		return 0, &RangeError{"FloridaCardroomTax", "period", period, 0, 1}
	}
	return floridaCardroomTax(receipts, period), nil
}

func floridaCardroomTax(receipts, period int64) int64 {
	var unitRate int64
	if period == 0 {
		unitRate = flCardroomRate
	} else {
		unitRate = flCardroomRateBeforeJuly2026
	}
	return halfUp(receipts*unitRate, rateScale)
}

// FloridaCardroomAdmissionTax computes the monthly admission tax for a cardroom with a separate
// entrance charge. Apply the 10-cent minimum to each admission before rounding the total once.
//
// Law: s. 849.086(13)(b)–(c), Fla. Stat. (2026)
//
// Arguments:
//   - people: Taxable admissions this month at one price, including complimentary guests at the usual charge and excluding authorized tax-free passes (whole number)
//   - charge: Separate cardroom admission charge per person, using the regular charge for complimentary guests (cents)
func FloridaCardroomAdmissionTax(people, charge int64) (int64, error) {
	if people < 0 || people > 100_000_000 {
		return 0, &RangeError{"FloridaCardroomAdmissionTax", "people", people, 0, 100_000_000}
	}
	if charge < 0 || charge > 10_000_000 {
		return 0, &RangeError{"FloridaCardroomAdmissionTax", "charge", charge, 0, 10_000_000}
	}
	return floridaCardroomAdmissionTax(people, charge), nil
}

func floridaCardroomAdmissionTax(people, charge int64) int64 {
	if charge == 0 {
		return 0
	}
	return halfUp(people*max(charge*(flCardroomAdmissionRate*100/rateScale), flCardroomAdmissionLeast*100), 100)
}

// FloridaCardroomTableFee computes the yearly licence fee of a cardroom, $1,000 for each table.
//
// Law: s. 849.086(5)(e), Fla. Stat. (2026)
//
// Arguments:
//   - tables: Tables to be operated (whole number)
func FloridaCardroomTableFee(tables int64) (int64, error) {
	if tables < 0 || tables > 10_000 {
		return 0, &RangeError{"FloridaCardroomTableFee", "tables", tables, 0, 10_000}
	}
	return floridaCardroomTableFee(tables), nil
}

func floridaCardroomTableFee(tables int64) int64 {
	return tables * flCardroomTableFee
}

// FloridaVehicleWarrantyFee computes the $2 fee a dealer or leasing company collects from the consumer
// on each new motor vehicle sold or leased.
//
// Law: s. 681.102(4), (10), (14), 681.117(1), Fla. Stat. (2026)
//
// Arguments:
//   - vehicles: Covered new vehicles sold or leased to qualifying consumers, excluding trucks over 10,000 pounds gross vehicle weight (whole number)
func FloridaVehicleWarrantyFee(vehicles int64) (int64, error) {
	if vehicles < 0 || vehicles > 1_000_000_000 {
		return 0, &RangeError{"FloridaVehicleWarrantyFee", "vehicles", vehicles, 0, 1_000_000_000}
	}
	return floridaVehicleWarrantyFee(vehicles), nil
}

func floridaVehicleWarrantyFee(vehicles int64) int64 {
	return vehicles * flVehicleWarrantyFee
}

// FloridaDealerPlateTax computes the yearly $27 use tax a motor vehicle dealer pays for each dealer
// licence plate, on top of the licence tax.
//
// Law: s. 212.0601(1), Fla. Stat. (2026)
//
// Arguments:
//   - plates: Dealer licence plates purchased under section 320.08(12), excluding repeat uses (whole number)
func FloridaDealerPlateTax(plates int64) (int64, error) {
	if plates < 0 || plates > 1_000_000_000 {
		return 0, &RangeError{"FloridaDealerPlateTax", "plates", plates, 0, 1_000_000_000}
	}
	return floridaDealerPlateTax(plates), nil
}

func floridaDealerPlateTax(plates int64) int64 {
	return plates * flDealerPlateTax
}

// FloridaFractionalAircraftTax computes sales or use tax, with county surtax, on a share in an
// aircraft under a fractional ownership programme. It is never more than $300.
//
// Law: s. 212.0597, Fla. Stat. (2026)
//
// Arguments:
//   - price: Total paid for the share, with monthly management or maintenance fees (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
func FloridaFractionalAircraftTax(price, surtaxRate int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaFractionalAircraftTax", "price", price, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaFractionalAircraftTax", "surtaxRate", surtaxRate, 0, 2_500}
	}
	return floridaFractionalAircraftTax(price, surtaxRate), nil
}

func floridaFractionalAircraftTax(price, surtaxRate int64) int64 {
	return min(floridaSalesTax(price, surtaxRate, 0), flFractionalAircraftCap)
}

// FloridaAsphaltTax computes use tax on asphalt a contractor makes for its own jobs: 6% and the county
// surtax on ingredients and their transport to the plant, plus an indexed amount per ton. Public works
// for a government do not bear the indexed amount.
//
// Law: s. 212.06(1)(c), Fla. Stat. (2026); TIP 26A01-02
//
// Arguments:
//   - ingredients: Cost of ingredients on which no tax was paid (cents)
//   - transport: Cost of bringing them to the plant on which no tax was paid (cents)
//   - surtaxRate: County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%) (per 100,000: 1% is 1000)
//   - tons: Tons of asphalt made, in hundredths (in hundredths: 12.5 is 1250)
//   - period: Month in which the asphalt is made (0 July 2026 to June 2027, 1 July 2025 to June 2026)
//   - publicWorks: Made for a federal or state or local government public works project (0 No, 1 Yes)
func FloridaAsphaltTax(ingredients, transport, surtaxRate, tons, period, publicWorks int64) (int64, error) {
	if ingredients < 0 || ingredients > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaAsphaltTax", "ingredients", ingredients, 0, 1_000_000_000_000}
	}
	if transport < 0 || transport > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaAsphaltTax", "transport", transport, 0, 1_000_000_000_000}
	}
	if surtaxRate < 0 || surtaxRate > 2_500 {
		return 0, &RangeError{"FloridaAsphaltTax", "surtaxRate", surtaxRate, 0, 2_500}
	}
	if tons < 0 || tons > 1_000_000_000 {
		return 0, &RangeError{"FloridaAsphaltTax", "tons", tons, 0, 1_000_000_000}
	}
	if period < 0 || period > 1 {
		return 0, &RangeError{"FloridaAsphaltTax", "period", period, 0, 1}
	}
	if publicWorks < 0 || publicWorks > 1 {
		return 0, &RangeError{"FloridaAsphaltTax", "publicWorks", publicWorks, 0, 1}
	}
	return floridaAsphaltTax(ingredients, transport, surtaxRate, tons, period, publicWorks), nil
}

func floridaAsphaltTax(ingredients, transport, surtaxRate, tons, period, publicWorks int64) int64 {
	var index int64
	if period == 0 {
		index = flAsphaltIndex2026
	} else {
		index = flAsphaltIndex2025
	}
	var perTon int64
	if publicWorks == 1 {
		perTon = 0
	} else {
		perTon = index
	}
	return halfUp((ingredients+transport)*(flSalesTaxRate+surtaxRate)+tons*perTon*1_000, rateScale)
}

// FloridaCommunicationsAllowance computes the part of the communications services tax a dealer keeps
// when it files and pays on time. The full allowance needs one of the address databases the statute
// approves.
//
// Law: ss. 202.22(6)(b) and 202.28(1), Fla. Stat. (2026)
//
// Arguments:
//   - taxDue: Tax due on the part of the return with this method (cents)
//   - method: How customer addresses are assigned to local governments (0 By an approved database or method, 1 By another method)
func FloridaCommunicationsAllowance(taxDue, method int64) (int64, error) {
	if taxDue < 0 || taxDue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCommunicationsAllowance", "taxDue", taxDue, 0, 1_000_000_000_000}
	}
	if method < 0 || method > 1 {
		return 0, &RangeError{"FloridaCommunicationsAllowance", "method", method, 0, 1}
	}
	return floridaCommunicationsAllowance(taxDue, method), nil
}

func floridaCommunicationsAllowance(taxDue, method int64) int64 {
	var unitRate int64
	if method == 0 {
		unitRate = flCommunicationsAllowance
	} else {
		unitRate = flCommunicationsAllowanceReduced
	}
	return halfUp(taxDue*unitRate, rateScale)
}

// FloridaStorageTankFee computes state registration fees for petroleum storage tanks. Aboveground
// hazardous substance tanks and mineral acid tanks have separate schedules with a $2,500 annual
// facility limit.
//
// Law: s. 376.303(1)(b)2., Fla. Stat. (2026)
//
// Arguments:
//   - newTanks: Tanks registered at a new facility (whole number)
//   - replacedTanks: Tanks replaced (whole number)
//   - renewedTanks: Tanks renewed on July 1 (whole number)
//   - lateTanks: Tanks with a payment more than 30 days late (whole number)
func FloridaStorageTankFee(newTanks, replacedTanks, renewedTanks, lateTanks int64) (int64, error) {
	if newTanks < 0 || newTanks > 1_000_000 {
		return 0, &RangeError{"FloridaStorageTankFee", "newTanks", newTanks, 0, 1_000_000}
	}
	if replacedTanks < 0 || replacedTanks > 1_000_000 {
		return 0, &RangeError{"FloridaStorageTankFee", "replacedTanks", replacedTanks, 0, 1_000_000}
	}
	if renewedTanks < 0 || renewedTanks > 1_000_000 {
		return 0, &RangeError{"FloridaStorageTankFee", "renewedTanks", renewedTanks, 0, 1_000_000}
	}
	if lateTanks < 0 || lateTanks > 1_000_000 {
		return 0, &RangeError{"FloridaStorageTankFee", "lateTanks", lateTanks, 0, 1_000_000}
	}
	return floridaStorageTankFee(newTanks, replacedTanks, renewedTanks, lateTanks), nil
}

func floridaStorageTankFee(newTanks, replacedTanks, renewedTanks, lateTanks int64) int64 {
	return newTanks*flTankRegistrationFee + replacedTanks*flTankReplacementFee + renewedTanks*flTankRenewalFee + lateTanks*flTankLateFee
}

// QuarterReemploymentWages computes the part of one quarter's pay that is still below the $7,000 a
// year on which Florida reemployment tax is due. This is the employee's share of line 4 of Form RT-6.
// Wages from a previous owner of the business count against the $7,000.
//
// Law: s. 443.1217(2)(a)2., Fla. Stat. (2026); Form RT-6, line 4
//
// Arguments:
//   - annualWages: One employee's pay for the year (cents)
//   - periods: Pay periods in the year (26 = every two weeks) (whole number)
//   - quarter: Quarter of the year (0 January to March, 1 April to June, 2 July to September, 3 October to December)
//   - predecessorWages: Paid to this employee earlier this year by the previous owner, if you took over the business and the employee came with it; otherwise 0 (cents)
func QuarterReemploymentWages(annualWages, periods, quarter, predecessorWages int64) (int64, error) {
	if annualWages < 0 || annualWages > 10_000_000_000 {
		return 0, &RangeError{"QuarterReemploymentWages", "annualWages", annualWages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"QuarterReemploymentWages", "periods", periods, 1, 366}
	}
	if quarter < 0 || quarter > 3 {
		return 0, &RangeError{"QuarterReemploymentWages", "quarter", quarter, 0, 3}
	}
	if predecessorWages < 0 || predecessorWages > 10_000_000_000 {
		return 0, &RangeError{"QuarterReemploymentWages", "predecessorWages", predecessorWages, 0, 10_000_000_000}
	}
	return quarterReemploymentWages(annualWages, periods, quarter, predecessorWages), nil
}

func quarterReemploymentWages(annualWages, periods, quarter, predecessorWages int64) int64 {
	return max(0, min(flReemploymentWageBase, predecessorWages+paidBefore(annualWages, periods, paydaysBefore(periods, quarter+1)))-min(flReemploymentWageBase, predecessorWages+paidBefore(annualWages, periods, paydaysBefore(periods, quarter))))
}

// FloridaReemploymentTaxQuarter computes the employer's assigned rate on the taxable wages of all
// employees for one quarter, rounded once.
//
// Law: s. 443.131(1)-(3), Fla. Stat. (2026); Form RT-6, line 5
//
// Arguments:
//   - taxableWages: Wages of all employees in the quarter that are below $7,000 a year each (cents)
//   - rate: Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan) (per 100,000: 1% is 1000)
func FloridaReemploymentTaxQuarter(taxableWages, rate int64) (int64, error) {
	if taxableWages < 0 || taxableWages > 1_000_000_000_000_000 {
		return 0, &RangeError{"FloridaReemploymentTaxQuarter", "taxableWages", taxableWages, 0, 1_000_000_000_000_000}
	}
	if rate < 0 || rate > 6_400 {
		return 0, &RangeError{"FloridaReemploymentTaxQuarter", "rate", rate, 0, 6_400}
	}
	return floridaReemploymentTaxQuarter(taxableWages, rate), nil
}

func floridaReemploymentTaxQuarter(taxableWages, rate int64) int64 {
	return halfUp(taxableWages*rate, rateScale)
}

// FloridaReemploymentTaxYear computes the four quarterly Florida reemployment taxes of a year added
// up. Each return is rounded once, on the taxable wages of all employees.
//
// Law: s. 443.131(1)-(3), Fla. Stat. (2026); Form RT-6, line 5
//
// Arguments:
//   - quarter1: Taxable wages of all employees, January to March (cents)
//   - quarter2: Taxable wages of all employees, April to June (cents)
//   - quarter3: Taxable wages of all employees, July to September (cents)
//   - quarter4: Taxable wages of all employees, October to December (cents)
//   - rate: Assigned tax rate per 100,000: 2700 (2.7%) for a new employer, otherwise from the yearly rate notice (0.1% to 5.4%, or 6.4% with a short-time compensation plan) (per 100,000: 1% is 1000)
func FloridaReemploymentTaxYear(quarter1, quarter2, quarter3, quarter4, rate int64) (int64, error) {
	if quarter1 < 0 || quarter1 > 1_000_000_000_000_000 {
		return 0, &RangeError{"FloridaReemploymentTaxYear", "quarter1", quarter1, 0, 1_000_000_000_000_000}
	}
	if quarter2 < 0 || quarter2 > 1_000_000_000_000_000 {
		return 0, &RangeError{"FloridaReemploymentTaxYear", "quarter2", quarter2, 0, 1_000_000_000_000_000}
	}
	if quarter3 < 0 || quarter3 > 1_000_000_000_000_000 {
		return 0, &RangeError{"FloridaReemploymentTaxYear", "quarter3", quarter3, 0, 1_000_000_000_000_000}
	}
	if quarter4 < 0 || quarter4 > 1_000_000_000_000_000 {
		return 0, &RangeError{"FloridaReemploymentTaxYear", "quarter4", quarter4, 0, 1_000_000_000_000_000}
	}
	if rate < 0 || rate > 6_400 {
		return 0, &RangeError{"FloridaReemploymentTaxYear", "rate", rate, 0, 6_400}
	}
	return floridaReemploymentTaxYear(quarter1, quarter2, quarter3, quarter4, rate), nil
}

func floridaReemploymentTaxYear(quarter1, quarter2, quarter3, quarter4, rate int64) int64 {
	return floridaReemploymentTaxQuarter(quarter1, rate) + floridaReemploymentTaxQuarter(quarter2, rate) + floridaReemploymentTaxQuarter(quarter3, rate) + floridaReemploymentTaxQuarter(quarter4, rate)
}

// FloridaInstallmentFromLastYear computes one of four equal instalments of the tax on last year's
// income at this year's rate. Odd cents go into the earliest instalments. A corporation that pays them
// on time owes no penalty or interest for underpayment, whatever this year's tax turns out to be.
//
// Law: ss. 220.33(1), 220.34(2)(d)1., Fla. Stat. (2026)
//
// Arguments:
//   - priorTax: Tax on last year's income at this year's rate (cents)
//   - number: Which instalment, 1 to 4 (whole number)
//
// Applies only if:
//   - The corporation filed a Florida return for last year, and that was a full tax year or was short only because the accounting period changed (s. 220.34(2)(d)1., Fla. Stat. (2026); Form F-2220, instructions)
func FloridaInstallmentFromLastYear(priorTax, number int64) (int64, error) {
	if priorTax < 0 || priorTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaInstallmentFromLastYear", "priorTax", priorTax, 0, 1_000_000_000_000}
	}
	if number < 1 || number > 4 {
		return 0, &RangeError{"FloridaInstallmentFromLastYear", "number", number, 1, 4}
	}
	return floridaInstallmentFromLastYear(priorTax, number), nil
}

func floridaInstallmentFromLastYear(priorTax, number int64) int64 {
	return ceilDiv(priorTax*number, flEstimatedTaxInstallments) - ceilDiv(priorTax*(number-1), flEstimatedTaxInstallments)
}
