// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// Results that combine several taxes.

// PaycheckTaxesWithheld computes federal income tax, Social Security, Medicare and Additional Medicare
// Tax withheld from one paycheck. Florida and Miami-Dade have no wage tax on employees.
//
// Law: IRC 3101, 3102, 3402(a)
//
// Arguments:
//   - wages: Taxable wages this pay period (line 1a) (cents)
//   - periods: Pay periods per year (line 1b): 52 weekly, 26 biweekly, 24 semimonthly, 12 monthly (whole number)
//   - status: Filing status, Form W-4 Step 1(c) (0 Single or married filing separately, 1 Married filing jointly, 2 Head of household)
//   - box: 1 if the box in Form W-4 Step 2 is checked (0 no, 1 yes)
//   - otherIncome: Form W-4 Step 4(a), other income, per year (cents)
//   - deductions: Form W-4 Step 4(b), deductions, per year (cents)
//   - credits: Form W-4 Step 3, dependents and credits, per year (cents)
//   - extra: Form W-4 Step 4(c), extra withholding each pay period (cents)
//   - ytdWages: Wages already paid to this employee this year by this employer (cents)
func PaycheckTaxesWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"PaycheckTaxesWithheld", "wages", wages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"PaycheckTaxesWithheld", "periods", periods, 1, 366}
	}
	if status < 0 || status > 2 {
		return 0, &RangeError{"PaycheckTaxesWithheld", "status", status, 0, 2}
	}
	if box < 0 || box > 1 {
		return 0, &RangeError{"PaycheckTaxesWithheld", "box", box, 0, 1}
	}
	if otherIncome < 0 || otherIncome > 10_000_000_000 {
		return 0, &RangeError{"PaycheckTaxesWithheld", "otherIncome", otherIncome, 0, 10_000_000_000}
	}
	if deductions < 0 || deductions > 10_000_000_000 {
		return 0, &RangeError{"PaycheckTaxesWithheld", "deductions", deductions, 0, 10_000_000_000}
	}
	if credits < 0 || credits > 10_000_000_000 {
		return 0, &RangeError{"PaycheckTaxesWithheld", "credits", credits, 0, 10_000_000_000}
	}
	if extra < 0 || extra > 10_000_000_000 {
		return 0, &RangeError{"PaycheckTaxesWithheld", "extra", extra, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"PaycheckTaxesWithheld", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	return paycheckTaxesWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages), nil
}

func paycheckTaxesWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages int64) int64 {
	return federalIncomeTaxWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra) + socialSecurityEmployee(wages, ytdWages) + medicareEmployee(wages) + additionalMedicareWithheld(wages, ytdWages)
}

// NetPay computes wages less all taxes withheld, never below zero. Deductions agreed with the employee
// (insurance, retirement) are not included.
//
// Law: IRC 3101, 3102, 3402(a)
//
// Arguments:
//   - wages: Taxable wages this pay period (line 1a) (cents)
//   - periods: Pay periods per year (line 1b): 52 weekly, 26 biweekly, 24 semimonthly, 12 monthly (whole number)
//   - status: Filing status, Form W-4 Step 1(c) (0 Single or married filing separately, 1 Married filing jointly, 2 Head of household)
//   - box: 1 if the box in Form W-4 Step 2 is checked (0 no, 1 yes)
//   - otherIncome: Form W-4 Step 4(a), other income, per year (cents)
//   - deductions: Form W-4 Step 4(b), deductions, per year (cents)
//   - credits: Form W-4 Step 3, dependents and credits, per year (cents)
//   - extra: Form W-4 Step 4(c), extra withholding each pay period (cents)
//   - ytdWages: Wages already paid to this employee this year by this employer (cents)
func NetPay(wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"NetPay", "wages", wages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"NetPay", "periods", periods, 1, 366}
	}
	if status < 0 || status > 2 {
		return 0, &RangeError{"NetPay", "status", status, 0, 2}
	}
	if box < 0 || box > 1 {
		return 0, &RangeError{"NetPay", "box", box, 0, 1}
	}
	if otherIncome < 0 || otherIncome > 10_000_000_000 {
		return 0, &RangeError{"NetPay", "otherIncome", otherIncome, 0, 10_000_000_000}
	}
	if deductions < 0 || deductions > 10_000_000_000 {
		return 0, &RangeError{"NetPay", "deductions", deductions, 0, 10_000_000_000}
	}
	if credits < 0 || credits > 10_000_000_000 {
		return 0, &RangeError{"NetPay", "credits", credits, 0, 10_000_000_000}
	}
	if extra < 0 || extra > 10_000_000_000 {
		return 0, &RangeError{"NetPay", "extra", extra, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"NetPay", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	return netPay(wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages), nil
}

func netPay(wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages int64) int64 {
	return wages - min(wages, paycheckTaxesWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra, ytdWages))
}

