# External verification set

Expected results that come from outside this project, in the format of `research/ORACLE_FORMAT.md`. They were collected by an agent that did
not read `proofs/`, `kernel/` or `tax/`. No expected value was adjusted to match any output of this project.

| Folder | What the expected values are | Independence |
|---|---|---|
| `irs-p15t-wage-bracket/` | every cell of the 2026 IRS wage bracket tables | computed and printed by the IRS |
| `irs-p15t-percentage/` | column C of every 2026 IRS percentage method table | computed and printed by the IRS |
| `official-examples/` | examples and table rows in IRS, Treasury, Florida and Miami-Dade documents | each row cites an archived passage |
| `policyengine-us/`, `tax-calculator/` | outputs of two open-source tax models on one shared grid of 2026 households | written by two other teams from the same law |
| `sara/` | the SARA dataset (Johns Hopkins) | written by researchers; simplified, old statutes |
| `lexifina-us-coverage/` | Florida cases of a published case set | figures worked by the team whose model they test |

```
python3 bench/external/check.py              # format of every case, counts per source and topic
python3 bench/external/compare_software.py   # the two packages against each other; marks disputed cases
```

The [comparison report](../compare/REPORT.md) counts the federal income tax schedule rows and the Miami-Dade levies for which the collector recovered the tax roll by dividing another published levy by its rate. The Tax-Calculator edge cases use the same calculator version as the main grid and cover threshold and fractional-cent inputs.

Fields beyond the format file: `quantity` names what the expected amount is; `quote` is the source sentence; `derivation` says how the amount
follows when it is not printed in the quote; `disputed` marks a case on which two independent packages disagree, with the other answer. Do not
count a disputed case as a pass or a failure before the legal question is settled.

`cache/` holds downloaded software and datasets and is not in the repository.
