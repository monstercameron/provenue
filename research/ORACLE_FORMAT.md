# External test cases

Cases come from people other than us. Whoever collects them must not read `proofs/`, `kernel/` or `tax/`, so an expected value can never be bent
towards our output.

`bench/external/<source>/cases.jsonl`, one JSON object per line:

- `id` unique within the source
- `topic` one of: `fed-withholding`, `fica`, `self-employment`, `futa`, `corporate-income`, `individual-income`, `aca-4980h`, `fl-sales`, `fl-corporate`,
  `fl-reemployment`, `fl-docstamp`, `property`, `other`
- `inputs` object with plain names and natural units (`"wages_usd": "1234.56"` as decimal strings, never floats)
- `expected_usd` decimal string
- `tolerance_usd` decimal string and `tolerance_why` (why the source itself is not exact to the cent; "0" if exact)
- `year` tax year of the numbers
- `source`, `locator` (page, table and row; or program version and call)

Next to it: `README.md` (what the source is, how independent it is, licence, how to regenerate) and the script that produced the cases.
Third-party software and datasets are downloaded to `bench/external/cache/` (not committed) unless the licence allows redistribution.
