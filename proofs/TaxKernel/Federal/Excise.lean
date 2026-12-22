import TaxKernel.Tables
/-!
# Federal excise taxes, 2026 (all except alcohol and tobacco, which are in `Alcohol.lean`)

Law: chapters 31 to 39, 49, 50A and 53 of the Internal Revenue Code: fuels (4041, 4042, 4043, 4081), heavy vehicles (4051, 4071, 4481), gas guzzlers (4064), air travel and
freight (4261, 4271), telephone (4251), tanning (5000B), coal (4121), vaccines (4131), petroleum and chemicals (4611, 4661, 4681), sporting goods (4161, 4181), firearms
(5801, 5811, 5821), ships and ports (4461, 4471), foreign insurance (4371), bearer bonds (4701), cash remittances (4475) and wagers (4401, 4411).

Most of these taxes are members of the families in `Families.lean` and `Tables.lean`; the theorems written out here are about the shapes that are special to one tax, and about
agreement with figures the IRS prints. Rounding, where the statute is silent, is the general rule of IRC 6313: once, to the nearest cent, halves up.
-/
namespace TaxKernel.Federal
open TaxKernel

def irc (s : String) : String := s!"federal/usc/sections/s{s}.txt"
def f720 : String := "federal/pubs/f720.txt"
def i720 : String := "federal/pubs/i720.raw.txt"
def i6627 : String := "federal/pubs/i6627.raw.txt"
def rp2532raw : String := "federal/pubs/rp-25-32.raw.txt"

/-- A quantity that may have a fraction, in hundredths of the unit. -/
def hundredths (name doc : String) (hi : Int := 100000000000) : Input := ⟨name, "qty", 0, hi, doc ++ ", in hundredths"⟩
/-- A whole number of things. -/
def whole (name doc : String) (hi : Int := 1000000000) (lo : Int := 0) : Input := ⟨name, "count", lo, hi, doc⟩

/-- Keep the first constant of each name: a constant shared by two tables is shipped once. -/
def once : List Param → List Param
  | [] => []
  | p :: ps => p :: (once ps).filter (·.name != p.name)

/-- The value picked at position `n` of a table is that of line `n`. -/
theorem pick_line (i : Item) (is : List Item) (n : Nat) (h : n < (i :: is).length) : pickV n 0 i is = ((i :: is)[n]).value := by
  have := pickV_get is 0 i n h
  rwa [Int.zero_add] at this

/-! ## Motor fuels -/

def lust : Param := ⟨"fuelLustRate", 1000, "ucents", "0.1 cent", "IRC 4081(a)(2)(B)", irc "4081",
  "The rates of tax specified in subparagraph (A) shall each be increased by 0.1 cent per gallon."⟩
def gasolineRate : Param := ⟨"fuelGasolineRate", 183000, "ucents", "18.3 cents", "IRC 4081(a)(2)(A)(i)", irc "4081", "in the case of gasoline other than aviation gasoline, 18.3 cents per gallon"⟩
def dieselRate : Param := ⟨"fuelDieselRate", 243000, "ucents", "24.3 cents", "IRC 4081(a)(2)(A)(iii)", irc "4081", "in the case of diesel fuel or kerosene, 24.3 cents per gallon."⟩
def emulsionRate : Param := ⟨"fuelEmulsionRate", 197000, "ucents", "19.7 cents", "IRC 4081(a)(2)(D)", irc "4081", "shall be applied by substituting “19.7 cents” for “24.3 cents”"⟩
def busRate : Param := ⟨"fuelBusRate", 73000, "ucents", "7.3 cents", "IRC 4041(a)(1)(C)(iii)(I)", irc "4041", "the rate of tax imposed by this paragraph shall be 7.3 cents per gallon"⟩

def highwayFuel : Rated :=
  { fn := "HighwayFuelTax", title := "Federal gasoline, diesel and kerosene tax", jur := "federal", cat := "excise"
    records := ["fed-fuel-gasoline", "fed-fuel-diesel-kerosene"], cite := "IRC 4081(a)(2), 4041(a)(1)(C)(iii), 4041(d)"
    doc := "the federal tax on gasoline, diesel and kerosene, including the 0.1 cent for the leaking tank fund. Owed by the terminal position holder, refiner or importer; a business that buys fuel at the pump has already paid it in the price."
    input := whole "gallons" "Gallons removed, imported or sold" 1000000000000
    kind := ("fuel", "Kind of fuel")
    first := ⟨"Gasoline", gasolineRate, [lust]⟩
    rest := [⟨"Diesel or kerosene", dieselRate, [lust]⟩, ⟨"Diesel-water emulsion", emulsionRate, [lust]⟩, ⟨"Dyed or otherwise exempt fuel (tank fund part only)", lust, []⟩,
      ⟨"Dyed diesel used in an intercity bus (tank fund part already paid)", busRate, []⟩]
    per := ucentsPerCent }

def avgasRate : Param := ⟨"fuelAviationGasolineRate", 193000, "ucents", "19.3 cents", "IRC 4081(a)(2)(A)(ii)", irc "4081", "in the case of aviation gasoline, 19.3 cents per gallon"⟩
def jetPrivateRate : Param := ⟨"fuelNoncommercialJetRate", 218000, "ucents", "21.8 cents", "IRC 4081(a)(2)(C)(ii)", irc "4081", "in the case of use for aviation not described in clause (i), 21.8 cents per gallon."⟩
def jetAirlineRate : Param := ⟨"fuelCommercialJetRate", 43000, "ucents", "4.3 cents", "IRC 4081(a)(2)(C)(i)", irc "4081", "in the case of use for commercial aviation by a person registered for such use under section 4101, 4.3 cents per gallon"⟩
def fractionalRate : Param := ⟨"fuelFractionalOwnershipSurtax", 141000, "ucents", "14.1 cents", "IRC 4043(b)", irc "4043", "The rate of tax imposed by subsection (a) is 14.1 cents per gallon."⟩

def exciseFlag (name label : String) := choice name label ["No", "Yes"]
def aviationFuel : Rated :=
  { fn := "AviationFuelTax", title := "Federal aviation fuel tax", jur := "federal", cat := "excise"
    records := ["fed-fuel-aviation"], cite := "IRC 4081(a)(2)(A)(ii), (B), (C); 4043(b)"
    doc := "the federal tax on fuel for aircraft. Fuel used in a fractional ownership program bears the surtax on top of the noncommercial rate (or the aviation gasoline rate)."
    input := whole "gallons" "Gallons of fuel" 1000000000000
    kind := ("fuel", "Kind of fuel and use")
    first := ⟨"Aviation gasoline", avgasRate, [lust]⟩
    rest := [⟨"Direct tank delivery for noncommercial aviation", jetPrivateRate, [lust]⟩, ⟨"Direct tank delivery for a registered commercial airline", jetAirlineRate, [lust]⟩,
      ⟨"Kerosene for a nontaxable aviation use (tank fund part only)", lust, []⟩, ⟨"Surtax on fuel used in a fractional ownership program", fractionalRate, []⟩,
      ⟨"Kerosene not delivered directly into the aircraft tank", dieselRate, [lust]⟩]
    per := ucentsPerCent }

def lpgRate : Param := ⟨"fuelLpgRate", 183000, "ucents", "18.3 cents", "IRC 4041(a)(2)(B)(ii)", irc "4041", "in the case of liquefied petroleum gas, 18.3 cents per energy equivalent of a gallon of gasoline"⟩
def cngRate : Param := ⟨"fuelCngRate", 183000, "ucents", "18.3 cents", "IRC 4041(a)(3)(A)", irc "4041", "The rate of the tax imposed by this paragraph shall be 18.3 cents per energy equivalent of a gallon of gasoline."⟩
def lngRate : Param := ⟨"fuelLngRate", 243000, "ucents", "24.3 cents", "IRC 4041(a)(2)(B)(iv)", irc "4041", "in the case of liquefied natural gas, 24.3 cents per energy equivalent of a gallon of diesel"⟩
def coalLiquidRate : Param := ⟨"fuelCoalOrBiomassLiquidRate", 243000, "ucents", "24.3 cents", "IRC 4041(a)(2)(B)(iii)", irc "4041",
  "liquid hydrocarbons derived from biomass (as defined in section 45K(c)(3)), 24.3 cents per gallon"⟩

def naturalMethanol : Param := ⟨"naturalMethanolRate", 91500, "ucents", "9.15 cents", "IRC 4041(m)(1)(A)(i)", irc "4041", "in the case of fuel none of the alcohol in which consists of ethanol, 9.15 cents per gallon"⟩
def naturalEthanol : Param := ⟨"naturalEthanolRate", 113000, "ucents", "11.3 cents", "IRC 4041(m)(1)(A)(ii)", irc "4041", "in any other case, 11.3 cents per gallon"⟩
def alternativeFuel : Rated :=
  { fn := "AlternativeFuelTax", title := "Federal alternative fuel tax", jur := "federal", cat := "excise"
    records := ["fed-fuel-alternative"], cite := "IRC 4041(a)(2)–(3), (b), (d), (f)–(g), (m)"
    doc := "the federal tax on alternative fuel put into a highway vehicle or motorboat. For LPG, CNG and LNG first convert the quantity with AlternativeFuelEquivalents."
    input := whole "equivalents" "Gallon equivalents (LPG, CNG, LNG) or gallons (other fuels)" 1000000000000
    kind := ("fuel", "Kind of fuel")
    first := ⟨"LPG (propane): gasoline gallon equivalents", lpgRate, []⟩
    rest := [⟨"Compressed natural gas: gasoline gallon equivalents", cngRate, []⟩, ⟨"Liquefied natural gas: diesel gallon equivalents", lngRate, []⟩,
      ⟨"P-series fuel or liquefied hydrogen", gasolineRate, [lust]⟩, ⟨"Coal liquid other than ethanol or methanol or liquid hydrocarbons from biomass", coalLiquidRate, [lust]⟩,
      ⟨"Qualifying natural gas alcohol fuel without ethanol", naturalMethanol, [lust]⟩,
      ⟨"Qualifying natural gas alcohol fuel containing ethanol", naturalEthanol, [lust]⟩]
    per := ucentsPerCent }

def alternativeTax : Rule :=
  { alternativeFuel.rule with
    inputs := alternativeFuel.rule.inputs ++ [choice "use" "Use on the order or trip log"
      ["Ordinary road or motorboat use", "Farm or off-highway business or other listed customer or use", "School or intracity bus with no other listed use (only CNG gets a reduction)",
       "Export or vessel in foreign or possession trade"]]
    body := .letE "rate" (.ifEq (v 2) 1 (.ifLe (v 1) 2 0 lust)
      (.ifEq (v 2) 3 0 (.ifEq (v 2) 2 (.ifEq (v 1) 1 0 (pickE (v 1) 0 alternativeFuel.first alternativeFuel.rest))
        (pickE (v 1) 0 alternativeFuel.first alternativeFuel.rest)))) <| halfUp.app [v 0 * v 3, ucentsPerCent] }

def equiv (label go shown : String) (value : Int) (cite source quote : String) : Item := ⟨label, ⟨go, value, "rate", shown, cite, source, quote⟩, []⟩
def equivFirst : Item := equiv "LPG in gallons" "lpgGallonsPerEquivalent" "1.353" 135300 "Instructions for Form 720 (Rev. June 2026), alternative fuel" i720 "pounds or 1.353 gallons of LPG."
def equivRest : List Item :=
  [equiv "LPG in pounds" "lpgPoundsPerEquivalent" "5.75" 575000 "IRC 4041(a)(2)(C)" (irc "4041") "is equal to 5.75 pounds of liquefied petroleum gas",
   equiv "CNG in cubic feet" "cngCubicFeetPerEquivalent" "123.57" 12357000 "Instructions for Form 720 (Rev. June 2026), alternative fuel" i720 "pounds or 123.57 cubic feet of CNG.",
   equiv "CNG in pounds" "cngPoundsPerEquivalent" "5.66" 566000 "IRC 4041(a)(3)(D)" (irc "4041") "means 5.66 pounds of compressed natural gas",
   equiv "LNG in gallons" "lngGallonsPerEquivalent" "1.71" 171000 "Instructions for Form 720 (Rev. June 2026), alternative fuel" i720 "pounds or 1.71 gallons of LNG.",
   equiv "LNG in pounds" "lngPoundsPerEquivalent" "6.06" 606000 "IRC 4041(a)(2)(D)" (irc "4041") "is equal to 6.06 pounds of liquefied natural gas"]

def equivalents : Rule :=
  { fn := "AlternativeFuelEquivalents", title := "Gallon equivalents of LPG, CNG and LNG", jur := "federal", cat := "excise", unit := "count"
    records := ["fed-fuel-alternative"], cite := "IRC 4041(a)(2)(C), (D), (a)(3)(D); Instructions for Form 720 (Rev. June 2026)"
    doc := "gallons, pounds or cubic feet of gas converted to gallon equivalents, to the nearest whole equivalent as in the example of the Form 720 instructions."
    inputs := [whole "quantity" "Quantity in the unit chosen" 1000000000000, choice "measure" "Fuel and unit of measure" ((equivFirst :: equivRest).map (·.label))]
    body := .letE "perEquivalent" (pickE (v 1) 0 equivFirst equivRest) <| halfUp.app [v 0 * rateScale, v 2] }

def waterwayRate : Param := ⟨"fuelInlandWaterwayRate", 290000, "ucents", "29 cents", "IRC 4042(b)(2)(A)", irc "4042", "The Inland Waterways Trust Fund financing rate is 29 cents per gallon."⟩
def waterwayLust : Param := ⟨"fuelInlandWaterwayLustRate", 1000, "ucents", "0.1 cent", "IRC 4042(b)(2)(B)", irc "4042", "The Leaking Underground Storage Tank Trust Fund financing rate is 0.1 cent per gallon."⟩
def waterway : Rated :=
  { fn := "InlandWaterwayFuelTax", title := "Inland waterways fuel tax", jur := "federal", cat := "excise"
    records := ["fed-fuel-inland-waterways"], cite := "IRC 4042(b)(1)-(3)"
    doc := "the federal tax on fuel used by commercial cargo vessels on the listed inland waterways: 29 cents a gallon, plus 0.1 cent if the tank fund tax was not already paid when the fuel left the terminal."
    input := whole "gallons" "Gallons used on the listed waterways" 1000000000000
    kind := ("tankFund", "Was the 0.1 cent tank fund tax already paid on this fuel?")
    first := ⟨"Already paid", waterwayRate, []⟩, rest := [⟨"Not yet paid (such as residual fuel oil)", waterwayRate, [waterwayLust]⟩]
    per := ucentsPerCent }

/-! ### What the IRS prints on Form 720

These constants are not used by any rule. They are read from a second official source so that the statute's parts can be compared with the form's totals. -/

def printed (name shown : String) (value : Int) (quote : String) (source : String := f720) (cite : String := "Form 720 (Rev. June 2026)") : Param := ⟨name, value, "ucents", shown, cite, source, quote⟩
def formHighway : List Param :=
  [printed "form720Gasoline" ".184" 184000 ".184 } 62", printed "form720Diesel" "$.244" 244000 "(a) Diesel, tax on removal at terminal rack $.244",
   printed "form720Emulsion" ".198" 198000 "104 Diesel-water fuel emulsion .198 104", printed "form720DyedDiesel" ".001" 1000 "105 Dyed diesel, LUST tax .001 105"]
def formAviation : List Param :=
  [printed "form720AviationGasoline" ".194" 194000 "14 Aviation gasoline* .194 14", printed "form720NoncommercialJet" ".219" 219000 "69 Kerosene for use in aviation (see instructions) .219 69",
   printed "form720CommercialJet" ".044" 44000 "77 Kerosene for use in commercial aviation (other than foreign trade) .044 77",
   printed "form720ExemptJet" ".001" 1000 "111 Kerosene for use in aviation, LUST tax on nontaxable uses .001 111",
   printed "form720FractionalOwnership" ".141" 141000 "13 Any liquid fuel used in a fractional ownership program aircraft (see instructions) .141 13"]
def formAlternative : List Param :=
  [printed "form720Lpg" ".183" 183000 "112 Liquefied petroleum gas (LPG) (see instructions) .183 112", printed "form720Cng" ".183" 183000 "120 Compressed natural gas (CNG) (see instructions) .183 120",
   printed "form720Lng" ".243" 243000 "124 Liquefied natural gas (LNG) (see instructions) .243 124", printed "form720LiquefiedHydrogen" ".184" 184000 "121 Liquefied hydrogen .184 121",
   printed "form720BiomassLiquid" ".244" 244000 "123 Liquid fuel derived from biomass .244 123"]
/-- Additional printed lines that share an entry in a rule’s fuel choices. -/
def formKerosene := printed "form720Kerosene" ".244" 244000
  "35 (a) Kerosene, tax on removal at terminal rack (see instructions) (b) Kerosene, tax on taxable events other than removal at terminal rack .244 .244 } 35"
def formSharedFuel : List Param :=
  [formKerosene, printed "form720DyedKerosene" ".001" 1000 "107 Dyed kerosene, LUST tax .001 107",
   printed "form720OtherExempt" ".001" 1000 "119 LUST tax, other exempt removals (see instructions) .001 119",
   printed "form720PSeries" ".184" 184000 "118 “P Series” fuels .184 118",
   printed "form720CoalLiquid" ".244" 244000 "122 Fischer-Tropsch process liquid fuel from coal (including peat) .244 122"]
