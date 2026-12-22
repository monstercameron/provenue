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

// FederalIncomeTaxWithheld computes federal income tax to withhold from one paycheck by the percentage
// method for automated payroll, for a 2020 or later Form W-4. The worksheet is evaluated exactly and
// rounded once, to the nearest cent.
//
// Law: IRC 3402(a); IRS Pub. 15-T (2026), Worksheet 1A
func FederalIncomeTaxWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra int64) (int64, error) {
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
	return federalIncomeTaxWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra), nil
}

func federalIncomeTaxWithheld(wages, periods, status, box, otherIncome, deductions, credits, extra int64) int64 {
	annual := adjustedAnnualWage(wages, periods, status, box, otherIncome, deductions)
	tentative := tentativeAnnual(annual, status, box)
	afterCredits := max(0, tentative-credits*rateScale)
	return halfUp(afterCredits, periods*rateScale) + extra
}

// FederalIncomeTaxWithheldWholeDollars computes federal income tax to withhold from one paycheck,
// rounded to the nearest whole dollar as Pub. 15-T permits when an employer does so consistently.
//
// Law: IRC 3402(a); IRS Pub. 15-T (2026), Introduction (Rounding) and Worksheet 1A
func FederalIncomeTaxWithheldWholeDollars(wages, periods, status, box, otherIncome, deductions, credits, extra int64) (int64, error) {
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
	return federalIncomeTaxWithheldWholeDollars(wages, periods, status, box, otherIncome, deductions, credits, extra), nil
}

func federalIncomeTaxWithheldWholeDollars(wages, periods, status, box, otherIncome, deductions, credits, extra int64) int64 {
	annual := adjustedAnnualWage(wages, periods, status, box, otherIncome, deductions)
	tentative := tentativeAnnual(annual, status, box)
	afterCredits := max(0, tentative-credits*rateScale)
	return halfUp(afterCredits, periods*rateScale*100)*100 + extra
}

// FederalIncomeTaxWithheldOldForm computes federal income tax to withhold from one paycheck for an
// employee whose Form W-4 is from 2019 or earlier and still counts allowances. Evaluated exactly and
// rounded once, to the nearest cent.
//
// Law: IRC 3402(a); IRS Pub. 15-T (2026), Worksheet 1A, lines 1j to 1l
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
func SupplementalWageWithheld(payment, ytdSupplemental int64) (int64, error) {
	if payment < 0 || payment > 10_000_000_000 {
		return 0, &RangeError{"SupplementalWageWithheld", "payment", payment, 0, 10_000_000_000}
	}
	if ytdSupplemental < 0 || ytdSupplemental > 1_000_000_000_000 {
		return 0, &RangeError{"SupplementalWageWithheld", "ytdSupplemental", ytdSupplemental, 0, 1_000_000_000_000}
	}
	return supplementalWageWithheld(payment, ytdSupplemental), nil
}

func supplementalWageWithheld(payment, ytdSupplemental int64) int64 {
	under := min(payment, max(0, supplementalHighFrom-ytdSupplemental))
	over := min(payment, max(0, payment+ytdSupplemental-supplementalHighFrom))
	return halfUp(under*supplementalRate+over*supplementalHighRate, rateScale)
}

// BackupWithholding computes the 24% withheld from a reportable payment when the payee gave no valid
// taxpayer number.
//
// Law: IRC 3406(a)(1)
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
// the wage base less wages that already bore Social Security tax.
//
// Law: IRC 1401(a), 1402(b)(1)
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
	covered := min(netEarnings, max(0, ssWageBase-ssWages))
	return halfUp(covered*selfEmploymentSsRate, rateScale)
}

// SelfEmploymentMedicare computes the 2.9% part of self-employment tax, on all net earnings.
//
// Law: IRC 1401(b)(1)
func SelfEmploymentMedicare(netEarnings int64) (int64, error) {
	if netEarnings < 0 || netEarnings > 1_000_000_000_000 {
		return 0, &RangeError{"SelfEmploymentMedicare", "netEarnings", netEarnings, 0, 1_000_000_000_000}
	}
	return selfEmploymentMedicare(netEarnings), nil
}

