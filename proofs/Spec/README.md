# For the author of a specification

You write one tax rule in Lean from the text of the law. Later, somebody proves in Lean that the rule of this project gives the same amount as yours for every accepted input, or finds an input where the two differ. Your work is worth something only if it is yours.

**What you get:** the passages of the law, and an interface (the name of each input, its unit and its range). **What you do not get and must not look for:** our rule, our theorems, our notes, the Go code, results of other authors. If you have seen any of them, say so in the file and somebody else writes the specification.

## What you write

One file `proofs/Spec/<Name>.lean`. It may import only `Init` and `Spec.*`; the build fails if it reaches anything of `TaxKernel`. No `sorry`, `axiom`, `native_decide` or `unsafe`.

1. **Head of the file.** The tax, the year, the documents you used, who you are (for an AI: provider and model), the date, and what you had seen before.
2. **One definition for each clause, in the order of the law.** The comment of the definition quotes the clause, with the file and the citation. If a clause changes nothing, write a line that says why.
3. **Numbers as the law prints them.** $400 is `40000` cents. Do not calculate in your head; write `400 * 100` if that is clearer.
4. **Exceptions as conditions of their own.** Each exception gets a yes-or-no input (0 or 1) and its own `if`, also when the interface has no input for it. Then add the input to your function and say in the comment that the interface lacks it. Do not leave an exception out because it is rare: the missing exceptions are what we are looking for.
5. **Rounding.** Write each step of rounding where the law puts it. If the law does not say, keep the exact fraction until the end, round once, and put the point on the list below.
6. **The last definition** takes the inputs of the interface in their order, then your additional ones, and returns the amount.
7. **The list of doubtful points**, in a comment at the end: each place where the law is silent or allows two readings, the reading you chose, the other one, and an input at which they differ. Also name documents that the law refers to and that you did not get. This list is as important as the function: when two authors make the same mistake, the list is the only place where it can show.
8. **Five examples worked out by hand**, before you run anything. At least one just below and one at each threshold, one with an exception, one with a large amount. If your definition disagrees with your calculation, find out which is wrong and write that down.

`Spec.Basic` has the usual words of tax law: `roundHalfUp`, `roundUp` ("or fraction thereof"), `cutOff` ("disregard any fraction"), `percentOf`, `excess` ("in excess of"), `upTo` ("not to exceed"), `atLeast` ("but not less than"), `slice`, `brackets`, `line` (a row of a printed table), `total` ("for each") and `Yes`. You need not use them.

## An example

```lean
import Spec.Basic

/-! # A made-up tax on boats
Author: ... Date: ... Seen before: nothing of this project. -/
namespace Spec.Boats

/-- "There is imposed on each sale a tax of 3 percent of the price" (law/example.txt, s. 1(a)). -/
def tax (price : Int) : Int := percentOf price 3000

/-- "in excess of $1,000" (s. 1(b)). Cents. -/
def taxable (price : Int) : Int := excess price (1000 * 100)

/-- "This section does not apply to a sale to a school" (s. 2). -/
def boatTax (price soldToSchool : Int) : Int :=
  if Yes soldToSchool then 0 else tax (taxable price)

example : boatTax 100000 0 = 0 := by decide        -- $1,000.00: nothing above the threshold
example : boatTax 100016 0 = 0 := by decide        -- 16 cents above: 0.48 cents
example : boatTax 100017 0 = 1 := by decide        -- 17 cents above: 0.51 cents
example : boatTax 200000 0 = 3000 := by decide     -- $1,000 above: $30
example : boatTax 200000 1 = 0 := by decide        -- a school

/-! Doubtful points
1. The law does not say how to round. Chosen: to the nearest cent, half up. Other reading: drop the fraction. They differ at a price of $1,000.17 (1 cent or 0). -/
end Spec.Boats
```

Check your file with `cd proofs && lake build Spec.<Name>` and add it to `Spec.lean`.

## For the person who gives the order

- Give the author a directory with the law and the interface only, outside a checkout of this repository. Keep the log of the session.
- Use at least two authors from two providers for a rule with a threshold or a rounding step, and never a small model alone. In [our first trial](../../research/process/se400/README.md) one of five authors made the same mistake as we had.
- Do not hint at a known error in the order.
- Compare the lists of doubtful points before the amounts. A point that only one author names is a difference.
- Connect the file in `proofs/Agreement/Independent/`: `Agrees rule f "author" [exceptions that our rule does not ask about]`. The mark "independently specified" needs an empty list there. The way to empty it is to give our rule the input or the condition, never to change the specification.
- If Lean finds a counterexample, the input says which passage to read. Whoever was wrong corrects their side, and the case goes into `research/notes-fixing.md`.
