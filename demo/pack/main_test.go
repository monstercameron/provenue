package main

import (
	"strings"
	"testing"
)

const exported = `<html><head><link href="/_fw/a.css"></head><body><div id="app"></div><div class="fw-boot"></div>` +
	`<script src="/_fw/b.js"></script><script src="/_fw/c.js"></script></body></html>`

func TestRelative(t *testing.T) {
	got, err := relative(exported)
	if err != nil {
		t.Fatal(err)
	}
	if strings.Contains(got, `"/_fw/`) || strings.Count(got, `"./_fw/`) != 3 {
		t.Errorf("an address still starts at the root of the domain: %s", got)
	}
	if app, script, boot := strings.Index(got, `id="app"`), strings.Index(got, early), strings.Index(got, "fw-boot"); !(app < script && script < boot) {
		t.Errorf("the colour script must stand between the page and the loading bar: %d %d %d", app, script, boot)
	}
}

func TestRelativeRefusesAnotherForm(t *testing.T) {
	for name, page := range map[string]string{
		"empty":            "",
		"no assets":        strings.ReplaceAll(exported, "/_fw/", "/x/"),
		"two bodies":       exported + "</body>",
		"no loading bar":   strings.Replace(exported, "fw-boot", "other", 1),
		"already relative": strings.ReplaceAll(exported, `"/_fw/`, `"./_fw/`),
	} {
		if _, err := relative(page); err == nil {
			t.Errorf("%s: accepted", name)
		}
	}
}
