import TaxKernel.Common
/-! Conditions of the rules in `Florida/Utilities.lean` that came out of the comparison with the blind lists of facts. See `Scope.lean`. -/
namespace TaxKernel.Scope
open TaxKernel
/-- A condition quoted from a chapter of the Florida Statutes. -/
private def fla (chapter text cite quote : String) : Condition := ⟨text, cite ++ ", Fla. Stat. (2026)", "florida/statutes/txt/ch" ++ chapter ++ ".txt", quote⟩
/-- A condition quoted from another archived Florida document. -/
private def doc (file text cite quote : String) : Condition := ⟨text, cite, "florida/" ++ file, quote⟩
def floridaUtilities : List (String × List Condition) :=
  [("FloridaLocalCommunicationsTax",
     [fla "202" "The service begins or ends in Florida and is billed to an address in the city or county; for a mobile phone, where it is mainly used" "s. 202.19(4)" "Originate or terminate in this state",
      fla "202" "The charge is not for satellite television or radio received directly by the customer" "s. 202.19(6)" "does not apply to any direct-to-home satellite service",
      fla "202" "The customer has no direct-pay permit, which limits the local tax on calls from other states to $25,000 a year" "s. 202.19(7)" "shall not exceed $25,000 per calendar year"]),
   ("FloridaGasIndexTax",
     [fla "203" "The company is paid for selling or carrying gas to a final customer in Florida" "s. 203.01(1)(e)1."
        "receives payment for the sale or transportation of natural or manufactured gas to a retail consumer in this state",
      ⟨"The company owns or operates local gas distribution lines in Florida", "Fla. Stat. § 203.012(1)", "florida/statutes/txt/ch203.txt", "(1) “Distribution company” means any person owning or operating local electric or natural or manufactured gas utility distribution facilities within this state for the transmission, delivery, and sale of electricity or natural or manufactured gas. The term does not include natural gas transmission companies that are subject to the jurisdiction of the Federal Energy Regulatory Commission."⟩,
      ⟨"The company is not a natural gas transmission company under Federal Energy Regulatory Commission jurisdiction", "Fla. Stat. § 203.012(1)", "florida/statutes/txt/ch203.txt", "(1) “Distribution company” means any person owning or operating local electric or natural or manufactured gas utility distribution facilities within this state for the transmission, delivery, and sale of electricity or natural or manufactured gas. The term does not include natural gas transmission companies that are subject to the jurisdiction of the Federal Energy Regulatory Commission."⟩]),
   ("FloridaFuelTax",
     [fla "206" "The fuel leaves a terminal by truck, enters Florida or is blended here, so that tax falls due; fuel in the tank of an arriving vehicle does not count" "ss. 206.41, 206.87(2)"
        "removal of diesel fuel in this state from a terminal",
      doc "rules/12B-5.050.txt" "This is not a terminal supplier’s delivery of 500 gallons or more to the US government" "Rule 12B-5.050(3), F.A.C." "500 gallons or more per delivery",
      whenInput "fuel" [1, 3] <| doc "rules/12B-5.050.txt" "This is not a terminal supplier’s sale for farm equipment on a farm" "Rule 12B-5.050" "sale of undyed diesel fuel by a terminal supplier to a farmer for use in farm equipment on a farm",
      whenInput "fuel" [1, 3] <| fla "206" "The diesel is not dyed for untaxed use" "s. 206.874(1)(a)" "satisfies the dyeing and marking requirements",
      whenInput "fuel" [0, 2] <| doc "pubs/fuel_2026_chart.txt" "The gasoline is sold or used in Miami-Dade County" "2026 Fuel Tax Rates, Exhibit B" "Miami-Dade   $0.220    $0.00125    $0.01     $0.06      $0.03     $0.099    $0.199    $0.159    $0.040       $0.42025"]),
   ("FloridaSurplusLinesTax",
     [fla "626" "The policy is placed by a licensed Florida surplus lines agent with an insurer that is not admitted in Florida" "s. 626.932(1)" "surplus lines agent shall collect from the insured",
      fla "626" "If the policy covers risks in several states, Florida is the home state of the insured" "s. 626.932(3)" "state is the home state",
      ⟨"The insured is neither Florida, a county, a municipality nor one of their agencies.", "Fla. Stat. § 626.932(4)", "florida/statutes/txt/ch626.txt", "(4) This section does not apply as to insurance of, or with respect to, vessels, cargo, or aircraft written under s. 626.917, or as to insurance of risks of the state government or its agencies, or of any county or municipality or of any agency thereof."⟩,
      ⟨"The agent’s binder does not place vessels, cargo or aircraft under section 626.917.", "Fla. Stat. § 626.932(4)", "florida/statutes/txt/ch626.txt", "(4) This section does not apply as to insurance of, or with respect to, vessels, cargo, or aircraft written under s. 626.917, or as to insurance of risks of the state government or its agencies, or of any county or municipality or of any agency thereof."⟩]),
   ("FloridaSurplusLinesServiceFee",
     [fla "626" "The policy is placed by a licensed surplus lines agent and reported to the Florida Surplus Lines Service Office" "s. 626.921(3)(f)" "each surplus lines policy or document reported"])]
end TaxKernel.Scope
