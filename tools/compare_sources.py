"""Print the source documents of the constants each kernel rule can reach."""
import json
from lawcheck import norm
from periods import ROOT, Rules

rules = Rules(norm)
params = {p["name"]: p["source"] for p in json.loads((ROOT / "kernel/testdata/params.json").read_text())}
print(json.dumps({
    name: sorted({params[c] for c in rules.reach(name, [None] * len(rules.body[name][0])) if c in params})
    for name in rules.text
}))
