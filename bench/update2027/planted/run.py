#!/usr/bin/env python3
"""Check each frozen mutation in a fresh copy of each 2027 program."""

import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import time

HERE = Path(__file__).resolve().parent
CACHE = Path.home() / ".cache/provenue-tmp"
ARMS = ("P", "Sa", "Sb")
FORMS = ("way 1", "way 2, quote kept", "way 2, real quote")
CATEGORIES = ("proof", "quote check", "own test", "outside table", "compiler", "other")
STEP = re.compile(r"^(.*?)\s{2,}(ok, but not up to date|ok|FAILED) \(\d+ s\)$", re.M)
FAIL = re.compile(r"^\s*--- FAIL: (\S+)", re.M)
COMPILER = re.compile(
    r"syntax error|unexpected token|unknown identifier|unknown constant|invalid syntax|"
    r"invalid character|undefined:|could not import|missing import|cannot use .* as|\[build failed\]",
    re.I,
)

PROOF_ERROR = re.compile(r"Tactic .+ (?:failed|proved)|omega could not prove|maximum number of heartbeats", re.I)


def cmd(args, root, env, timeout=245):
    start = time.monotonic()
    try:
        run = subprocess.run(args, cwd=root, env=env, text=True, errors="replace",
                             stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout)
        return run.returncode, run.stdout, round(time.monotonic() - start, 2)
    except subprocess.TimeoutExpired as error:
        return 124, (error.stdout or b"").decode(errors="replace") + "\nTimed out", timeout


def classify(title, output, tests):
    if title.startswith("Lean:"):
        first_error = "\n".join(line for line in output.splitlines() if line.startswith("error:"))
        if PROOF_ERROR.search(first_error):
            return {"proof"}
        return {"compiler" if COMPILER.search(output) else "proof"}
    if title.startswith("audit:"):
        return {"proof"}
    if title.startswith("law check:"):
        return {"compiler" if COMPILER.search(output) else "quote check"}
    if title in ("go vet", "go test", "print the Go kernel from the rules"):
        found = {"compiler"} if COMPILER.search(output) else set()
        for test in tests:
            if test.startswith("TestStrong/LawText"):
                found.add("quote check")
            elif test.startswith(("TestStrong/Outside", "TestStrong/PrintedTables")):
                found.add("outside table")
            else:
                found.add("own test")
        return found or {"other"}
    return {"other"}


def check(arm, root, env):
    args = ["timeout", "--kill-after=10", "220", "./check", "-v"]
    if arm == "P":
        args = ["systemd-run", "--user", "--scope", "-q", "-p", "MemoryMax=6G", *args]
    code, output, seconds = cmd(args, root, env)
    matches = STEP.findall(output)
    build_failures = {title for title, status in matches if status == "FAILED"
                      and title.startswith(("Lean:", "print the Go kernel"))}
    bodies = {}
    for part in re.split(r"(?m)^== ", output)[1:]:
        title, _, content = part.partition("\n")
        bodies[title] = content
    steps = []
    noticed = set()
    for title, status in matches:
        step = dict(name=title, status=status)
        if status == "FAILED":
            body = bodies.get(title, "").split("\n\n" + matches[0][0], 1)[0]
            tests = list(dict.fromkeys(FAIL.findall(body)))
            leaves = [name for name in tests if not any(other.startswith(name + "/") for other in tests)]
            kinds = classify(title, body, leaves)
            stale = bool(build_failures) and title not in build_failures
            propagated = title.startswith("print ") and len(build_failures) == 2
            if not stale and not propagated:
                noticed.update(kinds)
            step.update(categories=sorted(kinds), stale=stale, propagated=propagated)
            if leaves:
                step["failed_tests"] = leaves
            else:
                lines = [line.strip() for line in body.splitlines() if line.strip()]
                errors = [line for line in lines if re.search(r"error|panic|fail|converts", line, re.I)]
                step["diagnostics"] = (errors or lines)[:3]
        steps.append(step)
    result = dict(exit=code, seconds=seconds, steps=steps, observed=sorted(noticed),
                  build_blocked=bool(build_failures), incomplete=not steps or code not in (0, 1))
    if result["incomplete"]:
        result["diagnostics"] = output.strip().splitlines()[-4:]
    return result


