# Implementation notes for review 010, findings 21–23

The ID is the SHA-256 digest of the exact text the registry gives the API.
A positional answer can move to a different question when a rule changes.
A permanent registry ID would survive a wording edit and would require a
separate version check. Using the text digest also makes wording edits
invalidate saved answers without changing the Lean registry. The tests
check that each ID is unique within its rule and that it survives insertion
and reordering.

For the single-rule and empty-request procedures, the pinned Go toolchain's
JSON decoder rejects repeated object names, including names that differ only
in their JSON escape spelling. It also checks field names exactly. The
freelancer return already refused duplicate inputs and unknown question
IDs through its own response. Business plan requests belong to the separate
business-layer repair.

A successful rule evaluation distinguishes satisfied recorded conditions, an
empty condition list, and formula-only evaluation. Known answers to closed
branches are harmless. An applicable no still gives the passage even if
another answer is missing.

## Before and after

The first run of `mise x -- go test ./server/... ./web/ui -run 'TestReview|TestConditions$'`
failed as intended. The $100,000 Florida boat purchase returned HTTP 200 and
605000 cents with surplus keys, with a duplicate whose last value was yes,
or with two partial answers objects. Reversing the duplicate values gave
HTTP 422 `condition_failed`. `FutaTaxYear` returned 600 cents with
`formulaOnly:false` and no notice.

Ran the native server with
`mise x -- go run ./cmd/provenue -addr 127.0.0.1:18080` and posted the raw
cases using `curl -sS -w '\n%{http_code}' --json "$body" "$rpc/rules.eval"`,
with `rpc=http://127.0.0.1:18080/_fw/rpc`. The boat arguments were
`[10000000,1000,0]` and `choices` was `{"kind":"Sale or use"}`.

| Request | Observed response |
|---|---|
| Boat with every current ID answered yes in reverse order | 200, 605000 cents, `conditions_satisfied` |
| Boat with one applicable answer missing | 422, `condition_missing`, names the missing question |
| Boat with one ID made from earlier wording | 422, `condition_unknown`, names that ID |
| Boat with the review's positional answers plus `99` or `-1` | 422, `condition_unknown`, names all the supplied positions |
| Boat with both orders of the contradictory duplicate or two partial `answers` objects | 400, `FW-RPC-BAD-REQUEST`, “malformed rpc input” |
| `FutaTaxYear` with arguments `[100000,0]` | 200, 600 cents, `no_conditions_recorded` and “No conditions recorded for this rule.” |
| Boat with `formulaOnly:true` | 200, 605000 cents, `formula_only` |

Posting repeated `rule` keys to `rules.explain` and repeated fields to
`areas.list` also returned 400. The rendered page fetched with
`curl -fsS http://127.0.0.1:18080/rules/FutaTaxYear` said “No conditions
recorded for this rule.”

`mise x -- go test ./api/... ./server/... ./web/...` passed.
`GOOS=js GOARCH=wasm mise x -- go build ./web/...` passed.
Finding 24 remains open for the business pages.
