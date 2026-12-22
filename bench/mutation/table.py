#!/usr/bin/env python3
"""Write bench/mutation/RESULTS.md from the result files of lean.py, constants.py and gomut."""
import collections, json, pathlib
HERE = pathlib.Path(__file__).resolve().parent
load = lambda n: json.loads((HERE / n).read_text())
lean, a, b, consts = load("lean.json"), load("teama.json"), load("teamb.json"), load("constants.json")
OPS = ["wrong constant", "wrong variable", "plus/minus", "min/max", "boundary by one", "branches swapped", "wrong rounding", "number off by one", "legal constant changed"]
md = ["<!-- Written by bench/mutation/table.py. Do not edit. -->", "# Planted faults", "",
      "One small fault at a time is put into the code; then the checks run. A fault is **real** if it changes at least one answer on many probe inputs. A real fault that no check "
      "rejects is **missed**.", "", "| Code | Faults planted | Not compiled | Change no answer seen | Real | Caught | Missed | Missed, share |", "|---|---:|---:|---:|---:|---:|---:|---:|"]


def split(ms, caught):
    c = collections.Counter()
    for m in ms:
        if m["outcome"] in ("invalid",): c["invalid"] += 1
        elif not m["changed"]: c["harmless"] += 1
        else:
            c["real"] += 1
            c["caught" if m["outcome"] in caught else "missed"] += 1
    return c


def row(name, ms, caught):
    c = split(ms, caught)
    md.append(f"| {name} | {len(ms):,} | {c['invalid']} | {c['harmless']} | {c['real']:,} | {c['caught']:,} | {c['missed']} | {100 * c['missed'] / max(1, c['real']):.1f}% |")


for m in a + b:  # a failing test shows a changed answer even if the probe inputs missed it
    m["changed"] = m["changed"] or m["outcome"] == "tests"
PROOF, TESTS = {"proof", "safety"}, {"tests", "timeout"}
row("Proved rules: checked by their theorems", lean, PROOF)
row("Conventional version A: checked by its tests", a, TESTS)
row("Conventional version B: checked by its tests", b, TESTS)
alarms = [m for m in lean if m["outcome"] == "proof" and not m["changed"]]
shaky = [m for m in lean if m["outcome"] in ("timeout", "killed")]
md += ["", f"Of the faults in the proved rules, {sum(m['outcome'] == 'safety' for m in lean)} passed the theorems of their file but failed the overflow and range check. {len(alarms)} harmless changes were "
       f"rejected as well: a false alarm costs work but hides nothing. {len(shaky)} checks gave no verdict (time or memory) and count as missed.", "",
       "## By kind of fault (missed / real)", "", "| Fault | Proved rules | Version A | Version B |", "|---|---:|---:|---:|"]
for op in OPS:
    cells = []
    for ms, caught in ((lean, PROOF), (a, TESTS), (b, TESTS)):
        c = split([m for m in ms if m["op"] == op], caught)
        cells.append(f"{c['missed']} / {c['real']}" if c["real"] else "–")
    md.append(f"| {op} | {' | '.join(cells)} |")
md += ["", "## Wrong legal constants in the proved kernel", "", "Theorems speak about constants by name, so a wrong number is caught by `tools/lawcheck.py`, which compares each one with its quote in the archived law.", "",
       "| Fault | Planted | Caught | Missed |", "|---|---:|---:|---:|"]
for op in ("off by one", "digits swapped", "wrong row"):
    ms = [m for m in consts if m["op"] == op]
    k = sum(m["caught"] for m in ms)
    md.append(f"| {op} | {len(ms):,} | {k:,} | {len(ms) - k} |")
md += ["", "The missed ones quote a table line with several numbers, where the quote alone cannot say which column is meant.", "", "## By file", "", "| Lean file | Planted | Real | Missed |", "|---|---:|---:|---:|"]
for f in dict.fromkeys(m["file"] for m in lean):
    c = split([m for m in lean if m["file"] == f], PROOF)
    md.append(f"| {f.removeprefix('TaxKernel/')} | {sum(m['file'] == f for m in lean)} | {c['real']} | {c['missed']} |")
bad = [m for m in lean if m["changed"] and m["outcome"] not in PROOF | {"invalid"}]
if bad:
    md += ["", "## Missed faults in the proved rules", ""] + [f"- {m['file']}:{m['line']} `{m['rule']}`, {m['op']}: `{m['from']}` → `{m['to']}` ({m['outcome']}{'; ' + m['why'] if m.get('why') else ''})" for m in bad]
md += ["", "Limits: the faults are small and of nine kinds; at most 120 per file were tried, chosen at random. The tests of the conventional versions are what an agent wrote in about four minutes "
       "when asked for the usual tests; a team that aims for a high mutation score would do better.", ""]
(HERE / "RESULTS.md").write_text("\n".join(md))
