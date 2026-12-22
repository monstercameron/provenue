# Facts: self-employment tax of one person, 2026

Scope: the Social Security part (26 U.S.C. 1401(a)) and the Medicare part
(1401(b)(1)) on the self-employment income of one individual for a taxable year
that begins in 2026. The Additional Medicare Tax of 1401(b)(2) is not included.

Sources, all in this directory and used as the only sources:

* `s1401.txt`: 26 U.S.C. 1401.
* `s1402.txt`: 26 U.S.C. 1402.
* `s6313.txt`: 26 U.S.C. 6313.
* `fr-2025-19763-ssa-2026.raw.txt`: SSA notice, 90 FR 49047 et seq., Federal Register
  of November 3, 2025 (the file is the Federal Register page set, with the SSA notice
  among other notices). The notice is cited as "FR p. 49050" where the base appears.

Quotations below are copied from those files. Where a quotation is shortened, the
omitted words are marked with "...".

---

## 1. Facts that change the amount

### F1. Social Security rate: 12.4 percent

§1401(a): "In addition to other taxes, there shall be imposed for each taxable year, on
the self-employment income of every individual, a tax equal to 12.4 percent of the
amount of the self-employment income for such taxable year."

In the model: `oasdiRate = 1240` (per 10000).

### F2. Medicare (hospital insurance) rate: 2.9 percent, no base limit

§1401(b)(1): "In addition to the tax imposed by the preceding subsection, there shall be
imposed for each taxable year, on the self-employment income of every individual, a tax
equal to 2.9 percent of the amount of the self-employment income for such taxable year."

No ceiling is stated for this tax in §1401(b)(1). The base in F3 applies only to the
§1401(a) tax (see F4).

In the model: `medicareRate = 290`.

### F3. Contribution and benefit base for 2026: $184,500

§1402(b)(1) refers to "the contribution and benefit base (as determined under section 230
of the Social Security Act) which is effective for the calendar year in which such taxable
year begins". The SSA notice gives the value for 2026. FR p. 49050:

"The OASDI contribution and benefit base is $184,500 for remuneration paid in 2026 and
self-employment income earned in tax years beginning in 2026."

The notice gives the working: the 1994 base of $60,600 times the ratio of the 2024 index
($69,846.57) to the 1992 index produces $184,548.71, which is rounded to the nearest $300
to $184,500 (FR p. 49050, "Computation"). The notice also says: "The OASDI contribution
and benefit base serves as the maximum annual earnings on which OASDI taxes are paid."

In the model: `contributionBase = 18450000` cents.

### F4. Self-employment income is net earnings less the part above the base

§1402(b): "The term 'self-employment income' means the net earnings from
self-employment derived by an individual ... during any taxable year; except that such
term shall not include— (1) in the case of the tax imposed by section 1401(a), that part of
the net earnings from self-employment which is in excess of (i) an amount equal to the
contribution and benefit base ... which is effective for the calendar year in which such
taxable year begins, minus (ii) the amount of the wages paid to such individual during such
taxable years".

So the §1401(a) base is the smaller of (net earnings from self-employment) and
(base minus wages paid), with the second term not below zero (see S4). The §1401(b)(1)
base is the whole self-employment income (F2).

In the model: `oasdiBase`, `ssBaseRoom`.

### F5. Net earnings below $400 are not self-employment income

§1402(b)(2): "the net earnings from self-employment, if such net earnings for the taxable
year are less than $400."

This is a threshold on net earnings from self-employment, which is after the deduction in
F6. A net earnings figure of $400.00 or more is taxed in full. It is not a deduction from
the profit.

In the model: `minimumNetEarnings = 40000` cents, `selfEmploymentIncome`.

### F6. Net earnings from self-employment: net profit less the half-tax deduction

§1402(a), first sentence: "The term 'net earnings from self-employment' means the gross
income derived by an individual from any trade or business carried on by such individual,
less the deductions allowed by this subtitle which are attributable to such trade or
business, plus his distributive share ... of income or loss described in section 702(a)(8)
from any trade or business carried on by a partnership of which he is a member; except
that in computing such gross income and deductions ...".

§1402(a)(12): "in lieu of the deduction provided by section 164(f) (relating to deduction
for one-half of self-employment taxes), there shall be allowed a deduction equal to the
product of— (A) the taxpayer's net earnings from self-employment for the taxable year
(determined without regard to this paragraph), and (B) one-half of the sum of the rates
imposed by subsections (a) and (b) of section 1401 for such year (determined without regard
to the rate imposed under paragraph (2) of section 1401(b))."

