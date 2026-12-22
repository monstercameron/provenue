"""Independent judge for the 18 functions of packet/SPEC.md.

All money is in integer cents. All arithmetic is exact (int / Fraction); each
result is rounded once, half a cent up, unless the law says otherwise.
Paths in comments are relative to packet/.
"""
from fractions import Fraction as F

YEARS = (2026, 2027)


def D(dollars):
    """Whole or string dollar amount -> cents."""
    c = F(str(dollars).replace(",", "")) * 100
    assert c.denominator == 1
    return c.numerator


def rnd(x):
    """Nearest integer, half up (all rounded values here are >= 0)."""
    x = F(x)
    return (2 * x.numerator + x.denominator) // (2 * x.denominator)


def pct(p):
    return F(str(p)) / 100


# ---------------------------------------------------------------- federal wages
# federal/pubs/fr-2025-19763-ssa-2026.raw.txt:210-211 "contribution and benefit base will be $184,500 for remuneration paid in 2026"
# federal/pubs/fr-2026-21796-ssa-2027.raw.txt:185-186 "contribution and benefit base will be $192,300 for remuneration paid in 2027"
WAGE_BASE = {2026: D(184500), 2027: D(192300)}
# federal/usc/sections/s3101.txt:3 "a tax equal to 6.2 percent of the wages"
SS_RATE = pct("6.2")
# federal/usc/sections/s3101.txt:6 "a tax equal to 1.45 percent of the wages"
MED_RATE = pct("1.45")
# federal/usc/sections/s3101.txt:8 "a tax equal to 0.9 percent of wages"
ADDL_RATE = pct("0.9")
# federal/pubs/p15-2027.raw.txt:3046 "an employee in excess of $200,000 in a calendar year" (2026: p15-2026.raw.txt:2910)
ADDL_WITHHOLD_FROM = D(200000)
# federal/pubs/p15-2027.raw.txt:176 "remains 22% (37% if supplemental wages paid ... exceed $1 million)" (2026: p15-2026.raw.txt:85)
SUPP_LOW, SUPP_HIGH = pct(22), pct(37)
# federal/pubs/p15-2027.raw.txt:2430 "$1 million. If a supplemental wage payment, together with other ... exceeds $1 million, the excess"
SUPP_LIMIT = D(1000000)
# federal/usc/sections/s3301.txt:2 "equal to 6 percent of the total wages"
FUTA_GROSS = pct(6)
# federal/pubs/p15-2027.raw.txt:4654 "credit may be as much as 5.4% of FUTA taxable wages" (s3302.txt:9 "a rate of 5.4 percent")
FUTA_CREDIT = pct("5.4")
# federal/usc/sections/s3306.txt:19 "equal to $7,000 with respect to employment has been paid" (p15-2027.raw.txt:4648)
FUTA_BASE = D(7000)

# ---------------------------------------------------------------- self-employment
# federal/usc/sections/s1401.txt:3 "a tax equal to 12.4 percent of the amount of the self-employment income"
SE_SS = pct("12.4")
# federal/usc/sections/s1401.txt:6 "a tax equal to 2.9 percent"
SE_MED = pct("2.9")
# federal/usc/sections/s1402.txt:29-32 "deduction equal to the product of net earnings ... and one-half of the sum of the rates"
SE_FACTOR = 1 - (SE_SS + SE_MED) / 2
# federal/usc/sections/s1402.txt:52 "net earnings from self-employment ... are less than $400"
SE_MIN = D(400)

# ---------------------------------------------------------------- corporate, ACA
# federal/usc/sections/s11.txt:4 "shall be 21 percent of taxable income"
CORP_RATE = pct(21)
# federal/usc/sections/s4980H.txt (c)(2)(A) "at least 50 full-time employees"; SPEC.md "large employer exactly when
# fullTimeEmployees is 50 or more"
ALE_MIN = 50
# federal/usc/sections/s4980H.txt (c)(2)(D)(i) "reduced by 30"
ACA_REDUCTION = 30
# 2026: federal/pubs/rp-25-26.txt "For calendar year 2026, the adjusted $2,000 amount ... is $3,340"
# 2027: federal/pubs/irb-2026-22.txt:1171 (Rev. Proc. 2026-22) "For calendar year 2027, the adjusted $2,000 amount ... is $3,780"
ACA_ANNUAL = {2026: D(3340), 2027: D(3780)}


