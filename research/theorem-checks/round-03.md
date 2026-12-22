# Theorem review, round 03

Reviewed the 25 statements drawn at `e3ad4e7`. **8 false, 5 scope, 2 text, 1 empty, 7 holds, 2 unclear.** The [JSON records](round-03.json) give the inputs, verbatim archive quotations and proposed repairs. I checked the Lean statements and called the generated Go kernel on the concrete examples, except for the internal withholding schedule and the abstract stamp-tax bounds, which I checked by hand. I started no Lean process.

I used the applicable entries in `kernel/testdata/conditions.json` to decide which cases each rule covers. For `scope`, the ordinary calculation is valid and the finding concerns its permitted use. Source paths in the findings are relative to the repository root.

## Findings

**False · `deposit_edges`** (`proofs/TaxKernel/Federal/Business.lean:1121`). A semiweekly depositor owes $115,000 from Monday, still unpaid when $30,000 accrues Tuesday. The input asks for unpaid tax accumulated in the current period, so $145,000 returns 1. The regulation expressly resets accumulation in this example. Monday’s $115,000 is due Tuesday and Tuesday’s $30,000 is due Friday. Ask for liability since the latest reset. The Form 941 threshold and the prior-quarter test match for timely full remittance. [26 CFR §31.6302-1(d), Example 4, and (f)(4)](../../law/federal/cfr/t26/part31.txt), [prior comparison](../facts/compare/2.json).

**False · `line8995_correct`** (`proofs/TaxKernel/Federal/Return.lean:132`). A person with $1,000 of QBI solely from a business in which they do not materially participate is assigned a $400 line 16 minimum. Section 199A(i) requires $1,000 from active qualified businesses. Separately, a single agricultural cooperative patron with $50,000 of taxable income gets a positive eligibility flag, although the simplified form excludes that patron. Ask for aggregate active QBI and cooperative patronage. [IRC §199A(i)](../../law/federal/usc/sections/s199A.txt), [2026 draft Form 8995](../../law/federal/pubs/f8995-2026-draft.raw.txt), [Form 8995 instructions](../../law/federal/pubs/i8995.txt).

**False · `lineSe_correct`** (`proofs/TaxKernel/Federal/Return.lean:105`). An owner with $5,000 of Schedule C profit and a $5,000 Schedule F loss enters $5,000 where the rule asks for Schedule C profit. The theorem forces $4,618 of net earnings. Schedule SE combines both amounts first, so net earnings are zero. Ask for Schedule SE line 3 or require a sole Schedule C source. The $400 statutory test itself works for the $433 profit example in the proof note. The Social Security wage base also needs a 2026 date in the line’s rule description. [Schedule SE, lines 1–6](../../law/federal/pubs/f1040sse-2026.raw.txt), [2027 Social Security wage base](../../law/federal/pubs/fr-2026-21796-ssa-2027.raw.txt).

**False · `passiveTax_correct`** (`proofs/TaxKernel/Federal/Business.lean:838`). With $100,000 gross receipts, $40,000 net and gross passive income, $50,000 statutory taxable income and accumulated earnings at year end, the theorem forces 21% of $15,000, or $3,150. If the IRS granted a waiver after a qualifying corrective distribution, the tax is $0. The ordinary computation agrees with the statute before the waiver. Ask whether the waiver was granted. [IRC §1375(a), (b), (d)](../../law/federal/usc/sections/s1375.txt), [prior comparison](../facts/compare/1.json).

**False · `passThrough_correct`** (`proofs/TaxKernel/Federal/Penalties.lean:430`). A partnership with two partners whose required return is one day late in 2027 gets a $520 penalty even after establishing reasonable cause. The statute makes the penalty $0 in that case. The $260 rate and 12-month cap agree for a covered, unexcused failure in the stated filing year. [IRC §6698](../../law/federal/usc/sections/s6698.txt), [IRC §6699](../../law/federal/usc/sections/s6699.txt), [Rev. Proc. 2025-32 §§4.55–4.56](../../law/federal/pubs/rp-25-32.txt), [prior comparison](../facts/compare/2.json).

**False · `delinquency_correct`** (`proofs/TaxKernel/Florida/Filing.lean:663`). In 2029, March 31 is a Saturday. An owner with a $1,000 real-property bill delivers payment at the designated office on Monday, April 2. The month prompt says 1 in April, which forces $30 before any certificate sale. The zero-discount period extends through Monday for that payment, so no interest is due. The conditions address certificate sales and time bars. Ask for the actual delinquency and effective payment dates, including this extension. [Fla. Stat. §§197.162(4), 197.172 and 197.333](../../law/florida/statutes/txt/ch197.txt), [Rule 12D-13.002](../../law/florida/rules/12D-13.002.txt), [prior comparison](../facts/compare/5.json).

