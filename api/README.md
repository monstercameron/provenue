# HTTP API

Send JSON with `Content-Type: application/json` to `POST /_fw/rpc/{procedure}`.
`rules.list` takes `{}`, and `rules.explain` takes a rule name, such as
`{"rule":"FloridaBoatTax"}`. Both return the rule's inputs and recorded
conditions, including each condition's `id`, text, legal citation, quotation
and any branch selector.

## Evaluating a rule

Send the rule name in `rule`, arguments in `args` in the published input order,
and the selected labels for choice inputs in `choices`. Copy each applicable
question's `id` into `answers` as a key and set its value to `true` or `false`.

A condition ID is the lowercase hexadecimal SHA-256 digest of the exact UTF-8
question text from the registry. The digest preserves the association when a
question moves and requires a new answer when its wording changes. The
registry tests check that IDs are unique within each rule. Clients should use
the published IDs.

- Every applicable question needs an answer. A missing answer gives HTTP 422
  `condition_missing` and names the question. An applicable no gives HTTP 422
  `condition_failed` with the question and passage, even if another answer
  is missing. A JSON `null` as an answer value counts as no.
- The branch selectors tell which questions apply to the submitted arguments.
  A known ID on a closed branch may be omitted. If included, its value has
  no effect, even when it is false.
- A stale, surplus, or positional answer key gives HTTP 422
  `condition_unknown` and names the unknown keys. Fetch the current questions
  and ask for fresh answers when needed.
- For arithmetic alone, set `formulaOnly` to `true`. Answers are optional and
  their values do not affect the result. Any supplied IDs still have to belong
  to the rule.

`rules.eval` includes `value` in the rule's `unit`, the existing `formulaOnly`
flag, a `conditionStatus` and a notice in plain words.

| `conditionStatus` | `notice` |
|---|---|
| `conditions_satisfied` | All applicable recorded conditions were satisfied. |
| `no_conditions_recorded` | We have not recorded any condition for this rule. It can still have exceptions that nobody asks about here. |
| `formula_only` | Formula value only. This does not establish the tax. |

Example using the current question IDs for the $100,000 boat sale from review 010.

```sh
rpc=http://127.0.0.1:8080/_fw/rpc
curl -fsS --json '{"rule":"FloridaBoatTax"}' "$rpc/rules.explain" |
  jq '{rule: .rule.name, args: [10000000,1000,0],
       choices: {kind: "Sale or use"},
       answers: (.rule.conditions | map({key: .id, value: true}) | from_entries)}' |
  curl -fsS --json @- "$rpc/rules.eval"
```

## Request validation

`rules.eval`, `rules.explain`, `rules.list`, `areas.list` and
`freelancer.questions.v3` return HTTP 400 for unknown JSON fields or duplicate
object keys, including keys inside `answers` and `choices`. Field names are
case sensitive. The freelancer return reports duplicate inputs and unknown
question IDs through its own refusal response.

Older clients must replace positional answer keys with IDs from the current
rule description. Go clients must use `map[string]bool` for `EvalRequest.Answers`.
