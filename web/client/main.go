//go:build js && wasm

// Command client is the portal in the browser. It takes over the page that the server sent and asks the server for every answer.
package main

import (
	"github.com/monstercameron/GoWebFrameWerks/app"

	"github.com/monstercameron/provenue/api"
	"github.com/monstercameron/provenue/web/ui"
)

func main() {
	a := ui.New(app.WithRPC(api.Registry))
	if err := a.Mount("#app"); err != nil {
		panic(err)
	}
}
