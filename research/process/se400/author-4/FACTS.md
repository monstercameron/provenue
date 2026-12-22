# Facts, conditions, exceptions, rounding and doubtful points

Self-employment tax of one person for a taxable year beginning in 2026, without the Additional
Medicare Tax. Sources: `s1401.txt`, `s1402.txt`, `s6313.txt` and
`fr-2025-19763-ssa-2026.raw.txt` ("the notice"). Nothing else was used. Quotes are verbatim, except
that line breaks in the notice are joined and [...] marks words left out.

## 1. The calculation in short

1. Net earnings = net profit − 7.65 % of net profit, that is 92.35 % of net profit, exactly.
2. If net earnings are less than $400.00 there is no tax.
3. Social Security part = 12.4 % of the smaller of net earnings and ($184,500 − wages, not below 0).
4. Medicare part = 2.9 % of all net earnings.
5. The tax is the sum, rounded once to the cent; half a cent goes up.

## 2. Facts that change the amount

| # | Fact | Words of the law | In `Spec.lean` |
|---|---|---|---|
| F1 | Net profit of the business | 1402(a): "the gross income derived by an individual from any trade or business carried on by such individual, less the deductions allowed by this subtitle which are attributable to such trade or business" | input `netProfit` |
| F2 | Social Security rate, 12.4 % | 1401(a): "a tax equal to 12.4 percent of the amount of the self-employment income for such taxable year" | `oasdiRate` |
| F3 | Medicare rate, 2.9 % | 1401(b)(1): "a tax equal to 2.9 percent of the amount of the self-employment income for such taxable year" | `hospitalRate` |
| F4 | A deduction for the tax itself, taken from net profit | 1402(a)(12): "in lieu of the deduction provided by section 164(f) (relating to deduction for one-half of self-employment taxes), there shall be allowed a deduction equal to the product of— (A) the taxpayer’s net earnings from self-employment for the taxable year (determined without regard to this paragraph), and (B) one-half of the sum of the rates imposed by subsections (a) and (b) of section 1401 for such year (determined without regard to the rate imposed under paragraph (2) of section 1401(b))" | `halfSumOfRates`, `deductionForTax` |
| F5 | Contribution base, $184,500 | Notice: "The OASDI contribution and benefit base is $184,500 for remuneration paid in 2026 and self-employment income earned in tax years beginning in 2026." | `contributionBase` |
| F6 | Wages of the same year | 1402(b)(1): "minus (ii) the amount of the wages paid to such individual during such taxable years" | input `ssWages` |
| F7 | The minimum, $400 | 1402(b)(2): "the net earnings from self-employment, if such net earnings for the taxable year are less than $400" | `minimumNetEarnings` |
| F8 | The year | 1402(b)(1): the base "which is effective for the calendar year in which such taxable year begins" | fixed: begins in 2026 |

Half of the sum of the rates is (12.4 + 2.9) / 2 = 7.65 %. The 0.9 % rate does not enter it. The
deduction uses the *rates*, not the tax really owed, so it stays 7.65 % when the base or the wages
reduce the Social Security part.

The notes to 1401 give a lower rate (10.40 %) for a "payroll tax holiday period", which "means
calendar years 2011 and 2012". It has no effect in 2026.

## 3. Conditions for the tax to apply

- C1. A person: 1401(a) and (b)(1) tax "the self-employment income of every individual". The tax is
  computed for each person, not for a couple.
- C2. A trade or business: 1402(c): "shall have the same meaning as when used in section 162
  (relating to trade or business expenses), except that such term shall not include—" the cases in E6.
- C3. Net earnings of $400 or more (F7). It is all or nothing: at $400 the tax is due on the whole
  amount, not on the part above $400.
- C4. For the Social Security part only: something must be left of the base after wages (F5, F6).

## 4. Exceptions

### On the amounts (conditions in the function)

- E1. Under $400: 1402(b): "such term shall not include— [...] (2) the net earnings from
  self-employment, if such net earnings for the taxable year are less than $400." It removes both
  taxes. `underMinimum`.
