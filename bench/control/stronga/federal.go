package stronga

const (
	socialSecurityWageBase    = 184_500_00   // SSA, 90 FR (FR Doc. 2025-19763)
	additionalMedicareFloor   = 200_000_00   // 26 U.S.C. 3102(f)(1), withholding
	supplementalMandatoryOver = 1_000_000_00 // 26 CFR 31.3402(g)-1(a)(2)
	unemploymentWageBase      = 7_000_00     // 26 U.S.C. 3306(b)(1); Florida uses the same
)

// Pub. 15-T (2026), page 12, annual percentage method, by status: 0 single or
// married filing separately, 1 married filing jointly, 2 head of household.
var withholdingStandard = [3][]bracket{
	{
		{0, 0, 0},
		{7_500_00, 0, 10},
		{19_900_00, 1_240_00, 12},
		{57_900_00, 5_800_00, 22},
		{113_200_00, 17_966_00, 24},
		{209_275_00, 41_024_00, 32},
		{263_725_00, 58_448_00, 35},
		{648_100_00, 192_979_25, 37},
	},
	{
		{0, 0, 0},
		{19_300_00, 0, 10},
		{44_100_00, 2_480_00, 12},
		{120_100_00, 11_600_00, 22},
		{230_700_00, 35_932_00, 24},
		{422_850_00, 82_048_00, 32},
		{531_750_00, 116_896_00, 35},
		{788_000_00, 206_583_50, 37},
	},
	{
		{0, 0, 0},
		{15_550_00, 0, 10},
		{33_250_00, 1_770_00, 12},
		{83_000_00, 7_740_00, 22},
		{121_250_00, 16_155_00, 24},
		{217_300_00, 39_207_00, 32},
		{271_750_00, 56_631_00, 35},
		{656_150_00, 191_171_00, 37},
	},
}

// The same page, right half: Form W-4 Step 2 box checked. The printed constants
// are used even where the IRS rounded a threshold to a whole dollar.
var withholdingStep2 = [3][]bracket{
	{
		{0, 0, 0},
		{8_050_00, 0, 10},
		{14_250_00, 620_00, 12},
		{33_250_00, 2_900_00, 22},
		{60_900_00, 8_983_00, 24},
		{108_938_00, 20_512_00, 32},
		{136_163_00, 29_224_00, 35},
		{328_350_00, 96_489_63, 37},
	},
	{
		{0, 0, 0},
		{16_100_00, 0, 10},
		{28_500_00, 1_240_00, 12},
		{66_500_00, 5_800_00, 22},
		{121_800_00, 17_966_00, 24},
		{217_875_00, 41_024_00, 32},
		{272_325_00, 58_448_00, 35},
		{400_450_00, 103_291_75, 37},
	},
	{
		{0, 0, 0},
		{12_075_00, 0, 10},
		{20_925_00, 885_00, 12},
		{45_800_00, 3_870_00, 22},
		{64_925_00, 8_077_50, 24},
		{112_950_00, 19_603_50, 32},
		{140_175_00, 28_315_50, 35},
		{332_375_00, 95_585_50, 37},
	},
}

// Form 1040-ES (2026) Tax Rate Schedules, by status: 0 single, 1 joint, 2 head
// of household, 3 married filing separately.
var incomeTaxBrackets = [4][]bracket{
	{
		{0, 0, 10},
		{12_400_00, 1_240_00, 12},
		{50_400_00, 5_800_00, 22},
		{105_700_00, 17_966_00, 24},
		{201_775_00, 41_024_00, 32},
		{256_225_00, 58_448_00, 35},
		{640_600_00, 192_979_25, 37},
	},
	{
		{0, 0, 10},
		{24_800_00, 2_480_00, 12},
		{100_800_00, 11_600_00, 22},
		{211_400_00, 35_932_00, 24},
		{403_550_00, 82_048_00, 32},
		{512_450_00, 116_896_00, 35},
		{768_700_00, 206_583_50, 37},
	},
	{
		{0, 0, 10},
		{17_700_00, 1_770_00, 12},
		{67_450_00, 7_740_00, 22},
		{105_700_00, 16_155_00, 24},
		{201_750_00, 39_207_00, 32},
		{256_200_00, 56_631_00, 35},
		{640_600_00, 191_171_00, 37},
	},
	{
		{0, 0, 10},
		{12_400_00, 1_240_00, 12},
		{50_400_00, 5_800_00, 22},
		{105_700_00, 17_966_00, 24},
		{201_775_00, 41_024_00, 32},
		{256_225_00, 58_448_00, 35},
		{384_350_00, 103_291_75, 37},
	},
}

