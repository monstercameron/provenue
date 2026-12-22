#!/usr/bin/env python3
"""Write cases.jsonl from worked numerical examples in official publications.

The examples were read and typed in by hand (examples_*.py). For every case this script finds the quoted sentence in the archived
document under law/ and records the PDF page or text line itself; a quote that is not in the document stops the run. It also checks
that the expected amount is printed inside the quote, unless the case says how it follows from the quote (`derivation`)."""
import functools, json, os, re, subprocess, sys
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__)); LAW = os.path.abspath(os.path.join(HERE, "../../../law")); sys.path.insert(0, HERE)
DASH = dict.fromkeys(map(ord, "-\u00ad\u2010\u2011\u2012\u2013\u2014\u2212"), None)
def norm(s):
    """Drop whitespace, hyphens and dashes (line-break hyphenation), unify quotes: the comparison is on the remaining characters."""
    return re.sub(r"\s+", "", s.translate(DASH).replace("\u2019", "'").replace("\u2018", "'").replace("\u201c", '"').replace("\u201d", '"'))
@functools.lru_cache(None)
def units(path):
    p = os.path.join(LAW, path)
    if path.endswith(".pdf"):
        t = subprocess.run(["pdftotext", "-raw", p, "-"], capture_output=True, check=True).stdout.decode()
        return "PDF page", [norm(x) for x in t.split("\f")]
    return "line", [norm(x) for x in open(p, encoding="utf-8", errors="replace").read().split("\n")]
def locate(path, quote):
    kind, u = units(path); q = norm(quote)
    for i, x in enumerate(u):
        if q in x: return f"{kind} {i + 1}"
    joined = "".join(u); k = joined.find(q)
    if k < 0: raise LookupError(f"QUOTE NOT FOUND in {path}: {quote}")
    n = 0
    for i, x in enumerate(u):
        n += len(x)
        if n > k: return f"{kind} {i + 1}"
def printed(amount, quote):
    q = re.sub(r"[\s,]", "", quote); a = amount.rstrip("0").rstrip(".") if "." in amount else amount
    return a.lstrip("-") in q or a.lstrip("-").lstrip("0") in q
CASES = []; SEEN = set(); ERRORS = []
def case(id, topic, year, doc, where, quote, quantity, expected, inputs, tol="0", why="Exact as printed.", derivation=None):
    title, path = doc; assert id not in SEEN, id; SEEN.add(id)
    if not derivation and not printed(expected, quote): ERRORS.append(f"{id}: {expected} is not in the quote; add it or a derivation")
    try: where_found = locate(path, quote)
    except LookupError as e: ERRORS.append(f"{id}: {e}"); return
    c = dict(id=id, topic=topic, inputs=inputs, quantity=quantity, expected_usd=expected, tolerance_usd=tol, tolerance_why=why, year=year,
             source=title, locator=f"{where}; {where_found} of law/{path}", quote=quote)
    if derivation: c["derivation"] = derivation
    CASES.append(c)
if __name__ == "__main__":
    import examples_federal, examples_deductions, examples_florida, examples_property
    for m in (examples_federal, examples_deductions, examples_florida, examples_property): m.add(case)
    if ERRORS: raise SystemExit("\n".join(ERRORS))
    with open(os.path.join(HERE, "cases.jsonl"), "w") as f:
        for c in CASES: f.write(json.dumps(c, ensure_ascii=False) + "\n")
    print(len(CASES), "cases, every quote found in its archived document")
