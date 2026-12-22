#!/usr/bin/env python3
"""Read the complete log of one run and list what it touched outside its directory.

usage: audit.py LOGS RUN_DIR      LOGS is the folder with the session logs (JSON lines), RUN_DIR the directory of the run
Prints JSON: model, start, end, minutes, tokens, tool calls, and every path or tool that a run was not allowed to use."""
import collections, datetime, json, pathlib, re, sys
logs, run = pathlib.Path(sys.argv[1]), sys.argv[2].rstrip("/")
ALLOWED = ("/usr/", "/bin/", "/dev/", "/proc/", "/etc/", "/lib")  # the system
TOOLS = re.compile(r"/installs/(go|lean)/|/\.cache/go-build|/\.elan|/share/mise")
stamp = lambda s: datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))
mine = [f for f in logs.rglob("*.jsonl") if (t := f.open(errors="replace").read(200_000)) and f"Your directory is {run} " in t]
if len(mine) != 1: sys.exit(f"{len(mine)} logs for {run}: {mine}")
rows = [json.loads(l) for l in mine[0].open()]
times = [stamp(r["timestamp"]) for r in rows if r.get("timestamp")]
tokens, seen, tools, models, outside, other = collections.Counter(), {}, collections.Counter(), set(), [], []
for r in rows:
    m = r.get("message") or {}
    if r.get("type") != "assistant": continue
    models.add(m.get("model"))
    if m.get("usage"): seen[m["id"]] = m["usage"]
    for c in m.get("content") or []:
        if c.get("type") != "tool_use": continue
        tools[c["name"]] += 1
        text = json.dumps(c["input"])
        if c["name"] not in ("Bash", "Read", "Edit", "Write", "NotebookEdit", "TaskOutput", "TaskStop", "KillShell", "TodoWrite", "Grep", "Glob", "ToolSearch"): other.append([c["name"], text[:300]])
        for p in re.findall(r"(?<![\w.$}*)\]])(?:~|/(?:home|tmp|var|opt|root|mnt|run|usr|etc|srv))[^\s\"'`;|&()<>\\,]*", text):
            if not (p.startswith(run) or p.startswith(ALLOWED) or TOOLS.search(p) or p in ("/tmp", "/dev/null")): outside.append(p)
        if re.search(r"\b(curl|wget|git clone|nc|ssh)\b|https?://", text) and c["name"] == "Bash": other.append(["network?", text[:300]])
        if ".." in text and re.search(r"(?:^|[\s\"'=])(?:\.\./){2,}", text): other.append(["parent folders", text[:300]])
for u in seen.values():
    tokens["written"] += u.get("output_tokens", 0)
    tokens["read new"] += u.get("input_tokens", 0) + u.get("cache_creation_input_tokens", 0)
    tokens["read again"] += u.get("cache_read_input_tokens", 0)
print(json.dumps(dict(log=mine[0].name, models=sorted(x for x in models if x), start=min(times).isoformat(), end=max(times).isoformat(), minutes=round((max(times) - min(times)).total_seconds() / 60, 1),
                      messages=len(seen), tokens=tokens, tools=tools, outside=collections.Counter(outside).most_common(), look=other), indent=1))
