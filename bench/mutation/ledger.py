#!/usr/bin/env python3
"""Plant the nine wrong ledgers of review 011 and see whether tools/ledger.py notices them. All nine passed the first version of the tool."""
import copy, json, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import ledger

GOOD = json.loads((ROOT / "research/ledger/fl-212.05.json").read_text())

def first(d, fate, part="entries"): return next(e for e in d[part] if e["fate"] == fate)
def one_line(d): d["entries"], d["outside"], d["last"] = [dict(d["entries"][0], lines=[d["first"]] * 2)], [], d["first"]
def no_rule(d): first(d, "gap")["case"]["rule"] = "NoSuchKernelRule"
def no_args(d): first(d, "gap")["case"]["args"] = []
def bad_args(d): e = first(d, "gap")["case"]; e["args"] = [-1, "text", None][:len(e["args"])]
def same(d): e = first(d, "gap")["case"]; e["law"] = e["gives"]
def invented(d): first(d, "gap", "outside")["case"]["quote"] = "words that stand nowhere in the law"
def empty_note(d): first(d, "condition")["note"] = "…"
def no_outside(d): d["outside"] = []
def blank_quote(d): d["outside"][0]["quote"] = "   "
PLANTS = [one_line, no_rule, no_args, bad_args, same, invented, empty_note, no_outside, blank_quote]
KNOWN_MISSES = {"no_outside"}

known, conditions, pinned = ledger.rules(), {}, ledger.sections()
for c in json.loads((ROOT / "kernel/testdata/conditions.json").read_text()): conditions.setdefault(c["rule"], []).append(c["text"])
with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp) / "fl-212.05.json"
    def problems(d): path.write_text(json.dumps(d)); return ledger.check(path, known, conditions, pinned)[1]
    if problems(GOOD): sys.exit("the unchanged ledger has problems")
    missed = set()
    for plant in PLANTS:
        d = copy.deepcopy(GOOD); plant(d); bad = problems(d)
        print(f"{plant.__name__}: {'noticed: ' + bad[0] if bad else 'NOT noticed'}")
        if not bad: missed.add(plant.__name__)
print(f"{len(PLANTS) - len(missed)} of {len(PLANTS)} noticed")
sys.exit(missed != KNOWN_MISSES)
