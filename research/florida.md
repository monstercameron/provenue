# Florida: reading notes

Research date: 2026-12-22. Target: calendar and tax year 2026, with 2027 values where they are already published.
The records are in `research/florida.json`: 104 records, 59 marked for the kernel, 265 quotes, 33 official worked examples.
This is research, not tax advice.

## What was read, in order

Whole chapters and forms were archived; only the sections that bear on each record were read, not every page.

1. Florida Statutes, 2026 edition, whole chapters from the Legislature's site (`law/florida/statutes/`). Chapters 192-203, 205-207, 210-213,
   215-220 first, then the chapters that hold single fees (365, 373, 376, 403, 443, 468, 550-551, 561-565, 601, 605-620, 624-626, 681, 849, 865).
   `law/florida/html2txt.py` turns each page into plain text. Chapters 204, 208, 209, 214 and 221 do not exist.
2. Session laws that changed numbers in 2025 and 2026 (`law/florida/sessionlaws/`): ch. 2025-208, 2026-68, 2026-132, 2026-137, 2026-174,
   2026-239, 2026-240, and the joint resolution HJR 1-F (Amendment 3).
3. Department of Revenue (DOR) Taxpayer Information Publications (TIPs), rate pages, forms and instructions (`law/florida/pubs/`).
4. Florida Administrative Code rules (`law/florida/rules/`), current versions from flrules.org.
5. Orders on workers' compensation assessments, the Department of Citrus budget, the Division of Corporations fee schedule, and the
   Legislature's 2026 Florida Tax Handbook, whose table of contents served as a checklist for completeness.

## How quotes were checked

A script compared each quote with its archived text file, after reducing runs of whitespace to one space. All 265 match. A second pass
compared each statute citation with the section and subsection where the quote sits; three wrong subsection numbers were corrected. A third pass
confirmed that the figures in the worked examples appear in the cited publication (two are written there in another form: "1 1/2%" and
"$2.5 million"). Two-column PDFs were also converted without layout (`*.raw.txt`), because the layout version mixes the columns.
None of this proves that a quote was read correctly in its legal context.

## Changes that older calculators are likely to miss

- **Commercial rent is no longer taxed** for occupancy from October 1, 2025. Older periods still bear 2% plus surtax, whenever they are paid.
- **Cash totals may be rounded to the nickel** (ch. 2026-68, from May 11, 2026). The tax owed does not change.
- **Sales tax uses a rounding rule, not bracket cards.** The bracket rules are repealed.
- **The assessment cap on non-homestead property falls from 10% to 5% from the 2027 roll** (Amendment 3, November 3, 2026). The 2026 bill still
  uses 10%. School levies are outside the cap in both years.
- **Aviation fuel tax ended on January 1, 2026.** The natural gas fuel tax is deferred to January 1, 2030.
- **Mid-year changes in 2026:** slot machines 35% to 34% and cardrooms 8% to 5% on July 1; gas index prices, gas and sulfur severance rates
  and the asphalt rate also on July 1.
- **The back-to-school holiday is now yearly, July 20 to August 20.**
- **Florida follows the federal tax code of January 1, 2026, but not for several sections**, so many corporations need a second federal computation.

## Rounding rules found in the law

| Tax | Rule |
|---|---|
| Sales tax and surtax | third decimal place, then up if that digit is over 4; per invoice or per item, dealer's choice |
| Communications tax | the same, but the local tax is always rounded on its own; three allowed ways for the state parts |
| Reemployment tax | under half a cent dropped, half a cent or more raised to a cent |
| Documentary stamps | consideration raised to the next full $100 |
| Corporate apportionment | six decimals for each factor, again for each weighted factor (form instructions) |
| Corporate return amounts | optional whole dollars, 50 cents and over rounded up (form instructions) |
| Interest | daily rate to nine decimals; examples round each period to the cent |
| Fuel | indexed rates to the nearest tenth of a cent; final amount not stated |

For every other tax the law is silent. That includes the property tax bill, the insurance premium tax, the gross receipts tax, the intangible
tax and all percentage penalties. The records say "law silent" there. The kernel should name its choice as an assumption.

## Conflicts between sources

