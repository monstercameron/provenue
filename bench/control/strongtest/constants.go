package strongtest

import (
	"math/big"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
)

// constant is one number of the law, where it comes from, and how it shows in the behaviour of a function.
type constant struct {
	name  string
	value int64  // cents, or a rate in units of 1/scale
	file  string // archived document in law/
	quote string // verbatim words that give the number
	// near returns what a function gives at distance d from the place where the constant matters, and the exact amount that follows from the value.
	near func(p Package, value, d int64) (got int64, want *big.Rat)
}

// big10 is $10,000, a round amount on which a rate shows without rounding.
const big10 = 10_000_00

func whole(x int64) *big.Rat { return rat(x, 1) }

// constants lists every single number of the law that the 18 functions need. The rate tables and the millage chart are in tables.go.
var constants = []constant{
	{"Social Security rate, thousandths", 62, "federal/usc/sections/s3101.txt", "a tax equal to 6.2 percent of the wages",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.SocialSecurityEmployee(big10+d, 0), percent(big10+d, v, 1000)
		}},
	{"Social Security wage base", wageBase, "federal/pubs/fr-2025-19763-ssa-2026.raw.txt", "the OASDI contribution and benefit base is $184,500 for 2026",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.SocialSecurityEmployee(maxAmount, v+d), percent(max(0, -d), 62, 1000)
		}},
	{"Medicare rate, ten-thousandths", 145, "federal/usc/sections/s3101.txt", "a tax equal to 1.45 percent of the wages",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.MedicareEmployee(big10 + d), percent(big10+d, v, 10_000)
		}},
	{"Additional Medicare rate, thousandths", 9, "federal/usc/sections/s3101.txt", "a tax equal to 0.9 percent of wages",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.AdditionalMedicareWithheld(big10+d, additionalMedicare), percent(big10+d, v, 1000)
		}},
	{"Additional Medicare withholding threshold", additionalMedicare, "federal/usc/sections/s3102.txt", "wages from the employer in excess of $200,000",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.AdditionalMedicareWithheld(v+d, 0), percent(max(0, d), 9, 1000)
		}},
	{"supplemental flat rate, percent", 22, "federal/pubs/p15-2026.raw.txt", "Withhold a flat 22% (no other percentage allowed).",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.SupplementalWithheld(big10+d, 0), percent(big10+d, v, 100)
		}},
	{"supplemental mandatory rate, percent", 37, "federal/pubs/p15-2026.raw.txt", "the excess is subject to withholding at 37%",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.SupplementalWithheld(big10+d, supplementalMillion), percent(big10+d, v, 100)
		}},
	{"supplemental wages before the mandatory rate", supplementalMillion, "federal/cfr/t26/part31.txt",
		"exceeds $1,000,000, the rate used in determining the amount of withholding on the excess",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.SupplementalWithheld(v+d, 0), plus(percent(min(v, v+d), 22, 100), percent(max(0, d), 37, 100))
		}},
	{"FUTA rate after full state credit, thousandths", 6, "federal/pubs/i940-2026.raw.txt", "and multiply that amount by 0.006.",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FUTAEmployer(5_000_00+d, 0), percent(5_000_00+d, v, 1000)
		}},
	{"FUTA wage base", unemploymentBase, "federal/usc/sections/s3306.txt", "equal to $7,000",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FUTAEmployer(maxAmount, v+d), percent(max(0, -d), 6, 1000)
		}},
	{"self-employment Social Security rate, thousandths", 124, "federal/usc/sections/s1401.txt",
		"a tax equal to 12.4 percent of the amount of the self-employment income",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.SelfEmploymentTax(big10+d, 0), percent((big10+d)*9235, v+29, 10_000_000)
		}},
	{"self-employment Medicare rate, thousandths", 29, "federal/usc/sections/s1401.txt",
		"a tax equal to 2.9 percent of the amount of the self-employment income",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.SelfEmploymentTax(big10+d, wageBase), percent((big10+d)*9235, v, 10_000_000)
		}},
	{"net earnings factor, ten-thousandths", 9235, "federal/pubs/f1040es-2026.raw.txt", "Multiply line 2 by 92.35% (0.9235)",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.SelfEmploymentTax(20*big10+d, wageBase), percent((20*big10+d)*v, 29, 10_000_000)
		}},
	// $400 / 0.9235 = $433.1348, so $433.14 is the first profit with net earnings that are not "less than $400".
	{"self-employment minimum", seMinimum, "federal/usc/sections/s1402.txt", "if such net earnings for the taxable year are less than $400.",
		func(p Package, v, d int64) (int64, *big.Rat) {
			profit := v*10_000/9235 + d
			if d <= 0 {
				return p.SelfEmploymentTax(profit, 0), new(big.Rat)
			}
			return p.SelfEmploymentTax(profit, 0), percent(profit*9235, 153, 10_000_000)
		}},
	{"wage base left after wages, self-employment", wageBase, "federal/pubs/fr-2025-19763-ssa-2026.raw.txt",
		"the OASDI contribution and benefit base is $184,500 for 2026",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.SelfEmploymentTax(big10, v+d), plus(percent(big10*9235, 29, 10_000_000), percent(max(0, -d), 124, 1000))
		}},
	{"corporate rate, percent", 21, "federal/usc/sections/s11.txt", "shall be 21 percent of taxable income.",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.CorporateIncomeTax(big10 + d), percent(big10+d, v, 100)
		}},
	{"4980H(a) yearly amount", acaAmount, "federal/pubs/rp-25-26.raw.txt", "the adjusted $2,000 amount under § 4980H(c)(1) is $3,340",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.ACAPaymentA(1030 + d), times(whole(1000+d), v, 12)
		}},
	{"4980H(a) employees not counted", acaFree, "federal/usc/sections/s4980H.txt", "as full-time employees during any month shall be reduced by 30",
		func(p Package, v, d int64) (int64, *big.Rat) {
			d = max(d, -v)
			return p.ACAPaymentA(v + d), times(whole(max(0, d)), acaAmount, 12)
		}},
	{"withholding line 1g, joint", line1gJoint, "federal/pubs/p15t-2026.raw.txt", "enter $12,900 if the taxpayer is married filing jointly or $8,600 otherwise",
		func(p Package, v, d int64) (int64, *big.Rat) { // $19,300 is the first taxed amount after line 1g
			return p.FederalWithholding(v+19_300_00+d, 1, w4Joint, false, 0, 0, 0, 0), percent(max(0, d), 10, 100)
		}},
	{"withholding line 1g, single", line1gOther, "federal/pubs/p15t-2026.raw.txt", "enter $12,900 if the taxpayer is married filing jointly or $8,600 otherwise",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FederalWithholding(v+7_500_00+d, 1, w4Single, false, 0, 0, 0, 0), percent(max(0, d), 10, 100)
		}},
	{"withholding line 1g, head of household", line1gOther, "federal/pubs/p15t-2026.raw.txt",
		"enter $12,900 if the taxpayer is married filing jointly or $8,600 otherwise",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FederalWithholding(v+15_550_00+d, 1, w4Head, false, 0, 0, 0, 0), percent(max(0, d), 10, 100)
		}},
	{"withholding line 1g with the Step 2 box", 0, "federal/pubs/p15t-2026.raw.txt", "If the box in Step 2 of Form W-4 is checked, enter -0-.",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FederalWithholding(v+16_100_00+d, 1, w4Joint, true, 0, 0, 0, 0), percent(max(0, d), 10, 100)
		}},
	{"Florida sales tax rate, percent", 6, "florida/statutes/txt/ch212.txt", "At the rate of 6 percent of the sales price of each item",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FloridaSalesTax(big10+d, surtaxLimit), plus(percent(big10+d, v, 100), whole(50_00))
		}},
	{"Miami-Dade surtax rate, percent", 1, "florida/pubs/dr15dss_26.raw.txt", "Miami-Dade 1%",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FloridaSalesTax(1_000_00+d, 1_000_00+d), percent(1_000_00+d, 6+v, 100)
		}},
	{"surtax limit for one item", surtaxLimit, "florida/statutes/txt/ch212.txt",
		"The sales amount above $5,000 on any item of tangible personal property shall not be subject to the surtax.",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FloridaSalesTax(v+d, min(v, v+d)), plus(percent(v+d, 6, 100), percent(min(v, v+d), 1, 100))
		}},
	{"Florida corporate rate, thousandths", 55, "florida/statutes/txt/ch220.txt", "an amount equal to 5 1/2 percent of the taxpayer’s net income",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FloridaCorporateTax(floridaExemption+big10+d, 1_000_000), percent(big10+d, v, 1000)
		}},
	{"Florida corporate exemption", floridaExemption, "florida/statutes/txt/ch220.txt", "shall be exempt from the tax $50,000 of net income",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FloridaCorporateTax(v+d, 1_000_000), percent(max(0, d), 55, 1000)
		}},
	{"weight of sales, percent", 50, "florida/statutes/txt/ch220.txt", "a sales factor representing 50 percent of the fraction",
		func(p Package, v, d int64) (int64, *big.Rat) {
			d += 200
			return p.FloridaApportionment(d, 1000, 0, 1000, 0, 1000), whole(halfUp(percent(d*1000, v, 100)))
		}},
	{"weight of property, percent", 25, "florida/statutes/txt/ch220.txt", "a property factor representing 25 percent of the fraction",
		func(p Package, v, d int64) (int64, *big.Rat) {
			d += 200
			return p.FloridaApportionment(0, 1, d, 1_000_000, 0, 1), whole(halfUp(percent(d, v, 100)))
		}},
	{"weight of payroll, percent", 25, "florida/statutes/txt/ch220.txt", "a payroll factor representing 25 percent of the fraction.",
		func(p Package, v, d int64) (int64, *big.Rat) {
			d += 200
			return p.FloridaApportionment(0, 1, 0, 1, d, 1_000_000), whole(halfUp(percent(d, v, 100)))
		}},
	{"reemployment wage base", unemploymentBase, "florida/pubs/rt89.txt", "Only the first $7,000 paid to an employee by the same employer in a calendar year is taxable.",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FloridaReemployment(maxAmount, v+d, 2700), percent(max(0, -d), 2700, 100_000)
		}},
	{"Miami-Dade deed tax per $100, cents", 60, "florida/rules/12B-4.012.txt", "is levied at the rate of 60 cents per $100 (or portion thereof)",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.DeedTaxMiamiDade(5_000_00+d, true), whole(units(5_000_00+d) * v)
		}},
	{"Miami-Dade deed surtax per $100, cents", 45, "florida/rules/12B-4.012.txt", "is levied at the rate of 45 cents for each $100 (or portion thereof)",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.DeedTaxMiamiDade(5_000_00+d, false) - p.DeedTaxMiamiDade(5_000_00+d, true), whole(units(5_000_00+d) * v)
		}},
	{"note tax per $100, cents", 35, "florida/statutes/txt/ch201.txt", "the tax shall be 35 cents on each $100 or fraction thereof of the indebtedness",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.FloridaNoteStampTax(5_000_00 + d), whole(units(5_000_00+d) * v)
		}},
	{"note tax maximum", noteMaximum, "florida/rules/12B-4.051.txt", "will not exceed $2,450.",
		func(p Package, v, d int64) (int64, *big.Rat) { // $700,000 is 7,000 units of 35 cents
			return p.FloridaNoteStampTax((7000 + d) * 100_00), whole(min(v, (7000+d)*35))
		}},
	{"tourist development and professional sports taxes, percent", 2 + 1, "florida/statutes/txt/ch125.txt", "at a rate of 1 percent or 2 percent of each dollar",
		func(p Package, v, d int64) (int64, *big.Rat) { // on whole dollars nothing is rounded
			rent := (1000 + d) * 1_00
			return p.MiamiDadeLodgingTaxes(rent, 0) - p.MiamiDadeLodgingTaxes(rent, 1), percent(rent, v, 100)
		}},
	{"convention development tax, percent", 3, "florida/statutes/txt/ch212.txt", "at the rate of 3 percent of the total consideration charged therefor",
		func(p Package, v, d int64) (int64, *big.Rat) {
			return p.MiamiDadeLodgingTaxes(big10+d, 1), percent(big10+d, v, 100)
		}},
	{"county lodging taxes in Bal Harbour and Surfside", 0, "miami-dade/pubs/budget-fy2026-27-appendix-n.txt",
		"*** Geographic area includes Miami-Dade County except Bal Harbour and Surfside",
		func(p Package, v, d int64) (int64, *big.Rat) { return p.MiamiDadeLodgingTaxes(big10+d, 2), whole(v) }},
}

