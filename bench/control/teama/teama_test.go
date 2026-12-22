package teama

import (
	"encoding/csv"
	"math/big"
	"math/rand"
	"os"
	"strconv"
	"testing"
)

const maxAmount = 1_000_000_000_000

type cents struct {
	name      string
	got, want int64
}

func check(t *testing.T, cases []cents) {
	t.Helper()
	for _, c := range cases {
		if c.got != c.want {
			t.Errorf("%s: got %d, want %d", c.name, c.got, c.want)
		}
	}
}

func TestMulDivHalfUp(t *testing.T) {
	check(t, []cents{
		{"below half", mulDivHalfUp(149, 1, 100), 1},
		{"half", mulDivHalfUp(150, 1, 100), 2},
		{"odd divisor below", mulDivHalfUp(1, 1, 3), 0},
		{"odd divisor above", mulDivHalfUp(2, 1, 3), 1},
		{"divisor one", mulDivHalfUp(7, 3, 1), 21},
		{"128-bit product", mulDivHalfUp(1e18, 55, 1e9), 55e9},
	})
}

func TestFederalWithholding(t *testing.T) {
	w := FederalWithholding
	check(t, []cents{
		// (24,000 - 8,600 - 7,500) x 10% / 12 = 65.83
		{"single monthly 2,000", w(2_000_00, 12, 0, false, 0, 0, 0, 0), 65_83},
		// 52,000 - 8,600 = 43,400; 1,240 + 12% x 23,500 = 4,060; / 52 = 78.08
		{"single weekly 1,000", w(1_000_00, 52, 0, false, 0, 0, 0, 0), 78_08},
		// 130,000 + 5,000 - 3,000 - 12,900 = 119,100; 2,480 + 12% x 75,000 = 11,480;
		// less 4,400 = 7,080; / 26 = 272.31; + 25
		{"joint biweekly, all steps", w(5_000_00, 26, 1, false, 4_400_00, 5_000_00, 3_000_00, 25_00), 297_31},
		// 60,000, Step 2: 3,870 + 22% x 14,200 = 6,994; / 12 = 582.83
		{"head of household, step 2", w(5_000_00, 12, 2, true, 0, 0, 0, 0), 582_83},
		// 400,000, Step 2: 96,489.63 + 37% x 71,650 = 123,000.13; / 4 = 30,750.03
		{"single step 2 top row", w(100_000_00, 4, 0, true, 0, 0, 0, 0), 30_750_03},
		{"credit larger than tax leaves extra", w(1_000_00, 52, 0, false, 99_000_00, 0, 0, 10_00), 10_00},
		{"deductions larger than wages", w(1_000_00, 52, 1, false, 0, 0, maxAmount, 0), 0},
		{"no wages", w(0, 52, 0, false, 0, 0, 0, 0), 0},
		// A row starts AT its column A amount. 328,350 is exactly the top row.
		{"at 328,350", w(328_350_00, 1, 0, true, 0, 0, 0, 0), 96_489_63},
		{"a cent below", w(328_349_99, 1, 0, true, 0, 0, 0, 0), 96_489_45},
	})
}

// The IRS wage bracket tables print the tax at the middle of each wage interval,
// rounded to the dollar. They are independent of the percentage tables above.
func TestFederalWithholdingAgainstWageBracketTables(t *testing.T) {
	f, err := os.Open("../../../law/federal/pubs/p15t-2026-wage-brackets.csv")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	rows, err := csv.NewReader(f).ReadAll()
	if err != nil {
		t.Fatal(err)
	}
	periods := map[string]int64{"WEEKLY": 52, "BIWEEKLY": 26, "SEMIMONTHLY": 24, "MONTHLY": 12}
	status := map[string]int{"single_mfs": 0, "mfj": 1, "hoh": 2}
	checked := 0
	for _, r := range rows[1:] {
		n, ok := periods[r[1]]
		if r[0] != "2020_or_later" || !ok {
			continue
		}
		s, ok := status[r[2]]
		if !ok {
			t.Fatalf("unknown status %q", r[2])
		}
		var v [3]int64
		for i := range v {
			if v[i], err = strconv.ParseInt(r[4+i], 10, 64); err != nil {
				t.Fatal(err)
			}
		}
		middle := (v[0] + v[1]) * 50 // cents
		got := FederalWithholding(middle, n, s, r[3] == "checkbox", 0, 0, 0, 0)
		if diff := got - v[2]*100; diff < -50 || diff > 50 {
			t.Errorf("%v: got %d", r, got)
		}
		checked++
	}
	if checked < 4000 {
		t.Errorf("only %d cells checked", checked)
	}
	t.Logf("%d cells checked", checked)
}

