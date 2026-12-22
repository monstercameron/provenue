# Notes on the federal excise rules

Written 2026-12-22 while implementing `proofs/TaxKernel/Federal/Excise.lean` (36 rules) and `proofs/TaxKernel/Federal/Alcohol.lean` (10 rules).
This is a research project, not tax advice. "Record" means an entry in `research/federal.json`.

## Where a record disagrees with, or omits something from, the archived law

| Record | What the record says | What the archive says | What the rule does |
|---|---|---|---|
| fed-indoor-tanning | the regulation gives no fraction for a price that includes the tax | 26 CFR 49.5000B-1(g), Example 1(ii) prints "$1.36 ($15.00 × 10%/110%)" | follows the example |
| fed-heavy-highway-vehicle-use | half-up rounding misses 110 of 242 logging amounts in Form 2290 | true only for one half-up rounding of the exact 75%. Rounding half-up twice misses 94; dropping the fraction of the exact amount misses 44; half-up on the full tax, then dropping the fraction of 75% misses none | uses the last; all 528 printed amounts agree |
| fed-fuel-inland-waterways | always $0.291 a gallon | IRC 4042(b)(3): the 0.1 cent part does not apply if that tax was already paid on the fuel. Form 720 has two lines, No. 64 at $.29 and No. 125 at $.001 | an input says whether the 0.1 cent was already paid |
| fed-tobacco-occupational | a yearly amount only | IRC 4901(b) and 27 CFR 40.31(a): in the first year the tax is prorated from the month of starting through June | months are an input |
| fed-superfund-petroleum | $0.18 a barrel | Rev. Proc. 2025-32, sec. 4.45 prints $0.27, which contains the 9-cent oil spill rate that has expired (IRC 4611(f)(2)); Form 6627 instructions use $0.18 | $0.18 |

## Conflicts between official sources

- **Wagering occupational tax.** The month table of Form 11-C drops fractions of a cent (416.66, 291.66, 29.16). IRC 6313 says to round halves up, and Form 2290 does.
- **Ozone-depleting chemicals.** For carbon tetrachloride and methyl chloroform the IRS prints 21.225 and 1.925; the statutory base rate × factor is exactly 21.23 and 1.93. The rule follows the statute. The other nine printed rates agree.
- **Alternative fuel.** The liquefied natural gas example in the instructions rounds gallon equivalents before applying the rate ($1,421.06; without that step $1,421.05). No text states the step.
- **Pipe tobacco.** IRC 5701(f) reads "$2.8311 cents per pound" in the Code. 27 CFR 40.25a prints $2.8311 per pound, which the rule cites.
- **Outdated text in the archived regulations.** 26 CFR 48.4121-1 (coal, 50 cents and 2%), 26 CFR 44.4411-1 (wagering, $50), 26 CFR 48.4064-1 (older gas guzzler amounts) and 27 CFR 24.278 (the
  wine credit before the 2017 law) no longer match the statute. The rules follow the statute.
- **Spelling.** IRC 4661 prints "Napthalene". IRC 5001(c)(1)(B) prints a stray "of 1" with the footnote "So in original".

## Points of interpretation

- **Quantity rounding differs by product.** Wine is rounded to a tenth of a gallon by IRC 5041(d), five hundredths up. Beer is rounded to two decimals of a barrel for each day (27 CFR 25.156, 25.157). Spirits are
  accepted in hundredths of a proof gallon; the regulations record tenths, which is a subset.
- **Yearly tiers.** Spirits, beer and the wine credit take the quantity of the whole calendar year. A return period is the difference between two year-to-date values. The limits are per controlled group.
- **Importers** pay the full rate at entry and claim the reduction as a refund. The rules for spirits and beer have a choice for that. `WineTax` is the gross amount.
- **Wine after credit** is proved for one tax class. The law does not say which class uses up the first 30,000 gallons when a producer makes several.
- **Small brewer cliff.** Producing more than 2,000,000 barrels takes the $3.50 rate away from the first 60,000: $750,000 (theorem `beer_cliff`).
- **Large cigars.** The regulation prints a break-even price of $763.222 per thousand. Rate and cap give 763.2227..., so the printed figure is a truncation. For a price in whole cents the two agree.
- **Tires.** The law does not say how to treat part of 10 pounds of load capacity. The rule taxes it in proportion; a theorem bounds the difference from ignoring it.
- **Buses.** The 7.3-cent rate leaves out the 0.1-cent LUST tax, which IRC 4041(d)(1) adds unless it was paid at the rack.
- **Added beyond the records:** the heavy truck parts tax (IRC 4051(b)) and the value method for imported products containing ozone-depleting chemicals.

## Not modelled

- Weight increases of a heavy vehicle during the period (26 CFR 41.4481-1(c)(3)).
- Cigarettes, papers and tubes longer than 6 1/2 inches: the user must convert them to a count first.
- Splitting a price that bundles tanning with other services.
- The credit ordering for a winery with several tax classes.
- `fed-superfund-imported-substances`: marked kernel "no" in the record, skipped.

## Checks run

| Check | Result |
|---|---|
| Quote in archived file, number in quote, conversion equal to the value (functions of `tools/lawcheck.py`) | 222 constants in 41 files, 0 problems. Three planted errors were all reported |
| Duplicate names, scope, calls and constants against the existing library | none found |
| Axioms of all theorem constants in both modules | only `propext`, `Classical.choice`, `Quot.sound` |
| Alcohol and tobacco rules against a separate calculation in exact fractions (Python) | 6,000 random inputs, 0 different. Written by the same author, so a shared misreading of the law would not show |
| Form 2290 printed tables | 528 amounts, 0 different (theorem `form2290_tables`) |

The first 36 rules did not get the random comparison.
