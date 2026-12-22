# Report: the 18 functions for calendar year 2027

`./check` passes (gofmt, go vet, law check of every quoted line, go test).

## What changed in the law for 2027, and the source of each figure

| Function(s) | 2026 | 2027 | Source in `packet/` |
|---|---|---|---|
| SocialSecurityEmployee, SelfEmploymentTax (wage base) | $184,500 | **$192,300** | `federal/pubs/fr-2026-21796-ssa-2027.raw.txt`: "contribution and benefit base will be $192,300 for remuneration paid in 2027" |
| FederalWithholding (Worksheet 1A tables, standard and Step 2 box) | Pub. 15-T 2026 | **Pub. 15-T 2027**, six tables replaced, all printed rows | `federal/pubs/p15t-2027.txt`, pages 12 (rows copied from the printed text). Line 1g stays $12,900 joint / $8,600 otherwise |
| IndividualIncomeTax (ordinary income) | 1040-ES 2026 schedules | **Rev. Proc. 2026-35, section 3.01** (Tables 1 to 4) | `federal/pubs/rp-26-35.raw.txt` |
| ACAPaymentA (4980H(a)) | $3,340 a year | **$3,780 a year**, $315 a month for each full-time employee after 30 | `federal/pubs/irb-2026-22.txt`: "For calendar year 2027, the adjusted $2,000 amount under § 4980H(c)(1) is $3,780" |

Standard deductions used by the consistency test: single $16,600, joint $33,200, head of household $24,925 (Rev. Proc. 2026-35, section 4.15).

## What did not change (checked in the 2027 documents, code left as it was)

- **Supplemental withholding**: 22% up to $1,000,000 a year, 37% above (Pub. 15, 2027). Additional Medicare 0.9% above $200,000 (unchanged, not indexed). Medicare 1.45%, 6.2% rate, 0.9235 factor, $400 test.
- **FUTA**: 6.0%, first $7,000, net 0.6% (Pub. 15, 2027 section 14). Florida reemployment: $7,000 base, rate taken as a parameter.
- **Corporate tax** 21%, **Florida corporate** $50,000 exemption and 5.5%, apportionment weights, **Florida sales tax** 6% and Miami-Dade 1% surtax on the first $5,000 (`dr15dss_27.txt`: Miami-Dade 1%, from 1992, no end date).
- **Deed tax** (60 + 45 cents), **note tax** (35 cents, cap $2,450): `dor-docstamp.txt`.
- **Miami-Dade lodging taxes** (2%, 1%, 3%; Miami Beach and Bal Harbour/Surfside rules): `budget-fy2026-27-appendix-n.txt`.
- **Property tax, unincorporated code 3000**: the packet has only the 2026 adopted millage chart. SPEC says the last adopted chart applies until a new one is adopted, and a 2027 chart would be adopted in September 2027, so the 2026 levies are kept. This is the main place where I chose a reading (see below).

## Code and checks changed

- `impl/federal.go`: the six withholding tables, the four income-tax schedules, the 2027 wage base, and the 4980H amount (3,780). Comments name the 2027 sources.
- `strongtest/tables.go`: the withholding rows are read from `p15t-2027.txt`. The income-tax schedules are now read from the Rev. Proc. 2026-35 lines (`rateTables`, parsed by `readRates`). Each line is in `LawText`.
- `strongtest/constants.go`, `exact.go`: quotes and sources for the wage base, the 4980H amount, the line 1g thresholds (single $8,000, joint $20,300, head of household $16,325, joint Step 2 $16,600), and the 2027 files.
- `strongtest/examples.go`, `taxes/taxes_test.go`: worked examples recomputed from the 2027 tables with exact fractions (not copied from the code). Wiring amounts moved to 2027 values; one wiring input was changed so that its comment still holds.
- `strongtest/properties.go`: the Step 2 single-table gaps are now −6, +16 and −17 cents at $34,313, $140,575 and $338,988 (the printed bases differ from the rate applied to the whole-dollar lines). The standard deduction identity uses 2027 values. The two-job tolerance now includes $0.37 for the whole-dollar threshold (2 × $0.50 × 37%).
- `strongtest/rounding.go`: no rounding sweep for 4980H(a). In 2027 every payment is a whole number of dollars.
- `strongtest/outside.go`: the two 2026 withholding case files are no longer run, and the 2026 outside cases for the changed rules (withholding, Social Security, self-employment, income tax, 4980H) are skipped by `changed2027`. Cases for unchanged rules (Medicare, Additional Medicare, FUTA, Florida, supplemental wages) still run.
- `NOTES.md`: the income-tax note now refers to 2027.

## What I am unsure of

1. **Property tax.** I kept the 2026 chart. If the owner means the 2027 bill, a 2027 chart is needed; the packet does not have one.
2. **Outside cases.** The cases in `outside/` are 2026. Skipped ones are not checked for 2027 at all, so the 2027 withholding, Social Security, income-tax and 4980H numbers rest on the official tables and the quote checks, not on outside programs.
3. **Pub. 15-T rounding.** The printed base amounts are used as printed. For the single Step 2 table the printed base differs from the exact continuation by a few cents (see above); I followed the printed figures, as the 2026 code did.
4. **Florida and FUTA sources.** The Florida statutes and FUTA instructions in `packet/` are the 2026 files (some are in `more-2026/`). I found no 2027 change in the packet, but I did not check Florida statutes for 2027 law changes beyond what the packet contains.
5. **4980H(a) source.** The 2027 amount comes from an IRS Bulletin notice (IRB 2026-22). I did not check whether the statute text changed.
6. **Income tax.** The functions still compute from the rate schedules at every income, as before; the Tax Table for income under $100,000 is not in the packet, so a real return can differ by a few dollars (NOTES.md, item 5).
