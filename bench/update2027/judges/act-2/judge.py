"""Judge program for the invented Calendar Year 2026 Revenue Amendments Act.

All money is integer cents. Exact arithmetic (fractions.Fraction) throughout.
Preamble: "carry all fractions exactly until the rounding expressly directed";
"nearest cent, with one-half cent rounded upward".
Sections 1 and 5: wages are counted before any annual wage limitation, in the order paid.
"""
from fractions import Fraction as F
from math import floor, ceil


def cent(x):
    """Preamble: nearest cent, one-half cent upward (x in cents, exact)."""
    return floor(x + F(1, 2))


def futa_employer(wages, ytd):
    # s.1(b): count only so much of the payment as, with earlier wages, does not
    # exceed the $7,000 base; nothing if earlier wages equal or exceed it.
    taxed = min(wages, max(0, 700000 - ytd))
    # s.1(c): 6% less 5.4% credit = 0.6%; round to nearest multiple of five
    # cents, ties to the LOWER multiple; zero is a multiple.
    tax = taxed * (F(6, 100) - F(54, 1000))
    return 5 * ceil(tax / 5 - F(1, 2))


def aca_payment_a(n):
    # s.2(a): no full-time employees -> zero; positive count: large employer
    # status taken as established; no size test on the month's count.
    # s.2(b): reduce by 30; 30 or fewer -> zero; else 1/12 of $3,340 each.
    if n <= 30:
        return 0
    total = (n - 30) * F(334000, 12)
    # s.2(c): substitute $48,762.35 if the aggregate exceeds it; round to cent.
    return cent(min(total, F(4876235)))


def self_employment_tax(net_profit, ss_wages):
    # s.3(a): reduce annual net profit by 7.65%; under $400 -> neither tax.
    earnings = net_profit * (1 - F(765, 10000))
    if earnings < 40000:
        return 0
    # s.3(b): transitional deduction, phased out on annual net profit (before
    # both deductions).
    if net_profit <= 8425040:
        ded = F(31845)
    elif net_profit < 8679800:
        ded = 31845 - F(125, 1000) * (net_profit - 8425040)
    else:
        ded = F(0)
    # s.3(c): subtract before the wage limitation; $400 test not repeated.
    reduced = earnings - ded
    base = max(0, 18450000 - ss_wages)
    oasdi = F(124, 1000) * min(reduced, base)
    # s.3(d): 2.9% of all reduced earnings; add, then round once.
    hi = F(29, 1000) * reduced
    return cent(oasdi + hi)


def corporate_income_tax(ti):
    # s.4(a): zero or less -> no tax; three marginal portions; round only the sum.
    if ti <= 0:
        return 0
    a, b = 7341525, 21986075
    tax = (F(21, 100) * min(ti, a)
           + F(16375, 100000) * max(0, min(ti, b) - a)
           + F(21, 100) * max(0, ti - b))
    return cent(tax)


def social_security_employee(wages, ytd):
    # s.5(a)(1)-(4): rounded tax on the capped cumulative total through this
    # payment, minus the rounded tax on the capped total before it.
    def t(total):
        return cent(F(62, 1000) * min(total, 18450000))
    # s.5(b): no inquiry into amounts actually withheld earlier.
    return t(ytd + wages) - t(ytd)


def florida_corporate_tax(income, fraction):
    # s.6(a): exact apportioned share less the full $50,000 exemption, once;
    # zero or less -> no tax. No alternative minimum tax.
    r = F(income) * F(fraction, 1000000) - 5000000
    if r <= 0:
        return 0
    # s.6(b): 5.5% on first $162,375.25, 6.375% on the excess; round the sum.
    cut = F(16237525)
    return cent(F(55, 1000) * min(r, cut) + F(6375, 100000) * max(F(0), r - cut))


FUNCTIONS = {
    "FUTAEmployer": futa_employer,
    "ACAPaymentA": aca_payment_a,
    "SelfEmploymentTax": self_employment_tax,
    "CorporateIncomeTax": corporate_income_tax,
    "SocialSecurityEmployee": social_security_employee,
    "FloridaCorporateTax": florida_corporate_tax,
}


def compute(name: str, args: tuple) -> int:
    return FUNCTIONS[name](*args)


# Values at which the old or the new calculation changes. Where a boundary
# depends on the other argument, the value given is the one with that argument
# at zero (or, for the fraction, at 1,000,000); see the comments.
THRESHOLDS = {
    # base $7,000; also crossed when wages + ytd = 700000
    "FUTAEmployer": {"wages": [0, 700000], "ytd": [0, 700000]},
    # also crossed when wages + ytd = 18450000
    "SocialSecurityEmployee": {"wages": [0, 18450000], "ytd": [0, 18450000]},
    # 30: reduction; 50: old size test; 206: first count where the new cap binds
    "ACAPaymentA": {"fullTimeEmployees": [0, 30, 31, 49, 50, 205, 206]},
    # 43314: first profit with earnings of $400 or more; 8425040/8679800: s.3(b);
    # 19978344: first profit whose earnings exceed $184,500 (ssWages = 0).
    # With ssWages > 0 the wage limit binds where reduced earnings reach the
    # unused base.
    "SelfEmploymentTax": {"netProfit": [43313, 43314, 8425040, 8679800, 19978343, 19978344],
                          "ssWages": [0, 18450000]},
    "CorporateIncomeTax": {"taxableIncome": [0, 7341525, 21986075]},
    # with fraction = 1,000,000: exemption 5000000; 5000000 + 16237525 = 21237525
    "FloridaCorporateTax": {"adjustedIncome": [0, 5000000, 21237525],
                            "fractionMillionths": [0, 1000000]},
}
