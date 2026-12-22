package ui

import (
	"fmt"

	"github.com/monstercameron/GoWebFrameWerks/css"

	"github.com/monstercameron/GoWebFrameWidgets/ds"
)

// The demo belongs to the portal, so it has the portal's paper, ink and type (see web/ui/theme.go): a ledger with hairlines, figures on the right, a double
// rule under a total, a colour for each government, and serif type for the words of the law only.
const (
	fontBody = `Seravek, "Gill Sans Nova", Ubuntu, Calibri, "Source Sans 3", "Noto Sans", system-ui, sans-serif`
	fontLaw  = `Charter, "Bitstream Charter", "Sitka Text", Cambria, "Noto Serif", Georgia, serif`
)

var theme = ds.Config{
	Accent:  ds.Pair{Light: "#17603F", Dark: "#8FD0AE"},
	Signal:  ds.Pair{Light: "#A83226", Dark: "#F2978B"},
	Corners: ds.CornersSoft,
	Fonts:   ds.Fonts{Display: fontBody, Body: fontBody},
	Tokens: []ds.Token{
		{Name: "--fw-bg", Light: "#F3F6F3", Dark: "#141A17"},
		{Name: "--fw-surface", Light: "#FAFCFA", Dark: "#1A211D"},
		{Name: "--fw-surface-alt", Light: "#E6ECE7", Dark: "#242D28"},
		{Name: "--fw-surface-elev", Light: "#FFFFFF", Dark: "#1F2723"},
		{Name: "--fw-surface-hover", Light: "#DCE5DE", Dark: "#2C3731"},
		{Name: "--fw-steel", Light: "#C6D1C9", Dark: "#36433C"},
		{Name: "--fw-border", Light: "#C6D1C9", Dark: "#36433C"},
		{Name: "--fw-border-strong", Light: "#66776D", Dark: "#87988E"},
		{Name: "--fw-fg", Light: "#16211B", Dark: "#E5ECE7"},
		{Name: "--fw-fg-soft", Light: "#33433A", Dark: "#C5D0C9"},
		{Name: "--fw-muted", Light: "#52625A", Dark: "#A0AFA6"},
		{Name: "--fw-cyan", Light: "#17603F", Dark: "#8FD0AE"},
		{Name: "--fw-cyan-hi", Light: "#0F4A30", Dark: "#ACE0C5"},
		{Name: "--fw-cyan-ink", Light: "#FFFFFF", Dark: "#0E1F17"},
		{Name: "--fw-text-xs", Light: "0.8125rem"},
		{Name: "--fw-text-sm", Light: "0.875rem"},
		{Name: "--fw-text-md", Light: "0.9375rem"},
		{Name: "--fw-text-base", Light: "1rem"},
		{Name: "--fw-page-max", Light: "70rem"},
	},
	Extra: []ds.Token{
		{Name: "--gov-federal", Light: "#2C4E8A", Dark: "#A5BCEB"},
		{Name: "--gov-florida", Light: "#96500F", Dark: "#E9B07A"},
		{Name: "--gov-miami-dade", Light: "#0B6875", Dark: "#7CCAD5"},
		{Name: "--font-law", Light: fontLaw},
	},
}

func style(decls string, rules ...css.Rule) css.Sheet {
	return css.Style(append([]css.Rule{css.Decls(decls)}, rules...)...)
}

// wide is the width from which the page has two columns, and medium the one from which an option fits on one line.
const (
	wide   = "(min-width: 64rem)"
	medium = "(min-width: 40rem)"
)

const (
	oneColumn = "display: grid; min-width: 0; grid-template-columns: minmax(0, 1fr); "
	focusRing = "outline: var(--fw-focus-width) solid var(--fw-focus); outline-offset: var(--fw-focus-offset)"
	linkText  = "color: var(--fw-cyan); text-decoration: underline; text-decoration-thickness: 1px; text-underline-offset: 0.2em; border-radius: var(--fw-radius-sm)"
)

