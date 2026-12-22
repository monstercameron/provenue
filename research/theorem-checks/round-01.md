# Theorem review, round 1

Reviewed 25 statements at `50a5765` against the archived law. **8 false, 5 scope, 1 text, 1 empty, 9 holds, 1 unclear.** These verdicts concern the legal claims. Lean checks the stated mathematics.

I used `false` where the calculation fails within the indicated transaction or taxpayer class and `scope` where the ordinary formula needs a restriction on which transactions or amounts to enter. I checked the formal inputs, conditions and proof notes, then ran selected cases through the generated Go kernel. The [records](round-01.json) give inputs in kernel units, statutory excerpts and proposed repairs. Source paths below start at `proofs/TaxKernel/`. Earlier findings are under `research/facts/compare/`.

## Findings

**false · `golden_correct`** (`Federal/Special.lean:696`) — Two $150,000 payments meet the three-times test on a $100,000 base. Each exceeds its $50,000 share, satisfying the stated limit. Only the first includes proven reasonable pay for past work, totaling $100,000. Under 26 CFR §1.280G-1 Q&A 38–39, the excesses are $50,000 and $100,000. The 20% tax under IRC §4999 is $30,000. Aggregation gives $40,000. Allocate before offsetting. See `compare/2.json:1005,1057`.

**false · `apportionment_correct`** (`Florida/Corporate.lean:120`) — Suppose the department deems a positive $1 property denominator insignificant. All $1 million of sales are in Florida and all property and $100,000 of payroll are outside. The theorem keeps sales at 50%. Section 220.15(1)(c) gives sales two thirds, or 0.666667 on Schedule III-A. Record the determination separately. Rule 12C-1.015(2) also needs a jurisdiction finding to support 100% when all three denominators vanish.

**false · `accuracy_correct`** (`Federal/Special.lean:607`) — An individual claims double the correct basis. The entire $5,000 underpayment comes from that valuation and no other ground applies. Cause 1 forces $2,000, even at the threshold. IRC §6662(h) raises the ratio and rate but preserves §6662(e)(2), which requires more than $5,000. The penalty is zero. Check the annual total and taxpayer class first.

**false · `corporateTax_correct`** (`Florida/Corporate.lean:164`) — Two Florida controlled-group members file separately with $50,000 each for a full year. With no special allocation they split one exemption under §220.14(4). Each owes $1,375 instead of zero. Supply the allocated amount. See `compare/4.json:725`.

**false · `quarters_add_up`** (`Business/Payroll.lean:247`) — A qualifying successor pays $10,000 after the predecessor paid $184,500 in 2026. The successor reports $10,000 gross but zero additional wages under either cap. The theorem forces taxable totals of $10,000 and $7,000. Carry prior wages into both limits. The Florida reference should be §443.1217(2)(a)2. See IRC §3121(a)(1), `compare/1.json:260` and `compare/4.json:777`.

**false · `misclassified_correct`** (`Federal/Business.lean:991`) — On $10,000, a required Form 1099 omitted for reasonable cause without willful neglect gives $1,068 under IRC §3509(a)–(b). The missing form alone triggers $1,371. Ask whether the increase applies. The prose also drops the proof’s one-cent allowance. At 4¢ the rounded amounts are 0¢ and 1¢. See `compare/2.json:178`.

**false · `leaveCredit_correct`** (`Federal/Special.lean:1178`) — For 40 qualifying hours at a normal $25 per hour, 120% replacement pays $1,200. The theorem gives $300. IRC §45S(b)(1) limits counted wages to $1,000, giving $250. Apply the wage ceiling separately from the rate cap. See `compare/3.json:625`.

**false · `latePayment_correct`** (`Federal/Penalties.lean:257`) — A return shows $10,000 unpaid for one ordinary month but only $8,000 was required. The balance stays constant. IRC §6651(c)(2) substitutes the lower base, giving $40 instead of $50. Require the adjusted base. See `compare/2.json:556`.

**scope · `tobaccoProducts_correct`** (`Florida/Industry.lean:685`) — A second distributor can enter the same $100 wholesale price for previously taxed snuff and see $85. Sections 210.276(3) and 210.30(3) bar both repeat charges. Restrict the input to first taxable transactions.

