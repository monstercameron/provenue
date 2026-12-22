#!/usr/bin/env python3
"""Put one small fault at a time into the proved rules and see whether anything objects.

usage: python3 bench/mutation/lean.py [-j workers] [-only File.lean] [-o results.json]

Only the rules are changed (bodies, expression helpers, and which constant a rule or table names). Theorems and the definitions that state the law are
never touched: they are the test. Each mutant is one changed copy of one Lean file, checked by itself. Outcomes:

  invalid   the changed definition no longer type-checks
  proof     a theorem in the same file fails
  safety    the theorems pass, but the overflow and range check of Library.lean would fail
  same      nothing fails, and the rule gives the same answers on every probe: probably not a fault at all
  survived  nothing in the file fails although the answers changed; see lean_full.py for the whole-library build

`changed` in the output says whether any probe gave a different answer, for every outcome. A proof failure with changed = false is a false alarm.
"""
import argparse, json, os, pathlib, random, re, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

ROOT = pathlib.Path(__file__).resolve().parents[2]
PROOFS = ROOT / "proofs"
FAMILIES = "Flat|PerUnit|PerHundred|Rated|Late|Included|AtLeast|IncludedBy|LateLeast|List Item|Item|List IncludedBy"
DECL = re.compile(r"^(?:@\[[^\]]*\]\s*)?(?:private |protected )?(def|theorem|example|structure|inductive|abbrev|instance|namespace|end|open|mutual)\b\s*(\S*)", re.M)

PROBE = r'''
namespace TaxKernel.Mutation
open TaxKernel
def near (cs : List Int) (i : Input) : List Int :=
  let c2 := cs.flatMap fun c => [c - 1, c, c + 1, 2 * c]
  (([i.lo, i.lo + 1, i.hi - 1, i.hi, (i.lo + i.hi) / 2] ++ c2).filter fun x => i.lo ≤ x ∧ x ≤ i.hi).eraseDups
def hash (r : Rule) (cs : List Int) (n : Nat) : Nat × Bool := Id.run do
  let ps := (r.inputs.map (near cs)).toArray
  let mut seed : Nat := 88172645463325252
  let mut h : Nat := 7
  for _ in [0:n] do
    let mut pt : List Int := []
    for i in r.inputs, k in [0:100] do
      seed := (seed * 6364136223846793005 + 1442695040888963407) % 18446744073709551616
      let x := seed / 4294967296
      seed := (seed * 6364136223846793005 + 1442695040888963407) % 18446744073709551616
      let y := seed / 2048
      let c := ps[k]!
      let z : Int := if x % 2 = 0 ∧ c ≠ [] then c.getD ((x / 2) % c.length) i.lo
        else i.lo + (y : Int) % (min (i.hi - i.lo + 1) (10 ^ (1 + (x / 2) % 13)))
      pt := pt ++ [z]
    h := (h * 1000003 + (r.run pt % 1000000007).toNat) % 2305843009213693951
  return (h, r.safe)
end TaxKernel.Mutation
'''


def masked(s):
    """Same length, with strings and comments blanked."""
    s = re.sub(r'"(?:\\.|[^"\\])*"', lambda m: '"' + " " * (len(m[0]) - 2) + '"', s)
    s = re.sub(r"/-.*?-/", lambda m: re.sub(r"[^\n]", " ", m[0]), s, flags=re.S)
    return re.sub(r"--[^\n]*", lambda m: " " * len(m[0]), s)


def atom(s, i):
    while s[i].isspace():
        i += 1
    if s[i] != "(":
        j = i
        while j < len(s) and not s[j].isspace() and s[j] not in "),]}":
            j += 1
        return i, j
    d, j = 0, i
    while True:
        d += (s[j] == "(") - (s[j] == ")")
        j += 1
        if d == 0:
            return i, j