**False · `rod_correct`** (`proofs/TaxKernel/Federal/Excise.lean:858`). A manufacturer’s taxable wholesale sale of 100 rods at $90.04 gives $900.00 because the rule rounds each rod to $9.00. The exact amount per rod is $9.004, below the statutory cap, and the tax on the sale is $900.40. The payment regulation preserves fractional cents during computation. The recorded conditions resolve the earlier exemption and accessory issues, and this sale satisfies them. [IRC §4161(a)(1)](../../law/federal/usc/sections/s4161.txt), [26 CFR §301.6313-1](../../law/federal/cfr/t26/part301.txt).

**False · `backup_correct`** (`proofs/TaxKernel/Federal/Payroll.lean:216`). A bank pays $100 of reportable interest on day 10 of a valid awaiting-TIN certificate under the reserve method. The customer certified no notified underreporting and makes no withdrawal. The rule gives $24, while 26 CFR §31.3406(g)-3(a)(2) requires $0 during the exemption in this case. Ask for the active trigger and exemption status. [IRC §3406(g)(3)](../../law/federal/usc/sections/s3406.txt), [26 CFR §31.3406(g)-3](../../law/federal/cfr/t26/part31.txt), [prior comparison](../facts/compare/1.json).

**Scope · `camt_correct`** (`proofs/TaxKernel/Federal/Business.lean:856`). The arithmetic works for an applicable corporation. The rule accepts a standalone C corporation with $1 million of adjusted financial statement income, zero credits and taxes, and income below the applicable-corporation test in every relevant year. It gives $150,000, although its tentative minimum tax under §55(b)(2)(B) is zero. Require applicable-corporation status. [IRC §55(b)(2)](../../law/federal/usc/sections/s55.txt), [IRC §59(k)](../../law/federal/usc/sections/s59.txt), [prior comparison](../facts/compare/1.json).

**Scope · `corpInstallment_edges`** (`proofs/TaxKernel/Federal/Penalties.lean:308`). The four examples agree with the ordinary method. A corporation expecting $100,000 of tax after a zero-tax year may establish a $0 annualized first installment if all its current earnings and covered tax bases arise after March. The drawn theorem still gives $25,000. The neighboring proof notes the limitation. Put it on the rule. [IRC §6655(d)–(f)](../../law/federal/usc/sections/s6655.txt), [prior comparison](../facts/compare/2.json).

**Scope · `qbi_phase_in`** (`proofs/TaxKernel/Federal/Business.lean:692`). The formula gives $9,566.67 for a single filer with $50,000 of ordinary QBI, $205,000 of taxable income and no qualified wages, property or net capital gain. This works in 2026. In 2027 the $208,300 threshold keeps that taxpayer out of the phase-in range, giving $10,000. The internal threshold rule names 2026, but QbiDeduction itself has no year limit. [IRC §199A(b), (e)](../../law/federal/usc/sections/s199A.txt), [Rev. Proc. 2026-35 §3.28](../../law/federal/pubs/rp-26-35.raw.txt).

**Scope · `qbi_service`** (`proofs/TaxKernel/Federal/Business.lean:704`). The specified-service version of that 2027 case gives $9,152.11 because both reductions use the 2026 threshold. Under the 2027 threshold both reductions are zero and the deduction is $10,000. The 2026 midpoint check agrees with the statutory order of the reductions. [IRC §199A(d)(3)](../../law/federal/usc/sections/s199A.txt), [Rev. Proc. 2026-35 §3.28](../../law/federal/pubs/rp-26-35.raw.txt).

**Scope · `lineEic_correct`** (`proofs/TaxKernel/Federal/Return.lean:148`). The $19,540 edge works for the nonjoint no-child screen in 2026. An otherwise eligible single worker with no children and $19,800 of both earned income and AGI is still below the $20,164 completed phaseout in 2027. The rule gives 0 and specifies no year. Include the year in the rule and the population in the proof title. [Rev. Proc. 2025-32 §4.06](../../law/federal/pubs/rp-25-32.raw.txt), [Rev. Proc. 2026-35 §3.07](../../law/federal/pubs/rp-26-35.raw.txt).