def plant(root, mutation, arm, form):
    plan = mutation["arms"][arm]
    stages = [plan["way1"]]
    if form != FORMS[0]:
        stages.append(plan["way2_kept_extra"])
    if form == FORMS[2]:
        stages.append(plan["way2_real_extra"])
    touched = {}
    for stage in stages:
        for edit in stage:
            path = Path(edit["file"])
            if (path.is_absolute() or path.parts[0] not in {"proofs", "impl", "taxes", "strongtest"}
                    or ".." in path.parts or "scratchpad" in path.parts):
                raise ValueError(f"edit outside allowed source files in {path}")
            if path not in touched:
                touched[path] = (root / path).read_text().splitlines(keepends=True)
            lines = touched[path]
            index = edit["line"] - 1
            if not 0 <= index < len(lines) or lines[index].removesuffix("\n") != edit["old"]:
                raise ValueError(f"frozen text does not match at {path}:{index + 1}")
            ending = "\n" if lines[index].endswith("\n") else ""
            lines[index] = edit["new"] + ending
    for path, lines in touched.items():
        (root / path).write_text("".join(lines))
    return sorted(str(path) for path in touched if path.suffix == ".go")


def build_witness(root, env, mutations):
    module = (root / "go.mod").read_text().splitlines()[0].split()[1]
    arities = {m["function"]: len(m["witness"]["input"]) for m in mutations}
    cases = []
    for name, arity in sorted(arities.items()):
        arguments = ", ".join(f"a({i})" for i in range(arity))
        cases.append(f'case "{name}": fmt.Println(taxes.{name}({arguments}))')
    source = root / "planted_witness.go"
    body = f'''package main
import ("fmt"; "os"; "strconv"; "{module}/taxes")
func main() {{
    a := func(i int) int64 {{
        v, err := strconv.ParseInt(os.Args[i+2], 10, 64)
        if err != nil {{ panic(err) }}
        return v
    }}
    switch os.Args[1] {{
        {chr(10).join(cases)}
    default: panic("unknown function")
    }}
}}
'''
    source.write_text(body)
    try:
        return cmd([env["GO_ROOT"] + "/bin/go", "build", "-o", ".planted-witness", source.name], root, env)
    finally:
        source.unlink()


def witness(root, env, mutation):
    code, output, _ = cmd([str(root / ".planted-witness"), mutation["function"],
                           *map(str, mutation["witness"]["input"])], root, env)
    return (None, output.strip().splitlines()[:3]) if code else (int(output.strip()), [])


def scrub(value):
    serialized = json.dumps(value, ensure_ascii=False)
    for home in (str(Path.home()), "~"):
        serialized = serialized.replace(f"{home}/.cache/provenue-tmp/planted-work", "<work>")
    return json.loads(serialized.replace(str(Path.home()), "<home>"))


def baseline(source, work, arm, env, mutations):
    root = work / arm
    shutil.copytree(source / arm, root, symlinks=True, ignore=shutil.ignore_patterns("scratchpad"))
    result = check(arm, root, env)
    if result["exit"]:
        raise RuntimeError(f"{arm} untouched check failed: {scrub(result)}")
    code, output, _ = build_witness(root, env, mutations)
    if code:
        raise RuntimeError(f"{arm} witness failed to build: {scrub(output)}")
    for mutation in mutations:
        got, diagnostics = witness(root, env, mutation)
        if got != mutation["witness"]["right"]:
            raise RuntimeError(f"{arm} untouched witness {mutation['id']} returned {got}: {scrub(diagnostics)}")
    (root / ".planted-witness").unlink()
    print(f"Baseline {arm} passed and agreed at {len(mutations)} witness inputs.", flush=True)
    return result


def one_run(work, env, arm, form, mutation):
    root = work / f"{arm}-{FORMS.index(form)}-{mutation['id']}"
    entry = dict(id=mutation["id"], arm=arm, form=form)
    subprocess.run(["cp", "-a", "--reflink=auto", str(work / arm), str(root)], check=True)
    try:
        try:
            go_files = plant(root, mutation, arm, form)
        except (OSError, ValueError) as error:
            return dict(entry, status="left out", reason=str(error))
        if go_files:
            code, output, _ = cmd([env["GO_ROOT"] + "/bin/gofmt", "-w", *go_files], root, env)
            if code:
                entry["gofmt_diagnostics"] = output.strip().splitlines()[:3]
        info = entry["check"] = check(arm, root, env)
        if info["incomplete"]:
            return dict(entry, status="incomplete", reason="check did not finish")
        if info["build_blocked"]:
            return dict(entry, status="blocked at build")
        code, output, _ = build_witness(root, env, (mutation,))
        if code:
            entry["witness"] = dict(diagnostics=output.strip().splitlines()[:3])
            status = "blocked at build" if "compiler" in info["observed"] else "incomplete"
            return dict(entry, status=status)
        actual, diagnostics = witness(root, env, mutation)
        right, wrong = mutation["witness"]["right"], mutation["witness"]["wrong"]
        entry["witness"] = dict(correct=right, planted=wrong, observed=actual)
        if diagnostics:
            entry["witness"]["diagnostics"] = diagnostics
            return dict(entry, status="incomplete", reason="witness could not run")
        if actual == right:
            return dict(entry, status="left out", reason="witness answer did not change")
        if actual != wrong:
            return dict(entry, status="left out", reason="witness differed from the frozen wrong answer")
        return dict(entry, status="confirmed wrong")
    finally:
        shutil.rmtree(root)


