# How the results are tested

| Folder | Question | Command | Result |
|---|---|---|---|
| `external/` | What do others say the tax is? 27,071 cases collected by an agent that could not see the kernel | none; the cases are data | [README](external/README.md) |
| `compare/` | Does the kernel agree with them? | `make compare` | [REPORT.md](compare/REPORT.md) |
| `control/` | What does ordinary code for the same rules look like? Two versions, written without seeing the proofs or each other | `go test ./bench/control/...` | [SPEC.md](control/SPEC.md) |
| `differential/` | Do the kernel and the two versions ever differ? 18 functions, a million points each | `go run ./bench/differential -n 1000000` | [RESULTS.md](differential/RESULTS.md) |
| `mutation/` | If someone breaks the code, does anything notice? | see below | [RESULTS.md](mutation/RESULTS.md), [first run](mutation/RESULTS-first-run.md) |

Planted faults (the first command takes about 40 minutes with seven workers and needs up to 13 GB of memory):

```sh
python3 bench/mutation/lean.py -j 7 -max 120                                   # the proved rules
python3 bench/mutation/ledger.py                                               # wrong ledgers (research/ledger/)
python3 bench/mutation/constants.py                                            # the numbers from the law
go run ./bench/mutation/gomut -h                                               # the two conventional versions
python3 bench/mutation/table.py                                                # write RESULTS.md
```