func TestPayroll(t *testing.T) {
	check(t, []cents{
		{"SS plain", SocialSecurityEmployee(1_000_00, 0), 62_00},
		{"SS half cent up", SocialSecurityEmployee(25, 0), 2},
		{"SS below half", SocialSecurityEmployee(24, 0), 1},
		{"SS annual maximum", SocialSecurityEmployee(maxAmount, 0), 11_439_00},
		{"SS crossing base", SocialSecurityEmployee(5_000_00, 184_000_00), 31_00},
		{"SS at base", SocialSecurityEmployee(5_000_00, 184_500_00), 0},
		{"SS past base", SocialSecurityEmployee(5_000_00, 300_000_00), 0},
		{"Medicare", MedicareEmployee(1_000_00), 14_50},
		{"Medicare half cent up", MedicareEmployee(100), 1},
		{"Medicare 1.5 cents", MedicareEmployee(10_000_00 + 1_00), 145_01},
		{"Medicare no cap", MedicareEmployee(maxAmount), 14_500_000_000},
		{"Addl below", AdditionalMedicareWithheld(5_000_00, 100_000_00), 0},
		{"Addl reaching exactly", AdditionalMedicareWithheld(5_000_00, 195_000_00), 0},
		{"Addl crossing", AdditionalMedicareWithheld(5_000_00, 198_000_00), 27_00},
		{"Addl past", AdditionalMedicareWithheld(5_000_00, 250_000_00), 45_00},
		{"Supp Pub. 15 example 3", SupplementalWithheld(1_000_00, 0), 220_00},
		{"Supp to the limit", SupplementalWithheld(1_000_000_00, 0), 220_000_00},
		// 100,000 x 22% + 100,000 x 37%
		{"Supp crossing", SupplementalWithheld(200_000_00, 900_000_00), 59_000_00},
		{"Supp past", SupplementalWithheld(1_000_00, 2_000_000_00), 370_00},
		{"FUTA one employee maximum", FUTAEmployer(11_000_00, 0), 42_00},
		// Form 940 instructions: wages 11,000, 2,000 and 4,000 owe 78.00
		{"FUTA 940 example", FUTAEmployer(11_000_00, 0) + FUTAEmployer(2_000_00, 0) + FUTAEmployer(4_000_00, 0), 78_00},
		{"FUTA crossing", FUTAEmployer(3_000_00, 6_000_00), 6_00},
		{"FUTA past", FUTAEmployer(3_000_00, 9_000_00), 0},
	})
}

func TestSelfEmploymentTax(t *testing.T) {
	check(t, []cents{
		{"none", SelfEmploymentTax(0, 0), 0},
		// 0.9235 x 433.13 = 399.9956, still less than 400
		{"just under 400 of net earnings", SelfEmploymentTax(433_13, 0), 0},
		// 0.9235 x 433.14 x 15.3% = 61.2007
		{"just over", SelfEmploymentTax(433_14, 0), 61_20},
		// 92,350 x 15.3% = 14,129.55
		{"100,000", SelfEmploymentTax(100_000_00, 0), 14_129_55},
		// 184,500 x 12.4% + 277,050 x 2.9% = 22,878 + 8,034.45
		{"300,000", SelfEmploymentTax(300_000_00, 0), 30_912_45},
		// 34,500 x 12.4% + 92,350 x 2.9% = 4,278 + 2,678.15
		{"wages use up the base", SelfEmploymentTax(100_000_00, 150_000_00), 6_956_15},
		{"wages past the base", SelfEmploymentTax(100_000_00, 200_000_00), 2_678_15},
	})
}

func TestIncomeTaxes(t *testing.T) {
	check(t, []cents{
		{"corporate", CorporateIncomeTax(100_000_00), 21_000_00},
		{"corporate loss", CorporateIncomeTax(-100_000_00), 0},
		{"corporate rounding", CorporateIncomeTax(50), 11}, // 10.5
		{"zero", IndividualIncomeTax(0, 0), 0},
		// 5,800 + 22% x 49,600
		{"single 100,000", IndividualIncomeTax(100_000_00, 0), 16_712_00},
		// 11,600 + 22% x 99,200
		{"joint 200,000", IndividualIncomeTax(200_000_00, 1), 33_424_00},
		// 7,740 + 22% x 32,550
		{"head 100,000", IndividualIncomeTax(100_000_00, 2), 14_901_00},
		// 192,979.25 + 37% x 359,400 against 103,291.75 + 37% x 615,650
		{"single 1,000,000", IndividualIncomeTax(1_000_000_00, 0), 325_957_25},
		{"separate 1,000,000", IndividualIncomeTax(1_000_000_00, 3), 331_082_25},
		{"ACA 30", ACAPaymentA(30), 0},
		{"ACA none", ACAPaymentA(0), 0},
		{"ACA 31", ACAPaymentA(31), 278_33},
		{"ACA 32", ACAPaymentA(32), 556_67},
		{"ACA 42", ACAPaymentA(42), 3_340_00},
	})
}