Consequence: the rate in (B) is 12.4 + 2.9 = 15.3 percent, and half of it is 7.65 percent.
Base (A) is the net profit, which the input supplies. The deduction is 7.65 percent of the
net profit, and the net earnings from self-employment are the net profit minus that
deduction. This is not circular, because the law fixes the base in (A) as "determined
without regard to this paragraph".

In the model: `halfSeRate = 765` (per 10000), `halfSeDeduction`, `netEarningsFromSe`.

### F7. Net profit is an input

The model takes `netProfit` as its first input. It is the figure in F6 before the (a)(12)
deduction, and it is already after the deductions allowed by the subtitle (for example,
ordinary business expenses). The model does not compute it. The caller must supply it in
cents, and must supply a figure that has already had the exclusions in F8 applied.

### F8. Items the law excludes from net earnings (caller's responsibility)

§1402(a) lists these exclusions, which apply in computing gross income and deductions:

* (1) rentals from real estate and personal property leased with it (unless received in
  the course of a real estate dealer's business);
* (2) dividends on stock, and interest on bonds and similar debts (unless received by a
  dealer in stocks or securities);
* (3) capital gains and losses, timber, coal and iron ore gains under section 631, and
  gains on property not held for sale in the ordinary course;
* (4) the net operating loss deduction under section 172 is not allowed;
* (5) community income (spouse's share) and partnership distributions that are community
  income;
* (6) Puerto Rico residents compute as citizens, without regard to section 933;
* (7) the personal exemption deduction under section 151 is not allowed;
* (8) minister's parsonage rental value, meals and lodging rules (see F13);
* (9) the exclusion under section 931 does not apply;
* (10) certain retirement payments to partners under a written plan;
* (11) the exclusion under section 911(a)(1) does not apply;
* (13) limited partners' distributive shares, except guaranteed payments for services;
* (14) church employee income (see F13);
* (15) Indian fishing rights under section 7873;
* (16) the deduction under section 199 is not allowed;
* (17) qualified joint ventures are taken into account under section 761(f).

The model does not compute any of these. Each one changes the net profit the caller must
supply. The rules in (1) to (3), (4), (7), (9), (11) and (16) are the ones that most often
change the figure. The model takes the result as given.

### F9. What counts as a trade or business (1402(c))

§1402(c): the term "trade or business" "shall have the same meaning as when used in section
162 ... except that such term shall not include— (1) the performance of the functions of a
public office, ... (2) the performance of service by an individual as an employee, other
than ..., (3) the performance of service by an individual as an employee or employee
representative as defined in section 3231; (4) the performance of service by a duly
ordained, commissioned, or licensed minister ...; (5) ... Christian Science practitioner;
or (6) ... during the period for which an exemption under subsection (g) is effective".

The model takes net profit from a trade or business and does not check the occupation.
The caller must supply a profit that comes from a trade or business under §162 and not
from employee service.

### F10. Nonresident aliens (1402(b))

§1402(b) defines self-employment income as derived by "an individual (other than a
nonresident alien individual, except as provided by an agreement under section 233 of the
Social Security Act)".

This is a condition for the tax to apply. The model takes it as a flag (`nonresidentAlien`).

### F11. Foreign social security agreements (1401(c))

§1401(c): "During any period in which there is in effect an agreement entered into pursuant
to section 233 of the Social Security Act with any foreign country, the self-employment
income of an individual shall be exempt from the taxes imposed by this section to the extent
that such self-employment income is subject under such agreement exclusively to the laws
applicable to the social security system of such foreign country."

This is an exception. The model takes a full-exemption flag (`foreignAgreement`). The
partial case ("to the extent") is not modeled: the flag gives all or nothing.

### F12. Religious exemptions and minister rules

§1402(e)(1): an exemption for a duly ordained, commissioned or licensed minister or a
member of a religious order, or a Christian Science practitioner, "upon filing an
application ... together with a statement that either he is conscientiously opposed to, or
because of religious principles he is opposed to, the acceptance..." of public insurance
benefits. §1402(e)(4): the exemption "shall be effective for the first taxable year for
which he has net earnings from self-employment ... of $400 or more ... and for all
succeeding taxable years. An exemption received pursuant to this subsection shall be
irrevocable."

§1402(g)(1): an exemption for a member of a recognized religious sect whose tenets make it
conscientiously opposed to public insurance benefits, on the conditions there stated,
including a waiver of benefits under titles II and XVIII of the Social Security Act.

The model takes two flags: `minister` (for 1402(e)) and `religiousSect` (for 1402(g)).
Each is an all-or-nothing exemption. The model does not check whether the application was
filed, whether the waiver was made, or when the exemption took effect.

### F13. Church employee income (1402(j)) — not modeled

§1402(j)(1): "church employee income shall not be reduced by any deduction", and (j)(2)
applies the $400 test separately for church employee income with "$100" in its place. The
model does not model church employee income. The caller must supply only other
self-employment profit. If the person has church employee income, this file does not
apply.

### F14. Optional method for low earnings (1402(a) tail and (l)) — not modeled

The last paragraphs of §1402(a) allow an option to deem net earnings to be a percentage
of gross income, or to be the "lower limit", for a trade or business that meets the
conditions there stated. §1402(l): "The lower limit for any taxable year is the sum of the
amounts required under section 213(d) of the Social Security Act for a quarter of coverage
in effect with respect to each calendar quarter ending with or within such taxable year."
"The upper limit ... is the amount equal to 150 percent of the lower limit."

The FR notice gives the 2026 quarter-of-coverage amount as $1,890 (its "Quarter of Coverage
Amount" section). That
would make the lower limit $7,560 and the upper limit $11,340. This is an election. It is
not in the signature of the model, so the model computes the regular method only. See S6.

### F15. Wages that reduce the base

§1402(b)(1) counts "the amount of the wages paid to such individual during such taxable
years". The tail of §1402(b) says: "For purposes of paragraph (1), the term 'wages' ...
(B) includes compensation which is subject to the tax imposed by section 3201 or 3211."

The model takes `ssWages` as the wages of the same year that count against the base. The
caller must supply the sum of those wages, in cents. The model does not check which
payments count. See S5.

### F16. Additional Medicare Tax: not included

§1401(b)(2)(A) imposes a further 0.9 percent "on every taxpayer ... for each taxable year
beginning after December 31, 2012" on self-employment income "in excess of" $200,000 for a
single taxpayer (other thresholds for joint and separate returns). §1401(b)(2)(B) reduces
that threshold by wages taken into account under §3121(b)(2). The task excludes this tax.
The model therefore does not give the correct total for a person whose self-employment
income is above the threshold for the Additional Medicare Tax. This is stated as a
limit of the model, not a reading.

### F17. Year and rates

§1401(a) and (b)(1) say "for each taxable year". The archived text gives one rate for
each part, with no change by year. The 2026 base is the one in F3, which is effective for
the calendar year in which the taxable year begins. The model assumes a taxable year that
is the calendar year 2026.

---

## 2. Conditions for the tax to apply

The tax in the model is zero unless all of the following hold:

1. The person has self-employment income: net earnings from self-employment, which is net
   profit (F7) less the deduction in F6, are at least $400 (F5). Otherwise the self-employment
   income is zero, and so is each part of the tax.
2. The income is from a trade or business (F9).
3. The person is not a nonresident alien, except under a §233 agreement (F10).
4. No §1401(c) foreign agreement covers all of the income (F11).
5. No §1402(e) or §1402(g) exemption is in effect (F12).

Conditions 2, 4 and 5 are inputs of the caller. Condition 1 is computed. The model does
not check condition 2 or the content of condition 4 or 5.

For the §1401(a) part only, the base in F3 limits the amount. The Medicare part is not
limited (F2).

---

## 3. Rounding: each step where rounding could matter

R1. The §1402(a)(12) deduction: 7.65 percent of the net profit. The product is not a whole
cent in general. The model rounds it to the cent (S2).

R2. The §1401(a) part: 12.4 percent of the §1401(a) base. The product is not a whole
cent in general. The model rounds it to the cent under §6313 (S1).

R3. The §1401(b)(1) part: 2.9 percent of the self-employment income. The product is not a
whole cent in general. The model rounds it to the cent under §6313 (S1).

R4. The $400 threshold of F5 is on the whole-cent net earnings after R1, so no fractional
cent is compared with it.

R5. The base room in F4 is whole cents, so it needs no rounding.

§6313, the rule for rounding, quoted in full: "In the payment of any tax imposed by this
title, a fractional part of a cent shall be disregarded unless it amounts to one-half cent
or more, in which case it shall be increased to 1 cent."

In the model this is `roundHalfUp`: a fractional cent of one-half or more is increased, and
a smaller one is dropped. Since the operands are never negative, this is round-half-up.

---

## 4. Places where the law is silent or allows two readings, and the reading chosen

### S1. Round each part, or round the total?

§6313 applies "in the payment of any tax imposed by this title". The law imposes the
§1401(a) tax and the §1401(b)(1) tax as two taxes ("In addition to the tax imposed by the
preceding subsection ..."). The law does not say whether the rounding is applied to each
tax or to their sum.

Reading chosen: each part is rounded to the cent, and the two whole-cent parts are added.
Reason: §6313 speaks of "any tax", and §1401 imposes each part as a separate tax.

Alternative: round the exact total once. The results differ in example 3 (see EXAMPLES.md):
6140 cents with the chosen reading, and 6139 cents with the total rounded.

### S2. Rounding the §1402(a)(12) deduction

§6313 is a rule for payments of tax. The deduction is not a payment. The law does not say
how a fractional cent in the deduction is treated.

Reading chosen: round half up to a whole cent, the same rule as §6313. Reason: the model
has whole cents, and the rule is the only one the law gives for fractional cents.

Alternatives: truncation, or keeping a finer unit. With truncation, the deduction at the
boundary values is the same (3313 cents at both 43312 and 43313), so the boundary values
do not change. Other values can differ by a cent.

### S3. Is the $400 test made on net earnings after the deduction?

§1402(b)(2) says "the net earnings from self-employment, if such net earnings for the
taxable year are less than $400". §1402(a) defines net earnings from self-employment to
include the deduction in (a)(12), because (a)(12) is part of §1402(a).

Reading chosen: the $400 test uses net earnings after the (a)(12) deduction.

Alternative: test the net profit before the deduction. Under that reading the smallest
taxed profit would be 40000 cents, not 43313 cents. The answer to the task would change.
The reading chosen follows the words "net earnings from self-employment" as defined in
§1402(a).

### S4. Wages above the base

§1402(b)(1) gives a room of "the contribution and benefit base ... minus ... the amount of
the wages paid". If wages are above the base, that room is negative. The law does not say
what follows, and a negative amount of self-employment income would make no sense.

Reading chosen: the room is never below zero. Where wages are at or above $184,500, the
§1401(a) part is zero and the §1401(b)(1) part is still due. See example 5, where the room
binds.

### S5. Which wages count

The input `ssWages` is described in the task as wages of the same year that are already
subject to Social Security. §1402(b)(1) says "wages paid". The definition in the tail of
§1402(b) also brings in section 3201 and 3211 compensation, which the task's input does not
include.

Reading chosen: the caller supplies the sum of those wages, as the task describes them. The
model does not check them against sections 3121, 3201 or 3211.

### S6. The optional method (1402(a) tail and (l))

The optional method is an election with conditions (F14). The model has no input for an
election.

Reading chosen: the model computes the regular method only. If the person elects the
method, the model's result is not the law's result for that person. This is a stated
limit, not a reading of a silence.

### S7. Negative and zero profit

The task says the net profit is 0 or more. The model returns zero for any net profit whose
net earnings are below $400, which includes zero and losses, because the $400 test is
applied to the deduction-adjusted figure.

### S8. Ministers, religious sects and nonresident aliens

The law's exemptions depend on facts (applications, waivers, citizenship, residence) that
the two inputs do not carry. The reading chosen is that the person is in none of them. The
model passes four Boolean flags for these conditions, and the public function sets them all
to false. See F10 and F12.

---

## 5. Checks

* The archived files were read as text. The §1401 and §6313 text is complete. For §1402,
  the text in the file contains the subsections used here (a), (b), (c), (e), (g), (j), (l).
  The file has no subsection (k) relevant to this model; it is codified but about insurance
  salesmen's termination payments, and is not a condition of the tax on the model's inputs.
* The rates (12.4 and 2.9 percent) and the (a)(12) deduction (one-half of 15.3 percent) are
  as stated in the files.
* The base for 2026 ($184,500) is as stated in the SSA notice. The notice's own working is
  reproduced in F3.
* Nothing was used from outside the four files in this directory.
