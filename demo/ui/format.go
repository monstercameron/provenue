package ui

import (
	"errors"
	"math"
	"strconv"
	"strings"
	"time"

	"github.com/monstercameron/provenue/demo/engine"
	"github.com/monstercameron/provenue/kernel"
	"github.com/monstercameron/provenue/tax"
)

// The sentences under the price question. Each says what is wrong with the text, because "type an amount" does not help someone who did.
var (
	errAmount   = errors.New("Type an amount in dollars, for example 2000 or 1,250.50.")
	errNegative = errors.New("The amount cannot be below zero.")
	errCents    = errors.New("Use at most two digits after the point.")
	errLarge    = errors.New("Choose an amount between $0 and " + engine.Money(engine.MaxWanted).String() + ".")
)

// parseMoney reads dollars and cents from the digits alone, so that no amount passes through floating point.
func parseMoney(text string) (engine.Money, error) {
	s := strings.TrimSpace(strings.TrimPrefix(strings.TrimSpace(text), "$"))
	for _, minus := range []string{"-", "\u2212"} {
		if rest, ok := strings.CutPrefix(s, minus); ok {
			if _, err := parseMoney(rest); err == nil || err == errCents || err == errLarge {
				return 0, errNegative
			}
			return 0, errAmount
		}
	}
	whole, frac, _ := strings.Cut(s, ".")
	if strings.Contains(whole, ",") {
		groups := strings.Split(whole, ",")
		for i, g := range groups {
			if g == "" || len(g) > 3 || (i > 0 && len(g) != 3) {
				return 0, errAmount
			}
		}
		whole = strings.Join(groups, "")
	}
	digits := whole + frac
	if digits == "" || strings.Trim(digits, "0123456789") != "" {
		return 0, errAmount
	}
	if len(frac) > 2 {
		return 0, errCents
	}
	var n int64
	for _, r := range digits + strings.Repeat("0", 2-len(frac)) {
		if n > (math.MaxInt64-9)/10 {
			return 0, errLarge
		}
		n = n*10 + int64(r-'0')
	}
	return engine.Money(n), nil
}

// plainMoney is an amount for a text field: no currency sign, and no cents when there are none.
func plainMoney(m engine.Money) string {
	return strings.TrimSuffix(strings.TrimPrefix(m.String(), "$"), ".00")
}

// signed writes a change with its sign.
func signed(m engine.Money) string {
	if m > 0 {
		return "+" + m.String()
	}
	return m.String()
}

// group puts commas between thousands.
func group(v int64) string {
	s := engine.Money(v * 100).String()
	return strings.Replace(strings.TrimSuffix(s, ".00"), "$", "", 1)
}

// decimal writes v, a whole number of units of 10^-scale, without zeros at its end.
func decimal(v int64, scale int) string {
	s := strconv.FormatInt(v, 10)
	for len(s) <= scale {
		s = "0" + s
	}
	whole, frac := s[:len(s)-scale], strings.TrimRight(s[len(s)-scale:], "0")
	if frac == "" {
		return whole
	}
	return whole + "." + frac
}

// value writes a number of the kernel the way people write it.
func value(unit string, v int64) string {
	if labels, ok := strings.CutPrefix(unit, "choice:"); ok {
		if all := strings.Split(labels, ","); v >= 0 && v < int64(len(all)) {
			return all[v]
		}
	}
	switch unit {
	case "cents":
		return engine.Money(v).String()
	case "flag":
		if v == 1 {
			return "Yes"
		}
		return "No"
	case "rate":
		return decimal(v, 3) + "%"
	case "fraction":
		return decimal(v, 4) + "%"
	}
	return group(v)
}

// inputLabel is the text beside an argument. Some of the kernel's descriptions explain how a number is stored, which is not how it is shown here.
func inputLabel(in kernel.Input) string {
	switch in.Unit {
	case "rate", "fraction":
		s, _, _ := strings.Cut(in.Doc, " per 100,000")
		s, _, _ = strings.Cut(s, " to six decimals")
		return strings.TrimSuffix(s, ",")
	}
	return in.Doc
}

func capital(s string) string {
	if s == "" {
		return s
	}
	return strings.ToUpper(s[:1]) + s[1:]
}

// sentence ends a text with a full stop.
func sentence(s string) string {
	if s == "" || strings.HasSuffix(s, ".") {
		return s
	}
	return s + "."
}

// day writes 2026-12-15 as "December 15, 2026".
func day(iso string) string {
	t, err := time.Parse(time.DateOnly, iso)
	if err != nil {
		return iso
	}
	return t.Format("January 2, 2006")
}

func govTitle(g tax.Government) string {
	switch g {
	case tax.Federal:
		return "United States"
	case tax.Florida:
		return "Florida"
	}
	return "Miami-Dade County"
}
