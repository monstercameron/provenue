# Review 010 — The rewritten conditions and how they are enforced

Reviewed commit `1f968d2`, on December 22, 2026. **25 rules drawn: 14 work, 10 give a wrong amount for a case the statute excludes or treats specially, 1 turns an ordinary case away.** The reviewer wrote none of the reviewed material.

**Is the main fault of review 007 repaired? Mostly.** An ordinary owner can now answer nearly every question from papers. What is wrong now is different: exclusions that the statute names are not asked about at all. And `rules.eval` refuses an amount without answers, but the sale, closing, paycheck and business-year procedures give amounts of the same rules without asking.

**Draw.** Python `random.Random(1010).sample(sorted(names), 25)`, seed **1010**, drawn once. The population is the 227 rules with 799 questions in the 14 Scope files of repair F (all except `FederalPayroll.lean` and `FederalAlcohol.lean`), without `FreelancerReturn`. The amounts marked "rule" were returned by `rules.eval` with every open question answered yes, except for `LocalBusinessTax`, which was run in the kernel. "Law" is my reading of the archived text. Where an exemption needs a certificate, registration or application, I assume that the person has it.

Paths: `Scope/` is `proofs/TaxKernel/Scope/`, `usc/` is `law/federal/usc/sections/`, `fl/` is `law/florida/statutes/txt/`.

## Findings, most serious first

### Amounts given without the questions

1. **The closing procedure taxes loan money that has not been drawn.** `Scope/FloridaDocuments.lean:14` and `:20` ask whether the debt contains undrawn advances. `tax/types.go:52` has no field for them, and the page asks only for "Amount of the loan" (`web/ui/sale.go:121`). Case: a $300,000 construction loan with $100,000 drawn at closing. `tax.closing`: $1,050 stamp tax and $600 intangible tax, **$1,650**. Law: $350 and $200, **$550** (`fl/ch201.txt:126`). `rules.eval` refuses both. **Repair:** ask for the amount drawn at closing.

2. **The closing procedure taxes a divorce transfer of the marital home.** `Scope/MiamiDadeLocal.lean:166` asks about it. Case: $500,000 home. `tax.closing`: **$3,000** deed tax. Law: **$0** (s. 201.02(7)(a), `fl/ch201.txt:82`). **Repair:** ask the deed questions before the amount.

3. **The boat sale asks neither about delivery nor about registration, although the answers to review 007 say that it does.** That is point 4 of the lead's answers in `research/reviews/007-repairs-and-claims.md:97`. `proofs/TaxKernel/Business/Plans.lean:135` passes only the price, and `SaleInput` (`tax/types.go:28`) has no such field. Case: a $10,000 boat delivered in Collier County, which has no surtax. `tax.sale`: **$650**. Law: **$600** (s. 212.054(3)). The question at `Scope/MiamiDadeCombined.lean:31` would refuse. A request with an invented field `"deliveryCounty":"Broward"` also returned $650, with no error. A $100,000 boat that a nonresident removes in time gives **$6,050** against **$0**, unless the seller knows to tick the general "The sale is exempt" box. **Repair:** add the inputs, refuse unknown fields, and correct the answer in review 007.

4. **The goods and room sales have the same gap.** Prepaid calling minutes for $6,000: `tax.sale` **$410**, law **$420** (the $5,000 limit of the surtax does not apply). Goods for $6,000 delivered in Collier: **$410** against **$360**. A $100 room for an active-duty service member or full-time student: **$13** against **$0** (`fl/ch212.txt`, s. 212.03(7)(a)). `rules.eval` refuses all three. The exempt box can rescue the room only if the seller already knows the exemption. **Repair:** show the open conditions of every rule that a plan calls, or list each as a stated assumption beside the amount.

5. **The paycheck procedure charges Florida reemployment tax to an employer that reimburses benefits.** `Scope/FloridaEmployment.lean:12` asks about it, `tax.paycheck` does not. On $1,000: **$27** against **$0**. The FUTA line of $6 comes from a rule with no condition at all. `tax.year` likewise uses the lodging, food, county sales and Florida corporate rules, and its list of assumptions does not name their conditions. **Repair:** as in finding 4.