def formOtherFuel : List Param :=
  [printed "form720NaturalMethanol" ".0925" 92500 "Methanol produced from natural gas . . . . . . . . . . . . .0925" "federal/pubs/i720.txt" "Instructions for Form 720 (Rev. June 2026), line 79",
   printed "form720NaturalEthanol" ".114" 114000 "Ethanol produced from natural gas . . . . . . . . . . . . . .114" "federal/pubs/i720.txt" "Instructions for Form 720 (Rev. June 2026), line 79"]
def formWaterway : List Param :=
  [printed "form720Waterway" "$.29" 290000 "64 Inland waterways fuel use tax $.29 64", printed "form720WaterwayLust" ".001" 1000 "125 LUST tax on inland waterways fuel use (see instructions) .001 125"]

/-- **Fuel rates built from the Code equal the rates printed on Form 720.**
Law: IRC 4081(a)(2)(B): the rates "shall each be increased by 0.1 cent per gallon"; Form 720 (Rev. June 2026) prints the totals.
Says: for every fuel with its own line on the form, the sum of the statutory parts used by the rules is exactly the printed rate; on inland waterways the two printed lines are the two parts.
Why: the 0.1 cent sits in another paragraph than the main rate, and is easily lost or added twice. Here two official sources, read separately, agree line by line.
Limits: buses (IRC 4041(a)(1)(C)(iii)) and alcohol fuel made from natural gas (IRC 4041(m)) have no separate printed rate lines. The bus rate rests on the statute. Methanol and ethanol are compared with the instructions for line 79, Other fuels. -/
theorem fuel_rates_match_form :
    (highwayFuel.items.take 4).map Item.value = formHighway.map (·.value) ∧ (aviationFuel.items.take 5).map Item.value = formAviation.map (·.value) ∧
    (alternativeFuel.items.take 5).map Item.value = formAlternative.map (·.value) ∧
    (let road := highwayFuel.items.map Item.value
     let alt := alternativeFuel.items.map Item.value
     [road.getD 1 0, road.getD 3 0, road.getD 3 0, alt.getD 3 0, alt.getD 4 0] = formSharedFuel.map (·.value)) ∧
    (aviationFuel.items.map Item.value).getD 5 0 = formKerosene.value ∧
    (alternativeFuel.items.drop 5).map Item.value = formOtherFuel.map (·.value) ∧
    waterway.items.map Item.value = [290000, 290000 + 1000] ∧ formWaterway.map (·.value) = [290000, 1000] := by decide +kernel

/-- **Gas fuels are converted to the nearest whole gallon equivalent.**
Law: Instructions for Form 720: "10,000 gallons of LNG ÷ 1.71 = 5,848 DGE".
Says: for each fuel and unit, the result is the whole number nearest to quantity ÷ (units per equivalent), halves up.
Why: the tax is per equivalent, not per gallon pumped; skipping the conversion overcharges LNG by 71 percent.
Limits: no rule states the rounding to whole equivalents. It is taken from the example. -/
theorem equivalents_nearest (q : Int) (n : Nat) (h : n < (equivFirst :: equivRest).length) :
    Nearest (equivalents.run [q, n]) (q * 100000) ((equivFirst :: equivRest)[n]).value := by
  have e : equivalents.run [q, n] = halfUp.run [q * 100000, pickV n 0 equivFirst equivRest] := by
    have h := eval_pick [q, (n : Int)] (v 1) equivRest 0 equivFirst
    show halfUp.run [q * 100000, TaxKernel.eval [q, (n : Int)] (pickE (v 1) 0 equivFirst equivRest)] = _
    rw [h]; rfl
  rw [e, pick_line _ _ n h]
  refine halfUp_nearest _ _ ?_
  have : ∀ i ∈ (equivFirst :: equivRest), 0 < i.value := by decide +kernel
  exact this _ (List.getElem_mem h)

/-- **The IRS example for liquefied natural gas, and why the order of rounding matters.**
Law: Instructions for Form 720 (Rev. June 2026): "10,000 gallons of LNG ÷ 1.71 = 5,848 DGE x $.243 = $1,421.06 tax".
Says: the two rules reproduce 5,848 and $1,421.06; multiplying first and rounding once would give $1,421.05.
Why: an official example settles a rounding question that the statute leaves open. -/
theorem lng_example : equivalents.run [10000, 4] = 5848 ∧ alternativeTax.run [5848, 2, 0] = 142106 ∧ halfUp.run [10000 * 243000 * 100000, 171000 * 10000] = 142105 := by
  decide +kernel

/-! ## Heavy highway vehicles (Form 2290) -/

def hvQuote : String := "$100 per year plus $22 for each 1,000 pounds (or fraction thereof) in excess of 55,000 pounds."
def hvBase : Param := ⟨"heavyVehicleBase", 10000, "cents", "$100", "IRC 4481(a)", irc "4481", hvQuote⟩
def hvStep : Param := ⟨"heavyVehicleStep", 2200, "cents", "$22", "IRC 4481(a)", irc "4481", hvQuote⟩
def hvPounds : Param := ⟨"heavyVehicleStepPounds", 1000, "count", "1,000", "IRC 4481(a)", irc "4481", hvQuote⟩
def hvFrom : Param := ⟨"heavyVehicleFromPounds", 55000, "count", "55,000", "IRC 4481(a)", irc "4481", "has a taxable gross weight of at least 55,000 pounds at the rate specified"⟩
def hvTop : Param := ⟨"heavyVehicleTopPounds", 75000, "count", "75,000", "IRC 4481(a)", irc "4481", "At least 55,000 pounds, but not over 75,000 pounds"⟩
def hvFlat : Param := ⟨"heavyVehicleTopTax", 55000, "cents", "$550", "IRC 4481(a)", irc "4481", "Over 75,000 pounds | $550."⟩
def loggingCut : Param := ⟨"loggingVehicleReduction", 25000, "rate", "25 percent", "IRC 4483(e)(1)", irc "4483", "The tax imposed by section 4481 shall be reduced by 25 percent"⟩

def hvWeight : Input := whole "weight" "Taxable gross weight in pounds: vehicle, usual trailers and maximum usual load" 1000000

def heavyAnnual : Rule :=
  { fn := "HeavyVehicleAnnualTax", title := "Heavy vehicle use tax for a full year", jur := "federal", cat := "excise"
    records := ["fed-heavy-highway-vehicle-use"], cite := "IRC 4481(a); 26 CFR 41.4481-1(c)(1)"
    doc := "the use tax for a full July-to-June period on one highway vehicle of 55,000 pounds or more, before the logging reduction."
    inputs := [hvWeight]
    body := .ifLe hvFrom (v 0) (.ifLe (v 0) hvTop (hvBase + ceilDiv.app [.max 0 (v 0 - hvFrom), hvPounds] * hvStep) hvFlat) 0 }

def mileageQuote := "to be used 5,000 miles or less (7,500 miles or less for agricultural vehicles) during the period."
def regularMiles : Param := ⟨"heavySuspensionMiles", 5000, "count", "5,000 miles", "Form 2290 instructions (July 2026)", "federal/pubs/i2290.raw.txt", mileageQuote⟩
def farmMiles : Param := ⟨"heavyFarmSuspensionMiles", 7500, "count", "7,500 miles", "Form 2290 instructions (July 2026)", "federal/pubs/i2290.raw.txt", mileageQuote⟩
def heavyUse : Rule :=
  { fn := "HeavyVehicleUseTax", title := "Heavy vehicle use tax (Form 2290)", jur := "federal", cat := "excise"
    records := ["fed-heavy-highway-vehicle-use"], cite := "IRC 4481(a), (c), 4483(d), (e); 26 CFR 41.4481-1(c); Instructions for Form 2290 (Rev. July 2026), Tables I and II"
    doc := "the first-use amount for one vehicle in a July-to-June period, before any later increase in weight. If mileage suspension ends, use the original first-use month. A refund needs a separate claim."
    inputs := [hvWeight, ⟨"months", "count", 1, 12, "Months from the month of first use through June: 12 for July, 1 for June"⟩, choice "logging" "Used only to haul logs from the forest and registered for that?" ["No", "Yes"], whole "expectedMiles" "Expected public highway miles in the period",
      whole "actualMiles" "Actual miles to date including earlier owners", exciseFlag "agricultural" "Registered for farm use and used primarily for farming?",
      exciseFlag "suspension" "Was mileage suspension claimed?",
      whole "excludedMonths" "Months after qualifying sale, destruction or theft without reuse, plus any sale month covered by the private seller" 12,
      amt "paid" "Tax already paid for the remaining taxable months"]
    body := .letE "monthsDue" (.ifEq (v 7) 0 (v 1) (.max 0 (v 1 - v 7))) <|
      .letE "regular" (halfUp.app [heavyAnnual.app [v 0] * v 9, 12]) <|
      .letE "tax" (.ifEq (v 2) 1 (v 10 * (rateScale - loggingCut) / rateScale) (v 10)) <|
      .letE "balance" (.ifEq (v 8) 0 (v 11) (.max 0 (v 11 - v 8))) <|
      .letE "limit" (.ifEq (v 5) 1 farmMiles regularMiles) <|
      .ifEq (v 6) 1 (.ifLe (.max (v 3) (v 4)) (v 13) 0 (v 12)) (v 12) }

theorem heavyAnnual_eval (w : Int) : heavyAnnual.run [w] =
    if 55000 ≤ w then (if w ≤ 75000 then 10000 + (max 0 (w - 55000) + (1000 - 1)) / 1000 * 2200 else 55000) else 0 := rfl
theorem heavyUse_eval (w m : Int) : heavyUse.run [w, m, 0, 0, 0, 0, 0, 0, 0] = halfUp.run [heavyAnnual.run [w] * m, 12] ∧
    heavyUse.run [w, m, 1, 0, 0, 0, 0, 0, 0] = halfUp.run [heavyAnnual.run [w] * m, 12] * 75000 / 100000 := ⟨rfl, rfl⟩

/-- **Annual heavy vehicle tax: $100 plus $22 per started 1,000 pounds over 55,000, and $550 above 75,000.**
Law: IRC 4481(a): "$100 per year plus $22 for each 1,000 pounds (or fraction thereof) in excess of 55,000 pounds", "Over 75,000 pounds | $550".
Says: from 55,000 to 75,000 pounds the tax is $100 + $22 × k, where k is the excess divided by 1,000 rounded up; below 55,000 it is zero, above 75,000 it is $550.
Why: "or fraction thereof" makes the 55,001st pound cost $22. Rounding down instead would undercharge almost every truck by one step.
Limits: how the taxable gross weight is put together (26 CFR 41.4482(b)-1) is outside the kernel. -/
theorem heavyAnnual_correct (w : Int) :
    (55000 ≤ w → w ≤ 75000 → ∃ k, Ceil k (w - 55000) 1000 ∧ heavyAnnual.run [w] = 10000 + 2200 * k) ∧
    (w < 55000 → heavyAnnual.run [w] = 0) ∧ (75000 < w → heavyAnnual.run [w] = 55000) := by
  rw [heavyAnnual_eval]
  refine ⟨fun h1 h2 => ⟨(max 0 (w - 55000) + (1000 - 1)) / 1000, ?_, ?_⟩, fun h => ?_, fun h => ?_⟩
  · unfold Ceil; omega
  · rw [ite_eq_left (by omega), ite_eq_left (by omega)]; omega
  · rw [ite_eq_right (by omega)]
  · rw [ite_eq_left (by omega), ite_eq_right (by omega)]