def mutants(path):
    src = path.read_text()
    m = masked(src)
    decls = [(x.start(), x[1], x[2]) for x in DECL.finditer(m)] + [(len(m), "end", "")]
    params = {x[1]: (int(x[2].replace("_", "")), x[3]) for x in re.finditer(r'def ([^\s:]+) : Param := ⟨"[^"]*", (-?[\d_]+), "([^"]*)"', src)}
    rnd = random.Random(path.name)
    out = []

    def put(a, b, new, op, where):
        out.append({"file": str(path.relative_to(PROOFS)), "line": src.count("\n", 0, a) + 1, "rule": where, "op": op, "from": src[a:b], "to": new, "a": a, "b": b})

    for (start, kind, name), (stop, _, _) in zip(decls, decls[1:]):
        if kind != "def":
            continue
        head = re.match(r"(?:private )?def\s+\S+?[^=]*?:\s*(" + FAMILIES + r"|Rule|Expr)\s*:=", m[start:stop])
        if not head:
            continue
        typ, lo = head[1], start + head.end()
        if typ == "Rule":
            b = m.find("body :=", lo, stop)
            if b >= 0:
                lo = b + len("body :=")
            elif "with" not in m[lo:stop]:
                continue
        text = m[lo:stop]
        for x in re.finditer(r"(?<![\w.])([A-Za-z_][\w']*)(?![\w'])", text):
            if x[1] in params:
                val, unit = params[x[1]]
                others = [p for p, (v, u) in params.items() if u == unit and v != val]
                if others:
                    put(lo + x.start(), lo + x.end(), rnd.choice(sorted(others)), "wrong constant", name)
        if typ not in ("Rule", "Expr"):
            continue
        nvar = max([int(x[1]) for x in re.finditer(r"\bv (\d+)", text)] + [0]) + 1
        for x in re.finditer(r"\bv (\d+)", text):
            if nvar > 1:
                put(lo + x.start(1), lo + x.end(1), str(rnd.choice([k for k in range(nvar) if k != int(x[1])])), "wrong variable", name)
        for x in re.finditer(r" ([+\-]) (?=\S)", text):
            put(lo + x.start(1), lo + x.end(1), "-" if x[1] == "+" else "+", "plus/minus", name)
        for x in re.finditer(r"\.(min|max) ", text):
            put(lo + x.start(1), lo + x.end(1), "max" if x[1] == "min" else "min", "min/max", name)
        for x in re.finditer(r"\.(ifLe|ifEq) ", text):
            a, b = atom(m, lo + x.end())
            put(a, b, f"({src[a:b]} + 1)", "boundary by one", name)
            c, d = atom(m, b)
            t1 = atom(m, d)
            try:
                t2 = atom(m, t1[1])
            except IndexError:
                continue
            if m[t1[0]:t1[1]] != "<|" and m[t2[0]:t2[1]] not in ("<|", "") and t2[1] <= stop:
                put(t1[0], t2[1], f"{src[t2[0]:t2[1]]} {src[t1[0]:t1[1]]}", "branches swapped", name)
        for x in re.finditer(r"\bhalfUp\.app", text):
            put(lo + x.start(), lo + x.end(), "ceilDiv.app", "wrong rounding", name)
        for x in re.finditer(r"\bceilDiv\.app", text):
            put(lo + x.start(), lo + x.end(), "halfUp.app", "wrong rounding", name)
        for x in re.finditer(r"\batRate (?=[(\w])", text):
            a1 = atom(m, lo + x.end())
            a2 = atom(m, a1[1])
            put(lo + x.start(), a2[1], f"ceilDiv.app [{src[a1[0]:a1[1]]} * {src[a2[0]:a2[1]]}, rateScale]", "wrong rounding", name)
        for x in re.finditer(r"(?<![\w.])(?<!\bv )(\d[\d_]*)(?![\w.])", text):
            put(lo + x.start(), lo + x.end(), str(int(x[1].replace("_", "")) + 1), "number off by one", name)
    return src, decls, out


def rule_list(src):
    ns = re.findall(r"^namespace (\S+)", src, re.M)[0]
    return f"{ns}.{re.findall(r'^def (\w*Rules) : List Rule', src, re.M)[-1]}"


def lean(text, tag, timeout=600):
    with tempfile.NamedTemporaryFile("w", suffix=".lean", prefix=f"mut-{tag}-", delete=False, dir=os.environ.get("TMPDIR")) as f:
        f.write(text)
    try:
        for _ in range(6):
            p = subprocess.run(["lean", "-M", "3000", f.name], cwd=PROOFS, env=ENV, capture_output=True, text=True, timeout=timeout)
            if p.returncode >= 0 and "excessive memory" not in p.stdout + p.stderr:
                return p.stdout + p.stderr
            time.sleep(15)  # killed for lack of memory: this says nothing about the mutant, so try again
        return "KILLED"
    except subprocess.TimeoutExpired:
        return "TIMEOUT"
    finally:
        os.unlink(f.name)


def tail(rules, consts):
    return PROBE + "\n".join(
        f'#eval IO.println (let r := ({rules}).getD {i} default; let (h, s) := TaxKernel.Mutation.hash r {c} {POINTS}; s!"MUT {{r.fn}} {{h}} {{s}}")' for i, c in enumerate(consts)) + "\n"


def results(out):
    return {x[1]: (x[2], x[3] == "true") for x in re.finditer(r"^MUT (\S+) (\d+) (\w+)", out, re.M)}


