package ui

import (
	"regexp"
	"strings"

	"github.com/monstercameron/provenue/api"
)

// The kernel describes its numbers the way it stores them: "County surtax rate per 100,000 (Miami-Dade in 2026: 1000, which is 1%)". The portal shows
// and reads the same numbers as people write them, here 1%. Words about the stored form would then be wrong by a large factor, so they are taken out.
// TestPlainLabels checks that none is left.
var storedForm = []struct {
	words *regexp.Regexp
	plain string
}{
	{regexp.MustCompile(`,? in hundredths( of an? \w+)?`), ""},
	{regexp.MustCompile(` times 100, so .*$`), ""},
	{regexp.MustCompile(`,? in ten-thousandths of a mill( \([^)]*\))?`), ""},
	{regexp.MustCompile(`, per 100,000,`), ""},
	{regexp.MustCompile(` per 100,000( of wages)?`), ""},
	{regexp.MustCompile(`\d+, which is ([\d.]+%)`), "$1"},
	{regexp.MustCompile(`2700 \(2\.7%\)|\b2700\b`), "2.7%"},
	{regexp.MustCompile(` \([\d.]+%? is \d+\)`), ""},
	{regexp.MustCompile(` to six decimals; 1,000,000 for`), "; 1 for"},
	{regexp.MustCompile(` \(1,000,000 is 100%\)`), " (1 is all of it)"},
	{regexp.MustCompile(` \(1 = yes\)`), ""},
	{regexp.MustCompile(`, \(`), " ("},
}

// plainDoc rewrites a description for a number that is not shown the way it is stored. Money and counts need no change.
func plainDoc(unitName, doc string) string {
	switch unitName {
	case "cents", "count", "choice":
		return doc
	}
	for _, f := range storedForm {
		doc = f.words.ReplaceAllString(doc, f.plain)
	}
	return doc
}

// ruleDoc describes what a rule computes.
func ruleDoc(r api.Rule) string { return sentence(plainDoc(r.Unit, r.Doc)) }

// inputLabel is the text beside an input. A yes-or-no input is described in the kernel as "1 if ...", which a person does not need to see.
func inputLabel(in api.RuleInput) string {
	doc := plainDoc(in.Unit, in.Doc)
	if in.Unit == "flag" {
		doc = strings.Replace(strings.TrimPrefix(doc, "1 if "), "; 0 for ", ". Not for ", 1)
	}
	return capital(doc)
}

// inputUnit is the unit of an input that is typed as a number. Years are written without a comma.
func inputUnit(in api.RuleInput) unit {
	if in.Unit == "count" && (in.Name == "year" || strings.HasSuffix(in.Name, "Year")) && in.Min >= 1900 {
		return unitYear
	}
	return unitOf(in.Unit)
}

// formatInput writes the value of an input for the reader.
func formatInput(in api.RuleInput, v int64) string {
	if in.Unit == "flag" || in.Unit == "choice" {
		return formatArg(in.Unit, in.Choices, v)
	}
	return inputUnit(in).format(v)
}

// formatResult writes the result of a rule. A yes-or-no result keeps its number, because some rules describe their answer as 1 or 0.
func formatResult(unitName string, v int64) string {
	name, choices := unitChoices(unitName)
	s := formatArg(name, choices, v)
	if name == "flag" {
		return s + " (" + unitCount.format(v) + ")"
	}
	return s
}
