#!/usr/bin/env python3
"""Measure what the project cost and write devlog/EFFORT.md.

usage: tools/effort.py SESSION_DIR

SESSION_DIR holds the agents' session transcripts (*.jsonl). They are private and stay outside the repository; only counts and times are taken from them.
Everything else is read from the repository: devlog, git history and source files.
"""
import collections, datetime, glob, json, os, pathlib, re, subprocess, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
ROLES = [  # first match in the opening message wins
    (r"control (?:group|implementation)|bench/control/team(?:a\b|b\b)|SPEC\.md", "Control group (conventional code)"),
    (r"Build the web tax portal", "Web portal"),
    (r"Special\.lean", "Rules and proofs: federal special cases"), (r"Industry\.lean", "Rules and proofs: Florida industries"),
    (r"Excise\.lean", "Rules and proofs: federal excise"), (r"Penalties\.lean|Business\.lean", "Rules and proofs: federal business and penalties"),
    (r"SalesMore\.lean", "Rules and proofs: Florida"), (r"BusinessTax\.lean|MiamiDade/", "Rules and proofs: Miami-Dade"),
    (r"oracle|prior research", "Outside test cases and prior work"),
    (r"research/federal", "Research: federal"), (r"research/florida", "Research: Florida"), (r"research/miami", "Research: Miami-Dade"),
]
LAYERS = [
    ("Lean: rules, constants and theorems", ["proofs/TaxKernel/*/*.lean", "proofs/TaxKernel/Composite.lean", "proofs/TaxKernel/Families.lean", "proofs/TaxKernel/Tables.lean"]),
    ("Lean: language, soundness, printer, checks", ["proofs/*.lean", "proofs/TaxKernel/Lang.lean", "proofs/TaxKernel/Sound.lean", "proofs/TaxKernel/Rule.lean", "proofs/TaxKernel/Print.lean",
                                                    "proofs/TaxKernel/Names.lean", "proofs/TaxKernel/Library.lean", "proofs/TaxKernel/Common.lean"]),
    ("Go printed from Lean", ["kernel/*_gen.go"]), ("Go by hand: kernel support", ["kernel/*.go"]), ("Go by hand: business layer", ["tax/*.go"]),
    ("Go by hand: API and server", ["api/*.go", "server/*.go", "explain/*.go", "cmd/*/*.go"]), ("Go by hand: portal", ["web/*.go", "web/*/*.go"]),
    ("Go by hand: benchmarks", ["bench/*/*.go", "bench/*/*/*.go"]), ("Python tools", ["tools/*.py", "bench/*/*.py", "law/*.py", "bench/external/*/*.py"]),
]

def sessions(folder):
    out = []
    for f in glob.glob(os.path.join(folder, "*.jsonl")):
        use, tools, start, end, ask = {}, 0, None, None, ""
        for line in open(f):
            try: x = json.loads(line)
            except ValueError: continue
            if t := x.get("timestamp"): start, end = start or t, t
            m = x.get("message") or {}
            c = m.get("content")
            if x.get("type") == "user" and not ask: ask = c if isinstance(c, str) else " ".join(y.get("text", "") for y in c if isinstance(y, dict))
            if m.get("usage") and m.get("id"): use[m["id"]] = m["usage"]
            if isinstance(c, list): tools += sum(1 for y in c if isinstance(y, dict) and y.get("type") == "tool_use")
        if not use: continue
        total = collections.Counter()
        for u in use.values():
            for k in ("output_tokens", "cache_read_input_tokens", "cache_creation_input_tokens", "input_tokens"): total[k] += u.get(k) or 0
        role = next((r for p, r in ROLES if re.search(p, ask)), "Other") if "Act as" in ask[:400] else "Lead"
        out.append((start, end, role, len(use), tools, total))
    return sorted(out)

def clock(t): return datetime.datetime.fromisoformat(t.replace("Z", "+00:00")).astimezone()

