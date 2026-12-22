// Package ui draws the pages of the project's public site.
//
// The pages hold words only. Every number comes from package source, which reads it from the files of the repository; TestNoTypedNumbers looks for digits in the
// texts of this package.
package ui

import (
	"context"
	"maps"
	"path"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/app"
	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/head"
	"github.com/monstercameron/GoWebFrameWerks/i18n"
	"github.com/monstercameron/GoWebFrameWerks/router"
	"github.com/monstercameron/GoWebFrameWerks/rx"
	"github.com/monstercameron/GoWebFrameWidgets/kit"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"

	"github.com/monstercameron/provenue/site/source"
)

// Page is one address of the site. Path is relative to the base, without a slash at the start and with one at the end; the first page has an empty path.
type Page struct {
	Path, Title, Description string
	body                     func(ctx context.Context) h.Node
}

// Site is the whole site for one state of the repository.
type Site struct {
	Repo *source.Repo
	// Base is the path under which the site is served, with a slash at both ends.
	Base string
	// Built tells which programs, "demo" and "freelancer", are published beside the site.
	Built map[string]bool
	// Media collects the files of the repository that pages show: published name to repository path.
	Media map[string]string

	pages   []Page
	sources map[string]string
}

// New prepares the pages.
func New(repo *source.Repo, base string, built map[string]bool) *Site {
	s := &Site{Repo: repo, Base: base, Built: built, Media: map[string]string{}, sources: repo.PublicSources()}
	s.pages = []Page{
		{"", "Should business software be backed by proofs?", "An experiment with the taxes of one business: what proofs cost, what they bought so far, and what went wrong.", s.home},
		{"how/", "How it works", "How a number gets from the law into the program, what stops each kind of mistake, and which mistakes nothing stops.", s.how},
		{"evidence/", "Evidence", "Every measured result of the project, with its file and the command that repeats it.", s.evidence},
		{"proofs/", "Proofs", "What is proved about the tax rules and why, how much a theorem says, and findings in the law.", s.proofs},
		{"proofs/theorems/", "All theorems", "Every headline theorem in plain words: the law, what it says, why it was chosen and what it leaves open.", s.theorems},
		{"proofs/rules/", "All rules", "Every tax rule of the kernel, with the words of the law behind it and what is proved about it.", s.rules},
		{"try/", "Demos", "Work out a freelancer's federal return line by line, or run an invented company whose software asks proved tax rules before each decision.", s.demo},
		{"devlog/", "Devlog and effort", "The work as it happened, with times, decisions and mistakes, and what each agent took.", s.devlog},
		{"devlog/reviews/", "Reviews", "What reviewers objected to, and the answer to every point.", s.reviews},
		{"report/", "Report", "The final report of the project.", s.report},
	}
	problems := repo.Sample().Findings
	for _, r := range repo.Rules() {
		s.pages = append(s.pages, s.rulePage(r, problems[r.Name]))
	}
	return s
}

// Pages lists every page.
func (s *Site) Pages() []Page { return s.pages }

// url returns the address of a page.
func (s *Site) url(p string) string { return s.Base + p }

// NotFound is the path of the page for addresses that do not exist.
const NotFound = "404.html"

// App builds the application that renders the pages. No program is sent to the browser: the pages are complete without one.
func (s *Site) App() *app.App {
	mux := router.New()
	for _, p := range s.pages {
		mux.Handle(path.Join("/", s.Base, p.Path), func(ctx context.Context, _ *router.Context) h.Node { return s.frame(ctx, p) })
	}
	mux.NotFound(func(ctx context.Context, _ *router.Context) h.Node {
		return s.frame(ctx, Page{Path: NotFound, Title: "Page not found", Description: "There is no page at this address.", body: func(context.Context) h.Node {
			return h.Div(cls("page"), s.md("There is no page at this address. [Go to the start page](page:) or look at [how it works](page:how/)."))
		}})
	})
	bundle := i18n.NewBundle("en")
	messages, plurals := kit.CatalogEN(), kit.PluralsEN()
	maps.Copy(messages, widgets.CatalogEN())
	maps.Copy(plurals, widgets.Plurals("en"))
	bundle.AddCatalog("en", i18n.Catalog{Messages: messages, Plurals: plurals})
	return app.New(mux, app.WithGlobalCSS(theme.Globals()...), app.WithExternalCSS(), app.WithDocument(s.document),
		app.WithI18n(i18n.Config{DefaultLocale: "en", Supported: []string{"en"}, Bundle: bundle}))
}

