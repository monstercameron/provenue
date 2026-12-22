#!/usr/bin/env python3
"""Score one delivered package on the frozen points.

usage: python3 score.py DELIVERY POINTS/<task> [--old]     prints JSON. --old scores against the 2026 answers.
DELIVERY is a Go module with the package taxes. The Go tool is taken from $GO."""
import json, os, pathlib, re, shutil, subprocess, sys, tempfile

delivery, points = pathlib.Path(sys.argv[1]).resolve(), pathlib.Path(sys.argv[2]).resolve()
old = "--old" in sys.argv
go = os.environ.get("GO", "go")
HERE = pathlib.Path(__file__).parent
functions = {n: a.count(",") + 1 for n, a in re.findall(r"^func (\w+)\((.*?) int64\) int64", (HERE.parent / "SPEC.md").read_text(), re.M)}
assert len(functions) == 18, len(functions)

MAIN = """package main

import (
	"bufio"
	"encoding/json"
	"fmt"
	"os"
	"strconv"
	"strings"

	"%s/taxes"
)

var functions = map[string]func(x []int64) int64{
%s}

func call(f func([]int64) int64, x []int64) (v int64, ok bool) {
	defer func() { ok = recover() == nil }()
	return f(x), true
}

func main() {
	file, err := os.Open(os.Args[2])
	if err != nil {
		panic(err)
	}
	f, column := functions[os.Args[1]], 0
	if os.Args[3] == "old" {
		column = 2
	}
	out := struct {
		Points, Disputed, Wrong, Crashed int
		Largest                         int64
		Examples                        [][]string
	}{}
	for in := bufio.NewScanner(file); in.Scan(); {
		args, answers, _ := strings.Cut(in.Text(), " | ")
		var x []int64
		for _, s := range strings.Fields(args) {
			n, _ := strconv.ParseInt(s, 10, 64)
			x = append(x, n)
		}
		a := strings.Fields(answers)
		out.Points++
		if a[column] != a[column+1] {
			out.Disputed++
			continue
		}
		want, _ := strconv.ParseInt(a[column], 10, 64)
		got, ok := call(f, x)
		if ok && got == want {
			continue
		}
		out.Wrong++
		if !ok {
			out.Crashed++
		} else if d := max(got-want, want-got); d > out.Largest {
			out.Largest = d
		}
		if len(out.Examples) < 5 {
			out.Examples = append(out.Examples, []string{args, "got " + strconv.FormatInt(got, 10), "want " + a[column]})
		}
	}
	b, _ := json.Marshal(out)
	fmt.Println(string(b))
}
"""

module = re.search(r"^module (\S+)", (delivery / "go.mod").read_text(), re.M)[1]
result = {"built": False, "functions": {}}
with tempfile.TemporaryDirectory() as tmp:
    tmp = pathlib.Path(tmp)
    calls = "".join(f'\t"{n}": func(x []int64) int64 {{ return taxes.{n}({", ".join(f"x[{i}]" for i in range(k))}) }},\n' for n, k in functions.items())
    (tmp / "main.go").write_text(MAIN % (module, calls))
    (tmp / "go.mod").write_text(f"module score\n\ngo 1.28\n\nrequire {module} v0.0.0\n\nreplace {module} => {delivery}\n")
    env = dict(os.environ, GOFLAGS="-mod=mod", GOPROXY="off", GOTOOLCHAIN="local")
    b = subprocess.run([go, "build", "-o", "score", "."], cwd=tmp, env=env, capture_output=True, text=True, timeout=900)
    result["built"] = b.returncode == 0
    if b.returncode:
        result["error"] = b.stderr[-2000:]
    for n in functions:
        if not result["built"]:
            result["functions"][n] = {"wrong": True, "why": "not built"}
            continue
        try:
            r = subprocess.run([tmp / "score", n, points / f"{n}.txt", "old" if old else "new"], capture_output=True, text=True, timeout=60)
            d = json.loads(r.stdout) if r.returncode == 0 else {"why": r.stderr[-500:]}
        except subprocess.TimeoutExpired:
            d = {"why": "time limit"}
        d["wrong"] = "why" in d or d["Wrong"] > 0
        result["functions"][n] = d
result["wrong_functions"] = sorted(n for n, d in result["functions"].items() if d["wrong"])
print(json.dumps(result, indent=1))
