"""Independent 2026 tax calculations for TASK.json. See NOTES.md for scope."""

from bisect import bisect_right
from fractions import Fraction


def _round(value):
    """Nearest integer, with a half rounded up, for nonnegative exact values."""
    return (2 * value.numerator + value.denominator) // (2 * value.denominator)


def FloridaApportionmentFraction(salesFl, salesAll, propertyFl, propertyAll,
                                 payrollFl, payrollAll):
    """Schedule III-A columns (c) and (e), each in millionths."""
    rows = [(salesFl, salesAll, 2), (propertyFl, propertyAll, 1),
            (payrollFl, payrollAll, 1)]
    weights = sum(w for _, total, w in rows if total)
    result = 0
    for local, total, weight in rows:
        if total:
            ratio = _round(Fraction(local * 1_000_000, total))
            result += _round(Fraction(ratio * weight, weights))
    return result


def SmallEmployerHealthCredit(premiumsPaid, premiumLimit, fullTimeEmployees,
                              averageWageThousands, taxExempt):
    initial = min(premiumsPaid, premiumLimit) * Fraction(35 if taxExempt else 50, 100)
    headcount = Fraction(max(0, fullTimeEmployees - 10), 15)
    wages = Fraction(max(0, averageWageThousands * 1000 - 34100), 34100)
    return _round(initial * max(0, 1 - headcount - wages))


def BaseErosionTax(modifiedIncome, regularTax, credits, researchCredit,
                   otherCredits, bankOrDealer):
    target = modifiedIncome * Fraction(115 if bankOrDealer else 105, 1000)

    def excess(protected):
        offset = max(0, regularTax - max(0, credits - protected))
        return max(0, target - offset)

    preliminary = excess(researchCredit)
    relief = Fraction(4, 5) * min(preliminary, otherCredits)
    return _round(excess(researchCredit + relief))


def BeerTax(barrels, brewer):
    # Hundredths of a barrel times dollars/barrel gives cents.
    if brewer == 2:
        return barrels * 18
    reduced = min(barrels, 60_000 * 100) if brewer == 0 else 0
    standard = min(barrels, 6_000_000 * 100) - reduced
    full = barrels - reduced - standard
    return _round(Fraction(7, 2) * reduced + 16 * standard + 18 * full)


# RP 2025-32 tables 3, 1, 2 and 4. Ordinary upper endpoints in dollars.
_BRACKETS = (
    (12400, 50400, 105700, 201775, 256225, 640600),
    (24800, 100800, 211400, 403550, 512450, 768700),
    (17700, 67450, 105700, 201750, 256200, 640600),
    (12400, 50400, 105700, 201775, 256225, 384350),
)
_GAINS = ((49450, 545500), (98900, 613700), (66200, 579600), (49450, 306850))


def _ordinary(income, status):
    lower = total = 0
    for upper, rate in zip(_BRACKETS[status], (10, 12, 22, 24, 32, 35)):
        end = min(upper * 100, income)
        total += rate * (end - lower)
        lower = end
    return Fraction(total + 37 * (income - lower), 100)


def IndividualIncomeTaxWithGains(taxableIncome, gain, status):
    zero, middle = _GAINS[status]
    ordinary = max(0, taxableIncome - gain)
    start = max(ordinary, zero * 100)
    at15 = max(0, min(taxableIncome, middle * 100) - start)
    at20 = max(0, taxableIncome - max(ordinary, middle * 100))
    limit = _ordinary(ordinary, status) + Fraction(15 * at15 + 20 * at20, 100)
    return _round(min(limit, _ordinary(taxableIncome, status)))


# TIP 25A19-02, county 086, Total Local Rate in parts per 100,000.
_LOCAL_CST = (
    5720, 5700, 5720, 5720, 5720, 5720, 5720, 5720, 6100, 5920,
    2620, 6370, 5720, 5920, 1200, 5720, 6720, 5720, 5720, 5720,
    5720, 6220, 5720, 5400, 5720, 5720, 5720, 5720, 6020, 5720,
    5720, 5720, 5720, 5720, 5720,
)


def MiamiDadeLocalCommunicationsTax(sales, place):
    return _round(Fraction(sales * _LOCAL_CST[place], 100_000))


def FloridaFuelTax(hundredthGallons, fuel):
    dollars_per_gallon = Fraction((42025, 38900, 43025, 39900)[fuel], 100_000)
    return _round(hundredthGallons * dollars_per_gallon)


def WineProducerCredit(gallons, kind):
    # Tenths of a cent per gallon, for successive (not cumulative) bands.
    rates = (62, 56, 33) if kind else (1000, 900, 535)
    total = 0
    for width, rate in zip((30000, 100000, 620000), rates):
        used = min(gallons, width * 100)
        total += used * rate
        gallons -= used
    return _round(Fraction(total, 1000))


def FloridaPropertyInstallment(priorTax, actualTax, number):
    if priorTax <= 10000:
        return 0
    due = Fraction(priorTax, 4)
    if number >= 3:
        due += Fraction(actualTax - priorTax, 2)
    discount = Fraction((60, 45, 30, 0)[number - 1], 1000)
    return _round(max(0, due) * (1 - discount))


def GasGuzzlerTax(mpgTenths):
    dollars = (7700, 6400, 5400, 4500, 3700, 3000, 2600, 2100, 1700, 1300, 1000, 0)
    return 100 * dollars[bisect_right(range(125, 226, 10), mpgTenths)]


