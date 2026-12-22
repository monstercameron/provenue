"""Worked examples from Florida Department of Revenue publications, return instructions and Florida Administrative Code rules."""
import re
G = ("Florida DOR, Business Owner's Guide for the Major Florida Taxes (GT-300015)", "florida/pubs/gt300015-brochure.pdf"); N15 = ("Florida DOR, Instructions for DR-15", "florida/pubs/dr15n.pdf")
EZ = ("Florida DOR, Instructions for DR-15EZ", "florida/pubs/dr15ezn.pdf"); TIP = ("Florida DOR, TIP 21A01-02", "florida/pubs/TIP_21A01-02.pdf")
CON, AMU, VEN, ALC = (("Florida DOR, GT-800003 (concession stands)", "florida/pubs/gt800003-brochure.pdf"), ("Florida DOR, GT-800020 (amusement machines)", "florida/pubs/gt800020-brochure.pdf"), ("Florida DOR, GT-800041 (vending machines)", "florida/pubs/gt800041-brochure.pdf"), ("Florida DOR, GT-800046 (alcoholic beverages)", "florida/pubs/gt800046-brochure.pdf"))
rule = lambda n: (f"Florida Administrative Code, Rule {n}", f"florida/rules/{n}.txt")
DOC = ("Florida DOR, Documentary Stamp Tax web page, Examples of Tax Calculations", "florida/pubs/page_doc_stamp.txt"); RT = ("Florida DOR, RT-89 (Rev. 06/21) sample worksheet for 2015", "florida/pubs/rt89.pdf")
def add(case):
    S, D, C, R, O = "fl-sales", "fl-docstamp", "fl-corporate", "fl-reemployment", "other"
    # --- sales tax: rounding ---
    case("fl-round-5045", S, 2021, TIP, "rounding algorithm", "$5.045 rounds to $5.05", "rounded_tax", "5.05", dict(unrounded_tax_usd="5.045"))
    case("fl-round-3213", S, 2021, TIP, "rounding algorithm", "$3.213 rounds to $3.21", "rounded_tax", "3.21", dict(unrounded_tax_usd="3.213"))
    sale = lambda p, sur="0", **k: dict(state_rate_percent="6", surtax_rate_percent=sur, item_prices_usd=[p], **k)
    case("fl-sale-5045", S, 2026, N15, "Calculating tax", "The total tax due on the sale is $3.03.", "sales_tax_and_surtax", "3.03", sale("50.45"))
    case("fl-sale-7000-state", S, 2026, G, "furniture example", "$7,000 x 6% = $420 (state sales tax)", "state_sales_tax", "420.00", sale("7000.00", "1"))
    case("fl-sale-7000-surtax", S, 2026, G, "furniture example", "$5,000 x 1% = $50 (county surtax)", "surtax", "50.00", sale("7000.00", "1"))
    case("fl-sale-7000-total", S, 2026, G, "furniture example", "Total Tax Due = $470", "sales_tax_and_surtax", "470.00", sale("7000.00", "1"))
    case("fl-use-5000", S, 2026, G, "use tax example", "$5,000 × 7% = $350", "use_tax_and_surtax", "350.00", sale("5000.00", "1"))
    case("fl-use-5000-credit", S, 2026, G, "use tax example", "= $150 ─ (Additional tax and surtax due)", "use_tax_and_surtax_after_credit", "150.00", sale("5000.00", "1", tax_paid_to_other_state_usd="200.00"))
    case("fl-ez-line-a", S, 2024, EZ, "Example for Line A", "$1,500 (Amount exempt from discretionary sales surtax)", "amount_not_subject_to_surtax", "1500.00", dict(item_prices_usd=["6500.00"]))
    case("fl-ez-line-b", S, 2024, EZ, "Example for Line B", "($10 x 3 items sold = $30.00)", "surtax", "30.00", dict(surtax_rate_percent="1", item_prices_usd=["1000.00"] * 3))
    case("fl-dr15n-15a", S, 2026, N15, "Line 15(a)", "If you sold a single item for $7,000, include $2,000 (the amount over $5,000) on Line 15(a)", "amount_not_subject_to_surtax", "2000.00", dict(item_prices_usd=["7000.00"]))
    r = rule("12A-15.004")
    case("fl-12a15004-vehicle", S, 2026, r, "(2)(c)1.", "The first $5,000 of the sales amount is subject to the surtax and the amount over $5,000 (i.e., $7,000) is not subject to the surtax.", "surtax_base", "5000.00", dict(item_prices_usd=["12000.00"], kind="tangible_personal_property"))
    case("fl-12a15004-power", S, 2026, r, "(2)(c)2.", "The first $5,000 of the sales amount is subject to the surtax and the amount over $5,000 (i.e., $1,700) is not subject to the surtax.", "surtax_base", "5000.00", dict(item_prices_usd=["6700.00"], kind="electric_power"))
    case("fl-12a15004-service", S, 2026, r, "(2)(c)3.", "The entire monthly charge for security services (i.e., $8,000) is subject to the surtax", "surtax_base", "8000.00", dict(item_prices_usd=["8000.00"], kind="service"))
    # --- sales tax: divisors and effective rates (tax included in receipts) ---
    def dv(id, doc, where, q, qty, v, receipts, div, sur, exempt="0.00", tol="0", why="Exact as printed (taxable amount rounded to the cent, tax by subtraction)."): case(id, S, 2026, doc, where, q, qty, v, dict(total_receipts_usd=receipts, exempt_receipts_usd=exempt, divisor=div, surtax_rate_percent=sur), tol, why)
    for id, doc, w, div, sales, tax, sur, s, q in [
        ("amusement-65", AMU, "example", "1.045", "95.69", "4.31", "0.5", "0.48", ("$100 ÷1.045 = $95.69", "$100 − $95.69 = $4.31", "$95.69 × 0.005 = $0.48")),
        ("vending-65", VEN, "example", "1.0686", "93.58", "6.42", "0.5", "0.47", ("$100 ÷ 1.0686 ꞊ $93.58", "$100 – $93.58 ꞊ $6.42", "$93.58 × 0.005 ꞊ $0.47")),
        ("concession-7", CON, "example", "1.0751", "93.01", "6.99", "1", "0.93", ("$100 ÷ 1.0751 = $93.01", "$100 − $93.01 = $6.99", "$93.01 x 0.01 = $0.93"))]:
        for k, v, qq, qty in [("sales", sales, q[0], "taxable_amount"), ("tax", tax, q[1], "sales_tax_and_surtax"), ("surtax", s, q[2], "surtax")]: dv(f"fl-{id}-{k}", doc, w, qq, qty, v, "100.00", div, sur)
    for k, v, q, qty in [("sales", "88.90", "= $95 ÷ 1.0686 = $88.90", "taxable_amount"), ("tax", "6.10", "= $95 – $88.90 = $6.10", "sales_tax_and_surtax"), ("surtax", "0.44", "$88.90 × 0.005 = $0.44", "surtax")]: dv(f"fl-vending-65-exempt-{k}", VEN, "example with exempt items", q, qty, v, "100.00", "1.0686", "0.5", "5.00")
    for k, v, q, qty in [("sales", "69.76", "$75 ÷ 1.0751 = $69.76", "taxable_amount"), ("tax", "5.24", "$75 − $69.76 = $5.24", "sales_tax_and_surtax"), ("surtax", "0.70", "$69.76 x 0.01 = $0.70", "surtax")]: dv(f"fl-concession-7-exempt-{k}", CON, "example with exempt items", q, qty, v, "100.00", "1.0751", "1", "25.00")
    dv("fl-dr15n-amusement", N15, "amusement machine example", "$100 - $95.69 = $4.31", "sales_tax_and_surtax", "4.31", "100.00", "1.045", "0.5")
    for k, v, q, qty, div in [("package-sales", "1863.93", "$2,000 ÷ 1.0730 = $1,863.93", "taxable_amount", "1.0730"), ("package-tax", "136.07", "$2,000 − $1,863.93 = $136.07", "sales_tax_and_surtax", "1.0730"), ("package-surtax", "18.64", "$1,863.93 × 0.01 = $18.64", "surtax", "1.0730"), ("mixed-sales", "1860.29", "$2,000 ÷ 1.0751 = $1,860.29", "taxable_amount", "1.0751"), ("mixed-tax", "139.71", "$2,000 − $1,860.29 = $139.71", "sales_tax_and_surtax", "1.0751"), ("mixed-surtax", "18.60", "$1,860.29 × 0.01 = $18.60", "surtax", "1.0751")]: dv(f"fl-alcohol-{k}", ALC, "tax-included example", q, qty, v, "2000.00", div, "1")
    r = rule("12A-15.012")
    dv("fl-12a15012-package-incl", r, "(2)(b)2.", "The store would subtract $1,855.98 from $2,000 to compute $144.02 tax due", "sales_tax_and_surtax", "144.02", "2000.00", "1.0776", "1.5")
    dv("fl-12a15012-mixed-incl", r, "(3)(b)2.", "The dealer would subtract $1,860.29 from $2,000 to compute $139.71 tax due", "sales_tax_and_surtax", "139.71", "2000.00", "1.0751", "1")
    ef = lambda rate, sur: dict(total_receipts_usd="2000.00", effective_rate_percent=rate, surtax_rate_percent=sur)
    case("fl-12a15012-package-excl", S, 2026, r, "(2)(a)2.", "would multiply $2,000 by .0776 to compute tax due of $155.20", "sales_tax_and_surtax", "155.20", ef("7.76", "1.5"))
    case("fl-12a15012-mixed-excl", S, 2026, r, "(3)(a)2.", "would multiply $2,000 by .0751 to compute tax due of $150.20", "sales_tax_and_surtax", "150.20", ef("7.51", "1"))
    case("fl-alcohol-package-excl", S, 2026, ALC, "tax-excluded example", "$2,000 × 0.0730 = $146", "sales_tax_and_surtax", "146.00", ef("7.30", "1"))
    # --- documentary stamp tax ---
    deed = lambda c, county="other", **k: dict(document="deed", consideration_usd=c, county=county, **k)
    for id, q, v, inp in [
        ("deed-escambia", "$0.70 = $1,260 tax due", "1260.00", deed("180000.00")), ("deed-dade-foreclosure", "$0.60 = $1,351.20 tax due", "1351.20", deed("225132.75", "miami-dade", single_family_residence=True)),
        ("deed-exchange", "$0.70 = $284.90 tax due", "284.90", deed("40675.00")), ("deed-trust-half", "$0.70 = $350 tax due", "350.00", deed("50000.00")),
        ("deed-nominal", "\"$10 or other good and valuable consideration,\" then $0.70 tax is due", "0.70", deed("10.00")), ("deed-25m", "$0.70 = $17,500 tax due", "17500.00", deed("2500000.00")),
        ("deed-subsidiary", "$0.70 = $25,900 tax due", "25900.00", deed("3700000.00")), ("deed-boat-slip", "$0.70 = $35 tax due", "35.00", deed("5000.00")),
        ("deed-dade-lot", "The total tax due is $5,250", "5250.00", deed("500000.00", "miami-dade", single_family_residence=False))]:
        case(f"fl-doc-{id}", D, 2026, DOC, "deeds", q, "documentary_stamp_tax", v, inp)
    case("fl-doc-deed-dade-lot-state", D, 2026, DOC, "deeds", "$0.60 = $3,000 documentary stamp tax due", "documentary_stamp_tax_without_surtax", "3000.00", deed("500000.00", "miami-dade", single_family_residence=False))
    case("fl-doc-deed-dade-lot-surtax", D, 2026, DOC, "deeds", "$0.45 = $2,250 discretionary surtax due", "documentary_surtax", "2250.00", deed("500000.00", "miami-dade", single_family_residence=False))
    r = rule("12B-4.052"); note = lambda f, inc, paid, **k: dict(document="note_renewal", original_amount_usd=f, increase_usd=inc, tax_already_paid_usd=paid, **k)
    case("fl-doc-note-cap", D, 2024, r, "(10)(e)1.", "The proper amount of tax of $2,450 was paid on a term obligation of $1,000,000", "documentary_stamp_tax", "2450.00", dict(document="note", amount_usd="1000000.00", secured_by_florida_mortgage=False))
    case("fl-doc-note-500k", D, 2024, r, "(10)(e)2.", "The proper amount of tax of $1,750 was paid on a revolving obligation of $500,000", "documentary_stamp_tax", "1750.00", dict(document="note", amount_usd="500000.00", secured_by_florida_mortgage=False))
    case("fl-doc-mortgage-700k", D, 2024, r, "(10)(e)4.", "The proper amount of tax of $2,450 was paid on a term obligation of $700,000", "documentary_stamp_tax", "2450.00", dict(document="note_and_mortgage", amount_usd="700000.00", secured_by_florida_mortgage=True))
    case("fl-doc-renewal-1", D, 2024, r, "(10)(e)1.", "No additional tax was due on the renewal, since the maximum aggregate tax of $2,450 was paid", "documentary_stamp_tax", "0.00", note("1000000.00", "500000.00", "2450.00", secured_by_florida_mortgage=False), derivation="'No additional tax was due'")
    case("fl-doc-renewal-2", D, 2024, r, "(10)(e)2.", "Additional tax of $700 was due on the renewal", "documentary_stamp_tax", "700.00", note("500000.00", "500000.00", "1750.00", secured_by_florida_mortgage=False))
    case("fl-doc-renewal-3", D, 2024, r, "(10)(e)3.", "Additional tax of $350 was due on the renewal", "documentary_stamp_tax", "350.00", note("500000.00", "100000.00", "1750.00", secured_by_florida_mortgage=False))
    case("fl-doc-renewal-4", D, 2024, r, "(10)(e)4.", "Additional tax of $1,750 was due on the mortgage spreader", "documentary_stamp_tax", "1750.00", note("700000.00", "500000.00", "2450.00", secured_by_florida_mortgage=True))
    r = rule("12B-4.053"); mt = lambda fl, out, loan, **k: dict(document="mortgage_multistate", florida_property_usd=fl, other_property_usd=out, loan_usd=loan, **k)
    case("fl-doc-multi-b", D, 2026, r, "(b) example", "*Tax would be calculated on $100,000", "documentary_stamp_tax_base", "100000.00", mt("100000.00", "900000.00", "1000000.00"))
    case("fl-doc-multi-1", D, 2026, r, "Example 1", "pro rata amount of the loan in the amount $440,000", "documentary_stamp_tax_base", "440000.00", mt("400000.00", "100000.00", "550000.00", florida_mortgage_only=True))
    case("fl-doc-multi-2", D, 2026, r, "Example 2", "Tax is calculated on value of Florida property in the amount of $600,000", "documentary_stamp_tax_base", "600000.00", mt("600000.00", "900000.00", "1200000.00", florida_mortgage_only=True))
    r = rule("12B-4.013")
    case("fl-doc-trust-gift", D, 2026, r, "(25)(c)", "tax is due based on a consideration of $25 (one-half of the mortgage indebtedness)", "documentary_stamp_tax_base", "25.00", dict(document="deed_to_trustee", mortgage_usd="50.00", share_of_other_beneficiaries_percent="50"))
    case("fl-doc-trust-nonbeneficiary", D, 2026, r, "(25)(g)", "tax is due based on the consideration of $50 ($20 cash plus 50% of the mortgage indebtedness)", "documentary_stamp_tax_base", "50.00", dict(document="trustee_deed", cash_usd="20.00", mortgage_usd="60.00", share_transferred_percent="50"))
    r = rule("12C-2.004")
    case("fl-intangible-1m", D, 2026, r, "(2)(c)", "Tax due $2,000.00", "nonrecurring_intangible_tax", "2000.00", dict(document="note_and_mortgage", loan_usd="1000000.00"))
    case("fl-intangible-mixed", D, 2026, r, "(3)(b)", "Value of Florida Real Property $250,000.00 25% $500.00(*)", "nonrecurring_intangible_tax", "500.00", dict(document="note_and_mortgage", loan_usd="1000000.00", florida_real_property_usd="250000.00", total_collateral_usd="1000000.00"))
    # --- reemployment tax (2015 sample; the $7,000 base and .0270 initial rate are the same in 2026) ---
    pay = [["3000.00"] * 4, ["9000.00", "9000.00", "6000.00", "0.00"], ["4000.00", "3000.00", "7000.00", "500.00"], ["1000.00", "2000.00", "2000.00", "2000.00"]]
    tot = "Totals $ 17,000.00 $ 2,000.00 $ 15,000.00 $ 17,000.00 $ 9,000.00 $ 8,000.00 $ 18,000.00 $ 15,000.00 $ 3,000.00 $ 5,500.00 $ 3,500.00 $ 2,000.00"
    for i, (ex, tx, due) in enumerate([("2000.00", "15000.00", "405.00"), ("9000.00", "8000.00", "216.00"), ("15000.00", "3000.00", "81.00"), ("3500.00", "2000.00", "54.00")]):
        inp = dict(quarter=i + 1, wages_by_employee_by_quarter_usd=pay, tax_rate_percent="2.70", wage_base_usd="7000.00")
        for k, v, q in [("excess_wages", ex, tot), ("taxable_wages", tx, tot), ("reemployment_tax", due, {"405.00": "$ 405.00", "216.00": "$ 216.00", "81.00": "$ 81.00", "54.00": "$ 54.00"}[due])]: case(f"rt89-q{i + 1}-{k}", R, 2015, RT, "Sample Excess Wage Worksheet", q, k, v, inp)
    # --- corporate income tax and other state taxes ---
    r = rule("12C-1.034")
    sh = dict(anticipated_income_usd="87750.00", days_in_short_year=273, exemption_usd="50000.00")
    case("fl-cit-short-exemption", C, 2017, r, "(12)(d)2.", "Less prorated exemption ($50,000 x 273/365) - 37,397.00", "prorated_exemption", "37397.00", sh, "0.50", "Whole dollars.")
    case("fl-cit-short-tax", C, 2017, r, "(12)(d)2.", "($50,353 x 5.5 percent) $2,769.42", "florida_corporate_income_tax", "2769.42", sh, "0.03", "The exemption is rounded to whole dollars first (half a dollar at 5.5%).")
    case("fl-cit-short-tax-from-net", C, 2017, r, "(12)(d)2.", "($50,353 x 5.5 percent) $2,769.42", "florida_corporate_income_tax", "2769.42", dict(florida_net_income_usd="50353.00"))
    r = rule("12C-1.013"); x = dict(section_179_expense_usd="250000.00", bonus_depreciation_usd="300000.00", florida_section_179_limit_usd="128000.00")
    case("fl-cit-179-addback", C, 2014, r, "bonus depreciation example", "add back $122,000 ($250,000 minus $128,000) of s. 179", "section_179_addback", "122000.00", x)
    case("fl-cit-bonus-seventh", C, 2014, r, "bonus depreciation example", "($300,000 divided by seven equals $42,857.14)", "annual_subtraction_bonus_depreciation", "42857.14", x)
    case("fl-cit-179-seventh", C, 2014, r, "bonus depreciation example", "($122,000 divided by seven equals $17,428.57)", "annual_subtraction_section_179", "17428.57", x)
    case("fl-cit-nol-dilution", C, 1991, r, "net operating loss carryover example", "the net operating loss carryover available for Florida tax purposes will be $150,000", "florida_nol_carryover", "150000.00", dict(federal_taxable_income_usd="-200000.00", florida_additions_usd="100000.00", florida_subtractions_usd="50000.00"))
    case("fl-grt-itemized", O, 2026, rule("12B-6.0015"), "(3)(b)", "Total tax to be separately itemized $ 2.56", "utility_gross_receipts_tax", "2.56", dict(electric_service_usd="100.00", rate_percent="2.5", tax_on_tax=True))
    case("fl-oil-severance", O, 2026, rule("12B-7.004"), "tiered oil severance example", "Total Tax Due: $580.04", "oil_severance_tax", "580.04", dict(barrels="200", value_per_barrel_usd="90.00"))
