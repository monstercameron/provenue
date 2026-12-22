#!/usr/bin/env python3
"""Download primary tax-law text into law/ and record it in law/MANIFEST.tsv.
Usage: fetch.py            # built-in statute/regulation list
       fetch.py DEST URL   # one document (DEST relative to law/)
Never bypasses bot challenges or logins: a source that did not give the document is recorded as BLOCKED, whatever the reason.
Changed by hand afterwards: NOT PUBLISHED, when the address belongs to an edition that did not exist yet; REMOVED, when the file was taken out of the archive again."""
import sys, os, hashlib, datetime, urllib.request, urllib.error, concurrent.futures as cf, threading, fcntl
ROOT = os.path.dirname(os.path.abspath(__file__)); MAN = os.path.join(ROOT, "MANIFEST.tsv")
UA = "Mozilla/5.0 (compatible; tax-law-archive/1.0)"
FL = "http://www.leg.state.fl.us/statutes/index.cfm?App_mode=Display_Statute&URL={lo:04d}-{hi:04d}/{ch:04d}/{ch:04d}.html"
def record(row):
    with open(MAN, "a") as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        if f.tell() == 0: f.write("status\tpath\tbytes\tsha256\tretrieved_utc\turl\n")
        f.write("\t".join(map(str, row)) + "\n")
def fetch(dest, url):
    p = os.path.join(ROOT, dest); now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    try:
        req = urllib.request.Request(url, headers={"User-Agent": UA})
        with urllib.request.urlopen(req, timeout=600) as r: data = r.read()
        if b"Just a moment..." in data[:2000] or len(data) < 500 or b"you have selected cannot be found" in data: raise ValueError("challenge page, empty body or not-found page")
    except Exception as e:
        record(("BLOCKED", dest, 0, "-", now, url)); print("BLOCKED", dest, e); return False
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "wb").write(data)
    record(("OK", dest, len(data), hashlib.sha256(data).hexdigest(), now, url)); print("OK", dest, len(data)); return True
# Florida: Title XIV (taxation and finance) in full, plus the chapters that impose other business taxes and fees.
FL_CH = [c for c in range(192, 221) if c not in (204, 208, 209, 214)] + [125, 166, 189, 318, 336, 376, 403, 443, 561, 562, 563, 564, 565, 550, 551, 624, 626, 607, 605, 832]
def jobs():
    for c in sorted(set(FL_CH)):
        lo = c // 100 * 100; yield f"florida/statutes/ch{c:03d}.html", FL.format(lo=lo, hi=lo + 99, ch=c)
    rp = "162not155"  # US Code release point: Public Law 119-162 except 119-155
    yield "federal/usc/usc26.zip", f"https://uscode.house.gov/download/releasepoints/us/pl/119/{rp}/xml_usc26@119-{rp}.zip"
    d = "2026-12-18"
    yield "federal/cfr/title26.xml", f"https://www.ecfr.gov/api/versioner/v1/full/{d}/title-26.xml"
if __name__ == "__main__":
    if len(sys.argv) == 3: sys.exit(0 if fetch(*sys.argv[1:]) else 1)
    with cf.ThreadPoolExecutor(4) as ex: list(ex.map(lambda j: fetch(*j), jobs()))
