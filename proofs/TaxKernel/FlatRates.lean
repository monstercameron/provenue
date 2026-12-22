import TaxKernel.Federal.Income
import TaxKernel.Federal.Excise
import TaxKernel.Florida.Utilities
import TaxKernel.Florida.SalesMore
import TaxKernel.Florida.Filing
import TaxKernel.Florida.Industry
import TaxKernel.MiamiDade.BusinessTax
import TaxKernel.MiamiDade.Local
/-!
# Flat rates in numbers

`Flat.correct` in `Families.lean` is a lemma about arithmetic: it takes whatever rate a member stores. A member with the wrong rate would satisfy it too. The theorems here therefore state the legal rate of each member as a number, so that a
wrong stored rate makes the proof fail. Rates are in thousandths of a percent. The members that are not here have such a statement next to their rule: seven in `special_flat_correct`, one in `partner_correct`, three next to the Florida rules for minerals and fire premiums.
-/
namespace TaxKernel
open Federal Florida MiamiDade

/-- **Two federal taxes on corporations, with their rates: 20% of accumulated earnings, 20% of undistributed holding company income.**
Law: IRC 531 "equal to 20 percent of the accumulated taxable income"; 541 "equal to 20 percent of the undistributed personal holding company income".
Says: for every amount, each tax is the nearest cent to that percentage of the amount, halves up.
Why: the general theorem on flat taxes holds for any stored rate, also a wrong one. This one fails if a stored rate is not the one in the statute.
Limits: what belongs in the amount, and whether the corporation owes the tax at all, are inputs and conditions of the rules. -/
theorem flat_corporate_correct (x : Int) :
    Nearest (accumulated.rule.run [x]) (x * 20000) 100000 ∧ Nearest (holding.rule.run [x]) (x * 20000) 100000 :=
  ⟨Flat.correct accumulated x, Flat.correct holding x⟩

/-- **Five federal excise taxes, with their rates: air freight 6.25%, local telephone 3%, tanning 10%, imported ozone products 1%, harbor use 0.125%.**
Law: IRC 4271(a), 4251(b)(2), 5000B(a), 4461(b); Instructions for Form 6627 (Rev. January 2026), Part V.
Says: for every amount, each tax is the nearest cent to that percentage of the amount, halves up.
Why: as for the corporate taxes: a wrong stored rate makes this proof fail. -/
theorem flat_excise_correct (x : Int) :
    Nearest (airCargo.rule.run [x]) (x * 6250) 100000 ∧ Nearest (phone.rule.run [x]) (x * 3000) 100000 ∧ Nearest (tanning.rule.run [x]) (x * 10000) 100000 ∧
    Nearest (ozoneProduct.rule.run [x]) (x * 1000) 100000 ∧ Nearest (harbor.rule.run [x]) (x * 125) 100000 :=
  ⟨Flat.correct airCargo x, Flat.correct phone x, Flat.correct tanning x, Flat.correct ozoneProduct x, Flat.correct harbor x⟩

/-- **Five Florida charges, with their rates: gross receipts tax 2.5%, surplus lines 4.94%, dry cleaning 2%, no equipment tax return 25%, equipment left off the return 15%.**
Law: s. 203.01(1)(b)1., s. 626.932(1), s. 376.70(1), s. 193.072(1)(a) and (c), Fla. Stat. (2026).
Says: for every amount, each charge is the nearest cent to that percentage of the amount, halves up.
Why: as for the federal taxes: a wrong stored rate makes this proof fail. -/
theorem flat_florida_correct (x : Int) :
    Nearest (grossReceipts.rule.run [x]) (x * 2500) 100000 ∧ Nearest (surplusLines.rule.run [x]) (x * 4940) 100000 ∧ Nearest (dryCleaning.rule.run [x]) (x * 2000) 100000 ∧
    Nearest (tppNoReturn.rule.run [x]) (x * 25000) 100000 ∧ Nearest (tppOmitted.rule.run [x]) (x * 15000) 100000 :=
  ⟨Flat.correct grossReceipts x, Flat.correct surplusLines x, Flat.correct dryCleaning x, Flat.correct tppNoReturn x, Flat.correct tppOmitted x⟩

/-- **Four local percentages, with their rates: 25% for doing business without a tax receipt, 2% kept by a Bal Harbour operator, 25% for fraud in Surfside and in Bal Harbour.**
Law: s. 205.053(2), Fla. Stat. (2026); Bal Harbour Village resort tax packet (2023), items 5 and 7(c); Surfside Town Code s. 70-117(c).
Says: for every amount of tax, each result is the nearest cent to that percentage of it, halves up.
Why: as for the federal taxes: a wrong stored rate makes this proof fail. -/
theorem flat_local_correct (x : Int) :
    Nearest (lbtNoReceipt.rule.run [x]) (x * 25000) 100000 ∧ Nearest (balCredit.rule.run [x]) (x * 2000) 100000 ∧ Nearest (surfFraudRule.rule.run [x]) (x * 25000) 100000 ∧
    Nearest (balFraudRule.rule.run [x]) (x * 25000) 100000 :=
  ⟨Flat.correct lbtNoReceipt x, Flat.correct balCredit x, Flat.correct surfFraudRule x, Flat.correct balFraudRule x⟩

end TaxKernel
