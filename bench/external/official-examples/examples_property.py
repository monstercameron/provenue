"""Property tax: certified levies of the Miami-Dade Property Appraiser and the illustrations and levy table of the County budget."""
import os, re
from decimal import Decimal as D, ROUND_HALF_UP
PA = ("Property Appraiser of Miami-Dade County, Comparison of Taxes Levied, FY 2024-25 and 2025-26", "miami-dade/pubs/pa-comparison-taxes-levied-2024-2026.txt")
B = ("Miami-Dade County FY 2026-27 Adopted Budget, Volume 1", "miami-dade/pubs/budget-fy2026-27-volume-1.txt")
def slug(s): return re.sub(r"[^a-z0-9]+", "-", s.lower()).strip("-")
def add(case):
    P = "property"; root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../law"); n = 0
    # The same tax roll is printed at two rates (rolled-back and adopted). The roll is not printed, so it is recovered from one pair and used to predict the other.
    for line in open(os.path.join(root, PA[1])):
        m = re.match(r"\s*(.+?)\s+\d+\.\d{4}\s+\$\s+[\d,]+\s+(\d+\.\d{4})\s+\$\s+([\d,]+)\s+(\d+\.\d{4})\s+\$\s+([\d,]+)", line)
        if not m: continue
        n += 1; rb, lv, ad, tx = D(m[2]), D(m[3].replace(",", "")), D(m[4]), m[5].replace(",", "")
        roll = (lv * 1000 / rb).quantize(D("0.01"), ROUND_HALF_UP); tol = (D("0.5") / rb * ad + D("0.51")).quantize(D("0.01"), ROUND_HALF_UP)
        case(f"mdpa-levy-2025-{slug(m[1])}", P, 2025, PA, m[1], " ".join(line.split()), "property_tax_levied", tx + ".00", dict(taxable_value_usd=str(roll), millage=m[4], taxable_value_is_derived_from=f"{m[3]} levied at rolled-back rate {m[2]}"),
             str(tol), "Taxable value is recovered from a levy printed in whole dollars: half a dollar times the ratio of the rates, plus half a dollar for the printed result.")
    assert n == 39, n
    for name, v, r, tx in re.findall(r"^\s+(Countywide|Fire District|Library District|Unincorporated Area)\s.*?\$?([\d,]+\.\d{3})\s+(\d\.\d{4})\s+\$?([\d,]+)\s+\d\.\d\d%\s*$", open(os.path.join(root, B[1])).read(), re.M):
        one = D(v.replace(",", "")) * 1000; d = "$" if name == "Countywide" else ""; q = f"{v} {r} {d}{tx}"
        case(f"mdc-levy-2026-{slug(name)}", P, 2026, B, f"Rolled-Back Millage and Aggregate Millage Calculation, {name}", q, "property_tax_levied", tx.replace(",", "") + "000.00", dict(taxable_value_usd=f"{one * 1000:.2f}", millage=r), "510.00", "Levy printed in thousands; the value of one mill is printed to the dollar.", derivation="the table is headed 'Dollars in Thousands'")
    for k, r, v in [("countywide", "4.5740", "686"), ("umsa", "1.9090", "286"), ("fire", "2.3965", "359"), ("library", "0.2812", "42"), ("countywide-debt", "0.3937", "59"), ("county-total", "9.5544", "1,432"), ("other", "7.3439", "1,101"), ("total", "16.8983", "2,533")]:
        tol, why = ("0.50", "Whole dollars.") if D(r) * 150 - D(v.replace(",", "")) <= D("0.5") else ("1.60", "Whole dollars; this line is a sum of separately rounded lines (the source notes 'Totals may not sum due to rounding').")
        case(f"mdc-example-{k}", P, 2026, B, "EXAMPLE OF TAXES PAID, taxable value of $150,000 in UMSA", f"{r} ${v}", "property_tax", v.replace(",", "") + ".00", dict(taxable_value_usd="150000.00", millage=r), tol, why)
    case("mdc-one-mill", P, 2026, B, "definition of a mill", "If a property has a taxable value of $100,000 and the millage rate is one mill, the property owner would pay $100 in taxes.".split(", the")[0], "property_tax", "100.00", dict(taxable_value_usd="100000.00", millage="1.0000"), derivation="the sentence continues: 'the property owner would pay $100 in taxes'")
