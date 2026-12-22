# PSL Tax-Calculator, tax year 2026

**What it is.** An open-source model of federal individual income and payroll taxes (https://github.com/PSLmodels/Tax-Calculator). Version 6.8.5 on
Python 3.12. Licence CC0 1.0. The 2026 parameters were read from the package and match the published 2026 amounts for the wage base ($184,500), the
standard deduction and the rate brackets.

**Independence.** Written by another team, separately from PolicyEngine-US.

**Calls.** `Calculator(policy=Policy(), records=Records(data, start_year=2026, gfactors=None, weights=None))`, `calc_all()`, `array(variable)`:
`ptax_was` (employee plus employer FICA of all earners), `ptax_amc` (Additional Medicare Tax), `setax`, `c04800` (taxable income), `taxbc` (tax before
credits), `qbided` (section 199A deduction). Same households as `../policyengine-us/`.

**Limits.** Annual only, no withholding, no FUTA, no state taxes, no tax table lookup (rate schedule only).

## Where the two packages disagree

`../compare_software.py` compares 3,528 results. FICA, Additional Medicare Tax, self-employment tax and income tax without business income agree on
every household. They disagree on 28 of 636 households with a section 199A deduction, which gives 84 disputed cases in each source (deduction, taxable
income and tax). All 28 are specified service businesses with taxable income inside or above the phase-out range:

- Tax-Calculator gives the new $400 minimum deduction of section 199A(i);
- PolicyEngine-US gives $0 above the range, and inside it applies the $1,000 income test to the reduced income.

Section 199A(i)(2) asks for $1,000 of income from an "active *qualified* trade or business". Section 199A(d)(1)(A) says a specified service business is not
a qualified trade or business, except to the extent paragraph (3) allows below or inside the range. On that text PolicyEngine-US appears to be right.
This is a reading of the statute, not a ruling, and both outputs are left as they are.

**Regenerate** (from the repository root):

```
uv venv -p 3.12 bench/external/cache/tc && uv pip install -p bench/external/cache/tc taxcalc==6.8.5
bench/external/cache/tc/bin/python bench/external/tax-calculator/generate.py && python3 bench/external/compare_software.py
```
