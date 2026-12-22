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

// FloridaUseTax computes use tax a business owes on a purchase on which no Florida tax was charged:
// the tax a Florida sale would have borne, less like tax lawfully paid to another state, never below
// zero.
//
// Law: ss. 212.05(1)(b), 212.06(7), 212.12(10), Fla. Stat. (2026)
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
func FloridaSalesTaxLatePenalty(tax int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaSalesTaxLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	return floridaSalesTaxLatePenalty(tax), nil
}

func floridaSalesTaxLatePenalty(tax int64) int64 {
	return max(flSalesLatePenaltyMinimum, halfUp(tax*flSalesLatePenaltyRate, rateScale))
}

// FloridaUndisclosedSalesTaxPenalty computes the penalty on sales tax that was left off the return:
// 10% for each 30 days or part of 30 days, at most 50%. Interest is separate.
//
// Law: s. 212.12(2)(b), Fla. Stat. (2026)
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

// FloridaBoatTax computes sales or use tax on one boat, or on one boat repair, with the county surtax
// on the first $5,000. The total is limited to $18,000 for a sale or use and to $60,000 for a repair.
//
// Law: ss. 212.05(5), 212.05(1)(a), 212.054(2)(b)1., Fla. Stat. (2026)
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

// FloridaRemoteSellerMustRegister computes whether an out-of-state seller must collect Florida sales
// tax: 1 if its taxable remote sales into Florida in the previous calendar year exceeded $100,000,
// otherwise 0.
//
// Law: s. 212.0596(1)(b) and (2), Fla. Stat. (2026)
func FloridaRemoteSellerMustRegister(remoteSales int64) (int64, error) {
	if remoteSales < 0 || remoteSales > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaRemoteSellerMustRegister", "remoteSales", remoteSales, 0, 1_000_000_000_000}
	}
	return floridaRemoteSellerMustRegister(remoteSales), nil
}

func floridaRemoteSellerMustRegister(remoteSales int64) int64 {
	if remoteSales <= flRemoteSellerThreshold {
		return 0
	}
	return 1
}

// FloridaRentalCarSurcharge computes the daily surcharge on renting a passenger car: $2 a day from a
// rental company and $1 a day through a peer-to-peer program, for at most 30 days; $1 per use for a
// car-sharing member under 24 hours, otherwise $2 a day. A day is 24 consecutive hours and a started
// day counts. The surcharge is itself subject to sales tax.
//
// Law: s. 212.0606(2)-(4), Fla. Stat. (2026); Rule 12A-16.002, F.A.C.
func FloridaRentalCarSurcharge(minutes, kind int64) (int64, error) {
	if minutes < 1 || minutes > 5_270_400 {
		return 0, &RangeError{"FloridaRentalCarSurcharge", "minutes", minutes, 1, 5_270_400}
	}
	if kind < 0 || kind > 2 {
		return 0, &RangeError{"FloridaRentalCarSurcharge", "kind", kind, 0, 2}
	}
	return floridaRentalCarSurcharge(minutes, kind), nil
}

