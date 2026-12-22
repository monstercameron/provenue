# Notes: federal taxes, penalties and credits for special cases

Working notes for `proofs/TaxKernel/Federal/Special.lean` (51 rules, 138 constants, 2 cross-check constants, 46 headline theorems). Written December 22, 2026. Paths are relative to `law/federal/` unless stated.

## Records that disagree with, or say less than, the archived law

| Record | What the record says | What the archived law says | What the rule does |
|---|---|---|---|
| `fed-customs-duties` | processing fee rate 0.21% ("adjusted by CBP") | 19 CFR 24.23(b)(1)(i)(A) (`cfr/t19/part24.txt`): 0.3464%. The minimum, maximum and informal fees are missing from the record | 0.3464% with the published limits of fiscal years 2026 and 2027 |
| `fed-futa-credit-reduction` | California's 2026 rate "is not printed in the archived IRS pages" | `pubs/f940sa-2026.raw.txt` prints it: "0.015 (1.5%)", with a worked example of $315.00 | proved against the example |
| `fed-accuracy-fraud-penalties` | one accuracy rate, 20% | 6662(h), (i), (j): 40%; 6662(l): 50% | all six rates |
| `fed-accuracy-fraud-penalties` | nothing on when an understatement is substantial | 6662(d)(1): 10% and $5,000; 5% with a QBI deduction; other limits for corporations | separate yes/no rule |
| `fed-retirement-plan-excises` | funding shortfall 10% | 4971(a)(2): 5% for multiemployer plans; 4971(b): a further 100% if it stays unpaid | eight-line table |
| `fed-golden-parachute` | 20% of the excess over one times base pay | the tax starts only at three times base pay (280G(b)(2)(A)(ii)); proven reasonable pay for past work counts in place of the base when it is more | both |
| `fed-exempt-organization-excises` | executive pay: 21% of pay over $1,000,000 | 4960(a) names no rate, only "the rate of tax under section 11", and adds excess parachute payments | shares the corporate rate constant |
| `fed-exempt-organization-excises` | endowment tiers only | 4968(c)(1): at least 3,000 tuition-paying students | included |
| `fed-employer-credits` | 45R "under 25 FTEs" | 45R(d)(1)(A): "no more than 25". The credit is zero at exactly 25 anyway | 25 is inside the limit |
| `fed-employer-credits` | 45F: 40% or 50% | 45F(a)(2) adds 10% of referral costs | included |
| `fed-railroad-retirement` | no rates | Treasury notice for 2026: 4.9% and 13.1%; tier 2 limit $137,100 | included |
| `fed-reit-ric-excise` | one description for both | shares differ: 85% and 95% for a REIT, 98% and 98.2% for a fund | two rules |
| `fed-health-plan-penalties` | "subject to minimums and maximums" | the minimum sets aside only the first two exceptions, so the yearly limit for honest mistakes still applies after it | two failure rules and one limit rule |

## Slips and old figures in the official sources

- **CBP Dec. 26-14** (`pubs/fr-2026-15530-cbp-fees-2027.htm`) prints its inflation factor once as 38.222 percent and twice as 38.322 percent. All six fees used here follow from 38.322 (`customs_factor`).
- **CBP Dec. 25-10** (`pubs/fr-2025-13869-cbp-fees-2026.htm`): $485 x 1.34331 is $651.51 to the nearest cent; the published maximum is $651.50. The other five fees agree. The printed factor is itself rounded, which explains it. The published fee is used.
- **26 CFR 301.6657-1** (bad checks) still has 1%, $500 and $5. IRC 6657 has 2%, $1,250 and $25. The statute is used.
- **IRC 831(b)(2)(A)(i)** prints $2,200,000; the 2026 figure in Rev. Proc. 2025-32, section 4.37, is $2,900,000.
- **26 CFR 1.45R-3** uses $25,000 as the wage amount in its examples; for 2026 it is $34,100. The examples check the formula, with the wage amount as a variable. Only the tax-exempt example can be run through the 2026 rule itself.
- **26 CFR 301.6225-1(h)** assumes a top rate of 40%. The examples check the formula with the rate as a variable.

## Results that are not obvious

