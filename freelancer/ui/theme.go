package ui

import (
	"github.com/monstercameron/GoWebFrameWerks/css"

	"github.com/monstercameron/GoWebFrameWidgets/ds"
)

// The page belongs to the portal and the demo, so it has their paper, ink and type (see demo/ui/theme.go): a ledger with hairlines, figures on the right, a double
// rule under a total, and serif type for the words of the law only.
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
	Extra: []ds.Token{{Name: "--font-law", Light: fontLaw}, {Name: "--refused", Light: "#A83226", Dark: "#F2978B"}},
}

func style(decls string, rules ...css.Rule) css.Sheet {
	return css.Style(append([]css.Rule{css.Decls(decls)}, rules...)...)
}

// wide is the width from which the page has two columns, and medium the one from which a line of the return fits on one line.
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
	topBar  = style("display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 0.25rem 1rem; max-inline-size: var(--fw-page-max); margin-inline: auto; padding: 0.6rem 1rem")
	brand   = style("margin: 0; white-space: nowrap; font-weight: 650; letter-spacing: -0.01em; font-size: 1.0625rem")
	notice  = style("margin: 0; padding: 0.45rem 1rem; font-size: var(--fw-text-sm); color: var(--fw-fg); background: var(--fw-surface-alt); border-block: 1px solid var(--fw-border); text-align: center")
	content = style(oneColumn + "gap: 1.75rem; max-inline-size: var(--fw-page-max); margin-inline: auto; padding: 1.5rem 1rem 3rem")
	columns = style(oneColumn+"gap: 2.25rem; align-items: start",
		css.Media(wide, css.Decls("grid-template-columns: minmax(0, 1fr) minmax(0, 1fr); gap: 3rem")))

	stack      = style(oneColumn + "gap: var(--fw-space-md)")
	stackTight = style(oneColumn + "gap: 0.35rem; align-content: start")
	stackWide  = style(oneColumn + "gap: 1.75rem")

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
	term   = style("margin: 0; min-width: 0")

	quote     = style("margin: 0; padding: 0.1rem 0 0.1rem var(--fw-space-md); border-inline-start: 3px solid var(--fw-border-strong); font-family: var(--font-law); font-size: 1.0625rem; line-height: 1.5; overflow-wrap: anywhere; color: var(--fw-fg)")
	quoteItem = style(oneColumn + "gap: 0.35rem; padding: 0.9rem 0; border-block-end: 1px solid var(--fw-border)")
	cite      = style("margin: 0; font-size: var(--fw-text-sm); color: var(--fw-muted); overflow-wrap: anywhere")
	code      = style("font-family: var(--fw-font-code); font-size: 0.875em; overflow-wrap: anywhere")

	textLink = style(linkText, css.Hover(css.Decls("color: var(--fw-cyan-hi); text-decoration-thickness: 2px")), css.FocusVisible(css.Decls(focusRing)))

	srOnly = style("position: absolute; inline-size: 1px; block-size: 1px; margin: -1px; padding: 0; overflow: hidden; clip-path: inset(50%); white-space: nowrap; border: 0")
)

// The case: examples, amounts and the scope check.
var (
	topRight    = style("display: flex; align-items: center; gap: 0.75rem")
	panel       = style(oneColumn + "gap: 0.9rem; background: var(--fw-surface-elev); border: 1px solid var(--fw-border); border-radius: var(--fw-radius-lg); padding: clamp(1rem, 0.7rem + 1.4vw, 1.75rem)")
	exampleList = style("margin: 0; padding: 0; list-style: none; "+oneColumn+"gap: 1rem 1.5rem",
		css.Media(medium, css.Decls("grid-template-columns: repeat(2, minmax(0, 1fr))")), css.Media(wide, css.Decls("grid-template-columns: repeat(4, minmax(0, 1fr))")))
	bare     = style("margin: 0; padding: 0; border: 0; min-width: 0")
	groupBox = style("margin: 0; padding: 0; border: 0; min-width: 0; scroll-margin-block: 1rem 6rem", css.Focus(css.Decls("outline: none")))
	legend   = style("padding: 0; font-size: 1.0625rem; line-height: 1.3; font-weight: 650")
	// groupState says whether a group is answered, in words. The colour only repeats it.
	groupState = style("margin: 0.1rem 0 0.35rem; font-size: var(--fw-text-sm); color: var(--fw-muted)",
		css.AttrSel(`[data-state="none"]`, css.Decls("color: var(--fw-cyan)")), css.AttrSel(`[data-state="example"]`, css.Decls("color: var(--fw-fg); font-weight: 650")), css.AttrSel(`[data-state="yes"]`, css.Decls("color: var(--fw-fg); font-weight: 650")))
	checkRow = style("display: grid; grid-template-columns: 1.25rem minmax(0, 1fr); gap: 0.75rem; align-items: start; padding: 0.6rem 0; border-block-end: 1px solid var(--fw-border); cursor: pointer; scroll-margin-block: 1rem 6rem",
		css.Hover(css.Decls("background: var(--fw-surface-alt)")))
	noneRow  = style("font-weight: 650; border-block-end: 1px solid var(--fw-border-strong)")
	checkBox = style("inline-size: 1.25rem; block-size: 1.25rem; margin: 0.15rem 0 0; accent-color: var(--fw-cyan); cursor: pointer; scroll-margin-block: 2rem 7rem", css.FocusVisible(css.Decls(focusRing)))

	// standing stays at the lower edge of the screen while the form is in sight.
	standing     = style("position: sticky; inset-block-end: 0; z-index: 2; display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 0.4rem 1rem; padding: 0.6rem 0; background: var(--fw-bg); border-block-start: 1px solid var(--fw-border-strong)")
	standingText = style("margin: 0; flex: 1 1 10rem; min-width: 0; font-size: var(--fw-text-sm); font-weight: 650; font-variant-numeric: tabular-nums lining-nums")
)

