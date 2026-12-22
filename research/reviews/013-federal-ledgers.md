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

### D. Corrections to this list, made after the ledgers were read

The tables above stand as committed in `bef9695`. Three rows do not meet the test that I wrote there, because a truthful answer to the words of the input gives the right amount. I withdraw them.

- **K8.** "Already paid to this employee this year by this employer" includes what the paymaster has paid for the sister company. The arguments are then `[10000000,15000000]` and the result is $2,139.00.
- **K13.** The input of both rules says "0 if line 4c is under $400" (`kernel/registry_gen.go`, `ScheduleSeSocialSecurity` and `ScheduleSeMedicare`). `proofs/Agreement/Open.lean:26–27` still records the point as open for the bare function.
- **K22.** The input of `ScheduleSeNetEarnings` asks for "Schedule SE, line 3". That line does not hold rent, interest or gains.

One amount was wrong. **K16:** $300 of church pay counts at 92.35%, so $277.05, and the law gives $902.49 and not $902.70.

This leaves **19 open gaps**. The share over the original 22 is given beside it.

## Findings, the most serious first

Ledger lines are written `section:line`, so `3306:90` is line 90 of `research/ledger/usc-3306.json`. Rules are in `kernel/registry_gen.go`. Money in the arguments is in cents. Every amount under "Go" was run in the kernel of `82d7219`.

**1. The fate `input` hides gaps.** In 13 of 40 drawn entries (32.5%, 95% interval 18.6% to 49.1%) the owner enters the number from the pay slip or the profit statement, the page says nothing against it, and the tax is wrong. The recall shows the same.
All six known gaps that the ledgers miss stand on passages that the author read and marked as covered.

- `1402:162` and `1402:1366`, § 1402(a)(10), `s1402.txt:23–24`. A former partner receives $50,000 under a lifetime plan. `SelfEmploymentTax [5000000,0]` gives $7,064.78. The law gives $0.
- `1402:458`, § 1402(c)(1). A notary has $10,000 of fees. `[1000000,0]` gives $1,412.96. The law gives $0 (`i1040sse.raw.txt:558`).
- `1402:142`, § 1402(a)(8), `s1402.txt:21`. A minister on a W-2 has $40,000 of salary and $20,000 of housing, and no business. `[0,0]` gives $0. The law gives $8,477.73.

*Repair:* change these three to `gap`, and test the other entries with the fate `input` by the rule of part 6. In the kernel, see repair 5.

**2. Three everyday facts of payroll are open where a business enters them, and the ledgers name only one of them.** `YearIncomeTaxWithheld` (line 7571) has one input, "One employee's pay for the year", and asks nothing about contributions before tax, an exemption or the kind of Form W-4. The page for one paycheck
asks for "Everything earned in this paycheck" (`web/ui/paycheck.go:74`) and asks none of the three.

- 10% to a 401(k) plan, single, $1,000 a week. `[5200000,52,0,0,0,0,0,0]` gives $4,060.16. The law gives $3,436.16. The ledger marks § 3401(a)(12) as a condition (`3402:1369`), which is true of the paycheck rule only. The yearly rule is not named.
- Exempt employee, the same pay: $4,060.16 against $0. This one is in the ledger (`3402:698`).
- Form W-4 of 2019, single, no allowances, $1,000 a week: $78.08 a week against $97.92. The ledger marks it as covered (`3402:344`, `3402:354`).

*Repair:* repair 1. Add the two missing gaps to `usc-3402.json`.

**3. One missing question makes 28 of the 63 gaps.** `YearFutaWages` (line 7442) has no condition. 28 of the 29 gaps in § 3306 are one passage each about this rule. With the other yearly rules it is 41 of 63. The count of gaps therefore measures the length of the list in § 3306(c) more than the state of the rules.
The stated amounts are FUTA wages, not tax: "$7,000.00 against $0.00" is $42.00 of tax. *Repair:* repair 2 in the kernel, and a key for the common cause in the ledger (part 6).

**4. The first question of `FutaTax` lets farms and households through.** `3306:90` marks § 3306(a)(4), `s3306.txt:15–16`, as a condition. The question is: "The employer paid wages of $1,500 or more in some quarter … (farms and households have other tests)". The words in brackets do not say what to answer.

- Drawn passage: a household pays its cook $5,000 a quarter and one store worker $1,000 in all. The truthful answer is yes. `FutaTax [100000,0,0]` gives $6.00. The law gives $0. In Florida the question about state tax refuses this case, because § 443.1215(2)(a), Fla. Stat. (`ch443.txt:564`) has the same rule. The case
  passes only if the owner has elected state coverage, § 443.121(3)(a) (`ch443.txt:537`), or in a state with a lower test.
- Nearby passage, § 3306(a)(2), `s3306.txt:9–12`: a Florida farm pays three hands $4,000 each in one quarter. $12,000 is above the state test of $10,000 (§ 443.1216(5)(a)1., `ch443.txt:645`) and below the federal $20,000. State tax is due and is paid. All questions are answered yes. `FutaTax [400000,0,0]` gives $24.00
  for each hand. The law gives $0. The ledger names the farm test only for `YearFutaWages` (`3306:60`) and says "FutaTax checks coverage" (`3306:20`).

