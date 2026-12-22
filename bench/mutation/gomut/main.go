// Command gomut puts one small fault at a time into a conventionally written package and runs that package's own tests.
//
// usage: go run ./bench/mutation/gomut -pkg teama [-o results.json]
//
// The faults are the same kinds that bench/mutation/lean.py puts into the proved rules. A mutant the tests accept is then run against the
// unchanged package on many inputs (bench/differential -fingerprint) to tell a missed fault from a harmless change. The source files on disk are never
// changed; the go command reads the mutant through an overlay.
//
// stronga and strongb are copies of teama and teamb with other tests. bench/differential knows only the originals, so a fault in a copy is probed by
// putting the same text into the original through the overlay. gomut stops if a copy is not the same as its original.
package main

import (
	"bytes"
	"encoding/json"
	"flag"
	"fmt"
	"go/ast"
	"go/parser"
	"go/token"
	"math/rand/v2"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"sync"
	"time"
)

type mutant struct {
	File    string `json:"file"`
	Line    int    `json:"line"`
	Func    string `json:"rule"`
	Op      string `json:"op"`
	From    string `json:"from"`
	To      string `json:"to"`
	Outcome string `json:"outcome"` // invalid, tests, survived, same, timeout
	Changed bool   `json:"changed"` // some probe gives another answer
	// Groups are the parts of the shared suite (bench/control/strongtest) that failed; empty for the other packages.
	Groups []string `json:"groups,omitempty"`
	a, b   int
}

// group matches the first level of subtests of TestStrong in the output of go test.
var group = regexp.MustCompile(`(?m)^    --- FAIL: TestStrong/(\w+) `)

func swap(op token.Token) (string, string) {
	switch op {
	case token.ADD:
		return "-", "plus/minus"
	case token.SUB:
		return "+", "plus/minus"
	case token.LEQ:
		return "<", "boundary by one"
	case token.LSS:
		return "<=", "boundary by one"
	case token.GEQ:
		return ">", "boundary by one"
	case token.GTR:
		return ">=", "boundary by one"
	case token.EQL:
		return "!=", "branches swapped"
	case token.NEQ:
		return "==", "branches swapped"
	}
	return "", ""
}

func collect(path string, r *rand.Rand) ([]byte, []mutant) {
	src, err := os.ReadFile(path)
	if err != nil {
		panic(err)
	}
	fset := token.NewFileSet()
	f, err := parser.ParseFile(fset, path, src, parser.SkipObjectResolution)
	if err != nil {
		panic(err)
	}
	var consts []string
	for _, d := range f.Decls {
		if g, ok := d.(*ast.GenDecl); ok && g.Tok == token.CONST {
			for _, s := range g.Specs {
				for _, n := range s.(*ast.ValueSpec).Names {
					consts = append(consts, n.Name)
				}
			}
		}
	}
	var out []mutant
	put := func(n ast.Node, where, op, to string) {
		p := fset.Position(n.Pos())
		a, b := p.Offset, fset.Position(n.End()).Offset
		out = append(out, mutant{File: filepath.Base(path), Line: p.Line, Func: where, Op: op, From: string(src[a:b]), To: to, a: a, b: b})
	}
	at := func(pos token.Pos, old, where, op, to string) {
		p := fset.Position(pos)
		out = append(out, mutant{File: filepath.Base(path), Line: p.Line, Func: where, Op: op, From: old, To: to, a: p.Offset, b: p.Offset + len(old)})
	}
	for _, d := range f.Decls {
		where, inFunc := "constants", false
		var vars []string
		if fd, ok := d.(*ast.FuncDecl); ok {
			where, inFunc = fd.Name.Name, true
			for _, p := range fd.Type.Params.List {
				if id, ok := p.Type.(*ast.Ident); ok && id.Name == "int64" {
					for _, n := range p.Names {
						vars = append(vars, n.Name)
					}
				}
			}
			d = &ast.FuncDecl{Name: fd.Name, Type: &ast.FuncType{Params: &ast.FieldList{}}, Body: fd.Body}
		} else if d.(*ast.GenDecl).Tok == token.IMPORT {
			continue
		}
		ast.Inspect(d, func(n ast.Node) bool {
			switch n := n.(type) {
			case *ast.KeyValueExpr:
				return true
			case *ast.BinaryExpr:
				if to, op := swap(n.Op); to != "" {
					at(n.OpPos, n.Op.String(), where, op, to)
				}
			case *ast.BasicLit:
				if n.Kind != token.INT {
					return true
				}
				v, err := strconv.ParseInt(n.Value, 0, 64)
				if err != nil {
					return true
				}
				op := "number off by one"
				if !inFunc {
					op = "legal constant changed"
				}
				put(n, where, op, strconv.FormatInt(v+1, 10))
			case *ast.Ident:
				var pool []string
				op := ""
				switch {
				case n.Name == "min":
					put(n, where, "min/max", "max")
				case n.Name == "max":
					put(n, where, "min/max", "min")
				case n.Name == "mulDivHalfUp" && inFunc:
					put(n, where, "wrong rounding", "func(a, b, d int64) int64 { return (a*b + d - 1) / d }")
				case n.Name == "divHalfUp" && inFunc:
					put(n, where, "wrong rounding", "divCeil")
				case n.Name == "divCeil" && inFunc:
					put(n, where, "wrong rounding", "divHalfUp")
				case inFunc && slices.Contains(consts, n.Name):
					pool, op = consts, "wrong constant"
				case inFunc && slices.Contains(vars, n.Name):
					pool, op = vars, "wrong variable"
				}
				others := slices.DeleteFunc(slices.Clone(pool), func(s string) bool { return s == n.Name })
				if len(others) > 0 {
					put(n, where, op, others[r.IntN(len(others))])
				}
			}
			return true
		})
	}
	return src, out
}

