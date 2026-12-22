package kernel

import (
	"bufio"
	"errors"
	"fmt"
	"go/ast"
	"go/token"
	"os"
	"reflect"
	"strconv"
	"strings"
	"testing"
)

// planTypes lists every plan with the table of its steps. TestPlanRoundTrip fails if one is missing.
var planTypes = map[string]struct {
	plan  any
	steps []planStep
}{
	"Paycheck":         {PaycheckPlan{}, paycheckSteps},
	"Sale":             {SalePlan{}, saleSteps},
	"Closing":          {ClosingPlan{}, closingSteps},
	"PropertyBill":     {PropertyBillPlan{}, propertyBillSteps},
	"EstimatedTax":     {EstimatedTaxPlan{}, estimatedTaxSteps},
	"PayrollYear":      {PayrollYearPlan{}, payrollYearSteps},
	"BusinessYear":     {BusinessYearPlan{}, businessYearSteps},
	"FreelancerReturn": {FreelancerReturnPlan{}, freelancerReturnSteps},
}

// TestPlanRoundTrip parses the Run method of every plan, rebuilds the text of the plan from the Go source and compares it line by line with the text
// printed from Lean. It is to the plans what TestRoundTrip is to the rules.
func TestPlanRoundTrip(t *testing.T) {
	src := loadGenerated(t)
	data, err := os.ReadFile("testdata/plans.sexp")
	if err != nil {
		t.Fatal(err)
	}
	seen := 0
	for _, want := range strings.Split("\n"+strings.TrimSpace(string(data)), "\nplan|")[1:] {
		want = "plan|" + want
		name := strings.Split(want, "|")[1]
		run := src.plans[name+"Plan"]
		p, ok := planTypes[name]
		if run == nil || !ok {
			t.Errorf("plan %s has no Run method or is not tested", name)
			continue
		}
		seen++
		got, err := src.planText(name, run, p.steps)
		if err != nil {
			t.Errorf("%s: %v", name, err)
			continue
		}
		ws, gs := strings.Split(want, "\n"), strings.Split(strings.TrimSpace(got), "\n")
		if len(ws) != len(gs) {
			t.Errorf("%s: %d lines from the Go source, %d from Lean", name, len(gs), len(ws))
			continue
		}
		for i := range ws {
			if ws[i] != gs[i] {
				t.Errorf("%s: Go source differs from the proved plan\n go: %s\nlean: %s", name, gs[i], ws[i])
			}
		}
	}
	if seen != len(src.plans) || seen != len(planTypes) {
		t.Errorf("%d plans compared, %d generated, %d listed in the test", seen, len(src.plans), len(planTypes))
	}
}

// planText rebuilds the text of one plan. Every statement of the method must be accounted for.
func (s *source) planText(name string, fn *ast.FuncDecl, table []planStep) (string, error) {
	r := &planReader{s: s, name: name, list: fn.Body.List}
	inputs, err := r.inputs("input", "p")
	if err != nil {
		return "", err
	}
	for l := range strings.Lines(inputs) {
		// The name for "not stated" must be the last value of the input.
		f := strings.Split(strings.TrimSpace(l), "|")
		if v, ok := s.consts[name+strings.ToUpper(f[1][:1])+f[1][1:]+"NotStated"]; ok && v != f[3] {
			return "", fmt.Errorf("%s: %s means not stated, but the last value is %s", f[1], v, f[3])
		}
	}
	all := r.names
	var rows, sums, rowsName string
	if d, ok := r.list[0].(*ast.DeclStmt); ok {
		var totals []string
		for _, n := range d.Decl.(*ast.GenDecl).Specs[0].(*ast.ValueSpec).Names {
			totals = append(totals, n.Name)
		}
		loop, ok := r.list[1].(*ast.RangeStmt)
		if !ok || loop.Key.(*ast.Ident).Name != "_" || loop.Value.(*ast.Ident).Name != "r" {
			return "", fmt.Errorf("the totals are not followed by the loop over the rows")
		}
		x := loop.X.(*ast.SelectorExpr)
		if x.X.(*ast.Ident).Name != "p" {
			return "", fmt.Errorf("the loop is not over an input")
		}
		rowsName = x.Sel.Name
		in := &planReader{s: s, name: name, list: loop.Body.List}
		if rows, err = in.inputs("row", "r"); err != nil {
			return "", err
		}
		if sums, err = in.sums(totals); err != nil {
			return "", err
		}
		all = append(all, totals...)
		r.list = r.list[2:]
	}
	if got := s.source(r.list[0]); got != "a := Answer{plan: "+strings.ToLower(name[:1])+name[1:]+"Steps}" {
		return "", fmt.Errorf("unexpected statement %s", got)
	}
	r.list = r.list[1:]
	fields, values, err := s.results(name, r.list[len(r.list)-2:])
	if err != nil {
		return "", err
	}
	r.list = r.list[:len(r.list)-2]
	var steps strings.Builder
	for k, info := range table {
		line, err := r.step(k, info, fields)
		if err != nil {
			return "", fmt.Errorf("step %d, %s: %v", k, info.ID, err)
		}
		all = append(all, info.ID)
		steps.WriteString(line)
	}
	if len(r.list) != 0 {
		return "", fmt.Errorf("%d statements after the last step", len(r.list))
	}
	if strings.Join(all, ", ") != values {
		return "", fmt.Errorf("Values lists %s, want %s", values, strings.Join(all, ", "))
	}
	return fmt.Sprintf("plan|%s|%s\n", name, rowsName) + inputs + rows + sums + steps.String(), nil
}

