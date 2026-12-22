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
6. Test every paragraph against every rule in `rules`, not against the best one. If the rules differ, the entry has the fate of the weakest rule, and `note` names every rule with that fate. A condition of one rule never covers its yearly, quarterly or whole-dollar sibling.
7. Give every gap a `cause`: a short key for the one question that would close it, for example `futa-employer-test`. Gaps with the same missing question share the key. Report both counts, passages and causes.
8. Give every gap `"common": true` if a business with fewer than ten employees or a freelancer in Florida can meet it in an ordinary year, and say in `note` how.
9. An outside entry is only for a passage that changes who pays, on what, when or how much, and that no entry inside the section already decides. A definition gets the fate of the paragraph that uses it, in that paragraph's entry.

Rules 6 to 9 and the longer texts in the table of fates were added on December 22, 2026, after [review 013](../reviews/013-federal-ledgers.md) had compared two authors. The first eight ledgers were written before.

## The file

The lead adds the row for the section to `research/ledger/SECTIONS.tsv` before the author starts. The ledger is finished only when `python3 tools/ledger.py` reports no problem in it.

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
| `input` | the words of an input on the rule's page name this fact, or the number stands ready on a paper that the owner has (pay slip, Form W-4, invoice, profit statement); `where` is `Rule.input`, and `note` quotes the words or names the paper. "Taxable", "FUTA wages", "net profit" and the like do not name a fact. Test: the owner enters the number from the paper as it stands. If the tax is then wrong, the fate is `gap` |
| `condition` | a condition refuses it: the person in this paragraph, answering truthfully, must say no. `where` names the rule; `note` gives the first words of the condition. A general question ("the sale is taxable", "listed as taxable in the books") does not count |
| `other` | another rule covers it; `where` names that rule |
| `no effect` | it cannot change the amount of these rules; `note` says why, in one sentence about this paragraph (not "not relevant"). If the paragraph governs a payment that none of the rules computes, write "no rule computes this payment" and name the payment |
| `gap` | it can change the amount, and nothing asks for it; needs a `case` |
| `unclear` | two readings of the archived text give two amounts for the same facts, or the text that decides is not in the archive; `note` states both readings and amounts, or names the missing text. A fact that only the user knows is never `unclear`: it is an `input`, a `condition` or a `gap` |

At most 12 lines in one entry with `no effect`, unless it is a list whose items all fail for the same reason.

`python3 tools/ledger.py` checks the files. Finish with a message of at most 15 lines: paragraphs, count for each fate, the gaps with both amounts, the most serious first.
