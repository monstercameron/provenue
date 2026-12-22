package main

import (
	"slices"
	"strings"

	"github.com/monstercameron/provenue/bench/control/teama"
	"github.com/monstercameron/provenue/bench/control/teamb"
	"github.com/monstercameron/provenue/kernel"
)

// code finds the number of the label that starts with prefix in a "choice:" input of a rule.
func code(rule, input, prefix string) int64 {
	r, _ := kernel.Lookup(rule)
	for _, in := range r.Inputs {
		if in.Name == input {
			labels := strings.Split(strings.TrimPrefix(in.Unit, "choice:"), ",")
			if i := slices.IndexFunc(labels, func(l string) bool { return strings.HasPrefix(l, prefix) }); i >= 0 {
				return int64(i)
			}
		}
	}
	panic("no label " + prefix + " in " + rule)
}

// localSubjects are the Miami-Dade functions.
func localSubjects() []subject {
	unincorporated := code("PropertyTaxBill2026", "area", "3000")
	return []subject{
		{name: "DeedTaxMiamiDade", dims: []dim{money("consideration", max10b, 0, 100_00), pick("singleFamily", 2)},
			kernel: func(x []int64) int64 { return k("MiamiDadeDeedTax", x...) },
			a:      func(x []int64) int64 { return teama.DeedTaxMiamiDade(x[0], x[1] == 1) }, b: func(x []int64) int64 { return teamb.DeedTaxMiamiDade(x[0], x[1] == 1) }},
		{name: "MiamiDadeLodgingTaxes", dims: []dim{money("rent", max10b), pick("place", 3)}, // places 0 to 2 mean the same in the specification and in the kernel
			kernel: func(x []int64) int64 {
				return k("TouristDevelopmentTax", x...) + k("ProfessionalSportsTax", x...) + k("ConventionDevelopmentTax", x...)
			},
			a: func(x []int64) int64 { return teama.MiamiDadeLodgingTaxes(x[0], int(x[1])) }, b: func(x []int64) int64 { return teamb.MiamiDadeLodgingTaxes(x[0], int(x[1])) }},
		{name: "PropertyTaxUnincorporated", dims: []dim{money("value", max10b)},
			kernel: func(x []int64) int64 { return k("PropertyTaxBill2026", x[0], x[0], unincorporated) },
			a:      func(x []int64) int64 { return teama.PropertyTaxUnincorporated(x[0]) }, b: func(x []int64) int64 { return teamb.PropertyTaxUnincorporated(x[0]) }},
	}
}
