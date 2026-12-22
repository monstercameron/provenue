package linkcheck

import "testing"

func TestCheck(t *testing.T) {
	page := func(body string) map[string][]byte {
		return map[string][]byte{"index.html": []byte(`<p id="top">` + body), "how/index.html": []byte(`<h2 id="steps">`), "a.css": nil}
	}
	for name, c := range map[string]struct {
		body string
		bad  int
	}{
		"good":             {`<a href="/p/">a</a><a href="/p/how/">b</a><a href="/p/how/#steps">c</a><a href="#top">d</a><link href="/p/a.css"><a href="https://example.com">e</a>`, 0},
		"missing page":     {`<a href="/p/why/">a</a>`, 1},
		"missing place":    {`<a href="/p/how/#stairs">a</a>`, 1},
		"outside the base": {`<a href="/how/">a</a>`, 1},
		"relative":         {`<a href="how/">a</a>`, 1},
		"other server":     {`<img src="https://example.com/a.png">`, 1},
		"id twice":         {`<b id="top">`, 1},
	} {
		t.Run(name, func(t *testing.T) {
			if got := Check(page(c.body), "/p/", ""); len(got) != c.bad {
				t.Errorf("got %v, want %d problems", got, c.bad)
			}
		})
	}
}