// The result.
var (
	resultHeading = style("scroll-margin-block: 1rem")
	verdict       = style("margin: 0; font-size: 1.1875rem; line-height: 1.3; font-weight: 650", css.AttrSel(`[data-verdict="refused"]`, css.Decls("color: var(--refused)")))
	figures       = style("margin: 0; display: grid; gap: 0.6rem 1.5rem; min-width: 0; grid-template-columns: repeat(auto-fit, minmax(min(100%, 9rem), 1fr))")
	figureOne     = style("display: grid; gap: 0.1rem; min-width: 0")
	bigFigure     = style("margin: 0; font-size: clamp(1.5rem, 1.2rem + 1.3vw, 2.125rem); line-height: 1.15; font-weight: 650; letter-spacing: -0.02em; font-variant-numeric: tabular-nums lining-nums; white-space: nowrap")

	formBox   = style(oneColumn)
	formTitle = style("margin: 0; padding-block-end: 0.35rem; font-size: 1.0625rem; line-height: 1.3; font-weight: 650; border-block-end: 1px solid var(--fw-fg)")
	lineItem  = style(oneColumn + "border-block-end: 1px solid var(--fw-border)")
	opener    = style("display: grid; grid-template-columns: minmax(0, 1fr) auto 0.8rem; gap: 0 0.75rem; align-items: baseline; inline-size: 100%; min-block-size: 2.75rem; padding: 0.5rem 0; border: 0; background: none; color: inherit; font: inherit; text-align: start; cursor: pointer; border-radius: var(--fw-radius-sm); scroll-margin-block: 1rem",
		css.Hover(css.Decls("background: var(--fw-surface-alt)")), css.FocusVisible(css.Decls(focusRing)))
	lineNumber = style("grid-column: 1; font-size: var(--fw-text-sm); color: var(--fw-muted)")
	lineLabel  = style("grid-column: 1; grid-row: 2")
	lineAmount = style("grid-column: 2; grid-row: 2")
	openerMark = style("grid-column: 3; grid-row: 2; justify-self: end; align-self: center; inline-size: 0.5rem; block-size: 0.5rem; border-inline-end: 2px solid var(--fw-muted); border-block-end: 2px solid var(--fw-muted); transform: rotate(45deg) translate(-0.12rem, -0.12rem)",
		css.AttrSel(`[data-open="true"]`, css.Decls("transform: rotate(-135deg) translate(-0.12rem, -0.12rem)")))
	reasonBox = style(oneColumn + "gap: 1.25rem; margin-block: 0.25rem 1.25rem; padding-inline-start: 0.9rem; border-inline-start: 2px solid var(--fw-border-strong)")
	h4Style   = style("margin: 0; font-size: 1rem; line-height: 1.3; font-weight: 650")
	// linkButton looks like a link and moves the reader to another part of the page.
	linkButton = style("display: inline-block; margin: 0; padding: 0.2rem 0; border: 0; background: none; cursor: pointer; font: inherit; text-align: start; "+linkText,
		css.Hover(css.Decls("color: var(--fw-cyan-hi); text-decoration-thickness: 2px")), css.FocusVisible(css.Decls(focusRing)))
)

// The rest of the page.
var (
	two          = style(oneColumn+"gap: 1.5rem", css.Media(wide, css.Decls("grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 2.5rem")))
	documentHead = style("display: flex; align-items: center; justify-content: space-between; gap: 1rem")
	document     = style("margin: 0; padding: 0.9rem 1rem; max-block-size: 26rem; overflow: auto; background: var(--fw-surface-elev); border: 1px solid var(--fw-border); border-radius: var(--fw-radius-sm); font-family: var(--fw-font-code); font-size: var(--fw-text-xs); line-height: 1.5; color: var(--fw-fg)",
		css.FocusVisible(css.Decls(focusRing)))
	footer = style(oneColumn + "gap: 1.5rem; padding-block-start: 2rem; border-block-start: 1px solid var(--fw-border)")
	three  = style(oneColumn+"gap: 1.5rem", css.Media(wide, css.Decls("grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 2.5rem")))
)
