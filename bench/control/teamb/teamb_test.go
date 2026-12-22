package teamb

import (
	"encoding/csv"
	"math"
	"os"
	"strconv"
	"testing"
)

// Expected values are worked by hand from the law; the arithmetic is in the comments. "Official" marks a published example.

const maxAmount = 1_000_000_000_000 // the largest input the specification allows

type check struct {
	name      string
	got, want int64
}

func run(t *testing.T, checks []check) {
	t.Helper()
	for _, c := range checks {
		if c.got != c.want {
			t.Errorf("%s: got %d, want %d", c.name, c.got, c.want)
		}
	}
}

func TestRoundingHelpers(t *testing.T) {
	run(t, []check{
		{"exact", divHalfUp(10, 5), 2},
		{"below half", divHalfUp(249, 100), 2},
		{"half", divHalfUp(250, 100), 3},
		{"odd divisor below half", divHalfUp(7, 5), 1},
		{"odd divisor above half", divHalfUp(8, 5), 2},
		{"no overflow", divHalfUp(math.MaxInt64, 1), math.MaxInt64},
		{"ceiling zero", divCeil(0, 100), 0},
		{"ceiling part", divCeil(1, 100), 1},
		{"ceiling exact", divCeil(100, 100), 1},
	})
}

func TestFederalWithholding(t *testing.T) {
	run(t, []check{
		// (24,000 - 8,600 - 7,500) x 10% / 12 = 65.83 (research record)
		{"single monthly 2,000", FederalWithholding(2_000_00, 12, 0, false, 0, 0, 0, 0), 65_83},
		// 52,000 - 8,600 = 43,400; 1,240 + 12% x 23,500 = 4,060; / 26 = 156.1538
		{"single biweekly 2,000", FederalWithholding(2_000_00, 26, 0, false, 0, 0, 0, 0), 156_15},
		// 120,000 - 12,900 = 107,100; 2,480 + 12% x 63,000 = 10,040; - 2,200 = 7,840; / 12 = 653.33
		{"joint monthly with dependents", FederalWithholding(10_000_00, 12, 1, false, 2_200_00, 0, 0, 0), 653_33},
		// 72,000 + 5,000 - 3,000 - 8,600 = 65,400; 1,770 + 12% x 32,150 = 5,628; / 12 = 469; + 25
		{"head of household, steps 4a to 4c", FederalWithholding(6_000_00, 12, 2, false, 0, 5_000_00, 3_000_00, 25_00), 494_00},
		// 78,000; 8,983 + 24% x 17,100 = 13,087; / 52 = 251.673
		{"single step 2 weekly", FederalWithholding(1_500_00, 52, 0, true, 0, 0, 0, 0), 251_67},
		// 120,000 with no line 1g; 5,800 + 22% x 53,500 = 17,570; / 12 = 1,464.1667
		{"joint step 2 monthly", FederalWithholding(10_000_00, 12, 1, true, 0, 0, 0, 0), 1_464_17},
		// 72,000; 8,077.50 + 24% x 7,075 = 9,775.50; / 12 = 814.625, half up
		{"head of household step 2, half cent", FederalWithholding(6_000_00, 12, 2, true, 0, 0, 0, 0), 814_63},
		// 12,000,000 - 8,600 = 11,991,400; 192,979.25 + 37% x 11,343,300 = 4,390,000.25; / 12 = 365,833.354
		{"single top row", FederalWithholding(1_000_000_00, 12, 0, false, 0, 0, 0, 0), 365_833_35},
		{"credits larger than tax leave only the extra", FederalWithholding(2_000_00, 12, 0, false, 5_000_00, 0, 0, 10_00), 10_00},
		{"deductions larger than wages", FederalWithholding(2_000_00, 12, 0, false, 0, 0, maxAmount, 0), 0},
		{"no wages", FederalWithholding(0, 52, 1, false, 0, 0, 0, 0), 0},
	})
}

