//go:build js && wasm

// Command client is the demo in the browser: the kernel, the engine and the page in one WebAssembly file.
package main

import "github.com/monstercameron/provenue/demo/ui"

func main() {
	if err := ui.New().Mount("#app"); err != nil {
		panic(err)
	}
}
