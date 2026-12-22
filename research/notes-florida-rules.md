# Notes on the Florida rules added on 2026-12-22

Written while implementing `proofs/TaxKernel/Florida/SalesMore.lean` (28 rules), `Utilities.lean` (7) and `Filing.lean` (24). This is a research project, not tax advice. "Record" means an entry in
`research/florida.json`. "Proved" means proved about the rule in Lean, relative to the reading of the law given here; it does not mean that a court or the Department of Revenue would agree.

## Where a record disagrees with, or omits something from, the archived law

| Record | What the record says | What the archive says | What the rule does |
|---|---|---|---|
| fl-corporate-estimated-tax | 12% interest "applied as written" in s. 220.34(2)(a) | Form F-2220, line 13, uses the floating rate; s. 220.807 has a floating rate "applicable to this chapter" | `FloridaEstimatedTaxInterest` follows s. 220.34; `FloridaInterest` gives the other reading. On $10,000 short for 335 days in 2026 they differ by $91.78 |
| fl-dor-interest | factors have "nine decimal places" | the printed factors are rounded, not cut off (11% / 365 = 0.0003013698..., printed 0.000301370) | derives each factor; nine different printed factors agree |
| fl-dor-interest, fl-reemployment-late-penalty | one factor table for all taxes | s. 443.141(1)(a) caps reemployment interest at 1% a month. At 12% (2025) a 31-day month costs 1.0192% | no separate rule: at 11% the cap never binds. For 2025 the factor can overcharge |
| fl-sales-electricity | the $5,000 surtax limit applies (Rule 12A-15.004) | s. 212.054(2)(b)2. says "the entire amount" of a utility charge bears surtax, in a passage about bills that straddle a rate change | the reading is an input; the gap is $17.00 on the official $6,700 bill in Miami-Dade |
| fl-communications-services-tax-state | cites TIP 26B06-01 | the archived file is the revised bulletin 26B06-01R | uses the archived revision |
| fl-gross-receipts-tax-gas-index | gas index only | the same bulletins publish index prices for electricity (s. 203.01(1)(d)); there is no record for them | not covered |
| fl-property-nonhomestead-cap | 5% from the 2027 roll | the statute still says 10%; the 5% comes from the constitutional amendment | the roll year is an input. Certified vote totals were not archived |

## Conflicts and defects in official sources

- **Gross receipts and stamp tax penalties.** The penalty "may not be less than $10 or exceed a total of 50 percent" (s. 203.01(2)(a); s. 201.17(2)(b) is similar). For tax below $19.99 both limits cannot
  hold. The rule lets the $10 minimum win (theorem `lateLeast_conflict`).
- **Rule 12C-2.005** still has examples with interest at 1% a month, although the floating rate applies.
- **GT-300015** still describes the 2% tax on commercial rent, which has been repealed.
- **2027 fuel tax bulletin.** The heading of Exhibit B says 2026.
- **No rounding rule** was found for property tax levies, for instalments under s. 197.222, or for interest within one rate period. The rules round each product to the nearest cent, halves up, and theorems
  bound the effect for levies (`levy_split`) and for interest (`interest_split`).

## Expected properties that turned out false

| Expectation | Counterexample | Theorem |
|---|---|---|
| Paying property tax in instalments saves the most, since discounts reach 6% | for an unchanged tax of $4,000 the plan costs $3,865.00 and one payment in November $3,840.00. The plan wins only if the tax falls by more than a quarter | `plan_vs_november` |
| Owing more tax never lowers the penalty | corporate return six months late: $300.00 with no tax due, $0.50 with $1.00 due | `corpLate_not_monotone` |
| If market value falls, assessed value falls | market value $1,000,000 to $900,000, assessed value $500,000 to $550,000 | `nonHomestead_recapture` |
| A penalty capped at 50% is at most half the tax | $5 of late tax bears $10.00 | `lateLeast_conflict` |
| Rounding cash totals and rounding change are the same | total $10.53, paid with $10.56: $10.55 or $10.51 kept | `cashChange_pennies` |
| The ways of rounding communications taxes agree | at $0.31 three methods give 2, 3 and 3 cents | `communications_methods` |
| More value never makes a large jump in tax | leasehold intangible tax starts at $60.00 once the value reaches $119,990 | `leaseholdTax_cliff` |
| Two half-mill levies equal one mill | on $150: 16 cents and 15 cents | `levy_split` |
| The $18,000 boat limit starts at $300,000 | with a 1% surtax it starts at $299,166.59 | `boatTax_binds` |

## Points of interpretation

- **30 days after the notice** (property tax discount) counts the day of sending as the first day, because the two examples in Rule 12D-13.002(4) do. The calendar is for a February of 28 days.
- **Instalments of corporate estimated tax** are cut so that the four add up to the estimate exactly. The law only says "equal". The rule covers four instalments; a later start has fewer.
- **Underpayment** uses the 90% test only. The exception based on last year's facts is not modelled.
- **Estimated tax charges** divide by 365 days. The statute does not say whether a leap year has 366.
- **Annual report late charge.** Not charged to nonprofit corporations, which do not pay the supplemental fee it depends on. The official price list agrees.
- **Assessment cap.** The rule applies while ownership and control have not changed and there was no qualifying improvement. After those events use market value. School levies always use market value.
- **Exemption for business equipment.** An exemption not claimed on the return is waived for the year (ch. 196). The rule assumes a claimed exemption.
- **Boat repairs and the surtax**, and the **use tax credit against surtax**, could not be confirmed in the archive. The rules follow the records.
- **Car-sharing surcharge.** The text does not say clearly whether the 30-day limit of s. 212.0606(2) carries over to car-sharing members under subsection (4).

## Not modelled

- Late start of corporate estimates, the prior-year exception, and the special rule for short tax years.
- The $100 threshold for the property tax instalment plan, and refunds when this year's tax is below half of last year's.
- The wage base of a leased worker who changes reporting method or company during a year (open question in the record).
- Costs after a tax certificate is sold; advertising and collector's fees.
- The 5.1% ceiling on local communications tax rates: the local rate is an input.
- Every record marked `"kernel": "no"`.

## Official worked examples

The records hold 33. Two belong to records with `"kernel": "no"` (loss carryover, oil severance). One, on mortgages (Rule 12B-4.053(23)(b)), only shows how to find the taxable amount, which is an input
of the mortgage rule. The other 30 are theorems. Two of them concern Miami-Dade and are proved in
`MiamiDade/Local.lean`. The rest are proved in `SalesMore.lean` and in `Filing.lean` (`florida_official_examples`, `interest_official`, `discount_official`), together with two more interest examples from
TIP 26ADM-02. No example disagreed with a rule.

Published tables also reproduced: 54 divisors for tax-included prices, 100 lease factors (an annuity at 4.75%), nine interest factors, and seven annual report totals.

## Two rules for one thing

`FloridaPropertyLevy` (`Filing.lean`) and `PropertyLevy` (`MiamiDade/Property.lean`) compute the same formula. They were written at the same time by different authors. They differ only in the largest millage
accepted (100 and 30 mills).
