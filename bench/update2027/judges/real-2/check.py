"""Self-checks: table continuity, standard deduction consistency, thresholds, hand examples."""
import random, re
from fractions import Fraction as F
import judge as J

for name, tables in (("W", J.WTABLE), ("I", J.ITABLE)):
    for key, t in sorted(tables.items()):
        for (a, c, r), (a2, c2, _) in zip(t, t[1:]):
            diff = c + r * (a2 - a) - c2
            if diff:
                print(name, key, "edge", a2 / 100, "computed-printed (dollars)", float(diff / 100))

# compare every table row against the text of the publications
def nums(path, lo, hi):
    lines = open(path, errors="replace").read().split("\n")
    return "\n".join(lines[lo - 1:hi]).replace(",", "")

for y in J.YEARS:
    txt = open(f"packet/federal/pubs/p15t-{y}.txt", errors="replace").read().replace(",", "")
    i = txt.index(f"{y} Percentage Method Tables for Automated Payroll")
    block = txt[i:txt.index("Wage Bracket Method Tables", i + 200)]
    got = {}
    status = None
    for line in block.split("\n"):
        if "Married Filing Jointly" in line: status = 1
        elif "Single or Married Filing Separately" in line: status = 0
        elif "Head of Household" in line: status = 2
        toks = re.findall(r"\$([0-9]+(?:\.[0-9]+)?)|([0-9]+)%", line)
        if status is None or not toks:
            continue
        v = [d for d, p in toks if d]
        p = [p for d, p in toks if p]
        if len(p) == 2:
            # two halves: A [B] C E
            half = len(v) // 2
            for step2, part, pc in ((0, v[:half], p[0]), (1, v[half:], p[1])):
                got.setdefault((y, status, step2), []).append((J.D(part[0]), J.D(part[-2]), J.pct(pc)))
    for k, rowsgot in got.items():
        assert rowsgot == J.WTABLE[k], (k, rowsgot, J.WTABLE[k])
    assert len(got) == 6
    print("withholding tables match text", y)

# monotonic and no crash at thresholds +-1 and on random input
for y in J.YEARS:
    T = J.THRESHOLDS[y]
    for s in range(4):
        for a in T["IndividualIncomeTax"]["taxableIncome"]:
            v = [J.compute(y, "IndividualIncomeTax", (a + d, s)) for d in (-100, 0, 100)]
            assert v[0] <= v[1] <= v[2]
    M = 10**12
    for _ in range(3000):
        r = random.randint
        J.compute(y, "FederalWithholding", (r(0,10**8), r(1,366), r(0,2), r(0,1), r(0,10**9), r(0,10**9), r(0,10**9), r(0,10**7)))
        J.compute(y, "FloridaApportionment", (0, r(0,3), 0, r(0,3), 0, r(0,3)))
        J.compute(y, "PropertyTaxUnincorporated", (r(0,M),))

E = [
 ("FederalWithholding",(200000,26,0,0,0,0,0,0)),
 ("FederalWithholding",(500000,24,1,0,200000,0,0,1000)),
 ("FederalWithholding",(300000,12,0,1,0,0,0,0)),
 ("SocialSecurityEmployee",(1000000,18000000)),
 ("MedicareEmployee",(123456,)),
 ("AdditionalMedicareWithheld",(1500000,19000000)),
 ("SupplementalWithheld",(30000000,90000000)),
 ("FUTAEmployer",(500000,400000)),
 ("SelfEmploymentTax",(10000000,0)),
 ("SelfEmploymentTax",(10000000,18000000)),
 ("SelfEmploymentTax",(43313,0)),
 ("SelfEmploymentTax",(43314,0)),
 ("CorporateIncomeTax",(12345678,)),
 ("IndividualIncomeTax",(10000000,0)),
 ("IndividualIncomeTax",(30000000,1)),
 ("IndividualIncomeTax",(5000000,2)),
 ("IndividualIncomeTax",(50000000,3)),
 ("ACAPaymentA",(49,)),("ACAPaymentA",(50,)),("ACAPaymentA",(100,)),("ACAPaymentA",(101,)),
 ("FloridaSalesTax",(12345,)),("FloridaSalesTax",(2000000,)),
 ("FloridaCorporateTax",(100000000,250000)),
 ("FloridaApportionment",(1,4,1,2,3,4)),
 ("FloridaApportionment",(1,4,0,0,3,4)),
 ("FloridaApportionment",(0,0,1,2,3,4)),
 ("FloridaReemployment",(500000,400000,2700)),
 ("FloridaNoteStampTax",(1000001,)),("FloridaNoteStampTax",(100000000,)),
 ("DeedTaxMiamiDade",(22513275,1)),("DeedTaxMiamiDade",(50000000,0)),
 ("MiamiDadeLodgingTaxes",(12375,0)),("MiamiDadeLodgingTaxes",(12375,1)),("MiamiDadeLodgingTaxes",(12375,2)),
 ("PropertyTaxUnincorporated",(10000000,)),("PropertyTaxUnincorporated",(12345678,)),
]
for n, a in E:
    print(n, a, *[J.compute(y, n, a) for y in J.YEARS])
