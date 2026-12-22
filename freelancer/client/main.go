//go:build js && wasm

// Command client is the page in the browser: the kernel, the calculation and the page in one WebAssembly file.
package main

import "github.com/monstercameron/provenue/freelancer/ui"

func main() {
	if err := ui.New().Mount("#app"); err != nil {
		panic(err)
	}
}
