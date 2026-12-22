package ui

import (
	"go/ast"
	"go/parser"
	"go/token"
	"os"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
	"testing"
)

// readers are functions whose arguments are places and patterns in the repository, or attributes, and not text for the reader.
var readers = map[string]bool{"Rests": true, "Find": true, "In": true, "Entry": true, "Entries": true, "Bullets": true, "Section": true, "Table": true, "Row": true, "Num": true,
	"Col": true, "Command": true, "Make": true, "Attr": true, "Glob": true, "cents": true, "cls": true, "hard": true}

// typed are the texts that may hold digits, because the digits are not results.
var typed = map[string]bool{
	"January 2, 2006": true, // a date format
}

var (
	target = regexp.MustCompile(`\]\([^)]*\)`)
	verb   = regexp.MustCompile(`%[-+.\d]*[a-z]`)
	digit  = regexp.MustCompile(`\d`)
)

// TestNoTypedNumbers looks for digits in the texts of the pages. Every result has to come from package source.
func TestNoTypedNumbers(t *testing.T) {
	files, err := filepath.Glob("*.go")
	if err != nil {
		t.Fatal(err)
	}
	fset := token.NewFileSet()
	texts := 0
	for _, name := range files {
		if strings.HasSuffix(name, "_test.go") || name == "theme.go" {
			continue
		}
		file, err := parser.ParseFile(fset, name, nil, 0)
		if err != nil {
			t.Fatal(err)
		}
		ast.Inspect(file, func(n ast.Node) bool {
			switch n := n.(type) {
			case *ast.CallExpr:
				switch f := n.Fun.(type) {
				case *ast.SelectorExpr:
					return !readers[f.Sel.Name] && f.Sel.Name != "MustCompile"
				case *ast.Ident:
					return !readers[f.Name]
				}
			case *ast.BasicLit:
				if n.Kind != token.STRING {
					return true
				}
				text, err := strconv.Unquote(n.Value)
				if err != nil || !strings.Contains(text, " ") {
					return true
				}
				texts++
				plain := verb.ReplaceAllString(target.ReplaceAllString(text, ""), "")
				if digit.MatchString(plain) && !typed[text] && !strings.HasPrefix(text, "<") && !strings.HasPrefix(text, "default-src") && !strings.HasPrefix(text, "width=device-width") {
					t.Errorf("%s: a number is typed by hand in %q", fset.Position(n.Pos()), text)
				}
			}
			return true
		})
	}
	if texts < 100 {
		t.Errorf("found only %d texts", texts)
	}
}

// TestThemeIsThePortals compares the colours, sizes and fonts with those of the portal.
func TestThemeIsThePortals(t *testing.T) {
	read := func(name string) string {
		raw, err := os.ReadFile(name)
		if err != nil {
			t.Fatal(err)
		}
		text := string(raw)
		from, to := strings.Index(text, "const (\n\tfontBody"), strings.Index(text, "\n}\n")
		if from < 0 || to < from {
			t.Fatalf("%s: cannot find the theme", name)
		}
		return text[from:to]
	}
	if read("theme.go") != read("../../web/ui/theme.go") {
		t.Error("site/ui/theme.go and web/ui/theme.go have different themes; copy the fonts and `theme` from the portal")
	}
}
