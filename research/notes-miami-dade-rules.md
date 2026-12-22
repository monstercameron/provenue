# Notes on the Miami-Dade rules added on 2026-12-22

Written while implementing `proofs/TaxKernel/MiamiDade/Local.lean` (38 rules), `Property.lean` (21) and `BusinessTax.lean` (11). This is a research project, not tax advice. "Record" means an entry in
`research/miami-dade.json`. "Proved" means proved about the rule in Lean, relative to the reading of the law given here; it does not mean that a court, the county or a city would agree.

## Coverage

27 records are marked `"kernel": "yes"`. 23 are covered.

| File | Records |
|---|---|
| `Local.lean` | mdc-discretionary-sales-surtax, mdc-tourist-development-tax, mdc-professional-sports-tax, mdc-convention-development-tax, mdc-lodging-dealer-credit, mdc-food-beverage-homeless-tax, mdc-food-beverage-hotel-tax, mdc-miami-beach-resort-tax, mdc-surfside-resort-tax, mdc-bal-harbour-resort-tax, mdc-documentary-surtax, mdc-local-option-gasoline-tax, mdc-local-option-diesel-tax, mdc-public-service-tax-unincorporated, mdc-public-service-tax-municipal, mdc-local-communications-services-tax, mdc-stormwater-utility-fee, mdc-water-sewer-connection-charge |
| `Property.lean` | mdc-property-tax-millage-2026, mdc-property-tax-millage-2025 |
| `BusinessTax.lean` | mdc-local-business-tax-county, mdc-local-business-tax-penalties, mdc-local-business-tax-transfer |

Four are not covered here: mdc-tpp-return-exemption, mdc-tpp-late-penalties, mdc-property-early-payment-discount and mdc-nonhomestead-assessment-cap. They are state-law rules on property tax and belong to
`Florida/Filing.lean`, which was being written at the same time. This file did not check that Filing covers every detail of those records.

### Left out inside covered records

- **Local Business Tax.** Six headings have no amount in the archived copy: coin operated machines, communications, entertainment / fitness, finance / investment / holding companies, liquefied petroleum
  gas, professionals. They have no rule rather than a guess.
- **Municipal utility tax.** These places have no usable entry in the state database: Cutler Bay (every service); Indian Creek, Medley, North Bay Village, Surfside and West Miami (water); City of Miami
  (propane); Medley and North Bay Village (manufactured gas); North Bay Village and South Miami (fuel oil). A missing entry does not prove that no tax is due.
- **Resort taxes.** The $25 Miami Beach fee for filing by mail, the $100 Bal Harbour application fee, the exemption for charges under 50 cents, and the court penalty of up to $250.
- **Stormwater.** Conversion of square feet to Equivalent Residential Units (1,548 square feet each). The rule for fractions of a unit is in a code section that could not be read, so the number of units
  is an input.
- **Islandia.** The state communications tax database still lists it with all rates zero. It is not in the record or the rules.

## Where a record disagrees with, or omits something from, the archived law

| Record | What the record says | What the archive says | What the rule does |
|---|---|---|---|
| mdc-surfside-resort-tax, mdc-bal-harbour-resort-tax | the second 10% penalty runs "from the 30th day" | it applies on failure to pay "on or before the 30th day following" the delinquency (Surfside s. 70-117(b); the Bal Harbour packet is nearly the same) | paying on day 30 avoids it; the second penalty starts on day 31 |
| mdc-surfside-resort-tax | no interest | s. 70-117(d): one percent a month or part of a month, on the tax without penalties | `SurfsideResortTaxInterest` |
| mdc-bal-harbour-resort-tax | no fraud penalty | the packet has a 25% fraud penalty | `BalHarbourResortTaxFraudPenalty` |
| mdc-property-tax-millage-2026 and -2025 | no source for value x millage | s. 192.001(6), Fla. Stat., states the calculation. It is silent on rounding | cites s. 192.001(6) |
| mdc-public-service-tax-municipal | nothing on the fuel-oil cap in cities below the maximum rate | s. 166.231(2) makes the cap proportional for them | the full 4-cent cap is used. No effect seen today: the one such city, Golden Beach (8%), reports 0 on fuel oil. **This must change if a city below 10% taxes fuel oil** |
| mdc-property-tax-millage-2026 | code 0201 is "Normandy Shores" | the chart prints only "Miami Beach" | labelled "(special district)" |

No number in a record was found to differ from the archived text. The comparison covered both millage charts, 35 communications rows, the utility rates and the 91 Local Business Tax categories.

## Conflicts and weak sources

