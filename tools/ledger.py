#!/usr/bin/env python3
"""Check the ledgers in research/ledger/: every line of a section of the law has an entry that says what became of it (research/process/paragraph-ledger-task.md).

The script finds missing lines, unknown rules, inputs and conditions, wrong quotes and gaps without a case. It cannot see whether an entry is right.
"""
import json, re, sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FATES = {"formula", "input", "condition", "other", "no effect", "gap", "unclear"}

def norm(s): return " ".join(s.replace("“", '"').replace("”", '"').replace("’", "'").split())

def rules():
    """The rules of the kernel with the names of their inputs, read from the generated registry."""
    out, name = {}, None
    for line in (ROOT / "kernel/registry_gen.go").read_text().splitlines():
        if m := re.match(r'\t\tName:\s+"(\w+)",', line): name = m[1]; out[name] = set()
        elif name and (m := re.search(r'\{Name: "(\w+)", Unit:', line)): out[name].add(m[1])
    return out

def check(path, known, conditions):
    d, bad, count = json.loads(path.read_text()), [], Counter()
    text = (ROOT / "law" / d["source"]).read_text(errors="replace").splitlines()
    at = d["first"]
    if not 1 <= d["first"] <= d["last"] <= len(text): bad.append("first and last are not lines of the source")
    for r in d["rules"]:
        if r not in known: bad.append(f"no rule {r}")
    def entry(e, name):
        fate, where = e.get("fate"), e.get("where", "")
        count[fate] += 1
        if fate not in FATES: bad.append(f"{name}: unknown fate {fate!r}"); return
        rule, _, field = where.partition(".")
        if fate in ("formula", "other", "condition", "gap", "input") and rule not in known: bad.append(f"{name}: no rule {rule!r}")
        if fate == "input" and field not in known.get(rule, ()): bad.append(f"{name}: {rule} has no input {field!r}")
        if fate == "condition" and not any(norm(c).startswith(norm(e.get("note", "")).rstrip(". …")) for c in conditions.get(rule, [])) or fate == "condition" and not e.get("note"):
            bad.append(f"{name}: {rule} has no condition that starts with the note")
        if fate in ("no effect", "unclear") and len(e.get("note", "")) < 20: bad.append(f"{name}: say why")
        if fate == "gap" and not all(e.get("case", {}).get(k) not in (None, "") for k in ("facts", "rule", "args", "gives", "law", "quote")): bad.append(f"{name}: a gap needs a complete case")
    for e in d["entries"]:
        a, b = e["lines"]
        if a != at or b < a: bad.append(f"lines {a}-{b}: expected a range that starts at {at}")
        at = b + 1
        entry(e, f"lines {a}-{b}")
        q = e.get("case", {}).get("quote")
        if q and norm(q) not in norm(" ".join(text[a - 1:b])): bad.append(f"lines {a}-{b}: the quote is not in these lines")
    if at != d["last"] + 1: bad.append(f"the entries end at line {at - 1}, the section at {d['last']}")
    for e in d.get("outside", []):
        entry(e, e["cite"])
        f = ROOT / "law" / e["source"]
        if not f.is_file() or norm(e["quote"]) not in norm(f.read_text(errors="replace")): bad.append(f"{e['cite']}: quote not found in {e['source']}")
    return d, bad, count

def main():
    known, conditions = rules(), {}
    for c in json.loads((ROOT / "kernel/testdata/conditions.json").read_text()): conditions.setdefault(c["rule"], []).append(c["text"])
    problems = 0
    for path in sorted((ROOT / "research/ledger").glob("*.json")):
        d, bad, count = check(path, known, conditions)
        problems += len(bad)
        print(f"{path.name}: {d['section']}, {d['last'] - d['first'] + 1} lines, " + ", ".join(f"{n} {k}" for k, n in count.most_common()))
        for b in bad: print("  " + b)
    print(f"ledger: {problems} problems")
    return 1 if problems else 0

if __name__ == "__main__": sys.exit(main())
