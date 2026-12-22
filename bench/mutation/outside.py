#!/usr/bin/env python3
"""Replay review 012's outside-comparison plants in a disposable copy.

Run with python3 bench/mutation/outside.py. The comparison is run once per
plant, including the committed report check. OUTSIDE.md records the results.
"""
import collections
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
EXCLUDED = {9, 40, 64}  # Two equivalent programs and the originally unused divisor.
EDGE_PREFIX = "tc26-edge-"

def const(name, delta):
    def plant(files):
        source = files["params_gen.go"]
        match = re.search(rf"(\n\t{name}\s+= )([\d_]+)", source)
        assert match, name
        original = int(match[2].replace("_", ""))
        files["params_gen.go"] = source[:match.start(2)] + str(original + delta) + source[match.end(2):]
        return f"{name} {original} -> {original + delta}"
    return plant


def body(function, old, new):
    def plant(files):
        for name, source in files.items():
            match = re.search(rf"^func {function}\(.*?^}}", source, re.S | re.M)
            if match:
                assert old in match[0], (function, old)
                files[name] = source[:match.start()] + match[0].replace(old, new, 1) + source[match.end():]
                return f"{function}: {old!r} -> {new!r}"
        raise AssertionError(function)
    return plant


# rule, kind, plant
PLANTS = [
('FederalIncomeTaxWithheld','const+1',const('line1gMfj',1)),
('FederalIncomeTaxWithheld','const+1',const('line1gOther',1)),
('FederalIncomeTaxWithheld','limit+$1',const('stdMfjFrom3',100)),
('FederalIncomeTaxWithheld','rate+0.01',const('stdSingleRate2',10)),
('FederalIncomeTaxWithheld','const+1',const('stdSingleBase4',1)),
('FederalIncomeTaxWithheld','rate+0.01',const('boxHohRate3',10)),
('FederalIncomeTaxWithheld','limit+$1',const('stdSingleFrom7',100)),
('FederalIncomeTaxWithheld','rounding',body('federalIncomeTaxWithheld','halfUp(','ceilDiv(')),
('FederalIncomeTaxWithheld','>=',body('withholdStdSingle','stdSingleFrom3 <= annual','stdSingleFrom3 < annual')),
('FederalIncomeTaxWithheldOldForm','const+1',const('withholdingAllowance',1)),
('FederalIncomeTaxWithheldOldForm','const+$1',const('withholdingAllowance',100)),
('IndividualIncomeTax','limit+$1',const('inSingleFrom4',100)),
('IndividualIncomeTax','rate+0.01',const('inSingleRate4',10)),
('IndividualIncomeTax','const+1',const('inMfjBase5',1)),
('IndividualIncomeTax','rounding',body('individualIncomeTax','halfUp(','ceilDiv(')),
('OwnerTaxableIncome','const+1',const('standardDeductionSingle',1)),
('OwnerTaxableIncome','const+$1',const('standardDeductionSingle',100)),
('OwnerTaxableIncome','const+$1',const('standardDeductionHoh',100)),
('SocialSecurityEmployee','const+1',const('ssWageBase',1)),
('SocialSecurityEmployee','const+$1',const('ssWageBase',100)),
('SocialSecurityEmployee','rate+0.01',const('ssRateEmployee',10)),
('SocialSecurityEmployee','rounding',body('socialSecurityEmployee','halfUp(covered*ssRateEmployee, rateScale)','covered*ssRateEmployee/rateScale')),
('SocialSecurityEmployer','rate+0.01',const('ssRateEmployer',10)),
('MedicareEmployee','rate+0.01',const('medicareRateEmployee',10)),
('MedicareEmployee','rounding',body('medicareEmployee','halfUp(wages*medicareRateEmployee, rateScale)','wages*medicareRateEmployee/rateScale')),
('MedicareEmployee','rounding up',body('medicareEmployee','halfUp(','ceilDiv(')),
('FutaTax','const+1',const('futaWageBase',1)),
('FutaTax','const+$1',const('futaWageBase',100)),
('FutaTax','rate+0.01',const('futaRate',10)),
('FutaTax','rounding',body('futaTax','halfUp(covered*(futaRate-(futaCreditRate-creditReduction)), rateScale)','covered*(futaRate-(futaCreditRate-creditReduction))/rateScale')),
('FloridaReemploymentTaxNewEmployer','const+$1',const('flReemploymentWageBase',100)),
('FloridaReemploymentTaxNewEmployer','rate+0.01',const('flReemploymentInitialRate',10)),
('FloridaReemploymentTax','rounding',body('floridaReemploymentTax','halfUp(covered*rate, rateScale)','covered*rate/rateScale')),
('AdditionalMedicareLiability','const+$1',const('additionalMedicareFromOther',100)),
('AdditionalMedicareLiability','rate+0.01',const('additionalMedicareRate',10)),
('AdditionalMedicareLiability','>=',body('additionalMedicareLiability','selfEmploymentFloor <= seIncome','selfEmploymentFloor < seIncome')),
('AdditionalMedicareWithheld','const+$1',const('additionalMedicareWithholdFrom',100)),
('SelfEmploymentTax','const+1',const('selfEmploymentFloor',1)),
('SelfEmploymentTax','const+$1',const('selfEmploymentFloor',100)),
('SelfEmploymentTax','>=',body('selfEmploymentTax','selfEmploymentFloor*(rateScale*2) <= scaled','selfEmploymentFloor*(rateScale*2) < scaled')),
('SelfEmploymentTax','rate+0.01',const('selfEmploymentMedicareRate',10)),
('SelfEmploymentNetEarnings','rounding',body('selfEmploymentNetEarnings','halfUp(scaled, rateScale*2)','scaled/(rateScale*2)')),
('QbiDeduction','const+$1',const('qbiThresholdOther',100)),
('QbiDeduction','const+$1',const('qbiPhaseInWidth',100)),
('QbiDeduction','rate+0.01',const('qbiRate',10)),
('QbiDeduction','const+$1',const('qbiMinimumDeduction',100)),
('QbiDeduction','>=',body('qbiDeduction','leastIncome <= income','leastIncome < income')),
('QbiDeduction','rounding',body('qbiDeduction','halfUp(max(0, taxableIncome-capitalGain)*qbiRate, rateScale)','max(0, taxableIncome-capitalGain)*qbiRate/rateScale')),
('QualifiedBusinessIncome','rounding',body('qualifiedBusinessIncome','halfUp(seTax, 2)','seTax/2')),
('PropertyLevy','rounding',body('propertyLevy','halfUp(value*millage, rateScale*100)','value*millage/(rateScale*100)')),
('PropertyLevy','rounding up',body('propertyLevy','halfUp(','ceilDiv(')),
('PropertyLevy','const+1',body('propertyLevy','value*millage','value*(millage+1)')),
('FloridaDeedTax','const+1',const('flDeedRate',1)),
('FloridaDeedTax','rounding',body('floridaDeedTax','ceilDiv(consideration, hundredDollars)','(consideration / hundredDollars)')),
('MiamiDadeDeedTax','const+1',const('mdcDeedStateRate',1)),
('MiamiDadeDeedSurtax','const+1',const('mdcDeedSurtaxRate',1)),
('FloridaNoteStampTax','const+1',const('flNoteRate',1)),
('FloridaNoteStampTax','const+$1',const('flNoteCap',100)),
('FloridaNoteStampTax','rounding',body('floridaNoteStampTax','ceilDiv(debt, hundredDollars)','halfUp(debt, hundredDollars)')),
('FloridaSalesTax','rate+0.01',const('flSalesTaxRate',10)),
('FloridaSalesTax','const+$1',const('flSurtaxItemLimit',100)),
('FloridaSalesTaxStatePart','rounding',body('floridaSalesTaxStatePart','halfUp(price*flSalesTaxRate, rateScale)','ceilDiv(price*flSalesTaxRate, rateScale)')),
('FloridaAmusementMachineTax','const+1',const('flAmusementDivisor100',1)),
('FloridaAmusementMachineTax','const+1 (unused row)',const('flAmusementDivisor125',1)),
('FloridaPackageStoreTaxIncluded','const+1',const('flPackageStoreDivisor100',1)),
('FloridaMixedDrinksTaxIncluded','const+1',const('flMixedDrinksDivisor100',1)),
('HeavyVehicleUseTax','const+$1',const('heavyVehicleBase',100)),
('HeavyVehicleUseTax','const+1',const('heavyVehicleStep',1)),
('HeavyVehicleUseTax','>=',body('heavyVehicleUseTax','max(expectedMiles, actualMiles) <= limit','max(expectedMiles, actualMiles) < limit')),
('FloridaTangiblePropertyTax','const+$1',const('flTangibleExemption',100)),
('FloridaCorporateIncomeTax','rate+0.01',const('flCorporateRate',10)),
('BusinessInterestAllowed','const+$1',const('smallBusinessReceipts',100)),
('OwnerEstimatedTaxRequired','const+1',const('estimatedPriorYearShareHighIncome',10)),
('AirTicketTax','rate+0.01',const('airTicketRate',10)),
('GoldenParachuteTax','rate+0.01',const('goldenParachuteRate',10)),
('CoalTax','rate+0.01',const('coalPriceCapRate',10)),
('SupplementalWageWithheld','rate+0.01',const('supplementalRate',10)),
('VaccineTax','const+1',const('vaccineTaxPerDose',1)),
]