- E2. Over the base: 1402(b)(1): "in the case of the tax imposed by section 1401(a), that part of the
  net earnings from self-employment which is in excess of (i) [the base] minus (ii) the amount of the
  wages". It is limited to the tax of 1401(a); the Medicare part has no ceiling. `partOverBase`.

### On the person (`Circumstances`; the asked function assumes that none applies)

- E3. Nonresident alien: 1402(b): "(other than a nonresident alien individual, except as provided by
  an agreement under section 233 of the Social Security Act)". Not in this group: "An individual who
  is not a citizen of the United States but who is a resident of the Commonwealth of Puerto Rico, the
  Virgin Islands, Guam, or American Samoa".
- E4. Foreign social security: 1401(c): "exempt from the taxes imposed by this section to the extent
  that such self-employment income is subject under such agreement exclusively to the laws applicable
  to the social security system of such foreign country".
- E5. Religious exemptions, both only on application:
  - 1402(e)(1), ministers, members of religious orders, Christian Science practitioners: "shall
    receive an exemption from the tax imposed by this chapter with respect to services performed by him
    as such minister, member, or practitioner". The notes contain a law of Oct. 20, 2026 (Pub. L.
    119–125, § 2) that allows this exemption to be revoked, but only for a "taxable year beginning
    after December 31, 2028", so not for 2026.
  - 1402(g)(1): "an exemption from the tax imposed by this chapter if he is a member of a recognized
    religious sect or division thereof and is an adherent of established tenets or teachings".
- E6. Not a trade or business: 1402(c)(1) "the performance of the functions of a public office";
  (2) "the performance of service by an individual as an employee"; (3) railroad employees and
  representatives "as defined in section 3231"; (4) ministers and (5) Christian Science
  practitioners, but these two "shall not apply [...] unless an exemption under subsection (e) is
  effective"; except that (4) does apply to a member of an order "who has taken a vow of poverty";
  (6) service while an exemption under (g) is effective. (1) and (2) have long lists of exceptions
  that put some work back into the tax.

### On what belongs in the net profit (settled before the input is given)

1402(a) changes gross income and deductions. `netProfit` must already follow these rules:

- (1) "there shall be excluded rentals from real estate", unless a real estate dealer, or a landowner
  with material participation in farming; (2) "dividends on any share of stock, and interest on any
  bond", unless a dealer; (3) gain or loss from capital assets, certain timber, coal and iron ore, and
  property that is not stock in trade (but see (i) for options and commodities dealers).
- (4) "the deduction for net operating losses provided in section 172 shall not be allowed";
  (7) nor "the deduction for personal exemptions"; (16) nor "the deduction provided by section 199".
- (5) community income goes to the spouse who carries on the business; (17) in a qualified joint
  venture "each spouse’s share" counts for that spouse.
- (6), (9), (11) the exclusions of sections 933, 931 and 911(a)(1) do not apply; (8) special rules for
  ministers; (15) fishing rights of Indian tribes.
- Partners: "plus his distributive share (whether or not distributed) of income or loss"; (10) some
  retirement payments and (13) a limited partner's share are excluded; (f) year of death.
- (k) certain payments to former insurance salesmen are not included.
- All businesses of the person count together: "from any trade or business carried on by such
  individual". With several businesses, `netProfit` is their sum, losses included.

### Special calculations left out of the function

- S1. Church employee income (1402(j)): "shall not be reduced by any deduction" other than that of
  (a)(12), and "“$100” shall be substituted for “$400”". This is pay for service, not profit of a
  business, so the two inputs cannot carry it. If a person has both, the $400 test is applied
  separately to the other earnings.
- S2. Optional methods (1402(a), closing sentences): net earnings "may, at his option, be deemed to
  be 66⅔ percent of such gross income" or "the lower limit". They need the gross income, the kind of
  business (farm or not) and earlier years. For a calendar year 2026 the lower limit is
  4 × $1,890 = $7,560 (1402(l)(1); notice: "the quarter of coverage amount is $1,890 for 2026") and
  the upper limit is 150 % of it, $11,340. The function assumes that the option is **not** used. A
  person who uses it can owe tax on a profit below the minimum in `EXAMPLES.md`.
