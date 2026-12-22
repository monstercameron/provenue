#!/usr/bin/env python3
"""Write cases.jsonl: one case per cell of the IRS Publication 15-T (2026) wage bracket tables. Fails if the parse is not clean.

Then re-derive every cell from the IRS percentage method under several rounding hypotheses and print how many cells disagree
(this is the evidence for the rounding rule quoted in README.md; the expected values themselves are always the printed ones)."""
import json, math, os, sys
from collections import Counter, defaultdict
from fractions import Fraction as F
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode = True
from p15t import HERE, N, bracket_tables, percentage_tables
MFJ, S, H = "Married Filing Jointly", "Single or Married Filing Separately", "Head of Household"
CODE = {MFJ: "married_jointly", S: "single_or_married_separately", H: "head_of_household"}
COLS = [(MFJ, False), (MFJ, True), (H, False), (H, True), (S, False), (S, True)]
def dec(x, places=2):
    q = x * 10**places; assert q.denominator == 1, x
    s = f"{int(q):0{places + 1}d}"; return f"{s[:-places]}.{s[-places:]}"
rows = list(bracket_tables()); groups = defaultdict(list)
for r in rows: groups[r["form"], r["period"], r["status"]].append(r)
assert len(groups) == 15, "5 periods x (one 2020+ table, two 2019- tables)"
for k, g in groups.items():
    assert g[0]["lo"] == 0, k
    for a, b in zip(g, g[1:]):
        assert a["hi"] == b["lo"], (k, "brackets not contiguous", a["hi"], b["lo"])
        assert all(x <= y for x, y in zip(a["values"], b["values"])), (k, "column not monotone", b["lo"])
    if k[0] == "2019-": assert all(all(x >= y for x, y in zip(r["values"], r["values"][1:])) for r in g), (k, "more allowances, more tax")
def cells():
    for r in rows:
        for i, v in enumerate(r["values"]):
            if r["form"] == "2020+": yield r, *COLS[i], 0, v
            else: yield r, MFJ if r["status"] == "MARRIED" else S, False, i, v
unit = lambda r: F(1, 10) if r["period"] == "DAILY" else F(1)
out = []
for r, st, cb, al, v in cells():
    mid = (r["lo"] + r["hi"]) / 2; new = r["form"] == "2020+"; u = unit(r); per = r["period"].lower()
    inp = {"form_w4": "2020_or_later" if new else "2019_or_earlier", "pay_period": per, "pay_periods_per_year": N[r["period"]],
           "filing_status": CODE[st] if new else {"MARRIED": "married", "SINGLE": "single"}[r["status"]],
           "wages_usd": dec(mid), "bracket_at_least_usd": dec(r["lo"]), "bracket_less_than_usd": dec(r["hi"])}
    if new: inp |= {"step2_checkbox": cb, "step3_credits_usd": "0.00", "step4a_other_income_usd": "0.00", "step4b_deductions_usd": "0.00", "step4c_extra_usd": "0.00"}
    else: inp |= {"allowances": al, "extra_withholding_usd": "0.00"}
    inp["round_result_half_up_to_usd"] = dec(u)
    col = f"{inp['filing_status']}{'/step2' if cb else ''}" if new else f"{inp['filing_status']}/{al}"
    out.append({"id": f"p15t26-wb-{'new' if new else 'old'}-{per}-{col.replace('/', '-')}-{dec(r['lo'])}", "topic": "fed-withholding", "quantity": "income_tax_withheld_per_pay_period", "inputs": inp,
        "expected_usd": dec(v), "tolerance_usd": dec(u / 2),
        "tolerance_why": f"The table prints whole {'dimes' if u < 1 else 'dollars'}; the exact amount at the bracket midpoint is within half a unit, and equals the table once rounded half up to {dec(u)}.",
        "year": 2026, "source": "IRS Publication 15-T (2026), Wage Bracket Method Tables",
        "locator": f"section {2 if new else 3}, printed page {r['page']}, {per}, bracket {dec(r['lo'])}-{dec(r['hi'])}, column {col}"})
if "P15T_PDF" not in os.environ:
    with open(os.path.join(HERE, "cases.jsonl"), "w") as f:
        for c in out: f.write(json.dumps(c) + "\n")
print(f"{len(rows)} table rows, {len(out)} cases; {sum(1 for c in cells() if c[-1] > 0)} nonzero")
for k, g in groups.items(): print("  ", k, len(g), "rows, up to", int(g[-1]["hi"]))
# --- which point and which rounding did the IRS use? ---
P = percentage_tables()
def look(t, x): return next(c + rate * (x - e) for a, b, c, rate, e in t if x >= a and (b is None or x < b))
def exact(r, st, cb, al, x):
    n = N[r["period"]]
    less = 4300 * al if r["form"] == "2019-" else 0 if cb else 12900 if st == MFJ else 8600
    return look(P["any", "ANNUAL", st, cb], max(F(0), x * n - less)) / n
def by_period_table(r, st, cb, al, x):
    k = (r["form"], r["period"], st if r["form"] == "2020+" else r["status"], cb)
    return look(P[k], max(F(0), x - F(4300 * al, N[r["period"]])))
up = lambda x, u: F(math.floor(x / u + F(1, 2))) * u
def misses(rnd, at=F(1, 2), calc=exact):
    return sum(rnd(calc(r, st, cb, al, r["lo"] + (r["hi"] - r["lo"]) * at), unit(r)) != v for r, st, cb, al, v in cells())
print("cells that disagree with the printed table, by hypothesis:")
print("   annual table, midpoint, exact, half up          ", misses(up))
print("   same, half to even                              ", misses(lambda x, u: F(round(x / u)) * u))
print("   same, half down                                 ", misses(lambda x, u: F(math.ceil(x / u - F(1, 2))) * u))
print("   same, truncated                                 ", misses(lambda x, u: F(math.floor(x / u)) * u))
print("   same, rounded to cents first, then again        ", misses(lambda x, u: up(up(x, F(1, 100)), u)))
print("   same, daily tables to whole dollars             ", misses(lambda x, u: up(x, F(1))))
if "P15T_PDF" not in os.environ: print("   per-period tables of sections 4 and 5, midpoint ", misses(up, calc=by_period_table))
for r, st, cb, al, v in cells():
    e = exact(r, st, cb, al, (r["lo"] + r["hi"]) / 2)
    if up(e, unit(r)) != v: print("   DISAGREES:", r["form"], r["period"], st, "step2" if cb else "", "allowances", al, "bracket", float(r["lo"]), float(r["hi"]), "pdf page", r["pdfpage"], "printed", float(v), "computed", float(e))
for at in ("0", "0.49", "0.499", "0.501", "0.51", "1"): print(f"   annual table, half up, at {at} of the bracket".ljust(51), misses(up, F(at)))
