#!/usr/bin/env python3
"""Draw theorems for a check against the law: python3 tools/drawtheorems.py ROUND [HOW_MANY]

Population: every theorem in proofs/PROOF_NOTES.md that cites a law, less those that an earlier round has judged (research/theorem-checks/round-*.json).
The draw uses the round number as seed, so anyone can repeat it on the same commit. Prints name, title and the place in the Lean source.
"""
import json
import pathlib
import random
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


def population():
    where = {}
    for f in sorted((ROOT / "proofs").rglob("*.lean")):
        if ".lake" in f.parts:
            continue
        for i, line in enumerate(f.read_text().splitlines(), 1):
            if m := re.match(r"theorem ([\w.']+)", line):
                where.setdefault(m[1], f"{f.relative_to(ROOT)}:{i}")
    out = {}
    for block in re.split(r"^### ", (ROOT / "proofs/PROOF_NOTES.md").read_text(), flags=re.M)[1:]:
        law = re.search(r"\*\*Law:\*\*\s*(.+)", block)
        name = re.search(r"^theorem ([\w.']+)", block, flags=re.M)
        if law and name and not law[1].lower().startswith("none") and name[1] in where:
            out[name[1]] = (block.splitlines()[0], where[name[1]])
    return out


def main():
    round_, count = int(sys.argv[1]), int(sys.argv[2]) if len(sys.argv) > 2 else 25
    all_ = population()
    done = set()
    for f in sorted((ROOT / "research/theorem-checks").glob("round-*.json")):
        if f.stem != f"round-{round_:02d}":
            done |= {x["theorem"] for x in json.loads(f.read_text())}
    left = sorted(set(all_) - done)
    print(f"# {len(all_)} theorems cite a law, {len(all_) - len(left)} judged before, {len(left)} left")
    for name in sorted(random.Random(round_).sample(left, min(count, len(left)))):
        print(name, all_[name][1], all_[name][0], sep="\t")


if __name__ == "__main__":
    main()
