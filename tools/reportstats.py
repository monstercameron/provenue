#!/usr/bin/env python3
"""Statistics and figures of docs/REPORT.md.

usage: tools/reportstats.py          print every share with its exact 95% interval, and the tests
       tools/reportstats.py -write   also write the two figures docs/fig-*.svg
       tools/reportstats.py -check   fail if a figure is old, or if the report gives an interval for a count that is not listed here or not the one worked out here.
                                     Other numbers of the report are not checked.

Theorem rounds are counted from research/theorem-checks/round-NN.json. The other counts are copied from the files named beside them.
"""
import html, json, math, pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
READERS = ["GPT-6.3 Astra", "Claude Opus 5.6", "GPT-6.2 Sol", "Claude Sonnet 5.6", "GPT-6.3 Astra", "Claude Opus 5.6", "GPT-6.2 Sol", "Claude Opus 5.6", "Claude Sonnet 5.6"]

def cdf(k, n, p): return sum(math.comb(n, i) * p**i * (1 - p)**(n - i) for i in range(k + 1))

def interval(k, n):
    """Exact (Clopper-Pearson) 95% interval."""
    def edge(below):
        lo, hi = 0.0, 1.0
        for _ in range(80):
            mid = (lo + hi) / 2
            lo, hi = (mid, hi) if below(mid) else (lo, mid)
        return lo
    return 0.0 if k == 0 else edge(lambda p: 1 - cdf(k - 1, n, p) < .025), 1.0 if k == n else edge(lambda p: cdf(k, n, p) > .025)

def fisher(a, b, c, d):
    """Two-sided exact test for a of a+b against c of c+d."""
    n, r, k = a + b + c + d, a + b, a + c
    h = lambda x: math.comb(k, x) * math.comb(n - k, r - x) / math.comb(n, r)
    return sum(h(x) for x in range(max(0, r + k - n), min(r, k) + 1) if h(x) <= h(a) * (1 + 1e-9))

def rounds():
    out = []
    for i in range(1, 10):
        d = json.loads((ROOT / f"research/theorem-checks/round-{i:02}.json").read_text())
        out.append((sum(x["verdict"] == "false" for x in d), len(d)))
    return out

R = rounds()
FALSE, DRAWN = sum(k for k, _ in R), sum(n for _, n in R)
assert all(n == 25 for _, n in R) and len(R) == len(READERS)
def of(name): return sum(k for (k, _), r in zip(R, READERS) if r == name), sum(n for (_, n), r in zip(R, READERS) if r == name)

SHARES = [  # group, label, k, n, source
    ("Code against specification", "Planted faults that the proofs miss, first run", 17, 1323, "bench/mutation/RESULTS-first-run.md"),
    ("Code against specification", "Planted faults that the proofs miss, new faults after repair", 0, 396, "bench/mutation/RESULTS.md"),
    ("Code against specification", "Planted faults that strong tests miss, version A", 0, 410, "bench/control/STRONG.md"),
    ("Numbers copied from the law", "Constants copied wrongly, random draw", 0, 60, "research/reviews/008-law-archive-and-constants.md"),
    ("Specification against the law", "Theorems judged false about the law, nine rounds", FALSE, DRAWN, "research/theorem-checks/"),
    ("Specification against the law", "Rules with a wrong result, fact lists (no sample)", 40, 322, "research/facts/README.md"),
    ("Specification against the law", "Rules wrong or misleading in a real case, one reader", 20, 40, "research/reviews/003-reading-of-the-law.md"),
    ("Specification against the law", "Rules still wrong after their conditions were rewritten", 10, 25, "research/reviews/010-conditions.md"),
]
COUNTS = {(40, 322)}  # not a random sample: no interval
MORE = [
    ("strong tests B miss", 0, 459), ("quick tests A miss", 28, 410), ("quick tests B miss", 39, 459), ("other faults that pass strong tests", 6, 20), ("harmless edits that proofs reject", 68, 74), ("harmless edits that quick tests reject", 5, 46),
    ("planted misreadings that proofs miss", 1, 156), ("freelancer v1", 33, 200), ("freelancer v2", 2, 180), ("freelancer v3", 6, 180), ("freelancer v4", 3, 180),
    ("Florida gaps confirmed", 21, 30), ("Florida settled lines with a gap", 5, 30), ("federal gaps confirmed", 25, 25), ("federal recall", 12, 19), ("federal input label wrong", 13, 40), ("Florida recall", 9, 11),
    ("outside comparison notices", 48, 75), ("any finding", 99, 225), ("first three rounds", sum(k for k, _ in R[:3]), 75), ("last three rounds", sum(k for k, _ in R[6:]), 75)]