// Every printed cell of the official 2026 wage bracket tables for the 2020-or-later Form W-4 is the percentage method at the
// middle of the wage interval, rounded to the dollar (daily tables: to ten cents).
func TestFederalWithholdingOfficialWageBrackets(t *testing.T) {
	f, err := os.Open("../../../law/federal/pubs/p15t-2026-wage-brackets.csv")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	rows, err := csv.NewReader(f).ReadAll()
	if err != nil {
		t.Fatal(err)
	}
	periods := map[string]int64{"WEEKLY": 52, "BIWEEKLY": 26, "SEMIMONTHLY": 24, "MONTHLY": 12, "DAILY": 260}
	statuses := map[string]int{"single_mfs": 0, "mfj": 1, "hoh": 2}
	cents := func(s string) int64 {
		v, err := strconv.ParseFloat(s, 64)
		if err != nil {
			t.Fatal(err)
		}
		return int64(math.Round(v * 100))
	}
	cells := 0
	for _, r := range rows[1:] {
		if r[0] != "2020_or_later" {
			continue
		}
		cells++
		status, ok := statuses[r[2]]
		if !ok {
			t.Fatalf("unknown status %q", r[2])
		}
		unit := int64(100)
		if r[1] == "DAILY" {
			unit = 10
		}
		wages := (cents(r[4]) + cents(r[5])) / 2
		// Rounded once from the exact amount: going through the cent first can move 62.496 up to 63.
		annual := annualWithholding(wages, periods[r[1]], status, r[3] == "checkbox", 0, 0, 0)
		got := divHalfUp(annual, 100*periods[r[1]]*unit) * unit
		if want := cents(r[6]); got != want {
			t.Errorf("%v: got %d, want %d", r, got, want)
		}
	}
	if cells < 4000 {
		t.Fatalf("only %d cells were read", cells)
	}
}

// Each schedule row must start where the previous one ends. The IRS rounded the printed single Step 2 table, so that one may
// differ by less than a dollar.
func TestSchedulesAreContinuous(t *testing.T) {
	verify := func(name string, rows []bracket, tolerance int64) {
		for i := 1; i < len(rows); i++ {
			prev, row := rows[i-1], rows[i]
			if row.floor <= prev.floor || row.percent <= prev.percent {
				t.Errorf("%s row %d is out of order", name, i)
			}
			gap := prev.base*100 + (row.floor-prev.floor)*prev.percent - row.base*100
			if gap < -tolerance || gap > tolerance {
				t.Errorf("%s row %d: gap of %d hundredths of a cent", name, i, gap)
			}
		}
	}
	for i := range withholdingStandard {
		verify("standard "+strconv.Itoa(i), withholdingStandard[i], 0)
	}
	for i := range withholdingStep2 {
		tolerance := int64(0)
		if i == 0 {
			tolerance = 100 * 100
		}
		verify("step 2 "+strconv.Itoa(i), withholdingStep2[i], tolerance)
	}
	for i := range incomeTaxSchedules {
		verify("income tax "+strconv.Itoa(i), incomeTaxSchedules[i], 0)
	}
}