// Every printed base amount must equal the tax built up from the rows below it.
// The three thresholds the IRS rounded to whole dollars move the last base by up
// to 18 cents, so the Step 2 single table gets a tolerance.
func TestBracketTablesAreContinuous(t *testing.T) {
	walk := func(name string, table []bracket, tolerance int64) {
		for i := 1; i < len(table); i++ {
			p, b := table[i-1], table[i]
			if b.from <= p.from || b.percent <= p.percent {
				t.Errorf("%s row %d is out of order", name, i)
			}
			diff := p.base*100 + (b.from-p.from)*p.percent - b.base*100
			if diff < -tolerance*100 || diff > tolerance*100 {
				t.Errorf("%s row %d: base off by %d/100 cents", name, i, diff)
			}
		}
	}
	for s := range withholdingStandard {
		walk("standard "+strconv.Itoa(s), withholdingStandard[s], 0)
		tolerance := int64(0)
		if s == 0 {
			tolerance = 18
		}
		walk("step 2 "+strconv.Itoa(s), withholdingStep2[s], tolerance)
	}
	for s := range incomeTaxBrackets {
		walk("income "+strconv.Itoa(s), incomeTaxBrackets[s], 0)
	}
}

func TestFlorida(t *testing.T) {
	third := int64(333_333)
	check(t, []cents{
		// The DOR example is 50.45 at 6% = 3.03; at 7% it is 3.5315.
		{"sales 50.45", FloridaSalesTax(50_45, 0), 3_53},
		{"sales 0.21 is 1.47 cents", FloridaSalesTax(21, 0), 1},
		{"sales 0.50 is 3.5 cents", FloridaSalesTax(50, 0), 4},
		{"sales at the limit", FloridaSalesTax(5_000_00, 0), 350_00},
		{"sales 7,000", FloridaSalesTax(7_000_00, 0), 470_00},
		{"sales second argument ignored", FloridaSalesTax(7_000_00, 1_00), 470_00},
		{"corporate all Florida", FloridaCorporateTax(150_000_00, million), 5_500_00},
		{"corporate at exemption", FloridaCorporateTax(50_000_00, million), 0},
		// 1,000,000 x 0.4625 - 50,000 = 412,500
		{"corporate apportioned", FloridaCorporateTax(1_000_000_00, 462_500), 22_687_50},
		{"corporate loss", FloridaCorporateTax(-1_000_000_00, million), 0},
		{"corporate zero fraction", FloridaCorporateTax(1_000_000_00, 0), 0},
		{"corporate largest", FloridaCorporateTax(maxAmount, million), 54_999_725_000},
		// Rule 12C-1.015(4), Corporation W
		{"apportionment rule example", FloridaApportionment(5_000_000_00, 8_000_000_00, 0, 275_000_00, 75_000_00, 125_000_00), 462_500},
		{"apportionment all Florida", FloridaApportionment(9, 9, 9, 9, 9, 9), million},
		// 1/3 on each: .333333 gives .166667 (half up) + .083333 + .083333
		{"apportionment rounds twice", FloridaApportionment(1, 3, 1, 3, 1, 3), 333_333},
		{"no sales", FloridaApportionment(0, 0, 1, 2, 1, 4), 375_000},
		// 2/3 x .5 + 1/3 x .25 = .333333 + .083333
		{"no property", FloridaApportionment(1, 2, 0, 0, 1, 4), 416_666},
		{"no payroll", FloridaApportionment(1, 2, 1, 4, 0, 0), 416_666},
		{"only sales", FloridaApportionment(1, 3, 0, 0, 0, 0), third},
		{"only property", FloridaApportionment(0, 0, 1, 3, 0, 0), third},
		{"only payroll", FloridaApportionment(0, 0, 0, 0, 1, 3), third},
		{"nothing anywhere", FloridaApportionment(0, 0, 0, 0, 0, 0), million},
		{"reemployment maximum", FloridaReemployment(9_000_00, 0, 2_700), 189_00},
		// Form RT-89, employee 1, third quarter: 1,000 of 3,000 taxable
		{"reemployment crossing", FloridaReemployment(3_000_00, 6_000_00, 2_700), 27_00},
		{"reemployment past", FloridaReemployment(3_000_00, 9_000_00, 2_700), 0},
		{"reemployment half cent", FloridaReemployment(5_00, 0, 100), 1},
		// DOR documentary stamp tax page
		{"deed vacant lot", DeedTaxMiamiDade(500_000_00, false), 5_250_00},
		{"deed house", DeedTaxMiamiDade(225_132_75, true), 1_351_20},
		{"deed one cent over", DeedTaxMiamiDade(100_01, false), 2_10},
		{"deed nothing", DeedTaxMiamiDade(0, false), 0},
		{"note one cent", FloridaNoteStampTax(1), 35},
		{"note 699,900", FloridaNoteStampTax(699_900_00), 2_449_65},
		{"note 700,000", FloridaNoteStampTax(700_000_00), 2_450_00},
		{"note above the cap", FloridaNoteStampTax(1_000_000_00), 2_450_00},
	})
}