// source writes a statement of the few forms that need an exact match back as text.
func (s *source) source(st ast.Stmt) string {
	as, ok := st.(*ast.AssignStmt)
	if !ok || len(as.Lhs) != 1 || len(as.Rhs) != 1 {
		return fmt.Sprintf("%T", st)
	}
	c, ok := as.Rhs[0].(*ast.CompositeLit)
	if !ok || len(c.Elts) != 1 {
		return fmt.Sprintf("%T", as.Rhs[0])
	}
	kv, ok := c.Elts[0].(*ast.KeyValueExpr)
	if !ok {
		return "composite"
	}
	return fmt.Sprintf("%s %s %s{%s: %s}", as.Lhs[0], as.Tok, c.Type, kv.Key, kv.Value)
}

// results reads "a.Values = []int64{...}" and "return &NameAnswer{a, x, ...}, nil". It gives the field of the answer that each value fills.
func (s *source) results(name string, list []ast.Stmt) (map[string]string, string, error) {
	as, ok := list[0].(*ast.AssignStmt)
	if !ok || len(as.Lhs) != 1 || fmt.Sprint(as.Lhs[0]) != "&{a Values}" || as.Tok != token.ASSIGN {
		return nil, "", fmt.Errorf("the values are not recorded")
	}
	var values []string
	for _, e := range as.Rhs[0].(*ast.CompositeLit).Elts {
		values = append(values, e.(*ast.Ident).Name)
	}
	ret, ok := list[1].(*ast.ReturnStmt)
	if !ok || len(ret.Results) != 2 || fmt.Sprint(ret.Results[1]) != "nil" {
		return nil, "", fmt.Errorf("unexpected end")
	}
	u, ok := ret.Results[0].(*ast.UnaryExpr)
	if !ok || u.Op != token.AND {
		return nil, "", fmt.Errorf("unexpected result")
	}
	lit := u.X.(*ast.CompositeLit)
	typ := s.structs[name+"Answer"]
	if fmt.Sprint(lit.Type) != name+"Answer" || typ == nil || len(lit.Elts) != len(typ.Fields.List) || fmt.Sprint(lit.Elts[0]) != "a" || typ.Fields.List[0].Names != nil {
		return nil, "", fmt.Errorf("the result does not match its type")
	}
	fields := map[string]string{}
	for i, f := range typ.Fields.List[1:] {
		if len(f.Names) != 1 {
			return nil, "", fmt.Errorf("several names in one field")
		}
		fields[lit.Elts[i+1].(*ast.Ident).Name] = f.Names[0].Name
	}
	return fields, strings.Join(values, ", "), nil
}

type planReader struct {
	s     *source
	name  string
	list  []ast.Stmt
	names []string
}

