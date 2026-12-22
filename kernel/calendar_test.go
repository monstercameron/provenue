package kernel

import (
	"os"
	"strconv"
	"strings"
	"testing"
	"time"
)

// TestDueDates compares the table with the lines that Lean wrote separately, and checks every date with the calendar of Go's own library.
func TestDueDates(t *testing.T) {
	data, err := os.ReadFile("testdata/calendar.txt")
	if err != nil {
		t.Fatal(err)
	}
	lines := strings.Split(strings.TrimSpace(string(data)), "\n")
	if len(lines) != len(DueDates) {
		t.Fatalf("%d dates in the test data, %d in the table", len(lines), len(DueDates))
	}
	for i, d := range DueDates {
		applies := []string{"always"}
		if len(d.Rules) != 0 {
			applies = append([]string{"rules"}, d.Rules...)
			for _, r := range d.Rules {
				if _, ok := Lookup(r); !ok {
					t.Errorf("%s names the unknown rule %s", d.Form, r)
				}
			}
		} else if d.Input != "" {
			applies = []string{"input", d.Input}
			for _, v := range d.Values {
				applies = append(applies, strconv.FormatInt(v, 10))
			}
		}
		if got := strings.Join([]string{d.Form, d.What, d.Government, d.LawDay, d.Due, d.PayBy, strings.Join(applies, " "), d.Law}, "|"); got != lines[i] {
			t.Errorf("printed %s\nproved  %s", got, lines[i])
		}
		law, due, pay := day(t, d.LawDay), day(t, d.Due), day(t, d.PayBy)
		if d.MovedBy == "" {
			if law != due || d.Note == "" {
				t.Errorf("%s: %s moved to %s without a passage, or without a note", d.Form, d.LawDay, d.Due)
			}
			continue
		}
		// Holidays are checked in Lean against the lists of the IRS and Florida. Here only the weekends are looked at, with a calendar that shares no code.
		if w := due.Weekday(); w == time.Saturday || w == time.Sunday || due.Before(law) || due.Sub(law) > 3*24*time.Hour || pay.After(due) || pay.Weekday() == time.Saturday || pay.Weekday() == time.Sunday {
			t.Errorf("%s: the law says %s, due %s (%v), pay by %s", d.Form, d.LawDay, d.Due, w, d.PayBy)
		}
	}
}

func day(t *testing.T, s string) time.Time {
	t.Helper()
	d, err := time.Parse(time.DateOnly, s)
	if err != nil {
		t.Fatal(err)
	}
	return d
}

// TestPrintedDeadlines compares the last days for electronic payments with Florida's Form DR-659 (R. 01/26), typed from the printed table.
func TestPrintedDeadlines(t *testing.T) {
	for form, want := range map[string][]string{
		"Form DR-15":    {"2026-02-19", "2026-03-19", "2026-04-17", "2026-05-19", "2026-06-18", "2026-07-17", "2026-08-19", "2026-09-18", "2026-10-19", "2026-11-19", "2026-12-18"},
		"Form RT-6":     {"2026-04-29", "2026-07-30", "2026-10-30"},
		"Form F-1120ES": {"2026-05-29", "2026-06-29", "2026-09-29", "2026-12-30"},
	} {
		var got []string
		for _, d := range DueDates {
			if d.Form == form && d.PayBy < "2027" {
				got = append(got, d.PayBy)
			}
		}
		if strings.Join(got, " ") != strings.Join(want, " ") {
			t.Errorf("%s: pay by %v, Florida prints %v", form, got, want)
		}
	}
}
