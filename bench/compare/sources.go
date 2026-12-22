package main

import (
	"bufio"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"regexp"
	"slices"
	"strconv"
	"strings"
)

var (
	archiveLocator = regexp.MustCompile(`\bof law/(\S+)$`)
	archiveSuffix  = regexp.MustCompile(`(?:\.raw)?\.(?:txt|pdf|html?)$`)
)

const withholdingDocument = "federal/pubs/p15t-2026"

func document(path string) string {
	return archiveSuffix.ReplaceAllString(path, "")
}

func caseDocuments(c *testCase) []string {
	switch c.dir {
	case "irs-p15t-percentage", "irs-p15t-wage-bracket":
		return []string{withholdingDocument}
	case "official-examples":
		match := archiveLocator.FindStringSubmatch(c.Locator)
		if match == nil {
			panic("official case without an archive locator: " + c.ID)
		}
		doc := document(match[1])
		docs := []string{doc}
		// These publications work withholding examples by reading the tables in Pub. 15-T.
		if doc == "federal/pubs/p15-2026" && strings.Contains(fmt.Sprint(c.Inputs["method"]), "wage_bracket") {
			docs = append(docs, withholdingDocument)
		}
		return docs
	default:
		// Software and research datasets supply results of their own calculations.
		return nil
	}
}

// copiedTableRow distinguishes a copied schedule from a worked result in
// the same document. Pub. 15-T wage brackets are calculated from the schedule
// and occupy a different table from the percentages used in the rule.
func copiedTableRow(c *testCase) bool {
	switch c.dir {
	case "irs-p15t-percentage":
		return true
	case "official-examples":
		return c.Quantity == "income_tax_before_credits" &&
			slices.Contains(caseDocuments(c), "federal/pubs/rp-25-32") ||
			slices.Contains(caseDocuments(c), withholdingDocument)
	default:
		return false
	}
}

func markSources(vs []verdict) error {
	cmd := exec.Command("python3", "tools/compare_sources.py")
	cmd.Stderr = os.Stderr
	data, err := cmd.Output()
	if err != nil {
		return fmt.Errorf("read rule sources: %w", err)
	}
	var sources map[string][]string
	if err := json.Unmarshal(data, &sources); err != nil {
		return err
	}
	for i := range vs {
		v := &vs[i]
		if v.skip != "" {
			continue
		}
		docs := caseDocuments(v.c)
		for _, rule := range strings.Split(v.rule, " + ") {
			paths, ok := sources[rule]
			if !ok {
				return fmt.Errorf("no source information for rule %s", rule)
			}
			for _, path := range paths {
				for _, doc := range docs {
					v.ownSource = v.ownSource || document(path) == doc
				}
			}
		}
	}
	return nil
}

// exactRegressions compares the source rows in the checked-in report with this run.
func exactRegressions(path string, current map[string]*tally) (bool, error) {
	f, err := os.Open(path)
	if err != nil {
		return false, err
	}
	defer f.Close()
	s := bufio.NewScanner(f)
	column, rows, fell := -1, 0, false
	for s.Scan() {
		line := s.Text()
		if !strings.HasPrefix(line, "|") {
			if rows > 0 {
				break
			}
			continue
		}
		cells := strings.Split(line, "|")[1:]
		if column < 0 {
			for i, cell := range cells {
				if strings.TrimSpace(cell) == "Equal to the cent" {
					column = i
					break
				}
			}
			continue
		}
		source := strings.TrimSpace(cells[0])
		if strings.HasPrefix(source, "---") || source == "**All**" {
			continue
		}
		if column >= len(cells) {
			return false, fmt.Errorf("%s: missing exact count for %s", path, source)
		}
		before, err := strconv.Atoi(strings.TrimSpace(cells[column]))
		if err != nil {
			return false, fmt.Errorf("%s: invalid exact count for %s: %w", path, source, err)
		}
		rows++
		after := 0
		if t := current[source]; t != nil {
			after = t.exact
		}
		if after < before {
			fell = true
			fmt.Fprintf(os.Stderr, "%s: exact matches fell from %d to %d\n", source, before, after)
		}
	}
	if rows == 0 {
		return false, fmt.Errorf("%s: no source rows with exact counts", path)
	}
	return fell, s.Err()
}