func selfEmploymentMedicare(netEarnings int64) int64 {
	return halfUp(netEarnings*selfEmploymentMedicareRate, rateScale)
}

// FederalCorporateIncomeTax computes the 21% federal income tax on a C corporation's taxable income.
// Zero for a loss.
//
// Law: IRC 11(b)
func FederalCorporateIncomeTax(taxableIncome int64) (int64, error) {
	if taxableIncome < -1_000_000_000_000 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"FederalCorporateIncomeTax", "taxableIncome", taxableIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	return federalCorporateIncomeTax(taxableIncome), nil
}

func federalCorporateIncomeTax(taxableIncome int64) int64 {
	return halfUp(max(0, taxableIncome)*corporateRate, rateScale)
}

// StockRepurchaseExcise computes the 1% excise tax on a listed corporation's net stock repurchases for
// the year.
//
// Law: IRC 4501(a), (c)(3)
func StockRepurchaseExcise(repurchased int64) (int64, error) {
	if repurchased < 0 || repurchased > 1_000_000_000_000 {
		return 0, &RangeError{"StockRepurchaseExcise", "repurchased", repurchased, 0, 1_000_000_000_000}
	}
	return stockRepurchaseExcise(repurchased), nil
}

func stockRepurchaseExcise(repurchased int64) int64 {
	return halfUp(repurchased*stockRepurchaseRate, rateScale)
}

// AccumulatedEarningsTax computes the 20% tax on a C corporation's income retained beyond the
// reasonable needs of the business.
//
// Law: IRC 531, 535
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
// plus 30% of adjusted taxable income plus floor plan interest, at most the interest paid. Small
// businesses under the gross receipts test are exempt from this limit.
//
// Law: IRC 163(j)(1)
func BusinessInterestAllowed(interestPaid, interestIncome, adjustedIncome, floorPlan int64) (int64, error) {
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
	return businessInterestAllowed(interestPaid, interestIncome, adjustedIncome, floorPlan), nil
}

func businessInterestAllowed(interestPaid, interestIncome, adjustedIncome, floorPlan int64) int64 {
	return min(interestPaid, interestIncome+halfUp(max(0, adjustedIncome)*interestLimitRate, rateScale)+floorPlan)
}

// CorporateCharitableDeduction computes charitable gifts a corporation may deduct this year: gifts up
// to 10% of taxable income, less a floor of 1% of taxable income.
//
// Law: IRC 170(b)(2)(A)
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
// the business.
//
// Law: IRC 179(b)(1)-(3); Rev. Proc. 2025-32, sec. 4.24
func Section179Allowed(cost, businessIncome int64) (int64, error) {
	if cost < 0 || cost > 1_000_000_000_000 {
		return 0, &RangeError{"Section179Allowed", "cost", cost, 0, 1_000_000_000_000}
	}
	if businessIncome < -1_000_000_000_000 || businessIncome > 1_000_000_000_000 {
		return 0, &RangeError{"Section179Allowed", "businessIncome", businessIncome, -1_000_000_000_000, 1_000_000_000_000}
	}
	return section179Allowed(cost, businessIncome), nil
}