*Repair:* repair 4. Change `3306:90` to `gap` and add `FutaTax` to `3306:60`.

**5. Two facts of ordinary owners change the profit, and the page asks about neither.** Both are in the ledger, and both are right. A loss on the sale of equipment lowers the profit statement but not net earnings (`1402:71`, `s1402.txt:10–13`): `[1000000,0]` gives $1,412.96, the law $2,825.91. The share of a limited
partner without services does not count (`1402:222`, `s1402.txt:33`): $1,412.96 against $0. The input invites the second error with the words "with their share from partnerships". The condition names "gain from selling property" and not a loss. *Repair:* repair 5.

**6. A gap is recorded for one rule although its sibling has it too.** `3402:1279` (household worker) and `3402:1336` (minister) name only `YearIncomeTaxWithheld`: $789.96 against $0. `FederalIncomeTaxWithheld [200000,12,0,0,0,0,0,0,0]` gives $65.83 a month against $0, and none of its conditions refuses either worker. Its input says
"Taxable wages", which leaves the decision to the owner. *Repair:* name every rule that has the gap.

**7. `unclear` was used for "I need a fact from the user".** 35 of the 60 notes begin with "Need". The archive settles 9 of 10 drawn entries (part 5). `1402:588` is another: a member of an order with a vow of poverty needs no approved exemption, `s1402.txt:70`. *Repair:* part 6, second change.

**8. `tools/ledger.py` reports nine problems, all in the four federal files.** Four are missing rows in `SECTIONS.tsv`. Five are quotes: the case at § 3306 lines 104–107 is too short, and `134(b)(4)`, `134(b)(5)`, `1,341.70` and `26 52 260` are not found in the files that are named. The author's order says that the script checks the files.
*Repair:* add the rows and correct the five quotes.

## 1 · Recall

**12 of 19 open gaps are in the ledgers (63.2%, exact 95% interval 38.4% to 83.7%), one in part, six not.** Over the original 22 it is 12 (54.5%, 32.2% to 75.6%). "Yes" means that an entry with the fate `gap` states the issue for at least one rule in which it is open.
None of the four open readings K23 to K26 is a gap in the ledgers, and only K24 is touched. I made the list and I code it, so the coding is not blind.

| # | In the ledgers | Where |
|---|---|---|
| K1 exemption | yes | 3402:698 |
| K2 contributions before tax | no | 3402:1369 `condition` of the paycheck rule |
| K3 nonresident employee | yes | 3402:364 |
| K4 old or missing Form W-4 | no | 3402:344, 3402:354 `condition` of the paycheck rules. 3402:1689 is about last year's exemption |
| K5 own child under 18 | partly | 3102:235, 3102:294, 3102:377 name the missing question of the yearly rules for other groups. The child stands only as a condition of `MedicareEmployee`, 3102:369 |
| K6 tips | yes | 3102:42, 3402:600 |
| K7 predecessor | yes | 3306:110 for FUTA. For Social Security it is `input`, 3102:270 |
| K8 common paymaster | withdrawn | 3102:428 `input`, which is right |
| K9 employer below the FUTA tests | yes | 3306:20, 3306:40, 3306:60 |
| K10 family, charity | yes | 3306:550 |
| K11 full state credit assumed | yes | 3306:1410 |
| K12 credit reduction on wages free of state tax | no | 3306:1437 `input` |
| K13 net earnings under $400 | withdrawn | 1402:417 `formula` |
| K14 railroad pay | yes | 1402:427 |
| K15 nonresident owner | yes | 1402:384 |
| K16 church floor of $100 | yes | 1402:818 |
| K17 coverage and exemptions in the `ScheduleSe` rules | no | conditions of `SelfEmploymentTax` only, for example 1402:980 |
| K18 limited partner | yes | 1402:222 |
| K19 former partner | no | 1402:162, 1402:1366 `input` |
| K20 former insurance salesman | yes | 1402:861 |
| K21 public office, notary | no | 1402:458 `input`; the notary is not named |
| K22 rent, interest, gains | withdrawn | 1402:31 `condition` of `SelfEmploymentTax` |
| K23 one or two roundings | no | 1402:988, empty note |
| K24 rounding before the $400 test | partly | 1402:417 states our choice, not the other reading |
| K25 tables that do not join | no | |
| K26 equal pay on each payday | no | 3102:548 `formula` |

The ledgers also hold gaps that my list lacked. The ones that matter for an ordinary business are the loss on equipment (1402:71), the extra tax above what is left of a small check (3402:535), and last year's exemption still in force (3402:1689).

## 2 · Gaps

**25 of 25 are right (100%, exact 95% interval 86.3% to 100%).** None has a wrong amount, none is refuted, and none lacks a fact. The kernel gives the stated result in all 63 cases of the four ledgers, not only in the 25. The Florida review found 21 of 30 right.
A federal case is easier to state, because most are about a rule with no condition: the case has little to prove.

