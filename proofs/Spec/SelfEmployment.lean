import Spec.Basic
/-!
2026 ordinary self-employment taxes, from s1401.txt, s1402.txt, s6313.txt,
and fr-2025-19763-ssa-2026.raw.txt. See FACTS.md for the input contract.
Amounts ending in Thirds count thirds of a cent, Scaled amounts count
1/6000 of a cent in the earnings helpers. The classified tax calculation
uses a caller-supplied number of units per cent. This supports shared exact
denominators for optional elections and ratable allocations.
-/
namespace Spec.SelfEmployment

/-- §1402(a)(1): "unless such rentals are received in the course of a trade or
business as a real estate dealer"; the exception to exclusion also applies if
the specified arrangement provides that "there shall be material participation"
and "there is material participation", both "without regard to any activities of an agent". -/
def excludeRealEstateRental
    (realEstateDealer arrangementRequiresParticipation actuallyParticipates : Bool) : Bool :=
  !realEstateDealer && !(arrangementRequiresParticipation && actuallyParticipates)

/-- §1402(a)(2): "there shall be excluded dividends on any share of stock, and
interest on any bond, debenture, note, or certificate, or other evidence of
indebtedness, issued with interest coupons or in registered form by any
corporation (including one issued by a government or political subdivision
thereof), unless such dividends and interest are received in the course of a
trade or business as a dealer in stocks or securities". -/
def excludeSpecifiedInvestmentIncome (receivedAsSecuritiesDealer : Bool) : Bool :=
  !receivedAsSecuritiesDealer

/-- §1402(a)(3)(A) and (i)(1): exclude "gain or loss from the sale or exchange
of a capital asset", but for an options or commodities dealer "there shall
not be excluded any gain or loss (in the normal course of the taxpayer’s
activity of dealing in or trading section 1256 contracts) from section 1256
contracts or property related to such contracts." -/
def excludeCapitalGainOrLoss (qualifyingDealerContractActivity : Bool) : Bool :=
  !qualifyingDealerContractActivity

/-- §1402(a)(3)(B): "from the cutting of timber, or the disposal of timber,
coal, or iron ore, if section 631 applies to such gain or loss". -/
def excludeSpecifiedNaturalResourceGainOrLoss (section631Applies : Bool) : Bool :=
  section631Applies

/-- §1402(a)(3)(C): exclude gain or loss on disposition if the property is
"neither" stock in trade or of a kind includible in inventory "nor"
"property held primarily for sale to customers in the ordinary course of
the trade or business". -/
def excludeDispositionGainOrLoss (stockOrInventory heldForOrdinaryCustomerSale : Bool) : Bool :=
  !stockOrInventory && !heldForOrdinaryCustomerSale

/-- §1402(a)(4), (7), (16): "the deduction for net operating losses provided
in section 172 shall not be allowed"; "the deduction for personal exemptions
provided in section 151 shall not be allowed"; "the deduction provided by
section 199" "shall not be allowed". -/
def allowedBusinessDeduction (otherwiseAllowed netOperatingLoss personalExemption
    formerSection199 : Bool) : Bool :=
  otherwiseAllowed && !netOperatingLoss && !personalExemption && !formerSection199

/-- §1402(a)(10): a qualifying written periodic retirement plan pays at least
until death, and "such partner rendered no services", "no obligation exists"
apart from plan payments, and the capital share "has been paid to him in full". -/
def excludePartnerRetirementPayment (qualifyingPlan noServices noOtherObligation
    capitalPaidInFull : Bool) : Bool :=
  qualifyingPlan && noServices && noOtherObligation && capitalPaidInFull

/-- §1402(a)(13): exclude the limited partner's distributive share "other than
guaranteed payments described in section 707(c) to that partner for services
actually rendered to or on behalf of the partnership to the extent that those
payments are established to be in the nature of remuneration for those services". -/
def excludeLimitedPartnerAmount (limitedPartnerAsSuch guaranteedServiceRemuneration : Bool) : Bool :=
  limitedPartnerAsSuch && !guaranteedServiceRemuneration

/-- §1402(k): "received after termination", "performs no services for such
company after such termination and before the close of such taxable year",
covenant applying to "at least the 1-year period", payment "depends primarily
on policies" as specified and "does not depend to any extent on length of
service or overall earnings". Applies to a former insurance salesman's
service-based termination payment from the company. -/
def excludeInsuranceTerminationPayment (afterTermination noLaterServicesThisYear
    oneYearCovenant amountPrimarilyPolicyBased amountIndependentOfTenureAndEarnings : Bool) : Bool :=
  afterTermination && noLaterServicesThisYear && oneYearCovenant &&
    amountPrimarilyPolicyBased && amountIndependentOfTenureAndEarnings