func TestPayrollTaxes(t *testing.T) {
	run(t, []check{
		{"social security", SocialSecurityEmployee(1_000_00, 0), 62_00},
		{"social security half cent up", SocialSecurityEmployee(2_50, 0), 16}, // 15.5
		{"social security below half", SocialSecurityEmployee(2_49, 0), 15},   // 15.438
		{"social security yearly maximum", SocialSecurityEmployee(300_000_00, 0), 11_439_00},
		{"social security crossing the base", SocialSecurityEmployee(20_000_00, 184_400_00), 6_20},
		{"social security at the base", SocialSecurityEmployee(1_000_00, 184_500_00), 0},
		{"social security past the base", SocialSecurityEmployee(1_000_00, 200_000_00), 0},
		{"medicare", MedicareEmployee(1_000_00), 14_50},
		{"medicare half cent up", MedicareEmployee(10_00), 15}, // 14.5
		{"medicare below half", MedicareEmployee(1_00), 1},     // 1.45
		{"medicare largest", MedicareEmployee(maxAmount), 14_500_000_000},
		{"additional medicare at the threshold", AdditionalMedicareWithheld(10_000_00, 190_000_00), 0},
		{"additional medicare crossing", AdditionalMedicareWithheld(5_000_00, 199_000_00), 36_00}, // 0.9% x 4,000
		{"additional medicare past", AdditionalMedicareWithheld(5_000_00, 250_000_00), 45_00},
		{"additional medicare below", AdditionalMedicareWithheld(5_000_00, 0), 0},
		{"supplemental, official (Pub. 15 section 7, example 3)", SupplementalWithheld(1_000_00, 0), 220_00},
		{"supplemental at 1,000,000", SupplementalWithheld(1_000_000_00, 0), 220_000_00},
		// 22% x 400,000 + 37% x 1,900,000; facts of 26 CFR 31.3402(g)-1 Example 1 with 2026 rates
		{"supplemental crossing", SupplementalWithheld(2_300_000_00, 600_000_00), 791_000_00},
		{"supplemental past", SupplementalWithheld(1_000_00, 1_000_000_00), 370_00},
		// Official, Form 940 instructions: 11,000 + 2,000 + 4,000 of wages give 13,000 of FUTA wages and 78.00
		{"futa, official", FUTAEmployer(11_000_00, 0) + FUTAEmployer(2_000_00, 0) + FUTAEmployer(4_000_00, 0), 78_00},
		{"futa crossing", FUTAEmployer(3_000_00, 6_000_00), 6_00},
		{"futa past", FUTAEmployer(3_000_00, 9_000_00), 0},
		{"reemployment crossing (Form RT-89 employee 1, third quarter)", FloridaReemployment(3_000_00, 6_000_00, 2700), 27_00},
		{"reemployment past", FloridaReemployment(3_000_00, 9_000_00, 2700), 0},
		{"reemployment yearly", FloridaReemployment(9_000_00, 0, 2700), 189_00},
		{"reemployment half cent up", FloridaReemployment(5_00, 0, 100), 1}, // 0.5
		{"reemployment below half", FloridaReemployment(4_99, 0, 100), 0},
		{"reemployment rate of zero", FloridaReemployment(9_000_00, 0, 0), 0},
	})
}

func TestSelfEmploymentTax(t *testing.T) {
	run(t, []check{
		{"none", SelfEmploymentTax(0, 0), 0},
		{"net earnings 399.995555", SelfEmploymentTax(433_13, 0), 0},
		{"net earnings 400.00479", SelfEmploymentTax(433_14, 0), 61_20},
		{"434 dollars", SelfEmploymentTax(434_00, 0), 61_32}, // 400.799 x 15.3% = 61.3222
		// 92,350 x 12.4% = 11,451.40; x 2.9% = 2,678.15
		{"100,000", SelfEmploymentTax(100_000_00, 0), 14_129_55},
		{"100,000 with 150,000 of wages", SelfEmploymentTax(100_000_00, 150_000_00), 6_956_15}, // 34,500 x 12.4% = 4,278
		{"wages use up the base", SelfEmploymentTax(100_000_00, 184_500_00), 2_678_15},
		{"wages above the base", SelfEmploymentTax(100_000_00, 500_000_00), 2_678_15},
		// 184,700; 184,500 x 12.4% = 22,878; 184,700 x 2.9% = 5,356.30
		{"200,000", SelfEmploymentTax(200_000_00, 0), 28_234_30},
		// 9,235,000,000 x 2.9% = 267,815,000 + 22,878
		{"largest", SelfEmploymentTax(maxAmount, 0), 267_837_878_00},
	})
}

