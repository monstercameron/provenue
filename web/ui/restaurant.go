package ui

import (
	"context"
	"slices"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"

	"github.com/monstercameron/provenue/tax"
)

// openFields ask how long a place that serves alcohol has been open, and for the revenue that decides the county's homeless and domestic violence tax.
type openFields struct {
	ages                         []tax.Opened
	opened                       *choiceField
	lastYear, first45, firstFood *numField
	veterans                     *rx.Signal[bool]
}

// newOpenFields fills the fields. labels name the ages in the same order. The age starts unchosen unless it is known, so that nobody gets a silent default.
func newOpenFields(ages []tax.Opened, labels []string, opened tax.Opened, lastYear, first45, firstFood tax.Money, veterans bool) *openFields {
	return &openFields{ages: ages, opened: newChoiceField(labels, int64(slices.Index(ages, opened))), lastYear: moneyField(int64(lastYear)), first45: moneyField(int64(first45)),
		firstFood: moneyField(int64(firstFood)), veterans: rx.New(veterans)}
}

// age is the choice made, or empty.
func (f *openFields) age() tax.Opened {
	if f.opened.pick.Peek() == "" {
		return ""
	}
	return f.ages[f.opened.value()]
}

func (f *openFields) is(a tax.Opened) rx.Getter[bool] {
	return func(t *rx.Track) bool { f.opened.pick.Get(t); return f.age() == a }
}

// fields are the number fields that count for the age chosen. year is true on the form for a whole year, which also needs the food sales of the first days.
func (f *openFields) fields(year bool) []*numField {
	switch f.age() {
	case tax.OpenBefore:
		return []*numField{f.lastYear}
	case tax.OpenNew:
		if year {
			return []*numField{f.first45, f.firstFood}
		}
		return []*numField{f.first45}
	}
	return nil
}

func (f *openFields) node(ctx context.Context, year bool) h.Node {
	return h.Div(formStyle,
		f.opened.node(ctx, "How long has the place been open?", "A county tax on food and drinks depends on it. A place that opened less than 45 days before the end of last year still counts as new."),
		h.If(f.is(tax.OpenBefore), func(ctx context.Context) h.Node {
			help := "The tax starts above $400,000 a year."
			if !year {
				help += " For a sale in January, enter the year before that: a new status starts on February 1."
			}
			return f.lastYear.node(ctx, "The place's revenue last year", help)
		}),
		h.If(f.is(tax.OpenNew), func(ctx context.Context) h.Node {
			items := []h.Item{formStyle, f.first45.node(ctx, "The place's revenue in its first 45 days", "All income of these days, before tax. It is projected to a year.")}
			if year {
				items = append(items, f.firstFood.node(ctx, "Food and drink sales in the first 45 days", "The part of the year's food and drink sales above. A new place owes the tax on all of it."))
			}
			return h.Div(items...)
		}),
		check(ctx, "The seller is a veterans' organization", "Then this county tax is not due.", f.veterans))
}
