#!/usr/bin/env python3
"""Write research/EVIDENCE.md: what stands behind each rule, so that the number of rules or theorems cannot hide it.

Shape of the rule, read from the printed data and not declared by its author:
  rate      one multiplication (or one division) and one rounding, perhaps with one cap or minimum: the theorem says nearly what the rule says
  table     the same, with the rate looked up in a printed table
  compound  several conditions or several steps: here a theorem can say something the rule does not show
"""
import collections, json, pathlib, re
ROOT = pathlib.Path(__file__).resolve().parent.parent


def parse(s):
    stack = [[]]
    for tok in re.findall(r"[()]|[^\s()]+", s):
        if tok == "(": stack.append([])
        elif tok == ")": x = stack.pop(); stack[-1].append(x)
        else: stack[-1].append(tok)
    return stack[0][0]


def walk(n):
    if isinstance(n, list):
        yield n
        for c in n[1:]: yield from walk(c)


def names(n):
    if isinstance(n, str): return set() if re.fullmatch(r"-?\d+", n) else {n}
    return set() if n[0] == "cst" else set().union(*[names(c) for c in n[1:]] or [set()])


def shape(tree, inputs):
    conds, ops, calls = set(), collections.Counter(), 0
    for n in walk(tree):
        if n[0] == "if==" and isinstance(n[1], str) and isinstance(n[2], str): conds.add(("table", n[1]))
        elif n[0].startswith("if"): conds.add((n[0], frozenset(names(n[1]) | names(n[2]))))
        elif n[0] == "call": calls += n[1] not in ("HalfUp", "CeilDiv"); ops["round"] += n[1] in ("HalfUp", "CeilDiv")
        elif n[0] not in ("cst", "let"): ops[n[0]] += 1
    tables = {c for c in conds if c[0] == "table"}
    # sums of constants inside table rows are not steps of the calculation
    steps = ops["*"] + ops["/"] + (0 if tables else ops["+"] + ops["-"])
    if conds - tables or calls or len(tables) > 1 or steps > 2 + 0 * inputs or ops["max"] + ops["min"] > 1: return "compound"
    return "table" if tables else "rate"


def main():
    explain = json.loads((ROOT / "explain/explain.json").read_text())
    outside = json.loads((ROOT / "bench/compare/rules.json").read_text())
    f = ROOT / "bench/hard20/result.json"
    second = json.loads(f.read_text()) if f.exists() else {}
    uses = collections.Counter(t["name"] for r in explain.values() for t in r["theorems"])
    rows, count = [], collections.defaultdict(collections.Counter)
    for line in (ROOT / "kernel/testdata/rules.sexp").read_text().splitlines():
        name, kind, ins, body = line.split("|", 3)
        if kind != "rule": continue
        s = shape(parse(body), len(ins.split(",")))
        own = [t for t in explain[name]["theorems"] if uses[t["name"]] <= 3]
        c = count[s]
        c["rules"] += 1; c["own"] += bool(own); c["outside"] += name in outside; c["second"] += name in second
        c["neither"] += name not in outside and name not in second
        rows.append(f"| `{name}` | {s} | {len(own)} | {outside.get(name, 0):,} | {second.get(name, '')} |")
    order = ["compound", "table", "rate"]
    total = sum(count.values(), collections.Counter())
    cell = lambda c: f"{c['rules']} | {c['own']} | {c['outside']} | {c['second']} | {c['neither']}"
    md = ["<!-- Written by tools/evidence.py. Do not edit. -->", "# What stands behind each rule", "",
          "Not all proved rules are equally well supported. A theorem always gives three things: the printed code computes the rule for every accepted input, nothing overflows, and the rounding is exactly as stated. "
          "Whether it says more depends on the shape of the rule. For **rate** and **table** rules it says little more than the rule itself, and the evidence that the rule is the law is the quote, one worked amount and, where there are any, outside results. "
          "For **compound** rules a theorem can state something the formula does not show, such as an edge, a bound or an equality with another document.", "",
          "| Shape | Rules | with a theorem about this rule or at most two others | reached by outside cases | second specification from the law | none of the last two |", "|---|---:|---:|---:|---:|---:|"]
    md += [f"| {s} | {cell(count[s])} |" for s in order] + [f"| **All** | {cell(total)} |", "",
           "The shape is read from the printed rule by a script (`tools/evidence.py`). \"Second specification\" means a program written from the law by an agent of another provider that saw our list of inputs, but neither the rule nor our research (`bench/hard20/`).", "",
           "| Rule | Shape | Own theorems | Outside cases | Second specification |", "|---|---|---:|---:|---|"] + rows
    (ROOT / "research/EVIDENCE.md").write_text("\n".join(md) + "\n")
    print("\n".join(md[6:13]))


main()