| Draw | Ledger line | Passage | Rule and arguments | Go | Law | Verdict |
|---:|---|---|---|---:|---:|---|
| 1 | 3402:1169 | `s3402.txt:215–217` | `YearIncomeTaxWithheld [2400000,12,0,0,0,0,0,0]` | $789.96 | $0.00 | Right. Employer need not withhold income tax on the use of a highway vehicle if it elects so, § 3402(s). Withholding is on $1,000 of cash a month, which gives $0 |
| 2 | 3306:670 | `s3306.txt:92` | `YearFutaWages [700000]` | $7,000.00 | $0.00 | Right. Patient of the hospital, § 3306(c)(10)(D). Rare |
| 3 | 3402:431 | `s3402.txt:65–66` | `FederalIncomeTaxWithheld [100005,12,0,0,0,0,0,0,0]` | $0.00 | $32.92 | Right. One agent, two employers, one period: 31.3402(g)-3 adds the payments and prorates |
| 4 | 3306:40 | `s3306.txt:8` | `YearFutaWages [100000]` | $1,000.00 | $0.00 | Right. Household pay does not count toward the $1,500 of the store |
| 5 | 3402:62 | `s3402.txt:12` | `FederalIncomeTaxWithheld [20000,260,0,0,0,0,0,0,0]` | $15.62 | $0.00 | Right. Daily pay, single employer, signed statement: weekly table, § 3402(b)(3) |
| 6 | 3402:573 | `s3402.txt:93–94` | `YearIncomeTaxWithheld [2400000,12,0,0,0,0,0,0]` | $789.96 | $724.13 | Right. Retail commissions, goods instead of cash, § 3402(j) |
| 7 | 3402:187 | `s3402.txt:23–24` | `YearIncomeTaxWithheld [2400000,12,0,0,0,0,0,0]` | $789.96 | $0.00 | Right. More than half of the days are household work, so the whole month is outside, § 3402(e) |
| 8 | 3402:1336 | IRC 3401(a)(9) | `YearIncomeTaxWithheld [2400000,12,0,0,0,0,0,0]` | $789.96 | $0.00 | Right. Minister, § 3401(a)(9). Rare |
| 9 | 3402:600 | `s3402.txt:95–96` | `FederalIncomeTaxWithheld [200000,12,0,0,0,0,0,0,0]` | $65.83 | $0.00 | Right. Tips of $1,900 and too little other pay after payroll taxes, § 3402(k). Ordinary for a restaurant |
| 10 | 3402:1216 | `s3402.txt:224–226` | `SupplementalWageWithheld [1000000,0,0,0]` | $2,200.00 | $3,700.00 | Right. Stock with a § 83(i) election bears the top rate, § 3402(t). Rare |
| 11 | 3102:235 | IRC 3101(c) | `YearMedicareWithheld [6000000,12]` | $870.00 | $0.00 | Right. Agreement with another country puts the pay under its system, § 3101(c) |
| 12 | 3306:800 | `s3306.txt:104–107` | `YearFutaWages [700000]` | $7,000.00 | $0.00 | Right. Fishing crew of a small vessel, § 3306(c)(17). The quote of the case is too short for the script |
| 13 | 3402:535 | `s3402.txt:88–90` | `FederalIncomeTaxWithheld [10000,12,0,0,0,0,0,20000,0]` | $200.00 | $92.35 | Right. Extra tax asked for on Form W-4 is limited to what is left of $100 after $7.65; 31.3402(i)-1 |
| 14 | 1402:222 | `s1402.txt:33` | `SelfEmploymentTax [1000000,0]` | $1,412.96 | $0.00 | Right. Limited partner without services, § 1402(a)(13) |
| 15 | 3306:490 | `s3306.txt:74` | `YearFutaWages [200000]` | $2,000.00 | $0.00 | Right. Household pay under $1,000 in each quarter, § 3306(c)(2) |
| 16 | 1402:384 | `s1402.txt:49–50` | `AdditionalMedicareLiability [0,30000000,0,0]` | $900.00 | $0.00 | Right. Nonresident alien, § 1402(b); the ordinary tax rule asks, this one does not |
| 17 | 3402:975 | `s3402.txt:174–175` | `GamblingWinningsWithheld [1000100,100,0]` | $2,400.00 | $0.00 | Right. Treaty rate zero: foreign withholding still displaces this one, 31.3402(q)-1(c)(4). Papers are stated |
| 18 | 3306:20 | `s3306.txt:1–7` | `YearFutaWages [100000]` | $1,000.00 | $0.00 | Right. New store, one worker for two weeks: neither $1,500 nor 20 weeks |
| 19 | 3402:1279 | IRC 3401(a)(3) | `YearIncomeTaxWithheld [2400000,12,0,0,0,0,0,0]` | $789.96 | $0.00 | Right. Household worker, § 3401(a)(3) |
| 20 | 1402:71 | `s1402.txt:10–13` | `SelfEmploymentTax [1000000,0]` | $1,412.96 | $2,825.91 | Right. Loss on the sale of equipment lowers the profit statement but not net earnings, § 1402(a)(3)(C) |
| 21 | 3306:880 | `s3306.txt:117` | `YearFutaWages [700000]` | $7,000.00 | $0.00 | Right. Prisoner, § 3306(c)(21). Rare |
| 22 | 3306:320 | `s3306.txt:51` | `YearFutaWages [700000]` | $7,000.00 | $0.00 | Right. Farm pay in produce, § 3306(b)(11) |
| 23 | 1402:427 | `s1402.txt:53` | `ScheduleSeSocialSecurity [1000000,0]` | $1,240.00 | $0.00 | Right. Railroad pay uses up the limit, § 1402(b) |
| 24 | 3306:840 | `s3306.txt:109` | `YearFutaWages [700000]` | $7,000.00 | $0.00 | Right. Student on an F visa, § 3306(c)(19) |
| 25 | 3306:580 | `s3306.txt:85` | `YearFutaWages [700000]` | $7,000.00 | $0.00 | Right. Employee of a tribe, § 3306(c)(7) |

