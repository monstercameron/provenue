#!/usr/bin/env python3
"""Measure what the project cost and write devlog/EFFORT.md.

usage: tools/effort.py SESSION_DIR [-claude DIR ...] [-codex FILE ...]

SESSION_DIR holds the transcripts (*.jsonl) of the lead and of the agents that it started directly. -claude and -codex name those of agents that worked in checkouts
of their own. All are private and stay outside the repository; only counts, times and model names are taken from them.
Everything else is read from the repository: devlog, git history and source files.
"""
import argparse, collections, datetime, glob, json, os, pathlib, re, subprocess, sys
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
        role = next((r for p, r in ROLES if re.search(p, ask)), "Other") if "Act as" in ask[:400] else ("Lead" if len(use) > 200 else "Experiment participant, judge or other agent")
        out.append((start, end, role, len(use), tools, total))
    return sorted(out)

def codex(path):
    """One transcript of a Codex agent: its token counter runs on, so the last value is the total."""
    model, use, reqs, tools, start, end = "", None, 0, 0, None, None
    for line in open(path):
        try: x = json.loads(line)
        except ValueError: continue
        p = x.get("payload") or {}
        if t := x.get("timestamp"): start, end = start or t, t
        if x.get("type") == "turn_context": model = p.get("model") or model
        if p.get("type") == "token_count" and p.get("info"): use, reqs = p["info"]["total_token_usage"], reqs + 1
        if p.get("type") in ("function_call", "custom_tool_call", "local_shell_call"): tools += 1
    if not use: return None
    total = collections.Counter(output_tokens=use["output_tokens"], cache_read_input_tokens=use["cached_input_tokens"], input_tokens=use["input_tokens"] - use["cached_input_tokens"])
    return start, end, model, reqs, tools, total

def model_of(folder):
    found = collections.Counter()
    for f in glob.glob(os.path.join(folder, "*.jsonl")): found.update(re.findall(r'"model":"(claude-[\w-]+)"', open(f).read()))
    return found.most_common(1)[0][0] if found else "claude"

def by_model(own, claude, codexes):
    """Everything together, by model: who did how much of the work."""
    rows = [("lead and its direct agents", r) for r in own] + [(model_of(d), r) for d in claude for r in sessions(d)] + [(r[2], r) for r in map(codex, codexes) if r]
    sums = collections.defaultdict(collections.Counter)
    for name, (s, e, _, reqs, tools, u) in rows:
        c = sums[name]
        c.update(u); c["n"] += 1; c["reqs"] += reqs; c["tools"] += tools; c["sec"] += int((clock(e) - clock(s)).total_seconds())
    order = sorted(sums, key=lambda k: -sums[k]["output_tokens"])
    sums["**All**"] = sum(sums.values(), collections.Counter())
    return ["## Everything, by model", "", "The agents that worked in a checkout of their own, or for another provider, are not in the table above. A session's minutes include waiting, for example for Lean builds of others.", "",
            "| Model | Sessions | Hours | Model requests | Tool calls | Tokens written | New tokens read | Tokens read again |", "|---|---:|---:|---:|---:|---:|---:|---:|"] + [
            f"| {k} | {c['n']} | {c['sec'] / 3600:.1f} | {c['reqs']:,} | {c['tools']:,} | {c['output_tokens']:,} | {c['cache_creation_input_tokens'] + c['input_tokens']:,} | {c['cache_read_input_tokens']:,} |"
            for k, c in ((k, sums[k]) for k in order + ["**All**"])] + [""]

def clock(t): return datetime.datetime.fromisoformat(t.replace("Z", "+00:00")).astimezone()

def main():
    ask = argparse.ArgumentParser(); ask.add_argument("dir"); ask.add_argument("-claude", nargs="*", default=[]); ask.add_argument("-codex", nargs="*", default=[])
    ask = ask.parse_args()
    rows = sessions(ask.dir)
    md = ["<!-- Written by tools/effort.py. Do not edit. -->", "# What it cost", "",
          "All work was done by AI agents (Claude Code and Codex) directed by one person through a few short messages. Times are wall-clock. Tokens are the units in which",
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
           f"From first message to the last measurement: {span:.0f} minutes. Agents worked in parallel, so the sum is larger.", "", *by_model(rows, ask.claude, ask.codex), "## Size", "",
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