### Exclusions that no question catches

6. **SmallInsuranceCompanyTax ignores the insurer's group.** `Scope/FederalSpecial.lean:108`. Section 831(b)(2)(C)(i)(I) adds the premiums of the controlled group (`usc/s831.txt:36-42`). Case: two sister insurers with $1,800,000 of premiums each; one has taxable income of $500,000, of which $50,000 is investment income. Rule: **$10,500**. Law: **$105,000**, which the kernel itself gives when $3,600,000 is entered. Related policyholders also count as one, and the diversification question does not say so. The question on consent to revoke is put even to an insurer that made no election. **Repair:** say in the input that premiums include all companies of the group; ask the revocation question only when `elected` is yes.

7. **FundDistributionTax lets exempt-interest dividends count as distributions.** `Scope/FederalSpecial.lean:132`; `usc/s4982.txt:30-33` excludes them. Case: ordinary income $1,000,000; $500,000 of taxable and $500,000 of exempt-interest dividends paid. Rule: **$0**. Law: **$19,200**. **Repair:** exclude them in the text of the `distributed` input, and ask.

8. **NetBaseYearIncome does not say that guaranteed payments are added back to income.** `Scope/FederalSpecial.lean:115`. The question covers only the payments schedule. The statute also determines net income without taking them into account (`usc/s7519.txt:68-70`). Case: partnership income of $120,000 after $60,000 of guaranteed payments, three deferral months. Rule: **$30,000**. Law: **$45,000**. **Repair:** state it in the `netIncome` input.

9. **The tax-free sales of section 4221 are asked for fishing and archery goods, but not for the other taxes of the same chapter.** The question exists at `Scope/FederalExcise.lean:143` and `:148` only. The law is `usc/s4221.txt:3-10`, and `:58` for buses. All of these return the rule amount with every answer yes; the law gives **$0**:

   | Rule | Case | Rule amount |
   |---|---|---:|
   | FirearmsAmmunitionTax (`:157`) | 100 pistols, $50,000, sold by the maker to a city police department | $5,000.00 |
   | HeavyTruckRetailTax (`:40`) | $100,000 truck sold to a city for its own use | $12,000.00 |
   | VaccineTax (`:98`) | 1,000 doses exported with proof | $750.00 |
   | ArrowShaftTax (`:154`) | 1,000 shafts exported with proof | $650.00 |
   | HighwayTireTax (`:49`) | 10 tires rated at 6,000 pounds sold for a qualified bus | $236.25 |

   The inputs of the first two say "taxable price", which asks for the legal conclusion instead of the fact. **Repair:** one shared question, varied by tax: for vaccines the sales to governments and schools stay taxable, for trucks and tires the sales to governments and schools end on October 1, 2028, and buses matter only for tires.

10. **FloridaUseTax does not ask about exempt purchases.** `Scope/FloridaSalesMore.lean:29`. Case: a new Florida manufacturer buys a $100,000 production machine before it opens. Rule: **$6,050**. Law: **$0** once shown to the department (s. 212.08(5)(b)1., `fl/ch212.txt:1087`). **Repair:** ask whether a Florida seller could have sold the item free of tax, with the usual reasons listed (resale, production machinery, exemption certificate).

11. **FloridaBoatTax does not ask about resale.** `Scope/FloridaSalesMore.lean:74`. Case: a registered dealer buys a $100,000 boat for stock. Rule: **$6,050**. Law: **$0** (s. 212.02(14)(a), `fl/ch212.txt:155`). `FloridaSalesTax` and `MiamiDadeBoatTax` do ask. **Repair:** reuse their question.

12. **MiamiDadeDeedTax does not ask about a sale under threat of condemnation.** `Scope/MiamiDadeLocal.lean:179`. Case: $500,000 commercial lot sold to the county after written notice that it will be taken. Rule: **$5,250**. Law: **$0** (Rule 12B-4.013(4), `law/florida/rules/12B-4.013.txt:6`). **Repair:** one question, on all deed rules.

