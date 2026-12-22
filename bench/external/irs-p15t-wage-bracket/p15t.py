"""Parse IRS Publication 15-T (2026) from the archived PDF: wage bracket tables (sections 2, 3) and percentage tables (sections 1, 4, 5).

Only the text layer is used (`pdftotext -layout`). Nothing here comes from this project's own tax rules."""
import os, re, subprocess
from fractions import Fraction as F
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "../../.."))
PDF = os.path.join(ROOT, os.environ.get("P15T_PDF", "law/federal/pubs/p15t-2026.pdf"))  # P15T_PDF: check the rounding rule on another year
N = {"WEEKLY": 52, "BIWEEKLY": 26, "SEMIMONTHLY": 24, "MONTHLY": 12, "DAILY": 260, "QUARTERLY": 4, "SEMIANNUAL": 2, "ANNUAL": 1}
MONEY = re.compile(r"\$([\d,]+(?:\.\d\d)?)")
PERIOD = re.compile(r"\b(ANNUAL|SEMIMONTHLY|SEMIANNUAL|BIWEEKLY|WEEKLY|MONTHLY|DAILY|QUARTERLY) Payroll Period")
def money(s): return F(s.replace(",", ""))
def pages():
    out = subprocess.run(["pdftotext", "-layout", PDF, "-"], capture_output=True, check=True).stdout.decode()
    return list(enumerate(out.split("\f"), 1))
def printed(page_text):
    m = re.search(r"^(?:(\d+)\s{5,}.*Publication 15-T \(20\d\d\)|Publication 15-T \(20\d\d\)\s{5,}(\d+))\s*$", page_text, re.M)
    return int(m.group(1) or m.group(2)) if m else None
def bracket_tables():
    """Yield dicts: form, period, status, page, row, lo, hi, values (tuple). Section 2 rows have 6 values, section 3 rows have 11."""
    for pdfpage, t in pages():
        if "Wage Bracket Method Tables for Manual Payroll Systems" not in t or not PERIOD.search(t): continue
        form = "2020+" if re.search(r"From 2020 or Later", t) else "2019-"
        period = PERIOD.search(t).group(1); row = 0; status = None
        for line in t.splitlines():
            if "Payroll Period" in line: assert PERIOD.search(line).group(1) == period, (pdfpage, line)
            m = re.search(r"(MARRIED|SINGLE) Persons", line)
            if m: status = m.group(1)
            v = [money(x) for x in MONEY.findall(line)]
            want = 8 if form == "2020+" else 13
            if not v: continue
            if len(v) != want:
                if len(v) >= 3: raise ValueError(f"page {pdfpage}: {len(v)} amounts, wanted {want}: {line!r}")
                print("skipped line", pdfpage, line.strip()); continue
            row += 1
            yield dict(form=form, period=period, status=status, page=printed(t), pdfpage=pdfpage, row=row, lo=v[0], hi=v[1], values=tuple(v[2:]))
def percentage_tables():
    """(form, period, status, checkbox) -> [(A, B or None, C, rate, E)]; form 'any' is the annual table of section 1."""
    out = {}
    def add(k, part):
        m = re.findall(r"\$([\d,]+(?:\.\d\d)?)", part); r = re.search(r"(\d+)%", part)
        v = [money(x) for x in m]
        row = (v[0], v[1], v[2], F(int(r.group(1)), 100), v[3]) if len(v) == 4 else (v[0], None, v[1], F(int(r.group(1)), 100), v[2])
        out.setdefault(k, []).append(row)
    for pdfpage, t in pages():
        if "Percentage Method Tables for Automated Payroll Systems and" in t: form = "any"
        elif re.search(r"Percentage Method Tables for Manual Payroll Systems With Forms W-4 from 2020 or Later", t, re.I): form = "2020+"
        elif re.search(r"Percentage Method Tables for Manual Payroll Systems With Forms W-4 From 2019 or Earlier", t): form = "2019-"
        else: continue
        period = "ANNUAL" if form == "any" else None; status = None
        for line in t.splitlines():
            m = PERIOD.search(line)
            if m: period = m.group(1)
            m = re.match(r"\s*(Married Filing Jointly|Single or Married Filing Separately|Head of Household)\s", line)
            if m: status = m.group(1)
            p = re.findall(r"\$[\d,.]+(?:\s+\$[\d,.]+){1,2}\s+\d+%\s+\$[\d,.]+", line)
            if len(p) == 2:
                if form == "2019-": add((form, period, "MARRIED", False), p[0]); add((form, period, "SINGLE", False), p[1])
                else: add((form, period, status, False), p[0]); add((form, period, status, True), p[1])
            elif p: raise ValueError(line)
    return out
