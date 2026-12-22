# 2026 self-employment tax

The sources are the four supplied local texts. Section citations below refer to
[s1401.txt](s1401.txt), [s1402.txt](s1402.txt), and [s6313.txt](s6313.txt).
The Social Security Administration notice is
[FR 2025-19763](fr-2025-19763-ssa-2026.raw.txt). Quoted PDF line wraps are joined.

## What the two inputs establish

The two-input function calculates §1401(a) and §1401(b)(1) for an individual
covered by the US rules, for a tax year beginning in 2026. The individual has
one qualifying business, uses actual earnings, and has no separate church
employee income or applicable exemption. Profit is the annual result of the
§1402(a) income and deduction classifications before paragraph (12).
Wages are the annual amount already counted against the individual's Social
Security base. The same two amounts can occur for people with different
coverage, elections, or kinds of earnings. For example, identical profit and
wages can yield zero if an agreement assigns the entire income exclusively to
a foreign system. The classified calculation accepts these additional facts
through annual earnings, a coverage condition, and foreign-only amounts.
The eligibility and classification rules below say what those inputs mean.

## Amount and order of operations

| Source | Words of the law or notice | Effect |
| --- | --- | --- |
| §1401(a) | “for each taxable year, on the self-employment income of every individual, a tax equal to 12.4 percent” | Multiply the Social Security base by 124/1000. |
| §1401(b)(1) | “In addition to the tax imposed by the preceding subsection” and “a tax equal to 2.9 percent” | Multiply the Medicare base by 29/1000. |
| §1401(b)(2)(A)–(B) | “a tax equal to 0.9 percent of the self-employment income” “which is in excess of” the applicable threshold, reduced “(but not below zero)” by the specified wages | The task excludes this additional tax and its filing-status and wage calculations. |
| §1402(a), opening | “gross income derived by an individual from any trade or business carried on by such individual, less the deductions allowed by this subtitle which are attributable to such trade or business, plus his distributive share (whether or not distributed) of income or loss described in section 702(a)(8)” | Establish annual earnings before paragraph (12) with the adjustments below. The test concerns the individual's annual earnings. A business is tested on its own here because it is the only one. |
| §1402(a)(12) | “in lieu of the deduction provided by section 164(f)” and “the taxpayer’s net earnings from self-employment for the taxable year (determined without regard to this paragraph)” multiplied by “one-half of the sum of the rates” “(determined without regard to the rate imposed under paragraph (2) of section 1401(b))” | Deduct 7.65% of the pre-deduction amount. Net earnings are 92.35% or 1847/2000 of that amount. A wage-limited Social Security tax does not shrink this deduction. Partition church and other earnings before calculating the proportional deduction. |
| §1402(b), opening | “net earnings from self-employment derived by an individual (other than a nonresident alien individual, except as provided by an agreement under section 233 of the Social Security Act) during any taxable year” | Start with the eligible individual's net earnings. Determine agreement coverage before using the individual condition. |
| §1402(b), final paragraph | “An individual who is not a citizen of the United States but who is a resident of the Commonwealth of Puerto Rico, the Virgin Islands, Guam, or American Samoa shall not, for purposes of this chapter be considered to be a nonresident alien individual.” | These territorial residents are outside the nonresident-alien exclusion. |
| §1402(b)(2) | “the net earnings from self-employment, if such net earnings for the taxable year are less than $400” | Below $400 exclude the whole amount for both rates. At $400 or more start with the full net earnings. Apply the cutoff before the Social Security limitation. |
| §1402(b)(1) | “in the case of the tax imposed by section 1401(a), that part of the net earnings from self-employment which is in excess of” the contribution and benefit base “effective for the calendar year in which such taxable year begins, minus” “the amount of the wages paid to such individual during such taxable years” | Social Security base is the lower of the otherwise taxable income and unused contribution base. Wages at or above the contribution base leave zero for Social Security. Medicare continues on the full otherwise taxable income. |
| §1402(b), final paragraph, and (d) | “includes such remuneration paid to an employee for services included under an agreement entered into pursuant to the provisions of section 3121(l)” as would qualify under §3121(a), and “includes compensation which is subject to the tax imposed by section 3201 or 3211”; “the term ‘wages’ shall have the same meaning as when used in chapter 21” | Include legally countable amounts from those categories once. In the ordinary function, the input already supplies wages subject to Social Security. |
| SSA notice, OASDI base | “The OASDI contribution and benefit base is $184,500 for remuneration paid in 2026 and self-employment income earned in tax years beginning in 2026.” | Use the published $184,500. |
| §1401(c) | “During any period in which there is in effect an agreement entered into pursuant to section 233 of the Social Security Act with any foreign country, the self-employment income of an individual shall be exempt from the taxes imposed by this section to the extent that such self-employment income is subject under such agreement exclusively to the laws applicable to the social security system of such foreign country.” | Both components exempt the portion assigned exclusively to the foreign system. Part-year or partial relief needs amounts classified by coverage. |
| §6313 | “In the payment of any tax imposed by this title, a fractional part of a cent shall be disregarded unless it amounts to one-half cent or more, in which case it shall be increased to 1 cent.” | Round the computed combined payment to cents with ties upward. |