func floridaRentalCarSurcharge(minutes, kind int64) int64 {
	days := ceilDiv(minutes, flRentalCarDayHours*60)
	if kind == 0 {
		return flRentalCarPerDay * min(days, flRentalCarMaxDays)
	}
	if kind == 1 {
		return flPeerCarPerDay * min(days, flRentalCarMaxDays)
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
// at retail.
//
// Law: s. 403.7185(1), Fla. Stat. (2026)
func FloridaBatteryFee(count int64) (int64, error) {
	if count < 0 || count > 1_000_000_000 {
		return 0, &RangeError{"FloridaBatteryFee", "count", count, 0, 1_000_000_000}
	}
	return floridaBatteryFee(count), nil
}

func floridaBatteryFee(count int64) int64 {
	return halfUp(count*flBatteryFee, microsPerCent)
}

// FloridaPrepaidWirelessFee computes the 40-cent emergency-call fee on each retail sale of prepaid
// wireless service.
//
// Law: s. 365.172(8)(f) and (9)(a), Fla. Stat. (2026)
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
// government-owned property, before the early payment discount. Nothing is due if the tax is under
// $60.
//
// Law: Rules 12C-2.005(1), 12C-2.010(1), F.A.C.; TIP 26C02-01; 2026 Florida Tax Handbook
func FloridaLeaseholdIntangibleTax(yearlyRent, years int64) (int64, error) {
	if yearlyRent < 0 || yearlyRent > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaLeaseholdIntangibleTax", "yearlyRent", yearlyRent, 0, 1_000_000_000_000}
	}
	if years < 1 || years > 100 {
		return 0, &RangeError{"FloridaLeaseholdIntangibleTax", "years", years, 1, 100}
	}
	return floridaLeaseholdIntangibleTax(yearlyRent, years), nil
}

func floridaLeaseholdIntangibleTax(yearlyRent, years int64) int64 {
	tax := halfUp(floridaLeaseholdValue(yearlyRent, years)*flLeaseholdIntangibleRate, rateScale)
	if flLeaseholdMinimumTax <= tax {
		return tax
	}
	return 0
}

// FloridaLeaseholdTaxPayment computes what to pay for the annual intangible tax on a lease of
// government property: the tax less 4% in January or February, 3% in March, 2% in April, 1% in May and
// nothing in June.
//
// Law: Rule 12C-2.005(1)(a)3., F.A.C.
func FloridaLeaseholdTaxPayment(tax, month int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaLeaseholdTaxPayment", "tax", tax, 0, 1_000_000_000_000}
	}
	if month < 0 || month > 4 {
		return 0, &RangeError{"FloridaLeaseholdTaxPayment", "month", month, 0, 4}
	}
	return floridaLeaseholdTaxPayment(tax, month), nil
}

func floridaLeaseholdTaxPayment(tax, month int64) int64 {
	var discount int64
	if month == 4 {
		discount = 0
	} else {
		if month == 0 {
			discount = flLeaseholdDiscountFebruary
		} else {
			if month == 1 {
				discount = flLeaseholdDiscountMarch
			} else {
				if month == 2 {
					discount = flLeaseholdDiscountApril
				} else {
					discount = flLeaseholdDiscountMay
				}
			}
		}
	}
	return tax - halfUp(tax*discount, rateScale)
}

// FloridaCommunicationsTax computes the state's tax on phone, mobile, video and satellite service,
// including the gross receipts tax: 7.44% in general, 2.37% on a home landline, 11.44% on satellite.
// The local tax is separate.
//
// Law: ss. 202.12(1), 202.125(1), 202.16(3), 203.01(1)(b)2. and 3., Fla. Stat. (2026)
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

// FloridaLocalCommunicationsTax computes the city or county communications services tax on one charge,
// always rounded on its own. Satellite service bears no local tax.
//
// Law: ss. 202.19, 202.16(3)(b), Fla. Stat. (2026)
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
// period: tax times days late times the daily factor, to the nearest cent. If the lateness spans
// several periods, call once per period and add.
//
// Law: s. 213.235, Fla. Stat. (2026); Rule 12-3.0015, F.A.C.; TIP 26ADM-06
func FloridaInterest(tax, days, period int64) (int64, error) {
	if tax < 0 || tax > 10_000_000_000 {
		return 0, &RangeError{"FloridaInterest", "tax", tax, 0, 10_000_000_000}
	}
	if days < 0 || days > 366 {
		return 0, &RangeError{"FloridaInterest", "days", days, 0, 366}
	}
	if period < 0 || period > 3 {
		return 0, &RangeError{"FloridaInterest", "period", period, 0, 3}
	}
	return floridaInterest(tax, days, period), nil
}

func floridaInterest(tax, days, period int64) int64 {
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
	return halfUp(tax*days*floridaDailyInterestFactor(annualRate, flInterestYearDays), flNineDecimals)
}