- S3. The Additional Medicare Tax, 1401(b)(2), by the terms of the task.

## 5. Every step where rounding could matter

The only rounding rule in the sources is 6313: "In the payment of any tax imposed by this title, a
fractional part of a cent shall be disregarded unless it amounts to one-half cent or more, in which
case it shall be increased to 1 cent."

| Step | Exact unit | Rounded? | Could it change the result? |
|---|---|---|---|
| Net profit to whole dollars | – | No, the law here has no such rule | Yes |
| Rate 7.65 % | exact | No | – |
| Deduction, net earnings | 1/2000 cent | No (R1) | Yes, also *whether* there is a tax: at $433.13 |
| $400 test | 1/2000 cent | No, exact comparison | Yes, same case |
| Base less wages | cent | Not needed | – |
| 12.4 % and 2.9 % | 1/2000000 cent | No | Yes, one cent (R4) |
| Sum of the two taxes | 1/2000000 cent | **Yes, once, half up** | – |

The base itself is already rounded in the notice ("We round this amount to $184,500").

## 6. Where the law is silent or allows two readings

- **R1. Are net earnings rounded to the cent before the $400 test?** Silent. 6313 speaks only of
  "the payment of any tax", and net earnings are not a payment. *Chosen: no rounding.* A profit of
  $433.13 gives $399.995555..., which is "less than $400": no tax. Rounded first it would be $400.00
  and the tax would be $61.20.
- **R2. Is the $400 test made before or after the 7.65 % deduction?** (b)(2) says "net earnings from
  self-employment", the term that (a) defines, and paragraph (12) is part of that definition. Where
  Congress wanted the figure before the deduction it said so: "(determined without regard to this
  paragraph)". *Chosen: after.* Before the deduction, the tax would start at a profit of $400.00.
- **R3. Wages above the base.** The law writes a plain subtraction and does not say what happens below
  zero. "That part of the net earnings" cannot be more than all of them. *Chosen: the rest of the base
  is 0*, so the Social Security part is 0 and never negative.
- **R4. One rounding or two?** 1401(a) and (b)(1) each impose "a tax", and 1401(c) says "the taxes
  imposed by this section", which allows rounding each one. But 1402(e) and (g) say "the tax imposed
  by this chapter", and 6313 works "in the payment", where one amount is paid. *Chosen: add exactly,
  then round once.* The other reading differs by at most one cent, up or down. A profit of $433.25
  gives $49.6131905 + $11.603084875 = $61.216275375, so $61.22 with one rounding and
  $49.61 + $11.60 = $61.21 with two. **This is the most open of the readings.**
- **R5. Is the $400 test made on all net earnings or on what is left under the base?** (b)(2) says "the
  net earnings from self-employment", without the limit of (b)(1). *Chosen: all net earnings.* So a
  person with little or no base left still owes the Medicare part.
- **R6. (b)(1) and (b)(2) are joined by "or".** Taken as a list in which each exclusion works by
  itself, not as a choice between them.
- **R7. Which wages count?** 1402(d) refers to chapter 21, which is not in this directory; (b) adds
  service under section 3121(l) agreements and compensation "subject to the tax imposed by section 3201
  or 3211". *Chosen: `ssWages` is taken as given*, as the total of all such wages.
- **R8. "during such taxable years"** is plural although one year is meant. *Read as "during such
  taxable year".* For a year that is not the calendar year, the base is that of 2026 if the year
  begins in 2026, but wages count when paid within the taxable year.
- **R9. A loss.** 1402 does not speak of negative net earnings. They are "less than $400": no tax.
  The task excludes this input; the function gives 0.
- **R10. Partial exemptions.** 1401(c) works "to the extent", and 1402(e) only for certain services.
  *Simplified*: each condition in `Circumstances` covers all of the business income or none. A mixed
  case is not modelled.
- **R11. The amount paid.** 6313 is read as fixing the tax itself, although it speaks of its payment.
  Credits and estimated payments are not considered.
