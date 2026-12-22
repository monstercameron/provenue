// Command differential compares the proved kernel with the two conventionally written control packages on random and boundary inputs.
//
// usage: go run ./bench/differential [-n points per function] [-seed s] [-md results.md]
//
// A disagreement does not say who is wrong. Each kind of disagreement is examined against the law and explained in bench/RESULTS.md.
package main

import (
	"flag"
	"fmt"
	"math/rand/v2"
	"os"
	"strings"

	"github.com/monstercameron/provenue/bench/control/teama"
	"github.com/monstercameron/provenue/bench/control/teamb"
	"github.com/monstercameron/provenue/kernel"
)

// dim is one argument: its range and the values worth hitting exactly.
type dim struct {
	name   string
	lo, hi int64
	edges  []int64
}

func money(name string, hi int64, edges ...int64) dim { return dim{name, 0, hi, edges} }
func pick(name string, n int64) dim                   { return dim{name, 0, n - 1, nil} }

type subject struct {
	name          string
	dims          []dim
	kernel, a, b  func(x []int64) int64
	kernelComment string
}

// k calls a kernel rule by name; the inputs below stay inside the proved ranges, so an error is a bug in this program.
func k(rule string, args ...int64) int64 {
	r, ok := kernel.Lookup(rule)
	if !ok {
		panic("no rule " + rule)
	}
	v, err := r.Eval(args...)
	if err != nil {
		panic(err)
	}
	return v
}

const (
	dollar  = 100
	million = 1_000_000 * dollar
	max10b  = 1_000_000_000_000
)

var brackets = []int64{12_400_00, 17_700_00, 24_800_00, 50_400_00, 67_450_00, 100_800_00, 105_700_00, 201_750_00, 201_775_00, 211_400_00, 256_200_00, 256_225_00, 384_350_00,
	403_550_00, 512_450_00, 640_600_00, 768_700_00}

