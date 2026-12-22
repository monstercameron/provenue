# Update of the 18 tax functions to calendar year 2027

`./check` passes, also in a copy built from nothing. The names, parameters, units and the shape of every rule are unchanged. Only constants, the theorems that state them, citations and hand-worked tests changed.

## What changed

| Function | 2026 | 2027 | Source |
|---|---|---|---|
| `FederalWithholding` | six schedules of Pub. 15-T (2026) | six schedules of Pub. 15-T (2027): every threshold and base amount is new, the rates are the same. Line 1g stays $12,900 / $8,600 | `federal/pubs/p15t-2027.txt` |
| `SocialSecurityEmployee`, `SelfEmploymentTax` | wage base $184,500 | $192,300 | `federal/pubs/fr-2026-21796-ssa-2027.raw.txt`; Pub. 15 (2027) says the same |
| `IndividualIncomeTax` | Rev. Proc. 2025-32 | Rev. Proc. 2026-35, sec. 3.01, Tables 1 to 4 | `federal/pubs/irb-2026-48.txt` |
| `ACAPaymentA` | $3,340 a year | $3,780 a year ($315 a month) | Rev. Proc. 2026-22 in `federal/pubs/irb-2026-22.txt` |

Choice of documents:

- The rate tables are quoted from the Internal Revenue Bulletin. The separate file `rp-26-35.raw.txt` has the same numbers, but still says "[Release Date, 2026]", and its table columns are pulled apart.
- `rp-26-26.raw.txt` is about premium tax credit percentages (section 36B). It does not set the section 4980H amounts.
- The Social Security notice also prints an "old-law" base of $142,800. It is not the base for this tax and is not used.

## What was checked and stays the same

- Medicare 1.45%, Additional Medicare 0.9% above $200,000, self-employment 12.4% + 2.9% with the $400 floor, FUTA 6% less 5.4% on $7,000, corporate tax 21%: no change for 2027 in the statutes or in Pub. 15 (2027).
- Supplemental wages 22%, and 37% above $1 million: confirmed in Pub. 15 (2027), which is now the quoted source.
- Miami-Dade surtax 1%: confirmed in Form DR-15DSS for 2027, which is now the quoted source.
- Florida sales tax 6% with the $5,000 surtax limit, corporate tax 5.5% with the $50,000 exemption, apportionment weights, reemployment wage base $7,000, note tax 35 cents up to $2,450: the statutes in the packet have no change that starts in 2027.
- Miami-Dade deed taxes (the surtax is repealed only from October 1, 2031) and the three room taxes (2026-27 budget).
- Property tax: the 2026 chart is the last adopted one, so by `SPEC.md` it applies.

## Checks

- The plain numbers in the theorems were typed from the printed tables. The constants were read from the document text by a script. The proofs compare the two.
- `withholding_equals_tax` now links the 2027 withholding schedules to the 2027 rate tables through the 2027 standard deductions ($33,200, $16,600, $24,925).
- The printed Step 2 schedule for single filers has small steps, because the IRS rounds halved amounts. For 2027 it is 6 cents a year below the exact marginal tax from $34,313, 10 cents above from $140,575 and 7 cents below from $338,988. The table is implemented as printed. The three theorems about these steps (`boxSingle_marginal`, `boxSingle_not_mono`, `boxSingle_almost_mono`) state the new steps; the largest drop is 17 cents.
- `taxes/taxes_test.go`: amounts worked again by hand, plus three new cases (start of the joint 37% bracket, one printed step, wages just below the Social Security base with self-employment income).

## What I am unsure of

- **Property tax late in 2027.** New rates will be adopted in September 2027 and are not known.
- **Reemployment wage base.** Section 443.1217(2)(a)2. suspends the $7,000 base (it would be $8,000) in a year in which Florida must repay a federal advance. Nothing in the packet says this happens in 2027, so I used $7,000.
- **Florida sources from 2026.** The packet has no 2027 edition of the Florida statutes, the Form F-1120 instructions (rounding of the apportionment factors) or the documentary stamp page. Their 2026 text is taken to continue. The maximums in `reemployment_official` come from a 2026 rate page.
- **Room tax rounding.** The documents do not settle how these taxes are rounded; the method is the one in `SPEC.md`, as before.
