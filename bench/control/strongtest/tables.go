package strongtest

import (
	"fmt"
	"strconv"
	"strings"
)

// The rate tables are kept as the lines of the official documents and read from there, so no number is typed a second time. LawText checks that every
// line is in the archived document.

// row is one line of a rate table: tax = base + rate percent of the amount over from. Money is in cents.
type row struct{ from, base, rate int64 }

const (
	form1040ES = "federal/pubs/f1040es-2026.txt"
	pub15T     = "federal/pubs/p15t-2026.txt"
	millage26  = "miami-dade/millage/2026-adopted-millage-chart.txt"
)

// Form 1040-ES (2026), "2026 Tax Rate Schedules": left Schedule X (single), right Schedule Z (head of household).
var scheduleXZ = []string{
	"$0 $12,400 ----------- + 10% $0 $0 $17,700 ----------- + 10% $0",
	"12,400 50,400 $1,240.00 + 12% 12,400 17,700 67,450 $1,770.00 + 12% 17,700",
	"50,400 105,700 5,800.00 + 22% 50,400 67,450 105,700 7,740.00 + 22% 67,450",
	"105,700 201,775 17,966.00 + 24% 105,700 105,700 201,750 16,155.00 + 24% 105,700",
	"201,775 256,225 41,024.00 + 32% 201,775 201,750 256,200 39,207.00 + 32% 201,750",
	"256,225 640,600 58,448.00 + 35% 256,225 256,200 640,600 56,631.00 + 35% 256,200",
	"640,600 ----------- 192,979.25 + 37% 640,600 640,600 ----------- 191,171.00 + 37% 640,600",
}

// The same page: left Schedule Y-1 (joint), right Schedule Y-2 (married filing separately).
var scheduleY = []string{
	"$0 $24,800 ----------- + 10% $0 $0 $12,400 --------- + 10% $0",
	"24,800 100,800 $2,480.00 + 12% 24,800 12,400 50,400 $1,240.00 + 12% 12,400",
	"100,800 211,400 11,600.00 + 22% 100,800 50,400 105,700 5,800.00 + 22% 50,400",
	"211,400 403,550 35,932.00 + 24% 211,400 105,700 201,775 17,966.00 + 24% 105,700",
	"403,550 512,450 82,048.00 + 32% 403,550 201,775 256,225 41,024.00 + 32% 201,775",
	"512,450 768,700 116,896.00 + 35% 512,450 256,225 384,350 58,448.00 + 35% 256,225",
	"768,700 --------- 206,583.50 + 37% 768,700 384,350 ----------- 103,291.75 + 37% 384,350",
}

// Pub. 15-T (2026), page 12, annual tables of the percentage method: left standard, right with the Form W-4 Step 2 box checked. Order as printed:
// married filing jointly, single or married filing separately, head of household.
var annualTables = [3][]string{
	{
		"$0 $19,300 $0.00 0% $0 $0 $16,100 $0.00 0% $0",
		"$19,300 $44,100 $0.00 10% $19,300 $16,100 $28,500 $0.00 10% $16,100",
		"$44,100 $120,100 $2,480.00 12% $44,100 $28,500 $66,500 $1,240.00 12% $28,500",
		"$120,100 $230,700 $11,600.00 22% $120,100 $66,500 $121,800 $5,800.00 22% $66,500",
		"$230,700 $422,850 $35,932.00 24% $230,700 $121,800 $217,875 $17,966.00 24% $121,800",
		"$422,850 $531,750 $82,048.00 32% $422,850 $217,875 $272,325 $41,024.00 32% $217,875",
		"$531,750 $788,000 $116,896.00 35% $531,750 $272,325 $400,450 $58,448.00 35% $272,325",
		"$788,000 $206,583.50 37% $788,000 $400,450 $103,291.75 37% $400,450",
	},
	{
		"$0 $7,500 $0.00 0% $0 $0 $8,050 $0.00 0% $0",
		"$7,500 $19,900 $0.00 10% $7,500 $8,050 $14,250 $0.00 10% $8,050",
		"$19,900 $57,900 $1,240.00 12% $19,900 $14,250 $33,250 $620.00 12% $14,250",
		"$57,900 $113,200 $5,800.00 22% $57,900 $33,250 $60,900 $2,900.00 22% $33,250",
		"$113,200 $209,275 $17,966.00 24% $113,200 $60,900 $108,938 $8,983.00 24% $60,900",
		"$209,275 $263,725 $41,024.00 32% $209,275 $108,938 $136,163 $20,512.00 32% $108,938",
		"$263,725 $648,100 $58,448.00 35% $263,725 $136,163 $328,350 $29,224.00 35% $136,163",
		"$648,100 $192,979.25 37% $648,100 $328,350 $96,489.63 37% $328,350",
	},
	{
		"$0 $15,550 $0.00 0% $0 $0 $12,075 $0.00 0% $0",
		"$15,550 $33,250 $0.00 10% $15,550 $12,075 $20,925 $0.00 10% $12,075",
		"$33,250 $83,000 $1,770.00 12% $33,250 $20,925 $45,800 $885.00 12% $20,925",
		"$83,000 $121,250 $7,740.00 22% $83,000 $45,800 $64,925 $3,870.00 22% $45,800",
		"$121,250 $217,300 $16,155.00 24% $121,250 $64,925 $112,950 $8,077.50 24% $64,925",
		"$217,300 $271,750 $39,207.00 32% $217,300 $112,950 $140,175 $19,603.50 32% $112,950",
		"$271,750 $656,150 $56,631.00 35% $271,750 $140,175 $332,375 $28,315.50 35% $140,175",
		"$656,150 $191,171.00 37% $656,150 $332,375 $95,585.50 37% $332,375",
	},
}