## Which earnings belong to the individual

| Source | Words of the law | Effect or required classification |
| --- | --- | --- |
| §1402(a)(1) | “there shall be excluded rentals from real estate and from personal property leased with the real estate” and “the deductions attributable thereto, unless such rentals are received in the course of a trade or business as a real estate dealer” | Exclude both sides, including crop-share rentals and the specified Food Security Act payments to recipients of §202 or §223 benefits. For an owner or tenant, include the amounts if the arrangement calls for the other individual to produce agricultural or horticultural commodities on the land and requires “material participation” by the owner or tenant in production or production management, and “there is material participation.” Disregard “any activities of an agent” in both tests. |
| §1402(a)(2) | “dividends on any share of stock, and interest on any bond, debenture, note, or certificate, or other evidence of indebtedness, issued with interest coupons or in registered form by any corporation (including one issued by a government or political subdivision thereof), unless such dividends and interest are received in the course of a trade or business as a dealer in stocks or securities” | Exclude the listed dividends and interest unless derived in the qualifying dealer business. |
| §1402(a)(3)(A)–(C) | “gain or loss from the sale or exchange of a capital asset”; “from the cutting of timber, or the disposal of timber, coal, or iron ore, if section 631 applies”; “from the sale, exchange, involuntary conversion, or other disposition of property” if it is neither “stock in trade or other property of a kind which would properly be includible in inventory” nor “property held primarily for sale to customers in the ordinary course of the trade or business” | Exclude the three categories of gains and losses. |
| §1402(i) | “Notwithstanding subsection (a)(3)(A)” include gains or losses “in the normal course of the taxpayer’s activity of dealing in or trading section 1256 contracts” from those contracts or related property | Applies to an options dealer as defined in §1256(g)(8), or to a commodities dealer “actively engaged in trading section 1256 contracts” and “registered with a domestic board of trade which is designated as a contract market by the Commodities Futures Trading Commission.” Contracts are as defined in §1256(b). |
| §1402(a)(4), (7), (16) | “the deduction for net operating losses provided in section 172 shall not be allowed”; “the deduction for personal exemptions provided in section 151 shall not be allowed”; “the deduction provided by section 199” “shall not be allowed” | Prevent these deductions in earnings. The supplied editorial note says §199 “was repealed.” |
| §1402(a)(5)(A)–(B), (17) | “the spouse carrying on such trade or business” or for joint operation “each spouse on the basis of their respective distributive share”; for a partner, “all of such distributive share shall be included” by the partner and “no part of such share” by the other spouse; “each spouse’s share of income or loss from a qualified joint venture shall be taken into account as provided in section 761(f)” | Attribute community earnings and deductions to the operator or according to each operator's share. Attribute a partnership share to the partner. Apply §761(f) to a qualified joint venture. |
| §1402(a)(6), (9), (11) | “a resident of Puerto Rico shall compute his net earnings from self-employment in the same manner as a citizen of the United States but without regard to section 933”; the exclusions provided by “section 931” and “section 911(a)(1)” “shall not apply” | Include income affected by the specified exclusions when otherwise eligible. |
| §1402(a)(8) | “without regard to section 107” “section 119” “and section 911”; “shall not include” the value or allowance for a parsonage “provided after the individual retires, or any other retirement benefit received by such individual from a church plan” after retirement | Use these inclusion and retirement exclusions for a minister or member of an order on §1402(c)(4) service. The church plan is determined under §414(e). |
| §1402(a)(10) | “pursuant to a written plan of the partnership, which meets such requirements as are prescribed by the Secretary”; “on a periodic basis, to partners generally or to a class or classes of partners,” continuing “at least until such partner’s death” | Exclude payments under such a plan only if the partner “rendered no services” for the partnership or successors in the relevant partnership year, “no obligation exists” from the other partners except plan payments at the close of that year, and the partner's share of capital, if any, “has been paid to him in full” before that close. |
| §1402(a)(13) | “there shall be excluded the distributive share of any item of income or loss of a limited partner, as such, other than guaranteed payments described in section 707(c)” for “services actually rendered” to the extent payments “are established to be in the nature of remuneration for those services” | Include the qualifying service remuneration. Exclude the limited partner's ordinary share as such. |
| §1402(a)(14), (j)(1)–(4) | “church employee income shall not be reduced by any deduction”; church income and related deductions “shall not be taken into account” in other net earnings; paragraph (1) “shall not apply to any amount allowable as a deduction under subsection (a)(12)” and is applied first | Church employee income is gross income from §3121(b)(8)(B) services outside §3121(b)(8)(A). Keep it separate, allow the paragraph (12) deduction, and apply §1402(b)(2) “separately” with “$100” substituted for “$400” for this category. |
| §1402(a)(15) | “in the case of a member of an Indian tribe, the special rules of section 7873 (relating to income derived by Indians from exercise of fishing rights) shall apply” | Determine the treatment of fishing-rights income under the cited provision before supplying earnings. The operative rule of §7873 is absent from the packet. |
| §1402(a), partnership years, and (f) | “any taxable year of the partnership ending within or with his taxable year”; for death within the partnership year exclude the portion attributable to the period beginning “on or after the first day of the first calendar month following the month in which such partner died”; income or loss is “realized or sustained ratably over the partnership taxable year” | Use the specified partnership years. In the death case include the ratable share through the month of death, including the successor's or estate's share as the statute defines it. §1402(f) requires the individual's year to end within the partnership year. |
| §1402(k) | “received after termination”; “performs no services for such company after such termination and before the close of such taxable year”; “covenant not to compete” for “at least the 1-year period”; amount “depends primarily on policies sold by or credited to the account” in the last year, their continuation, or both, and “does not depend to any extent on length of service or overall earnings” | Exclude the former insurance salesman's payment for prior services only if all tests hold. Eligibility for payment may depend on length of service. |

