package source

import (
	"encoding/json"
	"go/ast"
	"go/parser"
	"go/token"
	"regexp"
	"strings"

	"github.com/monstercameron/provenue/explain"
	"github.com/monstercameron/provenue/kernel"
)

// Theorem is a headline theorem with its note.
type Theorem struct {
	Group, File                  string
	Name, Title                  string
	Law, Says, Why, Limits, Lean string
	// ID is unique on a page that lists all theorems.
	ID string
}

var (
	noteSource  = regexp.MustCompile("^Source: \\[`([^`]+)`\\]")
	notePart    = regexp.MustCompile(`^- \*\*(Law|Says|Why|Limits|Covers):\*\* (.*)$`)
	theoremName = regexp.MustCompile(`^(?:private )?theorem (\S+)`)
	notID       = regexp.MustCompile(`[^A-Za-z0-9_-]+`)
)

// Theorems reads proofs/PROOF_NOTES.md.
func (r *Repo) Theorems() []Theorem {
	_, text, ok := strings.Cut(r.Text(Notes), "\n# The theorems\n")
	if !ok {
		r.problem("%s: has no part \"The theorems\"", Notes)
	}
	var out []Theorem
	var group, file, part string
	var cur *Theorem
	lean, open := false, false
	seen := map[string]bool{}
	for line := range strings.Lines(text) {
		line = strings.TrimRight(line, "\n")
		switch {
		case lean:
			if strings.HasPrefix(line, "```") {
				lean = false
				break
			}
			if cur != nil {
				cur.Lean += line + "\n"
				if m := theoremName.FindStringSubmatch(line); m != nil && cur.Name == "" {
					cur.Name = m[1]
					cur.ID = notID.ReplaceAllString(strings.TrimSuffix(strings.TrimPrefix(cur.File, "proofs/TaxKernel/"), ".lean")+"-"+m[1], "-")
					if seen[cur.ID] {
						r.problem("%s: two theorems are called %s", Notes, cur.ID)
					}
					seen[cur.ID] = true
				}
			}
		case strings.HasPrefix(line, "```lean"):
			lean = true
		case strings.HasPrefix(line, "## "):
			group, file, cur, part = line[3:], "", nil, ""
			open = strings.HasSuffix(group, ",")
		case strings.HasPrefix(line, "### "):
			out = append(out, Theorem{Group: group, File: file, Title: line[4:]})
			cur, part = &out[len(out)-1], ""
		case cur == nil:
			if m := noteSource.FindStringSubmatch(line); m != nil {
				file = m[1]
			} else if open && line != "" {
				// The title of a Lean file may be wrapped; the notes put its second line under the link.
				group, open = group+" "+line, false
			}
		case line == "":
			part = ""
		default:
			if m := notePart.FindStringSubmatch(line); m != nil {
				part = m[1]
				line = m[2]
			}
			if p := cur.part(part); p != nil {
				*p = strings.TrimSpace(*p + " " + line)
			}
		}
	}
	for _, t := range out {
		if t.Name == "" || t.Law == "" || t.Says == "" || t.Why == "" {
			r.problem("%s: the note %q lacks a name, Law, Says or Why", Notes, t.Title)
		}
	}
	return out
}

func (t *Theorem) part(name string) *string {
	switch name {
	case "Law":
		return &t.Law
	case "Says":
		return &t.Says
	case "Why":
		return &t.Why
	case "Limits":
		return &t.Limits
	}
	return nil
}

// Rule is a rule of the kernel with its reasons.
type Rule struct {
	kernel.Rule
	Why explain.Rule
}

// Rules returns every rule in the order of the kernel.
func (r *Repo) Rules() []Rule {
	why := map[string]explain.Rule{}
	if err := json.Unmarshal([]byte(r.Text(Explain)), &why); err != nil {
		r.problem("%s: %v", Explain, err)
	}
	var out []Rule
	for _, k := range kernel.Rules {
		w, ok := why[k.Name]
		if !ok || len(w.Theorems) == 0 {
			r.problem("%s: does not explain %s", Explain, k.Name)
		}
		out = append(out, Rule{k, w})
	}
	if len(why) != len(out) {
		r.problem("%s: explains %d rules, but the kernel has %d", Explain, len(why), len(out))
	}
	return out
}

// Rule returns one rule.
func (r *Repo) Rule(name string) Rule {
	for _, k := range r.Rules() {
		if k.Name == name {
			return k
		}
	}
	r.problem("the kernel has no rule %s", name)
	return Rule{}
}

var publicSource = regexp.MustCompile(`(?m)^\s*"([^"]+)":\s*"(https?://[^"]+)",$`)

// PublicSources maps an archived file under law/ to the government page it was taken from.
func (r *Repo) PublicSources() map[string]string {
	const p = "web/ui/sources_gen.go"
	out := map[string]string{}
	for _, m := range publicSource.FindAllStringSubmatch(r.Text(p), -1) {
		out[m[1]] = m[2]
	}
	if len(out) == 0 {
		r.problem("%s: lists no sources", p)
	}
	return out
}

// Lean returns the declaration that starts with these words, up to the next line that is not part of it.
func (r *Repo) Lean(p, start string) string {
	_, rest, ok := strings.Cut("\n"+r.Text(p), "\n"+start)
	if !ok {
		r.problem("%s: has no declaration %q", p, start)
		return start
	}
	lines := strings.Split(rest, "\n")
	out := start + lines[0]
	for _, l := range lines[1:] {
		if !strings.HasPrefix(l, " ") {
			break
		}
		out += "\n" + l
	}
	return out
}

// Go returns the source of a function.
func (r *Repo) Go(p, name string) string {
	text := r.Text(p)
	fset := token.NewFileSet()
	f, err := parser.ParseFile(fset, p, text, parser.SkipObjectResolution)
	if err != nil {
		r.problem("%s: %v", p, err)
		return ""
	}
	for _, d := range f.Decls {
		if fn, ok := d.(*ast.FuncDecl); ok && fn.Recv == nil && fn.Name.Name == name {
			return text[fset.Position(fn.Pos()).Offset:fset.Position(fn.End()).Offset]
		}
	}
	r.problem("%s: has no function %s", p, name)
	return ""
}
