#!/usr/bin/env python3
"""Write proofs/PROOF_NOTES.md from the comments in the Lean files, and check that the notes are complete.

usage: tools/proofnotes.py [--check]

Every headline theorem carries a comment with a bold title and the parts Law, Says and Why (Limits is optional; Covers names Go functions that the statement reaches only through a
definition, such as the rules built from one year's millage chart). This script collects them with the formal statement, so the notes
cannot drift from the proofs. It fails if a headline theorem lacks a part, if a shipped tax rule is not covered by any headline theorem, or (with --check) if PROOF_NOTES.md is out of date.
"""
import json, pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "proofs/TaxKernel"
OUT = ROOT / "proofs/PROOF_NOTES.md"
EXPLAIN = ROOT / "explain/explain.json"
PARTS = ("Law", "Says", "Why", "Limits", "Covers")
FAMILIES = ("Flat", "PerUnit", "PerHundred", "Rated", "Late", "Included", "AtLeast", "IncludedBy", "LateLeast")
ORDER = ["Lang", "Sound", "Rule", "Common", "Families", "Tables", "Library", "Federal/", "Florida/", "MiamiDade/", "OfficialExamples", "Composite",
         "Business/Sales", "Business/Estimates", "Business/Taxes", "Business/Payroll", "Business/Places", "Business/Plan", "Business/Questions", "Business/Correct", "Business/Duties", "Business/Asked", "Business/Cases", "Business/Freelancer", "Business/Days", "Business/Calendar"]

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
        elif depth == 0 and text.startswith(":=", i) and not re.search(r"\n\s*let [^\n]*$", text[start:i]): break
        elif depth == 0 and text.startswith("\n  | ", i): break
        i += 1
    return text[start:i].rstrip()

def explanations(shipped, fams, theorems):
    """For each shipped rule: the headline theorems about it and every statutory constant it uses, directly or through other rules."""
    params = {p["name"]: p for p in json.loads((ROOT / "kernel/testdata/params.json").read_text())}
    uses, calls = {}, {}
    for line in (ROOT / "kernel/testdata/rules.sexp").read_text().splitlines():
        if line.count("|") < 3: continue
        fn, _, _, body = line.split("|", 3)
        uses[fn] = re.findall(r"\(cst (\w+)", body); calls[fn] = re.findall(r"\(call (\w+)", body)
    def constants(fn, seen):
        if fn in seen: return []
        seen.add(fn)
        out = list(uses.get(fn, []))
        for c in calls.get(fn, []): out += constants(c, seen)
        return out
    result = {}
    for fn in shipped:
        names = [n for n in dict.fromkeys(constants(fn, set())) if n in params]
        result[fn] = {"theorems": theorems.get(fn, []) + theorems.get("family:" + fams.get(fn, ""), []),
                      "constants": [{k: params[n][k] for k in ("name", "shown", "cite", "source", "quote")} for n in names]}
    return result