# ---------------------------------------------------------------- withholding
def rows(text):
    """'A C pct' rows -> [(A cents, C cents, rate)]; B is the next row's A."""
    out = []
    for item in text.split(";"):
        a, c, p = item.split()
        out.append((D(a), D(c), pct(p)))
    return out


# federal/pubs/p15t-2027.txt:612-613 "enter $12,900 if ... married filing jointly or $8,600 otherwise" (2026: p15t-2026.txt:621-622)
W_ADJ_JOINT, W_ADJ_OTHER = D(12900), D(8600)

# Columns A, C, D of the Annual Percentage Method tables. Keys: (status, step2).
WTABLE = {
    # 2026: federal/pubs/p15t-2026.txt, page 12 "2026 Percentage Method Tables for Automated Payroll Systems"
    # MFJ standard: "$19,300 $44,100 $0.00 10%" ... "$788,000 $206,583.50 37%"
    (2026, 1, 0): rows("0 0 0;19300 0 10;44100 2480 12;120100 11600 22;230700 35932 24;422850 82048 32;531750 116896 35;788000 206583.50 37"),
    # single standard: "$7,500 $19,900 $0.00 10%" ... "$648,100 $192,979.25 37%"
    (2026, 0, 0): rows("0 0 0;7500 0 10;19900 1240 12;57900 5800 22;113200 17966 24;209275 41024 32;263725 58448 35;648100 192979.25 37"),
    # HOH standard: "$15,550 $33,250 $0.00 10%" ... "$656,150 $191,171.00 37%"
    (2026, 2, 0): rows("0 0 0;15550 0 10;33250 1770 12;83000 7740 22;121250 16155 24;217300 39207 32;271750 56631 35;656150 191171 37"),
    # MFJ checkbox: "$16,100 $28,500 $0.00 10%" ... "$400,450 $103,291.75 37%"
    (2026, 1, 1): rows("0 0 0;16100 0 10;28500 1240 12;66500 5800 22;121800 17966 24;217875 41024 32;272325 58448 35;400450 103291.75 37"),
    # single checkbox: "$8,050 $14,250 $0.00 10%" ... "$328,350 $96,489.63 37%"
    (2026, 0, 1): rows("0 0 0;8050 0 10;14250 620 12;33250 2900 22;60900 8983 24;108938 20512 32;136163 29224 35;328350 96489.63 37"),
    # HOH checkbox: "$12,075 $20,925 $0.00 10%" ... "$332,375 $95,585.50 37%"
    (2026, 2, 1): rows("0 0 0;12075 0 10;20925 885 12;45800 3870 22;64925 8077.50 24;112950 19603.50 32;140175 28315.50 35;332375 95585.50 37"),
    # 2027: federal/pubs/p15t-2027.txt, page 12 "2027 Percentage Method Tables for Automated Payroll Systems"
    # MFJ standard: "$20,300 $45,900 $0.00 10%" ... "$813,950 $213,290.50 37%"
    (2027, 1, 0): rows("0 0 0;20300 0 10;45900 2560 12;124350 11974 22;238550 37098 24;436950 84714 32;549400 120698 35;813950 213290.50 37"),
    # single standard: "$8,000 $20,800 $0.00 10%" ... "$669,375 $199,237.75 37%"
    (2027, 0, 0): rows("0 0 0;8000 0 10;20800 1280 12;60025 5987 22;117125 18549 24;216325 42357 32;272550 60349 35;669375 199237.75 37"),
    # HOH standard: "$16,325 $34,575 $0.00 10%" ... "$677,675 $197,360.00 37%"
    (2027, 2, 0): rows("0 0 0;16325 0 10;34575 1825 12;85975 7993 22;125425 16672 24;224625 40480 32;280875 58480 35;677675 197360 37"),
    # MFJ checkbox: "$16,600 $29,400 $0.00 10%" ... "$413,425 $106,645.25 37%"
    (2027, 1, 1): rows("0 0 0;16600 0 10;29400 1280 12;68625 5987 22;125725 18549 24;224925 42357 32;281150 60349 35;413425 106645.25 37"),
    # single checkbox: "$8,300 $14,700 $0.00 10%" ... "$338,988 $99,618.88 37%"
    (2027, 0, 1): rows("0 0 0;8300 0 10;14700 640 12;34313 2993.50 22;62863 9274.50 24;112463 21178.50 32;140575 30174.50 35;338988 99618.88 37"),
    # HOH checkbox: "$12,463 $21,588 $0.00 10%" ... "$343,138 $98,680.00 37%"
    (2027, 2, 1): rows("0 0 0;12463 0 10;21588 912.50 12;47288 3996.50 22;67013 8336 24;116613 20240 32;144738 29240 35;343138 98680 37"),
}