1. **Golden parachute.** $299,999.99 bears no tax and $300,000 bears $40,000 when base pay is $100,000. From 3 to 3.5 times base pay the executive keeps no more than 3 times base pay (`golden_cliff`).
2. **University endowment.** With $100 million of investment income and 3,000 students, one more cent of endowment moves the tax from $1.4 million to $4 million, or from $4 million to $8 million (`endowment_cliffs`).
3. **Small insurers.** One more cent of premiums above $2,900,000 brings all underwriting profit into the tax base; $21,000 becomes $336,000 in the example (`smallInsurer_correct`).
4. **Household worker.** The last cent that reaches $3,000 brings $459 of tax (`household_correct`).
5. **Small employer health credit.** 18 employees at an average wage of $51,000 are inside both limits and get nothing (`healthCredit_examples`).
6. **Research credit.** One dollar of research in each of the last three years raises the simplified credit on $100,000 from $6,000 to $13,999.93 (`research_newcomer`). The regular "20 percent" credit cannot exceed 10% of expenses.
7. **Health plan minimum.** The "minimum" of $2,500 can end up as $1,000, because the yearly limit applies after it (`healthFailure_minimum_capped`).
8. **Railroad tier 1** can differ by a cent from separately rounded FICA (`railTier1_correct`).
9. **Properties that do hold**: the bad check penalty has no jump at $1,250; the balance on deposit for a fiscal year is always 38% of the deferred income; profit left in a U.S. branch and taken out later is taxed once in total.

## Modelling choices and limits

- **Customs**: duties are not covered. The tariff schedule and the special duties are not archived, and a rate depends on classification and origin. Vessel, truck and rail arrival fees are published in the same notices but belong to no research record.
- **The 0.3464% fee** is held as $0.3464 for each $100, because a rate per 100,000 would not be a whole number.
- **COBRA minimum for a family.** The statute sets the minimum for each person but the $200 a day for the whole family. The rule splits the $200 a day equally to apply the minimum. This is a reading, not quoted law.
- **Paid leave credit**: the pay rate is taken in whole percentage points. The statute says "for each percentage point" and does not say what a fraction earns.
- **Retirement plan contribution credit**: the pay limit first set at $100,000 is indexed. The 2026 figure was not looked up, so the rule asks the caller to leave out employees above it. The limits on highly paid employees in 45E and 45S are treated the same way.
- **Section 45R** also limits the credit to payroll taxes (tax-exempt employers) and to net premiums. Both are left to the caller.
- **Research credit**: the payroll tax offset for new companies (41(h)), basic research payments and the reduced credit of 280C(c) are not covered.
- **Second-level taxes** on foundations and charities (4942 to 4945, 4955) and the taxes on their managers are computed only for self-dealing (4941) and excess benefits (4958).
- **Partnership audits**: an amount of chapter 1 tax liability is dropped from the calculation in some cases (301.6225-1(f)(3), example 13). The rule covers credits only.
- **Golden parachutes** are computed for all payments together. The regulation spreads the base amount over the payments; the total is the same when each payment is at least its share of the base.
- **Railroad**: 2026 only. For 2027 the rates are the same and the tier 2 limit is $142,800 (`pubs/fr-2026-21796-ssa-2027.raw.txt`).
- **IRC 3231(e)** is not archived. The tier 2 limit rests on the Social Security notice, which says that the old-law base is used by the Railroad Retirement program, and on 26 CFR 31.3201-2.

## Sources archived for this group

`pubs/fr-2025-21000-tier2-2026.htm`, `pubs/fr-2026-23384-tier2-2027.htm`, `pubs/fr-2025-13869-cbp-fees-2026.htm`, `pubs/fr-2026-15530-cbp-fees-2027.htm` (all Federal Register).

## Checks that were run

- `lake build TaxKernel.Federal.Special`: succeeds. All 51 rules pass the interval check. No axioms beyond Lean's standard three in the module's 221 theorems (including those the compiler generates).
- Quotes: all 140 constants pass `check` from `tools/lawcheck.py`.
- The Go printed from the 51 rules was compiled in a scratch copy of the kernel, and 20,400 test points gave the same results in Go and in Lean.

## Problems met on the way

- **Constants alone in a `letE` do not compile in Go.** `.letE "wageBase" (hcWage / hundredDollars)` prints as `wageBase := a / b` with two untyped constants, which Go types as `int` and then refuses to multiply by an `int64`. Lean's checks do not see this; only compiling the printed code does.
  Two rules had it. The constant expression now stands inside the formula instead. A check in the printer would be better.
- The interval check gives every quotient a lower end of 0, so a divisor that is itself a quotient of constants needs `.max 1`. In `payoutBody`, `research`, `sixYears` and `healthCredit` the quotient is 25, 5, 2 and 341, so the `max` never changes anything.
- Two helper names (`irc`, `shipRate`) were already used in `Excise.lean`, which this module does not import, so Lean did not complain. A search over all files found them.
- Rates in family-built rules were at first pinned only by comparing the table's constants with a list. `special_rates` now also runs every category on $1,000, with amounts worked out from the statute's words.
- One theorem was first stated as "A or B" while its proof was being worked out. It was restated as B alone before the first complete build.
- A comment first claimed that the 2027 railroad limit was not archived. It is; the comment was corrected.
