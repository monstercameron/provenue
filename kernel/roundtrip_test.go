package kernel

import (
	"bufio"
	"fmt"
	"go/ast"
	"go/parser"
	"go/token"
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
	"testing"
)

// TestRoundTrip parses the generated Go with Go's own parser, rebuilds each rule's expression tree from the source text and
// compares it with the tree that was proved. It is the check on the one piece of trusted code between proof and source: the printer.
func TestRoundTrip(t *testing.T) {
	src := loadGenerated(t)
	f, err := os.Open("testdata/rules.sexp")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	sc.Buffer(nil, 1<<24)
	seen := map[string]bool{}
	for sc.Scan() {
		parts := strings.SplitN(sc.Text(), "|", 4)
		name, kind, params, want := parts[0], parts[1], parts[2], parts[3]
		inner := strings.ToLower(name[:1]) + name[1:]
		fn := src.funcs[inner]
		if fn == nil {
			t.Errorf("%s: no Go function %s", name, inner)
			continue
		}
		seen[inner] = true
		got, err := src.body(fn.Body.List, nil)
		if err != nil {
			t.Errorf("%s: %v", name, err)
			continue
		}
		if got != want {
			t.Errorf("%s: Go source differs from the proved rule\n go: %s\nlean: %s", name, got, want)
		}
		if exported := src.funcs[name]; exported != nil {
			seen[name] = true
			if err := checkGuard(exported, name, inner, params); err != nil {
				t.Errorf("%s: %v", name, err)
			}
		} else if kind != "helper" {
			t.Errorf("%s: no exported function", name)
		}
	}
	if err := sc.Err(); err != nil {
		t.Fatal(err)
	}
	for n := range src.funcs {
		if !seen[n] {
			t.Errorf("generated function %s has no proved rule", n)
		}
	}
}

type source struct {
	funcs  map[string]*ast.FuncDecl
	consts map[string]string
	// plans holds the Run method of each plan, by the name of its receiver type; structs holds the generated types.
	plans   map[string]*ast.FuncDecl
	structs map[string]*ast.StructType
}

func loadGenerated(t *testing.T) *source {
	t.Helper()
	s := &source{funcs: map[string]*ast.FuncDecl{}, consts: map[string]string{}, plans: map[string]*ast.FuncDecl{}, structs: map[string]*ast.StructType{}}
	files, _ := filepath.Glob("*_gen.go")
	for _, file := range files {
		f, err := parser.ParseFile(token.NewFileSet(), file, nil, 0)
		if err != nil {
			t.Fatal(err)
		}
		for _, d := range f.Decls {
			switch d := d.(type) {
			case *ast.FuncDecl:
				if d.Recv != nil {
					s.plans[d.Recv.List[0].Type.(*ast.Ident).Name] = d // checked by TestPlanRoundTrip
					continue
				}
				s.funcs[d.Name.Name] = d
			case *ast.GenDecl:
				if d.Tok == token.TYPE {
					ts := d.Specs[0].(*ast.TypeSpec)
					s.structs[ts.Name.Name] = ts.Type.(*ast.StructType)
				}
				if d.Tok != token.CONST {
					continue
				}
				for _, sp := range d.Specs {
					v := sp.(*ast.ValueSpec)
					n, err := intLit(v.Values[0])
					if err != nil {
						t.Fatalf("constant %s: %v", v.Names[0].Name, err)
					}
					s.consts[v.Names[0].Name] = n
				}
			}
		}
	}
	return s
}

