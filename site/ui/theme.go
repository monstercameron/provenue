package ui

import "github.com/monstercameron/GoWebFrameWidgets/ds"

// The look is the one of the portal in web/ui: a ledger on quiet green-grey paper, with serif type for the words of the law only. TestThemeIsThePortals compares
// the colours with web/ui/theme.go.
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
