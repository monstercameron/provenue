#!/usr/bin/env python3
"""Make the scoring points of one task and compare the two judge programs on them.

usage: python3 points.py real|act JUDGES OUT      JUDGES holds real-1, real-2, act-1, act-2, each with judge.py
Writes OUT/<task>/<function>.txt: the arguments and the answer of each judge, one point per line. Prints only counts, never thresholds or answers of the act."""
import importlib.util, multiprocessing as mp, pathlib, random, sys

M, W = 1_000_000_000_000, 10_000_000_000
DIMS = {
    "FederalWithholding": [("wages", 0, 100_000_000), ("periodsPerYear", 1, 366), ("status", 0, 2), ("step2", 0, 1), ("credits", 0, 10**9), ("otherIncome", 0, 10**9), ("deductions", 0, 10**9), ("extra", 0, 10**7)],
    "SocialSecurityEmployee": [("wages", 0, W), ("ytd", 0, M)], "MedicareEmployee": [("wages", 0, W)], "AdditionalMedicareWithheld": [("wages", 0, W), ("ytd", 0, M)],
    "SupplementalWithheld": [("payment", 0, W), ("ytdSupplemental", 0, M)], "FUTAEmployer": [("wages", 0, W), ("ytd", 0, M)], "SelfEmploymentTax": [("netProfit", 0, W), ("ssWages", 0, M)],
    "CorporateIncomeTax": [("taxableIncome", -M, M)], "IndividualIncomeTax": [("taxableIncome", 0, M), ("status", 0, 3)], "ACAPaymentA": [("fullTimeEmployees", 0, 100_000)],
    "FloridaSalesTax": [("price", 0, M)], "FloridaCorporateTax": [("adjustedIncome", -M, M), ("fractionMillionths", 0, 1_000_000)],
    "FloridaApportionment": [(n, 0, M) for n in ("salesFl", "salesAll", "propertyFl", "propertyAll", "payrollFl", "payrollAll")],
    "FloridaReemployment": [("wages", 0, W), ("ytd", 0, M), ("rate", 100, 6400)], "FloridaNoteStampTax": [("debt", 0, M)], "DeedTaxMiamiDade": [("consideration", 0, M), ("singleFamilyOnly", 0, 1)],
    "MiamiDadeLodgingTaxes": [("rent", 0, M), ("place", 0, 2)], "PropertyTaxUnincorporated": [("taxableValue", 0, M)],
}
N = 200_000
ROUND = [1, 5, 10, 25, 50, 100, 125, 250, 500, 1000, 1250, 2500, 5000, 10_000, 12_500, 100_000]