def rel(p): return p.relative_to(ROOT)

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
        for m in re.finditer(r'^def (\w+)[^\n]*?:?\s*(\w*)\s*:=\s*\w+ "([A-Z]\w+)"', t, re.M):
            if (p, m[1]) not in rules:
                rules[(p, m[1])] = m[3]
                if m[2] in FAMILIES: fams[m[3]] = m[2]
    by_name, theorems = {}, {}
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
                # a name defined in this file means this file's rule, even if another file uses the same name
                hit = {fn for w in re.findall(r"\w+", st) for fn in ([rules[(p, w)]] if (p, w) in rules else by_name.get(w, []))}
                hit |= {w for c in re.findall(r"Covers:([^\n]*)", doc) for w in re.findall(r"\w+", c)}
                covered |= hit
                if any(name.startswith(f + ".") for f in FAMILIES): hit = {"family:" + f for f in FAMILIES if name.startswith(f + ".")}
                t1, r1 = re.match(r"\*\*(.+?)\*\*(.*)", doc.strip(), re.S).groups()
                part = lambda k: re.sub(r"\s+", " ", (re.search(k + r":\s*(.*?)(?=\n\s*(?:Law|Says|Why|Limits|Covers):|$)", r1, re.S) or ["", ""])[1]).strip()
                for fn in hit:
                    theorems.setdefault(fn, []).append({"name": name, "title": re.sub(r"\s+", " ", t1).strip().rstrip("."), "says": part("Says"), "why": part("Why"), "limits": part("Limits"), "file": str(rel(p))})
            else: lemmas.append(name)
        if not heads and not lemmas: continue
        title = mod[1].strip() if mod else p.stem
        out.append(f"\n## {title}\n\nSource: [`{rel(p)}`]({p.relative_to(ROOT / 'proofs')})\n")
        if mod and mod[2].strip(): out.append(mod[2].strip().replace("\n## ", "\n#### ") + "\n")
        for name, doc, st in heads:
            nhead += 1
            title, rest = re.match(r"\*\*(.+?)\*\*(.*)", doc, re.S).groups()
            parts = re.split(r"(?:^|\n)\s*(Law|Says|Why|Limits|Covers):\s*", rest)
            got = dict(zip(parts[1::2], (re.sub(r"\s+", " ", x).strip() for x in parts[2::2])))
            for need in PARTS[:3]:
                if not got.get(need): problems.append(f"{rel(p)}: theorem {name} has no '{need}:' note")
            out.append(f"### {title.strip().rstrip('.')}\n")
            out += [f"- **{k}:** {got[k]}" for k in PARTS if got.get(k)]
            out.append(f"\n```lean\n{st}\n```\n")
        if lemmas:
            nlemma += len(lemmas)
            out.append("Supporting lemmas: " + ", ".join(f"`{x}`" for x in lemmas) + ".\n")
    shipped = re.findall(r'^\t\tName: "(\w+)"', (ROOT / "kernel/registry_gen.go").read_text(), re.M)
    for w in sorted(covered - set(shipped)):
        if w in " ".join(re.findall(r"Covers:([^\n]*)", " \n".join(texts.values()))).replace(",", " ").split(): problems.append(f"a Covers: line names {w}, which is not a shipped rule")
    table = ["\n## Which theorems cover which rule\n", "Rules built from a family are covered by the family's theorems, which hold for every member.\n", "| Go function | Covered by |", "|---|---|"]
    for fn in shipped:
        how = [f"family `{fams[fn]}`"] if fn in fams else []
        if fn in covered: how.append("its own theorems")
        if not how: problems.append(f"rule {fn} is not mentioned by any headline theorem")
        table.append(f"| `{fn}` | {', '.join(how) or 'NOT COVERED'} |")
    intro = (ROOT / "proofs/STRATEGY.md").read_text()
    text = ("<!-- Written by tools/proofnotes.py from proofs/STRATEGY.md and the comments in the Lean files. Do not edit. -->\n" + intro +
            f"\n---\n\n# The theorems\n\n{nhead} headline theorems with notes, {nlemma} supporting lemmas, {len(shipped)} shipped rules.\n" + "\n".join(out + table) + "\n")
    explain = json.dumps(explanations(shipped, fams, theorems), indent=1, ensure_ascii=False) + "\n"
    if "--check" in sys.argv:
        if not EXPLAIN.exists() or EXPLAIN.read_text() != explain: problems.append("explain/explain.json is out of date: run tools/proofnotes.py")
        if not OUT.exists() or OUT.read_text() != text: problems.append("proofs/PROOF_NOTES.md is out of date: run tools/proofnotes.py")
    else: OUT.write_text(text); EXPLAIN.write_text(explain)
    print("\n".join(problems))
    print(f"proofnotes: {nhead} headline theorems, {nlemma} lemmas, {len(shipped)} rules, {len(problems)} problems")
    return 1 if problems else 0
if __name__ == "__main__": sys.exit(main())
