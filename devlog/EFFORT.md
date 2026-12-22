<!-- Written by tools/effort.py. Do not edit. -->
# What it cost

All work was done by AI agents (Claude Code) directed by one person through a few short messages. Times are wall-clock. Tokens are the units in which
language model use is billed; "read again" is earlier context sent along with each request, which is billed at a much lower rate.

## Agents

| Agent | Start | End | Minutes | Model requests | Tool calls | Tokens written | New tokens read | Tokens read again |
|---|---|---|---:|---:|---:|---:|---:|---:|
| Lead | 09:03 | 11:07 | 124 | 254 | 486 | 472,844 | 1,527,222 | 55,654,027 |
| Research: federal | 09:05 | 09:30 | 24 | 64 | 237 | 144,866 | 848,870 | 10,977,559 |
| Research: Florida | 09:06 | 09:29 | 24 | 68 | 238 | 122,434 | 979,012 | 14,126,429 |
| Research: Miami-Dade | 09:06 | 09:28 | 22 | 49 | 218 | 87,812 | 560,614 | 9,177,431 |
| Outside test cases and prior work | 09:14 | 09:38 | 24 | 78 | 215 | 137,206 | 727,027 | 14,905,363 |
| Rules and proofs: federal excise | 09:32 | 09:53 | 21 | 33 | 101 | 121,549 | 415,047 | 5,534,831 |
| Rules and proofs: federal business and penalties | 09:32 | 09:57 | 25 | 38 | 121 | 157,191 | 591,446 | 8,039,244 |
| Rules and proofs: Florida | 09:32 | 09:54 | 21 | 36 | 93 | 140,631 | 440,240 | 6,840,691 |
| Rules and proofs: Miami-Dade | 09:33 | 09:56 | 23 | 38 | 95 | 129,810 | 418,751 | 7,860,404 |
| Control group (conventional code) | 09:33 | 09:36 | 3 | 11 | 30 | 27,750 | 156,254 | 1,363,054 |
| Control group (conventional code) | 09:33 | 09:37 | 4 | 13 | 38 | 34,915 | 147,631 | 1,516,163 |
| Web portal | 09:44 | 10:25 | 41 | 75 | 181 | 144,201 | 634,068 | 16,647,454 |
| Rules and proofs: Florida industries | 10:16 | 10:35 | 19 | 36 | 111 | 135,804 | 485,332 | 6,155,622 |
| Rules and proofs: federal special cases | 10:16 | 10:37 | 21 | 43 | 155 | 146,875 | 618,818 | 9,823,287 |
| **Sum** | | | 397 | 836 | 2319 | 2,003,888 | 8,550,332 | 168,621,559 |

From first message to the last measurement: 124 minutes. Agents worked in parallel, so the sum is larger.

## Size

| Part | Files | Lines |
|---|---:|---:|
| Lean: rules, constants and theorems | 23 | 11,330 |
| Lean: language, soundness, printer, checks | 10 | 1,064 |
| Go printed from Lean | 7 | 17,740 |
| Go by hand: kernel support | 3 | 390 |
| Go by hand: business layer | 7 | 1,161 |
| Go by hand: API and server | 7 | 562 |
| Go by hand: portal | 23 | 3,308 |
| Go by hand: benchmarks | 16 | 2,741 |
| Python tools | 23 | 1,547 |

The generated Go holds 363 rules. Without range checks, comments and the registry it is 7,535 lines of formulas and constants, against 12,394 lines of Lean: about 1.6 lines of Lean for each line of logic.

## Devlog

| Entry type | Entries |
|---|---:|
| RESULT | 16 |
| DECISION | 11 |
| PROBLEM | 11 |
| FINDING | 6 |
| PHASE | 2 |

### Every problem, in order

- 09:08: Five Florida chapters in the range 192-221 do not exist
- 09:09: Correction to entry on missing Florida chapters
- 09:19: Safety proof refused the supplemental-wage rule
- 09:30: Correction to entry 017: the Go round-trip test was failing when that result was logged
- 09:30: The safety check refused two more rules: owner's income tax and Florida apportionment
- 09:38: A proved rule was wrong: the $400 self-employment test. The control group found it
- 09:59: The machine ran out of memory: a consistency proof that did not scale
- 10:03: The first comparison run had wrong adapters, and two of the faults could have hidden real errors
- 10:15: The law checker accepted parts of numbers; the mutation test found it
- 10:27: One cent too much: the business layer added rounded paychecks for a yearly tax
- 11:07: The public build failed twice; both times the lead had pushed before running everything

## Commits

- 09:11: Start Provenue: rule language, Go-equals-mathematics theorem, law archive in progress
- 09:20: Prove federal payroll, withholding and self-employment rules; generate Go; add law checker and axiom audit
- 09:30: Prove corporate, individual, sales, stamp and reemployment tax rules; add research records for all three governments. make verify passes.
- 09:39: Fix the $400 self-employment test found by the control group; prove paycheck and corporate-year totals; add 27,071 external test cases, control group code and proof notes
- 09:49: Business layer: sale, closing, year (needs Miami-Dade rules still in progress); API and server compile; new rules for QBI income, equipment exemption, ACA size
- 09:59: All 288 rules merged, proved and generated; business year, sale and closing work; portal still in progress and does not compile yet
- 10:09: Compare the kernel with 27,071 outside cases; complete the differential test. Portal still in progress (its tests do not pass yet)
- 10:17: Add API server tests, a coverage table and mutation tools; make the law checker match whole numbers only. Second round of rules and the portal are in progress
- 10:24: Log the planted-fault results for the conventional code and the speed comparison; add the effort report. Portal and second round of rules still in progress
- 10:31: Portal finished and tested; unemployment taxes follow their return periods; reasons and limits of each theorem shown; public verification workflow added. Second round of rules in progress
- 10:38: Add 46 proved rules for Florida's single-industry taxes (334 rules in all); anchor theorems for federal excise rates. Fault planting and federal special cases in progress
- 11:02: First complete planted-fault run: 17 of 1,323 real faults missed by the proofs; county records linked to their rules
- 11:07: 51 federal special-case rules (385 rules in all); worked-amount theorems for every rule that shared a proof; make verify passes. Planted-fault rerun in progress.
