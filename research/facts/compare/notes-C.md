# Repair C: federal withholding, payroll, income, business and penalty rules, and the combined rules

The blind lists had 261 open points for these files: 188 missing facts, 55 facts that stood only in a description, and 18 wrong amounts. `answers-C.json` says for each what was done:

| | Condition | Input | Formula | Not repaired |
|---|---:|---:|---:|---:|
| Missing facts (188) | 143 | 44 | 0 | 1 |
| Facts only in a description (55) | 45 | 8 | 1 | 1 |
| Wrong amounts (18) | 0 | 14 | 4 | 0 |

"Input" includes places where only the question of an existing input was made exact, because the rule already calculated correctly with the right number. The remaining rows of the file are the findings
of the theorem checks 1 to 6, of review 008, and of our own search. We found no lead that was mistaken.

## The 18 wrong amounts

| Rule | Case | Before | Now | Passage |
|---|---|---:|---:|---|
| `FederalIncomeTaxWithheld` | Employee claims exemption on Form W-4; $1,000 a week | $78.08 | $0 | IRC 3402(n); Pub. 15-T |
| `PaycheckTaxesWithheld` | The same with $2,000 every two weeks, all taxes | $309.15 | $153.00 | IRC 3402(n); Pub. 15-T |
| `NetPay` | The same employee | $1,690.85 | $1,847.00 | IRC 3402(n) |
| `FederalIncomeTaxWithheldWholeDollars` | $100 a week with extra withholding of $0.75, and no other tax | $0.75 | $1.00 | Pub. 15-T, Rounding, line 4b |
| `SelfEmploymentSocialSecurity`, `SelfEmploymentMedicare` | Net earnings of $100 | $12.40 and $2.90 | $0 | IRC 1402(b)(2) |
| `Section179Allowed` | A sport utility vehicle of $50,000 | $50,000 | $32,000 | IRC 179(b)(5) |
| `StandardDeduction` | Separate return, the other spouse itemizes | $16,100 | $0 | IRC 63(c)(6)(A) |
| `OwnerTaxableIncome` | The same person with $50,000 | $33,900 | $50,000 | IRC 63(c)(6)(A) |
| `AcaIsLargeEmployer` | More than 50 only because of seasonal workers, 120 days or less | yes | no | IRC 4980H(c)(2)(B) |
| `QualifiedBusinessIncome` | A loss of $1,000 | $0 | -$1,000 | IRC 199A(c)(2) |
| `BuiltInGainCarriedForward` | The gain left from the start is lower than taxable income | $3,000 | $0 | 26 CFR 1.1374-2(c) |
| `MisclassifiedWorkerTax` | $10,000 of pay, no Form 1099, but with reasonable cause | $1,371 | $1,068 | IRC 3509(b)(1) |
| `FarmWagesTaxable` | The farmer's own child under 18 | yes | no | IRC 3121(b)(3)(A) |
| `OwnerEstimatedTaxRequired` | No tax at all last year | $4,500 | $0 | IRC 6654(e)(2) |
| `InformationReturnPenalty` | One return filed on time, its error corrected by August 1 | $130 | $0 | IRC 6721(c) |
| `FederalCorporateTaxAfterFlorida` | Income of $100,000, Florida tax deducted only next year | $20,422.50 | $21,000 | IRC 164(a) |
| `CorporateIncomeTaxesCombined` | The same corporation | $23,172.50 | $23,750 | IRC 164(a) |

## Other amounts that changed

- `LatePaymentPenalty` on the lower correct tax when the return showed too much (IRC 6651(c)(2)): $50 becomes $40 in the example of the rule.
- `QbiDeductionBelowThreshold` is gone. It gave $40,000 on $200,000 of business income with $300,000 of taxable income and no wages. `QbiDeduction` gives $400.
- `QbiDeduction` and `QbiThreshold` ask for the year. The example of the phase-in gives $9,566.67 for 2026 and $10,000 for 2027.
- `StockRepurchaseExcise` tests the limit of $1,000,000 itself: $10,000 becomes $0 for a buyback of exactly $1,000,000.
- `AdditionalMedicareLiability` leaves out net earnings under $400: $300,000 of wages and $399.99 of net earnings give $900.00 and not $903.60. It also counts railroad pay.

## A limit in a description that the rule could test

After `QbiDeductionBelowThreshold` we read all descriptions of these files again. `StockRepurchaseExcise`, `FederalCorporateTaxAfterFlorida` and `CorporateIncomeTaxesCombined` had such a limit and now test it or ask
for it. These cannot be tested with the inputs of the rule and are conditions: the FUTA tests of $1,500 and 20 weeks, the reporting floor of backup withholding, the underpayment of more than $100,000 for the higher
interest rate, 50 employees for the health coverage payments, and the income test of the corporate minimum tax. No rule here rounds an amount for one item and multiplies it afterwards.

## The restatements in `proofs/Agreement`

Main had them when this branch was merged, so those of the changed rules were written again from the passages. The person who wrote them had also repaired the rules: they show that a rule says what we meant, not that we read
the law correctly. `SelfEmploymentTax` agrees with the specification of author 2 of `research/process/se400`. The five kinds of persons and incomes that this author knew and we did not are now conditions, and
railroad pay is part of the second input. Somebody else should check that each condition covers the author's exception, because the mark "independently specified" rests on it.

`tools/choicecheck.py` now accepts a narrower label: a plan may give its "Married filing jointly" to "Married filing jointly or surviving spouse", but not the other way round. The business plan offers no answer for a
surviving spouse.

## Open

- **2027.** Only `QbiDeduction`, `QbiThreshold` and the health coverage payments have an input for the year. The Social Security base, the withholding tables, the income tax tables, the standard deduction, section 179, the alternative
  minimum tax, the excess business loss and the dollar penalties still hold for one year and say so in a condition.
- `ExcessBusinessLoss`: the part that is not usable is not followed into the next year.
- `BuiltInGainCarriedForward`: one total, without the character of each item.
- The plans do not ask for facts that only a new input holds: property and participation for the business income deduction, tips, an exempt employee, contributions before tax, a spouse who itemizes, age and blindness, a
  sport utility vehicle. They hand on 0, which means "no".
- `ScheduleSeSocialSecurity` and `ScheduleSeMedicare` still tax net earnings under $400 when somebody calls them alone (`proofs/Agreement/Open.lean`).
- Automatic relief from penalties: whether it covers Forms 1065 and 1120-S is not settled by the archive, so `LatePassThroughReturn` has no such condition. The sentence in the demo about a late deposit was not changed.
- Review 008 asked for a check that fails when a constant of one year is used by a rule without a year. Not built.
