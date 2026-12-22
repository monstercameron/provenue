# How to add a tax rule

Read `../AGENTS.md` first. This page is the practical part: what a rule file looks like and what makes it acceptable.

## From law to Lean

1. Find the record in `research/<government>.json`. Read its `formula`, `rounding`, `sources` and `notes`, then **read the cited passage in `law/` yourself**. The record can be wrong; the
   archived law decides.
2. Every number from the law becomes a `Param`: `⟨"goName", value, "unit", "shown", "citation", "path relative to law/", "verbatim quote"⟩`.
   - `unit`: `cents` ($ x 100), `rate` (per 100,000: 6.2% is 6200), `ucents` (millionths of a dollar, for unit rates such as 18.4 cents), `mill4` (1/10,000 mill), `count`.
   - `shown` is the number exactly as the source prints it ("6.2 percent", "$184,500") and must occur inside `quote`. `quote` must occur word for word in the file (whitespace ignored), be specific to this
     number, and stay under about 250 characters. `python3 tools/lawcheck.py` tests all of this after `make generate`.
   - A file other than a statute, regulation or code needs a line in `law/PERIODS.tsv`: from which day to which day its amounts hold, with the words of the document that say so ("?" if it names no period).
     `tools/periods.py` compares this with the period of the rule: the dated choice, the year in the rule's name, a line in `law/RULE_PERIODS.tsv`, or else 2026. A rule that says no year and uses such an amount fails, unless it is listed in `law/RULES_WITHOUT_YEAR.tsv`.
   - `goName` is unique in the whole library, lowerCamelCase, and starts with something specific to the rule. Never write a number from the law directly in a rule body. Structural numbers (0, 1, 2, 12 months) may
     be literals.
   - If a number is derived rather than printed, compute it in the rule from the printed parts.
3. Choose a family if the tax has a known shape. The theorems then come for free.
   - `Families.lean`: `Flat` (percentage), `PerUnit` (rate per unit), `PerHundred` (per started $100).
   - `Tables.lean`: `Rated` (rate chosen from a table, possibly with several parts), `Late` (percentage per started period up to a ceiling), `Included` (tax inside the price), `AtLeast` (percentage with a
     minimum).
   - `Federal/Withholding.lean`: `Row`, `schedule`, `pay`, `eval_schedule` for bracket tables. `Federal/Income.lean` and `Florida/Corporate.lean` are good examples of hand-written rules.
4. Otherwise write a `Rule`. Inputs carry units and ranges (`amt` is 0 to $10 billion in cents). `cat` is one of payroll, income, sales, property, excise, transfer, penalty, fee, helper. `doc` is one or two plain
   sentences: it becomes the Go comment and the text in the portal. `records` lists the research ids. Yes/no inputs are `choice:No,Yes`.

## Limits of the language

Integers, `+ - * /`, `min`, `max`, two comparisons, `letE`, and calls to other rules (`.app`). Variables are numbered: inputs first, then each `letE` value. No loops.
The interval check (`Rule.safe`) must succeed: it has to see, without knowing relations between variables, that nothing overflows int64, no divisor can be zero, and that every numerator
of a division is non-negative. So write `.max 0 (a - b)` where a difference feeds a rounding, and `.max 1 d` for a divisor. A `max` or `min` added only for the checker needs a theorem (or a line in the note)
showing it never changes the result. Round once, at the end, unless the law says otherwise; use `halfUp`, `ceilDiv` or `atRate`.

## Proofs

Prove what a business would lose money over, not what is easy:
- **meaning**: the result is the exact rational formula of the statute, rounded as stated (`Nearest`, `Ceil`, `Floor`). State the formula independently of how the rule is written (marginal sums for bracket
  tables, for example); a theorem that restates the body by `rfl` is not enough on its own.
- **edges**: what happens exactly at each threshold, cap and exemption;
- **sanity**: never negative, never falls when the base grows, never above the ceiling. If one of these is false, prove the exact counterexample: that is a finding.
- **anchors**: a rule built from a family inherits a proof that holds for any rate, so it would also accept the rate of another tax. For every such rule and every category,
  prove one worked amount written from the words of the law and not from the constant (see `excise_rates` in `Federal/Excise.lean`). Planted faults showed that this was missing;
- **relations** between rules or documents (two published figures that must agree; official worked examples as `example` or theorem by `decide +kernel` or `rfl`).

No `sorry`, `axiom`, `native_decide`, `unsafe`. Useful tactics: `omega` for linear integer arithmetic (it handles `min`, `max` and division by literals), `rfl` to unfold a rule, `Int.mul_le_mul_of_nonneg_right`,
`rcases`, `split`. In a file, use `open TaxKernel`, not `open Expr`. Expression constructors are written `.min`, `.max`, `.ifEq a b t e`, `.ifLe a b t e`, `.letE "name" value <| body`; use `ite_eq_right`/`ite_eq_left`, not `if_neg`/`if_pos`.

Every headline theorem has this comment, which is copied into `PROOF_NOTES.md`:

```
/-- **One-line title.**
Law: citation, with the decisive words quoted.
Says: the statement in plain English.
Why: what goes wrong in a business if this is false, or why this property was chosen.
Limits: what is assumed or not covered. -/
```

Supporting lemmas need no comment.

## Finish

End the file with `def <topic>Rules : List Rule` and `def <topic>Params : List Param` (all constants, no scale constants). Test your own file with
`cd proofs && mise x -- lake build TaxKernel.<Module>` and check `#eval` / `example : <topic>Rules.all (·.safe) = true := by decide +kernel` in a scratch file outside the repository or at the end of your module
(the `example` may stay). The lead adds the module to `Library.lean` and runs `make verify`.