def main():
    global ENV, POINTS
    ap = argparse.ArgumentParser()
    ap.add_argument("-j", type=int, default=10)
    ap.add_argument("-only")
    ap.add_argument("-op", help="only this kind of fault, for example 'wrong constant'")
    ap.add_argument("-resume", action="store_true", help="keep the files already in the result")
    ap.add_argument("-points", type=int, default=600)
    ap.add_argument("-max", type=int, default=0, help="at most this many mutants per file (0: all)")
    ap.add_argument("-unseen", nargs="*", default=[], help="result files; leave out the faults that are in them")
    ap.add_argument("-o", default=str(ROOT / "bench/mutation/lean.json"))
    args = ap.parse_args()
    POINTS = args.points
    env = subprocess.run(["mise", "x", "--", "lake", "env"], cwd=PROOFS, capture_output=True, text=True).stdout
    ENV = dict(os.environ) | dict(l.split("=", 1) for l in env.splitlines() if "=" in l)
    key = lambda m: (m["file"], m["rule"], m["op"], m["from"], m["to"])
    seen = {key(m) for f in args.unseen for m in json.loads(pathlib.Path(f).read_text())}
    files = sorted(PROOFS.glob("TaxKernel/*/*.lean")) + [PROOFS / "TaxKernel/Composite.lean"]
    everything = json.loads(pathlib.Path(args.o).read_text()) if args.resume and pathlib.Path(args.o).exists() else []
    finished = {m["file"] for m in everything}
    pool = ThreadPoolExecutor(args.j)
    for path in files:
        if (args.only and args.only not in str(path)) or str(path.relative_to(PROOFS)) in finished:
            continue
        t0 = time.time()
        src, decls, muts = mutants(path)
        muts = [m for m in muts if args.op in (None, m["op"])]
        muts = [m for m in muts if key(m) not in seen]
        if not muts:
            continue
        if args.max and len(muts) > args.max:
            muts = sorted(random.Random(1).sample(muts, args.max), key=lambda x: x["a"])
        rules = rule_list(src)
        dump = lean(src + f'\n#eval IO.println (String.join (({rules}).map fun r => s!"CST {{(r.body.csts.map (·.2)).eraseDups}}\\n"))\n', "base")
        consts = re.findall(r"CST (\[.*?\])", dump, re.S)
        t1 = time.time()
        end = tail(rules, consts)
        base_out = lean(src + end, "base")
        base = results(base_out)
        if "error" in base_out or not base:
            sys.exit(f"baseline of {path.name} does not pass:\n{base_out[:2000]}")
        one = time.time() - t1

        def run(mut):
            text = src[: mut["a"]] + mut["to"] + src[mut["b"]:]
            shift = mut["b"] - mut["a"] - len(mut["to"])
            out = lean(text + end, "m")
            got = results(out)
            bad_defs, bad_thms = set(), []
            lines = [0]
            for ch in re.finditer("\n", text):
                lines.append(ch.end())
            for e in re.finditer(r"\.lean:(\d+):\d+: error", out):
                pos = lines[min(int(e[1]), len(lines)) - 1]
                if pos >= len(src) - shift:
                    continue
                kind, nm = [(k, n) for s, k, n in decls if s - (shift if s > mut["a"] else 0) <= pos][-1]
                (bad_thms.append(nm) if kind in ("theorem", "example") else bad_defs.add(nm))
            mut["changed"] = sorted(f for f in base if got.get(f, (None,))[0] != base[f][0])
            if out in ("TIMEOUT", "KILLED"):
                mut["outcome"] = out.lower()
            elif bad_defs or len(got) < len(base):
                mut["outcome"] = "invalid"
            elif bad_thms:
                mut["outcome"], mut["theorems"] = "proof", sorted(set(bad_thms))
            elif not all(s for _, s in got.values()):
                mut["outcome"] = "safety"
            else:
                mut["outcome"] = "survived" if mut["changed"] else "same"
            return mut

        done = list(pool.map(run, muts))
        everything += done
        tally = {}
        for d in done:
            tally[d["outcome"]] = tally.get(d["outcome"], 0) + 1
        print(f"{path.relative_to(PROOFS)}: {len(done)} mutants, one check {one:.1f} s, total {time.time()-t0:.0f} s: {tally}", flush=True)
        for d in done:
            if d["outcome"] in ("survived", "timeout", "killed"):
                print(f"   {d["outcome"].upper()} {d['file']}:{d['line']} {d['rule']}: {d['op']}: {d['from']} -> {d['to']}  changes {d['changed'][:4]}")
        pathlib.Path(args.o).write_text(json.dumps(everything, indent=1, ensure_ascii=False) + "\n")


main()