# ---------------------------------------------------------------- individual rate schedules
# (lower edge, tax at edge, rate); status 0 single, 1 joint, 2 head of household, 3 separate
ITABLE = {
    # 2026: federal/pubs/rp-25-32.txt:420-437 Table 1 "Not over $24,800 ... $206,583.50 plus 37% of the excess over $768,700"
    (2026, 1): rows("0 0 10;24800 2480 12;100800 11600 22;211400 35932 24;403550 82048 32;512450 116896 35;768700 206583.50 37"),
    # rp-25-32.txt:439-458 Table 2 "Not over $17,700 ... $191,171 plus 37% of the excess over $640,600"
    (2026, 2): rows("0 0 10;17700 1770 12;67450 7740 22;105700 16155 24;201750 39207 32;256200 56631 35;640600 191171 37"),
    # rp-25-32.txt:461-479 Table 3 "Not over $12,400 ... $192,979.25 plus 37% of the excess over $640,600"
    (2026, 0): rows("0 0 10;12400 1240 12;50400 5800 22;105700 17966 24;201775 41024 32;256225 58448 35;640600 192979.25 37"),
    # rp-25-32.txt:481-501 Table 4 "... $103,291.75 plus 37% of the excess over $384,350"
    (2026, 3): rows("0 0 10;12400 1240 12;50400 5800 22;105700 17966 24;201775 41024 32;256225 58448 35;384350 103291.75 37"),
    # 2027: federal/pubs/irb-2026-48.txt:794-802 Table 1 "... $213,290.50 plus 37% of the excess over $793,650"
    (2027, 1): rows("0 0 10;25600 2560 12;104050 11974 22;218250 37098 24;416650 84714 32;529100 120698 35;793650 213290.50 37"),
    # irb-2026-48.txt:803-811 Table 2 "... $197,360.00 plus 37% of the excess over $661,350"
    (2027, 2): rows("0 0 10;18250 1825 12;69650 7993 22;109100 16672 24;208300 40480 32;264550 58480 35;661350 197360 37"),
    # irb-2026-48.txt:812-820 Table 3 "... $199,237.75 plus 37% of the excess over $661,375"
    (2027, 0): rows("0 0 10;12800 1280 12;52025 5987 22;109125 18549 24;208325 42357 32;264550 60349 35;661375 199237.75 37"),
    # irb-2026-48.txt:821-829 Table 4 "... $106,645.25 plus 37% of the excess over $396,825"
    (2027, 3): rows("0 0 10;12800 1280 12;52025 5987 22;109125 18549 24;208325 42357 32;264550 60349 35;396825 106645.25 37"),
}

# ---------------------------------------------------------------- Florida (same in both years)
# florida/statutes/txt/ch212.txt:812 "at the rate of 6 percent of the retail sales price"
FL_SALES = pct(6)
# florida/pubs/dr15dss_27.txt "Miami-Dade 1% (.5%) Jan 1, 1992 None (.5%) Jan 1, 2003 None" (no 2027 change listed)
MD_SURTAX = pct(1)
# florida/statutes/txt/ch212.txt:520 "The sales amount above $5,000 on any item of tangible personal property shall not be subject to the surtax"
SURTAX_CAP = D(5000)
# florida/statutes/txt/ch220.txt s. 220.11(2)(a) "5 1/2 percent"; 220.1105(5) "is 5.5 percent"
FL_CORP = pct("5.5")
# florida/statutes/txt/ch220.txt s. 220.14(1) "exempt from the tax $50,000 of net income"
FL_EXEMPT = D(50000)
# florida/statutes/txt/ch220.txt s. 220.15(1) "sales factor representing 50 percent ... property ... 25 percent ... payroll ... 25 percent"
W_SALES, W_PROP, W_PAY = F(1, 2), F(1, 4), F(1, 4)
# florida/statutes/txt/ch443.txt:724 "in excess of the first $7,000 of remuneration"
RT_BASE = D(7000)
# florida/statutes/txt/ch201.txt:125 "35 cents on each $100 or fraction thereof ... may not exceed $2,450"
NOTE_UNIT, NOTE_RATE, NOTE_CAP = D(100), 35, D(2450)
# miami-dade/pubs/dor-docstamp.txt "The tax rate for Miami-Dade County is 60 cents on each $100, or portion thereof"
DEED_UNIT, DEED_STATE = D(100), 60
# miami-dade/pubs/dor-docstamp.txt "a surtax of 45 cents on each $100 ... not due on a document that transfers only a single-family dwelling"
DEED_SURTAX = 45

