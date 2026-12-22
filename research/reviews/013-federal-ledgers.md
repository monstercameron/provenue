# Review 013 · Federal paragraph ledgers (IRC 1402, 3102, 3306, 3402)

## Step 0 · Issues that were known and open before the ledgers were read

Written and committed before any file `research/ledger/*.json` or `RECALL.md` was opened. `research/reviews/011-florida-ledger.md` was opened earlier; it names no federal issue.

**State of the kernel.** The parent of `f66306c` is `82d7219`. The files `federal_gen.go`, `combined_gen.go`, `registry_gen.go`, `params_gen.go` and `scope_gen.go` in `kernel/`, and the directory `tax/`, are the same there as at the head of this branch. Every amount
under "Go" was returned by the Go kernel of `82d7219`.

**Searched.** `research/theorem-checks/` (rounds 1 to 8, Markdown and JSON), `research/reviews/` 001 to 010, `research/facts/compare/` (`1.json` to `7.json`, `answers-A` to `D`, `notes-B` to `D`), `proofs/AMBIGUITIES.md`, `proofs/Agreement/Open.lean`, and `research/process/` including the five lists of facts in `se400/`.
Counted are issues about the 27 registered rules whose citation, inputs or conditions name one of the four sections. Money in the arguments is in cents.

**How an issue counts as open.** There is a case in which every recorded condition of the rule is truthfully answered yes, or the rule records no condition for it, and the amount differs from the law. An issue marked "condition" in `answers-C.json` can still be open, because the condition was added to one rule and not to its yearly or whole-dollar sibling.

### A. Open gaps: 22

| # | Issue | Where it was known | Open in | Case and arguments | Go | Law |
|---|---|---|---|---|---:|---:|
| K1 | Employee claims exemption on Form W-4, § 3402(n) | `compare/1.json`, `7.json`; round 07 `paycheck_adds_up` | `YearIncomeTaxWithheld`; `PaycheckPlan` | exempt, $1,000 a week: `[5200000,52,0,0,0,0,0,0]`; plan $1,000 | $4,060.16; $78.08 | $0; $0 |
| K2 | Contributions before tax lower the income tax base only | review 003 no. 23 (open); `7.json` | `YearIncomeTaxWithheld`; `PaycheckPlan` | the same pay, 10% to a 401(k) plan | $4,060.16; $78.08 | $3,436.16; $66.08 |
| K3 | Added amount for a nonresident alien | `1.json`, `7.json`; round 06 `withheld_bounds` | `YearIncomeTaxWithheld`; `PaycheckPlan` | $1,000 a week, single; Table 2 adds $309.60 | $78.08 a week | $118.30 |
| K4 | Form W-4 of 2019 or earlier, none, or replaced by an IRS letter | `1.json`, `7.json` | `YearIncomeTaxWithheld`; `PaycheckPlan` | old form, single, no allowances, $1,000 a week | $78.08 | $97.92 |
| K5 | Work or pay outside Social Security: own child under 18, § 3121(b)(3) | `1.json`, `7.json` | `YearSocialSecurityWithheld`, `YearMedicareWithheld`, `YearAdditionalMedicareWithheld`; plan | child of 17 of a sole proprietor, $10,000: `[1000000,26]` | $620.10 and $145.08 | $0 |
| K6 | Tips without other pay to take the tax from, §§ 3102(c), 3402(k) | `1.json`, `7.json`; rounds 05, 06 | `YearMedicareWithheld` and its siblings; `FederalIncomeTaxWithheld` (its question names only tips under $20); plan | $100 of wages and $900 of reported tips in a week: `[100000,52,0,0,0,0,0,0,0]` | $78.08 | $23.50, what is left of $100 after $76.50 |
| K7 | Wages paid by a predecessor count toward the limits | `1.json`, `7.json`; round 01 `quarters_add_up` | `YearSocialSecurityWithheld`, `YearFutaWages`; plan | predecessor paid $184,500, successor pays $10,000: `[1000000,1]` | $620.00; FUTA wages $7,000 | $0; $0 |
| K8 | Common paymaster of related corporations, §§ 3121(s), 3306(p) | `1.json`, `SocialSecurityEmployee` | `SocialSecurityEmployee`, `FutaTax` ("by this employer") | paymaster has paid $150,000, then $100,000 for the sister company: `[10000000,0]` | $6,200.00 | $2,139.00 |
| K9 | The employer is below the FUTA tests of $1,500 or 20 weeks, or the farm tests | `1.json`, `2.json`, `7.json`; review 010 no. 5 | `YearFutaWages`, `FutaTaxYear`; plan | only worker, $1,000 in the year: `[100000,0]` | $6.00 | $0 |
| K10 | Wages of the owner's spouse, parent or child under 21, or of a charity | `1.json`; review 010 no. 18 | `YearFutaWages`, `FutaTaxYear`; plan | child of 19 of a sole proprietor, $10,000 | $7,000 of FUTA wages, $42.00 | $0 |
| K11 | Full state credit is assumed | `1.json`, `7.json` | `FutaTaxYear` | state tax never paid: `[700000,0]` | $42.00 | $420.00 |
| K12 | Credit reduction charged on wages without state tax | round 06 `futa_creditReduction` | `FutaTaxYear` | California, wages free of state tax: reduction part of `[700000,1500]` | $105.00 | $0 |
| K13 | Net earnings under $400 taxed by the whole-dollar rules | `proofs/Agreement/Open.lean`; `notes-C.md` | `ScheduleSeSocialSecurity`, `ScheduleSeMedicare` | $399: `[39900,0]`, `[39900]` | $49.00 and $12.00 | $0 |
| K14 | Railroad pay uses up the wage limit, § 1402(b) | `1.json`; round 06 `seTax_correct` | `ScheduleSeSocialSecurity` (input: "Social Security wages") | $184,500 of railroad pay, net earnings $92,350: `[9235000,0]` | $11,451.00 | $0 |
| K15 | Nonresident alien or foreign system: no self-employment income | round 04 `additionalMedicareLiability_correct`; `1.json` | `AdditionalMedicareLiability` (no conditions) | nonresident alien, $300,000 of net earnings: `[0,30000000,0,0]` | $900.00 | $0 |
| K16 | Church employee income has a floor of $100 | round 04, same theorem | `AdditionalMedicareLiability` | $300,000 of wages and $300 of church income: `[30000000,30000,0,0]` | $900.00 | $902.70 |
| K17 | Coverage, foreign systems and religious exemptions | `1.json` (lead 2 of the three rules) | `ScheduleSeNetEarnings`, `ScheduleSeSocialSecurity`, `ScheduleSeMedicare` | approved minister's exemption, net earnings $92,350 | $11,451.00 | $0 |
| K18 | Share of a limited partner, § 1402(a)(13) | `1.json` ("partnership"); `se400/author-1` to `4` | `SelfEmploymentTax` and siblings (input: "with their share from partnerships") | $100,000 share, no services: `[10000000,0]` | $14,129.55 | $0 |
| K19 | Retirement pay of a former partner, § 1402(a)(10) | `se400/author-1`, `2`, `3`, `4` | the same | $50,000 under a qualifying plan: `[5000000,0]` | $7,064.78 | $0 |
| K20 | Payments to a former insurance salesman, § 1402(k) | `1.json` ("insurance"); `se400/author-1` to `4` | the same | $50,000 after termination | $7,064.78 | $0 |
| K21 | Functions of a public office, § 1402(c)(1); a notary's fees | `se400/author-1` to `4` | the same | notary, profit $10,000: `[1000000,0]` | $1,412.96 | $0 |
| K22 | Rent, interest, dividends, gains and optional methods | `1.json` (leads 1 and 3) | `ScheduleSeNetEarnings` has no question about rent, interest, dividends or gains | $100,000 of profit, of which $100,000 is rent booked on the business's own statement: `[10000000]` | $92,350.00 of net earnings | $0 |

