#!/usr/bin/env python3
"""Put amounts of the wrong year, each with a true quote, into a disposable copy and see whether tools/lawcheck.py objects.

usage: python3 bench/mutation/periods.py

The first plant is mistake 141 of bench/update2027/planted, which the quote check accepted: the Social Security wage base of 2026, with the words of the notice for 2026, in a rule for 2027.
The copy holds the tools, the tables of law/ and the printed kernel; the archived documents are links. The files that a plant changes are those that Lean prints, so a plant stands for the same mistake in
the Lean source after `make generate`. At the end, the 18 rules that review 008 found by reading are the test of the check for rules that say no year. "The quote check alone" is the check as it was before the year was added. Plant 12 shows what the year check still does not see.
"""
import json, pathlib, re, shutil, subprocess, sys, tempfile
ROOT = pathlib.Path(__file__).resolve().parents[2]
FILES = ["kernel/testdata/params.json", "kernel/testdata/conditions.json", "kernel/testdata/rules.sexp", "kernel/registry_gen.go", "law/MANIFEST.tsv", "law/PERIODS.tsv", "law/RULE_PERIODS.tsv", "law/PERIOD_FINDINGS.tsv", "law/RULES_WITHOUT_YEAR.tsv"]


def constant(copy, name, value, shown, source, quote, unit="cents"):
    f = copy / FILES[0]
    ps = json.loads(f.read_text())
    p = next(p for p in ps if p["name"] == name)
    p |= {"value": value, "shown": shown, "source": source, "quote": quote, "unit": unit}
    f.write_text(json.dumps(ps))


def replace(copy, file, old, new):
    f = copy / file
    t = f.read_text()
    assert old in t, old
    f.write_text(t.replace(old, new))


def swapped_years(c):
    a, b = "(cst customsManualSurcharge2026 403)", "(cst customsManualSurcharge2027 415)"
    replace(c, FILES[2], f"(if== fiscalYear 0 {a} {b})", f"(if== fiscalYear 0 {b} {a})")


def rule_for_2027(c):
    with open(c / FILES[2], "a") as f: f.write("PaycheckTax2027|rule|wages:0:1000,ytd:0:1000|(call SocialSecurityEmployee wages ytd)\n")
    replace(c, FILES[3], "var Rules = []Rule{\n", 'var Rules = []Rule{\n\t{\n\t\tName: "PaycheckTax2027", Title: "Planted", Doc: "Planted",\n\t},\n')


def condition(c, rule, text):
    """Give a rule one more condition, as Lean would print it."""
    f = c / FILES[3]
    t, n = re.subn(r'(\n\t\tName: "%s",.*\n)' % rule, lambda m: m[1] + f'\t\tConditions: []Condition{{{{Text: "{text}", Cite: "planted", Source: "planted", Quote: "planted"}}}},\n', f.read_text())
    assert n == 1, rule
    f.write_text(t)


def new_silent_rule(c):
    with open(c / FILES[2], "a") as f: f.write("ThresholdNow|rule|wages:0:1000|(cst section179Max 256000000)\n")
    replace(c, FILES[3], "var Rules = []Rule{\n", 'var Rules = []Rule{\n\t{\n\t\tName: "ThresholdNow", Title: "Planted", Doc: "Planted",\n\t},\n')


def table_only(c):
    constant(c, "railroadTier1Base2027", *BASE)
    replace(c, "law/PERIODS.tsv", "ssa-2026.raw.txt\t2026-01-01\t2026-12-31", "ssa-2026.raw.txt\t2027-01-01\t2027-12-31")


BASE = 18450000, "$184,500", "federal/pubs/fr-2025-19763-ssa-2026.raw.txt", "The OASDI contribution and benefit base is $184,500 for remuneration paid in 2026"
NEW = "federal/pubs/fr-2026-21796-ssa-2027.raw.txt"
GUIDE = "federal/pubs/p15-2026.raw.txt"
def standard_deduction_base(c):
    constant(c, "standardDeductionSingle", 1575000, "$15,750", "federal/usc/sections/s63.txt",
             'by substituting “$15,750” for “$3,000” in subparagraph (C)')
    replace(c, FILES[2], "(cst standardDeductionSingle 1610000)", "(cst standardDeductionSingle 1575000)")


def qbi_minimum_base(c):
    replace(c, FILES[2], "(cst qbiMinimumDeduction2027 41500)", "(cst qbiMinimumDeduction 40000)")


