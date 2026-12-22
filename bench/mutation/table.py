#!/usr/bin/env python3
"""Write bench/mutation/RESULTS.md from the result files of lean.py, constants.py and gomut."""
import collections, json, pathlib
HERE = pathlib.Path(__file__).resolve().parent
load = lambda n: json.loads((HERE / n).read_text())
lean, a, b, consts = load("lean.json"), load("teama.json"), load("teamb.json"), load("constants.json")
unseen = load("lean-unseen.json")
OPS = ["wrong constant", "wrong variable", "plus/minus", "min/max", "boundary by one", "branches swapped", "wrong rounding", "number off by one", "legal constant changed"]
md = ["<!-- Written by bench/mutation/table.py. Do not edit. -->", "# Planted faults", "",
      "One small fault at a time is put into the code; then the checks run. A fault is **visible** if it changes at least one answer on our probe inputs (600 per Lean rule, 100,000 per Go function). A visible fault that no check "
      "rejects is **missed**.", "",
      "**The rows do not compare proofs with tests.** The Lean faults are a sample from the whole library, the Go faults are all we could generate for 18 functions, and the kinds of fault differ. The Go tests took about four minutes to write, the proofs far longer. "
      "After the first run ([`lean-first-run.json`](lean-first-run.json)) we added theorems for faults that had been missed, so a later run of the same faults checks those repairs and is not a new measurement.", "",
      "| Code | Faults planted | Not compiled | No difference seen: accepted | No difference seen: rejected | Visible | Caught | Missed | Missed, share |", "|---|---:|---:|---:|---:|---:|---:|---:|---:|"]


def split(ms, caught):
    c = collections.Counter()
    for m in ms:
        if m["outcome"] in ("invalid",): c["invalid"] += 1
        elif not m["changed"]: c["rejected" if m["outcome"] in caught else "harmless"] += 1
        else:
            c["real"] += 1
            c["caught" if m["outcome"] in caught else "missed"] += 1
    return c


def row(name, ms, caught):
    c = split(ms, caught)
    md.append(f"| {name} | {len(ms):,} | {c['invalid']} | {c['harmless']} | {c['rejected']} | {c['real']:,} | {c['caught']:,} | {c['missed']} | {100 * c['missed'] / max(1, c['real']):.1f}% |")


PROOF, TESTS = {"proof", "safety"}, {"tests", "timeout"}
row("Proved rules: checked by their theorems", lean, PROOF)
row("Conventional version A: checked by its tests", a, TESTS)
row("Conventional version B: checked by its tests", b, TESTS)
alarms = [m for m in lean if m["outcome"] == "proof" and not m["changed"]]
shaky = [m for m in lean if m["outcome"] in ("timeout", "killed")]
new = split(unseen, PROOF)
md += ["", f"**New faults after the repairs.** {len(unseen)} further faults that are in neither earlier run ([`lean-unseen.json`](lean-unseen.json)): {new['invalid']} did not compile, {new['harmless'] + new['rejected']} changed no probed answer, "
       f"{new['real']} were visible and {new['missed']} of them were missed. This is a new measurement of the repaired theorems."]
md += ["", "**Strong tests.** A separate agent then wrote the best conventional test suite it could for the same two versions, with 181 tests and an exact second calculation ([report](../control/STRONG.md)). It misses none of the faults in versions A and B that change an answer: the 406 and 455 that our probes see, and 4 more in each that its author showed to be real (410 and 459 by that count); "
       "the quick tests missed 28 and 39 of these. Its author had seen the planted faults that the quick tests missed. **Neither the strong tests nor the proofs missed a visible fault of the planted kinds.** “Caught” does not mean the same on the two sides: a proof fails when Lean can no longer build it, and that also happens for harmless edits. Proofs rejected 68 of the 74 changes for which no probe showed a difference, the quick tests 5 of 46. A refused build is not always a wrong answer, but it is a real signal: a statement about the code no longer holds. [Review 004](../../research/reviews/004-additions.md) then planted 20 faults of other kinds in the ordinary versions. 6 passed the strong tests: shared state, a clock, floating point, an ignored argument and two unusual pay periods. Of these 20, the 12 that can be written in the rule language all broke the build; so did 5 of 5 harmless edits."]
md += ["", f"Of the faults in the proved rules, {sum(m['outcome'] == 'safety' for m in lean)} passed the theorems of their file but failed the overflow and range check. {len(alarms)} changes were "
       f"rejected although no probe showed a different answer. **Some of these are real faults that the probes missed**, others change nothing: we did not sort them. An example of the first kind raises the limit for a large employer from 50 to 51 "
       f"employees, which matters only at an average of exactly 50. An example of the second lengthens a table by an entry that is never read. {len(shaky)} checks gave no verdict (time or memory) and count as missed.", "",
       "## By kind of fault (missed / visible)", "", "| Fault | Proved rules | Version A | Version B |", "|---|---:|---:|---:|"]
for op in OPS:
    cells = []
    for ms, caught in ((lean, PROOF), (a, TESTS), (b, TESTS)):
        c = split([m for m in ms if m["op"] == op], caught)
        cells.append(f"{c['missed']} / {c['real']}" if c["real"] else "–")
    md.append(f"| {op} | {' | '.join(cells)} |")
md += ["", "## Wrong legal constants in the proved kernel", "", "Many theorems use constants by name and cannot notice a wrong number. `tools/lawcheck.py` compares each number with its quote. Here one number at a time is changed in the exported list while **its quote stays the same**. This measures that comparison. It does not cover somebody who picks the wrong passage and quotes it correctly. \"Wrong row\" means the value of another constant with the same unit, possibly from another tax.", "",
       "| Fault | Planted | Caught | Missed |", "|---|---:|---:|---:|"]
for op in ("off by one", "digits swapped", "wrong row"):
    ms = [m for m in consts if m["op"] == op]
    k = sum(m["caught"] for m in ms)
    md.append(f"| {op} | {len(ms):,} | {k:,} | {len(ms) - k} |")
md += ["", "The missed ones quote a table line with several numbers, where the quote alone cannot say which column is meant.", "", "## By file", "", "| Lean file | Planted | Visible | Missed |", "|---|---:|---:|---:|"]
for f in dict.fromkeys(m["file"] for m in lean):
    c = split([m for m in lean if m["file"] == f], PROOF)
    md.append(f"| {f.removeprefix('TaxKernel/')} | {sum(m['file'] == f for m in lean)} | {c['real']} | {c['missed']} |")
bad = [m for m in lean if m["changed"] and m["outcome"] not in PROOF | {"invalid"}]
if bad:
    md += ["", "## Missed faults in the proved rules", ""] + [f"- {m['file']}:{m['line']} `{m['rule']}`, {m['op']}: `{m['from']}` → `{m['to']}` ({m['outcome']}{'; ' + m['why'] if m.get('why') else ''})" for m in bad]
md += ["", "Limits: the faults are small and of nine kinds. In Lean at most 120 per file were tried, chosen at random; in Go all generated ones. Only the theorems of the changed file and the overflow check ran, not those of other files. The tests of the conventional versions are what an agent wrote in about four minutes "
       "when asked for the usual tests.", ""]
(HERE / "RESULTS.md").write_text("\n".join(md))