func section179Allowed(cost, businessIncome int64) int64 {
	return max(0, min(min(cost, businessIncome), max(0, section179Max-max(0, cost-section179PhaseOutFrom))))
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

// StandardDeduction computes the basic 2026 standard deduction by filing status, without the
// additional amounts for age or blindness.
//
// Law: IRC 63(c)(2); Rev. Proc. 2025-32, sec. 4.14
func StandardDeduction(status int64) (int64, error) {
	if status < 0 || status > 3 {
		return 0, &RangeError{"StandardDeduction", "status", status, 0, 3}
	}
	return standardDeduction(status), nil
}

func standardDeduction(status int64) int64 {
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

// QbiDeductionBelowThreshold computes the owner's 20% deduction for qualified business income when
// taxable income is at or below the yearly threshold, so that the wage and property limits do not
// apply: the lesser of 20% of business income and 20% of taxable income less net capital gain, but at
// least $400 when active business income is $1,000 or more.
//
// Law: IRC 199A(a), (b)(3)(A), (i)
func QbiDeductionBelowThreshold(businessIncome, taxableIncome, capitalGain int64) (int64, error) {
	if businessIncome < 0 || businessIncome > 1_000_000_000_000 {
		return 0, &RangeError{"QbiDeductionBelowThreshold", "businessIncome", businessIncome, 0, 1_000_000_000_000}
	}
	if taxableIncome < 0 || taxableIncome > 1_000_000_000_000 {
		return 0, &RangeError{"QbiDeductionBelowThreshold", "taxableIncome", taxableIncome, 0, 1_000_000_000_000}
	}
	if capitalGain < 0 || capitalGain > 1_000_000_000_000 {
		return 0, &RangeError{"QbiDeductionBelowThreshold", "capitalGain", capitalGain, 0, 1_000_000_000_000}
	}
	return qbiDeductionBelowThreshold(businessIncome, taxableIncome, capitalGain), nil
}

func qbiDeductionBelowThreshold(businessIncome, taxableIncome, capitalGain int64) int64 {
	deduction := min(halfUp(businessIncome*qbiRate, rateScale), halfUp(max(0, taxableIncome-capitalGain)*qbiRate, rateScale))
	if qbiMinimumFrom <= businessIncome {
		return max(deduction, qbiMinimumDeduction)
	}
	return deduction
}

// QbiThreshold computes the 2026 taxable income up to which the simple qualified business income
// deduction applies.
//
// Law: IRC 199A(e)(2); Rev. Proc. 2025-32, sec. 4.26
func QbiThreshold(status int64) (int64, error) {
	if status < 0 || status > 3 {
		return 0, &RangeError{"QbiThreshold", "status", status, 0, 3}
	}
	return qbiThreshold(status), nil
}

func qbiThreshold(status int64) int64 {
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
// coverage or may owe a payment.
//
// Law: IRC 4980H(c)(2)(A), (E); 26 CFR 54.4980H-2(b)(1)
func AcaAverageEmployees(fullTimeMonths, partTimeHours int64) (int64, error) {
	if fullTimeMonths < 0 || fullTimeMonths > 60_000_000 {
		return 0, &RangeError{"AcaAverageEmployees", "fullTimeMonths", fullTimeMonths, 0, 60_000_000}
	}
	if partTimeHours < 0 || partTimeHours > 10_000_000_000 {
		return 0, &RangeError{"AcaAverageEmployees", "partTimeHours", partTimeHours, 0, 10_000_000_000}
	}
	return acaAverageEmployees(fullTimeMonths, partTimeHours), nil
}

func acaAverageEmployees(fullTimeMonths, partTimeHours int64) int64 {
	return (fullTimeMonths*acaHoursPerFte + partTimeHours) / (acaHoursPerFte * 12)
}

// AcaIsLargeEmployer computes 1 if last year's average was at least 50 full-time employees and
// equivalents, so that the employer must offer health coverage or may owe a payment; otherwise 0.
//
// Law: IRC 4980H(c)(2)(A), (E); 26 CFR 54.4980H-2(b)(1)
func AcaIsLargeEmployer(fullTimeMonths, partTimeHours int64) (int64, error) {
	if fullTimeMonths < 0 || fullTimeMonths > 60_000_000 {
		return 0, &RangeError{"AcaIsLargeEmployer", "fullTimeMonths", fullTimeMonths, 0, 60_000_000}
	}
	if partTimeHours < 0 || partTimeHours > 10_000_000_000 {
		return 0, &RangeError{"AcaIsLargeEmployer", "partTimeHours", partTimeHours, 0, 10_000_000_000}
	}
	return acaIsLargeEmployer(fullTimeMonths, partTimeHours), nil
}

func acaIsLargeEmployer(fullTimeMonths, partTimeHours int64) int64 {
	if acaLargeEmployerSize <= acaAverageEmployees(fullTimeMonths, partTimeHours) {
		return 1
	}
	return 0
}

// AcaPaymentNoCoverage computes the payment for one month in which a large employer did not offer
// coverage to at least 95% of full-time employees and at least one of them got a premium tax credit:
// one-twelfth of $3,340 for each full-time employee after the first 30.
//
// Law: IRC 4980H(a), (c)(1), (c)(2)(D); Rev. Proc. 2025-26
func AcaPaymentNoCoverage(fullTime int64) (int64, error) {
	if fullTime < 0 || fullTime > 5_000_000 {
		return 0, &RangeError{"AcaPaymentNoCoverage", "fullTime", fullTime, 0, 5_000_000}
	}
	return acaPaymentNoCoverage(fullTime), nil
}

func acaPaymentNoCoverage(fullTime int64) int64 {
	return halfUp(max(0, fullTime-acaFreeEmployees)*acaPaymentA, 12)
}

// AcaPaymentInadequateCoverage computes the payment for one month in which a large employer offered
// coverage but some full-time employees got a premium tax credit instead: one-twelfth of $5,010 for
// each of them, never more than the payment for offering no coverage at all.
//
// Law: IRC 4980H(b); Rev. Proc. 2025-26
func AcaPaymentInadequateCoverage(fullTime, credited int64) (int64, error) {
	if fullTime < 0 || fullTime > 5_000_000 {
		return 0, &RangeError{"AcaPaymentInadequateCoverage", "fullTime", fullTime, 0, 5_000_000}
	}
	if credited < 0 || credited > 5_000_000 {
		return 0, &RangeError{"AcaPaymentInadequateCoverage", "credited", credited, 0, 5_000_000}
	}
	return acaPaymentInadequateCoverage(fullTime, credited), nil
}

func acaPaymentInadequateCoverage(fullTime, credited int64) int64 {
	return min(halfUp(credited*acaPaymentB, 12), acaPaymentNoCoverage(fullTime))
}

// LateDepositPenalty computes the penalty for depositing payroll taxes late: 2% up to 5 days, 5% up to
// 15 days, 10% after that. The 15% rate after an IRS demand is not included.
//
// Law: IRC 6656(a), (b)(1)(A)
func LateDepositPenalty(deposit, daysLate int64) (int64, error) {
	if deposit < 0 || deposit > 1_000_000_000_000 {
		return 0, &RangeError{"LateDepositPenalty", "deposit", deposit, 0, 1_000_000_000_000}
	}
	if daysLate < 0 || daysLate > 36_500 {
		return 0, &RangeError{"LateDepositPenalty", "daysLate", daysLate, 0, 36_500}
	}
	return lateDepositPenalty(deposit, daysLate), nil
}

func lateDepositPenalty(deposit, daysLate int64) int64 {
	var rate int64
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
	return halfUp(deposit*rate, rateScale)
}

// SelfEmploymentTax computes Social Security (12.4%) and Medicare (2.9%) tax on 92.35% of an owner's
// business profit, computed exactly and rounded once. The 0.9% Additional Medicare Tax is separate.
//
// Law: IRC 1401, 1402; 26 CFR 301.6313-1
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
// standard deduction and the qualified business income deduction; never below zero.
//
// Law: IRC 63(b), (c); 164(f)
func OwnerTaxableIncome(income, seTax, qbiDeduction, status int64) (int64, error) {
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
	return ownerTaxableIncome(income, seTax, qbiDeduction, status), nil
}

func ownerTaxableIncome(income, seTax, qbiDeduction, status int64) int64 {
	return max(0, income-halfUp(seTax, 2)-standardDeduction(status)-qbiDeduction)
}

// QualifiedBusinessIncome computes a sole owner's business profit less the deductible half of the
// self-employment tax; never below zero. Health insurance and retirement deductions of the owner are
// not included. A partner or an S corporation shareholder starts from the income reported on Schedule
// K-1 instead.
//
// Law: IRC 199A(c)(1), 164(f); 26 CFR 1.199A-3(b)(1)(vi)
func QualifiedBusinessIncome(profit, seTax int64) (int64, error) {
	if profit < -1_000_000_000_000 || profit > 1_000_000_000_000 {
		return 0, &RangeError{"QualifiedBusinessIncome", "profit", profit, -1_000_000_000_000, 1_000_000_000_000}
	}
	if seTax < 0 || seTax > 1_000_000_000_000 {
		return 0, &RangeError{"QualifiedBusinessIncome", "seTax", seTax, 0, 1_000_000_000_000}
	}
	return qualifiedBusinessIncome(profit, seTax), nil
}

func qualifiedBusinessIncome(profit, seTax int64) int64 {
	return max(0, profit-halfUp(seTax, 2))
}