/-- §1402(c)(1): "other than the functions of a public office of a State or a
political subdivision thereof" in a position "compensated solely on a fee basis"
and where the functions "are not covered under an agreement" under §218. -/
def includePublicOfficeFees (stateOrSubdivision feeOnly section218Covered : Bool) : Bool :=
  stateOrSubdivision && feeOnly && !section218Covered

/-- §1402(c)(2)(A)–(C), (F), (G): employee services are excluded "other than"
the enumerated §3121 services, including (A) an individual who "has attained
the age of 18", (C) services "performed in the United States" "by a citizen
of the United States, except service which constitutes “employment” under
section 3121(y)". Arguments for each citation represent its service description. -/
def includeEnumeratedEmployeeService (section3121b14B ageAtLeast18 section3121b16
    section3121b11or12or15 inUS usCitizen section3121yEmployment
    section3121b20 section3121b8B : Bool) : Bool :=
  (section3121b14B && ageAtLeast18) || section3121b16 ||
    (section3121b11or12or15 && inUS && usCitizen && !section3121yEmployment) ||
    section3121b20 || section3121b8B

/-- §1402(c)(2)(E): "employee of a State or a political subdivision thereof in
a position compensated solely on a fee basis" and "such service is not covered
under an agreement" under §218. -/
def includeStateEmployeeFees (stateOrSubdivision feeOnly section218Covered : Bool) : Bool :=
  stateOrSubdivision && feeOnly && !section218Covered

/-- §1402(c)(3): exclude "service by an individual as an employee or employee
representative as defined in section 3231". -/
def excludeRailroadService (section3231Employee section3231Representative : Bool) : Bool :=
  section3231Employee || section3231Representative

/-- §1402(c)(2)(D), (4), (5), final sentence and (e): the exclusions shall not
apply to service "other than service performed by a member of a religious
order who has taken a vow of poverty as a member of such order" "unless an
exemption under subsection (e) is effective with respect to him". -/
def includeMinisterialOrderOrPractitionerService
    (orderMemberWithVowOfPoverty section1402eExemptionEffective : Bool) : Bool :=
  !orderMemberWithVowOfPoverty && !section1402eExemptionEffective

/-- §1402(a)(8): a minister or order member "shall not include" the rental
value or allowance "provided after the individual retires, or any other
retirement benefit" from a church plan "after the individual retires". -/
def excludeMinisterialRetirementBenefit
    (afterRetirement parsonageValueOrAllowance churchPlanRetirementBenefit : Bool) : Bool :=
  afterRetirement && (parsonageValueOrAllowance || churchPlanRetirementBenefit)

/-- §1402(e)(1)–(3): qualifying applicant files an "application" and a
statement of opposition, with the requisite notice to the body where
applicable. No grant for an "effective waiver certificate" under the old
section. Approval requires verification and filing by the second qualifying
year's return due date "(including any extension thereof)". -/
def clergyExemptionGrantConditions (qualifiedApplicant filedApplication oppositionStated
    noticeRequirementSatisfied oldWaiverCertificate verifiedGrounds filedByDeadline : Bool) : Bool :=
  qualifiedApplicant && filedApplication && oppositionStated && noticeRequirementSatisfied &&
    !oldWaiverCertificate && verifiedGrounds && filedByDeadline

/-- §1402(e)(3)–(4): "net earnings from self-employment (computed without
regard to subsections (c)(4) and (c)(5)) of $400 or more, any part of which was
derived from the performance of service described in subsection (c)(4) or (c)(5)". -/
def clergyExemptionQualifyingYear (unitsPerCent earningsScaled : Int) (hasCoveredService : Bool) : Bool :=
  hasCoveredService && decide (earningsScaled ≥ 40000 * unitsPerCent)

/-- §1402(g)(1): an applicant is a member and adherent who is "conscientiously
opposed" to the specified insurance, supplies "such evidence" as required and
a "waiver of all benefits and other payments" under the specified titles.
The Commissioner must find the tenets, qualifying dependent support and
existence "at all times since December 31, 1950". A benefit already payable,
including under the rule for deemed payable benefits, precludes a grant. -/
def sectExemptionGrantConditions
    (filedApplication qualifyingMember evidenceSupplied waivedAllSpecifiedBenefits
      commissionerFoundTenets commissionerFoundSupport continuousSince1950
      priorBenefitPayableOrDeemedPayable : Bool) : Bool :=
  filedApplication && qualifyingMember && evidenceSupplied && waivedAllSpecifiedBenefits &&
    commissionerFoundTenets && commissionerFoundSupport && continuousSince1950 &&
    !priorBenefitPayableOrDeemedPayable