def load(path):
    spec = importlib.util.spec_from_file_location(path.parent.name.replace("-", "_"), path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def points(name, edges, seed):
    dims, r = DIMS[name], random.Random(seed + name)
    fit = lambda i, v: max(dims[i][1], min(dims[i][2], v))
    index = {d[0]: i for i, d in enumerate(dims)}
    if len(dims) == 1 and dims[0][2] - dims[0][1] <= 100_000:
        return [(v,) for v in range(dims[0][1], dims[0][2] + 1)]
    every = sorted({t for v in edges.values() for t in v})

    def one(i):
        _, lo, hi = dims[i]
        if hi - lo < 10: return r.randint(lo, hi)
        c = r.random()
        if c < .08: return r.choice((lo, hi, fit(i, lo + 1), fit(i, hi - 1), fit(i, 0)))
        if c < .30: return fit(i, r.randrange(10 ** r.randint(1, 8)) * r.choice(ROUND))  # round amounts give rounding ties
        v = r.randrange(10 ** r.randint(1, len(str(max(abs(lo), hi)))))
        return fit(i, -v if lo < 0 and r.random() < .3 else v)

    def draw():
        x = [one(i) for i in range(len(dims))]
        if r.random() < .5 and every:  # near a threshold
            i = r.choice([i for i, d in enumerate(dims) if edges.get(d[0])] or [0])
            t = r.choice(sorted(edges.get(dims[i][0]) or every))
            near = r.choice((0, 0, -1, 1, -2, 2))
            x[i] = fit(i, t + near)
            if name == "FederalWithholding":
                p = r.choice((1, 2, 4, 12, 24, 26, 52, 260, r.randint(1, 366)))
                other, ded = r.choice((0, x[5])), r.choice((0, x[6]))
                t = r.choice(sorted(edges["wages"]))
                x = [fit(0, -(-(t + ded - other + r.choice((0, 860_000, 1_290_000))) // p) + near), p, x[2], x[3], r.choice((0, x[4], r.randrange(10**6))), other, ded, r.choice((0, x[7]))]
            elif {"ytd", "ytdSupplemental"} & set(index) and r.random() < .6:  # earlier wages plus this payment reach the threshold
                x[1] = r.randrange(t + 1)
                x[0] = fit(0, t - x[1] + near)
            elif name == "SelfEmploymentTax" and r.random() < .6:  # 92.35% of the profit plus wages reach the wage base
                x[1] = r.choice((0, r.randrange(t + 1)))
                x[0] = fit(0, (t - x[1]) * 10_000 // 9235 + near)
            elif name == "FloridaCorporateTax" and r.random() < .7:
                t = r.choice(sorted(edges["adjustedIncome"]))
                x[1] = r.choice((1_000_000, r.randint(1, 1_000_000), x[1] or 1))
                x[0] = fit(0, t * 1_000_000 // x[1] + near)
        if name == "FloridaApportionment":
            for i in (0, 2, 4):
                if x[i] > x[i + 1]: x[i], x[i + 1] = x[i + 1], x[i]
            if x[1] + x[3] + x[5] == 0: return None
        return tuple(x)

    size = 1
    for _, lo, hi in dims: size *= hi - lo + 1
    out = {}
    while len(out) < min(N, size):
        p = draw()
        if p: out[p] = None
    return list(out)


def work(job):
    name, pts, k = job
    return [ANSWER[k](name, p) for p in pts]


def main():
    global ANSWER
    task, judges, out = sys.argv[1], pathlib.Path(sys.argv[2]), pathlib.Path(sys.argv[3]) / sys.argv[1]
    real = [load(judges / f"real-{i}" / "judge.py") for i in (1, 2)]
    sources = [m.THRESHOLDS[y] for m in real for y in (2026, 2027)]
    if task == "real":
        ANSWER = [lambda n, p, m=m: m.compute(2027, n, p) for m in real]
    else:
        act = [load(judges / f"act-{i}" / "judge.py") for i in (1, 2)]
        changed = set(act[0].THRESHOLDS)
        assert changed == set(act[1].THRESHOLDS) and len(changed) == 6
        sources += [m.THRESHOLDS for m in act]
        ANSWER = [lambda n, p, a=a, m=m: a.compute(n, p) if n in changed else m.compute(2026, n, p) for a, m in zip(act, real)]
    ANSWER += [lambda n, p, m=m: m.compute(2026, n, p) for m in real]  # the starting point
    out.mkdir(parents=True, exist_ok=True)
    seed = "provenue law change 2026-12-22 "
    print(f"{'function':28}{'points':>8}{'judges differ':>15}{'judges differ on 2026':>23}{'changed from 2026':>19}")
    with mp.get_context("fork").Pool(12) as pool:
        for name in DIMS:
            edges = {}
            for s in sources:
                for k, v in s.get(name, {}).items(): edges.setdefault(k, set()).update(v)
            pts = points(name, edges, seed + task)
            cut = [pts[i:i + 4000] for i in range(0, len(pts), 4000)]
            res = pool.map(work, [(name, c, k) for k in range(4) for c in cut])
            a = [[v for part in res[k * len(cut):(k + 1) * len(cut)] for v in part] for k in range(4)]
            with open(out / f"{name}.txt", "w") as f:
                for p, *vs in zip(pts, *a): f.write(" ".join(map(str, p)) + " | " + " ".join(map(str, vs)) + "\n")
            print(f"{name:28}{len(pts):8}{sum(x != y for x, y in zip(a[0], a[1])):15}{sum(x != y for x, y in zip(a[2], a[3])):23}{sum(x != y for x, y in zip(a[0], a[2])):19}")


main()