// inputs reads "x := p.X" for each field and then one range check for each, in the same order.
func (r *planReader) inputs(kind, from string) (string, error) {
	for len(r.list) > 0 {
		as, ok := r.list[0].(*ast.AssignStmt)
		if !ok || as.Tok != token.DEFINE {
			break
		}
		sel, ok := as.Rhs[0].(*ast.SelectorExpr)
		if !ok {
			break
		}
		n := as.Lhs[0].(*ast.Ident).Name
		if sel.X.(*ast.Ident).Name != from || sel.Sel.Name != strings.ToUpper(n[:1])+n[1:] {
			return "", fmt.Errorf("%s is read from %s.%s", n, sel.X, sel.Sel)
		}
		r.names = append(r.names, n)
		r.list = r.list[1:]
	}
	out := ""
	for _, n := range r.names {
		lo, hi, err := r.guard(r.list[0], n)
		if err != nil {
			return "", err
		}
		out += fmt.Sprintf("%s|%s|%s|%s\n", kind, n, lo, hi)
		r.list = r.list[1:]
	}
	return out, nil
}

// refusal checks "return nil, &RangeError{plan, name, name, lo, hi}".
func (r *planReader) refusal(st ast.Stmt, n string) (lo, hi string, err error) {
	ret, ok := st.(*ast.ReturnStmt)
	if !ok || len(ret.Results) != 2 || fmt.Sprint(ret.Results[0]) != "nil" {
		return "", "", fmt.Errorf("the check of %s does not return an error", n)
	}
	lit := ret.Results[1].(*ast.UnaryExpr).X.(*ast.CompositeLit)
	if fmt.Sprint(lit.Type) != "RangeError" || len(lit.Elts) != 5 || lit.Elts[0].(*ast.BasicLit).Value != strconv.Quote(r.name) ||
		lit.Elts[1].(*ast.BasicLit).Value != strconv.Quote(n) || lit.Elts[2].(*ast.Ident).Name != n {
		return "", "", fmt.Errorf("the check of %s reports something else", n)
	}
	if lo, err = intLit(lit.Elts[3]); err != nil {
		return "", "", err
	}
	hi, err = intLit(lit.Elts[4])
	return lo, hi, err
}

// guard reads "if n < lo || n > hi { return nil, &RangeError{...} }".
func (r *planReader) guard(st ast.Stmt, n string) (lo, hi string, err error) {
	f, ok := st.(*ast.IfStmt)
	if !ok || f.Init != nil || f.Else != nil || len(f.Body.List) != 1 {
		return "", "", fmt.Errorf("no range check for %s", n)
	}
	lo, hi, err = r.refusal(f.Body.List[0], n)
	if err != nil {
		return "", "", err
	}
	c, err := r.s.cond(f.Cond)
	if want := fmt.Sprintf("%s < %s || %s > %s", n, lo, n, hi); err != nil || c != want {
		return "", "", fmt.Errorf("the check of %s tests %q, want %q", n, c, want)
	}
	return lo, hi, nil
}

// atMost reads "if n > hi { return nil, &RangeError{..., 0, hi} }".
func (r *planReader) atMost(n string) (string, error) {
	f, ok := r.list[0].(*ast.IfStmt)
	if !ok || f.Init != nil || f.Else != nil || len(f.Body.List) != 1 {
		return "", fmt.Errorf("no limit for %s", n)
	}
	_, hi, err := r.refusal(f.Body.List[0], n)
	if err != nil {
		return "", err
	}
	if c, err := r.s.cond(f.Cond); err != nil || c != n+" > "+hi {
		return "", fmt.Errorf("the limit of %s tests %q", n, c)
	}
	r.list = r.list[1:]
	return hi, nil
}

// cond writes a condition back as text.
func (s *source) cond(e ast.Expr) (string, error) {
	b, ok := e.(*ast.BinaryExpr)
	if !ok {
		return "", fmt.Errorf("unexpected condition %T", e)
	}
	side := s.cond
	if b.Op != token.LAND && b.Op != token.LOR {
		side = s.expr
	}
	x, err := side(b.X)
	if err != nil {
		return "", err
	}
	y, err := side(b.Y)
	return fmt.Sprintf("%s %s %s", x, b.Op, y), err
}

// declared reads "var n int64 = e" or "var n int64" and gives e or nil.
func declared(st ast.Stmt, n string) (ast.Expr, error) {
	d, ok := st.(*ast.DeclStmt)
	if !ok {
		return nil, fmt.Errorf("%s is not declared", n)
	}
	v := d.Decl.(*ast.GenDecl).Specs[0].(*ast.ValueSpec)
	if len(v.Names) != 1 || v.Names[0].Name != n || fmt.Sprint(v.Type) != "int64" || len(v.Values) > 1 {
		return nil, fmt.Errorf("unexpected declaration of %s", v.Names[0].Name)
	}
	if len(v.Values) == 0 {
		return nil, nil
	}
	return v.Values[0], nil
}

