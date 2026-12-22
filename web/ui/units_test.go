package ui

import (
	"errors"
	"math"
	"slices"
	"testing"

	"github.com/monstercameron/provenue/tax"
)

func TestParseFixed(t *testing.T) {
	tests := []struct {
		text  string
		scale int
		want  int64
		err   error
	}{
		{"0", 2, 0, nil},
		{"1", 2, 100, nil},
		{"1.5", 2, 150, nil},
		{"1.05", 2, 105, nil},
		{".5", 2, 50, nil},
		{"5.", 2, 500, nil},
		{"007", 2, 700, nil},
		{" $1,234.50 ", 2, 123450, nil},
		{"$ 12", 2, 1200, nil},
		{"-$3.00", 2, -300, nil},
		{"-3", 2, -300, nil},
		{"1,000,000", 2, 100000000, nil},
		{"0.10", 2, 10, nil},
		{"0.29", 2, 29, nil}, // 0.29*100 is 28.999... in floating point
		{"4.35", 2, 435, nil},
		{"1.500", 2, 150, nil},
		{"2.7", 3, 2700, nil},
		{"2.7%", 3, 2700, nil},
		{"0.25", 6, 250000, nil},
		{"12", 0, 12, nil},
		{"12.0", 0, 12, nil},
		{"92233720368547758.07", 2, math.MaxInt64, nil},
		{"92233720368547758.08", 2, 0, errTooLarge},
		{"99999999999999999999", 2, 0, errTooLarge},
		{"1.005", 2, 0, errTooFine},
		{"12.5", 0, 0, errTooFine},
		{"", 2, 0, errSyntax},
		{"   ", 2, 0, errSyntax},
		{"$", 2, 0, errSyntax},
		{"-", 2, 0, errSyntax},
		{".", 2, 0, errSyntax},
		{"1,5", 2, 0, errSyntax},
		{"1,50", 2, 0, errSyntax},
		{"1000,000", 2, 0, errSyntax},
		{",100", 2, 0, errSyntax},
		{"1,,000", 2, 0, errSyntax},
		{"1.2.3", 2, 0, errSyntax},
		{"1.2,3", 2, 0, errSyntax},
		{"12abc", 2, 0, errSyntax},
		{"1e3", 2, 0, errSyntax},
		{"--1", 2, 0, errSyntax},
		{"1 000", 2, 0, errSyntax},
		{"१२", 2, 0, errSyntax},
	}
	for _, tt := range tests {
		got, err := parseFixed(tt.text, tt.scale)
		if got != tt.want || !errors.Is(err, tt.err) {
			t.Errorf("parseFixed(%q, %d) = %d, %v; want %d, %v", tt.text, tt.scale, got, err, tt.want, tt.err)
		}
	}
}

func TestFormatFixed(t *testing.T) {
	tests := []struct {
		v     int64
		scale int
		trim  bool
		want  string
	}{
		{0, 2, false, "0.00"},
		{5, 2, false, "0.05"},
		{-5, 2, false, "-0.05"},
		{123450, 2, false, "1,234.50"},
		{100000000, 2, false, "1,000,000.00"},
		{2700, 3, true, "2.7"},
		{1000, 3, true, "1"},
		{62, 3, true, "0.062"},
		{1000000, 6, true, "1"},
		{12345, 0, true, "12,345"},
		{100, 0, true, "100"},
		{math.MinInt64, 2, false, "-92,233,720,368,547,758.08"},
	}
	for _, tt := range tests {
		if got := formatFixed(tt.v, tt.scale, tt.trim); got != tt.want {
			t.Errorf("formatFixed(%d, %d, %v) = %q, want %q", tt.v, tt.scale, tt.trim, got, tt.want)
		}
	}
}