// body rebuilds a statement list. rest is what follows an if statement without else.
func (s *source) body(list []ast.Stmt, dst *string) (string, error) {
	if len(list) == 0 {
		return "", fmt.Errorf("control reaches the end without a value")
	}
	switch st := list[0].(type) {
	case *ast.ReturnStmt:
		if dst != nil || len(st.Results) != 1 || len(list) != 1 {
			return "", fmt.Errorf("unexpected return")
		}
		return s.expr(st.Results[0])
	case *ast.AssignStmt:
		if len(st.Lhs) != 1 || len(st.Rhs) != 1 {
			return "", fmt.Errorf("multiple assignment")
		}
		name := st.Lhs[0].(*ast.Ident).Name
		v, err := s.expr(st.Rhs[0])
		if err != nil {
			return "", err
		}
		if st.Tok == token.ASSIGN {
			if dst == nil || name != *dst || len(list) != 1 {
				return "", fmt.Errorf("unexpected assignment to %s", name)
			}
			return v, nil
		}
		b, err := s.body(list[1:], dst)
		return fmt.Sprintf("(let %s %s %s)", name, v, b), err
	case *ast.DeclStmt:
		// var x int64, then exactly the statements that assign x: one if, optionally preceded by lets, or one loop that adds to x.
		name := st.Decl.(*ast.GenDecl).Specs[0].(*ast.ValueSpec).Names[0].Name
		if len(list) > 1 {
			if loop, ok := list[1].(*ast.RangeStmt); ok {
				v, err := s.loop(loop, name)
				if err != nil {
					return "", err
				}
				b, err := s.body(list[2:], dst)
				return fmt.Sprintf("(let %s %s %s)", name, v, b), err
			}
		}
		end := 1
		for end < len(list) {
			if _, ok := list[end].(*ast.IfStmt); ok {
				break
			}
			end++
		}
		if end == len(list) {
			return "", fmt.Errorf("var %s is never assigned", name)
		}
		v, err := s.body(list[1:end+1], &name)
		if err != nil {
			return "", err
		}
		b, err := s.body(list[end+1:], dst)
		return fmt.Sprintf("(let %s %s %s)", name, v, b), err
	case *ast.IfStmt:
		c, ok := st.Cond.(*ast.BinaryExpr)
		if !ok || st.Init != nil {
			return "", fmt.Errorf("unexpected condition")
		}
		op := map[token.Token]string{token.LEQ: "if<=", token.EQL: "if=="}[c.Op]
		if op == "" {
			return "", fmt.Errorf("unexpected comparison %s", c.Op)
		}
		x, err := s.expr(c.X)
		if err != nil {
			return "", err
		}
		y, err := s.expr(c.Y)
		if err != nil {
			return "", err
		}
		a, err := s.body(st.Body.List, dst)
		if err != nil {
			return "", err
		}
		rest := list[1:]
		if dst != nil {
			els, ok := st.Else.(*ast.BlockStmt)
			if !ok || len(rest) != 0 {
				return "", fmt.Errorf("assignment without else")
			}
			rest = els.List
		} else if st.Else != nil {
			return "", fmt.Errorf("unexpected else")
		}
		b, err := s.body(rest, dst)
		return fmt.Sprintf("(%s %s %s %s %s)", op, x, y, a, b), err
	}
	return "", fmt.Errorf("unexpected statement %T", list[0])
}

// loop rebuilds "for i := range n { ...; x += e }", the only loop of the generated code, as a sum. Inside it only new names may be assigned.
func (s *source) loop(st *ast.RangeStmt, dst string) (string, error) {
	if st.Tok != token.DEFINE || st.Value != nil || len(st.Body.List) == 0 {
		return "", fmt.Errorf("unexpected loop")
	}
	n, err := s.expr(st.X)
	if err != nil {
		return "", err
	}
	index := st.Key.(*ast.Ident).Name
	list := slices.Clone(st.Body.List)
	last, ok := list[len(list)-1].(*ast.AssignStmt)
	if !ok || last.Tok != token.ADD_ASSIGN || last.Lhs[0].(*ast.Ident).Name != dst || len(last.Rhs) != 1 {
		return "", fmt.Errorf("the loop does not end by adding to %s", dst)
	}
	list[len(list)-1] = &ast.ReturnStmt{Results: last.Rhs}
	b, err := s.body(list, nil)
	return fmt.Sprintf("(sum %s %s %s)", index, n, b), err
}

