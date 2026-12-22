package ui

import (
	"fmt"
	"path"
	"regexp"
	"strconv"
	"strings"

	"github.com/monstercameron/GoWebFrameWerks/content/markdown"
	"github.com/monstercameron/GoWebFrameWerks/h"
	"github.com/monstercameron/GoWebFrameWerks/sanitize"

	"github.com/monstercameron/provenue/site/source"
)

func cls(names string) h.Item { return h.Attr("class", names) }

// all turns nodes into the children of one element.
func all(first h.Item, nodes []h.Node) []h.Item {
	items := []h.Item{first}
	for _, n := range nodes {
		items = append(items, n)
	}
	return items
}

// link matches the target of a Markdown link or image.
var link = regexp.MustCompile(`(!?)\[((?:[^\[\]]|\[[^\]]*\])*)\]\(([^)\s]+)\)`)

// address turns the short forms used in this package into addresses: "page:how/" is a page of this site, and "repo:README.md" a file of the repository.
func (s *Site) address(target string) string {
	if p, ok := strings.CutPrefix(target, "page:"); ok {
		return s.url(p)
	}
	if p, ok := strings.CutPrefix(target, "repo:"); ok {
		return s.Repo.Link(p)
	}
	return target
}

// html renders Markdown whose links are already addresses.
func (s *Site) html(text string) string {
	safe, _, err := markdown.Render([]byte(text))
	if err != nil {
		panic(err) // only a text above 4 MiB
	}
	return safe.String()
}

func raw(html string) h.Node { return h.RawHTML(sanitize.TrustedHTML(html)) }

func (s *Site) short(format string, args []any) string {
	return link.ReplaceAllStringFunc(fmt.Sprintf(format, args...), func(m string) string {
		g := link.FindStringSubmatch(m)
		return g[1] + "[" + g[2] + "](" + s.address(g[3]) + ")"
	})
}

// md renders our own text, written as Markdown with short links. The arguments are results from package source.
func (s *Site) md(format string, args ...any) h.Node {
	return h.Div(cls("prose"), raw(s.html(s.short(format, args))))
}

// line renders one line of our own text without a paragraph around it.
func (s *Site) line(format string, args ...any) h.Node { return raw(s.inline(s.short(format, args))) }

func (s *Site) inline(text string) string {
	out := strings.TrimSpace(s.html(text))
	if inner, ok := strings.CutPrefix(out, "<p>"); ok && strings.Count(out, "<p>") == 1 {
		out = strings.TrimSpace(strings.TrimSuffix(inner, "</p>"))
	}
	return out
}

// note renders a short text of the repository, such as one part of a theorem's note. Characters that Markdown would read as emphasis are kept.
func (s *Site) note(text string) h.Node {
	parts := strings.Split(text, "`")
	for i := 0; i < len(parts); i += 2 {
		parts[i] = strings.NewReplacer("*", `\*`, "_", `\_`, "<", "&lt;", "~", `\~`).Replace(parts[i])
	}
	return raw(s.inline(strings.Join(parts, "`")))
}

// doc renders a Markdown text of the repository file p. Its links are resolved from the folder of p, pictures are published with the site, headings move down
// by one level, and ids get a prefix so that several texts fit on one page.
func (s *Site) doc(p, text, prefix string) h.Node {
	fence := false
	lines := strings.Split(text, "\n")
	for i, l := range lines {
		if strings.HasPrefix(strings.TrimSpace(l), "```") {
			fence = !fence
		}
		if fence {
			continue
		}
		if strings.HasPrefix(l, "#") && !strings.HasPrefix(l, "######") {
			l = "#" + l
		}
		lines[i] = link.ReplaceAllStringFunc(l, func(m string) string {
			g := link.FindStringSubmatch(m)
			return g[1] + "[" + g[2] + "](" + s.fromFile(p, g[3], g[1] == "!") + ")"
		})
	}
	out := s.html(strings.Join(lines, "\n"))
	if prefix != "" {
		out = strings.NewReplacer(` id="`, ` id="`+prefix+"-", ` href="#`, ` href="#`+prefix+"-").Replace(out)
	}
	return h.Div(cls("prose doc"), raw(tables(out)))
}

// fromFile resolves a link that stands in a file of the repository.
func (s *Site) fromFile(p, target string, picture bool) string {
	if strings.HasPrefix(target, "#") || strings.Contains(target, "://") || strings.HasPrefix(target, "mailto:") {
		return target
	}
	file := path.Join(path.Dir(p), target)
	if picture {
		return s.media(file)
	}
	return s.Repo.Link(file)
}

// media publishes a picture of the repository with the site.
func (s *Site) media(file string) string {
	name := "media/" + strings.ReplaceAll(file, "/", "-")
	s.Repo.Link(file) // reports a missing file
	s.Media[name] = file
	return s.url(name)
}