**scope · `petroleum_correct`** (`Federal/Excise.lean:615`) — Rev. Proc. 2025-32 §4.45 lists 27¢, but the 9¢ spill charge expired under §4611(f)(2). The January 2026 Form 6627 instructions give 18¢. At a refinery, 100 barrels of imported crude with documented prior tax carry no second $18 charge under IRC §4612(b). Require untaxed volume. See `compare/3.json:1552`.

**scope · `beverages_correct`** (`Florida/Industry.lean:736`) — The strength boundaries work. A distributor selling 100 gallons of 55.780% liquor to a qualifying Florida base exchange owes zero under §565.12(3) instead of the usual $650. Restrict the quantity to taxable sales and cite §563.05 for the bulk beer branch. See `compare/6.json:426`.

**scope · `document_rates`** (`Florida/Documents.lean:64`) — The four examples work with fully taxable consideration and sufficient Florida collateral. If the sole Florida collateral is worth $80,000 on a new $100,000 mortgage, §199.133(2) limits the intangible tax to $160. State the collateral assumption behind $200. See `compare/4.json:933`.

**scope · `vehicleDealer_correct`** (`Florida/Industry.lean:946`) — The $2 fee assumes a covered consumer. A six-month ordinary lease with repair responsibility alone misses the one-year requirement of §681.102(10). Identify lease-purchases separately. The $27 count also needs the dealer and purchase test of §212.0601(1). See `compare/6.json:698`.

**text · `withholding_equals_tax`** (`Federal/Income.lean:259`) — At $150,000 of wages the single schedules both give $24,734. A blind single employee under 65 can meet the listed limits and take an additional $2,050 standard deduction, reducing regular tax by $492 under IRC §63(c),(f) and Rev. Proc. 2025-32 §§4.01, 4.14. Name the basic deduction and rate schedules in the title. Section 3 tax tables are another limit already in `compare/1.json:916`.

**empty · `Flat.correct`** (`Families.lean:82`) — The proof fixes the rounding of the stored rate. A §531 member storing 10% would pass while charging $10,000 on $100,000 instead of $20,000. Retain the arithmetic lemma and check the legal rate independently for each member.

**unclear · `tires_correct`** (`Federal/Excise.lean:399`) — One standard tire rated 3,501 pounds yields 1¢ proportionally or 0¢ for completed tens. IRC §4071(a), Publication 510 and the Form 720 instructions give the unit rate without resolving the remainder. Keep the assumption visible. The separate bound on the difference holds under either interpretation.

## All 25 checks

