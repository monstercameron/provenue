// Package explain answers "why this number?": for each kernel rule it lists the proved theorems and the statutory constants with their quotes.
//
// The data in explain.json is collected by tools/proofnotes.py from the Lean files. This package is documentation, not computation.
package explain

// Theorem is a proved statement about a rule, in plain English.
type Theorem struct {
	Name  string `json:"name"`
	Title string `json:"title"`
	Says  string `json:"says"`
	// Why is the reason this property was chosen, and Limits what it does not establish; Limits may be empty.
	Why    string `json:"why"`
	Limits string `json:"limits,omitempty"`
	File   string `json:"file"`
}

// Constant is a number from the law, as the source prints it.
type Constant struct {
	Name   string `json:"name"`
	Shown  string `json:"shown"`
	Cite   string `json:"cite"`
	Source string `json:"source"`
	Quote  string `json:"quote"`
}

// Rule is everything known about why a kernel rule is right.
type Rule struct {
	Theorems  []Theorem  `json:"theorems"`
	Constants []Constant `json:"constants"`
}