**Unclear · `gas_sulfur_correct`** (`proofs/TaxKernel/Florida/Industry.lean:282`). All four amounts reproduce the two notices. For 100 long tons in July 2026, the publication gives $631. Section 211.026 names a $2.71 base rate. With the same published multiplier and rounding it would give $703. The archive does not reconcile the rate bases. The condition identifies the conflict and limits this rule to the published rate. Its implication of a unit conflict goes beyond the evidence. The Florida Tax Handbook calls $6.31 a rate per long ton, and “tons” on Form DR-144 does not establish a different ton. [Fla. Stat. §§211.01, 211.025 and 211.026](../../law/florida/statutes/txt/ch211.txt), [TIP 26B07-02](../../law/florida/pubs/TIP_26B07-02.txt), [Florida Tax Handbook, pp. 196–197](../../law/florida/pubs/taxhandbook2026.txt), [prior repair notes](../facts/compare/notes-B.md).

**Unclear · `pollutants_correct`** (`proofs/TaxKernel/Florida/Industry.lean:116`). The seven ordinary rate combinations agree with the statute and DOR schedules. On 0.30 taxable barrel of gasoline, the components are exactly 0.6¢, 1.5¢ and 24¢. The theorem’s combined rounding gives 26¢. Rounding each DR-904 column to cents first gives 27¢. The form has separate tax-due columns and then adds them. The archive lacks a prescribed precision for those intermediate columns. The conditions already address exemptions and temporary rate changes. [Form DR-904, Schedule D and lines 33–34](../../law/florida/pubs/dr904.txt).

**Empty · `PerHundred.bounds`** (`proofs/TaxKernel/Families.lean:135`). A rule that takes the straight percentage and rounds up to a cent satisfies both inequalities for every nonnegative integer rate. On a taxable $100.01 deed at 70¢ per started hundred it returns 71¢, while the law gives $1.40. The independent `PerHundred.correct` theorem fixes the rounding method. The strict “less than one unit rate” wording also needs a positive rate. [Rule 12B-4.012(1)(a)](../../law/florida/rules/12B-4.012.txt).

**Text · `equal_employees`** (`proofs/TaxKernel/Business/Payroll.lean:434`). The proof bounds rounding differences for Social Security, Medicare and basic FUTA. The last conjunct gives the whole-cent equality criterion for Social Security alone. The description gives it without that qualifier and cites Florida Form RT-6 even though the formula contains no Florida calculation. At $10.10 per worker, two workers produce $1.25 versus $1.26 in Social Security and $0.29 versus $0.30 in Medicare, within the bounds. [2026 Instructions for Form 941](../../law/federal/pubs/i941-2026.raw.txt), [2026 Instructions for Form 940](../../law/federal/pubs/i940-2026.raw.txt).

**Text · `remoteSeller_correct`** (`proofs/TaxKernel/Florida/SalesMore.lean:550`). The flag is right with the statutory off-marketplace base. A literal reading of the prompt excludes a marketplace only if it actually collects. A seller with $90,000 in direct remote sales and $20,000 on a dealer platform that certified collection but failed to collect due to its own error could enter $110,000 and get 1. The statutory registration threshold uses $90,000. Clarify the prompt and distinguish registration from the obligation to collect tax on a particular platform sale. The trade-show exception is already excluded by condition. [Fla. Stat. §§212.0596, 212.05965(3)–(4), and 212.18(3)(g)](../../law/florida/statutes/txt/ch212.txt).

## All 25 checks

