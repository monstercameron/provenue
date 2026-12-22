#!/usr/bin/env python3
"""A rule or plan that hands a choice on to another rule must mean the same list of labels: number 16 is Miami in one list of places and Miami Gardens in
another. Reads kernel/testdata/rules.sexp and plans.sexp, follows names given to a choice and both sides of an "if", and fails on a handover between different
lists and on a choice that went through arithmetic or another rule first, which it cannot follow. A plan's own inputs have no labels there, so for them it
checks that all rules in the plan that get the same input mean the same list. A label may be narrower than the label of the rule that gets it: "Married filing jointly" may
go to "Married filing jointly or surviving spouse", not the other way round. For a plan's own input every place needs a label that suits all rules that get it. Whether callers in Go fill a plan's input from that list is not checked here."""
import re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent


def parse(s):
    stack = [[]]
    for k in re.findall(r"\(|\)|[^\s()]+", s):
        if k == "(": stack.append([])
        elif k == ")": x = stack.pop(); stack[-1].append(x)
        else: stack[-1].append(k)
    return stack[0]


def names(x):
    return {n for y in x for n in names(y)} if isinstance(x, list) else {x}


def alternatives(unit):
    return [set(label.split(" or ")) for label in unit.removeprefix("choice:").split(",")]


def common(a, b):
    """The list whose labels suit both lists, or None if some place has no such label."""
    both = [x & y for x, y in zip(alternatives(a), alternatives(b))]
    return "choice:" + ",".join(" or ".join(sorted(x)) for x in both) if len(alternatives(a)) == len(alternatives(b)) and all(both) else None


def narrower(a, b):
    x, y = alternatives(a), alternatives(b)
    return len(x) == len(y) and all(p <= q for p, q in zip(x, y))


def check(registry, rules, plans):
    labels = {}
    for r in re.split(r'\n\t\tName: ', registry)[1:]:
        labels[re.match(r'"(\w+)"', r).group(1)] = re.findall(r'\{Name: "(\w+)", Unit: "([^"]*)"', r)
    count, literal, bad, asked = 0, 0, [], {}

    def hand(x, unit, env, where):
        """x is handed to an input with the list unit. env maps a name to its list, to "" (an amount or a
        count), to "number" (a number written in the source) or to None (a choice that we lost)."""
        nonlocal count, literal
        if isinstance(x, list) and x and x[0].startswith("if"):
            for y in x[3:]: hand(y, unit, env, where)
        elif isinstance(x, list) and x and x[0] == "let":
            hand(x[3], unit, env | {x[1]: origin(x[2], env)}, where)
        elif origin(x, env) == "number":
            literal += 1
        elif isinstance(x, str) and x in env and env[x] == "free":
            count += 1
            env[x] = unit
            asked[x] = True
        elif isinstance(x, str) and env.get(x):
            count += 1
            if asked.get(x) and common(env[x], unit): env[x] = common(env[x], unit)
            elif not narrower(env[x], unit): bad.append(f"{where}: {x} means another list\n    {env[x][:150]}\n    {unit[:150]}")
        elif isinstance(x, str) and x in env and env[x] is not None or isinstance(x, list) and not any(env.get(n, "") not in ("", "number") for n in names(x)):
            bad.append(f"{where}: {x} is no choice")
        else:
            bad.append(f"{where}: cannot follow the choice through {x}")

    def origin(x, env):
        if isinstance(x, str): return "number" if re.fullmatch(r"-?\d+", x) else env.get(x, "")
        if x and x[0] in ("+", "-", "min", "max") and all(origin(y, {}) == "number" for y in x[1:]): return "number"  # a plan writes 2 as 1 + 1
        if x and x[0].startswith("if"):
            found = {origin(y, env) for y in x[3:]}
            return found.pop() if len(found) == 1 else None
        return None if x and x[0] not in ("cst", "call") and any(env.get(n, "") not in ("", "number") for n in names(x)) else ""

    def walk(x, env, where):
        if not isinstance(x, list) or not x: return
        if x[0] == "let":
            walk(x[2], env, where)
            return walk(x[3], env | {x[1]: origin(x[2], env)}, where)
        if x[0] == "call":
            if x[1] in labels and len(labels[x[1]]) != len(x) - 2: bad.append(f"{where}: {x[1]} gets {len(x) - 2} arguments")
            for arg, (name, unit) in zip(x[2:], labels.get(x[1], [])):
                if unit.startswith("choice:"): hand(arg, unit, env, f"{where} -> {x[1]}.{name}")
        for y in x[1:]: walk(y, env, where)

    for line in rules.splitlines():
        p = line.split("|", 3)
        if len(p) == 4:
            own = {n: u if u.startswith("choice:") else "" for n, u in labels.get(p[0], [])}
            for x in parse(p[3]): walk(x, own, p[0])
    plan, env, alias = "", {}, {}
    for line in plans.splitlines():
        p = line.split("|")
        if p[0] == "plan": plan, env, alias = p[1], {}, {}; asked.clear()
        elif p[0] in ("input", "row"): env[p[1]] = "free"
        elif p[0] == "step":
            # A step that only gives another name to a value shares its list with it.
            tree = parse(re.sub(r"[\w.]+", lambda m: alias.get(m[0], m[0]), p[3]))
            if len(tree) == 1 and isinstance(tree[0], str) and tree[0] in env: alias[p[1]] = tree[0]
            else: env[p[1]] = origin(tree[0], env) if len(tree) == 1 else ""
            for x in tree: walk(x, env, f"{plan}.{p[1]}")
    return count, literal, bad


if __name__ == "__main__":
    count, literal, bad = check(*((ROOT / p).read_text() for p in ("kernel/registry_gen.go", "kernel/testdata/rules.sexp", "kernel/testdata/plans.sexp")))
    # Planted faults: a check that finds nothing must be able to find something.
    plant = "Planted|rule|x:0:1|"
    registry = '\n\t\tName: "A"\n{Name: "place", Unit: "choice:x,y"}\n\t\tName: "Planted"\n{Name: "p", Unit: "choice:y,x"}\n'
    for body in ("(call A p)", "(let q p (call A q))", "(call A (+ p 0))", "(call A (min p 1))", "(call A (if== p 1 p 0))", "(call A (+ 1 (min p 1)))"):
        if not check(registry, plant + body, "")[2]: bad.append(f"the check misses the planted fault {body}")
    if not check(registry.replace("y,x", "z"), "", "plan|P|\ninput|p|0|1\nstep|q||p\nstep|a||(call A p)\nstep|b||(call Planted q)\n")[2]: bad.append("the check misses the planted fault in a plan")
    registry = '\n\t\tName: "A"\n{Name: "s", Unit: "choice:x,y or w"}\n\t\tName: "Planted"\n{Name: "p", Unit: "choice:x or w,y"}\n'
    if not check(registry, plant + "(call A p)", "")[2]: bad.append("the check misses a label that is wider than the label of the rule")
    both = "plan|P|\ninput|p|0|1\nstep|a||(call A p)\nstep|b||(call Planted p)\n"
    if check(registry, "", both)[2]: bad.append("the check refuses a plan's input that has a common list")
    if not check(registry.replace("x or w,y", "w,y"), "", both)[2]: bad.append("the check misses a plan's input without a common list")
    print(*bad, sep="\n", end="\n" if bad else "")
    print(f"choicecheck: {count} choices handed to rules by rules and plans, {literal} given as a number in the source, {len(bad)} problems")
    sys.exit(bool(bad))
