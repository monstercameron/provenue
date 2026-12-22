package ui

import (
	"context"
	"maps"
	"time"

	"github.com/monstercameron/GoWebFrameWerks/app"
	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/head"
	"github.com/monstercameron/GoWebFrameWerks/i18n"
	"github.com/monstercameron/GoWebFrameWerks/router"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"
)

// ModeCookie keeps the reader's choice of light or dark, so that the server can send the page in the right colours. It holds nothing else.
const ModeCookie = "provenue-mode"

// Modes are the colour modes the portal offers.
var Modes = []string{"light", "dark"}

// New builds the portal. The server passes options that answer procedures in the same process; the browser passes the typed client.
func New(opts ...app.Option) *app.App {
	mux := router.New(router.WithA11yFocus())
	mux.Layout(layout, func(r *router.Mux) {
		r.HandleIndex(router.Loaded(loadHome, homePage))
		r.Handle("/year", router.Loaded(loadYear, yearPage))
		r.Handle("/year/example/{id}", router.Loaded(loadYear, yearPage))
		r.Handle("/paycheck", router.Loaded(loadPaycheck, paycheckPage))
		r.Handle("/sale", router.Loaded(loadSale, salePage))
		r.Handle("/property", router.Loaded(loadClosing, closingPage))
		r.Handle("/rules", router.Loaded(loadRules, rulesPage))
		r.Handle("/rules/{name}", router.Loaded(loadRule, rulePage))
	})
	// The router does not put its layout around this page.
	mux.NotFound(func(ctx context.Context, rc *router.Context) h.Node { return layout(ctx, rc, notFound(ctx, rc)) })
	bundle := i18n.NewBundle("en")
	messages, plurals := kit.CatalogEN(), kit.PluralsEN()
	maps.Copy(messages, widgets.CatalogEN())
	maps.Copy(plurals, widgets.Plurals("en"))
	bundle.AddCatalog("en", i18n.Catalog{Messages: messages, Plurals: plurals})
	return app.New(mux, append([]app.Option{
		app.WithGlobalCSS(theme.Globals()...),
		app.WithExternalCSS(),
		app.WithBootIndicator(),
		app.WithI18n(i18n.Config{DefaultLocale: "en", Supported: []string{"en"}, Bundle: bundle}),
		app.WithProvideFactory(whyKey, newWhyPanel),
	}, opts...)...)
}

// layout puts the navigation, the notice and the explanation panel around every page.
func layout(ctx context.Context, rc *router.Context, outlet h.Node) h.Node {
	mode := widgets.NewModeToggle(ctx, widgets.ModeToggleOpts{Common: kit.Common{Size: kit.SizeSm}, Modes: Modes, Cookie: ModeCookie, Bar: true})
	link := func(label, href string) widgets.NavLink { return widgets.NavLink{Label: kit.Lit(label), Href: href} }
	return mode.Root(
		head.TitleTemplate("%s | Provenue"),
		head.Meta("description", "Taxes of a business in Miami-Dade County, Florida, computed by rules that are proved against the text of the law."),
		widgets.AppShell(ctx, widgets.AppShellOpts{
			Header: func(ctx context.Context) h.Node {
				return h.Div(widgets.NavBar(ctx, widgets.NavBarOpts{Brand: kit.Lit("Provenue"), NoMark: true, NarrowMode: widgets.NarrowDisclosure,
					Links: []widgets.NavLink{link("Your business year", "/year"), link("One paycheck", "/paycheck"), link("One sale", "/sale"),
						link("Buying property", "/property"), link("All rules", "/rules")},
					Trailing: func(ctx context.Context) h.Node { return mode.Node(ctx) }}),
					h.P(notice, h.T("This is a research project, not tax advice. Check every number with a professional before you file or pay.")))
			},
			Main:   func(context.Context) h.Node { return outlet },
			Footer: footer,
		}),
		h.Div(h.Role("status"), h.If(rc.IsNavigating, func(context.Context) h.Node { return h.P(opening, h.T("Opening the page…")) })),
		rx.MustUse(ctx, whyKey).node(ctx),
		h.Div(h.ID("modal-root")))
}

func footer(ctx context.Context) h.Node {
	return widgets.Container(ctx, widgets.ContainerOpts{Tag: "footer", Body: func(ctx context.Context) h.Node {
		return h.Div(footerStyle,
			h.P(small, h.T("Rules for calendar year 2026: the United States, Florida and Miami-Dade County, from the law as downloaded "+lawDays()+". Later changes are not included. The numbers you type are used to compute the answer and are not stored by this program.")),
			h.P(small, kit.Link(ctx, kit.LinkOpts{Label: kit.Lit("Source code and proofs"), Href: "https://github.com/monstercameron/provenue", External: true, Inherit: true})))
	}})
}

// lawDays says when the law was downloaded, in words.
func lawDays() string {
	day := func(s string) string {
		t, err := time.Parse(time.DateOnly, s)
		if err != nil {
			return s
		}
		return t.Format("January 2, 2006")
	}
	if lawFrom == lawTo {
		return "on " + day(lawTo)
	}
	return "between " + day(lawFrom) + " and " + day(lawTo)
}

// page is the frame of every page: its title, its heading and an introduction.
func page(title, intro string, body ...h.Item) h.Node {
	return h.Div(append([]h.Item{pageStyle, head.Title(title),
		h.Header(stackTight, h.H1(h1Style, h.T(title)), h.P(lead, h.T(intro)))}, body...)...)
}

func notFound(ctx context.Context, _ *router.Context) h.Node {
	return page("Page not found", "There is no page at this address.",
		h.P(term, kit.Link(ctx, kit.LinkOpts{Label: kit.Lit("Go to the start page"), Href: "/", Standalone: true})))
}
