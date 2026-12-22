/-!
# Exported rules whose answer is not fixed, and why

`notFixed`: we could not write a theorem that allows exactly one answer for every accepted input. The audit fails if a rule in this list has such a theorem after all.

`disputed`: there is an input that the rule accepts and for which the words of the law, as we read them, give another amount. Either our restatement follows the law, and then it cannot have a
theorem; or somebody else found the input after rule and restatement had both been written, and the theorem is about a restatement with the same mistake. Such a theorem is worth nothing, so in
both cases the rule counts as not fixed. The audit evaluates the rule at the input: as soon as the rule gives the amount of the law, the build fails until the entry is removed.

Rules that need one more fact from the user are not listed here, because no input shows the difference. See `research/facts/compare/` and `research/theorem-checks/`.
-/
namespace Agreement

def notFixed : List (String × String) := [
  ("LocalBusinessTax", "the 2012 schedule prints no price for fewer than 5 rooms or spaces (3 categories) and no number of included employees for dealers in intangible property; the rule answers there too; see research/notes-fixing.md")]

structure Dispute where
  fn : String
  /-- an accepted input, in the units of the rule -/
  input : List Int
  /-- the amount that the words of the law give for it -/
  law : Int
  why : String

def disputed : List Dispute := [
  -- The restatement repeats the mistake.
  ⟨"FederalIncomeTaxWithheldWholeDollars", [0, 52, 0, 0, 0, 0, 0, 10050], 10100, "Pub. 15-T rounds the withheld amount to whole dollars, the rule rounds before it adds the extra amount of Form W-4 line 4(c)"⟩,
  ⟨"SelfEmploymentSocialSecurity", [39999, 0], 0, "IRC 1402(b)(2) leaves out net earnings of less than $400; only SelfEmploymentTax applies this limit"⟩,
  ⟨"SelfEmploymentMedicare", [39999], 0, "IRC 1402(b)(2) leaves out net earnings of less than $400; only SelfEmploymentTax applies this limit"⟩,
  -- The restatement follows the law and has no theorem.
  ⟨"ScheduleSeSocialSecurity", [39900, 0], 0, "IRC 1402(b)(2) leaves out net earnings of less than $400; ScheduleSeNetEarnings never passes such an amount on, but this rule accepts it"⟩,
  ⟨"ScheduleSeMedicare", [39900], 0, "IRC 1402(b)(2) leaves out net earnings of less than $400; ScheduleSeNetEarnings never passes such an amount on, but this rule accepts it"⟩,
  ⟨"PensionContributionCredit", [200000, 3, 50, 0], 100000, "IRC 45E(f)(2)(A) limits the percentage of the contributions to $1,000, the rule limits the contributions first"⟩,
  ⟨"FloridaIntangibleTax", [10000000000, 0, 100000000000, 200000000000], 6666667, "s. 199.133(2) taxes the portion that bears the same ratio to the whole as the value in Florida; the rule rounds the ratio to six decimals"⟩,
  ⟨"FishingRodTax", [9004, 100], 90040, "the tax on a sale of 100 rods is computed with fractions of a cent (26 CFR 301.6313-1) and rounded once, the rule rounds the tax of each rod"⟩]

end Agreement