13. **FloridaMortgageStampTax does not ask who the borrower is.** `Scope/FloridaDocuments.lean:14`. Case: a city's own $300,000 obligation. Rule: **$1,050**. Law: **$0** (s. 201.24(1), `fl/ch201.txt:296`). **Repair:** one question.

14. **The lodging rules do not ask about government and charity guests.** `Scope/MiamiDadeLocal.lean:75` and `:89`. They do ask about students and soldiers. Case: a $100 room for a federal employee on duty with the proper papers. TouristDevelopmentTax: **$2**, law **$0**. A $100 room billed to and paid by a charity with a Florida exemption certificate. AllRoomTaxes: **$13**, law **$0** (Rule 12A-1.061(15), `law/florida/rules/12A-1.061.txt:151-157`). **Repair:** one question on all lodging rules.

15. **MiamiDadeLocalCommunicationsTax taxes satellite television.** `Scope/MiamiDadeLocal.lean:235`. Case: $100 of direct-to-home satellite service in Miami. Rule: **$5.72**. Law: **$0** (s. 202.19(6), `fl/ch202.txt:328`). Three other questions fit few people: "I allocated cross-boundary private lines" presupposes such lines, the direct-pay limit is unknown to a customer, and the question on the billing schedule joins two facts. **Repair:** ask about satellite service; ask about private lines and permits only after a choice that says they exist.

16. **NfaOccupationalTax does not ask about a business conducted only with the United States.** `Scope/FederalExcise.lean:163`. One place, importer or manufacturer: rule **$1,000**, law **$0** with an approved application (`usc/s5851.txt:2-6`). **Repair:** ask for the approved exemption.

17. **LocalBusinessTax asks about veterans and low income, but not about the other exemptions of the chapter.** `Scope/MiamiDadeBusinessTax.lean:16`. Case: a grower selling only their own Florida produce, entered as retail sales in the unincorporated area. Rule: **$75**. Law: **$0** (s. 205.064, `fl/ch205.txt:192`). Also missing: s. 205.162 (some disabled and older people, and widows with minor children, `:213`) and s. 205.067 (sales associates, `:207`). **Repair:** add them to the shared exemption question or, better, ask them one by one.

18. **FloridaReemploymentTax does not ask about family members.** `Scope/FloridaEmployment.lean:12`. Case: a sole proprietor with other staff pays a 19-year-old child $1,000. Rule at 2.7%: **$27**. Law: **$0** (s. 443.1216(13)(d), `fl/ch443.txt:679`). The input mentions payments left out, not people left out. `tax.paycheck` has the same fault. **Repair:** ask whether the employee is the owner's spouse, parent or child under 21.

### Late penalties

19. **FloridaSalesTaxLatePenalty: a true yes gives the wrong amount.** `Scope/FloridaSalesMore.lean:44` asks whether "the state has not reduced the penalty, as it must for a first late return in 12 months". A monthly filer with a first late return and $1,000 of tax, who has heard nothing yet, truthfully answers yes. Rule: **$100**. Law: **$0**, because the department "shall settle or compromise" it without a request (`fl/ch213.txt:422-424`). The sentence also holds two questions. **Repair:** ask whether another return or payment was late in the 12 months before, and separately whether anything is still unpaid.

20. **FloridaStampTaxLatePenalty turns ordinary cases away.** `Scope/FloridaFiling.lean:56` requires that a return was filed late, "not only the payment". Section 201.17(2) also covers tax found short at audit or recording, and tax not paid on time (`fl/ch201.txt:235-237`). Case: $1,000 short at recording, 10 days. Law: **$100**. Rule: refused. The late return matters only for the $10 minimum. **Repair:** make it an input that switches the minimum on.

### The interface

21. **Answers are tied to a position, not to a question.** `server/server.go:131-151`. If a list is reordered or a question is reworded, a stored answer silently counts for another question. Choices got labels against exactly this danger (`checkChoices`, `:160`). **Repair:** send the text or a hash of each question with its answer, and refuse a mismatch.