// moreQuotes are rules, not numbers, on which the suite relies.
var moreQuotes = [][2]string{
	{"federal/usc/sections/s6313.txt", "a fractional part of a cent shall be disregarded unless it amounts to one-half cent or more, in which case it shall be increased to 1 cent."},
	{"federal/cfr/t26/part31.txt", "disregard any fractional part of a cent of such tax unless it amounts to one-half cent or more"},
	{"federal/usc/sections/s3301.txt", "equal to 6 percent"},
	{"florida/statutes/txt/ch212.txt", "rounds up to the next cent whenever the third decimal place is greater than four."},
	{"florida/statutes/txt/ch443.txt", "a fractional part of at least one-half cent shall be increased to 1 cent."},
	{"florida/statutes/txt/ch220.txt", "the weighted percentage for the remaining factor shall be 100 percent."},
	{"florida/statutes/txt/ch220.txt", "the weighted percentage for the property and payroll factors shall change from 25 percent to 50 percent"},
	{"florida/statutes/txt/ch220.txt", "the weighted percentage for the other shall be 33 1/3 percent, and the weighted percentage for the sales factor shall be 66 2/3 percent."},
	{"florida/pubs/f1120n.raw.txt", "Multiply the amount in Column (c) by the weighted percentage in Column (d). Round the result to six decimal places."},
	{"florida/statutes/txt/ch125.txt", "a county may impose up to an additional 1-percent tax"},
	{"miami-dade/pubs/budget-fy2026-27-appendix-n.txt", "** Geographic area includes Miami-Dade County except Miami Beach, Bal Harbour and Surfside"},
	{"federal/pubs/rp-25-32.raw.txt", "Unmarried Individuals (other than Surviving Spouses and Heads of Households) (§ 1(j)(2)(C)) $16,100"},
	{"federal/pubs/rp-25-32.raw.txt", "Married Individuals Filing Joint Returns and Surviving Spouses (§ 1(j)(2)(A)) $32,200 Heads of Households (§ 1(j)(2)(B)) $24,150"},
	{millage26, millageRow},
}

