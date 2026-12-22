#!/usr/bin/env python3
"""Choose 20 hard rules for independent specification, by a fixed recipe and not by hand.

Hardness: operations in the rule (at most 25), plus two for each different condition and each input. A printed table counts as two conditions, however many rows it has. Rules that the outside comparison already uses are left
out, and only the hardest rule of each research record can be chosen. Quotas: 10 federal, 6 Florida, 4 Miami-Dade. Writes TASK.json, which names inputs and law but not the formula."""
import collections, json, pathlib, re
ROOT = pathlib.Path(__file__).resolve().parents[2]
used = set(re.findall(r'"([A-Z]\w+)"', (ROOT / "bench/compare/adapt.go").read_text()))
reg = {}
for b in re.split(r"\n\t\{\n", (ROOT / "kernel/registry_gen.go").read_text())[1:]:
    f = lambda k: (re.search(rf'\b{k}:\s*("(?:[^"\\]|\\.)*")', b) or [0, '""'])[1]
    ins = [dict(name=json.loads(m[1]), unit=json.loads(m[2]), min=int(m[3].replace("_", "")), max=int(m[4].replace("_", "")), meaning=json.loads(m[5]))
           for m in re.finditer(r'\{Name: ("[^"]*"), Unit: ("(?:[^"\\]|\\.)*"), Min: (-?[\d_]+), Max: (-?[\d_]+), Doc: ("(?:[^"\\]|\\.)*")\}', b)]
    r = dict(name=json.loads(f("Name")), title=json.loads(f("Title")), government=json.loads(f("Jurisdiction")), result_unit=json.loads(f("Unit")), law=json.loads(f("Law")),
             records=re.findall(r'"([^"]+)"', (re.search(r"Records: \[\]string\{(.*?)\}", b) or [0, ""])[1]), inputs=ins)
    reg[r["name"]] = r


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


def names(n):  # variables in a condition, without constants
    if isinstance(n, str): return set() if re.fullmatch(r"-?\d+", n) else {n}
    return set() if n[0] == "cst" else set().union(*[names(c) for c in n[1:]] or [set()])


score = {}
for line in (ROOT / "kernel/testdata/rules.sexp").read_text().splitlines():
    name, kind, _, body = line.split("|", 3)
    if name not in reg or name in used: continue
    tree = parse(body)
    conds, ops = collections.Counter(), 0
    for node in walk(tree):
        if node[0].startswith("if"): conds[node[0], frozenset(names(node[1]) | names(node[2]))] += 1
        elif node[0] not in ("cst", "let"): ops += 1
    # a printed table is one variable compared again and again: at most two conditions
    score[name] = min(ops, 25) + 2 * sum(min(k, 2) for k in conds.values()) + 2 * len(reg[name]["inputs"])
quota, seen, chosen = {"federal": 10, "florida": 6, "miami-dade": 4}, set(), []
for n in sorted(score, key=lambda n: (-score[n], n)):
    r = reg[n]
    if quota.get(r["government"], 0) and not seen & set(r["records"]):
        quota[r["government"]] -= 1; seen |= set(r["records"]); chosen.append(n); print(score[n], r["government"], n, "|", r["title"])
(ROOT / "bench/hard20/TASK.json").write_text(json.dumps([reg[n] for n in chosen], indent=1, ensure_ascii=False) + "\n")
