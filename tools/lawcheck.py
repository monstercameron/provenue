#!/usr/bin/env python3
"""Check every statutory constant in the kernel against the archived law.

For each constant exported from Lean (kernel/testdata/params.json):
  1. the archived file exists and its SHA-256 matches law/MANIFEST.tsv when it was downloaded directly;
  2. the quote occurs in that file, word for word (whitespace, and hyphenation at line breaks, are ignored);
  3. the human form of the number ("6.2 percent", "$184,500") occurs in the quote as a whole number, not as part of a longer one;
  4. converting that human form gives exactly the integer used in the proofs and in the Go code;
  5. the document speaks for the period in which the rule uses the number (tools/periods.py, with law/PERIODS.tsv, law/RULE_PERIODS.tsv, law/PERIOD_FINDINGS.tsv and law/RULES_WITHOUT_YEAR.tsv).
For each condition of a rule (kernel/testdata/conditions.json), checks 1 and 2 are made for its quote.
Exit status 1 if anything fails. With --periods, the rules that say no year and the constants whose document names no period are listed one by one.
"""
import json, re, sys, hashlib, pathlib
from fractions import Fraction as F
import periods
ROOT = pathlib.Path(__file__).resolve().parent.parent
WORDS = {w: i for i, w in enumerate("zero one two three four five six seven eight nine ten eleven twelve".split())}

# Words by which the law names the period over which a tax is settled, and the code of the period in proofs/TaxKernel/Business/Plan.lean.
PERIODS = {
    0: ("payment of wages", "as and when paid"),
    1: ("quarterly", "each calendar quarter"),
    2: ("each calendar year", "each taxable year", "taxable year"),
    3: ("any month",),
    4: ("each taxable transaction", "each sale", "at the time of payment"),
    5: ("On deeds", "any document", "On mortgages", "one-time", "any disposition"),
    6: ("January 1 of each year",),
}

def norm(s):
    s = s.replace("\u00ad", "").replace("\u2019", "'").replace("\u2018", "'").replace("\u201c", '"').replace("\u201d", '"')
    return re.sub(r"\s+", " ", s).strip()

def number(s):
    """'$2,480.00' -> 2480, '1/2' -> 1/2, '12 1/2' -> 25/2, 'six' -> 6, '$1 million' -> 1000000, 'one-half of 1' -> 1/2"""
    s = s.strip().lower().replace("\u2044", "/").replace(",", "").replace("$", "").replace("½", " 1/2").replace("¼", " 1/4").replace("¾", " 3/4").strip()
    if s.startswith("one-half of "): return number(s[len("one-half of "):]) / 2
    mult = 1
    for word, k in (("billion", 10**9), ("million", 10**6), ("trillion", 10**12)):
        if s.endswith(word): s, mult = s[: -len(word)].strip(), k
    if s in WORDS: return F(WORDS[s]) * mult
    return sum((F(p) for p in s.split()), F(0)) * mult

def convert(shown, unit):
    s = shown.strip()
    pct = re.fullmatch(r"(.+?)\s*(?:%|percent|per cent|percentage points?)", s)
    mills = re.fullmatch(r"(.+?)\s*mills?", s)
    cents = re.fullmatch(r"(.+?)\s*(?:cents?|¢)", s)
    if unit == "rate":            # per 100,000
        if pct: return number(pct[1]) * 1000
        if mills: return number(mills[1]) * 100
        return number(s) * 100000
    if unit == "mill4":           # 1/10,000 mill
        return number(mills[1] if mills else s) * 10000
    if unit == "cents":
        return number(cents[1]) if cents else number(s) * 100
    if unit == "ucents":          # 1/1,000,000 dollar
        return number(cents[1]) * 10000 if cents else number(s) * 1000000
    if unit == "count":
        return number(re.sub(r"[^\d.,/ ].*$", "", s) or s) if re.match(r"[\d$]", s) else number(s)
    if unit == "period":
        codes = [code for code, words in PERIODS.items() if s in words]
        if codes: return codes[0]
        raise ValueError("not a known name of a period")
    raise ValueError(f"unknown unit {unit}")