// FederalWithholding returns the federal income tax to withhold from one
// paycheck by Pub. 15-T (2026) Worksheet 1A, for a 2020-or-later Form W-4.
// Status is 0 single or married filing separately, 1 married filing jointly, 2
// head of household. dependents, otherIncome and deductions are the annual
// amounts of Form W-4 Steps 3, 4(a) and 4(b); extra is Step 4(c), per paycheck.
func FederalWithholding(wages, periodsPerYear int64, status int, step2 bool, dependents, otherIncome, deductions, extra int64) int64 {
	table := withholdingStandard[status]
	var adjustment int64 // line 1g
	switch {
	case step2:
		table = withholdingStep2[status]
	case status == 1:
		adjustment = 12_900_00
	default:
		adjustment = 8_600_00
	}
	annual := max(0, wages*periodsPerYear+otherIncome-deductions-adjustment) // line 1i

	// Lines 2b to 3c, scaled by 100 and by the pay periods so that nothing is
	// rounded before the end.
	row := rowFor(table, annual)
	scaled := row.base*100 + (annual-row.from)*row.percent - dependents*100
	if scaled <= 0 {
		return extra
	}
	return mulDivHalfUp(scaled, 1, 100*periodsPerYear) + extra
}

// SocialSecurityEmployee returns the 6.2% employee tax on one paycheck. ytdWages
// is the Social Security wages paid earlier in the year.
func SocialSecurityEmployee(wages, ytdWages int64) int64 {
	return mulDivHalfUp(roomUnder(socialSecurityWageBase, ytdWages, wages), 62, 1000)
}

// MedicareEmployee returns the 1.45% employee tax on one paycheck.
func MedicareEmployee(wages int64) int64 {
	return mulDivHalfUp(wages, 145, 10_000)
}

// AdditionalMedicareWithheld returns the 0.9% tax to withhold on the part of
// this paycheck that lies above $200,000 for the year.
func AdditionalMedicareWithheld(wages, ytdWages int64) int64 {
	over := wages - roomUnder(additionalMedicareFloor, ytdWages, wages)
	return mulDivHalfUp(over, 9, 1000)
}

// SupplementalWithheld returns the flat-rate withholding on a supplemental
// payment: 22% up to $1,000,000 for the year and 37% on the excess.
func SupplementalWithheld(payment, ytdSupplemental int64) int64 {
	under := roomUnder(supplementalMandatoryOver, ytdSupplemental, payment)
	return mulDivHalfUp(under*22+(payment-under)*37, 1, 100)
}

// FUTAEmployer returns the federal unemployment tax on one payment to one
// employee at the 0.6% net rate (6.0% less the full 5.4% state credit).
func FUTAEmployer(wages, ytdWages int64) int64 {
	return mulDivHalfUp(roomUnder(unemploymentWageBase, ytdWages, wages), 6, 1000)
}

// SelfEmploymentTax returns the Social Security and Medicare parts of the
// self-employment tax. socialSecurityWages is wages already subject to Social
// Security tax, which use up the wage base first. The $400 test is applied to
// unrounded net earnings.
func SelfEmploymentTax(netProfit, socialSecurityWages int64) int64 {
	const scale = 10_000 // net earnings are in cents/10,000
	earnings := netProfit * 9_235
	if earnings < 400_00*scale {
		return 0
	}
	socialSecurity := roomUnder(socialSecurityWageBase*scale, socialSecurityWages*scale, earnings)
	return mulDivHalfUp(earnings*29+socialSecurity*124, 1, 1000*scale)
}

// CorporateIncomeTax returns the 21% tax of 26 U.S.C. 11(b); a loss owes nothing.
func CorporateIncomeTax(taxableIncome int64) int64 {
	return mulDivHalfUp(max(0, taxableIncome), 21, 100)
}

// IndividualIncomeTax returns the tax on ordinary taxable income by the 2026 rate
// schedules (not the IRS Tax Table). Status is 0 single, 1 joint, 2 head of
// household, 3 married filing separately.
func IndividualIncomeTax(taxableIncome int64, status int) int64 {
	row := rowFor(incomeTaxBrackets[status], taxableIncome)
	return row.base + mulDivHalfUp(taxableIncome-row.from, row.percent, 100)
}

// ACAPaymentA returns the 26 U.S.C. 4980H(a) payment for one month for a
// stand-alone applicable large employer that offers no coverage: one twelfth of
// $3,340 for each full-time employee after the first 30.
func ACAPaymentA(fullTimeEmployees int64) int64 {
	return mulDivHalfUp(max(0, fullTimeEmployees-30), 3_340_00, 12)
}
