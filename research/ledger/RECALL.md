# Does a ledger find the gaps that we already knew?

The authors of the ledgers do not see our lists of known gaps. When a ledger is finished, the lead compares it with every gap that was known and still open, in the sections that it covers, at the commit
the author started from. Gaps in the business layer (questions that a page does not ask although the rule does) are not counted: a ledger reads rules, not pages.

## Florida: s. 212.05, s. 212.08, ch. 201 (from commit `0cf7526`)

| Known gap | Known from | In the ledger |
|---|---|---|
| Boat tax of a vessel in interstate trade is owed on the share of Florida miles | theorem round 7 | yes, `fl-212.08`, lines 1569–1570 |
| Loans after a declared emergency bear no stamp tax | theorem round 7 | yes, `fl-201.165-201.25`, lines 300–303, with the note tax as the case |
| Use tax on a purchase that is exempt, for example machines of a new factory | review 010, no. 10 | yes, `fl-212.08`, 104 entries |
| Boat bought by a dealer for resale | review 010, no. 11 | yes, `fl-212.05`, outside entry for s. 212.02(14)(a) |
| Deed under threat of condemnation | review 010, no. 12 | yes, `fl-201.01-201.13`, outside entry for Rule 12B-4.014(12) |
| Debt of a city or county | review 010, no. 13 | yes, `fl-201.165-201.25`, lines 295–296 |

**Correction, December 22, 2026.** The first version of this page stopped here and said "six of six". [Review 011](../reviews/011-florida-ledger.md) searched the same records and found at least five more issues that were
known and open at that commit. The lead had searched the reviews and the theorem rounds, but not the answers to the blind lists of facts, where the five stand.

| Known gap that the lead left out | Known from | In the ledger |
|---|---|---|
| A deed paid with something else than money: the value of the land comes first | `facts/compare/4.json` | yes |
| Reverse mortgage: tax on the principal limit | `facts/compare/4.json` | yes |
| Rental stock taken into own use: another base and a floor | `facts/compare/4.json` | yes |
| Electricity of factories and farms: the taxable part | `facts/compare/4.json` | partly: the law is recorded, the missing question is not |
| Penalty for stamp tax that is late without a late return | review 010 and `facts/compare/5.json` | no |

So nine of eleven (exact 95% interval 48% to 98%), one in part, one missed. The reviewer calls eleven a lower bound. The first six are also not independent of the ledger: review 010 and the ledger are by the same model, in separate sessions.

## Are the listed gaps real, and what is still missing?

Review 011, by a model of the other provider, drew 30 of the 160 gaps and 30 of the 204 other entries inside the sections:

- 21 of 30 gaps are right as described (70%, 95% interval 51% to 85%). None was refuted. In nine the case leaves out a fact that the exemption needs, for example a certificate, so the $0 does not follow yet.
- Behind 5 of the 30 other entries (17%, 6% to 35%) there is a gap that the ledger does not name. Two of five passages that the reviewer chose were absent.

A ledger finds more than readers who remember exceptions, and it is not complete either.

# Federal: IRC 1402, 3102, 3306, 3402

[Review 013](../reviews/013-federal-ledgers.md), by a model of the other provider, wrote the list of known gaps before it opened the ledgers.

- **Recall: 12 of 19 known open gaps are in the ledgers (63%, exact 95% interval 38% to 84%)**, one in part, six not. All six stand on passages that the author had read and marked as covered. The reviewer coded this against its own list.
- **Gaps: 25 of 25 drawn are right (86% to 100%).** But 28 of the 63 are one missing question of one rule, `YearFutaWages`.
- **The fate `input`: in 13 of 40 (33%, 19% to 49%) the owner enters the number from the pay slip or the profit statement and gets a wrong tax**, and nothing on the page warns.
- Behind 1 of 20 other entries stands a gap that no entry names.

The two authors used the fates differently: `gap` for 42% of the entries in Florida and 11% here, `input` for 5% and 45%. So the counts 160 and 63 cannot be compared. The order now has a test for each fate.