/-- **Heavy vehicle thresholds: one pound at 55,000 costs $100, the last step is $10.**
Law: IRC 4481(a).
Says: 54,999 lb pays nothing, 55,000 lb pays $100.00, 55,001 lb $122.00, 75,000 lb $540.00, 75,001 lb and everything heavier $550.00. A heavier vehicle never pays less, and nobody pays more than $550.
Why: the table in the Code has two edges with different "at least / not over" wording; both are checked on the exact pound. -/
theorem heavyAnnual_edges :
    heavyAnnual.run [54999] = 0 ∧ heavyAnnual.run [55000] = 10000 ∧ heavyAnnual.run [55001] = 12200 ∧ heavyAnnual.run [75000] = 54000 ∧ heavyAnnual.run [75001] = 55000 ∧
    ∀ w z : Int, w ≤ z → 0 ≤ heavyAnnual.run [w] ∧ heavyAnnual.run [w] ≤ heavyAnnual.run [z] ∧ heavyAnnual.run [z] ≤ 55000 := by
  refine ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, fun w z h => ?_⟩
  simp only [heavyAnnual_eval]
  refine ⟨?_, ?_, ?_⟩ <;> (repeat' split) <;> omega

/-- **Part-year heavy vehicle tax: nearest cent of twelfths; logging vehicles 75% of that with the fraction of a cent dropped.**
Law: IRC 4481(c)(1): "the tax shall be reckoned proportionately from the first day of the month in which such use occurs"; IRC 4483(e)(1): "shall be reduced by 25 percent".
Says: for m months the regular tax R is the unique whole cent nearest to annual tax × m / 12, and the logging tax is 75% of R rounded down.
Why: the two roundings differ and happen in this order. See `form2290_tables` for the evidence.
Limits: neither the Code nor the instructions state the rounding; it is inferred from the printed tables. -/
theorem heavyUse_correct (w m : Int) :
    Nearest (heavyUse.run [w, m, 0, 0, 0, 0, 0, 0, 0]) (heavyAnnual.run [w] * m) 12 ∧ Floor (heavyUse.run [w, m, 1, 0, 0, 0, 0, 0, 0]) (heavyUse.run [w, m, 0, 0, 0, 0, 0, 0, 0] * 75000) 100000 := by
  rw [(heavyUse_eval w m).1, (heavyUse_eval w m).2]
  refine ⟨halfUp_nearest _ 12 (by decide), ?_⟩
  unfold Floor; omega

/-- **More months, or more weight, never means less heavy vehicle tax; logging never costs more.**
Law: none; sanity property.
Says: the tax is never negative, grows with the months and with the weight, and the logging tax is at most the regular tax.
Why: two rounding steps in a row could in principle break the order. They do not. -/
theorem heavyUse_mono (w z m k : Int) (hw : w ≤ z) (h0 : 0 ≤ m) (hm : m ≤ k) :
    0 ≤ heavyUse.run [w, m, 1, 0, 0, 0, 0, 0, 0] ∧ heavyUse.run [w, m, 1, 0, 0, 0, 0, 0, 0] ≤ heavyUse.run [w, m, 0, 0, 0, 0, 0, 0, 0] ∧ heavyUse.run [w, m, 0, 0, 0, 0, 0, 0, 0] ≤ heavyUse.run [z, k, 0, 0, 0, 0, 0, 0, 0] ∧ heavyUse.run [w, m, 1, 0, 0, 0, 0, 0, 0] ≤ heavyUse.run [z, k, 1, 0, 0, 0, 0, 0, 0] := by
  have hz := heavyAnnual_edges.2.2.2.2.2 w z hw
  have h1 : heavyAnnual.run [w] * m ≤ heavyAnnual.run [z] * k :=
    Int.le_trans (Int.mul_le_mul_of_nonneg_right hz.2.1 h0) (Int.mul_le_mul_of_nonneg_left hm (by omega))
  have h2 : 0 ≤ heavyAnnual.run [w] * m := Int.mul_nonneg hz.1 h0
  have h3 := halfUp_mono (d := 12) (by decide) h1
  have h4 : 0 ≤ halfUp.run [heavyAnnual.run [w] * m, 12] := by
    show 0 ≤ (heavyAnnual.run [w] * m + 12 / 2) / 12; omega
  rw [(heavyUse_eval w m).1, (heavyUse_eval w m).2, (heavyUse_eval z k).1, (heavyUse_eval z k).2]
  omega

/-- Form 2290, page 2, column (1)(a), followed by Table I of its instructions (August to June), in cents. One line per weight category A to V, read from the archived text by a script. -/
def hvRegularTable : List (List Int) :=
  [[10000, 9167, 8333, 7500, 6667, 5833, 5000, 4167, 3333, 2500, 1667, 833],
   [12200, 11183, 10167, 9150, 8133, 7117, 6100, 5083, 4067, 3050, 2033, 1017],
   [14400, 13200, 12000, 10800, 9600, 8400, 7200, 6000, 4800, 3600, 2400, 1200],
   [16600, 15217, 13833, 12450, 11067, 9683, 8300, 6917, 5533, 4150, 2767, 1383],
   [18800, 17233, 15667, 14100, 12533, 10967, 9400, 7833, 6267, 4700, 3133, 1567],
   [21000, 19250, 17500, 15750, 14000, 12250, 10500, 8750, 7000, 5250, 3500, 1750],
   [23200, 21267, 19333, 17400, 15467, 13533, 11600, 9667, 7733, 5800, 3867, 1933],
   [25400, 23283, 21167, 19050, 16933, 14817, 12700, 10583, 8467, 6350, 4233, 2117],
   [27600, 25300, 23000, 20700, 18400, 16100, 13800, 11500, 9200, 6900, 4600, 2300],
   [29800, 27317, 24833, 22350, 19867, 17383, 14900, 12417, 9933, 7450, 4967, 2483],
   [32000, 29333, 26667, 24000, 21333, 18667, 16000, 13333, 10667, 8000, 5333, 2667],
   [34200, 31350, 28500, 25650, 22800, 19950, 17100, 14250, 11400, 8550, 5700, 2850],
   [36400, 33367, 30333, 27300, 24267, 21233, 18200, 15167, 12133, 9100, 6067, 3033],
   [38600, 35383, 32167, 28950, 25733, 22517, 19300, 16083, 12867, 9650, 6433, 3217],
   [40800, 37400, 34000, 30600, 27200, 23800, 20400, 17000, 13600, 10200, 6800, 3400],
   [43000, 39417, 35833, 32250, 28667, 25083, 21500, 17917, 14333, 10750, 7167, 3583],
   [45200, 41433, 37667, 33900, 30133, 26367, 22600, 18833, 15067, 11300, 7533, 3767],
   [47400, 43450, 39500, 35550, 31600, 27650, 23700, 19750, 15800, 11850, 7900, 3950],
   [49600, 45467, 41333, 37200, 33067, 28933, 24800, 20667, 16533, 12400, 8267, 4133],
   [51800, 47483, 43167, 38850, 34533, 30217, 25900, 21583, 17267, 12950, 8633, 4317],
   [54000, 49500, 45000, 40500, 36000, 31500, 27000, 22500, 18000, 13500, 9000, 4500],
   [55000, 50417, 45833, 41250, 36667, 32083, 27500, 22917, 18333, 13750, 9167, 4583]]

/-- Form 2290, page 2, column (1)(b), followed by Table II of its instructions, in cents. -/
def hvLoggingTable : List (List Int) :=
  [[7500, 6875, 6249, 5625, 5000, 4374, 3750, 3125, 2499, 1875, 1250, 624],
   [9150, 8387, 7625, 6862, 6099, 5337, 4575, 3812, 3050, 2287, 1524, 762],
   [10800, 9900, 9000, 8100, 7200, 6300, 5400, 4500, 3600, 2700, 1800, 900],
   [12450, 11412, 10374, 9337, 8300, 7262, 6225, 5187, 4149, 3112, 2075, 1037],
   [14100, 12924, 11750, 10575, 9399, 8225, 7050, 5874, 4700, 3525, 2349, 1175],
   [15750, 14437, 13125, 11812, 10500, 9187, 7875, 6562, 5250, 3937, 2625, 1312],
   [17400, 15950, 14499, 13050, 11600, 10149, 8700, 7250, 5799, 4350, 2900, 1449],
   [19050, 17462, 15875, 14287, 12699, 11112, 9525, 7937, 6350, 4762, 3174, 1587],
   [20700, 18975, 17250, 15525, 13800, 12075, 10350, 8625, 6900, 5175, 3450, 1725],
   [22350, 20487, 18624, 16762, 14900, 13037, 11175, 9312, 7449, 5587, 3725, 1862],
   [24000, 21999, 20000, 18000, 15999, 14000, 12000, 9999, 8000, 6000, 3999, 2000],
   [25650, 23512, 21375, 19237, 17100, 14962, 12825, 10687, 8550, 6412, 4275, 2137],
   [27300, 25025, 22749, 20475, 18200, 15924, 13650, 11375, 9099, 6825, 4550, 2274],
   [28950, 26537, 24125, 21712, 19299, 16887, 14475, 12062, 9650, 7237, 4824, 2412],
   [30600, 28050, 25500, 22950, 20400, 17850, 15300, 12750, 10200, 7650, 5100, 2550],
   [32250, 29562, 26874, 24187, 21500, 18812, 16125, 13437, 10749, 8062, 5375, 2687],
   [33900, 31074, 28250, 25425, 22599, 19775, 16950, 14124, 11300, 8475, 5649, 2825],
   [35550, 32587, 29625, 26662, 23700, 20737, 17775, 14812, 11850, 8887, 5925, 2962],
   [37200, 34100, 30999, 27900, 24800, 21699, 18600, 15500, 12399, 9300, 6200, 3099],
   [38850, 35612, 32375, 29137, 25899, 22662, 19425, 16187, 12950, 9712, 6474, 3237],
   [40500, 37125, 33750, 30375, 27000, 23625, 20250, 16875, 13500, 10125, 6750, 3375],
   [41250, 37812, 34374, 30937, 27500, 24062, 20625, 17187, 13749, 10312, 6875, 3437]]

/-- Heaviest whole-thousand weight of category number `i` (0 = A, 21 = V). -/
def hvCategory (i : Nat) : Int := 55000 + 1000 * i
/-- The rule evaluated on every cell of a Form 2290 table: 22 categories by 12 down to 1 months. -/
def hvCells (logging : Int) : List (List Int) :=
  (List.range 22).map fun (i : Nat) => (List.range 12).map fun (j : Nat) => heavyUse.run [hvCategory i, 12 - (j : Int), logging, 0, 0, 0, 0, 0, 0]

/-- **All 528 amounts printed by the IRS for Form 2290 are reproduced to the cent.**
Law: Form 2290 (Rev. July 2026), page 2, and its instructions, Partial-Period Tax Tables I and II.
Says: for each of the 22 weight categories, both kinds of vehicle and each of the 12 starting months, the rule gives the printed amount.
Why: this is the evidence for the rounding rule. The tables were extracted from the archived text by a script, and Lean's kernel does the comparison.
Limits: each category is tested at its top weight; `heavyAnnual_correct` shows that all weights of a category pay the same. -/
theorem form2290_tables : hvCells 0 = hvRegularTable ∧ hvCells 1 = hvLoggingTable := by decide +kernel

/-- Table cells that a different rounding of the logging tax would get wrong. -/
def hvMisses (f : Int → Int → Int) : Nat :=
  ((List.range 22).flatMap fun (i : Nat) => (List.range 11).filter fun (j : Nat) => f (heavyAnnual.run [hvCategory i]) (11 - (j : Int)) ≠ ((hvLoggingTable.getD i []).getD (j + 1) 0)).length

/-- **Only one of four plausible roundings reproduces the logging table; the ordinary one misses 110 of 242 cells.**
Law: Instructions for Form 2290, Table II; the general rule is IRC 6313.
Says: of the 242 printed part-year logging amounts, rounding the exact 75% once, half up, misses 110; rounding the regular tax and then its 75%, both half up, misses 94; dropping the fraction of the exact
75% misses 44; rounding the regular tax to the cent and then dropping the fraction of its 75% misses none.
Why: a program that uses the general rounding rule here is one cent off in almost half of all cases, and electronic filing compares with the table. -/
theorem logging_rounding_evidence :
    hvMisses (fun a m => halfUp.run [a * m * 75000, 1200000]) = 110 ∧ hvMisses (fun a m => halfUp.run [halfUp.run [a * m, 12] * 75000, 100000]) = 94 ∧
    hvMisses (fun a m => a * m * 75000 / 1200000) = 44 ∧ hvMisses (fun a m => halfUp.run [a * m, 12] * 75000 / 100000) = 0 := by decide +kernel

/-- **Worked examples of the highway use tax regulation.**
Law: 26 CFR 41.4481-1(d), Examples 1 to 4; Instructions for Form 2290 (over 75,000 pounds, first used in October).
Says: 56,000 lb for a year is $122; 60,000 lb from August $192.50; 70,000 lb for 3, 9 and 2 months $107.50, $322.50 and $71.67; over 75,000 lb for 9 months $412.50.
Why: these are the only worked examples the government publishes for this tax. Months of ownership before a sale use the same fraction. -/
theorem heavy_examples : heavyUse.run [56000, 12, 0, 0, 0, 0, 0, 0, 0] = 12200 ∧ heavyUse.run [60000, 11, 0, 0, 0, 0, 0, 0, 0] = 19250 ∧ heavyUse.run [70000, 3, 0, 0, 0, 0, 0, 0, 0] = 10750 ∧ heavyUse.run [70000, 9, 0, 0, 0, 0, 0, 0, 0] = 32250 ∧
    heavyUse.run [70000, 2, 0, 0, 0, 0, 0, 0, 0] = 7167 ∧ heavyUse.run [80000, 9, 0, 0, 0, 0, 0, 0, 0] = 41250 := by decide +kernel

/-! ## Heavy truck sales, tires, gas guzzlers -/

def truckRate : Param := ⟨"heavyTruckSaleRate", 12000, "rate", "12 percent", "IRC 4051(a)(1)", irc "4051", "a tax of 12 percent of the amount for which the article is so sold"⟩
def truckPartsRate : Param := ⟨"heavyTruckPartsRate", 12000, "rate", "12 percent", "IRC 4051(b)(1)", irc "4051", "a tax equal to 12 percent of the price of such part or accessory and its installation"⟩
def truckPartsFrom : Param := ⟨"heavyTruckPartsAllowance", 100000, "cents", "$1,000", "IRC 4051(b)(2)(B)", irc "4051", "described in paragraph (1) with respect to any vehicle does not exceed $1,000"⟩

def truckMarkup : Param := ⟨"truckPresumedMarkup", 4000, "rate", "4%", "IRS Publication 510, IRC 4052", "federal/pubs/p510.raw.txt", "The presumed markup percentage to be used for trucks and truck-tractors is 4%."⟩
def truckSale : Rule :=
  { fn := "HeavyTruckRetailTax", title := "Heavy truck and trailer retail tax", jur := "federal", cat := "excise"
    records := ["fed-heavy-truck-retail"], cite := "IRC 4051(a)(1), (d)"
    doc := "the 12% retail tax after any required markup, less eligible tire tax."
    inputs := [amt "price" "Invoice price including parts and preparation before trade-in, without federal excise or separately stated state or local retail tax", amt "tireTax" "Federal tire tax (IRC 4071) already paid on its tires", exciseFlag "markup" "Does the 4% manufacturer markup apply to this truck or tractor (exclude trailers and remanufactured vehicles)?"]
    body := .letE "rate" (.ifEq (v 2) 1 (truckRate.e * (rateScale + truckMarkup) / rateScale) truckRate) <|
      .max 0 (atRate (v 0) (v 3) - v 1) }
def truckParts : Rule :=
  { fn := "HeavyTruckPartsTax", title := "Tax on parts added to a new heavy truck", jur := "federal", cat := "excise"
    records := ["fed-heavy-truck-retail"], cite := "IRC 4051(b)"
    doc := "the 12% tax on parts and accessories, with installation, added to a taxable truck or trailer within six months of its first use. Nothing is due up to a total of $1,000; above that the whole total is taxed. Replacement parts do not count."
    inputs := [amt "partsAndLabor" "Total price of parts and installation in the six months"]
    body := .ifLe (v 0) truckPartsFrom 0 (atRate (v 0) truckPartsRate) }

/-- **Heavy truck tax: 12% of the price, or of the price plus 4%, less the tire tax, never below zero.**
Law: IRC 4051(a)(1): "12 percent of the amount for which the article is so sold"; 4051(d): the tire tax is "allowed as a credit". IRC 4052(b) and Publication 510, Presumptive retail sales price: "The presumed markup percentage to be used for trucks and truck-tractors is 4%."
Says: let t be the nearest cent to 12% of the price, and m the nearest cent to 12.48%, which is 12% of the price plus 4%. Without the markup the tax is t minus the tire tax, with the markup m minus the tire tax, or zero if the tire tax is larger. In both cases a dollar of tire tax never saves more than a dollar.
A price of $100,000 with the markup and no tire tax costs $12,480.
Why: the credit is taken off the tax, not off the price. Deducting it from the price would lose 88% of it. The markup applies to some sales by a maker or importer and is easy to forget; without it the example would come out at $12,000.
Limits: whether the markup applies is an input. -/
theorem truckSale_correct (p c : Int) (hp : 0 ≤ p) (hc : 0 ≤ c) :
    ∃ t m, Nearest t (p * 12000) 100000 ∧ Nearest m (p * 12480) 100000 ∧ truckSale.run [p, c, 0] = max 0 (t - c) ∧ truckSale.run [p, c, 1] = max 0 (m - c) ∧
      truckSale.run [p, 0, 0] = t ∧ truckSale.run [p, 0, 1] = m ∧ truckSale.run [p, 0, 0] - c ≤ truckSale.run [p, c, 0] ∧ truckSale.run [p, 0, 1] - c ≤ truckSale.run [p, c, 1] ∧
      truckSale.run [10000000, 0, 1] = 1248000 := by
  have e : ∀ c, truckSale.run [p, c, 0] = max 0 ((p * 12000 + 100000 / 2) / 100000 - c) := fun _ => rfl
  have f : ∀ c, truckSale.run [p, c, 1] = max 0 ((p * 12480 + 100000 / 2) / 100000 - c) := fun _ => rfl
  refine ⟨(p * 12000 + 100000 / 2) / 100000, (p * 12480 + 100000 / 2) / 100000, halfUp_nearest _ 100000 (by decide), halfUp_nearest _ 100000 (by decide), e c, f c, ?_, ?_, ?_, ?_, by decide +kernel⟩ <;>
    simp only [e, f] <;> omega

/-- **Truck parts: the $1,000 allowance is a cliff, not a deduction.**
Law: IRC 4051(b)(2)(B): no tax if the total "does not exceed $1,000"; Publication 510 example: $850 and $300 of parts, "Tax of $138 (12% of $1,150)".
Says: at $1,000.00 nothing is due; at $1,000.01 the tax is $120.00; above the limit the tax is the nearest cent to 12% of the whole total; the IRS example comes out at $138.00.
Why: treating the $1,000 as a deduction would charge $18 instead of $138 in the example. -/
theorem truckParts_correct (x : Int) :
    (x ≤ 100000 → truckParts.run [x] = 0) ∧ (100000 < x → Nearest (truckParts.run [x]) (x * 12000) 100000) ∧
    truckParts.run [100001] = 12000 ∧ truckParts.run [85000 + 30000] = 13800 := by
  have e : truckParts.run [x] = if x ≤ 100000 then 0 else halfUp.run [x * 12000, 100000] := rfl
  refine ⟨fun h => ?_, fun h => ?_, by decide +kernel, by decide +kernel⟩
  · rw [e, ite_eq_left h]
  · rw [e, ite_eq_right (by omega)]; exact halfUp_nearest _ _ (by decide)

def tireQuote : String := "a tax at the rate of 9.45 cents (4.725 cents in the case of a biasply tire or super single tire) for each 10 pounds so much of the maximum rated load capacity thereof as exceeds 3,500 pounds"
def tireRate : Param := ⟨"tireRate", 94500, "ucents", "9.45 cents", "IRC 4071(a)", irc "4071", tireQuote⟩
def tireHalfRate : Param := ⟨"tireBiasPlyRate", 47250, "ucents", "4.725 cents", "IRC 4071(a)", irc "4071", tireQuote⟩
def tirePounds : Param := ⟨"tireStepPounds", 10, "count", "10 pounds", "IRC 4071(a)", irc "4071", tireQuote⟩
def tireFloor : Param := ⟨"tireUntaxedPounds", 3500, "count", "3,500 pounds", "IRC 4071(a)", irc "4071", tireQuote⟩

def tires : Rule :=
  { fn := "HighwayTireTax", title := "Heavy tire tax", jur := "federal", cat := "excise"
    records := ["fed-tires"], cite := "IRC 4071(a); Instructions for Form 720, IRS Nos. 108, 109, 113"
    doc := "the manufacturer's or importer's tax on highway tires rated for more than 3,500 pounds: 9.45 cents for each 10 pounds of rated load above that, or half for bias ply and most super single tires. The sources do not settle partial ten-pound units. We prorate them. At 3,501 pounds one standard tire costs 1 cent here and zero counting only full units."
    inputs := [whole "tires" "Number of tires of this rating" 10000000, whole "ratedLoad" "Maximum rated load of one tire, in pounds" 100000,
      choice "kind" "Kind of tire" ["Standard tire or super single for steering", "Bias ply or other super single"]]
    body := .letE "unitRate" (.ifEq (v 2) 0 tireRate tireHalfRate) <| halfUp.app [v 0 * .max 0 (v 1 - tireFloor) * v 3, tirePounds.e * ucentsPerCent.e] }

theorem tires_eval (n p : Int) : tires.run [n, p, 0] = halfUp.run [n * max 0 (p - 3500) * 94500, 100000] ∧
    tires.run [n, p, 1] = halfUp.run [n * max 0 (p - 3500) * 47250, 100000] := ⟨rfl, rfl⟩

/-- **Tire tax: 9.45 cents (4.725) per 10 pounds of rated load above 3,500, for all tires together, to the nearest cent.**
Law: IRC 4071(a).
Says: the tax is the nearest cent to tires × (rated load − 3,500) × rate ÷ 10; a tire rated 3,500 pounds or less is free.
Why: one tire's tax is usually not a whole number of cents, so rounding per tire and then multiplying would be off by up to half a cent for every tire in the shipment.
Limits: proportional treatment of a partial ten is an assumption. See `tires_part_step` and `proofs/AMBIGUITIES.md`. -/
theorem tires_correct (n p : Int) :
    Nearest (tires.run [n, p, 0]) (n * max 0 (p - 3500) * 94500) 100000 ∧ Nearest (tires.run [n, p, 1]) (n * max 0 (p - 3500) * 47250) 100000 ∧
    (p ≤ 3500 → tires.run [n, p, 0] = 0 ∧ tires.run [n, p, 1] = 0) := by
  rw [(tires_eval n p).1, (tires_eval n p).2]
  refine ⟨halfUp_nearest _ _ (by decide), halfUp_nearest _ _ (by decide), fun h => ?_⟩
  rw [show max 0 (p - 3500) = 0 by omega, Int.mul_zero, Int.zero_mul, Int.zero_mul]
  exact ⟨by decide +kernel, by decide +kernel⟩

/-- **The open question about a part of 10 pounds is worth less than 9.45 cents a tire.**
Law: IRC 4071(a) says "for each 10 pounds" without "or fraction thereof", unlike IRC 4481(a).
Says: before rounding, taxing in proportion (this kernel) is at least the tax on completed tens of pounds and exceeds it by less than one unit rate per tire; if the load above 3,500 is a multiple of 10 the two are equal.
Why: the law is silent, so the kernel shows how much the choice can matter instead of hiding it. -/
theorem tires_part_step (n p : Int) (hn : 0 ≤ n) (hp : 3500 ≤ p) :
    n * (10 * ((p - 3500) / 10)) * 94500 ≤ n * max 0 (p - 3500) * 94500 ∧ n * max 0 (p - 3500) * 94500 ≤ n * (10 * ((p - 3500) / 10)) * 94500 + n * 9 * 94500 ∧
    ((p - 3500) % 10 = 0 → n * (10 * ((p - 3500) / 10)) = n * max 0 (p - 3500)) := by
  have h1 : n * (10 * ((p - 3500) / 10)) ≤ n * max 0 (p - 3500) := Int.mul_le_mul_of_nonneg_left (by omega) hn
  have h2 : n * max 0 (p - 3500) ≤ n * (10 * ((p - 3500) / 10) + 9) := Int.mul_le_mul_of_nonneg_left (by omega) hn
  rw [Int.mul_add] at h2
  refine ⟨by omega, by omega, fun h => ?_⟩
  rw [show 10 * ((p - 3500) / 10) = max 0 (p - 3500) by omega]

/-- One line of the gas guzzler table: lowest fuel economy of the line, and the tax. -/
def guz (i shown : String) (mpg : Int) (tax : Int) (taxShown quote : String) : Param × Param :=
  (⟨"gasGuzzlerFrom" ++ i, mpg, "rate", shown, "IRC 4064(a)", irc "4064", quote⟩, ⟨"gasGuzzlerTax" ++ i, tax, "cents", taxShown, "IRC 4064(a)", irc "4064", quote⟩)
def guzzlerLines : List (Param × Param) :=
  [guz "1" "22.5" 2250000 0 "$0" "At least 22.5 | $0 |", guz "2" "21.5" 2150000 100000 "1,000" "At least 21.5 but less than 22.5 | 1,000 |",
   guz "3" "20.5" 2050000 130000 "1,300" "At least 20.5 but less than 21.5 | 1,300 |", guz "4" "19.5" 1950000 170000 "1,700" "At least 19.5 but less than 20.5 | 1,700 |",
   guz "5" "18.5" 1850000 210000 "2,100" "At least 18.5 but less than 19.5 | 2,100 |", guz "6" "17.5" 1750000 260000 "2,600" "At least 17.5 but less than 18.5 | 2,600 |",
   guz "7" "16.5" 1650000 300000 "3,000" "At least 16.5 but less than 17.5 | 3,000 |", guz "8" "15.5" 1550000 370000 "3,700" "At least 15.5 but less than 16.5 | 3,700 |",
   guz "9" "14.5" 1450000 450000 "4,500" "At least 14.5 but less than 15.5 | 4,500 |", guz "10" "13.5" 1350000 540000 "5,400" "At least 13.5 but less than 14.5 | 5,400 |",
   guz "11" "12.5" 1250000 640000 "6,400" "At least 12.5 but less than 13.5 | 6,400 |"]
def guzzlerWorst : Param := ⟨"gasGuzzlerTaxBelow", 770000, "cents", "7,700", "IRC 4064(a)", irc "4064", "Less than 12.5 | 7,700."⟩

/-- `x` is in tenths of a mile per gallon, thresholds are per 100,000, so both sides are brought to the same scale. -/
def guzzlerE (x : Expr) : List (Param × Param) → Expr
  | [] => guzzlerWorst
  | (a, t) :: r => .ifLe (a.e * 10) (x * rateScale) t (guzzlerE x r)
def guzzler : Rule :=
  { fn := "GasGuzzlerTax", title := "Gas guzzler tax", jur := "federal", cat := "excise"
    records := ["fed-gas-guzzler"], cite := "IRC 4064(a); 26 CFR 48.4064-1(b)(6)"
    doc := "the manufacturer's or importer's tax on one passenger car whose EPA combined fuel economy is below 22.5 miles per gallon. Light trucks, SUVs and cars over 6,000 pounds are not covered."
    inputs := [whole "mpgTenths" "Combined fuel economy in tenths of a mile per gallon (22.5 mpg is 225), as set by the EPA" 10000]
    body := guzzlerE (v 0) guzzlerLines }

/-- The table of IRC 4064(a) written as a step function: how many of the thresholds the car misses selects the tax. -/
def guzzlerSpec (t : Int) : Int :=
  ([0, 100000, 130000, 170000, 210000, 260000, 300000, 370000, 450000, 540000, 640000, 770000] : List Int).getD
    (([225, 215, 205, 195, 185, 175, 165, 155, 145, 135, 125] : List Int).filter (t < ·)).length 0

/-- **Gas guzzler tax: the table of the Code, at every tenth of a mile per gallon.**
Law: IRC 4064(a); 26 CFR 48.4064-1(b)(6): fuel economy is "rounded to the nearest .1 mile per gallon".
Says: the tax equals the table amount for every fuel economy; at 22.5 it is zero, at 22.4 it is $1,000; better economy never costs more; the tax is never above $7,700.
Why: every line of the table begins with "at least", so each boundary value belongs to the cheaper line. Off-by-one-tenth errors cost $300 to $1,300 per car. -/
theorem guzzler_correct :
    (∀ t : Int, 0 ≤ t → guzzler.run [t] = guzzlerSpec t) ∧ guzzler.run [225] = 0 ∧ guzzler.run [224] = 100000 ∧ guzzler.run [125] = 640000 ∧ guzzler.run [124] = 770000 ∧
    (∀ t u : Int, 0 ≤ t → t ≤ u → 0 ≤ guzzler.run [u] ∧ guzzler.run [u] ≤ guzzler.run [t] ∧ guzzler.run [t] ≤ 770000) := by
  have low : ∀ t : Fin 226, guzzler.run [(t : Nat)] = guzzlerSpec (t : Nat) := by decide +kernel
  have ord : ∀ t : Fin 225, 0 ≤ guzzler.run [((t + 1 : Nat) : Int)] ∧ guzzler.run [((t + 1 : Nat) : Int)] ≤ guzzler.run [((t : Nat) : Int)] := by decide +kernel
  have top : guzzler.run [0] = 770000 := by decide +kernel
  have big : ∀ t : Int, 225 ≤ t → guzzler.run [t] = 0 := fun t h => by
    show (if (2250000 : Int) * 10 ≤ t * 100000 then (0 : Int) else _) = 0
    rw [ite_eq_left (by omega)]
  have spec : ∀ t : Int, 225 ≤ t → guzzlerSpec t = 0 := fun t h => by
    unfold guzzlerSpec
    rw [show (([225, 215, 205, 195, 185, 175, 165, 155, 145, 135, 125] : List Int).filter (t < ·)) = [] from by
      rw [List.filter_eq_nil_iff]; intro a ha; simp at ha; simp; omega]
    rfl
  have step : ∀ (n : Nat) (t : Nat), 0 ≤ guzzler.run [((t + n : Nat) : Int)] ∧ guzzler.run [((t + n : Nat) : Int)] ≤ guzzler.run [(t : Int)] := by
    have one : ∀ t : Nat, 0 ≤ guzzler.run [((t + 1 : Nat) : Int)] ∧ guzzler.run [((t + 1 : Nat) : Int)] ≤ guzzler.run [(t : Int)] := by
      intro t
      by_cases h : t < 225
      · exact ord ⟨t, h⟩
      · rw [big _ (by omega), big _ (by omega)]; omega
    have pos : ∀ t : Nat, 0 ≤ guzzler.run [(t : Int)] := by
      intro t; cases t with
      | zero => show 0 ≤ guzzler.run [0]; rw [top]; decide
      | succ t => exact (one t).1
    intro n; induction n with
    | zero => intro t; exact ⟨pos t, Int.le_refl _⟩
    | succ n ih => intro t; exact ⟨(one (t + n)).1, Int.le_trans (one (t + n)).2 (ih t).2⟩
  refine ⟨fun t h => ?_, by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, fun t u h0 h => ?_⟩
  · by_cases h' : t < 226
    · have := low ⟨t.toNat, by omega⟩
      rwa [show ((t.toNat : Nat) : Int) = t by omega] at this
    · rw [big t (by omega), spec t (by omega)]
  · have a := step (u - t).toNat t.toNat
    have b := step t.toNat 0
    rw [show ((t.toNat + (u - t).toNat : Nat) : Int) = u by omega, show ((t.toNat : Nat) : Int) = t by omega] at a
    rw [show ((0 + t.toNat : Nat) : Int) = t by omega, show ((0 : Nat) : Int) = 0 by rfl, top] at b
    exact ⟨a.1, a.2, b.2⟩

/-! ## Air travel, freight, telephone, tanning -/

def airTicketRate : Param := ⟨"airTicketRate", 7500, "rate", "7.5 percent", "IRC 4261(a)", irc "4261", "on the amount paid for taxable transportation of any person a tax equal to 7.5 percent of the amount so paid"⟩
def airSegment : Param := ⟨"airSegmentTax", 530, "cents", "$5.30", "Rev. Proc. 2025-32, sec. 4.44; IRC 4261(b)(1)", rp2532raw, "on the amount paid for each domestic segment of taxable air transportation is $5.30."⟩
def airIntl : Param := ⟨"airInternationalTax", 23400000, "ucents", "$23.40", "Rev. Proc. 2025-32, sec. 4.44; IRC 4261(c)(1)", rp2532raw, "if the transportation begins or ends in the United States, generally is $23.40."⟩
def airAlaska : Param := ⟨"airAlaskaHawaiiTax", 11700000, "ucents", "$11.70", "Rev. Proc. 2025-32, sec. 4.44; IRC 4261(c)(3)", rp2532raw, "beginning or ending in Alaska or Hawaii, and the tax applies only to departures. For calendar year 2026, the rate of tax is $11.70."⟩
def airCargoRate : Param := ⟨"airCargoRate", 6250, "rate", "6.25 percent", "IRC 4271(a)", irc "4271", "of property a tax equal to 6.25 percent of the amount so paid for such transportation"⟩
def phoneRate : Param := ⟨"localTelephoneRate", 3000, "rate", "3 percent", "IRC 4251(b)(2)", irc "4251", "The term “applicable percentage” means 3 percent."⟩
def tanningRate : Param := ⟨"tanningRate", 10000, "rate", "10 percent", "IRC 5000B(a)", irc "5000B", "on any indoor tanning service a tax equal to 10 percent of the amount paid for such service"⟩

def excise27 (name : String) (val : Int) (unit shown cite quote : String) : Param :=
  ⟨name, val, unit, shown, "Rev. Proc. 2026-35, IRC " ++ cite, "federal/pubs/rp-26-35.txt", quote⟩
def segment27 := excise27 "airSegmentTax2027" 550 "cents" "$5.50" "4261(b)" "each domestic segment of taxable air transportation is $5.50."
def intl27 := excise27 "airInternationalTax2027" 24100000 "ucents" "$24.10" "4261(c)" "if the transportation begins or ends in the United States, generally is $24.10."
def alaska27 := excise27 "airAlaskaHawaiiTax2027" 12100000 "ucents" "$12.10" "4261(c)" "departures. For calendar year 2027, the rate of tax is $12.10."
def arrow27 := excise27 "arrowShaftRate2027" 670000 "ucents" "$0.67" "4161(b)" "of a type used in the manufacture of certain arrows is $0.67 per shaft."
def airYear := choice "year" "Calendar year of payment" ["2026", "2027"]
def airTicket : Rule :=
  { fn := "AirTicketTax", title := "Domestic air ticket tax", jur := "federal", cat := "excise"
    records := ["fed-air-passenger"], cite := "IRC 4261(a), (b), (e)(4)(C)–(D) and Rev. Procs. 2025-32, 2026-35"
    doc := "7.5% of the taxable payment plus a charge per passenger per domestic segment at the earlier of the payment and segment start years. Group segments by start year and include the fare only once."
    inputs := [amt "fare" "Taxable fare or charter price before tax, zero if already counted for this payment",
      whole "passengerSegments" "Taxable domestic segments beginning in the selected year, counted per passenger" 1000000000,
      choice "paymentYear" "Calendar year of payment" ["2026", "2027"],
      choice "segmentYear" "Calendar year the domestic segment begins" ["2026", "2027"]]
    body := .letE "segment" (.ifEq (.min (v 2) (v 3)) 0 airSegment segment27) <|
      atRate (v 0) airTicketRate + v 1 * v 4 }
def airInternational : Rule :=
  { fn := "InternationalAirTax", title := "International air travel facilities tax", jur := "federal", cat := "excise"
    records := ["fed-air-passenger"], cite := "IRC 4261(c), (e)(4) and Rev. Procs. 2025-32, 2026-35"
    doc := "the facilities tax per passenger for each qualifying arrival or departure. This uses the payment year. The domestic segment timing rule does not specify which year controls here."
    inputs := [whole "trips" "Passengers times taxable arrivals or departures", choice "route" "Kind of trip"
      ["International arrival or departure", "Departure to or from Alaska or Hawaii"], airYear]
    body := .letE "rate" (.ifEq (v 2) 0 (.ifEq (v 1) 0 airIntl airAlaska) (.ifEq (v 1) 0 intl27 alaska27)) <|
      halfUp.app [v 0 * v 3, ucentsPerCent] }
def airCargo : Flat := { fn := "AirCargoTax", title := "Air freight tax", jur := "federal", cat := "excise", records := ["fed-air-cargo"], cite := "IRC 4271(a)", doc := "the 6.25% tax on amounts paid to ship property by air within the United States.", input := amt "paid" "Amount paid to the air carrier", rate := airCargoRate }
def phone : Flat := { fn := "LocalTelephoneTax", title := "Local telephone tax", jur := "federal", cat := "excise", records := ["fed-communications"], cite := "IRC 4251", doc := "the communications excise on one taxable billing group or prepaid card.", input := amt "billed" "Taxable charges in this billing group or ungrouped item, or prepaid card face value", rate := phoneRate }
def tanning : Flat := { fn := "IndoorTanningTax", title := "Indoor tanning tax", jur := "federal", cat := "excise", records := ["fed-indoor-tanning"], cite := "IRC 5000B(a)", doc := "the 10% tax a salon adds to the price of ultraviolet tanning.", input := amt "paid" "Amount paid for tanning, not counting this tax", rate := tanningRate }
def tanningIncluded : Rule :=
  { fn := "IndoorTanningTaxIncluded", title := "Indoor tanning tax inside a price", jur := "federal", cat := "excise"
    records := ["fed-indoor-tanning"], cite := "IRC 5000B(a); 26 CFR 49.5000B-1(d)(1)(i), (g) Example 1"
    doc := "the tanning tax contained in a price when the salon did not state the tax separately: the law then presumes that the price includes it."
    inputs := [amt "total" "Total charged"]
    body := v 0 - .min (v 0) (halfUp.app [v 0 * rateScale, rateScale.e + tanningRate.e]) }

/-- **Domestic flights paid for and begun in 2026 cost 7.5% of the fare plus $5.30 per taxable passenger segment.**
Law: IRC 4261(a) and (b)(1); Rev. Proc. 2025-32, sec. 4.44.
Says: after taking off the exact segment tax, what is left is the nearest cent to 7.5% of the fare; the tax is never negative.
Why: the segment tax is a fixed amount and is not part of the 7.5% base. -/
theorem airTicket_correct (fare n : Int) (hf : 0 ≤ fare) (hn : 0 ≤ n) :
    Nearest (airTicket.run [fare, n, 0, 0] - 530 * n) (fare * 7500) 100000 ∧ 0 ≤ airTicket.run [fare, n, 0, 0] := by
  have e : airTicket.run [fare, n, 0, 0] = halfUp.run [fare * 7500, 100000] + n * 530 := rfl
  have h : 0 ≤ halfUp.run [fare * 7500, 100000] := by show 0 ≤ (fare * 7500 + 100000 / 2) / 100000; omega
  refine ⟨?_, by omega⟩
  rw [show airTicket.run [fare, n, 0, 0] - 530 * n = halfUp.run [fare * 7500, 100000] by omega]
  exact halfUp_nearest _ _ (by decide)

/-- **The two air travel examples of the Form 720 instructions.**
Law: Instructions for Form 720 (Rev. June 2026): "$28.60 excise tax [($240 × 7.5%) + (2 × $5.30)]"; "$149.20 excise tax [($1,000 × 7.5%) + (2 × $5.30 × 7 passengers)]".
Says: the rule gives $28.60 for a $240 fare with two segments, and $149.20 for a $1,000 charter with seven passengers on two segments.
Why: the charter example shows that segments are counted per passenger, not per aircraft. -/
theorem airTicket_examples : airTicket.run [24000, 2, 0, 0] = 2860 ∧ airTicket.run [100000, 2 * 7, 0, 0] = 14920 := by decide +kernel

/-- **Tanning tax inside a price: price and tax always add up.**
Law: 26 CFR 49.5000B-1(d)(1)(i): "The total amount paid is presumed to include the tax if the tax is not separately stated"; Example 1(ii): "$1.36 ($15.00 × 10%/110%)".
Says: the price less the tax is the nearest cent to price ÷ 1.10, the tax is never negative, and the regulation's example comes out at $1.36; with the tax added on top of $15.00 it is $1.50 (Example 1(i)).
Why: taking 10% of the total instead would overpay the tax by a tenth. -/
theorem tanningIncluded_correct (x : Int) (hx : 0 ≤ x) :
    Nearest (x - tanningIncluded.run [x]) (x * 100000) 110000 ∧ 0 ≤ tanningIncluded.run [x] ∧ tanningIncluded.run [1500] = 136 ∧ tanning.rule.run [1500] = 150 := by
  have h := Included.correct ⟨"", "", "", "", [], "", "", default, ⟨"", 110000, "", "", "", "", ""⟩⟩ (by decide) x hx
  exact ⟨h.1, h.2, by decide +kernel, by decide +kernel⟩

/-! ## Coal, vaccines, petroleum, chemicals -/

def coalDeep : Param := ⟨"coalUndergroundRate", 1100000, "ucents", "$1.10", "IRC 4121(b)(1)", irc "4121", "the rate of tax on coal from underground mines shall be $1.10"⟩
def coalSurface : Param := ⟨"coalSurfaceRate", 550000, "ucents", "$.55", "IRC 4121(b)(2)", irc "4121", "the rate of tax on coal from surface mines shall be $.55"⟩
def coalCap : Param := ⟨"coalPriceCapRate", 4400, "rate", "4.4 percent", "IRC 4121(b)(3)", irc "4121", "the applicable percentage shall be 4.4 percent"⟩
def coal : Rule :=
  { fn := "CoalTax", title := "Coal tax", jur := "federal", cat := "excise"
    records := ["fed-coal"], cite := "IRC 4121(a), (b)"
    doc := "the producer's tax on coal sold at one price per ton: $1.10 a ton from underground mines or 55 cents from surface mines, at most 4.4% of the price. Compute lots with different prices per ton separately."
    inputs := [hundredths "tons" "Tons of 2,000 pounds", amt "price" "Sales price of this coal at the mine", choice "mine" "Kind of mine" ["Underground", "Surface"]]
    body := .letE "unitRate" (.ifEq (v 2) 0 coalDeep coalSurface) <| .min (halfUp.app [v 0 * v 3, ucentsPerCentHundredths]) (atRate (v 1) coalCap) }

theorem coal_eval (q p : Int) : coal.run [q, p, 0] = min ((q * 1100000 + 1000000 / 2) / 1000000) ((p * 4400 + 100000 / 2) / 100000) ∧
    coal.run [q, p, 1] = min ((q * 550000 + 1000000 / 2) / 1000000) ((p * 4400 + 100000 / 2) / 100000) := ⟨rfl, rfl⟩

/-- **Coal tax: the lower of the tonnage rate and 4.4% of the price, to the nearest cent; the break is at $25.00 and $12.50 a ton.**
Law: IRC 4121(a)(2): the tax on a ton "shall not exceed the applicable percentage" of its price; Publication 510: "Coal will be taxed at the 4.4% rate if the selling price is less than $25 a ton for underground-mined coal and less than $12.50 a ton for surface-mined coal."
Says: the tax is the nearest cent to the smaller of the two exact amounts (written over the common divisor 1,000,000), and the percentage is the smaller one exactly when the price is below $25.00 (underground) or $12.50 (surface) a ton.
Why: the statute does not mention $25 or $12.50. They follow from it, and the IRS states them, so this checks both the rates and the comparison. -/
theorem coal_correct (q p : Int) :
    Nearest (coal.run [q, p, 0]) (min (q * 1100000) (p * 44000)) 1000000 ∧ Nearest (coal.run [q, p, 1]) (min (q * 550000) (p * 44000)) 1000000 ∧
    (p * 44000 < q * 1100000 ↔ 100 * p < 2500 * q) ∧ (p * 44000 < q * 550000 ↔ 100 * p < 1250 * q) := by
  rw [(coal_eval q p).1, (coal_eval q p).2]; unfold Nearest
  refine ⟨?_, ?_, ?_, ?_⟩ <;> omega

/-- **The coal example of Publication 510.**
Law: Publication 510: "If you sell 21,000 pounds (10.5 tons) of coal from an underground mine for $525, the price per ton is $50. The tax is $1.10 × 10.5 tons ($11.55)."
Says: the rule gives $11.55.
Why: official example; it also shows that part tons are taxed in proportion. -/
theorem coal_example : coal.run [1050, 52500, 0] = 1155 := by decide +kernel

def vaccineRate : Param := ⟨"vaccineTaxPerDose", 75, "cents", "75 cents", "IRC 4131(b)(1)", irc "4131", "The amount of the tax imposed by subsection (a) shall be 75 cents per dose of any taxable vaccine."⟩
def vaccine : Rule :=
  { fn := "VaccineTax", title := "Vaccine tax", jur := "federal", cat := "excise"
    records := ["fed-vaccines"], cite := "IRC 4131(b)"
    doc := "the gross tax before credits, at 75 cents per whole dose for each listed vaccine in it (MMR contains three)."
    inputs := [whole "doses" "Whole doses sold or used before returns or destruction credits" 10000000000, whole "vaccines" "Taxable vaccines combined in one dose" 20 1]
    body := v 0 * v 1 * vaccineRate }

/-- **Vaccine tax: 75 cents per dose for each vaccine in it, with nothing to round.**
Law: IRC 4131(b)(2): the tax on a combination "shall be the sum of the amounts for the vaccines which are so included"; Instructions for Form 720: MMR "is $2.25 (3 x $.75)".
Says: the tax is 75 cents × doses × vaccines, is additive in both, and gives $2.25 for one dose of MMR.
Why: charging a combination as one dose would undercharge MMR by two thirds. -/
theorem vaccine_correct (d e k l : Int) : vaccine.run [d, k] = 75 * (d * k) ∧ vaccine.run [d + e, k] = vaccine.run [d, k] + vaccine.run [e, k] ∧
    vaccine.run [d, k + l] = vaccine.run [d, k] + vaccine.run [d, l] ∧ vaccine.run [1, 3] = 225 := by
  have h : ∀ x y : Int, vaccine.run [x, y] = 75 * (x * y) := fun x y => by show x * y * 75 = _; omega
  refine ⟨h d k, ?_, ?_, rfl⟩
  · rw [h, h, h, Int.add_mul]; omega
  · rw [h, h, h, Int.mul_add]; omega

def petroleumRate : Param := ⟨"petroleumSuperfundRate", 180000, "ucents", "$0.18", "Instructions for Form 6627 (Rev. January 2026), Part I; IRC 4611(c)", i6627, "For 2026, the petroleum Superfund tax rate is $0.18 per barrel."⟩
def petroleumRate27 : Param := ⟨"petroleumSuperfundRate2027", 180000, "ucents", "$0.18", "Rev. Proc. 2026-35, sec. 3.49, IRC 4611(c)", "federal/pubs/rp-26-35.txt",
  "Hazardous Substance Superfund financing rate of $0.18 per barrel under § 4611(c)(2)(A) and the applicable Oil Spill Liability Trust Fund financing rate of $0.00 per barrel"⟩
def barrelGallons : Param := ⟨"gallonsPerOilBarrel", 42, "count", "42", "IRC 4612(a)(8)", irc "4612", "The term “barrel” means 42 United States gallons."⟩
def petroleum : Rule :=
  { fn := "SuperfundPetroleumTax", title := "Superfund tax on crude oil and petroleum products", jur := "federal", cat := "excise"
    records := ["fed-superfund-petroleum"], cite := "IRC 4611(a)-(c), 4612(a)(8), (9), (b); Instructions for Form 6627 (Rev. January 2026), Rev. Proc. 2026-35, sec. 3.49"
    doc := "the Superfund tax per barrel of petroleum, including fractional barrels."
    inputs := [whole "barrels" "Whole barrels of 42 gallons" 10000000000, whole "gallons" "Gallons beyond the whole barrels" 41,
      exciseFlag "priorTax" "Can you establish that section 4611 tax was already imposed on this product?",
      choice "year" "Calendar year of the taxable event" ["2026", "2027"]]
    body := .ifEq (v 2) 1 0 <| .letE "rate" (.ifEq (v 3) 0 petroleumRate petroleumRate27) <|
      halfUp.app [(v 0 * barrelGallons + v 1) * v 4, barrelGallons.e * ucentsPerCent.e] }

/-- **Petroleum tax: 18 cents a barrel, part barrels by the gallon.**
Law: Form 6627 instructions for 2026 and Rev. Proc. 2026-35, sec. 3.49 for 2027 both give $0.18 per barrel. IRC 4612(b) bars double taxation. Under IRC 4612(a)(9) a fraction of a barrel bears "the same fraction" of the tax.
Says: documented prior tax means zero additional tax. Otherwise the tax is the nearest cent to 18 cents × gallons ÷ 42, whole barrels cost exactly 18 cents each, and one more gallon never lowers the tax.
Why: a gallon bears 0.43 cents, so rounding part barrels separately, or rounding barrels to two decimals, would drift.
Limits: first taxable event only. Documented prior section 4611 tax removes that volume under section 4612(b). Rev. Proc. 2025-32, sec. 4.45 prints $0.27 for 2026. That figure still contains the expired 9-cent oil spill rate (IRC 4611(f)(2)); see `research/notes-excise.md`. -/
theorem petroleum_correct (b g prior year : Int) :
    petroleum.run [b, g, prior, year] = (if prior = 1 then 0 else ((42 * b + g) * 180000 + 210000) / 420000) ∧
    Nearest (petroleum.run [b, g, 0, year]) ((42 * b + g) * 180000) 420000 ∧ petroleum.run [b, 0, 0, year] = 18 * b ∧
    petroleum.run [b, g, 0, year] ≤ petroleum.run [b, g + 1, 0, year] := by
  have e (b g prior : Int) : petroleum.run [b, g, prior, year] =
      (if prior = 1 then 0 else ((b * 42 + g) * 180000 + 210000) / 420000) := by
    change (if prior = 1 then 0 else ((b * 42 + g) * (if year = 0 then 180000 else 180000) + 210000) / 420000) = _
    simp
  have e0 (a n : Int) : petroleum.run [a, n, 0, year] = ((a * 42 + n) * 180000 + 210000) / 420000 := by
    rw [e, ite_eq_right (by decide)]
  refine ⟨?_, ?_, by rw [e0]; omega, by rw [e0, e0]; omega⟩
  · rw [e, Int.mul_comm 42 b]
  · rw [e0]; unfold Nearest; omega

theorem petroleum_prior_tax :
    petroleum.run [100, 0, 0, 0] = 1800 ∧ petroleum.run [100, 0, 1, 1] = 0 ∧
    petroleum.run [1, 21, 0, 1] = 27 := by decide +kernel

def chem (label go : String) (value : Int) (shown quote : String) : Item := ⟨label, ⟨go, value, "ucents", shown, "IRC 4661(b)", irc "4661", quote⟩, []⟩
def chemicals : Rated :=
  { fn := "SuperfundChemicalTax", title := "Superfund tax on chemicals", jur := "federal", cat := "excise"
    records := ["fed-superfund-chemicals"], cite := "IRC 4661(b), 4662(a)–(c), (e)"
    doc := "the manufacturer's or importer's tax on one of the 42 listed chemicals, per ton of 2,000 pounds, part tons in proportion."
    input := hundredths "tons" "Tons of 2,000 pounds (gases: the equivalent volume)"
    kind := ("chemical", "Chemical")
    first := chem "Acetylene" "chemAcetylene" 9740000 "$9.74" "Acetylene | $9.74 |"
    rest := [
      chem "Benzene" "chemBenzene" 9740000 "9.74" "Benzene | 9.74 |",
      chem "Butane" "chemButane" 9740000 "9.74" "Butane | 9.74 |",
      chem "Butylene" "chemButylene" 9740000 "9.74" "Butylene | 9.74 |",
      chem "Butadiene" "chemButadiene" 9740000 "9.74" "Butadiene | 9.74 |",
      chem "Ethylene" "chemEthylene" 9740000 "9.74" "Ethylene | 9.74 |",
      chem "Methane" "chemMethane" 6880000 "6.88" "Methane | 6.88 |",
      chem "Naphthalene" "chemNaphthalene" 9740000 "9.74" "Napthalene | 9.74 |",
      chem "Propylene" "chemPropylene" 9740000 "9.74" "Propylene | 9.74 |",
      chem "Toluene" "chemToluene" 9740000 "9.74" "Toluene | 9.74 |",
      chem "Xylene" "chemXylene" 9740000 "9.74" "Xylene | 9.74 |",
      chem "Ammonia" "chemAmmonia" 5280000 "5.28" "Ammonia | 5.28 |",
      chem "Antimony" "chemAntimony" 8900000 "8.90" "Antimony | 8.90 |",
      chem "Antimony trioxide" "chemAntimonyTrioxide" 7500000 "7.50" "Antimony trioxide | 7.50 |",
      chem "Arsenic" "chemArsenic" 8900000 "8.90" "Arsenic | 8.90 |",
      chem "Arsenic trioxide" "chemArsenicTrioxide" 6820000 "6.82" "Arsenic trioxide | 6.82 |",
      chem "Barium sulfide" "chemBariumSulfide" 4600000 "4.60" "Barium sulfide | 4.60 |",
      chem "Bromine" "chemBromine" 8900000 "8.90" "Bromine | 8.90 |",
      chem "Cadmium" "chemCadmium" 8900000 "8.90" "Cadmium | 8.90 |",
      chem "Chlorine" "chemChlorine" 5400000 "5.40" "Chlorine | 5.40 |",
      chem "Chromium" "chemChromium" 8900000 "8.90" "Chromium | 8.90 |",
      chem "Chromite" "chemChromite" 3040000 "3.04" "Chromite | 3.04 |",
      chem "Potassium dichromate" "chemPotassiumDichromate" 3380000 "3.38" "Potassium dichromate | 3.38 |",
      chem "Sodium dichromate" "chemSodiumDichromate" 3740000 "3.74" "Sodium dichromate | 3.74 |",
      chem "Cobalt" "chemCobalt" 8900000 "8.90" "Cobalt | 8.90 |",
      chem "Cupric sulfate" "chemCupricSulfate" 3740000 "3.74" "Cupric sulfate | 3.74 |",
      chem "Cupric oxide" "chemCupricOxide" 7180000 "7.18" "Cupric oxide | 7.18 |",
      chem "Cuprous oxide" "chemCuprousOxide" 7940000 "7.94" "Cuprous oxide | 7.94 |",
      chem "Hydrochloric acid" "chemHydrochloricAcid" 580000 "0.58" "Hydrochloric acid | 0.58 |",
      chem "Hydrogen fluoride" "chemHydrogenFluoride" 8460000 "8.46" "Hydrogen fluoride | 8.46 |",
      chem "Lead oxide" "chemLeadOxide" 8280000 "8.28" "Lead oxide | 8.28 |",
      chem "Mercury" "chemMercury" 8900000 "8.90" "Mercury | 8.90 |",
      chem "Nickel" "chemNickel" 8900000 "8.90" "Nickel | 8.90 |",
      chem "Phosphorus" "chemPhosphorus" 8900000 "8.90" "Phosphorus | 8.90 |",
      chem "Stannous chloride" "chemStannousChloride" 5700000 "5.70" "Stannous chloride | 5.70 |",
      chem "Stannic chloride" "chemStannicChloride" 4240000 "4.24" "Stannic chloride | 4.24 |",
      chem "Zinc chloride" "chemZincChloride" 4440000 "4.44" "Zinc chloride | 4.44 |",
      chem "Zinc sulfate" "chemZincSulfate" 3800000 "3.80" "Zinc sulfate | 3.80 |",
      chem "Potassium hydroxide" "chemPotassiumHydroxide" 440000 "0.44" "Potassium hydroxide | 0.44 |",
      chem "Sodium hydroxide" "chemSodiumHydroxide" 560000 "0.56" "Sodium hydroxide | 0.56 |",
      chem "Sulfuric acid" "chemSulfuricAcid" 520000 "0.52" "Sulfuric acid | 0.52 |",
      chem "Nitric acid" "chemNitricAcid" 480000 "0.48" "Nitric acid | 0.48."]
    per := ucentsPerCentHundredths }

/-- Row numbers in the chemical table. The first eleven are the nine in (b)(5)(D)
together with methane and butane in (b)(1). The choice distinguishes qualifying uses. -/
private def chemicalReliefE : Expr :=
  .ifEq (v 2) 1 (.ifLe (v 1) 10 1 0) <|
  .ifEq (v 2) 2 (.ifEq (v 1) 6 1 (.ifEq (v 1) 11 1 (.ifEq (v 1) 40 1 (.ifEq (v 1) 41 1 0)))) <|
  .ifEq (v 2) 3 (.ifEq (v 1) 6 1 (.ifEq (v 1) 11 1 (.ifEq (v 1) 40 1 (.ifEq (v 1) 41 1 0)))) <|
  .ifEq (v 2) 4 1 <|
  .ifEq (v 2) 5 (.ifEq (v 1) 20 1 (.ifEq (v 1) 24 1 (.ifEq (v 1) 32 1 0))) <|
  .ifEq (v 2) 6 1 <|
  .ifEq (v 2) 7 1 <|
  .ifEq (v 2) 8 (.ifEq (v 1) 40 1 0) <|
  .ifEq (v 2) 9 (.ifEq (v 1) 16 1 (.ifEq (v 1) 25 1 (.ifEq (v 1) 26 1 (.ifEq (v 1) 27 1 (.ifEq (v 1) 30 1 (.ifEq (v 1) 36 1 (.ifEq (v 1) 37 1 0))))))) <|
  .ifEq (v 2) 10 (.ifEq (v 1) 10 1 0) <|
  .ifEq (v 2) 11 (.ifLe (v 1) 10 1 0) <|
  .ifEq (v 2) 12 (.ifEq (v 1) 2 1 (.ifEq (v 1) 6 1 0)) 0

def chemicalRelief (c u : Int) : Int :=
  if u = 1 then (if c ≤ 10 then 1 else 0) else
  if u = 2 then (if c = 6 then 1 else if c = 11 then 1 else if c = 40 then 1 else if c = 41 then 1 else 0) else
  if u = 3 then (if c = 6 then 1 else if c = 11 then 1 else if c = 40 then 1 else if c = 41 then 1 else 0) else
  if u = 4 then 1 else
  if u = 5 then (if c = 20 then 1 else if c = 24 then 1 else if c = 32 then 1 else 0) else
  if u = 6 then 1 else
  if u = 7 then 1 else
  if u = 8 then (if c = 40 then 1 else 0) else
  if u = 9 then (if c = 16 then 1 else if c = 25 then 1 else if c = 26 then 1 else if c = 27 then 1 else if c = 30 then 1 else if c = 36 then 1 else if c = 37 then 1 else 0) else
  if u = 10 then (if c = 10 then 1 else 0) else
  if u = 11 then (if c ≤ 10 then 1 else 0) else
  if u = 12 then (if c = 2 then 1 else if c = 6 then 1 else 0) else 0

def chemicalTax : Rule :=
  { chemicals.rule with
    inputs := chemicals.rule.inputs ++ [choice "use" "Use or origin in the order, production log or shipping record (choose a listed special case before ordinary sale)"
      ["Ordinary domestic sale or use", "Motor or diesel or aviation or jet fuel or its production",
       "Fertilizer (methane only to make ammonia)", "Animal feed (methane only to make ammonia)",
       "Manufacturer or producer sale for export with proof", "US metal recovery from solid waste",
       "Portion derived from coal", "Registered inventory exchange with notice", "Sulfuric acid solely from on-site air pollution control",
       "Temporary presence in extraction without removal", "Separated xylene isomer neither imported nor exported",
       "Registered intermediate hydrocarbon stream before separation", "Other fuel use (methane or butane only)"]]
    body := .letE "relief" chemicalReliefE <| .ifEq (v 3) 1 0
      (.letE "unitRate" (pickE (v 1) 0 chemicals.first chemicals.rest) <| halfUp.app [v 0 * v 4, ucentsPerCentHundredths]) }

theorem chemicalTax_eval (q c u : Int) :
    chemicalTax.run [q,c,u] = if chemicalRelief c u = 1 then 0 else chemicals.rule.run [q,c] := rfl

/-- **Chemical exemptions depend on both the substance and its use.**
Law: IRC 4661(b) and 4662(b), (c), (e).
Says: only the listed chemicals get relief for the selected use. Otherwise apply that chemical’s per-ton rate and round once.
Why: cadmium has no fuel exemption and chromite is distinct from recycled chromium.
Limits: the user checks the facts of the use, proof of export, registration, corrective actions and any later diversion.
Covers: SuperfundChemicalTax -/
theorem chemicalTax_all (q use : Int) (n : Nat) (hn : n < chemicals.items.length) :
    chemicalTax.run [q,n,use] =
      (if chemicalRelief n use = 1 then 0 else (q * (chemicals.items[n]).value + 500000) / 1000000) ∧
    chemicals.items.map Item.value =
      [9740000,9740000,9740000,9740000,9740000,9740000,6880000,9740000,9740000,9740000,9740000,5280000,
       8900000,7500000,8900000,6820000,4600000,8900000,8900000,5400000,8900000,3040000,3380000,3740000,
       8900000,3740000,7180000,7940000,580000,8460000,8280000,8900000,8900000,8900000,5700000,4240000,
       4440000,3800000,440000,560000,520000,480000] := by
  refine ⟨?_, by decide +kernel⟩
  rw [chemicalTax_eval]
  have e := eval_pick [q, (n : Int)] (v 1) chemicals.rest 0 chemicals.first
  show (if chemicalRelief n use = 1 then 0 else halfUp.run [q * TaxKernel.eval [q,(n : Int)] (pickE (v 1) 0 chemicals.first chemicals.rest), 1000000]) = _
  rw [e]
  show (if chemicalRelief n use = 1 then 0 else halfUp.run [q * pickV n 0 chemicals.first chemicals.rest, 1000000]) = _
  rw [pick_line chemicals.first chemicals.rest n hn] <;> rfl

example : chemicalTax.run [100,18,1] = 890 ∧ chemicalTax.run [100,2,1] = 0 ∧ chemicalTax.run [100,11,2] = 0 ∧
    chemicalTax.run [100,20,5] = 0 ∧ chemicalTax.run [100,21,5] = 304 ∧
    chemicalTax.run [100,6,12] = 0 ∧ chemicalTax.run [100,1,12] = 974 := by decide +kernel

/-- **The chemicals table has 42 lines, from 44 cents to $9.74 a ton, and every line rounds correctly.**
Law: IRC 4661(b); 4662(a)(5): a fraction of a ton bears "the same fraction" of the tax.
Says: for each of the 42 chemicals the tax is the nearest cent to tons × the rate on its own line; all rates lie between $0.44 and $9.74; one ton costs exactly the printed rate.
Why: a table this long invites a shifted line. Each constant is quoted together with the name of its chemical, and the same rates are printed on Form 6627. -/
theorem chemicals_correct (q : Int) (n : Nat) (h : n < chemicals.items.length) :
    Nearest (chemicals.rule.run [q, n]) (q * (chemicals.items[n]).value) 1000000 ∧ 440000 ≤ (chemicals.items[n]).value ∧ (chemicals.items[n]).value ≤ 9740000 ∧
    chemicals.items.length = 42 ∧ 10000 * chemicals.rule.run [100, n] = (chemicals.items[n]).value := by
  have hb : ∀ i ∈ chemicals.items, 440000 ≤ i.value ∧ i.value ≤ 9740000 ∧ i.value % 10000 = 0 := by decide +kernel
  have hi := hb _ (List.getElem_mem h)
  have h1 := chemicals.correct (by decide) 100 n h
  refine ⟨chemicals.correct (by decide) q n h, hi.1, hi.2.1, by decide +kernel, ?_⟩
  have e : chemicals.per.value = 1000000 := rfl
  rw [e] at h1; unfold Nearest at h1; omega

/-! ## Ozone-depleting chemicals -/

def ozoneQuote : String := "shall be $5.35 increased by 45 cents for each year after 1995."
def ozoneBase : Param := ⟨"ozoneBase", 535, "cents", "$5.35", "IRC 4681(b)(1)(B)", irc "4681", ozoneQuote⟩
def ozoneStep : Param := ⟨"ozoneYearlyIncrease", 45, "cents", "45 cents", "IRC 4681(b)(1)(B)", irc "4681", ozoneQuote⟩
def ozoneYear : Param := ⟨"ozoneBaseYear", 1995, "count", "1995", "IRC 4681(b)(1)(B)", irc "4681", ozoneQuote⟩
def odc (label go : String) (value : Int) (shown quote : String) : Item := ⟨label, ⟨go, value, "rate", shown, "IRC 4682(b)", irc "4682", quote⟩, []⟩
def odcFirst : Item := odc "CFC-11" "ozoneFactorCfc11" 100000 "1.0" "CFC–11 | 1.0 |"
def odcRest : List Item :=
  [odc "CFC-12" "ozoneFactorCfc12" 100000 "1.0" "CFC–12 | 1.0 |", odc "CFC-113" "ozoneFactorCfc113" 80000 "0.8" "CFC–113 | 0.8 |", odc "CFC-114" "ozoneFactorCfc114" 100000 "1.0" "CFC–114 | 1.0 |",
   odc "CFC-115" "ozoneFactorCfc115" 60000 "0.6" "CFC–115 | 0.6 |", odc "Halon-1211" "ozoneFactorHalon1211" 300000 "3.0" "Halon-1211 | 3.0 |",
   odc "Halon-1301" "ozoneFactorHalon1301" 1000000 "10.0" "Halon-1301 | 10.0 |", odc "Halon-2402" "ozoneFactorHalon2402" 600000 "6.0" "Halon-2402 | 6.0 |",
   odc "Carbon tetrachloride" "ozoneFactorCarbonTetrachloride" 110000 "1.1" "Carbon tetrachloride | 1.1 |", odc "Methyl chloroform" "ozoneFactorMethylChloroform" 10000 "0.1" "Methyl chloroform | 0.1 |",
   odc "CFC-13 or CFC-111 or CFC-112 or CFC-211 to CFC-217" "ozoneFactorOtherCfc" 100000 "1.0"
     "CFC–13 | 1.0 | CFC–111 | 1.0 | CFC–112 | 1.0 | CFC–211 | 1.0 | CFC–212 | 1.0 | CFC–213 | 1.0 | CFC–214 | 1.0 | CFC–215 | 1.0 | CFC–216 | 1.0 | CFC–217 | 1.0."]

def ozone : Rule :=
  { fn := "OzoneChemicalTax", title := "Tax on ozone-depleting chemicals", jur := "federal", cat := "excise"
    records := ["fed-ozone-depleting-chemicals"], cite := "IRC 4681(b)(1), 4682(b)"
    doc := "the manufacturer's or importer's tax on ozone-depleting chemicals: pounds × base amount of the year × ozone-depletion factor. The base amount is $19.30 in 2026."
    inputs := [hundredths "pounds" "Pounds sold or used" 1000000000, choice "chemical" "Chemical" ((odcFirst :: odcRest).map (·.label)), ⟨"year", "count", 1996, 2100, "Calendar year of the sale or use"⟩]
    body := .letE "base" (ozoneBase + ozoneStep * (v 2 - ozoneYear)) <| .letE "factor" (pickE (v 1) 0 odcFirst odcRest) <| halfUp.app [v 0 * v 3 * v 4, 100 * rateScale] }

def ozoneProductRate : Param := ⟨"ozoneImportedProductRate", 1000, "rate", "1%", "Instructions for Form 6627 (Rev. January 2026), Part V", i6627, "the tax is 1% of the entry value of the product (value method)."⟩
def ozoneProduct : Flat := { fn := "OzoneImportedProductTax", title := "Ozone tax on imported products, value method", jur := "federal", cat := "excise", records := ["fed-ozone-depleting-chemicals"], cite := "IRC 4681(b)(2); Instructions for Form 6627 (Rev. January 2026), Part V", doc := "the tax on an imported product made with ozone-depleting chemicals when the weight of the chemicals cannot be determined: 1% of the entry value.", input := amt "entryValue" "Entry value of the products", rate := ozoneProductRate }

theorem ozone_eval (p y : Int) (n : Nat) (h : n < (odcFirst :: odcRest).length) :
    ozone.run [p, n, y] = halfUp.run [p * (535 + 45 * (y - 1995)) * ((odcFirst :: odcRest)[n]).value, 10000000] := by
  have e := eval_pick [p, (n : Int), y, 535 + 45 * (y - 1995)] (v 1) odcRest 0 odcFirst
  show halfUp.run [p * (535 + 45 * (y - 1995)) * TaxKernel.eval [p, (n : Int), y, 535 + 45 * (y - 1995)] (pickE (v 1) 0 odcFirst odcRest), 10000000] = _
  rw [e]; show halfUp.run [p * (535 + 45 * (y - 1995)) * pickV n 0 odcFirst odcRest, 10000000] = _
  rw [pick_line _ _ n h]

/-- **Ozone tax: pounds × ($5.35 + 45 cents for each year after 1995) × factor, rounded once.**
Law: IRC 4681(b)(1); 4682(b).
Says: for every listed chemical and every year from 1996, the tax is the nearest cent to that product (pounds in hundredths, factor in 1/100,000); in 2026 a pound of CFC-11 bears $19.30 and a pound of Halon-1301 $193.00.
Why: the rate rises every year without any announcement; computing it from the statute avoids a table that goes stale. -/
theorem ozone_correct (p y : Int) (n : Nat) (h : n < (odcFirst :: odcRest).length) :
    Nearest (ozone.run [p, n, y]) (p * (535 + 45 * (y - 1995)) * ((odcFirst :: odcRest)[n]).value) 10000000 ∧ ozone.run [100, 0, 2026] = 1930 ∧ ozone.run [100, 6, 2026] = 19300 := by
  rw [ozone_eval p y n h]
  exact ⟨halfUp_nearest _ _ (by decide), by decide +kernel, by decide +kernel⟩

/-- Tax per pound for 2026 as the IRS prints it. Not used by any rule. -/
def printedOzone : List Param :=
  [printed "form6627Cfc11" "$19.3" 19300000 "CFC-11 . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . $19.3" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627Cfc12" "19.3" 19300000 "CFC-12 . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 19.3" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627Cfc113" "15.44" 15440000 "CFC-113 . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 15.44" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627Cfc114" "19.3" 19300000 "CFC-114 . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 19.3" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627Cfc115" "11.58" 11580000 "CFC-115 . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 11.58" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627Halon1211" "57.9" 57900000 "Halon-1211 . . . . . . . . . . . . . . . . . . . . . . . . . . . 57.9" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627Halon1301" "193" 193000000 "Halon-1301 . . . . . . . . . . . . . . . . . . . . . . . . . . . 193" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627Halon2402" "115.8" 115800000 "Halon-2402 . . . . . . . . . . . . . . . . . . . . . . . . . . . 115.8" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627CarbonTetrachloride" "21.225" 21225000 "Carbon tetrachloride . . . . . . . . . . . . . . . . . . . . . 21.225" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627MethylChloroform" "1.925" 1925000 "Methyl chloroform . . . . . . . . . . . . . . . . . . . . . . . 1.925" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV",
   printed "form6627OtherCfc" "19.3" 19300000 "CFC-13, CFC-111, CFC-112, and CFC-211 through CFC-217 . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 19.3" i6627 "Instructions for Form 6627 (Rev. January 2026), Part IV"]

/-- **For two chemicals the IRS prints a rate half a cent below the statute.**
Law: IRC 4681(b)(1) against Instructions for Form 6627 (Rev. January 2026), Part IV.
Says: for nine of the eleven lines, statutory base × factor for 2026 is exactly the printed rate (in millionths of a dollar); for carbon tetrachloride the statute gives $21.23 and the IRS prints $21.225, for methyl chloroform $1.93 against $1.925. On 100 pounds the difference is 50 cents.
Why: the kernel follows the statute. This theorem records exactly where, and by how much, that differs from the form. -/
theorem ozone_printed_rates :
    (List.zipWith (fun (i : Item) (p : Param) => 1930 * i.value / 10 - p.value) (odcFirst :: odcRest) printedOzone) = [0, 0, 0, 0, 0, 0, 0, 0, 5000, 5000, 0] ∧
    ozone.run [10000, 8, 2026] = 212300 ∧ ozone.run [10000, 9, 2026] = 19300 := by decide +kernel

/-! ## Sporting goods and firearms -/

def fishingRate : Param := ⟨"fishingEquipmentRate", 10000, "rate", "10 percent", "IRC 4161(a)(1)(A)", irc "4161", "on the sale of any article of sport fishing equipment by the manufacturer, producer, or importer a tax equal to 10 percent of the price"⟩
def rodCap : Param := ⟨"fishingRodMaxTax", 1000, "cents", "$10", "IRC 4161(a)(1)(B)", irc "4161", "on any fishing rod or pole shall not exceed $10."⟩
def outboardRate : Param := ⟨"electricOutboardRate", 3000, "rate", "3 percent", "IRC 4161(a)(2)", irc "4161", "In the case of an electric outboard motor, paragraph (1) shall be applied by substituting “3 percent” for “10 percent”."⟩
def tackleRate : Param := ⟨"tackleBoxRate", 3000, "rate", "3 percent", "IRC 4161(a)(3)", irc "4161", "In the case of fishing tackle boxes, paragraph (1) shall be applied by substituting “3 percent” for “10 percent”."⟩
def bowRate : Param := ⟨"bowRate", 11000, "rate", "11 percent", "IRC 4161(b)(1)(A)", irc "4161", "any bow which has a peak draw weight of 30 pounds or more, a tax equal to 11 percent of the price"⟩
def archeryRate : Param := ⟨"archeryPartsRate", 11000, "rate", "11 percent", "IRC 4161(b)(1)(B)", irc "4161", "broadhead, or point suitable for use with an arrow described in paragraph (2), a tax equal to 11 percent of the price"⟩
def shaftRate : Param := ⟨"arrowShaftRate", 650000, "ucents", "$0.65", "Rev. Proc. 2025-32, sec. 4.43; IRC 4161(b)(2)", rp2532raw, "of a type used in the manufacture of certain arrows is $0.65 per shaft."⟩

def sport : Rated :=
  { fn := "SportFishingArcheryTax", title := "Fishing and archery equipment tax", jur := "federal", cat := "excise"
    records := ["fed-sport-fishing-archery"], cite := "IRC 4161(a), (b)(1)"
    doc := "the manufacturer's or importer's tax on the first sale of fishing and archery equipment. Rods and poles have a maximum: use FishingRodTax. Arrow shafts are taxed by the piece: use ArrowShaftTax."
    input := amt "price" "Manufacturer's or importer's sale price"
    kind := ("article", "Kind of article")
    first := ⟨"Fishing equipment other than rods and poles", fishingRate, []⟩
    rest := [⟨"Electric outboard motor", outboardRate, []⟩, ⟨"Fishing tackle box", tackleRate, []⟩, ⟨"Bow with a peak draw weight of 30 pounds or more", bowRate, []⟩,
      ⟨"Bow part or accessory or quiver or broadhead or point", archeryRate, []⟩]
    per := rateScale }
def rod : Rule :=
  { fn := "FishingRodTax", title := "Fishing rod tax", jur := "federal", cat := "excise"
    records := ["fed-sport-fishing-archery"], cite := "IRC 4161(a)(1)(A), (B) and 26 CFR 48.4216(b)-2 to -4, 301.6313-1"
    doc := "the tax on a sale of equally priced rods or poles. Apply 10% up to $10 per article and round the sale total once."
    inputs := [amt "price" "Taxable price of one rod or pole including accompanying parts and accessories. Use the IRC 4216(b) constructive price where required for retail, consignment or related sales" 1000000000, whole "rods" "Rods or poles in this sale, all at that price" 100000000]
    body := halfUp.app [.min (v 0 * fishingRate) (rodCap.e * rateScale) * v 1, rateScale] }
def arrowShaft : Rule :=
  { fn := "ArrowShaftTax", title := "Arrow shaft tax", jur := "federal", cat := "excise"
    records := ["fed-sport-fishing-archery"], cite := "IRC 4161(b)(2); Rev. Proc. 2025-32, sec. 4.43 and Rev. Proc. 2026-35"
    doc := "the indexed tax per taxable arrow shaft."
    inputs := [whole "shafts" "Arrow shafts sold", choice "year" "Calendar year of sale" ["2026", "2027"]]
    body := .letE "rate" (.ifEq (v 1) 0 shaftRate arrow27) <| halfUp.app [v 0 * v 2, ucentsPerCent] }

/-- **Fishing rods carry a $10 cap each. Round the sale once.**
Law: IRC 4161(a)(1)(A) and (B) impose 10 percent up to $10 per rod or pole. Under 26 CFR 301.6313-1, "Fractional parts of a cent shall not be disregarded in the computation of taxes."
Says: cap each exact tax at $10, multiply by the count and take the nearest cent, halves up. One rod reaches a rounded $10 at $99.95, but two at that price cost $19.99 in tax.
Why: rounding each $90.04 rod to $9 loses 40 cents on a sale of 100.
Limits: one taxable price throughout the sale. Averaging different prices can move individual rods across the cap. The rule gives a standalone sale amount, without combining sales on a return. -/
theorem rod_correct (p n : Int) :
    Nearest (rod.run [p, n]) (min (p * 10000) (1000 * 100000) * n) 100000 ∧
    (rod.run [p, 1] = 1000 ↔ 9995 ≤ p) := by
  refine ⟨halfUp_nearest _ 100000 (by decide), ?_⟩
  show (min (p * 10000) (1000 * 100000) * 1 + 100000 / 2) / 100000 = 1000 ↔ _
  omega

theorem rod_sale_examples :
    rod.run [9004, 100] = 90040 ∧ rod.run [9995, 2] = 1999 ∧
    rod.run [10001, 2] = 2000 ∧ rod.run [1000000000, 100000000] = 100000000000 := by decide +kernel

def pistolRate : Param := ⟨"pistolRate", 10000, "rate", "10 percent", "IRC 4181", irc "4181", "Articles taxable at 10 percent— Pistols. Revolvers."⟩
def gunRate : Param := ⟨"otherFirearmRate", 11000, "rate", "11 percent", "IRC 4181", irc "4181", "Articles taxable at 11 percent— Firearms (other than pistols and revolvers). Shells, and cartridges."⟩
def firearmMinimum : Param := ⟨"firearmSmallProducerLimit", 50, "count", "50", "IRC 4182(c)", irc "4182", "less than an aggregate of 50 of such articles during the calendar year."⟩
def guns : Rule :=
  { fn := "FirearmsAmmunitionTax", title := "Firearms and ammunition tax", jur := "federal", cat := "excise"
    records := ["fed-firearms-ammunition"], cite := "IRC 4181"
    doc := "the federal manufacturers’ tax on firearms or ammunition."
    inputs := [amt "price" "Manufacturer or importer sale price with packing, before federal excise, using wholesale comparison for retail or related sales", choice "article" "Kind of article" ["Pistol or revolver", "Other firearm", "Shells or cartridges"],
      whole "produced" "Firearms made or imported by the entire controlled group this calendar year",
      exciseFlag "military" "Purchased with funds appropriated for a military department?"]
    body := .ifEq (v 3) 1 0 <| .ifEq (v 1) 2 (atRate (v 0) gunRate) <|
      .ifLe firearmMinimum (v 2) (.letE "rate" (.ifEq (v 1) 0 pistolRate gunRate) <| atRate (v 0) (v 4)) 0 }

def nfaTransfer : Param := ⟨"nfaTransferTax", 200000000, "ucents", "$200", "IRC 5811(a)(1)", irc "5811", "$200 for each firearm transferred in the case of a machinegun or a destructive device"⟩
def nfaTransferOther : Param := ⟨"nfaTransferTaxOther", 0, "ucents", "$0", "IRC 5811(a)(2)", irc "5811", "$0 for any firearm transferred which is not described in paragraph (1)."⟩
def nfaMake : Param := ⟨"nfaMakingTax", 200000000, "ucents", "$200", "IRC 5821(a)(1)", irc "5821", "$200 for each firearm made in the case of a machinegun or a destructive device"⟩
def nfaMakeOther : Param := ⟨"nfaMakingTaxOther", 0, "ucents", "$0", "IRC 5821(a)(2)", irc "5821", "$0 for any firearm made which is not described in paragraph (1)."⟩
def nfa : Rated :=
  { fn := "NfaTransferMakingTax", title := "National Firearms Act transfer and making tax", jur := "federal", cat := "excise"
    records := ["fed-nfa-transfer-making"], cite := "IRC 5811(a), 5821(a), as amended by Public Law 119-21"
    doc := "the tax on transferring or making firearms registered under the National Firearms Act: $200 for a machine gun or destructive device, and since 2026 nothing for silencers, short-barreled guns and others. Registration is still required."
    input := whole "count" "Number of firearms"
    kind := ("event", "What happened")
    first := ⟨"Machine gun or destructive device transferred", nfaTransfer, []⟩
    rest := [⟨"Other registered firearm transferred", nfaTransferOther, []⟩, ⟨"Machine gun or destructive device made", nfaMake, []⟩, ⟨"Other registered firearm made", nfaMakeOther, []⟩]
    per := ucentsPerCent }

def nfaBig : Param := ⟨"nfaOccupationalImporterMaker", 1000000000, "ucents", "$1,000", "IRC 5801(a)(1)", irc "5801", "Importers and manufacturers: $1,000 a year or fraction thereof."⟩
def nfaSmall : Param := ⟨"nfaOccupationalSmallImporterMaker", 500000000, "ucents", "$500", "IRC 5801(b)(1)", irc "5801", "Paragraph (1) of subsection (a) shall be applied by substituting “$500” for “$1,000”"⟩
def nfaDealer : Param := ⟨"nfaOccupationalDealer", 500000000, "ucents", "$500", "IRC 5801(a)(2)", irc "5801", "Dealers: $500 a year or fraction thereof."⟩
def nfaYear : Rated :=
  { fn := "NfaOccupationalTax", title := "National Firearms Act occupational tax", jur := "federal", cat := "excise"
    records := ["fed-nfa-occupational"], cite := "IRC 5801; 27 CFR 479.31, 479.32, 479.32a"
    doc := "the yearly tax (July to June) on dealing in, making or importing National Firearms Act firearms, per place of business. A part of a year costs as much as a full year."
    input := whole "places" "Places of business" 1000000
    kind := ("business", "Kind of business")
    first := ⟨"Importer or manufacturer", nfaBig, []⟩, rest := [⟨"Importer or manufacturer with gross receipts under $500000 last year", nfaSmall, []⟩, ⟨"Dealer", nfaDealer, []⟩]
    per := ucentsPerCent }

/-- **Taxes per piece in whole cents are exact: air trips, arrow shafts, firearms.**
Law: IRC 4261(c), 4161(b)(2), 4471, 5801, 5811, 5821.
Says: for n pieces the tax is n times the printed amount, with no rounding: $23.40 and $11.70 a trip, $0.65 a shaft, $200 or $0 a firearm, $1,000 or $500 a place of business.
Why: these rates are stored in millionths of a dollar like all unit rates; this shows that the shared machinery adds no rounding error. -/
theorem piece_taxes_exact (n : Int) :
    airInternational.run [n, 0, 0] = 2340 * n ∧ airInternational.run [n, 1, 0] = 1170 * n ∧ arrowShaft.run [n, 0] = 65 * n ∧
    nfa.rule.run [n, 0] = 20000 * n ∧ nfa.rule.run [n, 1] = 0 ∧ nfa.rule.run [n, 2] = 20000 * n ∧ nfa.rule.run [n, 3] = 0 ∧
    nfaYear.rule.run [n, 0] = 100000 * n ∧ nfaYear.rule.run [n, 1] = 50000 * n ∧ nfaYear.rule.run [n, 2] = 50000 * n := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · show (n * 23400000 + 10000 / 2) / 10000 = _; omega
  · show (n * 11700000 + 10000 / 2) / 10000 = _; omega
  · show (n * 650000 + 10000 / 2) / 10000 = _; omega
  · show (n * 200000000 + 10000 / 2) / 10000 = _; omega
  · show (n * 0 + 10000 / 2) / 10000 = _; omega
  · show (n * 200000000 + 10000 / 2) / 10000 = _; omega
  · show (n * 0 + 10000 / 2) / 10000 = _; omega
  · show (n * 1000000000 + 10000 / 2) / 10000 = _; omega
  · show (n * 500000000 + 10000 / 2) / 10000 = _; omega
  · show (n * 500000000 + 10000 / 2) / 10000 = _; omega

/-! ## Ships, ports, insurance, bonds, remittances -/

def shipRate : Param := ⟨"shipPassengerRate", 3000000, "ucents", "$3", "IRC 4471(a)", irc "4471", "There is hereby imposed a tax of $3 per passenger on a covered voyage."⟩
def harborRate : Param := ⟨"harborMaintenanceRate", 125, "rate", "0.125 percent", "IRC 4461(b)", irc "4461", "shall be an amount equal to 0.125 percent of the value of the commercial cargo involved."⟩
def shipBase : PerUnit := { fn := "ShipPassengerTax", title := "Ship passenger tax", jur := "federal", cat := "excise", records := ["fed-ship-passenger"], cite := "IRC 4471, 4472", doc := "the $3 tax for each passenger, once per voyage, on overnight passenger voyages or commercial voyages with offshore gambling.", input := whole "passengers" "Passengers counted once at first US embarkation or disembarkation", rate := shipRate }
def ship : Rule :=
  { shipBase.rule with
    inputs := shipBase.rule.inputs ++ [choice "voyage" "Voyage and sleeping capacity"
      ["Overnight passenger service", "Offshore gambling with sleeping space for at most 16", "Offshore gambling with sleeping space for more than 16"]] }

/-- **Passenger tax on either kind of voyage.**
Law: IRC 4471(a),(c), 4472(1).
Says: each passenger counted once costs $3, independently of the voyage branch.
Why: capacity changes which trips count but never the rate.
Limits: the itinerary, manifest and offshore games are conditions. -/
theorem ship_all (n k : Int) : ship.run [n,k] = shipBase.rule.run [n] := rfl

def harbor : Flat := { fn := "HarborMaintenanceTax", title := "Harbor maintenance tax", jur := "federal", cat := "excise", records := ["fed-harbor-maintenance"], cite := "IRC 4461(b); 19 CFR 24.24(a)", doc := "the 0.125% tax on the value of commercial cargo imported or moved between U.S. ports by ship (for passengers, on the fare). Exports are exempt.", input := amt "value" "Value of the cargo, or passenger fares", rate := harborRate }

def insCasualty : Param := ⟨"foreignCasualtyInsuranceRate", 4, "cents", "4 cents", "IRC 4371(1)", irc "4371", "4 cents on each dollar, or fractional part thereof, of the premium paid on the policy of casualty insurance or the indemnity bond"⟩
def insLife : Param := ⟨"foreignLifeInsuranceRate", 1, "cents", "1 cent", "IRC 4371(2)", irc "4371", "1 cent on each dollar, or fractional part thereof, of the premium paid on the policy of life, sickness, or accident insurance, or annuity contract"⟩
def insRe : Param := ⟨"foreignReinsuranceRate", 1, "cents", "1 cent", "IRC 4371(3)", irc "4371", "1 cent on each dollar, or fractional part thereof, of the premium paid on the policy of reinsurance"⟩
def insFirst : Item := ⟨"Casualty insurance or indemnity bond", insCasualty, []⟩
def insRest : List Item := [⟨"Life or sickness or accident insurance or annuity", insLife, []⟩, ⟨"Reinsurance", insRe, []⟩]
def foreignInsurance : Rule :=
  { fn := "ForeignInsuranceTax", title := "Tax on foreign insurance premiums", jur := "federal", cat := "excise"
    records := ["fed-foreign-insurance"], cite := "IRC 4371; 26 CFR 46.4371-3(a)"
    doc := "the tax on one premium paid to a foreign insurer or reinsurer for a U.S. risk: 4 cents for casualty insurance, or 1 cent for life, health, annuities and reinsurance, on each dollar or part of a dollar."
    inputs := [amt "premium" "Premium including assessments and additional contract charges", choice "kind" "Kind of policy" ((insFirst :: insRest).map (·.label))]
    body := .letE "unitRate" (pickE (v 1) 0 insFirst insRest) <| ceilDiv.app [v 0, 100] * v 2 }

/-- **Foreign insurance: a started dollar of premium counts in full.**
Law: IRC 4371: "on each dollar, or fractional part thereof, of the premium paid".
Says: the tax is the rate (4 cents or 1 cent) times the number of dollars, where that number is the premium rounded up; it reproduces both examples of Publication 510: on $10.10, $0.44 for casualty and $0.11 for life insurance.
Why: the Instructions for Form 720 only say "Multiply the premiums paid by the rates listed on Form 720". A plain 4% of $10.10 would be $0.40.
Limits: the rounding applies to each premium payment; feed payments one by one, not as a quarterly total. -/
theorem foreignInsurance_correct (x : Int) (n : Nat) (h : n < (insFirst :: insRest).length) :
    (∃ k, Ceil k x 100 ∧ foreignInsurance.run [x, n] = k * ((insFirst :: insRest)[n]).value) ∧ foreignInsurance.run [1010, 0] = 44 ∧ foreignInsurance.run [1010, 1] = 11 := by
  refine ⟨⟨ceilDiv.run [x, 100], ceilDiv_ceil x 100 (by decide), ?_⟩, by decide +kernel, by decide +kernel⟩
  have e := eval_pick [x, (n : Int)] (v 1) insRest 0 insFirst
  show ceilDiv.run [x, 100] * TaxKernel.eval [x, (n : Int)] (pickE (v 1) 0 insFirst insRest) = _
  rw [e]; show ceilDiv.run [x, 100] * pickV n 0 insFirst insRest = _
  rw [pick_line _ _ n h]

def bearerRate : Param := ⟨"unregisteredObligationRate", 1000, "rate", "1 percent", "IRC 4701(a)(1)", irc "4701", "1 percent of the principal amount of such obligation, multiplied by"⟩
def bearer : Rule :=
  { fn := "UnregisteredObligationTax", title := "Tax on bearer obligations", jur := "federal", cat := "excise"
    records := ["fed-unregistered-obligations"], cite := "IRC 4701(a)"
    doc := "the issuer's tax on a debt obligation that should have been registered but was issued to bearer: 1% of principal for each calendar year, or part of one, from issue to maturity."
    inputs := [amt "principal" "Principal amount", whole "years" "Calendar years touched from issue to maturity, first and last included" 1000 1]
    body := atRate (v 0 * v 1) bearerRate }

/-- **Bearer obligations: 1% of principal times years, rounded once.**
Law: IRC 4701(a): the product of 1 percent of principal and "the number of calendar years (or portions thereof)".
Says: the tax is the nearest cent to principal × years × 1%, grows with the years, and a 30-year $1,000,000 bond costs $300,000.
Why: a tax that grows with the term is unusual; reading the 1% as a single charge would miss most of it.
Limits: counting the years is left to the caller, because "calendar years (or portions thereof)" is a matter of dates. -/
theorem bearer_correct (p n m : Int) (hp : 0 ≤ p) (h : n ≤ m) :
    Nearest (bearer.run [p, n]) (p * n * 1000) 100000 ∧ bearer.run [p, n] ≤ bearer.run [p, m] ∧ bearer.run [100000000, 30] = 30000000 := by
  have hm : p * n ≤ p * m := Int.mul_le_mul_of_nonneg_left h hp
  refine ⟨halfUp_nearest _ 100000 (by decide), ?_, by decide +kernel⟩
  show (p * n * 1000 + 100000 / 2) / 100000 ≤ (p * m * 1000 + 100000 / 2) / 100000
  omega

def remittanceRate : Param := ⟨"remittanceTransferRate", 1000, "rate", "1 percent", "IRC 4475(a)", irc "4475", "There is hereby imposed on any remittance transfer a tax equal to 1 percent of the amount of such transfer."⟩
def remittance : Rule :=
  { fn := "RemittanceTransferTax", title := "Tax on cash remittances", jur := "federal", cat := "excise"
    records := ["fed-remittance-transfer"], cite := "IRC 4475"
    doc := "the 1% federal remittance tax for transfers after 2025."
    inputs := [amt "transferred" "Amount of the transfer", choice "funding" "How the sender funded the transfer"
      ["Cash or money order or cashier’s check or similar physical instrument", "Qualifying financial account", "U.S.-issued debit or credit card", "Other nonphysical method"]]
    body := .ifEq (v 1) 0 (atRate (v 0) remittanceRate) 0 }

/-! ## Wagers -/

def wagerLegal : Param := ⟨"wagerAuthorizedRate", 250, "rate", "0.25 percent", "IRC 4401(a)(1)", irc "4401", "authorized under the law of the State in which accepted an excise tax equal to 0.25 percent of the amount of such wager."⟩
def wagerOther : Param := ⟨"wagerUnauthorizedRate", 2000, "rate", "2 percent", "IRC 4401(a)(2)", irc "4401", "on any wager not described in paragraph (1) an excise tax equal to 2 percent of the amount of such wager."⟩
def wager : Rated :=
  { fn := "WageringTax", title := "Tax on wagers", jur := "federal", cat := "excise"
    records := ["fed-wagering"], cite := "IRC 4401(a)"
    doc := "the wagering tax at the rate determined by state authorization."
    input := amt "wagers" "Wagers and incident charges before payouts, excluding separately collected wagering tax"
    kind := ("legality", "Is the wager authorized under state law?")
    first := ⟨"Authorized", wagerLegal, []⟩, rest := [⟨"Not authorized", wagerOther, []⟩]
    per := rateScale }

def bettingLegal : Param := ⟨"wageringOccupationalAuthorized", 5000, "cents", "$50", "IRC 4411(b)", irc "4411", "Subsection (a) shall be applied by substituting “$50” for “$500”"⟩
def bettingOther : Param := ⟨"wageringOccupationalUnauthorized", 50000, "cents", "$500", "IRC 4411(a)", irc "4411", "There shall be imposed a special tax of $500 per year to be paid by each person"⟩
def betting : Rule :=
  { fn := "WageringOccupationalTax", title := "Occupational tax on accepting wagers", jur := "federal", cat := "excise"
    records := ["fed-wagering-occupational"], cite := "IRC 4411, 4901(b); Form 11-C (Rev. December 2017), line 2"
    doc := "the yearly tax (July to June) on each person who accepts wagers, on their own account or for someone else: $50 if all wagers are authorized by state law, otherwise $500. In the first year only the remaining months count, and a fraction of a cent is dropped as in the table of Form 11-C."
    inputs := [whole "persons" "Separate Form 11-C filers with the same starting month and rate" 1000000, ⟨"months", "count", 1, 12, "Months from the month of starting through June: 12 for July or a renewal, 1 for June"⟩, choice "legality" "Are all wagers authorized under state law?" ["Authorized", "Not authorized"]]
    body := .letE "yearly" (.ifEq (v 2) 0 bettingLegal bettingOther) <| v 3 * v 1 / 12 * v 0 }

theorem betting_eval (n m : Int) : betting.run [n, m, 0] = 5000 * m / 12 * n ∧ betting.run [n, m, 1] = 50000 * m / 12 * n := ⟨rfl, rfl⟩

/-- **Form 11-C prorates by the month and drops the fraction of a cent.**
Law: IRC 4901(b): "it shall be reckoned proportionately, from the first day of the month in which the liability to a special tax commenced, to and including the 30th day of June following"; Form 11-C (Rev. December 2017), table for line 2.
Says: the tax per person is annual amount × months / 12 rounded down, times the number of persons; for one person it equals all 24 amounts printed on Form 11-C.
Why: Form 2290 prorates in the same way but rounds to the nearest cent. The two forms really differ: for ten months the form prints $416.66, not $416.67.
Limits: truncation contradicts the general rule of IRC 6313 (half a cent or more goes up). The kernel follows the printed table, as a filer would. -/
theorem betting_correct (n m : Int) :
    (∃ t, Floor t (5000 * m) 12 ∧ betting.run [n, m, 0] = t * n) ∧ (∃ t, Floor t (50000 * m) 12 ∧ betting.run [n, m, 1] = t * n) ∧
    (List.range 12).map (fun (j : Nat) => betting.run [1, 12 - (j : Int), 1]) = [50000, 45833, 41666, 37500, 33333, 29166, 25000, 20833, 16666, 12500, 8333, 4166] ∧
    (List.range 12).map (fun (j : Nat) => betting.run [1, 12 - (j : Int), 0]) = [5000, 4583, 4166, 3750, 3333, 2916, 2500, 2083, 1666, 1250, 833, 416] := by
  refine ⟨⟨5000 * m / 12, ?_, (betting_eval n m).1⟩, ⟨50000 * m / 12, ?_, (betting_eval n m).2⟩, by decide +kernel, by decide +kernel⟩ <;> unfold Floor <;> omega

/-- **Each single-rate excise uses the rate of its own law.**
Law: IRC 4161(a), (b)(1), 4181, 4251(b)(2), 4261(c), 4271(a), 4371, 4401(a), 4461(b), 4471(a), 4475(a), 4681(b)(2), 5000B(a), quoted at the constants.
Says: worked amounts, written from the words of the law and not from the constants: on $1,000.00 the tax is $62.50 for air freight, $30 for local telephone, $100 for tanning, $10 for
imported ozone products and for cash remittances, $1.25 for cargo in a harbor; $100, $30, $30, $110 and $110 for fishing equipment, electric outboard motors, tackle boxes, bows and archery parts;
$100 for pistols and $110 for other firearms and ammunition; $2.50 for lawful and $20 for unlawful wagers; $40, $10 and $10 for foreign casualty insurance, life insurance and reinsurance. 100 ship passengers owe $300.
Why: these rules share proofs that hold for any rate. Those proofs would accept the ship tax with the rate of crude oil. These amounts tie each tax to its own rate.
The need was found by planting such faults (bench/mutation). -/
theorem excise_rates :
    airCargo.rule.run [100000] = 6250 ∧ phone.rule.run [100000] = 3000 ∧ tanning.rule.run [100000] = 10000 ∧ ozoneProduct.rule.run [100000] = 1000 ∧
    remittance.run [100000, 0] = 1000 ∧ harbor.rule.run [100000] = 125 ∧ ship.run [100,0] = 30000 ∧
    ([0, 1, 2, 3, 4].map fun k => sport.rule.run [100000, k]) = [10000, 3000, 3000, 11000, 11000] ∧
    ([0, 1].map fun k => guns.run [100000, k, 50, 0]) = [10000, 11000] ∧ ([0, 1].map fun k => wager.rule.run [100000, k]) = [250, 2000] ∧
    ([0, 1, 2].map fun k => foreignInsurance.run [100000, k]) = [4000, 1000, 1000] := by decide +kernel

/-- **Mileage suspension, proration and prior tax for heavy vehicles.**
Law: IRC 4481(c) and (d), 4483(d), Form 2290 instructions for July 2026.
Says: a claimed suspension lasts through the applicable mileage limit. When lost, start again at first use. Exclude months after qualifying disposition or covered by a private seller, then credit prior payments.
Why: exceeding the limit in May does not turn a July vehicle into a two-month liability.
Limits: use the inclusive mileage test in the form instructions. Tax here is the unpaid balance, not a refund claim. -/
theorem heavyUse_all (w m log expected actual farm filed excluded paid : Int) :
    heavyUse.run [w,m,log,expected,actual,farm,filed,excluded,paid] =
      (let annual := if 55000 ≤ w then (if w ≤ 75000 then 10000 + (max 0 (w - 55000) + 999) / 1000 * 2200 else 55000) else 0
       let months := if excluded = 0 then m else max 0 (m - excluded)
       let regular := (annual * months + 6) / 12
       let tax := if log = 1 then regular * 75000 / 100000 else regular
       let balance := if paid = 0 then tax else max 0 (tax - paid)
       if filed = 1 then (if max expected actual ≤ (if farm = 1 then 7500 else 5000) then 0 else balance) else balance) := rfl

theorem heavyUse_suspension :
    heavyUse.run [80000,12,0,4900,5000,0,1,0,0] = 0 ∧
    heavyUse.run [80000,12,0,4900,5001,0,1,0,0] = 55000 ∧
    heavyUse.run [80000,12,0,7499,7500,1,1,0,0] = 0 ∧
    heavyUse.run [80000,12,0,0,0,0,0,6,1000] = 26500 := by decide +kernel

/-- **Aviation, alternative fuels and the tank charge.**
Law: IRC 4081(a), 4043, 4041(a), (d) and (m).
Says: the sixth aviation option charges the full kerosene rate. Alternative fuels have seven basic rates including two natural gas alcohol rates. Farm use still pays the tank charge on the four covered liquids. The bus exemption alone covers only CNG.
Why: adding a blanket tank charge would overtax LPG, CNG and LNG.
Covers: AlternativeFuelTax -/
theorem fuel_all (q k use : Int) :
    aviationFuel.rule.run [q,k] =
      (q * (if k = 0 then 194000 else if k = 1 then 219000 else if k = 2 then 44000 else if k = 3 then 1000 else if k = 4 then 141000 else 244000) + 5000) / 10000 ∧
    alternativeTax.run [q,k,use] =
      (let standard := if k = 0 then 183000 else if k = 1 then 183000 else if k = 2 then 243000 else if k = 3 then 184000 else if k = 4 then 244000 else if k = 5 then 92500 else 114000
       let rate := if use = 1 then (if k ≤ 2 then 0 else 1000) else if use = 3 then 0 else if use = 2 then (if k = 1 then 0 else standard) else standard
       (q * rate + 5000) / 10000) := ⟨rfl,rfl⟩

example : alternativeTax.run [100, 1, 2] = 0 ∧ alternativeTax.run [100, 0, 2] = 1830 ∧
    alternativeTax.run [100, 4, 1] = 10 ∧ alternativeTax.run [100, 4, 3] = 0 := by decide +kernel

/-- **Indexed travel and arrow taxes.**
Law: IRC 4261(b), (c), (e)(4)(C)–(D) and 4161(b), Rev. Procs. 2025-32 and 2026-35.
Says: use $5.30 per taxable domestic passenger segment if either payment or segment start is in 2026, $5.50 when both are in 2027. The international charges rise from $23.40 or $11.70 to $24.10 or $12.10 and the shaft tax rises from 65 to 67 cents.
Why: segment start controls unless payment came in an earlier year. A later payment cannot raise the segment charge.
Limits: the rule uses payment year for international facilities and sale year for shafts. Section 4261(e)(4)(C)–(D) specifically addresses subsection (b), leaving the cross-year choice for subsection (c) open. -/
theorem excise_years (p n route yr start : Int) :
    airTicket.run [p,n,yr,start] = (p * 7500 + 50000) / 100000 + n * (if min yr start = 0 then 530 else 550) ∧
    airInternational.run [n,route,yr] =
      (n * (if yr = 0 then (if route = 0 then 23400000 else 11700000) else if route = 0 then 24100000 else 12100000) + 5000) / 10000 ∧
    arrowShaft.run [n,yr] = (n * (if yr = 0 then 650000 else 670000) + 5000) / 10000 := ⟨rfl,rfl,rfl⟩

theorem airTicket_cross_year :
    airTicket.run [10000, 1, 1, 0] = 1280 ∧ airTicket.run [10000, 1, 0, 1] = 1280 ∧
    airTicket.run [10000, 1, 1, 1] = 1300 ∧ airTicket.run [10000, 0, 1, 1] = 750 := by decide +kernel

/-- **Retail markup, military purchases, small firearm producers and cash remittances.**
Law: IRC 4051, 4052, 4182, 4475 and IRS Publication 510.
Says: the presumptive markup produces a combined 12.48% before the tire credit. The annual production test excludes ammunition. A qualifying military purchase exempts both. Only physical funding incurs remittance tax.
Why: a small gun maker can still owe tax on cartridges. -/
theorem excise_eligibility (p credit markup k produced military funding : Int) :
    truckSale.run [p,credit,markup] = max 0 ((p * (if markup = 1 then 12480 else 12000) + 50000) / 100000 - credit) ∧
    guns.run [p,k,produced,military] =
      (if military = 1 then 0 else if k = 2 then (p * 11000 + 50000) / 100000 else
       if 50 ≤ produced then (p * (if k = 0 then 10000 else 11000) + 50000) / 100000 else 0) ∧
    remittance.run [p,funding] = (if funding = 0 then (p * 1000 + 50000) / 100000 else 0) := ⟨rfl,rfl,rfl⟩

theorem excise_examples :
    guns.run [100000,0,49,0] = 0 ∧ guns.run [100000,0,50,0] = 10000 ∧
    guns.run [100000,2,0,0] = 11000 ∧ guns.run [100000,2,50,1] = 0 ∧
    remittance.run [100000,1] = 0 ∧ remittance.run [100000,2] = 0 ∧
    tires.run [1,3501,0] = 1 := by decide +kernel

/-! ## Lists for the library -/

/-- **Official example: a $9 prepaid telephone card bears 27 cents of tax.**
Law: 26 CFR 49.4251-4(e), Example 3 (federal/cfr/t26/part49.txt): "The amount of the tax is $0.27 (3% × the $9 face amount). Thus, the total paid by P is $9.27".
Says: the rule gives $0.27 on $9.00, and price and tax together are $9.27.
Why: the inputs and the result are copied from the regulation. The card is taxed when it is sold, on its face value. -/
theorem phone_official : phone.rule.run [900] = 27 ∧ 900 + phone.rule.run [900] = 927 := by decide +kernel

/-- **Official example: 75 pistols, 300 shotguns and a lot of cartridges.**
Law: 27 CFR 53.159(k), Examples 2, 3 and 4 (federal/cfr/t27/part53.txt): "B sells 75 pistols which have a taxable sale price of $500 each" and the tax "is $3,750, 10 percent"; "D sold 300 shotguns which had a taxable sales price of $210 each" and the tax "is $6,930, 11 percent"; taxable sales of shells or
cartridges "amounting to $25,500.00, incurring a tax liability of $2805".
Says: the rule gives $3,750, $6,930 and $2,805.
Why: one published amount for each of the three kinds of article, with its rate.
Limits: Example 1 of the same regulation is not reproduced. There one imported rifle worth $20,000 bears $2,200. The example is from 1995; since then IRC 4182(c) frees makers and importers of fewer than 50 firearms a year, and the rule gives nothing for a single rifle. With 50 or more it gives the $2,200. -/
theorem guns_official :
    guns.run [75 * 50000, 0, 75, 0] = 375000 ∧ guns.run [300 * 21000, 1, 300, 0] = 693000 ∧ guns.run [2550000, 2, 0, 0] = 280500 ∧
    guns.run [2000000, 1, 1, 0] = 0 ∧ guns.run [2000000, 1, 50, 0] = 220000 := by decide +kernel

def exciseRules : List Rule :=
  [highwayFuel.rule, aviationFuel.rule, equivalents, alternativeTax, waterway.rule, heavyAnnual, heavyUse, truckSale, truckParts, tires, guzzler,
   airTicket, airInternational, airCargo.rule, phone.rule, tanning.rule, tanningIncluded, coal, vaccine, petroleum, chemicalTax, ozone, ozoneProduct.rule,
   sport.rule, rod, arrowShaft, guns, nfa.rule, nfaYear.rule, ship, harbor.rule, foreignInsurance, bearer, remittance, wager.rule, betting]
def exciseParams : List Param :=
  once (highwayFuel.params ++ aviationFuel.params ++ alternativeFuel.params ++ waterway.params) ++ (equivFirst :: equivRest).map (·.first) ++
  [segment27, intl27, alaska27, arrow27, truckMarkup, regularMiles, farmMiles, hvBase, hvStep, hvPounds, hvFrom, hvTop, hvFlat, loggingCut, truckRate, truckPartsRate, truckPartsFrom, tireRate, tireHalfRate, tirePounds, tireFloor] ++
  guzzlerLines.flatMap (fun l => [l.1, l.2]) ++ [guzzlerWorst, airTicketRate, airSegment, airIntl, airAlaska, airCargoRate, phoneRate, tanningRate, coalDeep, coalSurface, coalCap, vaccineRate,
   petroleumRate, petroleumRate27, barrelGallons] ++ chemicals.params ++ [ozoneBase, ozoneStep, ozoneYear] ++ (odcFirst :: odcRest).map (·.first) ++ [ozoneProductRate] ++ sport.params ++ [rodCap, shaftRate] ++
  [pistolRate, gunRate, firearmMinimum] ++ nfa.params ++ nfaYear.params ++ [shipRate, harborRate, insCasualty, insLife, insRe, bearerRate, remittanceRate] ++ wager.params ++ [bettingLegal, bettingOther]
/-- Printed rates used only in the agreement theorems. They need the law check but not a place in the Go code. -/
def exciseCrossChecks : List Param := formHighway ++ formAviation ++ formAlternative ++ formSharedFuel ++ formOtherFuel ++ formWaterway ++ printedOzone

example : exciseRules.all (·.safe) = true := by decide +kernel
end TaxKernel.Federal
