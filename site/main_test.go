package main

import (
	"html"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
)

// overlay makes a folder that looks like the repository, but with files of our own in place of some top folders.
func overlay(t *testing.T, replaced map[string]string) string {
	t.Helper()
	repo, err := filepath.Abs("..")
	if err != nil {
		t.Fatal(err)
	}
	entries, err := os.ReadDir(repo)
	if err != nil {
		t.Fatal(err)
	}
	root := t.TempDir()
	own := map[string]bool{"docs": true, "demo": true, "freelancer": true}
	for _, e := range entries {
		if !own[e.Name()] {
			if err := os.Symlink(filepath.Join(repo, e.Name()), filepath.Join(root, e.Name())); err != nil {
				t.Fatal(err)
			}
		}
	}
	for name, text := range replaced {
		file := filepath.Join(root, name)
		if err := os.MkdirAll(filepath.Dir(file), 0o755); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(file, []byte(text), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	return root
}

// built builds the site, which includes the check of every link inside it, and returns a reader for its files.
func built(t *testing.T, root string) (out string, read func(string) string) {
	t.Helper()
	out = filepath.Join(t.TempDir(), "dist")
	if _, _, err := build(root, out, "/provenue/"); err != nil {
		t.Fatal(err)
	}
	return out, func(name string) string {
		t.Helper()
		raw, err := os.ReadFile(filepath.Join(out, name))
		if err != nil {
			t.Fatal(err)
		}
		return string(raw)
	}
}

var (
	titleTag    = regexp.MustCompile(`<title[^>]*>([^<]+)</title>`)
	description = regexp.MustCompile(`<meta [^>]*name="description"[^>]*>`)
	private     = regexp.MustCompile(`/home/[a-z]|/tmp/`)
)

// TestSite builds the real site and looks at what every page must have. The build itself fails on a broken link or a missing result.
func TestSite(t *testing.T) {
	out, _ := built(t, "..")
	titles := map[string]string{}
	pages := 0
	err := filepath.WalkDir(out, func(file string, d os.DirEntry, err error) error {
		if err != nil {
			return err
		}
		name, _ := filepath.Rel(out, file)
		if d.IsDir() {
			if name == "demo" || name == "freelancer" {
				return filepath.SkipDir
			}
			return nil
		}
		if !strings.HasSuffix(name, ".html") {
			return nil
		}
		raw, err := os.ReadFile(file)
		if err != nil {
			return err
		}
		pages++
		text := string(raw)
		m := titleTag.FindStringSubmatch(text)
		if m == nil {
			t.Errorf("%s: no title", name)
		} else if other := titles[m[1]]; other != "" && !strings.HasPrefix(name, filepath.Join("proofs", "rules")) {
			t.Errorf("%s: same title as %s: %s", name, other, html.UnescapeString(m[1]))
		} else {
			titles[m[1]] = name
		}
		if d := description.FindString(text); !strings.Contains(d, `content="`) || strings.Contains(d, `content=""`) {
			t.Errorf("%s: no description", name)
		}
		if strings.Count(text, "<h1") != 1 {
			t.Errorf("%s: %d first headings", name, strings.Count(text, "<h1"))
		}
		for _, must := range []string{`<html lang="en"`, "This is a research project, not tax advice.", `<main id="main"`, `name="viewport"`} {
			if !strings.Contains(text, must) {
				t.Errorf("%s: has no %q", name, must)
			}
		}
		if p := private.FindString(text); p != "" {
			t.Errorf("%s: shows a private path: %s", name, p)
		}
		if strings.Contains(text, "%!") {
			t.Errorf("%s: a text was formatted with the wrong arguments", name)
		}
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
	if pages < 300 {
		t.Errorf("only %d pages", pages)
	}
}

func TestWithoutDemoAndReport(t *testing.T) {
	out, read := built(t, overlay(t, nil))
	if try := read("try/index.html"); strings.Contains(try, `href="/provenue/demo/"`) || !strings.Contains(try, "The demo is not part of this build") {
		t.Error("the demo page must say that the demo is missing and must not link to it")
	}
	if _, err := os.Stat(filepath.Join(out, "demo")); err == nil {
		t.Error("there is a demo folder")
	}
	if !strings.Contains(read("report/index.html"), "The report will say") {
		t.Error("the report page does not say what the report will contain")
	}
}

func TestWithDemoAndReport(t *testing.T) {
	_, read := built(t, overlay(t, map[string]string{
		"demo/dist/index.html":                            "<!doctype html><title>Demo</title>",
		"demo/dist/sub/a.wasm":                            "x",
		"demo/screenshots/property-tax-desktop-dark.png":  "x",
		"freelancer/dist/index.html":                      "<!doctype html><title>Return</title>",
		"freelancer/screenshots/result-desktop-light.png": "x",
		"docs/REPORT.md":                                  "# What we learned\n\nSee [the design](../bench/update2027/DESIGN.md) and [the method](#method).\n\n## Method\n\nText.\n",
	}))
	if !strings.Contains(read("try/index.html"), `href="/provenue/demo/"`) {
		t.Error("the demo page does not link to the demo")
	}
	if !strings.Contains(read("try/index.html"), `href="/provenue/freelancer/"`) || !strings.Contains(read("freelancer/index.html"), "Return") {
		t.Error("the freelancer return is not there or not linked")
	}
	if read("demo/sub/a.wasm") != "x" {
		t.Error("the demo was not copied")
	}
	report := read("report/index.html")
	for _, must := range []string{"What we learned", "/blob/main/bench/update2027/DESIGN.md", "Method</"} {
		if !strings.Contains(report, must) {
			t.Errorf("the report page has no %q", must)
		}
	}
	if strings.Contains(report, "The report will say") {
		t.Error("the report page still announces the report")
	}
}

// TestFailedBuildKeepsTheOldSite makes sure that a missing result stops the build before anything is deleted.
func TestFailedBuildKeepsTheOldSite(t *testing.T) {
	root := overlay(t, nil)
	if err := os.Remove(filepath.Join(root, "README.md")); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(root, "README.md"), []byte("# Another text\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	out := t.TempDir()
	old := filepath.Join(out, "index.html")
	if err := os.WriteFile(old, []byte("old"), 0o644); err != nil {
		t.Fatal(err)
	}
	if _, _, err := build(root, out, "/provenue/"); err == nil || !strings.Contains(err.Error(), "README.md") {
		t.Errorf("the build must fail and name the file, but the error is %v", err)
	}
	if raw, err := os.ReadFile(old); err != nil || string(raw) != "old" {
		t.Error("a failed build changed the old site")
	}
}