# Pub. 15-T, page 12. Each row gives the lower threshold in dollars
# and the printed base tax in cents. First group unchecked, second checked.
_WITHHOLDING = (
    (
        ((7500, 0), (19900, 124000), (57900, 580000), (113200, 1796600),
         (209275, 4102400), (263725, 5844800), (648100, 19297925)),
        ((19300, 0), (44100, 248000), (120100, 1160000), (230700, 3593200),
         (422850, 8204800), (531750, 11689600), (788000, 20658350)),
        ((15550, 0), (33250, 177000), (83000, 774000), (121250, 1615500),
         (217300, 3920700), (271750, 5663100), (656150, 19117100)),
    ),
    (
        ((8050, 0), (14250, 62000), (33250, 290000), (60900, 898300),
         (108938, 2051200), (136163, 2922400), (328350, 9648963)),
        ((16100, 0), (28500, 124000), (66500, 580000), (121800, 1796600),
         (217875, 4102400), (272325, 5844800), (400450, 10329175)),
        ((12075, 0), (20925, 88500), (45800, 387000), (64925, 807750),
         (112950, 1960350), (140175, 2831550), (332375, 9558550)),
    ),
)


def FederalIncomeTaxWithheldWholeDollars(wages, periods, status, box, otherIncome,
                                         deductions, credits, extra):
    offset = 0 if box else (1290000 if status == 1 else 860000)
    annual = max(0, wages * periods + otherIncome - deductions - offset)
    tax = Fraction(0)
    for (floor, base), rate in zip(_WITHHOLDING[box][status], (10, 12, 22, 24, 32, 35, 37)):
        if annual < floor * 100:
            break
        tax = base + Fraction((annual - floor * 100) * rate, 100)
    per_pay = max(0, tax - credits) * Fraction(1, periods) + extra
    return 100 * _round(per_pay / 100)


def IndividualAlternativeMinimumTax(minimumIncome, regularTax, foreignCredit, status):
    # minimumIncome is completed Form 6251 line 4.
    amount = (90100, 140200, 90100, 70100)[status] * 100
    threshold = (1000000 if status == 1 else 500000) * 100
    exemption = max(0, amount - Fraction(max(0, minimumIncome - threshold), 2))
    taxable = max(0, minimumIncome - exemption)
    split = (122250 if status == 3 else 244500) * 100
    gross = taxable * Fraction(26, 100) + max(0, taxable - split) * Fraction(2, 100)
    return _round(max(0, gross - foreignCredit - regularTax))


def LateReturnPenalty(unpaidTax, unpaidShown, monthsLate, monthsUnpaid, over60Days):
    months = min(5, monthsLate)
    filing = Fraction(unpaidTax * months, 20)
    overlap = Fraction(min(unpaidTax, unpaidShown) * min(months, monthsUnpaid), 200)
    minimum = min(53500, unpaidTax) if over60Days and months else 0
    return _round(max(minimum, filing - overlap))


def MisclassifiedWorkerTax(wages, filed1099):
    social, medicare, additional, withheld = (
        (744, 174, 18, 150) if filed1099 else (868, 203, 36, 300)
    )
    total = (social * min(wages, 18450000) + (medicare + withheld) * wages
             + additional * max(0, wages - 20000000))
    return _round(Fraction(total, 10000))


def FloridaAsphaltTax(ingredients, transport, surtaxRate, tons, period, publicWorks):
    use = (ingredients + transport) * Fraction(6000 + surtaxRate, 100000)
    indexed = 0 if publicWorks else Fraction(tons * (119, 116)[period], 100)
    return _round(use + indexed)


def FloridaBeverageTax(quantity, measure, kind, strength):
    volume = Fraction(quantity, 100)
    if measure:
        volume *= Fraction(26417, 100000)
    if kind == 4:
        cents = 48
    elif kind == 1:
        cents = 350
    elif kind == 2 and strength <= 7000:
        cents = 89
    elif strength < 17259:
        cents = 225
    elif kind == 3:
        cents = 650 if strength <= 55780 else 953
    else:
        cents = 300
    return _round(volume * cents)


def FloridaPropertyDelinquencyInterest(tax, months, kind):
    if kind == 0 and months:
        months = max(2, months)
    return _round(Fraction(tax * 18 * months, 1200))


def BalHarbourResortTaxLatePenalty(tax, lateness):
    return _round(Fraction(tax * lateness, 10))


def MiamiDadeUtilityTaxFuelOil(charges, gallons, place):
    if place in (3, 6, 7, 8, 11):
        return 0
    percentage = Fraction(5 if place == 23 else 10, 100)
    return _round(min(charges * percentage, Fraction(4 * gallons, 100)))


# 2025 total millage, in ten-thousandths of a mill, in TASK area order.
_MILLS = (
    199878, 203778, 187601, 194906, 181852, 186468, 218327, 221415, 210415, 149415,
    240024, 189727, 209465, 226746, 168854, 184810, 186245, 207927, 214531, 243227,
    232227, 234227, 175257, 205227, 188727, 218955, 155108, 185861, 198727, 197009,
    167488, 169317, 167227, 171804, 173245, 223921, 172203, 178559,
)


def PropertyTaxCounty2025(value, area):
    school = 54990 + 10000 + 1340
    return _round(Fraction(value * (_MILLS[area] - school), 10_000_000))


RULES = {rule.__name__: rule for rule in (
    FloridaApportionmentFraction, SmallEmployerHealthCredit, BaseErosionTax,
    BeerTax, IndividualIncomeTaxWithGains, MiamiDadeLocalCommunicationsTax,
    FloridaFuelTax, WineProducerCredit, FloridaPropertyInstallment, GasGuzzlerTax,
    FederalIncomeTaxWithheldWholeDollars, IndividualAlternativeMinimumTax,
    LateReturnPenalty, MisclassifiedWorkerTax, FloridaAsphaltTax, FloridaBeverageTax,
    FloridaPropertyDelinquencyInterest, BalHarbourResortTaxLatePenalty,
    MiamiDadeUtilityTaxFuelOil, PropertyTaxCounty2025,
)}