// FloridaCollectionFee computes the fee added when a tax bill is still unpaid 90 days after the first
// notice: 10% of the tax, penalty and interest still owed, at least $10.
//
// Law: s. 213.24(3), Fla. Stat. (2026)
func FloridaCollectionFee(unpaid int64) (int64, error) {
	if unpaid < 0 || unpaid > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCollectionFee", "unpaid", unpaid, 0, 1_000_000_000_000}
	}
	return floridaCollectionFee(unpaid), nil
}

func floridaCollectionFee(unpaid int64) int64 {
	return max(flCollectionFeeMinimum, halfUp(unpaid*flCollectionFeeRate, rateScale))
}

// FloridaCorporateInstallment computes one of the four equal instalments of estimated Florida
// corporate income tax; zero if the estimate is $2,500 or less. Odd cents are spread so that the four
// instalments add up to the estimate.
//
// Law: ss. 220.24(1), 220.33(1), Fla. Stat. (2026)
func FloridaCorporateInstallment(estimate, number int64) (int64, error) {
	if estimate < 0 || estimate > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateInstallment", "estimate", estimate, 0, 1_000_000_000_000}
	}
	if number < 1 || number > 4 {
		return 0, &RangeError{"FloridaCorporateInstallment", "number", number, 1, 4}
	}
	return floridaCorporateInstallment(estimate, number), nil
}

func floridaCorporateInstallment(estimate, number int64) int64 {
	if estimate <= flEstimatedTaxThreshold {
		return 0
	}
	return halfUp(estimate*number, flEstimatedTaxInstallments) - halfUp(estimate*(number-1), flEstimatedTaxInstallments)
}

// FloridaCorporateUnderpayment computes how much one of four instalments fell short: a quarter of 90%
// of the tax on the return, less what was paid by the due date. Ignores the prior-year exception.
//
// Law: s. 220.34(2)(b), Fla. Stat. (2026)
func FloridaCorporateUnderpayment(finalTax, paid int64) (int64, error) {
	if finalTax < 0 || finalTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateUnderpayment", "finalTax", finalTax, 0, 1_000_000_000_000}
	}
	if paid < 0 || paid > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaCorporateUnderpayment", "paid", paid, 0, 1_000_000_000_000}
	}
	return floridaCorporateUnderpayment(finalTax, paid), nil
}

func floridaCorporateUnderpayment(finalTax, paid int64) int64 {
	return max(0, halfUp(finalTax*flEstimatedTaxRequiredShare, flEstimatedTaxInstallments*rateScale)-paid)
}

// FloridaEstimatedTaxPenalty computes the penalty on an underpaid instalment of Florida corporate
// income tax: 12% a year for the days it was short. Interest comes on top.
//
// Law: s. 220.34(2)(a), Fla. Stat. (2026)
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

// FloridaEstimatedTaxInterest computes interest on an underpaid instalment of Florida corporate income
// tax at the 12% a year written in the statute. Form F-2220 uses the floating rate instead: see
// FloridaInterest.
//
// Law: s. 220.34(2)(a), Fla. Stat. (2026)
func FloridaEstimatedTaxInterest(underpayment, days int64) (int64, error) {
	if underpayment < 0 || underpayment > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaEstimatedTaxInterest", "underpayment", underpayment, 0, 1_000_000_000_000}
	}
	if days < 0 || days > 500 {
		return 0, &RangeError{"FloridaEstimatedTaxInterest", "days", days, 0, 500}
	}
	return floridaEstimatedTaxInterest(underpayment, days), nil
}

func floridaEstimatedTaxInterest(underpayment, days int64) int64 {
	return halfUp(underpayment*days*flEstimatedTaxInterestRate, rateScale*flInterestYearDays)
}

// FloridaCorporateLatePenaltyOnTax computes the penalty for a late Florida corporate return on which
// tax is due: 10% of the unpaid tax for each month or part of a month, at most 50%.
//
// Law: s. 220.801(1), Fla. Stat. (2026)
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
// days or part of 30 days, at most 50%, and at least $10. Interest is separate.
//
// Law: s. 201.17(2)(b), Fla. Stat. (2026)
func FloridaStampTaxLatePenalty(tax, days int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaStampTaxLatePenalty", "tax", tax, 0, 1_000_000_000_000}
	}
	if days < 0 || days > 36_500 {
		return 0, &RangeError{"FloridaStampTaxLatePenalty", "days", days, 0, 36_500}
	}
	return floridaStampTaxLatePenalty(tax, days), nil
}

