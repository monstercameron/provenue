// Command site writes the project's public site as plain files.
//
//	go run ./site [-root .] [-out site/dist] [-base /provenue/]
//
// The pages are rendered by GoWebFrameWerks on the server side. The framework's own exporter is not used, because it refuses a site that lives under a path
// ("--base is not supported with --ssr"); see research/notes-site.md.
package main

import (
	"crypto/sha256"
	"embed"
	"encoding/hex"
	"errors"
	"flag"
	"fmt"
	"io/fs"
	"net/http"
	"net/http/httptest"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"strings"
	"time"

	"github.com/monstercameron/provenue/site/linkcheck"
	"github.com/monstercameron/provenue/site/source"
	"github.com/monstercameron/provenue/site/ui"
)

//go:embed assets
var assets embed.FS

// programs are the built pages that other parts of the repository put into <name>/dist. They are copied to <name>/ and make their own links.
var programs = []string{"demo", "freelancer"}

func main() {
	root := flag.String("root", ".", "the repository")
	out := flag.String("out", "site/dist", "the folder to write; it is emptied first")
	base := flag.String("base", "/provenue/", "the path under which the site is served")
	flag.Parse()
	start := time.Now()
	n, size, err := build(*root, *out, *base)
	if err != nil {
		fmt.Fprintf(os.Stderr, "the site was not built:\n%v\n", err)
		os.Exit(1)
	}
	fmt.Printf("%d pages, %.1f MB in %s, %s\n", n, float64(size)/1e6, *out, time.Since(start).Round(time.Millisecond))
}

// output collects the files of the site before anything is written, so that a failed build leaves the old site alone.
type output struct {
	files map[string][]byte
	base  string
}

var (
	styleTag   = regexp.MustCompile(`(?s)<style data-fw-css[^>]*>(.*?)</style>`)
	sheetHref  = regexp.MustCompile(`href="/(_fw/assets/[^"]+\.css)"`)
	requestTag = regexp.MustCompile(`<meta name="fw-(?:request-id|build)"[^>]*>`)
	darkBlock  = regexp.MustCompile(`(?s)\[data-theme="dark"\]\{([^}]*)\}`)
)

func build(root, out, base string) (pages int, size int64, err error) {
	if !strings.HasPrefix(base, "/") || !strings.HasSuffix(base, "/") {
		return 0, 0, errors.New("-base must start and end with a slash")
	}
	repo := source.Open(root)
	built := map[string]bool{}
	for _, p := range programs {
		built[p] = repo.Has(p + "/dist/index.html")
	}
	site := ui.New(repo, base, built)
	handler := site.App().Handler()
	o := output{files: map[string][]byte{}, base: base}
	get := func(url string, status int) (string, error) {
		w := httptest.NewRecorder()
		handler.ServeHTTP(w, httptest.NewRequest(http.MethodGet, url, nil))
		if w.Code != status {
			return "", fmt.Errorf("%s: status %d instead of %d", url, w.Code, status)
		}
		return w.Body.String(), nil
	}
	add := func(file, url string, status int) error {
		html, err := get(url, status)
		if err != nil {
			return err
		}
		html = requestTag.ReplaceAllString(html, "")
		if m := sheetHref.FindStringSubmatch(html); m != nil && o.files[m[1]] == nil {
			sheet, err := get("/"+m[1], http.StatusOK)
			if err != nil {
				return err
			}
			if sheet, err = followSystem(sheet); err != nil {
				return err
			}
			o.files[m[1]] = []byte(sheet)
		}
		html = strings.ReplaceAll(html, `="/_fw/`, `="`+base+`_fw/`)
		o.files[file] = []byte(o.shareStyles(html))
		return nil
	}
	for _, p := range site.Pages() {
		if err := add(p.Path+"index.html", path.Join(base, p.Path), http.StatusOK); err != nil {
			return 0, 0, err
		}
	}
	if err := add(ui.NotFound, path.Join(base, "no-such-page"), http.StatusNotFound); err != nil {
		return 0, 0, err
	}
	if err := repo.Err(); err != nil {
		return 0, 0, err
	}
	for name, file := range site.Media {
		if o.files[name], err = os.ReadFile(filepath.Join(root, filepath.FromSlash(file))); err != nil {
			return 0, 0, err
		}
	}
	if err := o.copy("assets", assets, "assets"); err != nil {
		return 0, 0, err
	}
	for _, p := range programs {
		if !built[p] {
			continue
		}
		if err := o.copy(p, os.DirFS(filepath.Join(root, p, "dist")), "."); err != nil {
			return 0, 0, err
		}
	}
	if err := errors.Join(linkcheck.Check(o.files, base, "demo/", "freelancer/")...); err != nil {
		return 0, 0, err
	}
	size, err = o.write(out)
	return len(site.Pages()) + 1, size, err
}

// shareStyles moves the styles that the framework puts into each page to a file, because most pages have the same ones.
func (o *output) shareStyles(html string) string {
	return styleTag.ReplaceAllStringFunc(html, func(tag string) string {
		css := styleTag.FindStringSubmatch(tag)[1]
		sum := sha256.Sum256([]byte(css))
		name := "_fw/assets/page." + hex.EncodeToString(sum[:8]) + ".css"
		o.files[name] = []byte(css)
		return `<link rel="stylesheet" href="` + o.base + name + `">`
	})
}

// followSystem repeats the dark colours for readers whose system asks for them and who have not chosen otherwise. The widgets library leaves that choice to a
// server or a browser program, and this site has neither.
func followSystem(sheet string) (string, error) {
	m := darkBlock.FindStringSubmatch(sheet)
	if m == nil {
		return "", errors.New("the style sheet of the theme has no dark colours where the build looks for them")
	}
	return sheet + `@layer fw-tokens{@media (prefers-color-scheme: dark){:root:not([data-theme]){` + m[1] + `}}}`, nil
}

func (o *output) copy(to string, from fs.FS, dir string) error {
	return fs.WalkDir(from, dir, func(name string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return err
		}
		raw, err := fs.ReadFile(from, name)
		rel := strings.TrimPrefix(strings.TrimPrefix(name, dir), "/")
		if dir == "." {
			rel = name
		}
		o.files[path.Join(to, rel)] = raw
		return err
	})
}

func (o *output) write(out string) (size int64, err error) {
	if err := os.RemoveAll(out); err != nil {
		return 0, err
	}
	for name, raw := range o.files {
		file := filepath.Join(out, filepath.FromSlash(name))
		if err := os.MkdirAll(filepath.Dir(file), 0o755); err != nil {
			return 0, err
		}
		if err := os.WriteFile(file, raw, 0o644); err != nil {
			return 0, err
		}
		size += int64(len(raw))
	}
	return size, nil
}
