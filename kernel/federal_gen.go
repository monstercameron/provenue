// Code generated from the Lean proofs by `make generate`. DO NOT EDIT.

package kernel

// Federal taxes.

// withholdStdMfj computes the annual tentative withholding for married filing jointly, standard
// schedule, in units of 1/100,000 cent (Pub. 15-T, Worksheet 1A, lines 2a to 2g).
func withholdStdMfj(annual int64) int64 {
	if stdMfjFrom7 <= annual {
		return stdMfjBase7*rateScale + (annual-stdMfjFrom7)*stdMfjRate7
	}
	if stdMfjFrom6 <= annual {
		return stdMfjBase6*rateScale + (annual-stdMfjFrom6)*stdMfjRate6
	}
	if stdMfjFrom5 <= annual {
		return stdMfjBase5*rateScale + (annual-stdMfjFrom5)*stdMfjRate5
	}
	if stdMfjFrom4 <= annual {
		return stdMfjBase4*rateScale + (annual-stdMfjFrom4)*stdMfjRate4
	}
	if stdMfjFrom3 <= annual {
		return stdMfjBase3*rateScale + (annual-stdMfjFrom3)*stdMfjRate3
	}
	if stdMfjFrom2 <= annual {
		return stdMfjBase2*rateScale + (annual-stdMfjFrom2)*stdMfjRate2
	}
	if stdMfjFrom1 <= annual {
		return stdMfjBase1*rateScale + (annual-stdMfjFrom1)*stdMfjRate1
	}
	return 0
}

// withholdStdSingle computes the annual tentative withholding for single or married filing separately,
// standard schedule, in units of 1/100,000 cent (Pub. 15-T, Worksheet 1A, lines 2a to 2g).
func withholdStdSingle(annual int64) int64 {
	if stdSingleFrom7 <= annual {
		return stdSingleBase7*rateScale + (annual-stdSingleFrom7)*stdSingleRate7
	}
	if stdSingleFrom6 <= annual {
		return stdSingleBase6*rateScale + (annual-stdSingleFrom6)*stdSingleRate6
	}
	if stdSingleFrom5 <= annual {
		return stdSingleBase5*rateScale + (annual-stdSingleFrom5)*stdSingleRate5
	}
	if stdSingleFrom4 <= annual {
		return stdSingleBase4*rateScale + (annual-stdSingleFrom4)*stdSingleRate4
	}
	if stdSingleFrom3 <= annual {
		return stdSingleBase3*rateScale + (annual-stdSingleFrom3)*stdSingleRate3
	}
	if stdSingleFrom2 <= annual {
		return stdSingleBase2*rateScale + (annual-stdSingleFrom2)*stdSingleRate2
	}
	if stdSingleFrom1 <= annual {
		return stdSingleBase1*rateScale + (annual-stdSingleFrom1)*stdSingleRate1
	}
	return 0
}

// withholdStdHoh computes the annual tentative withholding for head of household, standard schedule,
// in units of 1/100,000 cent (Pub. 15-T, Worksheet 1A, lines 2a to 2g).
func withholdStdHoh(annual int64) int64 {
	if stdHohFrom7 <= annual {
		return stdHohBase7*rateScale + (annual-stdHohFrom7)*stdHohRate7
	}
	if stdHohFrom6 <= annual {
		return stdHohBase6*rateScale + (annual-stdHohFrom6)*stdHohRate6
	}
	if stdHohFrom5 <= annual {
		return stdHohBase5*rateScale + (annual-stdHohFrom5)*stdHohRate5
	}
	if stdHohFrom4 <= annual {
		return stdHohBase4*rateScale + (annual-stdHohFrom4)*stdHohRate4
	}
	if stdHohFrom3 <= annual {
		return stdHohBase3*rateScale + (annual-stdHohFrom3)*stdHohRate3
	}
	if stdHohFrom2 <= annual {
		return stdHohBase2*rateScale + (annual-stdHohFrom2)*stdHohRate2
	}
	if stdHohFrom1 <= annual {
		return stdHohBase1*rateScale + (annual-stdHohFrom1)*stdHohRate1
	}
	return 0
}

// withholdBoxMfj computes the annual tentative withholding for married filing jointly, Step 2 checkbox
// schedule, in units of 1/100,000 cent (Pub. 15-T, Worksheet 1A, lines 2a to 2g).
func withholdBoxMfj(annual int64) int64 {
	if boxMfjFrom7 <= annual {
		return boxMfjBase7*rateScale + (annual-boxMfjFrom7)*boxMfjRate7
	}
	if boxMfjFrom6 <= annual {
		return boxMfjBase6*rateScale + (annual-boxMfjFrom6)*boxMfjRate6
	}
	if boxMfjFrom5 <= annual {
		return boxMfjBase5*rateScale + (annual-boxMfjFrom5)*boxMfjRate5
	}
	if boxMfjFrom4 <= annual {
		return boxMfjBase4*rateScale + (annual-boxMfjFrom4)*boxMfjRate4
	}
	if boxMfjFrom3 <= annual {
		return boxMfjBase3*rateScale + (annual-boxMfjFrom3)*boxMfjRate3
	}
	if boxMfjFrom2 <= annual {
		return boxMfjBase2*rateScale + (annual-boxMfjFrom2)*boxMfjRate2
	}
	if boxMfjFrom1 <= annual {
		return boxMfjBase1*rateScale + (annual-boxMfjFrom1)*boxMfjRate1
	}
	return 0
}

// withholdBoxSingle computes the annual tentative withholding for single or married filing separately,
// Step 2 checkbox schedule, in units of 1/100,000 cent (Pub. 15-T, Worksheet 1A, lines 2a to 2g).
func withholdBoxSingle(annual int64) int64 {
	if boxSingleFrom7 <= annual {
		return boxSingleBase7*rateScale + (annual-boxSingleFrom7)*boxSingleRate7
	}
	if boxSingleFrom6 <= annual {
		return boxSingleBase6*rateScale + (annual-boxSingleFrom6)*boxSingleRate6
	}
	if boxSingleFrom5 <= annual {
		return boxSingleBase5*rateScale + (annual-boxSingleFrom5)*boxSingleRate5
	}
	if boxSingleFrom4 <= annual {
		return boxSingleBase4*rateScale + (annual-boxSingleFrom4)*boxSingleRate4
	}
	if boxSingleFrom3 <= annual {
		return boxSingleBase3*rateScale + (annual-boxSingleFrom3)*boxSingleRate3
	}
	if boxSingleFrom2 <= annual {
		return boxSingleBase2*rateScale + (annual-boxSingleFrom2)*boxSingleRate2
	}
	if boxSingleFrom1 <= annual {
		return boxSingleBase1*rateScale + (annual-boxSingleFrom1)*boxSingleRate1
	}
	return 0
}

// withholdBoxHoh computes the annual tentative withholding for head of household, Step 2 checkbox
// schedule, in units of 1/100,000 cent (Pub. 15-T, Worksheet 1A, lines 2a to 2g).
func withholdBoxHoh(annual int64) int64 {
	if boxHohFrom7 <= annual {
		return boxHohBase7*rateScale + (annual-boxHohFrom7)*boxHohRate7
	}
	if boxHohFrom6 <= annual {
		return boxHohBase6*rateScale + (annual-boxHohFrom6)*boxHohRate6
	}
	if boxHohFrom5 <= annual {
		return boxHohBase5*rateScale + (annual-boxHohFrom5)*boxHohRate5
	}
	if boxHohFrom4 <= annual {
		return boxHohBase4*rateScale + (annual-boxHohFrom4)*boxHohRate4
	}
	if boxHohFrom3 <= annual {
		return boxHohBase3*rateScale + (annual-boxHohFrom3)*boxHohRate3
	}
	if boxHohFrom2 <= annual {
		return boxHohBase2*rateScale + (annual-boxHohFrom2)*boxHohRate2
	}
	if boxHohFrom1 <= annual {
		return boxHohBase1*rateScale + (annual-boxHohFrom1)*boxHohRate1
	}
	return 0
}

// adjustedAnnualWage computes the Adjusted Annual Wage Amount (Pub. 15-T, Worksheet 1A, lines 1a to
// 1i).
func adjustedAnnualWage(wages, periods, status, box, otherIncome, deductions int64) int64 {
	var line1g int64
	if box == 1 {
		line1g = 0
	} else {
		if status == 1 {
			line1g = line1gMfj
		} else {
			line1g = line1gOther
		}
	}
	return max(0, wages*periods+otherIncome-(deductions+line1g))
}

// tentativeAnnual computes the tentative annual withholding from the schedule for this filing status
// and Step 2 box, in units of 1/100,000 cent.
func tentativeAnnual(annual, status, box int64) int64 {
	if box == 1 {
		if status == 1 {
			return withholdBoxMfj(annual)
		}
		if status == 2 {
			return withholdBoxHoh(annual)
		}
		return withholdBoxSingle(annual)
	}
	if status == 1 {
		return withholdStdMfj(annual)
	}
	if status == 2 {
		return withholdStdHoh(annual)
	}
	return withholdStdSingle(annual)
}

// withholdingForYear computes the tentative annual withholding less the credits of Form W-4 Step 3,
// never below zero, in units of 1/100,000 cent (Pub. 15-T, Worksheet 1A, lines 1a to 3c).
func withholdingForYear(wages, periods, status, box, otherIncome, deductions, credits int64) int64 {
	annual := adjustedAnnualWage(wages, periods, status, box, otherIncome, deductions)
	tentative := tentativeAnnual(annual, status, box)
	return max(0, tentative-credits*rateScale)
}

// FederalIncomeTaxWithheld computes federal income tax to withhold from one paycheck by the percentage
// method for automated payroll, for a 2020 or later Form W-4. The worksheet is evaluated exactly and
// rounded once, to the nearest cent.
//
// Law: IRC 3402(a); IRS Pub. 15-T (2026), Worksheet 1A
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
//   - exempt: Did the employee claim on this year's Form W-4 to be exempt from income tax withholding? (0 No, 1 Yes)
func FederalIncomeTaxWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra, exempt int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheld", "wages", wages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"FederalIncomeTaxWithheld", "periods", periods, 1, 366}
	}
	if status < 0 || status > 2 {
		return 0, &RangeError{"FederalIncomeTaxWithheld", "status", status, 0, 2}
	}
	if box < 0 || box > 1 {
		return 0, &RangeError{"FederalIncomeTaxWithheld", "box", box, 0, 1}
	}
	if otherIncome < 0 || otherIncome > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheld", "otherIncome", otherIncome, 0, 10_000_000_000}
	}
	if deductions < 0 || deductions > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheld", "deductions", deductions, 0, 10_000_000_000}
	}
	if credits < 0 || credits > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheld", "credits", credits, 0, 10_000_000_000}
	}
	if extra < 0 || extra > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheld", "extra", extra, 0, 10_000_000_000}
	}
	if exempt < 0 || exempt > 1 {
		return 0, &RangeError{"FederalIncomeTaxWithheld", "exempt", exempt, 0, 1}
	}
	return federalIncomeTaxWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra, exempt), nil
}

func federalIncomeTaxWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra, exempt int64) int64 {
	if exempt == 1 {
		return 0
	}
	return halfUp(withholdingForYear(wages, periods, status, box, otherIncome, deductions, credits), periods*rateScale) + extra
}

// FederalIncomeTaxWithheldWholeDollars computes federal income tax to withhold from one paycheck,
// rounded to the nearest whole dollar as Pub. 15-T permits when an employer does so consistently.
//
// Law: IRC 3402(a); IRS Pub. 15-T (2026), Introduction (Rounding) and Worksheet 1A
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
//   - exempt: Did the employee claim on this year's Form W-4 to be exempt from income tax withholding? (0 No, 1 Yes)
func FederalIncomeTaxWithheldWholeDollars(wages, periods, status, box, otherIncome, deductions, credits, extra, exempt int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheldWholeDollars", "wages", wages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"FederalIncomeTaxWithheldWholeDollars", "periods", periods, 1, 366}
	}
	if status < 0 || status > 2 {
		return 0, &RangeError{"FederalIncomeTaxWithheldWholeDollars", "status", status, 0, 2}
	}
	if box < 0 || box > 1 {
		return 0, &RangeError{"FederalIncomeTaxWithheldWholeDollars", "box", box, 0, 1}
	}
	if otherIncome < 0 || otherIncome > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheldWholeDollars", "otherIncome", otherIncome, 0, 10_000_000_000}
	}
	if deductions < 0 || deductions > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheldWholeDollars", "deductions", deductions, 0, 10_000_000_000}
	}
	if credits < 0 || credits > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheldWholeDollars", "credits", credits, 0, 10_000_000_000}
	}
	if extra < 0 || extra > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheldWholeDollars", "extra", extra, 0, 10_000_000_000}
	}
	if exempt < 0 || exempt > 1 {
		return 0, &RangeError{"FederalIncomeTaxWithheldWholeDollars", "exempt", exempt, 0, 1}
	}
	return federalIncomeTaxWithheldWholeDollars(wages, periods, status, box, otherIncome, deductions, credits, extra, exempt), nil
}

func federalIncomeTaxWithheldWholeDollars(wages, periods, status, box, otherIncome, deductions, credits, extra, exempt int64) int64 {
	if exempt == 1 {
		return 0
	}
	return halfUp(withholdingForYear(wages, periods, status, box, otherIncome, deductions, credits)+extra*(periods*rateScale), periods*rateScale*100) * 100
}

// FederalIncomeTaxWithheldOldForm computes federal income tax to withhold from one paycheck for an
// employee whose Form W-4 is from 2019 or earlier and still counts allowances. Evaluated exactly and
// rounded once, to the nearest cent.
//
// Law: IRC 3402(a); IRS Pub. 15-T (2026), Worksheet 1A, lines 1j to 1l
//
// Arguments:
//   - wages: Taxable wages this pay period (line 1a) (cents)
//   - periods: Pay periods per year (line 1b): 52 weekly, 26 biweekly, 24 semimonthly, 12 monthly (whole number)
//   - married: Marital status, Form W-4 line 3 (0 Single or married withholding at the single rate, 1 Married)
//   - allowances: Allowances claimed, Form W-4 line 5 (whole number)
//   - extra: Extra withholding each pay period, Form W-4 line 6 (cents)
func FederalIncomeTaxWithheldOldForm(wages, periods, married, allowances, extra int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheldOldForm", "wages", wages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"FederalIncomeTaxWithheldOldForm", "periods", periods, 1, 366}
	}
	if married < 0 || married > 1 {
		return 0, &RangeError{"FederalIncomeTaxWithheldOldForm", "married", married, 0, 1}
	}
	if allowances < 0 || allowances > 100 {
		return 0, &RangeError{"FederalIncomeTaxWithheldOldForm", "allowances", allowances, 0, 100}
	}
	if extra < 0 || extra > 10_000_000_000 {
		return 0, &RangeError{"FederalIncomeTaxWithheldOldForm", "extra", extra, 0, 10_000_000_000}
	}
	return federalIncomeTaxWithheldOldForm(wages, periods, married, allowances, extra), nil
}

func federalIncomeTaxWithheldOldForm(wages, periods, married, allowances, extra int64) int64 {
	annual := max(0, wages*periods-allowances*withholdingAllowance)
	tentative := tentativeAnnual(annual, married, 0)
	return halfUp(max(0, tentative), periods*rateScale) + extra
}

// SocialSecurityEmployee computes the 6.2% Social Security tax withheld from one paycheck, on wages up
// to the yearly wage base.
//
// Law: IRC 3101(a), 3121(a)(1); 26 CFR 31.3102-1(d)
//
// Arguments:
//   - wages: Social Security wages in this paycheck (cents)
//   - ytdWages: Social Security wages already paid to this employee this year by this employer (cents)
func SocialSecurityEmployee(wages, ytdWages int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"SocialSecurityEmployee", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"SocialSecurityEmployee", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	return socialSecurityEmployee(wages, ytdWages), nil
}

func socialSecurityEmployee(wages, ytdWages int64) int64 {
	covered := min(wages, max(0, ssWageBase-ytdWages))
	return halfUp(covered*ssRateEmployee, rateScale)
}

// SocialSecurityEmployer computes the employer's own 6.2% Social Security tax on one paycheck, on
// wages up to the yearly wage base.
//
// Law: IRC 3111(a), 3121(a)(1)
//
// Arguments:
//   - wages: Social Security wages in this paycheck (cents)
//   - ytdWages: Social Security wages already paid to this employee this year by this employer (cents)
func SocialSecurityEmployer(wages, ytdWages int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"SocialSecurityEmployer", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"SocialSecurityEmployer", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	return socialSecurityEmployer(wages, ytdWages), nil
}

func socialSecurityEmployer(wages, ytdWages int64) int64 {
	covered := min(wages, max(0, ssWageBase-ytdWages))
	return halfUp(covered*ssRateEmployer, rateScale)
}

// MedicareEmployee computes the 1.45% Medicare tax withheld from one paycheck. There is no wage limit.
//
// Law: IRC 3101(b)(1); 26 CFR 31.3102-1(d)
//
// Arguments:
//   - wages: Medicare wages in this paycheck (cents)
func MedicareEmployee(wages int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"MedicareEmployee", "wages", wages, 0, 10_000_000_000}
	}
	return medicareEmployee(wages), nil
}

func medicareEmployee(wages int64) int64 {
	return halfUp(wages*medicareRateEmployee, rateScale)
}

// MedicareEmployer computes the employer's own 1.45% Medicare tax on one paycheck. There is no wage
// limit.
//
// Law: IRC 3111(b)
//
// Arguments:
//   - wages: Medicare wages in this paycheck (cents)
func MedicareEmployer(wages int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"MedicareEmployer", "wages", wages, 0, 10_000_000_000}
	}
	return medicareEmployer(wages), nil
}

func medicareEmployer(wages int64) int64 {
	return halfUp(wages*medicareRateEmployer, rateScale)
}

// AdditionalMedicareWithheld computes the 0.9% Additional Medicare Tax an employer withholds on wages
// it has paid this employee above $200,000 this year. The employer pays no matching share.
//
// Law: IRC 3101(b)(2), 3102(f)(1)
//
// Arguments:
//   - wages: Medicare wages in this paycheck (cents)
//   - ytdWages: Medicare wages already paid to this employee this year by this employer (cents)
func AdditionalMedicareWithheld(wages, ytdWages int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"AdditionalMedicareWithheld", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"AdditionalMedicareWithheld", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	return additionalMedicareWithheld(wages, ytdWages), nil
}

func additionalMedicareWithheld(wages, ytdWages int64) int64 {
	over := min(wages, max(0, wages+ytdWages-additionalMedicareWithholdFrom))
	return halfUp(over*additionalMedicareRate, rateScale)
}

// FutaTax computes the employer's federal unemployment tax on one paycheck: 6% of the first $7,000 a
// year, less the 5.4% credit for state unemployment tax paid in full and on time, plus any credit
// reduction for the state (Florida: none for 2026).
//
// Law: IRC 3301, 3302(a)-(c), 3306(b)(1)
//
// Arguments:
//   - wages: FUTA wages in this paycheck (cents)
//   - ytdWages: FUTA wages already paid to this employee this year by this employer (cents)
//   - creditReduction: Credit reduction rate for the state, per 100,000 of wages (0 for Florida in 2026) (per 100,000: 1% is 1000)
func FutaTax(wages, ytdWages, creditReduction int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"FutaTax", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"FutaTax", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	if creditReduction < 0 || creditReduction > 5_400 {
		return 0, &RangeError{"FutaTax", "creditReduction", creditReduction, 0, 5_400}
	}
	return futaTax(wages, ytdWages, creditReduction), nil
}

func futaTax(wages, ytdWages, creditReduction int64) int64 {
	covered := min(wages, max(0, futaWageBase-ytdWages))
	return halfUp(covered*(futaRate-(futaCreditRate-creditReduction)), rateScale)
}

// SupplementalWageWithheld computes federal income tax withheld from a bonus or other supplemental
// payment under the flat-rate method: 22%, and 37% on the part above $1 million for the year.
//
// Law: 26 CFR 31.3402(g)-1(a); IRS Pub. 15 (2026), sec. 7
//
// Arguments:
//   - payment: This supplemental payment (cents)
//   - ytdSupplemental: Supplemental wages already paid to this employee this year (cents)
//   - exempt: Did the employee claim on this year's Form W-4 to be exempt from income tax withholding? It stops the 22% but not the 37% (0 No, 1 Yes)
//   - highRateOnAll: If this payment passes $1 million for the year: does the employer withhold 37% on all of it, as it may? (0 No, 1 Yes)
func SupplementalWageWithheld(payment, ytdSupplemental, exempt, highRateOnAll int64) (int64, error) {
	if payment < 0 || payment > 10_000_000_000 {
		return 0, &RangeError{"SupplementalWageWithheld", "payment", payment, 0, 10_000_000_000}
	}
	if ytdSupplemental < 0 || ytdSupplemental > 1_000_000_000_000 {
		return 0, &RangeError{"SupplementalWageWithheld", "ytdSupplemental", ytdSupplemental, 0, 1_000_000_000_000}
	}
	if exempt < 0 || exempt > 1 {
		return 0, &RangeError{"SupplementalWageWithheld", "exempt", exempt, 0, 1}
	}
	if highRateOnAll < 0 || highRateOnAll > 1 {
		return 0, &RangeError{"SupplementalWageWithheld", "highRateOnAll", highRateOnAll, 0, 1}
	}
	return supplementalWageWithheld(payment, ytdSupplemental, exempt, highRateOnAll), nil
}

func supplementalWageWithheld(payment, ytdSupplemental, exempt, highRateOnAll int64) int64 {
	under := min(payment, max(0, supplementalHighFrom-ytdSupplemental))
	over := min(payment, max(0, payment+ytdSupplemental-supplementalHighFrom))
	var lowRate int64
	if exempt == 1 {
		lowRate = 0
	} else {
		lowRate = supplementalRate
	}
	var rateUnder int64
	if highRateOnAll == 1 {
		if 1 <= over {
			rateUnder = supplementalHighRate
		} else {
			rateUnder = lowRate
		}
	} else {
		rateUnder = lowRate
	}
	return halfUp(under*rateUnder+over*supplementalHighRate, rateScale)
}

// BackupWithholding computes the 24% withheld from a reportable payment when the payee gave no valid
// taxpayer number.
//
// Law: IRC 3406(a)(1)
//
// Arguments:
//   - payment: Reportable payment (cents)
func BackupWithholding(payment int64) (int64, error) {
	if payment < 0 || payment > 1_000_000_000_000 {
		return 0, &RangeError{"BackupWithholding", "payment", payment, 0, 1_000_000_000_000}
	}
	return backupWithholding(payment), nil
}

func backupWithholding(payment int64) int64 {
	return halfUp(payment*backupWithholdingRate, rateScale)
}

// SelfEmploymentNetEarnings computes net earnings from self-employment: business profit less one-half
// of the combined 15.3% rate (so 92.35% of profit), or zero if that is under $400 before rounding.
//
// Law: IRC 1402(a)(12), 1402(b)(2); 26 CFR 301.6313-1
//
// Arguments:
//   - profit: Net profit from the trade or business (cents)
func SelfEmploymentNetEarnings(profit int64) (int64, error) {
	if profit < 0 || profit > 1_000_000_000_000 {
		return 0, &RangeError{"SelfEmploymentNetEarnings", "profit", profit, 0, 1_000_000_000_000}
	}
	return selfEmploymentNetEarnings(profit), nil
}

func selfEmploymentNetEarnings(profit int64) int64 {
	scaled := profit * (rateScale*2 - (selfEmploymentSsRate + selfEmploymentMedicareRate))
	if selfEmploymentFloor*(rateScale*2) <= scaled {
		return halfUp(scaled, rateScale*2)
	}
	return 0
}

// SelfEmploymentSocialSecurity computes the 12.4% part of self-employment tax, on net earnings up to
// the wage base less wages that already bore Social Security tax. Zero if net earnings are under $400.
//
// Law: IRC 1401(a), 1402(b)(1), (2)
//
// Arguments:
//   - netEarnings: Net earnings from self-employment (cents)
//   - ssWages: Social Security wages and railroad pay under tier 1 received as an employee this year (cents)
func SelfEmploymentSocialSecurity(netEarnings, ssWages int64) (int64, error) {
	if netEarnings < 0 || netEarnings > 1_000_000_000_000 {
		return 0, &RangeError{"SelfEmploymentSocialSecurity", "netEarnings", netEarnings, 0, 1_000_000_000_000}
	}
	if ssWages < 0 || ssWages > 1_000_000_000_000 {
		return 0, &RangeError{"SelfEmploymentSocialSecurity", "ssWages", ssWages, 0, 1_000_000_000_000}
	}
	return selfEmploymentSocialSecurity(netEarnings, ssWages), nil
}

func selfEmploymentSocialSecurity(netEarnings, ssWages int64) int64 {
	if selfEmploymentFloor <= netEarnings {
		covered := min(netEarnings, max(0, ssWageBase-ssWages))
		return halfUp(covered*selfEmploymentSsRate, rateScale)
	}
	return 0
}

// SelfEmploymentMedicare computes the 2.9% part of self-employment tax, on all net earnings. Zero if
// they are under $400.
//
// Law: IRC 1401(b)(1), 1402(b)(2)
//
// Arguments:
//   - netEarnings: Net earnings from self-employment (cents)
func SelfEmploymentMedicare(netEarnings int64) (int64, error) {
	if netEarnings < 0 || netEarnings > 1_000_000_000_000 {
		return 0, &RangeError{"SelfEmploymentMedicare", "netEarnings", netEarnings, 0, 1_000_000_000_000}
	}
	return selfEmploymentMedicare(netEarnings), nil
}

func selfEmploymentMedicare(netEarnings int64) int64 {
	if selfEmploymentFloor <= netEarnings {
		return halfUp(netEarnings*selfEmploymentMedicareRate, rateScale)
	}
	return 0
}

// FederalCorporateIncomeTax computes the 21% federal income tax on a C corporation's taxable income.
// Zero for a loss.
//
// Law: IRC 11(b)
//
// Arguments:
//   - taxableIncome: Taxable income after all deductions, including state income tax (cents)
func FederalCorporateIncomeTax(taxableIncome int64) (int64, error) {
	if taxableIncome < -1_000_000_000_000 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"FederalCorporateIncomeTax", "taxableIncome", taxableIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	return federalCorporateIncomeTax(taxableIncome), nil
}

func federalCorporateIncomeTax(taxableIncome int64) int64 {
	return halfUp(max(0, taxableIncome)*corporateRate, rateScale)
}

// StockRepurchaseExcise computes the 1% excise tax on the stock that a listed corporation bought back
// in the year, less the stock it issued. Nothing is owed when it bought back $1,000,000 or less.
//
// Law: IRC 4501(a), (c)(3), (e)(3)
//
// Arguments:
//   - repurchased: Value of the stock repurchased in the year (cents)
//   - issued: Value of the stock issued in the year, including to employees (cents)
func StockRepurchaseExcise(repurchased, issued int64) (int64, error) {
	if repurchased < 0 || repurchased > 1_000_000_000_000 {
		return 0, &RangeError{"StockRepurchaseExcise", "repurchased", repurchased, 0, 1_000_000_000_000}
	}
	if issued < 0 || issued > 1_000_000_000_000 {
		return 0, &RangeError{"StockRepurchaseExcise", "issued", issued, 0, 1_000_000_000_000}
	}
	return stockRepurchaseExcise(repurchased, issued), nil
}

func stockRepurchaseExcise(repurchased, issued int64) int64 {
	if repurchased <= stockRepurchaseLeast {
		return 0
	}
	return halfUp(max(0, repurchased-issued)*stockRepurchaseRate, rateScale)
}

// AccumulatedEarningsTax computes the 20% tax on a C corporation's income retained beyond the
// reasonable needs of the business.
//
// Law: IRC 531, 535
//
// Arguments:
//   - accumulated: Accumulated taxable income (IRC 535) (cents)
func AccumulatedEarningsTax(accumulated int64) (int64, error) {
	if accumulated < 0 || accumulated > 1_000_000_000_000 {
		return 0, &RangeError{"AccumulatedEarningsTax", "accumulated", accumulated, 0, 1_000_000_000_000}
	}
	return accumulatedEarningsTax(accumulated), nil
}

func accumulatedEarningsTax(accumulated int64) int64 {
	return halfUp(accumulated*accumulatedEarningsRate, rateScale)
}

// PersonalHoldingCompanyTax computes the 20% tax on undistributed income of a closely held corporation
// with mostly passive income.
//
// Law: IRC 541, 545
//
// Arguments:
//   - undistributed: Undistributed personal holding company income (IRC 545) (cents)
func PersonalHoldingCompanyTax(undistributed int64) (int64, error) {
	if undistributed < 0 || undistributed > 1_000_000_000_000 {
		return 0, &RangeError{"PersonalHoldingCompanyTax", "undistributed", undistributed, 0, 1_000_000_000_000}
	}
	return personalHoldingCompanyTax(undistributed), nil
}

func personalHoldingCompanyTax(undistributed int64) int64 {
	return halfUp(undistributed*personalHoldingRate, rateScale)
}

// NetOperatingLossDeduction computes the deduction for losses carried forward from years after 2017:
// the carryforward, limited to 80% of this year's income before the deduction.
//
// Law: IRC 172(a)(2)(B)
//
// Arguments:
//   - income: Taxable income before this deduction and before the deductions of sections 199A (business income) and 250 (foreign income) (cents)
//   - carryforward: Unused losses from years beginning after 2017 (cents)
func NetOperatingLossDeduction(income, carryforward int64) (int64, error) {
	if income < -1_000_000_000_000 || income > 1_000_000_000_000 {
		return 0, &RangeError{"NetOperatingLossDeduction", "income", income, -1_000_000_000_000, 1_000_000_000_000}
	}
	if carryforward < 0 || carryforward > 1_000_000_000_000 {
		return 0, &RangeError{"NetOperatingLossDeduction", "carryforward", carryforward, 0, 1_000_000_000_000}
	}
	return netOperatingLossDeduction(income, carryforward), nil
}

func netOperatingLossDeduction(income, carryforward int64) int64 {
	return min(carryforward, halfUp(max(0, income)*nolLimitRate, rateScale))
}

// BusinessInterestAllowed computes business interest that may be deducted this year: interest income
// plus 30% of adjusted taxable income plus floor plan interest, at most the interest paid. A business
// with average receipts of at most $32 million a year deducts all of it, unless it is a tax shelter.
//
// Law: IRC 163(j)(1), (3); Rev. Proc. 2025-32, sec. 4.30
//
// Arguments:
//   - interestPaid: Business interest expense, including amounts carried from earlier years (cents)
//   - interestIncome: Business interest income (cents)
//   - adjustedIncome: Adjusted taxable income: taxable income of the business before interest expense and interest income, loss carryovers, the business income deduction, depreciation, amortization, depletion, and foreign income that section 163(j)(8) leaves out (cents)
//   - floorPlan: Floor plan financing interest (cents)
//   - averageReceipts: Average yearly gross receipts of the last three tax years, together with companies under common control (cents)
//   - taxShelter: Is the business a tax shelter that may not use the cash method (for example, one that passes more than 35% of its losses to owners who do not manage it)? (0 No, 1 Yes)
func BusinessInterestAllowed(interestPaid, interestIncome, adjustedIncome, floorPlan, averageReceipts, taxShelter int64) (int64, error) {
	if interestPaid < 0 || interestPaid > 1_000_000_000_000 {
		return 0, &RangeError{"BusinessInterestAllowed", "interestPaid", interestPaid, 0, 1_000_000_000_000}
	}
	if interestIncome < 0 || interestIncome > 1_000_000_000_000 {
		return 0, &RangeError{"BusinessInterestAllowed", "interestIncome", interestIncome, 0, 1_000_000_000_000}
	}
	if adjustedIncome < -1_000_000_000_000 || adjustedIncome > 1_000_000_000_000 {
		return 0, &RangeError{"BusinessInterestAllowed", "adjustedIncome", adjustedIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if floorPlan < 0 || floorPlan > 1_000_000_000_000 {
		return 0, &RangeError{"BusinessInterestAllowed", "floorPlan", floorPlan, 0, 1_000_000_000_000}
	}
	if averageReceipts < 0 || averageReceipts > 1_000_000_000_000 {
		return 0, &RangeError{"BusinessInterestAllowed", "averageReceipts", averageReceipts, 0, 1_000_000_000_000}
	}
	if taxShelter < 0 || taxShelter > 1 {
		return 0, &RangeError{"BusinessInterestAllowed", "taxShelter", taxShelter, 0, 1}
	}
	return businessInterestAllowed(interestPaid, interestIncome, adjustedIncome, floorPlan, averageReceipts, taxShelter), nil
}

func businessInterestAllowed(interestPaid, interestIncome, adjustedIncome, floorPlan, averageReceipts, taxShelter int64) int64 {
	limit := interestIncome + halfUp(max(0, adjustedIncome)*interestLimitRate, rateScale) + floorPlan
	if taxShelter == 1 {
		return min(interestPaid, limit)
	}
	if averageReceipts <= smallBusinessReceipts {
		return interestPaid
	}
	return min(interestPaid, limit)
}

// CorporateCharitableDeduction computes charitable gifts a corporation may deduct this year: gifts up
// to 10% of taxable income, less a floor of 1% of taxable income.
//
// Law: IRC 170(b)(2)(A)
//
// Arguments:
//   - gifts: Gifts made or carried forward (cents)
//   - income: Taxable income before the charitable deduction, the dividends received deduction and similar deductions for corporations, and losses carried back from later years (cents)
func CorporateCharitableDeduction(gifts, income int64) (int64, error) {
	if gifts < 0 || gifts > 1_000_000_000_000 {
		return 0, &RangeError{"CorporateCharitableDeduction", "gifts", gifts, 0, 1_000_000_000_000}
	}
	if income < -1_000_000_000_000 || income > 1_000_000_000_000 {
		return 0, &RangeError{"CorporateCharitableDeduction", "income", income, -1_000_000_000_000, 1_000_000_000_000}
	}
	return corporateCharitableDeduction(gifts, income), nil
}

func corporateCharitableDeduction(gifts, income int64) int64 {
	return max(0, min(gifts, halfUp(max(0, income)*corporateGiftCapRate, rateScale))-halfUp(max(0, income)*corporateGiftFloorRate, rateScale))
}

// Section179Allowed computes the cost of equipment that may be deducted at once under section 179: at
// most $2,560,000, reduced dollar for dollar by purchases above $4,090,000, and at most the income of
// the business. Of a sport utility vehicle at most $32,000 counts. Amounts held back in earlier years
// by the income limit may use what is left.
//
// Law: IRC 179(b)(1)-(3), (5); Rev. Proc. 2025-32, sec. 4.24
//
// Arguments:
//   - cost: Cost of all section 179 property placed in service in the year (cents)
//   - businessIncome: Taxable income from active businesses before this deduction (cents)
//   - notElected: Part of that cost that you choose not to deduct at once (leave out the part of a sport utility vehicle above $32,000) (cents)
//   - suv1: Cost of a sport utility vehicle included in the cost: one built for public roads, rated at 14,000 pounds or less, and too heavy for the yearly limits on cars (cents)
//   - suv2: Cost of a second sport utility vehicle included in the cost (cents)
//   - suv3: Cost of a third sport utility vehicle included in the cost (cents)
//   - carryover: Section 179 cost that the income limit held back in earlier years and that is still unused (cents)
func Section179Allowed(cost, businessIncome, notElected, suv1, suv2, suv3, carryover int64) (int64, error) {
	if cost < 0 || cost > 1_000_000_000_000 {
		return 0, &RangeError{"Section179Allowed", "cost", cost, 0, 1_000_000_000_000}
	}
	if businessIncome < -1_000_000_000_000 || businessIncome > 1_000_000_000_000 {
		return 0, &RangeError{"Section179Allowed", "businessIncome", businessIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if notElected < 0 || notElected > 1_000_000_000_000 {
		return 0, &RangeError{"Section179Allowed", "notElected", notElected, 0, 1_000_000_000_000}
	}
	if suv1 < 0 || suv1 > 1_000_000_000_000 {
		return 0, &RangeError{"Section179Allowed", "suv1", suv1, 0, 1_000_000_000_000}
	}
	if suv2 < 0 || suv2 > 1_000_000_000_000 {
		return 0, &RangeError{"Section179Allowed", "suv2", suv2, 0, 1_000_000_000_000}
	}
	if suv3 < 0 || suv3 > 1_000_000_000_000 {
		return 0, &RangeError{"Section179Allowed", "suv3", suv3, 0, 1_000_000_000_000}
	}
	if carryover < 0 || carryover > 1_000_000_000_000 {
		return 0, &RangeError{"Section179Allowed", "carryover", carryover, 0, 1_000_000_000_000}
	}
	return section179Allowed(cost, businessIncome, notElected, suv1, suv2, suv3, carryover), nil
}

func section179Allowed(cost, businessIncome, notElected, suv1, suv2, suv3, carryover int64) int64 {
	return max(0, min(max(0, cost-notElected-max(0, suv1-section179SuvMax)-max(0, suv2-section179SuvMax)-max(0, suv3-section179SuvMax))+carryover, min(businessIncome, max(0, section179Max-max(0, cost-section179PhaseOutFrom)))))
}

// incomeTaxMfj computes income tax from the 2026 rate table for married filing jointly, in units of
// 1/100,000 cent.
func incomeTaxMfj(taxable int64) int64 {
	if inMfjFrom7 <= taxable {
		return inMfjBase7*rateScale + (taxable-inMfjFrom7)*inMfjRate7
	}
	if inMfjFrom6 <= taxable {
		return inMfjBase6*rateScale + (taxable-inMfjFrom6)*inMfjRate6
	}
	if inMfjFrom5 <= taxable {
		return inMfjBase5*rateScale + (taxable-inMfjFrom5)*inMfjRate5
	}
	if inMfjFrom4 <= taxable {
		return inMfjBase4*rateScale + (taxable-inMfjFrom4)*inMfjRate4
	}
	if inMfjFrom3 <= taxable {
		return inMfjBase3*rateScale + (taxable-inMfjFrom3)*inMfjRate3
	}
	if inMfjFrom2 <= taxable {
		return inMfjBase2*rateScale + (taxable-inMfjFrom2)*inMfjRate2
	}
	if zero <= taxable {
		return zero*rateScale + (taxable-zero)*inMfjRate1
	}
	return 0
}

// incomeTaxHoh computes income tax from the 2026 rate table for head of household, in units of
// 1/100,000 cent.
func incomeTaxHoh(taxable int64) int64 {
	if inHohFrom7 <= taxable {
		return inHohBase7*rateScale + (taxable-inHohFrom7)*inHohRate7
	}
	if inHohFrom6 <= taxable {
		return inHohBase6*rateScale + (taxable-inHohFrom6)*inHohRate6
	}
	if inHohFrom5 <= taxable {
		return inHohBase5*rateScale + (taxable-inHohFrom5)*inHohRate5
	}
	if inHohFrom4 <= taxable {
		return inHohBase4*rateScale + (taxable-inHohFrom4)*inHohRate4
	}
	if inHohFrom3 <= taxable {
		return inHohBase3*rateScale + (taxable-inHohFrom3)*inHohRate3
	}
	if inHohFrom2 <= taxable {
		return inHohBase2*rateScale + (taxable-inHohFrom2)*inHohRate2
	}
	if zero <= taxable {
		return zero*rateScale + (taxable-zero)*inHohRate1
	}
	return 0
}

// incomeTaxSingle computes income tax from the 2026 rate table for single, in units of 1/100,000 cent.
func incomeTaxSingle(taxable int64) int64 {
	if inSingleFrom7 <= taxable {
		return inSingleBase7*rateScale + (taxable-inSingleFrom7)*inSingleRate7
	}
	if inSingleFrom6 <= taxable {
		return inSingleBase6*rateScale + (taxable-inSingleFrom6)*inSingleRate6
	}
	if inSingleFrom5 <= taxable {
		return inSingleBase5*rateScale + (taxable-inSingleFrom5)*inSingleRate5
	}
	if inSingleFrom4 <= taxable {
		return inSingleBase4*rateScale + (taxable-inSingleFrom4)*inSingleRate4
	}
	if inSingleFrom3 <= taxable {
		return inSingleBase3*rateScale + (taxable-inSingleFrom3)*inSingleRate3
	}
	if inSingleFrom2 <= taxable {
		return inSingleBase2*rateScale + (taxable-inSingleFrom2)*inSingleRate2
	}
	if zero <= taxable {
		return zero*rateScale + (taxable-zero)*inSingleRate1
	}
	return 0
}

// incomeTaxMfs computes income tax from the 2026 rate table for married filing separately, in units of
// 1/100,000 cent.
func incomeTaxMfs(taxable int64) int64 {
	if inMfsFrom7 <= taxable {
		return inMfsBase7*rateScale + (taxable-inMfsFrom7)*inMfsRate7
	}
	if inMfsFrom6 <= taxable {
		return inMfsBase6*rateScale + (taxable-inMfsFrom6)*inMfsRate6
	}
	if inMfsFrom5 <= taxable {
		return inMfsBase5*rateScale + (taxable-inMfsFrom5)*inMfsRate5
	}
	if inMfsFrom4 <= taxable {
		return inMfsBase4*rateScale + (taxable-inMfsFrom4)*inMfsRate4
	}
	if inMfsFrom3 <= taxable {
		return inMfsBase3*rateScale + (taxable-inMfsFrom3)*inMfsRate3
	}
	if inMfsFrom2 <= taxable {
		return inMfsBase2*rateScale + (taxable-inMfsFrom2)*inMfsRate2
	}
	if zero <= taxable {
		return zero*rateScale + (taxable-zero)*inMfsRate1
	}
	return 0
}

// IndividualIncomeTax computes regular income tax from the 2026 rate tables on ordinary taxable
// income, before credits. For sole proprietors, partners and S corporation shareholders. Rounded once,
// to the nearest cent.
//
// Law: IRC 1(j)(2); Rev. Proc. 2025-32, sec. 4.01
//
// Arguments:
//   - taxableIncome: Ordinary taxable income after deductions (cents)
//   - status: Filing status (0 Single, 1 Married filing jointly or surviving spouse, 2 Head of household, 3 Married filing separately)
func IndividualIncomeTax(taxableIncome, status int64) (int64, error) {
	if taxableIncome < 0 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"IndividualIncomeTax", "taxableIncome", taxableIncome, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"IndividualIncomeTax", "status", status, 0, 3}
	}
	return individualIncomeTax(taxableIncome, status), nil
}

func individualIncomeTax(taxableIncome, status int64) int64 {
	var scaled int64
	if status == 1 {
		scaled = incomeTaxMfj(taxableIncome)
	} else {
		if status == 2 {
			scaled = incomeTaxHoh(taxableIncome)
		} else {
			if status == 3 {
				scaled = incomeTaxMfs(taxableIncome)
			} else {
				scaled = incomeTaxSingle(taxableIncome)
			}
		}
	}
	return halfUp(max(0, scaled), rateScale)
}

// basicStandardDeduction computes the basic 2026 standard deduction by filing status (Rev. Proc.
// 2025-32, sec. 4.14(1)).
func basicStandardDeduction(status int64) int64 {
	if status == 1 {
		return standardDeductionMfj
	}
	if status == 2 {
		return standardDeductionHoh
	}
	if status == 3 {
		return standardDeductionMfs
	}
	return standardDeductionSingle
}

// StandardDeduction computes the 2026 standard deduction: the basic amount for the filing status,
// which is lower for a dependent, plus $1,650 or $2,050 for each addition for age or blindness. Zero
// on separate returns when either spouse itemizes.
//
// Law: IRC 63(c)(2), (3), (5), (6)(A), (f); Rev. Proc. 2025-32, sec. 4.14
//
// Arguments:
//   - status: Filing status (0 Single, 1 Married filing jointly or surviving spouse, 2 Head of household, 3 Married filing separately)
//   - spouseItemizes: Married filing separately: does either spouse itemize deductions? (0 No, 1 Yes)
//   - additions: How many of these are true: you are 65 or older, you are blind, and the same two for your spouse on a joint return (whole number)
//   - dependent: Can another taxpayer claim you as a dependent? (0 No, 1 Yes)
//   - earnedIncome: Earned income of the year (it matters only for a dependent) (cents)
func StandardDeduction(status, spouseItemizes, additions, dependent, earnedIncome int64) (int64, error) {
	if status < 0 || status > 3 {
		return 0, &RangeError{"StandardDeduction", "status", status, 0, 3}
	}
	if spouseItemizes < 0 || spouseItemizes > 1 {
		return 0, &RangeError{"StandardDeduction", "spouseItemizes", spouseItemizes, 0, 1}
	}
	if additions < 0 || additions > 4 {
		return 0, &RangeError{"StandardDeduction", "additions", additions, 0, 4}
	}
	if dependent < 0 || dependent > 1 {
		return 0, &RangeError{"StandardDeduction", "dependent", dependent, 0, 1}
	}
	if earnedIncome < 0 || earnedIncome > 1_000_000_000_000 {
		return 0, &RangeError{"StandardDeduction", "earnedIncome", earnedIncome, 0, 1_000_000_000_000}
	}
	return standardDeduction(status, spouseItemizes, additions, dependent, earnedIncome), nil
}

func standardDeduction(status, spouseItemizes, additions, dependent, earnedIncome int64) int64 {
	basic := basicStandardDeduction(status)
	var limited int64
	if dependent == 1 {
		limited = min(basic, max(standardDeductionDependentMin, standardDeductionDependentPlus+earnedIncome))
	} else {
		limited = basic
	}
	var forEach int64
	if status == 1 {
		forEach = standardDeductionAddition
	} else {
		if status == 2 {
			forEach = standardDeductionAdditionUnmarried
		} else {
			if status == 3 {
				forEach = standardDeductionAddition
			} else {
				forEach = standardDeductionAdditionUnmarried
			}
		}
	}
	var excluded int64
	if status == 3 {
		excluded = spouseItemizes
	} else {
		excluded = 0
	}
	if excluded == 1 {
		return 0
	}
	return limited + additions*forEach
}

// QbiThreshold computes the taxable income up to which the wage and property limits and the exclusion
// of service businesses do not touch the qualified business income deduction.
//
// Law: IRC 199A(e)(2); Rev. Proc. 2025-32, sec. 4.26; Rev. Proc. 2026-35, sec. 3.28
//
// Arguments:
//   - status: Filing status (0 Single or surviving spouse, 1 Married filing jointly, 2 Head of household, 3 Married filing separately)
//   - year: Year in which the tax year begins (0 2026, 1 2027)
func QbiThreshold(status, year int64) (int64, error) {
	if status < 0 || status > 3 {
		return 0, &RangeError{"QbiThreshold", "status", status, 0, 3}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"QbiThreshold", "year", year, 0, 1}
	}
	return qbiThreshold(status, year), nil
}

func qbiThreshold(status, year int64) int64 {
	if year == 1 {
		if status == 1 {
			return qbiThresholdMfj2027
		}
		if status == 2 {
			return qbiThresholdOther2027
		}
		if status == 3 {
			return qbiThresholdMfs2027
		}
		return qbiThresholdOther2027
	}
	if status == 1 {
		return qbiThresholdMfj
	}
	if status == 2 {
		return qbiThresholdOther
	}
	if status == 3 {
		return qbiThresholdMfs
	}
	return qbiThresholdOther
}

// AcaAverageEmployees computes the average number of full-time employees and full-time equivalents
// over last year, rounded down as the regulation says. At 50 or more the employer must offer health
// coverage or may owe a payment. An employer may round the equivalents of each month to hundredths
// first; near 50 that can decide.
//
// Law: IRC 4980H(c)(2)(A), (E); 26 CFR 54.4980H-2(b)(1)
//
// Arguments:
//   - fullTimeMonths: Full-time employees (30+ hours a week) added up over the 12 months of last year (whole number)
//   - partTimeHours: Hours worked by all other employees over the 12 months, counting at most 120 hours per person per month (whole number)
//   - rounds: Does the employer round each month's equivalents (the month's hours of these other employees divided by 120) to hundredths? Usually No. It matters only for an average within a hundredth of 50 (0 No, 1 Yes)
//   - roundedEquivalents: Only if Yes: the sum of the 12 rounded months, in hundredths, so 119.96 is entered as 11996. Otherwise 0 (whole number)
func AcaAverageEmployees(fullTimeMonths, partTimeHours, rounds, roundedEquivalents int64) (int64, error) {
	if fullTimeMonths < 0 || fullTimeMonths > 60_000_000 {
		return 0, &RangeError{"AcaAverageEmployees", "fullTimeMonths", fullTimeMonths, 0, 60_000_000}
	}
	if partTimeHours < 0 || partTimeHours > 10_000_000_000 {
		return 0, &RangeError{"AcaAverageEmployees", "partTimeHours", partTimeHours, 0, 10_000_000_000}
	}
	if rounds < 0 || rounds > 1 {
		return 0, &RangeError{"AcaAverageEmployees", "rounds", rounds, 0, 1}
	}
	if roundedEquivalents < 0 || roundedEquivalents > 10_000_000_000 {
		return 0, &RangeError{"AcaAverageEmployees", "roundedEquivalents", roundedEquivalents, 0, 10_000_000_000}
	}
	return acaAverageEmployees(fullTimeMonths, partTimeHours, rounds, roundedEquivalents), nil
}

func acaAverageEmployees(fullTimeMonths, partTimeHours, rounds, roundedEquivalents int64) int64 {
	if rounds == 1 {
		return (fullTimeMonths*(acaHoursPerFte*100) + max(partTimeHours*100-acaHoursPerFte*6, min(partTimeHours*100+acaHoursPerFte*6, roundedEquivalents*acaHoursPerFte))) / (acaHoursPerFte * 1_200)
	}
	return (fullTimeMonths*acaHoursPerFte + partTimeHours) / (acaHoursPerFte * 12)
}

// AcaIsLargeEmployer computes 1 if last year's average was at least 50 full-time employees and
// equivalents, so that the employer must offer health coverage or may owe a payment; otherwise 0. Also
// 0 if only seasonal workers brought the number above 50, for 120 days or less.
//
// Law: IRC 4980H(c)(2)(A), (B), (E); 26 CFR 54.4980H-2(b)(1), (2)
//
// Arguments:
//   - fullTimeMonths: Full-time employees (30+ hours a week) added up over the 12 months of last year (whole number)
//   - partTimeHours: Hours worked by all other employees over the 12 months, counting at most 120 hours per person per month (whole number)
//   - rounds: Does the employer round each month's equivalents (the month's hours of these other employees divided by 120) to hundredths? Usually No. It matters only for an average within a hundredth of 50 (0 No, 1 Yes)
//   - roundedEquivalents: Only if Yes: the sum of the 12 rounded months, in hundredths, so 119.96 is entered as 11996. Otherwise 0 (whole number)
//   - seasonal: Were there more than 50 full-time employees and equivalents on 120 days or fewer last year, and were those above 50 seasonal workers? (0 No, 1 Yes)
func AcaIsLargeEmployer(fullTimeMonths, partTimeHours, rounds, roundedEquivalents, seasonal int64) (int64, error) {
	if fullTimeMonths < 0 || fullTimeMonths > 60_000_000 {
		return 0, &RangeError{"AcaIsLargeEmployer", "fullTimeMonths", fullTimeMonths, 0, 60_000_000}
	}
	if partTimeHours < 0 || partTimeHours > 10_000_000_000 {
		return 0, &RangeError{"AcaIsLargeEmployer", "partTimeHours", partTimeHours, 0, 10_000_000_000}
	}
	if rounds < 0 || rounds > 1 {
		return 0, &RangeError{"AcaIsLargeEmployer", "rounds", rounds, 0, 1}
	}
	if roundedEquivalents < 0 || roundedEquivalents > 10_000_000_000 {
		return 0, &RangeError{"AcaIsLargeEmployer", "roundedEquivalents", roundedEquivalents, 0, 10_000_000_000}
	}
	if seasonal < 0 || seasonal > 1 {
		return 0, &RangeError{"AcaIsLargeEmployer", "seasonal", seasonal, 0, 1}
	}
	return acaIsLargeEmployer(fullTimeMonths, partTimeHours, rounds, roundedEquivalents, seasonal), nil
}

func acaIsLargeEmployer(fullTimeMonths, partTimeHours, rounds, roundedEquivalents, seasonal int64) int64 {
	if seasonal == 1 {
		return 0
	}
	if acaLargeEmployerSize <= acaAverageEmployees(fullTimeMonths, partTimeHours, rounds, roundedEquivalents) {
		return 1
	}
	return 0
}

// AcaPaymentNoCoverage computes the payment for one month in which a large employer did not offer
// coverage to at least 95% of full-time employees and at least one of them got a premium tax credit:
// one-twelfth of $3,340 (2026) or $3,780 (2027) for each full-time employee after the first 30.
//
// Law: IRC 4980H(a), (c)(1), (c)(2)(D); Rev. Proc. 2025-26; Rev. Proc. 2026-22
//
// Arguments:
//   - fullTime: Full-time employees in the month (whole number)
//   - year: Calendar year of the month without coverage (0 2026, 1 2027)
func AcaPaymentNoCoverage(fullTime, year int64) (int64, error) {
	if fullTime < 0 || fullTime > 5_000_000 {
		return 0, &RangeError{"AcaPaymentNoCoverage", "fullTime", fullTime, 0, 5_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"AcaPaymentNoCoverage", "year", year, 0, 1}
	}
	return acaPaymentNoCoverage(fullTime, year), nil
}

func acaPaymentNoCoverage(fullTime, year int64) int64 {
	var yearAmount int64
	if year == 1 {
		yearAmount = acaPaymentA2027
	} else {
		yearAmount = acaPaymentA
	}
	return halfUp(max(0, fullTime-acaFreeEmployees)*yearAmount, 12)
}

// AcaPaymentInadequateCoverage computes the payment for one month in which a large employer offered
// coverage but some full-time employees got a premium tax credit instead: one-twelfth of $5,010 (2026)
// or $5,670 (2027) for each of them, never more than the payment for offering no coverage at all.
//
// Law: IRC 4980H(b); Rev. Proc. 2025-26; Rev. Proc. 2026-22
//
// Arguments:
//   - fullTime: Full-time employees in the month (whole number)
//   - credited: Full-time employees who received a premium tax credit that month (whole number)
//   - year: Calendar year of the month without coverage (0 2026, 1 2027)
func AcaPaymentInadequateCoverage(fullTime, credited, year int64) (int64, error) {
	if fullTime < 0 || fullTime > 5_000_000 {
		return 0, &RangeError{"AcaPaymentInadequateCoverage", "fullTime", fullTime, 0, 5_000_000}
	}
	if credited < 0 || credited > 5_000_000 {
		return 0, &RangeError{"AcaPaymentInadequateCoverage", "credited", credited, 0, 5_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"AcaPaymentInadequateCoverage", "year", year, 0, 1}
	}
	return acaPaymentInadequateCoverage(fullTime, credited, year), nil
}

func acaPaymentInadequateCoverage(fullTime, credited, year int64) int64 {
	var yearAmount int64
	if year == 1 {
		yearAmount = acaPaymentB2027
	} else {
		yearAmount = acaPaymentB
	}
	return min(halfUp(credited*yearAmount, 12), acaPaymentNoCoverage(fullTime, year))
}

// LateDepositPenalty computes the penalty for depositing payroll taxes late: 2% up to 5 days, 5% up to
// 15 days, 10% after that or when the tax was paid to the IRS without a deposit, and 15% once the IRS
// has asked for it.
//
// Law: IRC 6656(a), (b)(1); IRS Pub. 15 (2026), section 11
//
// Arguments:
//   - deposit: Amount deposited late (cents)
//   - daysLate: Calendar days late (whole number)
//   - afterNotice: Was it still unpaid more than 10 days after the first IRS notice asking for it, or on the day the IRS demanded immediate payment? (0 No, 1 Yes)
//   - paidDirectly: Was it paid directly to the IRS or with the return, although it had to be deposited? (0 No, 1 Yes)
func LateDepositPenalty(deposit, daysLate, afterNotice, paidDirectly int64) (int64, error) {
	if deposit < 0 || deposit > 1_000_000_000_000 {
		return 0, &RangeError{"LateDepositPenalty", "deposit", deposit, 0, 1_000_000_000_000}
	}
	if daysLate < 0 || daysLate > 36_500 {
		return 0, &RangeError{"LateDepositPenalty", "daysLate", daysLate, 0, 36_500}
	}
	if afterNotice < 0 || afterNotice > 1 {
		return 0, &RangeError{"LateDepositPenalty", "afterNotice", afterNotice, 0, 1}
	}
	if paidDirectly < 0 || paidDirectly > 1 {
		return 0, &RangeError{"LateDepositPenalty", "paidDirectly", paidDirectly, 0, 1}
	}
	return lateDepositPenalty(deposit, daysLate, afterNotice, paidDirectly), nil
}

func lateDepositPenalty(deposit, daysLate, afterNotice, paidDirectly int64) int64 {
	var rate int64
	if afterNotice == 1 {
		rate = lateDepositRateNotice
	} else {
		if paidDirectly == 1 {
			rate = lateDepositRateDirect
		} else {
			if daysLate <= 0 {
				rate = 0
			} else {
				if daysLate <= 5 {
					rate = lateDepositRate1
				} else {
					if daysLate <= 15 {
						rate = lateDepositRate2
					} else {
						rate = lateDepositRate3
					}
				}
			}
		}
	}
	return halfUp(deposit*rate, rateScale)
}

// SelfEmploymentTax computes Social Security (12.4%) and Medicare (2.9%) tax on 92.35% of an owner's
// business profit, computed exactly and rounded once. The 0.9% Additional Medicare Tax is separate.
//
// Law: IRC 1401, 1402; 26 CFR 301.6313-1
//
// Arguments:
//   - profit: Net profit of one person from all their businesses, with their share from partnerships (cents)
//   - ssWages: Wages, tips and railroad pay of this person on which Social Security or railroad tier 1 tax was already paid this year (cents)
func SelfEmploymentTax(profit, ssWages int64) (int64, error) {
	if profit < 0 || profit > 10_000_000_000 {
		return 0, &RangeError{"SelfEmploymentTax", "profit", profit, 0, 10_000_000_000}
	}
	if ssWages < 0 || ssWages > 1_000_000_000_000 {
		return 0, &RangeError{"SelfEmploymentTax", "ssWages", ssWages, 0, 1_000_000_000_000}
	}
	return selfEmploymentTax(profit, ssWages), nil
}

func selfEmploymentTax(profit, ssWages int64) int64 {
	scaled := profit * (rateScale*2 - (selfEmploymentSsRate + selfEmploymentMedicareRate))
	room := max(0, ssWageBase-ssWages) * (rateScale * 2)
	if selfEmploymentFloor*(rateScale*2) <= scaled {
		return halfUp(min(scaled, room)*selfEmploymentSsRate+scaled*selfEmploymentMedicareRate, rateScale*2*rateScale)
	}
	return 0
}

// OwnerTaxableIncome computes business and other income, less half the self-employment tax, the
// standard deduction, the qualified business income deduction and the other deductions that do not
// need itemizing; never below zero.
//
// Law: IRC 63(b), (c); 164(f)
//
// Arguments:
//   - income: Business profit and other ordinary income, less adjustments such as the owner's health insurance and retirement plan but not the self-employment tax; negative for a loss (cents)
//   - seTax: Self-employment tax of the year (half of it is deducted) (cents)
//   - qbiDeduction: Qualified business income deduction, or zero (cents)
//   - status: Filing status (0 Single, 1 Married filing jointly or surviving spouse, 2 Head of household, 3 Married filing separately)
//   - spouseItemizes: Married filing separately: does either spouse itemize deductions? (0 No, 1 Yes)
//   - additions: How many of these are true: you are 65 or older, you are blind, and the same two for your spouse on a joint return (whole number)
//   - dependent: Can another taxpayer claim you as a dependent? (0 No, 1 Yes)
//   - earnedIncome: Earned income of the year (it matters only for a dependent) (cents)
//   - otherDeductions: Other deductions allowed without itemizing: for people aged 65 or older, tips, overtime, car loan interest and cash gifts to charity, each after its own limits (cents)
func OwnerTaxableIncome(income, seTax, qbiDeduction, status, spouseItemizes, additions, dependent, earnedIncome, otherDeductions int64) (int64, error) {
	if income < -1_000_000_000_000 || income > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerTaxableIncome", "income", income, -1_000_000_000_000, 1_000_000_000_000}
	}
	if seTax < 0 || seTax > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerTaxableIncome", "seTax", seTax, 0, 1_000_000_000_000}
	}
	if qbiDeduction < 0 || qbiDeduction > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerTaxableIncome", "qbiDeduction", qbiDeduction, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"OwnerTaxableIncome", "status", status, 0, 3}
	}
	if spouseItemizes < 0 || spouseItemizes > 1 {
		return 0, &RangeError{"OwnerTaxableIncome", "spouseItemizes", spouseItemizes, 0, 1}
	}
	if additions < 0 || additions > 4 {
		return 0, &RangeError{"OwnerTaxableIncome", "additions", additions, 0, 4}
	}
	if dependent < 0 || dependent > 1 {
		return 0, &RangeError{"OwnerTaxableIncome", "dependent", dependent, 0, 1}
	}
	if earnedIncome < 0 || earnedIncome > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerTaxableIncome", "earnedIncome", earnedIncome, 0, 1_000_000_000_000}
	}
	if otherDeductions < 0 || otherDeductions > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerTaxableIncome", "otherDeductions", otherDeductions, 0, 1_000_000_000_000}
	}
	return ownerTaxableIncome(income, seTax, qbiDeduction, status, spouseItemizes, additions, dependent, earnedIncome, otherDeductions), nil
}

func ownerTaxableIncome(income, seTax, qbiDeduction, status, spouseItemizes, additions, dependent, earnedIncome, otherDeductions int64) int64 {
	return max(0, income-halfUp(seTax, 2)-standardDeduction(status, spouseItemizes, additions, dependent, earnedIncome)-qbiDeduction-otherDeductions)
}

// QualifiedBusinessIncome computes a sole owner's business profit less the deductible half of the
// self-employment tax, the owner's health insurance and retirement deductions, items that do not count
// and losses carried over. A negative result gives no deduction this year and counts in the next,
// unless the loss comes from a service business whose owner has a high income: then it never counts. A
// partner or an S corporation shareholder starts from the income reported on Schedule K-1 instead.
//
// Law: IRC 199A(c)(1) to (4), 164(f); 26 CFR 1.199A-3(b)(1)(vi)
//
// Arguments:
//   - profit: Net profit from the business; negative for a loss (cents)
//   - seTax: Self-employment tax of the year on this profit (cents)
//   - ownerDeductions: Deductions for the owner's own health insurance and retirement plan that belong to this business (cents)
//   - notCounted: Part of the profit that does not count: tips that are deducted under section 224, capital gains, dividends, and interest that does not belong to the business (cents)
//   - earlierLoss: Qualified business loss carried over from last year, as a positive amount (cents)
func QualifiedBusinessIncome(profit, seTax, ownerDeductions, notCounted, earlierLoss int64) (int64, error) {
	if profit < -1_000_000_000_000 || profit > 1_000_000_000_000 {
		return 0, &RangeError{"QualifiedBusinessIncome", "profit", profit, -1_000_000_000_000, 1_000_000_000_000}
	}
	if seTax < 0 || seTax > 1_000_000_000_000 {
		return 0, &RangeError{"QualifiedBusinessIncome", "seTax", seTax, 0, 1_000_000_000_000}
	}
	if ownerDeductions < 0 || ownerDeductions > 1_000_000_000_000 {
		return 0, &RangeError{"QualifiedBusinessIncome", "ownerDeductions", ownerDeductions, 0, 1_000_000_000_000}
	}
	if notCounted < 0 || notCounted > 1_000_000_000_000 {
		return 0, &RangeError{"QualifiedBusinessIncome", "notCounted", notCounted, 0, 1_000_000_000_000}
	}
	if earlierLoss < 0 || earlierLoss > 1_000_000_000_000 {
		return 0, &RangeError{"QualifiedBusinessIncome", "earlierLoss", earlierLoss, 0, 1_000_000_000_000}
	}
	return qualifiedBusinessIncome(profit, seTax, ownerDeductions, notCounted, earlierLoss), nil
}

func qualifiedBusinessIncome(profit, seTax, ownerDeductions, notCounted, earlierLoss int64) int64 {
	return profit - halfUp(seTax, 2) - ownerDeductions - notCounted - earlierLoss
}

// AdditionalMedicareLiability computes the 0.9% Additional Medicare Tax a person owes for the year on
// Medicare wages and self-employment income above $250,000 (joint), $125,000 (married filing
// separately) or $200,000 (all others, including a surviving spouse). Net earnings under $400 do not
// count. Railroad pay has a threshold of its own of the same size. Tax already withheld by employers
// is credited separately.
//
// Law: IRC 3101(b)(2), 1401(b)(2)(A), (B), 1402(b)(2)
//
// Arguments:
//   - medicareWages: Medicare wages of the year from all employers (of both spouses on a joint return) (cents)
//   - seIncome: Net earnings from self-employment, or zero for a loss; on a joint return leave out those of a spouse who earned less than $400 (cents)
//   - status: Filing status (0 Single or surviving spouse, 1 Married filing jointly, 2 Head of household, 3 Married filing separately)
//   - railroadPay: Pay of the year under the Railroad Retirement Tax Act (Form W-2, box 14a) (cents)
func AdditionalMedicareLiability(medicareWages, seIncome, status, railroadPay int64) (int64, error) {
	if medicareWages < 0 || medicareWages > 1_000_000_000_000 {
		return 0, &RangeError{"AdditionalMedicareLiability", "medicareWages", medicareWages, 0, 1_000_000_000_000}
	}
	if seIncome < 0 || seIncome > 1_000_000_000_000 {
		return 0, &RangeError{"AdditionalMedicareLiability", "seIncome", seIncome, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"AdditionalMedicareLiability", "status", status, 0, 3}
	}
	if railroadPay < 0 || railroadPay > 1_000_000_000_000 {
		return 0, &RangeError{"AdditionalMedicareLiability", "railroadPay", railroadPay, 0, 1_000_000_000_000}
	}
	return additionalMedicareLiability(medicareWages, seIncome, status, railroadPay), nil
}

func additionalMedicareLiability(medicareWages, seIncome, status, railroadPay int64) int64 {
	var threshold int64
	if status == 1 {
		threshold = additionalMedicareFromJoint
	} else {
		if status == 2 {
			threshold = additionalMedicareFromOther
		} else {
			if status == 3 {
				threshold = additionalMedicareFromJoint / 2
			} else {
				threshold = additionalMedicareFromOther
			}
		}
	}
	var taxedEarnings int64
	if selfEmploymentFloor <= seIncome {
		taxedEarnings = seIncome
	} else {
		taxedEarnings = 0
	}
	return halfUp((max(0, medicareWages-threshold)+max(0, taxedEarnings-max(0, threshold-medicareWages))+max(0, railroadPay-threshold))*additionalMedicareRate, rateScale)
}

// NetInvestmentIncomeTax computes the 3.8% tax on net investment income, or on income above the yearly
// threshold if that is less. Income from a business in which the owner takes an active part is not
// investment income.
//
// Law: IRC 1411(a), (b)
//
// Arguments:
//   - investmentIncome: Net investment income (for an estate or trust: the undistributed part) (cents)
//   - adjustedIncome: Modified adjusted gross income (estate or trust: adjusted gross income) (cents)
//   - status: Filing status (0 Single, 1 Married filing jointly or surviving spouse, 2 Head of household, 3 Married filing separately, 4 Estate or trust)
func NetInvestmentIncomeTax(investmentIncome, adjustedIncome, status int64) (int64, error) {
	if investmentIncome < 0 || investmentIncome > 1_000_000_000_000 {
		return 0, &RangeError{"NetInvestmentIncomeTax", "investmentIncome", investmentIncome, 0, 1_000_000_000_000}
	}
	if adjustedIncome < -1_000_000_000_000 || adjustedIncome > 1_000_000_000_000 {
		return 0, &RangeError{"NetInvestmentIncomeTax", "adjustedIncome", adjustedIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if status < 0 || status > 4 {
		return 0, &RangeError{"NetInvestmentIncomeTax", "status", status, 0, 4}
	}
	return netInvestmentIncomeTax(investmentIncome, adjustedIncome, status), nil
}

func netInvestmentIncomeTax(investmentIncome, adjustedIncome, status int64) int64 {
	var threshold int64
	if status == 4 {
		threshold = netInvestmentIncomeFromEstate
	} else {
		if status == 1 {
			threshold = netInvestmentIncomeFromJoint
		} else {
			if status == 2 {
				threshold = netInvestmentIncomeFromOther
			} else {
				if status == 3 {
					threshold = netInvestmentIncomeFromJoint / 2
				} else {
					threshold = netInvestmentIncomeFromOther
				}
			}
		}
	}
	return halfUp(min(investmentIncome, max(0, adjustedIncome-threshold))*netInvestmentIncomeRate, rateScale)
}

// ordinaryTaxScaled computes income tax from the 2026 rate table for this filing status, in units of
// 1/100,000 cent.
func ordinaryTaxScaled(taxable, status int64) int64 {
	if status == 1 {
		return incomeTaxMfj(taxable)
	}
	if status == 2 {
		return incomeTaxHoh(taxable)
	}
	if status == 3 {
		return incomeTaxMfs(taxable)
	}
	return incomeTaxSingle(taxable)
}

// IndividualIncomeTaxWithGains computes regular income tax when taxable income includes long-term
// capital gain or qualified dividends: the rate tables on the rest, and 0%, 15% and 20% on the gain,
// but never more than the rate tables on everything.
//
// Law: IRC 1(h)(1)(A) to (D), 1(j)(5); Rev. Proc. 2025-32, sec. 4.03
//
// Arguments:
//   - taxableIncome: Taxable income, including the gain (cents)
//   - gain: Adjusted net capital gain: long-term gain plus qualified dividends, without 25% and 28% gain (cents)
//   - status: Filing status (0 Single, 1 Married filing jointly or surviving spouse, 2 Head of household, 3 Married filing separately)
func IndividualIncomeTaxWithGains(taxableIncome, gain, status int64) (int64, error) {
	if taxableIncome < 0 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"IndividualIncomeTaxWithGains", "taxableIncome", taxableIncome, 0, 1_000_000_000_000}
	}
	if gain < 0 || gain > 1_000_000_000_000 {
		return 0, &RangeError{"IndividualIncomeTaxWithGains", "gain", gain, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"IndividualIncomeTaxWithGains", "status", status, 0, 3}
	}
	return individualIncomeTaxWithGains(taxableIncome, gain, status), nil
}

func individualIncomeTaxWithGains(taxableIncome, gain, status int64) int64 {
	gainTaxed := min(gain, taxableIncome)
	var zeroRateMax int64
	if status == 1 {
		zeroRateMax = gainZeroRateMaxMfj
	} else {
		if status == 2 {
			zeroRateMax = gainZeroRateMaxHoh
		} else {
			if status == 3 {
				zeroRateMax = gainZeroRateMaxMfs
			} else {
				zeroRateMax = gainZeroRateMaxSingle
			}
		}
	}
	var middleRateMax int64
	if status == 1 {
		middleRateMax = gainMiddleRateMaxMfj
	} else {
		if status == 2 {
			middleRateMax = gainMiddleRateMaxHoh
		} else {
			if status == 3 {
				middleRateMax = gainMiddleRateMaxMfs
			} else {
				middleRateMax = gainMiddleRateMaxSingle
			}
		}
	}
	ordinary := max(0, taxableIncome-gainTaxed)
	atZero := max(0, min(taxableIncome, zeroRateMax)-ordinary)
	atMiddle := min(gainTaxed-atZero, max(0, min(taxableIncome, middleRateMax)-(ordinary+atZero)))
	special := ordinaryTaxScaled(ordinary, status) + atMiddle*capitalGainRateMiddle + (gainTaxed-atZero-atMiddle)*capitalGainRateHigh
	return halfUp(max(0, min(ordinaryTaxScaled(taxableIncome, status), special)), rateScale)
}

// amtTaxableExcess computes alternative minimum taxable income less the exemption that is left after
// its phase-out, in half cents. For married filing separately, income is first increased as section
// 55(d)(2) requires.
func amtTaxableExcess(minimumIncome, status int64) int64 {
	var exemption int64
	if status == 1 {
		exemption = amtExemptionMfj
	} else {
		if status == 2 {
			exemption = amtExemptionSingle
		} else {
			if status == 3 {
				exemption = amtExemptionMfs
			} else {
				exemption = amtExemptionSingle
			}
		}
	}
	var phaseOutFrom int64
	if status == 1 {
		phaseOutFrom = amtPhaseOutFromMfj
	} else {
		if status == 2 {
			phaseOutFrom = amtPhaseOutFromSingle
		} else {
			if status == 3 {
				phaseOutFrom = amtPhaseOutFromMfs
			} else {
				phaseOutFrom = amtPhaseOutFromSingle
			}
		}
	}
	exemptionLeft := max(0, exemption*2-max(0, minimumIncome-phaseOutFrom)*(amtPhaseOutRate*2)/rateScale)
	var added int64
	if status == 3 {
		added = min(exemption*2, max(0, minimumIncome-(phaseOutFrom+exemption*2))*(amtPhaseOutRate*2)/rateScale)
	} else {
		added = 0
	}
	return max(0, minimumIncome*2+added-exemptionLeft)
}

// IndividualAlternativeMinimumTax computes the alternative minimum tax of an individual: 26% and 28%
// of alternative minimum taxable income above the exemption, less the regular tax.
//
// Law: IRC 55(a), (b)(1), (d); Rev. Proc. 2025-32, sec. 4.10
//
// Arguments:
//   - minimumIncome: Alternative minimum taxable income before the amount that married persons filing separately must add; that is added here (Form 6251, line 4, already contains it) (cents)
//   - regularTax: Regular income tax after the foreign tax credit (cents)
//   - foreignCredit: Alternative minimum tax foreign tax credit (cents)
//   - status: Filing status (0 Single, 1 Married filing jointly or surviving spouse, 2 Head of household, 3 Married filing separately)
func IndividualAlternativeMinimumTax(minimumIncome, regularTax, foreignCredit, status int64) (int64, error) {
	if minimumIncome < 0 || minimumIncome > 1_000_000_000_000 {
		return 0, &RangeError{"IndividualAlternativeMinimumTax", "minimumIncome", minimumIncome, 0, 1_000_000_000_000}
	}
	if regularTax < 0 || regularTax > 1_000_000_000_000 {
		return 0, &RangeError{"IndividualAlternativeMinimumTax", "regularTax", regularTax, 0, 1_000_000_000_000}
	}
	if foreignCredit < 0 || foreignCredit > 1_000_000_000_000 {
		return 0, &RangeError{"IndividualAlternativeMinimumTax", "foreignCredit", foreignCredit, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"IndividualAlternativeMinimumTax", "status", status, 0, 3}
	}
	return individualAlternativeMinimumTax(minimumIncome, regularTax, foreignCredit, status), nil
}

func individualAlternativeMinimumTax(minimumIncome, regularTax, foreignCredit, status int64) int64 {
	excess := amtTaxableExcess(minimumIncome, status)
	var highFrom int64
	if status == 3 {
		highFrom = amtHighRateFromMfs * 2
	} else {
		highFrom = amtHighRateFromOther * 2
	}
	tentative := min(excess, highFrom)*amtRateLow + max(0, excess-highFrom)*amtRateHigh
	return halfUp(max(0, tentative-(regularTax+foreignCredit)*(rateScale*2)), rateScale*2)
}

// QbiDeduction computes the owner's deduction for qualified business income, at any level of taxable
// income: 20% of the income of one business, cut back to a limit based on wages and property as
// taxable income passes through the phase-in range. A specified service business (health, law,
// accounting, consulting, finance and similar) loses the whole deduction over the same range. 20% of
// real estate trust dividends and publicly traded partnership income comes on top. The sum is at most
// 20% of taxable income less net capital gain, but at least $400 for an active business with an income
// of $1,000 or more ($415 and $1,030 in 2027). A business loss gives no deduction and counts in the
// next year, except a loss of a service business when taxable income is above the range.
//
// Law: IRC 199A(a), (b)(1) to (3), (d)(3), (i); 26 CFR 1.199A-1(d); Rev. Proc. 2025-32, sec. 4.26;
// Rev. Proc. 2026-35, sec. 3.28
//
// Arguments:
//   - businessIncome: Qualified business income of the business, without tips that are deducted under section 224; negative for a loss (cents)
//   - wages: Owner's share of Form W-2 wages paid by the business (cents)
//   - property: Owner's share of the unadjusted basis of qualified property (cents)
//   - taxableIncome: Taxable income before this deduction and before the limit on itemized deductions of section 68 (cents)
//   - capitalGain: Net capital gain and qualified dividends (cents)
//   - status: Filing status (0 Single or surviving spouse, 1 Married filing jointly, 2 Head of household, 3 Married filing separately)
//   - serviceBusiness: Does the business work in health, law, accounting, actuarial science, performing arts, consulting, athletics, finance, brokerage, investing or trading, or does it live from the fame or skill of its people? Usually No. Also No if this work brings less than 10% of its gross receipts (5% if they are above $25 million) (0 No, 1 Yes)
//   - active: Does the owner materially participate, in general by working in the business more than 500 hours a year? (needed for the $400 minimum) (0 No, 1 Yes)
//   - reitIncome: Qualified dividends of real estate investment trusts and income of publicly traded partnerships, less losses (cents)
//   - year: Year in which the tax year begins (0 2026, 1 2027)
func QbiDeduction(businessIncome, wages, property, taxableIncome, capitalGain, status, serviceBusiness, active, reitIncome, year int64) (int64, error) {
	if businessIncome < -25_000_000_000 || businessIncome > 25_000_000_000 {
		return 0, &RangeError{"QbiDeduction", "businessIncome", businessIncome, -25_000_000_000, 25_000_000_000}
	}
	if wages < 0 || wages > 500_000_000_000 {
		return 0, &RangeError{"QbiDeduction", "wages", wages, 0, 500_000_000_000}
	}
	if property < 0 || property > 500_000_000_000 {
		return 0, &RangeError{"QbiDeduction", "property", property, 0, 500_000_000_000}
	}
	if taxableIncome < 0 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"QbiDeduction", "taxableIncome", taxableIncome, 0, 1_000_000_000_000}
	}
	if capitalGain < 0 || capitalGain > 1_000_000_000_000 {
		return 0, &RangeError{"QbiDeduction", "capitalGain", capitalGain, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"QbiDeduction", "status", status, 0, 3}
	}
	if serviceBusiness < 0 || serviceBusiness > 1 {
		return 0, &RangeError{"QbiDeduction", "serviceBusiness", serviceBusiness, 0, 1}
	}
	if active < 0 || active > 1 {
		return 0, &RangeError{"QbiDeduction", "active", active, 0, 1}
	}
	if reitIncome < -1_000_000_000_000 || reitIncome > 1_000_000_000_000 {
		return 0, &RangeError{"QbiDeduction", "reitIncome", reitIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"QbiDeduction", "year", year, 0, 1}
	}
	return qbiDeduction(businessIncome, wages, property, taxableIncome, capitalGain, status, serviceBusiness, active, reitIncome, year), nil
}

func qbiDeduction(businessIncome, wages, property, taxableIncome, capitalGain, status, serviceBusiness, active, reitIncome, year int64) int64 {
	var width int64
	if status == 1 {
		width = qbiPhaseInWidthJoint
	} else {
		width = qbiPhaseInWidth
	}
	over := min(width, max(0, taxableIncome-qbiThreshold(status, year)))
	var kept int64
	if serviceBusiness == 1 {
		kept = max(0, width-over)
	} else {
		kept = width
	}
	income := halfUp(max(0, businessIncome)*kept, width)
	wagesKept := halfUp(wages*kept, width)
	propertyKept := halfUp(property*kept, width)
	share := income * (qbiRate / qbiPropertyLimit)
	limit := max(wagesKept*(qbiWageLimit/qbiPropertyLimit), wagesKept*(qbiWageLimitWithProperty/qbiPropertyLimit)+propertyKept)
	component := halfUp(max(0, share*width-over*max(0, share-limit)), max(1, width*(rateScale/qbiPropertyLimit)))
	deduction := min(component+halfUp(max(0, reitIncome)*qbiRate, rateScale), halfUp(max(0, taxableIncome-capitalGain)*qbiRate, rateScale))
	var leastIncome int64
	if year == 1 {
		leastIncome = qbiMinimumFrom2027
	} else {
		leastIncome = qbiMinimumFrom
	}
	var least int64
	if year == 1 {
		least = qbiMinimumDeduction2027
	} else {
		least = qbiMinimumDeduction
	}
	if active == 1 {
		if leastIncome <= income {
			return max(deduction, least)
		}
		return deduction
	}
	return deduction
}

// BuiltInGainTaxed computes the net recognized built-in gain of an S corporation for one year within
// five years of its conversion: the least of the net gain recognized, the taxable income, and the part
// of the gain built in at conversion that has not been taxed yet.
//
// Law: IRC 1374(c)(2), (d)(2)(A)
//
// Arguments:
//   - builtInAtStart: Net unrealized built-in gain on the first day as an S corporation, with income earned and costs owed on that day but not yet taxed or deducted (cents)
//   - taxedBefore: Net recognized built-in gain of earlier years in the recognition period (cents)
//   - recognized: Recognized built-in gains less recognized built-in losses of the year, plus any amount carried from last year. Include income earned before the change to an S corporation and received this year, and deduct costs from before it that are deducted this year (cents)
//   - taxableIncome: Taxable income figured as if it were a C corporation, without loss carryforwards (cents)
func BuiltInGainTaxed(builtInAtStart, taxedBefore, recognized, taxableIncome int64) (int64, error) {
	if builtInAtStart < 0 || builtInAtStart > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainTaxed", "builtInAtStart", builtInAtStart, 0, 1_000_000_000_000}
	}
	if taxedBefore < 0 || taxedBefore > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainTaxed", "taxedBefore", taxedBefore, 0, 1_000_000_000_000}
	}
	if recognized < -1_000_000_000_000 || recognized > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainTaxed", "recognized", recognized, -1_000_000_000_000, 1_000_000_000_000}
	}
	if taxableIncome < -1_000_000_000_000 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainTaxed", "taxableIncome", taxableIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	return builtInGainTaxed(builtInAtStart, taxedBefore, recognized, taxableIncome), nil
}

func builtInGainTaxed(builtInAtStart, taxedBefore, recognized, taxableIncome int64) int64 {
	return max(0, min(min(recognized, taxableIncome), max(0, builtInAtStart-taxedBefore)))
}

// BuiltInGainCarriedForward computes built-in gain that escapes tax this year only because taxable
// income is too low, and is treated as recognized next year. Nothing is carried when the gain built in
// at conversion is used up before that.
//
// Law: IRC 1374(d)(2)(B); 26 CFR 1.1374-2(c)
//
// Arguments:
//   - builtInAtStart: Net unrealized built-in gain on the first day as an S corporation, with income earned and costs owed on that day but not yet taxed or deducted (cents)
//   - taxedBefore: Net recognized built-in gain of earlier years in the recognition period (cents)
//   - recognized: Recognized built-in gains less recognized built-in losses of the year, plus any amount carried from last year. Include income earned before the change to an S corporation and received this year, and deduct costs from before it that are deducted this year (cents)
//   - taxableIncome: Taxable income figured as if it were a C corporation, without loss carryforwards (cents)
func BuiltInGainCarriedForward(builtInAtStart, taxedBefore, recognized, taxableIncome int64) (int64, error) {
	if builtInAtStart < 0 || builtInAtStart > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainCarriedForward", "builtInAtStart", builtInAtStart, 0, 1_000_000_000_000}
	}
	if taxedBefore < 0 || taxedBefore > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainCarriedForward", "taxedBefore", taxedBefore, 0, 1_000_000_000_000}
	}
	if recognized < -1_000_000_000_000 || recognized > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainCarriedForward", "recognized", recognized, -1_000_000_000_000, 1_000_000_000_000}
	}
	if taxableIncome < -1_000_000_000_000 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainCarriedForward", "taxableIncome", taxableIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	return builtInGainCarriedForward(builtInAtStart, taxedBefore, recognized, taxableIncome), nil
}

func builtInGainCarriedForward(builtInAtStart, taxedBefore, recognized, taxableIncome int64) int64 {
	if max(0, taxableIncome) <= max(0, builtInAtStart-taxedBefore) {
		return max(0, recognized-max(0, taxableIncome))
	}
	return 0
}

// BuiltInGainsTax computes the 21% tax on an S corporation's taxed built-in gain, after losses and
// business credits carried forward from its years as a C corporation.
//
// Law: IRC 1374(a), (b), 11(b)
//
// Arguments:
//   - builtInAtStart: Net unrealized built-in gain on the first day as an S corporation, with income earned and costs owed on that day but not yet taxed or deducted (cents)
//   - taxedBefore: Net recognized built-in gain of earlier years in the recognition period (cents)
//   - recognized: Recognized built-in gains less recognized built-in losses of the year, plus any amount carried from last year. Include income earned before the change to an S corporation and received this year, and deduct costs from before it that are deducted this year (cents)
//   - taxableIncome: Taxable income figured as if it were a C corporation, without loss carryforwards (cents)
//   - lossCarryforward: Net operating losses from C corporation years (cents)
//   - creditCarryforward: Business credits from C corporation years that may be used this year (cents)
func BuiltInGainsTax(builtInAtStart, taxedBefore, recognized, taxableIncome, lossCarryforward, creditCarryforward int64) (int64, error) {
	if builtInAtStart < 0 || builtInAtStart > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainsTax", "builtInAtStart", builtInAtStart, 0, 1_000_000_000_000}
	}
	if taxedBefore < 0 || taxedBefore > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainsTax", "taxedBefore", taxedBefore, 0, 1_000_000_000_000}
	}
	if recognized < -1_000_000_000_000 || recognized > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainsTax", "recognized", recognized, -1_000_000_000_000, 1_000_000_000_000}
	}
	if taxableIncome < -1_000_000_000_000 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainsTax", "taxableIncome", taxableIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if lossCarryforward < 0 || lossCarryforward > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainsTax", "lossCarryforward", lossCarryforward, 0, 1_000_000_000_000}
	}
	if creditCarryforward < 0 || creditCarryforward > 1_000_000_000_000 {
		return 0, &RangeError{"BuiltInGainsTax", "creditCarryforward", creditCarryforward, 0, 1_000_000_000_000}
	}
	return builtInGainsTax(builtInAtStart, taxedBefore, recognized, taxableIncome, lossCarryforward, creditCarryforward), nil
}

func builtInGainsTax(builtInAtStart, taxedBefore, recognized, taxableIncome, lossCarryforward, creditCarryforward int64) int64 {
	return max(0, federalCorporateIncomeTax(max(0, builtInGainTaxed(builtInAtStart, taxedBefore, recognized, taxableIncome)-lossCarryforward))-creditCarryforward)
}

// ExcessNetPassiveIncome computes the part of net passive income that is taxed: the share of passive
// income above 25% of gross receipts, applied to net passive income, and at most taxable income.
// Passive income that is recognized built-in gain is left out, because the built-in gains tax covers
// it.
//
// Law: IRC 1375(b)
//
// Arguments:
//   - grossReceipts: Gross receipts of the year, with all passive income (cents)
//   - passiveIncome: Passive investment income of the year: rents, royalties, dividends, interest and annuities (cents)
//   - netPassiveIncome: Passive investment income, without the part entered below as built-in gain, less the deductions directly connected with the rest (cents)
//   - taxableIncome: Taxable income figured as if it were a C corporation, without loss carryforwards (cents)
//   - builtInPart: Part of the passive income that counts as recognized built-in gain, such as rent or interest earned before the company became an S corporation and paid this year (Form 1120-S, Schedule D, Part III). Usually 0; above 0 only within five years of the change from a C corporation (cents)
func ExcessNetPassiveIncome(grossReceipts, passiveIncome, netPassiveIncome, taxableIncome, builtInPart int64) (int64, error) {
	if grossReceipts < 0 || grossReceipts > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessNetPassiveIncome", "grossReceipts", grossReceipts, 0, 1_000_000_000_000}
	}
	if passiveIncome < 0 || passiveIncome > 1_000_000_000 {
		return 0, &RangeError{"ExcessNetPassiveIncome", "passiveIncome", passiveIncome, 0, 1_000_000_000}
	}
	if netPassiveIncome < 0 || netPassiveIncome > 1_000_000_000 {
		return 0, &RangeError{"ExcessNetPassiveIncome", "netPassiveIncome", netPassiveIncome, 0, 1_000_000_000}
	}
	if taxableIncome < -1_000_000_000_000 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessNetPassiveIncome", "taxableIncome", taxableIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if builtInPart < 0 || builtInPart > 1_000_000_000 {
		return 0, &RangeError{"ExcessNetPassiveIncome", "builtInPart", builtInPart, 0, 1_000_000_000}
	}
	return excessNetPassiveIncome(grossReceipts, passiveIncome, netPassiveIncome, taxableIncome, builtInPart), nil
}

func excessNetPassiveIncome(grossReceipts, passiveIncome, netPassiveIncome, taxableIncome, builtInPart int64) int64 {
	counted := max(0, passiveIncome-builtInPart)
	scaledIncome := counted * (rateScale / passiveIncomeShare)
	return min(max(0, taxableIncome), halfUp(netPassiveIncome*max(0, scaledIncome-grossReceipts), max(1, scaledIncome)))
}

// ExcessPassiveIncomeTax computes the 21% tax on excess net passive income of an S corporation that
// still has earnings from its years as a C corporation. Zero without such earnings.
//
// Law: IRC 1375(a), 11(b)
//
// Arguments:
//   - grossReceipts: Gross receipts of the year, with all passive income (cents)
//   - passiveIncome: Passive investment income of the year: rents, royalties, dividends, interest and annuities (cents)
//   - netPassiveIncome: Passive investment income, without the part entered below as built-in gain, less the deductions directly connected with the rest (cents)
//   - taxableIncome: Taxable income figured as if it were a C corporation, without loss carryforwards (cents)
//   - builtInPart: Part of the passive income that counts as recognized built-in gain, such as rent or interest earned before the company became an S corporation and paid this year (Form 1120-S, Schedule D, Part III). Usually 0; above 0 only within five years of the change from a C corporation (cents)
//   - hasOldEarnings: Does it have accumulated earnings and profits from C corporation years at year end? (0 No, 1 Yes)
func ExcessPassiveIncomeTax(grossReceipts, passiveIncome, netPassiveIncome, taxableIncome, builtInPart, hasOldEarnings int64) (int64, error) {
	if grossReceipts < 0 || grossReceipts > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessPassiveIncomeTax", "grossReceipts", grossReceipts, 0, 1_000_000_000_000}
	}
	if passiveIncome < 0 || passiveIncome > 1_000_000_000 {
		return 0, &RangeError{"ExcessPassiveIncomeTax", "passiveIncome", passiveIncome, 0, 1_000_000_000}
	}
	if netPassiveIncome < 0 || netPassiveIncome > 1_000_000_000 {
		return 0, &RangeError{"ExcessPassiveIncomeTax", "netPassiveIncome", netPassiveIncome, 0, 1_000_000_000}
	}
	if taxableIncome < -1_000_000_000_000 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessPassiveIncomeTax", "taxableIncome", taxableIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if builtInPart < 0 || builtInPart > 1_000_000_000 {
		return 0, &RangeError{"ExcessPassiveIncomeTax", "builtInPart", builtInPart, 0, 1_000_000_000}
	}
	if hasOldEarnings < 0 || hasOldEarnings > 1 {
		return 0, &RangeError{"ExcessPassiveIncomeTax", "hasOldEarnings", hasOldEarnings, 0, 1}
	}
	return excessPassiveIncomeTax(grossReceipts, passiveIncome, netPassiveIncome, taxableIncome, builtInPart, hasOldEarnings), nil
}

func excessPassiveIncomeTax(grossReceipts, passiveIncome, netPassiveIncome, taxableIncome, builtInPart, hasOldEarnings int64) int64 {
	if hasOldEarnings == 1 {
		return federalCorporateIncomeTax(excessNetPassiveIncome(grossReceipts, passiveIncome, netPassiveIncome, taxableIncome, builtInPart))
	}
	return 0
}

// MeetsCorporateAmtIncomeTest computes whether a corporation meets the $1 billion income test for one
// test year (1 = yes). A corporation that has met the test for any year ending after 2021 owes the tax
// in every later year, unless the IRS agrees to release it.
//
// Law: IRC 59(k)(1)(A), (B)
//
// Arguments:
//   - groupIncome3Years: Adjusted financial statement income of the whole group, three years ending with the test year added together (cents)
//   - foreignParent: Is it part of a group with a foreign parent? (0 No, 1 Yes)
//   - ownIncome3Years: Only for a foreign parent: the corporation's own income for the same three years (cents)
func MeetsCorporateAmtIncomeTest(groupIncome3Years, foreignParent, ownIncome3Years int64) (int64, error) {
	if groupIncome3Years < -100_000_000_000_000 || groupIncome3Years > 100_000_000_000_000 {
		return 0, &RangeError{"MeetsCorporateAmtIncomeTest", "groupIncome3Years", groupIncome3Years, -100_000_000_000_000, 100_000_000_000_000}
	}
	if foreignParent < 0 || foreignParent > 1 {
		return 0, &RangeError{"MeetsCorporateAmtIncomeTest", "foreignParent", foreignParent, 0, 1}
	}
	if ownIncome3Years < -100_000_000_000_000 || ownIncome3Years > 100_000_000_000_000 {
		return 0, &RangeError{"MeetsCorporateAmtIncomeTest", "ownIncome3Years", ownIncome3Years, -100_000_000_000_000, 100_000_000_000_000}
	}
	return meetsCorporateAmtIncomeTest(groupIncome3Years, foreignParent, ownIncome3Years), nil
}

func meetsCorporateAmtIncomeTest(groupIncome3Years, foreignParent, ownIncome3Years int64) int64 {
	if groupIncome3Years <= corporateAmtFrom*3 {
		return 0
	}
	if foreignParent == 1 {
		if corporateAmtForeignParentFrom*3 <= ownIncome3Years {
			return 1
		}
		return 0
	}
	return 1
}

// CorporateAlternativeMinimumTax computes the 15% minimum tax on adjusted financial statement income
// of an applicable corporation, less its regular tax and its base erosion tax.
//
// Law: IRC 55(a), (b)(2)
//
// Arguments:
//   - statementIncome: Adjusted financial statement income of the year (IRC 56A) (cents)
//   - foreignCredit: Corporate AMT foreign tax credit (cents)
//   - regularTax: Regular tax after the foreign tax credit (cents)
//   - baseErosionTax: Base erosion and anti-abuse tax of the year (cents)
func CorporateAlternativeMinimumTax(statementIncome, foreignCredit, regularTax, baseErosionTax int64) (int64, error) {
	if statementIncome < -100_000_000_000_000 || statementIncome > 100_000_000_000_000 {
		return 0, &RangeError{"CorporateAlternativeMinimumTax", "statementIncome", statementIncome, -100_000_000_000_000, 100_000_000_000_000}
	}
	if foreignCredit < 0 || foreignCredit > 100_000_000_000_000 {
		return 0, &RangeError{"CorporateAlternativeMinimumTax", "foreignCredit", foreignCredit, 0, 100_000_000_000_000}
	}
	if regularTax < 0 || regularTax > 100_000_000_000_000 {
		return 0, &RangeError{"CorporateAlternativeMinimumTax", "regularTax", regularTax, 0, 100_000_000_000_000}
	}
	if baseErosionTax < 0 || baseErosionTax > 100_000_000_000_000 {
		return 0, &RangeError{"CorporateAlternativeMinimumTax", "baseErosionTax", baseErosionTax, 0, 100_000_000_000_000}
	}
	return corporateAlternativeMinimumTax(statementIncome, foreignCredit, regularTax, baseErosionTax), nil
}

func corporateAlternativeMinimumTax(statementIncome, foreignCredit, regularTax, baseErosionTax int64) int64 {
	return max(0, halfUp(max(0, statementIncome)*corporateAmtRate, rateScale)-foreignCredit-regularTax-baseErosionTax)
}

// OwesBaseErosionTax computes whether a corporation (not an S corporation, mutual fund or REIT) must
// compute the base erosion tax: average receipts of at least $500 million and deductible payments to
// foreign affiliates of at least 3% of deductions, 2% for groups with a bank or securities dealer (1 =
// yes).
//
// Law: IRC 59A(e)(1), (c)(4)
//
// Arguments:
//   - receipts3Years: Gross receipts of the group for the three years before this one, added together (cents)
//   - erosionBenefits: Deductions for payments to related foreign persons (base erosion tax benefits) (cents)
//   - deductions: All deductions counted in the base erosion percentage (cents)
//   - bankOrDealer: Does the group include a bank or a registered securities dealer? (0 No, 1 Yes)
func OwesBaseErosionTax(receipts3Years, erosionBenefits, deductions, bankOrDealer int64) (int64, error) {
	if receipts3Years < 0 || receipts3Years > 100_000_000_000_000 {
		return 0, &RangeError{"OwesBaseErosionTax", "receipts3Years", receipts3Years, 0, 100_000_000_000_000}
	}
	if erosionBenefits < 0 || erosionBenefits > 1_000_000_000_000 {
		return 0, &RangeError{"OwesBaseErosionTax", "erosionBenefits", erosionBenefits, 0, 1_000_000_000_000}
	}
	if deductions < 0 || deductions > 1_000_000_000_000 {
		return 0, &RangeError{"OwesBaseErosionTax", "deductions", deductions, 0, 1_000_000_000_000}
	}
	if bankOrDealer < 0 || bankOrDealer > 1 {
		return 0, &RangeError{"OwesBaseErosionTax", "bankOrDealer", bankOrDealer, 0, 1}
	}
	return owesBaseErosionTax(receipts3Years, erosionBenefits, deductions, bankOrDealer), nil
}

func owesBaseErosionTax(receipts3Years, erosionBenefits, deductions, bankOrDealer int64) int64 {
	var share int64
	if bankOrDealer == 1 {
		share = baseErosionShareFromBank
	} else {
		share = baseErosionShareFrom
	}
	if baseErosionReceiptsFrom*3 <= receipts3Years {
		if max(1, deductions*share) <= erosionBenefits*rateScale {
			return 1
		}
		return 0
	}
	return 0
}

// BaseErosionTax computes the base erosion tax: 10.5% (11.5% for groups with a bank or dealer) of
// modified taxable income, less the regular tax reduced by most credits. The research credit, and most
// of the housing and energy credits, do not reduce the regular tax here.
//
// Law: IRC 59A(b)
//
// Arguments:
//   - modifiedIncome: Taxable income with payments to related foreign persons added back (cents)
//   - regularTax: Regular tax before credits (cents)
//   - credits: All credits allowed against the regular tax (cents)
//   - researchCredit: The part of those credits that is the research credit (cents)
//   - otherCredits: The part of those credits that is low-income housing, renewable electricity or energy investment credit (cents)
//   - bankOrDealer: Does the group include a bank or a registered securities dealer? (0 No, 1 Yes)
func BaseErosionTax(modifiedIncome, regularTax, credits, researchCredit, otherCredits, bankOrDealer int64) (int64, error) {
	if modifiedIncome < -100_000_000_000_000 || modifiedIncome > 100_000_000_000_000 {
		return 0, &RangeError{"BaseErosionTax", "modifiedIncome", modifiedIncome, -100_000_000_000_000, 100_000_000_000_000}
	}
	if regularTax < 0 || regularTax > 100_000_000_000_000 {
		return 0, &RangeError{"BaseErosionTax", "regularTax", regularTax, 0, 100_000_000_000_000}
	}
	if credits < 0 || credits > 100_000_000_000_000 {
		return 0, &RangeError{"BaseErosionTax", "credits", credits, 0, 100_000_000_000_000}
	}
	if researchCredit < 0 || researchCredit > 100_000_000_000_000 {
		return 0, &RangeError{"BaseErosionTax", "researchCredit", researchCredit, 0, 100_000_000_000_000}
	}
	if otherCredits < 0 || otherCredits > 100_000_000_000_000 {
		return 0, &RangeError{"BaseErosionTax", "otherCredits", otherCredits, 0, 100_000_000_000_000}
	}
	if bankOrDealer < 0 || bankOrDealer > 1 {
		return 0, &RangeError{"BaseErosionTax", "bankOrDealer", bankOrDealer, 0, 1}
	}
	return baseErosionTax(modifiedIncome, regularTax, credits, researchCredit, otherCredits, bankOrDealer), nil
}

func baseErosionTax(modifiedIncome, regularTax, credits, researchCredit, otherCredits, bankOrDealer int64) int64 {
	var rate int64
	if bankOrDealer == 1 {
		rate = baseErosionRate + baseErosionBankIncrease
	} else {
		rate = baseErosionRate
	}
	floor := halfUp(max(0, modifiedIncome)*rate, rateScale)
	before := max(0, floor-max(0, regularTax-max(0, credits-researchCredit)))
	spared := halfUp(min(otherCredits, before)*baseErosionCreditShare, rateScale)
	return max(0, floor-max(0, regularTax-max(0, credits-(researchCredit+spared))))
}

// BonusDepreciation computes the first-year deduction for equipment and similar property placed in
// service in the year and acquired after January 19, 2025: 100% of its adjusted basis, which is the
// cost less any part already deducted under section 179. Property counts as acquired no later than the
// day of a written binding contract to buy it.
//
// Law: IRC 168(k)(1), (2), (7)
//
// Arguments:
//   - cost: Basis of the property placed in service this year, before any section 179 deduction (usually its cost) (cents)
//   - section179: Part of that basis deducted under section 179 (cents)
//
// Applies only if:
//   - The property was placed in service in this tax year (IRC 168(k)(1)(A))
//   - The property was acquired after January 19, 2025, with no written binding contract to buy it on or before that day (Pub. L. 119-21, sec. 70301(c)(1), (4), note to IRC 168)
//   - The property is qualified property, for example with a recovery period of 20 years or less, and is not excluded by its use (IRC 168(k)(2)(A), (D), (9))
//   - The property is new, or it is used property that the business never used before and bought from an unrelated seller (IRC 168(k)(2)(A)(ii), (E)(i))
//   - The business did not elect out of bonus depreciation for this class of property (IRC 168(k)(7))
func BonusDepreciation(cost, section179 int64) (int64, error) {
	if cost < 0 || cost > 1_000_000_000_000 {
		return 0, &RangeError{"BonusDepreciation", "cost", cost, 0, 1_000_000_000_000}
	}
	if section179 < 0 || section179 > 1_000_000_000_000 {
		return 0, &RangeError{"BonusDepreciation", "section179", section179, 0, 1_000_000_000_000}
	}
	return bonusDepreciation(cost, section179), nil
}

func bonusDepreciation(cost, section179 int64) int64 {
	return halfUp(max(0, cost-section179)*bonusDepreciationRate, rateScale)
}

// ExcessBusinessLoss computes the part of an individual's business loss that may not be used against
// other income this year: losses above $256,000, or $512,000 on a joint return. It becomes a net
// operating loss for later years.
//
// Law: IRC 461(l)(1), (3); Rev. Proc. 2025-32, sec. 4.31
//
// Arguments:
//   - deductions: Deductions of all businesses of the taxpayer (cents)
//   - income: Gross income and gains of all those businesses (cents)
//   - joint: Is it a joint return? (0 No, 1 Yes)
func ExcessBusinessLoss(deductions, income, joint int64) (int64, error) {
	if deductions < 0 || deductions > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessBusinessLoss", "deductions", deductions, 0, 1_000_000_000_000}
	}
	if income < 0 || income > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessBusinessLoss", "income", income, 0, 1_000_000_000_000}
	}
	if joint < 0 || joint > 1 {
		return 0, &RangeError{"ExcessBusinessLoss", "joint", joint, 0, 1}
	}
	return excessBusinessLoss(deductions, income, joint), nil
}

func excessBusinessLoss(deductions, income, joint int64) int64 {
	var allowed int64
	if joint == 1 {
		allowed = excessLossFromJoint
	} else {
		allowed = excessLossFrom
	}
	return max(0, deductions-(income+allowed))
}

// UnrelatedBusinessIncomeTax computes the 21% tax on a nonprofit corporation's income from up to three
// businesses unrelated to its purpose, after one $1,000 deduction. A loss in one business does not
// reduce the income of another.
//
// Law: IRC 511(a)(1), 512(a)(6), 512(b)(12), 11(b)
//
// Arguments:
//   - income1: Taxable income or loss of the first unrelated business (cents)
//   - income2: Second unrelated business, or zero (cents)
//   - income3: Third unrelated business, or zero (cents)
func UnrelatedBusinessIncomeTax(income1, income2, income3 int64) (int64, error) {
	if income1 < -1_000_000_000_000 || income1 > 1_000_000_000_000 {
		return 0, &RangeError{"UnrelatedBusinessIncomeTax", "income1", income1, -1_000_000_000_000, 1_000_000_000_000}
	}
	if income2 < -1_000_000_000_000 || income2 > 1_000_000_000_000 {
		return 0, &RangeError{"UnrelatedBusinessIncomeTax", "income2", income2, -1_000_000_000_000, 1_000_000_000_000}
	}
	if income3 < -1_000_000_000_000 || income3 > 1_000_000_000_000 {
		return 0, &RangeError{"UnrelatedBusinessIncomeTax", "income3", income3, -1_000_000_000_000, 1_000_000_000_000}
	}
	return unrelatedBusinessIncomeTax(income1, income2, income3), nil
}

func unrelatedBusinessIncomeTax(income1, income2, income3 int64) int64 {
	return federalCorporateIncomeTax(max(0, income1) + max(0, income2) + max(0, income3) - unrelatedIncomeDeduction)
}

// TipCredit computes the income tax credit for one employee and one month: the employer's Social
// Security tax (6.2%) and Medicare tax (1.45%) on tips above what was needed to bring pay up to the
// federal minimum wage ($5.15 an hour for food and drink, $7.25 for hair, nail, skin and body care).
// Tips over the yearly Social Security wage base earn only the 1.45%.
//
// Law: IRC 45B(a), (b); 3111; Form 8846
//
// Arguments:
//   - tips: Tips of the month on which the employer paid Medicare tax, whether or not the employee reported them (cents)
//   - wages: Wages paid for the month, without tips (cents)
//   - hours: Hours worked in the month, in hundredths of an hour (in hundredths: 12.5 is 1250)
//   - service: Kind of business (0 Food or drink, 1 Hair nail skin or body care)
//   - tipsUnderWageBase: Part of these tips on which the employer also paid Social Security tax (all of them until the employee passes the yearly wage base) (cents)
//
// Applies only if:
//   - Customers customarily tip the employees who provide this service (IRC 45B(b)(2))
//   - The employer does not also deduct the tax for which it claims the credit (IRC 45B(c))
//   - The employer has not elected to go without this credit for the year (IRC 45B(d))
func TipCredit(tips, wages, hours, service, tipsUnderWageBase int64) (int64, error) {
	if tips < 0 || tips > 10_000_000_000 {
		return 0, &RangeError{"TipCredit", "tips", tips, 0, 10_000_000_000}
	}
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"TipCredit", "wages", wages, 0, 10_000_000_000}
	}
	if hours < 0 || hours > 74_400 {
		return 0, &RangeError{"TipCredit", "hours", hours, 0, 74_400}
	}
	if service < 0 || service > 1 {
		return 0, &RangeError{"TipCredit", "service", service, 0, 1}
	}
	if tipsUnderWageBase < 0 || tipsUnderWageBase > 10_000_000_000 {
		return 0, &RangeError{"TipCredit", "tipsUnderWageBase", tipsUnderWageBase, 0, 10_000_000_000}
	}
	return tipCredit(tips, wages, hours, service, tipsUnderWageBase), nil
}

func tipCredit(tips, wages, hours, service, tipsUnderWageBase int64) int64 {
	var minimumWage int64
	if service == 0 {
		minimumWage = tipCreditFoodMinimumWage
	} else {
		minimumWage = tipCreditBeautyMinimumWage
	}
	creditable := max(0, tips*100-max(0, minimumWage*hours-wages*100))
	return halfUp(creditable*medicareRateEmployer+min(creditable, tipsUnderWageBase*100)*ssRateEmployer, rateScale*100)
}

// HealthPlanResearchFee computes the yearly fee an employer with a self-insured health plan (or an
// insurer) pays for each covered life, employees and dependents together. The rate depends on the date
// the plan year ends.
//
// Law: IRC 4375, 4376; Notice 2025-61; notice in IRB 2026-48
//
// Arguments:
//   - averageLives: Average number of covered lives in the plan year, in hundredths (in hundredths: 12.5 is 1250)
//   - planYearEnd: When the plan year ends (0 Oct 2024 to Sep 2025, 1 Oct 2025 to Sep 2026, 2 Oct 2026 to Sep 2027)
func HealthPlanResearchFee(averageLives, planYearEnd int64) (int64, error) {
	if averageLives < 0 || averageLives > 1_000_000_000 {
		return 0, &RangeError{"HealthPlanResearchFee", "averageLives", averageLives, 0, 1_000_000_000}
	}
	if planYearEnd < 0 || planYearEnd > 2 {
		return 0, &RangeError{"HealthPlanResearchFee", "planYearEnd", planYearEnd, 0, 2}
	}
	return healthPlanResearchFee(averageLives, planYearEnd), nil
}

func healthPlanResearchFee(averageLives, planYearEnd int64) int64 {
	var unitRate int64
	if planYearEnd == 0 {
		unitRate = planFee2025
	} else {
		if planYearEnd == 1 {
			unitRate = planFee2026
		} else {
			unitRate = planFee2027
		}
	}
	return halfUp(averageLives*unitRate, microsPerCentHundredths)
}

// MisclassifiedWorkerTax computes what an employer owes for one worker and one year after treating an
// employee as a contractor by mistake: a reduced share of the income tax and employee taxes that were
// not withheld, plus the full employer share. The share doubles if required Forms 1099 were not filed
// and there was no reasonable cause.
//
// Law: IRC 3509(a), (b), 3111; IRS Pub. 15 (2026), sec. 2
//
// Arguments:
//   - wages: Pay of the worker for the year (cents)
//   - filed1099: Were the required Forms 1099 filed? (0 No, 1 Yes)
//   - excused: If not: was there a reasonable cause for that, and no willful neglect? (0 No, 1 Yes)
func MisclassifiedWorkerTax(wages, filed1099, excused int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"MisclassifiedWorkerTax", "wages", wages, 0, 10_000_000_000}
	}
	if filed1099 < 0 || filed1099 > 1 {
		return 0, &RangeError{"MisclassifiedWorkerTax", "filed1099", filed1099, 0, 1}
	}
	if excused < 0 || excused > 1 {
		return 0, &RangeError{"MisclassifiedWorkerTax", "excused", excused, 0, 1}
	}
	return misclassifiedWorkerTax(wages, filed1099, excused), nil
}

func misclassifiedWorkerTax(wages, filed1099, excused int64) int64 {
	var low int64
	if filed1099 == 1 {
		low = 1
	} else {
		low = excused
	}
	var incomeRate int64
	if low == 1 {
		incomeRate = misclassifiedIncomeTaxRate
	} else {
		incomeRate = misclassifiedIncomeTaxRateNo1099
	}
	var share int64
	if low == 1 {
		share = misclassifiedEmployeeShare
	} else {
		share = misclassifiedEmployeeShareNo1099
	}
	socialRate := ssRateEmployer + ssRateEmployee*share/rateScale
	medicareRate := medicareRateEmployer + medicareRateEmployee*share/rateScale
	return halfUp(wages*(incomeRate+medicareRate)+min(wages, ssWageBase)*socialRate+max(0, wages-additionalMedicareWithholdFrom)*(additionalMedicareRate*share/rateScale), rateScale)
}

// NonresidentAlienAddOn computes the amount added to one paycheck of a nonresident alien employee
// before figuring federal income tax withholding, because such employees have no standard deduction.
// It is not pay: it is not taxed, and does not count for Social Security, Medicare, FUTA or Form W-2.
// Students and apprentices from India are exempt from it.
//
// Law: IRS Pub. 15-T (2026), Withholding Adjustment for Nonresident Alien Employees, Tables 1 and 2
//
// Arguments:
//   - payPeriod: How often the employee is paid (0 Weekly, 1 Every two weeks, 2 Twice a month, 3 Monthly, 4 Quarterly, 5 Twice a year, 6 Yearly, 7 Daily or irregular)
//   - formW4: Which Form W-4 the employee has on file (0 2019 or earlier, 1 2020 or later)
//   - days: Only for daily or irregular pay: days in the payroll period (whole number)
func NonresidentAlienAddOn(payPeriod, formW4, days int64) (int64, error) {
	if payPeriod < 0 || payPeriod > 7 {
		return 0, &RangeError{"NonresidentAlienAddOn", "payPeriod", payPeriod, 0, 7}
	}
	if formW4 < 0 || formW4 > 1 {
		return 0, &RangeError{"NonresidentAlienAddOn", "formW4", formW4, 0, 1}
	}
	if days < 1 || days > 366 {
		return 0, &RangeError{"NonresidentAlienAddOn", "days", days, 1, 366}
	}
	return nonresidentAlienAddOn(payPeriod, formW4, days), nil
}

func nonresidentAlienAddOn(payPeriod, formW4, days int64) int64 {
	var days2 int64
	if payPeriod == 7 {
		days2 = days
	} else {
		days2 = 1
	}
	var each int64
	if formW4 == 0 {
		if payPeriod == 0 {
			each = alienAddOldWeekly
		} else {
			if payPeriod == 1 {
				each = alienAddOldBiweekly
			} else {
				if payPeriod == 2 {
					each = alienAddOldSemimonthly
				} else {
					if payPeriod == 3 {
						each = alienAddOldMonthly
					} else {
						if payPeriod == 4 {
							each = alienAddOldQuarterly
						} else {
							if payPeriod == 5 {
								each = alienAddOldSemiannually
							} else {
								if payPeriod == 6 {
									each = alienAddOldAnnually
								} else {
									each = alienAddOldDaily
								}
							}
						}
					}
				}
			}
		}
	} else {
		if payPeriod == 0 {
			each = alienAddNewWeekly
		} else {
			if payPeriod == 1 {
				each = alienAddNewBiweekly
			} else {
				if payPeriod == 2 {
					each = alienAddNewSemimonthly
				} else {
					if payPeriod == 3 {
						each = alienAddNewMonthly
					} else {
						if payPeriod == 4 {
							each = alienAddNewQuarterly
						} else {
							if payPeriod == 5 {
								each = alienAddNewSemiannually
							} else {
								if payPeriod == 6 {
									each = alienAddNewAnnually
								} else {
									each = alienAddNewDaily
								}
							}
						}
					}
				}
			}
		}
	}
	return each * days2
}

// GamblingWinningsWithheld computes the 24% income tax withheld from winnings of more than $5,000
// after subtracting the bet. Bets other than lotteries, sweepstakes and pools count only when the
// winnings are at least 300 times the bet. Identical bets, placed with the same payer on the same
// event, count as one: add their winnings and add the bets. A prize that is not money counts at its
// fair market value, and winnings paid in installments count with all payments together. Backup
// withholding is a different rule.
//
// Law: IRC 3402(q); IRC 1(j)(2)(F); 26 CFR 31.3402(q)-1
//
// Arguments:
//   - winnings: Amount paid to the winner on all identical bets together, prizes at fair market value (cents)
//   - bet: Amount of all these identical bets together (cents)
//   - kind: Kind of bet (0 Lottery or sweepstakes or wagering pool, 1 Other bet including horse and dog races and jai alai)
//
// Applies only if:
//   - The winnings are not from a slot machine, keno or bingo (IRC 3402(q)(5))
//   - The winner is not a foreign person whose winnings bear the 30% withholding tax (IRC 3402(q)(2))
func GamblingWinningsWithheld(winnings, bet, kind int64) (int64, error) {
	if winnings < 0 || winnings > 1_000_000_000_000 {
		return 0, &RangeError{"GamblingWinningsWithheld", "winnings", winnings, 0, 1_000_000_000_000}
	}
	if bet < 0 || bet > 10_000_000_000 {
		return 0, &RangeError{"GamblingWinningsWithheld", "bet", bet, 0, 10_000_000_000}
	}
	if kind < 0 || kind > 1 {
		return 0, &RangeError{"GamblingWinningsWithheld", "kind", kind, 0, 1}
	}
	return gamblingWinningsWithheld(winnings, bet, kind), nil
}

func gamblingWinningsWithheld(winnings, bet, kind int64) int64 {
	proceeds := max(0, winnings-bet)
	var odds int64
	if kind == 0 {
		odds = 0
	} else {
		odds = gamblingWithholdingOdds
	}
	if proceeds <= gamblingWithholdingFrom {
		return 0
	}
	if bet*odds <= proceeds {
		return halfUp(proceeds*gamblingWithholdingRate, rateScale)
	}
	return 0
}

// FutaCreditAdjustment computes the part of the 5.4% state credit an employer in one state loses
// because some wages were exempt from state tax or some state tax was paid late or not at all.
// Computed exactly and rounded once, as the worksheet asks.
//
// Law: IRC 3302(a), (b), (c)(1); Instructions for Form 940 (2026), Worksheet for line 10
//
// Arguments:
//   - futaWages: Taxable FUTA wages of the year (Form 940, line 7) (cents)
//   - stateWages: Taxable state unemployment wages of the year (cents)
//   - experienceRate: State unemployment tax rate of the employer, per 100,000 (2.7% is 2700) (per 100,000: 1% is 1000)
//   - paidOnTime: State unemployment tax paid by the due date of Form 940 (cents)
//   - paidLate: State unemployment tax paid after that date (cents)
func FutaCreditAdjustment(futaWages, stateWages, experienceRate, paidOnTime, paidLate int64) (int64, error) {
	if futaWages < 0 || futaWages > 1_000_000_000_000 {
		return 0, &RangeError{"FutaCreditAdjustment", "futaWages", futaWages, 0, 1_000_000_000_000}
	}
	if stateWages < 0 || stateWages > 1_000_000_000_000 {
		return 0, &RangeError{"FutaCreditAdjustment", "stateWages", stateWages, 0, 1_000_000_000_000}
	}
	if experienceRate < 0 || experienceRate > 100_000 {
		return 0, &RangeError{"FutaCreditAdjustment", "experienceRate", experienceRate, 0, 100_000}
	}
	if paidOnTime < 0 || paidOnTime > 1_000_000_000_000 {
		return 0, &RangeError{"FutaCreditAdjustment", "paidOnTime", paidOnTime, 0, 1_000_000_000_000}
	}
	if paidLate < 0 || paidLate > 1_000_000_000_000 {
		return 0, &RangeError{"FutaCreditAdjustment", "paidLate", paidLate, 0, 1_000_000_000_000}
	}
	return futaCreditAdjustment(futaWages, stateWages, experienceRate, paidOnTime, paidLate), nil
}

func futaCreditAdjustment(futaWages, stateWages, experienceRate, paidOnTime, paidLate int64) int64 {
	maximum := futaWages * futaCreditRate
	timely := paidOnTime*rateScale + stateWages*max(0, futaCreditRate-experienceRate)
	remaining := max(0, maximum-timely)
	late := min(remaining, paidLate*rateScale)
	return halfUp(max(0, remaining*10-late*(futaLatePaymentShare*10/rateScale)), rateScale*10)
}

// FutaTaxForYear computes the employer's federal unemployment tax for the year in one state without a
// credit reduction: 0.6% of taxable wages, plus 5.4% if all wages were exempt from state unemployment
// tax, or plus the line 10 adjustment if only some were exempt or some state tax was paid late.
//
// Law: IRC 3301, 3302; Form 940 (2026), lines 8 to 12
//
// Arguments:
//   - futaWages: Taxable FUTA wages of the year (Form 940, line 7) (cents)
//   - stateWages: Taxable state unemployment wages of the year (cents)
//   - experienceRate: State unemployment tax rate of the employer, per 100,000 (2.7% is 2700) (per 100,000: 1% is 1000)
//   - paidOnTime: State unemployment tax paid by the due date of Form 940 (cents)
//   - paidLate: State unemployment tax paid after that date (cents)
//   - stateTax: State unemployment tax situation (0 All paid on time, 1 All wages exempt from state tax, 2 Some wages exempt or some tax late)
func FutaTaxForYear(futaWages, stateWages, experienceRate, paidOnTime, paidLate, stateTax int64) (int64, error) {
	if futaWages < 0 || futaWages > 1_000_000_000_000 {
		return 0, &RangeError{"FutaTaxForYear", "futaWages", futaWages, 0, 1_000_000_000_000}
	}
	if stateWages < 0 || stateWages > 1_000_000_000_000 {
		return 0, &RangeError{"FutaTaxForYear", "stateWages", stateWages, 0, 1_000_000_000_000}
	}
	if experienceRate < 0 || experienceRate > 100_000 {
		return 0, &RangeError{"FutaTaxForYear", "experienceRate", experienceRate, 0, 100_000}
	}
	if paidOnTime < 0 || paidOnTime > 1_000_000_000_000 {
		return 0, &RangeError{"FutaTaxForYear", "paidOnTime", paidOnTime, 0, 1_000_000_000_000}
	}
	if paidLate < 0 || paidLate > 1_000_000_000_000 {
		return 0, &RangeError{"FutaTaxForYear", "paidLate", paidLate, 0, 1_000_000_000_000}
	}
	if stateTax < 0 || stateTax > 2 {
		return 0, &RangeError{"FutaTaxForYear", "stateTax", stateTax, 0, 2}
	}
	return futaTaxForYear(futaWages, stateWages, experienceRate, paidOnTime, paidLate, stateTax), nil
}

func futaTaxForYear(futaWages, stateWages, experienceRate, paidOnTime, paidLate, stateTax int64) int64 {
	var adjustment int64
	if stateTax == 0 {
		adjustment = 0
	} else {
		if stateTax == 1 {
			adjustment = halfUp(futaWages*futaCreditRate, rateScale)
		} else {
			adjustment = futaCreditAdjustment(futaWages, stateWages, experienceRate, paidOnTime, paidLate)
		}
	}
	return halfUp(futaWages*(futaRate-futaCreditRate), rateScale) + adjustment
}

// FarmWagesTaxable computes whether cash wages of a farm worker count for Social Security and Medicare
// tax this year (1 = yes): the worker got $150 or more, or the farm spent $2,500 or more on farm
// labor. A child under 18 on the farm of its parents is never covered.
//
// Law: IRC 3121(a)(8)(B), (b)(3)(A)
//
// Arguments:
//   - workerCash: Cash wages paid to this worker for farm work this year (cents)
//   - farmTotal: All amounts the employer spent on farm labor this year (cents)
//   - handHarvest: Is this a piece-rate hand-harvest worker who commutes daily and did farm work for less than 13 weeks last year? (0 No, 1 Yes)
//   - ownChild: Is this worker under 18 and the child of the farm's only owner, or of every partner? (0 No, 1 Yes)
func FarmWagesTaxable(workerCash, farmTotal, handHarvest, ownChild int64) (int64, error) {
	if workerCash < 0 || workerCash > 1_000_000_000_000 {
		return 0, &RangeError{"FarmWagesTaxable", "workerCash", workerCash, 0, 1_000_000_000_000}
	}
	if farmTotal < 0 || farmTotal > 1_000_000_000_000 {
		return 0, &RangeError{"FarmWagesTaxable", "farmTotal", farmTotal, 0, 1_000_000_000_000}
	}
	if handHarvest < 0 || handHarvest > 1 {
		return 0, &RangeError{"FarmWagesTaxable", "handHarvest", handHarvest, 0, 1}
	}
	if ownChild < 0 || ownChild > 1 {
		return 0, &RangeError{"FarmWagesTaxable", "ownChild", ownChild, 0, 1}
	}
	return farmWagesTaxable(workerCash, farmTotal, handHarvest, ownChild), nil
}

func farmWagesTaxable(workerCash, farmTotal, handHarvest, ownChild int64) int64 {
	if ownChild == 1 {
		return 0
	}
	if farmWorkerTest <= workerCash {
		return 1
	}
	if handHarvest == 1 {
		return 0
	}
	if farmGroupTest <= farmTotal {
		return 1
	}
	return 0
}

// IsSemiweeklyDepositor computes whether an employer deposits payroll taxes semiweekly (1) or monthly
// (0): semiweekly when more than $50,000 was reported for the lookback period, or once $100,000 has
// built up on any day this year or last year. New employers have a lookback amount of zero.
//
// Law: 26 CFR 31.6302-1(b)(2), (3); IRS Pub. 15 (2026), sec. 11
//
// Arguments:
//   - lookbackTax: Form 941 taxes reported for the lookback period (for 2026: July 1, 2024 to June 30, 2025); 0 for quarters before the business had employees (cents)
//   - largestDay: Largest amount of tax built up within one deposit period on any earlier day of this year or last year (cents)
func IsSemiweeklyDepositor(lookbackTax, largestDay int64) (int64, error) {
	if lookbackTax < 0 || lookbackTax > 1_000_000_000_000 {
		return 0, &RangeError{"IsSemiweeklyDepositor", "lookbackTax", lookbackTax, 0, 1_000_000_000_000}
	}
	if largestDay < 0 || largestDay > 1_000_000_000_000 {
		return 0, &RangeError{"IsSemiweeklyDepositor", "largestDay", largestDay, 0, 1_000_000_000_000}
	}
	return isSemiweeklyDepositor(lookbackTax, largestDay), nil
}

func isSemiweeklyDepositor(lookbackTax, largestDay int64) int64 {
	if depositNextDayFrom <= largestDay {
		return 1
	}
	if lookbackTax <= depositLookbackLimit {
		return 0
	}
	return 1
}

// IsNextDayDepositDue computes whether payroll taxes must be deposited by the next business day (1 =
// yes) because $100,000 or more has built up since the current deposit period began, or since the last
// day on which $100,000 was reached.
//
// Law: 26 CFR 31.6302-1(c)(3); IRS Pub. 15 (2026), sec. 11
//
// Arguments:
//   - accumulated: Tax built up since the current monthly or semiweekly deposit period began, counted anew from the day after a day on which it reached $100,000 (cents)
func IsNextDayDepositDue(accumulated int64) (int64, error) {
	if accumulated < 0 || accumulated > 1_000_000_000_000 {
		return 0, &RangeError{"IsNextDayDepositDue", "accumulated", accumulated, 0, 1_000_000_000_000}
	}
	return isNextDayDepositDue(accumulated), nil
}

func isNextDayDepositDue(accumulated int64) int64 {
	if depositNextDayFrom <= accumulated {
		return 1
	}
	return 0
}

// MayPayWithForm941 computes whether the tax of a quarter may be paid with a timely Form 941 instead
// of being deposited (1 = yes): the tax of this quarter or of the quarter before is under $2,500 and
// no next-day deposit was due this quarter.
//
// Law: 26 CFR 31.6302-1(f)(4)(i), (ii); IRS Pub. 15 (2026), sec. 11
//
// Arguments:
//   - thisQuarter: Total tax for this quarter (Form 941, line 12) (cents)
//   - lastQuarter: Total tax for the quarter before (cents)
//   - nextDayThisQuarter: Did $100,000 or more build up on any day this quarter? (0 No, 1 Yes)
func MayPayWithForm941(thisQuarter, lastQuarter, nextDayThisQuarter int64) (int64, error) {
	if thisQuarter < 0 || thisQuarter > 1_000_000_000_000 {
		return 0, &RangeError{"MayPayWithForm941", "thisQuarter", thisQuarter, 0, 1_000_000_000_000}
	}
	if lastQuarter < 0 || lastQuarter > 1_000_000_000_000 {
		return 0, &RangeError{"MayPayWithForm941", "lastQuarter", lastQuarter, 0, 1_000_000_000_000}
	}
	if nextDayThisQuarter < 0 || nextDayThisQuarter > 1 {
		return 0, &RangeError{"MayPayWithForm941", "nextDayThisQuarter", nextDayThisQuarter, 0, 1}
	}
	return mayPayWithForm941(thisQuarter, lastQuarter, nextDayThisQuarter), nil
}

func mayPayWithForm941(thisQuarter, lastQuarter, nextDayThisQuarter int64) int64 {
	if nextDayThisQuarter == 1 {
		return 0
	}
	if depositSmallQuarter <= min(thisQuarter, lastQuarter) {
		return 0
	}
	return 1
}

// DepositShortfallAllowed computes how much a payroll tax deposit may fall short without a penalty:
// $100 or 2% of the deposit due, whichever is more, if the rest is paid by the make-up date.
//
// Law: 26 CFR 31.6302-1(f)(1)
//
// Arguments:
//   - depositDue: Payroll tax that had to be deposited (cents)
func DepositShortfallAllowed(depositDue int64) (int64, error) {
	if depositDue < 0 || depositDue > 1_000_000_000_000 {
		return 0, &RangeError{"DepositShortfallAllowed", "depositDue", depositDue, 0, 1_000_000_000_000}
	}
	return depositShortfallAllowed(depositDue), nil
}

func depositShortfallAllowed(depositDue int64) int64 {
	return max(depositShortfallLeast, halfUp(depositDue*depositShortfallRate, rateScale))
}

// ForeignPersonWithholding computes the tax withheld from U.S.-source interest, dividends, rents,
// royalties, service fees and similar income paid to a foreign person: 30%, a lower treaty rate if the
// payee claims one, 14% of a taxable scholarship for a student or scholar on an F, J, M or Q visa, or
// 4% of investment income of a foreign private foundation. Pay for services performed outside the
// United States is not U.S.-source income.
//
// Law: IRC 1441(a), (b), (c), 1442(a), 1443(b)
//
// Arguments:
//   - payment: Gross amount of the payment (cents)
//   - payee: Which rate applies (0 No treaty claim, 1 Treaty claim on file, 2 Foreign private foundation with tax on its investment income, 3 Taxable scholarship of a person on an F or J or M or Q visa)
//   - treatyRate: Only with a treaty claim: the treaty rate per 100,000 (15% is 15000) (per 100,000: 1% is 1000)
//
// Applies only if:
//   - The payment is income from sources within the United States (IRC 1441(a))
//   - The income does not belong to a U.S. business of the payee, or it is pay for personal services (IRC 1441(c)(1))
//   - If the payment is interest, it is not portfolio interest or interest on a bank deposit (IRC 1441(c)(9), (10))
//   - No other exception applies, such as those for certain annuities, fund dividends, table game winnings and employee pay (IRC 1441(a), (c)(4) to (12))
func ForeignPersonWithholding(payment, payee, treatyRate int64) (int64, error) {
	if payment < 0 || payment > 1_000_000_000_000 {
		return 0, &RangeError{"ForeignPersonWithholding", "payment", payment, 0, 1_000_000_000_000}
	}
	if payee < 0 || payee > 3 {
		return 0, &RangeError{"ForeignPersonWithholding", "payee", payee, 0, 3}
	}
	if treatyRate < 0 || treatyRate > 100_000 {
		return 0, &RangeError{"ForeignPersonWithholding", "treatyRate", treatyRate, 0, 100_000}
	}
	return foreignPersonWithholding(payment, payee, treatyRate), nil
}

func foreignPersonWithholding(payment, payee, treatyRate int64) int64 {
	var rate int64
	if payee == 1 {
		rate = min(treatyRate, foreignPersonRate)
	} else {
		if payee == 2 {
			rate = foreignFoundationRate
		} else {
			if payee == 3 {
				rate = foreignScholarRate
			} else {
				rate = foreignPersonRate
			}
		}
	}
	return halfUp(payment*rate, rateScale)
}

// ForeignSellerWithholding computes the tax a buyer withholds from the price when the seller of U.S.
// real estate is a foreign person: 15%; for a home the buyer will live in, nothing up to $300,000 and
// 10% up to $1,000,000. The share of sellers who are not foreign is left out. In a foreclosure with
// the notices to the court and the IRS it is at most what the former owner gets from the sale, and
// nothing is withheld when the only secured lender takes the property and nobody gets money.
//
// Law: IRC 1445(a), (b)(5), (c)(4); 26 CFR 1.1445-1(b), 1.1445-2(d)(3)
//
// Arguments:
//   - amountRealized: Amount realized for the whole property, usually the price (cents)
//   - buyerHome: Is the buyer an individual who, with family, will live there on at least half of the days it is used in each of the first two years? (0 No, 1 Yes)
//   - domesticPart: Part of that amount that belongs to sellers who are not foreign, split by what each seller paid into the property; a married couple counts half each. Usually 0: every seller is foreign (cents)
//   - way: How does the property change hands? Usually an ordinary sale. The other two answers need notices to the IRS; without them answer: ordinary sale (0 Ordinary sale, 1 Foreclosure sale, 2 Deed to the lender in lieu of foreclosure)
//   - toFormerOwner: Only in a foreclosure sale: the amount that the court or trustee gives to the foreign former owner. Debts that the sale pays off or ends do not count. Otherwise 0 (cents)
func ForeignSellerWithholding(amountRealized, buyerHome, domesticPart, way, toFormerOwner int64) (int64, error) {
	if amountRealized < 0 || amountRealized > 1_000_000_000_000 {
		return 0, &RangeError{"ForeignSellerWithholding", "amountRealized", amountRealized, 0, 1_000_000_000_000}
	}
	if buyerHome < 0 || buyerHome > 1 {
		return 0, &RangeError{"ForeignSellerWithholding", "buyerHome", buyerHome, 0, 1}
	}
	if domesticPart < 0 || domesticPart > 1_000_000_000_000 {
		return 0, &RangeError{"ForeignSellerWithholding", "domesticPart", domesticPart, 0, 1_000_000_000_000}
	}
	if way < 0 || way > 2 {
		return 0, &RangeError{"ForeignSellerWithholding", "way", way, 0, 2}
	}
	if toFormerOwner < 0 || toFormerOwner > 1_000_000_000_000 {
		return 0, &RangeError{"ForeignSellerWithholding", "toFormerOwner", toFormerOwner, 0, 1_000_000_000_000}
	}
	return foreignSellerWithholding(amountRealized, buyerHome, domesticPart, way, toFormerOwner), nil
}

func foreignSellerWithholding(amountRealized, buyerHome, domesticPart, way, toFormerOwner int64) int64 {
	var rate int64
	if buyerHome == 1 {
		if amountRealized <= foreignSellerHomeExempt {
			rate = 0
		} else {
			if amountRealized <= foreignSellerHomeReducedTo {
				rate = foreignSellerHomeRate
			} else {
				rate = foreignSellerRate
			}
		}
	} else {
		rate = foreignSellerRate
	}
	ordinary := halfUp(max(0, amountRealized-domesticPart)*rate, rateScale)
	if way == 0 {
		return ordinary
	}
	if way == 1 {
		return min(ordinary, toFormerOwner)
	}
	return 0
}

// ForeignPartnerWithholding computes the tax a partnership pays on a foreign partner's share of its
// U.S. business income: 37% for persons and trusts, 21% for corporations. These are the highest rates
// of the law, which apply unless the partner has documented income of a type that is taxed less. The
// sale of an interest in a partnership has its own rule.
//
// Law: IRC 1446(a), (b); IRS Pub. 515 (2026)
//
// Arguments:
//   - amount: Partner's share of the partnership's effectively connected taxable income (cents)
//   - payee: Who the partner is (0 Person or trust or estate, 1 Corporation)
//
// Applies only if:
//   - The partnership does not use a lower rate for a particular type of income, such as long-term capital gain, that the partner has documented (IRS Pub. 515 (2026); 26 CFR 1.1446-3(a)(2)(ii))
func ForeignPartnerWithholding(amount, payee int64) (int64, error) {
	if amount < 0 || amount > 1_000_000_000_000 {
		return 0, &RangeError{"ForeignPartnerWithholding", "amount", amount, 0, 1_000_000_000_000}
	}
	if payee < 0 || payee > 1 {
		return 0, &RangeError{"ForeignPartnerWithholding", "payee", payee, 0, 1}
	}
	return foreignPartnerWithholding(amount, payee), nil
}

func foreignPartnerWithholding(amount, payee int64) int64 {
	var unitRate int64
	if payee == 0 {
		unitRate = foreignPartnerRate
	} else {
		unitRate = corporateRate
	}
	return halfUp(amount*unitRate, rateScale)
}

// PartnershipInterestSaleWithholding computes the 10% a buyer withholds from the price of an interest
// in a partnership when a foreign person sells it and some of the gain, if there is one, belongs to a
// U.S. business.
//
// Law: IRC 1446(f)(1), (2), (3)
//
// Arguments:
//   - amountRealized: Amount the seller realized: money and property received, plus the share of partnership debts passed on (cents)
//
// Applies only if:
//   - Some part of the seller's gain would be taxed as income of a U.S. business (IRC 1446(f)(1))
//   - The seller gave no affidavit that they are not a foreign person (IRC 1446(f)(2)(A))
//   - The IRS has not set a reduced amount for this sale (IRC 1446(f)(3))
func PartnershipInterestSaleWithholding(amountRealized int64) (int64, error) {
	if amountRealized < 0 || amountRealized > 1_000_000_000_000 {
		return 0, &RangeError{"PartnershipInterestSaleWithholding", "amountRealized", amountRealized, 0, 1_000_000_000_000}
	}
	return partnershipInterestSaleWithholding(amountRealized), nil
}

func partnershipInterestSaleWithholding(amountRealized int64) int64 {
	return halfUp(amountRealized*foreignPartnerSaleRate, rateScale)
}

// WholeDollars computes an amount rounded to whole dollars: cents under 50 are dropped, 50 cents or
// more go up to the next dollar.
//
// Law: IRC 6102(a)(2); Instructions for Form 1040 (2026), Rounding Off to Whole Dollars
//
// Arguments:
//   - amount: Amount with cents, added up before rounding (cents)
func WholeDollars(amount int64) (int64, error) {
	if amount < 0 || amount > 1_000_000_000_000 {
		return 0, &RangeError{"WholeDollars", "amount", amount, 0, 1_000_000_000_000}
	}
	return wholeDollars(amount), nil
}

func wholeDollars(amount int64) int64 {
	return halfUp(amount, wholeDollar) * wholeDollar
}

// ScheduleSeNetEarnings computes 92.35% of the profit of all businesses and farms in whole dollars, or
// zero if the exact amount is under $400. A profit of $433 gives $399.88 before rounding, so no tax is
// due, although the rounded line shows $400.
//
// Law: IRC 1402(a)(12), (b)(2); Schedule SE (2026), lines 4a to 6
//
// Arguments:
//   - profit: Net profit of all businesses and farms together, Schedule SE, line 3 (cents)
//
// Applies only if:
//   - Every source of self-employment income is in the amount: Schedule C, Schedule F and partnerships, losses included. (Schedule SE (2026), line 3)
//   - No optional method is used. (Schedule SE (2026), line 4b)
//   - There is no church employee income. (Schedule SE (2026), line 4c)
func ScheduleSeNetEarnings(profit int64) (int64, error) {
	if profit < 0 || profit > 10_000_000_000 {
		return 0, &RangeError{"ScheduleSeNetEarnings", "profit", profit, 0, 10_000_000_000}
	}
	return scheduleSeNetEarnings(profit), nil
}

func scheduleSeNetEarnings(profit int64) int64 {
	scaled := profit * (rateScale*2 - (selfEmploymentSsRate + selfEmploymentMedicareRate))
	if selfEmploymentFloor*(rateScale*2) <= scaled {
		return halfUp(scaled, rateScale*2*wholeDollar) * wholeDollar
	}
	return 0
}

// ScheduleSeSocialSecurity computes 12.4% of net earnings for 2026 up to $184,500 less wages that
// already bore Social Security tax, in whole dollars.
//
// Law: IRC 1401(a), 1402(b)(1); Schedule SE (2026), lines 7 to 10
//
// Arguments:
//   - netEarnings: Net earnings, Schedule SE, line 6; 0 if line 4c is under $400 (cents)
//   - ssWages: Social Security wages received as an employee in 2026 (cents)
//
// Applies only if:
//   - The year is 2026. (Social Security Act 230; SSA notice for 2026)
func ScheduleSeSocialSecurity(netEarnings, ssWages int64) (int64, error) {
	if netEarnings < 0 || netEarnings > 10_000_000_000 {
		return 0, &RangeError{"ScheduleSeSocialSecurity", "netEarnings", netEarnings, 0, 10_000_000_000}
	}
	if ssWages < 0 || ssWages > 1_000_000_000_000 {
		return 0, &RangeError{"ScheduleSeSocialSecurity", "ssWages", ssWages, 0, 1_000_000_000_000}
	}
	return scheduleSeSocialSecurity(netEarnings, ssWages), nil
}

func scheduleSeSocialSecurity(netEarnings, ssWages int64) int64 {
	return halfUp(min(netEarnings, max(0, ssWageBase-ssWages))*selfEmploymentSsRate, rateScale*wholeDollar) * wholeDollar
}

// ScheduleSeMedicare computes 2.9% of all net earnings, in whole dollars.
//
// Law: IRC 1401(b)(1); Schedule SE (2026), line 11
//
// Arguments:
//   - netEarnings: Net earnings, Schedule SE, line 6; 0 if line 4c is under $400 (cents)
func ScheduleSeMedicare(netEarnings int64) (int64, error) {
	if netEarnings < 0 || netEarnings > 10_000_000_000 {
		return 0, &RangeError{"ScheduleSeMedicare", "netEarnings", netEarnings, 0, 10_000_000_000}
	}
	return scheduleSeMedicare(netEarnings), nil
}

func scheduleSeMedicare(netEarnings int64) int64 {
	return halfUp(netEarnings*selfEmploymentMedicareRate, rateScale*wholeDollar) * wholeDollar
}

// ScheduleSeDeduction computes one-half of the self-employment tax, in whole dollars; half a dollar
// goes up.
//
// Law: IRC 164(f)(1); Schedule SE (2026), line 13
//
// Arguments:
//   - seTax: Self-employment tax, Schedule SE, line 12 (cents)
func ScheduleSeDeduction(seTax int64) (int64, error) {
	if seTax < 0 || seTax > 1_000_000_000_000 {
		return 0, &RangeError{"ScheduleSeDeduction", "seTax", seTax, 0, 1_000_000_000_000}
	}
	return scheduleSeDeduction(seTax), nil
}

func scheduleSeDeduction(seTax int64) int64 {
	return halfUp(seTax, 2*wholeDollar) * wholeDollar
}

// Form8959SelfEmployment computes 0.9% of net earnings above $200,000, in whole dollars, for a person
// who is not married and has no wages.
//
// Law: IRC 1401(b)(2)(A)(iii); Form 8959 (2026), Part II
//
// Arguments:
//   - netEarnings: Net earnings, Schedule SE, line 6 (cents)
//
// Applies only if:
//   - The person is not married. (IRC 1401(b)(2)(A))
//   - The person has no wages. Wages use up part of the $200,000. (IRC 1401(b)(2)(B))
func Form8959SelfEmployment(netEarnings int64) (int64, error) {
	if netEarnings < 0 || netEarnings > 10_000_000_000 {
		return 0, &RangeError{"Form8959SelfEmployment", "netEarnings", netEarnings, 0, 10_000_000_000}
	}
	return form8959SelfEmployment(netEarnings), nil
}

func form8959SelfEmployment(netEarnings int64) int64 {
	return halfUp(max(0, netEarnings-additionalMedicareFromOther)*additionalMedicareRate, rateScale*wholeDollar) * wholeDollar
}

// SepDeductionLimit computes 20% of the net profit less half of self-employment tax, at most $72,000
// for 2026, in whole dollars. The law says 25% of earned income after the contribution itself, which
// is the same as 20% before it. An agreement with a lower rate sets a lower limit, which this rule
// does not know.
//
// Law: IRC 404(h)(1)(C), 404(a)(8)(D), 401(c)(2)(A)(v), 415(c)(1)(A); Pub. 560 (2026), ch. 5,
// Deduction Worksheet for Self-Employed; Notice 2025-67
//
// Arguments:
//   - earnedIncome: Net profit less the deductible half of self-employment tax, before the contribution (cents)
//
// Applies only if:
//   - The contribution is for 2026. (Notice 2025-67)
//   - The SEP is the owner's only retirement plan with this business. (Pub. 560 (2026), ch. 2, More than one plan)
//   - There is a written SEP agreement, and it allows a contribution of 25% of compensation. (IRC 408(k)(5))
//   - The owner's own work is a material source of the income of the business. (IRC 401(c)(2)(A)(i))
func SepDeductionLimit(earnedIncome int64) (int64, error) {
	if earnedIncome < 0 || earnedIncome > 10_000_000_000 {
		return 0, &RangeError{"SepDeductionLimit", "earnedIncome", earnedIncome, 0, 10_000_000_000}
	}
	return sepDeductionLimit(earnedIncome), nil
}

func sepDeductionLimit(earnedIncome int64) int64 {
	return min(halfUp(earnedIncome*sepOwnerRate, rateScale*wholeDollar)*wholeDollar, min(halfUp(sepPayLimit*sepRate, rateScale*wholeDollar)*wholeDollar, sepDollarLimit))
}

// SepExcess computes what an owner paid into a SEP for 2026 beyond 20% of net profit less half of
// self-employment tax or beyond $72,000, to the cent; zero if the contribution keeps to both. Such a
// part is not deductible this year, is carried to later years and can bear a tax of 10%.
//
// Law: IRC 404(h)(1)(C), 404(a)(8)(D), 401(c)(2)(A)(v), 415(c)(1)(A), 4972(a); Notice 2025-67
//
// Arguments:
//   - contribution: Contribution to the owner's own SEP, in cents and not rounded (cents)
//   - earnedIncome: Net profit less the deductible half of self-employment tax, before the contribution (cents)
//
// Applies only if:
//   - The contribution is for 2026. (Notice 2025-67)
//   - The SEP is the owner's only retirement plan with this business. (Pub. 560 (2026), ch. 2, More than one plan)
//   - There is a written SEP agreement, and it allows a contribution of 25% of compensation. (IRC 408(k)(5))
//   - The owner's own work is a material source of the income of the business. (IRC 401(c)(2)(A)(i))
func SepExcess(contribution, earnedIncome int64) (int64, error) {
	if contribution < 0 || contribution > 1_000_000_000_000 {
		return 0, &RangeError{"SepExcess", "contribution", contribution, 0, 1_000_000_000_000}
	}
	if earnedIncome < 0 || earnedIncome > 10_000_000_000 {
		return 0, &RangeError{"SepExcess", "earnedIncome", earnedIncome, 0, 10_000_000_000}
	}
	return sepExcess(contribution, earnedIncome), nil
}

func sepExcess(contribution, earnedIncome int64) int64 {
	return max(0, contribution-min(earnedIncome*sepOwnerRate/rateScale, sepDollarLimit))
}

// Form7206Deduction computes the premiums paid, but not more than the net profit less half of
// self-employment tax and less the deduction for the owner's SEP.
//
// Law: IRC 162(l)(1), (2)(A), 401(c)(2)(A); Form 7206 (2026), lines 3, 13 and 14; Schedule 1 (2026),
// line 17
//
// Arguments:
//   - premiums: Premiums paid for medical, dental and vision insurance, Form 7206, line 3 (cents)
//   - earnedIncome: Net profit less the deductible half of self-employment tax, Form 7206, line 8 (cents)
//   - sepDeduction: Deduction for the owner's SEP, Form 7206, line 9 (cents)
//
// Applies only if:
//   - The premiums leave out every month in which the owner could have joined a health plan that the employer of the owner, of the spouse, of a dependent or of a child under 27 helps to pay for. (IRC 162(l)(2)(B))
//   - The policy is in the name of the owner or of the business. (Instructions for Form 7206 (2026))
//   - No premium for long-term care insurance is included. (IRC 162(l)(2)(C))
//   - No premium tax credit was paid in advance or is claimed for the policy. (Instructions for Form 7206 (2026))
//   - The owner's own work is a material source of the income of the business. (IRC 401(c)(2)(A)(i))
func Form7206Deduction(premiums, earnedIncome, sepDeduction int64) (int64, error) {
	if premiums < 0 || premiums > 1_000_000_000_000 {
		return 0, &RangeError{"Form7206Deduction", "premiums", premiums, 0, 1_000_000_000_000}
	}
	if earnedIncome < 0 || earnedIncome > 10_000_000_000 {
		return 0, &RangeError{"Form7206Deduction", "earnedIncome", earnedIncome, 0, 10_000_000_000}
	}
	if sepDeduction < 0 || sepDeduction > 1_000_000_000_000 {
		return 0, &RangeError{"Form7206Deduction", "sepDeduction", sepDeduction, 0, 1_000_000_000_000}
	}
	return form7206Deduction(premiums, earnedIncome, sepDeduction), nil
}

func form7206Deduction(premiums, earnedIncome, sepDeduction int64) int64 {
	return min(premiums, max(0, earnedIncome-sepDeduction))
}

// Form8995BusinessIncome computes the net profit less the deductible half of self-employment tax, the
// deduction for the owner's SEP and the self-employed health insurance deduction, not below zero.
//
// Law: 26 CFR 1.199A-3(b)(1)(vi); IRC 199A(c)(1); Form 8995 (2026), lines 1 to 4
//
// Arguments:
//   - profit: Net profit from Schedule C, line 31 (cents)
//   - halfSeTax: Deductible half of self-employment tax, Schedule 1, line 15 (cents)
//   - sepDeduction: Deduction for the owner's SEP, Schedule 1, line 16 (cents)
//   - healthDeduction: Self-employed health insurance deduction, Schedule 1, line 17 (cents)
//
// Applies only if:
//   - All three deductions belong to this one business. (26 CFR 1.199A-3(b)(1)(vi))
func Form8995BusinessIncome(profit, halfSeTax, sepDeduction, healthDeduction int64) (int64, error) {
	if profit < 0 || profit > 10_000_000_000 {
		return 0, &RangeError{"Form8995BusinessIncome", "profit", profit, 0, 10_000_000_000}
	}
	if halfSeTax < 0 || halfSeTax > 1_000_000_000_000 {
		return 0, &RangeError{"Form8995BusinessIncome", "halfSeTax", halfSeTax, 0, 1_000_000_000_000}
	}
	if sepDeduction < 0 || sepDeduction > 1_000_000_000_000 {
		return 0, &RangeError{"Form8995BusinessIncome", "sepDeduction", sepDeduction, 0, 1_000_000_000_000}
	}
	if healthDeduction < 0 || healthDeduction > 1_000_000_000_000 {
		return 0, &RangeError{"Form8995BusinessIncome", "healthDeduction", healthDeduction, 0, 1_000_000_000_000}
	}
	return form8995BusinessIncome(profit, halfSeTax, sepDeduction, healthDeduction), nil
}

func form8995BusinessIncome(profit, halfSeTax, sepDeduction, healthDeduction int64) int64 {
	return max(0, profit-halfSeTax-sepDeduction-healthDeduction)
}

// Form8995TwentyPercent computes 20% of an amount, in whole dollars. Form 8995 takes it once of
// business income and once of taxable income.
//
// Law: IRC 199A(a); Form 8995 (2026), lines 5 and 14
//
// Arguments:
//   - amount: Business income (line 4) or taxable income less net capital gain (line 13) (cents)
func Form8995TwentyPercent(amount int64) (int64, error) {
	if amount < 0 || amount > 1_000_000_000_000 {
		return 0, &RangeError{"Form8995TwentyPercent", "amount", amount, 0, 1_000_000_000_000}
	}
	return form8995TwentyPercent(amount), nil
}

func form8995TwentyPercent(amount int64) int64 {
	return halfUp(amount*qbiRate, rateScale*wholeDollar) * wholeDollar
}

// Form8995Minimum computes $400 when the business income of a person who takes part in the business is
// at least $1,000, otherwise nothing.
//
// Law: IRC 199A(i); Form 8995 (2026), line 16
//
// Arguments:
//   - businessIncome: Qualified business income, Form 8995, line 4 (cents)
//
// Applies only if:
//   - The person materially participates in the business. Income of other businesses is left out of the amount. (IRC 199A(i)(2)(B))
func Form8995Minimum(businessIncome int64) (int64, error) {
	if businessIncome < 0 || businessIncome > 1_000_000_000_000 {
		return 0, &RangeError{"Form8995Minimum", "businessIncome", businessIncome, 0, 1_000_000_000_000}
	}
	return form8995Minimum(businessIncome), nil
}

func form8995Minimum(businessIncome int64) int64 {
	if qbiMinimumFrom <= businessIncome {
		return qbiMinimumDeduction
	}
	return 0
}

// Form8995Allowed computes 1 if taxable income before the business income deduction is at or below the
// limit up to which wages and property do not matter, otherwise 0.
//
// Law: IRC 199A(b)(3)(A), (e)(2); Form 8995 (2026); Rev. Proc. 2025-32, sec. 4.26
//
// Arguments:
//   - taxableIncome: Taxable income before this deduction, Form 8995, line 11 (cents)
//   - status: Filing status (0 Single or surviving spouse, 1 Married filing jointly, 2 Head of household, 3 Married filing separately)
//
// Applies only if:
//   - The year is 2026. (Rev. Proc. 2025-32, sec. 4.26)
//   - The person is not a patron of an agricultural or horticultural cooperative. (IRC 199A(b)(7), (g); Form 8995 (2026))
func Form8995Allowed(taxableIncome, status int64) (int64, error) {
	if taxableIncome < 0 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"Form8995Allowed", "taxableIncome", taxableIncome, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"Form8995Allowed", "status", status, 0, 3}
	}
	return form8995Allowed(taxableIncome, status), nil
}

func form8995Allowed(taxableIncome, status int64) int64 {
	if taxableIncome <= qbiThreshold(status, 0) {
		return 1
	}
	return 0
}

// EarnedIncomeCreditPossible computes 1 if, for 2026, both adjusted gross income and earned income are
// below the amount at which the credit for a person without children ends (not a joint return),
// otherwise 0. The law looks at the larger of the two. It does not look at age or residence: 1 means
// that somebody has to check.
//
// Law: IRC 32(a)(2)(B), (b); Rev. Proc. 2025-32, sec. 4.06
//
// Arguments:
//   - adjustedIncome: Adjusted gross income (cents)
//   - earnedIncome: Earned income; for a business owner without wages the net profit less half of self-employment tax (cents)
//
// Applies only if:
//   - The year is 2026. (Rev. Proc. 2025-32, sec. 4.06)
//   - The person has no qualifying child. With one, the credit ends at a much higher income. (IRC 32(b)(1))
//   - The return is not a joint return. (IRC 32(b)(2)(B))
func EarnedIncomeCreditPossible(adjustedIncome, earnedIncome int64) (int64, error) {
	if adjustedIncome < 0 || adjustedIncome > 1_000_000_000_000 {
		return 0, &RangeError{"EarnedIncomeCreditPossible", "adjustedIncome", adjustedIncome, 0, 1_000_000_000_000}
	}
	if earnedIncome < 0 || earnedIncome > 1_000_000_000_000 {
		return 0, &RangeError{"EarnedIncomeCreditPossible", "earnedIncome", earnedIncome, 0, 1_000_000_000_000}
	}
	return earnedIncomeCreditPossible(adjustedIncome, earnedIncome), nil
}

func earnedIncomeCreditPossible(adjustedIncome, earnedIncome int64) int64 {
	if earnedIncomeCreditNoChildLimit <= max(adjustedIncome, earnedIncome) {
		return 0
	}
	return 1
}

// taxTableMiddle computes the middle of the row of the 2026 Tax Table that contains a taxable income
// below $100,000; from $100,000 on, the income itself.
func taxTableMiddle(taxableIncome int64) int64 {
	if taxTableBelow <= taxableIncome {
		return taxableIncome
	}
	if taxTableWideRowsFrom <= taxableIncome {
		return taxableIncome/taxTableRow50*taxTableRow50 + taxTableRow50/2
	}
	if taxTableRow25 <= taxableIncome {
		return taxableIncome/taxTableRow25*taxTableRow25 + taxTableRow25/2
	}
	if taxTableRow15 <= taxableIncome {
		return (taxTableRow15 + taxTableRow25) / 2
	}
	if taxTableRow5 <= taxableIncome {
		return (taxTableRow5 + taxTableRow15) / 2
	}
	return taxTableRow5 / 2
}

// Form1040Tax computes the regular income tax of a person who takes the standard deduction, as the
// 2026 Tax Table shows it below $100,000 and as the Tax Computation Worksheet gives it from there on,
// in whole dollars. Ordinary income only.
//
// Law: IRC 1(j)(2), 3(a); Tax Table and Tax Computation Worksheet (Pub. 1040, 2026)
//
// Arguments:
//   - taxableIncome: Taxable income, Form 1040, line 15 (cents)
//   - status: Filing status (0 Single, 1 Married filing jointly, 2 Head of household, 3 Married filing separately)
func Form1040Tax(taxableIncome, status int64) (int64, error) {
	if taxableIncome < 0 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"Form1040Tax", "taxableIncome", taxableIncome, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"Form1040Tax", "status", status, 0, 3}
	}
	return form1040Tax(taxableIncome, status), nil
}

func form1040Tax(taxableIncome, status int64) int64 {
	income := taxTableMiddle(taxableIncome)
	var scaled int64
	if status == 1 {
		scaled = incomeTaxMfj(income)
	} else {
		if status == 2 {
			scaled = incomeTaxHoh(income)
		} else {
			if status == 3 {
				scaled = incomeTaxMfs(income)
			} else {
				scaled = incomeTaxSingle(income)
			}
		}
	}
	return halfUp(max(0, scaled), rateScale*wholeDollar) * wholeDollar
}

// LateReturnPenalty computes the penalty for filing an income, payroll or excise tax return late: 5%
// of the unpaid tax for each month or part of a month, at most 25%, reduced by the late payment
// penalty for the same months. An income tax return more than 60 days late costs at least $535, or the
// whole tax if that is less. The late payment penalty is extra.
//
// Law: IRC 6651(a)(1), (b)(1), (c)(1); Rev. Proc. 2025-32, sec. 4.52
//
// Arguments:
//   - unpaidTax: Correct tax less credits and everything paid by the due date (cents)
//   - unpaidShown: The part of it that the return itself shows as due (cents)
//   - monthsLate: Months or parts of months the return is late (whole number)
//   - monthsUnpaid: Months or parts of months the tax shown stayed unpaid (whole number)
//   - over60Days: Is it an income tax return more than 60 days late (counted from the extended due date)? (0 No, 1 Yes)
func LateReturnPenalty(unpaidTax, unpaidShown, monthsLate, monthsUnpaid, over60Days int64) (int64, error) {
	if unpaidTax < 0 || unpaidTax > 1_000_000_000_000 {
		return 0, &RangeError{"LateReturnPenalty", "unpaidTax", unpaidTax, 0, 1_000_000_000_000}
	}
	if unpaidShown < 0 || unpaidShown > 1_000_000_000_000 {
		return 0, &RangeError{"LateReturnPenalty", "unpaidShown", unpaidShown, 0, 1_000_000_000_000}
	}
	if monthsLate < 0 || monthsLate > 600 {
		return 0, &RangeError{"LateReturnPenalty", "monthsLate", monthsLate, 0, 600}
	}
	if monthsUnpaid < 0 || monthsUnpaid > 600 {
		return 0, &RangeError{"LateReturnPenalty", "monthsUnpaid", monthsUnpaid, 0, 600}
	}
	if over60Days < 0 || over60Days > 1 {
		return 0, &RangeError{"LateReturnPenalty", "over60Days", over60Days, 0, 1}
	}
	return lateReturnPenalty(unpaidTax, unpaidShown, monthsLate, monthsUnpaid, over60Days), nil
}

func lateReturnPenalty(unpaidTax, unpaidShown, monthsLate, monthsUnpaid, over60Days int64) int64 {
	gross := unpaidTax * min(monthsLate*lateReturnRate, lateReturnMaxRate)
	overlap := min(unpaidShown, unpaidTax) * (min(min(monthsLate, monthsUnpaid), lateReturnMaxRate/lateReturnRate) * latePaymentRate)
	penalty := halfUp(max(0, gross-overlap), rateScale)
	if over60Days == 1 {
		return max(penalty, min(lateReturnLeast, unpaidTax))
	}
	return penalty
}

// LatePaymentPenalty computes the penalty for paying the tax shown on a return late, or the correct
// tax if that is lower: 0.5% for each month or part of a month, 1% for months after an IRS levy
// notice, 0.25% for months under an installment plan of an individual who filed on time; at most 25%
// in all.
//
// Law: IRC 6651(a)(2), (c)(2), (d)(1), (h)
//
// Arguments:
//   - unpaid: Tax shown on the return and unpaid during all these months (cents)
//   - monthsNormal: Months at the normal rate (whole number)
//   - monthsAfterLevyNotice: Months beginning more than 10 days after a levy notice (whole number)
//   - monthsInstallmentPlan: Months under an installment agreement (individuals who filed on time) (whole number)
//   - overstated: How much too high the tax on the return was: the tax shown less the correct tax, or zero (cents)
func LatePaymentPenalty(unpaid, monthsNormal, monthsAfterLevyNotice, monthsInstallmentPlan, overstated int64) (int64, error) {
	if unpaid < 0 || unpaid > 1_000_000_000_000 {
		return 0, &RangeError{"LatePaymentPenalty", "unpaid", unpaid, 0, 1_000_000_000_000}
	}
	if monthsNormal < 0 || monthsNormal > 600 {
		return 0, &RangeError{"LatePaymentPenalty", "monthsNormal", monthsNormal, 0, 600}
	}
	if monthsAfterLevyNotice < 0 || monthsAfterLevyNotice > 600 {
		return 0, &RangeError{"LatePaymentPenalty", "monthsAfterLevyNotice", monthsAfterLevyNotice, 0, 600}
	}
	if monthsInstallmentPlan < 0 || monthsInstallmentPlan > 600 {
		return 0, &RangeError{"LatePaymentPenalty", "monthsInstallmentPlan", monthsInstallmentPlan, 0, 600}
	}
	if overstated < 0 || overstated > 1_000_000_000_000 {
		return 0, &RangeError{"LatePaymentPenalty", "overstated", overstated, 0, 1_000_000_000_000}
	}
	return latePaymentPenalty(unpaid, monthsNormal, monthsAfterLevyNotice, monthsInstallmentPlan, overstated), nil
}

func latePaymentPenalty(unpaid, monthsNormal, monthsAfterLevyNotice, monthsInstallmentPlan, overstated int64) int64 {
	return halfUp(max(0, unpaid-overstated)*min(monthsNormal*latePaymentRate+monthsAfterLevyNotice*latePaymentRateAfterLevyNotice+monthsInstallmentPlan*latePaymentRateInstallmentPlan, latePaymentMaxRate), rateScale)
}

// CorporateEstimatedInstallment computes what a corporation must pay by one of its four installment
// dates (April, June, September and December 15) to avoid a penalty: a quarter of this year's tax, or
// of last year's if less. A corporation with $1,000,000 of income in any of the last three years may
// use last year's tax for the first installment only and makes up the difference in the second.
// Nothing if this year's tax is under $500.
//
// Law: IRC 6655(c), (d), (f), (g)(2)
//
// Arguments:
//   - currentTax: Tax expected for this year, after credits (cents)
//   - priorTax: Tax shown on last year's return (cents)
//   - priorYearUsable: Did last year have 12 months, and was a return filed for it? (0 No, 1 Yes)
//   - largestIncome: Highest taxable income in any of the last three years (cents)
//   - installment: Number of the installment, 1 to 4 (whole number)
func CorporateEstimatedInstallment(currentTax, priorTax, priorYearUsable, largestIncome, installment int64) (int64, error) {
	if currentTax < 0 || currentTax > 1_000_000_000_000 {
		return 0, &RangeError{"CorporateEstimatedInstallment", "currentTax", currentTax, 0, 1_000_000_000_000}
	}
	if priorTax < 0 || priorTax > 1_000_000_000_000 {
		return 0, &RangeError{"CorporateEstimatedInstallment", "priorTax", priorTax, 0, 1_000_000_000_000}
	}
	if priorYearUsable < 0 || priorYearUsable > 1 {
		return 0, &RangeError{"CorporateEstimatedInstallment", "priorYearUsable", priorYearUsable, 0, 1}
	}
	if largestIncome < 0 || largestIncome > 1_000_000_000_000 {
		return 0, &RangeError{"CorporateEstimatedInstallment", "largestIncome", largestIncome, 0, 1_000_000_000_000}
	}
	if installment < 1 || installment > 4 {
		return 0, &RangeError{"CorporateEstimatedInstallment", "installment", installment, 1, 4}
	}
	return corporateEstimatedInstallment(currentTax, priorTax, priorYearUsable, largestIncome, installment), nil
}

func corporateEstimatedInstallment(currentTax, priorTax, priorYearUsable, largestIncome, installment int64) int64 {
	var lesser int64
	if priorYearUsable == 1 {
		if priorTax <= 0 {
			lesser = currentTax
		} else {
			lesser = min(currentTax, priorTax)
		}
	} else {
		lesser = currentTax
	}
	var annual int64
	if estimatedLargeCorporationIncome <= largestIncome {
		annual = currentTax
	} else {
		annual = lesser
	}
	first := halfUp(lesser*estimatedInstallmentShare, rateScale)
	regular := halfUp(annual*estimatedInstallmentShare, rateScale)
	if estimatedCorporateLeast <= currentTax {
		if installment == 1 {
			return first
		}
		if installment == 2 {
			return regular + (regular - first)
		}
		return regular
	}
	return 0
}

// OwnerEstimatedTaxRequired computes the amount an individual must pay during the year, by withholding
// and estimated tax together, to avoid a penalty: 90% of this year's tax, or all of last year's tax if
// less (110% if last year's adjusted gross income was above $150,000, or $75,000 when married filing
// separately). Nothing if this year's tax less withholding is under $1,000, or if there was no tax for
// last year.
//
// Law: IRC 6654(d)(1), (e)(1), (e)(2)
//
// Arguments:
//   - currentTax: Total tax expected for this year after credits, including self-employment tax (cents)
//   - priorTax: Total tax on last year's return (cents)
//   - priorIncome: Adjusted gross income on last year's return (cents)
//   - withheld: Tax withheld from wages this year (cents)
//   - status: Filing status (0 Single, 1 Married filing jointly, 2 Head of household, 3 Married filing separately)
//   - priorYearUsable: Did last year have 12 months, and was a return filed for it? (0 No, 1 Yes)
//   - noPriorTax: Did you owe no tax at all for last year, a full year of 12 months in which you were a U.S. citizen or resident all the time? (also if you did not have to file) (0 No, 1 Yes)
func OwnerEstimatedTaxRequired(currentTax, priorTax, priorIncome, withheld, status, priorYearUsable, noPriorTax int64) (int64, error) {
	if currentTax < 0 || currentTax > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerEstimatedTaxRequired", "currentTax", currentTax, 0, 1_000_000_000_000}
	}
	if priorTax < 0 || priorTax > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerEstimatedTaxRequired", "priorTax", priorTax, 0, 1_000_000_000_000}
	}
	if priorIncome < 0 || priorIncome > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerEstimatedTaxRequired", "priorIncome", priorIncome, 0, 1_000_000_000_000}
	}
	if withheld < 0 || withheld > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerEstimatedTaxRequired", "withheld", withheld, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"OwnerEstimatedTaxRequired", "status", status, 0, 3}
	}
	if priorYearUsable < 0 || priorYearUsable > 1 {
		return 0, &RangeError{"OwnerEstimatedTaxRequired", "priorYearUsable", priorYearUsable, 0, 1}
	}
	if noPriorTax < 0 || noPriorTax > 1 {
		return 0, &RangeError{"OwnerEstimatedTaxRequired", "noPriorTax", noPriorTax, 0, 1}
	}
	return ownerEstimatedTaxRequired(currentTax, priorTax, priorIncome, withheld, status, priorYearUsable, noPriorTax), nil
}

func ownerEstimatedTaxRequired(currentTax, priorTax, priorIncome, withheld, status, priorYearUsable, noPriorTax int64) int64 {
	var highFrom int64
	if status == 3 {
		highFrom = estimatedHighIncomeFromMfs
	} else {
		highFrom = estimatedHighIncomeFrom
	}
	var priorShare int64
	if priorIncome <= highFrom {
		priorShare = estimatedPriorYearShare
	} else {
		priorShare = estimatedPriorYearShareHighIncome
	}
	fromCurrent := halfUp(currentTax*estimatedCurrentYearShare, rateScale)
	var annual int64
	if priorYearUsable == 1 {
		annual = min(fromCurrent, halfUp(priorTax*priorShare, rateScale))
	} else {
		annual = fromCurrent
	}
	if noPriorTax == 1 {
		return 0
	}
	if estimatedIndividualLeast <= currentTax-withheld {
		return annual
	}
	return 0
}

// OwnerEstimatedInstallment computes a quarter of the safe amount for the year, due April 15, June 15,
// September 15 and January 15. Tax withheld from wages counts as paid in four equal parts on those
// dates.
//
// Law: IRC 6654(c), (d)(1)(A)
//
// Arguments:
//   - currentTax: Total tax expected for this year after credits, including self-employment tax (cents)
//   - priorTax: Total tax on last year's return (cents)
//   - priorIncome: Adjusted gross income on last year's return (cents)
//   - withheld: Tax withheld from wages this year (cents)
//   - status: Filing status (0 Single, 1 Married filing jointly, 2 Head of household, 3 Married filing separately)
//   - priorYearUsable: Did last year have 12 months, and was a return filed for it? (0 No, 1 Yes)
//   - noPriorTax: Did you owe no tax at all for last year, a full year of 12 months in which you were a U.S. citizen or resident all the time? (also if you did not have to file) (0 No, 1 Yes)
func OwnerEstimatedInstallment(currentTax, priorTax, priorIncome, withheld, status, priorYearUsable, noPriorTax int64) (int64, error) {
	if currentTax < 0 || currentTax > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerEstimatedInstallment", "currentTax", currentTax, 0, 1_000_000_000_000}
	}
	if priorTax < 0 || priorTax > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerEstimatedInstallment", "priorTax", priorTax, 0, 1_000_000_000_000}
	}
	if priorIncome < 0 || priorIncome > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerEstimatedInstallment", "priorIncome", priorIncome, 0, 1_000_000_000_000}
	}
	if withheld < 0 || withheld > 1_000_000_000_000 {
		return 0, &RangeError{"OwnerEstimatedInstallment", "withheld", withheld, 0, 1_000_000_000_000}
	}
	if status < 0 || status > 3 {
		return 0, &RangeError{"OwnerEstimatedInstallment", "status", status, 0, 3}
	}
	if priorYearUsable < 0 || priorYearUsable > 1 {
		return 0, &RangeError{"OwnerEstimatedInstallment", "priorYearUsable", priorYearUsable, 0, 1}
	}
	if noPriorTax < 0 || noPriorTax > 1 {
		return 0, &RangeError{"OwnerEstimatedInstallment", "noPriorTax", noPriorTax, 0, 1}
	}
	return ownerEstimatedInstallment(currentTax, priorTax, priorIncome, withheld, status, priorYearUsable, noPriorTax), nil
}

func ownerEstimatedInstallment(currentTax, priorTax, priorIncome, withheld, status, priorYearUsable, noPriorTax int64) int64 {
	return halfUp(ownerEstimatedTaxRequired(currentTax, priorTax, priorIncome, withheld, status, priorYearUsable, noPriorTax)*estimatedInstallmentShare, rateScale)
}

// IrsInterestRate computes the yearly interest rate, per 100,000, that the IRS charges on unpaid tax
// or pays on refunds in one calendar quarter: the federal short-term rate plus 3 points, 5 points for
// large corporate underpayments, 2 points for refunds to corporations and half a point for the part of
// such a refund above $10,000. Interest itself is compounded daily and is not computed here.
//
// Law: IRC 6621(a), (c); Rev. Ruls. 2025-22, 2026-5, 2026-10, 2026-15 and 2026-25
//
// Arguments:
//   - quarter: Calendar quarter (0 Jan to Mar 2026, 1 Apr to Jun 2026, 2 Jul to Sep 2026, 3 Oct to Dec 2026, 4 Jan to Mar 2027)
//   - kind: What bears the interest (0 Unpaid tax, 1 Unpaid tax over $100000 of a corporation after an IRS letter, 2 Refund to a person, 3 Refund to a corporation up to $10000, 4 Refund to a corporation above $10000)
func IrsInterestRate(quarter, kind int64) (int64, error) {
	if quarter < 0 || quarter > 4 {
		return 0, &RangeError{"IrsInterestRate", "quarter", quarter, 0, 4}
	}
	if kind < 0 || kind > 4 {
		return 0, &RangeError{"IrsInterestRate", "kind", kind, 0, 4}
	}
	return irsInterestRate(quarter, kind), nil
}

func irsInterestRate(quarter, kind int64) int64 {
	var published int64
	if quarter == 0 {
		published = irsRateQ1of2026
	} else {
		if quarter == 1 {
			published = irsRateQ2of2026
		} else {
			if quarter == 2 {
				published = irsRateQ3of2026
			} else {
				if quarter == 3 {
					published = irsRateQ4of2026
				} else {
					published = irsRateQ1of2027
				}
			}
		}
	}
	var points int64
	if kind == 0 {
		points = irsRateAddUnderpayment
	} else {
		if kind == 1 {
			points = irsRateAddLargeCorporation
		} else {
			if kind == 2 {
				points = irsRateAddUnderpayment
			} else {
				if kind == 3 {
					points = irsRateAddCorporateRefund
				} else {
					points = irsRateAddLargeRefund
				}
			}
		}
	}
	return published - irsRateAddUnderpayment + points
}

// EstimatedTaxAddition computes the addition to tax on one installment for calendar year 2026 that was
// short or late: the shortfall times the IRS underpayment rate of each quarter, by days, without
// compounding. Days count from the due date to the day of payment, but not after April 15, 2027 for
// persons and C corporations, March 15, 2027 for S corporations and May 15, 2027 for tax-exempt
// organizations and private foundations; later days are ignored. If the shortfall was paid in parts,
// compute each part by itself.
//
// Law: IRC 6654(a), (b), 6655(a), (b), (g)(3), (g)(4)(E), 6621(a), (b)(2)(B), 6622(b); Rev. Ruls.
// 2026-5, 2026-10, 2026-15 and 2026-25
//
// Arguments:
//   - shortfall: Installment due less what was paid by the due date (cents)
//   - payer: Who owes the installment (0 Person or estate or trust, 1 C corporation, 2 S corporation, 3 Tax-exempt organization or private foundation)
//   - daysAprToJun: Days unpaid in April to June 2026 (whole number)
//   - daysJulToSep: Days unpaid in July to September 2026 (whole number)
//   - daysOctToDec: Days unpaid in October to December 2026 (whole number)
//   - daysJanToMar: Days unpaid in January to March 2027 (whole number)
//   - daysFromApril: Days unpaid from April 1 to May 15, 2027 (whole number)
//   - rateFromApril: IRS underpayment rate for April to June 2027, once published (not used for persons, estates, trusts and S corporations) (per 100,000: 1% is 1000)
//
// Applies only if:
//   - The tax year is the calendar year 2026 (IRC 6654(k)(1), 6655(i)(1))
//   - The tax for the year is at least $1,000 after withholding, or at least $500 for a corporation, S corporation or exempt organization (IRC 6654(e)(1), 6655(f))
func EstimatedTaxAddition(shortfall, payer, daysAprToJun, daysJulToSep, daysOctToDec, daysJanToMar, daysFromApril, rateFromApril int64) (int64, error) {
	if shortfall < 0 || shortfall > 1_000_000_000_000 {
		return 0, &RangeError{"EstimatedTaxAddition", "shortfall", shortfall, 0, 1_000_000_000_000}
	}
	if payer < 0 || payer > 3 {
		return 0, &RangeError{"EstimatedTaxAddition", "payer", payer, 0, 3}
	}
	if daysAprToJun < 0 || daysAprToJun > 91 {
		return 0, &RangeError{"EstimatedTaxAddition", "daysAprToJun", daysAprToJun, 0, 91}
	}
	if daysJulToSep < 0 || daysJulToSep > 92 {
		return 0, &RangeError{"EstimatedTaxAddition", "daysJulToSep", daysJulToSep, 0, 92}
	}
	if daysOctToDec < 0 || daysOctToDec > 92 {
		return 0, &RangeError{"EstimatedTaxAddition", "daysOctToDec", daysOctToDec, 0, 92}
	}
	if daysJanToMar < 0 || daysJanToMar > 90 {
		return 0, &RangeError{"EstimatedTaxAddition", "daysJanToMar", daysJanToMar, 0, 90}
	}
	if daysFromApril < 0 || daysFromApril > 45 {
		return 0, &RangeError{"EstimatedTaxAddition", "daysFromApril", daysFromApril, 0, 45}
	}
	if rateFromApril < 0 || rateFromApril > 100_000 {
		return 0, &RangeError{"EstimatedTaxAddition", "rateFromApril", rateFromApril, 0, 100_000}
	}
	return estimatedTaxAddition(shortfall, payer, daysAprToJun, daysJulToSep, daysOctToDec, daysJanToMar, daysFromApril, rateFromApril), nil
}

func estimatedTaxAddition(shortfall, payer, daysAprToJun, daysJulToSep, daysOctToDec, daysJanToMar, daysFromApril, rateFromApril int64) int64 {
	var winterDays int64
	if payer == 2 {
		winterDays = min(daysJanToMar, 59+estimatedTaxLastDay)
	} else {
		winterDays = daysJanToMar
	}
	var springLimit int64
	if payer == 2 {
		springLimit = 0
	} else {
		if payer == 3 {
			springLimit = 30 + estimatedTaxLastDay
		} else {
			springLimit = estimatedTaxLastDay
		}
	}
	var springRate int64
	if payer == 0 {
		springRate = irsRateQ1of2027
	} else {
		springRate = rateFromApril
	}
	return halfUp(shortfall*(daysAprToJun*irsRateQ2of2026+daysJulToSep*irsRateQ3of2026+daysOctToDec*irsRateQ4of2026+winterDays*irsRateQ1of2027+min(daysFromApril, springLimit)*springRate), interestDaysInYear*rateScale)
}

// LatePassThroughReturn computes the penalty when Form 1065 or Form 1120-S due in 2027 is late or
// incomplete, even if no tax is due: $260 for each owner and each month or part of a month, for at
// most 12 months.
//
// Law: IRC 6698(a), (b), 6699(a), (b); Rev. Proc. 2025-32, secs. 4.55 and 4.56
//
// Arguments:
//   - owners: Persons who were partners or shareholders at any time in the year (whole number)
//   - monthsLate: Months or parts of months late (whole number)
//   - business: Kind of business (0 Partnership, 1 S corporation)
func LatePassThroughReturn(owners, monthsLate, business int64) (int64, error) {
	if owners < 0 || owners > 5_000_000 {
		return 0, &RangeError{"LatePassThroughReturn", "owners", owners, 0, 5_000_000}
	}
	if monthsLate < 0 || monthsLate > 600 {
		return 0, &RangeError{"LatePassThroughReturn", "monthsLate", monthsLate, 0, 600}
	}
	if business < 0 || business > 1 {
		return 0, &RangeError{"LatePassThroughReturn", "business", business, 0, 1}
	}
	return latePassThroughReturn(owners, monthsLate, business), nil
}

func latePassThroughReturn(owners, monthsLate, business int64) int64 {
	var each int64
	if business == 0 {
		each = latePartnershipReturn
	} else {
		each = lateSCorporationReturn
	}
	return owners * min(monthsLate, latePassThroughMaxMonths) * each
}

// informationReturnPenaltyByCount computes the yearly penalty for given numbers of information returns
// in the three price groups, with the cap of each group and the cap over all.
func informationReturnPenaltyByCount(notFixed, fixedByAugust, fixedIn30Days, smallBusiness int64) int64 {
	var capTotal int64
	if smallBusiness == 1 {
		capTotal = infoReturnCapSmall
	} else {
		capTotal = infoReturnCap
	}
	var capAugust int64
	if smallBusiness == 1 {
		capAugust = infoReturnCapSmallByAugust
	} else {
		capAugust = infoReturnCapByAugust
	}
	var capEarly int64
	if smallBusiness == 1 {
		capEarly = infoReturnCapSmallWithin30Days
	} else {
		capEarly = infoReturnCapWithin30Days
	}
	return min(capTotal, notFixed*infoReturnFull+min(capAugust, fixedByAugust*infoReturnByAugust)+min(capEarly, fixedIn30Days*infoReturnWithin30Days))
}

// InformationReturnPenalty computes the yearly penalty for information returns due in 2027 that are
// missing, late or wrong: $60 each if fixed within 30 days, $130 if fixed by August 1, $340 after that
// or never, with yearly caps that are lower for a business with average receipts of $5 million or
// less. A few returns are free if they were filed on time and only their content had to be corrected:
// ten, or half a percent of all returns if that is more.
//
// Law: IRC 6721(a) to (d), 6722(a) to (d); 26 CFR 301.6721-1(d); Rev. Proc. 2025-32, secs. 4.57 and
// 4.58
//
// Arguments:
//   - notFixed: Returns fixed after August 1 or never (whole number)
//   - fixedByAugust: Returns fixed after 30 days but by August 1 (whole number)
//   - fixedIn30Days: Returns fixed within 30 days (whole number)
//   - smallBusiness: Were average yearly receipts of the last three years $5 million or less? (0 No, 1 Yes)
//   - contentByAugust: Of the returns fixed after 30 days but by August 1: those that were filed on time and had only wrong or missing content (whole number)
//   - contentIn30Days: Of the returns fixed within 30 days: those that were filed on time and had only wrong or missing content (whole number)
//   - allReturns: All information returns the business had to file in the year (whole number)
func InformationReturnPenalty(notFixed, fixedByAugust, fixedIn30Days, smallBusiness, contentByAugust, contentIn30Days, allReturns int64) (int64, error) {
	if notFixed < 0 || notFixed > 5_000_000 {
		return 0, &RangeError{"InformationReturnPenalty", "notFixed", notFixed, 0, 5_000_000}
	}
	if fixedByAugust < 0 || fixedByAugust > 5_000_000 {
		return 0, &RangeError{"InformationReturnPenalty", "fixedByAugust", fixedByAugust, 0, 5_000_000}
	}
	if fixedIn30Days < 0 || fixedIn30Days > 5_000_000 {
		return 0, &RangeError{"InformationReturnPenalty", "fixedIn30Days", fixedIn30Days, 0, 5_000_000}
	}
	if smallBusiness < 0 || smallBusiness > 1 {
		return 0, &RangeError{"InformationReturnPenalty", "smallBusiness", smallBusiness, 0, 1}
	}
	if contentByAugust < 0 || contentByAugust > 5_000_000 {
		return 0, &RangeError{"InformationReturnPenalty", "contentByAugust", contentByAugust, 0, 5_000_000}
	}
	if contentIn30Days < 0 || contentIn30Days > 5_000_000 {
		return 0, &RangeError{"InformationReturnPenalty", "contentIn30Days", contentIn30Days, 0, 5_000_000}
	}
	if allReturns < 0 || allReturns > 5_000_000 {
		return 0, &RangeError{"InformationReturnPenalty", "allReturns", allReturns, 0, 5_000_000}
	}
	return informationReturnPenalty(notFixed, fixedByAugust, fixedIn30Days, smallBusiness, contentByAugust, contentIn30Days, allReturns), nil
}

func informationReturnPenalty(notFixed, fixedByAugust, fixedIn30Days, smallBusiness, contentByAugust, contentIn30Days, allReturns int64) int64 {
	free := max(infoReturnSmallErrors, allReturns*infoReturnSmallErrorShare/rateScale)
	contentAugust := min(contentByAugust, fixedByAugust)
	contentEarly := min(contentIn30Days, fixedIn30Days)
	augustFirst := min(contentAugust, free)
	earlyFirst := min(contentEarly, free)
	return min(informationReturnPenaltyByCount(notFixed, max(0, fixedByAugust-augustFirst), max(0, fixedIn30Days-min(contentEarly, max(0, free-augustFirst))), smallBusiness), informationReturnPenaltyByCount(notFixed, max(0, fixedByAugust-min(contentAugust, max(0, free-earlyFirst))), max(0, fixedIn30Days-earlyFirst), smallBusiness))
}

// IntentionalInformationReturnPenalty computes the penalty for one Form W-2 or 1099-NEC that was not
// filed on purpose: $690 or 10% of the amount that should have been reported, whichever is more, with
// no yearly cap. Brokers, mortgage lenders and some other filers have different percentages.
//
// Law: IRC 6721(e)(2)(A), 6722(e)(2)(A); Rev. Proc. 2025-32, sec. 4.57(3)
//
// Arguments:
//   - amountNotReported: Total that should have been reported on the return (cents)
func IntentionalInformationReturnPenalty(amountNotReported int64) (int64, error) {
	if amountNotReported < 0 || amountNotReported > 1_000_000_000_000 {
		return 0, &RangeError{"IntentionalInformationReturnPenalty", "amountNotReported", amountNotReported, 0, 1_000_000_000_000}
	}
	return intentionalInformationReturnPenalty(amountNotReported), nil
}

func intentionalInformationReturnPenalty(amountNotReported int64) int64 {
	return max(infoReturnIntentional, halfUp(amountNotReported*infoReturnIntentionalRate, rateScale))
}

// TrustFundRecoveryPenalty computes what an owner, officer or bookkeeper owes personally when the
// business withheld payroll taxes and did not pay them over: the whole of the withheld income tax and
// the employees' share of Social Security and Medicare that is still unpaid. The employer's own share
// is not included.
//
// Law: IRC 6672(a)
//
// Arguments:
//   - withheldIncomeTax: Income tax withheld from employees (cents)
//   - employeeShare: Employees' share of Social Security and Medicare taxes (cents)
//   - paidOver: Part of these two amounts already paid to the IRS (cents)
//   - responsible: Was the person required to pay the taxes over, and was the failure willful? (0 No, 1 Yes)
func TrustFundRecoveryPenalty(withheldIncomeTax, employeeShare, paidOver, responsible int64) (int64, error) {
	if withheldIncomeTax < 0 || withheldIncomeTax > 1_000_000_000_000 {
		return 0, &RangeError{"TrustFundRecoveryPenalty", "withheldIncomeTax", withheldIncomeTax, 0, 1_000_000_000_000}
	}
	if employeeShare < 0 || employeeShare > 1_000_000_000_000 {
		return 0, &RangeError{"TrustFundRecoveryPenalty", "employeeShare", employeeShare, 0, 1_000_000_000_000}
	}
	if paidOver < 0 || paidOver > 1_000_000_000_000 {
		return 0, &RangeError{"TrustFundRecoveryPenalty", "paidOver", paidOver, 0, 1_000_000_000_000}
	}
	if responsible < 0 || responsible > 1 {
		return 0, &RangeError{"TrustFundRecoveryPenalty", "responsible", responsible, 0, 1}
	}
	return trustFundRecoveryPenalty(withheldIncomeTax, employeeShare, paidOver, responsible), nil
}

func trustFundRecoveryPenalty(withheldIncomeTax, employeeShare, paidOver, responsible int64) int64 {
	if responsible == 1 {
		return max(0, withheldIncomeTax+employeeShare-paidOver)
	}
	return 0
}

// AccuracyOrFraudPenalty computes the penalty on the part of an income or payroll tax underpayment
// that has one of these causes: 20% for negligence or a substantial understatement, 40% or 50% for the
// graver cases the law lists, 75% for fraud. One part of an underpayment bears one of these rates,
// never two.
//
// Law: IRC 6662(a), (h), (i), (j), (l), 6663(a)
//
// Arguments:
//   - underpayment: Part of the underpayment with this cause (cents)
//   - cause: Cause of this part of the underpayment (0 Negligence or substantial understatement, 1 Gross chapter 1 valuation misstatement, 2 Undisclosed transaction without economic substance, 3 Undisclosed foreign financial asset, 4 Overstated gift deduction of a person who does not itemize, 5 Fraud)
//   - annualValuation: Annual underpayment from all substantial income tax valuation misstatements (cents)
//   - corporation: Is the taxpayer a corporation other than an S corporation or a personal holding company? (0 No, 1 Yes)
func AccuracyOrFraudPenalty(underpayment, cause, annualValuation, corporation int64) (int64, error) {
	if underpayment < 0 || underpayment > 1_000_000_000_000 {
		return 0, &RangeError{"AccuracyOrFraudPenalty", "underpayment", underpayment, 0, 1_000_000_000_000}
	}
	if cause < 0 || cause > 5 {
		return 0, &RangeError{"AccuracyOrFraudPenalty", "cause", cause, 0, 5}
	}
	if annualValuation < 0 || annualValuation > 1_000_000_000_000 {
		return 0, &RangeError{"AccuracyOrFraudPenalty", "annualValuation", annualValuation, 0, 1_000_000_000_000}
	}
	if corporation < 0 || corporation > 1 {
		return 0, &RangeError{"AccuracyOrFraudPenalty", "corporation", corporation, 0, 1}
	}
	return accuracyOrFraudPenalty(underpayment, cause, annualValuation, corporation), nil
}

func accuracyOrFraudPenalty(underpayment, cause, annualValuation, corporation int64) int64 {
	var threshold int64
	if corporation == 1 {
		threshold = valuationPenaltyCorporateThreshold
	} else {
		threshold = valuationPenaltyThreshold
	}
	var rate int64
	if cause == 0 {
		rate = accuracyPenaltyRate
	} else {
		if cause == 1 {
			rate = accuracyPenaltyRateGrossValuation
		} else {
			if cause == 2 {
				rate = accuracyPenaltyRateNoSubstance
			} else {
				if cause == 3 {
					rate = accuracyPenaltyRateForeignAsset
				} else {
					if cause == 4 {
						rate = accuracyPenaltyRateNonItemizerGift
					} else {
						rate = fraudPenaltyRate
					}
				}
			}
		}
	}
	penalty := halfUp(underpayment*rate, rateScale)
	if cause == 1 {
		if annualValuation <= threshold {
			return 0
		}
		return penalty
	}
	return penalty
}

// IsSubstantialUnderstatement computes 1 when the adjusted understatement strictly exceeds the
// applicable income tax threshold.
//
// Law: IRC 6662(d)(1)
//
// Arguments:
//   - understatement: Correct tax less tax shown net of rebates before reductions, without section 6662A items (cents)
//   - correctTax: Tax required to be shown on the return (cents)
//   - taxpayer: Who filed the return (0 Individual or other, 1 Claims the QBI deduction, 2 C corporation other than a personal holding company, 3 Personal holding company)
//   - energyDisallowed: Was a 45X, 45Y or 48E credit disallowed for overstating the material assistance cost ratio? (0 No, 1 Yes)
//   - reduction: Portion supported by the penalty worksheet, counted once (cents)
//   - basis: Ground for the reduction on the penalty worksheet (0 No reduction, 1 Substantial authority, 2 Disclosure with reasonable basis, 3 Both on separate items)
func IsSubstantialUnderstatement(understatement, correctTax, taxpayer, energyDisallowed, reduction, basis int64) (int64, error) {
	if understatement < 0 || understatement > 1_000_000_000_000 {
		return 0, &RangeError{"IsSubstantialUnderstatement", "understatement", understatement, 0, 1_000_000_000_000}
	}
	if correctTax < 0 || correctTax > 1_000_000_000_000 {
		return 0, &RangeError{"IsSubstantialUnderstatement", "correctTax", correctTax, 0, 1_000_000_000_000}
	}
	if taxpayer < 0 || taxpayer > 3 {
		return 0, &RangeError{"IsSubstantialUnderstatement", "taxpayer", taxpayer, 0, 3}
	}
	if energyDisallowed < 0 || energyDisallowed > 1 {
		return 0, &RangeError{"IsSubstantialUnderstatement", "energyDisallowed", energyDisallowed, 0, 1}
	}
	if reduction < 0 || reduction > 1_000_000_000_000 {
		return 0, &RangeError{"IsSubstantialUnderstatement", "reduction", reduction, 0, 1_000_000_000_000}
	}
	if basis < 0 || basis > 3 {
		return 0, &RangeError{"IsSubstantialUnderstatement", "basis", basis, 0, 3}
	}
	return isSubstantialUnderstatement(understatement, correctTax, taxpayer, energyDisallowed, reduction, basis), nil
}

func isSubstantialUnderstatement(understatement, correctTax, taxpayer, energyDisallowed, reduction, basis int64) int64 {
	var share int64
	if energyDisallowed == 1 {
		share = understatementEnergyShare
	} else {
		if taxpayer == 1 {
			share = understatementShareQbi
		} else {
			share = understatementShare
		}
	}
	var least int64
	if taxpayer == 2 {
		least = understatementLeastCorporation
	} else {
		least = understatementLeast
	}
	general := max(correctTax*share, least*rateScale)
	var limit int64
	if taxpayer == 2 {
		limit = min(general, understatementMostCorporation*rateScale)
	} else {
		limit = general
	}
	var adjusted int64
	if basis == 0 {
		adjusted = understatement
	} else {
		adjusted = understatement - reduction
	}
	if adjusted*rateScale <= limit {
		return 0
	}
	return 1
}

// BadCheckPenalty computes the penalty when a check or electronic payment to the IRS is not honored:
// 2% of it, or for a payment under $1,250 the smaller of $25 and the payment. None if the payer
// reasonably believed it would be paid.
//
// Law: IRC 6657
//
// Arguments:
//   - payment: Amount of the payment that was not honored (cents)
func BadCheckPenalty(payment int64) (int64, error) {
	if payment < 0 || payment > 1_000_000_000_000 {
		return 0, &RangeError{"BadCheckPenalty", "payment", payment, 0, 1_000_000_000_000}
	}
	return badCheckPenalty(payment), nil
}

func badCheckPenalty(payment int64) int64 {
	if badCheckRateFrom <= payment {
		return halfUp(payment*badCheckRate, rateScale)
	}
	return min(badCheckFlat, payment)
}

// ExcessiveRefundClaimPenalty computes 20% of the part of an income tax refund claim that was not
// allowable, without reasonable cause. It does not apply to a part that already bears an accuracy or
// fraud penalty.
//
// Law: IRC 6676(a)
//
// Arguments:
//   - excessiveAmount: Refund claimed less refund allowable (cents)
func ExcessiveRefundClaimPenalty(excessiveAmount int64) (int64, error) {
	if excessiveAmount < 0 || excessiveAmount > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessiveRefundClaimPenalty", "excessiveAmount", excessiveAmount, 0, 1_000_000_000_000}
	}
	return excessiveRefundClaimPenalty(excessiveAmount), nil
}

func excessiveRefundClaimPenalty(excessiveAmount int64) int64 {
	return halfUp(excessiveAmount*excessiveRefundRate, rateScale)
}

// ProhibitedTransactionTax computes the tax when a retirement plan lends to, buys from or otherwise
// deals with its sponsor or another insider, or when employee deferrals are deposited late: 15% of the
// amount involved, valued on the day of the transaction, for each year or part of a year; plus 100% of
// its highest value in the period if it is not corrected in time.
//
// Law: IRC 4975(a), (b), (f)(4)
//
// Arguments:
//   - amountInvolved: Amount involved on the day of the transaction (for a loan, the interest) (cents)
//   - years: Years or parts of years in the taxable period (whole number)
//   - notCorrected: Was it left uncorrected at the end of the taxable period? (0 No, 1 Yes)
//   - highestValue: Highest value of the amount involved at any time in the taxable period (only counts if left uncorrected) (cents)
//
// Applies only if:
//   - The plan’s Form 5330 worksheet names this participant in the transaction beyond acting solely as a fiduciary. (IRC 4975)
//   - The transaction schedule lists a sale, lease, loan, goods, services, personal benefit from plan assets or fiduciary payment. (IRC 4975)
//   - The plan file contains no individual or class exemption covering this transaction. (IRC 4975)
//   - This is not an ordinary secured participant loan made under plan terms on equal terms at reasonable interest. (IRC 4975)
//   - The charge is not reasonable pay for necessary office space or plan services. (IRC 4975)
func ProhibitedTransactionTax(amountInvolved, years, notCorrected, highestValue int64) (int64, error) {
	if amountInvolved < 0 || amountInvolved > 1_000_000_000_000 {
		return 0, &RangeError{"ProhibitedTransactionTax", "amountInvolved", amountInvolved, 0, 1_000_000_000_000}
	}
	if years < 0 || years > 100 {
		return 0, &RangeError{"ProhibitedTransactionTax", "years", years, 0, 100}
	}
	if notCorrected < 0 || notCorrected > 1 {
		return 0, &RangeError{"ProhibitedTransactionTax", "notCorrected", notCorrected, 0, 1}
	}
	if highestValue < 0 || highestValue > 1_000_000_000_000 {
		return 0, &RangeError{"ProhibitedTransactionTax", "highestValue", highestValue, 0, 1_000_000_000_000}
	}
	return prohibitedTransactionTax(amountInvolved, years, notCorrected, highestValue), nil
}

func prohibitedTransactionTax(amountInvolved, years, notCorrected, highestValue int64) int64 {
	var second int64
	if notCorrected == 1 {
		second = max(amountInvolved, highestValue) * prohibitedTransactionRateUncorrected
	} else {
		second = 0
	}
	return halfUp(amountInvolved*(years*prohibitedTransactionRate)+second, rateScale)
}

// RetirementPlanExciseTax computes one year's excise tax on an employer whose retirement plan has too
// much or too little money in it, or that takes money back when the plan ends. The rate depends on
// what went wrong, from 5% to 100%.
//
// Law: IRC 4971(a), (b), 4972(a), 4979(a), 4980(a), (d)
//
// Arguments:
//   - amount: Amount of the failure at year end (cents)
//   - failure: What went wrong (0 Contributions above the deductible limit, 1 Excess 401(k) contributions not returned in time, 2 Minimum contribution not paid, 3 Funding deficiency of a multiemployer plan, 4 Funding deficiency of a cooperative or charity plan, 5 Minimum contribution still unpaid at the end of the taxable period (added to the 10%), 6 Money returned to the employer with a replacement plan or benefit increases, 7 Money returned to the employer without them)
func RetirementPlanExciseTax(amount, failure int64) (int64, error) {
	if amount < 0 || amount > 1_000_000_000_000 {
		return 0, &RangeError{"RetirementPlanExciseTax", "amount", amount, 0, 1_000_000_000_000}
	}
	if failure < 0 || failure > 7 {
		return 0, &RangeError{"RetirementPlanExciseTax", "failure", failure, 0, 7}
	}
	return retirementPlanExciseTax(amount, failure), nil
}

func retirementPlanExciseTax(amount, failure int64) int64 {
	var unitRate int64
	if failure == 0 {
		unitRate = planNondeductibleRate
	} else {
		if failure == 1 {
			unitRate = planExcessContributionRate
		} else {
			if failure == 2 {
				unitRate = planUnpaidMinimumRate
			} else {
				if failure == 3 {
					unitRate = planDeficiencyRateMultiemployer
				} else {
					if failure == 4 {
						unitRate = planDeficiencyRateCsec
					} else {
						if failure == 5 {
							unitRate = planStillUnpaidRate
						} else {
							if failure == 6 {
								unitRate = planReversionRate
							} else {
								unitRate = planReversionRateNoReplacement
							}
						}
					}
				}
			}
		}
	}
	return halfUp(amount*unitRate, rateScale)
}

// ExcessParachutePayment computes the excess for one change-of-control payment. Compute each payment
// separately using the other payments’ total present value.
//
// Law: IRC 280G(b)(1), (b)(2)(A), (b)(4)(B), (b)(5); 26 CFR 1.280G-1, Q&A 30, 38 and 39
//
// Arguments:
//   - payments: This payment contingent on the change of control (cents)
//   - presentValue: Present value of this payment at the change (cents)
//   - baseAmount: Annualized includible compensation during the base period (cents)
//   - reasonablePay: Eligible part of this payment proven by clear and convincing evidence to be reasonable past pay (cents)
//   - exempt: Could the company be an S corporation, or did the owners of a private company approve the payments by a vote of more than 75%? (0 No, 1 Yes)
//   - otherPresentValue: Present value of all other covered payments (zero for a single payment) (cents)
func ExcessParachutePayment(payments, presentValue, baseAmount, reasonablePay, exempt, otherPresentValue int64) (int64, error) {
	if payments < 0 || payments > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessParachutePayment", "payments", payments, 0, 1_000_000_000_000}
	}
	if presentValue < 0 || presentValue > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessParachutePayment", "presentValue", presentValue, 0, 1_000_000_000_000}
	}
	if baseAmount < 0 || baseAmount > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessParachutePayment", "baseAmount", baseAmount, 0, 1_000_000_000_000}
	}
	if reasonablePay < 0 || reasonablePay > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessParachutePayment", "reasonablePay", reasonablePay, 0, 1_000_000_000_000}
	}
	if exempt < 0 || exempt > 1 {
		return 0, &RangeError{"ExcessParachutePayment", "exempt", exempt, 0, 1}
	}
	if otherPresentValue < 0 || otherPresentValue > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessParachutePayment", "otherPresentValue", otherPresentValue, 0, 1_000_000_000_000}
	}
	return excessParachutePayment(payments, presentValue, baseAmount, reasonablePay, exempt, otherPresentValue), nil
}

func excessParachutePayment(payments, presentValue, baseAmount, reasonablePay, exempt, otherPresentValue int64) int64 {
	if exempt == 1 {
		return 0
	}
	if baseAmount*parachuteMultiple <= presentValue+otherPresentValue {
		var share int64
		if otherPresentValue == 0 {
			share = baseAmount
		} else {
			total := max(1, presentValue+otherPresentValue)
			high := baseAmount / 1_000_000
			low := min(999_999, max(0, baseAmount-high*1_000_000))
			whole := min(high, high*presentValue/total)
			carry := min(2_000_000_000_000, max(0, high*presentValue-whole*total))
			share = whole*1_000_000 + halfUp(carry*1_000_000+low*presentValue, total)
		}
		return max(0, payments-max(share, reasonablePay))
	}
	return 0
}

// GoldenParachuteTax computes the 20% excise tax for one payment. Repeat for every covered payment.
//
// Law: IRC 4999(a), 280G
//
// Arguments:
//   - payments: This payment contingent on the change of control (cents)
//   - presentValue: Present value of this payment at the change (cents)
//   - baseAmount: Annualized includible compensation during the base period (cents)
//   - reasonablePay: Eligible part of this payment proven by clear and convincing evidence to be reasonable past pay (cents)
//   - exempt: Could the company be an S corporation, or did the owners of a private company approve the payments by a vote of more than 75%? (0 No, 1 Yes)
//   - otherPresentValue: Present value of all other covered payments (zero for a single payment) (cents)
func GoldenParachuteTax(payments, presentValue, baseAmount, reasonablePay, exempt, otherPresentValue int64) (int64, error) {
	if payments < 0 || payments > 1_000_000_000_000 {
		return 0, &RangeError{"GoldenParachuteTax", "payments", payments, 0, 1_000_000_000_000}
	}
	if presentValue < 0 || presentValue > 1_000_000_000_000 {
		return 0, &RangeError{"GoldenParachuteTax", "presentValue", presentValue, 0, 1_000_000_000_000}
	}
	if baseAmount < 0 || baseAmount > 1_000_000_000_000 {
		return 0, &RangeError{"GoldenParachuteTax", "baseAmount", baseAmount, 0, 1_000_000_000_000}
	}
	if reasonablePay < 0 || reasonablePay > 1_000_000_000_000 {
		return 0, &RangeError{"GoldenParachuteTax", "reasonablePay", reasonablePay, 0, 1_000_000_000_000}
	}
	if exempt < 0 || exempt > 1 {
		return 0, &RangeError{"GoldenParachuteTax", "exempt", exempt, 0, 1}
	}
	if otherPresentValue < 0 || otherPresentValue > 1_000_000_000_000 {
		return 0, &RangeError{"GoldenParachuteTax", "otherPresentValue", otherPresentValue, 0, 1_000_000_000_000}
	}
	return goldenParachuteTax(payments, presentValue, baseAmount, reasonablePay, exempt, otherPresentValue), nil
}

func goldenParachuteTax(payments, presentValue, baseAmount, reasonablePay, exempt, otherPresentValue int64) int64 {
	return halfUp(excessParachutePayment(payments, presentValue, baseAmount, reasonablePay, exempt, otherPresentValue)*goldenParachuteRate, rateScale)
}

// FoundationInvestmentIncomeTax computes the 1.39% yearly tax on a private foundation's net investment
// income, including capital gains.
//
// Law: IRC 4940(a)
//
// Arguments:
//   - netInvestmentIncome: Net investment income for the year (cents)
func FoundationInvestmentIncomeTax(netInvestmentIncome int64) (int64, error) {
	if netInvestmentIncome < 0 || netInvestmentIncome > 1_000_000_000_000 {
		return 0, &RangeError{"FoundationInvestmentIncomeTax", "netInvestmentIncome", netInvestmentIncome, 0, 1_000_000_000_000}
	}
	return foundationInvestmentIncomeTax(netInvestmentIncome), nil
}

func foundationInvestmentIncomeTax(netInvestmentIncome int64) int64 {
	return halfUp(netInvestmentIncome*foundationInvestmentRate, rateScale)
}

// SelfDealingTax computes the tax on a founder, relative or business that deals with a private
// foundation it is connected to: 10% of the amount involved, valued on the day of the act, for each
// year or part of a year; plus 200% of its highest value in the period if the act is not undone in
// time.
//
// Law: IRC 4941(a)(1), (b)(1), (e)(2)
//
// Arguments:
//   - amountInvolved: Amount involved on the day of the act (cents)
//   - years: Years or parts of years in the taxable period (whole number)
//   - notCorrected: Was it left uncorrected at the end of the taxable period? (0 No, 1 Yes)
//   - highestValue: Highest value of the amount involved at any time in the taxable period (only counts if left uncorrected) (cents)
//
// Applies only if:
//   - The foundation’s Form 4720 transaction schedule identifies a property deal, credit, goods, services, compensation, use of assets or payment agreement with a government official. (IRC 4941)
//   - This was not free credit, goods, services or space provided to the foundation solely for its charitable work. (IRC 4941)
//   - The foundation did not offer the same goods, services or facilities to the public on equal terms. (IRC 4941)
//   - The payment is not ordinary compensation or reimbursement to a nonofficial for necessary personal services at reasonable rates. (IRC 4941)
//   - This was not an equal-terms corporate reorganization or redemption at fair market value. (IRC 4941)
//   - The Form 4720 schedule names this person as participating beyond managing the foundation (IRC 4941(a)(1))
func SelfDealingTax(amountInvolved, years, notCorrected, highestValue int64) (int64, error) {
	if amountInvolved < 0 || amountInvolved > 1_000_000_000_000 {
		return 0, &RangeError{"SelfDealingTax", "amountInvolved", amountInvolved, 0, 1_000_000_000_000}
	}
	if years < 0 || years > 100 {
		return 0, &RangeError{"SelfDealingTax", "years", years, 0, 100}
	}
	if notCorrected < 0 || notCorrected > 1 {
		return 0, &RangeError{"SelfDealingTax", "notCorrected", notCorrected, 0, 1}
	}
	if highestValue < 0 || highestValue > 1_000_000_000_000 {
		return 0, &RangeError{"SelfDealingTax", "highestValue", highestValue, 0, 1_000_000_000_000}
	}
	return selfDealingTax(amountInvolved, years, notCorrected, highestValue), nil
}

func selfDealingTax(amountInvolved, years, notCorrected, highestValue int64) int64 {
	var second int64
	if notCorrected == 1 {
		second = max(amountInvolved, highestValue) * selfDealingRateUncorrected
	} else {
		second = 0
	}
	return halfUp(amountInvolved*(years*selfDealingRate)+second, rateScale)
}

// SelfDealingManagerTax computes the tax on the managers who took part, for one act: 5% of the amount
// involved for each year or part of a year, at most $20,000, unless the participation was not willful
// and had reasonable cause; plus 50% of its highest value in the period, again at most $20,000, for
// refusing to undo the act. Managers who are liable for the same act owe this amount together, not
// each.
//
// Law: IRC 4941(a)(2), (b)(2), (c), (e)(2)
//
// Arguments:
//   - amountInvolved: Amount involved on the day of the act (cents)
//   - years: Years or parts of years in the taxable period (whole number)
//   - excused: Was the participation not willful and due to reasonable cause? (0 No, 1 Yes)
//   - refused: Was the act left uncorrected and did the manager refuse to agree to all or part of the correction? (0 No, 1 Yes)
//   - highestValue: Highest value of the amount involved at any time in the taxable period (only counts if left uncorrected) (cents)
//
// Applies only if:
//   - The foundation’s Form 4720 transaction schedule identifies a property deal, credit, goods, services, compensation, use of assets or payment agreement with a government official. (IRC 4941)
//   - This was not free credit, goods, services or space provided to the foundation solely for its charitable work. (IRC 4941)
//   - The foundation did not offer the same goods, services or facilities to the public on equal terms. (IRC 4941)
//   - The payment is not ordinary compensation or reimbursement to a nonofficial for necessary personal services at reasonable rates. (IRC 4941)
//   - This was not an equal-terms corporate reorganization or redemption at fair market value. (IRC 4941)
//   - The manager knew about and participated in the transaction identified as self-dealing on Form 4720 (IRC 4941(a)(2))
func SelfDealingManagerTax(amountInvolved, years, excused, refused, highestValue int64) (int64, error) {
	if amountInvolved < 0 || amountInvolved > 1_000_000_000_000 {
		return 0, &RangeError{"SelfDealingManagerTax", "amountInvolved", amountInvolved, 0, 1_000_000_000_000}
	}
	if years < 0 || years > 100 {
		return 0, &RangeError{"SelfDealingManagerTax", "years", years, 0, 100}
	}
	if excused < 0 || excused > 1 {
		return 0, &RangeError{"SelfDealingManagerTax", "excused", excused, 0, 1}
	}
	if refused < 0 || refused > 1 {
		return 0, &RangeError{"SelfDealingManagerTax", "refused", refused, 0, 1}
	}
	if highestValue < 0 || highestValue > 1_000_000_000_000 {
		return 0, &RangeError{"SelfDealingManagerTax", "highestValue", highestValue, 0, 1_000_000_000_000}
	}
	return selfDealingManagerTax(amountInvolved, years, excused, refused, highestValue), nil
}

func selfDealingManagerTax(amountInvolved, years, excused, refused, highestValue int64) int64 {
	var first int64
	if excused == 1 {
		first = 0
	} else {
		first = min(halfUp(amountInvolved*(years*selfDealingManagerRate), rateScale), selfDealingManagerMost)
	}
	var second int64
	if refused == 1 {
		second = min(halfUp(max(amountInvolved, highestValue)*selfDealingManagerRateRefusal, rateScale), selfDealingManagerMost)
	} else {
		second = 0
	}
	return first + second
}

// ExcessBenefitTax computes the tax on an insider of a public charity who got more than fair value:
// 25% of the excess, plus 200% if it is not paid back in time.
//
// Law: IRC 4958(a)(1), (b)
//
// Arguments:
//   - excessBenefit: Value received above value given (cents)
//   - notCorrected: Was it left uncorrected at the end of the taxable period? (0 No, 1 Yes)
func ExcessBenefitTax(excessBenefit, notCorrected int64) (int64, error) {
	if excessBenefit < 0 || excessBenefit > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessBenefitTax", "excessBenefit", excessBenefit, 0, 1_000_000_000_000}
	}
	if notCorrected < 0 || notCorrected > 1 {
		return 0, &RangeError{"ExcessBenefitTax", "notCorrected", notCorrected, 0, 1}
	}
	return excessBenefitTax(excessBenefit, notCorrected), nil
}

func excessBenefitTax(excessBenefit, notCorrected int64) int64 {
	var second int64
	if notCorrected == 1 {
		second = excessBenefitRateUncorrected
	} else {
		second = 0
	}
	return halfUp(excessBenefit*(excessBenefitRate+second), rateScale)
}

// ExcessBenefitManagerTax computes 10% of the excess benefit, limited to $20,000 shared by managers
// for one transaction.
//
// Law: IRC 4958(a)(2), (d)(2)
//
// Arguments:
//   - excessBenefit: Value received above value given (cents)
//   - excused: Was participation both nonwillful and due to reasonable cause? (0 No, 1 Yes)
func ExcessBenefitManagerTax(excessBenefit, excused int64) (int64, error) {
	if excessBenefit < 0 || excessBenefit > 1_000_000_000_000 {
		return 0, &RangeError{"ExcessBenefitManagerTax", "excessBenefit", excessBenefit, 0, 1_000_000_000_000}
	}
	if excused < 0 || excused > 1 {
		return 0, &RangeError{"ExcessBenefitManagerTax", "excused", excused, 0, 1}
	}
	return excessBenefitManagerTax(excessBenefit, excused), nil
}

func excessBenefitManagerTax(excessBenefit, excused int64) int64 {
	if excused == 1 {
		return 0
	}
	return min(halfUp(excessBenefit*excessBenefitManagerRate, rateScale), excessBenefitManagerMost)
}

// ExemptOrganizationExecutivePayTax computes the combined tax across related employers on vested pay
// over $1 million and excess separation payments for one covered employee.
//
// Law: IRC 4960(a), 11(b)
//
// Arguments:
//   - pay: Covered vested pay across related employers excluding excess parachute payments (cents)
//   - excessParachute: Excess parachute payment (cents)
func ExemptOrganizationExecutivePayTax(pay, excessParachute int64) (int64, error) {
	if pay < 0 || pay > 1_000_000_000_000 {
		return 0, &RangeError{"ExemptOrganizationExecutivePayTax", "pay", pay, 0, 1_000_000_000_000}
	}
	if excessParachute < 0 || excessParachute > 1_000_000_000_000 {
		return 0, &RangeError{"ExemptOrganizationExecutivePayTax", "excessParachute", excessParachute, 0, 1_000_000_000_000}
	}
	return exemptOrganizationExecutivePayTax(pay, excessParachute), nil
}

func exemptOrganizationExecutivePayTax(pay, excessParachute int64) int64 {
	return halfUp((max(0, pay-exemptExecutivePayFrom)+excessParachute)*corporateRate, rateScale)
}

// UniversityEndowmentTax computes the yearly tax on the net investment income of a private university
// with at least 3,000 tuition-paying students, more than half of them in the United States. The rate
// depends on endowment per student: 1.4% from $500,000, 4% above $750,000, 8% above $2,000,000, each
// on all of the income. Students are counted as a daily average, with part-time students as fractions
// of a full-time one.
//
// Law: IRC 4968(a) to (e)
//
// Arguments:
//   - netInvestmentIncome: Net investment income for the year (cents)
//   - endowment: Value of assets not used directly for education, at the end of last year (cents)
//   - students: Students, full-time equivalent (whole number)
//   - tuitionPayingStudents: Tuition-paying students last year, full-time equivalent (whole number)
//   - tuitionPayingInUnitedStates: How many of these tuition-paying students are located in the United States (whole number)
//
// Applies only if:
//   - The institution is a college or university that may take part in federal student aid programs (IRC 4968(c); 25A(f)(2))
//   - It is not a State college or university (IRC 4968(c)(4))
//   - The taxable year of the institution begins after December 31, 2025 (Pub. L. 119-21, sec. 70415(c), note to IRC 4968)
func UniversityEndowmentTax(netInvestmentIncome, endowment, students, tuitionPayingStudents, tuitionPayingInUnitedStates int64) (int64, error) {
	if netInvestmentIncome < 0 || netInvestmentIncome > 100_000_000_000_000 {
		return 0, &RangeError{"UniversityEndowmentTax", "netInvestmentIncome", netInvestmentIncome, 0, 100_000_000_000_000}
	}
	if endowment < 0 || endowment > 100_000_000_000_000 {
		return 0, &RangeError{"UniversityEndowmentTax", "endowment", endowment, 0, 100_000_000_000_000}
	}
	if students < 1 || students > 5_000_000 {
		return 0, &RangeError{"UniversityEndowmentTax", "students", students, 1, 5_000_000}
	}
	if tuitionPayingStudents < 0 || tuitionPayingStudents > 5_000_000 {
		return 0, &RangeError{"UniversityEndowmentTax", "tuitionPayingStudents", tuitionPayingStudents, 0, 5_000_000}
	}
	if tuitionPayingInUnitedStates < 0 || tuitionPayingInUnitedStates > 5_000_000 {
		return 0, &RangeError{"UniversityEndowmentTax", "tuitionPayingInUnitedStates", tuitionPayingInUnitedStates, 0, 5_000_000}
	}
	return universityEndowmentTax(netInvestmentIncome, endowment, students, tuitionPayingStudents, tuitionPayingInUnitedStates), nil
}

func universityEndowmentTax(netInvestmentIncome, endowment, students, tuitionPayingStudents, tuitionPayingInUnitedStates int64) int64 {
	var rate int64
	if endowmentStudentsFrom <= tuitionPayingStudents {
		if tuitionPayingInUnitedStates*rateScale <= tuitionPayingStudents*endowmentUnitedStatesShare {
			rate = 0
		} else {
			if students*endowmentLowFrom <= endowment {
				if endowment <= students*endowmentMiddleAbove {
					rate = endowmentRateLow
				} else {
					if endowment <= students*endowmentHighAbove {
						rate = endowmentRateMiddle
					} else {
						rate = endowmentRateHigh
					}
				}
			} else {
				rate = 0
			}
		}
	} else {
		rate = 0
	}
	return halfUp(netInvestmentIncome*rate, rateScale)
}

// ExemptOrganizationExciseTax computes the first tax on a charity or private foundation for one
// forbidden act or omission in one year. If it is not corrected in time, a second and much higher tax
// follows, which is not computed here.
//
// Law: IRC 4911(a), 4912(a), 4942(a), 4943(a), 4944(a), 4945(a), 4955(a), 4966(a), 4967(a)
//
// Arguments:
//   - amount: Amount involved (cents)
//   - act: What happened (0 Foundation income not paid out in time, 1 Foundation owns too much of a business, 2 Foundation investment that endangers its purpose (each year or part), 3 Foundation spending on lobbying or grants without control, 4 Lobbying above the elected limit, 5 Lobbying that cost the charity its status, 6 Political campaign spending, 7 Improper distribution from a donor-advised fund, 8 Donor or relative benefited from a donor-advised fund)
func ExemptOrganizationExciseTax(amount, act int64) (int64, error) {
	if amount < 0 || amount > 1_000_000_000_000 {
		return 0, &RangeError{"ExemptOrganizationExciseTax", "amount", amount, 0, 1_000_000_000_000}
	}
	if act < 0 || act > 8 {
		return 0, &RangeError{"ExemptOrganizationExciseTax", "act", act, 0, 8}
	}
	return exemptOrganizationExciseTax(amount, act), nil
}

func exemptOrganizationExciseTax(amount, act int64) int64 {
	var unitRate int64
	if act == 0 {
		unitRate = foundationUndistributedRate
	} else {
		if act == 1 {
			unitRate = foundationHoldingsRate
		} else {
			if act == 2 {
				unitRate = foundationRiskyInvestmentRate
			} else {
				if act == 3 {
					unitRate = foundationTaxableExpenditureRate
				} else {
					if act == 4 {
						unitRate = charityExcessLobbyingRate
					} else {
						if act == 5 {
							unitRate = charityLobbyingStatusLostRate
						} else {
							if act == 6 {
								unitRate = charityPoliticalRate
							} else {
								if act == 7 {
									unitRate = donorAdvisedDistributionRate
								} else {
									unitRate = donorAdvisedBenefitRate
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(amount*unitRate, rateScale)
}

// InsiderStockCompensationTax computes the 20% tax on stock compensation held around expatriation.
//
// Law: IRC 4985(a), 1(h)(1)(D)
//
// Arguments:
//   - stockCompensation: Value of options and other stock compensation held (cents)
func InsiderStockCompensationTax(stockCompensation int64) (int64, error) {
	if stockCompensation < 0 || stockCompensation > 1_000_000_000_000 {
		return 0, &RangeError{"InsiderStockCompensationTax", "stockCompensation", stockCompensation, 0, 1_000_000_000_000}
	}
	return insiderStockCompensationTax(stockCompensation), nil
}

func insiderStockCompensationTax(stockCompensation int64) int64 {
	return halfUp(stockCompensation*capitalGainRateHigh, rateScale)
}

// StructuredSettlementFactoringTax computes the tax on a business that buys an injured person's right
// to future settlement payments: 40% of the difference between those payments, not discounted, and the
// price paid. None if a court approved the sale in advance.
//
// Law: IRC 5891(a), (b)(1), (c)(4)
//
// Arguments:
//   - paymentsAcquired: Total of the future payments bought, not discounted (cents)
//   - pricePaid: Total amount paid for them (cents)
//   - courtApproved: Was the sale approved in advance in a qualified order? (0 No, 1 Yes)
func StructuredSettlementFactoringTax(paymentsAcquired, pricePaid, courtApproved int64) (int64, error) {
	if paymentsAcquired < 0 || paymentsAcquired > 1_000_000_000_000 {
		return 0, &RangeError{"StructuredSettlementFactoringTax", "paymentsAcquired", paymentsAcquired, 0, 1_000_000_000_000}
	}
	if pricePaid < 0 || pricePaid > 1_000_000_000_000 {
		return 0, &RangeError{"StructuredSettlementFactoringTax", "pricePaid", pricePaid, 0, 1_000_000_000_000}
	}
	if courtApproved < 0 || courtApproved > 1 {
		return 0, &RangeError{"StructuredSettlementFactoringTax", "courtApproved", courtApproved, 0, 1}
	}
	return structuredSettlementFactoringTax(paymentsAcquired, pricePaid, courtApproved), nil
}

func structuredSettlementFactoringTax(paymentsAcquired, pricePaid, courtApproved int64) int64 {
	if courtApproved == 1 {
		return 0
	}
	return halfUp(max(0, paymentsAcquired-pricePaid)*settlementFactoringRate, rateScale)
}

// CobraFailureTax computes the COBRA charge for one event before annual limits or waivers. Count
// through the earlier of correction and six months after required coverage ends, disregarding
// nonpayment of premiums. Both periods start on the failure date.
//
// Law: IRC 4980B(b), (c)(1) to (c)(3)
//
// Arguments:
//   - beneficiaries: People who lost coverage through the same event (whole number)
//   - days: Days from the first failure through retroactive correction or the calculation date, inclusive (whole number)
//   - excusedDays: Days excused within the shorter period on the COBRA correction log (whole number)
//   - foundByIrs: Did the failure occur or continue during the examined period and remain uncorrected when notice was sent? (0 No, 1 Yes and minor, 2 Yes and more than minor)
//   - smallAtEvent: Did all plan employers normally have fewer than 20 employees on a typical business day in the calendar year before the qualifying event? (0 No, 1 Yes)
//   - exemptPlan: Is this a government or church plan? (0 No, 1 Yes)
//   - deadlineDays: Days from that same failure through six months after the required coverage end on the administrator’s schedule, inclusive. Ignore any earlier cutoff for unpaid premiums. Enter zero if already past that date. (whole number)
func CobraFailureTax(beneficiaries, days, excusedDays, foundByIrs, smallAtEvent, exemptPlan, deadlineDays int64) (int64, error) {
	if beneficiaries < 0 || beneficiaries > 100 {
		return 0, &RangeError{"CobraFailureTax", "beneficiaries", beneficiaries, 0, 100}
	}
	if days < 0 || days > 3_660 {
		return 0, &RangeError{"CobraFailureTax", "days", days, 0, 3_660}
	}
	if excusedDays < 0 || excusedDays > 3_660 {
		return 0, &RangeError{"CobraFailureTax", "excusedDays", excusedDays, 0, 3_660}
	}
	if foundByIrs < 0 || foundByIrs > 2 {
		return 0, &RangeError{"CobraFailureTax", "foundByIrs", foundByIrs, 0, 2}
	}
	if smallAtEvent < 0 || smallAtEvent > 1 {
		return 0, &RangeError{"CobraFailureTax", "smallAtEvent", smallAtEvent, 0, 1}
	}
	if exemptPlan < 0 || exemptPlan > 1 {
		return 0, &RangeError{"CobraFailureTax", "exemptPlan", exemptPlan, 0, 1}
	}
	if deadlineDays < 0 || deadlineDays > 3_660 {
		return 0, &RangeError{"CobraFailureTax", "deadlineDays", deadlineDays, 0, 3_660}
	}
	return cobraFailureTax(beneficiaries, days, excusedDays, foundByIrs, smallAtEvent, exemptPlan, deadlineDays), nil
}

func cobraFailureTax(beneficiaries, days, excusedDays, foundByIrs, smallAtEvent, exemptPlan, deadlineDays int64) int64 {
	if smallAtEvent == 1 {
		return 0
	}
	if exemptPlan == 1 {
		return 0
	}
	period := min(days, deadlineDays)
	perDay := min(beneficiaries*cobraFailurePerDay, cobraFailurePerDayFamily)
	full := period * perDay
	counted := max(0, period-excusedDays) * perDay
	var least int64
	if foundByIrs == 0 {
		least = 0
	} else {
		if foundByIrs == 1 {
			least = cobraFailureLeast
		} else {
			least = cobraFailureLeastSerious
		}
	}
	return max(counted, min(beneficiaries*least, full))
}

// HealthPlanFailureTax computes the daily plan tax after excused days, examination minimum, waiver and
// the insured small employer exception under IRC 4980D(d).
//
// Law: IRC 4980D(b), (c)(1), (c)(2)
//
// Arguments:
//   - individuals: People affected (whole number)
//   - days: Days from the failure to its correction (whole number)
//   - excusedDays: Days excused by reasonable diligence or timely correction with reasonable cause and no willful neglect (30 days from discovery, special church plan period under 414(e)(4)(C)) (whole number)
//   - foundByIrs: Did the failure occur or continue during the examined period and remain uncorrected when notice was sent? (0 No, 1 Yes and minor, 2 Yes and more than minor)
//   - churchPlan: Is this a church plan under section 414(e)? (0 No, 1 Yes)
//   - waiver: Amount the IRS waived for this failure for reasonable cause without willful neglect (cents)
//   - insured: Does one insurer contract provide all plan coverage? (0 No, 1 Yes)
//   - issuer: Did only the insurer’s coverage cause the failure? (0 No, 1 Yes)
//   - staff: Counting related employers together, was the prior business-day average 2 to 50 employees with at least two on plan day one? New employers use this year’s expected average. (0 No, 1 Yes)
//   - newborn: Does the failure concern childbirth hospital stays under section 9811? (0 No, 1 Yes)
func HealthPlanFailureTax(individuals, days, excusedDays, foundByIrs, churchPlan, waiver, insured, issuer, staff, newborn int64) (int64, error) {
	if individuals < 0 || individuals > 5_000_000 {
		return 0, &RangeError{"HealthPlanFailureTax", "individuals", individuals, 0, 5_000_000}
	}
	if days < 0 || days > 3_660 {
		return 0, &RangeError{"HealthPlanFailureTax", "days", days, 0, 3_660}
	}
	if excusedDays < 0 || excusedDays > 3_660 {
		return 0, &RangeError{"HealthPlanFailureTax", "excusedDays", excusedDays, 0, 3_660}
	}
	if foundByIrs < 0 || foundByIrs > 2 {
		return 0, &RangeError{"HealthPlanFailureTax", "foundByIrs", foundByIrs, 0, 2}
	}
	if churchPlan < 0 || churchPlan > 1 {
		return 0, &RangeError{"HealthPlanFailureTax", "churchPlan", churchPlan, 0, 1}
	}
	if waiver < 0 || waiver > 1_000_000_000_000 {
		return 0, &RangeError{"HealthPlanFailureTax", "waiver", waiver, 0, 1_000_000_000_000}
	}
	if insured < 0 || insured > 1 {
		return 0, &RangeError{"HealthPlanFailureTax", "insured", insured, 0, 1}
	}
	if issuer < 0 || issuer > 1 {
		return 0, &RangeError{"HealthPlanFailureTax", "issuer", issuer, 0, 1}
	}
	if staff < 0 || staff > 1 {
		return 0, &RangeError{"HealthPlanFailureTax", "staff", staff, 0, 1}
	}
	if newborn < 0 || newborn > 1 {
		return 0, &RangeError{"HealthPlanFailureTax", "newborn", newborn, 0, 1}
	}
	return healthPlanFailureTax(individuals, days, excusedDays, foundByIrs, churchPlan, waiver, insured, issuer, staff, newborn), nil
}

func healthPlanFailureTax(individuals, days, excusedDays, foundByIrs, churchPlan, waiver, insured, issuer, staff, newborn int64) int64 {
	perDay := individuals * healthPlanFailurePerDay
	full := days * perDay
	counted := max(0, days-excusedDays) * perDay
	var least int64
	if churchPlan == 1 {
		least = 0
	} else {
		if foundByIrs == 0 {
			least = 0
		} else {
			if foundByIrs == 1 {
				least = healthPlanFailureLeast
			} else {
				least = healthPlanFailureLeastSerious
			}
		}
	}
	charge := max(counted, min(individuals*least, full))
	var net int64
	if waiver == 0 {
		net = charge
	} else {
		net = max(0, charge-waiver)
	}
	if insured == 1 {
		if issuer == 1 {
			if staff == 1 {
				if newborn == 1 {
					return net
				}
				return 0
			}
			return net
		}
		return net
	}
	return net
}

// HealthPlanFailureYearLimit computes the annual cap on a single employer’s eligible health plan
// taxes.
//
// Law: IRC 4980B(c)(4)(A), 4980D(c)(3)(A)
//
// Arguments:
//   - taxes: Taxes for all failures of the year (cents)
//   - priorYearCost: Paid or incurred by the employer or predecessor for group health plans in the previous taxable year (cents)
//   - law: Which tax (0 COBRA (4980B), 1 Group health plan rules (4980D))
func HealthPlanFailureYearLimit(taxes, priorYearCost, law int64) (int64, error) {
	if taxes < 0 || taxes > 1_000_000_000_000 {
		return 0, &RangeError{"HealthPlanFailureYearLimit", "taxes", taxes, 0, 1_000_000_000_000}
	}
	if priorYearCost < 0 || priorYearCost > 1_000_000_000_000 {
		return 0, &RangeError{"HealthPlanFailureYearLimit", "priorYearCost", priorYearCost, 0, 1_000_000_000_000}
	}
	if law < 0 || law > 1 {
		return 0, &RangeError{"HealthPlanFailureYearLimit", "law", law, 0, 1}
	}
	return healthPlanFailureYearLimit(taxes, priorYearCost, law), nil
}

func healthPlanFailureYearLimit(taxes, priorYearCost, law int64) int64 {
	var share int64
	if law == 0 {
		share = cobraFailureCapShare
	} else {
		share = healthPlanFailureCapShare
	}
	var most int64
	if law == 0 {
		most = cobraFailureCapMost
	} else {
		most = healthPlanFailureCapMost
	}
	return min(taxes, min(halfUp(priorYearCost*share, rateScale), most))
}

// NonconformingHealthPlanTax computes 25% of an employer's yearly spending on all its group health
// plans if one of them ignores the rules on who pays first, the plan or Medicare.
//
// Law: IRC 5000(a)
//
// Arguments:
//   - planExpenses: Expenses for all group health plans in the calendar year (cents)
func NonconformingHealthPlanTax(planExpenses int64) (int64, error) {
	if planExpenses < 0 || planExpenses > 1_000_000_000_000 {
		return 0, &RangeError{"NonconformingHealthPlanTax", "planExpenses", planExpenses, 0, 1_000_000_000_000}
	}
	return nonconformingHealthPlanTax(planExpenses), nil
}

func nonconformingHealthPlanTax(planExpenses int64) int64 {
	return halfUp(planExpenses*nonconformingPlanRate, rateScale)
}

// PensionDistributionWithheld computes withholding on a nonperiodic retirement payment or eligible
// rollover, using the statutory default or Form W-4R election.
//
// Law: IRC 3405(b), (c)
//
// Arguments:
//   - payment: Taxable amount paid (cents)
//   - kind: Kind of payout (0 One-time payment, 1 One-time payment with a requested rate including zero, 2 Eligible rollover distribution paid to the person, 3 Eligible rollover distribution paid straight to another plan)
//   - restricted: Is the TIN missing or IRS-rejected, or is delivery outside the U.S. and possessions without a section 3405(e)(13) exception? (0 No, 1 Yes)
//   - percent: Requested whole percent on Form W-4R (zero if none for a rollover) (whole number)
func PensionDistributionWithheld(payment, kind, restricted, percent int64) (int64, error) {
	if payment < 0 || payment > 1_000_000_000_000 {
		return 0, &RangeError{"PensionDistributionWithheld", "payment", payment, 0, 1_000_000_000_000}
	}
	if kind < 0 || kind > 3 {
		return 0, &RangeError{"PensionDistributionWithheld", "kind", kind, 0, 3}
	}
	if restricted < 0 || restricted > 1 {
		return 0, &RangeError{"PensionDistributionWithheld", "restricted", restricted, 0, 1}
	}
	if percent < 0 || percent > 100 {
		return 0, &RangeError{"PensionDistributionWithheld", "percent", percent, 0, 100}
	}
	return pensionDistributionWithheld(payment, kind, restricted, percent), nil
}

func pensionDistributionWithheld(payment, kind, restricted, percent int64) int64 {
	requested := percent * (rateScale / 100)
	var rate int64
	if kind == 3 {
		rate = 0
	} else {
		if kind == 2 {
			rate = max(pensionRolloverWithholdRate, requested)
		} else {
			if kind == 0 {
				rate = pensionLumpWithholdRate
			} else {
				if restricted == 1 {
					rate = max(pensionLumpWithholdRate, requested)
				} else {
					rate = requested
				}
			}
		}
	}
	return halfUp(payment*rate, rateScale)
}

// RailroadTier1Employee computes the tier 1 tax withheld from a railroad employee's paycheck. It takes
// the place of Social Security and Medicare and uses the same rates and yearly limit.
//
// Law: IRC 3201(a), 3101(a), (b), 3231(e)(2); 26 CFR 31.3201-2
//
// Arguments:
//   - wages: Covered railroad compensation in this paycheck (cents)
//   - ytdWages: Earlier covered compensation this year including qualifying predecessors and common paymaster disbursements (cents)
//   - year: Year of payment or start of tax year (0 2026, 1 2027)
func RailroadTier1Employee(wages, ytdWages, year int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"RailroadTier1Employee", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"RailroadTier1Employee", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"RailroadTier1Employee", "year", year, 0, 1}
	}
	return railroadTier1Employee(wages, ytdWages, year), nil
}

func railroadTier1Employee(wages, ytdWages, year int64) int64 {
	var base int64
	if year == 0 {
		base = ssWageBase
	} else {
		base = railroadTier1Base2027
	}
	return halfUp(min(wages, max(0, base-ytdWages))*ssRateEmployee+wages*medicareRateEmployee+min(wages, max(0, wages+ytdWages-additionalMedicareWithholdFrom))*additionalMedicareRate, rateScale)
}

// RailroadTier1Employer computes the tier 1 tax a railroad pays on a paycheck: the employer rates of
// Social Security and Medicare, 6.2% up to the yearly limit and 1.45% on all pay.
//
// Law: IRC 3221(a), 3111(a), (b), 3231(e)(2)
//
// Arguments:
//   - wages: Covered railroad compensation in this paycheck (cents)
//   - ytdWages: Earlier covered compensation this year including qualifying predecessors and common paymaster disbursements (cents)
//   - year: Year of payment or start of tax year (0 2026, 1 2027)
func RailroadTier1Employer(wages, ytdWages, year int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"RailroadTier1Employer", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"RailroadTier1Employer", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"RailroadTier1Employer", "year", year, 0, 1}
	}
	return railroadTier1Employer(wages, ytdWages, year), nil
}

func railroadTier1Employer(wages, ytdWages, year int64) int64 {
	var base int64
	if year == 0 {
		base = ssWageBase
	} else {
		base = railroadTier1Base2027
	}
	return halfUp(min(wages, max(0, base-ytdWages))*ssRateEmployer+wages*medicareRateEmployer, rateScale)
}

// RailroadTier2 computes tier 2 tax on railroad compensation up to the annual old-law base.
//
// Law: IRC 3201(b), 3211(b), 3221(b), 3241; 90 FR 53444 (2026), 91 FR 73872 (2027)
//
// Arguments:
//   - wages: Covered railroad compensation in this paycheck (cents)
//   - ytdWages: Earlier covered compensation this year including qualifying predecessors and common paymaster disbursements (cents)
//   - payer: Who pays (0 Employee, 1 Railroad, 2 Employee representative)
//   - year: Year of payment or start of tax year (0 2026, 1 2027)
func RailroadTier2(wages, ytdWages, payer, year int64) (int64, error) {
	if wages < 0 || wages > 10_000_000_000 {
		return 0, &RangeError{"RailroadTier2", "wages", wages, 0, 10_000_000_000}
	}
	if ytdWages < 0 || ytdWages > 1_000_000_000_000 {
		return 0, &RangeError{"RailroadTier2", "ytdWages", ytdWages, 0, 1_000_000_000_000}
	}
	if payer < 0 || payer > 2 {
		return 0, &RangeError{"RailroadTier2", "payer", payer, 0, 2}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"RailroadTier2", "year", year, 0, 1}
	}
	return railroadTier2(wages, ytdWages, payer, year), nil
}

func railroadTier2(wages, ytdWages, payer, year int64) int64 {
	var rate int64
	if payer == 0 {
		rate = railroadTier2Employee
	} else {
		if payer == 1 {
			rate = railroadTier2Employer
		} else {
			rate = railroadTier2Representative
		}
	}
	var base int64
	if year == 0 {
		base = railroadTier2Base
	} else {
		base = railroadBase2027
	}
	return halfUp(min(wages, max(0, base-ytdWages))*rate, rateScale)
}

// HouseholdWagesTaxable computes cash wages subject to Social Security and Medicare once the annual
// household threshold is reached.
//
// Law: IRC 3121(a)(7)(B), (x); IRS Pub. 15 (2026)
//
// Arguments:
//   - cashWages: Cash wages paid to this worker in the year (cents)
//   - year: Year of payment or start of tax year (0 2026, 1 2027)
func HouseholdWagesTaxable(cashWages, year int64) (int64, error) {
	if cashWages < 0 || cashWages > 1_000_000_000_000 {
		return 0, &RangeError{"HouseholdWagesTaxable", "cashWages", cashWages, 0, 1_000_000_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"HouseholdWagesTaxable", "year", year, 0, 1}
	}
	return householdWagesTaxable(cashWages, year), nil
}

func householdWagesTaxable(cashWages, year int64) int64 {
	var threshold int64
	if year == 0 {
		threshold = householdWagesFrom
	} else {
		threshold = householdWagesFrom2027
	}
	if threshold <= cashWages {
		return cashWages
	}
	return 0
}

// HouseholdOwesFuta computes 1 if cash wages to all household workers together reached $1,000 in any
// calendar quarter of this year or last year. Then FUTA tax is due on the first $7,000 of each
// worker's wages this year.
//
// Law: IRC 3306(a)(3); IRS Pub. 15 (2026), sec. 14
//
// Arguments:
//   - highestQuarterThisYear: Highest total of cash wages in one quarter of 2026 (cents)
//   - highestQuarterLastYear: Highest total of cash wages in one quarter of 2025 (cents)
func HouseholdOwesFuta(highestQuarterThisYear, highestQuarterLastYear int64) (int64, error) {
	if highestQuarterThisYear < 0 || highestQuarterThisYear > 1_000_000_000_000 {
		return 0, &RangeError{"HouseholdOwesFuta", "highestQuarterThisYear", highestQuarterThisYear, 0, 1_000_000_000_000}
	}
	if highestQuarterLastYear < 0 || highestQuarterLastYear > 1_000_000_000_000 {
		return 0, &RangeError{"HouseholdOwesFuta", "highestQuarterLastYear", highestQuarterLastYear, 0, 1_000_000_000_000}
	}
	return householdOwesFuta(highestQuarterThisYear, highestQuarterLastYear), nil
}

func householdOwesFuta(highestQuarterThisYear, highestQuarterLastYear int64) int64 {
	if householdFutaQuarterFrom <= max(highestQuarterThisYear, highestQuarterLastYear) {
		return 1
	}
	return 0
}

// SmallInsuranceCompanyTax computes the corporate tax on all taxable income or, for a qualifying
// electing insurer, investment income only.
//
// Law: IRC 831(a), (b), 11(b); Rev. Proc. 2025-32, sec. 4.37
//
// Arguments:
//   - taxableIncome: Taxable income under the general rule (cents)
//   - investmentIncome: Taxable investment income (cents)
//   - premiums: Greater of total net and total direct written premiums for all companies in the controlled group (more than 50% ownership test) (cents)
//   - elected: Does the election file show an active 831(b) election with a completed diversification schedule for this year? (0 No, 1 Yes)
//   - year: Year of payment or start of tax year (0 2026, 1 2027)
func SmallInsuranceCompanyTax(taxableIncome, investmentIncome, premiums, elected, year int64) (int64, error) {
	if taxableIncome < -1_000_000_000_000 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"SmallInsuranceCompanyTax", "taxableIncome", taxableIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if investmentIncome < -1_000_000_000_000 || investmentIncome > 1_000_000_000_000 {
		return 0, &RangeError{"SmallInsuranceCompanyTax", "investmentIncome", investmentIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	if premiums < 0 || premiums > 1_000_000_000_000 {
		return 0, &RangeError{"SmallInsuranceCompanyTax", "premiums", premiums, 0, 1_000_000_000_000}
	}
	if elected < 0 || elected > 1 {
		return 0, &RangeError{"SmallInsuranceCompanyTax", "elected", elected, 0, 1}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"SmallInsuranceCompanyTax", "year", year, 0, 1}
	}
	return smallInsuranceCompanyTax(taxableIncome, investmentIncome, premiums, elected, year), nil
}

func smallInsuranceCompanyTax(taxableIncome, investmentIncome, premiums, elected, year int64) int64 {
	var limit int64
	if year == 0 {
		limit = smallInsurerPremiumsMost
	} else {
		limit = smallInsurerPremiumsMost2027
	}
	if elected == 1 {
		if premiums <= limit {
			return federalCorporateIncomeTax(investmentIncome)
		}
		return federalCorporateIncomeTax(taxableIncome)
	}
	return federalCorporateIncomeTax(taxableIncome)
}

// ImputedUnderpayment computes what a partnership itself pays when an audit raises its income: the
// highest individual rate (37%) on the net increase, plus or minus changes in credits. No refund if
// the result is negative.
//
// Law: IRC 6225(b)(1), 1(j)(2), 11(b); 26 CFR 301.6225-1(b)
//
// Arguments:
//   - netIncrease: Total of the net positive adjustments, after netting within each group (cents)
//   - creditChange: Net decrease in credits (a net increase in credits is negative) (cents)
func ImputedUnderpayment(netIncrease, creditChange int64) (int64, error) {
	if netIncrease < 0 || netIncrease > 1_000_000_000_000 {
		return 0, &RangeError{"ImputedUnderpayment", "netIncrease", netIncrease, 0, 1_000_000_000_000}
	}
	if creditChange < -1_000_000_000_000 || creditChange > 1_000_000_000_000 {
		return 0, &RangeError{"ImputedUnderpayment", "creditChange", creditChange, -1_000_000_000_000, 1_000_000_000_000}
	}
	return imputedUnderpayment(netIncrease, creditChange), nil
}

func imputedUnderpayment(netIncrease, creditChange int64) int64 {
	return halfUp(max(0, netIncrease*highestIndividualRate+creditChange*rateScale), rateScale)
}

// NetBaseYearIncome computes the part of last year's income of a partnership or S corporation whose
// tax is put off by its fiscal year: the income times deferral months over 12, plus the same share of
// payments to owners that were not made during the deferral months.
//
// Law: IRC 7519(d)(1); 26 CFR 1.7519-1T(b)(5)
//
// Arguments:
//   - netIncome: Base-year net income after adding back guaranteed partner payments, with a floor of zero (cents)
//   - deferralMonths: Months from the start of the fiscal year to December 31 (whole number)
//   - ownerPayments: Payments to owners during the base year that are income to them, such as salary (cents)
//   - ownerPaymentsEarly: The part of them paid during the deferral months (cents)
func NetBaseYearIncome(netIncome, deferralMonths, ownerPayments, ownerPaymentsEarly int64) (int64, error) {
	if netIncome < 0 || netIncome > 1_000_000_000_000 {
		return 0, &RangeError{"NetBaseYearIncome", "netIncome", netIncome, 0, 1_000_000_000_000}
	}
	if deferralMonths < 0 || deferralMonths > 11 {
		return 0, &RangeError{"NetBaseYearIncome", "deferralMonths", deferralMonths, 0, 11}
	}
	if ownerPayments < 0 || ownerPayments > 1_000_000_000_000 {
		return 0, &RangeError{"NetBaseYearIncome", "ownerPayments", ownerPayments, 0, 1_000_000_000_000}
	}
	if ownerPaymentsEarly < 0 || ownerPaymentsEarly > 1_000_000_000_000 {
		return 0, &RangeError{"NetBaseYearIncome", "ownerPaymentsEarly", ownerPaymentsEarly, 0, 1_000_000_000_000}
	}
	return netBaseYearIncome(netIncome, deferralMonths, ownerPayments, ownerPaymentsEarly), nil
}

func netBaseYearIncome(netIncome, deferralMonths, ownerPayments, ownerPaymentsEarly int64) int64 {
	return halfUp(netIncome*deferralMonths+max(0, ownerPayments*deferralMonths-ownerPaymentsEarly*12), 12)
}

// FiscalYearRequiredPayment computes the deposit a partnership or S corporation makes for a section
// 444 election, due May 15: 38% (the highest individual rate plus one point) of the deferred income,
// less what is already on deposit. A negative result is refunded. Nothing until the amount first
// exceeds $500.
//
// Law: IRC 7519(a), (b), (c)(1)
//
// Arguments:
//   - netBaseYearIncome: Result of NetBaseYearIncome (zero in the first year of a new business) (cents)
//   - onDeposit: Earlier payments less earlier refunds (cents)
//   - exceededBefore: Did the required payment exceed $500 in an earlier year? (0 No, 1 Yes)
func FiscalYearRequiredPayment(netBaseYearIncome, onDeposit, exceededBefore int64) (int64, error) {
	if netBaseYearIncome < 0 || netBaseYearIncome > 1_000_000_000_000 {
		return 0, &RangeError{"FiscalYearRequiredPayment", "netBaseYearIncome", netBaseYearIncome, 0, 1_000_000_000_000}
	}
	if onDeposit < 0 || onDeposit > 1_000_000_000_000 {
		return 0, &RangeError{"FiscalYearRequiredPayment", "onDeposit", onDeposit, 0, 1_000_000_000_000}
	}
	if exceededBefore < 0 || exceededBefore > 1 {
		return 0, &RangeError{"FiscalYearRequiredPayment", "exceededBefore", exceededBefore, 0, 1}
	}
	return fiscalYearRequiredPayment(netBaseYearIncome, onDeposit, exceededBefore), nil
}

func fiscalYearRequiredPayment(netBaseYearIncome, onDeposit, exceededBefore int64) int64 {
	amount := halfUp(netBaseYearIncome*(highestIndividualRate+fiscalYearRateAdd), rateScale)
	due := amount - onDeposit
	if exceededBefore == 1 {
		return due
	}
	if due <= fiscalYearPaymentAbove {
		return min(0, due)
	}
	return due
}

// DividendEquivalentAmount computes U.S. business profits after tax, less any growth of the branch's
// net equity (profit left in the business), plus any fall in it (earlier profit taken out), the latter
// up to earlier profits not yet taxed. If earlier years ended in a net loss, a fall in equity adds
// nothing, but the profit of the year itself still counts.
//
// Law: IRC 884(b); 26 CFR 1.884-1(b)
//
// Arguments:
//   - earnings: Effectively connected earnings and profits of the year (cents)
//   - equityStart: U.S. net equity at the end of last year (cents)
//   - equityEnd: U.S. net equity at the end of this year (cents)
//   - accumulated: Earlier effectively connected earnings and profits less the amounts already counted as taken out (negative after net losses) (cents)
//
// Applies only if:
//   - The company did not end all of its U.S. business completely in this year (26 CFR 1.884-2T(a)(1))
//   - The corporation did not transfer part or all of its US assets to a US corporation it controlled in exchange for stock or securities under section 351. (26 CFR 1.884-2T(d)(1)–(3))
//   - The corporate tax return shows no transfer of US assets in a section 381 liquidation or reorganization. (26 CFR 1.884-2T(c)(1)–(2))
//   - The US earnings schedule and related asset and liability figures exclude the special shipping, export, real property stock, insurance and election items listed in section 884(d)(2). (IRC 884)
func DividendEquivalentAmount(earnings, equityStart, equityEnd, accumulated int64) (int64, error) {
	if earnings < -1_000_000_000_000 || earnings > 1_000_000_000_000 {
		return 0, &RangeError{"DividendEquivalentAmount", "earnings", earnings, -1_000_000_000_000, 1_000_000_000_000}
	}
	if equityStart < -1_000_000_000_000 || equityStart > 1_000_000_000_000 {
		return 0, &RangeError{"DividendEquivalentAmount", "equityStart", equityStart, -1_000_000_000_000, 1_000_000_000_000}
	}
	if equityEnd < -1_000_000_000_000 || equityEnd > 1_000_000_000_000 {
		return 0, &RangeError{"DividendEquivalentAmount", "equityEnd", equityEnd, -1_000_000_000_000, 1_000_000_000_000}
	}
	if accumulated < -1_000_000_000_000 || accumulated > 1_000_000_000_000 {
		return 0, &RangeError{"DividendEquivalentAmount", "accumulated", accumulated, -1_000_000_000_000, 1_000_000_000_000}
	}
	return dividendEquivalentAmount(earnings, equityStart, equityEnd, accumulated), nil
}

func dividendEquivalentAmount(earnings, equityStart, equityEnd, accumulated int64) int64 {
	growth := equityEnd - equityStart
	if 0 <= growth {
		return max(0, earnings-growth)
	}
	return max(0, earnings+min(0-growth, max(0, accumulated)))
}

// BranchProfitsTax computes the 30% tax on profit that a foreign company takes out of its continuing
// U.S. branch outside incorporation, liquidation or reorganization, on top of the 21% corporate tax. A
// treaty may set a lower rate.
//
// Law: IRC 884(a), (e)
//
// Arguments:
//   - earnings: Effectively connected earnings and profits of the year (cents)
//   - equityStart: U.S. net equity at the end of last year (cents)
//   - equityEnd: U.S. net equity at the end of this year (cents)
//   - accumulated: Earlier effectively connected earnings and profits less the amounts already counted as taken out (negative after net losses) (cents)
//   - treatyRate: Rate in a treaty the company qualifies for (100,000 if none) (per 100,000: 1% is 1000)
//
// Applies only if:
//   - The company did not end all of its U.S. business completely in this year (26 CFR 1.884-2T(a)(1))
//   - The corporation did not transfer part or all of its US assets to a US corporation it controlled in exchange for stock or securities under section 351. (26 CFR 1.884-2T(d)(1)–(3))
//   - The corporate tax return shows no transfer of US assets in a section 381 liquidation or reorganization. (26 CFR 1.884-2T(c)(1)–(2))
//   - The US earnings schedule and related asset and liability figures exclude the special shipping, export, real property stock, insurance and election items listed in section 884(d)(2). (IRC 884)
func BranchProfitsTax(earnings, equityStart, equityEnd, accumulated, treatyRate int64) (int64, error) {
	if earnings < -1_000_000_000_000 || earnings > 1_000_000_000_000 {
		return 0, &RangeError{"BranchProfitsTax", "earnings", earnings, -1_000_000_000_000, 1_000_000_000_000}
	}
	if equityStart < -1_000_000_000_000 || equityStart > 1_000_000_000_000 {
		return 0, &RangeError{"BranchProfitsTax", "equityStart", equityStart, -1_000_000_000_000, 1_000_000_000_000}
	}
	if equityEnd < -1_000_000_000_000 || equityEnd > 1_000_000_000_000 {
		return 0, &RangeError{"BranchProfitsTax", "equityEnd", equityEnd, -1_000_000_000_000, 1_000_000_000_000}
	}
	if accumulated < -1_000_000_000_000 || accumulated > 1_000_000_000_000 {
		return 0, &RangeError{"BranchProfitsTax", "accumulated", accumulated, -1_000_000_000_000, 1_000_000_000_000}
	}
	if treatyRate < 0 || treatyRate > 100_000 {
		return 0, &RangeError{"BranchProfitsTax", "treatyRate", treatyRate, 0, 100_000}
	}
	return branchProfitsTax(earnings, equityStart, equityEnd, accumulated, treatyRate), nil
}

func branchProfitsTax(earnings, equityStart, equityEnd, accumulated, treatyRate int64) int64 {
	return halfUp(dividendEquivalentAmount(earnings, equityStart, equityEnd, accumulated)*min(treatyRate, branchProfitsRate), rateScale)
}

// ForeignTransportationIncomeTax computes the 4% tax on gross U.S. transportation income.
//
// Law: IRC 887(a)
//
// Arguments:
//   - grossIncome: U.S. source gross transportation income (cents)
func ForeignTransportationIncomeTax(grossIncome int64) (int64, error) {
	if grossIncome < 0 || grossIncome > 1_000_000_000_000 {
		return 0, &RangeError{"ForeignTransportationIncomeTax", "grossIncome", grossIncome, 0, 1_000_000_000_000}
	}
	return foreignTransportationIncomeTax(grossIncome), nil
}

func foreignTransportationIncomeTax(grossIncome int64) int64 {
	return halfUp(grossIncome*foreignTransportRate, rateScale)
}

// ReitDistributionTax computes 4% of the amount by which a real estate investment trust's
// distributions for a year fall short of 85% of its ordinary income, 95% of its capital gains and last
// year's shortfall.
//
// Law: IRC 4981(a), (b)
//
// Arguments:
//   - ordinaryIncome: Ordinary income of the calendar year (cents)
//   - capitalGain: Capital gain before ordinary loss (funds use October 31 or elected year end and adjust post-cutoff items) (cents)
//   - priorShortfall: Last year's income not distributed by the end of last year (cents)
//   - distributed: Current distributions including taxable retained amounts and net estimated-tax election adjustments. For funds, without exempt-interest dividends or section 855 carrybacks (cents)
//   - ordinaryLoss: Net ordinary loss for the year (enter zero ordinary income if a loss) (cents)
//   - priorExcess: Prior distributions above the grossed-up required distribution (cents)
func ReitDistributionTax(ordinaryIncome, capitalGain, priorShortfall, distributed, ordinaryLoss, priorExcess int64) (int64, error) {
	if ordinaryIncome < 0 || ordinaryIncome > 1_000_000_000_000 {
		return 0, &RangeError{"ReitDistributionTax", "ordinaryIncome", ordinaryIncome, 0, 1_000_000_000_000}
	}
	if capitalGain < 0 || capitalGain > 1_000_000_000_000 {
		return 0, &RangeError{"ReitDistributionTax", "capitalGain", capitalGain, 0, 1_000_000_000_000}
	}
	if priorShortfall < 0 || priorShortfall > 1_000_000_000_000 {
		return 0, &RangeError{"ReitDistributionTax", "priorShortfall", priorShortfall, 0, 1_000_000_000_000}
	}
	if distributed < 0 || distributed > 1_000_000_000_000 {
		return 0, &RangeError{"ReitDistributionTax", "distributed", distributed, 0, 1_000_000_000_000}
	}
	if ordinaryLoss < 0 || ordinaryLoss > 1_000_000_000_000 {
		return 0, &RangeError{"ReitDistributionTax", "ordinaryLoss", ordinaryLoss, 0, 1_000_000_000_000}
	}
	if priorExcess < 0 || priorExcess > 1_000_000_000_000 {
		return 0, &RangeError{"ReitDistributionTax", "priorExcess", priorExcess, 0, 1_000_000_000_000}
	}
	return reitDistributionTax(ordinaryIncome, capitalGain, priorShortfall, distributed, ordinaryLoss, priorExcess), nil
}

func reitDistributionTax(ordinaryIncome, capitalGain, priorShortfall, distributed, ordinaryLoss, priorExcess int64) int64 {
	return halfUp(max(0, ordinaryIncome*reitOrdinaryShare+max(0, capitalGain-ordinaryLoss)*reitGainShare+priorShortfall*rateScale-(distributed+priorExcess)*rateScale), rateScale*max(1, rateScale/reitShortfallRate))
}

// FundDistributionTax computes 4% of the amount by which a mutual fund's distributions for a year fall
// short of 98% of its ordinary income, 98.2% of its capital gains and last year's shortfall.
//
// Law: IRC 4982(a), (b)
//
// Arguments:
//   - ordinaryIncome: Ordinary income of the calendar year (cents)
//   - capitalGain: Capital gain before ordinary loss (funds use October 31 or elected year end and adjust post-cutoff items) (cents)
//   - priorShortfall: Last year's income not distributed by the end of last year (cents)
//   - distributed: Current distributions including taxable retained amounts and net estimated-tax election adjustments. For funds, without exempt-interest dividends or section 855 carrybacks (cents)
//   - ordinaryLoss: Net ordinary loss for the year (enter zero ordinary income if a loss) (cents)
//   - priorExcess: Prior distributions above the grossed-up required distribution (cents)
//   - netCapitalGain: Section 1222(11) net capital gain for the same gain period, the minimum after ordinary losses (cents)
func FundDistributionTax(ordinaryIncome, capitalGain, priorShortfall, distributed, ordinaryLoss, priorExcess, netCapitalGain int64) (int64, error) {
	if ordinaryIncome < 0 || ordinaryIncome > 1_000_000_000_000 {
		return 0, &RangeError{"FundDistributionTax", "ordinaryIncome", ordinaryIncome, 0, 1_000_000_000_000}
	}
	if capitalGain < 0 || capitalGain > 1_000_000_000_000 {
		return 0, &RangeError{"FundDistributionTax", "capitalGain", capitalGain, 0, 1_000_000_000_000}
	}
	if priorShortfall < 0 || priorShortfall > 1_000_000_000_000 {
		return 0, &RangeError{"FundDistributionTax", "priorShortfall", priorShortfall, 0, 1_000_000_000_000}
	}
	if distributed < 0 || distributed > 1_000_000_000_000 {
		return 0, &RangeError{"FundDistributionTax", "distributed", distributed, 0, 1_000_000_000_000}
	}
	if ordinaryLoss < 0 || ordinaryLoss > 1_000_000_000_000 {
		return 0, &RangeError{"FundDistributionTax", "ordinaryLoss", ordinaryLoss, 0, 1_000_000_000_000}
	}
	if priorExcess < 0 || priorExcess > 1_000_000_000_000 {
		return 0, &RangeError{"FundDistributionTax", "priorExcess", priorExcess, 0, 1_000_000_000_000}
	}
	if netCapitalGain < 0 || netCapitalGain > 1_000_000_000_000 {
		return 0, &RangeError{"FundDistributionTax", "netCapitalGain", netCapitalGain, 0, 1_000_000_000_000}
	}
	return fundDistributionTax(ordinaryIncome, capitalGain, priorShortfall, distributed, ordinaryLoss, priorExcess, netCapitalGain), nil
}

func fundDistributionTax(ordinaryIncome, capitalGain, priorShortfall, distributed, ordinaryLoss, priorExcess, netCapitalGain int64) int64 {
	return halfUp(max(0, ordinaryIncome*fundOrdinaryShare+max(netCapitalGain, capitalGain-ordinaryLoss)*fundGainShare+priorShortfall*rateScale-(distributed+priorExcess)*rateScale), rateScale*max(1, rateScale/fundShortfallRate))
}

// ImportedSubstanceFallbackTax computes 10% of the customs value of an imported chemical substance
// when the importer cannot show which taxed chemicals went into it and the IRS has set no rate. With
// that information the tax is the tax on those chemicals (see SuperfundChemicalTax).
//
// Law: IRC 4671(b)(2); IRS Instructions for Form 6627
//
// Arguments:
//   - entryValue: Appraised value at entry (cents)
func ImportedSubstanceFallbackTax(entryValue int64) (int64, error) {
	if entryValue < 0 || entryValue > 1_000_000_000_000 {
		return 0, &RangeError{"ImportedSubstanceFallbackTax", "entryValue", entryValue, 0, 1_000_000_000_000}
	}
	return importedSubstanceFallbackTax(entryValue), nil
}

func importedSubstanceFallbackTax(entryValue int64) int64 {
	return halfUp(entryValue*importedSubstanceFallbackRate, rateScale)
}

// ForeignProcurementTax computes 2% withholding on the prepared share of a federal procurement
// payment.
//
// Law: IRC 5000C(a)
//
// Arguments:
//   - payment: Payment share from the agency worksheet after applying the Section 5000C Certificate ratio or identified contract lines (cents)
func ForeignProcurementTax(payment int64) (int64, error) {
	if payment < 0 || payment > 1_000_000_000_000 {
		return 0, &RangeError{"ForeignProcurementTax", "payment", payment, 0, 1_000_000_000_000}
	}
	return foreignProcurementTax(payment), nil
}

func foreignProcurementTax(payment int64) int64 {
	return halfUp(payment*foreignProcurementRate, rateScale)
}

// MerchandiseProcessingFee computes the fee for a formal customs entry (in general, goods worth more
// than $2,500): 0.3464% of the customs value, at least $33.58 and at most $651.50 (from October 2026:
// $34.58 and $670.86), plus a surcharge for a paper entry. Customs duty is separate and not computed
// here.
//
// Law: 19 U.S.C. 58c; 19 CFR 24.23(b)(1); CBP Dec. 25-10 and 26-14
//
// Arguments:
//   - customsValue: Customs value of nonexempt goods only (cents)
//   - fiscalYear: Date of entry (0 October 2025 to September 2026, 1 October 2026 to September 2027)
//   - manual: Is the entry on paper? (0 No, 1 Yes)
//   - exempt: Is the entire entry exempt under USMCA, another preference, section 1321 or a mail exception (excluding formally entered inbound EMS)? (0 No, 1 Yes)
func MerchandiseProcessingFee(customsValue, fiscalYear, manual, exempt int64) (int64, error) {
	if customsValue < 0 || customsValue > 1_000_000_000_000 {
		return 0, &RangeError{"MerchandiseProcessingFee", "customsValue", customsValue, 0, 1_000_000_000_000}
	}
	if fiscalYear < 0 || fiscalYear > 1 {
		return 0, &RangeError{"MerchandiseProcessingFee", "fiscalYear", fiscalYear, 0, 1}
	}
	if manual < 0 || manual > 1 {
		return 0, &RangeError{"MerchandiseProcessingFee", "manual", manual, 0, 1}
	}
	if exempt < 0 || exempt > 1 {
		return 0, &RangeError{"MerchandiseProcessingFee", "exempt", exempt, 0, 1}
	}
	return merchandiseProcessingFee(customsValue, fiscalYear, manual, exempt), nil
}

func merchandiseProcessingFee(customsValue, fiscalYear, manual, exempt int64) int64 {
	if exempt == 1 {
		return 0
	}
	var least int64
	if fiscalYear == 0 {
		least = customsProcessingLeast2026
	} else {
		least = customsProcessingLeast2027
	}
	var most int64
	if fiscalYear == 0 {
		most = customsProcessingMost2026
	} else {
		most = customsProcessingMost2027
	}
	var surcharge int64
	if manual == 1 {
		if fiscalYear == 0 {
			surcharge = customsManualSurcharge2026
		} else {
			surcharge = customsManualSurcharge2027
		}
	} else {
		surcharge = 0
	}
	return min(most, max(least, halfUp(customsValue*customsProcessingPer100, hundredDollars*microsPerCent))) + surcharge
}

// InformalEntryFee computes the flat fee for an informal customs entry (in general, goods worth up to
// $2,500): $2.69 electronic, $8.06 on paper, $12.09 when a customs officer prepares it (from October
// 2026: $2.77, $8.30 and $12.45).
//
// Law: 19 U.S.C. 58c; 19 CFR 24.23(b)(2); CBP Dec. 25-10 and 26-14
//
// Arguments:
//   - fiscalYear: Date of entry (0 October 2025 to September 2026, 1 October 2026 to September 2027)
//   - how: How the entry is made (0 Electronic, 1 On paper, 2 Prepared by customs staff)
//   - exempt: Is the entire entry exempt under USMCA, another preference, section 1321 or a mail exception (excluding formally entered inbound EMS)? (0 No, 1 Yes)
func InformalEntryFee(fiscalYear, how, exempt int64) (int64, error) {
	if fiscalYear < 0 || fiscalYear > 1 {
		return 0, &RangeError{"InformalEntryFee", "fiscalYear", fiscalYear, 0, 1}
	}
	if how < 0 || how > 2 {
		return 0, &RangeError{"InformalEntryFee", "how", how, 0, 2}
	}
	if exempt < 0 || exempt > 1 {
		return 0, &RangeError{"InformalEntryFee", "exempt", exempt, 0, 1}
	}
	return informalEntryFee(fiscalYear, how, exempt), nil
}

func informalEntryFee(fiscalYear, how, exempt int64) int64 {
	if exempt == 1 {
		return 0
	}
	if fiscalYear == 0 {
		if how == 0 {
			return customsInformalAutomated2026
		}
		if how == 1 {
			return customsInformalManual2026
		}
		return customsInformalByCbp2026
	}
	if how == 0 {
		return customsInformalAutomated2027
	}
	if how == 1 {
		return customsInformalManual2027
	}
	return customsInformalByCbp2027
}

// SmallEmployerHealthCredit computes the small employer health insurance credit after workforce and
// wage reductions, net premium limits and any payroll tax cap.
//
// Law: IRC 45R(b), (c), (d); Rev. Proc. 2025-32
//
// Arguments:
//   - premiumsPaid: Employer premiums before state help, excluding employee salary reductions (cents)
//   - premiumLimit: The same premiums at the average small-group price of the area (cents)
//   - fullTimeEmployees: Full-time equivalent employees, rounded down, without owners and family (whole number)
//   - averageWageThousands: Average yearly wages, in whole thousands of dollars, rounded down (whole number)
//   - taxExempt: Is the employer tax-exempt? (0 No, 1 Yes)
//   - year: Year of payment or start of tax year (0 2026, 1 2027)
//   - netPremiums: Employer premiums net of state credits and subsidies (cents)
//   - payrollTaxes: For exempt employers, federal income tax withheld and both Medicare shares in the calendar year the tax year starts (cents)
func SmallEmployerHealthCredit(premiumsPaid, premiumLimit, fullTimeEmployees, averageWageThousands, taxExempt, year, netPremiums, payrollTaxes int64) (int64, error) {
	if premiumsPaid < 0 || premiumsPaid > 1_000_000_000 {
		return 0, &RangeError{"SmallEmployerHealthCredit", "premiumsPaid", premiumsPaid, 0, 1_000_000_000}
	}
	if premiumLimit < 0 || premiumLimit > 1_000_000_000 {
		return 0, &RangeError{"SmallEmployerHealthCredit", "premiumLimit", premiumLimit, 0, 1_000_000_000}
	}
	if fullTimeEmployees < 0 || fullTimeEmployees > 5_000_000 {
		return 0, &RangeError{"SmallEmployerHealthCredit", "fullTimeEmployees", fullTimeEmployees, 0, 5_000_000}
	}
	if averageWageThousands < 0 || averageWageThousands > 100_000 {
		return 0, &RangeError{"SmallEmployerHealthCredit", "averageWageThousands", averageWageThousands, 0, 100_000}
	}
	if taxExempt < 0 || taxExempt > 1 {
		return 0, &RangeError{"SmallEmployerHealthCredit", "taxExempt", taxExempt, 0, 1}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"SmallEmployerHealthCredit", "year", year, 0, 1}
	}
	if netPremiums < 0 || netPremiums > 1_000_000_000_000 {
		return 0, &RangeError{"SmallEmployerHealthCredit", "netPremiums", netPremiums, 0, 1_000_000_000_000}
	}
	if payrollTaxes < 0 || payrollTaxes > 1_000_000_000_000 {
		return 0, &RangeError{"SmallEmployerHealthCredit", "payrollTaxes", payrollTaxes, 0, 1_000_000_000_000}
	}
	return smallEmployerHealthCredit(premiumsPaid, premiumLimit, fullTimeEmployees, averageWageThousands, taxExempt, year, netPremiums, payrollTaxes), nil
}

func smallEmployerHealthCredit(premiumsPaid, premiumLimit, fullTimeEmployees, averageWageThousands, taxExempt, year, netPremiums, payrollTaxes int64) int64 {
	var rate int64
	if taxExempt == 1 {
		rate = smallHealthCreditRateExempt
	} else {
		rate = smallHealthCreditRate
	}
	var gross int64
	if year == 0 {
		wage := averageWageThousands * 10
		left := max(0, smallHealthCreditSpan*(smallHealthCreditWage/hundredDollars)-max(0, fullTimeEmployees-smallHealthCreditFullUpTo)*(smallHealthCreditWage/hundredDollars)-smallHealthCreditSpan*max(0, wage-smallHealthCreditWage/hundredDollars))
		credit := halfUp(min(premiumsPaid, premiumLimit)*rate*left, rateScale*(smallHealthCreditSpan*max(1, smallHealthCreditWage/hundredDollars)))
		if fullTimeEmployees <= smallHealthCreditMostEmployees {
			if wage <= smallHealthCreditWage/hundredDollars*2 {
				gross = credit
			} else {
				gross = 0
			}
		} else {
			gross = 0
		}
	} else {
		remaining := max(0, smallHealthCreditSpan*(smallHealthCreditWage2027/4)-max(0, fullTimeEmployees-smallHealthCreditFullUpTo)*(smallHealthCreditWage2027/4)-smallHealthCreditSpan*max(0, averageWageThousands*25_000-smallHealthCreditWage2027/4))
		gross = halfUp(min(premiumsPaid, premiumLimit)*(rate/5_000)*remaining, max(1, rateScale/5_000)*(smallHealthCreditSpan*max(1, smallHealthCreditWage2027/4)))
	}
	var cap int64
	if taxExempt == 1 {
		cap = min(netPremiums, payrollTaxes)
	} else {
		cap = netPremiums
	}
	return min(gross, cap)
}

// PensionStartupCredit computes the annual plan startup credit in the first three credit years. The
// first credit year can precede the plan. Growth relief requires an earlier year with the plan in
// place.
//
// Law: IRC 45E(a), (b), (c), (e)(4), Notice 2024-2 B-4 and footnote 1
//
// Arguments:
//   - startupCosts: Ordinary costs to set up and run the plan this year (cents)
//   - employees: Employees paid at least $5,000 last year (whole number)
//   - eligibleLowerPaid: Employees who may join the plan and are not highly compensated (whole number)
//   - initial: Employees paid at least $5,000 in the year before the first startup credit year (whole number)
//   - transaction: Did an acquisition, disposition or similar transaction cause the payroll count to cross the 50 or 100 employee threshold? (0 No, 1 Yes)
//   - maintained: Before this claim year, did the employer establish and keep the plan for at least one year? (0 No, 1 Yes)
//   - prior: Lowest count paid at least $5,000 in the year preceding any earlier year with this plan in place during the credit period. Enter zero if there was no such year. (whole number)
func PensionStartupCredit(startupCosts, employees, eligibleLowerPaid, initial, transaction, maintained, prior int64) (int64, error) {
	if startupCosts < 0 || startupCosts > 1_000_000_000_000 {
		return 0, &RangeError{"PensionStartupCredit", "startupCosts", startupCosts, 0, 1_000_000_000_000}
	}
	if employees < 0 || employees > 5_000_000 {
		return 0, &RangeError{"PensionStartupCredit", "employees", employees, 0, 5_000_000}
	}
	if eligibleLowerPaid < 0 || eligibleLowerPaid > 5_000_000 {
		return 0, &RangeError{"PensionStartupCredit", "eligibleLowerPaid", eligibleLowerPaid, 0, 5_000_000}
	}
	if initial < 0 || initial > 5_000_000 {
		return 0, &RangeError{"PensionStartupCredit", "initial", initial, 0, 5_000_000}
	}
	if transaction < 0 || transaction > 1 {
		return 0, &RangeError{"PensionStartupCredit", "transaction", transaction, 0, 1}
	}
	if maintained < 0 || maintained > 1 {
		return 0, &RangeError{"PensionStartupCredit", "maintained", maintained, 0, 1}
	}
	if prior < 0 || prior > 5_000_000 {
		return 0, &RangeError{"PensionStartupCredit", "prior", prior, 0, 5_000_000}
	}
	return pensionStartupCredit(startupCosts, employees, eligibleLowerPaid, initial, transaction, maintained, prior), nil
}

func pensionStartupCredit(startupCosts, employees, eligibleLowerPaid, initial, transaction, maintained, prior int64) int64 {
	var afterGrace int64
	if transaction == 1 {
		afterGrace = employees
	} else {
		if maintained == 1 {
			afterGrace = min(employees, prior)
		} else {
			afterGrace = employees
		}
	}
	size := max(initial, afterGrace)
	if eligibleLowerPaid == 0 {
		return 0
	}
	var rate int64
	if size <= planStartupSmallEmployees {
		rate = planStartupCreditRateSmall
	} else {
		if size <= planStartupMostEmployees {
			rate = planStartupCreditRate
		} else {
			rate = 0
		}
	}
	return min(halfUp(startupCosts*rate, rateScale), max(planStartupCreditFloor, min(eligibleLowerPaid*planStartupCreditPerEmployee, planStartupCreditMost)))
}

// PensionContributionCredit computes the credit on one employee’s contributions. More than 100
// employees paid at least $5,000 before the first plan year rule out the credit. Apply the annual
// percentage, cap at $1,000, then reduce for headcount.
//
// Law: IRC 45E(f), Form 8881 lines 6a–6g, Notice 2024-2 B-2, B-3 and B-7
//
// Arguments:
//   - contribution: Employer contributions deductible for this employee for this tax year under section 404(a), before the credit adjustment and excluding elective deferrals (cents)
//   - planYear: Tax year of the plan, counting from 1 in the year it became effective for this employer (whole number)
//   - employees: All employees during the preceding tax year (Form 8881 line 6a). The $5,000 test concerns employer eligibility (whole number)
//   - wages: Employee’s section 3121(a) wages for the tax year (cents)
//   - initial: Employees paid at least $5,000 in the year before the first plan year (whole number)
func PensionContributionCredit(contribution, planYear, employees, wages, initial int64) (int64, error) {
	if contribution < 0 || contribution > 1_000_000_000_000 {
		return 0, &RangeError{"PensionContributionCredit", "contribution", contribution, 0, 1_000_000_000_000}
	}
	if planYear < 1 || planYear > 100 {
		return 0, &RangeError{"PensionContributionCredit", "planYear", planYear, 1, 100}
	}
	if employees < 0 || employees > 5_000_000 {
		return 0, &RangeError{"PensionContributionCredit", "employees", employees, 0, 5_000_000}
	}
	if wages < 0 || wages > 1_000_000_000_000 {
		return 0, &RangeError{"PensionContributionCredit", "wages", wages, 0, 1_000_000_000_000}
	}
	if initial < 0 || initial > 5_000_000 {
		return 0, &RangeError{"PensionContributionCredit", "initial", initial, 0, 5_000_000}
	}
	return pensionContributionCredit(contribution, planYear, employees, wages, initial), nil
}

func pensionContributionCredit(contribution, planYear, employees, wages, initial int64) int64 {
	if initial <= planStartupMostEmployees {
		if wages <= planContributionWageLimit {
			var share int64
			if planYear <= 2 {
				share = planContributionShareFirst
			} else {
				if planYear == 3 {
					share = planContributionShareYear3
				} else {
					if planYear == 4 {
						share = planContributionShareYear4
					} else {
						if planYear == 5 {
							share = planContributionShareYear5
						} else {
							share = 0
						}
					}
				}
			}
			capped := min(contribution*(share/1_000), planContributionMostPerEmployee*100)
			left := max(0, 100-max(0, employees-planContributionReductionAbove)*(planContributionCutPerEmployee/1_000))
			return halfUp(capped*left, 10_000)
		}
		return 0
	}
	return 0
}

// PaidLeaveCredit computes the elected wage or insurance premium credit for paid family and medical
// leave.
//
// Law: IRC 45S(a), (b), (c)(1)(B)
//
// Arguments:
//   - leaveWages: Wages paid during leave, or premiums if elected (cents)
//   - payPercent: Leave pay as a percent of normal wages, whole points (whole number)
//   - normalPay: Normal hourly wage times qualifying leave hours for this employee (cents)
//   - premium: Did the employer elect premiums instead of wages? (0 No, 1 Yes)
func PaidLeaveCredit(leaveWages, payPercent, normalPay, premium int64) (int64, error) {
	if leaveWages < 0 || leaveWages > 1_000_000_000_000 {
		return 0, &RangeError{"PaidLeaveCredit", "leaveWages", leaveWages, 0, 1_000_000_000_000}
	}
	if payPercent < 0 || payPercent > 1_000 {
		return 0, &RangeError{"PaidLeaveCredit", "payPercent", payPercent, 0, 1_000}
	}
	if normalPay < 0 || normalPay > 1_000_000_000_000 {
		return 0, &RangeError{"PaidLeaveCredit", "normalPay", normalPay, 0, 1_000_000_000_000}
	}
	if premium < 0 || premium > 1 {
		return 0, &RangeError{"PaidLeaveCredit", "premium", premium, 0, 1}
	}
	return paidLeaveCredit(leaveWages, payPercent, normalPay, premium), nil
}

func paidLeaveCredit(leaveWages, payPercent, normalPay, premium int64) int64 {
	var rate int64
	if paidLeaveLeastPercent <= payPercent {
		rate = min(paidLeaveCreditRate+(payPercent-paidLeaveLeastPercent)*paidLeaveCreditStep, paidLeaveCreditRateMost)
	} else {
		rate = 0
	}
	var base int64
	if premium == 1 {
		base = leaveWages
	} else {
		base = min(leaveWages, normalPay)
	}
	return halfUp(base*rate, rateScale)
}

// ChildCareCredit computes the employer credit for eligible child care and referral expenses, subject
// to the annual group cap.
//
// Law: IRC 45F(a)–(c), 448(c), Rev. Proc. 2025-32 and 2026-35
//
// Arguments:
//   - careCosts: Child care facility costs and payments to a licensed provider (cents)
//   - referralCosts: Costs of resource and referral services (cents)
//   - averageReceipts: Average annual gross receipts of the group over the preceding five tax years under section 45F(c)(4) (cents)
//   - year: Year of payment or start of tax year (0 2026, 1 2027)
func ChildCareCredit(careCosts, referralCosts, averageReceipts, year int64) (int64, error) {
	if careCosts < 0 || careCosts > 1_000_000_000_000 {
		return 0, &RangeError{"ChildCareCredit", "careCosts", careCosts, 0, 1_000_000_000_000}
	}
	if referralCosts < 0 || referralCosts > 1_000_000_000_000 {
		return 0, &RangeError{"ChildCareCredit", "referralCosts", referralCosts, 0, 1_000_000_000_000}
	}
	if averageReceipts < 0 || averageReceipts > 1_000_000_000_000 {
		return 0, &RangeError{"ChildCareCredit", "averageReceipts", averageReceipts, 0, 1_000_000_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"ChildCareCredit", "year", year, 0, 1}
	}
	return childCareCredit(careCosts, referralCosts, averageReceipts, year), nil
}

func childCareCredit(careCosts, referralCosts, averageReceipts, year int64) int64 {
	var threshold int64
	if year == 0 {
		threshold = childCareReceipts2026
	} else {
		threshold = childCareReceipts2027
	}
	var rate int64
	if averageReceipts <= threshold {
		rate = childCareCreditRateSmall
	} else {
		rate = childCareCreditRate
	}
	var most int64
	if year == 0 {
		if averageReceipts <= threshold {
			most = childCareCreditMostSmall
		} else {
			most = childCareCreditMost
		}
	} else {
		if averageReceipts <= threshold {
			most = childCareSmallLimit2027
		} else {
			most = childCareLimit2027
		}
	}
	return min(halfUp(careCosts*rate+referralCosts*childCareReferralRate, rateScale), most)
}

// MilitaryDifferentialPayCredit computes the military differential wage credit for one employee.
//
// Law: IRC 45P(a), (b)(1)
//
// Arguments:
//   - differentialPay: Differential wage payments to this employee in the year (cents)
func MilitaryDifferentialPayCredit(differentialPay int64) (int64, error) {
	if differentialPay < 0 || differentialPay > 1_000_000_000_000 {
		return 0, &RangeError{"MilitaryDifferentialPayCredit", "differentialPay", differentialPay, 0, 1_000_000_000_000}
	}
	return militaryDifferentialPayCredit(differentialPay), nil
}

func militaryDifferentialPayCredit(differentialPay int64) int64 {
	return halfUp(min(differentialPay, militaryPayCreditWages)*militaryPayCreditRate, rateScale)
}

// ResearchCredit computes 20% of research expenses above a base amount: the company's fixed-base
// percentage (3% for the first five years of a newer company) times its average receipts of the last
// four years, but at least half of this year's research expenses. Before the reduction that some
// companies elect under section 280C(c).
//
// Law: IRC 41(a)(1), (c)(1), (c)(2)
//
// Arguments:
//   - researchExpenses: Qualified research expenses this year (cents)
//   - fixedBase: Prepared research credit worksheet fixed-base percentage under section 41(c)(3), at most 16% (per 100,000: 1% is 1000)
//   - averageReceipts: Average gross receipts of the last four years (cents)
func ResearchCredit(researchExpenses, fixedBase, averageReceipts int64) (int64, error) {
	if researchExpenses < 0 || researchExpenses > 1_000_000_000_000 {
		return 0, &RangeError{"ResearchCredit", "researchExpenses", researchExpenses, 0, 1_000_000_000_000}
	}
	if fixedBase < 0 || fixedBase > 16_000 {
		return 0, &RangeError{"ResearchCredit", "fixedBase", fixedBase, 0, 16_000}
	}
	if averageReceipts < 0 || averageReceipts > 1_000_000_000_000 {
		return 0, &RangeError{"ResearchCredit", "averageReceipts", averageReceipts, 0, 1_000_000_000_000}
	}
	return researchCredit(researchExpenses, fixedBase, averageReceipts), nil
}

func researchCredit(researchExpenses, fixedBase, averageReceipts int64) int64 {
	return halfUp(max(0, researchExpenses*rateScale-max(averageReceipts*fixedBase, researchExpenses*researchBaseLeast)), rateScale*max(1, rateScale/researchCreditRate))
}

// ResearchCreditSimplified computes 14% of research expenses above half of their average over the last
// three years, or 6% of this year's expenses if any of those three years had none. Before the
// reduction that some companies elect under section 280C(c).
//
// Law: IRC 41(c)(4)
//
// Arguments:
//   - researchExpenses: Qualified research expenses this year (cents)
//   - oneYearAgo: Qualified research expenses last year (cents)
//   - twoYearsAgo: Two years ago (cents)
//   - threeYearsAgo: Three years ago (cents)
func ResearchCreditSimplified(researchExpenses, oneYearAgo, twoYearsAgo, threeYearsAgo int64) (int64, error) {
	if researchExpenses < 0 || researchExpenses > 1_000_000_000_000 {
		return 0, &RangeError{"ResearchCreditSimplified", "researchExpenses", researchExpenses, 0, 1_000_000_000_000}
	}
	if oneYearAgo < 0 || oneYearAgo > 1_000_000_000_000 {
		return 0, &RangeError{"ResearchCreditSimplified", "oneYearAgo", oneYearAgo, 0, 1_000_000_000_000}
	}
	if twoYearsAgo < 0 || twoYearsAgo > 1_000_000_000_000 {
		return 0, &RangeError{"ResearchCreditSimplified", "twoYearsAgo", twoYearsAgo, 0, 1_000_000_000_000}
	}
	if threeYearsAgo < 0 || threeYearsAgo > 1_000_000_000_000 {
		return 0, &RangeError{"ResearchCreditSimplified", "threeYearsAgo", threeYearsAgo, 0, 1_000_000_000_000}
	}
	return researchCreditSimplified(researchExpenses, oneYearAgo, twoYearsAgo, threeYearsAgo), nil
}

func researchCreditSimplified(researchExpenses, oneYearAgo, twoYearsAgo, threeYearsAgo int64) int64 {
	smallest := min(oneYearAgo, min(twoYearsAgo, threeYearsAgo))
	simplified := halfUp(max(0, researchExpenses*(3*max(1, rateScale/researchSimplifiedBase))-(oneYearAgo+twoYearsAgo+threeYearsAgo))*researchSimplifiedRate, 3*max(1, rateScale/researchSimplifiedBase)*rateScale)
	if smallest <= 0 {
		return halfUp(researchExpenses*researchNewcomerRate, rateScale)
	}
	return simplified
}

// CharitableDeductionAfterFloor computes the current-year itemized gift amount above the floor before
// other limits and carryovers from 2026: only what exceeds half a percent of adjusted gross income.
// Gifts made by a partnership or S corporation count at the owner's level.
//
// Law: IRC 170(b)(1)(H), (I)
//
// Arguments:
//   - gifts: Charitable gifts within the percentage limits (cents)
//   - contributionBase: Adjusted gross income without any loss carryback (cents)
func CharitableDeductionAfterFloor(gifts, contributionBase int64) (int64, error) {
	if gifts < 0 || gifts > 1_000_000_000_000 {
		return 0, &RangeError{"CharitableDeductionAfterFloor", "gifts", gifts, 0, 1_000_000_000_000}
	}
	if contributionBase < 0 || contributionBase > 1_000_000_000_000 {
		return 0, &RangeError{"CharitableDeductionAfterFloor", "contributionBase", contributionBase, 0, 1_000_000_000_000}
	}
	return charitableDeductionAfterFloor(gifts, contributionBase), nil
}

func charitableDeductionAfterFloor(gifts, contributionBase int64) int64 {
	return halfUp(max(0, gifts*rateScale-contributionBase*individualGiftFloor), rateScale)
}

// HighwayFuelTax computes the federal tax on gasoline, diesel and kerosene, including the 0.1 cent for
// the leaking tank fund. Owed by the terminal position holder, refiner or importer; a business that
// buys fuel at the pump has already paid it in the price.
//
// Law: IRC 4081(a)(2), 4041(a)(1)(C)(iii), 4041(d)
//
// Arguments:
//   - gallons: Gallons removed, imported or sold (whole number)
//   - fuel: Kind of fuel (0 Gasoline, 1 Diesel or kerosene, 2 Diesel-water emulsion, 3 Dyed or otherwise exempt fuel (tank fund part only), 4 Dyed diesel used in an intercity bus (tank fund part already paid))
func HighwayFuelTax(gallons, fuel int64) (int64, error) {
	if gallons < 0 || gallons > 1_000_000_000_000 {
		return 0, &RangeError{"HighwayFuelTax", "gallons", gallons, 0, 1_000_000_000_000}
	}
	if fuel < 0 || fuel > 4 {
		return 0, &RangeError{"HighwayFuelTax", "fuel", fuel, 0, 4}
	}
	return highwayFuelTax(gallons, fuel), nil
}

func highwayFuelTax(gallons, fuel int64) int64 {
	var unitRate int64
	if fuel == 0 {
		unitRate = fuelGasolineRate + fuelLustRate
	} else {
		if fuel == 1 {
			unitRate = fuelDieselRate + fuelLustRate
		} else {
			if fuel == 2 {
				unitRate = fuelEmulsionRate + fuelLustRate
			} else {
				if fuel == 3 {
					unitRate = fuelLustRate
				} else {
					unitRate = fuelBusRate
				}
			}
		}
	}
	return halfUp(gallons*unitRate, microsPerCent)
}

// AviationFuelTax computes the federal tax on fuel for aircraft. Fuel used in a fractional ownership
// program bears the surtax on top of the noncommercial rate (or the aviation gasoline rate).
//
// Law: IRC 4081(a)(2)(A)(ii), (B), (C); 4043(b)
//
// Arguments:
//   - gallons: Gallons of fuel (whole number)
//   - fuel: Kind of fuel and use (0 Aviation gasoline, 1 Direct tank delivery for noncommercial aviation, 2 Direct tank delivery for a registered commercial airline, 3 Kerosene for a nontaxable aviation use (tank fund part only), 4 Surtax on fuel used in a fractional ownership program, 5 Kerosene not delivered directly into the aircraft tank)
func AviationFuelTax(gallons, fuel int64) (int64, error) {
	if gallons < 0 || gallons > 1_000_000_000_000 {
		return 0, &RangeError{"AviationFuelTax", "gallons", gallons, 0, 1_000_000_000_000}
	}
	if fuel < 0 || fuel > 5 {
		return 0, &RangeError{"AviationFuelTax", "fuel", fuel, 0, 5}
	}
	return aviationFuelTax(gallons, fuel), nil
}

func aviationFuelTax(gallons, fuel int64) int64 {
	var unitRate int64
	if fuel == 0 {
		unitRate = fuelAviationGasolineRate + fuelLustRate
	} else {
		if fuel == 1 {
			unitRate = fuelNoncommercialJetRate + fuelLustRate
		} else {
			if fuel == 2 {
				unitRate = fuelCommercialJetRate + fuelLustRate
			} else {
				if fuel == 3 {
					unitRate = fuelLustRate
				} else {
					if fuel == 4 {
						unitRate = fuelFractionalOwnershipSurtax
					} else {
						unitRate = fuelDieselRate + fuelLustRate
					}
				}
			}
		}
	}
	return halfUp(gallons*unitRate, microsPerCent)
}

// AlternativeFuelEquivalents computes gallons, pounds or cubic feet of gas converted to gallon
// equivalents, to the nearest whole equivalent as in the example of the Form 720 instructions.
//
// Law: IRC 4041(a)(2)(C), (D), (a)(3)(D); Instructions for Form 720 (Rev. June 2026)
//
// Arguments:
//   - quantity: Quantity in the unit chosen (whole number)
//   - measure: Fuel and unit of measure (0 LPG in gallons, 1 LPG in pounds, 2 CNG in cubic feet, 3 CNG in pounds, 4 LNG in gallons, 5 LNG in pounds)
func AlternativeFuelEquivalents(quantity, measure int64) (int64, error) {
	if quantity < 0 || quantity > 1_000_000_000_000 {
		return 0, &RangeError{"AlternativeFuelEquivalents", "quantity", quantity, 0, 1_000_000_000_000}
	}
	if measure < 0 || measure > 5 {
		return 0, &RangeError{"AlternativeFuelEquivalents", "measure", measure, 0, 5}
	}
	return alternativeFuelEquivalents(quantity, measure), nil
}

func alternativeFuelEquivalents(quantity, measure int64) int64 {
	var perEquivalent int64
	if measure == 0 {
		perEquivalent = lpgGallonsPerEquivalent
	} else {
		if measure == 1 {
			perEquivalent = lpgPoundsPerEquivalent
		} else {
			if measure == 2 {
				perEquivalent = cngCubicFeetPerEquivalent
			} else {
				if measure == 3 {
					perEquivalent = cngPoundsPerEquivalent
				} else {
					if measure == 4 {
						perEquivalent = lngGallonsPerEquivalent
					} else {
						perEquivalent = lngPoundsPerEquivalent
					}
				}
			}
		}
	}
	return halfUp(quantity*rateScale, perEquivalent)
}

// AlternativeFuelTax computes the federal tax on alternative fuel put into a highway vehicle or
// motorboat. For LPG, CNG and LNG first convert the quantity with AlternativeFuelEquivalents.
//
// Law: IRC 4041(a)(2)–(3), (b), (d), (f)–(g), (m)
//
// Arguments:
//   - equivalents: Gallon equivalents (LPG, CNG, LNG) or gallons (other fuels) (whole number)
//   - fuel: Kind of fuel (0 LPG (propane): gasoline gallon equivalents, 1 Compressed natural gas: gasoline gallon equivalents, 2 Liquefied natural gas: diesel gallon equivalents, 3 P-series fuel or liquefied hydrogen, 4 Coal liquid other than ethanol or methanol or liquid hydrocarbons from biomass, 5 Qualifying natural gas alcohol fuel without ethanol, 6 Qualifying natural gas alcohol fuel containing ethanol)
//   - use: Use on the order or trip log (0 Ordinary road or motorboat use, 1 Farm or off-highway business or other listed customer or use, 2 School or intracity bus with no other listed use (only CNG gets a reduction), 3 Export or vessel in foreign or possession trade)
func AlternativeFuelTax(equivalents, fuel, use int64) (int64, error) {
	if equivalents < 0 || equivalents > 1_000_000_000_000 {
		return 0, &RangeError{"AlternativeFuelTax", "equivalents", equivalents, 0, 1_000_000_000_000}
	}
	if fuel < 0 || fuel > 6 {
		return 0, &RangeError{"AlternativeFuelTax", "fuel", fuel, 0, 6}
	}
	if use < 0 || use > 3 {
		return 0, &RangeError{"AlternativeFuelTax", "use", use, 0, 3}
	}
	return alternativeFuelTax(equivalents, fuel, use), nil
}

func alternativeFuelTax(equivalents, fuel, use int64) int64 {
	var rate int64
	if use == 1 {
		if fuel <= 2 {
			rate = 0
		} else {
			rate = fuelLustRate
		}
	} else {
		if use == 3 {
			rate = 0
		} else {
			if use == 2 {
				if fuel == 1 {
					rate = 0
				} else {
					if fuel == 0 {
						rate = fuelLpgRate
					} else {
						if fuel == 1 {
							rate = fuelCngRate
						} else {
							if fuel == 2 {
								rate = fuelLngRate
							} else {
								if fuel == 3 {
									rate = fuelGasolineRate + fuelLustRate
								} else {
									if fuel == 4 {
										rate = fuelCoalOrBiomassLiquidRate + fuelLustRate
									} else {
										if fuel == 5 {
											rate = naturalMethanolRate + fuelLustRate
										} else {
											rate = naturalEthanolRate + fuelLustRate
										}
									}
								}
							}
						}
					}
				}
			} else {
				if fuel == 0 {
					rate = fuelLpgRate
				} else {
					if fuel == 1 {
						rate = fuelCngRate
					} else {
						if fuel == 2 {
							rate = fuelLngRate
						} else {
							if fuel == 3 {
								rate = fuelGasolineRate + fuelLustRate
							} else {
								if fuel == 4 {
									rate = fuelCoalOrBiomassLiquidRate + fuelLustRate
								} else {
									if fuel == 5 {
										rate = naturalMethanolRate + fuelLustRate
									} else {
										rate = naturalEthanolRate + fuelLustRate
									}
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(equivalents*rate, microsPerCent)
}

// InlandWaterwayFuelTax computes the federal tax on fuel used by commercial cargo vessels on the
// listed inland waterways: 29 cents a gallon, plus 0.1 cent if the tank fund tax was not already paid
// when the fuel left the terminal.
//
// Law: IRC 4042(b)(1)-(3)
//
// Arguments:
//   - gallons: Gallons used on the listed waterways (whole number)
//   - tankFund: Was the 0.1 cent tank fund tax already paid on this fuel? (0 Already paid, 1 Not yet paid (such as residual fuel oil))
func InlandWaterwayFuelTax(gallons, tankFund int64) (int64, error) {
	if gallons < 0 || gallons > 1_000_000_000_000 {
		return 0, &RangeError{"InlandWaterwayFuelTax", "gallons", gallons, 0, 1_000_000_000_000}
	}
	if tankFund < 0 || tankFund > 1 {
		return 0, &RangeError{"InlandWaterwayFuelTax", "tankFund", tankFund, 0, 1}
	}
	return inlandWaterwayFuelTax(gallons, tankFund), nil
}

func inlandWaterwayFuelTax(gallons, tankFund int64) int64 {
	var unitRate int64
	if tankFund == 0 {
		unitRate = fuelInlandWaterwayRate
	} else {
		unitRate = fuelInlandWaterwayRate + fuelInlandWaterwayLustRate
	}
	return halfUp(gallons*unitRate, microsPerCent)
}

// HeavyVehicleAnnualTax computes the use tax for a full July-to-June period on one highway vehicle of
// 55,000 pounds or more, before the logging reduction.
//
// Law: IRC 4481(a); 26 CFR 41.4481-1(c)(1)
//
// Arguments:
//   - weight: Taxable gross weight in pounds: vehicle, usual trailers and maximum usual load (whole number)
func HeavyVehicleAnnualTax(weight int64) (int64, error) {
	if weight < 0 || weight > 1_000_000 {
		return 0, &RangeError{"HeavyVehicleAnnualTax", "weight", weight, 0, 1_000_000}
	}
	return heavyVehicleAnnualTax(weight), nil
}

func heavyVehicleAnnualTax(weight int64) int64 {
	if heavyVehicleFromPounds <= weight {
		if weight <= heavyVehicleTopPounds {
			return heavyVehicleBase + ceilDiv(max(0, weight-heavyVehicleFromPounds), heavyVehicleStepPounds)*heavyVehicleStep
		}
		return heavyVehicleTopTax
	}
	return 0
}

// HeavyVehicleUseTax computes the first-use amount for one vehicle in a July-to-June period, before
// any later increase in weight. If mileage suspension ends, use the original first-use month. A refund
// needs a separate claim.
//
// Law: IRC 4481(a), (c), 4483(d), (e); 26 CFR 41.4481-1(c); Instructions for Form 2290 (Rev. July
// 2026), Tables I and II
//
// Arguments:
//   - weight: Taxable gross weight in pounds: vehicle, usual trailers and maximum usual load (whole number)
//   - months: Months from the month of first use through June: 12 for July, 1 for June (whole number)
//   - logging: Used only to haul logs from the forest and registered for that? (0 No, 1 Yes)
//   - expectedMiles: Expected public highway miles in the period (whole number)
//   - actualMiles: Actual miles to date including earlier owners (whole number)
//   - agricultural: Registered for farm use and used primarily for farming? (0 No, 1 Yes)
//   - suspension: Was mileage suspension claimed? (0 No, 1 Yes)
//   - excludedMonths: Months after qualifying sale, destruction or theft without reuse, plus any sale month covered by the private seller (whole number)
//   - paid: Tax already paid for the remaining taxable months (cents)
func HeavyVehicleUseTax(weight, months, logging, expectedMiles, actualMiles, agricultural, suspension, excludedMonths, paid int64) (int64, error) {
	if weight < 0 || weight > 1_000_000 {
		return 0, &RangeError{"HeavyVehicleUseTax", "weight", weight, 0, 1_000_000}
	}
	if months < 1 || months > 12 {
		return 0, &RangeError{"HeavyVehicleUseTax", "months", months, 1, 12}
	}
	if logging < 0 || logging > 1 {
		return 0, &RangeError{"HeavyVehicleUseTax", "logging", logging, 0, 1}
	}
	if expectedMiles < 0 || expectedMiles > 1_000_000_000 {
		return 0, &RangeError{"HeavyVehicleUseTax", "expectedMiles", expectedMiles, 0, 1_000_000_000}
	}
	if actualMiles < 0 || actualMiles > 1_000_000_000 {
		return 0, &RangeError{"HeavyVehicleUseTax", "actualMiles", actualMiles, 0, 1_000_000_000}
	}
	if agricultural < 0 || agricultural > 1 {
		return 0, &RangeError{"HeavyVehicleUseTax", "agricultural", agricultural, 0, 1}
	}
	if suspension < 0 || suspension > 1 {
		return 0, &RangeError{"HeavyVehicleUseTax", "suspension", suspension, 0, 1}
	}
	if excludedMonths < 0 || excludedMonths > 12 {
		return 0, &RangeError{"HeavyVehicleUseTax", "excludedMonths", excludedMonths, 0, 12}
	}
	if paid < 0 || paid > 1_000_000_000_000 {
		return 0, &RangeError{"HeavyVehicleUseTax", "paid", paid, 0, 1_000_000_000_000}
	}
	return heavyVehicleUseTax(weight, months, logging, expectedMiles, actualMiles, agricultural, suspension, excludedMonths, paid), nil
}

func heavyVehicleUseTax(weight, months, logging, expectedMiles, actualMiles, agricultural, suspension, excludedMonths, paid int64) int64 {
	var monthsDue int64
	if excludedMonths == 0 {
		monthsDue = months
	} else {
		monthsDue = max(0, months-excludedMonths)
	}
	regular := halfUp(heavyVehicleAnnualTax(weight)*monthsDue, 12)
	var tax int64
	if logging == 1 {
		tax = regular * (rateScale - loggingVehicleReduction) / rateScale
	} else {
		tax = regular
	}
	var balance int64
	if paid == 0 {
		balance = tax
	} else {
		balance = max(0, tax-paid)
	}
	var limit int64
	if agricultural == 1 {
		limit = heavyFarmSuspensionMiles
	} else {
		limit = heavySuspensionMiles
	}
	if suspension == 1 {
		if max(expectedMiles, actualMiles) <= limit {
			return 0
		}
		return balance
	}
	return balance
}

// HeavyTruckRetailTax computes the 12% retail tax after any required markup, less eligible tire tax.
//
// Law: IRC 4051(a)(1), (d)
//
// Arguments:
//   - price: Invoice price including parts and preparation before trade-in, without federal excise or separately stated state or local retail tax (cents)
//   - tireTax: Federal tire tax (IRC 4071) already paid on its tires (cents)
//   - markup: Does the 4% manufacturer markup apply to this truck or tractor (exclude trailers and remanufactured vehicles)? (0 No, 1 Yes)
func HeavyTruckRetailTax(price, tireTax, markup int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"HeavyTruckRetailTax", "price", price, 0, 1_000_000_000_000}
	}
	if tireTax < 0 || tireTax > 1_000_000_000_000 {
		return 0, &RangeError{"HeavyTruckRetailTax", "tireTax", tireTax, 0, 1_000_000_000_000}
	}
	if markup < 0 || markup > 1 {
		return 0, &RangeError{"HeavyTruckRetailTax", "markup", markup, 0, 1}
	}
	return heavyTruckRetailTax(price, tireTax, markup), nil
}

func heavyTruckRetailTax(price, tireTax, markup int64) int64 {
	var rate int64
	if markup == 1 {
		rate = heavyTruckSaleRate * (rateScale + truckPresumedMarkup) / rateScale
	} else {
		rate = heavyTruckSaleRate
	}
	return max(0, halfUp(price*rate, rateScale)-tireTax)
}

// HeavyTruckPartsTax computes the 12% tax on parts and accessories, with installation, added to a
// taxable truck or trailer within six months of its first use. Nothing is due up to a total of $1,000;
// above that the whole total is taxed. Replacement parts do not count.
//
// Law: IRC 4051(b)
//
// Arguments:
//   - partsAndLabor: Total price of parts and installation in the six months (cents)
func HeavyTruckPartsTax(partsAndLabor int64) (int64, error) {
	if partsAndLabor < 0 || partsAndLabor > 1_000_000_000_000 {
		return 0, &RangeError{"HeavyTruckPartsTax", "partsAndLabor", partsAndLabor, 0, 1_000_000_000_000}
	}
	return heavyTruckPartsTax(partsAndLabor), nil
}

func heavyTruckPartsTax(partsAndLabor int64) int64 {
	if partsAndLabor <= heavyTruckPartsAllowance {
		return 0
	}
	return halfUp(partsAndLabor*heavyTruckPartsRate, rateScale)
}

// HighwayTireTax computes the manufacturer's or importer's tax on highway tires rated for more than
// 3,500 pounds: 9.45 cents for each 10 pounds of rated load above that, or half for bias ply and most
// super single tires. The sources do not settle partial ten-pound units. We prorate them. At 3,501
// pounds one standard tire costs 1 cent here and zero counting only full units.
//
// Law: IRC 4071(a); Instructions for Form 720, IRS Nos. 108, 109, 113
//
// Arguments:
//   - tires: Number of tires of this rating (whole number)
//   - ratedLoad: Maximum rated load of one tire, in pounds (whole number)
//   - kind: Kind of tire (0 Standard tire or super single for steering, 1 Bias ply or other super single)
func HighwayTireTax(tires, ratedLoad, kind int64) (int64, error) {
	if tires < 0 || tires > 10_000_000 {
		return 0, &RangeError{"HighwayTireTax", "tires", tires, 0, 10_000_000}
	}
	if ratedLoad < 0 || ratedLoad > 100_000 {
		return 0, &RangeError{"HighwayTireTax", "ratedLoad", ratedLoad, 0, 100_000}
	}
	if kind < 0 || kind > 1 {
		return 0, &RangeError{"HighwayTireTax", "kind", kind, 0, 1}
	}
	return highwayTireTax(tires, ratedLoad, kind), nil
}

func highwayTireTax(tires, ratedLoad, kind int64) int64 {
	var unitRate int64
	if kind == 0 {
		unitRate = tireRate
	} else {
		unitRate = tireBiasPlyRate
	}
	return halfUp(tires*max(0, ratedLoad-tireUntaxedPounds)*unitRate, tireStepPounds*microsPerCent)
}

// GasGuzzlerTax computes the manufacturer's or importer's tax on one passenger car whose EPA combined
// fuel economy is below 22.5 miles per gallon. Light trucks, SUVs and cars over 6,000 pounds are not
// covered.
//
// Law: IRC 4064(a); 26 CFR 48.4064-1(b)(6)
//
// Arguments:
//   - mpgTenths: Combined fuel economy in tenths of a mile per gallon (22.5 mpg is 225), as set by the EPA (whole number)
func GasGuzzlerTax(mpgTenths int64) (int64, error) {
	if mpgTenths < 0 || mpgTenths > 10_000 {
		return 0, &RangeError{"GasGuzzlerTax", "mpgTenths", mpgTenths, 0, 10_000}
	}
	return gasGuzzlerTax(mpgTenths), nil
}

func gasGuzzlerTax(mpgTenths int64) int64 {
	if gasGuzzlerFrom1*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax1
	}
	if gasGuzzlerFrom2*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax2
	}
	if gasGuzzlerFrom3*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax3
	}
	if gasGuzzlerFrom4*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax4
	}
	if gasGuzzlerFrom5*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax5
	}
	if gasGuzzlerFrom6*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax6
	}
	if gasGuzzlerFrom7*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax7
	}
	if gasGuzzlerFrom8*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax8
	}
	if gasGuzzlerFrom9*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax9
	}
	if gasGuzzlerFrom10*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax10
	}
	if gasGuzzlerFrom11*10 <= mpgTenths*rateScale {
		return gasGuzzlerTax11
	}
	return gasGuzzlerTaxBelow
}

// AirTicketTax computes 7.5% of the taxable payment plus a charge per passenger per domestic segment
// at the earlier of the payment and segment start years. Group segments by start year and include the
// fare only once.
//
// Law: IRC 4261(a), (b), (e)(4)(C)–(D) and Rev. Procs. 2025-32, 2026-35
//
// Arguments:
//   - fare: Taxable fare or charter price before tax, zero if already counted for this payment (cents)
//   - passengerSegments: Taxable domestic segments beginning in the selected year, counted per passenger (whole number)
//   - paymentYear: Calendar year of payment (0 2026, 1 2027)
//   - segmentYear: Calendar year the domestic segment begins (0 2026, 1 2027)
func AirTicketTax(fare, passengerSegments, paymentYear, segmentYear int64) (int64, error) {
	if fare < 0 || fare > 1_000_000_000_000 {
		return 0, &RangeError{"AirTicketTax", "fare", fare, 0, 1_000_000_000_000}
	}
	if passengerSegments < 0 || passengerSegments > 1_000_000_000 {
		return 0, &RangeError{"AirTicketTax", "passengerSegments", passengerSegments, 0, 1_000_000_000}
	}
	if paymentYear < 0 || paymentYear > 1 {
		return 0, &RangeError{"AirTicketTax", "paymentYear", paymentYear, 0, 1}
	}
	if segmentYear < 0 || segmentYear > 1 {
		return 0, &RangeError{"AirTicketTax", "segmentYear", segmentYear, 0, 1}
	}
	return airTicketTax(fare, passengerSegments, paymentYear, segmentYear), nil
}

func airTicketTax(fare, passengerSegments, paymentYear, segmentYear int64) int64 {
	var segment int64
	if min(paymentYear, segmentYear) == 0 {
		segment = airSegmentTax
	} else {
		segment = airSegmentTax2027
	}
	return halfUp(fare*airTicketRate, rateScale) + passengerSegments*segment
}

// InternationalAirTax computes the facilities tax per passenger for each qualifying arrival or
// departure. This uses the payment year. The domestic segment timing rule does not specify which year
// controls here.
//
// Law: IRC 4261(c), (e)(4) and Rev. Procs. 2025-32, 2026-35
//
// Arguments:
//   - trips: Passengers times taxable arrivals or departures (whole number)
//   - route: Kind of trip (0 International arrival or departure, 1 Departure to or from Alaska or Hawaii)
//   - year: Calendar year of payment (0 2026, 1 2027)
func InternationalAirTax(trips, route, year int64) (int64, error) {
	if trips < 0 || trips > 1_000_000_000 {
		return 0, &RangeError{"InternationalAirTax", "trips", trips, 0, 1_000_000_000}
	}
	if route < 0 || route > 1 {
		return 0, &RangeError{"InternationalAirTax", "route", route, 0, 1}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"InternationalAirTax", "year", year, 0, 1}
	}
	return internationalAirTax(trips, route, year), nil
}

func internationalAirTax(trips, route, year int64) int64 {
	var rate int64
	if year == 0 {
		if route == 0 {
			rate = airInternationalTax
		} else {
			rate = airAlaskaHawaiiTax
		}
	} else {
		if route == 0 {
			rate = airInternationalTax2027
		} else {
			rate = airAlaskaHawaiiTax2027
		}
	}
	return halfUp(trips*rate, microsPerCent)
}

// AirCargoTax computes the 6.25% tax on amounts paid to ship property by air within the United States.
//
// Law: IRC 4271(a)
//
// Arguments:
//   - paid: Amount paid to the air carrier (cents)
func AirCargoTax(paid int64) (int64, error) {
	if paid < 0 || paid > 1_000_000_000_000 {
		return 0, &RangeError{"AirCargoTax", "paid", paid, 0, 1_000_000_000_000}
	}
	return airCargoTax(paid), nil
}

func airCargoTax(paid int64) int64 {
	return halfUp(paid*airCargoRate, rateScale)
}

// LocalTelephoneTax computes the communications excise on one taxable billing group or prepaid card.
//
// Law: IRC 4251
//
// Arguments:
//   - billed: Taxable charges in this billing group or ungrouped item, or prepaid card face value (cents)
func LocalTelephoneTax(billed int64) (int64, error) {
	if billed < 0 || billed > 1_000_000_000_000 {
		return 0, &RangeError{"LocalTelephoneTax", "billed", billed, 0, 1_000_000_000_000}
	}
	return localTelephoneTax(billed), nil
}

func localTelephoneTax(billed int64) int64 {
	return halfUp(billed*localTelephoneRate, rateScale)
}

// IndoorTanningTax computes the 10% tax a salon adds to the price of ultraviolet tanning.
//
// Law: IRC 5000B(a)
//
// Arguments:
//   - paid: Amount paid for tanning, not counting this tax (cents)
func IndoorTanningTax(paid int64) (int64, error) {
	if paid < 0 || paid > 1_000_000_000_000 {
		return 0, &RangeError{"IndoorTanningTax", "paid", paid, 0, 1_000_000_000_000}
	}
	return indoorTanningTax(paid), nil
}

func indoorTanningTax(paid int64) int64 {
	return halfUp(paid*tanningRate, rateScale)
}

// IndoorTanningTaxIncluded computes the tanning tax contained in a price when the salon did not state
// the tax separately: the law then presumes that the price includes it.
//
// Law: IRC 5000B(a); 26 CFR 49.5000B-1(d)(1)(i), (g) Example 1
//
// Arguments:
//   - total: Total charged (cents)
func IndoorTanningTaxIncluded(total int64) (int64, error) {
	if total < 0 || total > 1_000_000_000_000 {
		return 0, &RangeError{"IndoorTanningTaxIncluded", "total", total, 0, 1_000_000_000_000}
	}
	return indoorTanningTaxIncluded(total), nil
}

func indoorTanningTaxIncluded(total int64) int64 {
	return total - min(total, halfUp(total*rateScale, rateScale+tanningRate))
}

// CoalTax computes the producer's tax on coal sold at one price per ton: $1.10 a ton from underground
// mines or 55 cents from surface mines, at most 4.4% of the price. Compute lots with different prices
// per ton separately.
//
// Law: IRC 4121(a), (b)
//
// Arguments:
//   - tons: Tons of 2,000 pounds, in hundredths (in hundredths: 12.5 is 1250)
//   - price: Sales price of this coal at the mine (cents)
//   - mine: Kind of mine (0 Underground, 1 Surface)
func CoalTax(tons, price, mine int64) (int64, error) {
	if tons < 0 || tons > 100_000_000_000 {
		return 0, &RangeError{"CoalTax", "tons", tons, 0, 100_000_000_000}
	}
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"CoalTax", "price", price, 0, 1_000_000_000_000}
	}
	if mine < 0 || mine > 1 {
		return 0, &RangeError{"CoalTax", "mine", mine, 0, 1}
	}
	return coalTax(tons, price, mine), nil
}

func coalTax(tons, price, mine int64) int64 {
	var unitRate int64
	if mine == 0 {
		unitRate = coalUndergroundRate
	} else {
		unitRate = coalSurfaceRate
	}
	return min(halfUp(tons*unitRate, microsPerCentHundredths), halfUp(price*coalPriceCapRate, rateScale))
}

// VaccineTax computes the gross tax before credits, at 75 cents per whole dose for each listed vaccine
// in it (MMR contains three).
//
// Law: IRC 4131(b)
//
// Arguments:
//   - doses: Whole doses sold or used before returns or destruction credits (whole number)
//   - vaccines: Taxable vaccines combined in one dose (whole number)
func VaccineTax(doses, vaccines int64) (int64, error) {
	if doses < 0 || doses > 10_000_000_000 {
		return 0, &RangeError{"VaccineTax", "doses", doses, 0, 10_000_000_000}
	}
	if vaccines < 1 || vaccines > 20 {
		return 0, &RangeError{"VaccineTax", "vaccines", vaccines, 1, 20}
	}
	return vaccineTax(doses, vaccines), nil
}

func vaccineTax(doses, vaccines int64) int64 {
	return doses * vaccines * vaccineTaxPerDose
}

// SuperfundPetroleumTax computes the Superfund tax per barrel of petroleum, including fractional
// barrels.
//
// Law: IRC 4611(a)-(c), 4612(a)(8), (9), (b); Instructions for Form 6627 (Rev. January 2026), Rev.
// Proc. 2026-35, sec. 3.49
//
// Arguments:
//   - barrels: Whole barrels of 42 gallons (whole number)
//   - gallons: Gallons beyond the whole barrels (whole number)
//   - priorTax: Can you establish that section 4611 tax was already imposed on this product? (0 No, 1 Yes)
//   - year: Calendar year of the taxable event (0 2026, 1 2027)
func SuperfundPetroleumTax(barrels, gallons, priorTax, year int64) (int64, error) {
	if barrels < 0 || barrels > 10_000_000_000 {
		return 0, &RangeError{"SuperfundPetroleumTax", "barrels", barrels, 0, 10_000_000_000}
	}
	if gallons < 0 || gallons > 41 {
		return 0, &RangeError{"SuperfundPetroleumTax", "gallons", gallons, 0, 41}
	}
	if priorTax < 0 || priorTax > 1 {
		return 0, &RangeError{"SuperfundPetroleumTax", "priorTax", priorTax, 0, 1}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"SuperfundPetroleumTax", "year", year, 0, 1}
	}
	return superfundPetroleumTax(barrels, gallons, priorTax, year), nil
}

func superfundPetroleumTax(barrels, gallons, priorTax, year int64) int64 {
	if priorTax == 1 {
		return 0
	}
	var rate int64
	if year == 0 {
		rate = petroleumSuperfundRate
	} else {
		rate = petroleumSuperfundRate2027
	}
	return halfUp((barrels*gallonsPerOilBarrel+gallons)*rate, gallonsPerOilBarrel*microsPerCent)
}

// SuperfundChemicalTax computes the manufacturer's or importer's tax on one of the 42 listed
// chemicals, per ton of 2,000 pounds, part tons in proportion.
//
// Law: IRC 4661(b), 4662(a)–(c), (e)
//
// Arguments:
//   - tons: Tons of 2,000 pounds (gases: the equivalent volume), in hundredths (in hundredths: 12.5 is 1250)
//   - chemical: Chemical (0 Acetylene, 1 Benzene, 2 Butane, 3 Butylene, 4 Butadiene, 5 Ethylene, 6 Methane, 7 Naphthalene, 8 Propylene, 9 Toluene, 10 Xylene, 11 Ammonia, 12 Antimony, 13 Antimony trioxide, 14 Arsenic, 15 Arsenic trioxide, 16 Barium sulfide, 17 Bromine, 18 Cadmium, 19 Chlorine, 20 Chromium, 21 Chromite, 22 Potassium dichromate, 23 Sodium dichromate, 24 Cobalt, 25 Cupric sulfate, 26 Cupric oxide, 27 Cuprous oxide, 28 Hydrochloric acid, 29 Hydrogen fluoride, 30 Lead oxide, 31 Mercury, 32 Nickel, 33 Phosphorus, 34 Stannous chloride, 35 Stannic chloride, 36 Zinc chloride, 37 Zinc sulfate, 38 Potassium hydroxide, 39 Sodium hydroxide, 40 Sulfuric acid, 41 Nitric acid)
//   - use: Use or origin in the order, production log or shipping record (choose a listed special case before ordinary sale) (0 Ordinary domestic sale or use, 1 Motor or diesel or aviation or jet fuel or its production, 2 Fertilizer (methane only to make ammonia), 3 Animal feed (methane only to make ammonia), 4 Manufacturer or producer sale for export with proof, 5 US metal recovery from solid waste, 6 Portion derived from coal, 7 Registered inventory exchange with notice, 8 Sulfuric acid solely from on-site air pollution control, 9 Temporary presence in extraction without removal, 10 Separated xylene isomer neither imported nor exported, 11 Registered intermediate hydrocarbon stream before separation, 12 Other fuel use (methane or butane only))
func SuperfundChemicalTax(tons, chemical, use int64) (int64, error) {
	if tons < 0 || tons > 100_000_000_000 {
		return 0, &RangeError{"SuperfundChemicalTax", "tons", tons, 0, 100_000_000_000}
	}
	if chemical < 0 || chemical > 41 {
		return 0, &RangeError{"SuperfundChemicalTax", "chemical", chemical, 0, 41}
	}
	if use < 0 || use > 12 {
		return 0, &RangeError{"SuperfundChemicalTax", "use", use, 0, 12}
	}
	return superfundChemicalTax(tons, chemical, use), nil
}

func superfundChemicalTax(tons, chemical, use int64) int64 {
	var relief int64
	if use == 1 {
		if chemical <= 10 {
			relief = 1
		} else {
			relief = 0
		}
	} else {
		if use == 2 {
			if chemical == 6 {
				relief = 1
			} else {
				if chemical == 11 {
					relief = 1
				} else {
					if chemical == 40 {
						relief = 1
					} else {
						if chemical == 41 {
							relief = 1
						} else {
							relief = 0
						}
					}
				}
			}
		} else {
			if use == 3 {
				if chemical == 6 {
					relief = 1
				} else {
					if chemical == 11 {
						relief = 1
					} else {
						if chemical == 40 {
							relief = 1
						} else {
							if chemical == 41 {
								relief = 1
							} else {
								relief = 0
							}
						}
					}
				}
			} else {
				if use == 4 {
					relief = 1
				} else {
					if use == 5 {
						if chemical == 20 {
							relief = 1
						} else {
							if chemical == 24 {
								relief = 1
							} else {
								if chemical == 32 {
									relief = 1
								} else {
									relief = 0
								}
							}
						}
					} else {
						if use == 6 {
							relief = 1
						} else {
							if use == 7 {
								relief = 1
							} else {
								if use == 8 {
									if chemical == 40 {
										relief = 1
									} else {
										relief = 0
									}
								} else {
									if use == 9 {
										if chemical == 16 {
											relief = 1
										} else {
											if chemical == 25 {
												relief = 1
											} else {
												if chemical == 26 {
													relief = 1
												} else {
													if chemical == 27 {
														relief = 1
													} else {
														if chemical == 30 {
															relief = 1
														} else {
															if chemical == 36 {
																relief = 1
															} else {
																if chemical == 37 {
																	relief = 1
																} else {
																	relief = 0
																}
															}
														}
													}
												}
											}
										}
									} else {
										if use == 10 {
											if chemical == 10 {
												relief = 1
											} else {
												relief = 0
											}
										} else {
											if use == 11 {
												if chemical <= 10 {
													relief = 1
												} else {
													relief = 0
												}
											} else {
												if use == 12 {
													if chemical == 2 {
														relief = 1
													} else {
														if chemical == 6 {
															relief = 1
														} else {
															relief = 0
														}
													}
												} else {
													relief = 0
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
	}
	if relief == 1 {
		return 0
	}
	var unitRate int64
	if chemical == 0 {
		unitRate = chemAcetylene
	} else {
		if chemical == 1 {
			unitRate = chemBenzene
		} else {
			if chemical == 2 {
				unitRate = chemButane
			} else {
				if chemical == 3 {
					unitRate = chemButylene
				} else {
					if chemical == 4 {
						unitRate = chemButadiene
					} else {
						if chemical == 5 {
							unitRate = chemEthylene
						} else {
							if chemical == 6 {
								unitRate = chemMethane
							} else {
								if chemical == 7 {
									unitRate = chemNaphthalene
								} else {
									if chemical == 8 {
										unitRate = chemPropylene
									} else {
										if chemical == 9 {
											unitRate = chemToluene
										} else {
											if chemical == 10 {
												unitRate = chemXylene
											} else {
												if chemical == 11 {
													unitRate = chemAmmonia
												} else {
													if chemical == 12 {
														unitRate = chemAntimony
													} else {
														if chemical == 13 {
															unitRate = chemAntimonyTrioxide
														} else {
															if chemical == 14 {
																unitRate = chemArsenic
															} else {
																if chemical == 15 {
																	unitRate = chemArsenicTrioxide
																} else {
																	if chemical == 16 {
																		unitRate = chemBariumSulfide
																	} else {
																		if chemical == 17 {
																			unitRate = chemBromine
																		} else {
																			if chemical == 18 {
																				unitRate = chemCadmium
																			} else {
																				if chemical == 19 {
																					unitRate = chemChlorine
																				} else {
																					if chemical == 20 {
																						unitRate = chemChromium
																					} else {
																						if chemical == 21 {
																							unitRate = chemChromite
																						} else {
																							if chemical == 22 {
																								unitRate = chemPotassiumDichromate
																							} else {
																								if chemical == 23 {
																									unitRate = chemSodiumDichromate
																								} else {
																									if chemical == 24 {
																										unitRate = chemCobalt
																									} else {
																										if chemical == 25 {
																											unitRate = chemCupricSulfate
																										} else {
																											if chemical == 26 {
																												unitRate = chemCupricOxide
																											} else {
																												if chemical == 27 {
																													unitRate = chemCuprousOxide
																												} else {
																													if chemical == 28 {
																														unitRate = chemHydrochloricAcid
																													} else {
																														if chemical == 29 {
																															unitRate = chemHydrogenFluoride
																														} else {
																															if chemical == 30 {
																																unitRate = chemLeadOxide
																															} else {
																																if chemical == 31 {
																																	unitRate = chemMercury
																																} else {
																																	if chemical == 32 {
																																		unitRate = chemNickel
																																	} else {
																																		if chemical == 33 {
																																			unitRate = chemPhosphorus
																																		} else {
																																			if chemical == 34 {
																																				unitRate = chemStannousChloride
																																			} else {
																																				if chemical == 35 {
																																					unitRate = chemStannicChloride
																																				} else {
																																					if chemical == 36 {
																																						unitRate = chemZincChloride
																																					} else {
																																						if chemical == 37 {
																																							unitRate = chemZincSulfate
																																						} else {
																																							if chemical == 38 {
																																								unitRate = chemPotassiumHydroxide
																																							} else {
																																								if chemical == 39 {
																																									unitRate = chemSodiumHydroxide
																																								} else {
																																									if chemical == 40 {
																																										unitRate = chemSulfuricAcid
																																									} else {
																																										unitRate = chemNitricAcid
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
								}
							}
						}
					}
				}
			}
		}
	}
	return halfUp(tons*unitRate, microsPerCentHundredths)
}

// OzoneChemicalTax computes the manufacturer's or importer's tax on ozone-depleting chemicals: pounds
// × base amount of the year × ozone-depletion factor. The base amount is $19.30 in 2026.
//
// Law: IRC 4681(b)(1), 4682(b)
//
// Arguments:
//   - pounds: Pounds sold or used, in hundredths (in hundredths: 12.5 is 1250)
//   - chemical: Chemical (0 CFC-11, 1 CFC-12, 2 CFC-113, 3 CFC-114, 4 CFC-115, 5 Halon-1211, 6 Halon-1301, 7 Halon-2402, 8 Carbon tetrachloride, 9 Methyl chloroform, 10 CFC-13 or CFC-111 or CFC-112 or CFC-211 to CFC-217)
//   - year: Calendar year of the sale or use (whole number)
func OzoneChemicalTax(pounds, chemical, year int64) (int64, error) {
	if pounds < 0 || pounds > 1_000_000_000 {
		return 0, &RangeError{"OzoneChemicalTax", "pounds", pounds, 0, 1_000_000_000}
	}
	if chemical < 0 || chemical > 10 {
		return 0, &RangeError{"OzoneChemicalTax", "chemical", chemical, 0, 10}
	}
	if year < 1_996 || year > 2_100 {
		return 0, &RangeError{"OzoneChemicalTax", "year", year, 1_996, 2_100}
	}
	return ozoneChemicalTax(pounds, chemical, year), nil
}

func ozoneChemicalTax(pounds, chemical, year int64) int64 {
	base := ozoneBase + ozoneYearlyIncrease*(year-ozoneBaseYear)
	var factor int64
	if chemical == 0 {
		factor = ozoneFactorCfc11
	} else {
		if chemical == 1 {
			factor = ozoneFactorCfc12
		} else {
			if chemical == 2 {
				factor = ozoneFactorCfc113
			} else {
				if chemical == 3 {
					factor = ozoneFactorCfc114
				} else {
					if chemical == 4 {
						factor = ozoneFactorCfc115
					} else {
						if chemical == 5 {
							factor = ozoneFactorHalon1211
						} else {
							if chemical == 6 {
								factor = ozoneFactorHalon1301
							} else {
								if chemical == 7 {
									factor = ozoneFactorHalon2402
								} else {
									if chemical == 8 {
										factor = ozoneFactorCarbonTetrachloride
									} else {
										if chemical == 9 {
											factor = ozoneFactorMethylChloroform
										} else {
											factor = ozoneFactorOtherCfc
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
	return halfUp(pounds*base*factor, 100*rateScale)
}

// OzoneImportedProductTax computes the tax on an imported product made with ozone-depleting chemicals
// when the weight of the chemicals cannot be determined: 1% of the entry value.
//
// Law: IRC 4681(b)(2); Instructions for Form 6627 (Rev. January 2026), Part V
//
// Arguments:
//   - entryValue: Entry value of the products (cents)
func OzoneImportedProductTax(entryValue int64) (int64, error) {
	if entryValue < 0 || entryValue > 1_000_000_000_000 {
		return 0, &RangeError{"OzoneImportedProductTax", "entryValue", entryValue, 0, 1_000_000_000_000}
	}
	return ozoneImportedProductTax(entryValue), nil
}

func ozoneImportedProductTax(entryValue int64) int64 {
	return halfUp(entryValue*ozoneImportedProductRate, rateScale)
}

// SportFishingArcheryTax computes the manufacturer's or importer's tax on the first sale of fishing
// and archery equipment. Rods and poles have a maximum: use FishingRodTax. Arrow shafts are taxed by
// the piece: use ArrowShaftTax.
//
// Law: IRC 4161(a), (b)(1)
//
// Arguments:
//   - price: Manufacturer's or importer's sale price (cents)
//   - article: Kind of article (0 Fishing equipment other than rods and poles, 1 Electric outboard motor, 2 Fishing tackle box, 3 Bow with a peak draw weight of 30 pounds or more, 4 Bow part or accessory or quiver or broadhead or point)
func SportFishingArcheryTax(price, article int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"SportFishingArcheryTax", "price", price, 0, 1_000_000_000_000}
	}
	if article < 0 || article > 4 {
		return 0, &RangeError{"SportFishingArcheryTax", "article", article, 0, 4}
	}
	return sportFishingArcheryTax(price, article), nil
}

func sportFishingArcheryTax(price, article int64) int64 {
	var unitRate int64
	if article == 0 {
		unitRate = fishingEquipmentRate
	} else {
		if article == 1 {
			unitRate = electricOutboardRate
		} else {
			if article == 2 {
				unitRate = tackleBoxRate
			} else {
				if article == 3 {
					unitRate = bowRate
				} else {
					unitRate = archeryPartsRate
				}
			}
		}
	}
	return halfUp(price*unitRate, rateScale)
}

// FishingRodTax computes the tax on a sale of equally priced rods or poles. Apply 10% up to $10 per
// article and round the sale total once.
//
// Law: IRC 4161(a)(1)(A), (B) and 26 CFR 48.4216(b)-2 to -4, 301.6313-1
//
// Arguments:
//   - price: Taxable price of one rod or pole including accompanying parts and accessories. Use the IRC 4216(b) constructive price where required for retail, consignment or related sales (cents)
//   - rods: Rods or poles in this sale, all at that price (whole number)
func FishingRodTax(price, rods int64) (int64, error) {
	if price < 0 || price > 1_000_000_000 {
		return 0, &RangeError{"FishingRodTax", "price", price, 0, 1_000_000_000}
	}
	if rods < 0 || rods > 100_000_000 {
		return 0, &RangeError{"FishingRodTax", "rods", rods, 0, 100_000_000}
	}
	return fishingRodTax(price, rods), nil
}

func fishingRodTax(price, rods int64) int64 {
	return halfUp(min(price*fishingEquipmentRate, fishingRodMaxTax*rateScale)*rods, rateScale)
}

// ArrowShaftTax computes the indexed tax per taxable arrow shaft.
//
// Law: IRC 4161(b)(2); Rev. Proc. 2025-32, sec. 4.43 and Rev. Proc. 2026-35
//
// Arguments:
//   - shafts: Arrow shafts sold (whole number)
//   - year: Calendar year of sale (0 2026, 1 2027)
func ArrowShaftTax(shafts, year int64) (int64, error) {
	if shafts < 0 || shafts > 1_000_000_000 {
		return 0, &RangeError{"ArrowShaftTax", "shafts", shafts, 0, 1_000_000_000}
	}
	if year < 0 || year > 1 {
		return 0, &RangeError{"ArrowShaftTax", "year", year, 0, 1}
	}
	return arrowShaftTax(shafts, year), nil
}

func arrowShaftTax(shafts, year int64) int64 {
	var rate int64
	if year == 0 {
		rate = arrowShaftRate
	} else {
		rate = arrowShaftRate2027
	}
	return halfUp(shafts*rate, microsPerCent)
}

// FirearmsAmmunitionTax computes the federal manufacturers’ tax on firearms or ammunition.
//
// Law: IRC 4181
//
// Arguments:
//   - price: Manufacturer or importer sale price with packing, before federal excise, using wholesale comparison for retail or related sales (cents)
//   - article: Kind of article (0 Pistol or revolver, 1 Other firearm, 2 Shells or cartridges)
//   - produced: Firearms made or imported by the entire controlled group this calendar year (whole number)
//   - military: Purchased with funds appropriated for a military department? (0 No, 1 Yes)
func FirearmsAmmunitionTax(price, article, produced, military int64) (int64, error) {
	if price < 0 || price > 1_000_000_000_000 {
		return 0, &RangeError{"FirearmsAmmunitionTax", "price", price, 0, 1_000_000_000_000}
	}
	if article < 0 || article > 2 {
		return 0, &RangeError{"FirearmsAmmunitionTax", "article", article, 0, 2}
	}
	if produced < 0 || produced > 1_000_000_000 {
		return 0, &RangeError{"FirearmsAmmunitionTax", "produced", produced, 0, 1_000_000_000}
	}
	if military < 0 || military > 1 {
		return 0, &RangeError{"FirearmsAmmunitionTax", "military", military, 0, 1}
	}
	return firearmsAmmunitionTax(price, article, produced, military), nil
}

func firearmsAmmunitionTax(price, article, produced, military int64) int64 {
	if military == 1 {
		return 0
	}
	if article == 2 {
		return halfUp(price*otherFirearmRate, rateScale)
	}
	if firearmSmallProducerLimit <= produced {
		var rate int64
		if article == 0 {
			rate = pistolRate
		} else {
			rate = otherFirearmRate
		}
		return halfUp(price*rate, rateScale)
	}
	return 0
}

// NfaTransferMakingTax computes the tax on transferring or making firearms registered under the
// National Firearms Act: $200 for a machine gun or destructive device, and since 2026 nothing for
// silencers, short-barreled guns and others. Registration is still required.
//
// Law: IRC 5811(a), 5821(a), as amended by Public Law 119-21
//
// Arguments:
//   - count: Number of firearms (whole number)
//   - event: What happened (0 Machine gun or destructive device transferred, 1 Other registered firearm transferred, 2 Machine gun or destructive device made, 3 Other registered firearm made)
func NfaTransferMakingTax(count, event int64) (int64, error) {
	if count < 0 || count > 1_000_000_000 {
		return 0, &RangeError{"NfaTransferMakingTax", "count", count, 0, 1_000_000_000}
	}
	if event < 0 || event > 3 {
		return 0, &RangeError{"NfaTransferMakingTax", "event", event, 0, 3}
	}
	return nfaTransferMakingTax(count, event), nil
}

func nfaTransferMakingTax(count, event int64) int64 {
	var unitRate int64
	if event == 0 {
		unitRate = nfaTransferTax
	} else {
		if event == 1 {
			unitRate = nfaTransferTaxOther
		} else {
			if event == 2 {
				unitRate = nfaMakingTax
			} else {
				unitRate = nfaMakingTaxOther
			}
		}
	}
	return halfUp(count*unitRate, microsPerCent)
}

// NfaOccupationalTax computes the yearly tax (July to June) on dealing in, making or importing
// National Firearms Act firearms, per place of business. A part of a year costs as much as a full
// year.
//
// Law: IRC 5801; 27 CFR 479.31, 479.32, 479.32a
//
// Arguments:
//   - places: Places of business (whole number)
//   - business: Kind of business (0 Importer or manufacturer, 1 Importer or manufacturer with gross receipts under $500000 last year, 2 Dealer)
func NfaOccupationalTax(places, business int64) (int64, error) {
	if places < 0 || places > 1_000_000 {
		return 0, &RangeError{"NfaOccupationalTax", "places", places, 0, 1_000_000}
	}
	if business < 0 || business > 2 {
		return 0, &RangeError{"NfaOccupationalTax", "business", business, 0, 2}
	}
	return nfaOccupationalTax(places, business), nil
}

func nfaOccupationalTax(places, business int64) int64 {
	var unitRate int64
	if business == 0 {
		unitRate = nfaOccupationalImporterMaker
	} else {
		if business == 1 {
			unitRate = nfaOccupationalSmallImporterMaker
		} else {
			unitRate = nfaOccupationalDealer
		}
	}
	return halfUp(places*unitRate, microsPerCent)
}

// ShipPassengerTax computes the $3 tax for each passenger, once per voyage, on overnight passenger
// voyages or commercial voyages with offshore gambling.
//
// Law: IRC 4471, 4472
//
// Arguments:
//   - passengers: Passengers counted once at first US embarkation or disembarkation (whole number)
//   - voyage: Voyage and sleeping capacity (0 Overnight passenger service, 1 Offshore gambling with sleeping space for at most 16, 2 Offshore gambling with sleeping space for more than 16)
func ShipPassengerTax(passengers, voyage int64) (int64, error) {
	if passengers < 0 || passengers > 1_000_000_000 {
		return 0, &RangeError{"ShipPassengerTax", "passengers", passengers, 0, 1_000_000_000}
	}
	if voyage < 0 || voyage > 2 {
		return 0, &RangeError{"ShipPassengerTax", "voyage", voyage, 0, 2}
	}
	return shipPassengerTax(passengers, voyage), nil
}

func shipPassengerTax(passengers, voyage int64) int64 {
	return halfUp(passengers*shipPassengerRate, microsPerCent)
}

// HarborMaintenanceTax computes the 0.125% tax on the value of commercial cargo imported or moved
// between U.S. ports by ship (for passengers, on the fare). Exports are exempt.
//
// Law: IRC 4461(b); 19 CFR 24.24(a)
//
// Arguments:
//   - value: Value of the cargo, or passenger fares (cents)
func HarborMaintenanceTax(value int64) (int64, error) {
	if value < 0 || value > 1_000_000_000_000 {
		return 0, &RangeError{"HarborMaintenanceTax", "value", value, 0, 1_000_000_000_000}
	}
	return harborMaintenanceTax(value), nil
}

func harborMaintenanceTax(value int64) int64 {
	return halfUp(value*harborMaintenanceRate, rateScale)
}

// ForeignInsuranceTax computes the tax on one premium paid to a foreign insurer or reinsurer for a
// U.S. risk: 4 cents for casualty insurance, or 1 cent for life, health, annuities and reinsurance, on
// each dollar or part of a dollar.
//
// Law: IRC 4371; 26 CFR 46.4371-3(a)
//
// Arguments:
//   - premium: Premium including assessments and additional contract charges (cents)
//   - kind: Kind of policy (0 Casualty insurance or indemnity bond, 1 Life or sickness or accident insurance or annuity, 2 Reinsurance)
func ForeignInsuranceTax(premium, kind int64) (int64, error) {
	if premium < 0 || premium > 1_000_000_000_000 {
		return 0, &RangeError{"ForeignInsuranceTax", "premium", premium, 0, 1_000_000_000_000}
	}
	if kind < 0 || kind > 2 {
		return 0, &RangeError{"ForeignInsuranceTax", "kind", kind, 0, 2}
	}
	return foreignInsuranceTax(premium, kind), nil
}

func foreignInsuranceTax(premium, kind int64) int64 {
	var unitRate int64
	if kind == 0 {
		unitRate = foreignCasualtyInsuranceRate
	} else {
		if kind == 1 {
			unitRate = foreignLifeInsuranceRate
		} else {
			unitRate = foreignReinsuranceRate
		}
	}
	return ceilDiv(premium, 100) * unitRate
}

// UnregisteredObligationTax computes the issuer's tax on a debt obligation that should have been
// registered but was issued to bearer: 1% of principal for each calendar year, or part of one, from
// issue to maturity.
//
// Law: IRC 4701(a)
//
// Arguments:
//   - principal: Principal amount (cents)
//   - years: Calendar years touched from issue to maturity, first and last included (whole number)
func UnregisteredObligationTax(principal, years int64) (int64, error) {
	if principal < 0 || principal > 1_000_000_000_000 {
		return 0, &RangeError{"UnregisteredObligationTax", "principal", principal, 0, 1_000_000_000_000}
	}
	if years < 1 || years > 1_000 {
		return 0, &RangeError{"UnregisteredObligationTax", "years", years, 1, 1_000}
	}
	return unregisteredObligationTax(principal, years), nil
}

func unregisteredObligationTax(principal, years int64) int64 {
	return halfUp(principal*years*unregisteredObligationRate, rateScale)
}

// RemittanceTransferTax computes the 1% federal remittance tax for transfers after 2025.
//
// Law: IRC 4475
//
// Arguments:
//   - transferred: Amount of the transfer (cents)
//   - funding: How the sender funded the transfer (0 Cash or money order or cashier’s check or similar physical instrument, 1 Qualifying financial account, 2 U.S.-issued debit or credit card, 3 Other nonphysical method)
func RemittanceTransferTax(transferred, funding int64) (int64, error) {
	if transferred < 0 || transferred > 1_000_000_000_000 {
		return 0, &RangeError{"RemittanceTransferTax", "transferred", transferred, 0, 1_000_000_000_000}
	}
	if funding < 0 || funding > 3 {
		return 0, &RangeError{"RemittanceTransferTax", "funding", funding, 0, 3}
	}
	return remittanceTransferTax(transferred, funding), nil
}

func remittanceTransferTax(transferred, funding int64) int64 {
	if funding == 0 {
		return halfUp(transferred*remittanceTransferRate, rateScale)
	}
	return 0
}

// WageringTax computes the wagering tax at the rate determined by state authorization.
//
// Law: IRC 4401(a)
//
// Arguments:
//   - wagers: Wagers and incident charges before payouts, excluding separately collected wagering tax (cents)
//   - legality: Is the wager authorized under state law? (0 Authorized, 1 Not authorized)
func WageringTax(wagers, legality int64) (int64, error) {
	if wagers < 0 || wagers > 1_000_000_000_000 {
		return 0, &RangeError{"WageringTax", "wagers", wagers, 0, 1_000_000_000_000}
	}
	if legality < 0 || legality > 1 {
		return 0, &RangeError{"WageringTax", "legality", legality, 0, 1}
	}
	return wageringTax(wagers, legality), nil
}

func wageringTax(wagers, legality int64) int64 {
	var unitRate int64
	if legality == 0 {
		unitRate = wagerAuthorizedRate
	} else {
		unitRate = wagerUnauthorizedRate
	}
	return halfUp(wagers*unitRate, rateScale)
}

// WageringOccupationalTax computes the yearly tax (July to June) on each person who accepts wagers, on
// their own account or for someone else: $50 if all wagers are authorized by state law, otherwise
// $500. In the first year only the remaining months count, and a fraction of a cent is dropped as in
// the table of Form 11-C.
//
// Law: IRC 4411, 4901(b); Form 11-C (Rev. December 2017), line 2
//
// Arguments:
//   - persons: Separate Form 11-C filers with the same starting month and rate (whole number)
//   - months: Months from the month of starting through June: 12 for July or a renewal, 1 for June (whole number)
//   - legality: Are all wagers authorized under state law? (0 Authorized, 1 Not authorized)
func WageringOccupationalTax(persons, months, legality int64) (int64, error) {
	if persons < 0 || persons > 1_000_000 {
		return 0, &RangeError{"WageringOccupationalTax", "persons", persons, 0, 1_000_000}
	}
	if months < 1 || months > 12 {
		return 0, &RangeError{"WageringOccupationalTax", "months", months, 1, 12}
	}
	if legality < 0 || legality > 1 {
		return 0, &RangeError{"WageringOccupationalTax", "legality", legality, 0, 1}
	}
	return wageringOccupationalTax(persons, months, legality), nil
}

func wageringOccupationalTax(persons, months, legality int64) int64 {
	var yearly int64
	if legality == 0 {
		yearly = wageringOccupationalAuthorized
	} else {
		yearly = wageringOccupationalUnauthorized
	}
	return yearly * months / 12 * persons
}

// DistilledSpiritsTax computes the tax on spirits removed for sale in a calendar year, per proof
// gallon (gallons × proof ÷ 100). The business that distilled them, or processed them in another way
// than bottling, pays $2.70 on the first 100,000 proof gallons, $13.34 on the next 22,130,000 and
// $13.50 above. Businesses under common control share these two quantities. Spirits that the business
// only bottled bear the full rate, and so do imported spirits, for which the importer may claim the
// difference back.
//
// Law: IRC 5001(a)(1), (c)
//
// Arguments:
//   - proofGallons: Proof gallons removed in the calendar year, in hundredths (in hundredths: 12.5 is 1250)
//   - origin: What the business did with the spirits (0 Distilled them or processed them other than by bottling, 1 Only bottled them, 2 Imported them)
//   - shareFirst: Proof gallons at $2.70 that this business may use: 100,000 or its share in a group under common control (whole number)
//   - shareNext: Proof gallons at $13.34 that this business may use: 22,130,000 or its share in a group under common control (whole number)
func DistilledSpiritsTax(proofGallons, origin, shareFirst, shareNext int64) (int64, error) {
	if proofGallons < 0 || proofGallons > 100_000_000_000 {
		return 0, &RangeError{"DistilledSpiritsTax", "proofGallons", proofGallons, 0, 100_000_000_000}
	}
	if origin < 0 || origin > 2 {
		return 0, &RangeError{"DistilledSpiritsTax", "origin", origin, 0, 2}
	}
	if shareFirst < 0 || shareFirst > 100_000 {
		return 0, &RangeError{"DistilledSpiritsTax", "shareFirst", shareFirst, 0, 100_000}
	}
	if shareNext < 0 || shareNext > 22_130_000 {
		return 0, &RangeError{"DistilledSpiritsTax", "shareNext", shareNext, 0, 22_130_000}
	}
	return distilledSpiritsTax(proofGallons, origin, shareFirst, shareNext), nil
}

func distilledSpiritsTax(proofGallons, origin, shareFirst, shareNext int64) int64 {
	var scaled int64
	if origin == 0 {
		scaled = min(proofGallons, 100*shareFirst)*spiritsFirstRate + min(max(0, proofGallons-100*shareFirst), 100*shareNext)*spiritsNextRate + max(0, proofGallons-100*shareFirst-100*shareNext)*spiritsRate
	} else {
		scaled = proofGallons * spiritsRate
	}
	return halfUp(scaled, microsPerCentHundredths)
}

// WineTax computes the tax on wine or hard cider removed for sale, before the producer's credit. The
// quantity is first rounded to a tenth of a gallon, five hundredths going up, as the law requires.
//
// Law: IRC 5041(b), (d); 27 CFR 24.270
//
// Arguments:
//   - gallons: Wine gallons (231 cubic inches) of this class removed, in hundredths (in hundredths: 12.5 is 1250)
//   - class: Tax class (0 Still wine up to 16% alcohol, 1 Still wine over 16% up to 21%, 2 Still wine over 21% up to 24%, 3 Champagne and other sparkling wine, 4 Artificially carbonated wine, 5 Hard cider)
func WineTax(gallons, class int64) (int64, error) {
	if gallons < 0 || gallons > 100_000_000_000 {
		return 0, &RangeError{"WineTax", "gallons", gallons, 0, 100_000_000_000}
	}
	if class < 0 || class > 5 {
		return 0, &RangeError{"WineTax", "class", class, 0, 5}
	}
	return wineTax(gallons, class), nil
}

func wineTax(gallons, class int64) int64 {
	var unitRate int64
	if class == 0 {
		unitRate = wineRate16
	} else {
		if class == 1 {
			unitRate = wineRate21
		} else {
			if class == 2 {
				unitRate = wineRate24
			} else {
				if class == 3 {
					unitRate = wineSparklingRate
				} else {
					if class == 4 {
						unitRate = wineCarbonatedRate
					} else {
						unitRate = wineCiderRate
					}
				}
			}
		}
	}
	return halfUp(halfUp(gallons, 10)*unitRate, 10*microsPerCent)
}

// WineProducerCredit computes the credit for wine a producer made and removed in the calendar year:
// $1.00 a gallon on the first 30,000 gallons, 90 cents on the next 100,000 and 53.5 cents on the next
// 620,000 (hard cider: 6.2, 5.6 and 3.3 cents). All wine and cider of the year counts in one order for
// these limits, so gallons of any kind that came earlier use them up. The credit for imported wine is
// a refund and is not computed here.
//
// Law: IRC 5041(c)(1), (3), (7)
//
// Arguments:
//   - gallons: Wine gallons of this kind produced and removed now, in hundredths (in hundredths: 12.5 is 1250)
//   - kind: Kind of wine (0 Wine other than hard cider, 1 Hard cider)
//   - earlierGallons: Wine gallons of all classes and cider already counted for the credit this year, in hundredths (in hundredths: 12.5 is 1250)
//
// Applies only if:
//   - The wine was produced in the United States by the business that claims the credit, or that business still owned it when another removed it (IRC 5041(c)(1)(A), (5), (7))
//   - No other business under common control, or producing wine under the same license or franchise, uses part of the same yearly limits (IRC 5041(c)(3), 5051(a)(5))
func WineProducerCredit(gallons, kind, earlierGallons int64) (int64, error) {
	if gallons < 0 || gallons > 100_000_000_000 {
		return 0, &RangeError{"WineProducerCredit", "gallons", gallons, 0, 100_000_000_000}
	}
	if kind < 0 || kind > 1 {
		return 0, &RangeError{"WineProducerCredit", "kind", kind, 0, 1}
	}
	if earlierGallons < 0 || earlierGallons > 100_000_000_000 {
		return 0, &RangeError{"WineProducerCredit", "earlierGallons", earlierGallons, 0, 100_000_000_000}
	}
	return wineProducerCredit(gallons, kind, earlierGallons), nil
}

func wineProducerCredit(gallons, kind, earlierGallons int64) int64 {
	tenths := halfUp(gallons, 10)
	earlier := halfUp(earlierGallons, 10)
	var first int64
	if kind == 0 {
		first = wineCreditFirstRate
	} else {
		first = ciderCreditFirstRate
	}
	var second int64
	if kind == 0 {
		second = wineCreditSecondRate
	} else {
		second = ciderCreditSecondRate
	}
	var third int64
	if kind == 0 {
		third = wineCreditThirdRate
	} else {
		third = ciderCreditThirdRate
	}
	withThis := min(earlier+tenths, 10*wineCreditFirstGallons)*first + min(max(0, earlier+tenths-10*wineCreditFirstGallons), 10*wineCreditSecondGallons)*second + min(max(0, earlier+tenths-10*wineCreditFirstGallons-10*wineCreditSecondGallons), 10*wineCreditThirdGallons)*third
	before := min(earlier, 10*wineCreditFirstGallons)*first + min(max(0, earlier-10*wineCreditFirstGallons), 10*wineCreditSecondGallons)*second + min(max(0, earlier-10*wineCreditFirstGallons-10*wineCreditSecondGallons), 10*wineCreditThirdGallons)*third
	return halfUp(max(0, withThis-before), 10*microsPerCent)
}

// WineTaxAfterCredit computes the tax on wine of one class for the producer, after the credit. A
// producer with several classes computes them one after the other in the order of removal, and enters
// for each the gallons of all classes that came before it in the year.
//
// Law: IRC 5041(b), (c), (d)
//
// Arguments:
//   - gallons: Wine gallons of this class produced and removed now, in hundredths (in hundredths: 12.5 is 1250)
//   - class: Tax class (0 Still wine up to 16% alcohol, 1 Still wine over 16% up to 21%, 2 Still wine over 21% up to 24%, 3 Champagne and other sparkling wine, 4 Artificially carbonated wine, 5 Hard cider)
//   - earlierGallons: Wine gallons of all classes and cider already counted for the credit this year, in hundredths (in hundredths: 12.5 is 1250)
//
// Applies only if:
//   - The wine was produced in the United States by the business that claims the credit, or that business still owned it when another removed it (IRC 5041(c)(1)(A), (5), (7))
//   - No other business under common control, or producing wine under the same license or franchise, uses part of the same yearly limits (IRC 5041(c)(3), 5051(a)(5))
func WineTaxAfterCredit(gallons, class, earlierGallons int64) (int64, error) {
	if gallons < 0 || gallons > 100_000_000_000 {
		return 0, &RangeError{"WineTaxAfterCredit", "gallons", gallons, 0, 100_000_000_000}
	}
	if class < 0 || class > 5 {
		return 0, &RangeError{"WineTaxAfterCredit", "class", class, 0, 5}
	}
	if earlierGallons < 0 || earlierGallons > 100_000_000_000 {
		return 0, &RangeError{"WineTaxAfterCredit", "earlierGallons", earlierGallons, 0, 100_000_000_000}
	}
	return wineTaxAfterCredit(gallons, class, earlierGallons), nil
}

func wineTaxAfterCredit(gallons, class, earlierGallons int64) int64 {
	var kind int64
	if class == 5 {
		kind = 1
	} else {
		kind = 0
	}
	return wineTax(gallons, class) - wineProducerCredit(gallons, kind, earlierGallons)
}

// BeerTax computes the tax on beer removed for sale in a calendar year, per barrel of 31 gallons. A
// brewer pays $16 on the first 6,000,000 barrels and $18 above; one who produces 2,000,000 barrels or
// less pays only $3.50 on the first 60,000. An importer pays $18 at entry and claims the difference
// back. Each day's removals are rounded to hundredths of a barrel.
//
// Law: IRC 5051(a)(1), (2), (6); 27 CFR 25.156, 25.157, 25.163
//
// Arguments:
//   - barrels: Barrels of 31 gallons removed in the calendar year, in hundredths (in hundredths: 12.5 is 1250)
//   - brewer: Who pays (0 Domestic brewer producing 2000000 barrels or less, 1 Larger domestic brewer, 2 Importer at entry)
func BeerTax(barrels, brewer int64) (int64, error) {
	if barrels < 0 || barrels > 100_000_000_000 {
		return 0, &RangeError{"BeerTax", "barrels", barrels, 0, 100_000_000_000}
	}
	if brewer < 0 || brewer > 2 {
		return 0, &RangeError{"BeerTax", "brewer", brewer, 0, 2}
	}
	return beerTax(barrels, brewer), nil
}

func beerTax(barrels, brewer int64) int64 {
	var scaled int64
	if brewer == 0 {
		scaled = min(barrels, 100*beerSmallBrewerBarrels)*beerSmallBrewerRate + min(max(0, barrels-100*beerSmallBrewerBarrels), 100*(beerFirstBarrels-beerSmallBrewerBarrels))*beerFirstRate + max(0, barrels-100*beerFirstBarrels)*beerRate
	} else {
		if brewer == 1 {
			scaled = min(barrels, 100*beerFirstBarrels)*beerFirstRate + max(0, barrels-100*beerFirstBarrels)*beerRate
		} else {
			scaled = barrels * beerRate
		}
	}
	return halfUp(scaled, microsPerCentHundredths)
}

// SmallCigarCigaretteTax computes the tax per thousand on cigarettes and small cigars. Enter one
// length per batch.
//
// Law: IRC 5701(a)(1), (b)
//
// Arguments:
//   - sticks: Number of cigars or cigarettes removed (whole number)
//   - kind: Kind (0 Small cigars (up to 3 pounds per thousand), 1 Small cigarettes (up to 3 pounds per thousand), 2 Large cigarettes (over 3 pounds per thousand))
//   - length: Length of each item in inches, in hundredths (in hundredths: 12.5 is 1250)
func SmallCigarCigaretteTax(sticks, kind, length int64) (int64, error) {
	if sticks < 0 || sticks > 50_000_000_000 {
		return 0, &RangeError{"SmallCigarCigaretteTax", "sticks", sticks, 0, 50_000_000_000}
	}
	if kind < 0 || kind > 2 {
		return 0, &RangeError{"SmallCigarCigaretteTax", "kind", kind, 0, 2}
	}
	if length < 0 || length > 10_000 {
		return 0, &RangeError{"SmallCigarCigaretteTax", "length", length, 0, 10_000}
	}
	return smallCigarCigaretteTax(sticks, kind, length), nil
}

func smallCigarCigaretteTax(sticks, kind, length int64) int64 {
	var unitRate int64
	if kind == 0 {
		unitRate = smallCigarRate
	} else {
		if kind == 1 {
			unitRate = smallCigaretteRate
		} else {
			unitRate = largeCigaretteRate
		}
	}
	regular := halfUp(sticks*unitRate, 1_000*microsPerCent)
	if length <= tobaccoLengthLimit/1_000 {
		return regular
	}
	if kind == 2 {
		return halfUp(sticks*ceilDiv(length, max(1, tobaccoLengthPiece/1_000))*(smallCigaretteRate/microsPerCent), 1_000)
	}
	return regular
}

// LargeCigarTax computes the tax on large cigars at 52.75% of the manufacturer's or importer's sale
// price, at most 40.26 cents a cigar.
//
// Law: IRC 5701(a)(2); 27 CFR 40.21, 40.22
//
// Arguments:
//   - cigars: Number of cigars sold at this price (whole number)
//   - pricePerThousand: Sale price of 1,000 of these cigars (cents)
func LargeCigarTax(cigars, pricePerThousand int64) (int64, error) {
	if cigars < 0 || cigars > 1_000_000_000 {
		return 0, &RangeError{"LargeCigarTax", "cigars", cigars, 0, 1_000_000_000}
	}
	if pricePerThousand < 0 || pricePerThousand > 100_000_000_000 {
		return 0, &RangeError{"LargeCigarTax", "pricePerThousand", pricePerThousand, 0, 100_000_000_000}
	}
	return largeCigarTax(cigars, pricePerThousand), nil
}

func largeCigarTax(cigars, pricePerThousand int64) int64 {
	return halfUp(cigars*min(pricePerThousand*largeCigarRate, largeCigarMaxTax*(1_000*rateScale/microsPerCent)), 1_000*rateScale)
}

// CigarettePaperTubeTax computes the tax on cigarette papers (3.15 cents) or tubes (6.30 cents) for
// each 50 or part of 50. Enter one length per batch.
//
// Law: IRC 5701(c), (d); 27 CFR 40.351, 40.352
//
// Arguments:
//   - pieces: Number of papers or tubes (whole number)
//   - kind: Papers or tubes (0 Papers, 1 Tubes)
//   - length: Length of each item in inches, in hundredths (in hundredths: 12.5 is 1250)
func CigarettePaperTubeTax(pieces, kind, length int64) (int64, error) {
	if pieces < 0 || pieces > 100_000_000_000 {
		return 0, &RangeError{"CigarettePaperTubeTax", "pieces", pieces, 0, 100_000_000_000}
	}
	if kind < 0 || kind > 1 {
		return 0, &RangeError{"CigarettePaperTubeTax", "kind", kind, 0, 1}
	}
	if length < 0 || length > 10_000 {
		return 0, &RangeError{"CigarettePaperTubeTax", "length", length, 0, 10_000}
	}
	return cigarettePaperTubeTax(pieces, kind, length), nil
}

func cigarettePaperTubeTax(pieces, kind, length int64) int64 {
	var units int64
	if length <= tobaccoLengthLimit/1_000 {
		units = pieces
	} else {
		units = pieces * ceilDiv(length, max(1, tobaccoLengthPiece/1_000))
	}
	var scaled int64
	if kind == 0 {
		scaled = ceilDiv(units, cigarettePaperStep) * cigarettePaperRate
	} else {
		scaled = ceilDiv(units, cigaretteTubeStep) * cigaretteTubeRate
	}
	return halfUp(scaled, microsPerCent)
}

// TobaccoByWeightTax computes the tax on tobacco sold by weight, part pounds in proportion.
//
// Law: IRC 5701(e), (f), (g); 27 CFR 40.25, 40.25a
//
// Arguments:
//   - pounds: Pounds removed, in hundredths (in hundredths: 12.5 is 1250)
//   - kind: Kind of tobacco (0 Snuff, 1 Chewing tobacco, 2 Pipe tobacco, 3 Roll-your-own tobacco)
func TobaccoByWeightTax(pounds, kind int64) (int64, error) {
	if pounds < 0 || pounds > 100_000_000_000 {
		return 0, &RangeError{"TobaccoByWeightTax", "pounds", pounds, 0, 100_000_000_000}
	}
	if kind < 0 || kind > 3 {
		return 0, &RangeError{"TobaccoByWeightTax", "kind", kind, 0, 3}
	}
	return tobaccoByWeightTax(pounds, kind), nil
}

func tobaccoByWeightTax(pounds, kind int64) int64 {
	var unitRate int64
	if kind == 0 {
		unitRate = snuffRate
	} else {
		if kind == 1 {
			unitRate = chewingTobaccoRate
		} else {
			if kind == 2 {
				unitRate = pipeTobaccoRate
			} else {
				unitRate = rollYourOwnRate
			}
		}
	}
	return halfUp(pounds*unitRate, microsPerCentHundredths)
}

// TobaccoOccupationalTax computes the yearly tax (July to June) on each premises of a tobacco
// manufacturer or export warehouse: $1,000, or $500 if last year's gross receipts were under $500,000.
// In the first year only the months from the start of business through June count.
//
// Law: IRC 5731, 4901(b); 27 CFR 40.31, 40.32
//
// Arguments:
//   - premises: Number of premises (whole number)
//   - months: Months from the month of starting through June: 12 for July or a renewal, 1 for June (whole number)
//   - size: Gross receipts in the last tax year (new qualifying businesses select the lower bracket) (0 $500000 or more, 1 Under $500000)
func TobaccoOccupationalTax(premises, months, size int64) (int64, error) {
	if premises < 0 || premises > 1_000_000 {
		return 0, &RangeError{"TobaccoOccupationalTax", "premises", premises, 0, 1_000_000}
	}
	if months < 1 || months > 12 {
		return 0, &RangeError{"TobaccoOccupationalTax", "months", months, 1, 12}
	}
	if size < 0 || size > 1 {
		return 0, &RangeError{"TobaccoOccupationalTax", "size", size, 0, 1}
	}
	return tobaccoOccupationalTax(premises, months, size), nil
}

func tobaccoOccupationalTax(premises, months, size int64) int64 {
	var yearly int64
	if size == 0 {
		yearly = tobaccoOccupationalRate
	} else {
		yearly = tobaccoOccupationalSmallTax
	}
	return halfUp(premises*yearly*months, 12)
}

// QuarterWages computes the part of a year's pay that is paid in one quarter, when the employee gets
// the same pay on every payday.
//
// Law: IRC 3111(b); Instructions for Form 941 (2026), line 5c
//
// Arguments:
//   - annualWages: One employee's pay for the year (cents)
//   - periods: Pay periods in the year (26 = every two weeks) (whole number)
//   - quarter: Quarter of the year (0 January to March, 1 April to June, 2 July to September, 3 October to December)
func QuarterWages(annualWages, periods, quarter int64) (int64, error) {
	if annualWages < 0 || annualWages > 10_000_000_000 {
		return 0, &RangeError{"QuarterWages", "annualWages", annualWages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"QuarterWages", "periods", periods, 1, 366}
	}
	if quarter < 0 || quarter > 3 {
		return 0, &RangeError{"QuarterWages", "quarter", quarter, 0, 3}
	}
	return quarterWages(annualWages, periods, quarter), nil
}

func quarterWages(annualWages, periods, quarter int64) int64 {
	return max(0, paidBefore(annualWages, periods, paydaysBefore(periods, quarter+1))-paidBefore(annualWages, periods, paydaysBefore(periods, quarter)))
}

// QuarterSocialSecurityWages computes the part of one quarter's pay that is still below the yearly
// Social Security wage base. This is the employee's share of line 5a of Form 941. Wages from a
// previous owner of the business count against the base.
//
// Law: IRC 3121(a)(1); Instructions for Form 941 (2026), line 5a
//
// Arguments:
//   - annualWages: One employee's pay for the year (cents)
//   - periods: Pay periods in the year (26 = every two weeks) (whole number)
//   - quarter: Quarter of the year (0 January to March, 1 April to June, 2 July to September, 3 October to December)
//   - predecessorWages: Paid to this employee earlier this year by the previous owner, if you took over the business and the employee came with it; otherwise 0 (cents)
func QuarterSocialSecurityWages(annualWages, periods, quarter, predecessorWages int64) (int64, error) {
	if annualWages < 0 || annualWages > 10_000_000_000 {
		return 0, &RangeError{"QuarterSocialSecurityWages", "annualWages", annualWages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"QuarterSocialSecurityWages", "periods", periods, 1, 366}
	}
	if quarter < 0 || quarter > 3 {
		return 0, &RangeError{"QuarterSocialSecurityWages", "quarter", quarter, 0, 3}
	}
	if predecessorWages < 0 || predecessorWages > 10_000_000_000 {
		return 0, &RangeError{"QuarterSocialSecurityWages", "predecessorWages", predecessorWages, 0, 10_000_000_000}
	}
	return quarterSocialSecurityWages(annualWages, periods, quarter, predecessorWages), nil
}

func quarterSocialSecurityWages(annualWages, periods, quarter, predecessorWages int64) int64 {
	return max(0, min(ssWageBase, predecessorWages+paidBefore(annualWages, periods, paydaysBefore(periods, quarter+1)))-min(ssWageBase, predecessorWages+paidBefore(annualWages, periods, paydaysBefore(periods, quarter))))
}

// YearFutaWages computes the first $7,000 of one employee's pay for the year, on which federal
// unemployment tax is due. It does not matter how the pay is split over the year. Wages from a
// previous owner of the business count against the $7,000.
//
// Law: IRC 3306(b)(1); Instructions for Form 940 (2026), line 7
//
// Arguments:
//   - annualWages: One employee's pay for the year (cents)
//   - predecessorWages: Paid to this employee earlier this year by the previous owner, if you took over the business and the employee came with it; otherwise 0 (cents)
func YearFutaWages(annualWages, predecessorWages int64) (int64, error) {
	if annualWages < 0 || annualWages > 10_000_000_000 {
		return 0, &RangeError{"YearFutaWages", "annualWages", annualWages, 0, 10_000_000_000}
	}
	if predecessorWages < 0 || predecessorWages > 10_000_000_000 {
		return 0, &RangeError{"YearFutaWages", "predecessorWages", predecessorWages, 0, 10_000_000_000}
	}
	return yearFutaWages(annualWages, predecessorWages), nil
}

func yearFutaWages(annualWages, predecessorWages int64) int64 {
	return min(annualWages, max(0, futaWageBase-predecessorWages))
}

// SocialSecurityEmployerQuarter computes the employer's own 6.2% on the Social Security wages of all
// employees for one quarter, rounded once.
//
// Law: IRC 3111(a); Instructions for Form 941 (2026), lines 5a and 7
//
// Arguments:
//   - taxableWages: Social Security wages of all employees in the quarter (cents)
func SocialSecurityEmployerQuarter(taxableWages int64) (int64, error) {
	if taxableWages < 0 || taxableWages > 1_000_000_000_000_000 {
		return 0, &RangeError{"SocialSecurityEmployerQuarter", "taxableWages", taxableWages, 0, 1_000_000_000_000_000}
	}
	return socialSecurityEmployerQuarter(taxableWages), nil
}

func socialSecurityEmployerQuarter(taxableWages int64) int64 {
	return halfUp(taxableWages*ssRateEmployer, rateScale)
}

// MedicareEmployerQuarter computes the employer's own 1.45% on the wages of all employees for one
// quarter, rounded once.
//
// Law: IRC 3111(b); Instructions for Form 941 (2026), lines 5c and 7
//
// Arguments:
//   - wages: Medicare wages of all employees in the quarter (cents)
func MedicareEmployerQuarter(wages int64) (int64, error) {
	if wages < 0 || wages > 1_000_000_000_000_000 {
		return 0, &RangeError{"MedicareEmployerQuarter", "wages", wages, 0, 1_000_000_000_000_000}
	}
	return medicareEmployerQuarter(wages), nil
}

func medicareEmployerQuarter(wages int64) int64 {
	return halfUp(wages*medicareRateEmployer, rateScale)
}

// SocialSecurityEmployerYear computes the employer's own 6.2% Social Security tax on the four
// quarterly returns of a year added up. Each return is rounded once, on the wages of all employees.
//
// Law: IRC 3111(a); Instructions for Form 941 (2026), lines 5a and 7
//
// Arguments:
//   - quarter1: Social Security wages of all employees, January to March (cents)
//   - quarter2: Social Security wages of all employees, April to June (cents)
//   - quarter3: Social Security wages of all employees, July to September (cents)
//   - quarter4: Social Security wages of all employees, October to December (cents)
//
// Applies only if:
//   - You file Form 941 every quarter. The IRS has not told you in writing to file Form 944 once a year (26 CFR 31.6011(a)-1(a)(5)(i))
func SocialSecurityEmployerYear(quarter1, quarter2, quarter3, quarter4 int64) (int64, error) {
	if quarter1 < 0 || quarter1 > 1_000_000_000_000_000 {
		return 0, &RangeError{"SocialSecurityEmployerYear", "quarter1", quarter1, 0, 1_000_000_000_000_000}
	}
	if quarter2 < 0 || quarter2 > 1_000_000_000_000_000 {
		return 0, &RangeError{"SocialSecurityEmployerYear", "quarter2", quarter2, 0, 1_000_000_000_000_000}
	}
	if quarter3 < 0 || quarter3 > 1_000_000_000_000_000 {
		return 0, &RangeError{"SocialSecurityEmployerYear", "quarter3", quarter3, 0, 1_000_000_000_000_000}
	}
	if quarter4 < 0 || quarter4 > 1_000_000_000_000_000 {
		return 0, &RangeError{"SocialSecurityEmployerYear", "quarter4", quarter4, 0, 1_000_000_000_000_000}
	}
	return socialSecurityEmployerYear(quarter1, quarter2, quarter3, quarter4), nil
}

func socialSecurityEmployerYear(quarter1, quarter2, quarter3, quarter4 int64) int64 {
	return socialSecurityEmployerQuarter(quarter1) + socialSecurityEmployerQuarter(quarter2) + socialSecurityEmployerQuarter(quarter3) + socialSecurityEmployerQuarter(quarter4)
}

// MedicareEmployerYear computes the employer's own 1.45% Medicare tax on the four quarterly returns of
// a year added up. Each return is rounded once, on the wages of all employees.
//
// Law: IRC 3111(b); Instructions for Form 941 (2026), lines 5c and 7
//
// Arguments:
//   - quarter1: Medicare wages of all employees, January to March (cents)
//   - quarter2: Medicare wages of all employees, April to June (cents)
//   - quarter3: Medicare wages of all employees, July to September (cents)
//   - quarter4: Medicare wages of all employees, October to December (cents)
//
// Applies only if:
//   - You file Form 941 every quarter. The IRS has not told you in writing to file Form 944 once a year (26 CFR 31.6011(a)-1(a)(5)(i))
func MedicareEmployerYear(quarter1, quarter2, quarter3, quarter4 int64) (int64, error) {
	if quarter1 < 0 || quarter1 > 1_000_000_000_000_000 {
		return 0, &RangeError{"MedicareEmployerYear", "quarter1", quarter1, 0, 1_000_000_000_000_000}
	}
	if quarter2 < 0 || quarter2 > 1_000_000_000_000_000 {
		return 0, &RangeError{"MedicareEmployerYear", "quarter2", quarter2, 0, 1_000_000_000_000_000}
	}
	if quarter3 < 0 || quarter3 > 1_000_000_000_000_000 {
		return 0, &RangeError{"MedicareEmployerYear", "quarter3", quarter3, 0, 1_000_000_000_000_000}
	}
	if quarter4 < 0 || quarter4 > 1_000_000_000_000_000 {
		return 0, &RangeError{"MedicareEmployerYear", "quarter4", quarter4, 0, 1_000_000_000_000_000}
	}
	return medicareEmployerYear(quarter1, quarter2, quarter3, quarter4), nil
}

func medicareEmployerYear(quarter1, quarter2, quarter3, quarter4 int64) int64 {
	return medicareEmployerQuarter(quarter1) + medicareEmployerQuarter(quarter2) + medicareEmployerQuarter(quarter3) + medicareEmployerQuarter(quarter4)
}

// FutaTaxYear computes the federal unemployment tax on Form 940: 6% less the 5.4% credit for state
// tax, plus any credit reduction, on the FUTA wages of all employees for the year, rounded once.
//
// Law: IRC 3301, 3302(a)-(c), 3306(b)(1); Instructions for Form 940 (2026), lines 7, 8 and 11
//
// Arguments:
//   - futaWages: FUTA wages of all employees for the year, at most $7,000 each (cents)
//   - creditReduction: Credit reduction rate for the state, per 100,000 of wages (0 for Florida in 2026) (per 100,000: 1% is 1000)
func FutaTaxYear(futaWages, creditReduction int64) (int64, error) {
	if futaWages < 0 || futaWages > 1_000_000_000_000_000 {
		return 0, &RangeError{"FutaTaxYear", "futaWages", futaWages, 0, 1_000_000_000_000_000}
	}
	if creditReduction < 0 || creditReduction > 5_400 {
		return 0, &RangeError{"FutaTaxYear", "creditReduction", creditReduction, 0, 5_400}
	}
	return futaTaxYear(futaWages, creditReduction), nil
}

func futaTaxYear(futaWages, creditReduction int64) int64 {
	return halfUp(futaWages*(futaRate-(futaCreditRate-creditReduction)), rateScale)
}

// YearSocialSecurityWithheld computes the Social Security tax withheld from one employee in a year:
// every paycheck's rounded amount added up, for equal pay on every payday.
//
// Law: IRC 3101(a), 3121(a)(1); 26 CFR 31.3102-1(d)
//
// Arguments:
//   - annualWages: One employee's pay for the year (cents)
//   - periods: Pay periods in the year (26 = every two weeks) (whole number)
//   - predecessorWages: Paid to this employee earlier this year by the previous owner, if you took over the business and the employee came with it; otherwise 0 (cents)
func YearSocialSecurityWithheld(annualWages, periods, predecessorWages int64) (int64, error) {
	if annualWages < 0 || annualWages > 10_000_000_000 {
		return 0, &RangeError{"YearSocialSecurityWithheld", "annualWages", annualWages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"YearSocialSecurityWithheld", "periods", periods, 1, 366}
	}
	if predecessorWages < 0 || predecessorWages > 10_000_000_000 {
		return 0, &RangeError{"YearSocialSecurityWithheld", "predecessorWages", predecessorWages, 0, 10_000_000_000}
	}
	return yearSocialSecurityWithheld(annualWages, periods, predecessorWages), nil
}

func yearSocialSecurityWithheld(annualWages, periods, predecessorWages int64) int64 {
	var sum int64
	for payday := range periods {
		sum += socialSecurityEmployee(payOf(annualWages, periods, payday), paidBefore(annualWages, periods, payday)+predecessorWages)
	}
	return sum
}

// YearMedicareWithheld computes the Medicare tax withheld from one employee in a year: every
// paycheck's rounded amount added up, for equal pay on every payday.
//
// Law: IRC 3101(b)(1); 26 CFR 31.3102-1(d)
//
// Arguments:
//   - annualWages: One employee's pay for the year (cents)
//   - periods: Pay periods in the year (26 = every two weeks) (whole number)
func YearMedicareWithheld(annualWages, periods int64) (int64, error) {
	if annualWages < 0 || annualWages > 10_000_000_000 {
		return 0, &RangeError{"YearMedicareWithheld", "annualWages", annualWages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"YearMedicareWithheld", "periods", periods, 1, 366}
	}
	return yearMedicareWithheld(annualWages, periods), nil
}

func yearMedicareWithheld(annualWages, periods int64) int64 {
	var sum int64
	for payday := range periods {
		sum += medicareEmployee(payOf(annualWages, periods, payday))
	}
	return sum
}

// YearAdditionalMedicareWithheld computes the Additional Medicare Tax withheld from one employee in a
// year: every paycheck's rounded amount added up, for equal pay on every payday.
//
// Law: IRC 3101(b)(2), 3102(f)(1)
//
// Arguments:
//   - annualWages: One employee's pay for the year (cents)
//   - periods: Pay periods in the year (26 = every two weeks) (whole number)
//   - predecessorWages: Paid to this employee earlier this year by the previous owner, if you took over the business and the employee came with it; otherwise 0 (cents)
func YearAdditionalMedicareWithheld(annualWages, periods, predecessorWages int64) (int64, error) {
	if annualWages < 0 || annualWages > 10_000_000_000 {
		return 0, &RangeError{"YearAdditionalMedicareWithheld", "annualWages", annualWages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"YearAdditionalMedicareWithheld", "periods", periods, 1, 366}
	}
	if predecessorWages < 0 || predecessorWages > 10_000_000_000 {
		return 0, &RangeError{"YearAdditionalMedicareWithheld", "predecessorWages", predecessorWages, 0, 10_000_000_000}
	}
	return yearAdditionalMedicareWithheld(annualWages, periods, predecessorWages), nil
}

func yearAdditionalMedicareWithheld(annualWages, periods, predecessorWages int64) int64 {
	var sum int64
	for payday := range periods {
		sum += additionalMedicareWithheld(payOf(annualWages, periods, payday), paidBefore(annualWages, periods, payday)+predecessorWages)
	}
	return sum
}

// YearIncomeTaxWithheld computes the federal income tax withheld from one employee in a year: every
// paycheck's rounded amount added up, for equal pay on every payday.
//
// Law: IRC 3402(a); IRS Pub. 15-T (2026), Worksheet 1A
//
// Arguments:
//   - annualWages: One employee's pay for the year (cents)
//   - periods: Pay periods in the year (26 = every two weeks) (whole number)
//   - status: Filing status, Form W-4 Step 1(c) (0 Single or married filing separately, 1 Married filing jointly, 2 Head of household)
//   - box: 1 if the box in Form W-4 Step 2 is checked (0 no, 1 yes)
//   - otherIncome: Form W-4 Step 4(a), other income, per year (cents)
//   - deductions: Form W-4 Step 4(b), deductions, per year (cents)
//   - credits: Form W-4 Step 3, dependents and credits, per year (cents)
//   - extra: Form W-4 Step 4(c), extra withholding each pay period (cents)
//
// Applies only if:
//   - The employee has not claimed to be exempt from income tax withholding for this year (IRC 3402(n))
func YearIncomeTaxWithheld(annualWages, periods, status, box, otherIncome, deductions, credits, extra int64) (int64, error) {
	if annualWages < 0 || annualWages > 10_000_000_000 {
		return 0, &RangeError{"YearIncomeTaxWithheld", "annualWages", annualWages, 0, 10_000_000_000}
	}
	if periods < 1 || periods > 366 {
		return 0, &RangeError{"YearIncomeTaxWithheld", "periods", periods, 1, 366}
	}
	if status < 0 || status > 2 {
		return 0, &RangeError{"YearIncomeTaxWithheld", "status", status, 0, 2}
	}
	if box < 0 || box > 1 {
		return 0, &RangeError{"YearIncomeTaxWithheld", "box", box, 0, 1}
	}
	if otherIncome < 0 || otherIncome > 10_000_000_000 {
		return 0, &RangeError{"YearIncomeTaxWithheld", "otherIncome", otherIncome, 0, 10_000_000_000}
	}
	if deductions < 0 || deductions > 10_000_000_000 {
		return 0, &RangeError{"YearIncomeTaxWithheld", "deductions", deductions, 0, 10_000_000_000}
	}
	if credits < 0 || credits > 10_000_000_000 {
		return 0, &RangeError{"YearIncomeTaxWithheld", "credits", credits, 0, 10_000_000_000}
	}
	if extra < 0 || extra > 10_000_000_000 {
		return 0, &RangeError{"YearIncomeTaxWithheld", "extra", extra, 0, 10_000_000_000}
	}
	return yearIncomeTaxWithheld(annualWages, periods, status, box, otherIncome, deductions, credits, extra), nil
}

func yearIncomeTaxWithheld(annualWages, periods, status, box, otherIncome, deductions, credits, extra int64) int64 {
	var sum int64
	for payday := range periods {
		sum += federalIncomeTaxWithheld(payOf(annualWages, periods, payday), periods, status, box, otherIncome, deductions, credits, extra, 0)
	}
	return sum
}

// AcaPaymentNoCoverageYear computes the payment for 2026 of an employer that did not offer health
// coverage: one monthly payment for each month in which a full-time employee was certified as having a
// subsidized plan, for the same number of full-time employees in each of these months. Zero without
// such a month, and zero if last year's average was below 50.
//
// Law: IRC 4980H(a), (c)(1), (c)(2)(D); Rev. Proc. 2025-26; Rev. Proc. 2026-22
//
// Arguments:
//   - fullTime: Full-time employees (30 hours a week or more) in each of these months (whole number)
//   - averageLastYear: Average number of full-time employees last year, with part-time hours counted as full-time equivalents, rounded down (whole number)
//   - months: Months of 2026 without an offer of coverage in which the Marketplace certified to the employer that a full-time employee had a subsidized plan (whole number)
func AcaPaymentNoCoverageYear(fullTime, averageLastYear, months int64) (int64, error) {
	if fullTime < 0 || fullTime > 5_000_000 {
		return 0, &RangeError{"AcaPaymentNoCoverageYear", "fullTime", fullTime, 0, 5_000_000}
	}
	if averageLastYear < 0 || averageLastYear > 5_000_000 {
		return 0, &RangeError{"AcaPaymentNoCoverageYear", "averageLastYear", averageLastYear, 0, 5_000_000}
	}
	if months < 0 || months > 12 {
		return 0, &RangeError{"AcaPaymentNoCoverageYear", "months", months, 0, 12}
	}
	return acaPaymentNoCoverageYear(fullTime, averageLastYear, months), nil
}

func acaPaymentNoCoverageYear(fullTime, averageLastYear, months int64) int64 {
	if acaIsLargeEmployer(averageLastYear*12, 0, 0, 0, 0) == 1 {
		return acaPaymentNoCoverage(fullTime, 0) * months
	}
	return 0
}

// FederalInstallmentFromLastYear computes a quarter of the tax on last year's return, rounded up to a
// cent. A corporation that pays this on each of the four dates owes no addition to tax for
// underpayment, whatever this year's tax turns out to be.
//
// Law: IRC 6655(c)(1), (d)(1)
//
// Arguments:
//   - priorTax: Total tax shown on last year's federal return (cents)
//
// Applies only if:
//   - Last year had 12 months, and the corporation filed a return for it that showed a tax (IRC 6655(d)(1), last sentence)
//   - The corporation, with any predecessor, had less than $1,000,000 of taxable income in each of the last three years (IRC 6655(d)(2)(A), (g)(2))
func FederalInstallmentFromLastYear(priorTax int64) (int64, error) {
	if priorTax < 0 || priorTax > 1_000_000_000_000 {
		return 0, &RangeError{"FederalInstallmentFromLastYear", "priorTax", priorTax, 0, 1_000_000_000_000}
	}
	return federalInstallmentFromLastYear(priorTax), nil
}

func federalInstallmentFromLastYear(priorTax int64) int64 {
	return ceilDiv(priorTax*estimatedInstallmentShare, rateScale)
}
