/-!
# Exported rules whose answer is not fixed, and why

`notFixed`: we could not write a theorem that allows exactly one answer for every accepted input. The audit fails if a rule in this list has such a theorem after all.

`disputed`: there is such a theorem, but our restatement repeats a mistake of the rule. Somebody else read the law and found an input that the rule accepts and for which the words of
the law give another amount. A theorem about a wrong restatement is worth nothing, so these rules count as not fixed. The audit evaluates the rule at the input: as soon as the rule
gives the amount of the law, the build fails until the entry is removed.

Rules that need one more fact from the user are not listed here, because no input shows the difference. See `research/facts/compare/` and `research/theorem-checks/`.
-/
namespace Agreement

def notFixed : List (String × String) := [
  ("PensionContributionCredit", "the rule and the words of IRC 45E(f)(2)(A) differ; see research/notes-fixing.md"),
  ("LocalBusinessTax", "the 2012 schedule prints no price for fewer than 5 rooms or spaces (3 categories) and no number of included employees for dealers in intangible property; the rule answers there too; see research/notes-fixing.md")]

structure Dispute where
  fn : String
  /-- an accepted input, in the units of the rule -/
  input : List Int
  /-- the amount that the words of the law give for it -/
  law : Int
  why : String

def halfDollar (fn passage : String) (input : List Int) (law : Int := 0) : Dispute :=
  ⟨fn, input, law, "a sale of less than 50 cents is exempt (" ++ passage ++ ") and the rule taxes it"⟩

def disputed : List Dispute := [
  ⟨"FederalIncomeTaxWithheldWholeDollars", [0, 52, 0, 0, 0, 0, 0, 10050], 10100, "Pub. 15-T rounds the withheld amount to whole dollars, the rule rounds before it adds the extra amount of Form W-4 line 4(c)"⟩,
  ⟨"SelfEmploymentSocialSecurity", [39999, 0], 0, "IRC 1402(b)(2) leaves out net earnings of less than $400; only SelfEmploymentTax applies this limit"⟩,
  ⟨"SelfEmploymentMedicare", [39999], 0, "IRC 1402(b)(2) leaves out net earnings of less than $400; only SelfEmploymentTax applies this limit"⟩,
  ⟨"PensionStartupCredit", [100000, 10, 0], 0, "IRC 45E(d)(1)(B): no credit without at least one eligible employee who is not highly compensated; the rule grants the minimum of $500"⟩,
  ⟨"PaidLeaveCredit", [120000, 120], 25000, "IRC 45S(b)(1) counts wages only up to the normal hourly pay; the rule counts all of a leave pay above 100 percent"⟩,
  ⟨"AccuracyOrFraudPenalty", [500000, 1], 0, "IRC 6662(e)(2), (h)(2)(A): no penalty for a valuation misstatement unless the underpayment from it exceeds $5,000 ($10,000 for most corporations)"⟩,
  halfDollar "MiamiBeachResortTaxRooms" "Miami Beach resort tax notice" [49],
  halfDollar "MiamiBeachResortTaxFood" "Miami Beach resort tax notice" [49],
  halfDollar "BalHarbourResortTaxRooms" "Bal Harbour resort tax packet" [49],
  halfDollar "BalHarbourResortTaxFood" "Bal Harbour resort tax packet" [49],
  halfDollar "SurfsideResortTaxRooms" "Surfside Charter art. 69-A" [49],
  halfDollar "SurfsideResortTaxFood" "Surfside Charter art. 69-A" [49],
  halfDollar "LocalRoomTaxes" "resort tax of Miami Beach, Bal Harbour and Surfside" [49, 1] 1]

end Agreement