## 3 · The fate `input`

**27 yes, 13 no.** The share of "no" is 32.5% (18.6% to 49.1%). The counts of 41 and 30 in the task are the entries inside the sections. With the outside entries, 80 of the 250 point to `FutaTax.wages` and 56 to `SelfEmploymentTax.profit`.

*The test.* The page shows the text of the input, the unit, the range and the conditions. It shows no explanation. The owner enters gross pay where the text says "wages in this paycheck", the federal taxable wages of the pay slip where it says "Taxable wages", and the bottom line of the profit statement for the profit.
"No" means that this number gives a wrong tax and that neither the text nor a condition says so.

*What could change the count.* Five of the 13 (draws 1, 10, 18, 22, 23) stand on a passage whose gap the ledger records in another entry. Five others (2, 3, 8, 13, 37) assume that the pay slip does not already leave out or include the special pay. If one does, 8 of 40 remain (20.0%, 9.1% to 35.6%).
Two of ten draws are "no" for `FutaTax.wages`, two of ten for `SelfEmploymentTax.profit`.

*Outside the draw.* The commonest wrong entry in `FutaTax.wages` is a health premium under a cafeteria plan (`3306:250`, `3306:1549`). $1,000 of pay with a premium of $150 gives $6.00, the law $5.10. It changes the year only for a worker who earns less than $7,000. `SocialSecurityEmployee` has a condition about it, `FutaTax` has none.

