package ui

import (
	"bytes"
	"context"
	"encoding/json"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/ds"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
)

// Procedure is the name under which the project's server answers the same request.
const Procedure = "freelancer.return.v2"

// developers shows the request and the response of the calculation on the page.
func (f *form) developers(ctx context.Context) h.Node {
	return h.Section(stack, h.Aria("labelledby", "developers"),
		h.H2(h2Style, h.ID("developers"), h.T("For developers")),
		h.P(para, h.T("This is the exact request and response of the calculation above. The project's own server answers the same call as the Wire procedure "), h.Code(code, h.T(Procedure)),
			h.T(". Read "), h.Code(code, h.T("status")), h.T(" first: in a refused response the three totals are 0 and mean nothing. Amounts are whole numbers of cents.")),
		h.P(srOnly, h.Role("status"), h.Text(f.copied.Get)),
		h.Key(f.version.Get, func(ctx context.Context, _ int) h.Node {
			if !f.now.asked {
				return h.P(para, h.T("There is no request yet. The page calls the engine as soon as it can read all three amounts."))
			}
			return h.Div(two, f.document(ctx, "Request", f.now.request), f.document(ctx, "Response", f.now.answer))
		}))
}

func (f *form) document(ctx context.Context, name string, v any) h.Node {
	text, err := pretty(v)
	if err != nil {
		return h.P(para, h.T("The program made an error: "+err.Error()))
	}
	label := kit.Fn(func(t *rx.Track) string {
		if f.copied.Get(t) == name+" copied." {
			return "Copied"
		}
		return "Copy the " + strings.ToLower(name)
	})
	return h.Div(stackTight,
		h.Div(documentHead, h.H3(h3Style, h.T(name)),
			kit.Button(ctx, kit.ButtonOpts{Common: kit.Common{Size: kit.SizeSm, Disabled: func(t *rx.Track) bool { return !f.ready.Get(t) }}, Label: label, Variant: kit.Outline, Flat: true, OnClick: func() {
				ds.Copy(text, func(ok bool) {
					if ok {
						f.copied.Set(name + " copied.")
					} else {
						f.copied.Set("The browser did not allow copying. Select the text instead.")
					}
				})
			}})),
		h.Pre(document, h.TabIndex(0), h.Role("region"), h.Aria("label", name+" as JSON"), h.Code(h.T(text))))
}

// pretty writes JSON the way the server does, with line breaks and without escaped signs.
func pretty(v any) (string, error) {
	var b bytes.Buffer
	e := json.NewEncoder(&b)
	e.SetEscapeHTML(false)
	e.SetIndent("", "  ")
	err := e.Encode(v)
	return string(bytes.TrimSpace(b.Bytes())), err
}