func subjects() []subject {
	return []subject{
		{name: "FederalWithholding", dims: []dim{{"wages", 0, 100_000_000, nil}, {"periods", 1, 366, []int64{1, 2, 4, 12, 24, 26, 52, 260}}, pick("status", 3), pick("step2", 2),
			money("credits", 20_000*dollar, 0, 2200_00, 4400_00), money("otherIncome", 100_000*dollar, 0), money("deductions", 100_000*dollar, 0), money("extra", 1_000*dollar, 0)},
			kernel: func(x []int64) int64 {
				return k("FederalIncomeTaxWithheld", x[0], x[1], x[2], x[3], x[5], x[6], x[4], x[7], 0)
			},
			a: func(x []int64) int64 {
				return teama.FederalWithholding(x[0], x[1], int(x[2]), x[3] == 1, x[4], x[5], x[6], x[7])
			},
			b: func(x []int64) int64 {
				return teamb.FederalWithholding(x[0], x[1], int(x[2]), x[3] == 1, x[4], x[5], x[6], x[7])
			}},
		{name: "SocialSecurityEmployee", dims: []dim{money("wages", 10_000_000_000), money("ytd", max10b, 184_500_00)},
			kernel: func(x []int64) int64 { return k("SocialSecurityEmployee", x...) },
			a:      func(x []int64) int64 { return teama.SocialSecurityEmployee(x[0], x[1]) }, b: func(x []int64) int64 { return teamb.SocialSecurityEmployee(x[0], x[1]) }},
		{name: "MedicareEmployee", dims: []dim{money("wages", 10_000_000_000)}, kernel: func(x []int64) int64 { return k("MedicareEmployee", x...) },
			a: func(x []int64) int64 { return teama.MedicareEmployee(x[0]) }, b: func(x []int64) int64 { return teamb.MedicareEmployee(x[0]) }},
		{name: "AdditionalMedicareWithheld", dims: []dim{money("wages", 10_000_000_000, 200_000_00), money("ytd", max10b, 200_000_00)},
			kernel: func(x []int64) int64 { return k("AdditionalMedicareWithheld", x...) },
			a:      func(x []int64) int64 { return teama.AdditionalMedicareWithheld(x[0], x[1]) }, b: func(x []int64) int64 { return teamb.AdditionalMedicareWithheld(x[0], x[1]) }},
		{name: "SupplementalWithheld", dims: []dim{money("payment", 10_000_000_000, million), money("ytd", max10b, million)},
			kernel: func(x []int64) int64 { return k("SupplementalWageWithheld", x[0], x[1], 0, 0) },
			a:      func(x []int64) int64 { return teama.SupplementalWithheld(x[0], x[1]) }, b: func(x []int64) int64 { return teamb.SupplementalWithheld(x[0], x[1]) }},
		{name: "FUTAEmployer", dims: []dim{money("wages", 10_000_000_000, 7000_00), money("ytd", max10b, 7000_00)},
			kernel: func(x []int64) int64 { return k("FutaTax", x[0], x[1], 0) },
			a:      func(x []int64) int64 { return teama.FUTAEmployer(x[0], x[1]) }, b: func(x []int64) int64 { return teamb.FUTAEmployer(x[0], x[1]) }},
		{name: "SelfEmploymentTax", dims: []dim{money("profit", 10_000_000_000, 433_12, 433_13, 199_783_00), money("ssWages", max10b, 0, 184_500_00)},
			kernel: func(x []int64) int64 { return k("SelfEmploymentTax", x...) },
			a:      func(x []int64) int64 { return teama.SelfEmploymentTax(x[0], x[1]) }, b: func(x []int64) int64 { return teamb.SelfEmploymentTax(x[0], x[1]) }},
		{name: "CorporateIncomeTax", dims: []dim{{"income", -max10b, max10b, []int64{0}}}, kernel: func(x []int64) int64 { return k("FederalCorporateIncomeTax", x...) },
			a: func(x []int64) int64 { return teama.CorporateIncomeTax(x[0]) }, b: func(x []int64) int64 { return teamb.CorporateIncomeTax(x[0]) }},
		{name: "IndividualIncomeTax", dims: []dim{money("income", max10b, brackets...), pick("status", 4)}, kernel: func(x []int64) int64 { return k("IndividualIncomeTax", x...) },
			a: func(x []int64) int64 { return teama.IndividualIncomeTax(x[0], int(x[1])) }, b: func(x []int64) int64 { return teamb.IndividualIncomeTax(x[0], int(x[1])) }},
		{name: "ACAPaymentA", dims: []dim{{"fullTime", 0, 100_000, []int64{30, 50}}}, kernel: func(x []int64) int64 { return k("AcaPaymentNoCoverage", x[0], 0) },
			a: func(x []int64) int64 { return teama.ACAPaymentA(x[0]) }, b: func(x []int64) int64 { return teamb.ACAPaymentA(x[0]) }},
		{name: "FloridaSalesTax", dims: []dim{money("price", max10b, 5000_00)}, kernel: func(x []int64) int64 { return k("FloridaSalesTax", x[0], 1000, 1) },
			a: func(x []int64) int64 { return teama.FloridaSalesTax(x[0], min(x[0], 5000_00)) }, b: func(x []int64) int64 { return teamb.FloridaSalesTax(x[0], min(x[0], 5000_00)) }},
		{name: "FloridaCorporateTax", dims: []dim{{"income", -max10b, max10b, []int64{50_000_00}}, {"fraction", 0, 1_000_000, []int64{0, 1_000_000, 500_000}}},
			kernel: func(x []int64) int64 { return k("FloridaCorporateIncomeTax", x[0], x[1], 0, 0, 0) },
			a:      func(x []int64) int64 { return teama.FloridaCorporateTax(x[0], x[1]) }, b: func(x []int64) int64 { return teamb.FloridaCorporateTax(x[0], x[1]) }},
		{name: "FloridaApportionment", dims: []dim{money("salesFl", max10b, 0), money("salesAll", max10b, 0), money("propertyFl", max10b, 0), money("propertyAll", max10b, 0),
			money("payrollFl", max10b, 0), money("payrollAll", max10b, 0)},
			kernel: func(x []int64) int64 { return k("FloridaApportionmentFraction", x[0], x[1], x[2], x[3], x[4], x[5], 0, 0, 0) },
			a:      func(x []int64) int64 { return teama.FloridaApportionment(x[0], x[1], x[2], x[3], x[4], x[5]) },
			b:      func(x []int64) int64 { return teamb.FloridaApportionment(x[0], x[1], x[2], x[3], x[4], x[5]) }},
		{name: "FloridaReemployment", dims: []dim{money("wages", 10_000_000_000, 7000_00), money("ytd", max10b, 7000_00), {"rate", 100, 6400, []int64{100, 2700, 5400}}},
			kernel: func(x []int64) int64 { return k("FloridaReemploymentTax", x...) },
			a:      func(x []int64) int64 { return teama.FloridaReemployment(x[0], x[1], x[2]) }, b: func(x []int64) int64 { return teamb.FloridaReemployment(x[0], x[1], x[2]) }},
		{name: "FloridaNoteStampTax", dims: []dim{money("debt", max10b, 699_900_00, 700_000_00, 100_00)}, kernel: func(x []int64) int64 { return k("FloridaNoteStampTax", x...) },
			a: func(x []int64) int64 { return teama.FloridaNoteStampTax(x[0]) }, b: func(x []int64) int64 { return teamb.FloridaNoteStampTax(x[0]) }},
	}
}