/-- §1402(g)(2): an exemption "shall apply with respect to all taxable years
beginning after December 31, 1950" except years beginning too early or ending
after the member or sect "ceases to meet the requirements" as specified. -/
def sectExemptionEffective (granted yearBeginsAfter1950 individualStartTest sectStartTest
    individualEndTest sectEndTest : Bool) : Bool :=
  granted && yearBeginsAfter1950 && individualStartTest && sectStartTest &&
    individualEndTest && sectEndTest

/-- §1402(c)(6), (g): exclude service "during the period for which an exemption
under subsection (g) is effective with respect to him". §1402(g)(3) reaches
services "described in subparagraph (B) of section 3121(b)(8) (and are not
described in subparagraph (A) of such section)." -/
def includeServiceDuringReligiousSectExemption (section1402gExemptionEffective : Bool) : Bool :=
  !section1402gExemptionEffective

/-- §1402(a) opening sentence: "gross income ... less the deductions allowed
by this subtitle which are attributable to such trade or business, plus his
distributive share (whether or not distributed)" of the specified partnership
income or loss. Apply the listed classifications and allocations to the inputs. -/
def businessEarningsBeforeStatutoryDeduction
    (adjustedGross adjustedDeductions adjustedPartnershipShare : Int) : Int :=
  adjustedGross - adjustedDeductions + adjustedPartnershipShare

/-- §1402(a)(5)(A): nonpartnership community earnings belong to "the spouse
carrying on such trade or business" or, for joint operation, to each spouse
"on the basis of their respective distributive share". The inputs are the
already determined shares, and the rule applies to income and deductions. -/
def communityBusinessAmount (jointlyOperated thisSpouseOperates : Bool)
    (fullAmount thisSpouseShare : Int) : Int :=
  if jointlyOperated then thisSpouseShare else if thisSpouseOperates then fullAmount else 0

/-- §1402(a)(5)(B): for community partnership items "all of such distributive
share shall be included" for the partner and "no part of such share" for the
partner's spouse. Paragraph (17) assigns a qualified joint venture share
"as provided in section 761(f)" before using it in earnings. -/
def communityPartnershipAmount (thisSpouseIsPartner : Bool) (share : Int) : Int :=
  if thisSpouseIsPartner then share else 0

/-- §1402(f): include the share through the month of death when the partner's
year "ends within, and not with, the taxable year of the partnership".
Income or loss is "realized or sustained ratably over the partnership
taxable year". The integrally represented ratio uses classified time units
and a positive full-year denominator. Include successor shares as in (f)(2). -/
def deathYearShare
    (deathYearEndsWithinPartnershipYear : Bool) (share elapsed fullYear : Int) : Int × Int :=
  if deathYearEndsWithinPartnershipYear then (share * elapsed, fullYear) else (share, 1)

/-- §1402(a), optional method clause (v): "gross receipts" "reduced by the
cost or other basis of property which was purchased and sold in carrying on
such trade or business, adjusted (after such reduction)" under the cited
paragraphs. Clause (vi) uses adjusted gross income on the accrual method. -/
def optionalCashMethodGross (receipts propertyCostOrBasis statutoryAdjustment : Int) : Int :=
  receipts - propertyCostOrBasis + statutoryAdjustment

/-- §1402(a), optional method clauses (iii)–(iv): partnership gross income
"has been reduced by the sum of all payments to which section 707(c) applies".
Take the partner's distributive share after this reduction. -/
def optionalPartnershipGross (partnershipGross section707cPayments : Int) : Int :=
  partnershipGross - section707cPayments

/-- §1402(l)(1): lower limit is "the sum of the amounts required" for a
"quarter of coverage in effect with respect to each calendar quarter ending
with or within such taxable year". SSA notice: "the quarter of coverage amount
is $1,890 for 2026." Caller supplies the applicable quarter amounts in cents. -/
def optionalLowerLimit (quarterCoverageAmounts : List Int) : Int :=
  quarterCoverageAmounts.foldl (· + ·) 0

/-- §1402(l)(2): "150 percent of the lower limit for such taxable year".
Statutory whole-dollar quarter amounts make this exact in cents. -/
def optionalUpperLimit (lowerLimit : Int) : Int :=
  lowerLimit * 3 / 2

