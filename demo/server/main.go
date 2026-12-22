// Command server renders the demo's page. Only the build uses it: `fw export` starts it once to write index.html. The finished demo has no server.
package main

import (
	"log"
	"net/http"
	"os"
	"time"

	"github.com/monstercameron/GoWebFrameWerks/app"

	"github.com/monstercameron/provenue/demo/ui"
)

func main() {
	addr := os.Getenv("ADDR")
	if addr == "" {
		addr = "127.0.0.1:8090"
	}
	srv := &http.Server{Addr: addr, Handler: ui.New().Handler(app.WithAssets(os.DirFS("demo/build"))), ReadHeaderTimeout: 5 * time.Second}
	log.Fatal(srv.ListenAndServe())
}
