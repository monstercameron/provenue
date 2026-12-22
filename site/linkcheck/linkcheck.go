// Package linkcheck finds broken links inside the built site.
package linkcheck

import (
	"fmt"
	"html"
	"maps"
	"path"
	"regexp"
	"slices"
	"strings"
)

var (
	address = regexp.MustCompile(`\s(?:href|src)="([^"]*)"`)
	id      = regexp.MustCompile(`\sid="([^"]*)"`)
	code    = regexp.MustCompile(`(?s)<!--.*?-->`)
)

// Check reads every page of a site, given as published names and contents, and reports each link that leads nowhere: a missing file, a missing place on a page,
// an address outside base, or a file loaded from another server. It also reports ids that occur twice on a page. The pages under skip are not read, but links to
// them are checked.
func Check(files map[string][]byte, base string, skip ...string) []error {
	ids := map[string]map[string]bool{}
	var bad []error
	pages := map[string]string{}
	for _, name := range slices.Sorted(maps.Keys(files)) {
		if !strings.HasSuffix(name, ".html") || slices.ContainsFunc(skip, func(p string) bool { return p != "" && strings.HasPrefix(name, p) }) {
			continue
		}
		text := code.ReplaceAllString(string(files[name]), "")
		pages[name] = text
		ids[name] = map[string]bool{}
		for _, m := range id.FindAllStringSubmatch(text, -1) {
			v := html.UnescapeString(m[1])
			if ids[name][v] {
				bad = append(bad, fmt.Errorf("%s: the id %q is used twice", name, v))
			}
			ids[name][v] = true
		}
	}
	for _, name := range slices.Sorted(maps.Keys(pages)) {
		seen := map[string]bool{}
		for _, m := range address.FindAllStringSubmatch(pages[name], -1) {
			target := html.UnescapeString(m[1])
			if seen[m[0]] {
				continue
			}
			seen[m[0]] = true
			if why := follow(files, ids, base, name, target, strings.Contains(m[0], "src=")); why != "" {
				bad = append(bad, fmt.Errorf("%s: link to %q: %s", name, target, why))
			}
		}
	}
	return bad
}

func follow(files map[string][]byte, ids map[string]map[string]bool, base, page, target string, load bool) string {
	if strings.HasPrefix(target, "https://") || strings.HasPrefix(target, "http://") {
		if load {
			return "loads a file from another server"
		}
		return ""
	}
	file, frag, _ := strings.Cut(target, "#")
	switch {
	case file == "":
		file = page
	case !strings.HasPrefix(file, base):
		return "is outside " + base
	default:
		file = strings.TrimPrefix(file, base)
		if file == "" || strings.HasSuffix(file, "/") {
			file = path.Join(file, "index.html")
		}
	}
	if _, ok := files[file]; !ok {
		return "no such file"
	}
	if frag != "" && ids[file] != nil && !ids[file][frag] {
		return "no such place on the page"
	}
	return ""
}
