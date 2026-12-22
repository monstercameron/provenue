#!/usr/bin/env python3
"""Compare the kernel with the independent specifications of the 20 hard rules (reference.py).

usage: python3 bench/hard20/compare.py [points per rule] [--all]

--all keeps the impossible inputs listed in VALID and writes nothing.

Points: half of all arguments sit within two units of a number that appears in the independent program (as written, and times 100), the rest are spread over orders of magnitude."""
import ast, json, pathlib, random, subprocess, sys

HERE = pathlib.Path(__file__).parent
sys.path.insert(0, str(HERE))
import reference
from fractions import Fraction

ALL = '--all' in sys.argv
N = next((int(a) for a in sys.argv[1:] if a.isdigit()), 50_000)
tree = ast.parse((HERE / "reference.py").read_text())
numbers = lambda node: {n.value for n in ast.walk(node) if isinstance(n, ast.Constant) and type(n.value) is int}
tables = {t.id: numbers(a.value) for a in tree.body if isinstance(a, ast.Assign) for t in a.targets if isinstance(t, ast.Name)}
funcs = {f.name: f for f in tree.body if isinstance(f, ast.FunctionDef)}


def edges(name):
    f, out = funcs[name], set()
    for n in ast.walk(f):
        if isinstance(n, ast.Name):
            out |= tables.get(n.id, set())
            if n.id in funcs and n.id != name:
                out |= edges(n.id)
    return out | numbers(f)


def draw(r, i, es):
    lo, hi = i["min"], i["max"]
    if hi - lo < 64:
        return r.randint(lo, hi)
    if r.random() < .5:
        return min(hi, max(lo, r.choice(es) * r.choice((1, 100)) + r.randint(-2, 2)))
    v = r.randrange(10 ** r.randint(1, len(str(hi)))) * (-1 if lo < 0 and r.random() < .25 else 1)
    return min(hi, max(lo, v))


# Inputs that describe an impossible or excluded case. They are counted, and then the comparison is repeated without them.
# Found after the first comparison, by reading each kind of difference; the first result (without these) is kept in compare-first.txt.
VALID = {
    "FloridaApportionmentFraction": lambda a: a[0] <= a[1] and a[2] <= a[3] and a[4] <= a[5] and a[1] + a[3] + a[5] > 0,  # the Florida part is at most the total
    "FloridaPropertyInstallment": lambda a: a[0] > 10_000,  # the plan is only for taxes above $100; the kernel says so in its description, the reference returns 0
    "FederalIncomeTaxWithheldWholeDollars": lambda a: a[7] % 100 == 0,  # extra withholding asked for in whole dollars
    "LateReturnPenalty": lambda a: a[2] > 0 or not a[4],  # "more than 60 days late" with zero months late
}

def amt(m, r, c, s):  # the input read as the amount before the addition for married persons filing separately, section 55(d)(3)
    return reference.IndividualAlternativeMinimumTax(m + (min(7_010_000, Fraction(max(0, m - 64_020_000), 2)) if s == 3 else 0), r, c, s)


def beat(m, r, c, research, other, bank):  # 80% of the housing and energy credits rounded to the cent before it is used
    target = Fraction(m * (115 if bank else 105), 1000)
    excess = lambda keep: max(0, target - max(0, r - max(0, c - keep)))
    return reference._round(excess(research + reference._round(Fraction(4, 5) * min(reference._round(excess(research)), other))))