func TestIncomeTaxes(t *testing.T) {
	run(t, []check{
		{"corporate", CorporateIncomeTax(100_000_00), 21_000_00},
		{"corporate loss", CorporateIncomeTax(-100_000_00), 0},
		{"corporate half cent up", CorporateIncomeTax(50), 11}, // 10.5
		{"corporate largest", CorporateIncomeTax(maxAmount), 210_000_000_000},
		{"single 50,000", IndividualIncomeTax(50_000_00, 0), 5_752_00}, // 1,240 + 12% x 37,600
		{"single at a boundary", IndividualIncomeTax(12_400_00, 0), 1_240_00},
		{"single 700,000", IndividualIncomeTax(700_000_00, 0), 214_957_25}, // 192,979.25 + 37% x 59,400
		{"joint at a boundary", IndividualIncomeTax(100_800_00, 1), 11_600_00},
		{"joint 500,000", IndividualIncomeTax(500_000_00, 1), 112_912_00},              // 82,048 + 32% x 96,450
		{"head of household 100,000", IndividualIncomeTax(100_000_00, 2), 14_901_00},   // 7,740 + 22% x 32,550
		{"head of household 230,000", IndividualIncomeTax(230_000_00, 2), 48_247_00},   // 39,207 + 32% x 28,250
		{"married separately 400,000", IndividualIncomeTax(400_000_00, 3), 109_082_25}, // 103,291.75 + 37% x 15,650
		{"no income", IndividualIncomeTax(0, 0), 0},
		{"largest", IndividualIncomeTax(maxAmount, 0), 369_995_595_725}, // 37% x (10^12 - 64,060,000) + 19,297,925
	})
}

func TestACAPaymentA(t *testing.T) {
	run(t, []check{
		{"30 employees", ACAPaymentA(30), 0},
		{"no employees", ACAPaymentA(0), 0},
		{"31 employees", ACAPaymentA(31), 278_33},
		{"32 employees", ACAPaymentA(32), 556_67}, // 556.666..., not twice 278.33
		{"42 employees", ACAPaymentA(42), 3_340_00},
		{"100 employees", ACAPaymentA(100), 19_483_33},
	})
}

func TestFloridaSalesTax(t *testing.T) {
	run(t, []check{
		{"50.45 at 7%", FloridaSalesTax(50_45, 0), 3_53}, // 3.5315
		{"0.21 at 7%", FloridaSalesTax(21, 0), 1},        // 0.0147
		{"0.50 at 7%", FloridaSalesTax(50, 0), 4},        // 0.035
		{"exactly 5,000", FloridaSalesTax(5_000_00, 0), 350_00},
		{"12,000 machine", FloridaSalesTax(12_000_00, 0), 770_00}, // 720 + 50
		{"second argument ignored", FloridaSalesTax(12_000_00, 1_000_00), 770_00},
		{"largest", FloridaSalesTax(maxAmount, 0), 60_000_005_000},
	})
}

func TestFloridaCorporateTax(t *testing.T) {
	run(t, []check{
		{"exemption", FloridaCorporateTax(50_000_00, million), 0},
		{"one dollar over", FloridaCorporateTax(50_001_00, million), 6}, // 5.5 cents
		{"loss", FloridaCorporateTax(-1_000_000_00, million), 0},
		{"largest loss", FloridaCorporateTax(-maxAmount, million), 0},
		{"zero fraction", FloridaCorporateTax(1_000_000_00, 0), 0},
		// 462,500 - 50,000 = 412,500; x 5.5%
		{"apportioned", FloridaCorporateTax(1_000_000_00, 462_500), 22_687_50},
		{"largest", FloridaCorporateTax(maxAmount, million), 54_999_725_000},
	})
}

