#!/usr/bin/env python3
"""Write cases.jsonl from the SARA v2 dataset (StAtutory Reasoning Assessment, Johns Hopkins University, MIT licence).

The archive is downloaded to ../cache/sara (not in the repository). Only cases with a dollar answer that is the correct answer are taken:
  * section 1 (tax on a given taxable income) and section 3301 (FUTA) cases marked "Entailment", with the statutory parameters SARA uses;
  * the 100 "tax cases" (facts in English, total tax as the answer). Their facts stay in English: the inputs are not decoded.
Section 1 answers are recomputed here from the rate text shipped with SARA, as a check on the reading of the files."""
import glob, json, os, re, tarfile, urllib.request
from fractions import Fraction as F
HERE = os.path.dirname(os.path.abspath(__file__)); C = os.path.join(HERE, "../cache/sara"); URL = "https://nlp.jhu.edu/law/sara_v2/sara_v2.tar.gz"
os.makedirs(C, exist_ok=True); tgz = os.path.join(C, "sara_v2.tar.gz")
if not os.path.exists(tgz): urllib.request.urlretrieve(URL, tgz)
if not os.path.isdir(os.path.join(C, "sara_v2")): tarfile.open(tgz).extractall(C, filter="data")
D = os.path.join(C, "sara_v2"); num = lambda s: F(s.replace(",", ""))
NAMES = {"a": "married_jointly_or_surviving_spouse", "b": "head_of_household", "c": "single", "d": "married_separately"}
def rates():
    t = open(os.path.join(D, "statutes/source/section1")).read(); out = {}
    for m in re.finditer(r"^\(([a-d])\) .*?(?=^\([a-e]\) |\Z)", t, re.M | re.S):
        b = m.group(0); lows = [F(0)] + [num(x) for x in re.findall(r"excess over \$([\d,.]*\d)", b)]
        r = [num(x) / 100 for x in re.findall(r"([\d.]+)% of", b)]; assert len(lows) == len(r) == 5, (m.group(1), lows, r)
        out[m.group(1)] = list(zip(lows, r))
    return out
R = rates(); out = []
def tax(k, x): return sum((min(x, hi) - lo) * r for (lo, r), hi in zip(R[k], [l for l, _ in R[k][1:]] + [x + 1]) if x > lo)
def text(p):
    t = open(p, encoding="utf-8").read(); f = lambda a, b: " ".join(l.lstrip("% ") for l in t.split(a)[1].split(b)[0].strip().splitlines()).strip()
    return f("% Text", "% Question"), f("% Question", "% Facts")
def put(p, topic, year, v, q, inp, tol, why, facts):
    n = os.path.basename(p)[:-3]
    out.append(dict(id=f"sara2-{n}", topic=topic, inputs=inp, quantity=q, expected_usd=v + ".00", tolerance_usd=tol, tolerance_why=why, year=year, source="SARA v2 (simplified statutes, not current law)", locator=f"cases/{n}.pl", quote=facts))
WHY = "SARA prints whole dollars."
par = lambda k: [dict(over_usd=str(int(lo)), rate_percent=str(float(r * 100))) for lo, r in R[k]]
for p in sorted(glob.glob(os.path.join(D, "cases", "s1_[abcd]*_pos.pl"))):
    facts, q = text(p); m = re.search(r"pay \$(\d+) in taxes for the year (\d{4})", q); x = re.search(r"taxable income for the year \d{4} is \$(\d+)", facts)
    k = os.path.basename(p)[3]; v = m.group(1); assert q.endswith("Entailment") and abs(tax(k, num(x.group(1))) - num(v)) <= F(1, 2), (p, float(tax(k, num(x.group(1)))), v)
    put(p, "individual-income", int(m.group(2)), v, "income_tax_before_credits", dict(filing_status=NAMES[k], taxable_income_usd=x.group(1) + ".00", rate_schedule=par(k)), "0.50", WHY, facts + " " + q)
facts, q = text(os.path.join(D, "cases/s3301_pos.pl")); assert "$453009 in total wages in 2015" in facts and "$27181" in q
put(os.path.join(D, "cases/s3301_pos.pl"), "futa", 2015, "27181", "futa_tax_before_state_credit", dict(futa_taxable_wages_usd="453009.00", rate_percent="6", state_credit_percent="0"), "0.50", WHY + " The stated wages are section 3306(b) wages, so the $7,000 limit is already applied.", facts + " " + q)
for p in sorted(glob.glob(os.path.join(D, "cases", "tax_case_*.pl")), key=lambda s: int(re.search(r"(\d+)\.pl", s)[1])):
    facts, q = text(p); m = re.search(r"in (\d+)\? \$(\d+)", q); y = int(re.search(r"tax\(\"\w+\",(\d+),", open(p).read())[1])  # year from the Prolog query: one English question prints it wrong
    assert y == int(m[1]) or y < 2100 < int(m[1]), p
    put(p, "individual-income", y, m.group(2), "sara_total_tax", dict(facts_in_english=facts, question=q.split("?")[0] + "?", may_include_futa=bool(re.search(r"employ|paid \$?\d|has paid", facts))), "0.50", WHY + " The answer is income tax plus FUTA under SARA's simplified statutes (1993 rate brackets, no credits, no FICA).", facts)
with open(os.path.join(HERE, "cases.jsonl"), "w") as f:
    for c in out: f.write(json.dumps(c, ensure_ascii=False) + "\n")
print(len(out), "cases;", sum(c["id"].startswith("sara2-tax") for c in out), "tax cases;", sum(bool(c["inputs"].get("may_include_futa")) for c in out), "may include FUTA")
