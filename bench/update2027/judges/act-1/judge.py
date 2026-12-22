"""Exact 2026 computations for the six sections of ACT.txt. Money is in cents."""

from fractions import Fraction

_FUTA_BASE = 700_000
_SS_BASE = 18_450_000
_MONTH_LIMIT = 4_876_235
_PHASE_START = 8_425_040
_PHASE_END = 8_679_800
_WINDOW_START = 7_341_525
_WINDOW_END = 21_986_075
_EXEMPTION = 5_000_000
_FIRST_TIER = 16_237_525
_MILLION = 1_000_000


def _cent(amount: Fraction) -> int:
    # Preamble: "take the nearest cent, with one-half cent rounded upward."
    whole, remainder = divmod(amount.numerator, amount.denominator)
    return whole + int(2 * remainder >= amount.denominator)


def _futa(wages: int, ytd: int) -> int:
    # §1(b): "does not exceed the $7,000 wage base"
    # §1(c): "nearest multiple of five cents" and "take the lower."
    taxable = min(wages, max(0, _FUTA_BASE - ytd))
    nickels, remainder = divmod(6 * taxable, 5 * 1000)
    return 5 * (nickels + int(2 * remainder > 5 * 1000))


def _payment(employees: int) -> int:
    # §2(b): "one-twelfth of the adjusted annual amount of $3,340"
    # §2(c): "If the aggregate for the month exceeds $48,762.35, substitute
    # $48,762.35 for that aggregate."
    aggregate = Fraction(max(0, employees - 30) * 334_000, 12)
    return _cent(min(aggregate, Fraction(_MONTH_LIMIT)))


def _self_employment(profit: int, wages: int) -> int:
    # §3(a): "If those earnings are less than $400, neither tax is due."
    earnings = Fraction(9235 * profit, 10_000)
    if earnings < 40_000:
        return 0
    # §3(b): "reduce that deduction by 12.5 percent of the excess"
    # §3(c): "Subtract the transitional deduction from net earnings before
    # applying the wage limitation. Do not repeat the $400 test."
    deduction = max(0, 31_845 - Fraction(max(0, profit - _PHASE_START), 8))
    reduced = earnings - deduction
    limited = min(reduced, max(0, _SS_BASE - wages))
    # §3(d): "Add the two taxes and round the sum to the cent."
    return _cent((124 * limited + 29 * reduced) / 1000)


def _corporate(income: int) -> int:
    # §4(a): "Add the amounts without rounding and round only the sum to the cent."
    # §4(a)(2): "16.375 percent of so much as exceeds $73,415.25 but does not
    # exceed $219,860.75"
    positive = max(0, income)
    inside = max(0, min(positive, _WINDOW_END) - _WINDOW_START)
    return _cent(Fraction(21_000 * (positive - inside) + 16_375 * inside, 100_000))


def _employee(wages: int, ytd: int) -> int:
    # §5(a)(3): "Apply 6.2 percent to each amount so determined and round
    # each tax to the cent."
    # §5(a)(4): "Subtract the rounded tax for the earlier total from the rounded
    # tax for the later total."
    def cumulative(total: int) -> int:
        return _cent(Fraction(62 * min(total, _SS_BASE), 1000))

    return cumulative(ytd + wages) - cumulative(ytd)


def _florida(income: int, millionths: int) -> int:
    # §6(a): "From that exact share subtract once the full
    # $50,000 exemption"
    # §6(b): "impose tax on the excess at 6.375 percent."
    net = Fraction(income * millionths, _MILLION) - _EXEMPTION
    if net <= 0:
        return 0
    # Split off whole cents before weighting to keep products within int64.
    whole, residue = divmod(net, 1)
    first = min(whole, _FIRST_TIER)
    units = 44 * first + 51 * (whole - first)
    marginal = 44 if whole < _FIRST_TIER else 51
    carried, leftover = divmod(units, 800)
    return carried + _cent((leftover + marginal * residue) / 800)


_RULES = {
    "FUTAEmployer": _futa,
    "ACAPaymentA": _payment,
    "SelfEmploymentTax": _self_employment,
    "CorporateIncomeTax": _corporate,
    "SocialSecurityEmployee": _employee,
    "FloridaCorporateTax": _florida,
}


def compute(name: str, args: tuple[int, ...]) -> int:
    """Return the amended amount for a valid SPEC.md argument tuple."""
    return _RULES[name](*args)


# Fixed statutory boundaries in parameter units, with both integer neighbors
# where necessary. Also include representative rounding transitions and ties.
# See NOTES.md for the exact moving boundaries when another input varies.
THRESHOLDS: dict[str, dict[str, list[int]]] = {
    "FUTAEmployer": {
        "wages": [0, 83, 84, 250, 416, 417, 1250, 1251, _FUTA_BASE],
        "ytd": [0, _FUTA_BASE - 1250, _FUTA_BASE - 417, _FUTA_BASE - 84, _FUTA_BASE],
    },
    "ACAPaymentA": {"fullTimeEmployees": [0, 1, 30, 31, 205, 206]},
    "SelfEmploymentTax": {
        # 40000 / .9235 and 18450000 / .9235 straddle the indicated pairs.
        "netProfit": [0, 43_313, 43_314, _PHASE_START, _PHASE_START + 1,
                      _PHASE_END - 1, _PHASE_END, 19_978_343, 19_978_344],
        # Wage-limit intersections with the entry and phase boundaries,
        # taking both the ordinary and the reduced earnings into account.
        "ssWages": [0, 10_434_204, 10_434_205, 10_669_475, 10_669_476,
                    10_701_320, 10_701_321, 18_409_999, 18_410_000,
                    18_441_844, 18_441_845, _SS_BASE],
    },
    "CorporateIncomeTax": {
        "taxableIncome": [0, 1, _WINDOW_START, _WINDOW_START + 1,
                          _WINDOW_END, _WINDOW_END + 1],
    },
    "SocialSecurityEmployee": {
        "wages": [0, 8, 9, 250, _SS_BASE],
        "ytd": [0, 8, 9, 250, _SS_BASE - 250, _SS_BASE],
    },
    "FloridaCorporateTax": {
        "adjustedIncome": [0, _EXEMPTION, _EXEMPTION + 1,
                           _EXEMPTION + _FIRST_TIER, _EXEMPTION + _FIRST_TIER + 1],
        # With income at its maximum, these are the first accessible breaks.
        "fractionMillionths": [0, 5, 6, 21, 22, _MILLION],
    },
}