func floridaStampTaxLatePenalty(tax, days int64) int64 {
	if days <= 0 {
		return 0
	}
	return max(flStampLateMinimum, halfUp(tax*min(ceilDiv(days, max(1, flStampLateDays))*flStampLateRate, flStampLateCeiling), rateScale))
}

// FloridaGrossReceiptsLatePenalty computes the penalty on utility gross receipts tax reported and paid
// late: 10% for each 30 days or part of 30 days, at most 50%, and at least $10.
//
// Law: s. 203.01(2)(a), Fla. Stat. (2026)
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
// 10% (2026 roll) or 5% (2027 roll). After a sale or a major improvement the cap does not apply; use
// market value.
//
// Law: ss. 193.1554, 193.1555, Fla. Stat. (2026); art. VII, s. 4(g) and (h), Fla. Const. (as amended
// November 3, 2026)
func FloridaNonHomesteadAssessedValue(justValue, priorAssessed, roll int64) (int64, error) {
	if justValue < 0 || justValue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaNonHomesteadAssessedValue", "justValue", justValue, 0, 1_000_000_000_000}
	}
	if priorAssessed < 0 || priorAssessed > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaNonHomesteadAssessedValue", "priorAssessed", priorAssessed, 0, 1_000_000_000_000}
	}
	if roll < 0 || roll > 1 {
		return 0, &RangeError{"FloridaNonHomesteadAssessedValue", "roll", roll, 0, 1}
	}
	return floridaNonHomesteadAssessedValue(justValue, priorAssessed, roll), nil
}

func floridaNonHomesteadAssessedValue(justValue, priorAssessed, roll int64) int64 {
	var cap int64
	if roll == 0 {
		cap = flNonHomesteadCap2026
	} else {
		cap = flNonHomesteadCap2027
	}
	return min(justValue, priorAssessed+halfUp(priorAssessed*cap, rateScale))
}

// FloridaTangiblePropertyTax computes the property tax one authority levies on the business equipment
// at one site, after the $25,000 exemption.
//
// Law: ss. 192.001(6), 196.183(1), Fla. Stat. (2026)
func FloridaTangiblePropertyTax(assessedValue, millage int64) (int64, error) {
	if assessedValue < 0 || assessedValue > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaTangiblePropertyTax", "assessedValue", assessedValue, 0, 1_000_000_000_000}
	}
	if millage < 0 || millage > 1_000_000 {
		return 0, &RangeError{"FloridaTangiblePropertyTax", "millage", millage, 0, 1_000_000}
	}
	return floridaTangiblePropertyTax(assessedValue, millage), nil
}

func floridaTangiblePropertyTax(assessedValue, millage int64) int64 {
	return floridaPropertyLevy(floridaTangibleTaxableValue(assessedValue), millage)
}

// FloridaTangibleNoReturnPenalty computes the penalty for filing no tangible personal property return
// for a year: 25% of that year's tax.
//
// Law: s. 193.072(1)(a), Fla. Stat. (2026)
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
// January, 1% in February and none in March. For a February of 28 days.
//
// Law: s. 197.162(1), Fla. Stat. (2026); Rule 12D-13.002(4), F.A.C.
func FloridaPropertyDiscountRate(noticeDay, payDay int64) (int64, error) {
	if noticeDay < 1 || noticeDay > 121 {
		return 0, &RangeError{"FloridaPropertyDiscountRate", "noticeDay", noticeDay, 1, 121}
	}
	if payDay < 1 || payDay > 151 {
		return 0, &RangeError{"FloridaPropertyDiscountRate", "payDay", payDay, 1, 151}
	}
	return floridaPropertyDiscountRate(noticeDay, payDay), nil
}