| Theorem | Verdict | What I tried |
|---|---|---|
| `PerHundred.bounds` | empty | Tried $0, $100 and $100.01. A ceiling on the flat percentage satisfies the bounds and taxes the last case incorrectly. |
| `backup_correct` | false | Tried $100 of reportable interest during a valid reserve-method awaiting-TIN exemption. |
| `camt_correct` | scope | Checked loss and credit boundaries, then tried a corporation that never qualified. |
| `cash_official` | holds | Recomputed the two sales, checked each direction of rounding and checked the 2026 enactment and cash condition. |
| `corpInstallment_edges` | scope | Ran the four ordinary-method examples and tested a first installment with all income arriving after March. |
| `delinquency_correct` | false | Compared both property types and tried payment during an extended zero-discount period. |
| `deposit_edges` | false | Checked both quarter thresholds and tried a second liability accrued after the $100,000 reset. |
| `discount_weekend` | holds | Verified the Sunday, January 31, and Monday in-office and mail examples. |
| `equal_employees` | text | Compared two $10.10 employees with twice the one-worker amounts and checked what the final equality covers. |
| `gas_sulfur_correct` | unclear | Recomputed both years and compared the notices, statutes, form and handbook on the sulfur base and unit. |
| `heavy_examples` | holds | Recomputed all six amounts, including the private buyer’s nine chargeable months and the $71.67 two-month case. |
| `line8995_correct` | false | Tried $1,000 of inactive QBI and a cooperative patron under the income threshold. |
| `lineEic_correct` | scope | Checked the 2026 cents around $19,540 and an otherwise eligible 2027 worker under the new cutoff. |
| `lineSe_correct` | false | Tried the $400 floor and a Schedule C profit fully offset by a Schedule F loss. |
| `ozone_correct` | holds | Checked the full factor list, a fractional pound, a 2027 increment and rejection of 1995. |
| `papers_correct` | holds | Tried zero, one, 50 and 51 papers and tubes at ordinary length, with taxable removals. |
| `passThrough_correct` | false | Checked the indexed rate and cap, then tried a late filing with reasonable cause established. |
| `passiveTax_correct` | false | Checked the 25% threshold and tried a positive excess with a waiver already granted. |
| `pollutants_correct` | unclear | Checked all seven nominal rates and tried combined and per-column cent rounding at 0.30 barrel. |
| `qbiThreshold_values` | holds | Matched all statuses and the $25 separate-filing difference to the 2026 table named by the rule. |
| `qbi_phase_in` | scope | Checked the 2026 boundaries and midpoint, then used the unchanged input in 2027. |
| `qbi_service` | scope | Checked the two half reductions at the 2026 midpoint and tried the unchanged 2027 input. |
| `remoteSeller_correct` | text | Tested the $100,000 edge, presence flag, excluded exhibitors and a platform collection error. |
| `rod_correct` | false | Ran the unit cap edge and a 100-rod invoice with exact tax of $9.004 per rod. |
| `stdSingle_marginal` | holds | Matched all eight printed rows and recomputed the bases at all seven changes of rate on adjusted annual wages. |

## Answers of the lead

All 18 findings accepted, none rejected. "Handed over" means that the agent who repairs that file has the finding in its order; the round is closed when the repair is merged.

| Theorem | Verdict | Answer | Handed over to |
|---|---|---|---|
| `deposit_edges` | false | accepted: the input becomes the liability since the last time the $100,000 rule reset it | repair C, **merged** |
| `passiveTax_correct`, `passThrough_correct`, `backup_correct` | false | accepted: waiver, reasonable cause, and the exemption while a taxpayer number is awaited become conditions or inputs | repair C, **merged** |
| `camt_correct`, `corpInstallment_edges`, `qbi_phase_in`, `qbi_service` | scope | accepted: conditions for the status and the annualized method, and the year for the thresholds | repair C, **merged** |
| `line8995_correct`, `lineSe_correct` | false | accepted. The freelancer return itself asks about farm income, passive business and cooperatives and refuses, so its totals are not touched; the two rules can be called alone, and there they are wrong. They get conditions | freelancer version 3 |
| `lineEic_correct` | scope | accepted: the year goes into the rule | freelancer version 3 |
| `delinquency_correct` | false | accepted: the question asks for months after the last day on which payment was free of interest, not for the name of the month | repair E, merged ([notes](../process/repair-E-notes.md)) |
| `rod_correct` | false | accepted: the tax is worked out on the whole sale and rounded once. This was repaired once already for exemptions, and the rounding stayed wrong | repair E, merged ([notes](../process/repair-E-notes.md)) |
| `PerHundred.bounds` | empty | accepted: the bounds stay as a lemma and leave the list of headline theorems; `PerHundred.correct` fixes the answer | repair E, merged ([notes](../process/repair-E-notes.md)) |
| `remoteSeller_correct` | text | accepted | repair E, merged ([notes](../process/repair-E-notes.md)) |
| `equal_employees` | text | accepted: the equality is about Social Security alone, and the Florida form is not used in it | business layer |
| `gas_sulfur_correct`, `pollutants_correct` | unclear | stay open. The condition on sulfur loses the words about the unit, which the archive does not support; the rounding of the columns of DR-904 goes to the list of open readings | repair E, merged ([notes](../process/repair-E-notes.md)) |

**Three rounds together:** 22 of 75 theorems drawn at random are false as statements about the law (29%; 95% interval 19% to 41%, exact binomial). This round drew from the rules after repairs A, B and D, and conditions counted in our favor. Still 8 of 25 are false: six of them are in files whose repair had not been merged, two (`delinquency_correct`, `rod_correct`) in rules that had just been repaired. A repair that adds conditions from a list does not find what is not on the list.