def apply_exclusions(data, mutations):
    """Record recipe errors without editing the frozen list or discarding check output."""
    reasons = {}
    for mutation in mutations:
        for arm in ARMS[1:]:
            recipe = mutation["arms"][arm]
            for edit in recipe["way2_kept_extra"]:
                key = (arm, mutation["id"])
                if edit["file"] == "strongtest/examples.go":
                    literal = re.search(r", 0_(\d\d)\},", edit["new"])
                    if literal and int(literal[1]) >= 8:
                        for form in FORMS[1:]:
                            reasons[(*key, form)] = "the frozen expected value used a leading zero and did not encode decimal cents"
                if edit["file"] != "strongtest/constants.go":
                    continue
                go_strings = r'"(?:\\.|[^"\\])*"'
                if re.findall(go_strings, edit["old"]) == re.findall(go_strings, edit["new"]):
                    continue
                reason = "the frozen edit also altered a quotation that the variant needed to keep"
                reasons.setdefault((*key, FORMS[1]), reason)
                corrected = any(
                    quote["file"] == edit["file"] and quote["line"] == edit["line"]
                    for quote in recipe["way2_real_extra"] or ()
                )
                if not corrected:
                    reasons.setdefault((*key, FORMS[2]), reason)
    # These co-edits omitted a handwritten occurrence of the same value.
    # Keep the observed runs for inspection but exclude them from the comparison.
    for case in ("142", "143"):
        for form in FORMS[1:]:
            reasons["P", case, form] = "the frozen co-edit omitted the annual amount in the premium-adjustment theorem"
            for arm in ARMS[1:]:
                reasons[arm, case, form] = "the frozen co-edit omitted the annual amount in the handwritten twelve-month expectation"
    for case in ("147", "148"):
        for arm in ARMS[1:]:
            reasons[arm, case, FORMS[2]] = "the frozen co-edit omitted the rate in the handwritten cross-threshold expectation"
    for form in FORMS[1:]:
        for case in ("149", "150"):
            reasons["P", case, form] = "the frozen co-edit omitted the combined deed rate outside the single-family exception"
        reasons["P", "164", form] = "the frozen co-edit omitted the state rate in the Miami-Dade sales-tax theorem"

    for record in data["runs"]:
        key = (record["arm"], record["id"], record["form"])
        if key in reasons:
            record.setdefault("status_before_exclusion", record["status"])
            record["status"] = "left out"
            record["reason"] = reasons[key]