K1 to K4, K6 and K7 are closed in the rule for one paycheck and open in the yearly rules and in the plan behind the paycheck page. They are open in registered rules, so they count.

### B. Open readings of the law: 4

These are in `proofs/AMBIGUITIES.md`. No professional has confirmed our choice.

| # | Reading | Case | Go | Other reading |
|---|---|---|---:|---:|
| K23 | Round the two parts of the self-employment tax, or the sum | profit $433.25 | $61.22 | $61.21 |
| K24 | Round net earnings before the $400 test | profit $433.13 | $0 | $61.20 |
| K25 | Printed withholding tables do not join (single, box in Step 2) | up to 18 cents a year | printed amounts | recalculated |
| K26 | Yearly withholding assumes equal pay on each payday | $2,000.16 in two payments: `[200016,2]` | $124.00 | $124.01 for $1,000.00 and $1,000.16 |

### C. Looked at and not counted

- **Bonuses** (`7.json`, lead on supplemental pay). The yearly rule and the plan cannot use the flat 22%. The employer may choose the other method up to $1 million, so no wrong amount follows for an ordinary bonus.
- **Rules without a year** (review 008 no. 1; round 06): closed by a condition in every rule here whose amount changes in 2027.
- **Gambling winnings** (review 003 no. 13): closed by the words of the inputs.
- **Household employers** (`3.json`): closed by two conditions.
- **Bankruptcy trustee** (round 06): closed in `FutaTaxForYear` and `FutaCreditAdjustment`; the question about payment on time refuses in `FutaTax`.
- **Form 944** (round 02 `employer_year`): the rules are those of §§ 3111 and 3101, not of these sections.
- **Partner's fiscal year, community income, qualified joint venture** (`se400`): the inputs ask for the profit of one person, and a truthful number gives the right tax.
