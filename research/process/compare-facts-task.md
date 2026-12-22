# Task: compare the blind lists of facts with our rules

You compare; you do not repair. Your files are named in your order (`research/facts/N.json`). Each holds, per tax rule, what an independent reader found in the law: facts that change the amount, conditions, exceptions, doubtful passages, missing documents.

For each rule read (a) its entry, (b) our rule: the Lean source under `proofs/TaxKernel/` (find it by its name; inputs, their descriptions, conditions with their passages, the formula) and what calls it: `proofs/TaxKernel/Business/` (plans), and (c) the law in `law/` wherever the two seem to differ. The quoted words are only a lead: read the passage around them.

Give each fact, condition and exception one letter:
- `C` covered: an input, a condition with its passage, or the formula takes care of it.
- `D` in a description or comment only: the program tells nobody. Must become an input or a condition.
- `M` missing: nowhere in our rule, and a business in the rule's audience could be affected.
- `W` wrong: our rule gives a wrong amount or a wrong yes/no for an input that it accepts without a warning. Give the input, our result (run the Go function), the right result, and the passage.
- `O` outside: it belongs to another rule or another taxpayer, or the lead is mistaken. One short reason.

Judge strictly in both directions. An exception that only a different kind of taxpayer meets is `O`, not `M`. A fact that our rule covers in other words is `C`.

Write `research/facts/compare/N.json` for each input file: a list of `{"id", "counts": {"C":..,"D":..,"M":..,"W":..,"O":..}, "open": [{"kind":"D|M|W","what":"one plain sentence","file":"law/...","quote":"verbatim words from that file","repair":"input|condition|formula|new rule: one sentence","weight":"high|medium|low", "input":"", "ours":"", "right":""}]}` (the last three only for `W`). `weight` is high when an ordinary small or medium business would get a wrong amount without noticing; low when the case is rare. Merge facts that need the same repair into one entry.

Every rule of the file must have an entry. Do not change any other file, do not commit, and do not run `lake` or `make` (memory is short); `mise x -- go run`/`go test` of a small program in a directory of your own under `$HOME/.cache/provenue-tmp` is fine, delete it afterwards. Set `TMPDIR` and `GOTMPDIR` to that directory.

Final message, at most 25 lines: totals per letter, every `W` in one line, the ten heaviest `D`/`M`, and what you did not manage to read.