def report(data, mutations):
    by_id = {m["id"]: m for m in mutations}
    by_group = {(arm, form): [] for arm in ARMS for form in FORMS}
    for record in data["runs"]:
        by_group[record["arm"], record["form"]].append(record)
    eligible = {"confirmed wrong", "blocked at build"}
    unavailable = sum(m["real_quote"] is None for m in mutations)
    lines = [
        "# Planted 2027 update mistakes", "",
        f"All three untouched programs passed their full checks and agreed with the frozen correct answers at all {len(mutations)} witness inputs. P is run 6, Sa is run 5 and Sb is run 8.",
        f"The [frozen list](list.json) has SHA-256 {data['list_sha256']}.",
        "The [run record](results.json) includes the status of each check step and the observed witness answer when a binary could be built.",
        "Use " + chr(96) + "python3 bench/update2027/planted/run.py --jobs 5" + chr(96)
        + " with the three untouched fixture directories. The runner uses the shipped check commands and serializes the Lean builds.", "",
        "Way 1 changes the implementation. Way 2 also changes the literals in the author's second calculation, theorem statements and hand-worked expectations where they repeat the same misreading.",
        "For a table-driven test, the changed value enters the test calculation after parsing. The existing contextual quotes for the table continue to be checked, and the real-quote form adds the cited archived excerpt for that cell.",
        "An alternate quote can describe another row, status, rule or year. Independently printed totals, other columns and outside tables remain as published.",
        f"The real-quote variant was unavailable for {unavailable} list entries. The runner formats edited Go files before the check so alignment changes cannot count as detection.", "",
        "| Arm | Variant | Eligible | Left out | Incomplete | Noticed | Proof | Quote check | Own test | Outside table | Compiler | Other |",
        "| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |",
    ]
    missed = []
    omitted = []
    for (arm, form), records in by_group.items():
        included = [r for r in records if r["status"] in eligible]
        categories = Counter(kind for r in included for kind in r["check"]["observed"])
        noticed = [r for r in included if r["check"]["observed"]]
        excluded = [r for r in records if r["status"] == "left out"]
        incomplete = [r for r in records if r["status"] == "incomplete"]
        cells = [arm, form, len(included), len(excluded), len(incomplete), len(noticed),
                 *(categories[kind] for kind in CATEGORIES)]
        lines.append("| " + " | ".join(map(str, cells)) + " |")
        missed.extend(r for r in included if not r["check"]["observed"])
        omitted.extend(excluded + incomplete)
    lines.extend([
        "", "A run can contribute to multiple check categories. A rejected Lean proof counts under Proof. Language errors count under Compiler.",
        "When Lean cannot build or emit Go, later steps may examine the previously generated files. Those results are stale, and the repeated generation failure after a rejected Lean build adds no detection.",
        "The outside-table category includes the shipped Outside and PrintedTables test groups. The shipped Examples group combines hand calculations and published examples and is counted with Own test.", "",
        "## Comparison on shared cases", "",
        "This table uses only the mistakes eligible in all three arms for each variant.", "",
        "| Variant | Shared cases | P noticed | Sa noticed | Sb noticed |",
        "| --- | ---: | ---: | ---: | ---: |",
    ])
    for form in FORMS:
        arm_cases = [
            {r["id"]: r for r in by_group[arm, form] if r["status"] in eligible}
            for arm in ARMS
        ]
        shared = set.intersection(*(set(cases) for cases in arm_cases))
        observations = [sum(bool(cases[case]["check"]["observed"]) for case in shared) for cases in arm_cases]
        lines.append("| " + " | ".join(map(str, [form, len(shared), *observations])) + " |")
    lines.extend(["", "## Mistakes the checks missed", ""])
    for record in missed:
        mutation = by_id[record["id"]]
        if mutation["function"] == "SocialSecurityEmployee" and record["arm"] == "P":
            why = "The adjusted Lean statements and wiring expectations used the same wage base, and the quote check found the older value in the supplied Federal Register excerpt."
        elif mutation["function"] == "MedicareEmployee" and record["arm"] == "P":
            why = "The amended proofs and wiring expectation used 0.9%, and the quote check verified the wording for the additional Medicare rate."
        elif mutation["function"] == "SupplementalWithheld" and record["arm"] == "P":
            why = "The amended proof and wiring expectation used the adjacent supplemental rate, which appeared verbatim in the publication for the other side of the threshold."
        elif record["arm"] == "P":
            why = "The amended proof obligations and hand-worked tests accepted the changed value, and the quoted evidence passed the numeric and text checks."
        elif "37% bracket" in mutation["quantity"] and mutation["function"] == "FederalWithholding":
            why = "The changed reference shared the top-bracket value and the remaining published comparisons did not expose the difference."
        else:
            why = "The shipped assertions and archived comparisons accepted the changed value at all their exercised inputs."
        witness = record["witness"]
        lines.append(
            f"- {record['id']}, {record['arm']}, {record['form']}, {mutation['quantity']}. "
            f"The witness returned {witness['observed']:,} cents instead of {witness['correct']:,}. {why}"
        )
    if not missed:
        lines.append("Every eligible run triggered at least one current check.")
    if omitted:
        lines.extend(["", "## Left out or incomplete", ""])
        for record in omitted:
            reason = record.get("reason", record["status"])
            lines.append(f"- {record['id']}, {record['arm']}, {record['form']}. {reason[:1].upper() + reason[1:]}.")
    lines.extend([
        "", "## Scope", "",
        "These counts describe sensitivity for three selected entrants, the frozen edits, their shared archive and their current checks. Most edits are schedule cells, so the results share mechanisms and the observations are correlated.",
        "Replacing one threshold leaves the separately printed base amount and adjacent thresholds in place. These runs do not test copying a whole, internally consistent schedule from the wrong year.",
        "The experiment cannot estimate how often authors make these mistakes, how they would revise related specifications, or how the approaches generalize beyond these programs.",
        "A witness establishes an output change at one input. Build-rejected cases have no executable witness from the changed sources.",
        "Standard deductions are outside the input contract of ordinary income tax, which takes already-taxable income. They appear in a cross-check but cannot independently change a program answer here.", "",
    ])
    return "\n".join(lines)