def stands_in(shown, quote):
    """`shown` occurs in `quote` as a whole number: "2%" does not stand in "22%", nor "$25" in "$25,000", nor "0" in "0.1"."""
    before, after = r"(?<![\d.,$])" if shown[:1].isdigit() or shown[:1] == "." else r"(?<![\w])", r"(?![\d]|[.,]\d)"
    return re.search((before if shown[:1] != "$" else "") + re.escape(shown) + (after if shown[-1:].isdigit() else r"(?!\w)"), quote) is not None

def quoted(p, texts):
    """The reasons why the quote of a constant or condition is not in its source; empty if it is. `texts` caches the archived files."""
    if p["source"] not in texts:
        f = ROOT / "law" / p["source"]
        if not f.is_file(): return [f"missing file {p['source']}"]
        texts[p["source"]] = norm(f.read_text(errors="replace"))
    q = norm(p["quote"])
    if not q: return ["empty quote"]
    return [] if q in texts[p["source"]] else [f"quote not found in {p['source']}: {q[:90]!r}"]

def check(p, texts):
    """The reasons why one constant does not match its source; empty if it does."""
    bad, q = quoted(p, texts), norm(p["quote"])
    if p["source"] not in texts: return bad
    if not stands_in(norm(p["shown"]), q): bad.append(f"{p['shown']!r} is not in the quote")
    try:
        got = convert(p["shown"], p["unit"])
        if got != p["value"]: bad.append(f"{p['shown']!r} converts to {got} {p['unit']}, but the kernel uses {p['value']}")
    except Exception as e: bad.append(f"cannot convert {p['shown']!r} to {p['unit']}: {e}")
    return bad

def main():
    params = json.loads((ROOT / "kernel/testdata/params.json").read_text())
    conditions = json.loads((ROOT / "kernel/testdata/conditions.json").read_text())
    calendar = json.loads((ROOT / "kernel/testdata/calendar.json").read_text())
    manifest = {}
    for line in (ROOT / "law/MANIFEST.tsv").read_text().splitlines()[1:]:
        st, path, _, sha, *_ = line.split("\t")
        if st == "OK": manifest[path] = sha
    texts, bad = {}, []
    for p in params: bad += [f"{p['name']}: {why}" for why in check(p, texts)]
    for c in conditions:
        bad += [f"condition of {c['rule']}: {why}" for why in quoted(c, texts)]
        if not c["text"].strip() or not c["cite"].strip(): bad.append(f"condition of {c['rule']}: no text or no citation")
    for c in calendar:
        bad += [f"calendar, {c['for']}: {why}" for why in quoted(c, texts)]
        if not c["cite"].strip(): bad.append(f"calendar, {c['for']}: no citation")
    for path in sorted(manifest):
        f = ROOT / "law" / path
        if not f.is_file(): bad.append(f"archive: {path} is in the manifest but missing")
        elif hashlib.sha256(f.read_bytes()).hexdigest() != manifest[path]: bad.append(f"archive: {path} changed since download")
    wrong_period, findings, silent, undecided, uses = periods.check(params, norm)
    bad += wrong_period
    print("\n".join(bad))
    for f in findings: print(f"open finding: {f}")
    if "--periods" in sys.argv:
        for fn, effect in silent.items(): print(f"no year in the rule: {fn}. {effect}")
        for (source, words), names in sorted(undecided.items()): print(f"no period: {source} ({words[:100]!r}): {', '.join(names)}")
    print(f"periods: {uses} uses of dated constants compared, {len(findings)} open findings, {len(silent)} rules that say no year though their amounts have one, {sum(map(len, undecided.values()))} constants from {len({s for s, _ in undecided})} documents that name no period (list: --periods)")
    print(f"lawcheck: {len(params)} constants, {len(conditions)} conditions, {len(calendar)} calendar passages, {len(texts)} source files, {len(manifest)} archived downloads, {len(bad)} problems")
    return 1 if bad else 0

if __name__ == "__main__": sys.exit(main())
