// Package ui draws the page that works out a freelancer's federal tax for 2026. The same code renders the page once when the site is built and runs it in the
// browser. It decides nothing about taxes: it reads what the visitor typed, calls package tax/freelancer and shows what comes back.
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

// New builds the site of one page. It answers at any address, because the finished files may lie in any folder of a site.
func New() *app.App { return build(newForm) }

// build makes the page around the form that start returns. The tests start with a filled form.
func build(start func(context.Context) *form) *app.App {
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

func page(ctx context.Context, f *form) h.Node {
	mode := widgets.NewModeToggle(ctx, widgets.ModeToggleOpts{Common: kit.Common{Size: kit.SizeSm}, Modes: []string{"light", "dark"}, Bar: true})
	return mode.Root(shell,
		head.Title("A freelancer's federal tax for 2026 | Provenue"),
		head.Meta("description", "An engine demo: it works out the 2026 federal tax of a US freelancer line by line, shows the reasons, and refuses the cases that it asks about and does not cover."),
		h.OnMount(func(context.Context, *h.ElRef) { f.ready.Set(true) }),
		h.Header(
			h.Div(topBar, h.P(brand, h.T("Provenue engine demo")), h.Div(topRight, h.A(textLink, h.Href(repository), h.T("Source")), mode.Node(ctx))),
			h.P(notice, h.Strong(h.T("An engine demo, not tax advice.")), h.T(" Do not use it for a real return. No tax professional has reviewed it. Nothing you type leaves this browser."))),
		h.Main(content,
			h.Header(stack, h.H1(h1Style, h.T("A freelancer's federal tax for 2026")),
				h.P(lead, h.T("Enter five amounts and say what applies to you. The engine works out the return line by line and gives the reason for every number. It refuses the cases that it asks about and does not cover. A case that no question asks about can still get a wrong amount."))),
			f.examples(ctx),
			h.Div(columns, f.questions(ctx), f.result(ctx)),
			f.developers(ctx),
			about()))
}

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
			part("Proved", "Each tax rule was written in Lean 4, a language for proofs, from the words of the law. The Go code that works out the lines was printed from it. A proof shows that the code does what the written rule says, for every amount it accepts.",
				"“Proved” does not mean “correct”. A proof cannot show that the rule reads the law correctly. That is why a line with a tax rule of its own shows the words of the law it relies on and the theorems about it. The other lines only add, subtract or compare."),
			part("Tested, not proved", "This page: how it reads your amounts, which answers it sends to the engine, and how it shows the result. This is ordinary Go code, written by hand, with tests.",
				"The engine also relies on your amounts and answers. It cannot see whether they are true. In a test with 240 invented people, 3 of the 180 people that it should refuse got a result. For one of them the result was right. For the other two it was wrong, because no question made them mention the fact that mattered."),
			part("Not done", "No tax professional has reviewed the rules or this page. Two parts of the return follow drafts of the IRS that are marked “not for filing”, because nothing final exists for 2026 yet: the business income deduction (Form 8995) and the worksheet for the SEP limit (Publication 560). Their amounts come from final sources.",
				"A last review found wrong amounts that are not repaired: work for a company that is related to a former employer, a retirement plan with a lower limit of its own, and a contribution a few cents above the limit. It also found that a stepbrother or stepsister who counts as a qualifying child can be missed. State and local taxes are left out.")),
		h.P(small, h.T("Everything runs in your browser. The page stores nothing and sends nothing. "),
			h.A(textLink, h.Href(repository+"/tree/main/freelancer"), h.T("How this page is built")), h.T(". "),
			h.A(textLink, h.Href(repository+"/blob/main/research/reviews/014-freelancer-v4.md"), h.T("What the last review found")), h.T(".")))
}
