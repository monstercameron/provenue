package ui

import (
	"errors"
	"math"
	"strconv"
	"strings"
)

// The ways a typed number can be wrong. The messages are shown next to the field.
var (
	errSyntax   = errors.New("This is not a number we can read. Use digits, for example 1250 or 1,250.50.")
	errTooFine  = errors.New("This has too many digits after the point.")
	errTooLarge = errors.New("This number is too large.")
)

// parseFixed reads a decimal number and returns it as a whole number of units of 10^-scale, for example parseFixed("1,250.5", 2) = 125050. It works
// on the digits alone, so no amount passes through floating point. Commas are accepted only where they separate thousands, which keeps "1,5" from
// being read as 15. A leading or trailing currency or percent sign is ignored.
func parseFixed(text string, scale int) (int64, error) {
	s := strings.TrimSpace(text)
	neg := strings.HasPrefix(s, "-")
	s = strings.TrimSpace(strings.TrimPrefix(s, "-"))
	s = strings.TrimSpace(strings.TrimSuffix(strings.TrimPrefix(s, "$"), "%"))
	whole, frac, _ := strings.Cut(s, ".")
	if whole == "" && frac == "" {
		return 0, errSyntax
	}
	if strings.Contains(whole, ",") {
		groups := strings.Split(whole, ",")
		for i, g := range groups {
			if len(g) > 3 || g == "" || (i > 0 && len(g) != 3) {
				return 0, errSyntax
			}
		}
		whole = strings.Join(groups, "")
	}
	for _, r := range whole + frac {
		if r < '0' || r > '9' {
			return 0, errSyntax
		}
	}
	if len(frac) > scale {
		if strings.Trim(frac[scale:], "0") != "" {
			return 0, errTooFine
		}
		frac = frac[:scale]
	}
	digits := whole + frac + strings.Repeat("0", scale-len(frac))
	var n int64
	for _, r := range digits {
		d := int64(r - '0')
		if n > (math.MaxInt64-d)/10 {
			return 0, errTooLarge
		}
		n = n*10 + d
	}
	if neg {
		n = -n
	}
	return n, nil
}

// formatFixed writes v, a whole number of units of 10^-scale, as a decimal number with thousands separators. With trim it drops zeros at the end of
// the fraction. It is the inverse of parseFixed.
func formatFixed(v int64, scale int, trim bool) string {
	sign, u := "", uint64(v)
	if v < 0 {
		sign, u = "-", -u
	}
	digits := strconv.FormatUint(u, 10)
	if len(digits) <= scale {
		digits = strings.Repeat("0", scale-len(digits)+1) + digits
	}
	whole, frac := digits[:len(digits)-scale], digits[len(digits)-scale:]
	for i := len(whole) - 3; i > 0; i -= 3 {
		whole = whole[:i] + "," + whole[i:]
	}
	if trim {
		frac = strings.TrimRight(frac, "0")
	}
	if frac != "" {
		frac = "." + frac
	}
	return sign + whole + frac
}

// unit says how a kernel number is typed and shown.
type unit struct {
	scale          int
	prefix, suffix string
	trim           bool
	// plain leaves out the thousands separators.
	plain bool
	// hint is a sentence for the help text under a field.
	hint string
}

var (
	unitMoney   = unit{scale: 2, prefix: "$"}
	unitCount   = unit{trim: true}
	unitPercent = unit{scale: 3, suffix: "%", trim: true}
	unitYear    = unit{plain: true}
)

// units maps the kernel's unit names to the way people write them. Rates are stored per 100,000, so one percent is 1,000.
var units = map[string]unit{
	"cents":      unitMoney,
	"count":      unitCount,
	"rate":       {scale: 3, suffix: "%", trim: true, hint: "Enter a percentage, for example 2.7."},
	"fraction":   {scale: 6, trim: true, hint: "Enter a share between 0 and 1. All of it is 1."},
	"mill4":      {scale: 4, suffix: "mills", trim: true, hint: "One mill is $1 of tax for each $1,000 of value."},
	"billionths": {scale: 9, trim: true},
	"hundredths": {scale: 2, trim: true, hint: "Up to two digits after the point."},
	"qty":        {scale: 2, trim: true, hint: "Up to two digits after the point."},
}

// unitOf returns the unit with this name. A unit the portal does not know is shown as a plain whole number followed by its name.
func unitOf(name string) unit {
	if u, ok := units[name]; ok {
		return u
	}
	return unit{suffix: name, trim: true}
}

// digits writes a value without its prefix and suffix.
func (u unit) digits(v int64) string {
	s := formatFixed(v, u.scale, u.trim)
	if u.plain {
		s = strings.ReplaceAll(s, ",", "")
	}
	return s
}

// format writes a value with its sign, prefix and suffix, for example "$1,234.50", "2.7%" or "-$3.00".
func (u unit) format(v int64) string {
	s := u.digits(v)
	if neg, ok := strings.CutPrefix(s, "-"); ok {
		s = "-" + u.prefix + neg
	} else {
		s = u.prefix + s
	}
	switch u.suffix {
	case "", "%":
		return s + u.suffix
	}
	return s + " " + u.suffix
}

// formatArg writes one argument of a kernel rule for the reader.
func formatArg(unitName string, choices []string, v int64) string {
	switch unitName {
	case "flag":
		if v == 0 {
			return "No"
		}
		return "Yes"
	case "choice":
		if v >= 0 && v < int64(len(choices)) {
			return choices[v]
		}
		return strconv.FormatInt(v, 10)
	}
	return unitOf(unitName).format(v)
}

// months in the order of the calendar, for formatDate.
var months = [...]string{"January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"}

// dateParts splits 2026-04-30 into the month's name, the day and the year.
func dateParts(iso string) (month, day, year string, ok bool) {
	if len(iso) != 10 || iso[4] != '-' || iso[7] != '-' {
		return "", "", "", false
	}
	m, errM := strconv.Atoi(iso[5:7])
	d, errD := strconv.Atoi(iso[8:])
	if errM != nil || errD != nil || m < 1 || m > 12 || d < 1 || d > 31 {
		return "", "", "", false
	}
	return months[m-1], strconv.Itoa(d), iso[:4], true
}

// formatDate turns 2026-04-30 into "April 30, 2026". Text in another form is returned unchanged.
func formatDate(iso string) string {
	if m, d, y, ok := dateParts(iso); ok {
		return m + " " + d + ", " + y
	}
	return iso
}

// monthOf turns 2026-04-30 into "April 2026". Text in another form is returned unchanged.
func monthOf(iso string) string {
	if m, _, y, ok := dateParts(iso); ok {
		return m + " " + y
	}
	return iso
}

// dayOf turns 2026-04-30 into "30". Text in another form has no day.
func dayOf(iso string) string {
	_, d, _, _ := dateParts(iso)
	return d
}