/-- §1402(a), optional method clauses (i)–(iv): "not more than the upper
limit" may use "66⅔ percent"; "more than the upper limit" and actual net or
share "less than the lower limit" may use "the lower limit". An individual
deems net earnings, while a partner deems the distributive income share.
Gross and lowerLimit are in cents, actualScaled is in 1/6000 cents. -/
def optionalDeemedThirds (elected : Bool) (gross actualScaled lowerLimit : Int) : Option Int :=
  if !elected then none
  else if gross ≤ optionalUpperLimit lowerLimit then some (gross * 2)
  else if actualScaled < lowerLimit * 6000 then some (lowerLimit * 3)
  else none

/-- §1402(h): "not less than $400 in at least two of the three consecutive
taxable years immediately preceding such taxable year". -/
def regularlySelfEmployed (firstScaled secondScaled thirdScaled : Int) : Bool :=
  let qualifies := fun (x : Int) => decide (x ≥ 40000 * 6000)
  (qualifies firstScaled && qualifies secondScaled) ||
    (qualifies firstScaled && qualifies thirdScaled) ||
    (qualifies secondScaled && qualifies thirdScaled)

/-- §1402(a), final sentence: nonfarm method applies to regular self-employment
if earnings "are less than the lower limit and less than 66⅔ percent" of the
specified gross-and-share sum. It "shall not apply to more than 5 taxable years". -/
def nonfarmOptionEligible (regular : Bool) (actualScaled grossAndShare lowerLimit
    priorElectionYears : Int) : Bool :=
  regular && decide (priorElectionYears < 5) && decide (actualScaled < lowerLimit * 6000) &&
    decide (actualScaled < grossAndShare * 4000)

/-- §1402(a), final sentence: when both methods are elected, "in no case"
"shall such net earnings for such year exceed the lower limit". -/
def limitCombinedOptionalEarningsScaled (bothMethodsElected : Bool)
    (earningsScaled lowerLimit : Int) : Int :=
  if bothMethodsElected then min earningsScaled (lowerLimit * 6000) else earningsScaled

/-- §1402(b): "other than a nonresident alien individual, except as provided
by an agreement under section 233". A noncitizen resident of "the Commonwealth
of Puerto Rico, the Virgin Islands, Guam, or American Samoa shall not" "be
considered to be a nonresident alien individual" for this chapter. -/
def chapterIndividual (nonresidentAlien residentOfListedTerritory
    agreementProvidesCoverage : Bool) : Bool :=
  !nonresidentAlien || residentOfListedTerritory || agreementProvidesCoverage

/-- §1402(j)(4): "services which are described in section 3121(b)(8)(B)
(and are not described in section 3121(b)(8)(A))". -/
def isChurchEmployeeIncome (section3121b8B section3121b8A : Bool) : Bool :=
  section3121b8B && !section3121b8A

/-- §1402(a)(14), (j)(1), (3): "church employee income shall not be reduced
by any deduction", and it and its deductions stay separate from other net
earnings. "Paragraph (1) shall not apply to any amount allowable as a deduction
under subsection (a)(12)"; paragraph (1) goes first. -/
def churchEarningsBeforeStatutoryDeduction (churchGross : Int) : Int :=
  churchGross

/-- §1401(a): "a tax equal to 12.4 percent of the amount of the
self-employment income for such taxable year". Rate in thousandths. -/
def socialSecurityRate : Int := 124

/-- §1401(b)(1): "a tax equal to 2.9 percent of the amount of the
self-employment income for such taxable year". Rate in thousandths. -/
def medicareRate : Int := 29

/-- §1402(a)(12): "in lieu of the deduction provided by section 164(f)",
deduct the product of pre-paragraph earnings and "one-half of the sum of
the rates" excluding the §1401(b)(2) rate. On amounts in thirds of a cent,
the numerator of the deduction has units of 1/6000 cent. -/
def statutoryDeductionScaled (earningsThirds : Int) : Int :=
  earningsThirds * (socialSecurityRate + medicareRate)

/-- §1402(a)(12): "there shall be allowed a deduction equal to the product
of" pre-deduction net earnings and the specified half-rate. Subtract the
deduction at exact scale. -/
def netEarningsScaled (earningsThirds : Int) : Int :=
  earningsThirds * 2000 - statutoryDeductionScaled earningsThirds

/-- §1402(b)(2): exclude "the net earnings from self-employment, if such net
earnings for the taxable year are less than $400." -/
def ordinaryIncomeScaled (unitsPerCent ordinaryNetScaled : Int) : Int :=
  if ordinaryNetScaled < 40000 * unitsPerCent then 0 else ordinaryNetScaled

