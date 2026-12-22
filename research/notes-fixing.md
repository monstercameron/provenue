# Where a rule and the words of the law differ

While writing `proofs/Agreement` (one restatement of the law for each rule, and a proof that the rule gives the same answer) these differences came up. Work on the rule stops
here: neither the rule nor the restatement was adapted. Each needs a decision by a person who reads the law. The restatements were written by an agent that had read the rules, so
this list is no substitute for a specification written from the law alone.

## `PensionContributionCredit` (IRC 45E(f)), `proofs/TaxKernel/Federal/Special.lean`

- **The law.** 45E(f)(1): the credit is increased by "the applicable percentage of employer contributions". (f)(2)(A): "The amount determined under paragraph (1) (before the
  application of subparagraph (B)) with respect to any employee of the employer shall not exceed $1,000." So the percentage comes first and the $1,000 limit second. Then (B) takes
  off 2 percentage points for each employee above 50.
- **The rule** limits the contribution to $1,000 first and takes the percentage of that.
- **Counterexample.** Contribution $2,000 for one employee, third year of the plan (75 percent), 50 employees. The words of the law: 75 percent of $2,000 is $1,500, limited to
  $1,000: **$1,000**. The rule: 75 percent of $1,000: **$750**. The two agree in the first two years (100 percent) and whenever the contribution is at most $1,000.
- **Not looked up.** How Form 8881 and its instructions apply the limit. They are not in the archive.
