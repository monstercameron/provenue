#!/usr/bin/env python3
"""Download CFR parts from the eCFR versioner API (it answers 406 unless compression is accepted, so law/fetch.py cannot).
Usage: fetch_cfr.py DATE TITLE PART [PART...]  -> law/federal/cfr/t<TITLE>/part<PART>.xml plus .txt (tags stripped)
The hash recorded in law/MANIFEST.tsv is of the decompressed XML."""
import sys, os, re, gzip, html, hashlib, datetime, urllib.request
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.dirname(HERE))
import fetch
date, title = sys.argv[1], sys.argv[2]
for part in sys.argv[3:]:
    url = f"https://www.ecfr.gov/api/versioner/v1/full/{date}/title-{title}.xml?part={part}"
    dest = f"federal/cfr/t{title}/part{part}.xml"; p = os.path.join(fetch.ROOT, dest)
    now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    try:
        r = urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": fetch.UA, "Accept-Encoding": "gzip"}), timeout=600)
        d = r.read()
        if r.headers.get("Content-Encoding") == "gzip": d = gzip.decompress(d)
        if len(d) < 500: raise ValueError("empty")
    except Exception as e:
        fetch.record(("BLOCKED", dest, 0, "-", now, url)); print("BLOCKED", dest, e); continue
    os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "wb").write(d)
    fetch.record(("OK", dest, len(d), hashlib.sha256(d).hexdigest(), now, url)); print("OK", dest, len(d))
    s = d.decode("utf8"); s = re.sub(r"</(P|HEAD|FP|DIV\d|TR|HD\d|CITA|FP-\d)>", "\n", s); s = re.sub(r"</T[DH]>", " | ", s)
    s = html.unescape(re.sub(r"<[^>]+>", "", s))
    open(p[:-4] + ".txt", "w").write("\n".join(l for l in (" ".join(x.split()) for x in s.split("\n")) if l) + "\n")