func intLit(e ast.Expr) (string, error) {
	neg := ""
	if u, ok := e.(*ast.UnaryExpr); ok && u.Op == token.SUB {
		neg, e = "-", u.X
	}
	l, ok := e.(*ast.BasicLit)
	if !ok || l.Kind != token.INT {
		return "", fmt.Errorf("not an integer literal")
	}
	n, err := strconv.ParseInt(neg+strings.ReplaceAll(l.Value, "_", ""), 10, 64)
	return strconv.FormatInt(n, 10), err
}

func (s *source) expr(e ast.Expr) (string, error) {
	switch e := e.(type) {
	case *ast.ParenExpr:
		return s.expr(e.X)
	case *ast.BasicLit, *ast.UnaryExpr:
		return intLit(e)
	case *ast.Ident:
		if v, ok := s.consts[e.Name]; ok {
			return fmt.Sprintf("(cst %s %s)", e.Name, v), nil
		}
		return e.Name, nil
	case *ast.BinaryExpr:
		a, err := s.expr(e.X)
		if err != nil {
			return "", err
		}
		b, err := s.expr(e.Y)
		return fmt.Sprintf("(%s %s %s)", e.Op, a, b), err
	case *ast.CallExpr:
		name := e.Fun.(*ast.Ident).Name
		head := name
		if name != "min" && name != "max" {
			head = "call " + strings.ToUpper(name[:1]) + name[1:]
		}
		for _, a := range e.Args {
			x, err := s.expr(a)
			if err != nil {
				return "", err
			}
			head += " " + x
		}
		return "(" + head + ")", nil
	}
	return "", fmt.Errorf("unexpected expression %T", e)
}

// checkGuard confirms that the exported wrapper rejects exactly the inputs outside the proved range, then calls the proved body.
func checkGuard(fn *ast.FuncDecl, name, inner, params string) error {
	var ps []string
	if params != "" {
		ps = strings.Split(params, ",")
	}
	if len(fn.Body.List) != len(ps)+1 {
		return fmt.Errorf("wrapper has %d statements, want %d", len(fn.Body.List), len(ps)+1)
	}
	var args []string
	for i, p := range ps {
		x := strings.Split(p, ":")
		args = append(args, x[0])
		c, ok := fn.Body.List[i].(*ast.IfStmt)
		if !ok {
			return fmt.Errorf("statement %d is not a range check", i)
		}
		or, ok := c.Cond.(*ast.BinaryExpr)
		if !ok || or.Op != token.LOR {
			return fmt.Errorf("bad range check for %s", x[0])
		}
		for _, side := range []struct {
			e   ast.Expr
			op  token.Token
			lit string
		}{{or.X, token.LSS, x[1]}, {or.Y, token.GTR, x[2]}} {
			b, ok := side.e.(*ast.BinaryExpr)
			if !ok || b.Op != side.op || b.X.(*ast.Ident).Name != x[0] {
				return fmt.Errorf("bad range check for %s", x[0])
			}
			if got, err := intLit(b.Y); err != nil || got != side.lit {
				return fmt.Errorf("range check for %s uses %s, want %s", x[0], got, side.lit)
			}
		}
		if _, ok := c.Body.List[0].(*ast.ReturnStmt); !ok || len(c.Body.List) != 1 {
			return fmt.Errorf("range check for %s does not return", x[0])
		}
	}
	ret, ok := fn.Body.List[len(ps)].(*ast.ReturnStmt)
	if !ok || len(ret.Results) != 2 {
		return fmt.Errorf("wrapper does not end in a return")
	}
	call, ok := ret.Results[0].(*ast.CallExpr)
	if !ok || call.Fun.(*ast.Ident).Name != inner || len(call.Args) != len(args) {
		return fmt.Errorf("wrapper does not return %s(...)", inner)
	}
	for i, a := range call.Args {
		if id, ok := a.(*ast.Ident); !ok || id.Name != args[i] {
			return fmt.Errorf("argument %d is not %s", i, args[i])
		}
	}
	return nil
}
