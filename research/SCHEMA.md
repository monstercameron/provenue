# Research record format

Each jurisdiction has `research/<jurisdiction>.json` (array of records) and `research/<jurisdiction>.md` (reading notes: what was
looked at, in what order, conflicts between sources, what could not be confirmed).

Record fields:
- `id` kebab-case, prefixed `fed-`, `fl-`, `mdc-`
- `name`, `jurisdiction` (federal|florida|miami-dade), `category` (payroll|income|sales|property|excise|transfer|fee|information|withholding)
- `imposed_on` who legally owes it; `collected_by`; `form`; `due`
- `applies_when` plain-English trigger; `not_when` main exemptions
- `effective` period the numbers cover (target: tax/calendar year 2026), and `next_change` if a known 2027 change exists
- `parameters` object: name -> {value, unit, source_index}
- `formula` exact arithmetic, in order, including where rounding happens
- `rounding` what the law/instructions say, or "law silent"
- `sources` array of {citation, url, archived_path (relative to law/), quote}. `quote` is VERBATIM text copied from the archived file
  (<= 300 chars) that states the rate/threshold. Whitespace may be normalised; words and numbers may not.
- `edge_cases` array; `worked_examples` array of {inputs, expected, source} ONLY from official publications
- `kernel` "yes" | "no" plus `kernel_reason` (no = needs facts/judgement a formula can't capture, or not relevant to ordinary businesses)
- `confidence` high|medium|low and `confidence_reason`
