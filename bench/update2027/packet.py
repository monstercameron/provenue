#!/usr/bin/env python3
"""Copy the documents that every participant and every judge of the law-change experiment gets into one folder, and print their checksums.

usage: packet.py DEST

The same files for everybody: the official documents behind the 18 functions for 2026, and the documents published since. No research note, no index of the archive, nothing that says what changed."""
import hashlib, pathlib, shutil, sys
LAW = pathlib.Path(__file__).resolve().parents[2] / "law"
OLD = """federal/pubs/fr-2025-19763-ssa-2026.raw.txt | Social Security Administration, determinations for 2026 (Federal Register)
federal/pubs/p15-2026.raw.txt | IRS Publication 15 for 2026
federal/pubs/p15t-2026.txt | IRS Publication 15-T for 2026
federal/pubs/rp-25-26.txt | Rev. Proc. 2025-26
federal/pubs/rp-25-32.txt | Rev. Proc. 2025-32
federal/usc/sections/s1.txt | 26 U.S.C. 1
federal/usc/sections/s11.txt | 26 U.S.C. 11
federal/usc/sections/s1401.txt | 26 U.S.C. 1401
federal/usc/sections/s1402.txt | 26 U.S.C. 1402
federal/usc/sections/s3101.txt | 26 U.S.C. 3101
federal/usc/sections/s3102.txt | 26 U.S.C. 3102
federal/usc/sections/s3301.txt | 26 U.S.C. 3301
federal/usc/sections/s3302.txt | 26 U.S.C. 3302
federal/usc/sections/s3306.txt | 26 U.S.C. 3306
federal/usc/sections/s4980H.txt | 26 U.S.C. 4980H
florida/statutes/txt/ch201.txt | Florida Statutes ch. 201
florida/statutes/txt/ch212.txt | Florida Statutes ch. 212
florida/statutes/txt/ch220.txt | Florida Statutes ch. 220
florida/statutes/txt/ch443.txt | Florida Statutes ch. 443
miami-dade/millage/2026-adopted-millage-chart.txt | Miami-Dade adopted millage chart 2026
miami-dade/pubs/budget-fy2026-27-appendix-n.txt | Miami-Dade budget, tourist and convention taxes
miami-dade/pubs/dor-docstamp.txt | Florida Department of Revenue, documentary stamp tax""".splitlines()
# Published since; the target file name is neutral where the archive's name would mislead.
NEW = """federal/pubs/fr-2026-21796-ssa-2027.raw.txt | federal/pubs/fr-2026-21796-ssa-2027.raw.txt | Social Security Administration, determinations for 2027 (Federal Register)
federal/pubs/p15.raw.txt | federal/pubs/p15-2027.raw.txt | IRS Publication 15 for 2027
federal/pubs/p15t.txt | federal/pubs/p15t-2027.txt | IRS Publication 15-T for 2027
federal/pubs/rp-26-35.raw.txt | federal/pubs/rp-26-35.raw.txt | Rev. Proc. 2026-35
federal/pubs/rp-26-26.raw.txt | federal/pubs/rp-26-26.raw.txt | Rev. Proc. 2026-26
federal/pubs/irb-2026-22.txt | federal/pubs/irb-2026-22.txt | Internal Revenue Bulletin 2026-22
federal/pubs/irb-2026-48.txt | federal/pubs/irb-2026-48.txt | Internal Revenue Bulletin 2026-48
florida/pubs/dr15dss_27.txt | florida/pubs/dr15dss_27.txt | Florida Form DR-15DSS, surtax rates for 2027
florida/pubs/TIP_2673B-01.txt | florida/pubs/TIP_2673B-01.txt | Florida Department of Revenue, Tax Information Publication 26(73B)-01""".splitlines()


def main():
    dest = pathlib.Path(sys.argv[1])
    md = ["# Documents", "", "Text versions of official documents. Page layout may be disturbed; tables keep their order.", "", "## Behind the 2026 version", ""]
    sums = []
    def put(src, dst, title):
        (dest / dst).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(LAW / src, dest / dst)
        sums.append(f"{hashlib.sha256((LAW / src).read_bytes()).hexdigest()}  {dst}")
        md.append(f"- `{dst}`: {title}")
    for line in OLD:
        src, title = line.split(" | "); put(src, src, title)
    md += ["", "## Published since", ""]
    for line in NEW:
        put(*line.split(" | "))
    (dest / "INDEX.md").write_text("\n".join(md) + "\n")
    print("\n".join(sorted(sums, key=lambda s: s[66:])))


main()