func TestMiamiDade(t *testing.T) {
	check(t, []cents{
		{"lodging elsewhere", MiamiDadeLodgingTaxes(100_00, 0), 6_00},
		{"lodging Miami Beach", MiamiDadeLodgingTaxes(100_00, 1), 3_00},
		{"lodging Bal Harbour", MiamiDadeLodgingTaxes(100_00, 2), 0},
		// 1 + 0.5 + 1.5 cents: rounded apart 1 + 1 + 2, rounded together 3
		{"lodging separate rounding", MiamiDadeLodgingTaxes(50, 0), 4},
		{"lodging exact charge, not whole dollars", MiamiDadeLodgingTaxes(100_60, 0), 6_04},
		{"property 1,000,000", PropertyTaxUnincorporated(1_000_000_00), 16_898_30},
		{"property zero", PropertyTaxUnincorporated(0), 0},
		{"property 100", PropertyTaxUnincorporated(100_00), 1_69},
		// 1.00: only the 0.55 cents of school operating reaches half a cent; the
		// total millage would give 1.69 cents, so 2
		{"property separate rounding", PropertyTaxUnincorporated(1_00), 1},
	})
	var sum int64
	for _, m := range unincorporatedMillage {
		sum += m.rate
	}
	if sum != 16_8983 {
		t.Errorf("millage adds up to %d, the chart prints 16.8983", sum)
	}
}

// halfUp rounds n/d in arbitrary precision.
func halfUp(n *big.Int, d int64) int64 {
	n = new(big.Int).Add(new(big.Int).Lsh(n, 1), big.NewInt(d))
	return n.Div(n, big.NewInt(2*d)).Int64()
}

// Random inputs over the whole range, recomputed in big integers, look for
// overflow in the int64 code.
func TestLargeInputsAgainstBigIntegers(t *testing.T) {
	r := rand.New(rand.NewSource(1))
	lin := func(terms ...int64) *big.Int { // a*b + c*d + ...
		sum := new(big.Int)
		for i := 0; i < len(terms); i += 2 {
			sum.Add(sum, new(big.Int).Mul(big.NewInt(terms[i]), big.NewInt(terms[i+1])))
		}
		return sum
	}
	amount := func() int64 { // spread over magnitudes
		return r.Int63n(int64(1)<<r.Intn(40) + 1)
	}
	for range 200_000 {
		a, b := min(amount(), maxAmount), min(amount(), maxAmount)
		ssBase := min(big.NewInt(0).Mul(big.NewInt(a), big.NewInt(9235)).Int64(), max(0, 184_500_00-b)*10_000)
		se := int64(0)
		if a*9235 >= 400_000_000 {
			se = halfUp(lin(a, 9235*29, ssBase, 124), 10_000_000)
		}
		frac := r.Int63n(million + 1)
		fl := lin(a, frac, -50_000_00, million)
		if fl.Sign() < 0 {
			fl.SetInt64(0)
		}
		flTax := halfUp(new(big.Int).Mul(fl, big.NewInt(11)), 200*million)
		over := max(0, min(a, a+b-1_000_000_00))
		check(t, []cents{
			{"SE", SelfEmploymentTax(a, b), se},
			{"Florida corporate", FloridaCorporateTax(a, frac), flTax},
			{"supplemental", SupplementalWithheld(a, b), halfUp(lin(over, 37, a-over, 22), 100)},
			{"additional Medicare", AdditionalMedicareWithheld(a, b), halfUp(lin(max(0, min(a, a+b-200_000_00)), 9), 1000)},
			{"sales", FloridaSalesTax(a, 0), halfUp(lin(a, 6, min(a, 500_000), 1), 100)},
		})
		if t.Failed() {
			t.Fatalf("inputs %d %d %d", a, b, frac)
		}
	}
	wages, other := int64(100_000_000), int64(maxAmount)
	annual := wages*260 + other - 12_900_00
	want := halfUp(lin(206_583_50, 100, annual-788_000_00, 37), 100*260)
	check(t, []cents{
		{"withholding largest", FederalWithholding(wages, 260, 1, false, 0, other, 0, 0), want},
		{"property largest", PropertyTaxUnincorporated(maxAmount), 16_898_300_000},
		{"sales largest", FloridaSalesTax(maxAmount, 0), 60_000_005_000},
		{"ACA large", ACAPaymentA(12_000_030), 334_000_000_000},
	})
}