## Which services qualify

Section 1402(c) says trade or business has “the same meaning as when used in
section 162” subject to its listed exclusions. Its rules and the related
exemptions apply by service or period where the text so specifies.

- **Public office and state employee fees, §1402(c)(1), (2)(E).**
  Exclude “the performance of the functions of a public office” with the
  exception for state and political subdivision fees from positions
  “compensated solely on a fee basis” where functions “are not covered under
  an agreement” under Social Security Act §218. The analogous exception
  applies to services in a state or subdivision employee position solely
  compensated by fees while outside the coverage agreement.
- **Employees, §1402(c)(2)(A)–(G), (3), (d).** Employee services generally
  fall outside the definition. The exceptions include “service described in
  section 3121(b)(14)(B)” for an individual who “has attained the age of 18”,
  §3121(b)(16) services, and §3121(b)(11), (12) or (15) services “performed in
  the United States” “by a citizen of the United States” except “employment”
  under §3121(y). They also include §1402(c)(4) service subject to the
  religious-service rule below, the state fee exception, and §3121(b)(20)
  and (b)(8)(B) services. Exclude services as “an employee or employee
  representative as defined in section 3231.” Section 1402(d) adopts
  chapter 21 definitions of employee and wages.
- **Religious services, §1402(c)(4)–(5) and final sentence.** This covers a
  “duly ordained, commissioned, or licensed minister” acting “in the
  exercise of his ministry,” a member of an order in “the exercise of duties
  required by such order,” and a Christian Science practitioner acting
  “in the exercise of his profession.” Exclude those services when an
  exemption under (e) “is effective with respect to him.” Also exclude the
  order duties of a member who “has taken a vow of poverty as a member of
  such order.”