// Every number that can be shown can be typed back without change.
func TestFormatParseRoundTrip(t *testing.T) {
	for _, scale := range []int{0, 2, 3, 4, 6} {
		for _, v := range []int64{0, 1, 9, 10, 99, 100, 101, 999, 1000, 12345, 99999, 100000, 123456789, math.MaxInt64, -1, -100, -98765} {
			for _, trim := range []bool{false, true} {
				text := formatFixed(v, scale, trim)
				if got, err := parseFixed(text, scale); err != nil || got != v {
					t.Errorf("parseFixed(formatFixed(%d, %d, %v)) = %d, %v (text %q)", v, scale, trim, got, err, text)
				}
			}
		}
	}
}

// The portal and package tax write money the same way.
func TestMoneyMatchesTax(t *testing.T) {
	for _, v := range []int64{0, 1, -1, 99, 100, 123456789, -123456789, math.MaxInt64, math.MinInt64} {
		if got, want := unitMoney.format(v), tax.Money(v).String(); got != want {
			t.Errorf("unitMoney.format(%d) = %q, tax writes %q", v, got, want)
		}
	}
}

func TestFormatArg(t *testing.T) {
	tests := []struct {
		unit    string
		choices []string
		v       int64
		want    string
	}{
		{"cents", nil, 200000, "$2,000.00"},
		{"rate", nil, 2700, "2.7%"},
		{"count", nil, 26, "26"},
		{"flag", nil, 0, "No"},
		{"flag", nil, 1, "Yes"},
		{"choice", []string{"Single", "Joint"}, 1, "Joint"},
		{"choice", []string{"Single", "Joint"}, 7, "7"},
		{"fraction", nil, 250000, "0.25"},
		{"mill4", nil, 45740, "4.574 mills"},
		{"qty", nil, 1250, "12.5"},
		{"gallons", nil, 1200, "1,200 gallons"},
	}
	for _, tt := range tests {
		if got := formatArg(tt.unit, tt.choices, tt.v); got != tt.want {
			t.Errorf("formatArg(%q, %d) = %q, want %q", tt.unit, tt.v, got, tt.want)
		}
	}
}

func TestDates(t *testing.T) {
	for _, c := range []struct{ iso, month, day string }{
		{"2026-04-30", "April 2026", "30"}, {"2027-02-01", "February 2027", "1"}, {"", "", ""}, {"monthly", "monthly", ""},
		{"2026-13-01", "2026-13-01", ""}, {"2026-04-xx", "2026-04-xx", ""},
	} {
		if month, day := monthOf(c.iso), dayOf(c.iso); month != c.month || day != c.day {
			t.Errorf("%q: got %q and %q, want %q and %q", c.iso, month, day, c.month, c.day)
		}
	}
}

// Facts stand under the taxes that they can change, in the order of the taxes, and every fact stands there once.
func TestOpenGroups(t *testing.T) {
	lines := []tax.Line{{Name: "Income tax", Rule: "A", Amount: 100}, {Name: "Sales tax", Rule: "B", Amount: 200}, {Name: "Sales tax", Rule: "C", Amount: 50}}
	got := openGroups(lines, []tax.OpenCondition{{Text: "on sales", Rules: []string{"B", "C"}}, {Text: "on income", Rules: []string{"A"}}, {Text: "on both", Rules: []string{"A", "B"}}, {Text: "on income too", Rules: []string{"A"}}})
	want := []struct {
		taxes string
		facts []string
	}{{"Income tax $1.00", []string{"on income", "on income too"}}, {"Income tax $1.00; Sales tax $2.00", []string{"on both"}}, {"Sales tax $2.50", []string{"on sales"}}}
	if len(got) != len(want) {
		t.Fatalf("%d groups, want %d: %v", len(got), len(want), got)
	}
	for i, w := range want {
		var facts []string
		for _, f := range got[i].facts {
			facts = append(facts, f.Text)
		}
		if got[i].taxes != w.taxes || !slices.Equal(facts, w.facts) {
			t.Errorf("group %d is %q with %q, want %q with %q", i, got[i].taxes, facts, w.taxes, w.facts)
		}
	}
}