- **Dealer's credit (low confidence).** The county code, as printed in a 2024 budget ordinance, gives 3% of the first $1,000 of tax and 1% of the rest. State law gives 2.5% of the first $1,200. Which one the
  county uses today is not known, nor whether one return gets one credit or two. At $2,500 of tax they give $45 and $30. The state amount is never the larger (`dealerCredit_correct`).
- **Local Business Tax schedule.** The only complete published schedule that could be opened is from 2012. Current pages show the same amounts for about ten categories, seen only as search excerpts. Chapter 8A
  of the county code was behind a bot challenge and was not read. Every amount needs confirming before use.
- **Local gasoline tax.** The county budget prints 5 cents for the third part, the state's 2026 chart 3 cents. The rule uses the state chart: 10 cents a gallon in all.
- **Bal Harbour second late fee.** The 2027 fee schedule can be read as 10% of tax plus first penalty; the longer 2023 packet as 10% of the tax. The rule follows the packet. The gap is 1% of the tax: $1,100
  against $1,000 on $10,000 (`balHarbour_second_fee`). The village code could not be read.
- **Municipal utility rates** come from a self-reported state database, parts of which are old. The theorem `utility_rates_legal` checks only that no rate is above the legal maximum.

## Readings chosen

- **Rounding.** No rounding rule was found for property levies, room taxes, late penalties or utility taxes. Each amount is rounded to the nearest cent, halves up. Each property tax authority is rounded
  separately, because a bill lists one amount per authority. The three county room taxes are rounded separately. The state tax and surtax on a room are rounded together.
- **"Major fraction of each dollar"** (s. 125.0104(3)(c)). The rules tax the exact charge. The literal reading rounds the charge to whole dollars first.
- **Two taxable values.** School levies take one value and all other levies another. City and county levies share a value; a few exemptions differ between them.
- **North Bay Village debt** is the sum of two rates (0.9220 + 1.2439) and is rounded once. A bill with two lines could differ by one cent.
- **Dealer in Intangible Personal Property.** The schedule does not print the number of employees included. Ten is assumed, as for the other categories; the category label says so.
- **First parking band** is printed "30-Jan" (a spreadsheet turned "1-30" into a date). Read as 1 to 30.
- **"Three (3) percent"** in the dealer's credit is held as the count 3 and scaled inside the rule, because `lawcheck` cannot convert that wording.
- **Decided by the caller:** whether a deed transfers only a single-family home, whether a rental is exempt, the number of started months, the penalty stage, and the revenue year for the 1% food tax.

## Expected properties that turned out false

| Expectation | Counterexample | Theorem |
|---|---|---|
| The bill is value x total millage | code 0101 in 2026: $1,616,800 gives $32,876.62 against $32,876.66; $1,395,015 gives $28,366.83 against $28,366.79. The proved bound is half a cent per levy, at most seven cents. A random search found gaps up to five cents | `total_rate_is_not_the_bill`, `bill_near_total_rate` |
| 2% + 1% + 3% is a 6% tax | $100.50: $6.04 against $6.03; $100.16: $6.00 against $6.01. Never more than one cent | `county_room_rounding` |
| The "major fraction" wording has no effect | $100.60: $2.01 or $2.02. At most one cent; for the 1% tax only when the charge ends in exactly 50 cents | `major_fraction` |
| Rooms bear 13% everywhere | 14% in Miami Beach, 11% in Bal Harbour and Surfside | `room_total_rates` |
| The city receipt price is a fixed share of the unincorporated price | exactly 3/5 for 90 of 91 categories. Attorneys pay $70 and $110; 3/5 would be $66. A deliberate rate or a misprint, not known which | `receipt_ratio` |
| One more restaurant seat costs a little more | the 31st seat doubles the tax | `bands_correct` |
| The transfer fee is at most 10% of the tax | a $20 tax pays the $3 minimum. This never happens with a receipt from the 91-category county schedule | `transfer_correct`, `transfer_county` |
| The 10% fuel-oil rate decides the tax | in the unincorporated area, from 40 cents a gallon up, the 4-cent cap always decides | `fuelOil_correct` |

Other results worth knowing: a new restaurant may stop collecting the 1% tax if its first 45 days brought in $49,315.06 or less (`homelessStart_correct`). A business deed costs exactly 1.5 times the tax
elsewhere in Florida, and a single-family home 6/7 of it (`deed_compared`). From 2025 to 2026 only two county-wide millage rates changed: school debt fell by 0.0100 mill and county debt by 0.0234
(`countywide_change`).

