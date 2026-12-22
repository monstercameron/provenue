"""Turn the scored runs into bench/update2027/results.json and the tables of RESULTS.md.

Usage: python3 tables.py RUNS_DIRECTORY   (holds result-01.json ... result-18.json)
Then the tables in RESULTS.md between the markers are replaced. Home directories and session names are left out.
"""
import json
import pathlib
import statistics
import sys

HERE = pathlib.Path(__file__).resolve().parent.parent
ARM = {"P": "proofs", "S": "strong tests"}


def load(folder):
    runs = []
    for n in range(1, 24):
        p = folder / f"result-{n:02d}.json"
        if not p.exists():
            continue
        r = json.loads(p.read_text())
        f = r["score"]["functions"]
        a = r["audit"]
        runs.append({
            "run": n, "pair": r["pair"], "task": r["task"], "model": r["model"], "arm": r["arm"], "version": r["version"],
            # The design: a package that cannot be built from its sources has 18 wrong functions. The delivered Go is scored as well.
            "built": r["score"]["built"] and (r.get("rebuild") or {"ok": True})["ok"], "wrong": sorted(k for k, v in f.items() if v["wrong"] or not (r.get("rebuild") or {"ok": True})["ok"]),
            "wrong in the delivered Go": sorted(k for k, v in f.items() if v["wrong"]), "replaces": r.get("replaces"),
            "points": sum(v["Points"] for v in f.values()), "wrong points": sum(v["Wrong"] for v in f.values()),
            "own checks pass": r["check"]["passed"], "rebuilt from sources": (r.get("rebuild") or {}).get("ok"),
            "minutes": a["minutes"], "tokens written": a["tokens"]["written"], "tokens read": a["tokens"]["read new"], "tokens read again": a["tokens"]["read again"],
        })
    return runs


def table(head, rows):
    return "\n".join(["| " + " | ".join(head) + " |", "|" + "|".join("---" if i < 1 else "---:" for i in range(len(head))) + "|"] + ["| " + " | ".join(str(c) for c in r) + " |" for r in rows])


def main():
    runs = load(pathlib.Path(sys.argv[1]))
    (HERE / "results.json").write_text(json.dumps(runs, indent=1) + "\n")
    pairs = {}
    replaced = {r["replaces"] for r in runs if r["replaces"]} | {13}  # run 13 read this repository; see the deviations in DESIGN.md
    for r in runs:
        if r["run"] in replaced:
            continue
        pairs.setdefault(r["pair"], {})[r["arm"]] = r
    rows, dm, dt = [], [], []
    for n, p in sorted(pairs.items(), key=lambda x: (x[1]["P"]["task"] != "real", x[1]["P"]["model"] != "strong", x[0])):
        a, b = p["P"], p["S"]
        dm.append(a["minutes"] / b["minutes"])
        dt.append(a["tokens written"] / b["tokens written"])
        rows.append([f"{n} (runs {min(a['run'], b['run'])}, {max(a['run'], b['run'])})", a["task"], a["model"], len(a["wrong"]), len(b["wrong"]), a["minutes"], b["minutes"], f"{a['tokens written']:,}", f"{b['tokens written']:,}"])
    out = table(["Pair", "Task", "Model", "Wrong of 18, proofs", "Wrong of 18, tests", "Minutes, proofs", "Minutes, tests", "Tokens written, proofs", "Tokens written, tests"], rows)
    out += f"\n\nProofs divided by tests, median of the pairs: minutes {statistics.median(dm):.2f} (from {min(dm):.2f} to {max(dm):.2f}), tokens written {statistics.median(dt):.2f} (from {min(dt):.2f} to {max(dt):.2f})."
    out += f"\n\nAll runs together: {sum(r['points'] for r in runs):,} answers compared, {sum(r['wrong points'] for r in runs):,} wrong; {sum(r['own checks pass'] for r in runs)} of {len(runs)} runs passed their own checks."
    p = HERE / "RESULTS.md"
    if p.exists():
        s = p.read_text()
        i, j = s.index("<!-- tables -->") + len("<!-- tables -->"), s.index("<!-- end of tables -->")
        p.write_text(s[:i] + "\n" + out + "\n" + s[j:])
    print(out)


main()
