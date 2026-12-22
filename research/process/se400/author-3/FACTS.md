# Facts, conditions, exceptions and rounding

Self-employment tax of one individual for a taxable year beginning in 2026, without the Additional Medicare Tax. Sources: `s1401.txt`, `s1402.txt`, `s6313.txt`, and the Social Security notice (FR 2025-19763).

## Facts that change the amount

| Fact | Words of the law |
|---|---|
| Net profit of the business | 1402(a): "the gross income derived by an individual from any trade or business carried on by such individual, less the deductions allowed by this subtitle which are attributable to such trade or business" |
| Partnership share | 1402(a): "plus his distributive share (whether or not distributed) of income or loss described in section 702(a)(8)" (taken as part of `netProfit`) |
| Social Security wages of the same year | 1402(b)(1): "minus (ii) the amount of the wages paid to such individual"; "wages" includes 3121(l) remuneration and compensation "subject to the tax imposed by section 3201 or 3211" |
| Rate 12.4% | 1401(a): "a tax equal to 12.4 percent of the amount of the self-employment income" |
| Rate 2.9% | 1401(b)(1): "a tax equal to 2.9 percent of the amount of the self-employment income" |
| Reduction by 7.65% | 1402(a)(12): "a deduction equal to the product of (A) the taxpayer's net earnings from self-employment ... (determined without regard to this paragraph), and (B) one-half of the sum of the rates imposed by subsections (a) and (b) of section 1401 ... (determined without regard to the rate imposed under paragraph (2) of section 1401(b))" |
| Ceiling $184,500 (12.4% only) | Notice: "$184,500 for remuneration paid in 2026 and self-employment income earned in tax years beginning in 2026." 1402(b)(1): "in the case of the tax imposed by section 1401(a), that part ... which is in excess of" |
| Church employee income | 1402(j)(1): "shall not be reduced by any deduction"; (j)(3): paragraph (1) "shall not apply to any amount allowable as a deduction under subsection (a)(12)" |

## Condition for the tax to apply

- "(2) the net earnings from self-employment, if such net earnings for the taxable year are less than $400" are not self-employment income (1402(b)(2)). Exactly $400 is taxed. For church employee income: "“$100” shall be substituted for “$400”", and the two tests "shall be applied separately".
- The income must come from a "trade or business" (1402(c), meaning as in section 162). Whether an activity is one is taken as given.

## Exceptions

Persons and services:
- 1402(b): "(other than a nonresident alien individual, except as provided by an agreement under section 233 of the Social Security Act)". Noncitizen residents of Puerto Rico, the Virgin Islands, Guam or American Samoa "shall not ... be considered to be a nonresident alien individual".
- 1401(c): income is exempt "to the extent that" it "is subject under such agreement exclusively to the laws" of a foreign system.
- 1402(g)(1): religious sect members, "exemption from the tax imposed by this chapter" (application, waiver, findings).
- 1402(c)(1): "functions of a public office", except fee-basis State offices not covered by a section 218 agreement.
- 1402(c)(2): "service by an individual as an employee", except items (A) to (G), which remain a trade or business.
- 1402(c)(3): railroad "employee or employee representative".
- 1402(c)(4)-(6), (e): ministers, religious orders, Christian Science practitioners, only when "an exemption under subsection (e) is effective", or a vow of poverty.

Income taken out of net earnings (1402(a) and (k)):
- (1) "rentals from real estate and from personal property leased with the real estate", except real estate dealers and certain farm arrangements with material participation.
- (2) "dividends ... and interest", except for dealers in stocks or securities.
- (3) "any gain or loss" from capital assets, timber, coal, iron ore, or property that is not inventory or held for sale. 1402(i) reverses this for options and commodities dealers' section 1256 contracts.
- (10) retirement payments to partners, under conditions (A)-(C).
- (13) limited partner's share, "other than guaranteed payments ... for services actually rendered".
- (k) insurance salesman's termination payments, conditions (1)-(4).

Other computation rules:
- (4) net operating loss deduction "shall not be allowed"; (7) personal exemptions and (16) section 199 deduction likewise.
- (5) community income goes to the spouse carrying on the business; (17) qualified joint venture, each spouse's share.
- (6), (9), (11) Puerto Rico, section 931 and section 911(a)(1) exclusions do not apply; (8) clergy rules; (15) Indian fishing rights (section 7873, not provided here).
- Closing text of 1402(a): partner with a different taxable year; optional methods for farm and, "on a regular basis" (1402(h)), other businesses, "at his option"; lower and upper limits in 1402(l).
- 1402(f): partner's year ending at death.

In `Spec.lean`, amounts excluded by (a)(1), (2), (3), (10), (13), (k), the add-back of (4), church income, and the exemptions are separate fields of `Facts`, all defaulting to the ordinary case. The rules on who reports which income ((5), (8), (17), (f), (i), (6)-(9), (11), (15)) are assumed already reflected in `netProfit`.

## Steps where rounding could matter

1. The product in 1402(a)(12) and the resulting net earnings can have fractions of a cent. No rule rounds them; the computation keeps them exact.
2. The $400 test. Exact reading: 43,313 cents gives 39,999.5555 cents, below $400. If net earnings were first rounded to cents, it would be $400.00 and taxed.
3. The ceiling: whole cents, no rounding.
4. The tax. 6313: "a fractional part of a cent shall be disregarded unless it amounts to one-half cent or more, in which case it shall be increased to 1 cent."

## Silences and two-way readings, with the reading chosen

1. **Rounding net earnings.** The law is silent. 6313 speaks only of "the payment of any tax". Chosen: no rounding before the tax.
2. **One rounding or two.** 1401(a) and (b)(1) each impose "a tax", and 1401(c) says "the taxes imposed by this section"; but they are paid together. Chosen: round each tax, then add. Rounding the sum can differ by one cent.
3. **$400 test: which figure.** Chosen: net earnings after the (a)(12) deduction (the paragraph is part of the definition of the term), before the wage ceiling. So wages above the base do not remove the 2.9% tax.
4. **Wages above the base.** "Base minus wages" would be negative. Chosen: zero.
5. **"during such taxable years".** Chosen: the wages of the taxable year in question.
6. **(a)(12) on a loss.** Silent. A deduction cannot be a negative amount. Chosen: none.
7. **(a)(12) above the ceiling.** The text uses the full 15.3% sum even when the 12.4% tax does not reach all income. Chosen: always 7.65%.
8. **(a)(12) and church income.** (j)(3) implies the deduction applies to it too. Chosen: it does, and the $100 test uses the figure after it.
9. **1401(c) and the ceiling.** Unclear whether exempt foreign income is removed before or after the ceiling. Chosen: after, from the income of each tax, since "self-employment income" is already the capped figure.
10. **Optional methods (farm and nonfarm).** Elective. Chosen: not elected.
11. **1402(g).** The exemption is from "the tax imposed by this chapter"; assumed to be in force for the whole year.
12. **Taxable year.** Assumed to begin in 2026 (calendar year). The notice and 1402(b)(1) give no proration for a short year.
13. **"The individual".** The computation is per person; a joint return does not pool income or wages.
14. **Whole-dollar rounding on returns** is not in the sources given and is not applied.