## How the rules were checked

1. **Lean.** Each of the three modules built with `lake build`, including the interval (overflow) check on every rule. A text search finds no `sorry`, `axiom`, `native_decide` or `unsafe`. **The axiom audit
   was not run on these modules**; `make verify` has to do it.
2. **Quotes.** A scratch script that calls the functions of `tools/lawcheck.py` checked all 584 constants against 21 archived files: quote present, number in the quote, number converts to the value. None failed.
   This was a stand-in for `make lawcheck`, not a run of it. A second script looked for the 50 quotations in the doc comments anywhere in the archive: 49 were found, and the last is there but broken over
   two lines ("1 - 250,000 aggregate sq. ft."). That second check shows the words exist in some archived file, not that they stand in the file cited.
3. **Tables from the law.** The long tables were generated from the archived text, not from the records, then compared with the records. For the millage charts the script used the position of each number on the page to
   decide its column. All agreed. The 2025 totals also equal the 2025 column printed in the 2026 chart, and every row adds up to its printed total (`chart_adds_up`).
4. **Official examples.** The state's two Miami-Dade deed examples are theorems (`deed_examples`: $5,250.00 and $1,351.20). The other covered
   records contain no worked example. (mdc-tpp-late-penalties, left to `Filing.lean`, has five.)
5. **Grid of 8,648 points.** The Go text printed from the rules was compiled outside the repository and its results compared with a Python recomputation. No point differed.

| Part of the grid | Points |
|---|---|
| Property bills, 2026 and 2025, all 38 areas | 1,520 + 1,520 |
| Local Business Tax, 91 categories | 1,092 |
| Local communications tax, 35 places | 700 |
| Room totals, county deed tax, dealer's credit, late renewal penalty, local fuel tax | 600 each |
| Fuel oil, electricity, water | 312, 272, 232 |

**What the grid is independent of.** The Python uses exact fractions and takes the large tables (millage, business tax, communications, utility rates) from the records. It shares no code with Lean, the Go printer or
the generated tables. It would show a wrong table entry, a unit error, an overflow or a printer fault.

**What it is not independent of.** The same author wrote the Python formulas and the rules, so a misreading of the law would be in both. It uses the same rounding assumption (halves up, each levy
separately). The small rates are typed into the script. An error in a record that is also in the archived text as read would pass. No outside calculator or real tax bill was compared.

**Not in the grid:** food and drink taxes, resort credits, resort penalties and interest, natural, liquefied and manufactured gas, per-gallon fuel oil, stormwater, connection charges, the restaurant, parking and
office bands, the no-receipt penalty and the transfer fee. For these there are only the theorems and the quote check.

## Errors made on the way

- **An invented quotation.** The first draft of `Property.lean` quoted s. 192.001(10) with words that are not in the statute. It was found before the first build by reading the archived text, and replaced by the
  real text of s. 192.001(6). `lawcheck` would not have caught it, because it reads constants and not doc comments. The project may want such a check.
- A doc comment said "12 to 14 levies". Hialeah has 11. Corrected.
- A patch to a generator script was silently damaged by shell backslash handling and caused a run of misleading Lean errors.
- First proofs of `room_total_mono`, `room_total_rates` and `bands_correct` failed and were rewritten. `BusinessTax.lean` first lacked an import. `major_fraction` had a hypothesis it did not need.
- Scratch mistakes: an ambiguous name in the check file, a missing type in the Go test harness, and one command run in the wrong directory.
- `TaxKernel.Library` was built once although the task said to build only the new modules. It succeeded and no shared file was changed.
- **The machine ran out of memory.** While measuring the library-wide consistency check with the 584 new constants, a Lean run that compared names as strings used up the memory and ended the session. A
  full-library run had been moved to the background with a time limit but no memory limit, and more experiments were started while it was still going. Both were mistakes. No repository file was lost.

## Open points

- **Name check.** `all_consistent` compares names pairwise with `decide +kernel`. The 363 names present before took about 31 seconds for the duplicate check alone. With 584 more the full run had not finished
  after about four minutes; it never gave a result. Mapping each name to a number through its character list also passed a 100-second limit. A comparison with byte arrays was interrupted, so no working
  replacement was found here. A separate scratch check found no duplicate among the new names and none against the shipped constants at that time.
- **Two rules for one formula.** `PropertyLevy` here and `FloridaPropertyLevy` in `Florida/Filing.lean` compute the same thing.
- **To confirm with the county:** the current Local Business Tax schedule, the dealer's credit, rounding on tax bills, and the rounding of stormwater units.