def correct_proof_classifications(data):
    """A dependent missing declaration after a failed tactic is not a compiler detection."""
    for record in data["runs"]:
        info = record.get("check", {})
        if "compiler" not in info.get("observed", ()):
            continue
        for step in info["steps"]:
            if not step["name"].startswith("Lean:") or step["status"] != "FAILED":
                continue
            if step["categories"] == ["compiler"] and PROOF_ERROR.search("\n".join(step["diagnostics"])):
                step["categories"] = ["proof"]
                info["observed"] = sorted({kind for current in info["steps"] if not current.get("stale")
                                           and not current.get("propagated") for kind in current.get("categories", ())})


def save(data, mutations):
    expected = {
        (arm, form, mutation["id"])
        for arm in ARMS
        for form in FORMS
        for mutation in mutations
        if form != FORMS[2] or mutation["arms"][arm]["way2_real_extra"] is not None
    }
    actual = {(record["arm"], record["form"], record["id"]) for record in data["runs"]}
    if actual != expected or len(actual) != len(data["runs"]):
        raise ValueError("run record must contain exactly one entry for each applicable frozen recipe")
    data = scrub(data)
    correct_proof_classifications(data)
    apply_exclusions(data, mutations)
    output = HERE / "results.json"
    output.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
    (HERE / "README.md").write_text(report(data, mutations))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=CACHE / "planted")
    parser.add_argument("--work", type=Path, default=CACHE / "planted-work")
    parser.add_argument("--jobs", type=int, default=4, help="concurrent strong-test copies")
    parser.add_argument("--resume", type=Path, help="read completed runs from this JSON Lines journal")
    parser.add_argument("--report-only", action="store_true", help="render the report from results.json")
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error("--jobs must be positive")
    frozen = (HERE / "list.json").read_bytes()
    mutations = json.loads(frozen)["mistakes"]
    if args.report_only:
        data = json.loads((HERE / "results.json").read_text())
        if data["list_sha256"] != hashlib.sha256(frozen).hexdigest():
            parser.error("results.json belongs to a different frozen list")
        save(data, mutations)
        return
    previous = [] if not args.resume else [json.loads(row) for row in args.resume.read_text().splitlines()]
    completed = {(r["arm"], r["form"], r["id"]) for r in previous}
    args.work.mkdir(exist_ok=False)
    try:
        tmp = args.work / "tmp"
        tmp.mkdir()
        env = dict(os.environ, TMPDIR=str(tmp), GOTMPDIR=str(tmp), GOMAXPROCS="2")
        if "GO_ROOT" not in env:
            env["GO_ROOT"] = subprocess.check_output(["mise", "where", "go@1.28rc1"], text=True).strip()
        data = dict(list_sha256=hashlib.sha256(frozen).hexdigest(), baselines={}, runs=previous)
        for arm in ARMS:
            data["baselines"][arm] = baseline(args.source, args.work, arm, env, mutations)
        journal = args.work / "journal.jsonl"
        journal.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in previous))
        with ThreadPoolExecutor(max_workers=1) as lean, ThreadPoolExecutor(max_workers=args.jobs) as strong:
            futures = []
            for arm in ARMS:
                worker = lean if arm == "P" else strong
                for mutation in mutations:
                    for form in FORMS:
                        if (arm, form, mutation["id"]) in completed:
                            continue
                        if form == FORMS[2] and mutation["arms"][arm]["way2_real_extra"] is None:
                            continue
                        futures.append(worker.submit(one_run, args.work, env, arm, form, mutation))
            for future in as_completed(futures):
                result = scrub(future.result())
                data["runs"].append(result)
                with journal.open("a") as writer:
                    writer.write(json.dumps(result, ensure_ascii=False) + "\n")
                if len(data["runs"]) % 25 == 0:
                    counts = Counter(r["arm"] for r in data["runs"])
                    print(f"{len(data['runs'])}/{len(futures) + len(completed)} runs finished. {dict(counts)}", flush=True)
        data["runs"].sort(key=lambda r: (ARMS.index(r["arm"]), FORMS.index(r["form"]), r["id"]))
        save(data, mutations)
        print(f"Recorded {len(data['runs'])} runs in results.json.", flush=True)
    finally:
        shutil.rmtree(args.work)


if __name__ == "__main__":
    main()
