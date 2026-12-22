# Ledgers

One file for each section of the law that has been read paragraph by paragraph: what became of every line. The [order](../process/paragraph-ledger-task.md) explains the format. `python3 tools/ledger.py` checks that no line is missing.
It cannot check that an entry is right.

- `SECTIONS.tsv` fixes which lines a ledger has to cover, so an author cannot shorten a section. A new ledger needs a row there, written by somebody else.
- `go test ./bench/ledger` runs the case of every open gap. After a repair, the entry gets `"repaired": "what was changed"`; its case stays as history and no longer runs.
- [RECALL.md](RECALL.md): how many known gaps the ledgers found, and how many of their entries a reviewer confirmed.
