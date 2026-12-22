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
// of the combined 15.3% rate (so 92.35% of profit), or zero if that is under $400.
//
// Law: IRC 1402(a)(12), 1402(b)(2)
func SelfEmploymentNetEarnings(profit int64) (int64, error) {
	if profit < 0 || profit > 1_000_000_000_000 {
		return 0, &RangeError{"SelfEmploymentNetEarnings", "profit", profit, 0, 1_000_000_000_000}
	}
	return selfEmploymentNetEarnings(profit), nil
}

func selfEmploymentNetEarnings(profit int64) int64 {
	net := halfUp(profit*(rateScale*2-(selfEmploymentSsRate+selfEmploymentMedicareRate)), rateScale*2)
	if selfEmploymentFloor <= net {
		return net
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
