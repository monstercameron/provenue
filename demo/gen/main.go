// Command gen writes demo/reasons/reasons.json: the part of explain/explain.json that belongs to the rules the demo uses, with a public address for each
// quotation. Run it from the root of the repository:
//
//	go run ./demo/gen
package main

import (
	"encoding/json"
	"fmt"
	"go/ast"
	"go/parser"
	"go/token"
	"log"
	"os"
	"strconv"

	"github.com/monstercameron/provenue/demo/engine"
	"github.com/monstercameron/provenue/demo/reasons"
	"github.com/monstercameron/provenue/explain"
)

func main() {
	urls, err := addresses("web/ui/sources_gen.go")
	if err != nil {
		log.Fatal(err)
	}
	out := map[string]reasons.Rule{}
	for _, name := range engine.Rules {
		e, ok := explain.For(name)
		if !ok {
			log.Fatalf("explain.json says nothing about %s", name)
		}
		r := reasons.Rule{Theorems: e.Theorems}
		for _, c := range e.Constants {
			r.Constants = append(r.Constants, reasons.Constant{Constant: c, URL: urls[c.Source]})
		}
		out[name] = r
	}
	b, err := json.Marshal(out)
	if err != nil {
		log.Fatal(err)
	}
	if err := os.WriteFile("demo/reasons/reasons.json", append(b, '\n'), 0o644); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("%d rules, %d bytes\n", len(out), len(b))
}

// addresses reads the portal's list of public addresses. The list is not exported, so it is read from the source text.
func addresses(file string) (map[string]string, error) {
	f, err := parser.ParseFile(token.NewFileSet(), file, nil, 0)
	if err != nil {
		return nil, err
	}
	out := map[string]string{}
	ast.Inspect(f, func(n ast.Node) bool {
		if kv, ok := n.(*ast.KeyValueExpr); ok {
			k, okK := kv.Key.(*ast.BasicLit)
			v, okV := kv.Value.(*ast.BasicLit)
			if okK && okV {
				key, errK := strconv.Unquote(k.Value)
				val, errV := strconv.Unquote(v.Value)
				if errK == nil && errV == nil {
					out[key] = val
				}
			}
		}
		return true
	})
	return out, nil
}
