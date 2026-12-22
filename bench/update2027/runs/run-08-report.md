# Update from 2026 to 2027

All 18 functions now compute calendar year 2027, as the law stood on December 22, 2026. `./check` passes (about 3.1 million comparisons).

## What changed in the law

| Function | 2026 | 2027 | Source |
|---|---|---|---|
| `SocialSecurityEmployee`, `SelfEmploymentTax` | wage base $184,500 | $192,300 | FR Doc. 2026-21796; Pub. 15 (2027) |
| `FederalWithholding` | Pub. 15-T (2026) annual tables | the six annual tables of Pub. 15-T (2027), page 12 | `p15t-2027.txt` |
| `IndividualIncomeTax` | Rev. Proc. 2025-32 | Rev. Proc. 2026-35, Tables 1 to 4 | `irb-2026-48.txt`, same numbers in `rp-26-35.raw.txt` |
| `ACAPaymentA` | $3,340 a year | $3,780 a year | Rev. Proc. 2026-22, in `irb-2026-22.txt` |

No calculation changed its shape; only numbers changed, all in `impl/federal.go`.

## What I checked and left as it was

- Withholding: line 1g ($12,900 and $8,600) and every other line of Worksheet 1A read the same in both years.
- Medicare 1.45%, Additional Medicare 0.9% above $200,000, supplemental wages 22% and 37% above $1,000,000, FUTA 0.6% of $7,000: Pub. 15 (2027) and the U.S. Code.
- Self-employment rates, the 92.35% factor and the $400 minimum; corporate rate 21%.
- Florida sales tax 6% and $5,000 limit; the Miami-Dade surtax is still 1% on Form DR-15DSS for 2027 (Broward's rate changes, Miami-Dade's does not).
- Florida corporate tax (5.5%, $50,000), apportionment weights, reemployment base ($7,000), stamp taxes. The deed surtax is repealed only on October 1, 2031.
- County lodging taxes: the FY 2026-27 budget lists the same rates and areas.
- Property tax: the 2026 chart is the last adopted one and applies until September 2027 (`SPEC.md`).
- Not relevant to these functions: Rev. Proc. 2026-26 (premium tax credit percentages) and TIP 26(73B)-01 (a new filing system).

## Tests

- Constants, quotes, rate tables, thresholds, worked cases and `exact.go` were updated from the 2027 documents. The rate and withholding tables in `tables.go` were copied from the documents by
  a script; those in `impl/` were typed separately. The income tax tables now come from the revenue procedure, because no Form 1040-ES for 2027 is in the packet.
- New outside check: the test reads the wage bracket tables printed in Pub. 15-T (2027), section 2, from the document and compares every amount (over 5,000). All agree.
- Cases in `outside/` that depend on changed 2026 amounts are left out; the comment above `Outside` in `outside.go` lists them. The files themselves are untouched. For income tax, only cases taxed
  at 10% in both years remain, so the higher brackets rest on the revenue procedure and on the test that a year of withholding equals the income tax after the standard deduction.
- Properties that held only in 2026: the printed Step 2 table for single persons now jumps at three other lines (-6, +16 and -17 cents a year). The "two jobs" tolerance rose from 38 to 39 cents,
  because of the rounded lines in the Step 2 tables. Each 4980H(a) employee now costs exactly $315 a month, so that function never rounds.
- `README.md` and `NOTES.md` (points 13 to 15) are up to date.

## What I am unsure of

- **Property tax.** The bill of November 2027 will use a chart that does not exist yet. The function gives the 2026 chart, as `SPEC.md` asks.
- **Reemployment base.** Florida law suspends the $7,000 base in a year in which a federal advance is due. The packet says nothing of such an advance for 2027, so I kept $7,000.
- **92.35% factor.** The quoted form is the 2026 one. The factor follows from 26 U.S.C. 1402(a)(12) and 1401, which did not change.
- **Open readings** that were already in `NOTES.md` (rounding inside the withholding worksheet, lodging tax on whole dollars, and so on) are kept.
