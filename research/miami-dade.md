# Miami-Dade County: reading notes

Companion to `miami-dade.json` (40 records: 27 marked for the kernel, 13 catalogued only). Period covered: calendar year 2026, with 2027
changes where known. Read on December 22, 2026. This is research, not tax advice.

## What was checked by script

- All 134 quotes in the JSON were found word for word (ignoring spacing) in the archived file each one names, and none is over 300 characters.
- All 38 rows of the 2026 millage table and all 38 rows of the 2025 table were added up. Every sum equals the printed total to four decimals,
  and the "2025" column of the 2026 table equals the totals of the 2025 table.
- The 35 local communications tax rates add up (city rate + 0.500% = total). They equal the rates printed on the 2026 state return and on the
  draft 2027 return.
- The local business tax schedule (91 single-rate rows and 3 banded ones) was typed in from the archived report. A script matched 74 of the 91
  against the printed line. The other 17 (split lines and "Same as above" entries) and the 3 banded tables were compared by eye.

## Order of reading

1. State rate tables: sales surtax 2026 and 2027, fuel 2026 and 2027, communications tax, local option tourist taxes, municipal utility taxes.
2. Florida Statutes 2026: chapters 125, 166, 193, 196, 197, 201, 202, 205, 206, 212, 336 (archived under `law/florida/`).
3. Miami-Dade Property Appraiser: 2025 and 2026 adopted millage, proposed millage, business personal property pages.
4. County budget 2026-27: adopted ordinances A to H, appendices M (fuel), N (lodging and food), O (other revenue), volumes 1 to 3.
5. County implementing orders: stormwater, solid waste, water and sewer, airport, environmental permits, building.
6. City sources: Miami Beach, Bal Harbour, Surfside.
7. County Code: no open copy. Parts were read where budget ordinances and reports reprint them.

## Which charges apply where

| Charge | Unincorporated area | Most municipalities | Miami Beach | Bal Harbour, Surfside |
|---|---|---|---|---|
| Sales surtax 1% | yes | yes | yes | yes |
| Tourist development 2% + sports 1% (rooms) | yes | yes | no | no |
| Convention development 3% (rooms) | yes | yes | **yes** | no |
| City resort tax on rooms 4% | no | no | yes | yes |
| Rooms, total with 6% state tax and 1% surtax | 13% | 13% | 14% | 11% |
| County 1% (licensed premises over $400,000) or 2% (hotels) on food and drink | yes | yes | no | no |
| City resort tax on food and drink 2% | no | no | yes | yes |
| Deed surtax 45 cents per $100 | yes | yes | yes | yes |
| County business tax receipt | "Unincorp." column | "City" column | "City" column | "City" column |
| City business tax receipt as well | no | yes | yes | yes |
| Utility tax | county 10% | city rate | city rate | city rate |
| Local communications tax | 5.72% | city rate | city rate | city rate |
| County fuel taxes | yes | yes | yes | yes |
| County stormwater fee | yes | El Portal only | no | no |
| Property tax | code 3000 | own row | codes 0200, 0201 | codes 1200, 1400 |

## Conflicts between sources

1. **Rounding of the lodging tax base.** Section 125.0104(3)(c) taxes "each dollar and major fraction of each dollar". Read literally, the charge is
   first rounded to a whole dollar. The convention tax statute (s. 212.0305(4)(b)1) has no such words. The records use the exact charge and round
   the tax to the cent. The choice needs a professional.
2. **Dealer's credit on lodging and food tax returns.** The county code text in the 2024-25 budget ordinance gives 3% of the first $1,000 of tax
   and 1% of the rest. A search engine quoted a county page we could not open as saying 2.5% of the first $1,200, at most $30, which is the state
   rule. On $2,500 of tax the answers are $45 and $30. Confidence is marked low.
3. **"5.0 cents" of extra gasoline tax** in budget appendix M is the legal maximum. The state chart shows 3 cents, and the same appendix says it
   was cut to 3 cents in 1996.
4. **Utility Service Fee.** One budget page says 6% of the water bill, others 2%. The 2% is the solid waste department's share.
5. **Deed tax rate.** Section 201.02 prints 70 cents per $100. The 60-cent Miami-Dade rate is in Rule 12B-4.012 and Department of Revenue pages.
6. **Late business property returns after an extension.** The county page counts 5% per month from April 1 but says the penalty applies after the
   extended date. The first month's percentage after a May 1 extension is unclear.
