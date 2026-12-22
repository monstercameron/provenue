package freelancer

import (
	"testing"

	"github.com/monstercameron/provenue/kernel"
)

// TestWageBaseReturns works out returns with net earnings just below, at and above the $184,500 of Schedule SE, line 7. The expected dollars were
// printed by the two blind calculators, bench/return/blind/calc.py and bench/return/blind3/calc3.py, which agree on each of them.
//
// A return of this kind cannot notice a base that is wrong by up to four dollars: line 10 is a whole-dollar amount, and 12.4% of $184,500 and of
// $184,504 are both printed as $22,878. TestWageBaseWithWages covers that.
func TestWageBaseReturns(t *testing.T) {
	for _, c := range []struct{ profit, net, socialSecurity, medicare, both, total int64 }{
		{199_769, 184_487, 22_876, 5_350, 28_226, 53_379},
		{199_770, 184_488, 22_877, 5_350, 28_227, 53_380},
		{199_778, 184_495, 22_877, 5_350, 28_227, 53_381},
		{199_779, 184_496, 22_878, 5_350, 28_228, 53_382},
		{199_782, 184_499, 22_878, 5_350, 28_228, 53_383},
		{199_783, 184_500, 22_878, 5_351, 28_229, 53_384},
		{199_784, 184_501, 22_878, 5_351, 28_229, 53_384},
		{199_788, 184_504, 22_878, 5_351, 28_229, 53_385},
		{199_789, 184_505, 22_878, 5_351, 28_229, 53_385},
		{199_800, 184_515, 22_878, 5_351, 28_229, 53_387},
	} {
		out := Run(inScope(c.profit*100+10_000_00, 10_000_00, 30_000_00))
		if out.Status != Calculated {
			t.Errorf("profit %d: %s %+v", c.profit, out.Status, out.Refusals)
			continue
		}
		got := amounts(out)
		for id, want := range map[string]int64{"netEarnings": c.net, "socialSecurityPart": c.socialSecurity, "medicarePart": c.medicare, "selfEmployment": c.both, "totalTax": c.total} {
			if v, ok := got[id]; !ok || v != want*100 {
				t.Errorf("profit %d: %s is %d cents, the blind calculators have %d dollars", c.profit, id, v, want)
			}
		}
	}
}

// TestWageBaseWithWages follows Schedule SE, lines 6 to 10, by hand for a person who also has wages: line 9 is $184,500 less the wages of line 8d, and
// line 10 is 12.4% of the smaller of lines 6 and 9. The return refuses wages, but its rule takes them, and with them one dollar of the base shows.
func TestWageBaseWithWages(t *testing.T) {
	for _, c := range []struct{ wages, net, line10 int64 }{
		// Line 9 is $84,504, and 12.4% of it is $10,478.496. One dollar more would give $10,478.62, printed as $10,479.
		{99_996, 84_503, 10_478},
		{99_996, 84_504, 10_478},
		{99_996, 84_505, 10_478},
		{99_996, 150_000, 10_478},
		// Line 9 is $84,496, and 12.4% of it is $10,477.504. One dollar less would give $10,477.38, printed as $10,477.
		{100_004, 84_495, 10_477},
		{100_004, 84_496, 10_478},
		{100_004, 84_497, 10_478},
		{100_004, 150_000, 10_478},
		// Line 9 is $5, $4, $0 and $0: 12.4% is $0.62, $0.496, nothing and nothing.
		{184_495, 50_000, 1},
		{184_496, 50_000, 0},
		{184_500, 50_000, 0},
		{184_501, 50_000, 0},
	} {
		got, err := kernel.ScheduleSeSocialSecurity(c.net*100, c.wages*100)
		if err != nil || got != c.line10*100 {
			t.Errorf("wages %d, net earnings %d: line 10 is %d cents (%v), the form gives %d dollars", c.wages, c.net, got, err, c.line10)
		}
	}
}
