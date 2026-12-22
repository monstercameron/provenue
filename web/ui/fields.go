package ui

import (
	"context"
	"math"
	"strconv"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
)

// numField is a text field that holds a number in one of the kernel's units. The text is what the reader typed; read turns it into the whole number
// that goes to the service.
type numField struct {
	unit     unit
	min, max int64
	text     *rx.Signal[string]
	problem  *rx.Signal[string]
	ref      *h.ElRef
}

func newNumField(u unit, v, minimum, maximum int64) *numField {
	f := &numField{unit: u, min: minimum, max: maximum, text: rx.New(""), problem: rx.New(""), ref: &h.ElRef{}}
	f.set(v)
	return f
}

// moneyField is a field for dollars and cents that cannot be negative. The service checks the upper end.
func moneyField(v int64) *numField { return newNumField(unitMoney, v, 0, math.MaxInt64) }

// newOptionalField is a field that says "not stated" when it is empty, which is not the same as zero.
func newOptionalField(u unit, v *int64, maximum int64) *numField {
	f := newNumField(u, 0, 0, maximum)
	f.text.Set("")
	if v != nil {
		f.set(*v)
	}
	return f
}

// stated is the number of an optional field, or nil when it is empty.
func (f *numField) stated() *int64 {
	if f.text.Peek() == "" {
		return nil
	}
	v := f.value()
	return &v
}

func (f *numField) set(v int64) {
	f.text.Set(f.unit.digits(v))
	f.problem.Set("")
}

// check reads the text without showing a problem. An empty field counts as zero where zero is allowed.
func (f *numField) check() (int64, string) {
	var v int64
	if text := f.text.Peek(); text != "" || f.min > 0 {
		var err error
		if v, err = parseFixed(text, f.unit.scale); err != nil {
			return 0, err.Error()
		}
	}
	switch {
	case v < f.min && f.min == 0:
		return 0, "This cannot be less than zero."
	case v < f.min:
		return 0, "Enter " + f.unit.format(f.min) + " or more."
	case v > f.max:
		return 0, "Enter " + f.unit.format(f.max) + " or less."
	}
	return v, ""
}

// read returns the number, or shows what is wrong beside the field.
func (f *numField) read() (int64, bool) {
	v, wrong := f.check()
	f.problem.Set(wrong)
	return v, wrong == ""
}

func (f *numField) node(ctx context.Context, label, help string) h.Node {
	mode := "decimal"
	if f.unit.scale == 0 {
		mode = "numeric"
	}
	suffix := f.unit.suffix
	return kit.TextField(ctx, kit.TextFieldOpts{
		Common: kit.Common{Description: lit(help), Attrs: []h.Item{h.Ref(f.ref)}},
		Label:  kit.Lit(label), Prefix: lit(f.unit.prefix), Suffix: lit(suffix), Value: f.text, InputMode: mode, Autocomplete: "off", NoSpellcheck: true,
		Invalid: func(t *rx.Track) bool { return f.problem.Get(t) != "" },
		Error:   kit.Fn(f.problem.Get),
		OnChange: func(string) {
			if v, ok := f.read(); ok && f.text.Peek() != "" {
				f.set(v)
			}
		},
	})
}

// lit is kit.Lit, except that no text gives no element.
func lit(s string) kit.Text {
	if s == "" {
		return kit.Text{}
	}
	return kit.Lit(s)
}

// readAll reads every field, so that all problems show at once, and puts the cursor in the first field that has one.
func readAll(fs ...*numField) bool {
	var first *numField
	for _, f := range fs {
		if _, ok := f.read(); !ok && first == nil {
			first = f
		}
	}
	if first != nil {
		first.ref.Focus()
	}
	return first == nil
}

// value is the number of a field that readAll has accepted.
func (f *numField) value() int64 {
	v, _ := f.check()
	return v
}

// choiceField is a pick from a fixed list whose value is the position in the list, as the kernel counts.
type choiceField struct {
	labels  []string
	pick    *rx.Signal[string]
	problem *rx.Signal[string]
}

// unchosen is the value of a choiceField that starts empty, for a question where a silent default could be wrong.
const unchosen = -1

func newChoiceField(labels []string, v int64) *choiceField {
	f := &choiceField{labels: labels, pick: rx.New(""), problem: rx.New("")}
	if v != unchosen {
		f.pick.Set(strconv.FormatInt(v, 10))
	}
	return f
}

func (f *choiceField) value() int64 {
	v, _ := strconv.ParseInt(f.pick.Peek(), 10, 64)
	return v
}

// read reports whether something is chosen, and says so beside the field if not.
func (f *choiceField) read() bool {
	wrong := ""
	if f.pick.Peek() == "" {
		wrong = "Choose one from the list."
	}
	f.problem.Set(wrong)
	return wrong == ""
}

func (f *choiceField) label() string { return formatArg("choice", f.labels, f.value()) }

func (f *choiceField) options() []kit.Option {
	out := make([]kit.Option, len(f.labels))
	for i, l := range f.labels {
		out[i] = kit.Option{Value: strconv.Itoa(i), Label: kit.Lit(l)}
	}
	return out
}

func (f *choiceField) node(ctx context.Context, label, help string) h.Node {
	return kit.Select(ctx, kit.SelectOpts{Common: kit.Common{Description: lit(help)}, Label: kit.Lit(label), Value: f.pick, Options: f.options(),
		Searchable: len(f.labels) > 12, Placeholder: kit.Lit("Choose one"), Invalid: func(t *rx.Track) bool { return f.problem.Get(t) != "" }, Error: kit.Fn(f.problem.Get),
		OnChange: func(string) { f.problem.Set("") }})
}

// pickOne offers a few named values as a drop-down list.
func pickOne(ctx context.Context, label, help string, value *rx.Signal[string], options ...kit.Option) h.Node {
	return kit.Select(ctx, kit.SelectOpts{Common: kit.Common{Description: lit(help)}, Label: kit.Lit(label), Value: value, Options: options})
}

func option(value, label string) kit.Option { return kit.Option{Value: value, Label: kit.Lit(label)} }

func check(ctx context.Context, label, help string, on *rx.Signal[bool]) h.Node {
	return kit.Checkbox(ctx, kit.CheckboxOpts{Common: kit.Common{Description: lit(help)}, Label: kit.Lit(label), Checked: on, LabelPos: kit.CheckLabelStart})
}
