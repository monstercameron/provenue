"""Does the document behind a number speak for the period in which a rule uses the number?

`tools/lawcheck.py` compares a number with its quote. A true quote from last year's notice passes that test. This module adds the year.

**The period of the document.** `law/PERIODS.tsv` has one or more lines for every archived file, other than unindexed amounts in statutes, regulations and codes, from which a constant comes: from which day to which day
the amounts hold, and the words of the document that say so. The words must stand in the file, and the years of both days in the words. "-" is an open end: the document names none. "?" for both days
means that the document does not name a period; such constants are listed, not judged. The column `part` says for which constants a line speaks:
  whole            every constant from the file that no other line covers;
  section          every constant whose quote stands after these words and before the words of the next section line;
  quote            constants whose own quote contains the words;
  amount SHOWN     constants that the document prints as SHOWN (for "will increase from $1.16 to $1.19").

**The period of the rule**, in this order:
  1. a yes-or-no path in the rule that is taken only for some labels of a dated choice ("July 2025 to June 2026"): the periods of these labels. If the choice does not matter for the constant, the
     periods of all labels. A rule with two dated choices picks one of the two dates itself, so there it is enough that the document covers one of them;
  2. the year at the end of the rule's name;
  3. a line of `law/RULE_PERIODS.tsv`, with the words of the rule that say so. A rule without 1 and 2 whose text names a year other than 2026 must have such a line; `default` there means that somebody read
     these words and they are not about the period; they are then left out of the text. `stated` means that the rule itself warns that its amounts are of the year in these words. `Rule.choice` speaks of one choice of the rule, `Rule:constant` of one constant (a rate that the rule applies to one quarter only);
  4. the calendar year 2026, if the text of the rule or one of its conditions says "2026", and also if it says nothing. In the second case nobody warns the reader, and on January 1 the rule goes on
     to give the old amount. So a rule that says nothing and uses an amount from a document whose period ends is a problem in itself: it needs a year input, or a condition with a year.
A rule that calls another rule is followed into it, with the choice it hands on. A constant that no rule uses (a printed total in a theorem) has the year in its name or 2026.

The period of the rule must lie inside the period of the document. Besides, a year in the name of a constant must touch the period of its document, a quote that names years must
name one inside it, and in a quote of the form "from $1.16 to $1.19" the first amount needs a line of its own.

`law/RULES_WITHOUT_YEAR.tsv` lists the rules of point 4 that say nothing and are known and open, with what changes in 2027. The check fails on any other, and on a line there that is no longer needed.

`law/PERIOD_FINDINGS.tsv` lists contradictions that are known and open, with their effect. The check prints them and fails on any other, and on a line there that has become untrue.

Not checked: an old amount that a new document repeats in other words ("the current base ($184,500)"), if the line for the document is `whole` (for the notices that do this the lines are `quote`); statutory indexing clauses that identify amounts only by paragraph reference, unless the amounts are listed in `law/PERIODS.tsv`; which year a plan or a Go caller hands to a rule; whether the words "2026" in a rule are clear enough to warn a reader; a wrong day in these tables whose year is right.
"""
import json, re, pathlib
from datetime import date, timedelta
from itertools import product
from choicecheck import parse
ROOT = pathlib.Path(__file__).resolve().parent.parent
STANDING = re.compile(r"(federal/(usc|cfr)|florida/(statutes|rules))/")
YEAR = r"20[12]\d"
FIRST, LAST = date.min, date.max
DEFAULT = (date(2026, 1, 1), date(2026, 12, 31))
MONTHS = {m: i for i, m in enumerate("jan feb mar apr may jun jul aug sep oct nov dec".split(), 1)}


