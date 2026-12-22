// Package ui is the Provenue tax portal: its pages, forms and result views. The same code renders on the server and runs in the browser as WebAssembly.
//
// The package computes no tax. It reads what a person types, asks the server through the procedures of package api, and shows the answer. The only
// arithmetic here is moving a decimal point when a number is typed or shown.
package ui