func (r *planReader) sums(totals []string) (string, error) {
	out := ""
	for _, n := range totals {
		one := n + "Each"
		e, err := declared(r.list[0], one)
		if err != nil || e == nil {
			return "", fmt.Errorf("%s: %v", one, err)
		}
		each, err := r.s.expr(e)
		if err != nil {
			return "", err
		}
		r.list = r.list[1:]
		limit, err := r.atMost(one)
		if err != nil {
			return "", err
		}
		as, ok := r.list[0].(*ast.AssignStmt)
		if !ok || as.Tok != token.ADD_ASSIGN || as.Lhs[0].(*ast.Ident).Name != n {
			return "", fmt.Errorf("nothing is added to %s", n)
		}
		mul, ok := as.Rhs[0].(*ast.BinaryExpr)
		if !ok || mul.Op != token.MUL || fmt.Sprint(mul.Y) != one {
			return "", fmt.Errorf("%s does not grow by a multiple of %s", n, one)
		}
		count, err := r.s.expr(mul.X)
		if err != nil {
			return "", err
		}
		r.list = r.list[1:]
		hi, err := r.atMost(n)
		if err != nil {
			return "", err
		}
		out += fmt.Sprintf("sum|%s|%s|%s|%s|%s\n", n, count, each, limit, hi)
	}
	if len(r.list) != 0 {
		return "", fmt.Errorf("%d statements after the last total", len(r.list))
	}
	return out, nil
}

// step reads one step and writes its line.
func (r *planReader) step(k int, info planStep, fields map[string]string) (string, error) {
	e, err := declared(r.list[0], info.ID)
	if err != nil {
		return "", err
	}
	conds := ""
	block := &planReader{s: r.s, name: r.name}
	if e != nil {
		// The step always applies: its check and its line, if any, follow in the same list.
		r.list = r.list[1:]
		n := 0
		for n < len(r.list) {
			if _, ok := r.list[n].(*ast.DeclStmt); ok {
				break
			}
			n++
		}
		block.list, r.list = r.list[:n], r.list[n:]
	} else {
		f, ok := r.list[1].(*ast.IfStmt)
		if !ok || f.Init != nil || f.Else != nil {
			return "", fmt.Errorf("no condition")
		}
		if conds, err = r.s.cond(f.Cond); err != nil {
			return "", err
		}
		as, ok := f.Body.List[0].(*ast.AssignStmt)
		if !ok || as.Tok != token.ASSIGN || as.Lhs[0].(*ast.Ident).Name != info.ID {
			return "", fmt.Errorf("the value is not set")
		}
		e, block.list = as.Rhs[0], f.Body.List[1:]
		r.list = r.list[2:]
	}
	val, err := r.s.expr(e)
	if err != nil {
		return "", err
	}
	guard, base := "", ""
	if len(block.list) > 0 {
		if _, ok := block.list[0].(*ast.IfStmt); ok {
			lo, hi, err := r.guard(block.list[0], info.ID)
			if err != nil {
				return "", err
			}
			guard = lo + ":" + hi
			block.list = block.list[1:]
		}
	}
	method := map[string]string{"tax": "tax", "taxIfDue": "tax", "income": "income", "incomeIfAny": "income", "result": "income", "assumption": "assume"}[info.Shown]
	if method != "" {
		if len(block.list) == 0 {
			return "", fmt.Errorf("the line is not shown")
		}
		call := block.list[0].(*ast.ExprStmt).X.(*ast.CallExpr)
		block.list = block.list[1:]
		var args []string
		for _, a := range call.Args {
			x, err := r.s.expr(a)
			if err != nil {
				return "", err
			}
			args = append(args, x)
		}
		if fmt.Sprint(call.Fun) != "&{a "+method+"}" || args[0] != strconv.Itoa(k) || method != "assume" && args[1] != info.ID {
			return "", fmt.Errorf("the line shows something else")
		}
		if method == "tax" {
			base = args[2]
			// The arguments shown to the reader must be the arguments of the call.
			if c, ok := e.(*ast.CallExpr); ok {
				if want := "(call " + info.Rule + strings.Join(append([]string{""}, args[3:]...), " ") + ")"; val != want || len(c.Args) != len(args)-3 {
					return "", fmt.Errorf("shows the call %s, but makes the call %s", want, val)
				}
			} else if len(args) != 3 {
				return "", fmt.Errorf("shows arguments without a call")
			}
		}
	}
	if len(block.list) != 0 {
		return "", fmt.Errorf("%d unexpected statements", len(block.list))
	}
	line := []string{"step", info.ID, conds, val, guard, base, fields[info.ID]}
	v := reflect.ValueOf(info)
	for _, f := range []string{"Shown", "Label", "Government", "PaidBy", "Form", "Due", "Note", "Period", "Rule", "Settles", "PeriodLaw"} {
		if x := v.FieldByName(f).String(); x != "" {
			line = append(line, f+"="+x)
		}
	}
	if info.Estimate {
		line = append(line, "Estimate=true")
	}
	return strings.Join(line, "|") + "\n", nil
}