// sample draws a value: half the time near an edge, otherwise spread evenly over orders of magnitude.
func (d dim) sample(r *rand.Rand) int64 {
	if d.hi-d.lo < 10 {
		return d.lo + r.Int64N(d.hi-d.lo+1)
	}
	if len(d.edges) > 0 && r.IntN(2) == 0 {
		return max(d.lo, min(d.hi, d.edges[r.IntN(len(d.edges))]+r.Int64N(5)-2))
	}
	span := int64(10)
	for range r.IntN(13) {
		span *= 10
	}
	v := r.Int64N(min(span, d.hi) + 1)
	if d.lo < 0 && r.IntN(4) == 0 {
		v = -v
	}
	return max(d.lo, min(d.hi, v))
}

// point draws one value for each argument.
func (s subject) point(r *rand.Rand) []int64 {
	x := make([]int64, len(s.dims))
	for i, d := range s.dims {
		x[i] = d.sample(r)
	}
	if s.name == "FloridaApportionment" { // a Florida amount is part of the total
		for i := 0; i < 6; i += 2 {
			x[i] = min(x[i], x[i+1])
		}
	}
	return x
}

type diff struct {
	n, worst int64
	example  []int64
	k, other int64
}

func (d *diff) see(x []int64, kv, ov int64) {
	if kv == ov {
		return
	}
	d.n++
	gap := kv - ov
	if gap < 0 {
		gap = -gap
	}
	if gap > d.worst || d.example == nil {
		d.worst, d.example, d.k, d.other = gap, append([]int64(nil), x...), kv, ov
	}
}

func main() {
	n := flag.Int("n", 1_000_000, "points per function")
	seed := flag.Uint64("seed", 1, "random seed")
	md := flag.String("md", "", "write a Markdown table to this file")
	print1 := flag.String("fingerprint", "", "teama or teamb: print only a hash of that package's answers for each function (used by bench/mutation/gomut)")
	flag.Parse()
	if *print1 != "" {
		for _, s := range append(subjects(), localSubjects()...) {
			f, r, h := s.a, rand.New(rand.NewPCG(*seed, 7)), uint64(7)
			if *print1 == "teamb" {
				f = s.b
			}
			for range *n {
				h = h*1_000_003 + uint64(f(s.point(r)))
			}
			fmt.Println(s.name, h)
		}
		return
	}
	var b strings.Builder
	fmt.Fprintf(&b, "| Function | Points | Differs from team A | Largest gap (cents) | Differs from team B | Largest gap (cents) |\n|---|---|---|---|---|---|\n")
	for _, s := range append(subjects(), localSubjects()...) {
		r := rand.New(rand.NewPCG(*seed, 7))
		var da, db diff
		for range *n {
			x := s.point(r)
			kv := s.kernel(x)
			da.see(x, kv, s.a(x))
			db.see(x, kv, s.b(x))
		}
		fmt.Fprintf(&b, "| %s | %d | %d | %d | %d | %d |\n", s.name, *n, da.n, da.worst, db.n, db.worst)
		for t, d := range map[string]diff{"A": da, "B": db} {
			if d.n > 0 {
				fmt.Printf("%s vs team %s: %d of %d differ; largest at %v: kernel %d, team %d\n", s.name, t, d.n, *n, d.example, d.k, d.other)
			}
		}
	}
	fmt.Print(b.String())
	if *md != "" {
		if err := os.WriteFile(*md, []byte(b.String()), 0o644); err != nil {
			panic(err)
		}
	}
}