| Draw | Ledger line | Passage | Input | Right number? | Why |
|---:|---|---|---|---|---|
| 1 | 3402:2008 | Publication 15-B (2026), equity grants | `SupplementalWageWithheld.payment` | no | Linked to the gap at 3402:1216. Bonus of $10,000 in deferred stock: `[1000000,0,0,0]` $2,200.00, law $3,700.00. The words are “This supplemental payment” |
| 2 | 3306:1220 | `s3306.txt:198–199` | `FutaTax.wages` | no | Rare. $1,000 of cash and $1,000 of deferred pay that vests now: $6.00 on the cash of the pay slip, law $12.00 |
| 3 | 3402:1320 | IRC 3401(a)(6) | `FederalIncomeTaxWithheld.wages` | no | Nonresident whose pay a treaty exempts, $1,000 a week. The condition makes the owner add $309.60: `[130960,52,…]` $118.30, law $0 |
| 4 | 1402:1366 | 26 CFR 1.1402(a)-17 | `SelfEmploymentTax.profit` | no | Former partner, $50,000 for life under a written plan: `[5000000,0]` $7,064.78, law $0 |
| 5 | 3402:421 | `s3402.txt:64` | `FederalIncomeTaxWithheld.periods` | yes | The number of paydays does not change at New Year |
| 6 | 3402:1497 | IRC 3401(i) | `FederalIncomeTaxWithheld.wages` | no | Rare. Stock worth $10,000 at vesting and $15,000 when the deferral ends, monthly: $2,661.17 on the value of the day, law $3,700.00 |
| 7 | 3402:1007 | `s3402.txt:180–181` | `GamblingWinningsWithheld.kind` | yes | The kind of game is a choice in plain words |
| 8 | 3402:1312 | IRC 3401(a)(5) | `FederalIncomeTaxWithheld.wages` | no | Rare. Citizen or resident who works for a consulate, $1,000 a week: $78.08, law $0 |
| 9 | 3402:1569 | IRC 199A(a) | `FederalIncomeTaxWithheld.deductions` | yes | The number stands on Form W-4, step 4(b) |
| 10 | 3402:1779 | 26 CFR 31.3402(h)(3)-1 | `FederalIncomeTaxWithheld.periods` | no | Linked to the gap at 3402:497. The cumulative method needs earlier pay and tax: $65.83, law $0 |
| 11 | 3402:648 | `s3402.txt:102–104` | `FederalIncomeTaxWithheld.status` | yes | The status stands on Form W-4 |
| 12 | 1402:1108 | IRC 513(a) | `SelfEmploymentTax.profit` | yes | The profit statement has the right number |
| 13 | 3306:1589 | IRC 108(f)(4) | `FutaTax.wages` | no | Rare. $1,000 of pay and $1,000 of a health worker's student loan repaid under a state program: $12.00 on the total, law $6.00 |
| 14 | 3306:1581 | IRC 119(a) | `FutaTax.wages` | yes | Meals for the convenience of the employer are not on the pay slip |
| 15 | 1402:142 | `s1402.txt:21` | `SelfEmploymentTax.profit` | no | Minister on a W-2, $40,000 of salary and $20,000 of housing. No business, so the profit is 0: `[0,0]` $0, law $8,477.73 |
| 16 | 3306:390 | `s3306.txt:57` | `FutaTax.wages` | yes | The employer's payment to the account is not in gross pay |
| 17 | 3402:2192 | IRC 52(a) | `SupplementalWageWithheld.ytdSupplemental` | yes | A condition names companies under common control |
| 18 | 3402:2016 | Publication 15 (2026), periods under a week | `FederalIncomeTaxWithheld.periods` | no | Linked to the gap at 3402:62. $200 for one day: `[20000,260,…]` $15.62, law $0 with the signed statement |
| 19 | 1402:294 | `s1402.txt:39` | `SelfEmploymentTax.profit` | yes | The share stands on the partner's Schedule K-1 |
| 20 | 3402:2038 | IRC 2(a) | `FederalIncomeTaxWithheld.status` | yes | The status stands on Form W-4 |
| 21 | 1402:1324 | IRC 414(e) | `SelfEmploymentTax.profit` | yes | The church's payment to the plan is not in a profit statement |
| 22 | 3402:1939 | Publication 15-T (2026), monthly brackets | `YearIncomeTaxWithheld.annualWages` | no | Linked to the gap at 3402:100. $2,000 a month with the bracket table: $789.96, law $780.00 |
| 23 | 3102:133 | `s3102.txt:23–27` | `MedicareEmployee.wages` | no | Linked to the gap at 3102:103. $100 of taxable life insurance after the employee left: $15.95, law $14.50 |
| 24 | 1402:21 | `s1402.txt:1–3` | `SelfEmploymentTax.profit` | yes | The words name all businesses and partnerships |
| 25 | 3306:1779 | IRC 74(c) | `FutaTax.wages` | yes | A small award is not on the pay slip |
| 26 | 3306:210 | `s3306.txt:31` | `FutaTax.wages` | yes | The employer's payment to the plan is not in gross pay |
| 27 | 1402:488 | `s1402.txt:60` | `SelfEmploymentTax.profit` | yes | The share of the crop is in the profit |
| 28 | 3306:1681 | IRC 408(k)(6) | `FutaTax.wages` | yes | The employee's own part stays in FUTA wages, so gross pay is right |
| 29 | 3306:1090 | `s3306.txt:155–158` | `FutaTax.wages` | yes | The pay counts, so the pay slip is right |
| 30 | 3306:1835 | IRC 501(c)(3) | `FutaTax.wages` | yes | A condition of `FutaTax` names a charity. The fate should be `condition` |
| 31 | 3402:1819 | 26 CFR 31.3402(l)-1 | `FederalIncomeTaxWithheld.status` | yes | The status stands on Form W-4 |
| 32 | 1402:468 | `s1402.txt:57–58` | `SelfEmploymentTax.profit` | yes | Wages are not in a profit statement |
| 33 | 1402:1164 | Schedule SE (2026), line 8a | `SelfEmploymentSocialSecurity.ssWages` | yes | The words name wages, tips and railroad pay |
| 34 | 1402:1352 | IRC 1256(b) | `SelfEmploymentTax.profit` | yes | A condition refuses gain from selling property |
| 35 | 3102:428 | IRC 3121(s) | `AdditionalMedicareWithheld.ytdWages` | yes | “By this employer” is right when the paymaster pays |
| 36 | 3402:1247 | IRC 3401(a) | `FederalIncomeTaxWithheld.wages` | yes | Taxable wages stand on the pay slip |
| 37 | 3402:1271 | IRC 3121(g), (a)(8) | `FederalIncomeTaxWithheld.wages` | no | Rare. Seasonal hand paid $149 for one day, farm that pays less than $2,500 a year: `[14900,260,…]` $9.50, law $0 |
| 38 | 3402:244 | `s3402.txt:31` | `FederalIncomeTaxWithheld.deductions` | yes | The number stands on Form W-4 |
| 39 | 1402:1044 | IRC 3121(e)(2) | `SelfEmploymentTax.profit` | yes | Profit earned in Puerto Rico is in the statement |
| 40 | 3306:410 | `s3306.txt:59–62` | `FutaTax.wages` | yes | The gain on option stock is not on the pay slip |

## 4 · Entries without a gap

**1 miss in 20 (5.0%, exact 95% interval 0.1% to 24.9%).** With three more, whose wrong amount belongs to a fact that another entry records or leaves `unclear`, it is 4 of 20 (20.0%, 5.7% to 43.7%). The Florida review found 5 of 30, and 8 of 30 with linked ones. The intervals overlap, so this does not show a difference.
The miss (draw 15) needs elected state coverage in Florida. The farm in finding 4 does not.

