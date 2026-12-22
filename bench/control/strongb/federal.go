// Package strongb computes a set of 2026 federal, Florida and Miami-Dade taxes.
//
// It is one of the control implementations described in bench/control/SPEC.md: ordinary Go with unit tests and no proofs.
// All money is int64 cents. Every tax is computed exactly and rounded once, half up, unless a comment says otherwise.
// This is a research project, not tax advice.
package strongb

// Federal payroll constants for 2026, in cents.
const (
	socialSecurityWageBase     = 184_500_00   // FR Doc. 2025-19763
	additionalMedicareFloor    = 200_000_00   // 26 U.S.C. 3102(f)(1)
	supplementalMandatoryFloor = 1_000_000_00 // 26 CFR 31.3402(g)-1(a)(2)
	futaWageBase               = 7_000_00     // 26 U.S.C. 3306(b)(1)
	selfEmploymentMinimum      = 400_00       // 26 U.S.C. 1402(b)(2)
	withholdingLine1gJoint     = 12_900_00    // Pub. 15-T Worksheet 1A, line 1g
	withholdingLine1gOther     = 8_600_00
)

// Annual percentage method tables, IRS Pub. 15-T (2026) page 12. Index: 0 single or married separately, 1 joint, 2 head of household.
var withholdingStandard = [3][]bracket{
	{{0, 0, 0}, {7_500_00, 0, 10}, {19_900_00, 1_240_00, 12}, {57_900_00, 5_800_00, 22}, {113_200_00, 17_966_00, 24},
		{209_275_00, 41_024_00, 32}, {263_725_00, 58_448_00, 35}, {648_100_00, 192_979_25, 37}},
	{{0, 0, 0}, {19_300_00, 0, 10}, {44_100_00, 2_480_00, 12}, {120_100_00, 11_600_00, 22}, {230_700_00, 35_932_00, 24},
		{422_850_00, 82_048_00, 32}, {531_750_00, 116_896_00, 35}, {788_000_00, 206_583_50, 37}},
	{{0, 0, 0}, {15_550_00, 0, 10}, {33_250_00, 1_770_00, 12}, {83_000_00, 7_740_00, 22}, {121_250_00, 16_155_00, 24},
		{217_300_00, 39_207_00, 32}, {271_750_00, 56_631_00, 35}, {656_150_00, 191_171_00, 37}},
}

// The same page's right-hand tables, used when the Form W-4 Step 2 box is checked. Printed constants, not halves of the others.
var withholdingStep2 = [3][]bracket{
	{{0, 0, 0}, {8_050_00, 0, 10}, {14_250_00, 620_00, 12}, {33_250_00, 2_900_00, 22}, {60_900_00, 8_983_00, 24},
		{108_938_00, 20_512_00, 32}, {136_163_00, 29_224_00, 35}, {328_350_00, 96_489_63, 37}},
	{{0, 0, 0}, {16_100_00, 0, 10}, {28_500_00, 1_240_00, 12}, {66_500_00, 5_800_00, 22}, {121_800_00, 17_966_00, 24},
		{217_875_00, 41_024_00, 32}, {272_325_00, 58_448_00, 35}, {400_450_00, 103_291_75, 37}},
	{{0, 0, 0}, {12_075_00, 0, 10}, {20_925_00, 885_00, 12}, {45_800_00, 3_870_00, 22}, {64_925_00, 8_077_50, 24},
		{112_950_00, 19_603_50, 32}, {140_175_00, 28_315_50, 35}, {332_375_00, 95_585_50, 37}},
}

// Form 1040-ES (2026) Tax Rate Schedules. Index: 0 single, 1 joint, 2 head of household, 3 married separately.
var incomeTaxSchedules = [4][]bracket{
	{{0, 0, 10}, {12_400_00, 1_240_00, 12}, {50_400_00, 5_800_00, 22}, {105_700_00, 17_966_00, 24},
		{201_775_00, 41_024_00, 32}, {256_225_00, 58_448_00, 35}, {640_600_00, 192_979_25, 37}},
	{{0, 0, 10}, {24_800_00, 2_480_00, 12}, {100_800_00, 11_600_00, 22}, {211_400_00, 35_932_00, 24},
		{403_550_00, 82_048_00, 32}, {512_450_00, 116_896_00, 35}, {768_700_00, 206_583_50, 37}},
	{{0, 0, 10}, {17_700_00, 1_770_00, 12}, {67_450_00, 7_740_00, 22}, {105_700_00, 16_155_00, 24},
		{201_750_00, 39_207_00, 32}, {256_200_00, 56_631_00, 35}, {640_600_00, 191_171_00, 37}},
	{{0, 0, 10}, {12_400_00, 1_240_00, 12}, {50_400_00, 5_800_00, 22}, {105_700_00, 17_966_00, 24},
		{201_775_00, 41_024_00, 32}, {256_225_00, 58_448_00, 35}, {384_350_00, 103_291_75, 37}},
}