1. **Electricity and the $5,000 surtax limit.** Rule 12A-15.004 applies the limit and gives an example ($6,700 bill, $5,000 taxed). Section
   212.054(2)(b)2 says the "entire amount of the charge for utility services" bears the surtax, in a passage about bills that straddle a rate change.
2. **Miami-Dade deed rate.** Section 201.02 says 70 cents per $100 for the whole state. The 60-cent Miami-Dade rate is in rule 12B-4.012 and on
   DOR's page. Its basis appears to be a 1983 session law that was not archived.
3. **Interest.** Sections 201.17 and 203.06 say 1% per month and s. 199.282 says 12% per year; DOR applies the floating rate under s. 213.235
   (11% for all of 2026 and the first half of 2027). Corporate estimated tax has its own fixed 12% plus 12% penalty (s. 220.34).
4. **Reemployment tax experience.** The statute speaks of 8 chargeable quarters, the DOR page of 10 reported quarters. This is probably a matter
   of timing, not a real conflict.
5. **"Third decimal place".** Cutting off after the third decimal and rounding to it can differ by a cent ($0.21 at 7%). No official example decides.
   The records assume cutting off, which equals ordinary half-up rounding.
6. **Vending and concession divisors** differ at the same 7% rate (1.0749 and 1.0751). Both are current.
7. **DOR brochure GT-300015** still describes the 2% commercial rent tax as current. TIP 25A01-04 and the 2026 statutes show that it is repealed.
8. **Form DR-700019** tells filers to round amounts "up to the nearest hundredth"; s. 202.16 uses the greater-than-four rule.
9. **Oil tax example** uses tiers of $60.00, $19.99 and $10.01 for a $90 barrel, giving $580.04 where a plain split gives $580.00.
10. **Sulfur base rate** is $2.71 per long ton in the statute and $2.43 per ton in the TIPs. The conversion was not explained.
11. **Jai alai handle tax** is 7.1% in s. 550.0951, with a 2% limit elsewhere in the chapter. Not reconciled.
12. **2027 property cap.** The 2026 statutes still say 10%; the amended constitution says 5% from January 1, 2027.

## Not confirmed

- Certified results of the November 2026 election. DOR's Bulletin 26-21 says Amendment 3 passed. The failure of Amendment 2 (farm equipment) is
  known only from news reports.
- How Miami-Dade rounds each line of a property tax bill.
- The 2005 statute behind the 0.5 mill tax on leases of government property. The rate is quoted from the Legislature's handbook.
- The F-1120 instructions for tax year 2026. The archived set covers 2025.
- The citrus rate rule. The rates come from a budget schedule whose 2026-27 column is headed "Proposed".
- The current surplus lines service fee (limit 0.3%), employee leasing licence fees (limit $2,500) and hotel and restaurant licence fees.
- Whether tax collected above the computed amount must be handed to the State. Common practice, but not traced to a quote.
- Hospital and other health care assessments, professional licences, vessel fees and court fees were seen in the handbook and not researched.
- The Florida credits against corporate income tax and insurance premium tax were not catalogued one by one.

## Dead ends

- Several DOR form addresses returned "not found"; `law/MANIFEST.tsv` lists them as BLOCKED. The property return DR-405 was found at another address.
- The state election results page returned no usable data.
- The text of ch. 2026-239 loses strike-through marks, so old and new numbers stand side by side ("34 35 percent"). The codified 2026 text decided
  which one is current.
- An accidental second run of the statute download re-fetched some chapters. The latest manifest hashes match the files.
- A few brochures and the DR-405 are archived twice under similar names. This is harmless duplication.

## Questions for a tax professional

1. Does the $5,000 surtax limit apply to a monthly commercial electricity bill?
2. How does s. 220.11(4), the greater-of rule, work with the present federal corporate minimum tax?
3. Which 2026 federal figures must be recomputed under ch. 2026-137?
4. For an employee leasing company: what happens to a worker's $7,000 wage base when a client moves between reporting methods in mid-year?
5. Is a corporation's special apportionment case (transport, insurance, "insignificant" factor) correctly outside the kernel?
6. When does a change in the owners of a company reset the assessed value of its real property?
