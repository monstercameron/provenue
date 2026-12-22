#!/usr/bin/env python3
"""Write proofs/PROOF_NOTES.md from the comments in the Lean files, and check that the notes are complete.

usage: tools/proofnotes.py [--check]

Every headline theorem carries a comment with a bold title and the parts Law, Says and Why (Limits is optional). This script collects them with the formal statement, so the notes
cannot drift from the proofs. It fails if a headline theorem lacks a part, if a shipped tax rule is not covered by any headline theorem, or (with --check) if PROOF_NOTES.md is out of date.
"""
import json, pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "proofs/TaxKernel"
OUT = ROOT / "proofs/PROOF_NOTES.md"
PARTS = ("Law", "Says", "Why", "Limits")
FAMILIES = ("Flat", "PerUnit", "PerHundred", "Rated", "Late", "Included", "AtLeast")
ORDER = ["Lang", "Sound", "Rule", "Common", "Families", "Tables", "Library", "Federal/", "Florida/", "MiamiDade/", "Composite"]

def key(p):
    r = str(p.relative_to(SRC)).removesuffix(".lean")
    return (next((i for i, o in enumerate(ORDER) if r.startswith(o)), 99), r)

def statement(text, start):
    """The theorem from its keyword up to the proof."""
    depth, i = 0, start
    while i < len(text):
        c = text[i]
        if c in "([{⟨": depth += 1
        elif c in ")]}⟩": depth -= 1
        elif depth == 0 and text.startswith(":=", i): break
        elif depth == 0 and text.startswith("\n  | ", i): break
        i += 1
    return text[start:i].rstrip()

def main():
    problems, out, covered, nhead, nlemma = [], [], set(), 0, 0
    rules = {}                                   # Lean definition -> Go function
    fams = {}                                    # Lean definition -> family
    files = sorted(SRC.rglob("*.lean"), key=key)
    texts = {p: p.read_text() for p in files}
    for p, t in texts.items():
        for m in re.finditer(r"^def (\w+)[^\n]*?:\s*(\w+)\s*:=", t, re.M):
            body = t[m.end(): t.find("\ndef ", m.end()) if t.find("\ndef ", m.end()) > 0 else len(t)]
            f = re.search(r'fn := "(\w+)"', body)
            if f and (m[2] == "Rule" or m[2] in FAMILIES):
                rules[(p, m[1])] = f[1]
                if m[2] in FAMILIES: fams[f[1]] = m[2]
        # rules produced by a helper function: def x := incomeRule "Name" ..., def xs := [..., helper "Name" ...]
        for m in re.finditer(r'^def (\w+)[^\n]*:=\s*\w+ "([A-Z]\w+)"', t, re.M): rules.setdefault((p, m[1]), m[2])
    by_name = {}
    for (p, d), fn in rules.items(): by_name.setdefault(d, []).append(fn)
    for p in files:
        t = texts[p]
        mod = re.search(r"/-!\s*\n?#\s*(.+?)\n(.*?)-/", t, re.S)
        heads, lemmas = [], []
        for m in re.finditer(r"(?:/--((?:(?!-/).)*)-/\s*)?^((?:private |protected )?theorem\s+(\S+))", t, re.M | re.S):
            doc, name = m[1], m[3]
            if doc and doc.strip().startswith("**") and "Says:" in doc:
                st = statement(t, m.start(2))
                heads.append((name, doc.strip(), st))
                # rules named in the statement, or in later theorems that belong to the same note
                for w in re.findall(r"([\w.]+?)\.(?:rule\.)?run\b", st):
                    for fn in by_name.get(w.split(".")[-1], []): covered.add(fn)
                for w in re.findall(r"\b(\w+)\b", st + " " + doc):
                    for fn in by_name.get(w, []): covered.add(fn)
            else: lemmas.append(name)
        if not heads and not lemmas: continue
        rel = p.relative_to(ROOT)
        title = mod[1].strip() if mod else p.stem
        out.append(f"\n## {title}\n\nSource: [`{rel}`]({p.relative_to(ROOT / 'proofs')})\n")
        if mod and mod[2].strip(): out.append(mod[2].strip().replace("\n## ", "\n#### ") + "\n")
        for name, doc, st in heads:
            nhead += 1
            title, rest = re.match(r"\*\*(.+?)\*\*(.*)", doc, re.S).groups()
            parts = re.split(r"(?:^|\n)\s*(Law|Says|Why|Limits):\s*", rest)
            got = dict(zip(parts[1::2], (re.sub(r"\s+", " ", x).strip() for x in parts[2::2])))
            for need in PARTS[:3]:
                if not got.get(need): problems.append(f"{rel}: theorem {name} has no '{need}:' note")
            out.append(f"### {title.strip().rstrip('.')}\n")
            out += [f"- **{k}:** {got[k]}" for k in PARTS if got.get(k)]
            out.append(f"\n```lean\n{st}\n```\n")
        if lemmas:
            nlemma += len(lemmas)
            out.append("Supporting lemmas: " + ", ".join(f"`{x}`" for x in lemmas) + ".\n")
    shipped = re.findall(r'^\t\tName: "(\w+)"', (ROOT / "kernel/registry_gen.go").read_text(), re.M)
    table = ["\n## Which theorems cover which rule\n", "Rules built from a family are covered by the family's theorems, which hold for every member.\n", "| Go function | Covered by |", "|---|---|"]
    for fn in shipped:
        how = [f"family `{fams[fn]}`"] if fn in fams else []
        if fn in covered: how.append("its own theorems")
        if not how: problems.append(f"rule {fn} is not mentioned by any headline theorem")
        table.append(f"| `{fn}` | {', '.join(how) or 'NOT COVERED'} |")
    intro = (ROOT / "proofs/STRATEGY.md").read_text()
    text = ("<!-- Written by tools/proofnotes.py from proofs/STRATEGY.md and the comments in the Lean files. Do not edit. -->\n" + intro +
            f"\n---\n\n# The theorems\n\n{nhead} headline theorems with notes, {nlemma} supporting lemmas, {len(shipped)} shipped rules.\n" + "\n".join(out + table) + "\n")
    if "--check" in sys.argv:
        if not OUT.exists() or OUT.read_text() != text: problems.append("proofs/PROOF_NOTES.md is out of date: run tools/proofnotes.py")
    else: OUT.write_text(text)
    print("\n".join(problems))
    print(f"proofnotes: {nhead} headline theorems, {nlemma} lemmas, {len(shipped)} rules, {len(problems)} problems")
    return 1 if problems else 0
if __name__ == "__main__": sys.exit(main())
