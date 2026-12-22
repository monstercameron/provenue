# Task: repair the rules after the comparison with the blind lists

`research/facts/compare/N.json` lists what our rules do not ask, say or compute, although the law does. You repair the rules of the files named in your order. Find the entries by the rule's Go name (`fn := "..."` in `proofs/TaxKernel/`; some files build the name from parts).

**Read the passage before each repair.** The entries are leads, written quickly. The one who compared did not always reread the law around the quote. If the lead is mistaken or concerns another taxpayer, do not repair; note why.

Three kinds of repair, in this order of preference when more than one would do:

1. **Input or formula** (kind `W`, or an ordinary business would get a wrong amount and the missing fact is a number, a date, a year or a yes/no that changes the amount): change the rule in Lean, its theorem and its note. A rule with an amount that changes over time gets the year or period as an input, if the archive holds the other years' amounts; otherwise a
   condition states the dates for which the rule holds. All callers (`proofs/TaxKernel/Business`, `tax/`, `demo/`, `bench/`, `web/`) must still build. A theorem must fix the answer for every accepted input.
2. **Condition** (the fact decides whether the rule applies): an entry in `proofs/TaxKernel/Scope/<File>.lean`, for example `FederalExcise.lean` for `Federal/Excise.lean`, joined in `proofs/TaxKernel/Scope.lean`. One statement that a business owner can answer with yes or no, true when the rule applies, in plain words, at most about 30 words, with a citation and a
   verbatim quote of the passage. Merge related facts; at most about six conditions for one rule. If a list of exemptions is long, name the common ones and say "or another exemption of section X". Do not repeat a condition that the rule has.
3. **New rule**: only for something an ordinary business meets often. Otherwise list it as not done.

**Order of work.** First all conditions (they live in files of their own and disturb nobody). Then `git merge main` in your worktree: by then it should hold `proofs/Agreement/`, where each rule has a theorem that fixes its answer. If it does not yet, go on without. Then the inputs, formulas and new rules, with their statements in `proofs/Agreement/` changed first and the
rule after them: the statement is written from the passage, not from the rule. Add one test point per kind `W` entry (the input of the entry and the right amount) as a small theorem next to the rule.

Then remove from the rule's description what is now an input or a condition.

Record every entry in `research/facts/compare/answers-<your letter>.json`: `{"id", "what", "done": "input|condition|formula|rule|none", "why": "only for none"}`. Nothing may be left out silently.

Do not weaken a theorem to make a change easier. Do not change expected values of outside checks. If an outside check disagrees after a repair, investigate and write down who is right.

Checks before you finish: `make verify` without failure. Several agents share this machine, so every command that starts Lean (`lake`, `make proofs`, `make generate`, `make verify`) runs as `flock $HOME/.cache/provenue-tmp/lean.lock systemd-run --user --scope -q -p MemoryMax=9G ...`, with `TMPDIR` and `GOTMPDIR` set to a directory of your own under `$HOME/.cache/provenue-tmp`. Generated files are made by `make generate`, never edited. Commit in your branch after each file of rules; do not push. Commit messages end with
`Co-Authored-By: Claude Code <noreply@anthropic.com>`. No sub-agents. Do not read any `scratchpad` directory: an experiment is running there.

Final message, at most 25 lines: numbers per kind of repair, leads that were mistaken, every amount that is different now for the same facts, and what is not done.