PLANTS = [
    ("Social Security wage base of 2026, quoted from the notice for 2026, in the rule for 2027 (case 141 of the experiment)", True, lambda c: constant(c, "railroadTier1Base2027", *BASE)),
    ("The same amount, quoted from the notice for 2027, which repeats it as \"the current base\"", True, lambda c: constant(c, "railroadTier1Base2027", 18450000, "$184,500", NEW, "or (2) the current base ($184,500).")),
    ("Health plan fee of the plan year before, quoted from the new bulletin, which repeats it", True, lambda c: constant(c, "planFee2027", 384, "$3.84", "federal/pubs/irb-2026-48.txt", "ending on or after October 1, 2025, and before October 1, 2026, is $3.84.")),
    ("Standard deduction of 2025 for a couple, quoted from the revenue procedure for 2026, which restates it in section 3", True, lambda c: constant(c, "standardDeductionMfj", 3150000, "$31,500", "federal/pubs/rp-25-32.txt", "Married Individuals Filing Joint Returns and Surviving Spouses $31,500")),
    ("Miami Beach's 2025 millage, quoted from the chart of 2025, in the property tax of 2026", True, lambda c: constant(c, "mdcMill26City0200", 58560, "5.8560", "miami-dade/millage/2025-adopted-millage-chart.txt", "0200 Miami Beach 5.8560 0.2779 5.4990", "mill4")),
    ("Customs fees of two years exchanged inside the rule; every constant and quote stays right", True, swapped_years),
    ("A new rule for 2027 that calls the Social Security rule of 2026", True, rule_for_2027),
    ("Case 141, and the table of periods changed to fit it", True, table_only),
    ("An amount \"in 2025\", quoted with these words from the employer's guide for 2026", True, lambda c: constant(c, "backupWithholdingRate", 60000, "$600", GUIDE, "worker are at least $600 in 2025")),
    ("A new rule with an amount for 2026 that says no year", True, new_silent_rule),
    ("A listed rule without a year gets the condition \"The pay date is in 2026\", and its line in RULES_WITHOUT_YEAR.tsv stays", True, lambda c: condition(c, "BackupWithholding", "The pay date is in 2026.")),
    ("An amount \"in 2025\" as in 9, and the quote ends before the year", False, lambda c: constant(c, "backupWithholdingRate", 60000, "$600", GUIDE, "worker are at least $600")),
    ("Review 012 P1: use the statutory $15,750 standard deduction of 2025 for 2026", True, standard_deduction_base),
    ("Review 012 P2: use the statutory $400 QBI minimum of 2026 for 2027", True, qbi_minimum_base),
]


# Review 008, finding 1: rules whose amounts change on January 1, 2027 and that do not say so. Found by a reader, without this check.
REVIEW_008 = """SocialSecurityEmployee SocialSecurityEmployer SelfEmploymentTax SelfEmploymentSocialSecurity ScheduleSeSocialSecurity QuarterSocialSecurityWages MisclassifiedWorkerTax FederalIncomeTaxWithheld
FederalIncomeTaxWithheldOldForm NonresidentAlienAddOn IndividualIncomeTaxWithGains IndividualAlternativeMinimumTax QbiDeduction EarnedIncomeCreditPossible ExcessBusinessLoss Section179Allowed LateReturnPenalty
IntentionalInformationReturnPenalty""".split()


def dated(rule):
    """Whether the rule has a choice with years or a condition with a year; read from the printed rules, not with tools/periods.py."""
    body = re.split(r"\n\t\tName: ", (ROOT / FILES[3]).read_text())
    text = next(b for b in body if b.startswith(f'"{rule}"'))
    return bool(re.search(r'Unit: "choice:[^"]*\b202\d\b(?! or )', text) or re.search(r'\{Text: "[^"]*\b202\d\b', text))


def review_008():
    """With an empty list of known rules, the check must report each rule of the review, except those that have been given a year since."""
    _, _, lines = run(lambda c: (c / "law/RULES_WITHOUT_YEAR.tsv").write_text("rule\twhat changes in 2027\n"))
    reported = {l.split()[0] for l in lines if "says nowhere for which year" in l}
    repaired = [r for r in REVIEW_008 if dated(r)]
    missed = [r for r in REVIEW_008 if r not in reported and r not in repaired]
    print(f"Review 008: of its {len(REVIEW_008)} rules without a year, {len([r for r in REVIEW_008 if r in reported])} are reported, {len(repaired)} have been given a year, {len(missed)} are missed{': ' + ', '.join(missed) if missed else ''}. "
          f"The check reports {len(reported - set(REVIEW_008))} rules that the review does not name.")
    return len(missed)


def run(plant):
    """(old check objects, new check objects, first new message) in a fresh copy with the plant."""
    with tempfile.TemporaryDirectory() as d:
        c = pathlib.Path(d)
        for f in FILES: (c / f).parent.mkdir(parents=True, exist_ok=True); shutil.copy(ROOT / f, c / f)
        shutil.copytree(ROOT / "tools", c / "tools", ignore=shutil.ignore_patterns("__pycache__"))
        for j in ("federal", "florida", "miami-dade"): (c / "law" / j).symlink_to(ROOT / "law" / j)
        if plant: plant(c)
        old = "import json, lawcheck; t = {}; print(sum(bool(lawcheck.check(p, t)) for p in json.loads((lawcheck.ROOT / 'kernel/testdata/params.json').read_text())))"
        before = subprocess.run([sys.executable, "-c", old], cwd=c / "tools", capture_output=True, text=True, check=True)
        after = subprocess.run([sys.executable, "tools/lawcheck.py"], cwd=c, capture_output=True, text=True)
        if after.returncode not in (0, 1) or after.stderr: sys.exit(after.stderr)
        lines = [l for l in after.stdout.splitlines() if l and not l.startswith(("open finding", "periods:", "lawcheck:"))]
        return before.stdout.strip() != "0", bool(after.returncode), lines


def main():
    old, new, lines = run(None)
    if old or new: sys.exit("the check objects before anything is planted:\n" + "\n".join(lines))
    wrong = 0
    for i, (what, expected, plant) in enumerate(PLANTS, 1):
        old, new, lines = run(plant)
        wrong += new != expected
        print(f"{i}. {what}.\n   Quote check alone: {'noticed' if old else 'missed'}. With the year: {'noticed' if new else 'missed'}{'' if new == expected else ' (UNEXPECTED)'}.")
        for l in lines[:2]: print(f"   {l[:330]}")
    return 1 if wrong + review_008() else 0


if __name__ == "__main__": sys.exit(main())