func run(dir string, d time.Duration, args ...string) (string, bool, bool) {
	c := exec.Command("timeout", append([]string{fmt.Sprint(d.Seconds())}, args...)...)
	c.Dir = dir
	var b bytes.Buffer
	c.Stdout, c.Stderr = &b, &b
	err := c.Run()
	late := c.ProcessState != nil && c.ProcessState.ExitCode() == 124
	return b.String(), err == nil, late
}

func main() {
	pkg := flag.String("pkg", "teama", "control package")
	outFile := flag.String("o", "", "result file (default bench/mutation/<pkg>.json)")
	jobs := flag.Int("j", 6, "parallel mutants")
	flag.Parse()
	root, _ := os.Getwd()
	dir := filepath.Join(root, "bench/control", *pkg)
	twin := strings.Replace(*pkg, "strong", "team", 1) // the package that bench/differential runs
	asTwin := func(s string) string { return strings.ReplaceAll(s, *pkg, twin) }
	files, _ := filepath.Glob(filepath.Join(dir, "*.go"))
	r := rand.New(rand.NewPCG(1, 2))
	src := map[string][]byte{}
	var muts []mutant
	for _, f := range files {
		if strings.HasSuffix(f, "_test.go") {
			continue
		}
		s, m := collect(f, r)
		if orig, err := os.ReadFile(filepath.Join(root, "bench/control", twin, filepath.Base(f))); err != nil || asTwin(string(s)) != string(orig) {
			panic(f + " is not a copy of the file in " + twin)
		}
		src[filepath.Base(f)] = s
		muts = append(muts, m...)
	}
	probe := func(extra ...string) (string, bool, bool) {
		return run(root, time.Minute, slices.Concat([]string{"go", "run"}, extra, []string{"./bench/differential", "-fingerprint", twin, "-n", "100000"})...)
	}
	base, ok, _ := probe()
	if !ok {
		panic(base)
	}
	tmp, _ := os.MkdirTemp("", "gomut")
	defer os.RemoveAll(tmp)
	sem := make(chan bool, *jobs)
	var wg sync.WaitGroup
	for i := range muts {
		wg.Add(1)
		sem <- true
		go func() {
			defer func() { <-sem; wg.Done() }()
			m := &muts[i]
			s := src[m.File]
			text := string(s[:m.a]) + m.To + string(s[m.b:])
			file, over := filepath.Join(tmp, fmt.Sprint(i, ".go")), filepath.Join(tmp, fmt.Sprint(i, ".json"))
			os.WriteFile(file, []byte(text), 0o644)
			js, _ := json.Marshal(map[string]map[string]string{"Replace": {filepath.Join(dir, m.File): file}})
			os.WriteFile(over, js, 0o644)
			probeOver := over
			if twin != *pkg {
				file, probeOver = filepath.Join(tmp, fmt.Sprint(i, "t.go")), filepath.Join(tmp, fmt.Sprint(i, "t.json"))
				os.WriteFile(file, []byte(asTwin(text)), 0o644)
				js, _ = json.Marshal(map[string]map[string]string{"Replace": {filepath.Join(root, "bench/control", twin, m.File): file}})
				os.WriteFile(probeOver, js, 0o644)
			}
			if _, ok, _ := run(root, time.Minute, "go", "build", "-overlay", over, "./bench/control/"+*pkg); !ok {
				m.Outcome = "invalid"
				return
			}
			out, pass, late := run(root, 30*time.Second, "go", "test", "-count=1", "-vet=off", "-overlay", over, "./bench/control/"+*pkg)
			got, ok, _ := probe("-overlay", probeOver)
			m.Changed = !ok || got != base
			for _, f := range group.FindAllStringSubmatch(out, -1) {
				m.Groups = append(m.Groups, f[1])
			}
			switch {
			case late:
				m.Outcome = "timeout"
			case !pass:
				m.Outcome = "tests"
			case m.Changed:
				m.Outcome = "survived"
			default:
				m.Outcome = "same"
			}
		}()
	}
	wg.Wait()
	tally := map[string]int{}
	for _, m := range muts {
		tally[m.Outcome]++
		if m.Outcome == "survived" {
			fmt.Printf("SURVIVED %s:%d %s: %s: %s -> %s\n", m.File, m.Line, m.Func, m.Op, m.From, m.To)
		}
	}
	fmt.Println(*pkg, len(muts), tally)
	js, _ := json.MarshalIndent(muts, "", " ")
	if *outFile == "" {
		*outFile = "bench/mutation/" + *pkg + ".json"
	}
	os.WriteFile(*outFile, append(js, '\n'), 0o644)
}