# ---------------------------------------------------------------- Miami-Dade (same in both years)
# miami-dade/pubs/budget-fy2026-27-appendix-n.txt "2% Tourist Development - Transient Lodging"
TDT = pct(2)
# same file "1% Professional Sports Franchise - Transient Lodging"
SPORTS = pct(1)
# same file "3% Charter Convention Development - Transient Lodging"
CDT = pct(3)
# same file, footnotes: "** except Miami Beach, Bal Harbour and Surfside", "*** except Bal Harbour and Surfside"
LODGING = {0: (TDT, SPORTS, CDT), 1: (CDT,), 2: ()}
# miami-dade/millage/2026-adopted-millage-chart.txt, row "3000 Uninc. County" (total 16.8983):
# "1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638"
MILLS = [F(m) for m in
         "1.9090 5.4990 1.0000 0.1240 0.0948 0.0327 0.1026 0.0270 4.5740 0.3937 2.3965 0.2812 0.4638".split()]
assert sum(MILLS) == F("16.8983")


# ================================================================ functions
def bracket(table, x):
    """Tax from the row with the largest A <= x."""
    for a, c, r in reversed(table):
        if x >= a:
            return c + r * (x - a)
    raise ValueError


def FederalWithholding(y, wages, periods, status, step2, credits, other, deductions, extra):
    g = 0 if step2 else (W_ADJ_JOINT if status == 1 else W_ADJ_OTHER)
    adjusted = max(0, wages * periods + other - deductions - g)
    tentative = F(bracket(WTABLE[(y, status, step2)], adjusted)) / periods
    after = max(F(0), tentative - F(credits, periods))
    return rnd(after + extra)


def SocialSecurityEmployee(y, wages, ytd):
    return rnd(SS_RATE * min(wages, max(0, WAGE_BASE[y] - ytd)))


def MedicareEmployee(y, wages):
    return rnd(MED_RATE * wages)


def AdditionalMedicareWithheld(y, wages, ytd):
    t = ADDL_WITHHOLD_FROM
    return rnd(ADDL_RATE * (max(0, ytd + wages - t) - max(0, ytd - t)))


def SupplementalWithheld(y, payment, ytd):
    low = min(payment, max(0, SUPP_LIMIT - ytd))
    return rnd(SUPP_LOW * low + SUPP_HIGH * (payment - low))


def FUTAEmployer(y, wages, ytd):
    return rnd((FUTA_GROSS - FUTA_CREDIT) * min(wages, max(0, FUTA_BASE - ytd)))


def SelfEmploymentTax(y, profit, sswages):
    ne = profit * SE_FACTOR
    if ne < SE_MIN:
        return 0
    return rnd(SE_SS * min(ne, max(0, WAGE_BASE[y] - sswages)) + SE_MED * ne)


def CorporateIncomeTax(y, income):
    return rnd(CORP_RATE * max(0, income))


def IndividualIncomeTax(y, income, status):
    return rnd(bracket(ITABLE[(y, status)], income))


def ACAPaymentA(y, n):
    if n < ALE_MIN:
        return 0
    return rnd(F(ACA_ANNUAL[y], 12) * max(0, n - ACA_REDUCTION))


def FloridaSalesTax(y, price):
    return rnd(FL_SALES * price + MD_SURTAX * min(price, SURTAX_CAP))


def FloridaCorporateTax(y, income, fraction):
    base = F(income * fraction, 1000000) - FL_EXEMPT
    return rnd(FL_CORP * max(F(0), base))


def FloridaApportionment(y, sf, sa, pf, pa, wf, wa):
    s, p, w = W_SALES if sa else 0, W_PROP if pa else 0, W_PAY if wa else 0
    zeros = [sa, pa, wa].count(0)
    if zeros == 3:
        return 0  # not scored
    if zeros == 2:
        s, p, w = (1 if sa else 0), (1 if pa else 0), (1 if wa else 0)
    elif zeros == 1:
        if not sa:
            p, w = F(1, 2), F(1, 2)
        elif not pa:
            s, w = F(2, 3), F(1, 3)
        else:
            s, p = F(2, 3), F(1, 3)
    # SPEC.md, FloridaApportionment: "each of the three factors is rounded to millionths, then multiplied by its
    # weight and rounded to millionths again, then the three are added (half up each time)"
    total = 0
    for weight, num, den in ((s, sf, sa), (p, pf, pa), (w, wf, wa)):
        if den:
            factor = rnd(F(num * 1000000, den))
            total += rnd(weight * factor)
    return total


