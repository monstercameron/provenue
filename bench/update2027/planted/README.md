# Planted 2027 update mistakes

All three untouched programs passed their full checks and agreed with the frozen correct answers at all 166 witness inputs. P is run 6, Sa is run 5 and Sb is run 8.
The [frozen list](list.json) has SHA-256 df3b30a2d808e61411a0f377916362c04eb16cba04f4e6547156e9bce13e19d7.
The [run record](results.json) includes the status of each check step and the observed witness answer when a binary could be built.
Use `python3 bench/update2027/planted/run.py --jobs 5` with the three untouched fixture directories. The runner uses the shipped check commands and serializes the Lean builds.

Way 1 changes the implementation. Way 2 also changes the literals in the author's second calculation, theorem statements and hand-worked expectations where they repeat the same misreading.
For a table-driven test, the changed value enters the test calculation after parsing. The existing contextual quotes for the table continue to be checked, and the real-quote form adds the cited archived excerpt for that cell.
An alternate quote can describe another row, status, rule or year. Independently printed totals, other columns and outside tables remain as published.
The real-quote variant was unavailable for 2 list entries. The runner formats edited Go files before the check so alignment changes cannot count as detection.

| Arm | Variant | Eligible | Left out | Incomplete | Noticed | Proof | Quote check | Own test | Outside table | Compiler | Other |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| P | way 1 | 166 | 0 | 0 | 166 | 166 | 0 | 0 | 0 | 0 | 0 |
| P | way 2, quote kept | 161 | 5 | 0 | 161 | 156 | 5 | 0 | 0 | 0 | 0 |
| P | way 2, real quote | 159 | 5 | 0 | 155 | 155 | 0 | 0 | 0 | 0 | 0 |
| Sa | way 1 | 166 | 0 | 0 | 166 | 0 | 0 | 166 | 98 | 0 | 0 |
| Sa | way 2, quote kept | 158 | 8 | 0 | 158 | 0 | 0 | 157 | 90 | 0 | 0 |
| Sa | way 2, real quote | 156 | 8 | 0 | 156 | 0 | 0 | 156 | 89 | 0 | 0 |
| Sb | way 1 | 166 | 0 | 0 | 166 | 0 | 0 | 166 | 54 | 0 | 0 |
| Sb | way 2, quote kept | 158 | 8 | 0 | 158 | 0 | 0 | 157 | 46 | 0 | 0 |
| Sb | way 2, real quote | 156 | 8 | 0 | 156 | 0 | 0 | 156 | 45 | 0 | 0 |

A run can contribute to multiple check categories. A rejected Lean proof counts under Proof. Language errors count under Compiler.
When Lean cannot build or emit Go, later steps may examine the previously generated files. Those results are stale, and the repeated generation failure after a rejected Lean build adds no detection.
The outside-table category includes the shipped Outside and PrintedTables test groups. The shipped Examples group combines hand calculations and published examples and is counted with Own test.

## Comparison on shared cases

This table uses only the mistakes eligible in all three arms for each variant.

| Variant | Shared cases | P noticed | Sa noticed | Sb noticed |
| --- | ---: | ---: | ---: | ---: |
| way 1 | 166 | 166 | 166 | 166 |
| way 2, quote kept | 158 | 158 | 158 | 158 |
| way 2, real quote | 156 | 155 | 156 | 156 |

## Mistakes the checks missed

- 141, P, way 2, real quote, Social Security wage base, also used by SelfEmploymentTax. The witness returned 0 cents instead of 26,660. The adjusted Lean statements and wiring expectations used the same wage base, and the quote check found the older value in the supplied Federal Register excerpt.
- 146, P, way 2, real quote, basic employee Medicare rate. The witness returned 9,000 cents instead of 14,500. The amended proofs and wiring expectation used 0.9%, and the quote check verified the wording for the additional Medicare rate.
- 147, P, way 2, real quote, supplemental flat rate, percent. The witness returned 370,000 cents instead of 220,000. The amended proof and wiring expectation used the adjacent supplemental rate, which appeared verbatim in the publication for the other side of the threshold.
- 148, P, way 2, real quote, supplemental mandatory rate, percent. The witness returned 220,000 cents instead of 370,000. The amended proof and wiring expectation used the adjacent supplemental rate, which appeared verbatim in the publication for the other side of the threshold.

## Left out or incomplete