22. **Surplus and contradictory answers are accepted.** On FloridaBoatTax at $100,000 with four answers of yes, adding `"99":false` or `"-1":false` still returns $6,050. The body `{"2":false,…,"2":true}` returns $6,050, while the opposite order is refused; two `answers` objects are merged. The freelancer procedure refuses duplicate keys. **Repair:** refuse unknown positions and duplicate keys. False answers on a closed branch may stay harmless, but say so in the API text.

23. **An unconditional rule looks like a confirmed tax.** 136 of the 394 registered rules have no recorded condition. For these `rules.eval` returns `formulaOnly:false` and no notice, exactly as after a full set of answers. **Repair:** return "no conditions recorded" as a third state.

24. **The portal shows amounts first on the sale and closing pages, and does not show the marks.** `loadSale` and `loadClosing` (`web/ui/sale.go:25,101`) compute an example on load. AGENTS.md rule 1 says to show the marks; `proofs/PROCESS.md:22` says that the portal does not. An answer also stays in place when an input such as the municipality changes. A new submit is needed, but the old yes is not questioned. **Repair:** empty the example, show the marks, and clear the answers that name a place or period when it changes.

### The test cases

25. **`server/testdata/scope.json` cannot find a missing exclusion.** The first 76 pairs were committed before the rewrite, so they do not simply copy it, and that is a real strength. But 12 of them were changed later: 7 only in the search word, some to match the new wording, and 5 in their arguments. The test (`server/scope_test.go:20-60`) looks for a question that contains a given word and checks that a no refuses. The amount that the law gives the excluded person is not recorded. An exclusion that nobody thought of has no question, no case and no failure. Seven of my 25 rules are in the file, and four of those seven are faulty above. **Repair:** let a second author list the exemptions of each statute first, without seeing our questions. Every entry then needs a question, an input or a written reason.

## My own excluded cases

I tried 13 excluded cases that are neither among the 104 nor on the 25 drawn rules. I picked them where I expected a statute to have an exemption, so the share is not an estimate for all rules. **Nine were missed**: the truck, arrow shaft and tire cases of finding 9, and the cases of findings 10, 12, 13, 14 (two) and 18. **Four were caught**, each refused by the question it belongs to: electricity bought by a church (`MiamiDadeUtilityTaxElectricity`), a bet taken by a state lottery (`WageringTax`), a room in a migrant labor camp (`TouristDevelopmentTax`) and equipment used elsewhere for seven months (`FloridaUseTax`).

## The 25 rules

| Rule | Result | Reason |
|---|---|---|
| MiamiDadeLocalCommunicationsTax | wrong amount | Finding 15 |
| LocalBusinessTax | wrong amount | Finding 17 |
| SurfsideResortTaxLatePenalty | works | Fraud has its own rule; only the first penalty is asked about |
| SmallInsuranceCompanyTax | wrong amount | Finding 6 |
| FloridaFireMarshalAssessment | works | |
| HeavyTruckPartsTax | works | The fourth question adds almost nothing |
| ExcessBenefitManagerTax | works | |
| FloridaSalesTaxLatePenalty | wrong amount | Finding 19 |
| FloridaStampTaxLatePenalty | ordinary case turned away | Finding 20 |
| VaccineTax | wrong amount | Finding 9 |
| FloridaCigaretteStampDiscount | works | |
| FloridaBeverageTax | works | Cider above 7% correctly gets the wine rate; the question on coolers is phrased as an if |
| SurfsideResortTaxInterest | works | The second question is awkward |
| NetBaseYearIncome | wrong amount | Finding 8 |
| FloridaConcessionStandTax | works | |
| FirearmsAmmunitionTax | wrong amount | Finding 9 |
| NfaOccupationalTax | wrong amount | Finding 16 |
| FundDistributionTax | wrong amount | Finding 7; the first question is one very complex sentence |
| MiamiBeachResortTaxFood | works | The quote is garbled by the columns of the source |
| FoundationInvestmentIncomeTax | works | Open: a foreign foundation may fall under section 4948, which is not archived |
| FloridaPolicePremiumTax | works | The third question presupposes a consolidated government; read strictly, an ordinary insurer would say no |
| FloridaGasProductionTax | works | |
| IndoorTanningTax | works | The third question presupposes membership fees, which a walk-in customer has not paid |
| MiamiDadeUtilityTaxFuelOil | works | Asks for effective and repeal dates; the archived table leaves some blank |
| FloridaBoatTax | wrong amount | Finding 11; the second question joins two facts |

