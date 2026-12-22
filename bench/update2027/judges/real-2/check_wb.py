"""Check FederalWithholding against the printed Wage Bracket Method tables (range midpoints, whole dollars)."""
import re
import judge as J
PER = {"WEEKLY": 52, "BIWEEKLY": 26, "SEMIMONTHLY": 24, "MONTHLY": 12, "DAILY": 260}
COLS = [(1,0),(1,1),(2,0),(2,1),(0,0),(0,1)]
for y in J.YEARS:
    per = None; n = bad = 0; ex = []
    for line in open(f"packet/federal/pubs/p15t-{y}.txt", errors="replace"):
        m = re.search(r"\b(WEEKLY|BIWEEKLY|SEMIMONTHLY|MONTHLY|DAILY) Payroll Period", line)
        if m: per = PER[m.group(1)]; continue
        if re.search(r"Pensions|Annuity|W-4P|2019 or Earlier", line): per = None
        t = line.split()
        if per and len(t) == 8 and all(re.fullmatch(r"\$[\d,]+", x) for x in t):
            v = [int(x[1:].replace(",", "")) for x in t]
            mid = (v[0] + v[1]) * 50
            if v[0] == 0: continue
            for (s, c), want in zip(COLS, v[2:]):
                got = J.compute(y, "FederalWithholding", (mid, per, s, c, 0, 0, 0, 0))
                n += 1
                if abs(got - want*100) > 50:
                    bad += 1; ex.append((per, mid/100, s, c, got/100, want))
    print(y, "cells", n, "mismatches", bad, ex[:10])