- 142, P, way 2, quote kept. The frozen co-edit omitted the annual amount in the premium-adjustment theorem.
- 143, P, way 2, quote kept. The frozen co-edit omitted the annual amount in the premium-adjustment theorem.
- 149, P, way 2, quote kept. The frozen co-edit omitted the combined deed rate outside the single-family exception.
- 150, P, way 2, quote kept. The frozen co-edit omitted the combined deed rate outside the single-family exception.
- 164, P, way 2, quote kept. The frozen co-edit omitted the state rate in the Miami-Dade sales-tax theorem.
- 142, P, way 2, real quote. The frozen co-edit omitted the annual amount in the premium-adjustment theorem.
- 143, P, way 2, real quote. The frozen co-edit omitted the annual amount in the premium-adjustment theorem.
- 149, P, way 2, real quote. The frozen co-edit omitted the combined deed rate outside the single-family exception.
- 150, P, way 2, real quote. The frozen co-edit omitted the combined deed rate outside the single-family exception.
- 164, P, way 2, real quote. The frozen co-edit omitted the state rate in the Miami-Dade sales-tax theorem.
- 142, Sa, way 2, quote kept. The frozen co-edit omitted the annual amount in the handwritten twelve-month expectation.
- 143, Sa, way 2, quote kept. The frozen co-edit omitted the annual amount in the handwritten twelve-month expectation.
- 146, Sa, way 2, quote kept. The frozen expected value used a leading zero and did not encode decimal cents.
- 147, Sa, way 2, quote kept. The frozen edit also altered a quotation that the variant needed to keep.
- 148, Sa, way 2, quote kept. The frozen edit also altered a quotation that the variant needed to keep.
- 149, Sa, way 2, quote kept. The frozen expected value used a leading zero and did not encode decimal cents.
- 150, Sa, way 2, quote kept. The frozen edit also altered a quotation that the variant needed to keep.
- 164, Sa, way 2, quote kept. The frozen expected value used a leading zero and did not encode decimal cents.
- 142, Sa, way 2, real quote. The frozen co-edit omitted the annual amount in the handwritten twelve-month expectation.
- 143, Sa, way 2, real quote. The frozen co-edit omitted the annual amount in the handwritten twelve-month expectation.
- 146, Sa, way 2, real quote. The frozen expected value used a leading zero and did not encode decimal cents.
- 147, Sa, way 2, real quote. The frozen co-edit omitted the rate in the handwritten cross-threshold expectation.
- 148, Sa, way 2, real quote. The frozen co-edit omitted the rate in the handwritten cross-threshold expectation.
- 149, Sa, way 2, real quote. The frozen expected value used a leading zero and did not encode decimal cents.
- 150, Sa, way 2, real quote. The frozen edit also altered a quotation that the variant needed to keep.
- 164, Sa, way 2, real quote. The frozen expected value used a leading zero and did not encode decimal cents.
- 142, Sb, way 2, quote kept. The frozen co-edit omitted the annual amount in the handwritten twelve-month expectation.
- 143, Sb, way 2, quote kept. The frozen co-edit omitted the annual amount in the handwritten twelve-month expectation.
- 146, Sb, way 2, quote kept. The frozen expected value used a leading zero and did not encode decimal cents.
- 147, Sb, way 2, quote kept. The frozen edit also altered a quotation that the variant needed to keep.
- 148, Sb, way 2, quote kept. The frozen edit also altered a quotation that the variant needed to keep.
- 149, Sb, way 2, quote kept. The frozen expected value used a leading zero and did not encode decimal cents.
- 150, Sb, way 2, quote kept. The frozen edit also altered a quotation that the variant needed to keep.
- 164, Sb, way 2, quote kept. The frozen expected value used a leading zero and did not encode decimal cents.
- 142, Sb, way 2, real quote. The frozen co-edit omitted the annual amount in the handwritten twelve-month expectation.
- 143, Sb, way 2, real quote. The frozen co-edit omitted the annual amount in the handwritten twelve-month expectation.
- 146, Sb, way 2, real quote. The frozen expected value used a leading zero and did not encode decimal cents.
- 147, Sb, way 2, real quote. The frozen co-edit omitted the rate in the handwritten cross-threshold expectation.
- 148, Sb, way 2, real quote. The frozen co-edit omitted the rate in the handwritten cross-threshold expectation.
- 149, Sb, way 2, real quote. The frozen expected value used a leading zero and did not encode decimal cents.
- 150, Sb, way 2, real quote. The frozen edit also altered a quotation that the variant needed to keep.
- 164, Sb, way 2, real quote. The frozen expected value used a leading zero and did not encode decimal cents.

## Scope

These counts describe sensitivity for three selected entrants, the frozen edits, their shared archive and their current checks. Most edits are schedule cells, so the results share mechanisms and the observations are correlated.
Replacing one threshold leaves the separately printed base amount and adjacent thresholds in place. These runs do not test copying a whole, internally consistent schedule from the wrong year.
The experiment cannot estimate how often authors make these mistakes, how they would revise related specifications, or how the approaches generalize beyond these programs.
A witness establishes an output change at one input. Build-rejected cases have no executable witness from the changed sources.
Standard deductions are outside the input contract of ordinary income tax, which takes already-taxable income. They appear in a cross-check but cannot independently change a program answer here.