/-- §1402(j)(2): apply the floor "separately" and for church employee income
"“$100” shall be substituted for “$400”". -/
def churchIncomeScaled (unitsPerCent churchNetScaled : Int) : Int :=
  if churchNetScaled < 10000 * unitsPerCent then 0 else churchNetScaled

/-- §1401(c): exempt income "to the extent that such self-employment income
is subject under such agreement exclusively to the laws applicable to the
social security system of such foreign country." foreignOnlyScaled is
classified under an effective agreement, within the income of this category. -/
def afterAgreementReliefScaled (incomeScaled foreignOnlyScaled : Int) : Int :=
  if incomeScaled = 0 then 0 else incomeScaled - foreignOnlyScaled

/-- SSA notice: "The OASDI contribution and benefit base is $184,500 for
remuneration paid in 2026 and self-employment income earned in tax years
beginning in 2026." The published amount in cents. -/
def contributionBase2026 : Int := 18450000

/-- §1402(b)(1), (d): "minus" "the amount of the wages paid to such
individual during such taxable years", including the specified §3121(l)
wages and "compensation which is subject to the tax imposed by section 3201
or 3211". Arguments are annual amounts in cents, disjoint as classified. -/
def wagesForContributionLimit (chapter21Wages agreementWages railroadCompensation : Int) : Int :=
  chapter21Wages + agreementWages + railroadCompensation

/-- §1402(b)(1): for §1401(a) exclude "that part" "which is in excess of"
the contribution base less wages. If wages consume the base, all otherwise
eligible nonnegative earnings are in excess of the remaining amount. -/
def socialSecurityIncomeScaled (unitsPerCent incomeScaled ssWages : Int) : Int :=
  min incomeScaled (max 0 (contributionBase2026 - ssWages) * unitsPerCent)

/-- §1401(a): "12.4 percent of the amount of the self-employment income". -/
def socialSecurityTaxNumerator (unitsPerCent incomeScaled ssWages : Int) : Int :=
  socialSecurityRate * socialSecurityIncomeScaled unitsPerCent incomeScaled ssWages

/-- §1401(b)(1): "2.9 percent of the amount of the self-employment income".
§1402(b)(1) assigns the wage limit to §1401(a) alone. -/
def medicareTaxNumerator (incomeScaled : Int) : Int :=
  medicareRate * incomeScaled

/-- §6313: "a fractional part of a cent shall be disregarded unless it
amounts to one-half cent or more, in which case it shall be increased to
1 cent". Round the nonnegative combined annual payment once, half up. -/
def roundTaxPayment (unitsPerCent taxNumerator : Int) : Int :=
  (taxNumerator + 500 * unitsPerCent) / (1000 * unitsPerCent)

/-- §§1401(a), (b)(1), (c), 1402(b), (j): "for each taxable year" with
the two §1402(b)(2) tests applied "separately". Inputs are classified annual
net earnings after §1402(a), including applicable elections. Each foreign
amount is a nonnegative subset of the positive net earnings in its category.
Earnings and foreign amounts share a positive unitsPerCent scale. Wages and
the result are in whole cents. -/
def classifiedSelfEmploymentTax (eligibleIndividual : Bool)
    (unitsPerCent ordinaryNetScaled churchNetScaled foreignOrdinaryScaled foreignChurchScaled
      ssWages : Int) : Int :=
  if !eligibleIndividual then 0
  else
    let ordinary := afterAgreementReliefScaled
      (ordinaryIncomeScaled unitsPerCent ordinaryNetScaled) foreignOrdinaryScaled
    let church := afterAgreementReliefScaled
      (churchIncomeScaled unitsPerCent churchNetScaled) foreignChurchScaled
    let income := ordinary + church
    roundTaxPayment unitsPerCent
      (socialSecurityTaxNumerator unitsPerCent income ssWages + medicareTaxNumerator income)

/-- §§1401(a), (b)(1), 1402(a), (b): "on the self-employment income of every
individual". Ordinary covered individual with one qualifying business, using
actual earnings, without church employee income or an applicable tax exemption.
Profit is already classified under §1402(a) before its (12) deduction.
Arguments and result are cents, with nonnegative inputs. -/
def selfEmploymentTax (netProfit ssWages : Int) : Int :=
  classifiedSelfEmploymentTax true 6000 (netEarningsScaled (netProfit * 3)) 0 0 0
    (wagesForContributionLimit ssWages 0 0)

end Spec.SelfEmployment