- **Clergy exemption, §1402(e)(1)–(4).** An eligible individual (excluding
  order members with vows of poverty) files an application and states he
  “is conscientiously opposed to, or because of religious principles he is
  opposed to,” the specified public insurance for the specified services.
  Ministers and order members must also have “informed the ordaining,
  commissioning, or licensing body” of the opposition. A pre-1967
  “effective waiver certificate” bars a grant. The Secretary must verify
  that the individual “is aware of the grounds” and “seeks exemption on
  such grounds.” The filing deadline is the return due date “(including any
  extension thereof)” for the second taxable year with earnings “of $400 or
  more” computed disregarding (c)(4) and (5), with earnings partly from those
  services. An exemption is effective from the first such taxable year
  through later years and generally “shall be irrevocable.” Consult the
  packet's prior-law revocation notes when classifying existing exemptions.
  The 2026 revocation note expressly applies to “taxable years beginning
  after December 31, 2028.”
- **Religious sect exemption, §1402(c)(6), (g)(1)–(3).** Exclude services in
  “the period for which an exemption under subsection (g) is effective.”
  This includes the specified church employee services. The applicant must
  be a member of a “recognized religious sect or division thereof,”
  adhere to established teachings, and be “conscientiously opposed to
  acceptance of the benefits of any private or public insurance” of the
  kinds listed. The application supplies the evidence required by the
  Secretary and a “waiver of all benefits and other payments under titles
  II and XVIII” based on the applicant's or anyone else's earnings. The
  Commissioner must find the teachings, the substantial practice of
  making reasonable provision for dependent members, and continuous
  existence “since December 31, 1950.” Prior benefits payable or treated
  as payable by the statutory test bar a grant. Effect starts only in a
  year beginning after December 31, 1950 and survives only the start and
  end tests in (g)(2). The year cannot begin before the individual's
  first qualifying year or the time of the sect's qualifying practices as
  found by the Commissioner. It cannot end after the individual or sect
  ceases to qualify under the specified tests.
- **Longstanding state fee election.** The §1402 Effective Date of 1968
  Amendment note says an eligible individual in 1968 could make “an
  irrevocable election not to have such amendments apply to the fees he
  receives in 1968 and every year thereafter” by filing the specified
  certificate by the 1968 return deadline with extensions. Treat an
  applicable election as an upstream qualification fact.
- **Other notes.** The special Canadian ministers certificate applied to
  years “ending after December 31, 1978, and before January 1, 1985.”
  The reduced payroll rate applied in “calendar years 2011 and 2012.”
  The sick and family leave notes concern a credit against “chapter 1.”
  The supplied 1990 savings note refers to treatment of “certain
  transactions occurring, property acquired, or items of income, loss,
  deduction, or credit taken into account prior to Nov. 5, 1990.”
  Any continuing effect on a 2026 item requires the referenced savings
  text from outside the packet and is an upstream qualification fact.

## Optional methods and their thresholds

- **Agricultural eligibility, §1402(a) after (17).** The test is whether
  “the major portion of the services would constitute agricultural labor
  as defined in section 3121(g)” if employees carried on the business
  exclusively. Clauses (i) and (ii) compare the individual's gross and
  actual net earnings. Clauses (iii) and (iv) compare the partner's share
  of gross, after reducing the partnership's gross by “the sum of all
  payments to which section 707(c) applies,” and the specified share of
  ordinary income. At gross “not more than the upper limit,” the amount
  may “at his option” be deemed “66⅔ percent” of the relevant gross.
  Above that limit the option is the lower limit if the relevant actual
  net earnings or income share is “less than the lower limit.”
- **Optional gross, §1402(a)(v)–(vi) and following text.** Cash method uses
  “gross receipts” net of “the cost or other basis of property which was
  purchased and sold” in the business. Accrual method uses “the gross
  income from such trade or business.” Both adjust under (1)–(7) and (9).
  Gross from multiple qualifying businesses and partnership shares “shall
  be deemed to have been derived from one trade or business.”
- **Nonfarm extension, §1402(a) final sentence and (h).** Apply the same
  options to regular self-employment, determined from qualifying earnings
  “of not less than $400 in at least two of the three consecutive taxable
  years immediately preceding such taxable year.” Current actual net must
  be “less than the lower limit and less than 66⅔ percent” of the sum of
  the individual's gross and the specified partnership income or loss
  shares. Use at most “5 taxable years” for this method. If both optional
  methods are elected, “in no case” may net earnings exceed the lower
  limit under that sentence.