| Theorem | Verdict | What I tried |
|---|---|---|
| `Flat.correct` | empty | Replaced 20% with 10% on paper for §531. The conclusion follows the changed parameter. |
| `accuracy_correct` | false | At exactly $5,000 and one cent above, the kernel returns $2,000 for both. |
| `apportionment_correct` | false | Kept property positive but officially insignificant. Setting it to zero instead changes 0.500000 to 0.666667. |
| `beverages_correct` | scope | 100 gallons at 55.780% and 55.781% give $650 and $953. Checked 7% cider, 17.259% liquor, 9 litres at 40%, and an exchange delivery. |
| `boxMfj_mono` | holds | Checked all seven joins. $28,500 gives $1,240 from either side. $58,448 + 35% × $128,125 = $103,291.75 at the top join. |
| `branch_examples` | holds | Recomputed 0, 60, 40, 165, 10 and 90. A 50 equity drop against a 200 prior deficit leaves no positive increase available, so current 90 remains. |
| `corporateTax_correct` | false | Two separate full-year filers at precisely the unshared exemption. |
| `document_rates` | scope | Outside Miami-Dade, 1,000 and 1,001 started hundreds give $700 and $700.70. Tested undersecured new debt. |
| `golden_correct` | false | Exactly 3× base. Both payments exceed their allocated shares. Only the first compensates past work. |
| `healthCredit_examples` | holds | Verified $36,000 and $48,000 − $6,400 − $9,600. The example’s $30,000 payroll cap permits $28,000. At $51,000, 8/15 + 169/341 exceeds 1, while 7/15 + 169/341 leaves $1,811.14. |
| `installment_sum` | holds | At $2,500 no payment. At $2,500.01 checked 4, 3, 2 and 1 parts. Four shares were $625, $625.01, $625, $625. Month 12 is outside the input choices. |
| `latePayment_correct` | false | Checked 49 and 50 ordinary months ($2,450 and $2,500 on $10,000), then overreported tax with a constant balance. |
| `leaveCredit_correct` | false | Tested 49%, 50%, 100% and 120%. The last caps the percentage alone. |
| `medicare_correct` | holds | Zero, $9.99 and $10 give 0¢, 14¢ and 15¢. The Social Security cap does not stop base Medicare. Additional Medicare is separate. |
| `misclassified_correct` | false | Same $10,000 with and without the filing flag. Also tried four cents, where the two rounded totals are 0¢ and 1¢. |
| `petroleum_correct` | scope | 1 barrel + 21 gallons gives 27¢. Checked the 2025 spill-rate sunset against Rev. Proc. 2025-32 §4.45 and the January 2026 instructions. |
| `quarters_add_up` | false | One payday after a qualifying acquisition. Both bases already exhausted by the predecessor. |
| `salaryCredit_correct` | holds | On $1,000 eligible pay and $200 tax less $30 city and $40 income tax, min($150,$130) = $130. A negative remainder gives zero. The 65% ceiling is later. |
| `tipCredit_split` | holds | For $100 tips, $1.45 plus 6.2% of $100, $40 or zero gives $7.65, $3.93 or $1.45. ($500 − $302) × 7.65% rounds to $15.15. |
| `tires_correct` | unclear | At 3,500 both zero. At 3,510 standard and bias ply give 9¢ and 5¢. Tested a one-pound remainder before the 2028 sunset. |
| `tires_part_step` | holds | Tried zero tires and loads 3,500, 3,509 and 3,510. Maximum gap is 9 × 0.945¢ = 8.505¢ per tire, falling to zero at the next ten. |
| `tobaccoProducts_correct` | scope | At 6¢ the combined result is 5¢ versus 2¢ + 4¢. At 9¢ it is 8¢ versus 2¢ + 5¢. Also tried a second distributor. |
| `ubit_silo` | holds | Tried netting to zero. Flooring each trade first leaves $50,000 less one $1,000 deduction. $49,000 × 21% = $10,290. |
| `vehicleDealer_correct` | scope | Split 500 sales into 499 + 1 and 10 purchases into 4 + 6. Checked a short lease and repeat use of one plate. |
| `withholding_equals_tax` | text | Checked zero and the three basic deductions. A blind single employee still takes the standard deduction. |

## Answers of the lead

All 16 findings accepted, none rejected. "Handed over" means that the agent who repairs that file of rules has the finding in its order; the round is closed when the repair is merged.

| Theorem | Verdict | Answer | Handed over to |
|---|---|---|---|
| `golden_correct` | false | accepted: the base is allocated to each payment before anything is offset | repair D |
| `accuracy_correct` | false | accepted: the dollar threshold of the valuation penalties becomes part of the rule | repair D |
| `leaveCredit_correct` | false | accepted: the wage ceiling is applied apart from the rate | repair D |
| `apportionment_correct` | false | accepted: "insignificant" is a finding of the department and becomes an input of each factor | repair A |
| `corporateTax_correct` | false | accepted: the exemption that the filer may use becomes an input | repair A |
| `latePayment_correct` | false | accepted: the smaller tax counts | repair C |
| `misclassified_correct` | false | accepted: a missing form raises the rates only if it was not excused; the allowance of one cent goes into the text | repair C |
| `quarters_add_up` | false | accepted: wages paid by a predecessor are carried in; the Florida citation is corrected | repaired in the business layer: the predecessor's wages are an input of the plans, and the theorem holds for every amount of them, with the checker's $184,500 and $10,000 as an example |
| `tobaccoProducts_correct`, `beverages_correct`, `vehicleDealer_correct` | scope | accepted: conditions | repair B |
| `document_rates` | scope | accepted: condition, and the cap by the value of the Florida collateral | repair A |
| `petroleum_correct` | scope | accepted: condition (first taxable event) | repair D |
| `withholding_equals_tax` | text | accepted: title and limits name the basic deduction and the rate schedules | repair C |
| `Flat.correct` | empty | accepted: every member gets a statement with its own rate in numbers | repair C |
| `tires_correct` | unclear | stays open: goes into `proofs/AMBIGUITIES.md` as a choice that nobody has approved | repair D |

**How often are the theorems wrong?** 8 of 25 randomly drawn theorems force a wrong amount for a case inside what they claim. That is 32%, with a 95% interval from 15% to 54% (exact binomial). In all of them the calculation is right for the ordinary case and the theorem says "every input" where the law makes an exception.