// EmployerPayrollTaxes computes Social Security, Medicare, federal unemployment (FUTA) and Florida
// reemployment tax the employer pays on top of the wages of one paycheck.
//
// Law: IRC 3111, 3301; s. 443.131, Fla. Stat. (2026)
//
// Arguments:
//   - wages: Taxable wages in this paycheck (cents)
//   - ytdWages: Wages already paid to this employee this year by this employer (cents)
//   - futaCreditReduction: FUTA credit reduction per 100,000; zero for Florida in 2026 (per 100,000: 1% is 1000)
//   - reemploymentRate: Florida reemployment tax rate per 100,000: 2700 for a new employer (per 100,000: 1% is 1000)
func EmployerPayrollTaxes(wages, ytdWages, futaCreditReduction, reemploymentRate int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"EmployerPayrollTaxes", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"EmployerPayrollTaxes", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	if futaCreditReduction < 0 || futaCreditReduction > 5_400 {
		return 0, &RangeError{"EmployerPayrollTaxes", "futaCreditReduction", futaCreditReduction, 0, 5_400}
	}
	if reemploymentRate < 100 || reemploymentRate > 6_400 {
		return 0, &RangeError{"EmployerPayrollTaxes", "reemploymentRate", reemploymentRate, 100, 6_400}
	}
	return employerPayrollTaxes(wages, ytdWages, futaCreditReduction, reemploymentRate), nil
}

func employerPayrollTaxes(wages, ytdWages, futaCreditReduction, reemploymentRate int64) int64 {
	return socialSecurityEmployer(wages, ytdWages) + medicareEmployer(wages) + futaTax(wages, ytdWages, futaCreditReduction) + floridaReemploymentTax(wages, ytdWages, reemploymentRate)
}

// FederalCorporateTaxAfterFlorida computes the 21% federal corporate income tax on income left after
// deducting the Florida corporate income tax, for a full year with the whole $50,000 Florida exemption
// and no nonbusiness income.
//
// Law: IRC 11(b), 164(a)(3); s. 220.13(1)(a)1., Fla. Stat. (2026)
//
// Arguments:
//   - income: Adjusted federal income: federal taxable income with Florida additions (including Florida tax deducted) and subtractions (cents)
//   - fraction: Apportionment fraction to six decimals; 1,000,000 for a corporation doing business only in Florida (millionths: 1,000,000 is all)
func FederalCorporateTaxAfterFlorida(income, fraction int64) (int64, error) {
	if income < -1_000_000_000_000 || income > 1_000_000_000_000 {
		return 0, &RangeError{"FederalCorporateTaxAfterFlorida", "income", income, -1_000_000_000_000, 1_000_000_000_000}
	}
	if fraction < 0 || fraction > 1_000_000 {
		return 0, &RangeError{"FederalCorporateTaxAfterFlorida", "fraction", fraction, 0, 1_000_000}
	}
	return federalCorporateTaxAfterFlorida(income, fraction), nil
}

func federalCorporateTaxAfterFlorida(income, fraction int64) int64 {
	return federalCorporateIncomeTax(income - floridaCorporateIncomeTax(income, fraction, 0, 0, 0))
}

// CorporateIncomeTaxesCombined computes Florida corporate income tax plus the federal tax on what
// remains after it.
//
// Law: IRC 11(b), 164(a)(3); s. 220.13(1)(a)1., Fla. Stat. (2026)
//
// Arguments:
//   - income: Adjusted federal income: federal taxable income with Florida additions (including Florida tax deducted) and subtractions (cents)
//   - fraction: Apportionment fraction to six decimals; 1,000,000 for a corporation doing business only in Florida (millionths: 1,000,000 is all)
func CorporateIncomeTaxesCombined(income, fraction int64) (int64, error) {
	if income < -1_000_000_000_000 || income > 1_000_000_000_000 {
		return 0, &RangeError{"CorporateIncomeTaxesCombined", "income", income, -1_000_000_000_000, 1_000_000_000_000}
	}
	if fraction < 0 || fraction > 1_000_000 {
		return 0, &RangeError{"CorporateIncomeTaxesCombined", "fraction", fraction, 0, 1_000_000}
	}
	return corporateIncomeTaxesCombined(income, fraction), nil
}

func corporateIncomeTaxesCombined(income, fraction int64) int64 {
	return floridaCorporateIncomeTax(income, fraction, 0, 0, 0) + federalCorporateTaxAfterFlorida(income, fraction)
}
