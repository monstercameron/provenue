# Notes: health insurance and SEP deductions of a freelancer (tax year 2026)

Working notes for version 3 of the freelancer return (`FreelancerReturn`). Written December 22, 2026, before the formulas. Paths are relative to `law/federal/`.

**Who wrote this list.** The author of the rules. `proofs/PROCESS.md` asks for a second author who has not seen our inputs; there was none for this step. The blind list of the first round (`bench/return/blind/facts.json`)
names both deductions (`plan`, `health`), the Marketplace credit (`market`), the IRA (`ira`) and the saver's credit (`saver`), but not the limits inside the two deductions. So the questions below have had no independent check. The names of the questions were put in after the formulas, when long questions had been divided into short ones.

## Sources

| Source | State on December 22, 2026 |
|---|---|
| `usc/sections/s162.txt`, `s401`, `s404`, `s408`, `s415`, `s4972`, `s32` | archived release of Title 26 |
| `pubs/f7206-2026`, `pubs/i7206-2026` | final (form of April 15, instructions of November 30, 2026) |
| `pubs/p560-2026-draft` | draft of the IRS; the final edition for 2025 is the last one published |
| `pubs/i8995-2026-draft`, `pubs/f8995-2026-draft`, `pubs/i1040gi-2026-draft` | drafts |
| `pubs/n-25-67` | final: the plan limits for 2026 |
| `pubs/p974` | edition for 2025; used only for the reason why Marketplace credits are refused |
| `cfr/t26/part1.txt` | 26 CFR 1.199A-3(b)(1)(vi), 1.162(l)-1 |

## Facts that change the health insurance deduction

| Fact | Words of the law or the form | What we do |
|---|---|---|
| Amount paid in the year | "an amount equal to the amount paid during the taxable year for insurance which constitutes medical care" (162(l)(1)) | input `healthPremiums` |
| Kind of insurance | "medical, dental, and vision insurance and qualified long-term care insurance" (Instructions for Form 7206) | question `healthKind` |
| Year of the coverage | "paid in 2026 for health insurance coverage established under your business ... for 2026" (Form 7206, line 1) | question `healthYear` |
| Who is covered | the taxpayer, spouse, dependents, a child under 27 (162(l)(1)(A) to (D)) | question `healthOthers`: only the own cover is supported |
| Whose policy | "a policy can be either in the name of the business or in the name of the individual" (Instructions for Form 7206) | question `healthPolicy` |
| Access to a subsidized plan of the own employer, of the spouse's, of a dependent's or of the employer of a child under 27, by month, also without joining | "eligible to participate in any subsidized health plan maintained by any employer of the taxpayer or of the spouse of" (162(l)(2)(B)); "even if you didn’t actually participate" | question `healthEmployer` |
| A reimbursement arrangement of a small employer | "is considered to be a subsidized health plan maintained by an employer" (Instructions for Form 1040) | part of `healthEmployer`, named there since version 4 |
| Money that somebody else paid or gave back | "the amount paid during the taxable year" (162(l)(1)) | question `healthRefund` |
| Money that was never paid: a free month, an open bill, a quote | the same words | question `healthPaid` (version 4) |
| Long-term care | "only eligible long-term care premiums (as defined in section 213(d)(10)) shall be taken into account" (162(l)(2)(C)); $500 to $6,200 by age (Form 7206, line 2) | refused, question `longTermCare` |
| Limit by earned income of the same business | "exceeds the taxpayer’s earned income (within the meaning of section 401(c))" (162(l)(2)(A)) | rule `Form7206Deduction` |
| Earned income is after both other deductions | "with regard to the deductions allowed by section 404 ... and ... section 164(f)" (401(c)(2)(A)(v), (vi)); Form 7206, lines 7 to 10 | net profit less half of self-employment tax less the SEP deduction |
| Own work | "personal services of the taxpayer are a material income-producing factor" (401(c)(2)(A)(i)) | question `ownWork` |
| Marketplace plan with a premium tax credit | "may affect the amount of the PTC, and the amount of the PTC may affect the amount of the deduction" (Pub. 974) | refused, question `marketplace`. A Marketplace plan without any credit is an ordinary policy |
| No effect on self-employment tax | "shall not be taken into account in determining an individual’s net earnings from self-employment" (162(l)(4)) | Schedule SE uses the net profit alone |
| Other businesses, Form 2555, optional methods, S corporation | Instructions for Form 7206 | refused by older questions |
| Premiums above the limit | they can only be itemized (162(l)(3); Instructions for Form 7206) | the deduction stops at the limit; no refusal |

## Facts that change the SEP deduction

