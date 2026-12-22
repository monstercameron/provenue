package ui

import (
	"errors"
	"math"
	"strings"

	"github.com/monstercameron/provenue/tax"
)

var (
	errAmount   = errors.New("This is not an amount. Type dollars, for example 85000 or 85,000.50.")
	errNegative = errors.New("An amount cannot be negative.")
	errLarge    = errors.New("This amount is too large.")
	errEmpty    = errors.New("Type an amount. If there was none, type 0.")
)

// parseMoney reads dollars and cents from the digits alone, so that no amount passes through floating point.
func parseMoney(text string) (int64, error) {
	s := strings.TrimSpace(text)
	if s == "" {
		return 0, errEmpty
	}
	for _, minus := range []string{"-", "−", "$-", "$−", "("} {
		if strings.HasPrefix(s, minus) {
			return 0, errNegative
		}
	}
	s = strings.TrimSpace(strings.TrimPrefix(s, "$"))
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
	if whole+frac == "" || len(frac) > 2 {
		return 0, errAmount
	}
	digits := whole + frac + strings.Repeat("0", 2-len(frac))
	for _, r := range digits {
		if r < '0' || r > '9' {
			return 0, errAmount
		}
	}
	var n int64
	for _, r := range digits {
		if n > (math.MaxInt64-9)/10 {
			return 0, errLarge
		}
		n = n*10 + int64(r-'0')
	}
	return n, nil
}

// dollars writes an amount, without cents when there are none.
func dollars(cents int64) string { return strings.TrimSuffix(tax.Money(cents).String(), ".00") }

// plain is an amount for a text field, which has the currency sign beside it.
func plain(cents int64) string { return strings.TrimPrefix(dollars(cents), "$") }

// sentence ends a text with a full stop.
func sentence(s string) string {
	if s == "" || strings.HasSuffix(s, ".") {
		return s
	}
	return s + "."
}

func capital(s string) string {
	if s == "" {
		return s
	}
	return strings.ToUpper(s[:1]) + s[1:]
}