def FloridaReemployment(y, wages, ytd, rate):
    return rnd(F(rate, 100000) * min(wages, max(0, RT_BASE - ytd)))


def _units(x, unit):
    return (x + unit - 1) // unit


def FloridaNoteStampTax(y, debt):
    return min(NOTE_CAP, NOTE_RATE * _units(debt, NOTE_UNIT))


def DeedTaxMiamiDade(y, consideration, single):
    n = _units(consideration, DEED_UNIT)
    return n * (DEED_STATE + (0 if single else DEED_SURTAX))


def MiamiDadeLodgingTaxes(y, rent, place):
    return sum(rnd(r * rent) for r in LODGING[place])


def PropertyTaxUnincorporated(y, value):
    return sum(rnd(m * value / 1000) for m in MILLS)


FUNCS = {f.__name__: f for f in (
    FederalWithholding, SocialSecurityEmployee, MedicareEmployee, AdditionalMedicareWithheld,
    SupplementalWithheld, FUTAEmployer, SelfEmploymentTax, CorporateIncomeTax, IndividualIncomeTax,
    ACAPaymentA, FloridaSalesTax, FloridaCorporateTax, FloridaApportionment, FloridaReemployment,
    FloridaNoteStampTax, DeedTaxMiamiDade, MiamiDadeLodgingTaxes, PropertyTaxUnincorporated)}


def compute(year, name, args):
    if year not in YEARS:
        raise ValueError(year)
    return int(FUNCS[name](year, *args))


# ================================================================ thresholds
def _ceil(x):
    x = F(x)
    return -((-x.numerator) // x.denominator)


def _thresholds(y):
    base = WAGE_BASE[y]
    # withholding: annual-pay-period wages (periodsPerYear 1, no 4a/4b) at which a bracket edge is met
    wages = set()
    for (yy, status, step2), t in WTABLE.items():
        if yy == y:
            g = 0 if step2 else (W_ADJ_JOINT if status == 1 else W_ADJ_OTHER)
            wages.update(a + g for a, _, _ in t if a)
    return {
        "FederalWithholding": {"wages": sorted(wages), "otherIncome": sorted(wages)},
        "SocialSecurityEmployee": {"wages": [base], "ytd": [base]},
        "MedicareEmployee": {},
        "AdditionalMedicareWithheld": {"wages": [ADDL_WITHHOLD_FROM], "ytd": [ADDL_WITHHOLD_FROM]},
        "SupplementalWithheld": {"payment": [SUPP_LIMIT], "ytdSupplemental": [SUPP_LIMIT]},
        "FUTAEmployer": {"wages": [FUTA_BASE], "ytd": [FUTA_BASE]},
        "SelfEmploymentTax": {"netProfit": [_ceil(SE_MIN / SE_FACTOR), _ceil(base / SE_FACTOR)],
                              "ssWages": [base]},
        "CorporateIncomeTax": {"taxableIncome": [0]},
        "IndividualIncomeTax": {"taxableIncome": sorted({a for (yy, _), t in ITABLE.items()
                                                         if yy == y for a, _, _ in t if a})},
        "ACAPaymentA": {"fullTimeEmployees": [ACA_REDUCTION, ALE_MIN]},
        "FloridaSalesTax": {"price": [SURTAX_CAP]},
        "FloridaCorporateTax": {"adjustedIncome": [0, FL_EXEMPT]},
        "FloridaApportionment": {"salesAll": [0], "propertyAll": [0], "payrollAll": [0]},
        "FloridaReemployment": {"wages": [RT_BASE], "ytd": [RT_BASE]},
        # first $100 unit; last amount below the cap unit; the cap
        "FloridaNoteStampTax": {"debt": [NOTE_UNIT, (NOTE_CAP // NOTE_RATE - 1) * NOTE_UNIT,
                                         (NOTE_CAP // NOTE_RATE) * NOTE_UNIT]},
        "DeedTaxMiamiDade": {"consideration": [DEED_UNIT]},
        "MiamiDadeLodgingTaxes": {},
        "PropertyTaxUnincorporated": {},
    }


THRESHOLDS = {y: _thresholds(y) for y in YEARS}