| Fact | Words of the law or the form | What we do |
|---|---|---|
| Amount for the year | "made on account of such taxable year" (404(h)(1)(B)) | input `sepContribution` |
| Paid in time | "not later than the time prescribed by law for filing the return for such taxable year (including extensions thereof)" (404(h)(1)(B)); the plan itself can be set up until then (Pub. 560) | question `sepLate` |
| 25% of compensation | "shall not exceed 25 percent of the compensation" (404(h)(1)(C)) | rule `SepDeductionLimit` |
| Compensation of the owner is earned income, after the deduction itself | 404(a)(8)(D), 401(c)(2)(A)(v). "The deduction for contributions to your own SEP IRA and your net earnings depend on each other." (Pub. 560) | c ≤ 25% × (n − c) is the same as c ≤ 20% × n; proved |
| The rate in the worksheet | "can’t be more than 20% of your net earnings (figured without deducting contributions for yourself)" (Pub. 560, ch. 5) | the constant of the rule |
| Compensation counted | $360,000 for 2026 (404(l), 408(k)(3)(C); Notice 2025-67) | in the rule; 25% of it is $90,000 and never decides |
| Dollar limit | $72,000 for 2026 (415(c)(1)(A); Notice 2025-67) | in the rule |
| Rounding | the example of Pub. 560 prints 7.8% of $186,404, which is $14,539.51, as $14,540 | the limit is a whole-dollar line, halves up |
| Contribution above the limit, to the cent | carried to later years (404(h)(1)(C)) and "a tax equal to 10 percent of the nondeductible contributions" (4972(a)) | rule `SepExcess`; refused, because Form 5330 and a carryover are not supported |
| A carryover from an earlier year | "deductible in the succeeding taxable years in order of time" (404(h)(1)(C)) | question `sepCarried` |
| Employees | "the employer contributes to the simplified employee pension of each employee who" is 21, has worked in three of five years and earned $800 in 2026 (408(k)(2); Notice 2025-67) | question `sepStaff` |
| Written agreement | "determined under a definite written allocation formula" (408(k)(5)); "You must execute a formal written agreement" (Pub. 560); it can be signed until the return is due | question `sepAgreement` (version 4) |
| Fixed rate below 25% | "the manner in which the amount allocated is computed" (408(k)(5)(B)); Rate Table of Pub. 560 | question `sepLowRate` (version 4): refused, also if the rate is not known |
| Kind of account | "means an individual retirement account or individual retirement annuity" (408(k)(1)) | question `sepAccount` (version 4) |
| Money, not property or growth | "no contribution will be accepted unless it is in cash" (408(a)(1)); "You can’t contribute property" (Pub. 560) | question `sepMoney` (version 4) |
| Payment that bounced or came back | "are made not later than the time prescribed by law" (404(h)(1)(B)) | question `sepReturned` (version 4) |
| Personal IRA deposit, also into the same account | 404(h)(1) is about employer contributions; the deposit goes to Schedule 1, line 20, with limits of its own (219) | question `personalIra` (version 4) |
| Roth account | 408(k)(7) | question `sepRoth` |
| Elective deferrals, other plan year | 408(k)(6), 404(h)(1)(A)(ii) | question `sepSpecial` |
| Other plans of the same owner share the limits | Pub. 560, "More than one plan" | question `retirement` |
| Not a business expense | "sole proprietors and partners can’t deduct as a business expense contributions made to a SEP for themselves" (Pub. 560) | question `ownCosts` |

## Effect on the other lines

- **Schedule SE, Form 8959:** none. Both start from Schedule C, line 31.
- **Adjusted gross income:** Schedule 1, lines 15, 16 and 17 are added on line 26.
- **Form 8995, line 1:** falls by all three. 26 CFR 1.199A-3(b)(1)(vi) names "the deductible portion of the tax on self-employment income under section 164(f), the self-employed health insurance deduction under section 162(l), and
  the deduction for contributions to qualified retirement plans under section 404". With one business the whole amount belongs to it. The regulation does not name section 408(k), but 404(h)(1) treats a SEP
  "as if they are made to a plan subject to the requirements of this section".
- **Limit of Form 8995 ($201,750):** it is tested on taxable income before the deduction, which is now lower. A profit that version 2 refused can be accepted.
- **Earned income credit:** the credit falls with "the adjusted gross income (or, if greater, the earned income)" (32(a)(2)(B)). The two deductions lower adjusted gross income only. Worksheet B of the instructions takes Schedule SE, line 3, less line 13 as
  earned income, and stops when that is $19,540 or more. So the test looks at net profit less half of self-employment tax, and a premium does not make a person with a good profit eligible.
