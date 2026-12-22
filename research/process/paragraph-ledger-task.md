# Order: a ledger of every paragraph

**Why.** In seven rounds, readers drew 175 theorems and found 44 false as statements about the law, about the same share each time. Repairing what a round finds does not lower the share, because the next reader
thinks of another exception. A list made from memory has no end that one could check. A list that goes through the text of the law has one: the last paragraph.

**What.** For one section of the law and the rules that rest on it, write down for every paragraph what becomes of it. A script checks that no paragraph is missing. It cannot check that an entry is right.

## Rules for the author

1. Read the section in `law/` from the first line to the last. Then read the rules: inputs, conditions and description in `kernel/registry_gen.go`, the formula in `kernel/*_gen.go`.
2. **Do not open** `research/theorem-checks/`, `research/facts/`, `research/reviews/`, `devlog/` or `proofs/AMBIGUITIES.md`. They name known gaps. Your ledger is compared with them afterwards, to measure how many a ledger finds.
   Do not search for known gaps in commit messages either.
3. Follow a reference out of the section when it can change who pays, on what, when or how much, and add an entry for the passage it leads to.
4. A gap needs a case: the facts, the arguments of the rule, what the rule gives (run the Go kernel) and what the law gives. All conditions of the rule must be answered with yes, truthfully, in your case. If a condition already catches it, it is no gap.
5. Change nothing except your ledger files. You repair nothing.

## The file

`research/ledger/SECTION.json`, for example `usc-3402.json` or `fl-212.08.json`:

```json
{"section": "IRC 3402", "source": "federal/usc/sections/s3402.txt", "first": 1, "last": 214,
 "rules": ["FederalIncomeTaxWithheld"],
 "entries": [
  {"lines": [1, 4], "what": "duty to withhold by tables", "fate": "formula", "where": "FederalIncomeTaxWithheld", "note": ""},
  {"lines": [90, 96], "what": "…", "fate": "gap", "where": "FederalIncomeTaxWithheld", "note": "…",
   "case": {"facts": "…", "rule": "FederalIncomeTaxWithheld", "args": [0], "gives": "$0.00", "law": "$0.00", "quote": "words of the passage"}}],
 "outside": [ {"cite": "…", "source": "…", "quote": "…", "fate": "…", "where": "…", "note": "…"} ]}
```

`first` and `last` are the lines of the archived file that hold the section, without editorial notes after it. The ranges in `entries` follow each other without a hole and cover `first` to `last`.

| `fate` | Meaning |
|---|---|
| `formula` | the rule computes it; `where` names the rule |
| `input` | an input asks for it; `where` is `Rule.input` |
| `condition` | a condition of the rule excludes it; `where` names the rule and `note` gives the first words of the condition |
| `other` | another rule covers it; `where` names that rule |
| `no effect` | it cannot change the amount of these rules; `note` says why, in one sentence about this paragraph (not "not relevant") |
| `gap` | it can change the amount, and nothing asks for it; needs a `case` |
| `unclear` | the text does not settle it; `note` says what would |

At most 12 lines in one entry with `no effect`, unless it is a list whose items all fail for the same reason.

`python3 tools/ledger.py` checks the files. Finish with a message of at most 15 lines: paragraphs, count for each fate, the gaps with both amounts, the most serious first.