func TestFloridaApportionment(t *testing.T) {
	run(t, []check{
		{"official, Rule 12C-1.015(4) Corporation W", FloridaApportionment(5_000_000_00, 8_000_000_00, 0, 275_000_00, 75_000_00, 125_000_00), 462_500},
		{"all in Florida", FloridaApportionment(7, 7, 7, 7, 7, 7), million},
		{"no sales anywhere", FloridaApportionment(0, 0, 1, 2, 1, 4), 375_000},
		{"no property anywhere", FloridaApportionment(1, 2, 0, 0, 1, 4), 416_666}, // .333333 + .083333
		{"no payroll anywhere", FloridaApportionment(1, 2, 1, 4, 0, 0), 416_666},
		{"no property, all in Florida", FloridaApportionment(5, 5, 0, 0, 5, 5), million}, // .666667 + .333333
		{"only sales", FloridaApportionment(1, 3, 0, 0, 0, 0), 333_333},
		{"only property", FloridaApportionment(0, 0, 1, 4, 0, 0), 250_000},
		{"only payroll", FloridaApportionment(0, 0, 0, 0, 1, 4), 250_000},
		// 1/3 = .333333; x .5 = .1666665 -> .166667; x .25 = .08333325 -> .083333 twice
		{"thirds", FloridaApportionment(1, 3, 1, 3, 1, 3), 333_333},
		// 1/7 = .142857; x .5 = .0714285 -> .071429
		{"zero numerators keep the weights", FloridaApportionment(1, 7, 0, 5, 0, 5), 71_429},
		// 3/7 = .428571(43); .428571 x .25 = .10714275 -> .107143
		{"property only in the numerator", FloridaApportionment(0, 5, 3, 7, 0, 5), 107_143},
		// 1,000,003 / 2,000,000 = .5000015 -> .500002; x .5 = .250001; a single rounding would give .25000075 -> .250001
		{"factor half up", FloridaApportionment(1_000_003, 2_000_000, 0, 5, 0, 5), 250_001},
		// 1 / 2,000,000 = .0000005 -> .000001; x .5 = .0000005 -> .000001; a single rounding would give 0
		{"rounded twice", FloridaApportionment(1, 2_000_000, 0, 5, 0, 5), 1},
		{"largest", FloridaApportionment(maxAmount, maxAmount, maxAmount, maxAmount, maxAmount, maxAmount), million},
		{"nothing anywhere", FloridaApportionment(0, 0, 0, 0, 0, 0), 0},
	})
}

func TestStampTaxes(t *testing.T) {
	run(t, []check{
		{"deed, official vacant lot", DeedTaxMiamiDade(500_000_00, false), 5_250_00},
		{"deed, official single family", DeedTaxMiamiDade(225_132_75, true), 1_351_20},
		{"deed, one cent", DeedTaxMiamiDade(1, false), 1_05},
		{"deed, 100.00", DeedTaxMiamiDade(100_00, false), 1_05},
		{"deed, 100.01", DeedTaxMiamiDade(100_01, true), 1_20},
		{"deed, nothing", DeedTaxMiamiDade(0, false), 0},
		{"note, 100.00", FloridaNoteStampTax(100_00), 35},
		{"note, 100.01", FloridaNoteStampTax(100_01), 70},
		{"note just below the maximum", FloridaNoteStampTax(699_900_00), 2_449_65},
		{"note at the maximum", FloridaNoteStampTax(700_000_00), 2_450_00},
		{"note above the maximum", FloridaNoteStampTax(1_000_000_00), 2_450_00},
		{"note, nothing", FloridaNoteStampTax(0), 0},
	})
}

func TestMiamiDadeLodgingTaxes(t *testing.T) {
	run(t, []check{
		{"elsewhere", MiamiDadeLodgingTaxes(200_00, 0), 12_00},
		{"Miami Beach", MiamiDadeLodgingTaxes(200_00, 1), 6_00},
		{"Bal Harbour or Surfside", MiamiDadeLodgingTaxes(200_00, 2), 0},
		{"100.60", MiamiDadeLodgingTaxes(100_60, 0), 6_04},        // 2.01 + 1.01 + 3.02
		{"0.50 rounds each tax", MiamiDadeLodgingTaxes(50, 0), 4}, // 1 + 1 + 2; 6% at once would be 3
		{"0.50 in Miami Beach", MiamiDadeLodgingTaxes(50, 1), 2},
	})
}

func TestPropertyTaxUnincorporated(t *testing.T) {
	var sum int64
	for _, l := range unincorporatedLevies {
		sum += l.rate
	}
	run(t, []check{
		{"levies add to the printed total of 16.8983 mills", sum, 168_983},
		{"100,000 of value", PropertyTaxUnincorporated(100_000_00), 1_689_83},
		// Cents: 1909 + 5499 + 1000 + 124 + 95 + 33 + 103 + 27 + 4574 + 394 + 2397 + 281 + 464; the total rate would give 168.98
		{"10,000 of value, each levy rounded", PropertyTaxUnincorporated(10_000_00), 169_00},
		{"nothing", PropertyTaxUnincorporated(0), 0},
		{"largest", PropertyTaxUnincorporated(maxAmount), 16_898_300_000},
	})
}
