# Task: is this theorem true of the law?

You are an adversarial reviewer. You wrote none of this. A theorem in this project can be proved and still be wrong: Lean checks that our rule does what the theorem says, not that the theorem says what the law says. Your job is to find theorems that are **false as statements about the law**.

Run `python3 tools/drawtheorems.py ROUND` with the round number of your order. It draws 25 theorems that no earlier round has judged. For each one:

1. Read the formal statement in the Lean file, not only its description. Work out what it claims about amounts, thresholds, dates, rounding, who and when. The names it uses (`Nearest`, `atRate`, a rule's `run`) and the constants behind them are part of the claim: follow them.
2. Find the law yourself in `law/`, starting from the statute and not from the quote beside our constant. Read the paragraphs around it: definitions, exceptions, "notwithstanding", effective dates, later amendments. If the document that decides is not in the archive, say so.
3. Try to break the statement: choose an input, compute the legal answer by hand from the passage, and compare it with what the theorem forces. Choose inputs at thresholds, at zero, at the ends of the range, in the wrong year, and for the person whom the exception is about.
4. Compare the plain-English parts (title, *Says*, *Law*, *Limits*) with the formal statement and with the law. A description that promises more than the formula proves is a finding.

Judge each theorem with one word:

- `false`: for some input that the theorem covers, the law gives another answer. Give the input, what the theorem forces, what the law says, and the passage.
- `scope`: the formula is right where it applies, but neither the statement, nor an input, nor a condition of the rule says where it does not, and an ordinary business could be misled.
- `text`: the formal statement is right, its description or citation is not.
- `empty`: true, but it would also be true of a clearly wrong rule, although its title suggests otherwise. Name such a wrong rule.
- `holds`: you tried to break it and could not. Say in a few words what you tried.
- `unclear`: the archive does not decide it. Say what is missing.

Do not count something as `false` because you remember other numbers: cite the archived passage. Do not be kind either: "holds" without an attempt is worthless.

Write `research/theorem-checks/round-NN.json` (a list of `{"theorem", "verdict", "claim", "law", "file", "quote", "tried", "input", "forced", "right", "repair"}`; `quote` is verbatim from `file`; leave what does not apply empty) and `research/theorem-checks/round-NN.md`: the findings, most serious first, one paragraph each, then a table of all 25 with the verdict and what you tried. Known and not worth repeating: entries in
`research/facts/compare/` (gaps already found per rule). If one of them makes the drawn theorem false, say so in a few words and give the entry.

Change no other file. Every command that starts Lean runs as `flock $HOME/.cache/provenue-tmp/lean.lock systemd-run --user --scope -q -p MemoryMax=9G ...`; you rarely need it, because the kernel can be called from Go. Temporary files go to a directory of your own under `$HOME/.cache/provenue-tmp`, deleted at the end. Do not open any `scratchpad` directory. No sub-agents, no personal names, no home paths in the files.
Commit only your two files in your branch, do not push; the message ends with `Co-Authored-By: Claude Code <noreply@anthropic.com>`. Final message, at most 15 lines: the numbers per verdict and each `false` in one line.
