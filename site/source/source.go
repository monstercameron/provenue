// Package source reads the results of the project from the files of the repository, so that no number on the site is typed by hand.
//
// Every reader records a problem when a file, a table or a sentence is missing. The build stops if there is any problem, so the site is either in step with
// the repository or not published at all.
package source

import (
	"errors"
	"fmt"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"sync"
)

// GitHub is the public address of the repository.
const GitHub = "https://github.com/monstercameron/provenue"

// Repo is a checkout of the repository. Its readers may be used by several goroutines.
type Repo struct {
	Root string

	mu       sync.Mutex
	texts    map[string]string
	exists   map[string]error
	problems []string
}

// Open prepares to read the repository at root.
func Open(root string) *Repo {
	return &Repo{Root: root, texts: map[string]string{}, exists: map[string]error{}}
}

// problem records why the site cannot be built.
func (r *Repo) problem(format string, args ...any) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if msg := fmt.Sprintf(format, args...); !slices.Contains(r.problems, msg) {
		r.problems = append(r.problems, msg)
	}
}

// Err lists everything that was missing, or is nil.
func (r *Repo) Err() error {
	r.mu.Lock()
	defer r.mu.Unlock()
	if len(r.problems) == 0 {
		return nil
	}
	return errors.New(strings.Join(r.problems, "\n"))
}

// Has reports whether a file or folder exists. It never records a problem.
func (r *Repo) Has(p string) bool { return r.stat(p) == nil }

func (r *Repo) stat(p string) error {
	r.mu.Lock()
	defer r.mu.Unlock()
	err, seen := r.exists[p]
	if !seen {
		_, err = os.Stat(filepath.Join(r.Root, filepath.FromSlash(p)))
		r.exists[p] = err
	}
	return err
}

// Text returns a file, with Unix line ends.
func (r *Repo) Text(p string) string {
	r.mu.Lock()
	t, ok := r.texts[p]
	r.mu.Unlock()
	if ok {
		return t
	}
	raw, err := os.ReadFile(filepath.Join(r.Root, filepath.FromSlash(p)))
	if err != nil {
		r.problem("%s: cannot be read: %v", p, errors.Unwrap(err))
	}
	t = strings.ReplaceAll(string(raw), "\r\n", "\n")
	r.mu.Lock()
	r.texts[p] = t
	r.mu.Unlock()
	return t
}

// Glob lists files by pattern, in order of name.
func (r *Repo) Glob(pattern string) []string {
	found, err := filepath.Glob(filepath.Join(r.Root, filepath.FromSlash(pattern)))
	if err != nil {
		r.problem("%s: %v", pattern, err)
	}
	var out []string
	for _, f := range found {
		rel, err := filepath.Rel(r.Root, f)
		if err == nil {
			out = append(out, filepath.ToSlash(rel))
		}
	}
	slices.Sort(out)
	return out
}

var spaces = regexp.MustCompile(`\s+`)

func flat(s string) string { return strings.TrimSpace(spaces.ReplaceAllString(s, " ")) }

// Find returns the first group of pattern in a file. Line breaks count as spaces, so a sentence may be wrapped in any way.
func (r *Repo) Find(p, pattern string) string {
	return r.find(p, flat(r.Text(p)), pattern)
}

func (r *Repo) find(where, text, pattern string) string {
	m := regexp.MustCompile(pattern).FindStringSubmatch(text)
	if m == nil {
		r.problem("%s: nothing matches %q any more; the site takes a result from there", where, pattern)
		return "?"
	}
	if len(m) == 1 {
		return m[0]
	}
	return m[1]
}

// Rests records that a sentence of the site is true only as long as a file says these words. It is how a build notices that a text, and not only a number,
// has gone stale.
func (r *Repo) Rests(p, words string) {
	if !strings.Contains(flat(r.Text(p)), flat(words)) {
		r.problem("%s: no longer says %q; the text of the site rests on it and must be read again (see site/README.md)", p, words)
	}
}

// Link returns the public address of a file or folder of the repository, which must exist.
func (r *Repo) Link(p string) string {
	p, frag, _ := strings.Cut(p, "#")
	p = path.Clean(p)
	info, err := os.Stat(filepath.Join(r.Root, filepath.FromSlash(p)))
	if err != nil {
		r.problem("%s: the site links to it, but it does not exist", p)
		return GitHub
	}
	kind := "blob"
	if info.IsDir() {
		kind = "tree"
	}
	if frag != "" {
		frag = "#" + frag
	}
	return GitHub + "/" + kind + "/main/" + p + frag
}

