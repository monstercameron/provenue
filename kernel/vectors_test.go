package kernel

import (
	"bufio"
	"os"
	"strconv"
	"strings"
	"testing"
)

// TestVectors runs the compiled kernel on inputs whose results were computed inside Lean by the specification semantics.
func TestVectors(t *testing.T) {
	f, err := os.Open("testdata/vectors.txt")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	n := 0
	sc := bufio.NewScanner(f)
	for ; sc.Scan(); n++ {
		fs := strings.Fields(sc.Text())
		r, ok := Lookup(fs[0])
		if !ok {
			t.Fatalf("unknown rule %s", fs[0])
		}
		var args []int64
		for _, a := range fs[1 : len(fs)-2] {
			x, err := strconv.ParseInt(a, 10, 64)
			if err != nil {
				t.Fatal(err)
			}
			args = append(args, x)
		}
		want, err := strconv.ParseInt(fs[len(fs)-1], 10, 64)
		if err != nil {
			t.Fatal(err)
		}
		if got, err := r.Eval(args...); err != nil || got != want {
			t.Errorf("%s = %d, %v", sc.Text(), got, err)
		}
	}
	if err := sc.Err(); err != nil {
		t.Fatal(err)
	}
	t.Logf("%d vectors", n)
}
