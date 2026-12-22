package main

import (
	"context"
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestHandler(t *testing.T) {
	handler, shutdown, err := newHandler(slog.New(slog.NewTextHandler(io.Discard, nil)))
	if err != nil {
		t.Fatal(err)
	}
	defer func() {
		if err := shutdown(context.Background()); err != nil {
			t.Error(err)
		}
	}()
	for _, c := range []struct {
		path, cookie, want string
		status             int
	}{
		{"/healthz", "", "", http.StatusNoContent},
		{"/readyz", "", "", http.StatusNoContent},
		{"/paycheck", "", "The employee receives $1,690.85", http.StatusOK},
		{"/paycheck", "provenue-mode=dark", `data-theme="dark"`, http.StatusOK},
		{"/paycheck", "provenue-mode=light", `data-theme="light"`, http.StatusOK},
		{"/nowhere", "", "Page not found", http.StatusNotFound},
	} {
		r := httptest.NewRequest("GET", c.path, nil)
		if c.cookie != "" {
			r.Header.Set("Cookie", c.cookie)
		}
		w := httptest.NewRecorder()
		handler.ServeHTTP(w, r)
		if w.Code != c.status || !strings.Contains(w.Body.String(), c.want) {
			t.Errorf("%s with cookie %q: status %d, want %d and a body with %q", c.path, c.cookie, w.Code, c.status, c.want)
		}
	}
}