def month_end(y, m): return date(y + m // 12, m % 12 + 1, 1) - timedelta(1)


def label_period(label):
    """The days that a label of a choice names, or None: "Oct 2024 to Sep 2025", "July to September 2025", "Diesel 2027", "Before July 1 2026"."""
    s = re.sub(r"^Form [\w-]+: |^(Gasoline|Diesel) (?=20)", "", label)
    mon = r"([A-Z][a-z]{2})[a-z]*"
    if m := re.fullmatch(f"({YEAR})", s): return date(int(m[1]), 1, 1), date(int(m[1]), 12, 31)
    if m := re.fullmatch(f"{mon}(?: ({YEAR}))? to {mon} ({YEAR})", s):
        return date(int(m[2] or m[4]), MONTHS[m[1].lower()], 1), month_end(int(m[4]), MONTHS[m[3].lower()])
    if m := re.fullmatch(f"(From|Before) {mon} (\\d+) ({YEAR})", s):
        d = date(int(m[4]), MONTHS[m[2].lower()], int(m[3]))
        return (d, LAST) if m[1] == "From" else (FIRST, d - timedelta(1))
    return None


def day(s, open_end): return open_end if s == "-" else date.fromisoformat(s)
def show(p): return f"{'...' if p[0] == FIRST else p[0]} to {'...' if p[1] == LAST else p[1]}"
def inside(a, b): return b[0] <= a[0] and a[1] <= b[1]
def names_years(words, a, b): return all(d in ("-", "?") or re.search(rf"\b({d[:2]})?{d[2:4]}\b", words) for d in (a, b))


def rows(path, n):
    out = [l.split("\t") for l in path.read_text().splitlines()[1:] if l.strip()]
    for r in out:
        if len(r) != n: raise SystemExit(f"{path.name}: a line has {len(r)} columns, not {n}: {r[0]}")
    return out


class Documents:
    """law/PERIODS.tsv."""
    def __init__(self, norm, root=ROOT):
        self.root, self.norm, self.bad, self.by, self.text = root, norm, [], {}, {}
        for f, a, b, part, words in rows(root / "law/PERIODS.tsv", 5):
            words = norm(words)
            where = f"PERIODS.tsv, {f}: "
            if not (root / "law" / f).is_file(): self.bad.append(where + "no such file"); continue
            t = self.read(f)
            if not words or words not in t: self.bad.append(where + f"these words are not in the file: {words[:80]!r}"); continue
            if part == "section" and t.count(words) != 1: self.bad.append(where + f"these words stand there {t.count(words)} times, so they do not start one section: {words[:80]!r}")
            if (a == "?") != (b == "?"): self.bad.append(where + "one day is ? and the other is not")
            if not names_years(words, a, b): self.bad.append(where + f"the words do not name the years {a} to {b}: {words[:80]!r}")
            p = None if a == "?" else (day(a, FIRST), day(b, LAST))
            self.by.setdefault(f, []).append((part, p, words, t.find(words)))

    def read(self, f):
        if f not in self.text: self.text[f] = self.norm((self.root / "law" / f).read_text(errors="replace"))
        return self.text[f]

    def indexed(self, c):
        """A dated statute amount or a dollar figure named directly in an indexing clause."""
        path, shown = c["source"], c["shown"]
        if any(part == "amount " + shown for part, *_ in self.by.get(path, [])):
            return True
        if not path.startswith(("federal/usc/", "florida/statutes/")) or not shown.startswith("$"):
            return False
        # Search the operative text. Amendment notes can quote a superseded provision.
        text = self.read(path).split("===== SOURCE CREDIT AND NOTES =====", 1)[0]
        forms = [re.escape(shown) + r"(?!\d|[.,]\d)"]
        if re.fullmatch(r"\$0\.\d{2}", shown):
            cents = int(shown[3:])
            forms.append(rf"(?<!\d){cents}[- ]cents?\b")
        return any(re.search("|".join(forms), clause) for clause in re.findall(
            r"\bIn the case of (?:(?:\.(?=\d))|[^.;—])+? shall (?:each )?be increased by an amount equal to", text, re.I
        ))

    def period(self, c):
        """(period or None, (the words that say so, whether the line is for this amount alone)); raises LookupError if the table does not cover the constant."""
        lines, q = self.by.get(c["source"], []), self.norm(c["quote"])
        if not lines: raise LookupError(f"{c['source']} is not in law/PERIODS.tsv")
        hit = [l for l in lines if l[0] == "amount " + c["shown"]] or [l for l in lines if l[0] == "quote" and l[2] in q]
        if not hit:
            starts = sorted((l for l in lines if l[0] == "section"), key=lambda l: l[3])
            for m in re.finditer(re.escape(q), self.read(c["source"])) if starts else ():
                before = [l for l in starts if l[3] <= m.start()]
                hit += before[-1:] or [l for l in lines if l[0] == "whole"] or [None]
            if not starts: hit = [l for l in lines if l[0] == "whole"]
        if not hit or None in hit: raise LookupError(f"law/PERIODS.tsv has no line for this passage of {c['source']}")
        if len({l[1] for l in hit}) > 1: raise LookupError(f"the quote stands in parts of {c['source']} that speak for different periods; quote more words")
        return hit[0][1], (hit[0][2], hit[0][0].startswith("amount"))


class Rules:
    """The printed rules, their choices and their texts."""
    def __init__(self, norm, root=ROOT):
        self.body, self.labels, self.text, self.memo, self.bad, self.aside, self.stated = {}, {}, {}, {}, [], {}, {}
        for line in (root / "kernel/testdata/rules.sexp").read_text().splitlines():
            p = line.split("|", 3)
            if len(p) == 4: self.body[p[0]] = ([i.split(":")[0] for i in p[2].split(",") if i], parse(p[3])[0])
        for r in re.split(r"\n\t\tName: ", (root / "kernel/registry_gen.go").read_text())[1:]:
            name = re.match(r'"(\w+)"', r)[1]
            self.labels[name] = {n: u.split(",") for n, u in re.findall(r'\{Name: "(\w+)", Unit: "choice:([^"]*)"', r)}
            r = re.sub(r'(Law|Cite|Source|Quote|Unit): +"(?:[^"\\]|\\.)*"', "", r)
            self.text[name] = norm(" | ".join(json.loads(f'"{s}"') for s in re.findall(r'(?:Title|Doc|Text): "((?:[^"\\]|\\.)*)"', r)))
        self.declared = {}
        for rule, a, b, words in rows(root / "law/RULE_PERIODS.tsv", 4):
            fn, choice, constant = re.fullmatch(r"(\w+)(?:\.(\w+))?(?::(\w+))?", rule).groups()
            where = f"RULE_PERIODS.tsv, {rule}: "
            if fn not in self.text: self.bad.append(where + "no such rule"); continue
            if constant and constant not in self.reach(fn, [None] * len(self.body[fn][0])): self.bad.append(where + "the rule does not use this constant")
            if norm(words) not in (",".join(self.labels[fn].get(choice, [])) if choice else self.text[fn]): self.bad.append(where + f"these words are not in the rule: {words[:80]!r}")
            if a != b and {a, b} & {"default", "stated"}: self.bad.append(where + f"one day is {a} and the other is {b}")
            elif a not in ("default", "stated") and not names_years(words, a, b): self.bad.append(where + f"the words do not name the years {a} to {b}")
            if a == "stated": self.stated.setdefault(fn, []).extend(label_period(y) for y in re.findall(rf"\b{YEAR}\b", words))
            if a in ("default", "stated") and not choice: self.aside.setdefault(fn, []).append(norm(words))
            self.declared[rule] = None if a in ("default", "stated") else (day(a, FIRST), day(b, LAST))

    def reach(self, fn, args):
        """The constants that the rule reads when the arguments are known (a number) or not (None)."""
        key = fn, tuple(args)
        if key in self.memo: return self.memo[key]
        out, (names, body) = set(), self.body[fn]

        def ev(x, env):
            if isinstance(x, str): return int(x) if re.fullmatch(r"-?\d+", x) else env.get(x)
            op = x[0]
            if op == "cst": out.add(x[1]); return int(x[2])
            if op == "let": return ev(x[3], env | {x[1]: ev(x[2], env)})
            if op == "sum": ev(x[2], env); ev(x[3], env | {x[1]: None}); return None
            if op == "call": out.update(self.reach(x[1], [ev(y, env) for y in x[2:]])); return None
            a, b = ev(x[1], env), ev(x[2], env)
            if op in ("if==", "if<="):
                if a is not None and b is not None: return ev(x[3 if (a == b if op == "if==" else a <= b) else 4], env)
                t, e = ev(x[3], env), ev(x[4], env)
                return t if t == e else None
            if a is None or b is None: return None
            return {"+": a + b, "-": a - b, "*": a * b, "/": a // b if b > 0 else None, "min": min(a, b), "max": max(a, b)}[op]
        ev(body, dict(zip(names, args)))
        self.memo[key] = out
        return out

    def years(self, fn):
        """The years in the text of the rule, without the words that somebody read and set aside."""
        t = self.text[fn]
        for words in self.aside.get(fn, []): t = t.replace(words, "")
        t = re.sub(rf"\bchecked (through )?[A-Z][a-z]+ \d+, {YEAR}\b", "", t)  # the day of our look into the archive is no period of the rule
        return set(re.findall(rf"\b{YEAR}\b", t))

    def uses(self, fn, dated_constants):
        """For each constant of the rule: a list of alternatives; at every place in the list one of the periods must lie inside the document's period."""
        names, own = self.body[fn][0], self.labels[fn]
        choices = {}
        for n, ls in own.items():
            if f"{fn}.{n}" in self.declared: continue
            ps = [label_period(l) for l in ls]
            if any(ps): choices[n] = ps
            if any(p is None and re.search(rf"\b{YEAR}\b", l) for p, l in zip(ps, ls)) and self.reach(fn, [None] * len(names)) & dated_constants:
                self.bad.append(f"{fn}: a label of {n} names a year in a way that cannot be read; add a line {fn}.{n} to law/RULE_PERIODS.tsv")
        got = {}
        for combo in product(*(range(len(ps)) for ps in choices.values())):
            env = dict(zip(choices, combo))
            for c in self.reach(fn, [env.get(n) for n in names]): got.setdefault(c, []).append(tuple((choices[n][i], own[n][i]) for n, i in env.items()))
        if choices: return {c: [[(p or DEFAULT, f'"{l}"') for p, l in combo] for combo in combos] for c, combos in got.items()}
        year = re.search(rf"{YEAR}$", fn)
        if year: use = label_period(year[0]), "the year in its name"
        elif self.declared.get(fn): use = self.declared[fn], "its own words"
        else:
            use = DEFAULT, "the default"
            if self.years(fn) - {"2026"} and self.reach(fn, [None] * len(names)) & dated_constants:
                self.bad.append(f"{fn}: its text names a year other than 2026; say in law/RULE_PERIODS.tsv for which period it holds")
        return {c: [[(self.declared[f"{fn}:{c}"], "its own words") if f"{fn}:{c}" in self.declared else use]] for c in got}


def name_year(name):
    m = re.search(rf"{YEAR}", name) or re.search(r"(?<=Mill)\d\d", name)
    return label_period(m[0] if len(m[0]) == 4 else "20" + m[0]) if m else None


def check(params, norm, root=ROOT):
    """(problems, open findings, rules without a year, constants that cannot be decided, number of uses that were compared)"""
    docs, rules = Documents(norm, root), Rules(norm, root)
    dated = {p["name"]: p for p in params if not STANDING.match(p["source"]) or docs.indexed(p)}
    bad, undecided, wrong, period, silent, count, seen = docs.bad + rules.bad, {}, {}, {}, {}, 0, set()
    rules.bad = []
    for n, p in dated.items():
        try: period[n], words = docs.period(p)
        except LookupError as e: bad.append(f"{n}: {e}"); continue
        if period[n] is None and STANDING.match(p["source"]):
            bad.append(f"{n}: an indexed statutory amount needs a dated line in law/PERIODS.tsv")
            continue
        if period[n] is None: undecided.setdefault((p["source"], words[0]), []).append(n); continue
        if re.search(rf"\bfrom {re.escape(p['shown'])}(?: [a-z]+){{0,4}} to ", norm(p["quote"])) and not words[1]:
            bad.append(f"{n}: the quote says that {p['shown']} is the amount before the change; give it a line of its own in law/PERIODS.tsv")
        years = [label_period(y) for y in re.findall(rf"(?<![\d.,$]){YEAR}(?![.,]?\d)", p["quote"])]
        if years and not words[1] and not any(period[n][0] <= y[1] and y[0] <= period[n][1] for y in years): bad.append(f"{n}: the quote names only years outside {show(period[n])}, for which {p['source']} speaks")
        y = name_year(n)
        if y and not (period[n][0] <= y[1] and y[0] <= period[n][1]): bad.append(f"{n}: the name says {y[0].year}, but {p['source']} speaks for {show(period[n])}")

    def compare(who, n, alternatives):
        nonlocal count
        if period.get(n) is None: return
        for any_of in alternatives:
            count += 1
            if not any(inside(p, period[n]) for p, _ in any_of):
                wrong.setdefault((who, dated[n]["source"]), {}).setdefault((" or ".join(f"{show(p)} ({why})" for p, why in any_of), show(period[n])), set()).add(n)
    for fn in rules.text:
        uses = rules.uses(fn, set(dated))
        seen |= set(uses)
        for n, alternatives in uses.items():
            if n in dated: compare(fn, n, alternatives)
        ends = sorted(n for n, alternatives in uses.items() if period.get(n) and period[n][1] != LAST and not any(y[0] <= period[n][1] and period[n][0] <= y[1] for y in rules.stated.get(fn, [])) and any(why == "the default" for any_of in alternatives for _, why in any_of))
        if ends and "2026" not in rules.years(fn): silent[fn] = ends
    for n in dated:
        if n not in seen: compare("no rule", n, [[(name_year(n) or DEFAULT, "a printed amount in a theorem")]])
    bad += rules.bad
    known = {(rule, source): (pattern, effect) for rule, source, pattern, effect in rows(root / "law/PERIOD_FINDINGS.tsv", 4)}
    open_ = []
    for (who, source), cases in sorted(wrong.items()):
        for (use, doc), names in cases.items():
            line = f"{who} uses {', '.join(sorted(names)[:4])}{f' and {len(names) - 4} more' if len(names) > 4 else ''} for {use}, but {source} speaks for {doc}"
            pattern, effect = known.get((who, source), ("", ""))
            if pattern and all(re.fullmatch(pattern, n) for n in names): open_.append(f"{line}. {effect}")
            else: bad.append(line)
    bad += [f"PERIOD_FINDINGS.tsv: {who} no longer contradicts {source}; remove the line" for who, source in known if (who, source) not in wrong]
    listed = {rule: effect for rule, effect in rows(root / "law/RULES_WITHOUT_YEAR.tsv", 2)}
    for fn, names in silent.items():
        if fn not in listed:
            bad.append(f"{fn} says nowhere for which year it holds, but uses {', '.join(names[:3])}{f' and {len(names) - 3} more' if len(names) > 3 else ''} from {dated[names[0]]['source']}, which speaks for {show(period[names[0]])}: "
                       "give it a year input or a condition with the year")
    bad += [f"RULES_WITHOUT_YEAR.tsv: {fn} is no longer a rule without a year; remove the line" for fn in listed if fn not in silent]
    return bad, open_, {fn: listed[fn] for fn in silent if fn in listed}, undecided, count
