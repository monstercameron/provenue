#!/usr/bin/env python3
"""Freeze, rebuild, check and score one finished run.

usage: finish.py RUNS NUMBER POINTS LOGS     writes RUNS/result-NN.json
1. The directory is copied as it was left. 2. P: build products are deleted, Lean builds everything again and prints the Go; differences from the delivered Go are reported and the printed files are scored.
3. An independent `./check -v`. 4. score.py. 5. audit.py."""
import json, os, pathlib, shutil, subprocess, sys, time
runs, n, points, logs = pathlib.Path(sys.argv[1]).resolve(), int(sys.argv[2]), pathlib.Path(sys.argv[3]).resolve(), sys.argv[4]
HERE = pathlib.Path(__file__).resolve().parent
run = next(r for r in json.loads((runs / "runs.json").read_text()) if r["run"] == n)
src, kept = runs / f"run-{n:02d}", runs / f"kept-{n:02d}"
if not kept.exists(): shutil.copytree(src, kept, symlinks=True, ignore=shutil.ignore_patterns(".lake"))
work = runs / f"work-{n:02d}"
shutil.rmtree(work, ignore_errors=True); shutil.copytree(kept, work, symlinks=True)
sh = lambda cmd, limit=900: subprocess.run(["bash", "-c", cmd], cwd=work, capture_output=True, text=True, timeout=limit)
result = dict(run)
if run["arm"] == "P":
    t = time.time()
    try: b = sh('. tools/env.sh; cd proofs && lake build TaxKernel emit && lake exe emit ../kernel && cd .. && gofmt -w kernel/*_gen.go')
    except subprocess.TimeoutExpired: b = None
    result["rebuild"] = dict(ok=bool(b) and b.returncode == 0, seconds=round(time.time() - t), tail=(b.stdout + b.stderr)[-1500:] if b and b.returncode else "")
    d = subprocess.run(["diff", "-rq", str(kept / "kernel"), str(work / "kernel")], capture_output=True, text=True).stdout
    result["printed files differ from delivered"] = d.splitlines()
try:
    c = sh("./check -v"); result["check"] = dict(passed=c.returncode == 0, tail=(c.stdout + c.stderr)[-1800:])
except subprocess.TimeoutExpired: result["check"] = dict(passed=False, tail="more than 15 minutes")
s = subprocess.run([sys.executable, str(HERE / "score.py"), str(work), str(points / run["task"])], capture_output=True, text=True, env=os.environ)
result["score"] = json.loads(s.stdout) if s.returncode == 0 else dict(built=False, error=(s.stdout + s.stderr)[-1500:])
a = subprocess.run([sys.executable, str(HERE / "audit.py"), logs, str(src)], capture_output=True, text=True)
result["audit"] = json.loads(a.stdout) if a.returncode == 0 else a.stderr
(runs / f"result-{n:02d}.json").write_text(json.dumps(result, indent=1))
shutil.rmtree(work)
f = result["score"].get("functions", {})
print(n, run["arm"], run["task"], run["model"], "| check passed:", result["check"]["passed"], "| rebuild:", result.get("rebuild", {}).get("ok"), "| wrong:", [k for k, v in f.items() if v["wrong"]] if f else result["score"],
      "|", {k: result["audit"][k] for k in ("minutes", "tokens", "outside")} | {"look": [x[0] if run["task"] == "act" else x for x in result["audit"]["look"]]} if isinstance(result["audit"], dict) else result["audit"])  # commands of act runs may quote the act
