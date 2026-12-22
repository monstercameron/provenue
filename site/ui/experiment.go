package ui

import (
	"strings"

	"github.com/monstercameron/provenue/site/source"
)

// state is what is known about the law-change experiment.
type state struct {
	short, long string
	// results are the files with results, if there are any.
	results []string
}

// experiment looks for results beside the design. The site says "not run yet" only as long as there are none.
func (s *Site) experiment() state {
	var found []string
	for _, f := range s.Repo.Glob("bench/update2027/*.md") {
		if name := strings.ToUpper(f[strings.LastIndex(f, "/")+1:]); strings.HasPrefix(name, "RESULT") || strings.HasPrefix(name, "REPORT") {
			found = append(found, f)
		}
	}
	if len(found) > 0 {
		r := s.Repo
		r.Rests(source.LawChange, "A pilot of nine pairs names no winner.")
		r.Rests(source.LawChange, "**No run on either side delivered a wrong function whose own checks passed.**")
		return state{"no, in a small pilot", "No run on either side delivered a wrong function whose own checks passed. We compared finished work and did not count mistakes that a check caught on the way.", found}
	}
	s.Repo.Rests(source.Design, "written before any run.")
	if s.Repo.Section(source.Design, "Changes after the first run") != "None yet." {
		s.Repo.Rests(source.Design, "no changes after a first run; the site says that there was none")
	}
	s.Repo.Rests(source.Design, "We publish every pair, whichever way it goes.")
	return state{"not measured yet", "The design was published before the first run. It has not been run yet. Every pair of runs will be published, whichever way it goes.", nil}
}
