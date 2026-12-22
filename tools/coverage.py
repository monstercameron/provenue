#!/usr/bin/env python3
"""Write research/COVERAGE.md: every tax found in the research, the proved rules that compute it, or the reason why there is none.

The rule names come from the generated registry, so the table cannot claim a rule that does not exist.
"""
import json, pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
NAMES = {"federal": "United States", "florida": "State of Florida", "miami-dade": "Miami-Dade County and its cities"}

def main():
    rules = {}
    for m in re.finditer(r'Name: "(\w+)", Title.*?Records: +\[\]string\{(.*?)\}', (ROOT / "kernel/registry_gen.go").read_text(), re.S):
        for r in re.findall(r'"([^"]+)"', m[2]): rules.setdefault(r, []).append(m[1])
    out, count, known = [], [], set()
    for key, title in NAMES.items():
        recs = json.loads((ROOT / f"research/{key}.json").read_text())
        recs = recs if isinstance(recs, list) else recs["records"]
        known |= {r["id"] for r in recs}
        yes = [r for r in recs if r["id"] in rules]
        no = [r for r in recs if r["id"] not in rules]
        count.append(f"| {title} | {len(recs)} | {len(yes)} | {len(no)} |")
        out += [f"\n## {title}\n", "| Tax or topic | Law | Proved rules |", "|---|---|---|"]
        for r in yes:
            law = (r.get("sources") or [{}])[0].get("citation", "")
            names = rules[r["id"]]
            out.append(f"| {r['name']} | {law} | {', '.join(f'`{n}`' for n in names[:6])}{f' and {len(names) - 6} more' if len(names) > 6 else ''} |".replace("\n", " "))
        out += [f"\n### Without a rule\n", "| Tax or topic | Why |", "|---|---|"]
        out += [f"| {r['name']} | {r.get('kernel_reason', '')} |".replace("\n", " ") for r in no]
    if stray := sorted(set(rules) - known):
        print("rules cite unknown records:", stray); return 1
    text = ("<!-- Written by tools/coverage.py. Do not edit. -->\n# Which taxes are covered\n\nOne line per research record. A record is a tax, a fee, a penalty or a "
            "piece of information that decides whether a tax is due. \"Covered\" means that at least one proved rule computes it for the situations named in the rule's "
            "description; it does not mean that every exception in the law is modelled.\n\n| Government | Records | With proved rules | Without |\n|---|---:|---:|---:|\n"
            + "\n".join(count) + "\n" + "\n".join(out) + "\n")
    (ROOT / "research/COVERAGE.md").write_text(text)
    print(*count, sep="\n")
    return 0

if __name__ == "__main__": sys.exit(main())