# This instrumentation exists only in the copy. It records comparison outcomes
# while leaving the normal report and exit status in effect.
DUMP = '''package main

import ("encoding/json"; "os")

func dump(vs []verdict) {
    f, err := os.Create("verdicts.json")
    if err != nil { panic(err) }
    defer f.Close()
    enc := json.NewEncoder(f)
    for _, v := range vs {
        var amount string
        if v.got != nil { amount = v.got.RatString() }
        exact := v.ok && !v.derived && v.diff.Sign() == 0
        if err := enc.Encode([]any{v.c.dir, v.c.ID, v.skip, v.c.Disputed != "", v.ok, exact, amount}); err != nil { panic(err) }
    }
}
'''


def run(copy, env):
    subprocess.run(["mise", "x", "--", "go", "build", "-o", "compare-run", "./bench/compare"],
                   cwd=copy, env=env, check=True)
    result = subprocess.run([str(copy / "compare-run")], cwd=copy, env=env, text=True,
                            stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    if result.returncode not in (0, 1):
        raise RuntimeError(result.stderr)
    rows = {}
    with (copy / "verdicts.json").open() as verdicts:
        for source, case, skip, disputed, ok, exact, amount in map(json.loads, verdicts):
            if not disputed:
                rows[source, case] = (skip, ok, exact, amount)
    return bool(result.returncode), rows


def effect(before, after, include_edges):
    changed, failures = 0, 0
    baseline, mutated = collections.Counter(), collections.Counter()
    for key, (skip, ok, exact, amount) in before.items():
        source, case = key
        if case.startswith(EDGE_PREFIX) and not include_edges:
            continue
        new_skip, new_ok, new_exact, new_amount = after[key]
        changed += not skip and (new_skip != "" or amount != new_amount)
        failures += not skip and not new_skip and not new_ok and (ok or amount != new_amount)
        baseline[source] += exact
        mutated[source] += new_exact
    return changed, failures, sum((baseline - mutated).values())


def review_failures():
    review = (ROOT / "research/reviews/012-outside-comparison.md").read_text()
    findings = review.split("## Question 2: every plant", 1)[1].split("## Question 7:", 1)[0]
    return {int(i): int(failed) for i, failed in re.findall(
        r"^\| (\d+) \| .*? \| \d+ \| (\d+) \(\d+\) \| \d+ \|$", findings, re.M)}


MISSING_INPUT = {
    3: "The compared wages do not expose a $1 change at this withholding bracket to the tables’ precision.",
    7: "The compared wages do not expose a $1 change at this withholding bracket to the tables’ precision.",
    10: "The table has no old-form allowance case sensitive to a one-cent change.",
    27: "With the compared FUTA rates, another cent of wage base rounds away.",
    36: "No outside amount distinguishes the $400 floor with the tested inputs.",
    38: "The sampled profits do not expose a one-cent change in the statutory floor.",
    42: "No compared Additional Medicare amount changes when net earnings are truncated at these inputs.",
    47: "No independent amount reaches the minimum QBI eligibility boundary.",
    59: "No compared note has a remainder below $50 in a $100 increment.",
    63: "No compared amusement-machine case uses the 1% surtax divisor.",
    69: "No collected result uses the exact mileage limit with suspension elected.",
    72: "The outside interest examples assume the receipts test has already been met.",
    76: "The compared coal sales reach the per-ton tax, leaving the percentage cap untested.",
}


def write_table(results):
    counts = [sum(row[i] for row in results if row[0] not in EXCLUDED) for i in range(1, 5)]
    def group(label, kinds):
        rows = [row for row in results if row[0] not in EXCLUDED and PLANTS[row[0] - 1][1] in kinds]
        return f"| {label} | {sum(row[1] for row in rows)} of {len(rows)} | {sum(row[4] for row in rows)} of {len(rows)} |"

    lines = [
        "<!-- Written by bench/mutation/outside.py. Do not edit. -->",
        "# Planted faults in the outside comparison", "",
        "Each plant changes one printed Go expression or constant in a copy. The check runs against the same stored expected amounts.",
        "Plants 9 and 40 are equivalent. Plant 64 was in an unused divisor row. All three are replayed and left out of the totals.", "",
        "| Comparison | Noticed |",
        "|---|---:|",
        f"| Review 012, original tolerances | {counts[0]} of 75 |",
        f"| Current adapters and tolerances, before new edge cases | {counts[1]} of 75 |",
        f"| Current adapters and tolerances, with new edge cases | {counts[2]} of 75 |",
        f"| Current comparison with the committed exact-count check | {counts[3]} of 75 |", "",
        "| Kind | Review 012 | Current comparison |",
        "|---|---:|---:|",
        group("Rounding direction", {"rounding", "rounding up"}),
        group("Inclusive threshold", {">="}), "",
        "| Plant | Rule | Change | Reviewed | Before edge cases | With edge cases | Current check | Changed amounts | Lost exact matches by source |",
        "|---:|---|---|---|---|---|---|---:|---:|",
    ]
    for i, reviewed, before, after, failed, rule, desc, changed, lost in results:
        marks = ["yes" if x else "no" for x in (reviewed, before, after, failed)]
        lines.append(f"| {i} | {rule} | `{desc}` | {' | '.join(marks)} | {changed} | {lost} |")
    lines += ["", "## Faults still missed", ""]
    for i, _, _, _, failed, _, _, changed, _ in results:
        if failed or i in EXCLUDED:
            continue
        reason = "The changed amounts stay within tolerance and each source keeps its exact count." if changed else MISSING_INPUT.get(i, "No compared amount changes at the tested inputs.")
        lines.append(f"- Plant {i}. {reason}")
    (ROOT / "bench/mutation/OUTSIDE.md").write_text("\n".join(lines) + "\n")


def main():
    env = os.environ.copy()
    temp = Path(env.get("TMPDIR", Path.home() / ".cache/provenue-tmp"))
    temp.mkdir(parents=True, exist_ok=True)
    env |= {"TMPDIR": str(temp), "GOTMPDIR": str(temp)}
    reviewed = review_failures()
    with tempfile.TemporaryDirectory(dir=temp) as work:
        copy = Path(work)
        for file in ("go.mod", "go.sum", "mise.toml"):
            shutil.copy2(ROOT / file, copy)
        for folder in ("kernel", "bench/compare", "bench/external", "tools", "law"):
            # The rule-source walker reads the period declarations in law.
            shutil.copytree(ROOT / folder, copy / folder, ignore=shutil.ignore_patterns("cache", "__pycache__"))
        main_go = copy / "bench/compare/main.go"
        source = main_go.read_text()
        anchor = "if err := markSources(vs);"
        assert source.count(anchor) == 1
        main_go.write_text(source.replace(anchor, "dump(vs)\n\t" + anchor))
        (copy / "bench/compare/outside_dump.go").write_text(DUMP)
        original = {p.name: p.read_text() for p in (copy / "kernel").glob("*_gen.go")}
        failed, baseline = run(copy, env)
        if failed:
            raise SystemExit("The comparison fails before applying a plant")
        results = []
        for i, (rule, _, plant) in enumerate(PLANTS, 1):
            files = original.copy()
            desc = plant(files)
            name, = [n for n in files if files[n] != original[n]]
            path = copy / "kernel" / name
            path.write_text(files[name])
            failed, verdicts = run(copy, env)
            path.write_text(original[name])
            _, before_edges, _ = effect(baseline, verdicts, False)
            changed, with_edges, lost = effect(baseline, verdicts, True)
            results.append((i, bool(reviewed[i]), bool(before_edges), bool(with_edges), failed, rule, desc, changed, lost))
            print(f"{i}. {rule}: {changed} changed, {with_edges} outside differences, {lost} exact matches lost", flush=True)
        write_table(results)


if __name__ == "__main__":
    main()
