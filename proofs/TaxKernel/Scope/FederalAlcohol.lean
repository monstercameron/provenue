import TaxKernel.Common
/-! Conditions for Federal/Alcohol.lean from the comparison with the blind fact lists. -/
namespace TaxKernel.Scope

def federalAlcohol : List (String × List Condition) :=
  [("WineTax",
    [⟨"Wine contains at least 0.5% and at most 24% alcohol by volume.", "27 CFR part 24", "federal/cfr/t27/part24.txt", "less than one-half of one percent alcohol by volume is not taxable as wine"⟩,
     ⟨"Check carbonation including mead and low alcohol exceptions. Count production outside bond when taxable.", "IRC 5041", "federal/usc/sections/s5041.txt", "not more than 0.392 gram of carbon dioxide per hundred milliliters of wine"⟩,
     ⟨"Hard cider is principally apple or pear, has no other fruit flavors, is below 8.5% alcohol and meets the 0.64 gram carbonation limit per 100 milliliters.", "IRC 5041", "federal/usc/sections/s5041.txt", "which contains no fruit product or fruit flavoring other than apple or pear, and (4) which contains at least one-half of 1 percent and less than 8.5 percent alcohol by volume."⟩]),
   ("BeerTax",
    [⟨"Reduced rates cover own production only. Combine related and licensed brewers and use this calculation only for an undivided annual allowance.", "IRC 5051", "federal/usc/sections/s5051.txt", "produce beer under a license, franchise, or other arrangement shall be treated as a single taxpayer"⟩,
     ⟨"Exclude tax-free removals in bond, for export or under another section 5053 exception.", "IRC 5053", "federal/usc/sections/s5053.txt", "Beer may be removed from the brewery, without payment of tax, for export"⟩,
     ⟨"Use actual volume beyond keg tolerance. Include taxable production outside a brewery. Imported beer is valued at entry before foreign producer assignment refunds.", "IRC 5051", "federal/usc/sections/s5051.txt", "a barrel shall contain not more than 31 gallons of beer"⟩,
     ⟨"Beer contains at least half a percent alcohol and is imported or removed for consumption or sale.", "IRC 5051", "federal/usc/sections/s5051.txt", "removed for consumption or sale, within the United States, or imported into the United States."⟩]),
   ("SmallCigarCigaretteTax",
    [⟨"Exclude qualifying bonded transfers, exports, employee use and experimental removals.", "IRC 5704", "federal/usc/sections/s5704.txt", "may transfer tobacco products and cigarette papers and tubes, without payment of tax"⟩,
     ⟨"The cigars or cigarettes were domestically made or imported and classified by composition and presentation under section 5702.", "IRC 5702", "federal/usc/sections/s5702.txt", "likely to be offered to, or purchased by, consumers as a cigarette"⟩]),
   ("LargeCigarTax",
    [⟨"Use the producer’s price including preparation charges and barter value but excluding tax, or the required comparable or constructive price.", "IRC 5702", "federal/usc/sections/s5702.txt", "there shall be included any charge incident to placing the article in condition ready for use"⟩,
     ⟨"Exclude qualifying bonded transfers, exports, employee use and experimental removals.", "IRC 5704", "federal/usc/sections/s5704.txt", "may transfer tobacco products and cigarette papers and tubes, without payment of tax"⟩,
     ⟨"These cigars exceed three pounds per thousand and were made in or imported into the United States.", "IRC 5701", "federal/usc/sections/s5701.txt", "On cigars weighing more than 3 pounds per thousand"⟩]),
   ("CigarettePaperTubeTax",
    [⟨"Exclude qualifying bonded transfers and exports.", "IRC 5704", "federal/usc/sections/s5704.txt", "may transfer tobacco products and cigarette papers and tubes, without payment of tax"⟩,
     ⟨"These are defined cigarette papers or tubes removed subject to tax.", "IRC 5702", "federal/usc/sections/s5702.txt", "cigarette paper made into a hollow cylinder for use in making cigarettes."⟩]),
   ("TobaccoByWeightTax",
    [⟨"Apply section 5702 classifications and required notices, using roll-your-own where that default applies.", "IRC 5702", "federal/usc/sections/s5702.txt", "finely cut, ground, or powdered tobacco that is not intended to be smoked."⟩,
     ⟨"Exclude qualifying bonded transfers, exports, employee use and experimental removals.", "IRC 5704", "federal/usc/sections/s5704.txt", "may transfer tobacco products and cigarette papers and tubes, without payment of tax"⟩]),
   ("TobaccoOccupationalTax",
    [⟨"The business manufactures tobacco products, papers or tubes for more than personal use or operates an export warehouse.", "IRC 5731", "federal/usc/sections/s5731.txt", "a manufacturer of cigarette papers and tubes, or (3) an export warehouse proprietor"⟩,
     ⟨"Use annualized group receipts net of returns. Apply the reduced rate to qualifying new businesses and count contiguous premises once.", "27 CFR part 40", "federal/cfr/t27/part40.txt", "All gross receipts of the taxpayer shall be included"⟩])]

end TaxKernel.Scope
