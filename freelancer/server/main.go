// Command server renders the page. Only the build uses it: `fw export` starts it once to write index.html. The finished page has no server.
package main

import (
	"log"
	"net/http"
	"os"
	"time"

	"github.com/monstercameron/GoWebFrameWerks/app"

	"github.com/monstercameron/provenue/freelancer/ui"
)

func main() {
	addr := os.Getenv("ADDR")
	if addr == "" {
		addr = "127.0.0.1:8091"
	}
	srv := &http.Server{Addr: addr, Handler: ui.New().Handler(app.WithAssets(os.DirFS("freelancer/build"))), ReadHeaderTimeout: 5 * time.Second}
	log.Fatal(srv.ListenAndServe())
}