// policy lets a page load only what the site itself holds: no trackers, fonts or scripts from elsewhere. The styles of the framework are in style elements.
const policy = "default-src 'none'; style-src 'self' 'unsafe-inline'; script-src 'self'; img-src 'self' data:; base-uri 'none'; form-action 'self'"

// document is the frame of the HTML file. It leaves out the boot scripts of the framework, because there is no browser program to start.
func (s *Site) document(_ context.Context, d app.DocumentSlots) h.Node {
	return h.Html(h.Lang("en"), h.Head(
		h.Meta(h.Charset("utf-8")),
		h.Meta(h.Attr("http-equiv", "Content-Security-Policy"), h.Content(policy)),
		h.Meta(h.Name("viewport"), h.Content("width=device-width, initial-scale=1")),
		h.Meta(h.Name("color-scheme"), h.Content("light dark")),
		h.Elem("link", h.Rel("icon"), h.Href(s.url("assets/icon.svg")), h.Type("image/svg+xml")),
		h.Script(h.Src(s.url("assets/site.js"))),
		d.Head, d.Styles,
		h.Elem("link", h.Rel("stylesheet"), h.Href(s.url("assets/site.css")))),
		h.Body(d.Body))
}

// nav lists the main pages in the order in which a reader needs them. The report is last.
var nav = []struct{ label, path string }{
	{"How it works", "how/"}, {"Evidence", "evidence/"}, {"Proofs", "proofs/"}, {"Demos", "try/"}, {"Devlog", "devlog/"}, {"Report", "report/"},
}

func (s *Site) frame(ctx context.Context, p Page) h.Node {
	var links []widgets.NavLink
	for _, l := range nav {
		links = append(links, widgets.NavLink{Label: kit.Lit(l.label), Href: s.url(l.path), Current: rx.Const(p.Path == l.path)})
	}
	title := p.Title + " | Provenue"
	if p.Path == "" {
		title = "Provenue: " + strings.ToLower(p.Title[:1]) + p.Title[1:]
	}
	return h.Div(cls("site"),
		head.Title(title), head.Meta("description", p.Description),
		widgets.SkipLink(ctx, widgets.SkipLinkOpts{Target: "main"}),
		h.Header(
			widgets.NavBar(ctx, widgets.NavBarOpts{Brand: kit.Lit("Provenue"), BrandHref: s.Base, NoMark: true, NarrowMode: widgets.NarrowWrap, Links: links,
				Trailing: func(context.Context) h.Node {
					return h.Button(cls("mode"), h.Type("button"), h.Data("mode", ""), h.Attr("hidden", ""), h.T("Dark"))
				}}),
			h.P(cls("notice"), h.T("This is a research project, not tax advice. No tax professional has reviewed it."))),
		h.Main(h.ID("main"), h.Attr("tabindex", "-1"), h.H1(h.T(p.Title)), p.body(ctx)),
		h.Footer(
			s.md("This is a research project and not tax advice; do not file or pay from these numbers. The work was done by AI agents directed by one person. "+
				"The rules follow the law as downloaded on %s; later changes are not included. "+
				"[Source code, proofs and records](%s) are public. This site loads nothing from other servers and counts no visitors.", s.Repo.LawRead(), source.GitHub)))
}