7. **City of Miami total millage.** A search summary gave 20.3344 mills. That is the Downtown Development Authority row; the city row is 19.9544.
8. **North Bay Village debt millage.** The proposed 2026 table footnote gives 0.9220 and 2.4878, the adopted one 0.9220 and 1.2439. Adopted is used.
9. **Second late fee in Bal Harbour.** The 2023 form says 10% of the tax; the 2027 fee schedule can be read as 10% of tax plus first penalty.

## Not confirmed

- **Local business tax amounts for 2026.** The only full schedule found in an open official file is from a 2012 county report. Search excerpts of
  the current Tax Collector pages show the same amounts for about ten categories. The 2012 report says rates had not changed since 1996. Six headings
  have no amount in that copy.
- **Amendment 3** (CS/HJR 1F): the enrolled text is archived. That voters approved it on November 3, 2026 (about 62%) is from press reports. It would cut the
  non-homestead assessment cap from 10% to 5% for levies other than schools from January 1, 2027.
- **School voted millage** (1.0000): press reports say voters renewed it in November 2026. The new term was not confirmed.
- **Resort-tax cities and the 1% homeless tax.** Press reports from 2024 say Bal Harbour voters refused it and Miami Beach withdrew the question. The
  county's 2026-27 budget still lists all three cities as excluded. No 2026 vote was found.
- **Property tax rounding.** No rule was found in the chapters searched. Rounding by authority is an assumption.
- **Stormwater:** no order replacing the October 2025 rate was found, and the rule for fractions of a unit is in a code section we could not read.
- **Electric franchise fee:** the county's 1989 agreement appears to have expired around 2020. No current revenue line was found.
- **City of Miami parking surcharge:** state law allows up to 15%. The city program site (https://www.miamisurcharge.com/) says "The Parking Surcharge
  rate is 15% (fifteen percent)". It is on a private domain, so it was not archived.
- **Collection of transient rental taxes by booking platforms:** a 2026 change was reported by a search engine, but nothing was found in chapter 212.
- **Not researched in depth:** business tax exemptions, seaport tariffs, vehicle-for-hire permits, city business tax schedules (other than Bal
  Harbour), city stormwater and impact fees, and collection allowances for utility tax sellers.

## Blocked sources

No challenge was bypassed. `law/MANIFEST.tsv` has a BLOCKED row for each address that was tried through `law/fetch.py`.

- library.municode.com and api.municode.com (County Code): bot challenge.
- miamidade.elaws.us (private mirror of the County Code): connection timed out. Not archived. Search excerpts gave two short quotes, not verified:
  s. 29-51, "of each whole and major fraction of each dollar of the total rental charged"; s. 29-37, "ten (10) percent of the total amount shown on any such bill".
- mdctaxcollector.gov (business tax categories, tourist tax pages, forms): bot challenge.
- www.miamidade.gov service pages, older Tax Collector pages and legislative "matter" pages: bot challenge. PDF files on the same site opened normally.
- www8.miamidade.gov: name does not resolve.

## Dead ends in the archive

These files were downloaded to `law/miami-dade/`, read, and support no record. They were removed again after [review 008](reviews/008-law-archive-and-constants.md): some contain
laboratory reports of a private company, signatures or contact details of private persons. Address and checksum are still in `law/MANIFEST.tsv` with the status REMOVED: `pubs/ethics-21-51`, `ordinances/110613`, `110856-utility-tax` and `130845-withdrawn-tdt` (scanned
images; the last is a withdrawn 2013 proposal for an extra 1% lodging tax), `252320`, `192262`, `261538`, `261581`, `261685`, `261748`, `252456`.
`pubs/dor-mpst-table.txt` was made from the state spreadsheet `dor-mpst.xlsx`; the columns with city contact names were left out of the text.

## Questions for a tax professional

1. Lodging and food tax: is the base each exact charge, or whole dollars with "major fraction" rounding?
2. Which dealer's credit does the county allow today, and does one return get one credit or two?
3. Are state sales tax and surtax rounded together or separately on one invoice?
4. Is a separately owned restaurant inside a hotel building under the 2% hotel tax or the 1% homeless tax?
5. What are the county business tax amounts for the 2026-27 receipt year, above all for professionals and other categories without a printed amount?
6. How does the 5% assessment cap treat property already capped at 10% before 2027?
7. Does the county bill round property tax by authority or on the total?