| Draw | Ledger line | Passage | Fate and rule | Verdict | Why |
|---:|---|---|---|---|---|
| 1 | 3402:214 | `s3402.txt:25–28` | `condition` `FederalIncomeTaxWithheld` | holds | The answers of the form in force are asked for |
| 2 | 3102:219 | IRC 3101(b)(1) | `formula` `MedicareEmployee` | holds | 1.45% without a limit |
| 3 | 3402:1923 | Publication 15-T (2026), rounding | `formula` `FederalIncomeTaxWithheldWholeDollars` | holds | $78.08 is rounded to $78 |
| 4 | 3402:1947 | Publication 15-T (2026), Table 2 | `condition` `FederalIncomeTaxWithheld` | holds | The condition refuses, or the added amount is in the wages |
| 5 | 1402:988 | IRC 6313 | `formula` `SelfEmploymentTax` | holds | One rounding of the sum. The other reading (K23) is not named in the note, which is empty |
| 6 | 3402:997 | `s3402.txt:176–179` | `formula` `GamblingWinningsWithheld` | holds | $6,020 on a bet of $20 gives $1,440.00, on $21 gives $0 |
| 7 | 3402:965 | `s3402.txt:171–173` | `formula` `GamblingWinningsWithheld` | holds | 24%. $5,001 on a bet of $1 gives $0, because the net is not above $5,000 |
| 8 | 1402:274 | `s1402.txt:36–37` | `no effect` | holds | Section 199 is repealed |
| 9 | 3306:1240 | `s3306.txt:204–206` | `no effect` | holds | Use of a state's fund |
| 10 | 1402:374 | `s1402.txt:48` | `condition` `SelfEmploymentTax` | holds | The condition refuses the optional method |
| 11 | 3102:193 | `s3102.txt:39–40` | `other` `AdditionalMedicareLiability` | holds | The yearly rule computes what the employee owes |
| 12 | 3102:227 | IRC 3101(b)(2) | `formula` `AdditionalMedicareWithheld` | holds | 0.9% above $200,000 paid by this employer |
| 13 | 1402:31 | `s1402.txt:4` | `condition` `SelfEmploymentTax` | holds | Rent, crop shares and dealers: the condition refuses rent |
| 14 | 3402:1617 | IRC 1442(a) | `condition` `GamblingWinningsWithheld` | linked | Foreign corporation at a treaty rate of zero bears no 30%, so the owner answers yes: $2,400.00, law $0. Gap at 3402:975 |
| 15 | 3306:90 | `s3306.txt:15–16` | `condition` `FutaTax` | **miss** | Finding 4 |
| 16 | 1402:558 | `s1402.txt:67` | `condition` `SelfEmploymentTax` | linked | Member of an order with a vow of poverty needs no exemption, `s1402.txt:70`, so the owner answers yes: $1,412.96 on $10,000, law $0. The ledger says `unclear` at 1402:588 |
| 17 | 3402:1529 | IRC 151(d)(5) | `no effect` | holds | The exemption is zero |
| 18 | 3306:1445 | IRC 3304(c) | `condition` `FutaTax` | holds | The state must have an approved law; the question on state tax covers it |
| 19 | 3402:1673 | 26 CFR 31.3402(f)(2)-1 | `condition` `FederalIncomeTaxWithheld` | holds | The answers of the form in force are asked for |
| 20 | 1402:508 | `s1402.txt:62` | `condition` `SelfEmploymentTax` | linked | Minister on a W-2 with $50,000 and no approved exemption: `[0,0]` $0, law $7,064.78. The same fact as draw 15 of part 3 |

## 5 · `unclear`

**The archive settles 9 of 10 (90.0%, exact 95% interval 55.5% to 99.7%).** "Settled" means that the archived text decides which fate is right. It does not mean that a rule computes the payment. Six of the nine become `no effect`, because no rule here computes the payment, one becomes `input`, one `gap`, and one `no effect` for another reason (draw 10).

| Draw | Ledger line | Passage | Verdict | Fate that the archive supports, and why |
|---:|---|---|---|---|
| 1 | 3402:2108 | IRC 77(a) | settled | `no effect`: a farmer's loan from the government, § 3402(p)(1). None of these rules pays it |
| 2 | 3402:935 | `s3402.txt:162–163` | settled | `no effect`: how a request is made. The amount is the one requested |
| 3 | 3402:1835 | 26 CFR 31.3402(o)-2(c) | settled | `no effect`: start date of a request on an annuity |
| 4 | 3402:775 | `s3402.txt:126–127` | settled | `no effect`: pensions are § 3402(o). None of these rules computes them |
| 5 | 3402:1505 | IRC 3501(b) | settled | `input`: `p15b-2026.txt:2135–2142` lets the employer choose the payday of a noncash benefit, at least once a year |
| 6 | 3402:1891 | 26 CFR 31.3402(r)-1 | settled | `no effect`: 31.3402(r)-1(a)(3) gives the method for payments of a tribe to its members. No rule computes them |
| 7 | 3402:1657 | 26 CFR 31.3402(c)-1 | settled | `gap`: the same as 3402:62, $15.62 against $0 |
| 8 | 3402:2262 | IRC 139B(b) | open | § 3401(a)(23) refers to § 139B(b), which does not say what is left out. § 139B is not in the archive |
| 9 | 3402:2080 | IRC 86(d) | settled | `no effect`: Social Security benefits, § 3402(p)(1)(B). The rate is the one requested |
| 10 | 3306:1877 | IRC 139B(b) | settled | `no effect`: the payer is a State or a part of one, and § 3306(c)(7) leaves that work out in any case |