var (
	tableTag = regexp.MustCompile(`(?s)<table>.*?</table>`)
	headTag  = regexp.MustCompile(`(?s)<th[^>]*>(.*?)</th>`)
	rowTag   = regexp.MustCompile(`(?s)<tr>.*?</tr>`)
	cellTag  = regexp.MustCompile(`(?s)<td([^>]*)>(.*?)</td>`)
	anyTag   = regexp.MustCompile(`<[^>]*>`)
)

// wordy is the length from which a cell makes its table a list of cards on narrow screens.
const wordy = 60

// tables lets every table scroll sideways by itself, or turns it into cards on narrow screens when its cells hold sentences. Each cell then carries the name of its
// column.
func tables(html string) string {
	return tableTag.ReplaceAllStringFunc(html, func(t string) string {
		var names []string
		for _, m := range headTag.FindAllStringSubmatch(t, -1) {
			names = append(names, strings.TrimSpace(anyTag.ReplaceAllString(m[1], "")))
		}
		cards := false
		for _, m := range cellTag.FindAllStringSubmatch(t, -1) {
			cards = cards || len(anyTag.ReplaceAllString(m[2], "")) > wordy
		}
		if !cards {
			return `<div class="scroll" role="region" aria-label="Table" tabindex="0">` + t + `</div>`
		}
		t = rowTag.ReplaceAllStringFunc(t, func(r string) string {
			i := -1
			r = cellTag.ReplaceAllStringFunc(r, func(c string) string {
				i++
				if i >= len(names) || names[i] == "" {
					return strings.Replace(c, "<td", `<td role="cell"`, 1)
				}
				return strings.Replace(c, "<td", `<td role="cell" data-label="`+names[i]+`"`, 1)
			})
			return strings.Replace(r, "<tr>", `<tr role="row">`, 1)
		})
		t = strings.NewReplacer("<thead", `<thead role="rowgroup"`, "<th", `<th role="columnheader"`, "<tbody", `<tbody role="rowgroup"`).Replace(t)
		return strings.Replace(t, "<table>", `<table class="cards" role="table">`, 1)
	})
}

// section is a part of a page with a heading and an address of its own.
func section(id, title string, body ...h.Item) h.Node {
	return h.Section(h.Aria("labelledby", id), h.H2(h.ID(id), h.T(title)), h.Div(append([]h.Item{cls("stack")}, body...)...))
}

// origin says where the numbers of a section come from and how to repeat them. A result without a command says why.
func (s *Site) origin(file, command string) h.Node {
	items := []h.Item{cls("origin"), h.Div(h.Dt(h.T("Source")), h.Dd(h.A(h.Href(s.Repo.Link(file)), h.T(file))))}
	if command != "" {
		items = append(items, h.Div(h.Dt(h.T("Repeat it")), h.Dd(h.Code(h.T(command)))))
	}
	return h.Dl(items...)
}

// bar draws one horizontal bar from a shared zero line. The value beside it is text, so the drawing is hidden from screen readers.
func bar(kind string, share float64) h.Node {
	return h.Svg(cls("bar "+kind), h.Aria("hidden", "true"), h.Attr("width", "100%"), h.Attr("height", "14"),
		h.Elem("line", cls("zero"), h.Attr("x1", "0"), h.Attr("x2", "0"), h.Attr("y1", "0"), h.Attr("y2", "14")),
		h.Svg(h.Attr("width", percent(share)), h.Attr("height", "14"), h.SVGRect(h.Attr("width", "100%"), h.Attr("height", "14"))))
}

// percent writes a share as an SVG length.
func percent(share float64) string { return strconv.FormatFloat(share*100, 'f', 2, 64) + "%" }

// code shows a piece of a file with its address.
func (s *Site) code(file, start, text string) h.Node {
	return h.Figure(cls("code"), h.Pre(h.Attr("tabindex", "0"), h.Code(h.T(text))),
		h.Figcaption(h.A(h.Href(s.Repo.Line(file, start)), h.T(file))))
}

// quote shows the words of the law.
func (s *Site) quote(text, cite string, links ...h.Item) h.Node {
	return h.Figure(cls("law"), h.Blockquote(h.T("“"+text+"”")), h.Figcaption(append([]h.Item{h.T(cite + " ")}, links...)...))
}

// words writes small counts as words, as in "two versions".
func words(n int) string {
	small := strings.Fields("no one two three four five six seven eight nine ten eleven twelve")
	if n >= 0 && n < len(small) {
		return small[n]
	}
	return source.Count(n)
}

// both joins texts as "a and b" or "a, b and c".
func both(parts []string) string {
	if len(parts) < 2 {
		return strings.Join(parts, "")
	}
	return strings.Join(parts[:len(parts)-1], ", ") + " and " + parts[len(parts)-1]
}

func capital(t string) string {
	if t == "" {
		return t
	}
	return strings.ToUpper(t[:1]) + t[1:]
}
