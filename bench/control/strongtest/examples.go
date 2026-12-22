package strongtest

import "testing"

// example is one worked case. want is in cents; why shows the work or names the document it comes from.
type example struct {
	why       string
	got, want int64
}

// Examples are cases worked by hand from the text of the law, and examples printed in official documents that are not in bench/external.
func Examples(t *testing.T, p Package) {
	run := func(name string, list ...example) {
		t.Run(name, func(t *testing.T) {
			c := newChecker(t)
			for _, x := range list {
				c.eq(x.got, x.want, "%s", x.why)
			}
		})
	}

	w := p.FederalWithholding
	run("FederalWithholding",
		example{"single, biweekly $2,000: 52,000 - 8,600 = 43,400; 1,240 + 12% x 23,500 = 4,060; / 26 = 156.1538", w(2_000_00, 26, w4Single, false, 0, 0, 0, 0), 156_15},
		example{"the same with $2,000 of Step 3 credits: 2,060 / 26 = 79.2308", w(2_000_00, 26, w4Single, false, 2_000_00, 0, 0, 0), 79_23},
		example{"the same with $25 extra per paycheck", w(2_000_00, 26, w4Single, false, 2_000_00, 0, 0, 25_00), 104_23},
		example{"Step 4(a) 5,200 and 4(b) 2,600: 46,000; 1,240 + 12% x 26,100 = 4,372; / 26 = 168.1538", w(2_000_00, 26, w4Single, false, 0, 5_200_00, 2_600_00, 0), 168_15},
		example{"joint, monthly $12,000: 144,000 - 12,900 = 131,100; 11,600 + 22% x 11,000 = 14,020; / 12 = 1,168.3333", w(12_000_00, 12, w4Joint, false, 0, 0, 0, 0), 1_168_33},
		example{"head of household, Step 2 box, weekly $1,500: 78,000; 8,077.50 + 24% x 13,075 = 11,215.50; / 52 = 215.6827", w(1_500_00, 52, w4Head, true, 0, 0, 0, 0), 215_68},
		example{"single, daily $400: 104,000 - 8,600 = 95,400; 5,800 + 22% x 37,500 = 14,050; / 260 = 54.0385", w(400_00, 260, w4Single, false, 0, 0, 0, 0), 54_04},
		example{"credits above the tax leave only the extra amount", w(2_000_00, 26, w4Single, false, 5_000_00, 0, 0, 10_00), 10_00},
		example{"credits equal to the tax leave nothing", w(2_000_00, 26, w4Single, false, 4_060_00, 0, 0, 0), 0},
		example{"credits one cent below the tax: 0.01 / 1", w(52_000_00, 1, w4Single, false, 4_059_99, 0, 0, 0), 1},
		example{"wages below line 1g", w(100_00, 52, w4Single, false, 0, 0, 0, 0), 0},
		example{"deductions above the wages", w(1_000_00, 52, w4Single, false, 0, 0, 60_000_00, 0), 0},
		example{"no wages, but Step 4(a) income: 60,000 - 8,600 = 51,400; 1,240 + 12% x 31,500 = 5,020; / 12 = 418.3333", w(0, 12, w4Single, false, 0, 60_000_00, 0, 0), 418_33},
		example{"single, yearly $1,000,000: 991,400; 192,979.25 + 37% x 343,300 = 320,000.25", w(1_000_000_00, 1, w4Single, false, 0, 0, 0, 0), 320_000_25},
	)
	run("SocialSecurityEmployee",
		example{"$1,000 x 6.2%", p.SocialSecurityEmployee(1_000_00, 0), 62_00},
		example{"most for the year: 184,500 x 6.2%", p.SocialSecurityEmployee(500_000_00, 0), 11_439_00},
		example{"paycheck across the base: 500 x 6.2%", p.SocialSecurityEmployee(10_000_00, 184_000_00), 31_00},
		example{"base used up", p.SocialSecurityEmployee(10_000_00, 184_500_00), 0},
		example{"base passed long ago", p.SocialSecurityEmployee(10_000_00, 900_000_00), 0},
		example{"$2.50 x 6.2% = 0.155, half a cent goes up", p.SocialSecurityEmployee(2_50, 0), 16},
		example{"$7.50 x 6.2% = 0.465, half a cent goes up from an even cent too", p.SocialSecurityEmployee(7_50, 0), 47},
	)
	run("MedicareEmployee",
		example{"$1,000 x 1.45%", p.MedicareEmployee(1_000_00), 14_50},
		example{"no limit: $1,000,000 x 1.45%", p.MedicareEmployee(1_000_000_00), 14_500_00},
		example{"$1.00 x 1.45% = 0.0145", p.MedicareEmployee(1_00), 1},
		example{"$10.00 x 1.45% = 0.145", p.MedicareEmployee(10_00), 15},
		example{"$1.03 x 1.45% = 0.014935", p.MedicareEmployee(1_03), 1},
	)
	run("AdditionalMedicareWithheld",
		example{"at $200,000", p.AdditionalMedicareWithheld(200_000_00, 0), 0},
		example{"$250,000: 50,000 x 0.9%", p.AdditionalMedicareWithheld(250_000_00, 0), 450_00},
		example{"across the threshold: 5,000 x 0.9%", p.AdditionalMedicareWithheld(10_000_00, 195_000_00), 45_00},
		example{"above the threshold: 10,000 x 0.9%", p.AdditionalMedicareWithheld(10_000_00, 300_000_00), 90_00},
		example{"$0.55 above: 0.00495", p.AdditionalMedicareWithheld(55, 200_000_00), 0},
		example{"$0.56 above: 0.00504", p.AdditionalMedicareWithheld(56, 200_000_00), 1},
	)
	run("SupplementalWithheld",
		example{"$10,000 x 22%", p.SupplementalWithheld(10_000_00, 0), 2_200_00},
		example{"at $1,000,000", p.SupplementalWithheld(1_000_000_00, 0), 220_000_00},
		example{"across: 100,000 x 22% + 200,000 x 37%", p.SupplementalWithheld(300_000_00, 900_000_00), 96_000_00},
		example{"above: 10,000 x 37%", p.SupplementalWithheld(10_000_00, 1_000_000_00), 3_700_00},
		example{"$0.01 below and $0.01 above: 0.0022 + 0.0037 = 0.0059, one rounding", p.SupplementalWithheld(2, 999_999_99), 1},
	)
	run("FUTAEmployer",
		example{"$7,000 x 0.6%", p.FUTAEmployer(7_000_00, 0), 42_00},
		example{"never more than $42", p.FUTAEmployer(90_000_00, 0), 42_00},
		example{"last $500 of the base", p.FUTAEmployer(2_000_00, 6_500_00), 3_00},
		example{"base used up", p.FUTAEmployer(2_000_00, 7_000_00), 0},
	)
	run("SelfEmploymentTax",
		example{"$100,000: 92,350 x 15.3% = 14,129.55", p.SelfEmploymentTax(100_000_00, 0), 14_129_55},
		example{"$300,000: 277,050 x 2.9% + 184,500 x 12.4% = 8,034.45 + 22,878.00", p.SelfEmploymentTax(300_000_00, 0), 30_912_45},
		example{"$50,000 after $160,000 of wages: 46,175 x 2.9% + 24,500 x 12.4% = 1,339.075 + 3,038.00", p.SelfEmploymentTax(50_000_00, 160_000_00), 4_377_08},
		example{"$50,000 after $184,500 of wages: 1,339.075", p.SelfEmploymentTax(50_000_00, 184_500_00), 1_339_08},
		example{"$50,000 after $400,000 of wages: the same", p.SelfEmploymentTax(50_000_00, 400_000_00), 1_339_08},
		example{"$433.12 x 0.9235 = 399.98632, less than $400", p.SelfEmploymentTax(433_12, 0), 0},
		// Schedule SE line 4c in cents would read $400.00 here. The statute compares the net earnings, 399.995555, and fractions of a cent count (26 CFR 301.6313-1).
		example{"$433.13 x 0.9235 = 399.995555, less than $400", p.SelfEmploymentTax(433_13, 0), 0},
		example{"$433.14 x 0.9235 x 15.3% = 61.2007", p.SelfEmploymentTax(433_14, 0), 61_20},
		example{"no profit", p.SelfEmploymentTax(0, 0), 0},
	)
	run("CorporateIncomeTax",
		example{"$1,000,000 x 21%", p.CorporateIncomeTax(1_000_000_00), 210_000_00},
		example{"$0.50 x 21% = 0.105", p.CorporateIncomeTax(50), 11},
		example{"$0.02 x 21% = 0.0042", p.CorporateIncomeTax(2), 0},
		example{"$0.03 x 21% = 0.0063", p.CorporateIncomeTax(3), 1},
		example{"loss", p.CorporateIncomeTax(-5_000_00), 0},
		example{"loss of one cent", p.CorporateIncomeTax(-1), 0},
		example{"largest loss", p.CorporateIncomeTax(-maxAmount), 0},
	)
	run("IndividualIncomeTax",
		example{"single $60,000: 1,240 + 38,000 x 12% + 9,600 x 22% = 7,912", p.IndividualIncomeTax(60_000_00, taxSingle), 7_912_00},
		example{"joint $60,000: 2,480 + 35,200 x 12% = 6,704", p.IndividualIncomeTax(60_000_00, taxJoint), 6_704_00},
		example{"head of household $60,000: 1,770 + 42,300 x 12% = 6,846", p.IndividualIncomeTax(60_000_00, taxHead), 6_846_00},
		example{"separate $400,000: 103,291.75 + 15,650 x 37% = 109,082.25", p.IndividualIncomeTax(400_000_00, taxSeparately), 109_082_25},
		example{"single $400,000: 58,448 + 143,775 x 35% = 108,769.25", p.IndividualIncomeTax(400_000_00, taxSingle), 108_769_25},
		example{"$0.05 x 10% = 0.005", p.IndividualIncomeTax(5, taxSingle), 1},
		example{"$0.04 x 10% = 0.004", p.IndividualIncomeTax(4, taxSingle), 0},
		example{"$12,400.04: 1,240 + 0.0048", p.IndividualIncomeTax(12_400_04, taxSingle), 1_240_00},
		example{"$12,400.05: 1,240 + 0.0060", p.IndividualIncomeTax(12_400_05, taxSingle), 1_240_01},
	)
	run("ACAPaymentA",
		example{"30 employees", p.ACAPaymentA(30), 0},
		example{"31 employees: 3,340 / 12 = 278.3333", p.ACAPaymentA(31), 278_33},
		example{"32 employees: 556.6667", p.ACAPaymentA(32), 556_67},
		example{"100 employees: 70 x 3,340 / 12 = 19,483.3333", p.ACAPaymentA(100), 19_483_33},
		example{"no employees", p.ACAPaymentA(0), 0},
	)
	run("FloridaSalesTax",
		example{"$100 x 7%", p.FloridaSalesTax(100_00, 100_00), 7_00},
		example{"$5,000 x 7%", p.FloridaSalesTax(5_000_00, 5_000_00), 350_00},
		example{"$20,000 x 6% + $5,000 x 1%", p.FloridaSalesTax(20_000_00, 5_000_00), 1_250_00},
		example{"$0.21 x 7% = 0.0147: cut at the third decimal place, 0.014", p.FloridaSalesTax(21, 21), 1},
		example{"$0.50 x 7% = 0.035", p.FloridaSalesTax(50, 50), 4},
		example{"$1.50 x 7% = 0.105, one rounding (0.09 + 0.02 if each tax were rounded)", p.FloridaSalesTax(1_50, 1_50), 11},
		example{"$0.75 x 7% = 0.0525 (0.05 + 0.01 if each tax were rounded)", p.FloridaSalesTax(75, 75), 5},
		example{"the second argument is not needed for one item", p.FloridaSalesTax(20_000_00, 0), 1_250_00},
	)
	run("FloridaCorporateTax",
		example{"exemption: $50,000", p.FloridaCorporateTax(50_000_00, 1_000_000), 0},
		example{"$150,000: 100,000 x 5.5%", p.FloridaCorporateTax(150_000_00, 1_000_000), 5_500_00},
		example{"$1,000,000 x 0.4625 = 462,500; less 50,000; x 5.5%", p.FloridaCorporateTax(1_000_000_00, 462_500), 22_687_50},
		example{"apportioned below the exemption", p.FloridaCorporateTax(1_000_000_00, 49_999), 0},
		example{"$1,000,000 x 0.050001 = 50,001; 1 x 5.5% = 0.055", p.FloridaCorporateTax(1_000_000_00, 50_001), 6},
		example{"loss", p.FloridaCorporateTax(-1_000_000_00, 1_000_000), 0},
		example{"nothing in Florida", p.FloridaCorporateTax(1_000_000_00, 0), 0},
	)
	a := p.FloridaApportionment
	run("FloridaApportionment",
		example{"rule 12C-1.015(4), corporation W: 0 + .150000 + .312500", a(5_000_000_00, 8_000_000_00, 0, 275_000_00, 75_000_00, 125_000_00), 462_500},
		example{"all in Florida", a(7, 7, 3, 3, 9, 9), 1_000_000},
		example{"nothing in Florida", a(0, 7, 0, 3, 0, 9), 0},
		example{"no property: 66 2/3% x 0.5 + 33 1/3% x 0.2 = .333333 + .066667", a(1, 2, 0, 0, 1, 5), 400_000},
		example{"no payroll: 66 2/3% x 0.2 + 33 1/3% x 0.5 = .133333 + .166667", a(1, 5, 1, 2, 0, 0), 300_000},
		example{"no sales: 50% x 0.2 + 50% x 0.6", a(0, 0, 1, 5, 3, 5), 400_000},
		example{"sales only", a(1, 3, 0, 0, 0, 0), 333_333},
		example{"property only", a(0, 0, 2, 3, 0, 0), 666_667},
		example{"payroll only", a(0, 0, 0, 0, 1, 8), 125_000},
		example{"1/3 is .333333 in each column (c); .166667 + .083333 + .083333", a(1, 3, 1, 3, 1, 3), 333_333},
		example{"rounded in column (c) first: 1/300,000 = .000003, x 50% = .0000015, up to .000002", a(1, 300_000, 0, 1, 0, 1), 2},
		example{"no factor anywhere: the package's own choice, the law is silent", a(0, 0, 0, 0, 0, 0), p.NoFactors},
	)
	run("FloridaReemployment",
		example{"$7,000 x 2.7%", p.FloridaReemployment(7_000_00, 0, 2700), 189_00},
		example{"lowest rate, 0.1%", p.FloridaReemployment(20_000_00, 0, 100), 7_00},
		example{"highest rate, 5.4%", p.FloridaReemployment(20_000_00, 0, 5400), 378_00},
		example{"last $1,000 of the base at 2.7%", p.FloridaReemployment(3_000_00, 6_000_00, 2700), 27_00},
		example{"base used up", p.FloridaReemployment(3_000_00, 7_000_00, 2700), 0},
		example{"$5.00 x 2.7% = 0.135, half a cent goes up", p.FloridaReemployment(5_00, 0, 2700), 14},
	)
	run("DeedTaxMiamiDade",
		example{"$300,000 home: 3,000 x 0.60", p.DeedTaxMiamiDade(300_000_00, true), 1_800_00},
		example{"$300,000 store: 3,000 x 1.05", p.DeedTaxMiamiDade(300_000_00, false), 3_150_00},
		example{"$100.00 is one unit", p.DeedTaxMiamiDade(100_00, false), 1_05},
		example{"$100.01 is two", p.DeedTaxMiamiDade(100_01, false), 2_10},
		example{"one cent is one unit", p.DeedTaxMiamiDade(1, true), 60},
		example{"no consideration", p.DeedTaxMiamiDade(0, false), 0},
	)
	run("FloridaNoteStampTax",
		example{"$10,000: 100 x 0.35", p.FloridaNoteStampTax(10_000_00), 35_00},
		example{"$10,000.01: 101 units", p.FloridaNoteStampTax(10_000_01), 35_35},
		example{"$699,900: 6,999 units", p.FloridaNoteStampTax(699_900_00), 2_449_65},
		example{"$700,000 reaches the maximum", p.FloridaNoteStampTax(700_000_00), 2_450_00},
		example{"$700,000.01 stays there", p.FloridaNoteStampTax(700_000_01), 2_450_00},
	)
	run("MiamiDadeLodgingTaxes",
		example{"$200: 4.00 + 2.00 + 6.00", p.MiamiDadeLodgingTaxes(200_00, 0), 12_00},
		example{"Miami Beach: 3% only", p.MiamiDadeLodgingTaxes(200_00, 1), 6_00},
		example{"Bal Harbour or Surfside: none", p.MiamiDadeLodgingTaxes(200_00, 2), 0},
		example{"$0.50: 0.010 + 0.005 + 0.015, each rounded: 1 + 1 + 2 (3 if added first)", p.MiamiDadeLodgingTaxes(50, 0), 4},
		example{"$0.17: 0.0034 + 0.0017 + 0.0051: 0 + 0 + 1", p.MiamiDadeLodgingTaxes(17, 0), 1},
	)
	run("PropertyTaxUnincorporated",
		example{"$100,000 at 16.8983 mills", p.PropertyTaxUnincorporated(100_000_00), 1_689_83},
		example{"$1.00: only the levies of at least 5 mills reach half a cent", p.PropertyTaxUnincorporated(1_00), 1},
		example{"nothing", p.PropertyTaxUnincorporated(0), 0},
	)
}