def main():
    rows = sessions(sys.argv[1])
    md = ["<!-- Written by tools/effort.py. Do not edit. -->", "# What it cost", "",
          "All work was done by AI agents (Claude Code) directed by one person through a few short messages. Times are wall-clock. Tokens are the units in which",
          "language model use is billed; \"read again\" is earlier context sent along with each request, which is billed at a much lower rate.", "", "## Agents", "",
          "| Agent | Start | End | Minutes | Model requests | Tool calls | Tokens written | New tokens read | Tokens read again |", "|---|---|---|---:|---:|---:|---:|---:|---:|"]
    tot, spent = collections.Counter(), 0
    for s, e, role, reqs, tools, u in rows:
        mins = (clock(e) - clock(s)).total_seconds() / 60
        spent += mins
        tot.update(u); tot["reqs"] += reqs; tot["tools"] += tools
        md.append(f"| {role} | {clock(s):%H:%M} | {clock(e):%H:%M} | {mins:.0f} | {reqs} | {tools} | {u['output_tokens']:,} | {u['cache_creation_input_tokens'] + u['input_tokens']:,} | {u['cache_read_input_tokens']:,} |")
    span = (max(clock(r[1]) for r in rows) - min(clock(r[0]) for r in rows)).total_seconds() / 60
    md += [f"| **Sum** | | | {spent:.0f} | {tot['reqs']} | {tot['tools']} | {tot['output_tokens']:,} | {tot['cache_creation_input_tokens'] + tot['input_tokens']:,} | {tot['cache_read_input_tokens']:,} |", "",
           f"From first message to the last measurement: {span:.0f} minutes. Agents worked in parallel, so the sum is larger.", "", "## Size", "",
           "| Part | Files | Lines |", "|---|---:|---:|"]
    seen, size = set(), {}
    for name, globs in LAYERS:
        fs = [f for g in globs for f in sorted(ROOT.glob(g)) if f not in seen and "/bench/external/cache/" not in str(f)]
        seen |= set(fs)
        size[name] = sum(len(f.read_text().splitlines()) for f in fs)
        md.append(f"| {name} | {len(fs)} | {size[name]:,} |")
    funcs = sum(len(re.findall(r"^\t+return .*Eval|^\t\tName:", f.read_text(), re.M)) for f in [ROOT / "kernel/registry_gen.go"])
    logic = 0
    for f in ROOT.glob("kernel/*_gen.go"):
        if f.name in ("registry_gen.go",): continue
        text = f.read_text()
        logic += sum(len(m[0].splitlines()) for m in re.finditer(r"^func [a-z]\w*\(.*?^}|^const \(.*?^\)", text, re.M | re.S))
    lean = size[LAYERS[0][0]] + size[LAYERS[1][0]]
    md += ["", f"The generated Go holds {funcs} rules. Without range checks, comments and the registry it is {logic:,} lines of formulas and constants, against {lean:,} lines of Lean: "
           f"about {lean / logic:.1f} lines of Lean for each line of logic.", ""]
    log = (ROOT / "devlog/DEVLOG.md").read_text()
    kinds = collections.Counter(re.findall(r"^### \d+ · [\d-]+ [\d:]+ · (\w+) · ", log, re.M))
    md += ["## Devlog", "", "| Entry type | Entries |", "|---|---:|"] + [f"| {k} | {n} |" for k, n in kinds.most_common()]
    md += ["", "### Every problem, in order", ""] + [f"- {t[:5]}: {title}" for t, title in re.findall(r"^### \d+ · [\d-]+ ([\d:]+) · PROBLEM · (.*)$", log, re.M)]
    commits = subprocess.run(["git", "log", "--reverse", "--date=format:%H:%M", "--format=- %ad: %s"], cwd=ROOT, capture_output=True, text=True).stdout
    md += ["", "## Commits", "", commits.rstrip(), ""]
    (ROOT / "devlog/EFFORT.md").write_text("\n".join(md))

if __name__ == "__main__": main()
