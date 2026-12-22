package ui

import (
	"github.com/monstercameron/GoWebFrameWerks/css"

	"github.com/monstercameron/GoWebFrameWidgets/ds"
)

// The look is a ledger: quiet green-grey paper, right-aligned figures, hairlines, and the bookkeeper's single and double rule under a total. Serif type is
// used for one thing only, the words of the law, so that a reader can always tell a quotation from our own explanation.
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
		{Name: "--fw-shadow-current", Light: "inset 0 -2px 0 var(--fw-cyan)"},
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

// wide is the width from which a page has two columns.
const wide = "(min-width: 64rem)"

var (
	pageStyle = style("display: grid; gap: var(--fw-space-lg); align-content: start; line-height: 1.55; min-width: 0")
	// columns puts a form beside its result on wide screens.
	columns = style("display: grid; gap: var(--fw-space-lg); align-items: start; min-width: 0; grid-template-columns: minmax(0, 1fr)",
		css.Media(wide, css.Decls("grid-template-columns: minmax(0, 5fr) minmax(0, 7fr); gap: 3rem")))
	stack      = style("display: grid; gap: var(--fw-space-md); min-width: 0; grid-template-columns: minmax(0, 1fr)")
	stackTight = style("display: grid; gap: var(--fw-space-sm); min-width: 0; grid-template-columns: minmax(0, 1fr)")
	stackWide  = style("display: grid; gap: 2.25rem; min-width: 0; grid-template-columns: minmax(0, 1fr)")
	row        = style("display: flex; flex-wrap: wrap; align-items: center; gap: var(--fw-space-sm) var(--fw-space-md)")

	h1Style = style("margin: 0; font-size: clamp(1.75rem, 1.35rem + 1.8vw, 2.5rem); line-height: 1.12; font-weight: 650; letter-spacing: -0.018em; text-wrap: balance; max-width: 24ch")
	h2Style = style("margin: 0; font-size: 1.3125rem; line-height: 1.25; font-weight: 650; letter-spacing: -0.01em; scroll-margin-top: 5rem",
		css.Focus(css.Decls("outline: none")))
	h3Style   = style("margin: 0; font-size: 1.0625rem; line-height: 1.3; font-weight: 650")
	para      = style("margin: 0; max-width: 68ch; color: var(--fw-fg-soft)")
	lead      = style("margin: 0; max-width: 60ch; font-size: 1.125rem; line-height: 1.5; color: var(--fw-fg-soft)")
	small     = style("margin: 0; font-size: var(--fw-text-sm); color: var(--fw-muted); max-width: 72ch")
	plainList = style("margin: 0; padding: 0; list-style: none; display: grid; gap: 0; min-width: 0")
	bullets   = style("margin: 0; padding-inline-start: 1.15rem; display: grid; gap: var(--fw-space-xs); max-width: 72ch; color: var(--fw-fg-soft)")

	// notice is the one-line reminder under the navigation of every page.
	notice = style("margin: 0; padding: 0.45rem var(--fw-inset-x); font-size: var(--fw-text-xs); color: var(--fw-fg-soft); background: var(--fw-surface-alt); border-block-end: 1px solid var(--fw-border); text-align: center")

	panel = style("background: var(--fw-surface-elev); border: 1px solid var(--fw-border); border-radius: var(--fw-radius-lg); padding: clamp(1rem, 0.7rem + 1.4vw, 1.75rem); min-width: 0; display: grid; gap: var(--fw-space-md); grid-template-columns: minmax(0, 1fr)")

	// Ledger rows: a label, a leader of white space, and a figure on the right.
	ledger    = style("margin: 0; display: grid; gap: 0; min-width: 0")
	ledgerRow = style("display: flex; justify-content: space-between; align-items: baseline; gap: var(--fw-space-md); padding: 0.55rem 0; border-block-end: 1px solid var(--fw-border)",
		css.AttrSel(`[data-total="true"]`, css.Decls("border-block-start: 1px solid var(--fw-fg); border-block-end: 3px double var(--fw-fg); margin-block-start: -1px; font-weight: 650")),
		css.AttrSel(`[data-main="true"]`, css.Decls("font-size: 1.375rem; letter-spacing: -0.01em")))
	figure = style("margin: 0; font-variant-numeric: tabular-nums lining-nums; white-space: nowrap; text-align: end",
		css.AttrSel(`[data-words="true"]`, css.Decls("white-space: normal; max-inline-size: 60%")))
	term = style("margin: 0; min-width: 0")

	// A tax line: name and amount on the first row, where it is reported and the question on the second.
	taxLine = style("display: grid; grid-template-columns: minmax(0, 1fr) auto; gap: 0.15rem var(--fw-space-md); padding: 0.8rem 0; border-block-end: 1px solid var(--fw-border)")
	taxName = style("font-weight: 600; min-width: 0")
	taxInfo = style("grid-column: 1; margin: 0; font-size: var(--fw-text-sm); color: var(--fw-muted); min-width: 0")
	taxWhy  = style("grid-column: 1 / -1; justify-self: start")
	homeGap = style("gap: 3rem")
	// governmentParts puts what the business pays beside what it collects.
	governmentParts = style("display: grid; gap: var(--fw-space-md) 3rem; min-width: 0; align-items: start; grid-template-columns: minmax(0, 1fr)",
		css.Media(wide, css.Decls("grid-template-columns: repeat(2, minmax(0, 1fr))")))
	narrowList  = style("max-inline-size: 48rem; min-width: 0")
	sectionHead = style("margin: 0; font-size: 1.1875rem; line-height: 1.3; font-weight: 650")
	// government carries the colour of one of the three governments as a rule in the margin. The heading beside it always says the name too.
	government = style("--gov: var(--fw-muted); display: grid; gap: var(--fw-space-xs); min-width: 0; padding-inline-start: var(--fw-space-md); border-inline-start: 3px solid var(--gov); grid-template-columns: minmax(0, 1fr)",
		css.AttrSel(`[data-gov="federal"]`, css.Decls("--gov: var(--gov-federal)")),
		css.AttrSel(`[data-gov="florida"]`, css.Decls("--gov: var(--gov-florida)")),
		css.AttrSel(`[data-gov="miami-dade"]`, css.Decls("--gov: var(--gov-miami-dade)")))
	govName = style("color: var(--gov)")

	// quote sets the words of the law.
	quote     = style("margin: 0; padding: 0.1rem 0 0.1rem var(--fw-space-md); border-inline-start: 3px solid var(--fw-border-strong); font-family: var(--font-law); font-size: 1.0625rem; line-height: 1.5; overflow-wrap: anywhere; color: var(--fw-fg)")
	quoteItem = style("display: grid; gap: 0.35rem; padding: 0.9rem 0; border-block-end: 1px solid var(--fw-border); min-width: 0; grid-template-columns: minmax(0, 1fr)")
	cite      = style("margin: 0; font-size: var(--fw-text-sm); color: var(--fw-muted); overflow-wrap: anywhere")
	code      = style("font-family: var(--fw-font-code); font-size: 0.875em; overflow-wrap: anywhere")

	formStyle = style("display: grid; gap: var(--fw-space-md); min-width: 0; grid-template-columns: minmax(0, 1fr)")
	pair      = style("display: grid; gap: var(--fw-space-md); min-width: 0; grid-template-columns: repeat(auto-fit, minmax(min(18rem, 100%), 1fr)); align-items: start")

	// Home.
	hero = style("display: grid; gap: 2rem; align-items: center; padding-block: 0 0.5rem; grid-template-columns: minmax(0, 1fr)",
		css.Media(wide, css.Decls("grid-template-columns: minmax(0, 6fr) minmax(0, 5fr); gap: 3.5rem")))
	specimen = style("background: var(--fw-surface-elev); border: 1px solid var(--fw-border); border-radius: var(--fw-radius-lg); padding: clamp(1.1rem, 0.8rem + 1.4vw, 1.75rem); display: grid; gap: var(--fw-space-md); min-width: 0; grid-template-columns: minmax(0, 1fr); box-shadow: 0 1px 0 var(--fw-border)")
	taskRow  = style("display: grid; gap: 0.2rem; padding: 1.05rem 0; border-block-end: 1px solid var(--fw-border)",
		css.Media(wide, css.Decls("grid-template-columns: minmax(0, 4fr) minmax(0, 8fr); align-items: baseline; gap: 2rem")))
	taskLink = style("font-size: 1.1875rem; font-weight: 650")
	chain    = style("margin: 0; padding: 0; list-style: none; counter-reset: step; display: grid; gap: var(--fw-space-md); grid-template-columns: repeat(auto-fit, minmax(min(14rem, 100%), 1fr))")
	chainOne = style("counter-increment: step; border-block-start: 2px solid var(--fw-fg); padding-block-start: 0.6rem; display: grid; gap: 0.25rem; align-content: start",
		css.Before(css.Decls(`content: counter(step); font-variant-numeric: tabular-nums; color: var(--fw-muted); font-size: var(--fw-text-sm)`)))

	ruleRow = style("display: grid; gap: 0.15rem; padding: 0.7rem 0; border-block-end: 1px solid var(--fw-border); min-width: 0",
		css.AttrSel(`[hidden]`, css.Decls("display: none")))
	hideable = style("min-width: 0", css.AttrSel(`[hidden]`, css.Decls("display: none")))

	bigFigure = style("margin: 0; font-size: clamp(1.75rem, 1.4rem + 1.4vw, 2.25rem); line-height: 1.1; font-weight: 650; letter-spacing: -0.02em; font-variant-numeric: tabular-nums lining-nums; overflow-wrap: anywhere")
	three     = style("display: grid; gap: var(--fw-space-lg); grid-template-columns: minmax(0, 1fr); min-width: 0",
		css.Media("(min-width: 48rem)", css.Decls("grid-template-columns: repeat(3, minmax(0, 1fr))")))
	headline = style("display: grid; gap: 0.3rem; align-content: start; border-block-start: 2px solid var(--fw-fg); padding-block-start: 0.7rem; min-width: 0")

	waiting = style("transition: opacity 120ms", css.AttrSel(`[data-busy="true"]`, css.Decls("opacity: 0.55")))
	// outOfDate marks an answer that no longer belongs to the form.
	outOfDate = style("margin: 0; padding: 0.6rem var(--fw-space-md); border-inline-start: 3px solid var(--gov-florida); background: var(--fw-surface-alt); font-size: var(--fw-text-sm); color: var(--fw-fg)")
)

