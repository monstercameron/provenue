"""Households shared by the independent-software sources (policyengine-us/, tax-calculator/). Tax year 2026, whole-dollar inputs, all adults aged 40.

Every household is one tax unit: `status` is the filing status, `wages` the primary earner's wages, `se` the primary earner's net profit
from a sole proprietorship (Schedule C line 31), `spouse_wages` the spouse's wages. Points are dense around the thresholds named here;
the thresholds only place the points, they are never used to compute an expected value."""
STATUSES = ["single", "married_jointly", "married_separately", "head_of_household"]
SS_BASE, FUTA_BASE = 184500, 7000
ADDL = {"single": 200000, "married_jointly": 250000, "married_separately": 125000, "head_of_household": 200000}
STD = {"single": 16100, "married_jointly": 32200, "married_separately": 16100, "head_of_household": 24150}
EDGES = {"single": [12400, 50400, 105700, 201775, 256225, 640600], "married_jointly": [24800, 100800, 211400, 403550, 512450, 768700],
         "married_separately": [12400, 50400, 105700, 201775, 256225, 384350], "head_of_household": [17700, 67450, 105700, 201750, 256200, 640600]}
QBI = {"single": (201750, 75000), "married_jointly": (403500, 150000), "married_separately": (201775, 75000), "head_of_household": (201750, 75000)}
def near(x, ds=(-1000, -100, -1, 0, 1, 100, 1000)): return [x + d for d in ds if x + d >= 0]
def households():
    """Yield (family, dict). Families: payroll, self_employment, income_tax, qbi."""
    wages = sorted({0, 1, 100, 1500, 15080, 24000, 36000, 52000, 75000, 100000, 125000, 150000, 175000, 250000, 300000, 500000, 1000000, *near(FUTA_BASE), *near(SS_BASE), *near(200000), *near(125000), *near(250000)})
    for st in STATUSES:
        for w in wages: yield "payroll", dict(status=st, wages=w)
    for sw in (50000, 125000, 200000, 250000):
        for w in (0, 50000, 125000, 184500, 200000, 250000): yield "payroll", dict(status="married_jointly", wages=w, spouse_wages=sw)
    ses = sorted({0, 1, 100, *near(434, (-2, -1, 0, 1, 2)), 1000, 5000, 10000, 25000, 50000, 75000, 100000, 150000, *near(199783), *near(216564), *near(270705), 400000, 1000000})
    for w in (0, 10000, 100000, 184000, 184500, 200000):
        for se in ses: yield "self_employment", dict(status="single", wages=w, se=se)
    for st in STATUSES[1:]:
        for w in (0, 100000):
            for se in ses[::2]: yield "self_employment", dict(status=st, wages=w, se=se)
    for st in STATUSES:
        gross = {0, 1000, 10000, 30000, 40000, 60000, 80000, 120000, 160000, 200000, 300000, 450000, 600000, 900000, 2000000, *near(STD[st], (-1, 0, 1, 100))}
        for e in EDGES[st]: gross.update(near(STD[st] + e, (-1000, -50, -1, 0, 1, 50, 1000)))
        for w in sorted(gross): yield "income_tax", dict(status=st, wages=w)
    for st in STATUSES:  # sole proprietor with qualified business income, taxable income placed around the section 199A thresholds by wages
        t, g = QBI[st]
        for se in (500, 999, 1000, 1999, 2000, 5000, 60000, 120000):
            for ti in (0, 20000, 60000, t - 20000, t + 10000, t + g // 2, t + g + 50000):
                w = max(0, ti + STD[st] - se)
                for biz_wages, sstb in ((0, False), (40000, False), (40000, True)): yield "qbi", dict(status=st, wages=w, se=se, business_w2_wages=biz_wages, sstb=sstb)
def key(h): return "-".join([h["status"], f"w{h['wages']}"] + [f"{k}{h[v]}" for k, v in (("sw", "spouse_wages"), ("se", "se"), ("bw", "business_w2_wages")) if h.get(v)] + (["sstb"] if h.get("sstb") else []))
def inputs(h):
    d = dict(filing_status=h["status"], wages_usd=f"{h['wages']}.00", age=40, itemizes=False)
    for k, n in (("spouse_wages", "spouse_wages_usd"), ("se", "schedule_c_net_profit_usd"), ("business_w2_wages", "business_w2_wages_usd")):
        if k in h: d[n] = f"{h[k]}.00"
    if "sstb" in h: d["specified_service_trade_or_business"] = h["sstb"]
    return d
def unique():
    seen = set()
    for f, h in households():
        if (f, key(h)) not in seen: seen.add((f, key(h))); yield f, h
if __name__ == "__main__":
    from collections import Counter
    print(Counter(f for f, _ in unique()))