// Property Appraiser, 2026 Adopted Millage Rates: 13 levies and their total, in mills.
const millageRow = "3000 Uninc. County 1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638 16.8983"

// number reads "$12,400" or "1,240.00" times scale. The result must be whole.
func number(s string, scale int64) int64 {
	s = strings.NewReplacer("$", "", ",", "").Replace(s)
	whole, part, _ := strings.Cut(s, ".")
	for unit := scale; unit > 1; unit /= 10 {
		if part == "" {
			part = "0"
		}
		whole, part = whole+part[:1], part[1:]
	}
	v, err := strconv.ParseInt(whole, 10, 64)
	if err != nil || strings.Trim(part, "0") != "" {
		panic(fmt.Sprintf("bad number %q", s))
	}
	return v
}

// readTable splits printed lines into the left and the right table. Each half ends with the rate and the amount over which it applies.
func readTable(lines []string) (left, right []row) {
	for _, line := range lines {
		var words []string
		var halves []row
		fields := strings.Fields(line)
		for i := 0; i < len(fields); i++ {
			rate, isRate := strings.CutSuffix(fields[i], "%")
			if !isRate {
				if fields[i] != "+" {
					words = append(words, fields[i])
				}
				continue
			}
			base := int64(0)
			if b := words[len(words)-1]; !strings.HasPrefix(b, "--") {
				base = number(b, 100)
			}
			r := row{number(words[0], 100), base, number(rate, 1)}
			i++ // "of the amount over", which repeats the start of the line
			if number(fields[i], 100) != r.from {
				panic("the printed line is not consistent: " + line)
			}
			halves, words = append(halves, r), nil
		}
		left, right = append(left, halves[0]), append(right, halves[1])
	}
	return left, right
}

// Filing statuses of the two status arguments in the specification.
const (
	w4Single, w4Joint, w4Head                       = 0, 1, 2
	taxSingle, taxJoint, taxHead, taxSeparately int = 0, 1, 2, 3
)

// incomeSchedules is indexed by filing status, withholdingTables by Form W-4 status and then by the Step 2 box.
var (
	incomeSchedules   = readSchedules()
	withholdingTables = readWithholding()
	levies            = readLevies()
)

func readSchedules() (s [4][]row) {
	s[taxSingle], s[taxHead] = readTable(scheduleXZ)
	s[taxJoint], s[taxSeparately] = readTable(scheduleY)
	return s
}

func readWithholding() (s [3][2][]row) {
	for i, status := range []int{w4Joint, w4Single, w4Head} {
		s[status][0], s[status][1] = readTable(annualTables[i])
	}
	return s
}

// readLevies returns the 13 levies in ten-thousandths of a mill. The printed total must agree.
func readLevies() []int64 {
	fields := strings.Fields(millageRow)[3:]
	var out []int64
	var total int64
	for _, f := range fields[:len(fields)-1] {
		out = append(out, number(f, 10_000))
		total += out[len(out)-1]
	}
	if len(out) != 13 || total != number(fields[len(fields)-1], 10_000) {
		panic("the levies do not add up to the printed total")
	}
	return out
}
