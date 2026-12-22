# Worked examples in official publications

**Source.** Numerical examples printed by the IRS and Treasury (Publications 15, 15-A, 15-B, 225, 334, 463, 505, 510, 517, 541, 542, 587 and 926,
form instructions, Treasury regulations, the rate tables of Rev. Proc. 2025-32), the Florida Department of Revenue (brochures, return
instructions, Florida Administrative Code) and Miami-Dade County (Property Appraiser's table of taxes levied, adopted budget). All documents are in
`law/`; `locator` gives the page or text line. Government works.

**How it was made.** The examples were read and typed in by hand (`examples_*.py`). `generate.py` then looks for each quote in the archived
document and finds the page itself. It stops if a quote is missing, or if the expected amount is not inside the quote and no `derivation` is given.
This guards against invented numbers. It does not guard against a wrong reading of the facts into `inputs`.

**Read before use.**

- `year` is the year whose rules the example uses, and many are not 2026. The amounts that depend on the year are in `inputs` where the
  example states them. Do not run a 2025 example through 2026 parameters.
- `quantity` says what the amount is; several cases can share the same facts.
- **Property tax levies are partly derived.** The Property Appraiser prints two levies (rolled-back and adopted rate) for the same tax roll but not
  the roll. The roll is recovered from the first and used to predict the second, so these 39 cases test rate times value and rounding, not the
  valuation. All 39 agree within the stated tolerance.
- **The county's own example does not add up exactly.** The budget prints $1,432 for the county total on $150,000 of value at 9.5544 mills; the exact
  product is $1,433.16. The total of all lines is printed as $2,533; the exact product is $2,534.75. The printed totals add separately rounded
  lines. They are kept as printed, with a wider tolerance and the reason.

**Not covered.** Depreciation examples of Publication 946, most examples in Publication 541, estimated tax penalty examples of Forms 2210 and 2220, and
the examples in 26 CFR 1.1411, 1.170A-11, 1.45R and 1.6655-4. The Social
Security Administration's site refused the script (HTTP 403 for EN-05-10022 and EN-05-10003); its only document used is the Federal Register notice of the
2026 wage base.

**Regenerate.** `python3 bench/external/official-examples/generate.py`
