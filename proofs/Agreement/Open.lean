/-!
# Exported rules whose answer is not fixed, and why

A rule stands here if we could not write a theorem that allows exactly one answer for every accepted input. The audit fails if a rule in this list has such a theorem after all.
-/
namespace Agreement

def notFixed : List (String × String) := [
  ("PensionContributionCredit", "the rule and the words of IRC 45E(f)(2)(A) differ; see research/notes-fixing.md")]

end Agreement
