package source

import (
	"regexp"
	"strings"
	"time"
)

// Entry is one entry of the devlog. Body is Markdown.
type Entry struct {
	Number, Type, Title, Body string
	At                        time.Time
}

var entryHead = regexp.MustCompile(`^### (\S+) · (\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}) · ([A-Z]+) · (.+)$`)

// Entries reads the devlog.
func (r *Repo) Entries() []Entry {
	var out []Entry
	for line := range strings.Lines(r.Text(Devlog)) {
		if strings.HasPrefix(line, "### ") {
			m := entryHead.FindStringSubmatch(strings.TrimSpace(line))
			if m == nil {
				r.problem("%s: cannot read the heading %q", Devlog, strings.TrimSpace(line))
				continue
			}
			at, err := time.Parse(time.DateTime, m[2])
			if err != nil {
				r.problem("%s: %v", Devlog, err)
			}
			out = append(out, Entry{Number: m[1], Type: m[3], Title: m[4], At: at})
			continue
		}
		if len(out) > 0 {
			out[len(out)-1].Body += line
		}
	}
	if len(out) == 0 {
		r.problem("%s: has no entries", Devlog)
	}
	return out
}

// Entry returns the entry whose title holds these words.
func (r *Repo) Entry(words string) Entry {
	for _, e := range r.Entries() {
		if strings.Contains(e.Title, words) {
			return e
		}
	}
	r.problem("%s: no entry has %q in its title", Devlog, words)
	return Entry{}
}

// In returns the first group of a pattern in the text of an entry.
func (r *Repo) In(e Entry, pattern string) string {
	return r.find("entry "+e.Number+" of "+Devlog, flat(e.Body), pattern)
}

// Bullets returns the list that follows a line of an entry.
func (r *Repo) Bullets(e Entry, after string) []string {
	_, rest, ok := strings.Cut(e.Body, after)
	var out []string
	if ok {
		for line := range strings.Lines(rest) {
			line = strings.TrimSpace(line)
			switch {
			case strings.HasPrefix(line, "- "):
				out = append(out, line[2:])
			case line == "" && len(out) == 0:
			case line == "":
				return out
			case len(out) > 0:
				out[len(out)-1] += " " + line
			}
		}
	}
	if len(out) == 0 {
		r.problem("%s: entry %s has no list after %q", Devlog, e.Number, after)
	}
	return out
}