var (
	// whyLink is the question beside every tax: a link in the text size of the line, with a full touch target.
	whyLink = style("display: inline-flex; align-items: center; min-block-size: 2rem; font-size: var(--fw-text-sm); color: var(--fw-cyan); text-decoration: underline; text-decoration-thickness: 1px; text-underline-offset: 0.2em; border-radius: var(--fw-radius-sm)",
		css.Hover(css.Decls("color: var(--fw-cyan-hi); text-decoration-thickness: 2px")),
		css.FocusVisible(css.Decls("outline: var(--fw-focus-width) solid var(--fw-focus); outline-offset: var(--fw-focus-offset)")))
	// srOnly hides a text from sight but not from screen readers.
	srOnly = style("position: absolute; inline-size: 1px; block-size: 1px; margin: -1px; padding: 0; overflow: hidden; clip-path: inset(50%); white-space: nowrap; border: 0")
)

var footerStyle = style("display: grid; gap: var(--fw-space-xs); padding-block: var(--fw-space-lg); margin-block-start: 2rem; border-block-start: 1px solid var(--fw-border)")

var (
	ruleLink = style("color: var(--fw-cyan); font-weight: 600; text-decoration: underline; text-decoration-thickness: 1px; text-underline-offset: 0.2em; border-radius: var(--fw-radius-sm)",
		css.Hover(css.Decls("color: var(--fw-cyan-hi); text-decoration-thickness: 2px")),
		css.FocusVisible(css.Decls("outline: var(--fw-focus-width) solid var(--fw-focus); outline-offset: var(--fw-focus-offset)")))
	searchBox    = style("display: grid; gap: var(--fw-space-xs); max-inline-size: 32rem")
	readingWidth = style("max-inline-size: 48rem; min-width: 0")
)