**Counts:** works 14, wrong amount for an excluded or special case 10, ordinary case turned away 1, cannot be answered 0, text only 0.

**Against review 007.** It drew 25 answer entries (23 conditions and 2 inputs), and I drew 25 whole rules, so the counts cannot be subtracted. What can be said: 007 found questions that asked for the legal conclusion or contradicted each other. I found no rule that an ordinary owner cannot get through for that reason, though a strict reader may stop at the police premium, tanning, fuel oil and communications questions. The rental car example of 007 is repaired. In the other direction, 007 did not search each statute for exclusions with no question, so my 10 are not evidence that repair F made things worse. They show what it did not look for. One habit remains: 58 of the 799 questions start with "I" or "My", and some confirm work on something that the business may not have.

## What held

- Missing answers, `answers: null` and a misspelled field name give 422 `condition_missing`. One false open answer gives 422 `condition_failed`, even when others are missing. A null value counts as no.
- Text, numbers and arrays in place of true and false give 400, and so do text keys and a `formulaOnly` that is not a boolean.
- Branches work. Answers for the repair of a boat do not pass for a sale, and a choice whose label and number disagree is refused. The portal picks the open questions with the same function as the server (`web/ui/conditions.go:39`).
- `formulaOnly` returns the amount with a flag and a notice, even when the answers sent with it are all no. The portal's explanation drawer labels it.
- On a rule's own page the portal no longer shows a preloaded amount, and does not send the request while an open question is unanswered or no.
- In the drawn rules the quotes come from the right passage and the branches fit, apart from the points above.
- `go test ./...` passed in a scratch copy, with my probe tests added.

**Not checked:** I did not open the portal in a browser; statements about it come from its code and tests. I ran no Lean build. I did not test the property procedure, because `ComputePropertyBill` has no API procedure and its rules record no conditions.

## Answers of the lead

25 findings: 25 accepted, 0 rejected, 0 repaired when this was written. This table is updated when a repair is merged.

| # | Answer | Handed over to |
|---:|---|---|
| 1, 2, 4, 5 | Accepted. This is the most serious point: a calculator for one rule refuses, and the pages that people use first do not. Each plan gets an input or a question for every open condition of every rule that it calls, or lists the condition beside the amount as an assumption that nobody asked about. The rules of the plan are read from the kernel, so a new condition without a place in the plan stops the build | business layer |
| 3 | Accepted. My answer 4 to review 007 said "the boat sale asks for delivery and registration". It was an order at that time and it was written as a fact. It is corrected there | business layer |
| 6 to 20 | Accepted. Missing exclusions become conditions or inputs, with an ordinary and an excluded case each. For 9 one shared question, varied by tax | repair F, second order, **merged** |
| 21, 22, 23 | Accepted. An answer carries the question that it answers; unknown positions and duplicate keys are refused; "no conditions recorded" is a state of its own | interface, **merged** ([notes](010-interface-notes.md)) |
| 24 | Accepted. No example amount before the questions are answered; the marks are shown; an answer that names a place or period is cleared when the place or period changes | interface, after the business layer |
| 25 | Accepted. The reviewer proposes that a second author lists the exemptions of each statute first. We tried that with the [blind fact lists](../facts/README.md), and they missed most gaps too. The new [ledger](../process/paragraph-ledger-task.md) goes through every line of the section instead, by an author who does not see our gaps. Florida sales tax and stamps are being read now. Findings 10, 11, 13 and part of 4 lie in those sections, so they also test the ledger | ledger |

**What this review says together with theorem round 7.** Repair F did what it was asked: owners can answer. It did not make the rules complete, and could not, because it started from known gaps. Nine of the reviewer's 13 own cases went through.
Until sections are read line by line, "conditions" on a rule page means "the exclusions that we have found".
