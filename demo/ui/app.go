// Package ui draws the demo. The same code renders the page once when the site is built and runs it in the browser. It decides nothing about taxes and
// nothing about the company: it calls package engine and shows what comes back.
package ui

import (
	"context"
	"maps"

	"github.com/monstercameron/GoWebFrameWerks/app"
	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/head"
	"github.com/monstercameron/GoWebFrameWerks/i18n"
	"github.com/monstercameron/GoWebFrameWerks/router"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"
)

const (
	repository = "https://github.com/monstercameron/provenue"
	blob       = repository + "/blob/main/"
)

// New builds the demo. It has one page, which answers at any address, because the finished files may lie in any folder of a site.
func New() *app.App { return build(newGame) }

// build makes the page around the game that start returns. The tests start in the middle of the year.
func build(start func(context.Context) *game) *app.App {
	page := func(ctx context.Context, _ *router.Context) h.Node { return page(ctx, start(ctx)) }
	mux := router.New()
	mux.HandleIndex(page)
	mux.Handle("/{path...}", page)
	bundle := i18n.NewBundle("en")
	messages, plurals := kit.CatalogEN(), kit.PluralsEN()
	maps.Copy(messages, widgets.CatalogEN())
	maps.Copy(plurals, widgets.Plurals("en"))
	bundle.AddCatalog("en", i18n.Catalog{Messages: messages, Plurals: plurals})
	return app.New(mux,
		app.WithGlobalCSS(theme.Globals()...),
		app.WithBootIndicator(),
		app.WithI18n(i18n.Config{DefaultLocale: "en", Supported: []string{"en"}, Bundle: bundle}))
}

func page(ctx context.Context, g *game) h.Node {
	mode := widgets.NewModeToggle(ctx, widgets.ModeToggleOpts{Common: kit.Common{Size: kit.SizeSm}, Modes: []string{"light", "dark"}, Bar: true})
	return mode.Root(shell,
		head.Title("Run a small company | Provenue"),
		head.Meta("description", "A demo: software that makes business decisions for an invented company and asks proved tax rules before each one."),
		h.OnMount(func(context.Context, *h.ElRef) {
			g.restore()
			g.ready.Set(true)
		}),
		h.Header(
			h.Div(topBar, h.P(brand, h.T("Provenue demo")), h.Div(row, h.A(textLink, h.Href(repository), h.T("Source")), mode.Node(ctx))),
			h.P(notice, h.T("Invented company. Research project, not tax advice."))),
		h.Main(content,
			h.Header(stack, h.H1(h1Style, h.T("Run a small company from October to December")),
				h.P(lead, h.T(intro(g)))),
			g.books(ctx),
			h.Div(columns, g.decisions(ctx), g.side(ctx)),
			about()),
		g.why.node(ctx),
		h.Div(h.ID("modal-root")))
}

func intro(g *game) string {
	f := g.company.Facts
	return f.Name + " in " + f.City + ", Florida, " + f.Business + ". You decide whom to hire, what to charge and when to pay. Before each decision the software asks tax rules that carry mathematical proofs, and then it recommends, warns or refuses."
}

// years says which year's law stands behind the amounts.
const years = "The taxes are those of 2026 for the United States, Florida and Miami-Dade County, with two exceptions. The possible payment for health coverage uses the amount set for 2027, because it would be owed for 2027. " +
	"Until the property tax bill for 2026 arrives in November, the money put aside for it follows the bill of 2025, with the rates of 2025; the first two payments of the instalment plan are also based on that bill. " +
	"For what would happen in 2027, such as a late return or a late property tax payment, the page uses the law as it stood in 2026."

// about says what is proved and what is not.
func about() h.Node {
	part := func(title string, text ...string) h.Node {
		items := []h.Item{stackTight, h.H3(h3Style, h.T(title))}
		for _, t := range text {
			items = append(items, h.P(para, h.T(t)))
		}
		return h.Section(items...)
	}
	return h.Footer(footer,
		h.H2(h2Style, h.T("What is proved here, and what is not")),
		h.Div(three,
			part("Proved", "Statements about each tax rule, for all inputs. Each single tax and penalty on this page comes from such a rule. It was written in Lean 4 from the words of the law, and the Go code was printed from it.",
				"Whether the words of the law were read correctly cannot be proved. That is why each answer shows them."),
			part("Tested, not proved", "Everything that decides: which rule to ask, with which numbers, what to recommend, the ledger, the reserve, all totals and yearly multiples, and which choices are still open. This is ordinary Go code with tests. A wrong question to a proved rule still gives a wrong answer.",
				"The due dates come from the project's research records. They are not proved either."),
			part("Invented", "The company, its staff, customers, prices and past. No tax professional has reviewed this work.")),
		h.Section(stackTight, h.H3(h3Style, h.T("Which year the amounts are from")), h.P(para, h.T(years))),
		h.P(small, h.T("Everything runs in your browser. Your decisions are saved there if it allows that, and nothing you do here is sent anywhere. "),
			h.A(textLink, h.Href(repository+"/tree/main/demo"), h.T("How this demo is built")), h.T(".")))
}