var (
	shell   = style("min-height: 100vh; line-height: 1.55; font-family: " + fontBody)
	topBar  = style("display: flex; align-items: center; justify-content: space-between; gap: 1rem; max-inline-size: var(--fw-page-max); margin-inline: auto; padding: 0.6rem 1rem")
	brand   = style("margin: 0; white-space: nowrap; font-weight: 650; letter-spacing: -0.01em; font-size: 1.0625rem")
	notice  = style("margin: 0; padding: 0.45rem 1rem; font-size: var(--fw-text-xs); color: var(--fw-fg-soft); background: var(--fw-surface-alt); border-block: 1px solid var(--fw-border); text-align: center")
	content = style(oneColumn + "gap: 1.75rem; max-inline-size: var(--fw-page-max); margin-inline: auto; padding: 1.5rem 1rem 3rem")
	columns = style(oneColumn+"gap: 2.25rem; align-items: start",
		css.Media(wide, css.Decls("grid-template-columns: minmax(0, 7fr) minmax(0, 4fr); gap: 3rem")))

	stack      = style(oneColumn + "gap: var(--fw-space-md)")
	stackTight = style(oneColumn + "gap: 0.35rem; align-content: start")
	stackWide  = style(oneColumn + "gap: 1.75rem")
	row        = style("display: flex; flex-wrap: wrap; align-items: center; gap: var(--fw-space-sm) var(--fw-space-md)")

	h1Style   = style("margin: 0; font-size: clamp(1.75rem, 1.35rem + 1.8vw, 2.5rem); line-height: 1.12; font-weight: 650; letter-spacing: -0.018em; text-wrap: balance; max-width: 26ch")
	h2Style   = style("margin: 0; font-size: 1.3125rem; line-height: 1.25; font-weight: 650; letter-spacing: -0.01em", css.Focus(css.Decls("outline: none")))
	h3Style   = style("margin: 0; font-size: 1.0625rem; line-height: 1.3; font-weight: 650")
	para      = style("margin: 0; max-width: 68ch; color: var(--fw-fg-soft)")
	lead      = style("margin: 0; max-width: 62ch; font-size: 1.125rem; line-height: 1.5; color: var(--fw-fg-soft)")
	small     = style("margin: 0; font-size: var(--fw-text-sm); color: var(--fw-muted); max-width: 72ch")
	plainList = style("margin: 0; padding: 0; list-style: none; " + oneColumn)
	bullets   = style("margin: 0; padding-inline-start: 1.15rem; display: grid; gap: var(--fw-space-xs); max-width: 72ch; color: var(--fw-fg-soft)")

	ledger    = style("margin: 0; display: grid; min-width: 0")
	ledgerRow = style("display: flex; justify-content: space-between; align-items: baseline; gap: var(--fw-space-md); padding: 0.5rem 0; border-block-end: 1px solid var(--fw-border)",
		css.AttrSel(`[data-total="true"]`, css.Decls("border-block-start: 1px solid var(--fw-fg); border-block-end: 3px double var(--fw-fg); margin-block-start: -1px; font-weight: 650")))
	figure = style("margin: 0; font-variant-numeric: tabular-nums lining-nums; white-space: nowrap; text-align: end")
	words  = style("margin: 0; text-align: end; max-inline-size: 60%")
	term   = style("margin: 0; min-width: 0")

	quote     = style("margin: 0; padding: 0.1rem 0 0.1rem var(--fw-space-md); border-inline-start: 3px solid var(--fw-border-strong); font-family: var(--font-law); font-size: 1.0625rem; line-height: 1.5; overflow-wrap: anywhere; color: var(--fw-fg)")
	quoteItem = style(oneColumn + "gap: 0.35rem; padding: 0.9rem 0; border-block-end: 1px solid var(--fw-border)")
	cite      = style("margin: 0; font-size: var(--fw-text-sm); color: var(--fw-muted); overflow-wrap: anywhere")
	code      = style("font-family: var(--fw-font-code); font-size: 0.875em; overflow-wrap: anywhere")

	// whyLink opens the reasons behind a number or a sentence.
	whyLink = style("display: inline-flex; align-items: center; min-block-size: 2rem; margin: 0; padding: 0; border: 0; background: none; cursor: pointer; font: inherit; font-size: var(--fw-text-sm); text-align: start; "+linkText,
		css.Hover(css.Decls("color: var(--fw-cyan-hi); text-decoration-thickness: 2px")), css.FocusVisible(css.Decls(focusRing)))
	textLink = style(linkText, css.Hover(css.Decls("color: var(--fw-cyan-hi); text-decoration-thickness: 2px")), css.FocusVisible(css.Decls(focusRing)))

	srOnly = style("position: absolute; inline-size: 1px; block-size: 1px; margin: -1px; padding: 0; overflow: hidden; clip-path: inset(50%); white-space: nowrap; border: 0")
)