var spaces = regexp.MustCompile(`\s+`)

// repository is the root of the repository, seen from the folder of a tested package.
const repository = "../../.."

// LawText checks that every quoted line of the law is in the archived document, so that a wrong expected value cannot come from a typing error.
func LawText(t *testing.T) {
	c := newChecker(t)
	quotes := append([][2]string{}, moreQuotes...)
	for _, k := range constants {
		quotes = append(quotes, [2]string{k.file, k.quote})
	}
	for _, line := range append(append([]string{}, scheduleXZ...), scheduleY...) {
		quotes = append(quotes, [2]string{form1040ES, line})
	}
	for _, table := range annualTables {
		for _, line := range table {
			quotes = append(quotes, [2]string{pub15T, line})
		}
	}
	archive := map[string]string{}
	for _, q := range quotes {
		if archive[q[0]] == "" {
			text, err := os.ReadFile(filepath.Join(repository, "law", q[0]))
			if err != nil {
				t.Fatal(err)
			}
			archive[q[0]] = spaces.ReplaceAllString(string(text), " ")
		}
		c.ok(strings.Contains(archive[q[0]], q[1]), "%s does not contain %q", q[0], q[1])
	}
}

// Constants checks every legal constant by its effect on the result, from 200 steps below the place where it matters to 200 steps above. A constant that
// is off by one unit changes at least one of these results.
func Constants(t *testing.T, p Package) {
	for _, k := range constants {
		t.Run(strings.ReplaceAll(k.name, " ", "-"), func(t *testing.T) {
			c := newChecker(t)
			for d := int64(-200); d <= 200; d++ {
				got, want := k.near(p, k.value, d)
				c.eq(got, halfUp(want), "%s = %d, at distance %d", k.name, k.value, d)
			}
		})
	}
	// Every line of the rate tables: the printed base amount at the line itself, and the rate on the first $100 above it.
	t.Run("rate-tables", func(t *testing.T) {
		c := newChecker(t)
		for status, table := range incomeSchedules {
			for _, r := range table {
				c.eq(p.IndividualIncomeTax(r.from, status), r.base, "income tax at the line %d, status %d", r.from, status)
				c.eq(p.IndividualIncomeTax(r.from+100_00, status)-r.base, r.rate*100, "income tax on $100 above %d, status %d", r.from, status)
			}
		}
		for status, tables := range withholdingTables {
			for box, table := range tables {
				line1g := int64(line1gOther)
				if status == w4Joint {
					line1g = line1gJoint
				}
				if box == 1 {
					line1g = 0
				}
				for _, r := range table {
					at := func(d int64) int64 { return p.FederalWithholding(line1g+r.from+d, 1, status, box == 1, 0, 0, 0, 0) }
					c.eq(at(0), r.base, "withholding at the line %d, status %d, box %d", r.from, status, box)
					c.eq(at(100_00)-r.base, r.rate*100, "withholding on $100 above %d, status %d, box %d", r.from, status, box)
				}
			}
		}
	})
	t.Run("millage", func(t *testing.T) {
		c := newChecker(t)
		// On $100,000 every levy is a whole number of cents, so the bill is the printed total, 16.8983 mills: $1,689.83.
		c.eq(p.PropertyTaxUnincorporated(100_000_00), 1_689_83, "property tax on $100,000")
		// One levy at a time cannot be seen from outside, but each has its own rounding points. The first 20,000 values pass thousands of them.
		for v := int64(0); v <= 200_00; v++ {
			c.eq(p.PropertyTaxUnincorporated(v), exactProperty(v), "property tax on %d", v)
		}
	})
}
