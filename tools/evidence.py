#!/usr/bin/env python3
"""Write research/EVIDENCE.md: what stands behind each rule, so that the number of rules or theorems cannot hide it.

Shape of the rule, read from the printed data and not declared by its author:
  rate      one multiplication (or one division) and one rounding, perhaps with one cap or minimum: the theorem says nearly what the rule says
  table     the same, with the rate looked up in a printed table
  compound  several conditions or several steps: here a theorem can say something the rule does not show

The five marks are those of proofs/PROCESS.md. "Answer fixed" and "independently specified" come from explain/status.json, which Lean writes (proofs/Status.lean) after it has checked
the theorems; "official results" from bench/compare/official.json. Nobody types a mark in by hand.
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


def leads():
    """The differences between the blind fact lists and our rules that no answer file settles yet: rule -> [possible wrong results, other gaps]. Rules without a list are absent."""
    folder = ROOT / "research/facts/compare"
    answered = {(a["id"], a["what"]) for f in sorted(folder.glob("answers-*.json")) for a in json.loads(f.read_text())}
    out = {}
    for f in sorted(folder.glob("[0-9]*.json")):
        for r in json.loads(f.read_text()):
            left = [o["kind"] for o in r["open"] if (r["id"], o["what"]) not in answered]
            out[r["id"]] = [left.count("W"), len(left) - left.count("W")]
    return out


def marks(name, status, official):
    """The cells for: Go matches, fixed, independently specified, official results, professionally reviewed. The first word of each is counted."""
    s = status[name]
    link = lambda t: f"[`{t['theorem'].split('.')[-1]}`](../{t['file']})"
    fixed = "yes, " + link(s["fixedBy"] or s["agreesWith"]) if s["fixed"] else "**no**"
    a = s["agreesWith"]
    second = "no" if not a else f"yes, {link(a)}, {a['author']}" if not a["switchedOff"] else f"partly, {link(a)}, {len(a['switchedOff'])} exceptions left out"
    o = official.get(name)
    printed = "no" if not o or not o["agree"] else f"yes, {o['agree']:,}" + (" (only in sums with other rules)" if not o["alone"] else "")
    if o and o["differ"]: printed += f", **{o['differ']} differs**"
    return ["yes", fixed, second, printed, "no"]


MARKS = ["Go matches the rule", "Answer fixed", "Independently specified", "Checked against official results", "Professionally reviewed"]


def main():
    read = lambda p: json.loads((ROOT / p).read_text())
    explain, outside, official, status = read("explain/explain.json"), read("bench/compare/rules.json"), read("bench/compare/official.json"), read("explain/status.json")
    f = ROOT / "bench/hard20/result.json"
    second = json.loads(f.read_text()) if f.exists() else {}
    open_leads = leads()
    uses = collections.Counter(t["name"] for r in explain.values() for t in r["theorems"])
    rules = [line.split("|", 3) for line in (ROOT / "kernel/testdata/rules.sexp").read_text().splitlines()]
    rules = [r for r in rules if r[1] == "rule"]
    if {r[0] for r in rules} != set(status): raise SystemExit("explain/status.json is about other rules than kernel/testdata/rules.sexp; run: make agreement")
    rows, count, have, partly = [], collections.defaultdict(collections.Counter), collections.defaultdict(collections.Counter), []
    for name, _, ins, body in rules:
        s = shape(parse(body), len(ins.split(",")))
        own = [t for t in explain[name]["theorems"] if uses[t["name"]] <= 3]
        c = count[s]
        c["rules"] += 1; c["own"] += bool(own); c["outside"] += name in outside; c["second"] += name in second
        c["neither"] += name not in outside and name not in second
        cells = marks(name, status, official)
        for m, cell in zip(MARKS, cells): have[m][s] += cell.startswith("yes")
        if cells[2].startswith("partly"): partly.append(name)
        w, gaps = open_leads.get(name, (None, None))
        left = "no list" if w is None else (f"**{w} wrong**, " if w else "") + f"{gaps} gaps" if w or gaps else "none"
        rows.append("| " + " | ".join([f"`{name}`", s, *cells, left, str(len(own)), f"{outside.get(name, 0):,}", second.get(name, "")]) + " |")
    order = ["compound", "table", "rate"]
    total = sum(count.values(), collections.Counter())
    cell = lambda c: f"{c['rules']} | {c['own']} | {c['outside']} | {c['second']} | {c['neither']}"
    wrong = [n for n, (w, _) in open_leads.items() if w]
    wrong_fixed = [n for n in wrong if status.get(n, {}).get("fixed")]
    md = ["<!-- Written by tools/evidence.py. Do not edit. -->", "# What stands behind each rule", "",
          "Not all proved rules are equally well supported. A theorem always gives three things: the printed code computes the rule for every accepted input, nothing overflows, and the rounding is exactly as stated. "
          "Whether it says more depends on the shape of the rule. For **rate** and **table** rules it says little more than the rule itself, and the evidence that the rule is the law is the quote, one worked amount and, where there are any, outside results. "
          "For **compound** rules a theorem can state something the formula does not show, such as an edge, a bound or an equality with another document.", "",
          "| Shape | Rules | with a theorem about this rule or at most two others | reached by outside cases | second specification from the law | none of the last two |", "|---|---:|---:|---:|---:|---:|"]
    md += [f"| {s} | {cell(count[s])} |" for s in order] + [f"| **All** | {cell(total)} |", "",
           "The shape is read from the printed rule by a script (`tools/evidence.py`). \"Second specification\" means a program written from the law by an agent of another provider that saw our list of inputs, but neither the rule nor our research (`bench/hard20/`). "
           "Because of the inputs these twenty do not count as \"independently specified\" below.", "",
           "## The five marks", "",
           "They are defined in [PROCESS.md](../proofs/PROCESS.md). They are separate facts and not a ladder, and none of them means that a rule is the law.", "",
           "| Mark | compound | table | rate | All rules |", "|---|---:|---:|---:|---:|"]
    md += [f"| {m} | " + " | ".join(str(have[m][s]) for s in order) + f" | {sum(have[m].values())} of {total['rules']} |" for m in MARKS]
    md += ["",
           "- **Go matches the rule**: `make verify` checks it for every rule.",
           "- **Answer fixed**: a theorem in `proofs/Agreement/` says that the rule equals a second definition for every accepted input, and Lean checks that this definition does not reach the rule or its constants. The definitions were written by the agent that had read the rules. "
           "So the mark finds a wrong step in a calculation; it does not find a fact that the rule forgot to ask for or a passage that was misread. A rule for which somebody else found such a misreading loses the mark (`proofs/Agreement/Open.lean`).",
           f"- **Independently specified**: the second definition comes from an author who saw only the law, and it leaves out none of the exceptions that this author found. {len(partly)} more: "
           + (", ".join(f"`{n}`" for n in partly) + ". The agreement is proved only with exceptions switched off; `explain/status.json` lists them." if partly else "none."),
           "- **Checked against official results**: cells of the printed IRS wage bracket tables and worked examples of the authorities (`bench/external/`), collected by an agent that had not seen the rules. The number is how many printed amounts agree; one amount can be enough for the mark. "
           "The IRS percentage method tables and the open-source calculators do not count here, because the rule was written from the first and the second are not official.",
           "- **Professionally reviewed**: nobody yet.", "",
           f"**Known doubts.** Blind lists of facts exist for {len(open_leads)} rules. For {len(wrong)} of them the comparison says that some taxpayer may get a wrong amount and no repair is recorded yet; {len(wrong_fixed)} of these {len(wrong)} have the mark \"answer fixed\". "
           "The column \"open leads\" counts them for each rule. They were written quickly and some may be mistaken.", "",
           "**Not fixed:**", ""]
    md += [f"- `{n}`: {s['open']}" for n, s in status.items() if not s["fixed"]] or ["- none"]
    md += ["", "| Rule | Shape | " + " | ".join(MARKS) + " | Open leads | Own theorems | Outside cases | Second specification with our inputs |", "|---|---|" + "---|" * 6 + "---:|---:|---|"] + rows
    (ROOT / "research/EVIDENCE.md").write_text("\n".join(md) + "\n")
    print("\n".join(md[6:13] + [""] + md[md.index("## The five marks") + 4:][:7]))


main()