// FederalWithholding follows Pub. 15-T Worksheet 1A for a 2020-or-later Form W-4. status: 0 single or married separately,
// 1 joint, 2 head of household. dependents (Step 3), otherIncome (4a) and deductions (4b) are annual; extra (4c) is per period.
// The worksheet lines are kept as exact fractions and the result is rounded once to the cent.
func FederalWithholding(wages, periodsPerYear int64, status int, step2 bool, dependents, otherIncome, deductions, extra int64) int64 {
	annual := annualWithholding(wages, periodsPerYear, status, step2, dependents, otherIncome, deductions)
	return divHalfUp(annual, 100*periodsPerYear) + extra
}

// annualWithholding is line 3c times the number of pay periods, exactly, in hundredths of a cent. Lines 2h and 3b divide by the
// same number, so the credit can be subtracted before the division.
func annualWithholding(wages, periodsPerYear int64, status int, step2 bool, dependents, otherIncome, deductions int64) int64 {
	table, line1g := withholdingStandard[status], int64(withholdingLine1gOther)
	if status == 1 {
		line1g = withholdingLine1gJoint
	}
	if step2 {
		table, line1g = withholdingStep2[status], 0
	}
	adjusted := max(0, wages*periodsPerYear+otherIncome-deductions-line1g)
	return max(0, scheduleTax(table, adjusted)-dependents*100)
}

// SocialSecurityEmployee is the 6.2% employee tax on one paycheck, up to the yearly wage base (26 U.S.C. 3101(a)).
func SocialSecurityEmployee(wages, ytdWages int64) int64 {
	return divHalfUp(underCap(wages, ytdWages, socialSecurityWageBase)*62, 1000)
}

// MedicareEmployee is the 1.45% employee tax on one paycheck (26 U.S.C. 3101(b)(1)).
func MedicareEmployee(wages int64) int64 {
	return divHalfUp(wages*145, 10_000)
}

// AdditionalMedicareWithheld is the 0.9% the employer withholds on wages above $200,000 in the year (26 U.S.C. 3102(f)).
func AdditionalMedicareWithheld(wages, ytdWages int64) int64 {
	return divHalfUp(overThreshold(wages, ytdWages, additionalMedicareFloor)*9, 1000)
}

// SupplementalWithheld applies the optional 22% flat rate, and the mandatory 37% to the part of the payment that takes the
// year's supplemental wages above $1,000,000.
func SupplementalWithheld(payment, ytdSupplemental int64) int64 {
	over := overThreshold(payment, ytdSupplemental, supplementalMandatoryFloor)
	return divHalfUp(over*37+(payment-over)*22, 100)
}

// FUTAEmployer is 0.6% (6.0% less the full 5.4% credit) of the first $7,000 paid to the employee in the year.
func FUTAEmployer(wages, ytdWages int64) int64 {
	return divHalfUp(underCap(wages, ytdWages, futaWageBase)*6, 1000)
}

// SelfEmploymentTax is 12.4% (up to the wage base left after wages) plus 2.9% of 92.35% of net profit. Nothing is due when the
// exact net earnings are less than $400. The two parts are added before the single rounding.
func SelfEmploymentTax(netProfit, socialSecurityWages int64) int64 {
	const unit = 10_000 // net earnings are held in ten-thousandths of a cent, which makes the 92.35% exact
	net := netProfit * 9235
	if net < selfEmploymentMinimum*unit {
		return 0
	}
	room := max(0, socialSecurityWageBase-socialSecurityWages) * unit
	return divHalfUp(min(net, room)*124+net*29, 1000*unit)
}

// CorporateIncomeTax is 21% of taxable income (26 U.S.C. 11(b)); a loss gives no tax.
func CorporateIncomeTax(taxableIncome int64) int64 {
	return divHalfUp(max(0, taxableIncome)*21, 100)
}

// IndividualIncomeTax applies the 2026 rate schedules to ordinary taxable income. status: 0 single, 1 joint, 2 head of
// household, 3 married separately. It is the schedule amount, not the $50-band Tax Table amount used below $100,000.
func IndividualIncomeTax(taxableIncome int64, status int) int64 {
	return divHalfUp(scheduleTax(incomeTaxSchedules[status], max(0, taxableIncome)), 100)
}

// ACAPaymentA is one month of the employer payment under 26 U.S.C. 4980H(a): one twelfth of $3,340 for each full-time
// employee after the first 30. The caller has already established that the employer is a large employer that owes it.
func ACAPaymentA(fullTimeEmployees int64) int64 {
	return divHalfUp(max(0, fullTimeEmployees-30)*3_340_00, 12)
}