// The books: whose money lies in the bank.
var (
	booksPanel = style("background: var(--fw-surface-elev); border: 1px solid var(--fw-border); border-radius: var(--fw-radius-lg); padding: clamp(1rem, 0.7rem + 1.4vw, 1.75rem); " + oneColumn + "gap: 1.1rem")
	booksHead  = style("display: flex; flex-wrap: wrap; align-items: baseline; justify-content: space-between; gap: 0.35rem 1.5rem")
	monthList  = style("margin: 0; padding: 0; list-style: none; display: flex; flex-wrap: wrap; gap: 0 1.1rem; font-size: var(--fw-text-sm); color: var(--fw-muted)")
	monthOne   = style("padding-block: 0.15rem; border-block-end: 2px solid transparent",
		css.AttrSel(`[aria-current="step"]`, css.Decls("color: var(--fw-fg); font-weight: 650; border-color: var(--fw-cyan)")))
	figures = style("margin: 0; display: grid; gap: 0.6rem 1.5rem; min-width: 0; grid-template-columns: minmax(0, 1fr)",
		css.Media(medium, css.Decls("grid-template-columns: repeat(3, minmax(0, 1fr))")))
	figureOne = style("display: flex; align-items: baseline; justify-content: space-between; gap: 1rem; min-width: 0",
		css.Media(medium, css.Decls("display: grid; gap: 0.1rem; justify-content: start")))
	bigFigure = style("margin: 0; font-size: clamp(1.25rem, 1.05rem + 1vw, 1.75rem); line-height: 1.15; font-weight: 650; letter-spacing: -0.02em; font-variant-numeric: tabular-nums lining-nums; white-space: nowrap")
	bar       = style("display: flex; gap: 2px; block-size: 1.5rem; min-width: 0")
	barPart   = style("min-inline-size: 4px; background: var(--part)", css.AttrSel(`[data-of="free"]`, css.Decls("background: var(--fw-steel)")),
		css.AttrSel(`[data-of="federal"]`, css.Decls("background: var(--gov-federal)")), css.AttrSel(`[data-of="florida"]`, css.Decls("background: var(--gov-florida)")),
		css.AttrSel(`[data-of="miami-dade"]`, css.Decls("background: var(--gov-miami-dade)")))
	keyList = style("margin: 0; padding: 0; list-style: none; display: flex; flex-wrap: wrap; gap: 0.25rem 1.25rem; font-size: var(--fw-text-sm); color: var(--fw-fg-soft)")
	keyOne  = style("display: inline-flex; align-items: center; gap: 0.45rem; font-variant-numeric: tabular-nums")
	keyDot  = style("inline-size: 0.75rem; block-size: 0.75rem; flex: none")
	newsBox = style("margin: 0; padding-inline-start: 0.9rem; border-inline-start: 3px solid var(--fw-cyan); max-width: 72ch", css.Focus(css.Decls("outline: none")))
)

// share gives a part of the bar its width in thousandths. Rounding a picture does not change any number on the page.
func share(part, all int64) css.Sheet {
	if all <= 0 {
		return style("flex: 1 1 0")
	}
	return style(fmt.Sprintf("flex: %d 1 0", part*1000/all))
}

