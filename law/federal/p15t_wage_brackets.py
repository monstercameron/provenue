#!/usr/bin/env python3
"""Turn the wage bracket tables of IRS Pub. 15-T (2026) into CSV, and compare them with the percentage method.
Usage: python3 -I p15t_wage_brackets.py [extract|check]
extract: pubs/p15t-2026.txt -> pubs/p15t-2026-wage-brackets.csv (one row per printed cell, with the line number it came from)
check:   recompute every cell from the automated-payroll annual tables (page 12) at the midpoint of its wage interval.
The CSV is transcribed from the IRS text only; no cell is ever changed to match a computation."""
import csv, os, re, sys
from fractions import Fraction as F
HERE = os.path.dirname(os.path.abspath(__file__)); TXT = os.path.join(HERE, "pubs/p15t-2026.txt"); CSV = os.path.join(HERE, "pubs/p15t-2026-wage-brackets.csv")
PERIODS = {"WEEKLY": 52, "BIWEEKLY": 26, "SEMIMONTHLY": 24, "MONTHLY": 12, "DAILY": 260}
NEW = [("mfj", 0), ("mfj", 1), ("hoh", 0), ("hoh", 1), ("single_mfs", 0), ("single_mfs", 1)]
def extract():
    rows, era, period, status, page = [], None, None, None, 1
    num = lambda s: s.replace("$", "").replace(",", "")
    for n, raw in enumerate(open(TXT, encoding="utf-8").read().split("\n"), 1):
        page += raw.count("\f"); line = raw.replace("\f", "")
        if "2026 Wage Bracket Method Tables for Manual" in line: era = "2020_or_later" if "2020 or Later" in line else "2019_or_earlier"; period = status = None; continue
        if "2026 Percentage Method Tables for Manual" in line: era = None
        if era is None: continue
        m = re.match(r"\s*(WEEKLY|BIWEEKLY|SEMIMONTHLY|MONTHLY|DAILY) Payroll Period\s*$", line)
        if m: period = m[1]; continue
        if re.search(r"\bMARRIED Persons", line): status = "married"
        if re.search(r"\bSINGLE Persons", line): status = "single"
        c = line.split()
        if not (period and c and all(re.fullmatch(r"\$[\d,]+(\.\d\d)?", x) for x in c)): continue
        v = [num(x) for x in c]
        want = 6 if era == "2020_or_later" else 11
        if len(v) != want + 2: print("SKIP line", n, line.strip()); continue
        for i, x in enumerate(v[2:]):
            st, extra = (NEW[i][0], "checkbox" if NEW[i][1] else "standard") if want == 6 else (status, "allowances_%d" % i)
            rows.append([era, period, st, extra, v[0], v[1], x, page, n])
    with open(CSV, "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n"); w.writerow("form_w4_era,payroll_period,status,column,at_least,but_less_than,tentative_withholding,pdf_page,txt_line".split(",")); w.writerows(rows)
    print(len(rows), "cells")
T = lambda *r: [(F(a), F(c), F(d)) for a, c, d in r]
STD = {"mfj": T(("0","0","0"),("19300","0",".10"),("44100","2480",".12"),("120100","11600",".22"),("230700","35932",".24"),("422850","82048",".32"),("531750","116896",".35"),("788000","206583.50",".37")),
 "single_mfs": T(("0","0","0"),("7500","0",".10"),("19900","1240",".12"),("57900","5800",".22"),("113200","17966",".24"),("209275","41024",".32"),("263725","58448",".35"),("648100","192979.25",".37")),
 "hoh": T(("0","0","0"),("15550","0",".10"),("33250","1770",".12"),("83000","7740",".22"),("121250","16155",".24"),("217300","39207",".32"),("271750","56631",".35"),("656150","191171",".37"))}
BOX = {"mfj": T(("0","0","0"),("16100","0",".10"),("28500","1240",".12"),("66500","5800",".22"),("121800","17966",".24"),("217875","41024",".32"),("272325","58448",".35"),("400450","103291.75",".37")),
 "single_mfs": T(("0","0","0"),("8050","0",".10"),("14250","620",".12"),("33250","2900",".22"),("60900","8983",".24"),("108938","20512",".32"),("136163","29224",".35"),("328350","96489.63",".37")),
 "hoh": T(("0","0","0"),("12075","0",".10"),("20925","885",".12"),("45800","3870",".22"),("64925","8077.50",".24"),("112950","19603.50",".32"),("140175","28315.50",".35"),("332375","95585.50",".37"))}
def tax(tbl, x):
    a, c, d = [r for r in tbl if r[0] <= x][-1]; return c + (x - a) * d
def cell(era, p, st, col, w):
    n = PERIODS[p]
    if era == "2020_or_later":
        box = col == "checkbox"; adj = max(F(0), w * n - (0 if box else 12900 if st == "mfj" else 8600)); return tax((BOX if box else STD)[st], adj) / n
    k = int(col.split("_")[1]); return tax(STD["mfj" if st == "married" else "single_mfs"], max(F(0), w * n - 4300 * k)) / n
def check():
    bad, tot = {}, 0; hu = lambda x: (x * 2 + 1).__floor__() // 2
    for r in csv.DictReader(open(CSV)):
        lo, hi = F(r["at_least"]), F(r["but_less_than"]); tot += 1; e = cell(r["form_w4_era"], r["payroll_period"], r["status"], r["column"], (lo + hi) / 2)
        dime = r["payroll_period"] == "DAILY"  # the daily tables are printed to the nearest $0.10, all others to the nearest $1
        got = F(r["tentative_withholding"]); exp = F(hu(e * 10), 10) if dime else F(hu(e))
        if got != exp:
            q = cell(r["form_w4_era"], r["payroll_period"], r["status"], r["column"], lo), cell(r["form_w4_era"], r["payroll_period"], r["status"], r["column"], hi)
            bad.setdefault((r["form_w4_era"], r["payroll_period"], abs(got - exp)), []).append((r["status"], r["column"], str(lo), str(hi), str(got), float(e), r["txt_line"]))
    print("cells", tot, "different", sum(map(len, bad.values())))
    for k, v in sorted(bad.items()): print(k[0], k[1], "off by", k[2], ":", len(v), v[:4])
{"extract": extract, "check": check}[sys.argv[1]]()
