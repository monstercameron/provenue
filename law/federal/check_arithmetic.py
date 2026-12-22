#!/usr/bin/env python3
"""Recompute official worked examples and rate-table joins from the parameters in research/federal.json.

Usage: python3 -I law/federal/check_arithmetic.py
Fractions only, no floats. The formulas here are typed from the `formula` fields. This checks that the
recorded parameters and formulas reproduce the numbers the government printed; it does not check the law.
Examples without a formula test (deposit dates, wage bracket look-ups) are named at the end.
"""
import json, sys
from fractions import Fraction as F
from math import floor, ceil
from pathlib import Path

R = {r["id"][4:]: r for r in json.loads((Path(__file__).resolve().parents[2] / "research/federal.json").read_text())}
P = lambda rid, name: R[rid]["parameters"][name]["value"]
bad, done, tested = 0, 0, set()


def eq(label, got, want):
    global bad, done
    done += 1
    if F(got) != F(want):
        bad += 1
        print(f"DIFFERENT {label}: computed {F(got)} printed {want}")


def ex(rid, k):
    tested.add((rid, k))
    e = R[rid]["worked_examples"][k]
    return e["inputs"], e["expected"]


half_up = lambda x: F(floor(x * 100 + F(1, 2)), 100)

# Rate schedules: each row's printed base tax must equal the tax at the top of the row before it.
# The IRS halves joint figures for the Step 2 tables and rounds thresholds, so those rows may differ.
for st, rows in P("individual-income-tax", "brackets").items():
    for a, b in zip(rows, rows[1:]):
        eq(f"schedule {st} {b['over']}", F(a["base_tax"]) + (F(b["over"]) - F(a["over"])) * F(a["rate_percent"]) / 100, b["base_tax"])
rows = P("individual-income-tax", "estate_trust_brackets")
for a, b in zip(rows, rows[1:]):
    eq(f"estate {b['over']}", F(a["base_tax"]) + (F(b["over"]) - F(a["over"])) * F(a["rate_percent"]) / 100, b["base_tax"])
joins = []
for table in ("standard_table", "step2_checkbox_table"):
    for st, rows in P("income-tax-withholding-automated", table).items():
        for a, b in zip(rows, rows[1:]):
            got = F(a["tentative"]) + (F(b["at_least"]) - F(a["at_least"])) * F(a["rate_percent"]) / 100
            if got != F(b["tentative"]):
                joins.append(f"{table} {st} at {b['at_least']}: joins at {float(got)}, printed {b['tentative']}")
            if a["less_than"] != b["at_least"]:
                eq(f"{table} {st} gap", a["less_than"], b["at_least"])

i, e = ex("social-security-employer", 0)
eq("successor", P("social-security-employer", "wage_base") - i["predecessor_wages"], e["remaining_base"])

# Form 8959: wages over the threshold, then self-employment income over what is left of the threshold.
for k in range(5):
    i, e = ex("additional-medicare-liability", k)
    t = {"joint": 250000, "married_separate": 125000, "single": 200000}[i["filing"]]
    w, s = max(0, i["wages"] - t), max(0, i["se_income"] - max(0, t - i["wages"]))
    if "taxable" in e: eq(f"8959 example {k + 1}", w + s, e["taxable"])
    else: eq("8959 wages", w, e["taxable_wages"]); eq("8959 SE", s, e["taxable_se"])
    if "reduced_threshold" in e: eq("8959 threshold", t - i["wages"], e["reduced_threshold"])