func floridaPropertyDiscountRate(noticeDay, payDay int64) int64 {
	if payDay <= max(30, noticeDay+(flPropertyDiscountNoticeDays-1)) {
		return flPropertyDiscountNovember
	}
	if payDay <= 61 {
		return flPropertyDiscountDecember
	}
	if payDay <= 92 {
		return flPropertyDiscountJanuary
	}
	if payDay <= 120 {
		return flPropertyDiscountFebruary
	}
	return flPropertyDiscountMarch
}

// FloridaPropertyTaxPayment computes what to pay on a property tax bill on a given day from November
// to March: the tax less the discount for that day, the discount being rounded to the nearest cent.
//
// Law: s. 197.162(1), Fla. Stat. (2026); Rule 12D-13.002(4), F.A.C.
func FloridaPropertyTaxPayment(tax, noticeDay, payDay int64) (int64, error) {
	if tax < 0 || tax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPropertyTaxPayment", "tax", tax, 0, 1_000_000_000_000}
	}
	if noticeDay < 1 || noticeDay > 121 {
		return 0, &RangeError{"FloridaPropertyTaxPayment", "noticeDay", noticeDay, 1, 121}
	}
	if payDay < 1 || payDay > 151 {
		return 0, &RangeError{"FloridaPropertyTaxPayment", "payDay", payDay, 1, 151}
	}
	return floridaPropertyTaxPayment(tax, noticeDay, payDay), nil
}

func floridaPropertyTaxPayment(tax, noticeDay, payDay int64) int64 {
	return tax - halfUp(tax*floridaPropertyDiscountRate(noticeDay, payDay), rateScale)
}

// FloridaPropertyInstallment computes one payment of the property tax instalment plan: a quarter of
// last year's tax less 6% in June and 4.5% in September; a quarter plus half of the change in tax,
// less 3% in December and without discount in March. For taxes estimated above $100.
//
// Law: s. 197.222(1), Fla. Stat. (2026)
func FloridaPropertyInstallment(priorTax, actualTax, number int64) (int64, error) {
	if priorTax < 0 || priorTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPropertyInstallment", "priorTax", priorTax, 0, 1_000_000_000_000}
	}
	if actualTax < 0 || actualTax > 1_000_000_000_000 {
		return 0, &RangeError{"FloridaPropertyInstallment", "actualTax", actualTax, 0, 1_000_000_000_000}
	}
	if number < 1 || number > 4 {
		return 0, &RangeError{"FloridaPropertyInstallment", "number", number, 1, 4}
	}
	return floridaPropertyInstallment(priorTax, actualTax, number), nil
}

func floridaPropertyInstallment(priorTax, actualTax, number int64) int64 {
	if number == 1 {
		return halfUp(priorTax*(rateScale-flInstallmentDiscountJune), 4*rateScale)
	}
	if number == 2 {
		return halfUp(priorTax*(rateScale-flInstallmentDiscountSeptember), 4*rateScale)
	}
	if number == 3 {
		return halfUp(max(0, 2*actualTax-priorTax)*(rateScale-flInstallmentDiscountDecember), 4*rateScale)
	}
	return halfUp(max(0, 2*actualTax-priorTax), 4)
}

// FloridaPropertyDelinquencyInterest computes interest on property tax still unpaid on April 1: 18% a
// year, counted by calendar months from the first day of each month. For real property, before a tax
// certificate is sold, at least 3% of the tax.
//
// Law: s. 197.172(1), (3) and (4), Fla. Stat. (2026)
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
// May 1. Nonprofit corporations owe neither of the last two.
//
// Law: ss. 605.0213(5), 607.0122(17), 607.193, 617.0122(17), 620.1109(7), Fla. Stat. (2026)
func FloridaAnnualReportFee(entity, late int64) (int64, error) {
	if entity < 0 || entity > 3 {
		return 0, &RangeError{"FloridaAnnualReportFee", "entity", entity, 0, 3}
	}
	if late < 0 || late > 1 {
		return 0, &RangeError{"FloridaAnnualReportFee", "late", late, 0, 1}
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
	if entity == 3 {
		return filing
	}
	return filing + flAnnualReportSupplement + late*flAnnualReportLateCharge
}
