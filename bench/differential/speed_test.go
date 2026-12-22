package main

import (
	"testing"

	"github.com/monstercameron/provenue/bench/control/teama"
	"github.com/monstercameron/provenue/bench/control/teamb"
	"github.com/monstercameron/provenue/kernel"
)

var sink int64

// BenchmarkSpeed compares the proved kernel, range checks included, with the conventional versions.
func BenchmarkSpeed(b *testing.B) {
	run := func(name string, f func(i int64) int64) {
		b.Run(name, func(b *testing.B) {
			var i int64
			for b.Loop() {
				i = (i + 7919) % 50_000_000
				sink = f(i)
			}
		})
	}
	run("withholding/kernel", func(i int64) int64 { v, _ := kernel.FederalIncomeTaxWithheld(i, 26, 1, 0, 0, 0, 0, 0, 0); return v })
	run("withholding/teama", func(i int64) int64 { return teama.FederalWithholding(i, 26, 1, false, 0, 0, 0, 0) })
	run("withholding/teamb", func(i int64) int64 { return teamb.FederalWithholding(i, 26, 1, false, 0, 0, 0, 0) })
	run("incometax/kernel", func(i int64) int64 { v, _ := kernel.IndividualIncomeTax(i, 1); return v })
	run("incometax/teama", func(i int64) int64 { return teama.IndividualIncomeTax(i, 1) })
	run("incometax/teamb", func(i int64) int64 { return teamb.IndividualIncomeTax(i, 1) })
	run("selfemployment/kernel", func(i int64) int64 { v, _ := kernel.SelfEmploymentTax(i, 0); return v })
	run("selfemployment/teama", func(i int64) int64 { return teama.SelfEmploymentTax(i, 0) })
	run("selfemployment/teamb", func(i int64) int64 { return teamb.SelfEmploymentTax(i, 0) })
}
