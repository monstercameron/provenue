// Command provenue serves the tax portal: the pages, the browser program and the typed procedures behind them, from one binary.
package main

import (
	"context"
	"errors"
	"flag"
	"log/slog"
	"net"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/monstercameron/GoWebFrameWerks/app"
	"github.com/monstercameron/GoWebFrameWidgets/widgets"

	"github.com/monstercameron/provenue/server"
	"github.com/monstercameron/provenue/web"
	"github.com/monstercameron/provenue/web/ui"
)

// drain is how long requests may take to finish after the process is asked to stop.
const drain = 15 * time.Second

func main() {
	addr := flag.String("addr", "127.0.0.1:8080", "address to listen on")
	flag.Parse()
	logger := slog.New(slog.NewTextHandler(os.Stderr, nil))
	if err := run(*addr, logger); err != nil {
		logger.Error("stopped", "error", err)
		os.Exit(1)
	}
}

func run(addr string, logger *slog.Logger) error {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	handler, shutdown, err := newHandler(logger)
	if err != nil {
		return err
	}
	srv := &http.Server{
		Handler:           handler,
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       15 * time.Second,
		WriteTimeout:      60 * time.Second,
		IdleTimeout:       90 * time.Second,
		MaxHeaderBytes:    1 << 20,
	}
	ln, err := net.Listen("tcp", addr)
	if err != nil {
		return err
	}
	logger.Info("the portal is ready", "url", "http://"+ln.Addr().String())
	failed := make(chan error, 1)
	go func() { failed <- srv.Serve(ln) }()
	select {
	case err := <-failed:
		return err
	case <-ctx.Done():
	}
	// A second signal ends the process at once.
	stop()
	logger.Info("stopping")
	late, cancel := context.WithTimeout(context.Background(), drain)
	defer cancel()
	return errors.Join(shutdown(late), srv.Shutdown(late))
}

// newHandler puts the procedures, the health checks and the pages behind one handler. shutdown stops the procedures.
func newHandler(logger *slog.Logger) (handler http.Handler, shutdown func(context.Context) error, err error) {
	s, err := server.New(logger)
	if err != nil {
		return nil, nil, err
	}
	files, built := web.Assets()
	if !built {
		logger.Warn("the browser program is not built, so the forms will not work; see web/README.md")
	}
	opts := []app.HandlerOption{app.WithLogger(logger)}
	if built {
		opts = append(opts, app.WithAssets(files))
	}
	mux := http.NewServeMux()
	server.Routes(mux, s)
	mux.Handle("/", colourMode(ui.New(s.SSROptions()...).Handler(opts...)))
	return s.Wrap(mux), s.Shutdown, nil
}

// colourMode sends each page in the reader's choice of light or dark, taken from the cookie of the switch or else from the browser's own setting.
func colourMode(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		h := w.Header()
		h.Set("Accept-CH", "Sec-CH-Prefers-Color-Scheme")
		h.Set("Critical-CH", "Sec-CH-Prefers-Color-Scheme")
		h.Add("Vary", "Cookie")
		h.Add("Vary", "Sec-CH-Prefers-Color-Scheme")
		if mode := widgets.ModeFromRequest(r, ui.ModeCookie, ui.Modes...); mode != "" {
			r = r.WithContext(widgets.WithMode(r.Context(), mode))
		}
		next.ServeHTTP(w, r)
	})
}