// The decisions.
var (
	decision = style(oneColumn + "border-block-end: 1px solid var(--fw-border)")
	heading  = style("margin: 0; font: inherit")
	opener   = style("display: grid; grid-template-columns: minmax(0, 1fr) 1.25rem; gap: 0.15rem 0.75rem; inline-size: 100%; padding: 1rem 0; border: 0; background: none; color: inherit; font: inherit; text-align: start; cursor: pointer; border-radius: var(--fw-radius-sm)",
		css.FocusVisible(css.Decls(focusRing)))
	openerTitle = style("font-size: 1.1875rem; line-height: 1.3; font-weight: 650")
	openerMark  = style("grid-row: 1; grid-column: 2; justify-self: end; align-self: center; inline-size: 0.6rem; block-size: 0.6rem; border-inline-end: 2px solid var(--fw-muted); border-block-end: 2px solid var(--fw-muted); transform: rotate(45deg) translate(-0.15rem, -0.15rem)",
		css.AttrSel(`[data-open="true"]`, css.Decls("transform: rotate(-135deg) translate(-0.15rem, -0.15rem)")))
	openerText = style("grid-column: 1 / -1; color: var(--fw-fg-soft)")
	verdict    = style("font-weight: 650; color: var(--fw-cyan)",
		css.AttrSel(`[data-verdict="warn"]`, css.Decls("color: var(--gov-florida)")), css.AttrSel(`[data-verdict="block"]`, css.Decls("color: var(--fw-danger, #A83226)")))
	body = style(oneColumn+"gap: 1.25rem; padding-block: 0.25rem 1.5rem", css.AttrSel(`[hidden]`, css.Decls("display: none")))

	option = style(oneColumn+"gap: 0.5rem 1.25rem; padding: 0.85rem 0; border-block-end: 1px solid var(--fw-border); align-items: center",
		css.Media(medium, css.Decls("grid-template-columns: minmax(0, 1fr) auto 12.5rem")))
	optionPlain = style("display: grid; gap: 0.1rem 1.25rem; padding: 0.55rem 0; border-block-end: 1px solid var(--fw-border); grid-template-columns: minmax(0, 1fr) auto; align-items: baseline; min-width: 0",
		css.AttrSel(`[data-closed="true"]`, css.Decls("color: var(--fw-muted)")))
	optionSide = style("display: grid; gap: 0.1rem; min-width: 0", css.Media(medium, css.Decls("text-align: end")))
	best       = style("display: inline-block; padding: 0 0.45rem; border: 1px solid currentColor; border-radius: var(--fw-radius-sm); font-size: var(--fw-text-xs); font-weight: 650; color: var(--fw-cyan); white-space: nowrap")

	finding = style("display: grid; gap: 0.15rem; padding-inline-start: 0.9rem; border-inline-start: 2px solid var(--fw-border-strong); min-width: 0; justify-items: start")
	finish  = style(oneColumn + "gap: 0.75rem; padding-block-start: 1.5rem; justify-items: start")

	billRow  = style("display: grid; grid-template-columns: minmax(0, 1fr) auto; gap: 0.1rem 1rem; padding: 0.65rem 0; border-block-end: 1px solid var(--fw-border); min-width: 0")
	billGov  = style("--gov: var(--fw-muted); grid-column: 1; margin: 0; font-size: var(--fw-text-sm); color: var(--fw-muted)")
	entryRow = style(oneColumn + "gap: 0.1rem; padding: 0.65rem 0; border-block-end: 1px solid var(--fw-border); font-size: var(--fw-text-sm)")
	posting  = style("display: flex; justify-content: space-between; gap: 1rem; color: var(--fw-fg-soft)", css.AttrSel(`[data-side="credit"]`, css.Decls("padding-inline-start: 1.25rem")))
	footer   = style(oneColumn + "gap: 1.5rem; padding-block-start: 2rem; border-block-start: 1px solid var(--fw-border)")
	three    = style(oneColumn+"gap: 1.5rem", css.Media(wide, css.Decls("grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 2.5rem")))
)