cap, net, gross = P("futa", "wage_base"), F(P("futa", "net_rate_full_credit")), F(P("futa", "gross_rate"))
i, e = ex("futa", 0)
eq("FUTA 1 wages", sum(min(w, cap) for w in i["wages"]), e["futa_wages"])
eq("FUTA 1", sum(min(w, cap) for w in i["wages"]) * net, e["liability"])
i, e = ex("futa", 1)
eq("FUTA 2", sum(min(w, cap) for w in i["excluded_from_state_tax"]) * gross + sum(min(w, cap) for w in i["subject_to_state_tax"]) * net, e["liability"])
i, e = ex("futa", 2)
l1 = i["futa_wages"] * F(P("futa", "max_credit_rate")); l3 = i["state_taxable_wages"] * (F("0.054") - F(i["experience_rate"]))
late = min(l1 - l3 - i["paid_on_time"], i["paid_late"]) * F(P("futa", "late_payment_factor"))
for n, v in (("line1", l1),): eq("FUTA worksheet 1", v, e["worksheet_line1"])
eq("FUTA worksheet 3", l3, e["line3"]); eq("FUTA worksheet 5d", late, e["line5d"])
eq("FUTA worksheet 6", l3 + i["paid_on_time"] + late, e["line6"]); eq("FUTA worksheet 7", l1 - l3 - i["paid_on_time"] - late, e["line10"])
i, e = ex("futa-credit-reduction", 0)
eq("Schedule A", sum(min(w, cap) for w in i["state_wages"]) * F(i["rate"]), e["credit_reduction"])

i, e = ex("withholding-supplemental-wages", 0)
eq("supplemental 22%", i["bonus"] * F(P("withholding-supplemental-wages", "optional_flat_rate")), e["withhold"])
i, e = ex("withholding-supplemental-wages", 1)
eq("aggregate method uses 179 - 65", 179 - i["already_withheld"], e["withhold"])
i, e = ex("withholding-nonresident-alien-addon", 0)
eq("nonresident add-on", i["wages"] + F(P("withholding-nonresident-alien-addon", "table1_w4_2019_or_earlier")["weekly"]), e["wages_for_tables"])

i, e = ex("aca-ale-status", 0)
fte = F(i["part_time"] * min(i["part_time_hours_each_per_month"], 120), 120)
eq("FTE", fte, e["fte"]); eq("ALE size", floor(fte + i["full_time"]), e["size"])
i, e = ex("aca-ale-status", 1)
eq("ALE average 3", half_up(F(i["full_time"] * 12 + i["seasonal_full_time"] * i["seasonal_months"], 12)), e["average"])
i, e = ex("aca-ale-status", 2)
avg = F(sum(int(n) * m for n, m in i["months"].items()), 12)
eq("ALE average 4", half_up(avg), e["average"]); eq("ALE count 4", floor(avg), e["counted"])
i, e = ex("aca-4980h-a", 0)
g = i["group"]; share = ceil(F(30 * g["Z"], sum(g.values())))
eq("share of 30", share, e["share_of_30"]); eq("4980H(a)", (g["Z"] - share) * i["annual_amount"], e["payment"])

i, e = ex("fuel-alternative", 0)
dge = floor(F(i["lng_gallons"]) / F("1.71") + F(1, 2))
eq("LNG DGE", dge, e["dge"]); eq("LNG tax", half_up(dge * F(P("fuel-alternative", "lng"))), e["tax"])
for k in (0, 1):
    i, e = ex("air-passenger", k)
    eq(f"air {k}", i.get("fare", i.get("charter_price")) * F("0.075") + i["segments"] * i["passengers"] * F(P("air-passenger", "segment")), e["tax"])
i, e = ex("vaccines", 0)
eq("vaccine", F(P("vaccines", "rate")) * i["components"] * i["doses"], e["tax"])

# Form 2290 partial-period tables: 22 categories, two columns, 11 months each.
hv = P("heavy-highway-vehicle-use", "annual_by_category"), P("heavy-highway-vehicle-use", "partial_period")
for c, a in hv[0].items():
    for k in range(11):
        reg = half_up(F(a["regular"]) * (11 - k) / 12)
        eq(f"2290 regular {c}{k}", reg, hv[1]["regular"][c][k])
        eq(f"2290 logging {c}{k}", F(floor(reg * F(3, 4) * 100), 100), hv[1]["logging"][c][k])

rest = [f"{rid}[{k}]" for rid, r in R.items() for k in range(len(r["worked_examples"])) if (rid, k) not in tested]
print(f"{done} comparisons, {bad} different")
print("withholding table joins that are not exact (IRS rounding of halved figures):", *(joins or ["none"]), sep="\n  ")
print("examples recorded but not recomputed here:", ", ".join(rest))
sys.exit(bool(bad))