- **Saver's credit:** an employer contribution to a SEP does not give it. The question `credits` stays.
- **Alternative minimum tax:** no adjustment.

## Changes to the older questions (review 006 and the two hidden tests)

| Question | Change | Words |
|---|---|---|
| `married` | asks about any time in 2026, so it also covers a spouse who died in 2026 and income divided with a former spouse. `spouseItemizes` fell away with it | "Your spouse died in 2026 and you" (Instructions for Form 1040, Married Filing Jointly); "you must usually follow state law to determine what is community income" |
| `otherStatus` | any status other than Single | Form 1040, Filing Status |
| `relative` | new: a younger or disabled relative who lived with the person can give an earned income credit without being a dependent | "Son, daughter, stepchild, foster child, brother, sister, stepbrother, stepsister," (Instructions, Qualifying Child for the EIC) |
| `blind` | the date and the test of the statute | "is blind only if his central visual acuity does not exceed 20/200 in the better eye with correcting lenses" (63(f)(4)) |
| `refunds` | new: refunds to customers have a line of their own | "Returns and allowances" (Schedule C, line 2) |
| `extensionPayment` | new, was a part of `paymentsWrong`: such a payment is right in the total and wrong on line 26 | "an extension to file or excess social security tax withheld." (Instructions, Schedule 3) |
| `scheduleK1` | new, was one word in `otherAdjustments` | Schedule 1, lines 5 and 24k |
| `latePenalty` | new | "Estimated tax penalty" (Form 1040, line 38) |
| `otherTaxes`, `credits` | the first leaves out the two taxes that the engine works out, the second names the earned income credit | Schedule 2; Form 1040, line 27a |

A price of the first change: a person whose marriage ended in 2026 in a state without community property is refused as well, although nothing about their income is divided.

Since review 008 (finding 10) every question quotes a final document. What still comes from a draft: the 20% of Pub. 560 for the owner's SEP, which is proved to be the 25% of the statute, one condition of that rule, and
the layout of Form 8995. The passages of the instructions in the table above were read in the draft.

## Not confirmed

- Whether cover kept from a former job (COBRA) can be "established under" the business. No archived text says so. Refused.
- Whether a plan of a former employer, such as a plan for retirees, counts as one of "any employer of the taxpayer". Version 3 took it as yes and asked the person to leave such months out. Version 4 refuses and says that the law does not settle it.
- Whether the final Pub. 560 for 2026 keeps the words of the draft. The numbers come from Notice 2025-67, which is final.

## Version 4 (review 009 and the third reader test)

Version 4 changes what is asked and what is refused. No formula of a line changed. Six people of the third reader test got a wrong result because an amount was wrong. The new questions are about the class of the mistake: what the
amount consists of, whether it was money, whether it arrived, whether there is a written agreement, whether it was really paid. The author of version 4 knew these six people, so they cannot show that the questions work.

| Question | Change | Words |
|---|---|---|
| `expensesBarred` | new: costs that the law bars although they are for the business | "No deduction shall be allowed under subsection (a) for any amount paid or incurred in connection with" political activity and lobbying (162(e)); fines (162(f)), entertainment and club dues (274(a)), gifts above $25 (274(b)) |
| `expensesMissing` | was the second half of `expensesWrong` | Schedule C, lines 28 and 30 |
| `expensesWrong`, `receiptsWrong`, `paymentsWrong` | name money that was never paid or that bounced | "paid or incurred during the taxable year" (162(a)) |
| `healthFormer` | was a sentence in `healthEmployer`. The refusal no longer tells the person to leave the month out, because the law does not say so | "any employer of the taxpayer" (162(l)(2)(B)) |
| `healthEmployer` | names whose employer counts, one day in a month, and the reimbursement arrangement | Form 7206, line 1; "for any month or part of a month" (Instructions for Form 1040) |
| `ownWork` | "little work of your own" instead of "mainly from something other than your own work" | "a material income-producing factor" (401(c)(2)(A)(i)) |
| `relative` | younger than the person and under 24, or disabled. A healthy grown-up brother no longer leads to a refusal | 152(c)(3), which 32(c)(3) uses |

The limit of the SEP is now checked in cents (`SepExcess`), before anything is rounded. Pub. 560 rounds the limit itself to a whole dollar in its example, so a person who pays in exactly the printed limit can be up to 50 cents above the exact
one. We refuse this. It is the cautious reading, and `proofs/AMBIGUITIES.md` lists it.

Still open: a person who does not know what lobbying part their dues contain; the $25 limit for gifts, which has exceptions that the question does not name; an owner who reports on the accrual method and counts open bills rightly, who is refused.