// Line returns the address of the line of a file on which words first occur.
func (r *Repo) Line(p, words string) string {
	before, _, ok := strings.Cut(r.Text(p), words)
	if !ok {
		r.problem("%s: %q is not in it", p, words)
		return r.Link(p)
	}
	return r.Link(p) + "#L" + strconv.Itoa(strings.Count(before, "\n")+1)
}

// Section returns the Markdown under a heading, up to the next heading of the same or a higher level.
func (r *Repo) Section(p, heading string) string {
	var out []string
	level := 0
	fence := false
	for line := range strings.Lines(r.Text(p)) {
		line = strings.TrimRight(line, "\n")
		if strings.HasPrefix(line, "```") {
			fence = !fence
		}
		if n := headingLevel(line); n > 0 && !fence {
			if level > 0 && n <= level {
				break
			}
			if level == 0 && strings.TrimSpace(line[n:]) == heading {
				level = n
				continue
			}
		}
		if level > 0 {
			out = append(out, line)
		}
	}
	if level == 0 {
		r.problem("%s: has no section %q", p, heading)
	}
	return strings.TrimSpace(strings.Join(out, "\n"))
}

func headingLevel(line string) int {
	n := len(line) - len(strings.TrimLeft(line, "#"))
	if n == 0 || n > 6 || n >= len(line) || line[n] != ' ' {
		return 0
	}
	return n
}

// Table is a Markdown table. Cells are Markdown.
type Table struct {
	repo *Repo
	path string
	Head []string
	Rows [][]string
}

// Table returns the first table of a file whose header starts with these column names.
func (r *Repo) Table(p string, head ...string) *Table {
	t := &Table{repo: r, path: p}
	lines := strings.Split(r.Text(p), "\n")
	for i, line := range lines {
		cells := row(line)
		if len(cells) < len(head) || !slices.Equal(cells[:len(head)], head) {
			continue
		}
		t.Head = cells
		for _, l := range lines[min(i+2, len(lines)):] {
			c := row(l)
			if c == nil {
				break
			}
			if len(c) != len(t.Head) {
				r.problem("%s: a row of the table %q has %d cells instead of %d", p, head[0], len(c), len(t.Head))
				continue
			}
			t.Rows = append(t.Rows, c)
		}
		break
	}
	if len(t.Rows) == 0 {
		r.problem("%s: has no table with the columns %q", p, head)
	}
	return t
}

func row(line string) []string {
	line = strings.TrimSpace(line)
	if !strings.HasPrefix(line, "|") {
		return nil
	}
	const bar = "\x00"
	line = strings.ReplaceAll(line, `\|`, bar)
	var out []string
	for c := range strings.SplitSeq(strings.Trim(line, "|"), "|") {
		out = append(out, strings.TrimSpace(strings.ReplaceAll(c, bar, `\|`)))
	}
	return out
}

// Col returns the cell of a row under a column name.
func (t *Table) Col(row []string, name string) string {
	i := slices.Index(t.Head, name)
	if i < 0 || i >= len(row) {
		t.repo.problem("%s: a table has no column %q", t.path, name)
		return "?"
	}
	return row[i]
}

var cellNumber = regexp.MustCompile(`^([\d,]+)(?: \(.*\))?$`)

// Num returns a cell as a number. A remark in brackets after the number is left out.
func (t *Table) Num(row []string, name string) int {
	s := t.Col(row, name)
	if m := cellNumber.FindStringSubmatch(strings.Trim(s, "* ")); m != nil {
		if n, err := strconv.Atoi(strings.ReplaceAll(m[1], ",", "")); err == nil {
			return n
		}
	}
	t.repo.problem("%s: %q under %q is not a number", t.path, s, name)
	return 0
}

// Row returns the row that starts with a label. Bold marks are ignored.
func (t *Table) Row(label string) []string {
	for _, c := range t.Rows {
		if strings.Trim(c[0], "* ") == label {
			return c
		}
	}
	t.repo.problem("%s: a table has no row %q", t.path, label)
	return make([]string, len(t.Head))
}

// Count prints a number with thousands separators.
func Count(n int) string {
	s := strconv.Itoa(n)
	if n < 0 {
		return "-" + Count(-n)
	}
	for i := len(s) - 3; i > 0; i -= 3 {
		s = s[:i] + "," + s[i:]
	}
	return s
}
