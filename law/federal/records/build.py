#!/usr/bin/env python3
"""Build research/federal.json. Usage: python3 law/federal/records/build.py"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib
for m in ("payroll", "income", "other", "excise"):
    if os.path.exists(os.path.join(lib.HERE, m + ".py")): __import__(m)
if lib.ERRORS:
    print("\n".join(lib.ERRORS)); print(len(lib.ERRORS), "errors; nothing written"); sys.exit(1)
json.dump(lib.RECORDS, open(os.path.join(lib.ROOT, "research/federal.json"), "w"), indent=1, ensure_ascii=False); print(len(lib.RECORDS), "records written")