## 6 · The two authors

They do not use the fates in the same way.

| Fate | Florida, 378 entries | Federal, 554 entries |
|---|---:|---:|
| `gap` | 160 (42%) | 63 (11%) |
| `input` | 19 (5%) | 250 (45%) |
| `condition` | 35 (9%) | 88 (16%) |
| `unclear` | 3 (1%) | 60 (11%) |
| `no effect` | 123 (33%) | 51 (9%) |
| `formula`, `other` | 38 (10%) | 42 (8%) |

- **A legal decision that the owner must make.** Florida calls it a gap in most cases. The federal author calls it an input. The Florida author is not consistent either: 21 of its 35 conditions are the same general question, "The sales ledger lists this transaction under Florida general-rate sales", with the remark that it relies on the
  owner's own classification. That is the federal `input` under another name.
- **A missing fact.** Florida writes a gap with a case. The federal author often writes `unclear` and "Need …".
- **The rule on which a gap is shown.** The federal author shows it on the rule with the fewest questions and marks the sibling as covered. The Florida author does something similar: 109 of the 160 gaps are shown on `FloridaUseTax`. Neither says which other rules share the gap.
- **Outside entries.** 253 of 554 federal entries are outside the sections, against 24 of 378. 151 of these 253 are `input`. Many repeat a definition for a passage that has its own entry.

The two sets also differ in the law and the rules, so not every difference comes from the authors. The federal rules have more inputs and conditions than the Florida ones.

### Exact words for `research/process/paragraph-ledger-task.md`

1. Row `input`, new text:
   > the words of an input on the rule's page name this fact, or the number stands ready on a paper that the owner has (pay slip, Form W-4, invoice, profit statement); `where` is `Rule.input`, and `note` quotes the words or names the paper. "Taxable", "FUTA wages", "net profit" and the like do not name a fact. Test: the owner enters the number
   > from the paper as it stands. If the tax is then wrong, the fate is `gap`.
2. Row `unclear`, new text:
   > two readings of the archived text give two amounts for the same facts, or the text that decides is not in the archive; `note` states both readings and amounts, or names the missing text. A fact that only the user knows is never `unclear`: it is an `input`, a `condition` or a `gap`.
3. Row `condition`, new text:
   > a condition refuses it: the person in this paragraph, answering truthfully, must say no. `where` names the rule; `note` quotes the words to which they say no. A general question ("the sale is taxable", "listed as taxable in the books") does not count.
4. Row `no effect`, add:
   > If the paragraph governs a payment that none of the rules computes, write "no rule computes this payment" and name the payment.
5. New rule 6 for the author:
   > Test every paragraph against every rule in `rules`, not against the best one. If the rules differ, the entry has the fate of the weakest rule, and `where` lists every rule with that fate. A condition of one rule never covers its yearly, quarterly or whole-dollar sibling.
6. New rule 7:
   > Give every gap a `cause`: a short key for the one question that would close it, for example `futa-employer-test`. Gaps with the same missing question share the key. Report both counts, passages and causes.
7. New rule 8:
   > Give every gap `"common": true` if a business with fewer than ten employees or a freelancer in Florida can meet it in an ordinary year, and say in `note` how.
8. New rule 9:
   > An outside entry is only for a passage that changes who pays, on what, when or how much, and that no entry inside the section already decides. A definition gets the fate of the paragraph that uses it, in that paragraph's entry.
9. Section "The file", first sentence, add:
   > The lead adds the row for the section to `SECTIONS.tsv` before the author starts. The ledger is finished only when `python3 tools/ledger.py` reports no problem in it.

`tools/ledger.py` must then accept a list in `where`, and check `cause`, `common` and the quote in `note`.

## 7 · Ten repairs, ranked

Ranked by how many ordinary Florida businesses meet the case, then by the amount. The rank is my judgement. No count of businesses is in the archive. "Plan" is the calculation behind the pages for a paycheck and a year.