def share(k, n):
    lo, hi = interval(k, n)
    return f"{100 * k / n:.0f}% ({100 * lo:.0f} to {100 * hi:.0f})" if 100 * k / n >= 10 else f"{100 * k / n:.1f}% ({100 * lo:.1f} to {100 * hi:.1f})"

INK, SOFT, GRID = "#191919", "#666666", "#e4e4e4"
COLORS = {"GPT-6.3 Astra": "#f47230", "GPT-6.2 Sol": "#f47230", "Claude Opus 5.6": "#257de0", "Claude Sonnet 5.6": "#00b894"}

def svg(w, h, title, body):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" font-family="system-ui, -apple-system, Segoe UI, Roboto, sans-serif" font-size="13">'
            f'<title>{html.escape(title)}</title><rect width="{w}" height="{h}" fill="#ffffff"/>{body}</svg>\n')

def text(x, y, s, fill=INK, anchor="start", extra=""): return f'<text x="{x:.1f}" y="{y:.1f}" fill="{fill}" text-anchor="{anchor}" {extra}>{html.escape(s)}</text>'

def shares_figure():
    left, right, top, step = 400, 740, 34, 30
    at = lambda p: left + (right - left) * p / .7
    y, body, group = top, "", None
    rows = []
    for g, label, k, n, _ in SHARES:
        if g != group: rows.append((None, g)); group = g
        rows.append((label, (k, n)))
    h = top + step * len(rows) + 36
    for t in range(0, 8):
        x = at(t / 10)
        body += f'<line x1="{x:.1f}" x2="{x:.1f}" y1="{top - 8}" y2="{h - 34}" stroke="{GRID}"/>' + text(x, h - 16, f"{10 * t}%", SOFT, "middle")
    group = None
    for label, v in rows:
        mid = y + step / 2
        if label is None:
            group = v
            body += text(8, mid + 5, v, INK, extra='font-weight="600"')
        else:
            k, n = v
            lo, hi = interval(k, n)
            c = "#f47230" if group.startswith("Spec") else "#257de0"
            body += text(8, mid + 4, label, INK) + ("" if (k, n) in COUNTS else f'<line x1="{at(lo):.1f}" x2="{at(hi):.1f}" y1="{mid}" y2="{mid}" stroke="{c}" stroke-width="2"/>') + f'<circle cx="{at(k / n):.1f}" cy="{mid}" r="5" fill="{c}" stroke="#ffffff" stroke-width="2"/>'
            body += text(right + 12, mid + 4, f"{k:,} of {n:,}", SOFT)
        y += step
    return svg(850, h, "Measured error shares with exact 95% intervals: near zero between code and specification and for copied numbers, 12% to 50% between specification and law", body)

def rounds_figure():
    left, top, bottom, gap = 56, 24, 270, 82
    at = lambda p: bottom - (bottom - top) * p / .7
    w = left + gap * 9 + 110
    body = ""
    for t in range(0, 8): body += f'<line x1="{left}" x2="{w - 104}" y1="{at(t / 10):.1f}" y2="{at(t / 10):.1f}" stroke="{GRID}"/>' + text(left - 8, at(t / 10) + 4, f"{10 * t}%", SOFT, "end")
    p = FALSE / DRAWN
    body += f'<line x1="{left}" x2="{w - 104}" y1="{at(p):.1f}" y2="{at(p):.1f}" stroke="{SOFT}" stroke-dasharray="4 4"/>' + text(w - 98, at(p) + 4, f"all rounds: {100 * p:.0f}%", SOFT)
    for i, ((k, n), who) in enumerate(zip(R, READERS)):
        x, (lo, hi) = left + gap * (i + .5), interval(k, n)
        c = COLORS[who]
        body += f'<line x1="{x:.1f}" x2="{x:.1f}" y1="{at(lo):.1f}" y2="{at(hi):.1f}" stroke="{c}" stroke-width="2"/><circle cx="{x:.1f}" cy="{at(k / n):.1f}" r="5" fill="{c}" stroke="#ffffff" stroke-width="2"/>'
        body += text(x + 10, at(k / n) + 4, str(k), INK) + text(x, bottom + 20, f"round {i + 1}", INK, "middle")
        first, second = who.split(" ", 1)
        body += text(x, bottom + 37, first, SOFT, "middle", 'font-size="11"') + text(x, bottom + 51, second, SOFT, "middle", 'font-size="11"')
    return svg(w, bottom + 64, "Share of 25 randomly drawn theorems that are false about the law, by round, with exact 95% intervals and the model that read them", body)

