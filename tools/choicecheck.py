#!/usr/bin/env python3
"""A rule or plan that hands a choice on to another rule must mean the same list of labels: number 16 is Miami in one list of places and Miami Gardens in
another. Prints every handover between different lists and fails if there is one."""
import re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
labels = {}
for r in re.split(r'\n\t\tName: ', (ROOT / "kernel/registry_gen.go").read_text())[1:]:
    labels[re.match(r'"(\w+)"', r).group(1)] = re.findall(r'\{Name: "(\w+)", Unit: "([^"]*)"', r)


def parse(s):
    stack = [[]]
    for k in re.findall(r"\(|\)|[^\s()]+", s):
        if k == "(": stack.append([])
        elif k == ")": x = stack.pop(); stack[-1].append(x)
        else: stack[-1].append(k)
    return stack[0]


count, bad = 0, []
def walk(x, me):
    global count
    if not isinstance(x, list): return
    if x and x[0] == "call" and x[1] in labels:
        own = dict(labels.get(me, []))
        for arg, (name, unit) in zip(x[2:], labels[x[1]]):
            if unit.startswith("choice:") and isinstance(arg, str) and arg in own:
                count += 1
                if own[arg] != unit: bad.append((me, arg, x[1], name, own[arg][:150], unit[:150]))
    for y in x: walk(y, me)


for line in (ROOT / "kernel/testdata/rules.sexp").read_text().splitlines():
    p = line.split("|", 3)
    if len(p) == 4: walk(parse(p[3]), p[0])
for b in bad: print(*b[:4], "\n   ", b[4], "\n   ", b[5])
print(f"choicecheck: {count} choices handed from rule to rule, {len(bad)} between different lists")
sys.exit(bool(bad))
