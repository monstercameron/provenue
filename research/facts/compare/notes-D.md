# Federal special cases, excise and alcohol repairs

The seven comparison files contained 266 leads for these files, covering 85 Go names. Of these, 160 were missing facts, 100 were facts left in descriptions and six gave wrong answers. The first 266 rows in `answers-D.json` retain their original Go names and issue texts. Of these, 213 went into conditions, 46 into inputs including clearer definitions of prepared amounts, one into a formula and six remain open. The last five rows record the first review of theorems against law. Four changed inputs and one records an unresolved choice. Some leads cover several points, and some decisions address duplicate leads.

The archive was the basis of the repairs. Section 3231 was extracted from the existing United States Code archive. The three scope files contain 119, 95 and 18 questions respectively. The exempt organization table has nine questions for nine distinct taxable actions. They apply only to the action selected. No Agreement directory was on main at the specified merge step. The new whole-answer statements and worked checks live next to the rules. Year choices use zero for 2026 and one for 2027. The customs rules retain their October fiscal years.

## Worked differences

| Case and provision | Previous result | New result |
|---|---:|---:|
| Personal holding company, $7,500 adjusted understatement on $30,000 tax, §6662(d) | Below corporate threshold | Substantial |
| Manager, $1,000 excess benefit, nonwillful participation with reasonable cause, §4958(a)(2) | $100 | $0 |
| Small employer outside continuation coverage, one person, 30 days, §4980B(d) | $3,000 | $0 |
| Church plan, minor examination finding, all 30 days excused, §4980D(b)(3)(C) | $2,500 | $0 |
| One-time $1,000 pension distribution, missing identification, zero election, §3405 | $0 | $100 |
| $1,000 setup cost, ten employees, no eligible lower-paid worker, §45E | $500 | $0 |
| Gross chapter 1 valuation misstatement, exactly $5,000 for the year, §6662(e), (h) | $2,000 | $0 |
| Two $150,000 immediate contingent payments, $100,000 base and $100,000 proven past pay on the first only, §§280G and 4999 | $200,000 excess and $40,000 tax | $150,000 excess and $30,000 tax |
| Leave wages of $1,200 at 120% of normal pay for 40 hours at $25, §45S | $300 | $250 |
| 100 barrels with documented earlier §4611 tax, §4612(b) | $18 | $0 additional |
| Standard 3,501-pound tire, §4071(a) | 1¢ | 1¢ under the recorded assumption, 0¢ if only completed tens count |

## Other changed calculations

* A covered material assistance disallowance uses 1% in the understatement test. The annual valuation threshold is strictly over $10,000 for a corporation other than an S corporation or personal holding company, $5,000 otherwise. A granted health plan waiver reduces the balance. Pension withholding honors requested whole rates with a minimum of 20% for a rollover paid to the recipient and 10% when an opt-out is barred.
* Railroad Tier 1 and Tier 2 bases rise from $184,500 and $137,100 to $192,300 and $142,800. A $1,000 check after $184,500 now bears $76.50 in Tier 1 in 2027 versus $14.50 using the 2026 limit. Tier 2 rates are unchanged in the archived 2027 notice. Household wages of $3,000 through $3,099.99 drop out in 2027. The electing small insurer cutoff rises from $2.9 million to $3 million.
* Investment trusts and funds can subtract ordinary losses from gains and count earlier excess distributions. Section 4982(e)(2)(B) preserves the fund's net capital gain floor. Exempt entries avoid both formal and informal customs fees.
* The health credit now respects net premiums and, where applicable, payroll taxes. Its wage benchmark rises from $34,100 to $35,162.04. The per-worker pension contribution credit is zero above $110,000 of wages in both years. Child care eligibility uses a five-year average under §45F(c)(4) with §448(c)'s $32 million or $33 million limit. The caps rise from $500,000 and $600,000 to $515,943.67 and $619,132.40.
* Ordinary kerosene outside direct aircraft delivery bears 24.4¢ per gallon. Qualifying natural gas alcohol fuels bear 9.25¢ or 11.4¢ including the tank charge. Section 4041(d) limits that charge to covered liquids. The suggested general tank charge on exempt uses would incorrectly retain it on LPG, CNG and LNG. Qualifying bus use of CNG does not create a blanket bus exemption.
* Vehicle use tax can be suspended through 5,000 miles or 7,500 for farm vehicles. Exceeding the limit restores tax from first use. Qualifying excluded months and previous payments reduce the balance. The presumptive truck markup makes 12% equal to 12.48% of the original price before tire credit. The mileage equality question, partial tire units and parachute share rounding are in `proofs/AMBIGUITIES.md`.
* Domestic flight segments rise from $5.30 to $5.50, international charges from $23.40 or $11.70 to $24.10 or $12.10, and arrow shafts from 65¢ to 67¢. Exempt chemical uses give zero. Under §4182 the fewer-than-50 exemption covers firearms only. Ammunition still bears 11%, and military purchases must use appropriated funds. Nonphysical funding avoids the 1% remittance tax.
* Above 6½ inches, each started 2¾ inches of a large cigarette counts at the small rate. A thousand 6.51-inch pieces cost $150.99 instead of $105.69. Multiply the piece count of long papers and tubes before rounding up to units of fifty. Fifty 8.25-inch papers cost 9¢ instead of 3¢, and at 8.26 inches they cost 13¢.

## Limits and implementation findings

Six separate calculations remain outside these rules. They are taxable foundations under §4940(b), short base years and former C corporations under §7519, historical research fixed bases, gift carryovers, vehicle weight changes during the period, and vaccine returns, destruction and fractional doses. The mileage part of the weight-change lead is implemented. Eligibility, documentation, grouping, elections, previous-year amounts, refunds and allocations still require the facts identified in the questions. For example, a controlled group must assign its reduced-rate allowances, and an exempt employer group must allocate its total executive pay tax separately. The tire evidence did not settle the partial ten.

Early Lean builds exposed integer range checks on computed divisors. The guarded divisors have positive values fixed by the cited constants. Parachute allocation splits the base into high and low digits to avoid an overflowing product. The ratio proof checks the quotient and remainder bounds. The first full build also exposed a missing namespace on an integer lemma and invalid indentation on two excise records. Those were corrected in the Lean source. Four calls in the outside comparison now pass the extra factual arguments. No expected value changed.

The second full build compiled all three rule files and then stopped at the library-wide consistency proof with `(deterministic) timeout at isDefEq` after 200,000 heartbeats. The larger tables now have a local 1,000,000-heartbeat allowance for that proof. Its statement, proof steps, memory limit and kernel checks are unchanged.

The next run built the library in 34 seconds and passed the audit and quote checks. Go then inferred `int` for the local constant holding the 2027 health credit benchmark and rejected multiplication by an `int64`. The Lean expression now inlines that constant, preserving the same arithmetic. A scan of direct callers found four comparison adapter calls for the 33 functions with additional arguments. The business and scenario layers needed no edits.

## Final verification

`make verify` passed, including 143 build jobs, the audit of 3,102 theorems using only standard axioms, 1,834 constants and 294 conditions with zero problems, 3,761 fact quotes, Go vet and tests, and the production portal build. The 27,071 outside cases produced byte-identical `bench/compare/REPORT.md` and `rules.json` against the merge base. The single existing disagreement is Miami-Dade's $2,533 printed levy versus $2,534.75 from the county rates, unrelated to these files. The generated professional review packet also picked up the existing ACA change from the base branch ($8,350 to $9,450 for case 8c). No ACA rule or outside expected value was edited. The portal warned about the optional missing wasm-opt and the 12.48 MiB raw module exceeding the 3 MiB size target.