def main():
    figures = {"fig-shares.svg": shares_figure(), "fig-rounds.svg": rounds_figure()}
    if "-write" in sys.argv:
        for name, s in figures.items(): (DOCS / name).write_text(s)
    if "-check" in sys.argv:
        report, bad = (DOCS / "REPORT.md").read_text(), 0
        for name, s in figures.items():
            if (DOCS / name).read_text() != s: print(f"docs/{name}: run tools/reportstats.py -write"); bad += 1
        # In the report a share is written "54 of 225 ... 24% (19 to 30)".
        known, seen = {(k, n) for _, _, k, n, _ in SHARES} | {(k, n) for _, k, n in MORE}, 0
        for m in re.finditer(r"([\d,]+) of ([\d,]+)[^.;|\n]{0,90}?\s(\d+(?:\.\d)?% \([\d.]+ to [\d.]+\))", report):
            k, n = (int(x.replace(",", "")) for x in m.group(1, 2))
            seen += 1
            if (k, n) not in known or (k, n) in COUNTS: print(f"docs/REPORT.md: {m[0]!r}: no such sample in tools/reportstats.py"); bad += 1
            if m[3] != share(k, n): print(f"docs/REPORT.md: {m[0]!r}, expected {share(k, n)}"); bad += 1
        if seen != (n := len(re.findall(r'(?<!")\b\d+(?:\.\d)?% \([\d.]+ to [\d.]+\)', report))): print(f"docs/REPORT.md: {n} intervals, but only {seen} stand beside their counts"); bad += 1
        print(f"reportstats: {seen} intervals and 2 figures compared, {bad} problems")
        sys.exit(1 if bad else 0)
    for g, label, k, n, src in SHARES: print(f"{label}: {k} of {n}, {share(k, n)}   [{src}]")
    for label, k, n in MORE: print(f"{label}: {k} of {n}, {share(k, n)}")
    for who in dict.fromkeys(READERS): print(f"false by {who}: {of(who)[0]} of {of(who)[1]}, {share(*of(who))}")
    p = FALSE / DRAWN
    z = sum(k * (i - 4) for i, (k, _) in enumerate(R)) / math.sqrt(p * (1 - p) * 25 * sum((i - 4)**2 for i in range(9)))
    print(f"trend over rounds (Cochran-Armitage): z = {z:.2f}, two-sided p = {math.erfc(abs(z) / math.sqrt(2)):.2f}")
    s = of("Claude Sonnet 5.6")
    print(f"Sonnet against the others: p = {fisher(s[0], s[1] - s[0], FALSE - s[0], DRAWN - s[1] - FALSE + s[0]):.3f}")
    print(f"update experiment, two of two pairs that differ favor tests, exact sign test: p = {2 * .5**2:.2f}")
    print(f"freelancer version 3 against 4: p = {fisher(6, 174, 3, 177):.2f}")
    power = lambda a, b, n: .5 * math.erfc(-(abs(a - b) / math.sqrt((a * (1 - a) + b * (1 - b)) / n) - 1.96) / math.sqrt(2))
    print(f"power to see a halving from {p:.2f} with 75 against 75 theorems: {power(p, p / 2, 75):.2f}")
    for a, b in ((.24, .12), (.05, .01), (.10, .02)): print(f"per arm for {a} against {b} with 80% power: {math.ceil(7.849 * (a * (1 - a) + b * (1 - b)) / (a - b)**2)}")

if __name__ == "__main__": main()
