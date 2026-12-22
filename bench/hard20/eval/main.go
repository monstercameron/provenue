// Command eval reads lines "RuleName arg arg ..." and prints the kernel's answer for each, or "error".
package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"

	"github.com/monstercameron/provenue/kernel"
)

func main() {
	in, out := bufio.NewScanner(os.Stdin), bufio.NewWriter(os.Stdout)
	defer out.Flush()
	for in.Scan() {
		f := strings.Fields(in.Text())
		r, ok := kernel.Lookup(f[0])
		if !ok {
			panic("no rule " + f[0])
		}
		args := make([]int64, len(f)-1)
		for i, s := range f[1:] {
			v, err := strconv.ParseInt(s, 10, 64)
			if err != nil {
				panic(err)
			}
			args[i] = v
		}
		if v, err := r.Eval(args...); err != nil {
			fmt.Fprintln(out, "error")
		} else {
			fmt.Fprintln(out, v)
		}
	}
	if err := in.Err(); err != nil {
		panic(err)
	}
}
