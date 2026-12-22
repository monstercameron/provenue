# PolicyEngine-US, tax year 2026

**What it is.** An open-source tax and benefit model of the United States (https://github.com/PolicyEngine/policyengine-us). Version 2.239.25 with
policyengine-core 3.49.38, on Python 3.12. Licence AGPL-3.0: the software is not in this repository, only numbers it computed.

**Independence.** Written by another team from the same statutes and IRS figures. Agreement can still hide a shared misreading.

**Calls.** `Simulation(situation=...).calculate(variable, 2026)`; the variable is in each case's `locator`. The households come from
`../software_grid.py` (1,458 households, dense around the thresholds, state FL). Outputs are recorded as they came.

| Quantity | Variable |
|---|---|
| Social Security and Medicare, employee and employer | `employee_social_security_tax`, `employer_social_security_tax`, `employee_medicare_tax`, `employer_medicare_tax` |
| Additional Medicare Tax on the return | `additional_medicare_tax` |
| FUTA after the full state credit (0.6%) | `employer_federal_unemployment_tax` |
| Florida reemployment tax at the initial rate (2.7%) | `fl_employer_state_unemployment_tax` |
| Self-employment tax | `self_employment_tax` |
| Taxable income, tax before credits, section 199A deduction | `taxable_income`, `income_tax_before_credits`, `qualified_business_income_deduction` |

**Limits.**

- It computes in 32-bit floating point. The tolerance is 2 cents plus 5e-7 of gross income for that reason.
- Everything is annual: no pay periods, no cent rounding per paycheck, no withholding tables. Additional Medicare Tax is the amount on the return, not
  the employer's withholding above $200,000.
- Income tax is computed from the rate schedule. A return below $100,000 of taxable income uses the IRS Tax Table, which differs by a few dollars.
- No corporate income tax, 4980H, documentary stamp or property tax was found among the variables searched, so none is tested here.
- 84 cases are `disputed`; see `../tax-calculator/README.md`.

**Regenerate** (from the repository root):

```
uv venv -p 3.12 bench/external/cache/pe && uv pip install -p bench/external/cache/pe policyengine-us==2.239.25 policyengine-core==3.49.38
bench/external/cache/pe/bin/python bench/external/policyengine-us/generate.py && python3 bench/external/compare_software.py
```