- **Limits, §1402(l) and SSA notice.** Lower limit is the “sum of the
  amounts required” for quarters “ending with or within such taxable
  year.” Upper limit is “150 percent of the lower limit.” The notice says
  “The earnings required for a quarter of coverage in 2026 is $1,890.”
  Four such quarters give a lower limit of $7,560 and an upper limit of
  $11,340. For a different set of quarters supply the amounts for that
  set. In particular the wage base depends on when the tax year begins,
  while the optional limits depend on the calendar quarters it contains.

## Readings and rounding

1. **Input and classification.** Section 1402 cross-references other
   statutes, regulations and agreements for many terms, including
   deductions, material participation, partnership shares, coverage,
   wages and what constitutes an exemption. The packet cannot resolve
   those classifications or missing agreement amounts for a particular
   person. Use legally classified earnings and wages as inputs. The
   ordinary function also assumes actual earnings and a single qualifying
   business with no additional income categories. An unclassified dollar
   amount called net profit by itself cannot resolve the exceptions.
2. **Intermediate amounts and the ordinary floor.** Section 6313 says “In
   the payment,” and §§1401–1402 give no separate direction to round the
   deduction, its product, the resulting earnings, the $400 cutoff
   comparison, the wage subtraction, or either tax base. Keep all of
   these exact. Rounding either the deduction or the resulting earnings
   to a cent can move the cutoff. The no-rounding rule is also used for
   exact comparisons and for the statutory optional fraction 66⅔ percent.
   The supplied law gives no return-line or whole-dollar rounding rule.
3. **Church floor.** Section 1402(j)(2) says the substituted floor is
   applied “to church employee income,” a defined gross category. It
   could therefore be read as a test of gross pay. The computation uses
   church net earnings after its share of paragraph (12), because (j)(3)
   expressly preserves that deduction and (b)(2) tests net earnings.
   Separate floors prevent a loss or a sub-threshold amount in one
   category from changing the other category's floor.
4. **Optional substitutions.** Clauses (i) and (ii) deem individual “net
   earnings from self-employment”; clauses (iii) and (iv) deem the
   partner's “distributive share of income.” Treat the individual deemed
   amount as net already and the partner amount as an input share to the
   net-earnings computation. For the partner's high-gross comparison use
   the actual share. Read the regular-basis test's reference to the
   “first sentence” as using net earnings under that sentence and its
   adjustments, before optional substitutions. The exact scope of the
   dual-election ceiling can also be read to affect only deemed amounts.
   The specification follows “such net earnings for such year” and
   applies the ceiling when both elections are used. Caller supplies the
   amounts and election facts; the two-input function uses none.
5. **International relief and the wage limit.** The text defines income
   in §1402 and relieves tax in §1401(c), but gives no explicit allocation
   rule for the $400 or $100 floor or for a shared Social Security cap
   when earnings are partly exempt. Apply the appropriate §1402 floor
   first, then remove the classified foreign-only portion that survived
   it. Apply the remaining wage limit to the nonexempt portion, allowing
   it the entire remaining cap. Reading relief as an earlier exclusion
   could affect the cutoff. Assigning a share of the cap to exempt income
   could reduce the remaining taxable Social Security income. The packet
   does not supply individual agreements or rules for computing the
   foreign-only portion, so that portion is an input. Where an agreement
   admits a nonresident alien only for particular earnings, supply only
   earnings admitted into the chapter under the agreement.
6. **Payment and the two components.** Each §1401 subsection imposes a
   tax, so rounding either component individually is a possible reading
   of “any tax.” For the requested combined amount use one payment and
   round its exact sum once, since §6313 speaks of payment and the supplied
   text does not prescribe separate remittances for these components.
   Example 5 shows a cent of difference.
7. **Rate annualization, the cap, and other proration.** Use the published
   base as issued. The notice already says “We round this amount to
   $184,500” after using the wage-index formula. No additional rounding
   or proration of the cap for partial years, or of the $400 floor for a
   short year, is stated here. A separate death-year partnership allocation
   is explicitly ratable. The packet supplies no convention for rounding
   that allocation or first rounding its fraction of a year. Preserve it
   as an exact ratio where supplied to the classified calculation.