// The year page.
var (
	wizardStyle  = style("display: grid; gap: var(--fw-space-lg); max-inline-size: 58rem; min-width: 0; grid-template-columns: minmax(0, 1fr)", css.Focus(css.Decls("outline: none")))
	stepBody     = style("display: grid; max-inline-size: 48rem; gap: var(--fw-space-lg); padding-block: var(--fw-space-md); min-width: 0; grid-template-columns: minmax(0, 1fr)")
	reviewGrid   = style("display: grid; gap: 1.75rem 2.5rem; min-width: 0; grid-template-columns: repeat(auto-fit, minmax(min(18rem, 100%), 1fr))")
	reviewHead   = style("display: flex; align-items: center; justify-content: space-between; gap: var(--fw-space-md)")
	partStyle    = style("display: grid; gap: 0; padding-block-start: var(--fw-space-md); min-width: 0; grid-template-columns: minmax(0, 1fr)")
	stepNote     = style("display: block; font-size: var(--fw-text-sm); font-weight: 400; color: var(--fw-muted)")
	calendarGrid = style("display: grid; gap: 1.75rem 2.5rem; min-width: 0; grid-template-columns: repeat(auto-fit, minmax(min(20rem, 100%), 1fr)); align-items: start")
	calendarRow  = style("display: grid; grid-template-columns: 2.25rem minmax(0, 1fr); gap: var(--fw-space-xs); padding: 0.55rem 0; border-block-end: 1px solid var(--fw-border)")
	calendarDay  = style("font-variant-numeric: tabular-nums; font-weight: 650")
)

// noScripts shows a text only in a browser with scripts turned off.
var noScripts = style("display: none", css.Media("(scripting: none)", css.Decls("display: block")))

// opening tells the reader that the next page is on its way. It waits a moment, so that it does not flash on a fast connection.
var opening = style("position: fixed; inset-block-end: 1rem; inset-inline: 0; margin-inline: auto; inline-size: fit-content; padding: 0.5rem 1rem; border: 1px solid var(--fw-border-strong); border-radius: var(--fw-radius-lg); background: var(--fw-surface-elev); color: var(--fw-fg); font-size: var(--fw-text-sm); z-index: 5; animation: fw-fade 200ms 400ms both")