| Rank | Repair | Whom it protects | Example |
|---:|---|---|---|
| 1 | Plan and `YearIncomeTaxWithheld`: ask for contributions before tax, for an exemption on Form W-4, for the kind of Form W-4, and whether the employee is a nonresident. The rules for one paycheck have a question or a condition for each of the four | every employer with a 401(k) plan, a health premium before tax, a student who claims exemption, or staff hired before 2020 | $4,060.16 → $3,436.16; $4,060.16 → $0 |
| 2 | Plan, `YearFutaWages` and `FutaTaxYear`: take over the four questions of `FutaTax`, and add one that lists the work and the pay that § 3306(b) and (c) leave out. The four close six ledger gaps, the fifth the other 23 | a new shop below $1,500, family businesses, a buyer of a business, an employer who pays state tax late | $42.00 → $0; $42.00 → $420.00 |
| 3 | Plan and the yearly Social Security and Medicare rules: take over the question about the owner's child under 18 and the other groups of § 3121(b), and about a predecessor | a sole owner who employs a son or daughter | $765.18 → $0 on $10,000 |
| 4 | `FutaTax`, first question: three choices (farm, household, other) with the test of each | small farms, families with a household worker | $24.00 → $0 for each hand |
| 5 | `SelfEmploymentTax.profit` and `ScheduleSeNetEarnings`: say below the input what to add back (a loss on the sale of equipment) and what to leave out (a limited partner's share, a notary's fees, retirement pay of a former partner, pay after an insurance agency ended) | freelancers who sell a car or a machine at a loss, partners, notaries | $1,412.96 → $2,825.91; $1,412.96 → $0 |
| 6 | Tips: `FederalIncomeTaxWithheld`, the plan and the yearly rules get the question that `MedicareEmployee` has, whether other pay is enough to take the tax from | restaurants, bars, salons | $65.83 → $0 |
| 7 | Limit the extra tax of step 4(c) to what is left of the pay | anyone with a short first or last paycheck | $200.00 → $92.35 |
| 8 | `FutaTax.wages`: "Pay before taxes in this paycheck, less health premiums under a cafeteria plan and other pay on which no FUTA tax is due", with a condition like that of `SocialSecurityEmployee`. The same for "Taxable wages" in `FederalIncomeTaxWithheld` | employers with a cafeteria plan and part-time staff | $6.00 → $5.10 |
| 9 | Exemption question: "Does a Form W-4 that claims exemption apply to this payday?" instead of "this year's Form W-4" (3402:1689) | employers in January and early February | $65.83 → $0 |
| 10 | `FederalIncomeTaxWithheld` and `YearIncomeTaxWithheld`: a condition that the work is not household work, ministry or work for less than a week under the signed statement | families with a household worker, small churches, day labor | $65.83 → $0; $15.62 → $0 |

`GamblingWinningsWithheld`, `SupplementalWageWithheld` (deferred stock) and `AdditionalMedicareLiability` have real gaps too. They rank below these ten because few small businesses meet them.

## What held up

- All 63 cases give in the kernel what the ledgers say they give.
- All 25 drawn gaps survived a reading of the passage and, where one exists, of the regulation: 31.3402(g)-3 for draw 3, 31.3402(i)-1 for draw 13, 31.3402(q)-1(c)(4) for draw 17.
- 16 of the 20 drawn entries without a gap hold. I tested the edges of the gambling rule at 300 times the bet and at $5,000, and the whole-dollar rounding.
- The ranges of lines cover the four sections without a hole, as far as `tools/ledger.py` checks it.

## What I did not check

- `make verify`, `make lawcheck`, `go test` and Lean were not run. No page was opened in a browser. The text on the pages was read in the source.
- 38 gaps, 210 inputs, 161 entries with other fates and 50 entries `unclear` were not drawn. I ran the 38 other gaps in the kernel but did not check their law.
- The kernel's part of a "no" is measured. The number that an owner would enter is my judgement, and no owner was asked.
- § 139B, the Social Security Act and the Railroad Retirement Tax Act are not in the archive as far as these passages need them.
- Withholding on a prize in goods when the payer bears the tax: I found no archived passage and did not judge it.
- The plan was run only for the cases of list A that name it. I did not read it line by line.
- I opened review 011 before the ledgers, and not after them as ordered. It names no federal issue.

## Answers of the lead

| Point | Answer | Who |
|---|---|---|
| 1. `input` hides gaps | Accepted. The three entries become gaps, and all 250 are tested again with the new words | repair K |
| 2. Contributions before tax, exemption, kind of Form W-4 | Accepted. In the yearly rule, and on the page of a paycheck and a year | repair K; business layer |
| 3. One missing question makes 28 gaps | Accepted: a key for the cause, and both counts | order done; repair K |
| 4. `FutaTax` lets farms and households through | Accepted: three choices, each with its own test | repair K |
| 5. Loss on equipment, limited partner | Accepted: the page says what to add back and what to leave out | repair K |
| 6. The sibling rule has the gap too | Accepted | order done; repair K |
| 7. `unclear` for a fact that the user knows | Accepted | order done; repair K |
| 8. Nine problems in `tools/ledger.py` | Accepted; they were repaired on main (rows for the sections, longer quotes) before the review ended | done |
| Part 6: nine texts for the order | Accepted, eight word for word. In rule 6 the other rules are named in `note`, because `where` holds one rule in the checker | done |
| Part 7: ten repairs | Accepted in this order. 1 to 3, 6 and 7 also for the plans behind the pages | repair K; business layer |

Accepted 10 of 10.