// TestPlanVectors runs the compiled plans on inputs whose answers were computed inside Lean, and compares every value: inputs, totals over the rows and
// steps. Inputs that the proved plan refuses must be refused with a RangeError.
func TestPlanVectors(t *testing.T) {
	f, err := os.Open("testdata/plan_vectors.txt")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	numbers := func(s string) []int64 {
		var out []int64
		for _, w := range strings.Fields(s) {
			n, err := strconv.ParseInt(w, 10, 64)
			if err != nil {
				t.Fatal(err)
			}
			out = append(out, n)
		}
		return out
	}
	set := func(v reflect.Value, xs []int64) {
		for i, x := range xs {
			v.Field(i).SetInt(x)
		}
	}
	accepted, refused := 0, 0
	sc := bufio.NewScanner(f)
	sc.Buffer(nil, 1<<20)
	for sc.Scan() {
		parts := strings.Split(sc.Text(), "|")
		v := reflect.New(reflect.TypeOf(planTypes[parts[0]].plan)).Elem()
		in := numbers(parts[1])
		set(v, in)
		if parts[2] != "" {
			rows := v.Field(len(in))
			for _, r := range strings.Split(parts[2], ";") {
				row := reflect.New(rows.Type().Elem()).Elem()
				set(row, numbers(r))
				rows.Set(reflect.Append(rows, row))
			}
		}
		res := v.MethodByName("Run").Call(nil)
		err, _ := res[1].Interface().(error)
		if parts[3] == "refused" {
			refused++
			if e := (*RangeError)(nil); !errors.As(err, &e) {
				t.Errorf("%s: got %v, want a RangeError", sc.Text(), err)
			}
			continue
		}
		accepted++
		if err != nil {
			t.Errorf("%s: %v", sc.Text(), err)
			continue
		}
		if got, want := res[0].Elem().FieldByName("Values").Interface().([]int64), numbers(parts[3]); !reflect.DeepEqual(got, want) {
			t.Errorf("%s: got %v", sc.Text(), got)
		}
	}
	if err := sc.Err(); err != nil {
		t.Fatal(err)
	}
	if accepted < 1000 || refused < 100 {
		t.Errorf("%d accepted and %d refused inputs are too few", accepted, refused)
	}
	t.Logf("%d accepted, %d refused", accepted, refused)
}

// TestPlaces compares the lookup with the list printed from Lean, and checks that it never falls back to a default.
func TestPlaces(t *testing.T) {
	data, err := os.ReadFile("testdata/places.txt")
	if err != nil {
		t.Fatal(err)
	}
	lines := strings.Split(strings.TrimSpace(string(data)), "\n")
	if len(lines) != len(placeTable) {
		t.Fatalf("%d labels in the test data, %d in the table", len(lines), len(placeTable))
	}
	for _, l := range lines {
		p := strings.Split(l, "|")
		zone, err := PlaceZone(p[0])
		if err != nil || strconv.FormatInt(zone, 10) != p[1] {
			t.Errorf("PlaceZone(%q) = %d, %v; want %s", p[0], zone, err, p[1])
		}
		row, err := PlaceChartRow(p[0])
		if (err != nil) != (p[2] == "-1") || err == nil && strconv.FormatInt(row, 10) != p[2] {
			t.Errorf("PlaceChartRow(%q) = %d, %v; want %s", p[0], row, err, p[2])
		}
	}
	for _, l := range []string{"", "Miami-Dade", "Atlantis", "miami beach", "Miami Beach "} {
		if _, err := PlaceZone(l); err == nil {
			t.Errorf("PlaceZone(%q) should be an error", l)
		}
		if _, err := PlaceChartRow(l); err == nil {
			t.Errorf("PlaceChartRow(%q) should be an error", l)
		}
	}
}
