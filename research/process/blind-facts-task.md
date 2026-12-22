# A blind list of facts for each tax rule

A program computes many small tax rules for a business in Miami-Dade County, Florida, for 2026 (and 2027 where already published). An outside check found that such rules are often right in their arithmetic and wrong in their **scope**: a condition, an exception or a fact of the law is missing. You are the second reader. You see the name of each rule and its
citation (`RULES.json`), and the archive of the law (`law/`, listed in `law/MANIFEST.tsv`; do not change anything there). You do not see the program, and you must not look for it: do not open anything outside this directory and `law/`.

For **each** entry write one object to `FACTS.json` (an array; same `id`):

```json
{"id": "...",
 "amount": [{"fact": "one plain sentence: a fact or number the user must know because it changes the amount", "cite": "...", "file": "path in law/", "quote": "short verbatim words"}],
 "conditions": [{"statement": "a yes-or-no statement that must be true for this tax, rate or credit to apply at all", "cite": "...", "file": "...", "quote": "..."}],
 "exceptions": [ ... same shape as conditions: who or what is exempt or treated differently ... ],
 "payer": "who owes it, who collects it",
 "period": "per payment, month, return, year, transaction; what is added up over what",
 "dates": "effective and end dates that matter for 2026 and 2027",
 "rounding": "what the law or form says about rounding, or 'silent'",
 "two_readings": ["places where the text allows two readings, with both"],
 "missing_from_archive": ["passages you would need and that law/ does not contain"]}
```

- Read the cited passage **and its neighbours**: the definitions, the next subsections, "except as provided in", the regulation or form instructions if they are in the archive. That is where missing conditions hide.
- Only what matters for a real business user. Leave out what holds for every tax (such as "the taxpayer must file"). Two to eight entries per list are usual; an empty list is fine.
- Quotes are copied from the file, at most about 25 words. Paraphrase only in `fact` and `statement`.
- Before you finish, check with a small script that every quote is in its file (compare after collapsing white space) and that every id is present.

Work through all entries; do not sample. In your last message say how many rules you covered, and list the ten conditions that a program is most likely to have missed.