# One changed reading for each rule that still differs. If no difference is left, that reading is the whole explanation.
READINGS = {
    "WineProducerCredit": ("gallons first rounded to a tenth, 26 U.S.C. 5041(d)", lambda g, k: reference.WineProducerCredit((2 * g + 10) // 20 * 10, k)),
    "BalHarbourResortTaxLatePenalty": ("each 10% penalty rounded by itself", lambda t, l: l * reference._round(Fraction(t, 10))),
    "IndividualAlternativeMinimumTax": ("married-separate addition still to be made", amt),
    "BaseErosionTax": ("80% of the protected credits rounded to the cent", beat),
}

# Inputs that a rule got after the task was written, with the value that gives the question of the task.
LATER = {"WineProducerCredit": [0], "FloridaApportionmentFraction": [0, 0, 0], "FloridaPropertyInstallment": [0], "MiamiDadeUtilityTaxFuelOil": [0],
         "FederalIncomeTaxWithheldWholeDollars": [0], "MisclassifiedWorkerTax": [0],
         "SmallEmployerHealthCredit": [0, 10**12, 10**12]}  # 2026, and limits by state help and payroll tax that do not bind

rnd = random.Random(20261222)
rows, lines = [], []
for t in json.loads((HERE / "TASK.json").read_text()):
    es = sorted(edges(t["name"]))
    for _ in range(N):
        rows.append((t["name"], [draw(rnd, i, es) for i in t["inputs"]]))
got = subprocess.run(["go", "run", "./bench/hard20/eval"], cwd=HERE.parent.parent, input="\n".join(f"{n} {' '.join(map(str, a + LATER.get(n, [])))}" for n, a in rows), text=True, capture_output=True, check=True).stdout.split()
stats = {}
for (n, a), g in zip(rows, got, strict=True):
    s = stats.setdefault(n, {"points": 0, "refused": 0, "outside": 0, "differ": 0, "largest": 0, "examples": []})
    s["points"] += 1
    if g == "error":
        s["refused"] += 1
        continue
    if not ALL and n in VALID and not VALID[n](a):
        s["outside"] += 1
        continue
    want = reference.RULES[n](*a)
    if n in READINGS and int(g) != READINGS[n][1](*a):
        s["differ_under_other_reading"] = s.get("differ_under_other_reading", 0) + 1
    if int(g) != want:
        s["differ"] += 1
        if abs(int(g) - want) > s["largest"]:
            s["largest"] = abs(int(g) - want)
        if len(s["examples"]) < 400:
            s["examples"].append([a, int(g), want])
for n, s in stats.items():
    s["examples"] = sorted(s["examples"], key=lambda e: (sum(map(abs, e[0]))))[:4]
    print(f"{n:42} {s['points']:7} refused {s['refused']:4} left out {s['outside']:6} differ {s['differ']:6} largest {s['largest']}")
    if n in READINGS:
        print(f"      differences left if read as '{READINGS[n][0]}': {s.get('differ_under_other_reading', 0)}")
    for e in s["examples"]:
        print("     ", e)
for n, s in stats.items():
    s["compared"] = s["points"] - s["refused"] - s["outside"]
none = [n for n, s in stats.items() if s["compared"] == 0]
if none:
    sys.exit(f"nothing was compared for {none}: the rule has other inputs now, see LATER")
# The property tax: the reference returns every levy except the schools', the kernel rule only the county's. Compare the matching sum of three kernel rules.
pts = [(rnd.randrange(10 ** rnd.randint(1, 12)), rnd.randrange(38)) for _ in range(N)]
ask = "\n".join(f"PropertyTaxCounty2025 {v} {a}\nPropertyTaxCity2025 {v} {a}\nPropertyTaxRegional2025 {v}" for v, a in pts)
g = list(map(int, subprocess.run(["go", "run", "./bench/hard20/eval"], cwd=HERE.parent.parent, input=ask, text=True, capture_output=True, check=True).stdout.split()))
gaps = [abs(sum(g[3 * i:3 * i + 3]) - reference.PropertyTaxCounty2025(v, a)) for i, (v, a) in enumerate(pts)]
stats["PropertyTaxCounty2025"]["same_levies_largest_gap"] = max(gaps)
print("property tax, county + city + regional rules against the reference: largest gap", max(gaps), "cents (each levy is rounded by itself)")
ALL or (HERE / "compare.json").write_text(json.dumps(stats, indent=1) + "\n")
