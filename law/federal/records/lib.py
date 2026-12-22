"""Helpers for writing research/federal.json. A quote is cut out of the archived file between two anchors, never typed from memory."""
import os, re, csv, functools
HERE = os.path.dirname(os.path.abspath(__file__)); FED = os.path.dirname(HERE); LAW = os.path.dirname(FED); ROOT = os.path.dirname(LAW)
RECORDS, ERRORS = [], []
URLS = {}
for row in csv.reader(open(os.path.join(LAW, "MANIFEST.tsv")), delimiter="\t"):
    if len(row) == 6 and row[0] == "OK": URLS[row[1]] = row[5]
@functools.lru_cache(None)
def text(path): return re.sub(r"\s+", " ", open(os.path.join(LAW, path), encoding="utf-8", errors="replace").read())
def cut(path, start, end=None):
    """Quote from the first occurrence of start to the end of the next occurrence of end."""
    t = text(path); i = t.find(start)
    if i < 0: ERRORS.append(f"{path}: start not found: {start[:80]!r}"); return "?"
    if end is None:
        q = start
        if len(q) < 60:  # a bare number proves little: add up to 120 characters of what stands before it
            k = max(0, i - 120); k = t.find(" ", k) + 1 if k else 0
            q = t[min(k, i):i + len(start)]
    else:
        j = t.find(end, i)
        if j < 0: ERRORS.append(f"{path}: end not found: {end[:80]!r}"); return "?"
        q = t[i:j + len(end)]
    if len(q) > 300: ERRORS.append(f"{path}: quote too long ({len(q)}): {q[:80]!r}")
    return q
def U(cite, start, end=None, title=26):
    """US Code. cite like '3111(a)'; the file is chosen from the section number."""
    sec = re.match(r"[0-9A-Z]+[0-9A-Za-z]*", cite)[0]
    d = {26: "sections", 29: "sections29", 19: "sections19"}[title]
    p = f"federal/usc/{d}/s{sec}.txt"
    return dict(citation=f"{title} U.S.C. § {cite}", url=f"https://uscode.house.gov/view.xhtml?req=granuleid:USC-prelim-title{title}-section{sec}", archived_path=p, quote=cut(p, start, end))
def C(cite, start, end=None, title=26):
    part = cite.split(".")[0]; p = f"federal/cfr/t{title}/part{part}.txt"
    return dict(citation=f"{title} CFR § {cite}", url=URLS.get(p[:-4] + ".xml", "?"), archived_path=p, quote=cut(p, start, end))
def D(name, cite, start, end=None, raw=True):
    """IRS, SSA or Federal Register document. raw: reading-order text (.raw.txt); otherwise the layout text (.txt)."""
    p = f"federal/pubs/{name}" + (".raw.txt" if raw and os.path.exists(os.path.join(FED, "pubs", name + ".raw.txt")) else ".txt")
    u = next((URLS[f"federal/pubs/{name}{x}"] for x in (".pdf", ".html", ".htm") if f"federal/pubs/{name}{x}" in URLS), None)
    if not u: ERRORS.append("no URL for " + name)
    return dict(citation=cite, url=u, archived_path=p, quote=cut(p, start, end))
def L(name, cite, *lines):
    """One source per printed table line of the layout text."""
    out = []
    p = f"federal/pubs/{name}.txt"; raw = open(os.path.join(LAW, p), encoding="utf-8", errors="replace").read().split("\n")
    u = next((URLS[f"federal/pubs/{name}{x}"] for x in (".pdf", ".html") if f"federal/pubs/{name}{x}" in URLS), None)
    for n in lines:
        q = re.sub(r"\s+", " ", raw[n - 1]).strip(); out.append(dict(citation=f"{cite}, text line {n}", url=u, archived_path=p, quote=q))
        if not 0 < len(q) <= 300: ERRORS.append(f"{p}:{n}: bad line quote")
    return out
def R(id, name, cat, *, on, by="IRS", form="", due="", when, unless="", eff="calendar year 2026", nxt=None, params=None, formula="", rounding="law silent for this tax; general rules apply (see fed-rounding-rules)", src, edge=(), ex=(), kernel="yes", why="", conf="high", cwhy="Read in the statute and, where a 2026 amount is indexed, in the 2026 IRS/SSA document."):
    ps = {k: dict(value=v[0], unit=v[1], source_index=v[2]) for k, v in (params or {}).items()}
    for k, v in ps.items():
        if not isinstance(v["source_index"], int) or not 0 <= v["source_index"] < len(src): ERRORS.append(f"{id}.{k}: bad source index {v['source_index']}")
    r = dict(id="fed-" + id, name=name, jurisdiction="federal", category=cat, imposed_on=on, collected_by=by, form=form, due=due, applies_when=when, not_when=unless, effective=eff)
    if nxt: r["next_change"] = nxt
    r.update(parameters=ps, formula=formula, rounding=rounding, sources=list(src), edge_cases=list(edge), worked_examples=[dict(inputs=a, expected=b, source=c) for a, b, c in ex], kernel=kernel, kernel_reason=why or ("Exact arithmetic on stated inputs." if kernel == "yes" else ""), confidence=conf, confidence_reason=cwhy)
    if kernel == "no" and not why: ERRORS.append(id + ": kernel no without reason")
    RECORDS.append(r)
